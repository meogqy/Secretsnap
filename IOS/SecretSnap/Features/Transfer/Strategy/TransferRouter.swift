import Foundation

@MainActor
final class TransferRouter {
    enum RouteDecision: Equatable {
        case useNative(PeerDescriptor)
        case keepDiscovering
    }

    let nativeDiscoveryTimeout: Duration = .seconds(8)

    private let native: NativeTransferStrategy

    init(native: NativeTransferStrategy) {
        self.native = native
    }

    var nativeStrategy: NativeTransferStrategy { native }

    func routeForSender(
        discoveredPeers: [PeerDescriptor],
        selectedPeerID: String? = nil
    ) -> RouteDecision {
        if let selectedPeerID,
           let peer = discoveredPeers.first(where: { $0.id == selectedPeerID }) {
            return route(to: peer)
        }

        if discoveredPeers.count == 1 {
            return .useNative(discoveredPeers[0])
        }

        return .keepDiscovering
    }

    func route(to peer: PeerDescriptor) -> RouteDecision {
        if native.isAvailable {
            return .useNative(peer)
        }
        return .keepDiscovering
    }
}
