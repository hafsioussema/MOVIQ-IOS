import Foundation

final class YouTubeService {
    static let shared = YouTubeService()
    private init() {}
    
    func fetchMovieReviews(movieName: String) async throws -> [YouTubeVideo] {
        let payload: [String: Any] = ["movie_name": movieName]
        let body = try JSONSerialization.data(withJSONObject: payload)
        let videos: [YouTubeVideo] = try await APIService.shared.makeRequest(
            endpoint: "/youtube/movie-reviews",
            method: "POST",
            body: body
        )
        return videos
    }
    
    func fetchSeriesRecaps(seriesName: String, season: Int, episode: Int?) async throws -> [YouTubeVideo] {
        var payload: [String: Any] = [
            "series_name": seriesName,
            "season": season
        ]
        if let episode {
            payload["episode"] = episode
        }
        let body = try JSONSerialization.data(withJSONObject: payload)
        let videos: [YouTubeVideo] = try await APIService.shared.makeRequest(
            endpoint: "/youtube/series-recaps",
            method: "POST",
            body: body
        )
        return videos
    }
}

