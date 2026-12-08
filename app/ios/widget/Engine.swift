import Foundation
import JavaScriptCore

struct Departure: Decodable {
    let line: String
    let direction: String
    let color: String
    // Milliseconds since the epoch.
    let time: Double
    let delayMinutes: Int
    let realtime: Bool
    let cancelled: Bool

    var date: Date { Date(timeIntervalSince1970: time / 1000) }
}

struct Answer: Decodable {
    var departures: [Departure] = []
    // Every line found, shown or not.
    var lines: [String] = []
    var error = ""
    var attribution = ""
}

// Runs core/widget.js, bundled into widget.js, in JavaScriptCore for one load.
// The script has no way to the network of its own: Http makes its requests.
// The context is only touched on "queue".
final class Engine {
    private static let timeout: TimeInterval = 20

    private let queue = DispatchQueue(label: "bustable.widget")
    private var context: JSContext?
    private var done: ((Answer) -> Void)?

    // "lines": the widget's own choice, nil to follow the stop's filter.
    static func load(_ stop: SavedStop, settings: Any, lines: [String]? = nil, now: Date) async -> Answer {
        let engine = Engine()
        return await withCheckedContinuation { continuation in
            engine.start(stop, settings: settings, lines: lines, now: now) { continuation.resume(returning: $0) }
        }
    }

    private func start(_ stop: SavedStop, settings: Any, lines: [String]?, now: Date,
                       done: @escaping (Answer) -> Void) {
        queue.async {
            self.done = done
            // Keeps the engine alive until the answer, or until time is up.
            self.queue.asyncAfter(deadline: .now() + Engine.timeout) {
                self.finish(Answer(error: "The server did not answer in time"))
            }
            guard let url = Bundle.main.url(forResource: "widget", withExtension: "js"),
                  let script = try? String(contentsOf: url, encoding: .utf8),
                  let context = JSContext(),
                  let stopData = try? JSONEncoder().encode(stop),
                  let stopObject = try? JSONSerialization.jsonObject(with: stopData) else {
                return self.finish(Answer(error: "Departures could not be loaded"))
            }
            self.context = context

            let send: @convention(block) (Int, String) -> Void = { [weak self] number, request in
                Http.send(request) { status, body in
                    self?.queue.async {
                        self?.context?.objectForKeyedSubscript("Widget")?
                            .invokeMethod("reply", withArguments: [number, status, body])
                    }
                }
            }
            let finished: @convention(block) (String) -> Void = { [weak self] json in
                let result = try? JSONDecoder().decode(Answer.self, from: Data(json.utf8))
                // Not from inside the script that is calling.
                self?.queue.async {
                    self?.finish(result ?? Answer(error: "Departures could not be loaded"))
                }
            }
            let log: @convention(block) (String) -> Void = { _ in }
            context.setObject(log, forKeyedSubscript: "widgetLog" as NSString)
            context.evaluateScript("var console = { log: widgetLog, warn: widgetLog };")
            context.evaluateScript(script)
            let host = JSValue(newObjectIn: context)
            host?.setObject(send, forKeyedSubscript: "send" as NSString)
            host?.setObject(finished, forKeyedSubscript: "finished" as NSString)
            var job: [String: Any] = [
                "stop": stopObject,
                "settings": settings,
                "now": (now.timeIntervalSince1970 * 1000).rounded()
            ]
            if let lines = lines {
                job["lines"] = lines
            }
            context.objectForKeyedSubscript("Widget")?
                .invokeMethod("load", withArguments: [job, host as Any])
        }
    }

    private func finish(_ result: Answer) {
        guard let done = done else { return }
        self.done = nil
        context = nil
        done(result)
    }
}
