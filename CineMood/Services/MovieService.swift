import Foundation
import Combine

@MainActor
final class MovieService: ObservableObject {
    @Published var movies: [TMDBMovie] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var usingDemoData: Bool = false

    private var bearerToken: String {
        ProcessInfo.processInfo.environment["TMDB_TOKEN"]?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    func fetchPopularMovies() async {
        await loadMovies(endpoint: "https://api.themoviedb.org/3/movie/popular?language=es-MX&page=1")
    }

    func searchMovies(query: String) async {
        let cleanQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanQuery.isEmpty else {
            await fetchPopularMovies()
            return
        }
        guard let encoded = cleanQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return }
        await loadMovies(endpoint: "https://api.themoviedb.org/3/search/movie?query=\(encoded)&language=es-MX&page=1")
    }

    private func loadMovies(endpoint: String) async {
        guard !bearerToken.isEmpty else {
            usingDemoData = true
            errorMessage = nil
            movies = Self.demoCatalog
            return
        }

        guard let url = URL(string: endpoint) else { return }

        isLoading = true
        errorMessage = nil
        usingDemoData = false

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(bearerToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                errorMessage = "No se pudo conectar con TMDB. Revisa tu conexión o credencial."
                isLoading = false
                return
            }

            let decoded = try JSONDecoder().decode(TMDBResponse.self, from: data)
            movies = decoded.results
        } catch {
            errorMessage = "Sin conexión a internet. Tus películas guardadas siguen disponibles en Colección."
        }

        isLoading = false
    }

    func downloadPosterData(from url: URL?) async -> Data? {
        guard let url else { return nil }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return data
        } catch {
            return nil
        }
    }

    static let demoCatalog: [TMDBMovie] = [
        TMDBMovie(
            id: 157336,
            title: "Interstellar",
            overview: "Un grupo de exploradores viaja a través de un agujero de gusano para asegurar la supervivencia de la humanidad.",
            releaseDate: "2014-11-05",
            posterPath: nil,
            genreIDs: [878, 18],
            voteAverage: 8.4
        ),
        TMDBMovie(
            id: 693134,
            title: "Dune: Parte Dos",
            overview: "Paul Atreides se une a los Fremen para vengar la destrucción de su familia mientras enfrenta un destino inevitable.",
            releaseDate: "2024-02-27",
            posterPath: nil,
            genreIDs: [878, 12],
            voteAverage: 8.2
        ),
        TMDBMovie(
            id: 569094,
            title: "Spider-Man: A través del Spider-Verso",
            overview: "Miles Morales es catapultado a través del multiverso donde encuentra a un equipo encargado de proteger su existencia.",
            releaseDate: "2023-05-31",
            posterPath: nil,
            genreIDs: [16, 28],
            voteAverage: 8.4
        ),
        TMDBMovie(
            id: 872585,
            title: "Oppenheimer",
            overview: "La historia del físico estadounidense J. Robert Oppenheimer y su papel en el desarrollo de la bomba atómica.",
            releaseDate: "2023-07-19",
            posterPath: nil,
            genreIDs: [18],
            voteAverage: 8.1
        )
    ]
}
