import AppKit
// The SDK declares the read-only prompt key as a mutable C global.
@preconcurrency import ApplicationServices
import WindowPlacement

@MainActor
enum Keymapp {
    static let bundleID = "io.zsa.keymapp"

    static func authorized(prompt: Bool = false) -> Bool {
        let options: [String: Any] = [
            kAXTrustedCheckOptionTargetBundleIdentifier as String: bundleID,
            kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt
        ]
        return AXIsProcessTrustedWithOptions(options as CFDictionary)
    }

    static func snapshot() -> (overlay: WindowInfo, placement: Placement)? {
        let screens = NSScreen.screens.compactMap { screen -> CGRect? in
            guard let id = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
            else { return nil }
            return CGDisplayBounds(id.uint32Value)
        }
        guard screens.count > 1, let front = NSWorkspace.shared.frontmostApplication,
              front.bundleIdentifier != bundleID, front.activationPolicy == .regular,
              let keyboard = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first,
              let raw = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                                   kCGNullWindowID) as? [[String: Any]] else { return nil }

        // Front to back. Only keep geometry and IDs for Keymapp and the active app.
        let windows = raw.compactMap { w -> WindowInfo? in
            guard let pid = w[kCGWindowOwnerPID as String] as? Int32,
                  pid == front.processIdentifier || pid == keyboard.processIdentifier,
                  let id = w[kCGWindowNumber as String] as? UInt32,
                  let layer = w[kCGWindowLayer as String] as? Int,
                  let bounds = w[kCGWindowBounds as String] as? [String: Any],
                  let frame = CGRect(dictionaryRepresentation: bounds as CFDictionary),
                  !frame.isEmpty else { return nil }
            return WindowInfo(pid: pid, layer: layer, frame: frame, id: id)
        }
        guard let active = windows.first(where: { $0.pid == front.processIdentifier && $0.layer == 0 }),
              let overlay = WindowInfo.overlay(in: windows, pid: keyboard.processIdentifier),
              let placement = Placement(overlay: overlay.frame, active: active.frame, screens: screens)
        else { return nil }
        return (overlay, placement)
    }

    static func window(for overlay: WindowInfo) -> AXUIElement? {
        guard NSRunningApplication(processIdentifier: overlay.pid)?.bundleIdentifier == bundleID,
              authorized() else { return nil }
        let app = AXUIElementCreateApplication(overlay.pid)
        AXUIElementSetMessagingTimeout(app, 0.3)
        var list: CFTypeRef?
        guard AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &list) == .success,
              let windows = list as? [AXUIElement] else { return nil }
        let matches = windows.filter { window in
            var point = CGPoint.zero
            var size = CGSize.zero
            var writable: DarwinBoolean = false
            guard let position = attribute(window, kAXPositionAttribute),
                  let dimensions = attribute(window, kAXSizeAttribute),
                  AXValueGetValue(position, .cgPoint, &point),
                  AXValueGetValue(dimensions, .cgSize, &size),
                  AXUIElementIsAttributeSettable(window, kAXPositionAttribute as CFString, &writable) == .success,
                  writable.boolValue else { return false }
            let frame = overlay.frame
            return abs(point.x - frame.minX) < 1.5 && abs(point.y - frame.minY) < 1.5
                && abs(size.width - frame.width) < 1.5 && abs(size.height - frame.height) < 1.5
        }
        return matches.count == 1 ? matches.first : nil
    }

    private static func attribute(_ window: AXUIElement, _ name: String) -> AXValue? {
        var result: CFTypeRef?
        guard AXUIElementCopyAttributeValue(window, name as CFString, &result) == .success,
              let result, CFGetTypeID(result) == AXValueGetTypeID() else { return nil }
        return (result as! AXValue)
    }

    static func move(_ window: AXUIElement, to target: CGPoint) -> Bool {
        var point = target
        guard let value = AXValueCreate(.cgPoint, &point) else { return false }
        return AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, value) == .success
    }
}
