import CoreGraphics

// WindowServer and CGDisplayBounds share a top-left origin, including negative offsets.
package struct Placement: Equatable {
    package let source: CGRect
    package let destination: CGRect

    static func screen(for frame: CGRect, in screens: [CGRect]) -> CGRect? {
        var largest: CGFloat = 0
        var match: CGRect?
        for screen in screens {
            let overlap = frame.intersection(screen)
            guard !overlap.isEmpty else { continue }
            let area = overlap.width * overlap.height
            if area > largest {
                largest = area
                match = screen
            } else if area == largest {
                match = nil // Wait for a clear winner when dragging across the seam.
            }
        }
        return match
    }

    package init?(overlay: CGRect, active: CGRect, screens: [CGRect]) {
        guard let source = Self.screen(for: overlay, in: screens),
              let destination = Self.screen(for: active, in: screens) else { return nil }
        self.source = source
        self.destination = destination
    }

    package func target(for overlay: CGRect) -> CGPoint? {
        guard source != destination, overlay.width <= destination.width,
              overlay.height <= destination.height else { return nil }
        let x = max(0, min(overlay.minX - source.minX, destination.width - overlay.width))
        let y = max(0, min(overlay.minY - source.minY, destination.height - overlay.height))
        return CGPoint(x: destination.minX + x, y: destination.minY + y)
    }
}

package struct WindowInfo {
    package let pid: Int32
    package let layer: Int
    package let frame: CGRect
    package let id: UInt32

    package init(pid: Int32, layer: Int, frame: CGRect, id: UInt32) {
        self.pid = pid
        self.layer = layer
        self.frame = frame
        self.id = id
    }

    // Live View is a floating, landscape window. Never fall back to the settings window.
    package static func overlay(in windows: [WindowInfo], pid: Int32) -> WindowInfo? {
        let matches = windows.filter {
            $0.pid == pid && $0.layer == 25 && $0.frame.width > $0.frame.height
                && $0.frame.width > 100 && $0.frame.height > 60
        }
        return matches.count == 1 ? matches.first : nil
    }
}
