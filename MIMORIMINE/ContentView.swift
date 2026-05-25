//
//  ContentView.swift
//  MIMORIMINE
//
//  Created by Hanif Nur Ilham Sanjaya on 22/05/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    // This queries your database to pull in all saved records
    @Query private var records: [ConversationRecord]
    // This allows you to add/delete records
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        VStack {
            Text("Mimori Foundation Set!")
                .font(.largeTitle)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: ConversationRecord.self, inMemory: true)
}
