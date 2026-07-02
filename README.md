# Cafezinho ☕

A tiny macOS menu bar app that keeps your Mac awake — like the old Caffeine.

- **Left click** the cup: toggle. Filled cup = Mac stays awake (no idle display/system sleep).
- **Right click**: status + Quit.
- Closing the lid still sleeps the Mac, as it should.

No dependencies, no Dock icon, ~75 lines of Swift. Uses a native `IOPMAssertion` (the same API as KeepingYouAwake), so the assertion is released automatically when the app quits.

## Build & install

```sh
./build.sh
```

Compiles with `swiftc`, assembles `Cafezinho.app`, ad-hoc signs it, and installs to `/Applications` (falls back to `~/Applications`). Requires Xcode Command Line Tools.

To start it at login: System Settings → General → Login Items → add Cafezinho.
