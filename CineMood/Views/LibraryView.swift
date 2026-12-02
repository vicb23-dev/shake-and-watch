import SwiftUI
import CoreData

struct LibraryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @AppStorage("accentTheme") private var accentTheme: String = AppTheme.morado.rawValue

    @AppStorage("currentUserEmail") private var currentUserEmail: String = ""

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Movie.title, ascending: true)],
        animation: .default
    )
    private var allMovies: FetchedResults<Movie>

    private var movies: [Movie] {
        allMovies.filter { ($0.ownerEmail ?? "") == currentUserEmail }
    }
    @State private var searchText: String = ""
    @State private var selectedFilter: String = "Todas"
    @State private var showingAddSheet: Bool = false
    @State private var movieToDelete: Movie?

    private let filters = ["Todas", "Pendiente", "Vista", "Favoritas"]

    private var themeColor: Color {
        AppTheme(rawValue: accentTheme)?.color ?? .indigo
    }

    private var filteredMovies: [Movie] {
        movies.filter { movie in
            let matchesFilter: Bool
            switch selectedFilter {
            case "Pendiente":
                matchesFilter = (movie.status == "Pendiente")
            case "Vista":
                matchesFilter = (movie.status == "Vista")
            case "Favoritas":
                matchesFilter = movie.isFavorite
            default:
                matchesFilter = true
            }

            let title = movie.title ?? ""
            let genre = movie.genre ?? ""
            let matchesSearch = searchText.isEmpty
                || title.localizedCaseInsensitiveContains(searchText)
                || genre.localizedCaseInsensitiveContains(searchText)

            return matchesFilter && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [themeColor.opacity(0.14), Color(.systemGroupedBackground)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 12) {
                    summaryHeader
                    filterBar

                    if filteredMovies.isEmpty {
                        emptyStateView
                    } else {
                        List {
                            ForEach(filteredMovies) { movie in
                                ZStack {
                                    NavigationLink(destination: MovieDetailView(movie: movie)) {
                                        EmptyView()
                                    }
                                    .opacity(0)

                                    MovieCollectionCard(movie: movie, themeColor: themeColor)
                                }
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                    Button {
                                        toggleFavorite(movie)
                                    } label: {
                                        Label(
                                            movie.isFavorite ? "Quitar" : "Favorita",
                                            systemImage: movie.isFavorite ? "heart.slash.fill" : "heart.fill"
                                        )
                                    }
                                    .tint(.pink)
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        movieToDelete = movie
                                    } label: {
                                        Label("Eliminar", systemImage: "trash.fill")
                                    }
                                }
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
                }
            }
            .navigationTitle("Mi Colección")
            .searchable(text: $searchText, prompt: "Buscar por título o género")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Label("Agregar", systemImage: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(themeColor)
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddMovieView()
            }
            .alert(
                "Eliminar película",
                isPresented: Binding(
                    get: { movieToDelete != nil },
                    set: { if !$0 { movieToDelete = nil } }
                )
            ) {
                Button("Cancelar", role: .cancel) {
                    movieToDelete = nil
                }
                Button("Eliminar", role: .destructive) {
                    if let movie = movieToDelete {
                        deleteMovie(movie)
                    }
                }
            } message: {
                Text("¿Seguro que deseas eliminar \"\(movieToDelete?.title ?? "esta película")\" de tu colección?")
            }
        }
    }

    private var summaryHeader: some View {
        let total = movies.count
        let watched = movies.filter { $0.status == "Vista" }.count
        let pending = movies.filter { $0.status == "Pendiente" }.count
        let favorites = movies.filter { $0.isFavorite }.count

        return HStack(spacing: 10) {
            statPill(title: "Total", count: total, icon: "film.stack", color: themeColor)
            statPill(title: "Pendientes", count: pending, icon: "clock.fill", color: .orange)
            statPill(title: "Vistas", count: watched, icon: "checkmark.circle.fill", color: .green)
            statPill(title: "Favoritas", count: favorites, icon: "heart.fill", color: .pink)
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
    }

    private func statPill(title: String, count: Int, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundStyle(color)
                Text("\(count)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.primary)
            }
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filters, id: \.self) { filter in
                    let isSelected = (selectedFilter == filter)
                    Button {
                        withAnimation(.snappy) {
                            selectedFilter = filter
                        }
                    } label: {
                        Text(filter)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(isSelected ? themeColor : Color(.secondarySystemGroupedBackground))
                            .foregroundStyle(isSelected ? .white : .primary)
                            .clipShape(Capsule())
                            .shadow(color: .black.opacity(0.04), radius: 3, x: 0, y: 1)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "popcorn.fill")
                .font(.system(size: 52))
                .foregroundStyle(themeColor.opacity(0.8))

            Text(movies.isEmpty ? "Tu colección está vacía" : "Sin coincidencias")
                .font(.title3.bold())
                .multilineTextAlignment(.center)

            Text(movies.isEmpty
                 ? "Toca el botón + arriba a la derecha para registrar tu primera película."
                 : "Prueba cambiando el filtro seleccionado o el texto de búsqueda.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            if movies.isEmpty {
                Button {
                    showingAddSheet = true
                } label: {
                    Label("Agregar película", systemImage: "plus")
                        .font(.subheadline.bold())
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(themeColor)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                .padding(.top, 4)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private func toggleFavorite(_ movie: Movie) {
        withAnimation {
            movie.isFavorite.toggle()
            try? viewContext.save()
        }
    }

    private func deleteMovie(_ movie: Movie) {
        withAnimation {
            viewContext.delete(movie)
            try? viewContext.save()
            movieToDelete = nil
        }
    }
}

private struct MovieCollectionCard: View {
    @ObservedObject var movie: Movie
    let themeColor: Color

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            if let data = movie.posterData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 70, height: 102)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(themeColor.opacity(0.15))
                    Image(systemName: "film.fill")
                        .font(.title2)
                        .foregroundStyle(themeColor)
                }
                .frame(width: 70, height: 102)
            }

            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .top, spacing: 8) {
                    Text(movie.title ?? "Sin título")
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .layoutPriority(1)

                    Spacer(minLength: 4)

                    if movie.isFavorite {
                        Image(systemName: "heart.fill")
                            .font(.subheadline)
                            .foregroundStyle(.pink)
                    }
                }

                HStack(spacing: 6) {
                    Text(movie.genre ?? "General")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(themeColor.opacity(0.15))
                        .foregroundStyle(themeColor)
                        .clipShape(Capsule())
                        .lineLimit(1)

                    Text("\(String(movie.releaseYear)) • \(movie.duration) min")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }

                if let review = movie.review, !review.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(review)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                HStack {
                    let isWatched = (movie.status == "Vista")
                    Label(
                        movie.status ?? "Pendiente",
                        systemImage: isWatched ? "checkmark.circle.fill" : "clock.fill"
                    )
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(isWatched ? Color.green.opacity(0.15) : Color.orange.opacity(0.15))
                    .foregroundStyle(isWatched ? .green : .orange)
                    .clipShape(Capsule())
                    .lineLimit(1)

                    Spacer()

                    HStack(spacing: 3) {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.orange)
                        Text(String(format: "%.1f", movie.rating))
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                    }
                    .font(.caption)
                }
                .padding(.top, 2)
            }
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}
