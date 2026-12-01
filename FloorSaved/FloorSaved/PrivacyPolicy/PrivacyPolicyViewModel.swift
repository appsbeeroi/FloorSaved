import SwiftUI
import WebKit

@Observable
final class PrivacyPolicyViewModel: NSObject, WKNavigationDelegate {
    private(set) var progress: Double = 0
    private(set) var isLoading = true
    private(set) var canGoBack = false
    private(set) var canGoForward = false
    private(set) var host = "google.com"
    private(set) var failureMessage: String?

    let title = "Privacy Policy"
    let webView: WKWebView

    private let address = URL(string: "https://oplretionse.com/privacy/policy")
    @ObservationIgnored private var observations: [NSKeyValueObservation] = []

    override init() {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        webView = WKWebView(frame: .zero, configuration: configuration)
        super.init()
        webView.navigationDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.showsVerticalScrollIndicator = false
        webView.scrollView.showsHorizontalScrollIndicator = false
        webView.allowsBackForwardNavigationGestures = true
        observe()
    }

    var showsProgress: Bool {
        isLoading && failureMessage == nil
    }

    func load() {
        guard webView.url == nil, let address else { return }
        webView.load(URLRequest(url: address))
    }

    func goBack() {
        webView.goBack()
    }

    func goForward() {
        webView.goForward()
    }

    func reload() {
        failureMessage = nil
        if webView.url == nil, let address {
            webView.load(URLRequest(url: address))
        } else {
            webView.reload()
        }
    }

    private func observe() {
        observations = [
            webView.observe(\.estimatedProgress, options: [.new]) { [weak self] _, _ in
                MainActor.assumeIsolated { self?.syncState() }
            },
            webView.observe(\.isLoading, options: [.new]) { [weak self] _, _ in
                MainActor.assumeIsolated { self?.syncState() }
            },
            webView.observe(\.canGoBack, options: [.new]) { [weak self] _, _ in
                MainActor.assumeIsolated { self?.syncState() }
            },
            webView.observe(\.canGoForward, options: [.new]) { [weak self] _, _ in
                MainActor.assumeIsolated { self?.syncState() }
            },
            webView.observe(\.url, options: [.new]) { [weak self] _, _ in
                MainActor.assumeIsolated { self?.syncState() }
            }
        ]
    }

    private func syncState() {
        withAnimation(.easeOut(duration: 0.2)) {
            progress = webView.estimatedProgress
            isLoading = webView.isLoading
        }
        canGoBack = webView.canGoBack
        canGoForward = webView.canGoForward
        if let value = webView.url?.host() {
            host = value.replacingOccurrences(of: "www.", with: "")
        }
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        failureMessage = nil
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        fail(with: error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        fail(with: error)
    }

    private func fail(with error: Error) {
        let code = (error as NSError).code
        guard code != NSURLErrorCancelled else { return }
        withAnimation(.easeInOut(duration: 0.25)) {
            failureMessage = code == NSURLErrorNotConnectedToInternet
                ? "You are offline. Check the connection and try again."
                : "The page did not open. Try again in a moment."
        }
    }
}
