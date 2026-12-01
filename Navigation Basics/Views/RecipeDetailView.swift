
import SwiftUI

struct RecipeDetailView: View {

    let recipe: Recipe

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Recipe Image
                Group {
                    if let imageData = recipe.imageData,
                       let uiImage = UIImage(data: imageData) {

                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()

                    } else {
                        ZStack {
                            Color.appSecondaryBackground

                            Image(systemName: "fork.knife")
                                .font(.largeTitle)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .frame(height: 230)
                .frame(maxWidth: .infinity)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Recipe Name
                VStack(alignment: .leading, spacing: 8) {

                    Text(recipe.name)
                        .font(.largeTitle.bold())

                    Text(recipe.description)
                        .foregroundColor(.secondary)
                }

                // Recipe Information
                HStack {
                    infoItem("Prep Time", value: recipe.prepTime)

                    Spacer()
                    
                    infoItem("Cooking Time", value: recipe.cookingTime)
                    
                    Spacer()

                    infoItem("Servings", value: "\(recipe.servings)")
                }
                .padding()
                .background(Color.appSecondaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: 14))

                // Ingredients
                VStack(alignment: .leading, spacing: 12) {

                    Text("Ingredients")
                        .font(.title2.bold())

                    ForEach(
                        Array(recipe.ingredients.enumerated()),
                        id: \.offset
                    ) { index, ingredient in

                        HStack(alignment: .top) {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .padding(.top, 7)

                            Text(ingredient)
                        }
                    }
                }

                Divider()

                // Instructions
                VStack(alignment: .leading, spacing: 10) {

                    Text("Instructions")
                        .font(.title2.bold())

                    Text(recipe.instructions)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
        }
        .background(Color.appBackground)
        .navigationTitle("Recipe")
        .navigationBarTitleDisplayMode(.inline)
    }

    func infoItem(_ title: String, value: String) -> some View {

        VStack(alignment: .leading, spacing: 5) {

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)

            Text(value)
                .font(.headline)
        }
    }
}

// Preview
#Preview {
    NavigationStack {
        RecipeDetailView(
            recipe: Recipe(
                id: UUID().uuidString,
                name: "Creamy Tomato Pasta",
                imageURL: "",
                category: "Dinner",
                cookingTime: "30 min",
                ingredients: [
                    "Pasta",
                    "Tomatoes",
                    "Cream",
                    "Garlic"
                ],
                description: "A delicious homemade pasta.",
                prepTime: "10 min",
                servings: 2,
                instructions: "1. Cook pasta.\n2. Prepare sauce.\n3. Combine.",
                imageData: nil
            )
        )
    }
}
