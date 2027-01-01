# Voyager Follow

Voyager Follow moves the ZSA Keymapp overlay to the display containing most of the front window. It keeps the offset you chose in Keymapp, including when one display sits lower than the other. It leaves the main Keymapp window alone.

## Try it locally

Use macOS 27.3 or later with the macOS 27.3 SDK and Swift command line tools. No third-party dependencies are required.

Open the folder containing `Package.swift` in Zed so its Swift language server can index the app and placement checks together. Use `make` to build and sign the macOS app and `make test` to run the checks without Xcode.

1. In Keymapp, connect your Voyager, enable **Overlay**, and finish manual positioning with **Done**.
2. Run `make test` and `make`.
3. Run `make run`. Click the keyboard icon in the menu bar and choose **Begär åtkomst till Keymapp…**. Grant control of Keymapp only. If macOS does not prompt, use **System Settings → Privacy & Security → System & App Protection Override**, add the built app, and use **Choose Apps** to select only Keymapp. Avoid the unrestricted override.
4. Switch to a normal app window on the other display. Move it back with Rectangle. The overlay should follow each change. Hide the overlay in Keymapp to check that it stays hidden.

Choose **Pausa** to move the overlay by hand, **Fortsätt** to resume or **Avsluta Voyager Follow** to quit. Closing Voyager Follow leaves Keymapp running. The app does not set up launch at login. To remove it, quit, revoke its access in System Settings and delete the app from `build/`.

## How it works

The app checks window geometry roughly every 300 ms. It uses the frontmost regular application's first normal window as a focus approximation. It skips movement during a mouse drag, on a tie between displays, and when Keymapp is frontmost. A hidden overlay stays hidden. Keymapp 2.2.3 has a landscape overlay at WindowServer layer 25. The app requires one such window and one matching movable Accessibility window with the same position and size. Other versions of Keymapp may differ.

The only requested control target is `io.zsa.keymapp`. The app uses window metadata without capturing screenshots or reading keyboard input. It makes no network requests and logs only status changes and move confirmations. Signing is ad hoc for local use. Rebuilding may require macOS to approve the new binary again.

Run `"build/Voyager Follow.app/Contents/MacOS/VoyagerFollow" --dry-run` to check detection without prompting or moving anything. The permission result can differ under a terminal launcher. To ask for the scoped permission at startup, launch with `open "build/Voyager Follow.app" --args --request`.
