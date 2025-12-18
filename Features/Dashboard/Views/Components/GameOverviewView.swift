import SwiftUI
import SwiftData

struct GameOverviewView: View {
    @Bindable var game: Game
    @Environment(\.modelContext) var modelContext
    @State private var isEditing = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header with Edit Button
                HStack {
                    Spacer()
                    Button(isEditing ? "Done" : "Edit") {
                        isEditing.toggle()
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(.horizontal)

                if isEditing {
                    editView
                } else {
                    readOnlyView
                }
            }
            .padding()
        }
    }

    private var readOnlyView: some View {
        VStack(spacing: 24) {
            // Basic Info Card
            CardView(title: "Basic Information") {
                VStack(alignment: .leading, spacing: 16) {
                    InfoRow(label: "Name", value: game.name)
                    InfoRow(label: "Engine", value: game.engine.displayName)
                    
                    if let genre = game.genre {
                        InfoRow(label: "Genre", value: genre.displayName)
                    }

                    if !game.targetPlatforms.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Platforms")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)

                            HStack {
                                ForEach(game.targetPlatforms, id: \.self) { platform in
                                    Text(platform.displayName)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(.blue.opacity(0.1))
                                        .foregroundStyle(.blue)
                                        .clipShape(.capsule)
                                }
                            }
                        }
                    }

                    if !game.programmingLanguages.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Programming Languages")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)

                            HStack {
                                ForEach(game.programmingLanguages, id: \.self) { language in
                                    Text(language)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(.green.opacity(0.1))
                                        .foregroundStyle(.green)
                                        .clipShape(.capsule)
                                }
                            }
                        }
                    }

                    if !game.themes.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Themes")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)

                            HStack {
                                ForEach(game.themes, id: \.self) { theme in
                                    Text(theme)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(.purple.opacity(0.1))
                                        .foregroundStyle(.purple)
                                        .clipShape(.capsule)
                                }
                            }
                        }
                    }

                    if let artStyle = game.artStyle {
                        InfoRow(label: "Art Style", value: artStyle)
                    }

                    if !game.gameplayMechanics.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Gameplay Mechanics")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)

                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(game.gameplayMechanics, id: \.self) { mechanic in
                                    Text("• \(mechanic)")
                                        .font(.body)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }

            // Description Card
            if let description = game.gameDescription {
                CardView(title: "Description") {
                    Text(description)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }

            // Statistics Card
            CardView(title: "Statistics") {
                VStack(alignment: .leading, spacing: 12) {
                    StatRow(label: "Characters", value: "\(game.characters.count)")
                    StatRow(label: "Levels", value: "\(game.levels.count)")
                    StatRow(label: "Chapters", value: "\(game.chapters.count)")
                    StatRow(label: "Documents", value: "\(game.documents.count)")
                    StatRow(label: "Images", value: "\(game.images.count)")
                    StatRow(label: "Created", value: game.createdDate.formatted(date: .abbreviated, time: .omitted))
                    StatRow(label: "Last Modified", value: game.lastModified.formatted(date: .abbreviated, time: .omitted))
                }
            }
        }
    }

    private var editView: some View {
        Form {
            Section("Basic Information") {
                TextField("Game Name", text: $game.name)

                Picker("Engine", selection: $game.engine) {
                    ForEach(Engine.allCases, id: \.self) { engine in
                        Text(engine.displayName).tag(engine)
                    }
                }

                Picker("Genre", selection: $game.genre) {
                    Text("None").tag(nil as Genre?)
                    ForEach(Genre.allCases, id: \.self) { genre in
                        Text(genre.displayName).tag(genre as Genre?)
                    }
                }
            }

            Section("Platforms") {
                ForEach(Platform.allCases, id: \.self) { platform in
                    Toggle(platform.displayName, isOn: Binding(
                        get: { game.targetPlatforms.contains(platform) },
                        set: { isSelected in
                            if isSelected {
                                game.targetPlatforms.append(platform)
                            } else {
                                game.targetPlatforms.removeAll { $0 == platform }
                            }
                        }
                    ))
                }
            }

            Section("Programming Languages") {
                TextField("Add language", text: .constant(""))
                    .disabled(true)
                // TODO: Add language management
            }

            Section("Themes") {
                ThemeEditorView(themes: $game.themes)
            }

            Section("Art Style") {
                TextField("Art Style", text: Binding(
                    get: { game.artStyle ?? "" },
                    set: { game.artStyle = $0.isEmpty ? nil : $0 }
                ))
            }

            Section("Gameplay Mechanics") {
                MechanicsEditorView(mechanics: $game.gameplayMechanics)
            }

            Section("Description") {
                TextEditor(text: Binding(
                    get: { game.gameDescription ?? "" },
                    set: { game.gameDescription = $0.isEmpty ? nil : $0 }
                ))
                .frame(minHeight: 100)
            }
        }
    }
}

struct CardView<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .padding(.bottom, 4)

            content
        }
        .padding()
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }
}

struct StatRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

struct ThemeEditorView: View {
    @Binding var themes: [String]
    @State private var newTheme = ""

    var body: some View {
        VStack(spacing: 8) {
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
                ForEach(themes, id: \.self) { theme in
                    HStack {
                        Text(theme)
                        Spacer()
                        Button(action: {
                            themes.removeAll { $0 == theme }
                        }) {
                            Image(systemName: "trash")
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
        }
    }
}

struct MechanicsEditorView: View {
    @Binding var mechanics: [String]
    @State private var newMechanic = ""

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                TextField("Add mechanic", text: $newMechanic)
                Button(action: {
                    if !newMechanic.isEmpty && !mechanics.contains(newMechanic) {
                        mechanics.append(newMechanic)
                        newMechanic = ""
                    }
                }) {
                    Image(systemName: "plus.circle.fill")
                }
                .disabled(newMechanic.isEmpty)
            }

            if !mechanics.isEmpty {
                ForEach(mechanics, id: \.self) { mechanic in
                    HStack {
                        Text(mechanic)
                        Spacer()
                        Button(action: {
                            mechanics.removeAll { $0 == mechanic }
                        }) {
                            Image(systemName: "trash")
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
        }
    }
}