import SwiftUI

struct AppearanceSettings: View {

    @AppStorage("selectedTheme") private var selectedTheme = "system"

    var body: some View {

        VStack(alignment: .leading, spacing: 15) {

            Text("Appearance")
                .font(.headline)

            HStack {

                Label("App Theme", systemImage: "paintpalette")

                Spacer()

                Picker("", selection: $selectedTheme) {

                    Text("System").tag("system")
                    Text("Light").tag("light")
                    Text("Dark").tag("dark")

                }
                .pickerStyle(.menu)
            }
            .padding()
            .background(Color.appSecondaryBackground)
            .cornerRadius(12)
        }
        .padding()
    }
}
