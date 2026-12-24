import AVFoundation
import UIKit
import WebKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ app: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        try? AVAudioSession.sharedInstance().setCategory(.playback)
        app.isIdleTimerDisabled = true
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = GameController()
        window?.makeKeyAndVisible()
        return true
    }
}

/// Serves the bundled www folder under k77://game, so it plays offline and keeps its saved game.
final class Files: NSObject, WKURLSchemeHandler {
    private let root = Bundle.main.bundleURL.appendingPathComponent("www")
    private let types = ["html": "text/html", "js": "text/javascript", "css": "text/css", "json": "application/json", "webmanifest": "application/json",
                         "webp": "image/webp", "png": "image/png", "jpg": "image/jpeg", "mp3": "audio/mpeg", "woff2": "font/woff2", "txt": "text/plain"]
    func webView(_ w: WKWebView, start task: WKURLSchemeTask) {
        let url = task.request.url!
        let path = url.path.isEmpty || url.path == "/" ? "/index.html" : url.path
        let data = try? Data(contentsOf: root.appendingPathComponent(path))
        let type = types[(path as NSString).pathExtension] ?? "application/octet-stream"
        let head = ["Content-Type": type, "Content-Length": "\(data?.count ?? 0)"]
        task.didReceive(HTTPURLResponse(url: url, statusCode: data == nil ? 404 : 200, httpVersion: "HTTP/1.1", headerFields: head)!)
        task.didReceive(data ?? Data())
        task.didFinish()
    }
    func webView(_ w: WKWebView, stop task: WKURLSchemeTask) {}
}

final class GameController: UIViewController, WKNavigationDelegate {
    private var web: WKWebView!
    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    override func loadView() {
        let c = WKWebViewConfiguration()
        c.setURLSchemeHandler(Files(), forURLScheme: "k77")
        c.allowsInlineMediaPlayback = true
        c.mediaTypesRequiringUserActionForPlayback = []
        web = WKWebView(frame: .zero, configuration: c)
        web.navigationDelegate = self
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 5 / 255, green: 7 / 255, blue: 12 / 255, alpha: 1)
        web.scrollView.isScrollEnabled = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        view = web
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        web.load(URLRequest(url: URL(string: "k77://game/index.html")!))
    }
    func webView(_ w: WKWebView, decidePolicyFor a: WKNavigationAction, decisionHandler d: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let u = a.request.url, u.scheme == "https" else { return d(.allow) }
        UIApplication.shared.open(u)
        d(.cancel)
    }
    // Out of memory: reload, the game offers "continue".
    func webViewWebContentProcessDidTerminate(_ w: WKWebView) { w.reload() }
}
