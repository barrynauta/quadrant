import Foundation
import QuadrantCore

/// Small HTTPS downloads without cookies, cache or credentials (AD-32, AD-44): a size limit, a time
/// limit, and no redirect to a host that is not allowed.
public struct HTTPFetcher: Sendable {
    public enum Problem: Error { case unavailable }

    final class Guard: NSObject, URLSessionTaskDelegate, Sendable {
        let hosts: Set<String>
        init(hosts: Set<String>) { self.hosts = hosts }

        func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                        newRequest request: URLRequest) async -> URLRequest? {
            guard let url = request.url, url.scheme == "https", let host = url.host, hosts.contains(host) else { return nil }
            return request
        }
    }

    public init() {}

    public static func request(_ url: URL, timeout: Double) -> URLRequest {
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.setValue("Quadrant (macOS app)", forHTTPHeaderField: "User-Agent") // no personal data (FOC-R81)
        return request
    }

    public func fetch(_ url: URL, maxBytes: Int, timeout: Double) async throws -> Data {
        guard url.scheme == "https", let host = url.host else { throw Problem.unavailable }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForResource = timeout
        configuration.httpShouldSetCookies = false
        let session = URLSession(configuration: configuration, delegate: Guard(hosts: [host]), delegateQueue: nil)
        defer { session.finishTasksAndInvalidate() }
        let (bytes, response) = try await session.bytes(for: HTTPFetcher.request(url, timeout: timeout))
        guard (response as? HTTPURLResponse)?.statusCode == 200, response.expectedContentLength <= Int64(maxBytes) else { throw Problem.unavailable }
        var data = Data()
        for try await byte in bytes {
            data.append(byte)
            if data.count > maxBytes { throw Problem.unavailable }
        }
        return data
    }
}
