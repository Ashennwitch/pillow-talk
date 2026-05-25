//
//  MIMORIMINEApp.swift
//  MIMORIMINE
//
//  Created by Hanif Nur Ilham Sanjaya on 22/05/26.
//

import SwiftUI
import SwiftData

@main
struct MIMORIMINEApp: App {
    // 1. Create the single source of truth for the Engine
    @State private var engine = MimoriEngine()
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            ConversationRecord.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            HomeView()
        }
        .modelContainer(sharedModelContainer)
        // 2. Inject the engine into the environment
        .environment(engine)
    }
}
