import Foundation

struct TMDBResponse: Codable {
    let results: [TMDBMovie]
}

struct TMDBMovie: Identifiable, Codable {
    let id: Int
    let title: String
    let overview: String
    let releaseDate: String?
    let posterPath: String?
    let genreIDs: [Int]?
    let voteAverage: Double?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case overview
        case releaseDate = "release_date"
        case posterPath = "poster_path"
        case genreIDs = "genre_ids"
        case voteAverage = "vote_average"
    }

    var posterURL: URL? {
        guard let posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(posterPath)")
    }

    var releaseYearInt16: Int16 {
        guard let releaseDate,
              let yearString = releaseDate.split(separator: "-").first,
              let year = Int16(yearString) else {
            return 2024
        }
        return year
    }

    var primaryGenreName: String {
        guard let firstID = genreIDs?.first else { return "Acción" }
        return TMDBGenreMap.name(for: firstID)
    }
}

enum TMDBGenreMap {
    static let genres: [Int: String] = [
        28: "Acción",
        12: "Aventura",
        16: "Animación",
        35: "Comedia",
        18: "Drama",
        14: "Fantasía",
        27: "Terror",
        9648: "Misterio",
        10749: "Romance",
        878: "Ciencia Ficción"
    ]

    static func name(for id: Int) -> String {
        genres[id] ?? "Acción"
    }
}
