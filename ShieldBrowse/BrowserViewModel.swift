import Foundation
import WebKit
import SwiftUI

struct QuickBookmark: Identifiable {
    let id = UUID()
    let title: String
    let urlString: String
    let icon: String
    let color: Color
}

@MainActor
final class BrowserViewModel: NSObject, ObservableObject {
    @Published var urlText: String = "https://m.youtube.com"
    @Published var canGoBack: Bool = false
    @Published var canGoForward: Bool = false
    @Published var isLoading: Bool = false
    @Published var estimatedProgress: Double = 0
    @Published var isShieldEnabled: Bool = true
    @Published var statusToast: String?

    let webView: WKWebView
    private var compiledRuleList: WKContentRuleList?
    private var observations: [NSKeyValueObservation] = []

    let bookmarks: [QuickBookmark] = [
        QuickBookmark(title: "YouTube", urlString: "https://m.youtube.com", icon: "play.rectangle.fill", color: .red),
        QuickBookmark(title: "DuckDuckGo", urlString: "https://duckduckgo.com", icon: "magnifyingglass", color: .orange),
        QuickBookmark(title: "Google", urlString: "https://www.google.com", icon: "globe", color: .blue),
        QuickBookmark(title: "Wikipedia", urlString: "https://pl.wikipedia.org", icon: "book.fill", color: .gray)
    ]

    override init() {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.allowsPictureInPictureMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        self.webView = WKWebView(frame: .zero, configuration: config)
        super.init()

        self.webView.navigationDelegate = self
        self.webView.allowsBackForwardNavigationGestures = true
        setupObservers()
        compileAndApplyBlocker()
        load(urlString: urlText)
    }

    private func setupObservers() {
        observations.append(
            webView.observe(\.canGoBack, options: [.new]) { [weak self] wv, _ in
                Task { @MainActor in self?.canGoBack = wv.canGoBack }
            }
        )
        observations.append(
            webView.observe(\.canGoForward, options: [.new]) { [weak self] wv, _ in
                Task { @MainActor in self?.canGoForward = wv.canGoForward }
            }
        )
        observations.append(
            webView.observe(\.isLoading, options: [.new]) { [weak self] wv, _ in
                Task { @MainActor in self?.isLoading = wv.isLoading }
            }
        )
        observations.append(
            webView.observe(\.estimatedProgress, options: [.new]) { [weak self] wv, _ in
                Task { @MainActor in self?.estimatedProgress = wv.estimatedProgress }
            }
        )
        observations.append(
            webView.observe(\.url, options: [.new]) { [weak self] wv, _ in
                Task { @MainActor in
                    if let current = wv.url?.absoluteString {
                        self?.urlText = current
                    }
                }
            }
        )
    }

    private func compileAndApplyBlocker() {
        WKContentRuleListStore.default().compileContentRuleList(
            forIdentifier: ContentBlockerRules.ruleIdentifier,
            encodedContentRuleList: ContentBlockerRules.jsonRules
        ) { [weak self] ruleList, _ in
            Task { @MainActor in
                guard let self, let ruleList else { return }
                self.compiledRuleList = ruleList
                if self.isShieldEnabled {
                    self.webView.configuration.userContentController.add(ruleList)
                }
            }
        }
    }

    func toggleShield() {
        isShieldEnabled.toggle()
        let controller = webView.configuration.userContentController
        controller.removeAllContentRuleLists()
        if isShieldEnabled, let ruleList = compiledRuleList {
            controller.add(ruleList)
        }
        webView.reload()
        showToast(isShieldEnabled ? "Tarcza reklam i trackerów: WŁĄCZONA" : "Tarcza: WYŁĄCZONA")
    }

    func load(urlString: String) {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let finalURL: URL?
        if trimmed.contains(".") && !trimmed.contains(" ") {
            if trimmed.lowercased().hasPrefix("http://") || trimmed.lowercased().hasPrefix("https://") {
                finalURL = URL(string: trimmed)
            } else {
                finalURL = URL(string: "https://\(trimmed)")
            }
        } else {
            let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? trimmed
            finalURL = URL(string: "https://duckduckgo.com/?q=\(encoded)")
        }

        if let url = finalURL {
            webView.load(URLRequest(url: url))
        }
    }

    func clearBrowsingData() {
        let types = WKWebsiteDataStore.allWebsiteDataTypes()
        WKWebsiteDataStore.default().removeData(ofTypes: types, modifiedSince: .distantPast) { [weak self] in
            Task { @MainActor in
                self?.showToast("Wyczyszczono ciasteczka i pamięć podręczną")
                self?.webView.reload()
            }
        }
    }

    private func showToast(_ text: String) {
        statusToast = text
        Task {
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            if statusToast == text {
                statusToast = nil
            }
        }
    }
}

extension BrowserViewModel: WKNavigationDelegate {}
