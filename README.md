# Voyager Follow

Voyager Follow is a small macOS menu bar app that keeps [Keymapp’s keyboard overlay](https://blog.zsa.io/keymapp-overlay/) on the display where you’re typing. Place it once in Keymapp, then switch windows or move one to another screen. The overlay follows.

![Illustrated demo of the keyboard overlay following focus from a code editor on the left display to Notes on the right and back](docs/voyager-follow.gif)

*Illustrated demo. The mint outline marks the active display. The overlay keeps its position even when the screens sit at different heights.*

## Try it

You’ll need two or more displays, [Keymapp](https://www.zsa.io/keymapp), macOS 27.3 or later, and Swift 6 command line tools with the macOS 27.3 SDK or later. There are no third-party dependencies.

```sh
git clone https://github.com/pamelia/voyager-follow.git
cd voyager-follow
make test
make
```

1. In Keymapp, connect your Voyager, turn on **Overlay**, place the keyboard where you want it, and click **Done**.
2. Open `build/Voyager Follow.app` in Finder or run `make run`. For everyday use, copy the app to `~/Applications` first and open that copy.
3. Click the keyboard icon in the menu bar and choose **Begär åtkomst till Keymapp…** (Request access to Keymapp). In macOS, use **Choose Apps** and select **Keymapp only**. If no prompt appears, see [Permissions](#permissions).
4. Focus a window on the other display. The overlay should follow within a moment. Try moving the same window back with a keyboard shortcut.

The menu is in Swedish. Choose **Pausa** to pause while you reposition the overlay in Keymapp, **Fortsätt** to resume, or **Avsluta Voyager Follow** to quit. Keymapp keeps running. If you hide the overlay, it stays hidden.

To start automatically, add the copy you use to **System Settings → General → Login Items & Extensions → Open at Login**.

## Permissions

If you need to grant access manually, open **System Settings → Privacy & Security → System & App Protection Override**. Click **+**, add the copy of **Voyager Follow** you run, then use **Choose Apps** to select **Keymapp**. You can choose **Always** to keep that grant. An unrestricted override is unnecessary.

The permission covers all of Keymapp. Voyager Follow requests control only of `io.zsa.keymapp` and changes only the overlay’s position. It reads window metadata, takes no screenshots, reads no keystrokes, and makes no network requests. Logs contain status changes and move confirmations.

The build uses an ad hoc signature. macOS may ask for permission again after a rebuild. To uninstall, quit Voyager Follow, remove its login item if present, revoke access in System Settings, and delete the app.

## How it works

Every 300 ms or so, Voyager Follow uses the frontmost app’s first normal window as an estimate of keyboard focus. The [placement code](Sources/WindowPlacement/Placement.swift) picks the display containing the largest part of that window. It preserves the overlay’s offset from the display’s top-left corner, adjusting it if needed to fit a smaller screen.

The overlay stays put during a drag, when two displays tie, when Keymapp is frontmost, or when the overlay won’t fit. Moving the pointer alone does nothing.

[Overlay detection](Sources/Keymapp.swift) was tested with Keymapp 2.2.3. It looks for a single landscape window on WindowServer layer 25 and a single movable Accessibility window with matching bounds. If the match is ambiguous, it skips the move. A future Keymapp update could change how the overlay is identified.

### Diagnostics

With the overlay visible and another app in front, check detection and access without prompting or moving anything.

```sh
"build/Voyager Follow.app/Contents/MacOS/VoyagerFollow" --dry-run
```

Permissions can differ when launching from a terminal. To request access when starting the build, run `open "build/Voyager Follow.app" --args --request`.

For development in Zed, open the folder containing `Package.swift` so the Swift language server can index the app and tests together. Run `make test` to check placement and overlay detection.

## License

[MIT](LICENSE) © 2027 Marcus Pamelia. Voyager Follow is an independent project unaffiliated with ZSA.
