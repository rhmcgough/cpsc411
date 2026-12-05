// RecipeDetailSheet.swift
//
// Portable detail sheet that is used in multiple views.
//
// Based on MovieDetailSheet introduced in Lab04.


import SwiftUI

struct RecipeDetailSheet: View {

    let recipe: TheMealDB.Meal

    @Environment(\.dismiss) private var dismiss

    @State private var detail: TheMealDB.MealDetail?
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {

        Group {

            if isLoading {

                LoadingView(
                    isLoading: true,
                    errorMessage: nil
                )

            } else if let errorMessage {

                LoadingView(
                    isLoading: false,
                    errorMessage: errorMessage,
                    retryAction: {
                        Task {
                            await loadRecipe()
                        }
                    }
                )

            } else if let detail {

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {

                        AsyncImage(
                            url: URL(string: recipe.strMealThumb ?? "")
                        ) { image in
                            image
                                .resizable()
                                .scaledToFill()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(height: 220)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        Text(recipe.strMeal)
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("Category: \(detail.fields["strCategory"] ?? "N/A")")

                        Text("Area: \(detail.fields["strArea"] ?? "N/A")")

                        Text("Ingredients")
                            .font(.headline)

                        Text(
                            detail.ingredients
                                .map { "• \($0.measure) \($0.name)" }
                                .joined(separator: "\n")
                        )

                        Text("Instructions")
                            .font(.headline)

                        Text(
                            detail.fields["strInstructions"]
                                ?? "No instructions available."
                        )

                        Button("Close") {
                            dismiss()
                        }
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding()
                }
            }
        }
        .presentationBackground(Color.appSecondaryBackground)
        .task(id: recipe.id) {
            await loadRecipe()
        }
    }

    // MARK: - Load Recipe

    @MainActor
    private func loadRecipe() async {

        isLoading = true
        errorMessage = nil
        detail = nil

        defer {
            isLoading = false
        }

        do {
            // TEMPORARY: Simulate a slow API response
            //try await Task.sleep(for: .seconds(3))
            
            // TEMPORARY: Simulate network failure
            //throw URLError(.notConnectedToInternet)
            
            let result = try await TheMealDB.shared.lookupMeal(
                id: recipe.id
            )

            guard !Task.isCancelled else { return }

            detail = result

        } catch {

            guard !Task.isCancelled else { return }

            errorMessage = "Couldn't load this recipe. Check your internet connection and try again."
        }
    }
}
