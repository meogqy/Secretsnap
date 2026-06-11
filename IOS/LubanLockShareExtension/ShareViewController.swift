import UIKit
import UniformTypeIdentifiers

class ShareViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        handleSharedItems()
    }

    private func handleSharedItems() {
        guard let extensionItem = extensionContext?.inputItems.first as? NSExtensionItem else {
            finish()
            return
        }

        let defaults = UserDefaults(suiteName: "group.com.lubanlock.app")
        var pendingURLs: [String] = defaults?.stringArray(forKey: "pendingShareImports") ?? []
        let group = DispatchGroup()

        for provider in extensionItem.attachments ?? [] {
            for type in [UTType.image.identifier, UTType.movie.identifier, UTType.data.identifier] {
                guard provider.hasItemConformingToTypeIdentifier(type) else { continue }
                group.enter()
                provider.loadItem(forTypeIdentifier: type, options: nil) { item, _ in
                    defer { group.leave() }
                    if let url = item as? URL {
                        pendingURLs.append(url.absoluteString)
                    } else if let data = item as? Data {
                        let temp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                        try? data.write(to: temp)
                        pendingURLs.append(temp.absoluteString)
                    }
                }
            }
        }

        group.notify(queue: .main) {
            defaults?.set(pendingURLs, forKey: "pendingShareImports")
            defaults?.set(true, forKey: "hasPendingShareImports")
            self.finish()
        }
    }

    private func finish() {
        extensionContext?.completeRequest(returningItems: nil)
    }
}
