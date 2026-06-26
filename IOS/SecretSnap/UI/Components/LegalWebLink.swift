import SafariServices
import SwiftUI

/// Opens a localized legal / support page in an in-app Safari view.
/// Resolves the URL when tapped so system language changes are picked up automatically.
struct LegalWebLink: View {
    let title: String
    let page: WebURLProvider.Page

    @State private var presentedPage: WebURLProvider.Page?

    var body: some View {
        Button(title) {
            presentedPage = page
        }
        .sheet(item: $presentedPage) { page in
            SafariView(url: WebURLProvider.url(for: page))
                .ignoresSafeArea()
        }
    }
}

// MARK: - Safari

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
