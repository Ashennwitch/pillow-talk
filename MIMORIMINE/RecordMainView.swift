//
//  RecordMainView.swift
//  MIMORIMINE
//
//  Created by Hanif Nur Ilham Sanjaya on 22/05/26.
//

import SwiftUI
import Combine
import SwiftData

struct RecordMainView: View {
    // 0 = Record, 1 = Topic Spin
    @State private var selectedTab = 0
    
    // Shared Colors
    let bgColor = Color(red: 0.88, green: 0.96, blue: 0.93)
    let primaryPurple = Color(red: 0.28, green: 0.23, blue: 0.55)
    
    var body: some View {
        ZStack {
            bgColor.ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Custom Tab Bar
                customTabBar
                
                // Content Switcher
                if selectedTab == 0 {
                    RecordSubView(primaryPurple: primaryPurple)
                } else {
                    SpinSubView(primaryPurple: primaryPurple)
                }
                
                Spacer()
            }
            .padding(.top, 20)
        }
    }
    
    // MARK: - Custom Tab Bar Component
    private var customTabBar: some View {
        HStack(spacing: 0) {
            // Record Button
            Button(action: {
                withAnimation { selectedTab = 0 }
            }) {
                Text("Record")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(selectedTab == 0 ? .black : .gray)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(selectedTab == 0 ? Color.white : Color.clear)
                    .cornerRadius(20)
            }
            
            // Topic Spin Button
            Button(action: {
                withAnimation { selectedTab = 1 }
            }) {
                Text("Topic Spin")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(selectedTab == 1 ? .black : .gray)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(selectedTab == 1 ? Color.white : Color.clear)
                    .cornerRadius(20)
            }
        }
        .background(Color(red: 0.85, green: 0.92, blue: 0.89)) // Darker mint for the track
        .cornerRadius(20)
        .padding(.horizontal, 24)
    }
}

// MARK: - Record Sub View
struct RecordSubView: View {
    let primaryPurple: Color
    // Catch the engine injected from MimoriApp
    @Environment(MimoriEngine.self) private var engine
    
    // 1. Grants access to the SwiftData database
    @Environment(\.modelContext) private var modelContext
    // 2. Allows this full-screen view to close itself
    @Environment(\.dismiss) private var dismiss
    
    // @State private var isRecording = true
    @State private var waveHeights: [CGFloat] = Array(repeating: 20, count: 40)
    let timer = Timer.publish(every: 0.15, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(spacing: 60) {
            Text("Record The Convo")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(primaryPurple)
            
            // Show the actual elapsed recording time
            Text(engine.recordingTimer)
                .font(.system(size: 48, weight: .light, design: .monospaced))
                .foregroundColor(primaryPurple)
            
            // Simulated Waveform (Reacts to the Engine)
            HStack(spacing: 4) {
                ForEach(0..<40, id: \.self) { index in
                    Capsule()
                        .fill(Color.black)
                        .frame(width: 3, height: waveHeights[index])
                        .animation(.easeInOut(duration: 0.15), value: waveHeights[index])
                }
            }
            .frame(height: 100)
            .onReceive(timer) { _ in
                // Read from the engine's real state!
                if engine.isRecording {
                    for i in 0..<40 {
                        waveHeights[i] = CGFloat.random(in: 10...80)
                    }
                } else {
                    for i in 0..<40 {
                        waveHeights[i] = 4
                    }
                }
            }
            
            Text(engine.isRecording ? "Recording ..." : "Stopped")
                .font(.system(size: 20, weight: .bold, design: .default).italic())
                .foregroundColor(primaryPurple)
            
            Spacer()
            
            // Start / Stop Hardware Button
            Button(action: {
                if engine.isRecording {
                    engine.stopRecording()
                } else {
                    engine.startRecording()
                }
            }) {
                ZStack {
                    Circle()
                        .fill(primaryPurple)
                        .frame(width: 80, height: 80)
                    
                    if engine.isRecording {
                        // Square STOP icon
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white)
                            .frame(width: 30, height: 30)
                    } else {
                        // Microphone START icon
                        Image(systemName: "mic.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.bottom, 40)
        }
        .onChange(of: engine.currentSummary) { oldValue, newValue in
            // When the summary is no longer empty, the AI is done!
            if !newValue.isEmpty {
                saveSessionToDatabase()
            }
        }
    }
    
    private func saveSessionToDatabase() {
        print("💾 [Mimori DB] Starting save process...")
        print("🎤 [Mimori DB] Transcript: \(engine.currentTranscript)")
        print("🧠 [Mimori DB] Summary: \(engine.currentSummary)")
        // 1. Create a new record using the engine's data
        let newRecord = ConversationRecord(
            date: Date(),
            audioFileURL: engine.recordingURL,
            transcription: engine.currentTranscript,
            summary: engine.currentSummary,
            notes: "", // User will fill this in HistoryView
            emotionEmoji: "🐶", // Default placeholder
            isCompleted: false // Keeps it 'unread' for the Home View banner
        )
        
        // 2. Insert into the database
        modelContext.insert(newRecord)
        print("✅ [Mimori DB] Successfully inserted into SwiftData!")
        
        // Note: SwiftData auto-saves in the background, but you can
        // force it immediately with: try? modelContext.save()
        
        // 3. Reset the engine for the next time the user opens it
        engine.currentTranscript = ""
        engine.currentSummary = ""
        
        // 4. Close the recording screen
        dismiss()
    }
    
}

// MARK: - Spin Sub View
struct SpinSubView: View {
    let primaryPurple: Color
    @State private var rotation: Double = 0
    @State private var showTopic = false
    
    var body: some View {
        VStack {
            Text("Spin The Topic")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(primaryPurple)
            
            HStack {
                Spacer()
                // Dropdown mock
                HStack {
                    Text("Dreams")
                        .foregroundColor(primaryPurple)
                    Image(systemName: "chevron.down")
                        .foregroundColor(primaryPurple)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.white)
                .cornerRadius(20)
                .padding(.trailing, 24)
            }
            
            Spacer()
            
            ZStack(alignment: .leading) {
                // The Wheel (Offset to the left side of the screen)
                GeometryReader { geometry in
                    ZStack {
                        Circle()
                            .fill(primaryPurple)
                        
                        // Wedges
                        Path { path in
                            path.move(to: CGPoint(x: 200, y: 200))
                            path.addArc(center: CGPoint(x: 200, y: 200), radius: 200, startAngle: .degrees(0), endAngle: .degrees(60), clockwise: false)
                        }.fill(Color.white)
                        
                        Path { path in
                            path.move(to: CGPoint(x: 200, y: 200))
                            path.addArc(center: CGPoint(x: 200, y: 200), radius: 200, startAngle: .degrees(120), endAngle: .degrees(180), clockwise: false)
                        }.fill(Color.white)
                        
                        Path { path in
                            path.move(to: CGPoint(x: 200, y: 200))
                            path.addArc(center: CGPoint(x: 200, y: 200), radius: 200, startAngle: .degrees(240), endAngle: .degrees(300), clockwise: false)
                        }.fill(Color.white)
                    }
                    .frame(width: 400, height: 400)
                    .rotationEffect(.degrees(rotation))
                    .offset(x: -250) // Pushes it off-screen to match design
                    .onTapGesture {
                        spinWheel()
                    }
                    
                    // Center Pointer
                    Image(systemName: "arrowtriangle.right.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                        .offset(x: 130, y: 180)
                }
                .frame(height: 400)
                
                // Topic Pop-up
                if showTopic {
                    Text("What do you want to\nbe when you grow up?")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(red: 0.35, green: 0.55, blue: 0.45)) // Dark Green text
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
                    // Arrow pointing left
                        .overlay(
                            Image(systemName: "arrowtriangle.left.fill")
                                .foregroundColor(.white)
                                .offset(x: -10),
                            alignment: .leading
                        )
                        .offset(x: 160) // Positioned next to wheel
                        .transition(.scale)
                }
            }
            
            Spacer()
        }
    }
    
    private func spinWheel() {
        showTopic = false
        withAnimation(.easeOut(duration: 2.0)) {
            // Spin multiple times and land randomly
            rotation += Double.random(in: 720...1440)
        }
        
        // Show topic after spin finishes
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.spring()) {
                showTopic = true
            }
        }
    }
}

#Preview {
    RecordMainView()
        .environment(MimoriEngine()) // Provide a dummy engine for the preview
}
