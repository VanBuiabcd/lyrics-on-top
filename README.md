# Lyrics On Top

A beautiful macOS application that displays currently playing Spotify lyrics in a floating window that stays on top of all other applications.

## Features

- **Always On Top**: Floating window that stays above all other applications
- **Real-time Sync**: Automatically fetches lyrics for currently playing Spotify tracks
- **Transparent & Customizable**: Adjustable opacity for minimal distraction
- **Menu Bar Integration**: Easy access from the menu bar
- **No Dock Icon**: Runs as a menu bar app, keeping your dock clean
- **Auto-update**: Lyrics update automatically when you change songs

## Screenshots

The app displays:
- Current track information (title, artist)
- Play/pause status
- Full song lyrics
- Opacity controls

## Requirements

- macOS 13.0 (Ventura) or later
- Spotify desktop app installed
- Xcode 15.0 or later (for building)

## Installation

### Building from Source

1. Clone this repository:
```bash
git clone <repository-url>
cd lyrics-on-top
```

2. Open the project in Xcode:
```bash
open LyricsOnTop/LyricsOnTop.xcodeproj
```

3. Build and run the project:
   - Select your Mac as the target device
   - Press `Cmd + R` to build and run
   - Or use `Product > Build` and then `Product > Run`

4. Grant permissions:
   - When first launched, the app will request permission to control Spotify
   - Click "OK" in the system dialog to allow this

## Usage

### First Launch

1. Make sure Spotify is running on your Mac
2. Launch the Lyrics On Top app
3. Grant necessary permissions when prompted
4. The app icon will appear in your menu bar (musical note icon)

### Controls

**Menu Bar:**
- Click the menu bar icon to access:
  - "Show Lyrics" - Shows the floating lyrics window
  - "Hide Lyrics" - Hides the window
  - "Quit" - Closes the application

**Lyrics Window:**
- **Move**: Click and drag anywhere on the window
- **Resize**: Use the window edges to resize
- **Opacity**: Click the half-circle icon in the header to adjust transparency (50%, 70%, 85%, 95%, 100%)

### How It Works

1. The app monitors Spotify using AppleScript
2. When a song is playing, it fetches the track information
3. Lyrics are retrieved from public lyrics APIs (lyrics.ovh and lrclib.net)
4. The window automatically updates when you change songs

## Keyboard Shortcuts

- `Cmd + L` - Show lyrics window
- `Cmd + H` - Hide lyrics window
- `Cmd + Q` - Quit application

## Troubleshooting

### Lyrics Not Showing

1. **Check Spotify Connection**:
   - Make sure Spotify is running and playing a song
   - Grant AppleScript permissions if prompted

2. **Lyrics Not Available**:
   - Not all songs have lyrics in the databases
   - Try another song to verify the app is working

3. **Window Not Floating**:
   - Restart the app
   - Check System Settings > Privacy & Security for any blocked permissions

### Permission Issues

If the app can't connect to Spotify:

1. Open **System Settings**
2. Go to **Privacy & Security** > **Automation**
3. Find **Lyrics On Top**
4. Ensure **Spotify** is checked

### Network Issues

The app requires internet connection to fetch lyrics. If lyrics aren't loading:
- Check your internet connection
- Some networks may block the lyrics APIs

## Technical Details

### Architecture

- **SwiftUI**: Modern UI framework for macOS
- **Combine**: Reactive programming for state management
- **AppleScript**: Communication with Spotify app
- **URLSession**: Network requests for lyrics APIs

### APIs Used

- **Spotify Control**: AppleScript bridge to Spotify.app
- **Lyrics Sources**:
  - lyrics.ovh - Primary lyrics source
  - lrclib.net - Fallback source with synced lyrics support

### Window Management

The floating window is implemented using:
- `NSWindow.level = .floating` - Keeps window on top
- `NSWindow.collectionBehavior` - Allows window in all spaces
- Transparent background with blur effect

## Privacy

- The app only communicates with:
  - Spotify (locally via AppleScript)
  - Public lyrics APIs (lyrics.ovh, lrclib.net)
- No user data is collected or transmitted
- No analytics or tracking

## Development

### Project Structure

```
LyricsOnTop/
├── LyricsOnTop.xcodeproj/
└── LyricsOnTop/
    ├── LyricsOnTopApp.swift      # App entry point and menu bar
    ├── ContentView.swift          # Main UI view
    ├── FloatingWindowManager.swift # Window management
    ├── SpotifyService.swift       # Spotify integration
    ├── LyricsService.swift        # Lyrics fetching
    ├── Assets.xcassets/           # App resources
    ├── Info.plist                 # App configuration
    └── LyricsOnTop.entitlements   # App permissions
```

### Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Future Improvements

- [ ] Auto-scroll synchronized with song playback
- [ ] Support for other music apps (Apple Music, etc.)
- [ ] Customizable themes and fonts
- [ ] Lyrics translation
- [ ] Offline lyrics caching
- [ ] Keyboard shortcuts customization

## License

MIT License - feel free to use and modify as needed.

## Credits

- Lyrics data provided by:
  - [Lyrics.ovh](https://lyrics.ovh)
  - [LRCLib](https://lrclib.net)

## Support

If you encounter any issues or have suggestions, please open an issue on GitHub.

---

**Note**: This app is not affiliated with Spotify. Spotify is a trademark of Spotify AB.
