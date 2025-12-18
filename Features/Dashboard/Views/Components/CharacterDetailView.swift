import SwiftUI
import SwiftData
import PhotosUI

struct CharacterDetailView: View {
    @Bindable var character: GameCharacter
    @Bindable var game: Game
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) var dismiss
    
    @State private var isEditing = false
    @State private var showingAddImage = false
    @State private var showingAddDocument = false
    @State private var showingAddRelationship = false
    @State private var selectedImageType: ImageType = .characterArt
    
    // Edit state
    @State private var editName: String = ""
    @State private var editType: CharacterType = .protagonist
    @State private var editDescription: String = ""
    @State private var editAge: String = ""
    @State private var editBackground: String = ""
    @State private var editPersonality: String = ""
    @State private var editAbilities: [String] = []
    @State private var newAbility: String = ""
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                headerSection
                
                // Basic Info
                basicInfoSection
                
                // Abilities
                abilitiesSection
                
                // Relationships
                relationshipsSection
                
                // Images
                imagesSection
                
                // Documents
                documentsSection
            }
            .padding()
        }
        .navigationTitle(character.name)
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
                        parentId: character.id,
                        parentType: .character
                    )
                    character.images.append(newImage)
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
                        parentId: character.id,
                        parentType: .character
                    )
                    character.documents.append(newDocument)
                    modelContext.insert(newDocument)
                }
            )
        }
        .sheet(isPresented: $showingAddRelationship) {
            AddRelationshipSheet(
                game: game,
                currentCharacter: character,
                onSave: { relationship in
                    character.relationships.append(relationship)
                }
            )
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 0) {
            // Banner / Cover Image
            ZStack(alignment: .bottomLeading) {
                if let mainImage = character.images.first(where: { $0.imageType == .characterArt }) ?? character.images.first,
                   let imageData = mainImage.imageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 180)
                        .clipped()
                        .overlay {
                            LinearGradient(
                                colors: [.clear, .black.opacity(0.7)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        }
                } else {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [characterTypeColor(character.characterType).opacity(0.3), characterTypeColor(character.characterType).opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 180)
                        .overlay {
                            Image(systemName: "person.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(characterTypeColor(character.characterType).opacity(0.3))
                        }
                }
                
                // Character Info Overlay
                HStack(spacing: 16) {
                    // Avatar
                    if let mainImage = character.images.first(where: { $0.imageType == .characterArt }) ?? character.images.first,
                       let imageData = mainImage.imageData,
                       let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 80, height: 80)
                            .clipShape(Circle())
                            .overlay {
                                Circle().stroke(.white, lineWidth: 3)
                            }
                            .shadow(color: .black.opacity(0.3), radius: 8)
                    } else {
                        Circle()
                            .fill(characterTypeColor(character.characterType).gradient)
                            .frame(width: 80, height: 80)
                            .overlay {
                                Text(String(character.name.prefix(1)).uppercased())
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                            }
                            .overlay {
                                Circle().stroke(.white, lineWidth: 3)
                            }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        if isEditing {
                            TextField("Name", text: $editName)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                        } else {
                            Text(character.name)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                        }
                        
                        if isEditing {
                            Picker("Type", selection: $editType) {
                                ForEach(CharacterType.allCases, id: \.self) { type in
                                    Text(type.rawValue).tag(type)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.white)
                        } else {
                            Text(character.characterType.rawValue)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(characterTypeColor(character.characterType).gradient)
                                .clipShape(.capsule)
                        }
                    }
                    
                    Spacer()
                }
                .padding()
            }
            
            // Stats Bar
            HStack(spacing: 0) {
                statItem(value: character.age != nil ? "\(character.age!)" : "—", label: "Age")
                
                Divider()
                    .frame(height: 30)
                
                statItem(value: "\(character.abilities.count)", label: "Abilities")
                
                Divider()
                    .frame(height: 30)
                
                statItem(value: "\(character.relationships.count)", label: "Relations")
                
                Divider()
                    .frame(height: 30)
                
                statItem(value: "\(character.images.count)", label: "Images")
            }
            .padding(.vertical, 12)
            .background(.background)
        }
        .clipShape(.rect(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
    }
    
    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Basic Info Section
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Basic Information", icon: "person.fill")
            
            VStack(alignment: .leading, spacing: 12) {
                // Age
                VStack(alignment: .leading, spacing: 4) {
                    Text("Age")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if isEditing {
                        TextField("Age", text: $editAge)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                    } else {
                        Text(character.age != nil ? "\(character.age!)" : "Not specified")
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
                        Text(character.characterDescription.isEmpty ? "No description" : character.characterDescription)
                            .foregroundStyle(character.characterDescription.isEmpty ? .secondary : .primary)
                    }
                }
                
                Divider()
                
                // Background
                VStack(alignment: .leading, spacing: 4) {
                    Text("Background")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if isEditing {
                        TextEditor(text: $editBackground)
                            .frame(minHeight: 80)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(.secondary.opacity(0.2)))
                    } else {
                        Text(character.background ?? "Not specified")
                            .foregroundStyle(character.background == nil ? .secondary : .primary)
                    }
                }
                
                Divider()
                
                // Personality
                VStack(alignment: .leading, spacing: 4) {
                    Text("Personality")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if isEditing {
                        TextEditor(text: $editPersonality)
                            .frame(minHeight: 80)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(.secondary.opacity(0.2)))
                    } else {
                        Text(character.personality ?? "Not specified")
                            .foregroundStyle(character.personality == nil ? .secondary : .primary)
                    }
                }
            }
        }
        .padding()
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    // MARK: - Abilities Section
    private var abilitiesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Abilities", icon: "bolt.fill")
            
            if isEditing {
                VStack(spacing: 12) {
                    HStack {
                        TextField("Add ability", text: $newAbility)
                            .textFieldStyle(.roundedBorder)
                        Button(action: {
                            if !newAbility.isEmpty && !editAbilities.contains(newAbility) {
                                editAbilities.append(newAbility)
                                newAbility = ""
                            }
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                        .disabled(newAbility.isEmpty)
                    }
                    
                    ForEach(editAbilities, id: \.self) { ability in
                        HStack {
                            Text(ability)
                            Spacer()
                            Button(action: {
                                editAbilities.removeAll { $0 == ability }
                            }) {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            } else {
                if character.abilities.isEmpty {
                    Text("No abilities defined")
                        .foregroundStyle(.secondary)
                } else {
                    FlowLayout(spacing: 8) {
                        ForEach(character.abilities, id: \.self) { ability in
                            Text(ability)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(.orange.opacity(0.1))
                                .foregroundStyle(.orange)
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
    
    // MARK: - Relationships Section
    private var relationshipsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                SectionHeader(title: "Relationships", icon: "person.2.fill")
                Spacer()
                Button(action: { showingAddRelationship = true }) {
                    Label("Add", systemImage: "plus")
                        .font(.caption)
                }
                .buttonStyle(.borderedProminent)
            }
            
            if character.relationships.isEmpty {
                Text("No relationships defined")
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 12) {
                    ForEach(character.relationships, id: \.self) { relationship in
                        RelationshipRow(
                            relationship: relationship,
                            game: game,
                            onDelete: {
                                character.relationships.removeAll { $0 == relationship }
                            }
                        )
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
            
            if character.images.isEmpty {
                emptyImageState
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(character.images) { image in
                        ImageThumbnail(image: image) {
                            character.images.removeAll { $0.id == image.id }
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
    
    private var emptyImageState: some View {
        VStack(spacing: 12) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 36))
                .foregroundStyle(.blue.opacity(0.5))
            
            Text("No images yet")
                .font(.subheadline)
                .fontWeight(.medium)
            
            Text("Add character art, concept art, or reference images")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Button {
                showingAddImage = true
            } label: {
                Label("Add Image", systemImage: "plus")
                    .font(.caption)
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
    
    private var emptyDocumentState: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.text")
                .font(.system(size: 36))
                .foregroundStyle(.orange.opacity(0.5))
            
            Text("No documents yet")
                .font(.subheadline)
                .fontWeight(.medium)
            
            Text("Add backstory, notes, or design documents")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Button {
                showingAddDocument = true
            } label: {
                Label("Add Document", systemImage: "plus")
                    .font(.caption)
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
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
            
            if character.documents.isEmpty {
                emptyDocumentState
            } else {
                VStack(spacing: 8) {
                    ForEach(character.documents) { document in
                        DocumentRowView(document: document) {
                            character.documents.removeAll { $0.id == document.id }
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
        editName = character.name
        editType = character.characterType
        editDescription = character.characterDescription
        editAge = character.age != nil ? String(character.age!) : ""
        editBackground = character.background ?? ""
        editPersonality = character.personality ?? ""
        editAbilities = character.abilities
    }
    
    private func saveChanges() {
        character.name = editName
        character.characterType = editType
        character.characterDescription = editDescription
        character.age = Int(editAge)
        character.background = editBackground.isEmpty ? nil : editBackground
        character.personality = editPersonality.isEmpty ? nil : editPersonality
        character.abilities = editAbilities
        character.lastModified = Date()
    }
    
    private func characterTypeColor(_ type: CharacterType) -> Color {
        switch type {
        case .protagonist: return .blue
        case .antagonist: return .red
        case .ally: return .green
        case .npc: return .gray
        case .boss: return .purple
        case .companion: return .cyan
        case .other: return .orange
        }
    }
}

// MARK: - Supporting Views

struct RelationshipRow: View {
    let relationship: CharacterRelationship
    let game: Game
    let onDelete: () -> Void
    
    var targetCharacter: GameCharacter? {
        game.characters.first { $0.id == relationship.targetCharacterId }
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(targetCharacter?.name ?? "Unknown Character")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(relationship.relationshipType.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                if !relationship.description.isEmpty {
                    Text(relationship.description)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundStyle(.red)
            }
        }
        .padding()
        .background(.background)
        .clipShape(.rect(cornerRadius: 8))
    }
}

struct ImageThumbnail: View {
    let image: GameImage
    let onDelete: () -> Void
    @State private var showingFullImage = false
    
    var typeColor: Color {
        switch image.imageType {
        case .characterArt: return .blue
        case .conceptArt: return .purple
        case .environment: return .green
        case .screenshot: return .orange
        case .promotional: return .pink
        case .logo, .cover, .banner: return .indigo
        case .ui: return .cyan
        case .other: return .gray
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Image
            ZStack(alignment: .topTrailing) {
                if let imageData = image.imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 120)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [typeColor.opacity(0.2), typeColor.opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 120)
                        .overlay {
                            Image(systemName: "photo")
                                .font(.title)
                                .foregroundStyle(typeColor.opacity(0.5))
                        }
                }
                
                // Type Badge
                Text(image.imageType.rawValue)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(typeColor.gradient)
                    .clipShape(.capsule)
                    .padding(6)
            }
            .onTapGesture {
                if image.imageData != nil {
                    showingFullImage = true
                }
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(image.title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                HStack {
                    Text(image.createdDate.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .font(.caption2)
                            .foregroundStyle(.red)
                    }
                }
            }
            .padding(8)
        }
        .background(.background)
        .clipShape(.rect(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
        .sheet(isPresented: $showingFullImage) {
            if let imageData = image.imageData, let uiImage = UIImage(data: imageData) {
                FullImageView(image: Image(uiImage: uiImage), title: image.title)
            }
        }
    }
}

// MARK: - Full Image View
struct FullImageView: View {
    let image: Image
    let title: String
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ScrollView([.horizontal, .vertical], showsIndicators: false) {
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(minWidth: geometry.size.width, minHeight: geometry.size.height)
                }
            }
            .background(.black)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: dismiss.callAsFunction)
                }
            }
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        }
    }
}

struct DocumentRowView: View {
    let document: GameDocument
    let onDelete: () -> Void
    @State private var showingDocument = false
    
    var typeColor: Color {
        switch document.documentType {
        case .design: return .blue
        case .technical: return .orange
        case .story: return .purple
        case .character: return .pink
        case .level: return .green
        case .gameplay: return .cyan
        case .marketing: return .red
        case .notes: return .yellow
        case .other: return .gray
        }
    }
    
    var typeIcon: String {
        switch document.documentType {
        case .design: return "pencil.and.ruler"
        case .technical: return "gearshape.fill"
        case .story: return "book.fill"
        case .character: return "person.fill"
        case .level: return "map.fill"
        case .gameplay: return "gamecontroller.fill"
        case .marketing: return "megaphone.fill"
        case .notes: return "note.text"
        case .other: return "doc.fill"
        }
    }
    
    var body: some View {
        Button {
            showingDocument = true
        } label: {
            HStack(spacing: 12) {
                // Icon
                Image(systemName: typeIcon)
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(typeColor.gradient)
                    .clipShape(.rect(cornerRadius: 8))
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(document.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    
                    HStack(spacing: 8) {
                        Text(document.documentType.rawValue)
                            .font(.caption2)
                            .foregroundStyle(typeColor)
                        
                        Text("•")
                            .foregroundStyle(.secondary)
                        
                        Text(document.lastModified.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundStyle(.red)
                }
                .buttonStyle(.plain)
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(12)
            .background(.background)
            .clipShape(.rect(cornerRadius: 12))
            .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showingDocument) {
            DocumentDetailSheet(document: document)
        }
    }
}

// MARK: - Document Detail Sheet
struct DocumentDetailSheet: View {
    let document: GameDocument
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(document.documentType.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(.blue)
                        
                        Text("Last modified: \(document.lastModified.formatted())")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Divider()
                    
                    // Content
                    if document.content.isEmpty {
                        Text("No content")
                            .foregroundStyle(.secondary)
                            .italic()
                    } else {
                        Text(document.content)
                            .font(.body)
                    }
                }
                .padding()
            }
            .navigationTitle(document.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: dismiss.callAsFunction)
                }
            }
        }
    }
}

// MARK: - Add Image Sheet
struct AddImageSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var selectedImageType: ImageType = .characterArt
    @State private var imageData: Data?
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: Image?
    @State private var isLoading = false
    
    let onSave: (String, Data?, ImageType) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Image Details") {
                    TextField("Title", text: $title)
                    
                    Picker("Type", selection: $selectedImageType) {
                        ForEach(ImageType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                }
                
                Section("Image") {
                    // Image Preview
                    if let selectedImage {
                        selectedImage
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .frame(maxWidth: .infinity)
                            .clipShape(.rect(cornerRadius: 8))
                    } else {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.gray.opacity(0.1))
                            .frame(height: 150)
                            .overlay {
                                if isLoading {
                                    ProgressView()
                                } else {
                                    VStack(spacing: 8) {
                                        Image(systemName: "photo.badge.plus")
                                            .font(.largeTitle)
                                            .foregroundStyle(.secondary)
                                        Text("No image selected")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                    }
                    
                    // Photos Picker
                    PhotosPicker(
                        selection: $selectedItem,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        Label(selectedImage == nil ? "Select Image" : "Change Image", systemImage: "photo.on.rectangle")
                    }
                    .onChange(of: selectedItem) { oldValue, newValue in
                        Task {
                            await loadImage(from: newValue)
                        }
                    }
                    
                    // Remove Image Button
                    if selectedImage != nil {
                        Button(role: .destructive) {
                            selectedItem = nil
                            selectedImage = nil
                            imageData = nil
                        } label: {
                            Label("Remove Image", systemImage: "trash")
                        }
                    }
                }
            }
            .navigationTitle("Add Image")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: dismiss.callAsFunction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(title, imageData, selectedImageType)
                        dismiss()
                    }
                    .disabled(title.isEmpty || imageData == nil)
                }
            }
        }
    }
    
    private func loadImage(from item: PhotosPickerItem?) async {
        guard let item else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Load as Data for storage
            if let data = try await item.loadTransferable(type: Data.self) {
                imageData = data
                
                // Create Image for preview
                if let uiImage = UIImage(data: data) {
                    selectedImage = Image(uiImage: uiImage)
                }
            }
        } catch {
            print("Failed to load image: \(error)")
        }
    }
}

// MARK: - Add Document Sheet
struct AddDocumentSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var content = ""
    @State private var selectedDocumentType: DocumentType = .character
    
    let onSave: (String, String, DocumentType) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Document Details") {
                    TextField("Title", text: $title)
                    
                    Picker("Type", selection: $selectedDocumentType) {
                        ForEach(DocumentType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                }
                
                Section("Content") {
                    TextEditor(text: $content)
                        .frame(minHeight: 200)
                }
            }
            .navigationTitle("Add Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: dismiss.callAsFunction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(title, content, selectedDocumentType)
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }
}

// MARK: - Add Relationship Sheet
struct AddRelationshipSheet: View {
    @Environment(\.dismiss) var dismiss
    let game: Game
    let currentCharacter: GameCharacter
    
    @State private var selectedCharacterId: UUID?
    @State private var relationshipType: CharacterRelationship.RelationshipType = .friend
    @State private var description = ""
    
    let onSave: (CharacterRelationship) -> Void
    
    var availableCharacters: [GameCharacter] {
        game.characters.filter { $0.id != currentCharacter.id }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Character") {
                    if availableCharacters.isEmpty {
                        Text("No other characters available")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Select Character", selection: $selectedCharacterId) {
                            Text("Select...").tag(nil as UUID?)
                            ForEach(availableCharacters) { character in
                                Text(character.name).tag(character.id as UUID?)
                            }
                        }
                    }
                }
                
                Section("Relationship") {
                    Picker("Type", selection: $relationshipType) {
                        ForEach(CharacterRelationship.RelationshipType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    
                    TextField("Description (optional)", text: $description)
                }
            }
            .navigationTitle("Add Relationship")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: dismiss.callAsFunction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let targetId = selectedCharacterId {
                            let relationship = CharacterRelationship(
                                targetCharacterId: targetId,
                                relationshipType: relationshipType,
                                description: description
                            )
                            onSave(relationship)
                        }
                        dismiss()
                    }
                    .disabled(selectedCharacterId == nil)
                }
            }
        }
    }
}

// MARK: - Flow Layout for Tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                      y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }
                
                positions.append(CGPoint(x: x, y: y))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
                
                self.size.width = max(self.size.width, x)
            }
            
            self.size.height = y + rowHeight
        }
    }
}