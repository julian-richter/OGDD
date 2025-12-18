import SwiftUI
import SwiftData

struct GameLevelsView: View {
    @Bindable var game: Game
    @Environment(\.modelContext) var modelContext
    @State private var showingAddLevel = false
    @State private var navigationPath = NavigationPath()
    @State private var searchText = ""
    
    var sortedLevels: [GameLevel] {
        game.levels.sorted { ($0.levelNumber ?? 999) < ($1.levelNumber ?? 999) }
    }
    
    var filteredLevels: [GameLevel] {
        if searchText.isEmpty {
            return sortedLevels
        }
        return sortedLevels.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Card
                    headerCard
                    
                    // Stats Overview
                    if !game.levels.isEmpty {
                        statsOverview
                    }
                    
                    // Search Bar
                    if !game.levels.isEmpty {
                        searchBar
                    }
                    
                    // Levels List
                    if game.levels.isEmpty {
                        emptyState
                    } else if filteredLevels.isEmpty {
                        noResultsState
                    } else {
                        levelsList
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationDestination(for: GameLevel.self) { level in
                LevelDetailView(level: level, game: game)
            }
        }
        .sheet(isPresented: $showingAddLevel) {
            NewLevelSheet(game: game, onCreated: { level in
                navigationPath.append(level)
            })
        }
    }
    
    // MARK: - Header Card
    private var headerCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Levels")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("\(game.levels.count) total")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Button {
                showingAddLevel = true
            } label: {
                Image(systemName: "plus")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(.green.gradient)
                    .clipShape(Circle())
            }
        }
        .padding()
        .background(.background)
        .clipShape(.rect(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
    
    // MARK: - Stats Overview
    private var statsOverview: some View {
        HStack(spacing: 12) {
            StatCard(
                title: "Total Playtime",
                value: totalPlaytimeFormatted,
                icon: "clock.fill",
                color: .blue
            )
            
            StatCard(
                title: "Avg Difficulty",
                value: averageDifficulty,
                icon: "chart.bar.fill",
                color: .orange
            )
        }
    }
    
    private var totalPlaytimeFormatted: String {
        let total = game.levels.compactMap { $0.estimatedPlaytime }.reduce(0, +)
        if total >= 60 {
            return "\(Int(total / 60))h \(Int(total.truncatingRemainder(dividingBy: 60)))m"
        }
        return "\(Int(total))m"
    }
    
    private var averageDifficulty: String {
        guard !game.levels.isEmpty else { return "N/A" }
        let difficulties = game.levels.map { difficultyValue($0.difficulty) }
        let avg = difficulties.reduce(0, +) / difficulties.count
        return difficultyName(avg)
    }
    
    private func difficultyValue(_ level: DifficultyLevel) -> Int {
        switch level {
        case .veryEasy: return 1
        case .easy: return 2
        case .medium: return 3
        case .hard: return 4
        case .veryHard: return 5
        case .expert: return 6
        }
    }
    
    private func difficultyName(_ value: Int) -> String {
        switch value {
        case 1: return "Very Easy"
        case 2: return "Easy"
        case 3: return "Medium"
        case 4: return "Hard"
        case 5: return "Very Hard"
        default: return "Expert"
        }
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            
            TextField("Search levels...", text: $searchText)
            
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
    
    // MARK: - Levels List
    private var levelsList: some View {
        LazyVStack(spacing: 12) {
            ForEach(filteredLevels) { level in
                NavigationLink(value: level) {
                    LevelCard(level: level)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "map.fill")
                .font(.system(size: 60))
                .foregroundStyle(.green.opacity(0.5))
            
            Text("No Levels Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Design your game's levels and environments")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Button {
                showingAddLevel = true
            } label: {
                Label("Create Level", systemImage: "plus")
                    .fontWeight(.semibold)
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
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
            
            Text("No levels match '\(searchText)'")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .background(.background)
        .clipShape(.rect(cornerRadius: 16))
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background)
        .clipShape(.rect(cornerRadius: 12))
    }
}

// MARK: - Level Card
struct LevelCard: View {
    let level: GameLevel
    
    var levelImage: GameImage? {
        level.images.first { $0.imageType == .environment } ?? level.images.first
    }
    
    var difficultyColor: Color {
        switch level.difficulty {
        case .veryEasy: return .green
        case .easy: return .blue
        case .medium: return .yellow
        case .hard: return .orange
        case .veryHard: return .red
        case .expert: return .purple
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Level Image / Number
            ZStack {
                if let image = levelImage,
                   let imageData = image.imageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 80, height: 80)
                        .clipShape(.rect(cornerRadius: 12))
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            LinearGradient(
                                colors: [.green.opacity(0.3), .green.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                        .overlay {
                            if let num = level.levelNumber {
                                Text("\(num)")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.green)
                            } else {
                                Image(systemName: "map.fill")
                                    .font(.title)
                                    .foregroundStyle(.green.opacity(0.5))
                            }
                        }
                }
            }
            
            // Level Info
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(level.name)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    // Difficulty Badge
                    Text(level.difficulty.rawValue)
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(difficultyColor.gradient)
                        .clipShape(.capsule)
                }
                
                if !level.levelDescription.isEmpty {
                    Text(level.levelDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                
                HStack(spacing: 12) {
                    if let playtime = level.estimatedPlaytime {
                        Label("\(Int(playtime)) min", systemImage: "clock")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    
                    if !level.objectives.isEmpty {
                        Label("\(level.objectives.count) objectives", systemImage: "target")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    if !level.images.isEmpty {
                        Label("\(level.images.count)", systemImage: "photo")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .background(.background)
        .clipShape(.rect(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

// MARK: - New Level Sheet
struct NewLevelSheet: View {
    @Bindable var game: Game
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var levelNumber = ""
    @State private var difficulty: DifficultyLevel = .medium
    
    let onCreated: (GameLevel) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Level Name", text: $name)
                        .font(.title3)
                    
                    TextField("Level Number (optional)", text: $levelNumber)
                        .keyboardType(.numberPad)
                } header: {
                    Text("Basic Info")
                }
                
                Section {
                    Picker("Difficulty", selection: $difficulty) {
                        ForEach(DifficultyLevel.allCases, id: \.self) { diff in
                            HStack {
                                Circle()
                                    .fill(difficultyColor(diff))
                                    .frame(width: 12, height: 12)
                                Text(diff.rawValue)
                            }
                            .tag(diff)
                        }
                    }
                    .pickerStyle(.inline)
                } header: {
                    Text("Difficulty")
                }
            }
            .navigationTitle("New Level")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: dismiss.callAsFunction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        let newLevel = GameLevel(
                            name: name,
                            levelNumber: Int(levelNumber),
                            levelDescription: "",
                            difficulty: difficulty
                        )
                        game.levels.append(newLevel)
                        modelContext.insert(newLevel)
                        dismiss()
                        onCreated(newLevel)
                    }
                    .fontWeight(.semibold)
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func difficultyColor(_ diff: DifficultyLevel) -> Color {
        switch diff {
        case .veryEasy: return .green
        case .easy: return .blue
        case .medium: return .yellow
        case .hard: return .orange
        case .veryHard: return .red
        case .expert: return .purple
        }
    }
}
