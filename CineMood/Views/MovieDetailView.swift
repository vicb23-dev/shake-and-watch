import SwiftUI
import CoreData
import AVKit

struct MovieDetailView: View {
    @ObservedObject var movie: Movie
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @AppStorage("accentTheme") private var accentTheme: String = AppTheme.morado.rawValue

    @State private var showHeartBurst: Bool = false
    @State private var showingEditSheet: Bool = false
    @State private var player: AVPlayer?

    private var themeColor: Color {
        AppTheme(rawValue: accentTheme)?.color ?? .indigo
    }

    private var trailerURL: URL? {
        Bundle.main.url(forResource: "trailer", withExtension: "mp4")
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [themeColor.opacity(0.14), Color(.systemGroupedBackground)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                if verticalSizeClass == .compact {
                    // Vista horizontal (iPhone girado): 2 columnas
                    HStack(alignment: .top, spacing: 20) {
                        mediaColumn
                            .frame(maxWidth: .infinity)
                        detailsColumn
                            .frame(maxWidth: .infinity)
                    }
                    .padding()
                } else {
                    // Vista vertical: 1 columna
                    VStack(spacing: 18) {
                        mediaColumn
                        detailsColumn
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Detalle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Editar") {
                    showingEditSheet = true
                }
                .fontWeight(.semibold)
                .foregroundStyle(themeColor)
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            AddMovieView(movieToEdit: movie)
        }
        .onAppear {
            if player == nil, let url = trailerURL {
                player = AVPlayer(url: url)
            }
        }
        .onDisappear {
            player?.pause()
        }
    }

    private var mediaColumn: some View {
        VStack(spacing: 16) {
            ZStack {
                if let data = movie.posterData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: verticalSizeClass == .compact ? 220 : 300)
                        .clipped()
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 18)
                            .fill(themeColor.opacity(0.16))
                        VStack(spacing: 8) {
                            Image(systemName: "film.fill")
                                .font(.system(size: 48))
                                .foregroundStyle(themeColor)
                            Text("Doble toque para favorita")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: verticalSizeClass == .compact ? 220 : 300)
                }

                if showHeartBurst {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 72))
                        .foregroundStyle(.pink)
                        .shadow(color: .black.opacity(0.25), radius: 10)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
            .onTapGesture(count: 2) {
                toggleFavoriteWithAnimation()
            }

            if let player {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Tráiler oficial", systemImage: "play.rectangle.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(themeColor)

                    VideoPlayer(player: player)
                        .frame(height: 190)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(12)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.04), radius: 5, x: 0, y: 2)
            }
        }
    }

    private var detailsColumn: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Tarjeta principal de título y estado
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    Text(movie.title ?? "Sin título")
                        .font(.title2.bold())
                        .foregroundStyle(.primary)
                        .lineLimit(3)
                        .layoutPriority(1)

                    Spacer(minLength: 6)

                    Button {
                        toggleFavoriteWithAnimation()
                    } label: {
                        Image(systemName: movie.isFavorite ? "heart.fill" : "heart")
                            .font(.title2)
                            .foregroundStyle(movie.isFavorite ? .pink : .secondary)
                    }
                }

                HStack(spacing: 8) {
                    Text(movie.genre ?? "General")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(themeColor.opacity(0.15))
                        .foregroundStyle(themeColor)
                        .clipShape(Capsule())
                        .lineLimit(1)

                    Text("\(String(movie.releaseYear))")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    Text("• \(movie.duration) min")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Divider()

                HStack {
                    let isWatched = (movie.status == "Vista")
                    Label(
                        movie.status ?? "Pendiente",
                        systemImage: isWatched ? "checkmark.circle.fill" : "clock.fill"
                    )
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(isWatched ? .green : .orange)
                    .lineLimit(1)

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.orange)
                        Text(String(format: "%.1f / 5.0", movie.rating))
                            .font(.subheadline.bold())
                    }
                }

                if movie.tmdbID > 0 {
                    Label("Catálogo verificado TMDB", systemImage: "checkmark.seal.fill")
                        .font(.caption)
                        .foregroundStyle(themeColor)
                        .padding(.top, 2)
                }
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.04), radius: 5, x: 0, y: 2)

            // Tarjeta de sinopsis
            if let synopsis = movie.synopsis, !synopsis.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Sinopsis", systemImage: "text.alignleft")
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(synopsis)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.04), radius: 5, x: 0, y: 2)
            }

            // Tarjeta de reseña personal
            VStack(alignment: .leading, spacing: 8) {
                Label("Mi reseña personal", systemImage: "quote.bubble.fill")
                    .font(.headline)
                    .foregroundStyle(.primary)

                if let review = movie.review, !review.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(review)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text("Aún no has escrito una reseña. Toca Editar para agregar tus comentarios.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.04), radius: 5, x: 0, y: 2)
        }
    }

    private func toggleFavoriteWithAnimation() {
        movie.isFavorite.toggle()
        try? viewContext.save()

        if movie.isFavorite {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                showHeartBurst = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) {
                withAnimation(.easeOut(duration: 0.2)) {
                    showHeartBurst = false
                }
            }
        }
    }
}
