import Foundation
import Combine

struct Track: Equatable {
    let title: String
    let artist: String
    let album: String

    static func == (lhs: Track, rhs: Track) -> Bool {
        return lhs.title == rhs.title && lhs.artist == rhs.artist
    }
}

class SpotifyService: ObservableObject {
    @Published var currentTrack: Track?
    @Published var isPlaying: Bool = false
    @Published var error: String?

    private var timer: Timer?

    init() {
        startMonitoring()
    }

    deinit {
        stopMonitoring()
    }

    func startMonitoring() {
        // Check every 2 seconds
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.fetchCurrentTrack()
        }

        // Initial fetch
        fetchCurrentTrack()
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }

    private func fetchCurrentTrack() {
        let script = """
        tell application "Spotify"
            if it is running then
                if player state is playing then
                    set trackName to name of current track
                    set artistName to artist of current track
                    set albumName to album of current track
                    return trackName & "|||" & artistName & "|||" & albumName & "|||PLAYING"
                else
                    return "|||PAUSED"
                end if
            else
                return "|||NOT_RUNNING"
            end if
        end tell
        """

        executeAppleScript(script) { [weak self] result in
            guard let self = self else { return }

            DispatchQueue.main.async {
                if let output = result {
                    let components = output.components(separatedBy: "|||")

                    if components.count >= 4 && components[3] == "PLAYING" {
                        let newTrack = Track(
                            title: components[0],
                            artist: components[1],
                            album: components[2]
                        )

                        if self.currentTrack != newTrack {
                            self.currentTrack = newTrack
                        }

                        self.isPlaying = true
                        self.error = nil
                    } else if components.contains("PAUSED") {
                        self.isPlaying = false
                    } else if components.contains("NOT_RUNNING") {
                        self.error = "Spotify is not running"
                        self.isPlaying = false
                    }
                } else {
                    self.error = "Cannot connect to Spotify"
                }
            }
        }
    }

    private func executeAppleScript(_ script: String, completion: @escaping (String?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            var error: NSDictionary?

            if let scriptObject = NSAppleScript(source: script) {
                let output = scriptObject.executeAndReturnError(&error)

                if error != nil {
                    completion(nil)
                } else {
                    completion(output.stringValue)
                }
            } else {
                completion(nil)
            }
        }
    }
}
