import Foundation
import Combine

class LyricsService: ObservableObject {
    @Published var lyrics: String = ""
    @Published var isLoading: Bool = false
    @Published var error: String?

    private var cancellables = Set<AnyCancellable>()

    func fetchLyrics(for track: Track) {
        isLoading = true
        error = nil

        // Try multiple lyrics APIs
        fetchFromLyricsOvh(artist: track.artist, title: track.title)
    }

    private func fetchFromLyricsOvh(artist: String, title: String) {
        let baseURL = "https://api.lyrics.ovh/v1"
        let encodedArtist = artist.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? ""
        let encodedTitle = title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? ""

        guard let url = URL(string: "\(baseURL)/\(encodedArtist)/\(encodedTitle)") else {
            DispatchQueue.main.async {
                self.error = "Invalid URL"
                self.isLoading = false
            }
            return
        }

        URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: LyricsResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }

                self.isLoading = false

                if case .failure(let error) = completion {
                    // Try alternative API
                    self.fetchFromLrclib(artist: artist, title: title)
                    print("Lyrics.ovh error: \(error)")
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }

                self.lyrics = response.lyrics.trimmingCharacters(in: .whitespacesAndNewlines)
                self.error = nil
            }
            .store(in: &cancellables)
    }

    private func fetchFromLrclib(artist: String, title: String) {
        let baseURL = "https://lrclib.net/api/get"
        let encodedArtist = artist.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let encodedTitle = title.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""

        guard let url = URL(string: "\(baseURL)?artist_name=\(encodedArtist)&track_name=\(encodedTitle)") else {
            DispatchQueue.main.async {
                self.error = "Could not fetch lyrics"
                self.isLoading = false
            }
            return
        }

        URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: LrclibResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }

                self.isLoading = false

                if case .failure = completion {
                    self.error = "Lyrics not found"
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }

                // Prefer synced lyrics, fall back to plain lyrics
                if let syncedLyrics = response.syncedLyrics, !syncedLyrics.isEmpty {
                    self.lyrics = self.removeLRCTimestamps(syncedLyrics)
                } else if let plainLyrics = response.plainLyrics {
                    self.lyrics = plainLyrics.trimmingCharacters(in: .whitespacesAndNewlines)
                }
                self.error = nil
            }
            .store(in: &cancellables)
    }

    private func removeLRCTimestamps(_ lrc: String) -> String {
        // Remove [00:00.00] style timestamps from synced lyrics
        let pattern = "\\[\\d{2}:\\d{2}\\.\\d{2}\\]"

        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return lrc
        }

        let range = NSRange(lrc.startIndex..., in: lrc)
        let cleanedLyrics = regex.stringByReplacingMatches(in: lrc, range: range, withTemplate: "")

        return cleanedLyrics
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
    }

    func clearLyrics() {
        lyrics = ""
        error = nil
    }
}

struct LyricsResponse: Codable {
    let lyrics: String
}

struct LrclibResponse: Codable {
    let plainLyrics: String?
    let syncedLyrics: String?
}
