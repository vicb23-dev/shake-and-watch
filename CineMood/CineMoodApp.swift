import SwiftUI
import CoreData

@main
struct CineMoodApp: App {
    let persistenceController = PersistenceController.shared
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @AppStorage("currentUserEmail") private var currentUserEmail: String = ""

    var body: some Scene {
        WindowGroup {
            Group {
                if isLoggedIn && !currentUserEmail.isEmpty {
                    ContentView()
                } else {
                    LoginView()
                }
            }
            .environment(\.managedObjectContext, persistenceController.container.viewContext)
            .animation(.easeInOut(duration: 0.3), value: isLoggedIn)
        }
    }
}
