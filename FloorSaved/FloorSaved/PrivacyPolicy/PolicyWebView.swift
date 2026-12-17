import SwiftUI
import WebKit
import UIKit

@Observable
final class BayGlass {
    private(set) var settled = false
    private(set) var failed = false
    private(set) var canRetreat = false

    var onClose: (() -> Void)?
    @ObservationIgnored private(set) var surface: WKWebView?
    @ObservationIgnored private var guide: BayGuide?
    @ObservationIgnored private var watcher: NSKeyValueObservation?
    @ObservationIgnored private let backdrop: UIColor
    @ObservationIgnored private var home: URL?
    @ObservationIgnored private var pending: URL?

    init(backdrop: UIColor = .black) {
        self.backdrop = backdrop
    }

    func prime() -> WKWebView {
        if let surface { return surface }
        let setup = WKWebViewConfiguration()
        setup.preferences.javaScriptCanOpenWindowsAutomatically = true
        setup.defaultWebpagePreferences.allowsContentJavaScript = true
        let view = WKWebView(frame: .zero, configuration: setup)
        view.isOpaque = false
        view.backgroundColor = backdrop
        view.scrollView.backgroundColor = backdrop
        view.allowsBackForwardNavigationGestures = true
        let guide = BayGuide(glass: self)
        self.guide = guide
        view.navigationDelegate = guide
        view.uiDelegate = guide
        watcher = view.observe(\.canGoBack, options: [.new]) { [weak self] view, _ in
            let allowed = view.canGoBack
            Task { @MainActor in
                self?.canRetreat = allowed
            }
        }
        surface = view
        if let pending {
            view.load(URLRequest(url: pending))
        }
        return view
    }

    func open(_ page: URL) {
        home = page
        pending = page
        settled = false
        failed = false
        surface?.load(URLRequest(url: page))
    }

    func reopen() {
        guard let home else { return }
        open(home)
    }

    func retreat() {
        guard surface?.canGoBack == true else { return }
        surface?.goBack()
    }

    func shut() {
        onClose?()
    }

    func noteStart() {
        settled = false
        failed = false
    }

    func noteFinish() {
        settled = true
        failed = false
        canRetreat = surface?.canGoBack ?? false
    }

    func noteFail() {
        failed = true
        settled = false
    }
}

final class BayGuide: NSObject, WKNavigationDelegate, WKUIDelegate {
    private weak var glass: BayGlass?

    init(glass: BayGlass) {
        self.glass = glass
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping @MainActor @Sendable (WKNavigationActionPolicy) -> Void) {
        if let page = navigationAction.request.url {
            let host = page.host?.lowercased() ?? ""
            if host == "localhost" || page.path == "/close" {
                decisionHandler(.cancel)
                Task { @MainActor in
                    self.glass?.shut()
                }
                return
            }
            let scheme = page.scheme?.lowercased() ?? ""
            if scheme != "http" && scheme != "https" && scheme != "about" {
                decisionHandler(.cancel)
                UIApplication.shared.open(page)
                return
            }
        }
        if navigationAction.targetFrame == nil {
            decisionHandler(.cancel)
            webView.load(navigationAction.request)
            return
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        Task { @MainActor in
            self.glass?.noteStart()
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        Task { @MainActor in
            self.glass?.noteFinish()
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        note(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        note(error)
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping @MainActor @Sendable () -> Void) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        UIApplication.topLeaf()?.present(alert, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping @MainActor @Sendable (Bool) -> Void) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) })
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
        UIApplication.topLeaf()?.present(alert, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping @MainActor @Sendable (String?) -> Void) {
        let alert = UIAlertController(title: nil, message: prompt, preferredStyle: .alert)
        alert.addTextField { $0.text = defaultText }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(nil) })
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(alert.textFields?.first?.text) })
        UIApplication.topLeaf()?.present(alert, animated: true)
    }

    private func note(_ error: Error) {
        if (error as NSError).code == NSURLErrorCancelled { return }
        Task { @MainActor in
            self.glass?.noteFail()
        }
    }
}

struct BayPane: UIViewRepresentable {
    var glass: BayGlass

    func makeUIView(context: Context) -> WKWebView {
        glass.prime()
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct BayReader: View {
    @Bindable var glass: BayGlass

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                barButton("chevron.backward", enabled: glass.canRetreat) {
                    glass.retreat()
                }
                Spacer()
                barButton("house", enabled: true) {
                    glass.reopen()
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, -8)
            .padding(.bottom, 6)
            .background(Color.black.ignoresSafeArea(edges: .top))
            ZStack {
                BayPane(glass: glass)
                    .ignoresSafeArea(edges: .bottom)
                if !glass.settled && !glass.failed {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                        .controlSize(.large)
                }
            }
        }
        .background(Color.black.ignoresSafeArea())
        .statusBarHidden(true)
    }

    private func barButton(_ name: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: name)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(Circle().fill(Color(white: 0.17)))
                .overlay(Circle().strokeBorder(Color.white.opacity(0.12), lineWidth: 1))
        }
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
    }
}

extension UIApplication {
    static func topLeaf() -> UIViewController? {
        let scene = shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
            ?? shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        var leaf = scene?.windows.first { $0.isKeyWindow }?.rootViewController
        while let next = leaf?.presentedViewController {
            leaf = next
        }
        return leaf
    }
}
