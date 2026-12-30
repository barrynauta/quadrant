import Foundation
import QuadrantCore

/// The app's one timer: it sleeps until the next job is due, by the injected clock or by real time.
@MainActor final class Pulse {
    enum Job: Hashable { case scheduler, stint, boards, weather, photo, storage, minute, clipboard, doneWindow, settle, downloads, bell, waiting, waitingUndo }

    private struct Due {
        var clock: Date?
        var real: ContinuousClock.Instant?
        var run: @MainActor () -> Void
    }

    private let clock: any TimeSource
    private var jobs: [Job: Due] = [:]
    private var source: (any DispatchSourceTimer)?

    init(clock: any TimeSource) { self.clock = clock }

    /// Due when either the clock reaches `at` or `after` real seconds passed.
    func set(_ job: Job, at: Date? = nil, after: Double? = nil, _ run: @escaping @MainActor () -> Void) {
        jobs[job] = Due(clock: at, real: after.map { ContinuousClock.now + .seconds($0) }, run: run)
        arm()
    }

    func cancel(_ job: Job) {
        jobs[job] = nil
        arm()
    }

    func has(_ job: Job) -> Bool { jobs[job] != nil }

    /// Runs what is due; called by the timer, on wake and on a clock change.
    func check() {
        let now = clock.now, real = ContinuousClock.now
        let due = jobs.filter { _, d in d.clock.map { $0 <= now } ?? false || d.real.map { $0 <= real } ?? false }
        for job in due.keys { jobs[job] = nil }
        for d in due.values { d.run() }
        arm()
    }

    private func arm() {
        let real = ContinuousClock.now, now = clock.now
        let waits = jobs.values.flatMap { d -> [Double] in
            var list: [Double] = []
            if let r = d.real { let c = (r - real).components; list.append(Double(c.seconds) + Double(c.attoseconds) / 1e18) }
            if let t = d.clock { list.append(t.timeIntervalSince(now)) }
            return list
        }
        source?.cancel()
        source = nil
        guard let wait = waits.min() else { return }
        let timer = DispatchSource.makeTimerSource(queue: .main)
        // slot starts are exact to a fraction of a second; long waits may drift to save wake-ups
        timer.schedule(deadline: .now() + max(0.01, wait), leeway: .milliseconds(wait > 20 ? 500 : 50))
        timer.setEventHandler { [weak self] in MainActor.assumeIsolated { self?.check() } }
        timer.resume()
        source = timer
    }
}
