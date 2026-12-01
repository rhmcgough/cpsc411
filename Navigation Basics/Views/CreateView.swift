
import SwiftUI
import PhotosUI

struct CreateView: View {
    @AppStorage("currentUsername")
    private var currentUsername = ""

    @AppStorage("isLoggedIn")
    private var isLoggedIn = false

    @StateObject private var store = CreatedRecipes()

    @State private var selectedSection = "Create Recipe"

    // Recipe form fields
    @State private var name = ""
    @State private var description = ""
    @State private var prepTime = ""
    @State private var cookTime = ""
    @State private var servings = ""
    @State private var ingredients = ""
    @State private var instructions = ""

    // Photo picker
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var imageData: Data?

    // Alerts
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    // Success State
    @State private var showSuccess = false

    let accentColor = Color.appAccentColor

    var body: some View {
        NavigationStack {

            Group {

                if !isLoggedIn {

                    ContentUnavailableView(
                        "Please Log In",
                        systemImage: "lock.fill",
                        description: Text(
                            "Log in to create and manage your own recipes."
                        )
                    )

                } else {

                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {

                            // Header
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("My Kitchen")
                                        .font(.largeTitle.bold())

                                    Spacer()

                                    Image(systemName: "chef.hat")
                                        .font(.title)
                                        .foregroundColor(accentColor)
                                }

                                Text("What are we cooking?")
                                    .font(.title2.bold())

                                Text("Create, organize, and explore your own recipes.")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }

                            // Section selector
                            HStack(spacing: 12) {
                                sectionButton("Create Recipe")
                                sectionButton("My Recipes")
                            }

                            if selectedSection == "Create Recipe" {
                                createRecipeSection
                            } else {
                                myRecipesSection
                            }
                        }
                        .padding()
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.appBackground)
            .navigationBarHidden(true)

            .onChange(of: currentUsername) {
                store.loadRecipes()
            }

            .onChange(of: isLoggedIn) {
                store.loadRecipes()
            }

            .overlay {
                if showSuccess {
                    ZStack {
                        Color.black.opacity(0.35)
                            .ignoresSafeArea()

                        CreateSuccessView(
                            isShowing: $showSuccess
                        ) {
                            selectedSection = "My Recipes"
                        }
                    }
                    .transition(.opacity)
                    .zIndex(1)
                }
            }

            .alert("Recipe", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
        }
        .onChange(of: selectedPhoto) { _, newValue in
            Task {
                imageData = try? await newValue?.loadTransferable(type: Data.self)
            }
        }
    }


    // MARK: - Section Buttons

    func sectionButton(_ title: String) -> some View {
        Button {
            selectedSection = title
        } label: {
            Text(title)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    selectedSection == title
                    ? accentColor
                    : Color.appSecondaryBackground
                )
                .foregroundColor(
                    selectedSection == title
                    ? .white
                    : .primary
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Create Recipe

    var createRecipeSection: some View {
        VStack(alignment: .leading, spacing: 16) {

            Text("Create a Recipe")
                .font(.title2.bold())

            // Photo picker
            PhotosPicker(
                selection: $selectedPhoto,
                matching: .images
            ) {
                VStack(spacing: 10) {
                    if let imageData,
                       let uiImage = UIImage(data: imageData) {

                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 140)
                            .frame(maxWidth: .infinity)
                            .clipped()

                    } else {
                        Image(systemName: "photo.badge.plus")
                            .font(.largeTitle)

                        Text("Add Recipe Photo")
                            .font(.subheadline)
                    }
                }
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity)
                .frame(height: 140)
                .background(Color.appSecondaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }

            recipeField(
                "Recipe Name",
                placeholder: "e.g. Homemade Pasta",
                text: $name
            )

            recipeField(
                "Description",
                placeholder: "Describe your recipe...",
                text: $description
            )

            HStack(spacing: 10) {
                recipeField("Prep Time", placeholder: "20 min", text: $prepTime)

                recipeField("Cook Time", placeholder: "30 min", text: $cookTime)

                recipeField("Servings", placeholder: "2", text: $servings)
            }

            recipeField(
                "Ingredients",
                placeholder: "Enter ingredients...",
                text: $ingredients,
                height: 120
            )

            recipeField(
                "Instructions",
                placeholder: "Write your cooking instructions...",
                text: $instructions,
                height: 150
            )

            Button {
                saveRecipe()
            } label: {
                Text("Save Recipe")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    // MARK: - My Recipes

    var myRecipesSection: some View {
        VStack(alignment: .leading, spacing: 16) {

            HStack {
                Text("My Recipes")
                    .font(.title2.bold())

                Spacer()

                Text("\(store.recipes.count) Recipes")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            if store.recipes.isEmpty {

                VStack(spacing: 12) {
                    Image(systemName: "book.closed")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)

                    Text("No recipes yet")
                        .font(.headline)

                    Text("Your saved recipes will appear here.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 50)

            } else {

                LazyVGrid(
                    columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ],
                    spacing: 16
                ) {
                    ForEach(store.recipes) { recipe in

                        NavigationLink {
                            RecipeDetailView(recipe: recipe)
                        } label: {
                            RecipeCard(
                                name: recipe.name,
                                time: recipe.cookingTime,
                                imageData: recipe.imageData,
                                onDelete: {
                                    store.deleteRecipe(recipe)
                                }
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Reusable Input

    func recipeField(
        _ title: String,
        placeholder: String,
        text: Binding<String>,
        height: CGFloat = 50
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.subheadline.bold())

            if height > 50 {

                ZStack(alignment: .topLeading) {

                    if text.wrappedValue.isEmpty {
                        Text(placeholder)
                            .foregroundColor(.secondary.opacity(0.7))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                    }

                    TextEditor(text: text)
                        .scrollContentBackground(.hidden)
                        .padding(6)
                }
                .frame(height: height)
                .background(Color.appSecondaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            } else {

                TextField(placeholder, text: text)
                    .padding()
                    .frame(height: height)
                    .background(Color.appSecondaryBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }


    // MARK: - Save Recipe
    
    func saveRecipe() {
        
        guard isLoggedIn else {
            return
        }

        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            alertMessage = "Please enter a recipe name."
            showAlert = true
            return
        }

        let ingredientList = ingredients
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        let newRecipe = Recipe(
            id: UUID().uuidString,
            name: name,
            imageURL: "",
            category: "Uncategorized",
            cookingTime: cookTime,
            ingredients: ingredientList,
            description: description,
            prepTime: prepTime,
            servings: Int(servings) ?? 1,
            instructions: instructions,
            imageData: imageData
        )

        store.addRecipe(newRecipe)

        // Clear form
        name = ""
        description = ""
        prepTime = ""
        cookTime = ""
        servings = ""
        ingredients = ""
        instructions = ""
        imageData = nil
        selectedPhoto = nil

        withAnimation(.easeInOut(duration: 0.3)) {
            showSuccess = true
        }
    }

}

// MARK: - Recipe Card

struct RecipeCard: View {

    let name: String
    let time: String
    let imageData: Data?

    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            Group {
                if let imageData,
                   let uiImage = UIImage(data: imageData) {

                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()

                } else {
                    ZStack {
                        Color.primary.opacity(0.05)

                        Image(systemName: "fork.knife")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .frame(height: 110)
            .frame(maxWidth: .infinity)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 12))

            HStack(alignment: .top) {

                VStack(alignment: .leading, spacing: 5) {
                    Text(name)
                        .font(.headline)
                        .lineLimit(2)

                    Text(time.isEmpty ? "No cook time" : time)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer(minLength: 0)

                Menu {
                    Button(role: .destructive, action: onDelete) {
                        Label("Delete Recipe", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundColor(.secondary)
                        .padding(6)
                        .contentShape(Rectangle())
                }
            }
        }
        .padding(8)
        .background(Color.appSecondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}


#Preview {
    CreateView()
}
