
import SwiftUI
import UIKit

struct FavoritesView: View {

    @AppStorage("currentUsername")
    private var currentUsername = ""

    @AppStorage("isLoggedIn")
    private var isLoggedIn = false

    @State private var favoriteRecipes: [TheMealDB.Meal] = []

    // Recipe detail sheet
    @State private var selectedRecipe: TheMealDB.Meal?

    // Editing state
    @State private var editMode: EditMode = .inactive

    private var isEditing: Bool {
        editMode == .active
    }

    private var favoritesKey: String {
        "favoriteRecipes_\(currentUsername)"
    }

    var body: some View {

        NavigationStack {

            VStack {

                if !isLoggedIn {

                    ContentUnavailableView(
                        "Please Log In",
                        systemImage: "lock.fill",
                        description: Text(
                            "Log in to view your saved recipes."
                        )
                    )

                } else if favoriteRecipes.isEmpty {

                    ContentUnavailableView(
                        "No Favorite Recipes",
                        systemImage: "heart.slash",
                        description: Text(
                            "Add recipes to your favorites by pressing the heart button"
                        )
                    )

                } else {
                    Text("Swipe right to view recipe.\nSwipe left to delete.\nLong press to reorder recipes.")
                        .font(.subheadline)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12)

                    List {

                        ForEach(favoriteRecipes) { recipe in

                            HStack(spacing: 12) {

                                AsyncImage(
                                    url: URL(string: recipe.strMealThumb ?? "")
                                ) { image in

                                    image
                                        .resizable()
                                        .scaledToFill()

                                } placeholder: {

                                    ProgressView()
                                }
                                .frame(width: 60, height: 60)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 8)
                                )

                                VStack(
                                    alignment: .leading,
                                    spacing: 4
                                ) {

                                    Text(recipe.strMeal)
                                        .font(.headline)

                                    Text(recipe.strCategory ?? "")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()
                            }
                            .contentShape(Rectangle())

                            // Independent long-press recognizer
                            .overlay {

                                RowLongPressRecognizer(
                                    isEnabled: !isEditing
                                ) {
                                    enterEditMode()
                                }
                            }

                            .listRowBackground(
                                Color.appSecondaryBackground
                            )

                            // Swipe left: Delete
                            .swipeActions(
                                edge: .trailing,
                                allowsFullSwipe: false
                            ) {

                                Button(role: .destructive) {
                                    removeFavorite(recipe)
                                } label: {

                                    Label(
                                        "Delete",
                                        systemImage: "trash"
                                    )
                                }
                                .disabled(isEditing)
                            }

                            // Swipe right: View recipe
                            .swipeActions(
                                edge: .leading,
                                allowsFullSwipe: true
                            ) {

                                Button {
                                    selectedRecipe = recipe
                                } label: {

                                    Label(
                                        "View",
                                        systemImage: "book.fill"
                                    )
                                }
                                .tint(.blue)
                                .disabled(isEditing)
                            }

                            // Only allow movement in Edit Mode
                            .moveDisabled(!isEditing)
                        }
                        .onMove(perform: moveFavorites)
                    }
                    .environment(\.editMode, $editMode)
                    .scrollContentBackground(.hidden)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.appBackground)

            .navigationTitle(
                isLoggedIn
                ? "\(currentUsername)'s Favorites"
                : "Favorites"
            )
            .navigationBarTitleDisplayMode(.inline)

            // Done button during Edit Mode
            .toolbar {

                ToolbarItem(placement: .topBarTrailing) {

                    if isEditing {

                        Button("Done") {
                            exitEditMode()
                        }
                        .fontWeight(.semibold)
                    }
                }
            }

            // Recipe detail sheet
            .sheet(item: $selectedRecipe) { recipe in

                RecipeDetailSheet(recipe: recipe)
            }

            .onAppear {
                loadFavorites()
            }

            .onChange(of: currentUsername) {
                exitEditMode()
                loadFavorites()
            }

            .onChange(of: isLoggedIn) {
                exitEditMode()
                loadFavorites()
            }
        }
    }

    // MARK: Enter Edit Mode

    private func enterEditMode() {

        guard editMode == .inactive else {
            return
        }

        withAnimation(.easeInOut(duration: 0.2)) {
            editMode = .active
        }
    }

    // MARK: Exit Edit Mode

    private func exitEditMode() {

        withAnimation(.easeInOut(duration: 0.2)) {
            editMode = .inactive
        }

        saveFavorites()
    }

    // MARK: Load Favorites

    private func loadFavorites() {

        guard isLoggedIn,
              !currentUsername.isEmpty,
              let data = UserDefaults.standard.data(
                forKey: favoritesKey
              ),
              let decoded = try? JSONDecoder().decode(
                [TheMealDB.Meal].self,
                from: data
              )
        else {
            favoriteRecipes = []
            return
        }

        favoriteRecipes = decoded
    }

    // MARK: Remove Favorite

    private func removeFavorite(
        _ recipe: TheMealDB.Meal
    ) {

        favoriteRecipes.removeAll {
            $0.id == recipe.id
        }

        saveFavorites()
    }

    // MARK: Reorder Favorites

    private func moveFavorites(
        from source: IndexSet,
        to destination: Int
    ) {

        favoriteRecipes.move(
            fromOffsets: source,
            toOffset: destination
        )

        saveFavorites()
    }

    // MARK: Save Favorites

    private func saveFavorites() {

        guard isLoggedIn,
              !currentUsername.isEmpty
        else {
            return
        }

        if let data = try? JSONEncoder().encode(
            favoriteRecipes
        ) {

            UserDefaults.standard.set(
                data,
                forKey: favoritesKey
            )
        }
    }
}

// MARK: - Independent Long Press Recognizer

struct RowLongPressRecognizer: UIViewRepresentable {

    var isEnabled: Bool
    var onLongPress: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onLongPress: onLongPress)
    }

    func makeUIView(context: Context) -> UIView {

        let view = UIView()
        view.backgroundColor = .clear

        let recognizer = UILongPressGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleLongPress(_:))
        )

        recognizer.minimumPressDuration = 0.5
        recognizer.allowableMovement = 15
        recognizer.cancelsTouchesInView = false
        recognizer.delaysTouchesBegan = false
        recognizer.delegate = context.coordinator
        recognizer.isEnabled = isEnabled

        view.addGestureRecognizer(recognizer)

        return view
    }

    func updateUIView(
        _ uiView: UIView,
        context: Context
    ) {

        context.coordinator.onLongPress = onLongPress

        uiView.gestureRecognizers?.forEach { recognizer in
            recognizer.isEnabled = isEnabled
        }
    }

    class Coordinator: NSObject, UIGestureRecognizerDelegate {

        var onLongPress: () -> Void

        init(onLongPress: @escaping () -> Void) {
            self.onLongPress = onLongPress
        }

        @objc func handleLongPress(
            _ recognizer: UILongPressGestureRecognizer
        ) {

            if recognizer.state == .began {
                onLongPress()
            }
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {

            return true
        }
    }
}

#Preview {
    FavoritesView()
}
