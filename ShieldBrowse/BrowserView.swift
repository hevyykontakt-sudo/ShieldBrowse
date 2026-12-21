import SwiftUI
import WebKit

struct BrowserView: View {
    @StateObject private var vm = BrowserViewModel()
    @FocusState private var isAddressFocused: Bool
    @State private var showBookmarks: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            addressBar

            if vm.isLoading {
                ProgressView(value: vm.estimatedProgress)
                    .progressViewStyle(.linear)
                    .tint(.green)
            }

            ZStack(alignment: .bottom) {
                WebViewContainer(webView: vm.webView)
                    .ignoresSafeArea(.container, edges: [])

                if let toast = vm.statusToast {
                    Text(toast)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                        .shadow(radius: 4)
                        .padding(.bottom, 12)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }

            bottomBar
        }
        .sheet(isPresented: $showBookmarks) {
            NavigationStack {
                List(vm.bookmarks) { item in
                    Button {
                        vm.load(urlString: item.urlString)
                        showBookmarks = false
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: item.icon)
                                .foregroundStyle(item.color)
                                .frame(width: 28)
                            VStack(alignment: .leading) {
                                Text(item.title)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Text(item.urlString)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .navigationTitle("Zakładki")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Zamknij") { showBookmarks = false }
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }

    private var addressBar: some View {
        HStack(spacing: 8) {
            Button {
                vm.toggleShield()
            } label: {
                Image(systemName: vm.isShieldEnabled ? "checkmark.shield.fill" : "shield.slash")
                    .font(.title3)
                    .foregroundStyle(vm.isShieldEnabled ? .green : .secondary)
            }

            TextField("Wpisz adres lub szukaj...", text: $vm.urlText)
                .textFieldStyle(.plain)
                .keyboardType(.URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.go)
                .focused($isAddressFocused)
                .onSubmit {
                    vm.load(urlString: vm.urlText)
                    isAddressFocused = false
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            Button {
                if vm.isLoading {
                    vm.webView.stopLoading()
                } else {
                    vm.webView.reload()
                }
            } label: {
                Image(systemName: vm.isLoading ? "xmark" : "arrow.clockwise")
                    .font(.body.weight(.medium))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.bar)
    }

    private var bottomBar: some View {
        HStack {
            Button { vm.webView.goBack() } label: {
                Image(systemName: "chevron.left")
            }
            .disabled(!vm.canGoBack)

            Spacer()

            Button { vm.webView.goForward() } label: {
                Image(systemName: "chevron.right")
            }
            .disabled(!vm.canGoForward)

            Spacer()

            Button { vm.load(urlString: "https://m.youtube.com") } label: {
                Image(systemName: "play.rectangle.fill")
                    .foregroundStyle(.red)
            }

            Spacer()

            Button { showBookmarks = true } label: {
                Image(systemName: "book")
            }

            Spacer()

            Button { vm.clearBrowsingData() } label: {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.orange)
            }
        }
        .font(.title3)
        .padding(.horizontal, 24)
        .padding(.vertical, 10)
        .background(.bar)
    }
}

private struct WebViewContainer: UIViewRepresentable {
    let webView: WKWebView

    func makeUIView(context: Context) -> WKWebView {
        webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
