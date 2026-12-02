
import SwiftUI
import CoreData

struct HomeView: View {

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    @AppStorage("accentTheme") private var accentTheme: String = AppTheme.morado.rawValue
    @AppStorage("userName") private var userName: String = "Cinéfilo"
    @AppStorage("currentUserEmail") private var currentUserEmail: String = ""

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Movie.title, ascending: true)],
        animation: .default
    )
    private var allMovies: FetchedResults<Movie>

    private var movies: [Movie] {
        allMovies.filter { ($0.ownerEmail ?? "") == currentUserEmail }
    }

    private var themeColor: Color {
        AppTheme(rawValue: accentTheme)?.color ?? .indigo
    }

    private let backgroundColor = Color(red: 0.035, green: 0.025, blue: 0.065)
    private let cardColor = Color(red: 0.085, green: 0.065, blue: 0.125)

    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 26) {
                    header
                    welcomeBanner
                    statsSection
                    recentMoviesSection
                    rouletteBanner
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 30)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 7) {
                    Image(systemName: "sparkles.tv.fill")
                        .foregroundStyle(themeColor)

                    Text("SHAKE & WATCH")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .tracking(2)
                        .foregroundStyle(.white)
                }

                Text("Tu universo cinematográfico")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.5))
            }

            Spacer()

            ZStack {
                Circle()
                    .fill(themeColor.opacity(0.18))
                    .frame(width: 43, height: 43)

                Image(systemName: "film")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(themeColor)
            }
            .overlay {
                Circle()
                    .stroke(themeColor.opacity(0.35), lineWidth: 1)
            }
        }
    }

    // MARK: - Welcome

    private var welcomeBanner: some View {
        ZStack(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: 27)
                .fill(
                    LinearGradient(
                        colors: [
                            themeColor,
                            themeColor.opacity(0.72),
                            Color(red: 0.18, green: 0.08, blue: 0.30)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Circle()
                .fill(.white.opacity(0.07))
                .frame(width: 190, height: 190)
                .offset(x: 65, y: 75)

            Image(systemName: "popcorn.fill")
                .font(.system(size: 95))
                .foregroundStyle(.white.opacity(0.12))
                .rotationEffect(.degrees(-15))
                .offset(x: -12, y: -10)

            VStack(alignment: .leading, spacing: 13) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                    Text("BIENVENIDO DE NUEVO")
                }
                .font(.system(size: 10, weight: .bold))
                .tracking(1.5)
                .foregroundStyle(.white.opacity(0.8))

                Text("Hola, \(userName)")
                    .font(.system(size: 29, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text("¿Qué historia quieres descubrir hoy?")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white.opacity(0.88))
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 7) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 10))

                    Text("Tu próxima película comienza aquí")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(.white.opacity(0.17))
                .clipShape(Capsule())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(23)
        }
        .frame(minHeight: 205)
        .clipShape(RoundedRectangle(cornerRadius: 27))
        .overlay {
            RoundedRectangle(cornerRadius: 27)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        }
        .shadow(color: themeColor.opacity(0.22), radius: 20, x: 0, y: 10)
    }

    // MARK: - Statistics

    private var statsSection: some View {
        let total = movies.count
        let pending = movies.filter { $0.status == "Pendiente" }.count
        let watched = movies.filter { $0.status == "Vista" }.count
        let favorites = movies.filter { $0.isFavorite }.count

        let columns = verticalSizeClass == .compact
            ? [GridItem(.flexible()), GridItem(.flexible()),
               GridItem(.flexible()), GridItem(.flexible())]
            : [GridItem(.flexible()), GridItem(.flexible())]

        return VStack(alignment: .leading, spacing: 15) {
            sectionHeading(
                title: "Tu actividad",
                subtitle: "Tu mundo de películas en números"
            )

            LazyVGrid(columns: columns, spacing: 12) {
                metricCard(
                    title: "Guardadas",
                    value: total,
                    icon: "film.stack.fill",
                    color: themeColor
                )

                metricCard(
                    title: "Por ver",
                    value: pending,
                    icon: "clock.fill",
                    color: .orange
                )

                metricCard(
                    title: "Vistas",
                    value: watched,
                    icon: "checkmark.seal.fill",
                    color: .green
                )

                metricCard(
                    title: "Favoritas",
                    value: favorites,
                    icon: "heart.fill",
                    color: .pink
                )
            }
        }
    }

    private func metricCard(
        title: String,
        value: Int,
        icon: String,
        color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 36, height: 36)
                    .background(color.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Spacer()

                Image(systemName: "arrow.up.right")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white.opacity(0.25))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("\(value)")
                    .font(.system(size: 27, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.52))
            }
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 19))
        .overlay {
            RoundedRectangle(cornerRadius: 19)
                .stroke(.white.opacity(0.06), lineWidth: 1)
        }
    }

    // MARK: - Recent movies

    private var recentMoviesSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(alignment: .bottom) {
                sectionHeading(
                    title: "Mi biblioteca",
                    subtitle: "Tus películas guardadas"
                )

                Spacer()

                Text("\(movies.count) títulos")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(themeColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(themeColor.opacity(0.13))
                    .clipShape(Capsule())
            }

            if movies.isEmpty {
                emptyLibrary
            } else {
                let gridColumns = verticalSizeClass == .compact
                    ? [GridItem(.flexible()), GridItem(.flexible())]
                    : [GridItem(.flexible())]

                LazyVGrid(columns: gridColumns, spacing: 12) {
                    ForEach(Array(movies.prefix(6))) { movie in
                        NavigationLink(destination: MovieDetailView(movie: movie)) {
                            movieCard(movie)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func movieCard(_ movie: Movie) -> some View {
        HStack(spacing: 13) {
            Group {
                if let data = movie.posterData,
                   let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        Rectangle()
                            .fill(themeColor.opacity(0.17))

                        Image(systemName: "film.fill")
                            .font(.title2)
                            .foregroundStyle(themeColor)
                    }
                }
            }
            .frame(width: 65, height: 91)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 7) {
                Text(movie.title ?? "Sin título")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Text("\(movie.genre ?? "General") • \(String(movie.releaseYear))")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.48))
                    .lineLimit(1)

                HStack(spacing: 5) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.orange)

                    Text(String(format: "%.1f", movie.rating))
                        .foregroundStyle(.white.opacity(0.85))

                    Spacer()

                    Text(movie.status ?? "Pendiente")
                        .foregroundStyle(themeColor)
                }
                .font(.system(size: 10, weight: .semibold))
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white.opacity(0.3))
        }
        .padding(11)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 17))
        .overlay {
            RoundedRectangle(cornerRadius: 17)
                .stroke(.white.opacity(0.06), lineWidth: 1)
        }
    }

    private var emptyLibrary: some View {
        VStack(spacing: 13) {
            ZStack {
                Circle()
                    .fill(themeColor.opacity(0.12))
                    .frame(width: 72, height: 72)

                Image(systemName: "popcorn.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(themeColor)
            }

            Text("Tu cine está esperando")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)

            Text("Todavía no tienes películas guardadas. Explora el catálogo y agrega tus favoritas.")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.5))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 20)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(.white.opacity(0.06), lineWidth: 1)
        }
    }

    // MARK: - Roulette promotion

    private var rouletteBanner: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "iphone.gen3.radiowaves.left.and.right")
                    .font(.system(size: 25, weight: .semibold))
                    .foregroundStyle(themeColor)

                VStack(alignment: .leading, spacing: 4) {
                    Text("¿No sabes qué ver?")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)

                    Text("Agita tu iPhone y deja que la ruleta decida.")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.5))
                }

                Spacer()

                Image(systemName: "sparkles")
                    .foregroundStyle(themeColor)
            }
        }
        .padding(17)
        .background(
            LinearGradient(
                colors: [themeColor.opacity(0.19), cardColor],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 19))
        .overlay {
            RoundedRectangle(cornerRadius: 19)
                .stroke(themeColor.opacity(0.2), lineWidth: 1)
        }
    }

    // MARK: - Reusable heading

    private func sectionHeading(
        title: String,
        subtitle: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text(subtitle)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.45))
        }
    }
}
