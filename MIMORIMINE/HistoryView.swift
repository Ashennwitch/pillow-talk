//
//  HistoryView.swift
//  MIMORIMINE
//
//  Created by Hanif Nur Ilham Sanjaya on 22/05/26.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    // @Bindable allows the UI to directly edit this database record
    @Bindable var record: ConversationRecord
    
    // Allows us to dismiss this screen when "Done" is tapped
    @Environment(\.dismiss) private var dismiss
    
    // Shared Design Colors
    let bgColor = Color(red: 0.88, green: 0.96, blue: 0.93)
    let primaryPurple = Color(red: 0.28, green: 0.23, blue: 0.55)
    let cardBgColor = Color.white.opacity(0.6) // Simulating the translucent cards
    
    // Placeholder for your custom Shiba Inu emojis.
    // In a real app, you would use Image("customDogHappy") etc.
    let emojis = ["😭", "😠", "😐", "🙂", "😍"]
    
    // Mock state for the audio player UI
    @State private var audioProgress: Double = 0.0
    @State private var isPlaying = false
    
    var body: some View {
        ZStack {
            bgColor.ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header (Date)
                headerView
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        
                        // Emotion Picker & Audio Player Card
                        VStack(spacing: 20) {
                            emotionPicker
                            audioPlayer
                        }
                        .padding()
                        .background(cardBgColor)
                        .cornerRadius(24)
                        
                        // Summary Card
                        summaryCard
                        
                        // Notes Card
                        notesCard
                    }
                }
                
                // Done Button
                Button(action: {
                    // Mark as completed so the home screen popup disappears
                    record.isCompleted = true
                    dismiss() // Close the view
                }) {
                    Text("Done")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(primaryPurple)
                        .cornerRadius(30)
                }
                .padding(.bottom, 10)
            }
            .padding(.horizontal, 24)
        }
        // Hides the default back button so we can use your custom header design
        .navigationBarBackButtonHidden(true)
    }
    
    // MARK: - Subviews
    
    private var headerView: some View {
        HStack {
            Button(action: {
                dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(width: 44, height: 44)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
            }
            
            Spacer()
            
            // Format the Date
            Text(record.date.formatted(date: .abbreviated, time: .omitted))
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(primaryPurple)
            
            Spacer()
            
            // Invisible view to balance the HStack center alignment
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.top, 10)
    }
    
    private var emotionPicker: some View {
        VStack(spacing: 12) {
            Text("How was your session?")
                .font(.system(size: 14))
                .foregroundColor(primaryPurple)
            
            HStack(spacing: 15) {
                ForEach(emojis, id: \.self) { emoji in
                    Button(action: {
                        record.emotionEmoji = emoji
                    }) {
                        Text(emoji)
                            .font(.system(size: 40))
                            // Add a subtle border if this is the selected emoji
                            .background(
                                Circle()
                                    .fill(record.emotionEmoji == emoji ? Color.white : Color.clear)
                                    .shadow(color: .black.opacity(0.1), radius: 5, y: 2)
                            )
                    }
                }
            }
        }
    }
    
    private var audioPlayer: some View {
        HStack(spacing: 12) {
            Button(action: {
                isPlaying.toggle()
            }) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 24))
                    .foregroundColor(primaryPurple)
            }
            
            Slider(value: $audioProgress, in: 0...100)
                .tint(primaryPurple)
            
            Text("1:00:21") // Mock duration
                .font(.system(size: 12))
                .foregroundColor(primaryPurple)
        }
    }
    
    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Summary")
                .font(.system(size: 14))
                .foregroundColor(primaryPurple)
            
            Text(record.summary.isEmpty ? "No summary generated yet." : record.summary)
                .font(.system(size: 16))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .frame(minHeight: 150, alignment: .top)
        .background(cardBgColor)
        .cornerRadius(24)
    }
    
    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Notes")
                .font(.system(size: 14))
                .foregroundColor(primaryPurple)
            
            // TextEditor allows multiline user input
            TextEditor(text: $record.notes)
                .font(.system(size: 16))
                .foregroundColor(.black)
                .scrollContentBackground(.hidden) // Hides default white background
                .background(Color.clear)
        }
        .padding()
        .frame(minHeight: 120, alignment: .top)
        .background(cardBgColor)
        .cornerRadius(24)
    }
}

// MARK: - Preview Setup
// We need to inject a mock record to see the preview
#Preview {
    let mockRecord = ConversationRecord(
        date: Date(),
        summary: "Lorem Ipsum hari ini yeay",
        notes: "Lorem Ipsum hari ini yeay",
        emotionEmoji: "😍"
    )
    
    return HistoryView(record: mockRecord)
}
