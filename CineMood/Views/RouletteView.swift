import SwiftUI
import CoreData
import AudioToolbox
import UIKit

struct RouletteView: View {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @AppStorage("accentTheme") private var accentTheme: String = AppTheme.morado.rawValue

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Movie.title, ascending: true)],
        predicate: NSPredicate(format: "status == %@", "Pendiente"),
        animation: .default
    )
    private var pendingMovies: FetchedResults<Movie>

    @StateObject private var motion = MotionManager()
    @State private var selectedMovie: Movie?
    @State private var rotationAngle: Double = 0
    @State private var isSpinning: Bool = false

    private var themeColor: Color {
        AppTheme(rawValue: accentTheme)?.color ?? .indigo
    }

    var body: some View {
        NavigationStack {
            ZStack {
                if let movie = selectedMovie {
                    fullScreenResultView(for: movie)
                        .transition(.opacity.combined(with: .scale(scale: 1.03)))
                } else {
                    initialRouletteView
                        .transition(.opacity)
                }

                if isSpinning {
                    spinningOverlay
                }
            }
            .animation(.easeInOut(duration: 0.35), value: selectedMovie)
            .toolbar(selectedMovie == nil ? .visible : .hidden, for: .navigationBar)
            .navigationTitle("Ruleta")
            .onAppear {
                motion.startMonitoring()
            }
            .onDisappear {
                motion.stopMonitoring()
            }
            .onChange(of: motion.isShaken) { _, shaken in
                if shaken {
                    motion.isShaken = false
                    spinRoulette()
                }
            }
        }
    }

    private var initialRouletteView: some View {
        ZStack {
            LinearGradient(
                colors: [themeColor.opacity(0.16), Color(.systemGroupedBackground)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                if verticalSizeClass == .compact {
                    HStack(alignment: .center, spacing: 24) {
                        wheelGraphic
                            .frame(maxWidth: .infinity)
                        initialControls
                            .frame(maxWidth: .infinity)
                    }
                    .padding()
                } else {
                    VStack(spacing: 24) {
                        wheelGraphic
                        initialControls
                    }
                    .padding()
                }
            }
        }
    }

    private var wheelGraphic: some View {
        ZStack {
            Circle()
                .fill(
                    AngularGradient(
                        colors: [
                            themeColor,
                            themeColor.opacity(0.65),
                            .orange.opacity(0.85),
                            .pink.opacity(0.85),
                            themeColor
                        ],
                        center: .center
                    )
                )
                .frame(width: 215, height: 215)
                .shadow(color: themeColor.opacity(0.28), radius: 14, x: 0, y: 6)
                .rotationEffect(.degrees(rotationAngle))

            Circle()
                .fill(Color(.secondarySystemGroupedBackground))
                .frame(width: 142, height: 142)

            VStack(spacing: 4) {
                Image(systemName: "iphone.radiowaves.left.and.right")
                    .font(.title)
                    .foregroundStyle(themeColor)
                Text("\(pendingMovies.count)")
                    .font(.title2.bold())
                    .foregroundStyle(.primary)
                Text("Pendientes")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 8)
    }

    private var initialControls: some View {
        VStack(spacing: 16) {
            VStack(spacing: 6) {
                Text("¿No sabes qué ver?")
                    .font(.title3.bold())
                    .foregroundStyle(.primary)

                Text("Agita tu iPhone o presiona el botón para elegir al azar entre tus películas pendientes.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button {
                spinRoulette()
            } label: {
                Label(isSpinning ? "Girando..." : "Girar ruleta", systemImage: "dice.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(pendingMovies.isEmpty ? Color.gray : themeColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .disabled(pendingMovies.isEmpty || isSpinning)

            if pendingMovies.isEmpty {
                Text("No tienes películas marcadas como Pendiente en tu colección.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func fullScreenResultView(for movie: Movie) -> some View {
        GeometryReader { geo in
            ZStack {
                if let data = movie.posterData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                } else {
                    LinearGradient(
                        colors: [themeColor, themeColor.opacity(0.65), Color(.systemBackground)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .overlay(
                        Image(systemName: "film.fill")
                            .font(.system(size: 110))
                            .foregroundStyle(.white.opacity(0.22))
                            .offset(y: -60)
                    )
                }

                LinearGradient(
                    colors: [
                        .black.opacity(0.25),
                        .clear,
                        .black.opacity(0.55),
                        .black.opacity(0.92)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack {
                    HStack {
                        Label("¡Película elegida!", systemImage: "sparkles")
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(.ultraThinMaterial)
                            .foregroundStyle(.white)
                            .clipShape(Capsule())

                        Spacer()

                        Button {
                            withAnimation {
                                selectedMovie = nil
                            }
                        } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.subheadline.bold())
                                .padding(10)
                                .background(.ultraThinMaterial)
                                .foregroundStyle(.white)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 54)

                    Spacer()

                    if verticalSizeClass == .compact {
                        HStack(alignment: .bottom, spacing: 16) {
                            movieOverlayInfo(for: movie)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            bottomShakeActions(for: movie)
                                .frame(maxWidth: 260)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                    } else {
                        VStack(alignment: .leading, spacing: 14) {
                            movieOverlayInfo(for: movie)
                            bottomShakeActions(for: movie)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 22)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
        .ignoresSafeArea()
    }

    private func movieOverlayInfo(for movie: Movie) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(movie.genre ?? "General")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(themeColor)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                    .lineLimit(1)

                Text("\(String(movie.releaseYear)) • \(movie.duration) min")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(1)

                HStack(spacing: 3) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                    Text(String(format: "%.1f", movie.rating))
                        .foregroundStyle(.white)
                }
                .font(.caption.bold())
            }

            Text(movie.title ?? "Sin título")
                .font(.title.bold())
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)
        }
    }

    private func bottomShakeActions(for movie: Movie) -> some View {
        VStack(spacing: 12) {
            NavigationLink(destination: MovieDetailView(movie: movie)) {
                Label("Ver ficha", systemImage: "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(themeColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }

            Button {
                spinRoulette()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "iphone.radiowaves.left.and.right")
                        .symbolEffect(.bounce, value: selectedMovie)
                    Text("Agita otra vez para otra película")
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                .foregroundStyle(.white.opacity(0.95))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(.white.opacity(0.16))
                .clipShape(Capsule())
            }
        }
    }

    private var spinningOverlay: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.3)
                Text("Eligiendo película...")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            .padding(24)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }

    private func spinRoulette() {
        guard !pendingMovies.isEmpty, !isSpinning else { return }
        isSpinning = true

        // Sonido de inicio de giro (clics rápidos)
        for step in 0..<5 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(step) * 0.14) {
                AudioServicesPlaySystemSound(1104)
            }
        }

        withAnimation(.easeOut(duration: 0.8)) {
            rotationAngle += 720
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            if pendingMovies.count > 1, let current = selectedMovie {
                let alternatives = pendingMovies.filter { $0.objectID != current.objectID }
                selectedMovie = alternatives.randomElement() ?? pendingMovies.randomElement()
            } else {
                selectedMovie = pendingMovies.randomElement()
            }

            // Sonido de resultado + vibración física en el iPhone
            AudioServicesPlaySystemSound(1025)
            UINotificationFeedbackGenerator().notificationOccurred(.success)

            isSpinning = false
        }
    }
}
