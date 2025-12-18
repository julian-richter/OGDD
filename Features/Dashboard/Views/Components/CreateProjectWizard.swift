import SwiftUI
import SwiftData

struct CreateProjectWizard: View {
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) var dismiss

    let onProjectCreated: ((Game) -> Void)?

    @State private var projectName = ""
    @State private var selectedEngine: Engine = .unrealEngine
    @State private var selectedLanguages: Set<String> = []
    @State private var description = ""
    @State private var selectedGenre: Genre? = nil
    @State private var selectedPlatforms: Set<Platform> = []
    @State private var themes: [String] = []
    @State private var newTheme = ""
    @State private var artStyle = ""

    let availableLanguages = ["C#", "C++", "GDScript", "BluePrint"]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Project Name", text: $projectName)
                } header: {
                    Text("Project Details")
                } footer: {
                    if projectName.isEmpty {
                        Text("Required")
                            .foregroundStyle(.red)
                    }
                }

                Section("Game Engine") {
                    Picker("Engine", selection: $selectedEngine) {
                        ForEach(Engine.allCases, id: \.self) { engine in
                            Text(engine.displayName).tag(engine)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Programming Languages") {
                    ForEach(availableLanguages, id: \.self) { language in
                        Toggle(language, isOn: Binding(
                            get: { selectedLanguages.contains(language) },
                            set: { isSelected in
                                if isSelected {
                                    selectedLanguages.insert(language)
                                } else {
                                    selectedLanguages.remove(language)
                                }
                            }
                        ))
                    }
                }

                Section("Description") {
                    TextEditor(text: $description)
                        .frame(minHeight: 80)
                }

                Section("Genre") {
                    Picker("Genre", selection: $selectedGenre) {
                        Text("None").tag(nil as Genre?)
                        ForEach(Genre.allCases, id: \.self) { genre in
                            Text(genre.displayName).tag(genre as Genre?)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Target Platforms") {
                    ForEach(Platform.allCases, id: \.self) { platform in
                        Toggle(platform.displayName, isOn: Binding(
                            get: { selectedPlatforms.contains(platform) },
                            set: { isSelected in
                                if isSelected {
                                    selectedPlatforms.insert(platform)
                                } else {
                                    selectedPlatforms.remove(platform)
                                }
                            }
                        ))
                    }
                }

                Section("Themes") {
                    VStack(spacing: 12) {
                        HStack {
                            TextField("Add theme", text: $newTheme)
                            Button(action: {
                                if !newTheme.isEmpty && !themes.contains(newTheme) {
                                    themes.append(newTheme)
                                    newTheme = ""
                                }
                            }) {
                                Image(systemName: "plus.circle.fill")
                            }
                            .disabled(newTheme.isEmpty)
                        }

                        if !themes.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(themes, id: \.self) { theme in
                                        HStack(spacing: 4) {
                                            Text(theme)
                                                .font(.caption)
                                            Button(action: {
                                                themes.removeAll { $0 == theme }
                                            }) {
                                                Image(systemName: "xmark.circle.fill")
                                                    .font(.caption)
                                            }
                                        }
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(.tint.opacity(0.1))
                                        .clipShape(.capsule)
                                    }
                                }
                            }
                        }
                    }
                }

                Section("Art Style") {
                    TextField("e.g., Pixel Art, 3D Realistic, Cartoon", text: $artStyle)
                }
            }
            .navigationTitle("Create New Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: dismiss.callAsFunction)
                }
                ToolbarItem(placement: .confirmationAction) {
                        Button("Create") {
                            let newGame = Game(
                                name: projectName,
                                engine: selectedEngine,
                                programmingLanguages: Array(selectedLanguages),
                                description: description.isEmpty ? nil : description,
                                genre: selectedGenre,
                                targetPlatforms: Array(selectedPlatforms),
                                themes: themes,
                                artStyle: artStyle.isEmpty ? nil : artStyle
                            )
                            modelContext.insert(newGame)
                            onProjectCreated?(newGame)
                            dismiss()
                        }
                    .disabled(projectName.isEmpty)
                }
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Game.self, configurations: config)

    return CreateProjectWizard(onProjectCreated: nil)
        .modelContainer(container)
}
