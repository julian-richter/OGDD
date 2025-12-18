import SwiftUI
import SwiftData

struct ChapterDetailView: View {
    @Bindable var chapter: GameChapter
    @Bindable var game: Game
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) var dismiss
    
    @State private var isEditing = false
    @State private var showingAddImage = false
    @State private var showingAddDocument = false
    
    // Edit state
    @State private var editTitle: String = ""
    @State private var editChapterNumber: String = ""
    @State private var editSummary: String = ""
    @State private var editEstimatedDuration: String = ""
    @State private var editKeyEvents: [String] = []
    @State private var newEvent: String = ""
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                headerSection
                
                // Summary
                summarySection
                
                // Key Events
                keyEventsSection
                
                // Images
                imagesSection
                
                // Documents
                documentsSection
            }
            .padding()
        }
        .navigationTitle(chapter.title)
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
                        parentId: chapter.id,
                        parentType: .chapter
                    )
                    chapter.images.append(newImage)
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
                        parentId: chapter.id,
                        parentType: .chapter
                    )
                    chapter.documents.append(newDocument)
                    modelContext.insert(newDocument)
                }
            )
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 0) {
            // Banner with Chapter Art
            ZStack(alignment: .bottomLeading) {
                if let mainImage = chapter.images.first,
                   let imageData = mainImage.imageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 180)
                        .clipped()
                        .overlay {
                            LinearGradient(
                                colors: [.purple.opacity(0.3), .black.opacity(0.8)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        }
                } else {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.purple.opacity(0.4), .purple.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 180)
                }
                
                // Chapter Info
                HStack(alignment: .bottom, spacing: 16) {
                    // Chapter Number Badge
                    ZStack {
                        Circle()
                            .fill(.purple.gradient)
                            .frame(width: 70, height: 70)
                        
                        VStack(spacing: 0) {
                            Text("CH")
                                .font(.caption2)
                                .fontWeight(.medium)
                            Text("\(chapter.chapterNumber)")
                                .font(.title)
                                .fontWeight(.black)
                        }
                        .foregroundStyle(.white)
                    }
                    .shadow(color: .black.opacity(0.3), radius: 8)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        if isEditing {
                            TextField("Title", text: $editTitle)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                        } else {
                            Text(chapter.title)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                        }
                        
                        if let duration = chapter.estimatedDuration {
                            Label("\(Int(duration)) minutes", systemImage: "clock")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }
                    
                    Spacer()
                }
                .padding()
            }
            
            // Stats Bar
            HStack(spacing: 0) {
                chapterStatItem(
                    value: chapter.estimatedDuration != nil ? "\(Int(chapter.estimatedDuration!))m" : "—",
                    label: "Duration",
                    icon: "clock.fill"
                )
                
                Divider()
                    .frame(height: 30)
                
                chapterStatItem(
                    value: "\(chapter.keyEvents.count)",
                    label: "Events",
                    icon: "flag.fill"
                )
                
                Divider()
                    .frame(height: 30)
                
                chapterStatItem(
                    value: "\(chapter.images.count)",
                    label: "Images",
                    icon: "photo.fill"
                )
                
                Divider()
                    .frame(height: 30)
                
                chapterStatItem(
                    value: "\(chapter.documents.count)",
                    label: "Docs",
                    icon: "doc.fill"
                )
            }
            .padding(.vertical, 12)
            .background(.background)
        }
        .clipShape(.rect(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
    }
    
    private func chapterStatItem(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundStyle(.purple)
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
    
    // MARK: - Summary Section
    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Chapter Details", icon: "book.fill")
            
            VStack(alignment: .leading, spacing: 12) {
                // Chapter Number
                VStack(alignment: .leading, spacing: 4) {
                    Text("Chapter Number")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if isEditing {
                        TextField("Chapter Number", text: $editChapterNumber)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                    } else {
                        Text("\(chapter.chapterNumber)")
                    }
                }
                
                Divider()
                
                // Estimated Duration
                VStack(alignment: .leading, spacing: 4) {
                    Text("Estimated Duration")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if isEditing {
                        HStack {
                            TextField("Minutes", text: $editEstimatedDuration)
                                .keyboardType(.numberPad)
                                .textFieldStyle(.roundedBorder)
                            Text("minutes")
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        if let duration = chapter.estimatedDuration {
                            Text("\(Int(duration)) minutes")
                        } else {
                            Text("Not specified")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                Divider()
                
                // Summary
                VStack(alignment: .leading, spacing: 4) {
                    Text("Summary")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if isEditing {
                        TextEditor(text: $editSummary)
                            .frame(minHeight: 120)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(.secondary.opacity(0.2)))
                    } else {
                        Text(chapter.summary.isEmpty ? "No summary" : chapter.summary)
                            .foregroundStyle(chapter.summary.isEmpty ? .secondary : .primary)
                    }
                }
            }
        }
        .padding()
        .background(.background.secondary)
        .clipShape(.rect(cornerRadius: 12))
    }
    
    // MARK: - Key Events Section
    private var keyEventsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Key Events", icon: "flag.fill")
            
            if isEditing {
                VStack(spacing: 12) {
                    HStack {
                        TextField("Add key event", text: $newEvent)
                            .textFieldStyle(.roundedBorder)
                        Button(action: {
                            if !newEvent.isEmpty && !editKeyEvents.contains(newEvent) {
                                editKeyEvents.append(newEvent)
                                newEvent = ""
                            }
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                        .disabled(newEvent.isEmpty)
                    }
                    
                    ForEach(Array(editKeyEvents.enumerated()), id: \.offset) { index, event in
                        HStack {
                            Text("\(index + 1).")
                                .fontWeight(.medium)
                            Text(event)
                            Spacer()
                            Button(action: {
                                editKeyEvents.remove(at: index)
                            }) {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            } else {
                if chapter.keyEvents.isEmpty {
                    Text("No key events defined")
                        .foregroundStyle(.secondary)
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(chapter.keyEvents.enumerated()), id: \.offset) { index, event in
                            HStack(alignment: .top, spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(.blue.opacity(0.1))
                                        .frame(width: 30, height: 30)
                                    Text("\(index + 1)")
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.blue)
                                }
                                
                                Text(event)
                                    .padding(.top, 4)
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
            
            if chapter.images.isEmpty {
                Text("No images yet")
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 12) {
                    ForEach(chapter.images) { image in
                        ImageThumbnail(image: image) {
                            chapter.images.removeAll { $0.id == image.id }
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
            
            if chapter.documents.isEmpty {
                Text("No documents yet")
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 8) {
                    ForEach(chapter.documents) { document in
                        DocumentRowView(document: document) {
                            chapter.documents.removeAll { $0.id == document.id }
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
        editTitle = chapter.title
        editChapterNumber = String(chapter.chapterNumber)
        editSummary = chapter.summary
        editEstimatedDuration = chapter.estimatedDuration != nil ? String(Int(chapter.estimatedDuration!)) : ""
        editKeyEvents = chapter.keyEvents
    }
    
    private func saveChanges() {
        chapter.title = editTitle
        if let num = Int(editChapterNumber) {
            chapter.chapterNumber = num
        }
        chapter.summary = editSummary
        chapter.estimatedDuration = Double(editEstimatedDuration)
        chapter.keyEvents = editKeyEvents
        chapter.lastModified = Date()
    }
}