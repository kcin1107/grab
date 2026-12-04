# Structure

Grab is a SwiftUI app for macOS 26 and later on Apple silicon. It runs yt-dlp, ffmpeg and Deno, which it downloads and updates itself into `~/Library/Application Support/Grab/bin`.

## Project

- `Grab.xcodeproj`: one app target `Grab` (bundle ID `com.nickringelmann.grab`), a unit test target `GrabTests` and a UI test target `GrabUITests`, all in the shared scheme `Grab`. The app uses one synchronized `Grab` group, including its resources, and each test target has its own synchronized group, so new files are picked up without editing the project.
- Build settings: Swift 6 language mode with approachable concurrency (`SWIFT_APPROACHABLE_CONCURRENCY`) in every target and main-actor isolation by default (`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`) in the app target, so types that run off the main actor are marked `nonisolated` and heavy async work `@concurrent`; `MACOSX_DEPLOYMENT_TARGET = 26.0`, `ARCHS = arm64`, hardened runtime, no app sandbox (Grab has to run yt-dlp and ffmpeg), team `56JJ9GRL32`. Xcode builds are signed ad hoc; releases are signed with Developer ID by `build-app.sh --sign`.
- Version: `MARKETING_VERSION = 1.0.3` and `CURRENT_PROJECT_VERSION = 4` in the target's build settings; `Grab/Resources/Info.plist` reads them.
- No package dependencies.

## Folders

- `Grab`: the app.
- `Grab/Resources`: `Info.plist`, `AppIcon.icon` (Icon Composer, three glass layers) and `Localizable.xcstrings` (English plus de, es, fr, it, ja, ko, nl, pt-BR, zh-Hans).
- `GrabTests`: Swift Testing unit tests for links, clip ranges, yt-dlp arguments and output parsing, path containment, file naming, search-session resets and which downloads Clear List removes.
- `GrabUITests`: XCUITest checks toolbar layout at several widths and paste-to-input behavior.
- `scripts`: `build-app.sh` (Release build into `build/Grab.app`; `--sign "<identity>"` signs it with a Developer ID, `--install` copies it to `/Applications`), `notarize.sh` (notarizes and staples `build/Grab.app`, then zips it as `build/Grab.zip`) and `update-strings.sh` (syncs the string catalog with the code).
- `docs/icon.png`: the rendered icon for the README. After changing the icon, refresh it from a build: `sips -s format png -z 512 512 build/Grab.app/Contents/Resources/AppIcon.icns --out docs/icon.png`.

## Sources

- App and state: `GrabApp.swift` (SwiftUI scenes, menus and ownership of `AppModel` through `@State`), `AppDelegate.swift` (a weak queue reference for the macOS quit prompt and termination cleanup, plus debug-only UI test window sizing), `AppModel.swift` (owns the queue and the updaters; starts them once when the main view appears, but not while hosting unit tests), `Prefs.swift` (settings keys).
- Main window: `ContentView.swift` (native toolbar with a Clear List text button, link/search input, output format and icon-only submit action; 720-point minimum width keeps all controls visible; download list, drops and paste-to-input), `DownloadRow.swift`, `DownloadSelection.swift` (selection actions, Downloads menu, context menu), `FormatMenu.swift` (Video/Audio choices, advanced options and direct access to Format Settings), `Clip.swift` (time ranges).
- Sheets and Settings: `PlaylistPickerView.swift`, `SearchResultsView.swift` (editable query and retry), `ConvertSheet.swift`, `SettingsView.swift` (native tabs with pane-specific sizing), `FileRequests.swift` (one SwiftUI file dialog driven by the model).
- Downloads: `DownloadManager.swift` (the queue), `YtDlp.swift` (arguments and output parsing), `PostProcessing.swift` (cover art, chapters), `Organizing.swift` (file and folder names), `History.swift`, `Models.swift`.
- Sources of links: `Links.swift` (text files are read for links off the main actor), `Search.swift` (YouTube and YouTube Music), `Playlist.swift`, `Spotify.swift`, `AppleMusic.swift`.
- Conversion: `Converting.swift` (local files through ffmpeg).
- Tools: `Tools.swift` (finding and running tools without blocking), `Updater.swift` (yt-dlp), `HelperToolsUpdater.swift` (ffmpeg, ffprobe, Deno), `CodeSignature.swift`.
- `MacPlatform.swift`: the only AppKit use besides the quit prompt (Show in Finder, Dock badge, pasteboard, beep, file icons, opening files).

## Security

Every yt-dlp run gets `--ignore-config --no-plugin-dirs`. Tool downloads are checked by SHA-256, and ffmpeg, ffprobe and Deno also by their Developer ID team; both checks run off the main actor. File operations only act on paths inside the download folder. Grab never reads browser cookies.

## CI

`.github/workflows/xcode-build-analyze.yml` builds and analyzes the `Grab` scheme (Debug, unsigned) on pushes and pull requests to `main`, then runs the `GrabTests` unit tests (also unsigned). The UI tests only run locally.

## Releases

Tags are `vX.Y.Z` on `main`. A release carries `Grab.zip`, signed and notarized:

1. `zsh scripts/build-app.sh --sign "Developer ID Application: Nick Ringelmann (56JJ9GRL32)"`
2. `zsh scripts/notarize.sh` (uses the keychain profile `grab-notary`, stored once with `xcrun notarytool store-credentials`)
3. Upload `build/Grab.zip` to the release.
