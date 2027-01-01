import CoreGraphics
import WindowPlacement

let right = CGRect(x: 0, y: 0, width: 2560, height: 1440)
let left = CGRect(x: -2560, y: 152, width: 2560, height: 1440)
let screens = [right, left]
let overlay = CGRect(x: 925, y: 843, width: 1024, height: 450)
let moved = CGRect(x: -1635, y: 995, width: 1024, height: 450)
func target(_ map: CGRect, _ active: CGRect) -> CGPoint? {
    Placement(overlay: map, active: active, screens: screens)?.target(for: map)
}
precondition(target(overlay, left) == moved.origin)
precondition(target(moved, right) == overlay.origin)
precondition(target(overlay, right) == nil)
precondition(target(moved, left) == nil)
precondition(target(overlay, CGRect(x: -600, y: 200, width: 1000, height: 500)) == moved.origin)
precondition(target(overlay, CGRect(x: -500, y: 200, width: 1000, height: 500)) == nil)
precondition(target(overlay, .zero) == nil)
precondition(Placement(overlay: moved, active: right, screens: [right]) == nil)
let small = CGRect(x: 2560, y: 0, width: 1280, height: 720)
precondition(Placement(overlay: overlay, active: small, screens: [right, small])?.target(for: overlay) == CGPoint(x: 2816,y: 270))
let settings = WindowInfo(pid: 1, layer: 0, frame: overlay, id: 1)
let view = WindowInfo(pid: 1, layer: 25, frame: overlay, id: 2)
let other = WindowInfo(pid: 2, layer: 25, frame: overlay, id: 3)
precondition(WindowInfo.overlay(in: [settings, other], pid: 1) == nil)
precondition(WindowInfo.overlay(in: [settings, view, other], pid: 1)?.id == 2)
precondition(WindowInfo.overlay(in: [view, view], pid: 1) == nil)
print("Placement and overlay selection passed")
