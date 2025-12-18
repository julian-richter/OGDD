import SwiftUI
import SwiftData

struct GameCharactersView: View {
    @Bindable var game: Game
    @Environment(\.modelContext) var modelContext
    @State private var showingAddCharacter = false
    @State private var navigationPath = NavigationPath()
    @State private var searchText = ""
    
    var filteredCharacters: [GameCharacter] {
        if searchText.isEmpty {
            return game.characters.sorted { $0.name < $1.name }
        }
        return game.characters.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
            .sorted { $0.name < $1.name }
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Card
                    headerCard
                    
                    // Search Bar
                    if !game.characters.isEmpty {
                        searchBar
                    }
                    
                    // Characters Grid/List
                    if game.characters.isEmpty {
                        emptyState
                    } else if filteredCharacters.isEmpty {
                        noResultsState
                    } else {
                        charactersGrid
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationDestination(for: GameCharacter.self) { character in
                CharacterDetailView(character: character, game: game)
            }
        }
        .sheet(isPresented: $showingAddCharacter) {
            NewCharacterSheet(game: game, onCreated: { character in
                navigationPath.append(character)
            })
        }
    }
    
    // MARK: - Header Card
    private var headerCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Characters")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("\(game.characters.count) total")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Button {
                showingAddCharacter = true
            } label: {
                Image(systemName: "plus")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(.blue.gradient)
                    .clipShape(Circle())
            }
        }
        .padding()
        .background(.background)
        .clipShape(.rect(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            
            TextField("Search characters...", text: $searchText)
            
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(12)
        .background(.background)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    // MARK: - Characters Grid
    private var charactersGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            ForEach(filteredCharacters) { character in
                NavigationLink(value: character) {
                    CharacterCard(character: character)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.3.fill")
                .font(.system(size: 60))
                .foregroundStyle(.blue.opacity(0.5))
            
            Text("No Characters Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Create your first character to bring your game's story to life")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Button {
                showingAddCharacter = true
            } label: {
                Label("Create Character", systemImage: "plus")
                    .fontWeight(.semibold)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .background(.background)
        .clipShape(.rect(cornerRadius: 16))
    }
    
    // MARK: - No Results State
    private var noResultsState: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            
            Text("No Results")
                .font(.headline)
            
            Text("No characters match '\(searchText)'")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .background(.background)
        .clipShape(.rect(cornerRadius: 16))
    }
}

// MARK: - Character Card
struct CharacterCard: View {
    let character: GameCharacter
    
    var characterImage: GameImage? {
        character.images.first { $0.imageType == .characterArt } ?? character.images.first
    }
    
    var typeColor: Color {
        switch character.characterType {
        case .protagonist: return .blue
        case .antagonist: return .red
        case .ally: return .green
        case .npc: return .gray
        case .boss: return .purple
        case .companion: return .cyan
        case .other: return .orange
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image Section
            ZStack(alignment: .bottomLeading) {
                if let image = characterImage,
                   let imageData = image.imageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 140)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [typeColor.opacity(0.3), typeColor.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 140)
                        .overlay {
                            Image(systemName: "person.fill")
                                .font(.system(size: 40))
                                .foregroundStyle(typeColor.opacity(0.5))
                        }
                }
                
                // Type Badge
                Text(character.characterType.rawValue)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(typeColor.gradient)
                    .clipShape(.capsule)
                    .padding(8)
            }
            
            // Info Section
            VStack(alignment: .leading, spacing: 6) {
                Text(character.name)
                    .font(.headline)
                    .lineLimit(1)
                
                if !character.characterDescription.isEmpty {
                    Text(character.characterDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                
                HStack(spacing: 8) {
                    if let age = character.age {
                        Label("\(age)", systemImage: "calendar")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    
                    if !character.abilities.isEmpty {
                        Label("\(character.abilities.count)", systemImage: "sparkles")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    
                    if !character.relationships.isEmpty {
                        Label("\(character.relationships.count)", systemImage: "person.2")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    if !character.images.isEmpty {
                        Label("\(character.images.count)", systemImage: "photo")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(12)
        }
        .background(.background)
        .clipShape(.rect(cornerRadius: 16))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }
}

// MARK: - New Character Sheet
struct NewCharacterSheet: View {
    @Bindable var game: Game
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var characterType: CharacterType = .protagonist
    
    let onCreated: (GameCharacter) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Character Name", text: $name)
                        .font(.title3)
                } header: {
                    Text("Name")
                }
                
                Section {
                    Picker("Type", selection: $characterType) {
                        ForEach(CharacterType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: iconForType(type))
                                .tag(type)
                        }
                    }
                    .pickerStyle(.inline)
                } header: {
                    Text("Character Type")
                }
            }
            .navigationTitle("New Character")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: dismiss.callAsFunction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        let newCharacter = GameCharacter(
                            name: name,
                            characterType: characterType,
                            characterDescription: ""
                        )
                        game.characters.append(newCharacter)
                        modelContext.insert(newCharacter)
                        dismiss()
                        onCreated(newCharacter)
                    }
                    .fontWeight(.semibold)
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func iconForType(_ type: CharacterType) -> String {
        switch type {
        case .protagonist: return "star.fill"
        case .antagonist: return "bolt.fill"
        case .ally: return "heart.fill"
        case .npc: return "person.fill"
        case .boss: return "crown.fill"
        case .companion: return "person.2.fill"
        case .other: return "questionmark.circle.fill"
        }
    }
}
