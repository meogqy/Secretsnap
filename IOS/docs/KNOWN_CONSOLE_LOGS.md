# Known Console Logs (Non-Critical)

Xcode console output that looks alarming but is **expected** for SecretSnap and does not indicate a bug in app code or a sandbox misconfiguration.

---

## `com.apple.CoreMotion.plist` — Operation not permitted

### Typical message

```
#Warning Error reading file
file: //private/var/Managed Preferences/mobile/com.apple.CoreMotion.plist
error: ... Code=257 ... Operation not permitted
```

Or a kernel line:

```
Sandbox: SecretSnap(...) deny(1) file-test-existence
/private/var/Managed Preferences/mobile/com.apple.CoreMotion.plist
```

### What triggers it in this project

SecretSnap links **CoreMotion** for **Emergency Lock** (flip phone face-down to lock):

| File | API | Purpose |
|------|-----|---------|
| `EmergencyLockMonitor.swift` | `CMMotionManager.startDeviceMotionUpdates` | Read gravity vector for face-down detection |
| `DeviceCapabilities.swift` | `CMMotionManager.isDeviceMotionAvailable` | Hide Emergency Lock toggle when hardware is absent |

Initializing CoreMotion causes the framework to probe a **system-managed** preferences file (`com.apple.CoreMotion.plist`). Third-party apps are not entitled to read that path; the sandbox correctly denies access and CoreMotion logs a warning. This is **framework-internal behavior**, not a missing entitlement in SecretSnap.

### Info.plist / permissions audit

Current `Info.plist` privacy keys:

| Key | Declared | Used by SecretSnap |
|-----|----------|-------------------|
| `NSCameraUsageDescription` | Yes | Camera capture, intrusion photos |
| `NSMicrophoneUsageDescription` | Yes | Audio recording |
| `NSPhotoLibraryUsageDescription` | Yes | Import from Photos |
| `NSPhotoLibraryAddUsageDescription` | Yes | Export to Photos |
| `NSFaceIDUsageDescription` | Yes | Biometric unlock |
| `NSMotionUsageDescription` | **No** | **Not required** for current APIs |

`NSMotionUsageDescription` is required for **Motion & Fitness** APIs that show a user permission prompt, e.g. `CMPedometer`, `CMMotionActivityManager`. SecretSnap does **not** use those APIs.

`CMMotionManager` **device motion** (attitude / gravity for Emergency Lock) does **not** use that plist key and does **not** present a separate motion permission dialog. **Adding `NSMotionUsageDescription` will not silence this log** and is unnecessary unless you add step-count or activity-classification features later.

### Noise vs. real misconfiguration

| Signal | Verdict |
|--------|---------|
| Log appears on Simulator or device; Emergency Lock works on a physical iPhone | **Safe to ignore** — system noise |
| Log appears; Emergency Lock never triggers on a **physical** device with the feature enabled | Investigate hardware / feature flag, not this plist path |
| App crashes or `startDeviceMotionUpdates` returns a persistent error | Real issue — check `isDeviceMotionAvailable` and device hardware |

**TestFlight / App Store:** This log is debug-console only. It is not shown to end users and does not affect review if Emergency Lock behaves correctly on device.

### Reducing log frequency (optional)

`DeviceCapabilities.isDeviceMotionAvailable` creates a short-lived `CMMotionManager` per call. Settings UI may call it on each render; caching the result is optional and only reduces duplicate framework init, not a functional requirement.

---

## Related logs often seen together (also usually benign)

- `Sandbox: deny file-test-existence /private/etc/localtime` — libc timezone probe
- `RTIInputSystemClient ... perform input operation requires a valid sessionID` — keyboard / emoji search during Simulator input
- RevenueCat `Test Store API key` in **Debug** — expected until production key is set in `Config/Secrets.xcconfig` for Release builds (see `README.md`)

When in doubt, prefer **on-device functional testing** over chasing every sandbox deny line in the Xcode console.

---

## Console filtering (`AppLogger` + `ConsoleNoiseFilter`)

Debug builds install a stderr filter at launch (`SecretSnapApp.init`) that drops the repetitive lines above while **always passing through**:

- `[SecretSnap]` / `SecretSnap:` application logs (via `AppLogger`)
- `RevenueCat` / `[Purchases]` subscription SDK output
- Crash and assertion signatures (`fatal error`, `SIGABRT`, `Terminating app`, …)

### Environment variables

| Variable | Effect |
|----------|--------|
| `LUBAN_DISABLE_CONSOLE_FILTER=1` | Disable stderr noise filter (show all system logs) |
| `SECRETSNAP_LOG_LEVEL=debug\|info\|notice\|warning\|error\|fault` | Minimum level for `AppLogger` mirror output |

Release builds do **not** install the stderr filter; only `OSLog` is used with default minimum level `notice`.
