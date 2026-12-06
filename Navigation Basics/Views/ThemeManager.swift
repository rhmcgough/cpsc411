import SwiftUI
import Combine

class ThemeManager: ObservableObject {

    @AppStorage("selectedTheme") private var selectedTheme = "system"

    var colorScheme: ColorScheme? {
        switch selectedTheme {
        case "light":
            return .light
        case "dark":
            return .dark
        default:
            return nil
        }
    }

    func setTheme(_ theme: String) {
        selectedTheme = theme
        objectWillChange.send()
    }

    var currentTheme: String {
        selectedTheme
    }
}
