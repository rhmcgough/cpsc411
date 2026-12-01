import Foundation

struct Recipe: Identifiable, Codable {

    let id: String
    var userID: String?
    let name: String
    let imageURL: String
    let category: String
    let cookingTime: String
    let ingredients: [String]

    // Additional recipe information
    var description: String
    var prepTime: String
    var servings: Int
    var instructions: String

    // User uploaded image
    var imageData: Data?
}

