import Foundation

// The requests of the widget script. It does what shared/netguard.h does for the
// app: redirects stay on the same server, and Transitous learns who is asking.
// Which hosts a driver may use is checked by the script, in core/transit.js.
final class Http: NSObject, URLSessionTaskDelegate {
    private struct Request: Decodable {
        let url: String
        let method: String
        let headers: [String: String]
        let body: String?
    }

    private static let session = URLSession(configuration: .ephemeral, delegate: Http(), delegateQueue: nil)

    // done(status, body); status 0: the server could not be reached.
    static func send(_ json: String, done: @escaping (Int, String) -> Void) {
        guard let wanted = try? JSONDecoder().decode(Request.self, from: Data(json.utf8)),
              let url = URL(string: wanted.url), url.scheme == "https" else {
            return done(0, "")
        }
        var request = URLRequest(url: url, timeoutInterval: 15)
        request.httpMethod = wanted.method
        for (name, value) in wanted.headers {
            request.setValue(value, forHTTPHeaderField: name)
        }
        if url.host == "api.transitous.org" {
            let version = Bundle.main.object(forInfoDictionaryKey: "BustableVersion") as? String ?? ""
            request.setValue("bustable/\(version) (https://github.com/van-ess0/bus-table)",
                             forHTTPHeaderField: "User-Agent")
        }
        if let body = wanted.body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = Data(body.utf8)
        }
        session.dataTask(with: request) { data, response, _ in
            guard let response = response as? HTTPURLResponse else { return done(0, "") }
            done(response.statusCode, String(decoding: data ?? Data(), as: UTF8.self))
        }.resume()
    }

    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest,
                    completionHandler: @escaping (URLRequest?) -> Void) {
        let from = response.url
        let to = request.url
        let same = from?.scheme == to?.scheme && from?.host?.lowercased() == to?.host?.lowercased()
            && (from?.port ?? 443) == (to?.port ?? 443)
        completionHandler(same ? request : nil)
    }
}
