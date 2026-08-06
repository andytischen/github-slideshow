import SwiftUI
import WebKit

private func htmlEscaped(_ text: String) -> String {
    text.replacingOccurrences(of: "&", with: "&amp;")
        .replacingOccurrences(of: "<", with: "&lt;")
        .replacingOccurrences(of: ">", with: "&gt;")
        .replacingOccurrences(of: "\"", with: "&quot;")
        .replacingOccurrences(of: "'", with: "&#39;")
}

private func errorPageHTML(title: String, message: String) -> String {
    """
    <html>
    <body style="background:#1a1a2e;color:#e94560;font-family:system-ui;padding:3rem;">
    <h1>\(htmlEscaped(title))</h1>
    <p>\(htmlEscaped(message))</p>
    </body>
    </html>
    """
}

struct PresentationWebView: NSViewRepresentable {
    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        webView.navigationDelegate = context.coordinator
        webView.underPageBackgroundColor = .black

        #if DEBUG
        if #available(macOS 13.3, *) {
            webView.isInspectable = true
        }
        #endif

        guard let presentationURL = Bundle.main.url(
            forResource: "index",
            withExtension: "html",
            subdirectory: "Presentation"
        ) else {
            loadError(in: webView, message: "Could not find Presentation/index.html in the app bundle. Run setup.sh first.")
            return webView
        }

        webView.loadFileURL(
            presentationURL,
            allowingReadAccessTo: presentationURL.deletingLastPathComponent()
        )
        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    private func loadError(in webView: WKWebView, message: String) {
        webView.loadHTMLString(errorPageHTML(title: "Presentation Not Found", message: message), baseURL: nil)
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            NSLog("Navigation failed: %@", error.localizedDescription)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            NSLog("Provisional navigation failed: %@", error.localizedDescription)
            webView.loadHTMLString(
                errorPageHTML(title: "Load Error", message: error.localizedDescription),
                baseURL: nil
            )
        }
    }
}
