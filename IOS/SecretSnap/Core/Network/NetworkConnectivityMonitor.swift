import Foundation
import Network

/// Lightweight reachability signal for skipping redundant network work when offline.
@MainActor
final class NetworkConnectivityMonitor: ObservableObject {
    static let shared = NetworkConnectivityMonitor()

    private(set) var isConnected = true
    var onBecameConnected: (() -> Void)?

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.secretsnap.network-monitor")
    private var wasConnected = true

    private init() {
        let initialPath = monitor.currentPath
        isConnected = initialPath.status == .satisfied
        wasConnected = isConnected

        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                guard let self else { return }
                let connected = path.status == .satisfied
                if connected, !self.wasConnected {
                    self.onBecameConnected?()
                }
                self.wasConnected = connected
                self.isConnected = connected
            }
        }
        monitor.start(queue: queue)
    }
}

private extension Error {
    var isOfflineConnectionError: Bool {
        let nsError = self as NSError
        if nsError.domain == NSURLErrorDomain {
            switch nsError.code {
            case NSURLErrorNotConnectedToInternet,
                 NSURLErrorNetworkConnectionLost,
                 NSURLErrorDataNotAllowed,
                 NSURLErrorInternationalRoamingOff:
                return true
            default:
                break
            }
        }
        return localizedDescription.localizedCaseInsensitiveContains("offline")
    }
}

extension UserSubscriptionManager {
    static func isOfflineError(_ error: Error) -> Bool {
        error.isOfflineConnectionError
    }
}
