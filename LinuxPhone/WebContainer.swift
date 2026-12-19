import SwiftUI
import WebKit

/// Hosts the emulator page (Web/index.html) inside a WKWebView.
/// Files are served through a custom "app://" scheme so that WebAssembly
/// and fetch() work without the file:// restrictions.
struct WebContainer: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(BundleSchemeHandler(), forURLScheme: "app")
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.load(URLRequest(url: URL(string: "app://local/index.html")!))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

final class BundleSchemeHandler: NSObject, WKURLSchemeHandler {
    private let root: URL = {
        (Bundle.main.resourceURL ?? Bundle.main.bundleURL).appendingPathComponent("Web", isDirectory: true)
    }()

    // Remote image host used for "app://local/cdn/<path>" requests (the Android image).
    private let cdnBase = "https://i.copy.sh/"

    // Downloaded image chunks are kept here so the next boot works without re-downloading.
    private let cacheDir: URL = {
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("cdn", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    // Tasks that are still waiting for a network answer. WebKit raises an exception
    // if we answer a task after it was stopped, so we only answer tasks listed here.
    // Only touched on the main thread.
    private var activeTasks = Set<ObjectIdentifier>()

    private func mimeType(for ext: String) -> String {
        switch ext.lowercased() {
        case "html": return "text/html; charset=utf-8"
        case "js": return "application/javascript; charset=utf-8"
        case "wasm": return "application/wasm"
        case "css": return "text/css; charset=utf-8"
        default: return "application/octet-stream"
        }
    }

    private func finish(_ task: WKURLSchemeTask, url: URL, status: Int, data: Data) {
        let headers = [
            "Content-Type": "application/octet-stream",
            "Content-Length": String(data.count),
            "Access-Control-Allow-Origin": "*",
        ]
        let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: "HTTP/1.1", headerFields: headers)!
        task.didReceive(response)
        task.didReceive(data)
        task.didFinish()
    }

    /// Answers "app://local/cdn/<path>" by fetching https://i.copy.sh/<path> and caching it on disk.
    private func serveRemote(_ task: WKURLSchemeTask, url: URL) {
        let rel = String(url.path.dropFirst("/cdn/".count))
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-/")
        guard !rel.isEmpty, rel.count < 200, !rel.contains(".."),
              rel.unicodeScalars.allSatisfy({ allowed.contains($0) }),
              let remote = URL(string: cdnBase + rel) else {
            finish(task, url: url, status: 400, data: Data())
            return
        }

        let cacheFile = cacheDir.appendingPathComponent(rel.replacingOccurrences(of: "/", with: "__"))
        if let cached = try? Data(contentsOf: cacheFile) {
            finish(task, url: url, status: 200, data: cached)
            return
        }

        let id = ObjectIdentifier(task)
        activeTasks.insert(id)
        var request = URLRequest(url: remote)
        request.timeoutInterval = 60
        URLSession.shared.dataTask(with: request) { [weak self] data, response, _ in
            DispatchQueue.main.async {
                guard let self = self, self.activeTasks.remove(id) != nil else { return }
                let code = (response as? HTTPURLResponse)?.statusCode ?? 502
                if code == 200, let data = data {
                    try? data.write(to: cacheFile, options: .atomic)
                    self.finish(task, url: url, status: 200, data: data)
                } else {
                    self.finish(task, url: url, status: code, data: Data())
                }
            }
        }.resume()
    }

    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url else {
            urlSchemeTask.didFailWithError(URLError(.badURL)); return
        }
        if url.path.hasPrefix("/cdn/") {
            serveRemote(urlSchemeTask, url: url)
            return
        }
        var relative = url.path
        if relative.isEmpty || relative == "/" { relative = "/index.html" }
        let fileURL = root.appendingPathComponent(String(relative.dropFirst())).standardizedFileURL

        // Never serve anything outside the Web folder.
        guard fileURL.path.hasPrefix(root.standardizedFileURL.path),
              let data = try? Data(contentsOf: fileURL, options: .mappedIfSafe) else {
            let response = HTTPURLResponse(url: url, statusCode: 404, httpVersion: "HTTP/1.1", headerFields: nil)!
            urlSchemeTask.didReceive(response)
            urlSchemeTask.didFinish()
            return
        }

        // Support Range requests (used when loading large files).
        var status = 200
        var body = data
        var headers = [
            "Content-Type": mimeType(for: fileURL.pathExtension),
            "Access-Control-Allow-Origin": "*",
            "Accept-Ranges": "bytes",
        ]
        if let range = urlSchemeTask.request.value(forHTTPHeaderField: "Range"),
           range.hasPrefix("bytes=") {
            let parts = range.dropFirst(6).split(separator: "-", omittingEmptySubsequences: false)
            if parts.count == 2, let start = Int(parts[0]), start < data.count {
                let end = min(Int(parts[1]) ?? (data.count - 1), data.count - 1)
                if end >= start {
                    body = data.subdata(in: start..<(end + 1))
                    status = 206
                    headers["Content-Range"] = "bytes \(start)-\(end)/\(data.count)"
                }
            }
        }
        headers["Content-Length"] = String(body.count)

        let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: "HTTP/1.1", headerFields: headers)!
        urlSchemeTask.didReceive(response)
        urlSchemeTask.didReceive(body)
        urlSchemeTask.didFinish()
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {
        activeTasks.remove(ObjectIdentifier(urlSchemeTask))
    }
}
