import os

struct OSSignposterBox: Sendable {
    private let poster = OSSignposter(subsystem: "be.nauta.quadrant", category: "ui")
    func emit(_ name: String, _ ms: Double) { poster.emitEvent("timing", "\(name, privacy: .public) \(ms, privacy: .public) ms") }
}
