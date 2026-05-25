//
//  File.swift
//  MIMORIMINE
//
//  Created by Hanif Nur Ilham Sanjaya on 22/05/26.
//

import Foundation
import SwiftData

@Model
class ConversationRecord {
    var id: UUID
    var date: Date
    var audioFileURL: URL?
    var transcription: String
    var summary: String
    var notes: String
    var emotionEmoji: String
    var isCompleted: Bool
    
    // This is the initializer, similar to a constructor in other languages.
    init(id: UUID = UUID(),
         date: Date = Date(),
         audioFileURL: URL? = nil,
         transcription: String = "",
         summary: String = "",
         notes: String = "",
         emotionEmoji: String = "",
         isCompleted: Bool = false) {
        
        self.id = id
        self.date = date
        self.audioFileURL = audioFileURL
        self.transcription = transcription
        self.summary = summary
        self.notes = notes
        self.emotionEmoji = emotionEmoji
        self.isCompleted = isCompleted
    }
}
