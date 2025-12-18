//
//  OGDDApp.swift
//  OGDD
//
//  Created by Schötex IT-Solutions GmbH on 17.12.25.
//

import SwiftUI
import SwiftData

@main
struct OGDDApp: App {
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            User.self,
            Game.self,
            GameChapter.self,
            GameCharacter.self,
            GameLevel.self,
            GameDocument.self,
            GameImage.self,
        ])
        
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                DashboardView()
            } else {
                OnboardingView()
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
