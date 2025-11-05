import SwiftUI

struct ContentView: View {
    @EnvironmentObject var spotifyService: SpotifyService
    @EnvironmentObject var lyricsService: LyricsService

    @State private var dragOffset: CGSize = .zero
    @State private var opacity: Double = 0.95

    var body: some View {
        ZStack {
            // Background with blur
            VisualEffectBlur(material: .hudWindow, blendingMode: .behindWindow)
                .cornerRadius(12)

            VStack(spacing: 0) {
                // Header with track info
                headerView
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)

                Divider()
                    .background(Color.white.opacity(0.2))

                // Lyrics content
                lyricsContentView
            }
        }
        .frame(minWidth: 300, minHeight: 400)
        .opacity(opacity)
        .onChange(of: spotifyService.currentTrack) { newTrack in
            if let track = newTrack {
                lyricsService.fetchLyrics(for: track)
            } else {
                lyricsService.clearLyrics()
            }
        }
    }

    private var headerView: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: spotifyService.isPlaying ? "play.circle.fill" : "pause.circle.fill")
                    .foregroundColor(spotifyService.isPlaying ? .green : .gray)
                    .font(.system(size: 20))

                VStack(alignment: .leading, spacing: 2) {
                    if let track = spotifyService.currentTrack {
                        Text(track.title)
                            .font(.headline)
                            .foregroundColor(.primary)
                            .lineLimit(1)

                        Text(track.artist)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    } else if let error = spotifyService.error {
                        Text(error)
                            .font(.subheadline)
                            .foregroundColor(.red)
                    } else {
                        Text("No track playing")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                // Opacity control
                opacityControl
            }
        }
    }

    private var opacityControl: some View {
        Menu {
            ForEach([0.5, 0.7, 0.85, 0.95, 1.0], id: \.self) { value in
                Button(action: { opacity = value }) {
                    HStack {
                        Text("\(Int(value * 100))%")
                        if abs(opacity - value) < 0.01 {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            Image(systemName: "circle.righthalf.filled")
                .foregroundColor(.secondary)
                .font(.system(size: 16))
        }
        .menuStyle(.borderlessButton)
        .frame(width: 30, height: 30)
    }

    private var lyricsContentView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                if lyricsService.isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Loading lyrics...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    .padding(.top, 40)
                } else if let error = lyricsService.error {
                    VStack(spacing: 12) {
                        Image(systemName: "music.note.slash")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)

                        Text(error)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 40)
                } else if !lyricsService.lyrics.isEmpty {
                    Text(lyricsService.lyrics)
                        .font(.system(size: 14))
                        .foregroundColor(.primary)
                        .lineSpacing(8)
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "music.note")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)

                        Text("Play a song on Spotify\nto see lyrics")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 40)
                }
            }
        }
    }
}

// Visual Effect Blur for transparent background
struct VisualEffectBlur: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}

#Preview {
    ContentView()
        .environmentObject(SpotifyService())
        .environmentObject(LyricsService())
        .frame(width: 350, height: 500)
}
