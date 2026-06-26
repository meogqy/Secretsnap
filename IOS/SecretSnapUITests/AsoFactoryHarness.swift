import XCTest

/// ASO-Factory harness for SecretSnap.
///
/// Supports two screenshot phases driven by `capture_engine.sh`:
///   • `intro` — uninstall + fresh install → onboarding slides → paywall
///   • `vault` — reset + seeded vault + password unlock → in-app tabs
///
/// Endpoints
///   GET /ping
///   GET /relaunch?phase=intro|vault
///   GET /create-vault
///   GET /prepare-unlock
///   GET /unlock-vault
///   GET /nav-back
///   GET /frame?id=<identifier>
///   GET /list
final class AsoFactoryHarness {

    static func start(with app: XCUIApplication) {
        Self.app = app
        guard Self.server == nil else { return }
        let server = HTTPServer(port: 8765) { request in
            Self.handle(request: request)
        }
        do {
            try server.start()
            Self.server = server
        } catch {
            Self.server = nil
        }
    }

    static func stop() {
        Self.server?.stop()
        Self.server = nil
        onMain {
            Self.app?.terminate()
            Self.app = nil
        }
    }

    /// XCUIApplication APIs must run on the main thread; HTTP handlers run on a background queue.
    private static func onMain<T>(_ work: () -> T) -> T {
        if Thread.isMainThread {
            return work()
        }
        return DispatchQueue.main.sync(execute: work)
    }

    /// Bootstrap the app for a screenshot phase (mirrors LocalizationScreenshotUITests).
    @discardableResult
    static func relaunch(phase: String) -> XCUIApplication {
        Self.app?.terminate()

        let lang = resolvedLanguage()
        let app: XCUIApplication
        switch phase {
        case "intro":
            // Phase 1: brand-new install — show onboarding then paywall (no premium override).
            // disableTransferAutoStart: step 14 opens Private Transfer for a static screenshot;
            // receiverOnAppear would start MultipeerConnectivity and intermittently crash the app.
            app = UITestHelpers.launchApp(
                reset: true,
                skipOnboarding: false,
                seedVault: false,
                premium: false,
                fastPaywall: true,
                disableTransferAutoStart: true,
                language: lang
            )
        case "vault":
            // Phase 2: seeded vault with real media, premium unlocked, then password login.
            app = UITestHelpers.launchApp(
                reset: true,
                skipOnboarding: true,
                seedVault: true,
                seedFromData: true,
                premium: true,
                fastPaywall: true,
                disableTransferAutoStart: true,
                language: lang
            )
            UITestHelpers.unlockVault(app)
            UITestHelpers.waitForMainTabs(app)
            UITestHelpers.dismissBlockingSheets(app)
        case "unlock":
            // Relaunch to the unlock screen (vault already created in a prior intro session).
            app = UITestHelpers.launchApp(
                reset: false,
                skipOnboarding: true,
                seedVault: false,
                premium: false,
                fastPaywall: true,
                language: lang
            )
        default:
            app = UITestHelpers.launchApp(
                reset: true,
                skipOnboarding: true,
                seedVault: true,
                seedFromData: true,
                premium: true,
                disableTransferAutoStart: true,
                language: lang
            )
            UITestHelpers.unlockVault(app)
            UITestHelpers.waitForMainTabs(app)
            UITestHelpers.dismissBlockingSheets(app)
        }

        Self.app = app
        return app
    }

    private static var app: XCUIApplication?
    private static var server: HTTPServer?
    /// Set via `/relaunch?lang=` or `ASOFACTORY_LANGUAGE` at xcodebuild bootstrap.
    private static var captureLanguage: String?

    static func resolvedLanguage() -> String? {
        if let captureLanguage, !captureLanguage.isEmpty { return captureLanguage }
        let env = ProcessInfo.processInfo.environment["ASOFACTORY_LANGUAGE"] ?? ""
        return env.isEmpty ? nil : env
    }

    static func setCaptureLanguage(_ language: String?) {
        let trimmed = language?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        captureLanguage = trimmed.isEmpty ? nil : trimmed
    }

    private static func handle(request: HTTPRequest) -> HTTPResponse {
        switch (request.method, request.path) {
        case ("GET", "/ping"):
            return .ok(body: "ok")

        case ("GET", "/relaunch"):
            let query = request.queryItems
            guard let phase = query["phase"], !phase.isEmpty else {
                return .badRequest("missing ?phase=intro|vault")
            }
            if let lang = query["lang"], !lang.isEmpty {
                Self.setCaptureLanguage(lang)
            }
            _ = onMain { relaunch(phase: phase) }
            return .ok(body: "ok")

        case ("GET", "/list"):
            guard let app = Self.app else { return .notFound }
            let ids: [String] = onMain {
                var found: [String] = []
                for element in app.descendants(matching: .any).allElementsBoundByIndex {
                    let id = element.identifier
                    if !id.isEmpty { found.append(id) }
                }
                return found
            }
            let body = (try? JSONSerialization.data(withJSONObject: ids, options: []))
                ?? Data("[]".utf8)
            return .ok(body: String(data: body, encoding: .utf8) ?? "[]",
                       contentType: "application/json")

        case ("GET", "/tap-tab"):
            guard let app = Self.app else { return .notFound }
            let query = request.queryItems
            guard let slotStr = query["slot"], let slot = Int(slotStr) else {
                return .badRequest("missing ?slot=")
            }
            onMain {
                switch slot {
                case 0: UITestHelpers.openGalleryTab(app)
                case 1: UITestHelpers.openAlbumsTab(app)
                case 2: UITestHelpers.openSettingsTab(app)
                default: break
                }
            }
            if !(0...2).contains(slot) {
                return .badRequest("unknown slot \(slotStr)")
            }
            return .ok(body: "ok")

        case ("GET", "/nav-back"):
            guard let app = Self.app else { return .notFound }
            onMain { UITestHelpers.popNavigationIfPossible(app) }
            return .ok(body: "ok")

        case ("GET", "/dismiss-paywall"):
            guard let app = Self.app else { return .notFound }
            onMain { UITestHelpers.dismissPaywallIfNeeded(app) }
            return .ok(body: "ok")

        case ("GET", "/create-vault"):
            guard Self.app != nil else { return .notFound }
            onMain {
                guard let app = Self.app else { return }
                UITestHelpers.createVault(app)
                UITestHelpers.waitForMainTabs(app)
                UITestHelpers.dismissBlockingSheets(app)
            }
            return .ok(body: "ok")

        case ("GET", "/prepare-unlock"):
            guard Self.app != nil else { return .notFound }
            onMain {
                guard var app = Self.app else { return }
                let lang = Self.resolvedLanguage()
                if app.buttons["setup.create"].waitForExistence(timeout: 3) {
                    UITestHelpers.createVault(app)
                }
                app.terminate()
                app = UITestHelpers.launchApp(
                    reset: false,
                    skipOnboarding: true,
                    seedVault: false,
                    premium: false,
                    fastPaywall: true,
                    language: lang
                )
                Self.app = app
            }
            return .ok(body: "ok")

        case ("GET", "/open-album-travel"):
            guard Self.app != nil else { return .notFound }
            onMain {
                guard let app = Self.app else { return }
                let lang = Self.resolvedLanguage()
                let travel = UITestHelpers.travelAlbumName(for: lang)
                UITestHelpers.openAlbumDetail(app, albumName: travel)
            }
            return .ok(body: "ok")

        case ("GET", "/show-albums-list"):
            guard Self.app != nil else { return .notFound }
            onMain {
                guard let app = Self.app else { return }
                let lang = Self.resolvedLanguage()
                UITestHelpers.showAlbumsList(app, language: lang)
            }
            return .ok(body: "ok")

        case ("GET", "/open-settings-tab"):
            guard Self.app != nil else { return .notFound }
            onMain {
                guard let app = Self.app else { return }
                UITestHelpers.openSettingsHubForScreenshot(app)
            }
            return .ok(body: "ok")

        case ("GET", "/open-private-transfer"):
            guard Self.app != nil else { return .notFound }
            onMain {
                guard let app = Self.app else { return }
                UITestHelpers.openPrivateTransferScreen(app, selectFileCount: 0)
            }
            return .ok(body: "ok")

        case ("GET", "/open-content-validity"):
            guard Self.app != nil else { return .notFound }
            onMain {
                guard let app = Self.app else { return }
                UITestHelpers.openContentValiditySheet(app)
            }
            return .ok(body: "ok")

        case ("GET", "/open-albums-tab"):
            guard Self.app != nil else { return .notFound }
            onMain {
                guard let app = Self.app else { return }
                let lang = Self.resolvedLanguage()
                UITestHelpers.openAlbumsGrid(app, language: lang)
            }
            return .ok(body: "ok")

        case ("GET", "/open-intrusion"):
            guard Self.app != nil else { return .notFound }
            onMain {
                guard let app = Self.app else { return }
                UITestHelpers.beginPaywallFastDismiss()
                defer { UITestHelpers.endPaywallFastDismiss() }
                UITestHelpers.dismissAlbumCreateDialogIfNeeded(app)
                UITestHelpers.openSettingsTab(app)
                UITestHelpers.tapSettingsRow(app, identifier: "settings.row.intrusion")
                XCTAssertTrue(
                    UITestHelpers.waitForIntrusionSettingsPage(app, timeout: 12),
                    "Intrusion alert settings page missing"
                )
            }
            return .ok(body: "ok")

        case ("GET", "/ensure-seeded-state"):
            guard Self.app != nil else { return .notFound }
            onMain {
                guard let app = Self.app else { return }
                let lang = Self.resolvedLanguage()
                UITestHelpers.openGalleryTab(app)
                UITestHelpers.dismissBlockingSheets(app)
                UITestHelpers.waitForGalleryContent(app, timeout: 60)
                let names = UITestHelpers.seededAlbumNames(for: lang)
                UITestHelpers.openAlbumsTab(app)
                for name in [names.family, names.travel, names.video] {
                    XCTAssertTrue(
                        UITestHelpers.albumElement(app, name: name).waitForExistence(timeout: 4),
                        "Expected seeded album '\(name)'"
                    )
                }
                UITestHelpers.openGalleryTab(app)
                Self.app = app
            }
            return .ok(body: "ok")

        case ("GET", "/seed-import"):
            guard Self.app != nil else { return .notFound }
            onMain {
                let lang = Self.resolvedLanguage()
                UITestHelpers.resetAlbumCreateSession()

                // Warm path: keep vault from steps 1–7, enable Pro for album create/import.
                if let running = Self.app, UITestHelpers.isUnlockedMainApp(running) {
                    var app = running
                    UITestHelpers.seedMediaForASO(&app, language: lang)
                    Self.app = app
                    return
                }

                Self.app?.terminate()
                var app = UITestHelpers.launchApp(
                    reset: false,
                    skipOnboarding: true,
                    seedVault: false,
                    seedFromDataAfterUnlock: true,
                    premium: true,
                    fastPaywall: true,
                    disableTransferAutoStart: true,
                    language: lang
                )
                if app.buttons["setup.create"].waitForExistence(timeout: 5) {
                    UITestHelpers.createVault(app)
                } else {
                    UITestHelpers.unlockVault(app)
                }
                UITestHelpers.waitForMainTabs(app, timeout: 8)
                UITestHelpers.dismissBlockingSheets(app, assumePremium: true)
                UITestHelpers.waitForGalleryContent(app, timeout: 180)
                UITestHelpers.openGalleryTab(app)
                Self.app = app
            }
            return .ok(body: "ok")

        case ("GET", "/unlock-vault"):
            guard Self.app != nil else { return .notFound }
            onMain {
                guard let app = Self.app else { return }
                UITestHelpers.unlockVault(app)
                UITestHelpers.waitForMainTabs(app)
                UITestHelpers.dismissBlockingSheets(app)
            }
            return .ok(body: "ok")

        case ("GET", "/tap"):
            guard let app = Self.app else { return .notFound }
            let query = request.queryItems
            guard let id = query["id"], !id.isEmpty else {
                return .badRequest("missing ?id=")
            }
            let tapped = onMain { () -> Bool in
                let el = app.descendants(matching: .any)
                    .matching(NSPredicate(format: "identifier == %@", id))
                    .firstMatch
                guard el.waitForExistence(timeout: 5) else { return false }
                UITestHelpers.tap(el)
                return true
            }
            return tapped ? .ok(body: "ok") : .notFound

        case ("GET", "/frame"):
            guard let app = Self.app else { return .notFound }
            let query = request.queryItems
            guard let id = query["id"], !id.isEmpty else {
                return .badRequest("missing ?id=")
            }
            let frameJson: [String: Double]? = onMain {
                let el = app.descendants(matching: .any)
                    .matching(NSPredicate(format: "identifier == %@", id))
                    .firstMatch
                guard el.exists else { return nil }
                let frame = el.frame
                return [
                    "x": Double(frame.origin.x),
                    "y": Double(frame.origin.y),
                    "w": Double(frame.size.width),
                    "h": Double(frame.size.height),
                ]
            }
            guard let json = frameJson else { return .notFound }
            let data = (try? JSONSerialization.data(withJSONObject: json, options: []))
                ?? Data("{}".utf8)
            return .ok(body: String(data: data, encoding: .utf8) ?? "{}",
                       contentType: "application/json")

        default:
            return .notFound
        }
    }
}

final class AsoFactoryHarnessTests: XCTestCase {
    override func setUp() {
        super.setUp()
        continueAfterFailure = true
        let bootstrap = ProcessInfo.processInfo.environment["ASOFACTORY_BOOTSTRAP_PHASE"] ?? "intro"
        if let lang = ProcessInfo.processInfo.environment["ASOFACTORY_LANGUAGE"] {
            AsoFactoryHarness.setCaptureLanguage(lang)
        }
        let app = AsoFactoryHarness.relaunch(phase: bootstrap)
        AsoFactoryHarness.start(with: app)
    }

    override func tearDown() {
        AsoFactoryHarness.stop()
        super.tearDown()
    }

    func test_harnessIsUp() throws {
        // Pump the main run loop so HTTP handlers can dispatch XCUI work via onMain.
        RunLoop.main.run(until: Date().addingTimeInterval(900))
        XCTAssertTrue(true)
    }
}

private struct HTTPRequest {
    let method: String
    let path: String
    let queryItems: [String: String]
}

private enum HTTPResponse {
    case ok(body: String, contentType: String = "text/plain")
    case badRequest(String)
    case notFound

    func serialize() -> (Data, [(String, String)]) {
        let headers: [(String, String)]
        let body: String
        let status: String
        switch self {
        case let .ok(b, ct):
            status = "200 OK"
            body = b
            headers = [("Content-Type", ct), ("Content-Length", "\(b.utf8.count)")]
        case let .badRequest(msg):
            status = "400 Bad Request"
            body = msg
            headers = [("Content-Type", "text/plain"), ("Content-Length", "\(msg.utf8.count)")]
        case .notFound:
            status = "404 Not Found"
            body = "not found"
            headers = [("Content-Type", "text/plain"), ("Content-Length", "\(body.utf8.count)")]
        }
        let head = "HTTP/1.1 \(status)\r\n"
            + headers.map { "\($0.0): \($0.1)\r\n" }.joined()
            + "Connection: close\r\n\r\n"
        return (Data((head + body).utf8), headers)
    }
}

private final class HTTPServer {
    private let port: UInt16
    private let handler: (HTTPRequest) -> HTTPResponse
    private var socketFD: Int32 = -1
    private var sources: [DispatchSourceRead] = []
    private let queue = DispatchQueue(label: "asofactory.http")
    private let lock = NSLock()

    init(port: UInt16, handler: @escaping (HTTPRequest) -> HTTPResponse) {
        self.port = port
        self.handler = handler
    }

    func start() throws {
        let fd = socket(AF_INET, SOCK_STREAM, 0)
        guard fd >= 0 else { throw NSError(domain: "AsoFactoryHarness", code: 1) }
        var one: Int32 = 1
        setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &one, socklen_t(MemoryLayout<Int32>.size))
        var addr = sockaddr_in()
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port = UInt16(port).bigEndian
        addr.sin_addr.s_addr = inet_addr("127.0.0.1")
        addr.sin_zero = (0, 0, 0, 0, 0, 0, 0, 0)
        let bindResult = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        guard bindResult == 0 else { close(fd); throw NSError(domain: "AsoFactoryHarness", code: 2) }
        guard listen(fd, 8) == 0 else { close(fd); throw NSError(domain: "AsoFactoryHarness", code: 3) }
        socketFD = fd

        let source = DispatchSource.makeReadSource(fileDescriptor: fd, queue: queue)
        source.setEventHandler { [weak self] in self?.acceptOne() }
        source.resume()
        sources.append(source)
    }

    func stop() {
        lock.lock(); defer { lock.unlock() }
        for s in sources { s.cancel() }
        sources.removeAll()
        if socketFD >= 0 { close(socketFD); socketFD = -1 }
    }

    private func acceptOne() {
        var addr = sockaddr_in()
        var len = socklen_t(MemoryLayout<sockaddr_in>.size)
        let client = withUnsafeMutablePointer(to: &addr) { addrPtr in
            addrPtr.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockaddrPtr in
                accept(socketFD, sockaddrPtr, &len)
            }
        }
        guard client >= 0 else { return }
        DispatchQueue.global(qos: .userInitiated).async { [handler] in
            Self.serve(client: client, handler: handler)
        }
    }

    private static func serve(client: Int32, handler: (HTTPRequest) -> HTTPResponse) {
        var buffer = [UInt8](repeating: 0, count: 4096)
        let n = read(client, &buffer, buffer.count)
        guard n > 0 else { close(client); return }
        let raw = String(bytes: buffer.prefix(n), encoding: .utf8) ?? ""
        let firstLine = raw.split(separator: "\r\n", maxSplits: 1).first.map(String.init) ?? ""
        let parts = firstLine.split(separator: " ")
        guard parts.count >= 2 else { close(client); return }
        let method = String(parts[0])
        let target = String(parts[1])
        var path = target
        var query: [String: String] = [:]
        if let q = path.firstIndex(of: "?") {
            let qs = String(path[path.index(after: q)...])
            path = String(path[..<q])
            for pair in qs.split(separator: "&") {
                let kv = pair.split(separator: "=", maxSplits: 1)
                if kv.count == 2 {
                    query[String(kv[0])] =
                        String(kv[1]).removingPercentEncoding ?? String(kv[1])
                }
            }
        }
        let resp = handler(HTTPRequest(method: method, path: path, queryItems: query))
        let (data, _) = resp.serialize()
        _ = data.withUnsafeBytes { ptr in
            write(client, ptr.baseAddress, data.count)
        }
        close(client)
    }
}
