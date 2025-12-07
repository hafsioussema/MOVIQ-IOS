import Foundation

struct TvdbMediaResult: Codable, Identifiable {
    let id: String
    let name: String
    let type: String?
    let poster: String?
}

struct TvdbCharacterResult: Codable, Identifiable {
    let id: Int
    let name: String?
    let image: String?
    let role: String?
}

struct TvdbSeason: Codable {
    let seasonNumber: Int
    let episodeCount: Int
}

struct TvdbSeriesDetails: Codable {
    let seasons: [TvdbSeason]
}
