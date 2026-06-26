import Foundation

@MainActor
protocol TransferTransportDelegate: AnyObject {
    func transport(_ transport: TransferTransport, didDiscover peer: PeerDescriptor)
    func transport(
        _ transport: TransferTransport,
        didReceiveInvitationFrom peer: PeerDescriptor,
        respond: @escaping (Bool) -> Void
    )
    func transportDidConnect(_ transport: TransferTransport, peer: PeerDescriptor, sessionInfo: TransferSessionInfo)
    func transport(_ transport: TransferTransport, didReceive data: Data)
    func transportDidDisconnect(_ transport: TransferTransport, error: Error?)
}

@MainActor
protocol TransferTransport: AnyObject {
    var delegate: TransferTransportDelegate? { get set }
    var capabilities: TransferCapabilities { get }
    var mode: TransferMode { get }

    func start(role: TransferRole, context: TransferStartContext) async throws
    func send(_ data: Data) throws
    func disconnect()
}
