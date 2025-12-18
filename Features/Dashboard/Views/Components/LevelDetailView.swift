import SwiftUI
import SwiftData

struct LevelDetailView: View {
    @Bindable var level: GameLevel
    @Bindable var game: Game
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) var dismiss
    
    @State private var isEditing = false
    @State private var showingAddImage = false
    @State private var showingAddDocument = false
    
    // Edit state
    @State private var editName: String = ""
    @State private var editLevelNumber: String = ""
    @State private var editDescription: String = ""
    @State private var editDifficulty: DifficultyLevel = .medium
    @State private var editEstimatedPlaytime: String = ""
    @State private var editEnvironment: String = ""
    @State private var editObjectives: [String] = []
    @State private var newObjective: String = ""
    @State private var editKeyFeatures: [String] = []
    @State private var newFeature: String = ""
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                headerSection
                
                // Basic Info
                basicInfoSection
                
                // Objectives
                objectivesSection
                
                // Key Features
                keyFeaturesSection
                
                // Images
                imagesSection
                
                // Documents
                documentsSection
            }
            .padding()
        }
        .navigationTitle(level.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(isEditing ? "Done" : "Edit") {
                    if isEditing {
                        saveChanges()
                    } else {
                        startEditing()
                    }
                    isEditing.toggle()
                }
            }
        }
        .sheet(isPresented: $showingAddImage) {
            AddImageSheet(
                onSave: { title, imageData, imageType in
                    let newImage = GameImage(
                        title: title,
                        imageData: imageData,
                        imageType: imageType,
                        parentId: level.id,
                        parentType: .level
                    )
                    level.images.append(newImage)
                    modelContext.insert(newImage)
                }
            )
        }
        .sheet(isPresented: $showingAddDocument) {
            AddDocumentSheet(
                onSave: { title, content, documentType in
                    let newDocument = GameDocument(
                        title: title,
                        content: content,
                        documentType: documentType,
                        parentId: level.id,
                        parentType: .level
                    )
                    level.documents.append(newDocument)
                    modelContext.insert(newDocument)
                }
            )
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 0) {
            // Banner / Environment Image
            ZStack(alignment: .bottomLeading) {
                if let mainImage = level.images.first(where: { $0.imageType == .environment }) ?? level.images.first,
                   let imageData = mainImage.imageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 200)
                        .clipped()
                        .overlay {
                            LinearGradient(
                                colors: [.clear, .black.opacity(0.8)],
                                startPoint: .center,
                                endPoint: .bottom
                            )
                        }
                } else {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.green.opacity(0.4), .green.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 200)
                        .overlay {
                            Image(systemName: "map.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(.green.opacity(0.3))
                        }
                }
                
                // Level Info Overlay
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        if let levelNumber = level.levelNumber {
                            Text("LEVEL \(levelNumber)")
                                .font(.caption)
                                .fontWeight(.heavy)
                                .foregroundStyle(.white.opacity(0.8))
                                .tracking(1)
                        }
                        
                        Text(level.difficulty.rawValue.uppercased())
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(difficultyColor(level.difficulty).gradient)
                            .clipShape(.capsule)
                    }
                    
                    if isEditing {
                        TextField("Name", text: $editName)
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                    } else {
                        Text(level.name)
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                    }
                }
                .padding()
            }
            
            // Stats Bar
            HStack(spacing: 0) {
                levelStatItem(
                    value: level.estimatedPlaytime != nil ? "\(Int(level.estimatedPlaytime!))m" : "—",
                    label: "Playtime",
                    icon: "clock.fill"
                )
                
                Divider()
                    .frame(height: 30)
                
                levelStatItem(
                    value: "\(level.objectives.count)",
                    label: "Objectives",
                    icon: "target"
                )
                
                Divider()
                    .frame(height: 30)
                
                levelStatItem(
                    value: "\(level.keyFeatures.count)",
                    label: "Features",
                    icon: "star.fill"
                )
                
                Divider()
                    .frame(height: 30)
                
                levelStatItem(
                    value: "\(level.images.count)",
                    label: "Images",
                    icon: "photo.fill"
                )
            }
            .padding(.vertical, 12)
            .background(.background)
        }
        .clipShape(.rect(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
    }
    
    private func levelStatItem(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundStyle(.green)
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.bold)
            }
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Basic Info Section
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Level Details", icon: "info.circle.fill")
            
            VStack(alignment: .leading, spacing: 12) {
                // Level Number
                VStack(alignment: .leading, spacing: 4) {
                    Text("Level Number")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if isEditing {
                        TextField("Level Number", text: $editLevelNumber)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                    } else {
                        Text(level.levelNumber != nil ? "\(level.levelNumber!)" : "Not specified")
                    }
                }
                
                Divider()
                
                // Difficulty
                VStack(alignment: .leading, spacing: 4) {
                    Text("Difficulty")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if isEditing {
                        Picker("Difficulty", selection: $editDifficulty) {
                            ForEach(DifficultyLevel.allCases, id: \.self) { diff in
                                Text(diff.rawValue).tag(diff)
                            }
                        }
                        .pickerStyle(.menu)
                    } else {
                        Text(level.difficulty.rawValue)
                    }
                }
                
                Divider()
                
                // Estimated Playtime
                VStack(alignment: .leading, spacing: 4) {
                    Text("Estimated Playtime")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if isEditing {
                        HStack {
                            TextField("Minutes", text: $editEstimatedPlaytime)
                                .keyboardType(.numberPad)
                                .textFieldStyle(.roundedBorder)
                            Text("minutes")
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        if let playtime = level.estimatedPlaytime {
                            Text("\(Int(playtime)) minutes")
                        } else {
                            Text("Not specified")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                Divider()
                
                // Environment
                VStack(alignment: .leading, spacing: 4) {
                    Text("Environment")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if isEditing {
                        TextField("Environment", text: $editEnvironment)
                            .textFieldStyle(.roundedBorder)
                    } else {
                        Text(level.environment ?? "Not specified")
                            .foregroundStyle(level.environment == nil ? .secondary : .primary)
                    }
                }
                
                Divider()
                
                // Description
                VStack(alignment: .leading, spacing: 4) {
                    Text("Description")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if isEditing {
                        TextEditor(text: $editDescription)
                            .frame(minHeight: 80)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(.secondary.opacity(0.2)))
                    } else {
                        Text(level.levelDescription.isEmpty ? "No description" : level.levelDescription)
                            .foregroundStyle(level.levelDescription.isEmpty ? .secondary : .primary)
                    }
                }
            }
        }
        .padding()
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    // MARK: - Objectives Section
    private var objectivesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Objectives", icon: "target")
            
            if isEditing {
                VStack(spacing: 12) {
                    HStack {
                        TextField("Add objective", text: $newObjective)
                            .textFieldStyle(.roundedBorder)
                        Button(action: {
                            if !newObjective.isEmpty && !editObjectives.contains(newObjective) {
                                editObjectives.append(newObjective)
                                newObjective = ""
                            }
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                        .disabled(newObjective.isEmpty)
                    }
                    
                    ForEach(Array(editObjectives.enumerated()), id: \.offset) { index, objective in
                        HStack {
                            Text("\(index + 1).")
                                .fontWeight(.medium)
                            Text(objective)
                            Spacer()
                            Button(action: {
                                editObjectives.remove(at: index)
                            }) {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            } else {
                if level.objectives.isEmpty {
                    Text("No objectives defined")
                        .foregroundStyle(.secondary)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(level.objectives.enumerated()), id: \.offset) { index, objective in
                            HStack(alignment: .top) {
                                Text("\(index + 1).")
                                    .fontWeight(.medium)
                                    .foregroundStyle(.blue)
                                Text(objective)
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    // MARK: - Key Features Section
    private var keyFeaturesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Key Features", icon: "star.fill")
            
            if isEditing {
                VStack(spacing: 12) {
                    HStack {
                        TextField("Add feature", text: $newFeature)
                            .textFieldStyle(.roundedBorder)
                        Button(action: {
                            if !newFeature.isEmpty && !editKeyFeatures.contains(newFeature) {
                                editKeyFeatures.append(newFeature)
                                newFeature = ""
                            }
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                        .disabled(newFeature.isEmpty)
                    }
                    
                    ForEach(editKeyFeatures, id: \.self) { feature in
                        HStack {
                            Text(feature)
                            Spacer()
                            Button(action: {
                                editKeyFeatures.removeAll { $0 == feature }
                            }) {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            } else {
                if level.keyFeatures.isEmpty {
                    Text("No key features defined")
                        .foregroundStyle(.secondary)
                } else {
                    FlowLayout(spacing: 8) {
                        ForEach(level.keyFeatures, id: \.self) { feature in
                            Text(feature)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(.green.opacity(0.1))
                                .foregroundStyle(.green)
                                .clipShape(.capsule)
                        }
                    }
                }
            }
        }
        .padding()
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    // MARK: - Images Section
    private var imagesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                SectionHeader(title: "Images", icon: "photo.stack.fill")
                Spacer()
                Button(action: { showingAddImage = true }) {
                    Label("Add", systemImage: "plus")
                        .font(.caption)
                }
                .buttonStyle(.borderedProminent)
            }
            
            if level.images.isEmpty {
                Text("No images yet")
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 12) {
                    ForEach(level.images) { image in
                        ImageThumbnail(image: image) {
                            level.images.removeAll { $0.id == image.id }
                            modelContext.delete(image)
                        }
                    }
                }
            }
        }
        .padding()
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    // MARK: - Documents Section
    private var documentsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                SectionHeader(title: "Documents", icon: "doc.fill")
                Spacer()
                Button(action: { showingAddDocument = true }) {
                    Label("Add", systemImage: "plus")
                        .font(.caption)
                }
                .buttonStyle(.borderedProminent)
            }
            
            if level.documents.isEmpty {
                Text("No documents yet")
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 8) {
                    ForEach(level.documents) { document in
                        DocumentRowView(document: document) {
                            level.documents.removeAll { $0.id == document.id }
                            modelContext.delete(document)
                        }
                    }
                }
            }
        }
        .padding()
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    // MARK: - Helper Functions
    private func startEditing() {
        editName = level.name
        editLevelNumber = level.levelNumber != nil ? String(level.levelNumber!) : ""
        editDescription = level.levelDescription
        editDifficulty = level.difficulty
        editEstimatedPlaytime = level.estimatedPlaytime != nil ? String(Int(level.estimatedPlaytime!)) : ""
        editEnvironment = level.environment ?? ""
        editObjectives = level.objectives
        editKeyFeatures = level.keyFeatures
    }
    
    private func saveChanges() {
        level.name = editName
        level.levelNumber = Int(editLevelNumber)
        level.levelDescription = editDescription
        level.difficulty = editDifficulty
        level.estimatedPlaytime = Double(editEstimatedPlaytime)
        level.environment = editEnvironment.isEmpty ? nil : editEnvironment
        level.objectives = editObjectives
        level.keyFeatures = editKeyFeatures
        level.lastModified = Date()
    }
    
    private func difficultyColor(_ difficulty: DifficultyLevel) -> Color {
        switch difficulty {
        case .veryEasy: return .green
        case .easy: return .blue
        case .medium: return .yellow
        case .hard: return .orange
        case .veryHard: return .red
        case .expert: return .purple
        }
    }
}