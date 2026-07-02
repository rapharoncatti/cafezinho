import Cocoa
import IOKit.pwr_mgt

// Cafezinho — menu bar toggle to keep the Mac awake (Caffeine-style).
// Left click: toggle. Right click: menu with Quit.

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var assertionID: IOPMAssertionID = 0
    var isOn = false

    func applicationDidFinishLaunching(_ note: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = icon()
            button.target = self
            button.action = #selector(clicked)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        // ponytail: env-var hook so the toggle can be exercised from a test script
        if ProcessInfo.processInfo.environment["CAFEZINHO_TEST"] != nil { toggle() }
    }

    func icon() -> NSImage? {
        let name = isOn ? "cup.and.saucer.fill" : "cup.and.saucer"
        let image = NSImage(systemSymbolName: name, accessibilityDescription: isOn ? "Cafezinho: awake" : "Cafezinho: off")
        image?.isTemplate = true
        return image
    }

    @objc func clicked() {
        if NSApp.currentEvent?.type == .rightMouseUp {
            let menu = NSMenu()
            menu.addItem(withTitle: isOn ? "Keeping Mac awake" : "Not active", action: nil, keyEquivalent: "")
            menu.addItem(NSMenuItem.separator())
            menu.addItem(withTitle: "Quit Cafezinho", action: #selector(quit), keyEquivalent: "q")
            statusItem.menu = menu           // with a menu set, the click shows it
            statusItem.button?.performClick(nil)
            statusItem.menu = nil            // unset so left click toggles again
        } else {
            toggle()
        }
    }

    func toggle() {
        if isOn {
            IOPMAssertionRelease(assertionID)
            isOn = false
        } else {
            let result = IOPMAssertionCreateWithName(
                kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                "Cafezinho is keeping the Mac awake" as CFString,
                &assertionID)
            isOn = (result == kIOReturnSuccess)
        }
        statusItem.button?.image = icon()
    }

    @objc func quit() {
        if isOn { IOPMAssertionRelease(assertionID) }
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)   // no Dock icon, menu bar only
let delegate = AppDelegate()
app.delegate = delegate
app.run()
