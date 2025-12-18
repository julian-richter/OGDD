import SwiftUI
import SwiftData

struct DashboardView: View {
    @AppStorage("firstName") var firstName: String = ""
    @Environment(\.modelContext) var modelContext
    @Query var games: [Game]
    @State private var selectedGame: Game?
    @State private var selectedSection: GameSection = .overview
    @State private var showingCreateProject = false

    var body: some View {
        NavigationSplitView {
            // Single Sidebar
            List {
                if let game = selectedGame {
                    // Back to Projects button
                    Section {
                        Button(action: {
                            selectedGame = nil
                            selectedSection = .overview
                        }) {
                            Label("All Projects", systemImage: "chevron.left")
                        }
                    }

                    // Game Info Header
                    Section {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(game.name)
                                .font(.headline)
                            Text(game.engine.displayName)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }

                    // Game Sections
                    Section("Game Properties") {
                        ForEach(GameSection.allCases) { section in
                            Button(action: {
                                selectedSection = section
                            }) {
                                HStack {
                                    Label(section.rawValue, systemImage: section.icon)
                                        .foregroundStyle(selectedSection == section ? .primary : .secondary)
                                    Spacer()
                                    if selectedSection == section {
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(selectedSection == section ? Color.accentColor.opacity(0.1) : Color.clear)
                        }
                    }
                } else {
                    // Projects List
                    Section {
                        ForEach(games) { game in
                            Button(action: {
                                selectedGame = game
                                selectedSection = .overview
                            }) {
                                VStack(alignment: .leading) {
                                    Text(game.name)
                                        .font(.body)
                                        .fontWeight(.medium)

                                    Text(game.engine.displayName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 8)
                                .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                        }
                    } header: {
                        HStack {
                            Text("Projects")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)
                                .textCase(.uppercase)

                            Spacer()

                            Button {
                                showingCreateProject = true
                            } label: {
                                Image(systemName: "plus")
                                    .foregroundStyle(.tint)
                                    .font(.caption)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.bottom, 8)
                    }
                }
            }
            .listStyle(.sidebar)
            .navigationTitle(selectedGame?.name ?? "OGDD")
        } detail: {
            // Main content
            if let game = selectedGame {
                GameSectionContentView(game: game, section: selectedSection)
            } else {
                ProjectsView(firstName: firstName, onCreateProject: { showingCreateProject = true })
            }
        }
        .navigationSplitViewStyle(.balanced)
        .sheet(isPresented: $showingCreateProject) {
            CreateProjectWizard(onProjectCreated: { newGame in
                selectedGame = newGame
                selectedSection = .overview
            })
        }
    }
}


struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        DashboardView()
            .previewDevice(PreviewDevice(rawValue: "iPad Pro (12.9-inch) (6th generation)"))
            .previewInterfaceOrientation(.landscapeLeft)
    }
}

