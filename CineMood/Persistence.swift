import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext

        let sampleMovies: [(title: String, genre: String, year: Int16, duration: Int16, status: String, rating: Double, review: String, isFav: Bool, synopsis: String)] = [
            (
                "Interstellar",
                "Ciencia Ficción",
                2014,
                169,
                "Vista",
                5.0,
                "Una obra maestra visual y emocional sobre el tiempo y la familia.",
                true,
                "Un equipo de exploradores viaja a través de un agujero de gusano en el espacio en un intento por garantizar la supervivencia de la humanidad."
            ),
            (
                "Dune: Parte Dos",
                "Ciencia Ficción",
                2024,
                166,
                "Pendiente",
                0.0,
                "",
                true,
                "Paul Atreides se une a Chani y a los Fremen mientras busca venganza contra los conspiradores que destruyeron a su familia."
            ),
            (
                "Spider-Man: A través del Spider-Verso",
                "Animación",
                2023,
                140,
                "Pendiente",
                0.0,
                "",
                false,
                "Miles Morales emprende una aventura a través del multiverso junto a Gwen Stacy y un nuevo equipo de Spider-Personas."
            )
        ]

        for item in sampleMovies {
            let newMovie = Movie(context: viewContext)
            newMovie.id = UUID()
            newMovie.title = item.title
            newMovie.genre = item.genre
            newMovie.releaseYear = item.year
            newMovie.duration = item.duration
            newMovie.status = item.status
            newMovie.rating = item.rating
            newMovie.review = item.review
            newMovie.isFavorite = item.isFav
            newMovie.synopsis = item.synopsis
            newMovie.watchedDate = item.status == "Vista" ? Date() : nil
            newMovie.createdAt = Date()
        }

        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Error al cargar datos de vista previa: \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "CineMood")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Error al cargar Core Data: \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
