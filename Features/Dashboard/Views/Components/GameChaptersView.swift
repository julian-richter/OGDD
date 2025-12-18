import SwiftUI
import SwiftData

struct GameChaptersView: View {
    @Bindable var game: Game
    @Environment(\.modelContext) var modelContext
    @State private var showingAddChapter = false
    @State private var navigationPath = NavigationPath()
    
    var sortedChapters: [GameChapter] {
        game.chapters.sorted { $0.chapterNumber < $1.chapterNumber }
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Card
                    headerCard
                    
                    // Progress Overview
                    if !game.chapters.isEmpty {
                        progressOverview
                    }
                    
                    // Chapters Timeline
                    if game.chapters.isEmpty {
                        emptyState
                    } else {
                        chaptersTimeline
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationDestination(for: GameChapter.self) { chapter in
                ChapterDetailView(chapter: chapter, game: game)
            }
        }
        .sheet(isPresented: $showingAddChapter) {
            NewChapterSheet(game: game, onCreated: { chapter in
                navigationPath.append(chapter)
            })
        }
    }
    
    // MARK: - Header Card
    private var headerCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Story Chapters")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("\(game.chapters.count) chapters")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Button {
                showingAddChapter = true
            } label: {
                Image(systemName: "plus")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(.purple.gradient)
                    .clipShape(Circle())
            }
        }
        .padding()
        .background(.background)
        .clipShape(.rect(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
    
    // MARK: - Progress Overview
    private var progressOverview: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "book.fill")
                        .foregroundStyle(.purple)
                    Spacer()
                }
                
                Text(totalDurationFormatted)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Total Story Time")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.background)
            .clipShape(.rect(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "flag.fill")
                        .foregroundStyle(.orange)
                    Spacer()
                }
                
                Text("\(totalKeyEvents)")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Key Events")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.background)
            .clipShape(.rect(cornerRadius: 12))
        }
    }
    
    private var totalDurationFormatted: String {
        let total = game.chapters.compactMap { $0.estimatedDuration }.reduce(0, +)
        if total >= 60 {
            return "\(Int(total / 60))h \(Int(total.truncatingRemainder(dividingBy: 60)))m"
        } else if total > 0 {
            return "\(Int(total))m"
        }
        return "N/A"
    }
    
    private var totalKeyEvents: Int {
        game.chapters.map { $0.keyEvents.count }.reduce(0, +)
    }
    
    // MARK: - Chapters Timeline
    private var chaptersTimeline: some View {
        VStack(spacing: 0) {
            ForEach(Array(sortedChapters.enumerated()), id: \.element.id) { index, chapter in
                NavigationLink(value: chapter) {
                    ChapterTimelineCard(
                        chapter: chapter,
                        isFirst: index == 0,
                        isLast: index == sortedChapters.count - 1
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.pages.fill")
                .font(.system(size: 60))
                .foregroundStyle(.purple.opacity(0.5))
            
            Text("No Chapters Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Start building your game's narrative by creating story chapters")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Button {
                showingAddChapter = true
            } label: {
                Label("Create Chapter", systemImage: "plus")
                    .fontWeight(.semibold)
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)
            .controlSize(.large)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .background(.background)
        .clipShape(.rect(cornerRadius: 16))
    }
}

// MARK: - Chapter Timeline Card
struct ChapterTimelineCard: View {
    let chapter: GameChapter
    let isFirst: Bool
    let isLast: Bool
    
    var chapterImage: GameImage? {
        chapter.images.first
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Timeline indicator
            VStack(spacing: 0) {
                // Top line
                Rectangle()
                    .fill(isFirst ? .clear : .purple.opacity(0.3))
                    .frame(width: 2, height: 20)
                
                // Circle with number
                ZStack {
                    Circle()
                        .fill(.purple.gradient)
                        .frame(width: 36, height: 36)
                    
                    Text("\(chapter.chapterNumber)")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                }
                
                // Bottom line
                Rectangle()
                    .fill(isLast ? .clear : .purple.opacity(0.3))
                    .frame(width: 2)
                    .frame(maxHeight: .infinity)
            }
            .frame(width: 36)
            
            // Chapter Card
            HStack(spacing: 12) {
                // Chapter Image
                if let image = chapterImage,
                   let imageData = image.imageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(.rect(cornerRadius: 10))
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(chapter.title)
                        .font(.headline)
                        .lineLimit(1)
                    
                    if !chapter.summary.isEmpty {
                        Text(chapter.summary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    
                    HStack(spacing: 12) {
                        if let duration = chapter.estimatedDuration {
                            Label("\(Int(duration)) min", systemImage: "clock")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        
                        if !chapter.keyEvents.isEmpty {
                            Label("\(chapter.keyEvents.count) events", systemImage: "flag")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        if !chapter.images.isEmpty {
                            Label("\(chapter.images.count)", systemImage: "photo")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding()
            .background(.background)
            .clipShape(.rect(cornerRadius: 16))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
        }
        .padding(.bottom, isLast ? 0 : 8)
    }
}

// MARK: - New Chapter Sheet
struct NewChapterSheet: View {
    @Bindable var game: Game
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) var dismiss
    
    @State private var title = ""
    @State private var chapterNumber = ""
    
    let onCreated: (GameChapter) -> Void
    
    var suggestedNumber: Int {
        (game.chapters.map { $0.chapterNumber }.max() ?? 0) + 1
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Chapter Title", text: $title)
                        .font(.title3)
                } header: {
                    Text("Title")
                }
                
                Section {
                    HStack {
                        TextField("Chapter Number", text: $chapterNumber)
                            .keyboardType(.numberPad)
                        
                        if chapterNumber.isEmpty {
                            Button("Use \(suggestedNumber)") {
                                chapterNumber = String(suggestedNumber)
                            }
                            .font(.caption)
                        }
                    }
                } header: {
                    Text("Chapter Number")
                } footer: {
                    Text("Chapters will be ordered by this number")
                }
            }
            .navigationTitle("New Chapter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: dismiss.callAsFunction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        let newChapter = GameChapter(
                            title: title,
                            summary: "",
                            chapterNumber: Int(chapterNumber) ?? suggestedNumber
                        )
                        game.chapters.append(newChapter)
                        modelContext.insert(newChapter)
                        dismiss()
                        onCreated(newChapter)
                    }
                    .fontWeight(.semibold)
                    .disabled(title.isEmpty)
                }
            }
        }
    }
}
