
import SwiftUI

struct ContentView: View {

    @AppStorage("selectedTheme") private var selectedTheme = "system"

    var body: some View {
        TabView {

            // Home
            HomePageView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            // Search
            SearchView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }

            // Create
            CreateView()
                .tabItem {
                    Label("Create", systemImage: "plus.circle.fill")
                }

            // Favorites
            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart.fill")
                }

            // Settings
            LoginView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .preferredColorScheme(
            selectedTheme == "light" ? .light :
            selectedTheme == "dark" ? .dark : nil
        )
    }
}

#Preview {
    ContentView()
}
