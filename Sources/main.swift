import AppKit
import OSLog
import WindowPlacement

@MainActor
final class Follow: NSObject, NSApplicationDelegate {
    private let logger = Logger(subsystem: "local.voyagerfollow.app", category: "Status")
    private let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let info = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let pause = NSMenuItem(title: "Pausa", action: #selector(togglePause), keyEquivalent: "")
    private let permission = NSMenuItem(title: "Begär åtkomst till Keymapp…", action: #selector(request), keyEquivalent: "")
    private var timer: Timer?
    private var paused = false
    private var checked: UInt32?
    private var pending: (id: UInt32, screen: CGRect)?
    private var retryAfter = Date.distantPast

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        status.button?.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: "Voyager Follow")
        menu.addItem(info)
        menu.addItem(.separator())
        for item in [permission, pause] {
            item.target = self
            menu.addItem(item)
        }
        menu.addItem(withTitle: "Avsluta Voyager Follow", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        status.menu = menu
        if CommandLine.arguments.contains("--request") { request() }
        tick()
        timer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(tick),
                                     userInfo: nil, repeats: true)
        timer?.tolerance = 0.06
    }

    @objc private func request() {
        _ = Keymapp.authorized(prompt: true)
        retryAfter = .distantPast
    }

    @objc private func togglePause() {
        paused.toggle()
        pause.title = paused ? "Fortsätt" : "Pausa"
        status.button?.appearsDisabled = paused
        pending = nil
        checked = nil
        retryAfter = .distantPast
        tick()
    }

    private func show(_ message: String) {
        guard info.title != message else { return }
        info.title = message
        status.button?.toolTip = "Voyager Follow · " + message
        logger.notice("\(message, privacy: .public)")
    }

    private func retry(_ message: String) {
        pending = nil
        checked = nil
        retryAfter = Date().addingTimeInterval(3)
        show(message)
    }

    @objc private func tick() {
        guard !paused else { show("Pausad"); return }
        guard Date() >= retryAfter else { return }
        let allowed = Keymapp.authorized()
        permission.isHidden = allowed
        guard allowed else { retry("Behöver åtkomst till Keymapp"); return }
        guard NSEvent.pressedMouseButtons == 0 else { return }
        guard let (overlay, placement) = Keymapp.snapshot() else {
            pending = nil
            checked = nil
            show("Väntar på fönster och tangentkarta")
            return
        }
        // Verify each move on the next WindowServer snapshot. Avoid fighting an app that resets its frame.
        if let attempt = pending {
            pending = nil
            if overlay.id == attempt.id {
                guard placement.source == attempt.screen else {
                    retry("Keymapp behöll den gamla placeringen")
                    return
                }
                logger.notice("Verifierad skärmflytt")
            }
        }
        let target = placement.target(for: overlay.frame)
        if checked == overlay.id && placement.source == placement.destination {
            show("Följer aktivt fönster")
            return
        }
        guard let window = Keymapp.window(for: overlay) else {
            retry("Hittar ingen flyttbar tangentkarta")
            return
        }
        checked = overlay.id
        guard let target else {
            if placement.source == placement.destination { show("Följer aktivt fönster") }
            else { retry("Kartan är för stor för skärmen") }
            return
        }
        guard Keymapp.move(window, to: target) else {
            retry("Kunde inte flytta tangentkartan")
            return
        }
        pending = (overlay.id, placement.destination)
        show("Flyttar tangentkartan")
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
if CommandLine.arguments.contains("--dry-run") {
    print("Overlay and active window found:", Keymapp.snapshot() != nil)
    print("Access to Keymapp:", Keymapp.authorized())
    exit(0)
}
let follow = Follow()
app.delegate = follow
app.run()
