import SwiftUI
import Combine

@MainActor
class CreatedRecipes: ObservableObject {

    @AppStorage("currentUsername")
    private var currentUsername = ""

    @AppStorage("isLoggedIn")
    private var isLoggedIn = false

    @Published var recipes: [Recipe] = []

    private var storageKey: String {
        "createdRecipes_\(currentUsername)"
    }

    init() {
        loadRecipes()
    }

    func loadRecipes() {

        guard isLoggedIn,
              !currentUsername.isEmpty,
              let data = UserDefaults.standard.data(
                forKey: storageKey
              ),
              let decoded = try? JSONDecoder().decode(
                [Recipe].self,
                from: data
              )
        else {
            recipes = []
            return
        }

        recipes = decoded
    }

    func addRecipe(_ recipe: Recipe) {

        guard isLoggedIn,
              !currentUsername.isEmpty
        else {
            return
        }

        var newRecipe = recipe

        // Associate recipe with current user
        newRecipe.userID = currentUsername

        recipes.append(newRecipe)

        saveRecipes()
    }

    func deleteRecipe(_ recipe: Recipe) {

        recipes.removeAll {
            $0.id == recipe.id
        }

        saveRecipes()
    }

    private func saveRecipes() {

        guard isLoggedIn,
              !currentUsername.isEmpty
        else {
            return
        }

        if let data = try? JSONEncoder().encode(recipes) {

            UserDefaults.standard.set(
                data,
                forKey: storageKey
            )
        }
    }
}
