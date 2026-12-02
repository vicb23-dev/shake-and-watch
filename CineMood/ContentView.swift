
import SwiftUI
import CoreData

struct ContentView: View {

    @AppStorage("accentTheme")
    private var accentTheme: String = AppTheme.morado.rawValue

    private var themeColor: Color {
        AppTheme.current(from: accentTheme)
    }

    private let backgroundColor = Color(
        red: 0.035,
        green: 0.025,
        blue: 0.065
    )

    var body: some View {
        TabView {

            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Inicio", systemImage: "house.fill")
            }

            NavigationStack {
                DiscoverView()
            }
            .tabItem {
                Label("Explorar", systemImage: "safari.fill")
            }

            NavigationStack {
                LibraryView()
            }
            .tabItem {
                Label("Colección", systemImage: "square.stack.fill")
            }

            NavigationStack {
                RouletteView()
            }
            .tabItem {
                Label("Ruleta", systemImage: "dice.fill")
            }

            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label("Perfil", systemImage: "person.crop.circle.fill")
            }
        }
        .tint(themeColor)
        .toolbarBackground(
            backgroundColor,
            for: .tabBar
        )
        .toolbarBackground(
            .visible,
            for: .tabBar
        )
        .toolbarColorScheme(
            .dark,
            for: .tabBar
        )
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
        .environment(
            \.managedObjectContext,
            PersistenceController.preview.container.viewContext
        )
}
