import SwiftUI
import CoreData
import PhotosUI

struct AddMovieView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @AppStorage("accentTheme") private var accentTheme: String = AppTheme.morado.rawValue

    var movieToEdit: Movie?

    @State private var title: String = ""
    @State private var genre: String = "Acción"
    @State private var releaseYearText: String = "2024"
    @State private var durationText: String = "120"
    @State private var status: String = "Pendiente"
    @State private var rating: Double = 4.0
    @State private var review: String = ""
    @State private var synopsis: String = ""
    @State private var watchedDate: Date = Date()
    @State private var isFavorite: Bool = false

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var posterData: Data?
    @State private var showValidationError: Bool = false

    private let genres = ["Acción", "Aventura", "Ciencia Ficción", "Comedia", "Drama", "Fantasía", "Suspenso", "Terror", "Animación"]
    private let statuses = ["Pendiente", "Vista"]

    private var themeColor: Color {
        AppTheme(rawValue: accentTheme)?.color ?? .indigo
    }

    private var isFromAPI: Bool {
        (movieToEdit?.tmdbID ?? 0) > 0
    }

    var body: some View {
        NavigationStack {
            Form {
                if isFromAPI {
                    Section {
                        Label(
                            "Película importada de TMDB: los datos oficiales están protegidos, pero puedes editar tu estado, calificación y reseña.",
                            systemImage: "lock.shield.fill"
                        )
                        .font(.caption)
                        .foregroundStyle(themeColor)
                    }
                }

                Section("Portada") {
                    HStack(spacing: 16) {
                        if let posterData, let uiImage = UIImage(data: posterData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 72, height: 104)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        } else {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(themeColor.opacity(0.15))
                                .frame(width: 72, height: 104)
                                .overlay(
                                    Image(systemName: "photo.fill")
                                        .font(.title2)
                                        .foregroundStyle(themeColor)
                                )
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                Label("Elegir de galería", systemImage: "photo.on.rectangle")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(isFromAPI ? .secondary : themeColor)
                            }
                            .disabled(isFromAPI)

                            Text("Selecciona una imagen para identificar la película en tu colección.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Información general") {
                    TextField("Título de la película", text: $title)
                        .disabled(isFromAPI)

                    Picker("Género", selection: $genre) {
                        ForEach(genres, id: \.self) { g in
                            Text(g).tag(g)
                        }
                    }
                    .disabled(isFromAPI)

                    HStack {
                        Text("Año")
                        Spacer()
                        TextField("2024", text: $releaseYearText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                            .disabled(isFromAPI)
                    }

                    HStack {
                        Text("Duración (min)")
                        Spacer()
                        TextField("120", text: $durationText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                            .disabled(isFromAPI)
                    }
                }

                Section("Mi seguimiento") {
                    Picker("Estado", selection: $status) {
                        ForEach(statuses, id: \.self) { s in
                            Text(s).tag(s)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle("Marcar como favorita", isOn: $isFavorite)
                        .tint(.pink)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Calificación")
                            Spacer()
                            Text(String(format: "%.1f ★", rating))
                                .fontWeight(.semibold)
                                .foregroundStyle(.orange)
                        }
                        Slider(value: $rating, in: 1...5, step: 0.5)
                            .tint(.orange)
                    }
                }

                Section("Sinopsis y reseña") {
                    TextField("Sinopsis breve (opcional)", text: $synopsis, axis: .vertical)
                        .lineLimit(2...4)
                        .disabled(isFromAPI)

                    TextField("Escribe tu opinión o reseña personal...", text: $review, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(movieToEdit == nil ? "Nueva película" : "Editar película")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        saveMovie()
                    }
                    .fontWeight(.bold)
                    .foregroundStyle(themeColor)
                }
            }
            .onAppear {
                loadMovieDataIfEditing()
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data),
                       let compressed = uiImage.jpegData(compressionQuality: 0.7) {
                        posterData = compressed
                    }
                }
            }
            .alert("Título requerido", isPresented: $showValidationError) {
                Button("Entendido", role: .cancel) { }
            } message: {
                Text("Por favor escribe el nombre de la película antes de guardar.")
            }
        }
    }

    private func loadMovieDataIfEditing() {
        guard let movie = movieToEdit else { return }
        title = movie.title ?? ""
        genre = movie.genre ?? "Acción"
        releaseYearText = String(movie.releaseYear)
        durationText = String(movie.duration)
        status = movie.status ?? "Pendiente"
        rating = movie.rating
        review = movie.review ?? ""
        synopsis = movie.synopsis ?? ""
        isFavorite = movie.isFavorite
        posterData = movie.posterData
    }

    private func saveMovie() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            showValidationError = true
            return
        }

        let targetMovie = movieToEdit ?? Movie(context: viewContext)

        if !isFromAPI {
            targetMovie.title = trimmedTitle
            targetMovie.genre = genre
            targetMovie.releaseYear = Int16(releaseYearText) ?? 2024
            targetMovie.duration = Int16(durationText) ?? 120
            targetMovie.synopsis = synopsis.trimmingCharacters(in: .whitespacesAndNewlines)
            targetMovie.posterData = posterData
        }

        targetMovie.status = status
        targetMovie.isFavorite = isFavorite
        targetMovie.rating = rating
        targetMovie.review = review.trimmingCharacters(in: .whitespacesAndNewlines)
        targetMovie.watchedDate = watchedDate

        try? viewContext.save()
        dismiss()
    }
}
