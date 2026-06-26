import XCTest

enum UITestHelpers {
    private static let asoAlbumNameTable: [String: (family: String, travel: String, video: String)] = [
        "en":      ("Family", "Travel", "Video"),
        "zh-Hans":  ("家人", "旅行", "视频"),
        "zh-Hant":  ("家人", "旅行", "視頻"),
        "ja":      ("ファミリー", "旅行", "ビデオ"),
        "ko":      ("가족", "여행", "비디오"),
        "de":      ("Familie", "Reisen", "Video"),
        "fr":      ("Famille", "Voyage", "Vidéo"),
        "es":      ("Familia", "Viaje", "Vídeo"),
        "pt":      ("Família", "Viagem", "Vídeo"),
        "it":      ("Famiglia", "Viaggio", "Video"),
        "ru":      ("Семья", "Путешествия", "Видео"),
        "vi":      ("Gia đình", "Du lịch", "Video"),
        "th":      ("ครอบครัว", "ท่องเที่ยว", "วิดีโอ"),
        "hi":      ("परिवार", "यात्रा", "वीडियो"),
        "bn":      ("পরিবার", "ভ্রমণ", "ভিডিও"),
        "pa":      ("ਪਰਿਵਾਰ", "ਯਾਤਰਾ", "ਵੀਡੀਓ"),
        "mr":      ("कुटुंब", "प्रवास", "व्हिडिओ"),
        "ml":      ("കുടുംബം", "യാത്ര", "വീഡിയോ"),
        "ta":      ("குடும்பம்", "பயணம்", "வீடியோ"),
        "te":      ("కుటుంబం", "ప్రయాణం", "వీడియో"),
        "kn":      ("ಕುಟುಂಬ", "ಪ್ರವಾಸ", "ವೀಡಿಯೋ"),
        "gu":      ("પરિવાર", "પ્રવાસ", "વીડિયો"),
        "or":      ("ପରିବାର", "ଭ୍ରମଣ", "ଭିଡ଼ିଓ"),
        "pl":      ("Rodzina", "Podróż", "Wideo"),
        "nl":      ("Familie", "Reizen", "Video"),
        "cs":      ("Rodina", "Cestování", "Video"),
        "hr":      ("Obitelj", "Putovanje", "Video"),
        "ro":      ("Familie", "Călătorie", "Video"),
        "sv":      ("Familj", "Resa", "Video"),
        "sk":      ("Rodina", "Cestovanie", "Video"),
        "sl":      ("Družina", "Potovanje", "Video"),
        "uk":      ("Сім'я", "Подорож", "Відео"),
        "el":      ("Οικογένεια", "Ταξίδι", "Βίντεο"),
        "hu":      ("Család", "Utazás", "Videó"),
        "da":      ("Familie", "Reise", "Video"),
        "fi":      ("Perhe", "Matka", "Video"),
        "nb":      ("Familie", "Reise", "Video"),
        "ca":      ("Família", "Viatge", "Vídeo"),
        "tr":      ("Aile", "Seyahat", "Video"),
        "ms":      ("Keluarga", "Perjalanan", "Video"),
        "id":      ("Keluarga", "Perjalanan", "Video"),
    ]

    private static func normalizedASOLocale(_ language: String?) -> String {
        guard let language, !language.isEmpty else { return "en" }
        if language.hasPrefix("zh-Hans") { return "zh-Hans" }
        if language.hasPrefix("zh-Hant") { return "zh-Hant" }
        if let dash = language.firstIndex(of: "-") {
            return String(language[..<dash])
        }
        return language
    }

    static func seededAlbumNames(for language: String?) -> (family: String, travel: String, video: String) {
        asoAlbumNames(for: language)
    }

    private static func asoAlbumNames(for language: String?) -> (family: String, travel: String, video: String) {
        asoAlbumNameTable[normalizedASOLocale(language)] ?? asoAlbumNameTable["en"]!
    }

    static let defaultPassword = "TestPass1234"

    @discardableResult
    static func launchApp(
        reset: Bool = true,
        skipOnboarding: Bool = false,
        seedVault: Bool = false,
        seedFromData: Bool = false,
        seedFromDataAfterUnlock: Bool = false,
        seedMediaUIImport: Bool = false,
        premium: Bool = false,
        fastPaywall: Bool = true,
        seedVideo: Bool = false,
        seedAudio: Bool = false,
        showRestorePassword: Bool = false,
        showForgotPassword: Bool = false,
        showWhatsNew: Bool = false,
        seedRecovery: Bool = false,
        disableTransferAutoStart: Bool = false,
        pendingShareImports: Bool = false,
        language: String? = nil
    ) -> XCUIApplication {
        let app = XCUIApplication()
        var args = ["-UITesting"]
        if reset { args.append("-UITestResetState") }
        if skipOnboarding { args.append("-UITestSkipOnboarding") }
        if seedVault { args.append("-UITestSeedVault") }
        if fastPaywall { args.append("-UITestFastPaywall") }
        if premium { args.append("-UITestPremium") }
        if seedVideo { args.append("-UITestSeedVideo") }
        if seedAudio { args.append("-UITestSeedAudio") }
        if seedFromData { args.append("-UITestSeedFromData") }
        if seedFromDataAfterUnlock { args.append("-UITestSeedFromDataAfterUnlock") }
        if seedMediaUIImport { args.append("-UITestSeedMediaUIImport") }
        if showRestorePassword { args.append("-UITestShowRestorePassword") }
        if showForgotPassword { args.append("-UITestShowForgotPassword") }
        if showWhatsNew { args.append("-UITestShowWhatsNew") }
        if seedRecovery { args.append("-UITestSeedRecovery") }
        if disableTransferAutoStart { args.append("-UITestDisableTransferAutoStart") }
        if pendingShareImports { args.append("-UITestPendingShareImports") }
        app.launchArguments = args

        var env: [String: String] = ["UITEST_PASSWORD": defaultPassword]
        if let language {
            // Force the runner + app to a specific locale (BCP-47, hyphens preserved).
            env["-AppleLanguages"] = appleLanguagesEnvValue(for: language)
            env["-AppleLocale"] = language
        }
        app.launchEnvironment = env
        app.launch()
        return app
    }

    private static func appleLanguagesEnvValue(for language: String) -> String {
        // Plist-style NSArray literal: ( "zh-Hans" ) or ( en )
        if language.contains("-") {
            return "(\"\(language)\")"
        }
        return "(\(language))"
    }

    static func tap(_ element: XCUIElement, timeout: TimeInterval = 5, file: StaticString = #file, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: timeout), "Missing \(element)", file: file, line: line)
        if element.identifier.hasPrefix("album.card.") {
            tapAlbumCard(element)
            return
        }
        if element.isHittable {
            element.tap()
        } else {
            element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
    }

    static func type(into field: XCUIElement, text: String, file: StaticString = #file, line: UInt = #line) {
        XCTAssertTrue(field.waitForExistence(timeout: 5), "Missing text field", file: file, line: line)
        field.tap()
        if let current = field.value as? String, !current.isEmpty {
            clearText(on: field)
        }
        field.typeText(text)
    }

    private static func clearText(on field: XCUIElement) {
        guard let stringValue = field.value as? String, !stringValue.isEmpty else { return }
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        field.typeText(deleteString)
    }

    /// When true, paywall dismiss uses a short probe (premium / warm seed paths).
    private static var paywallFastDismiss = false

    static func beginPaywallFastDismiss() {
        paywallFastDismiss = true
    }

    static func endPaywallFastDismiss() {
        paywallFastDismiss = false
    }

    static func dismissPaywallIfNeeded(_ app: XCUIApplication, fast: Bool? = nil) {
        let useFast = fast ?? paywallFastDismiss
        let close = app.buttons["paywall.close"]
        let probeTimeout: TimeInterval = useFast ? 0.3 : 6
        guard close.waitForExistence(timeout: probeTimeout) else { return }
        tap(close)
        // Poll until the close button is gone so screenshots reflect the underlying screen.
        let maxWait: TimeInterval = useFast ? 1.0 : 3.0
        let poll: TimeInterval = useFast ? 0.2 : 1.0
        let deadline = Date().addingTimeInterval(maxWait)
        while close.exists && Date() < deadline {
            Thread.sleep(forTimeInterval: poll)
        }
        if !useFast {
            sleep(1)
        }
    }

    static func dismissBlockingSheets(_ app: XCUIApplication, assumePremium: Bool = false) {
        dismissPaywallIfNeeded(app, fast: assumePremium || paywallFastDismiss)
        if app.buttons["OK"].waitForExistence(timeout: assumePremium ? 1 : 2) {
            tap(app.buttons["OK"])
        }
    }

    static func completeOnboardingToSetup(_ app: XCUIApplication) {
        XCTAssertTrue(app.buttons["onboarding.next"].waitForExistence(timeout: 8))
        // SecretSnap has 5 onboarding slides — tap Next on slides 1–4, then Finish on slide 5.
        for _ in 0..<4 {
            tap(app.buttons["onboarding.next"])
            _ = app.buttons["onboarding.next"].waitForExistence(timeout: 4)
                || app.buttons["onboarding.finish"].waitForExistence(timeout: 4)
        }
        XCTAssertTrue(app.buttons["onboarding.finish"].waitForExistence(timeout: 4))
        tap(app.buttons["onboarding.finish"])
        dismissPaywallIfNeeded(app)
        XCTAssertTrue(app.buttons["setup.create"].waitForExistence(timeout: 8))
    }

    /// Waits until onboarding slide `slide` (1…5) is visible before screenshot capture.
    static func waitForOnboardingSlide(_ app: XCUIApplication, slide: Int, timeout: TimeInterval = 8) -> Bool {
        let id = String(format: "onboarding.slide.%02d", slide)
        return app.otherElements[id].waitForExistence(timeout: timeout)
    }

    static func createVault(_ app: XCUIApplication, password: String = defaultPassword) {
        type(into: app.secureTextFields["setup.password"], text: password)
        type(into: app.secureTextFields["setup.confirm"], text: password)
        let create = app.buttons["setup.create"]
        XCTAssertTrue(create.waitForExistence(timeout: 5))
        XCTAssertTrue(create.isEnabled, "Create Vault should be enabled after matching passwords")
        tap(create)
        _ = waitForMainShell(app, timeout: 15)
    }

    @discardableResult
    private static func waitForMainShell(_ app: XCUIApplication, timeout: TimeInterval = 12) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if app.otherElements["root.tab-bar"].exists { return true }
            if app.buttons["root.tab.library"].exists { return true }
            if app.otherElements["gallery.title"].exists { return true }
            if app.otherElements["gallery.locked"].exists { return true }
            if app.otherElements["gallery.empty-state"].exists { return true }
            Thread.sleep(forTimeInterval: 0.25)
        }
        return false
    }

    static func unlockVault(_ app: XCUIApplication, password: String = defaultPassword, fast: Bool = false) {
        let fieldTimeout: TimeInterval = fast ? 3 : 8
        let tabTimeout: TimeInterval = fast ? 8 : 12
        XCTAssertTrue(app.secureTextFields["unlock.password"].waitForExistence(timeout: fieldTimeout))
        type(into: app.secureTextFields["unlock.password"], text: password)
        tap(app.buttons["unlock.submit"])
        let unlocked = app.otherElements["root.tab-bar"].waitForExistence(timeout: tabTimeout)
            || app.segmentedControls["root.section-picker"].waitForExistence(timeout: tabTimeout)
        XCTAssertTrue(unlocked, "Unlock should reach main navigation")
    }

    static func waitForMainTabs(_ app: XCUIApplication, timeout: TimeInterval = 12) {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if app.otherElements["root.tab-bar"].exists { break }
            if app.segmentedControls["root.section-picker"].exists { break }
            if app.buttons["root.tab.library"].exists { break }
            if app.otherElements["section.library"].exists { break }
            if app.otherElements["gallery.title"].exists { break }
            if app.otherElements["gallery.locked"].exists { break }
            if app.otherElements["gallery.empty-state"].exists { break }
            Thread.sleep(forTimeInterval: 0.25)
        }
        let reached = app.otherElements["root.tab-bar"].exists
            || app.segmentedControls["root.section-picker"].exists
            || app.buttons["root.tab.library"].exists
            || app.otherElements["section.library"].exists
            || app.otherElements["gallery.title"].exists
            || app.otherElements["gallery.locked"].exists
            || app.otherElements["gallery.empty-state"].exists
        XCTAssertTrue(reached, "Should reach main navigation")
        dismissBlockingSheets(app)
    }

    /// True when intro/onboarding/setup/unlock screens are done and main tabs are visible.
    static func isUnlockedMainApp(_ app: XCUIApplication) -> Bool {
        let tabBar = app.otherElements["root.tab-bar"]
        let picker = app.segmentedControls["root.section-picker"]
        guard tabBar.waitForExistence(timeout: 2) || picker.waitForExistence(timeout: 2) else { return false }
        if app.buttons["onboarding.next"].waitForExistence(timeout: 0.3) { return false }
        if app.buttons["setup.create"].waitForExistence(timeout: 0.3) { return false }
        if app.secureTextFields["unlock.password"].waitForExistence(timeout: 0.3) { return false }
        return true
    }

    /// Re-launch with Pro enabled but without wiping the vault (step 07 → 08 path).
    @discardableResult
    static func prepareWarmSeedSession(from existing: XCUIApplication?, language: String?) -> XCUIApplication {
        existing?.terminate()
        let app = launchApp(
            reset: false,
            skipOnboarding: true,
            seedVault: false,
            premium: true,
            fastPaywall: true,
            disableTransferAutoStart: true,
            language: language
        )
        if app.secureTextFields["unlock.password"].waitForExistence(timeout: 3) {
            unlockVault(app, fast: true)
        }
        waitForMainTabs(app, timeout: 8)
        dismissBlockingSheets(app, assumePremium: true)
        return app
    }

    /// Fresh install → setup vault → terminate → relaunch to unlock screen.
    static func installVaultForUnlockTests(_ app: inout XCUIApplication,
                                            password: String = defaultPassword,
                                            language: String? = nil) {
        app = launchApp(reset: true, skipOnboarding: true, language: language)
        XCTAssertTrue(app.buttons["setup.create"].waitForExistence(timeout: 8))
        createVault(app, password: password)
        app.terminate()
        app = launchApp(reset: false, skipOnboarding: true, language: language)
    }

    private static let asoSeedPause: TimeInterval = 0.25

    private static func asoSeedWait() {
        Thread.sleep(forTimeInterval: asoSeedPause)
    }

    static func waitForGalleryContent(_ app: XCUIApplication, timeout: TimeInterval = 90) {
        let content = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == %@", "gallery.content"))
            .firstMatch
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            // Use .exists — waitForExistence(timeout:) triggers expensive debug
            // snapshots on every miss and can add minutes to the seed step.
            if content.exists { return }
            Thread.sleep(forTimeInterval: 0.25)
        }
    }

    /// Imports seed media from Documents/seed_media/ after unlock (SecretSnap ASO path).
    static func seedMediaForASO(_ app: inout XCUIApplication, language: String?) {
        let names = asoAlbumNames(for: language)
        let albumNames = [names.family, names.travel, names.video]
        beginPaywallFastDismiss()
        defer { endPaywallFastDismiss() }

        dismissBlockingSheets(app, assumePremium: true)
        openGalleryTab(app, pauseAfter: asoSeedPause)

        if albumNames.allSatisfy({ albumElement(app, name: $0).waitForExistence(timeout: 2) }) {
            prepareForGalleryScreenshot(app)
            seedImportCompleted = true
            return
        }

        app.terminate()
        app = launchApp(
            reset: false,
            skipOnboarding: true,
            seedFromDataAfterUnlock: true,
            premium: true,
            fastPaywall: true,
            disableTransferAutoStart: true,
            language: language
        )
        if app.secureTextFields["unlock.password"].waitForExistence(timeout: 5) {
            unlockVault(app)
        } else {
            waitForMainTabs(app, timeout: 8)
        }
        dismissBlockingSheets(app, assumePremium: true)
        waitForGalleryContent(app, timeout: 120)
        prepareForGalleryScreenshot(app)
        seedImportCompleted = true
    }

    /// Walks the product UI: for each ASO album, create (if needed) then import immediately.
    static func seedMediaViaUI(_ app: inout XCUIApplication, language: String?) {
        seedMediaForASO(&app, language: language)
    }

    /// Dismiss stray sheets/dialogs and switch to Gallery for step 08 screenshot.
    private static func prepareForGalleryScreenshot(_ app: XCUIApplication) {
        dismissAlbumCreateDialogIfNeeded(app)
        let onAlbumsGrid = app.otherElements["albums.root"].exists
            || app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'album.card.'")).count > 0
        if !onAlbumsGrid {
            popNavigationIfPossible(app, pauseAfter: asoSeedPause)
        }
        dismissAlbumCreateDialogIfNeeded(app)
        let onGallery = app.otherElements["gallery.content"].exists
            || app.otherElements["gallery.title"].exists
            || app.otherElements["gallery.empty-state"].exists
        if !onGallery {
            openGalleryTab(app, pauseAfter: asoSeedPause)
        }
    }

    static func albumElement(_ app: XCUIApplication, name: String) -> XCUIElement {
        let byButton = app.buttons["album.card.\(name)"]
        if byButton.waitForExistence(timeout: 1) { return byButton }
        let byId = app.otherElements["album.card.\(name)"]
        if byId.exists { return byId }
        // Prefer card/button over bare title (avoids "New Album" placeholder text).
        let cards = app.otherElements.matching(NSPredicate(format: "identifier BEGINSWITH 'album.card.'"))
        if cards.count > 0 {
            for idx in 0..<cards.count {
                let el = cards.element(boundBy: idx)
                if el.label.contains(name) { return el }
            }
        }
        return app.buttons["album.card.\(name)"]
    }

    @discardableResult
    static func waitForAlbum(_ app: XCUIApplication, name: String, timeout: TimeInterval = 12, poll: TimeInterval = 1) -> XCUIElement {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            let el = albumElement(app, name: name)
            if el.waitForExistence(timeout: min(poll, 1)) { return el }
            Thread.sleep(forTimeInterval: poll)
        }
        XCTFail("Album '\(name)' did not appear within \(timeout)s")
        return albumElement(app, name: name)
    }

    /// Import seed files into an album that already exists on the albums grid.
    static func importIntoExistingAlbumViaUI(_ app: XCUIApplication, albumName: String) {
        dismissAlbumCreateDialogIfNeeded(app)
        let card = waitForAlbum(app, name: albumName, timeout: 10, poll: asoSeedPause)
        tap(card)
        asoSeedWait()

        let importFiles = app.buttons["album.import.files"]
        XCTAssertTrue(importFiles.waitForExistence(timeout: 8), "Missing album.import.files")
        tap(importFiles)

        waitForImportToSettle(app, timeout: 15, poll: asoSeedPause)
        dismissImportCompleteIfNeeded(app, fast: true)
        asoSeedWait()
        popNavigationIfPossible(app, pauseAfter: asoSeedPause)
    }

    static func importSeedMediaToAlbumViaUI(_ app: XCUIApplication, albumName: String) {
        importIntoExistingAlbumViaUI(app, albumName: albumName)
    }

    /// Exact L10n.ok labels — never use `label CONTAINS 'ok'` (sl "Snemaj zvok" contains "ok").
    private static let importCompletionOKLabels: [String] = [
        "OK", "Aceptar", "D'acord", "Dobře", "Tamam.", "U redu", "V redu", "Đồng ý",
        "ГАРАЗД", "ОК", "ठीक आहे", "ठीक है", "ঠিক আছে", "ઠીક છે", "சரி", "ശരി",
        "ตกลง", "确定", "확인",
    ]

    private static func importCompletionOKButton(in app: XCUIApplication) -> XCUIElement {
        let ok = app.buttons["OK"]
        if ok.exists { return ok }
        let predicate = NSPredicate(
            format: "NOT (identifier BEGINSWITH %@) AND label IN %@",
            "album.import.",
            importCompletionOKLabels
        )
        return app.buttons.matching(predicate).firstMatch
    }

    static func waitForImportToSettle(_ app: XCUIApplication, timeout: TimeInterval = 120, poll: TimeInterval = 1) {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if importCompletionOKButton(in: app).exists { return }
            Thread.sleep(forTimeInterval: poll)
        }
        // Fast ASO seed imports often finish without a completion sheet.
        if timeout <= 30 { return }
        XCTFail("Import did not finish within \(timeout)s")
    }

    static func dismissImportCompleteIfNeeded(_ app: XCUIApplication, fast: Bool = false) {
        let okTimeout: TimeInterval = fast ? 1 : 8
        let deadline = Date().addingTimeInterval(okTimeout)
        while Date() < deadline {
            let ok = importCompletionOKButton(in: app)
            if ok.exists {
                tap(ok)
                if fast { asoSeedWait() } else { sleep(1) }
                return
            }
            Thread.sleep(forTimeInterval: fast ? 0.25 : 0.5)
        }
    }

    static func createAlbumViaUI(_ app: XCUIApplication, name: String, fast: Bool = false) {
        if seedImportCompleted {
            XCTFail("Refusing to create album '\(name)' after seed-import (nav-only steps)")
            return
        }
        dismissAlbumCreateDialogIfNeeded(app)
        if albumElement(app, name: name).waitForExistence(timeout: fast ? 1 : 2) { return }
        if albumCreateCount >= 3 {
            XCTFail("ASO seed already created 3 albums — '\(name)' still missing")
            return
        }

        let create = app.buttons["albums.create"]
        let emptyCreate = app.buttons["albums.empty.newAlbum"]
        if create.waitForExistence(timeout: fast ? 1 : 2) {
            tap(create)
        } else if emptyCreate.waitForExistence(timeout: fast ? 1 : 2) {
            tap(emptyCreate)
        } else {
            dismissPaywallIfNeeded(app, fast: paywallFastDismiss)
            XCTFail("Missing albums.create or albums.empty.newAlbum (paywall may be blocking)")
        }

        let nameField = app.textFields["album.create.name"]
        XCTAssertTrue(nameField.waitForExistence(timeout: fast ? 3 : 5), "Missing album.create.name field")
        type(into: nameField, text: name)
        tap(app.buttons["album.create.confirm"])
        albumCreateCount += 1
        XCTAssertLessThanOrEqual(
            albumCreateCount, 3,
            "ASO harness created more than 3 albums (Family / Travel / Video only)"
        )
        if fast {
            asoSeedWait()
            _ = waitForAlbum(app, name: name, timeout: 10, poll: asoSeedPause)
        } else {
            sleep(1)
            _ = waitForAlbum(app, name: name, timeout: 12)
        }
    }

    /// Resets the per-session album-create counter (call at the start of seed-import).
    static func resetAlbumCreateSession() {
        albumCreateCount = 0
        seedImportCompleted = false
    }

    private static var albumCreateCount = 0
    private static var seedImportCompleted = false

    private static func isOnAlbumsGrid(_ app: XCUIApplication) -> Bool {
        if app.otherElements["albums.root"].exists { return true }
        return app.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH 'album.card.'")
        ).count > 0
    }

    /// True when a NavigationStack push is showing (album detail, import, footprint, etc.).
    private static func isInPushedAlbumNavigation(_ app: XCUIApplication) -> Bool {
        if app.otherElements["album.detail.root"].exists { return true }
        if app.buttons["album.import.files"].exists { return true }
        if app.navigationBars.buttons["BackButton"].exists { return true }
        let navBack = app.navigationBars.buttons.element(boundBy: 0)
        if navBack.exists {
            let label = navBack.label.lowercased()
            if label.contains("back") { return true }
        }
        return false
    }

    static func dismissAlbumCreateDialogIfNeeded(_ app: XCUIApplication) {
        let deadline = Date().addingTimeInterval(3)
        while Date() < deadline {
            let nameField = app.textFields["album.create.name"]
            guard nameField.waitForExistence(timeout: 0.25) else { return }
            let cancel = app.buttons["album.create.cancel"]
            if cancel.waitForExistence(timeout: 0.25), cancel.isHittable {
                tap(cancel)
            } else {
                app.swipeDown()
            }
            asoSeedWait()
        }
    }

    /// Albums grid (Family / Travel / Video cards). Does not create albums.
    static func showAlbumsList(_ app: XCUIApplication, language: String? = nil) {
        openAlbumsTab(app)
        dismissAlbumCreateDialogIfNeeded(app)
        if isInPushedAlbumNavigation(app) {
            popNavigationIfPossible(app)
        }
        dismissAlbumCreateDialogIfNeeded(app)
        let travel = asoAlbumNames(for: language).travel
        let listVisible = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == %@", "album.card.\(travel)"))
            .firstMatch
            .waitForExistence(timeout: 8)
            || app.otherElements["albums.root"].waitForExistence(timeout: 4)
        XCTAssertTrue(listVisible, "Albums list did not appear")
        XCTAssertFalse(
            app.textFields["album.create.name"].waitForExistence(timeout: 0.5),
            "New Album dialog should not be visible on albums grid"
        )
    }

    /// Switch to Albums tab and wait for seeded cards (no album creation).
    static func openAlbumsGrid(_ app: XCUIApplication, language: String?) {
        for _ in 0..<3 {
            dismissContentValiditySheetIfNeeded(app)
            if !app.otherElements["capture.validity.sheet"].waitForExistence(timeout: 0.4) { break }
            Thread.sleep(forTimeInterval: 0.4)
        }
        openAlbumsTab(app)
        dismissAlbumCreateDialogIfNeeded(app)
        if isInPushedAlbumNavigation(app) {
            popNavigationIfPossible(app, pauseAfter: asoSeedPause)
        }
        dismissAlbumCreateDialogIfNeeded(app)
        XCTAssertTrue(
            app.otherElements["albums.root"].waitForExistence(timeout: 10),
            "Albums tab did not open"
        )
        let travel = asoAlbumNames(for: language).travel
        _ = waitForSeededAlbumOnGrid(app, name: travel, timeout: 12)
        XCTAssertFalse(
            app.textFields["album.create.name"].waitForExistence(timeout: 0.5),
            "New Album dialog should not be visible on albums grid"
        )
    }

    /// Poll for a seeded album card on the albums grid (no create / import).
    @discardableResult
    private static func waitForSeededAlbumOnGrid(
        _ app: XCUIApplication,
        name: String,
        timeout: TimeInterval
    ) -> XCUIElement {
        let card = albumElement(app, name: name)
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if card.exists { return card }
            Thread.sleep(forTimeInterval: 0.25)
        }
        return card
    }

    /// Opens a named album detail (navigation only — no import).
    static func openAlbumDetail(_ app: XCUIApplication, albumName: String) {
        dismissAlbumCreateDialogIfNeeded(app)
        if isAlbumDetailVisible(app, albumName: albumName) { return }

        if !albumElement(app, name: albumName).waitForExistence(timeout: 2) {
            openAlbumsTab(app)
            dismissAlbumCreateDialogIfNeeded(app)
            if isInPushedAlbumNavigation(app) {
                popNavigationIfPossible(app)
            }
        }

        let deadline = Date().addingTimeInterval(20)
        while Date() < deadline {
            if isAlbumDetailVisible(app, albumName: albumName) { return }
            let card = waitForAlbum(app, name: albumName, timeout: 4)
            tapAlbumCard(card)
            sleep(1)
            dismissAlbumCreateDialogIfNeeded(app)
        }
        XCTAssertTrue(
            isAlbumDetailVisible(app, albumName: albumName),
            "Album detail did not open for '\(albumName)'"
        )
    }

    private static func isAlbumDetailVisible(_ app: XCUIApplication, albumName: String) -> Bool {
        if app.otherElements["album.detail.root"].waitForExistence(timeout: 0.5) { return true }
        if app.buttons["album.import.files"].waitForExistence(timeout: 0.5) { return true }
        if app.navigationBars[albumName].waitForExistence(timeout: 0.5) { return true }
        return false
    }

    /// Tap the card body, avoiding the nested "…" overflow control.
    private static func tapAlbumCard(_ card: XCUIElement) {
        if card.isHittable {
            card.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.65)).tap()
        } else {
            card.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
    }

    static func travelAlbumName(for language: String?) -> String {
        asoAlbumNames(for: language).travel
    }

    static func openGalleryTab(_ app: XCUIApplication, pauseAfter: TimeInterval = 1) {
        dismissAlbumCreateDialogIfNeeded(app)
        dismissContentValiditySheetIfNeeded(app)
        if tapBottomTab(app, id: "root.tab.library") {
            if pauseAfter > 0 { Thread.sleep(forTimeInterval: pauseAfter) }
            return
        }
        if app.segmentedControls["root.section-picker"].waitForExistence(timeout: 2) {
            tap(app.segmentedControls["root.section-picker"].buttons.element(boundBy: 0))
        }
        if pauseAfter > 0 {
            Thread.sleep(forTimeInterval: pauseAfter)
        }
    }

    /// Gallery → + menu → Take Photo → content validity sheet (stays open for screenshot).
    static func openContentValiditySheet(_ app: XCUIApplication) {
        openGalleryTab(app)
        dismissBlockingSheets(app, assumePremium: true)

        let menu = app.buttons["gallery.capture.menu"]
        let fallbackMenu = app.buttons["capture.add.menu"]
        let menuButton = menu.waitForExistence(timeout: 4) ? menu : fallbackMenu
        XCTAssertTrue(menuButton.waitForExistence(timeout: 6), "Missing gallery capture menu (+)")
        tap(menuButton)
        Thread.sleep(forTimeInterval: 0.6)

        let photo = app.buttons["capture.menu.photo"]
        XCTAssertTrue(photo.waitForExistence(timeout: 4), "Missing capture.menu.photo")
        tap(photo)

        XCTAssertTrue(
            app.otherElements["capture.validity.sheet"].waitForExistence(timeout: 8),
            "Content validity sheet did not appear"
        )
        Thread.sleep(forTimeInterval: 0.8)
    }

    static func dismissContentValiditySheetIfNeeded(_ app: XCUIApplication) {
        let sheet = app.otherElements["capture.validity.sheet"]
        guard sheet.waitForExistence(timeout: 0.5) else { return }

        let dismissButton = app.buttons["capture.validity.dismiss"]
        if dismissButton.waitForExistence(timeout: 0.8) {
            tap(dismissButton)
            _ = sheet.waitForNonExistence(timeout: 4)
            return
        }

        // Tap dimmed backdrop above the medium/large detent sheet.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
        if !sheet.waitForExistence(timeout: 1.0) { return }

        app.swipeDown(velocity: .fast)
        if !sheet.waitForExistence(timeout: 1.0) { return }

        let top = sheet.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.04))
        let bottom = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.92))
        top.press(forDuration: 0.2, thenDragTo: bottom)
        if !sheet.waitForExistence(timeout: 1.0) { return }

        let start = sheet.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.12))
        let end = sheet.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 1.5))
        start.press(forDuration: 0.25, thenDragTo: end)
        _ = sheet.waitForNonExistence(timeout: 5)
    }

    static func openAlbumsTab(_ app: XCUIApplication, pauseAfter: TimeInterval = 1) {
        dismissContentValiditySheetIfNeeded(app)
        dismissAlbumCreateDialogIfNeeded(app)
        if app.buttons["capture.menu.photo"].waitForExistence(timeout: 0.3) {
            app.otherElements["gallery.title"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            Thread.sleep(forTimeInterval: 0.4)
        }
        if tapBottomTab(app, id: "root.tab.collections") {
            if pauseAfter > 0 { Thread.sleep(forTimeInterval: pauseAfter) }
            if app.otherElements["albums.root"].waitForExistence(timeout: 2) { return }
            tapBottomTab(app, id: "root.tab.collections")
            if pauseAfter > 0 { Thread.sleep(forTimeInterval: pauseAfter) }
            return
        }
        if app.segmentedControls["root.section-picker"].waitForExistence(timeout: 2) {
            tap(app.segmentedControls["root.section-picker"].buttons.element(boundBy: 1))
        }
        if pauseAfter > 0 {
            Thread.sleep(forTimeInterval: pauseAfter)
        }
    }

    static func openSettingsTab(_ app: XCUIApplication) {
        dismissContentValiditySheetIfNeeded(app)
        dismissAlbumCreateDialogIfNeeded(app)
        if tapBottomTab(app, id: "root.tab.settings") {
            sleep(1)
            return
        }
        if app.segmentedControls["root.section-picker"].waitForExistence(timeout: 2) {
            tap(app.segmentedControls["root.section-picker"].buttons.element(boundBy: 2))
        }
        sleep(1)
    }

    /// Opens the settings hub scrolled to the top (subscription section visible) for ASO screenshots.
    static func openSettingsHubForScreenshot(_ app: XCUIApplication) {
        popNavigationIfPossible(app, pauseAfter: 0)
        dismissContentValiditySheetIfNeeded(app)
        dismissAlbumCreateDialogIfNeeded(app)
        dismissBlockingSheets(app, assumePremium: true)
        openSettingsTab(app)

        let root = app.otherElements["settings.root"]
        XCTAssertTrue(root.waitForExistence(timeout: 10), "settings.root missing")

        let subscription = app.otherElements["settings.section.subscription"]
        for _ in 0..<8 {
            if subscription.waitForExistence(timeout: 1), subscription.isHittable { break }
            app.swipeDown()
            Thread.sleep(forTimeInterval: 0.35)
        }
        Thread.sleep(forTimeInterval: 0.8)
    }

    @discardableResult
    private static func tapBottomTab(_ app: XCUIApplication, id: String) -> Bool {
        let tab = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == %@", id))
            .firstMatch
        if tab.waitForExistence(timeout: 2) {
            if tab.isHittable {
                tap(tab)
            } else {
                tab.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            }
            return true
        }

        let labelFallbacks: [String: [String]] = [:]
        if let labels = labelFallbacks[id] {
            for label in labels {
                let text = app.staticTexts[label]
                if text.waitForExistence(timeout: 0.8) {
                    tap(text)
                    return true
                }
            }
        }

        // Screen-level tap — custom SwiftUI tab bar IDs are often missing from the query tree.
        let screenOffsets: [String: CGFloat] = [
            "root.tab.library": 0.17,
            "root.tab.collections": 0.5,
            "root.tab.settings": 0.83,
        ]
        if let dx = screenOffsets[id] {
            app.coordinate(withNormalizedOffset: CGVector(dx: dx, dy: 0.965)).tap()
            return true
        }
        return false
    }

    /// Scrolls a settings list until `identifier` is hittable, then taps it.
    static func tapSettingsRow(
        _ app: XCUIApplication,
        identifier: String,
        maxSwipes: Int = 12,
        timeout: TimeInterval = 2
    ) {
        dismissAlbumCreateDialogIfNeeded(app)
        dismissPaywallIfNeeded(app, fast: paywallFastDismiss)
        let row = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == %@", identifier))
            .firstMatch
        for _ in 0..<maxSwipes {
            if row.waitForExistence(timeout: timeout), row.isHittable {
                if row.isHittable {
                    row.tap()
                } else {
                    row.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
                }
                Thread.sleep(forTimeInterval: paywallFastDismiss ? 0.5 : 1)
                return
            }
            app.swipeUp()
            Thread.sleep(forTimeInterval: paywallFastDismiss ? 0.5 : 1)
        }
        if row.waitForExistence(timeout: timeout) {
            if row.isHittable { row.tap() }
            else { row.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap() }
            Thread.sleep(forTimeInterval: paywallFastDismiss ? 0.5 : 1)
            return
        }
    }

    /// Settings → Private Transfer main screen (ASO: idle UI, no vault picker).
    static func openPrivateTransferScreen(_ app: XCUIApplication, selectFileCount: Int = 0) {
        dismissContentValiditySheetIfNeeded(app)
        dismissVaultPickerIfNeeded(app)
        if !app.otherElements["settings.root"].waitForExistence(timeout: 3) {
            openSettingsTab(app)
        }
        tapSettingsRow(app, identifier: "settings.row.privateTransferReceive", maxSwipes: 14)
        _ = app.otherElements["transfer.screen"].waitForExistence(timeout: 10)
        dismissVaultPickerIfNeeded(app)

        if selectFileCount > 0,
           !app.otherElements["transfer.selectedSummary"].waitForExistence(timeout: 1) {
            selectVaultPhotosForTransfer(app, count: selectFileCount)
            dismissVaultPickerIfNeeded(app)
        }
        Thread.sleep(forTimeInterval: 0.8)
    }

    private static func dismissVaultPickerIfNeeded(_ app: XCUIApplication) {
        guard app.otherElements["vaultPicker.title"].waitForExistence(timeout: 0.4) else { return }
        let cancel = app.buttons["vaultPicker.cancel"]
        if cancel.waitForExistence(timeout: 1) {
            tap(cancel)
            _ = app.otherElements["vaultPicker.title"].waitForNonExistence(timeout: 4)
        }
    }

    static func selectVaultPhotosForTransfer(_ app: XCUIApplication, count: Int = 2) {
        let selectVault = app.buttons["transfer.selectVault"]
        XCTAssertTrue(selectVault.waitForExistence(timeout: 4), "Missing transfer.selectVault")
        tap(selectVault)
        XCTAssertTrue(
            app.otherElements["vaultPicker.title"].waitForExistence(timeout: 6),
            "Vault picker did not open"
        )

        let cells = app.collectionViews.firstMatch.cells
        var selected = 0
        for index in 0..<max(count * 2, 6) where selected < count {
            let cell = cells.element(boundBy: index)
            guard cell.waitForExistence(timeout: 1) else { continue }
            tap(cell)
            selected += 1
        }
        XCTAssertGreaterThanOrEqual(selected, count, "Could not select \(count) vault files for transfer")

        let done = app.buttons["vaultPicker.done"]
        XCTAssertTrue(done.waitForExistence(timeout: 4), "Missing vaultPicker.done")
        tap(done)

        XCTAssertTrue(
            app.otherElements["transfer.selectedSummary"].waitForExistence(timeout: 6),
            "Transfer selection summary missing after vault picker"
        )
    }

    static func waitForIntrusionSettingsPage(_ app: XCUIApplication, timeout: TimeInterval = 12) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if app.otherElements["settings.security.intrusion"].waitForExistence(timeout: 0.5) { return true }
            if app.switches["settings.security.intrusion.enable"].waitForExistence(timeout: 0.5) { return true }
            if app.staticTexts.matching(
                NSPredicate(format: "label CONTAINS[c] 'intrusion' OR label CONTAINS[c] 'Intrusion'")
            ).firstMatch.waitForExistence(timeout: 0.3) {
                return true
            }
            dismissPaywallIfNeeded(app, fast: true)
            Thread.sleep(forTimeInterval: 0.25)
        }
        return false
    }

    static func popNavigationIfPossible(_ app: XCUIApplication, pauseAfter: TimeInterval = 1) {
        // On the albums root grid the first nav-bar button is often the "+" create
        // control (albums.create), not a back button — never tap it from here.
        if isOnAlbumsGrid(app), !isInPushedAlbumNavigation(app) {
            return
        }

        let backById = app.navigationBars.buttons["BackButton"]
        if backById.waitForExistence(timeout: 0.5), backById.isHittable {
            tap(backById)
            if pauseAfter > 0 {
                Thread.sleep(forTimeInterval: pauseAfter)
            }
            return
        }

        let navBack = app.navigationBars.buttons.element(boundBy: 0)
        guard navBack.waitForExistence(timeout: 0.5), navBack.isHittable else { return }
        if navBack.identifier == "albums.create" { return }
        let label = navBack.label.lowercased()
        guard label.contains("back") else { return }

        tap(navBack)
        if pauseAfter > 0 {
            Thread.sleep(forTimeInterval: pauseAfter)
        }
    }

    static func dismissSheet(cancelIdentifier: String, app: XCUIApplication) {
        let cancel = app.buttons[cancelIdentifier]
        if cancel.waitForExistence(timeout: 3), cancel.isHittable {
            tap(cancel)
        } else {
            app.swipeDown()
        }
        sleep(1)
    }
}
