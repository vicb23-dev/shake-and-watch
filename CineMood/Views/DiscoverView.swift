import SwiftUI
import CoreData

struct DiscoverView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Movie.createdAt, ascending: false)],
        animation: .default
    )
    private var savedMovies: FetchedResults<Movie>

    @AppStorage("accentTheme") private var accentTheme: String = AppTheme.morado.rawValue
    @StateObject private var service = MovieService()
    @State private var searchText: String = ""
    @State private var selectedGenre: String = "Todos"
    @State private var feedbackMessage: String?
    @State private var savingMovieID: Int?

    private var themeColor: Color {
        AppTheme.current(from: accentTheme)
    }

    private let genreFilters = [
        "Todos", "Acción", "Aventura", "Animación",
        "Ciencia Ficción", "Comedia", "Drama", "Terror"
    ]

    private var filteredCatalog: [TMDBMovie] {
        guard selectedGenre != "Todos" else { return service.movies }
        return service.movies.filter { $0.primaryGenreName == selectedGenre }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(genreFilters, id: \.self) { genre in
                        Button {
                            selectedGenre = genre
                        } label: {
                            Text(genre)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(selectedGenre == genre ? themeColor : Color.gray.opacity(0.2))
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
            }

            if service.usingDemoData {
                Text("Catálogo de prueba activo (configura TMDB_TOKEN en Edit Scheme para catálogo en vivo)")
                    .font(.caption2)
                    .foregroundStyle(.orange)
                    .padding(.horizontal)
                    .padding(.bottom, 6)
            }

            if service.isLoading {
                Spacer()
                ProgressView("Consultando TMDB...")
                Spacer()
            } else if let error = service.errorMessage {
                ContentUnavailableView(
                    "Error de conexión",
                    systemImage: "wifi.slash",
                    description: Text(error)
                )
            } else if filteredCatalog.isEmpty {
                ContentUnavailableView(
                    "Sin resultados",
                    systemImage: "film",
                    description: Text("Prueba con otro título o cambia el género seleccionado.")
                )
            } else {
                List {
                    ForEach(filteredCatalog) { movie in
                        TMDBMovieRow(
                            movie: movie,
                            themeColor: themeColor,
                            isAlreadySaved: isSavedInCoreData(tmdbID: movie.id),
                            isSaving: savingMovieID == movie.id
                        ) {
                            Task {
                                await saveFromTMDB(movie)
                            }
                        }
                    }

                    Section {
                        Text("Este producto utiliza la API de TMDB pero no está avalado ni certificado por TMDB.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Explorar")
        .searchable(text: $searchText, prompt: "Buscar película en TMDB...")
        .onSubmit(of: .search) {
            Task {
                await service.searchMovies(query: searchText)
            }
        }
        .onChange(of: searchText) { _, newValue in
            if newValue.isEmpty {
                Task {
                    await service.fetchPopularMovies()
                }
            }
        }
        .task {
            if service.movies.isEmpty {
                await service.fetchPopularMovies()
            }
        }
        .alert("Colección", isPresented: Binding(
            get: { feedbackMessage != nil },
            set: { if !$0 { feedbackMessage = nil } }
        )) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(feedbackMessage ?? "")
        }
    }

    private func isSavedInCoreData(tmdbID: Int) -> Bool {
        savedMovies.contains { $0.tmdbID == Int64(tmdbID) }
    }

    private func saveFromTMDB(_ item: TMDBMovie) async {
        guard !isSavedInCoreData(tmdbID: item.id) else {
            feedbackMessage = "Esta película ya está guardada en tu colección."
            return
        }

        savingMovieID = item.id
        let posterData = await service.downloadPosterData(from: item.posterURL)

        let newMovie = Movie(context: viewContext)
        newMovie.id = UUID()
        newMovie.tmdbID = Int64(item.id)
        newMovie.title = item.title
        newMovie.synopsis = item.overview.isEmpty ? "Sin sinopsis disponible." : item.overview
        newMovie.genre = item.primaryGenreName
        newMovie.releaseYear = item.releaseYearInt16
        newMovie.duration = 120
        newMovie.status = "Pendiente"
        newMovie.rating = 0.0
        newMovie.review = ""
        newMovie.isFavorite = false
        newMovie.posterData = posterData
        newMovie.createdAt = Date()

        do {
            try viewContext.save()
            feedbackMessage = "\"\(item.title)\" se agregó a tus Pendientes."
        } catch {
            feedbackMessage = "No se pudo guardar la película."
        }

        savingMovieID = nil
    }
}

struct TMDBMovieRow: View {
    let movie: TMDBMovie
    let themeColor: Color
    let isAlreadySaved: Bool
    let isSaving: Bool
    let onAddTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: movie.posterURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                default:
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.2))
                        .overlay {
                            Image(systemName: "film")
                                .foregroundStyle(themeColor)
                        }
                }
            }
            .frame(width: 58, height: 84)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 5) {
                Text(movie.title)
                    .font(.headline)
                    .lineLimit(2)

                Text("\(movie.primaryGenreName) • \(String(movie.releaseYearInt16))")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let vote = movie.voteAverage, vote > 0 {
                    Text(String(format: "TMDB ★ %.1f", vote))
                        .font(.caption2)
                        .foregroundStyle(.yellow)
                }
            }

            Spacer()

            Button(action: onAddTap) {
                if isSaving {
                    ProgressView()
                } else {
                    Image(systemName: isAlreadySaved ? "checkmark.circle.fill" : "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(isAlreadySaved ? .green : themeColor)
                }
            }
            .buttonStyle(.plain)
            .disabled(isAlreadySaved || isSaving)
        }
        .padding(.vertical, 4)
    }
}
