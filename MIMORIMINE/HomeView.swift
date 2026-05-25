//
//  SwiftUIView.swift
//  MIMORIMINE
//
//  Created by Hanif Nur Ilham Sanjaya on 22/05/26.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @State private var showingRecordScreen = false
    
    // Connects to your database
    @Query private var records: [ConversationRecord]
    
    private var uncompletedRecord: ConversationRecord? {
        records.first(where: { $0.isCompleted == false })
    }
    
    // Standard spacing for the calendar grid
    let columns = Array(repeating: GridItem(.flexible()), count: 7)
    let daysOfWeek = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    
    // Mock data to match your design (Day 8 and 9 have emojis)
    let mockRecords: [Int: String] = [8: "🦊", 9: "🐶"]
    
    // Design Colors
    let bgColor = Color(red: 0.88, green: 0.96, blue: 0.93) // Light Mint
    let primaryPurple = Color(red: 0.28, green: 0.23, blue: 0.55) // Deep Purple
    let circleGray = Color(red: 0.65, green: 0.67, blue: 0.79) // Calendar circle
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // 1. Background Color
                bgColor.ignoresSafeArea()
                
                // 2. Main Scrolling Content
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        headerSection
                        
                        greetingSection
                        
                        // Banner (Simulating a saved unread record)
                        // Replace the existing banner call with this:
                        if let pendingRecord = uncompletedRecord {
                            // We pass the REAL record to the HistoryView now!
                            NavigationLink(destination: HistoryView(record: pendingRecord)) {
                                savedRecordBannerUI
                            }
                        }
                        
                        monthSelector
                        
                        calendarSection
                        
                        // Extra space at the bottom so the calendar isn't hidden by the mic
                        Spacer().frame(height: 120)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                }
                
                // 3. Floating Bottom Microphone Area
                bottomMicButton
            }
            .fullScreenCover(isPresented: $showingRecordScreen) {
                    RecordMainView()
                }
        }

    }
    
    // MARK: - Subviews
    
    private var headerSection: some View {
        HStack {
            Text("Home")
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(primaryPurple)
            
            Spacer()
            
            // Search Button
            Button(action: {
                // Search action goes here
            }) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(width: 50, height: 50)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
            }
        }
    }
    
    private var greetingSection: some View {
        Text("Hello, Yanto!")
            .font(.system(size: 28, weight: .regular))
            .foregroundColor(primaryPurple)
    }
    
    private var savedRecordBannerUI: some View {
        NavigationLink(destination: HistoryView(record: ConversationRecord(summary: "Saved session summary here..."))) {
            HStack {
                Text("Your record is saved, see your\nsummary here!")
                    .font(.system(size: 16))
                    .foregroundColor(primaryPurple)
                
                Spacer()
                
                Text("Detail >")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
            }
            .padding(20)
            .background(circleGray.opacity(0.3))
            .cornerRadius(20)
        }
    }
    
    private var monthSelector: some View {
        HStack {
            Spacer()
            Text("May 2026")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(primaryPurple)
            Image(systemName: "chevron.down")
                .foregroundColor(primaryPurple)
            Spacer()
        }
        .padding(.vertical, 10)
    }
    
    private var calendarSection: some View {
        VStack(spacing: 15) {
            // Days of the week header
            HStack {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 16))
                        .foregroundColor(primaryPurple)
                        .frame(maxWidth: .infinity)
                }
            }
            
            // Calendar Grid using LazyVGrid
            LazyVGrid(columns: columns, spacing: 20) {
                // Blank spaces for the first 5 days (May 2026 starts on a Friday)
                ForEach(0..<5, id: \.self) { _ in
                    Text("")
                }
                
                // Actual Days 1 through 31
                ForEach(1...31, id: \.self) { day in
                    VStack(spacing: 5) {
                        if let emoji = mockRecords[day] {
                            // If there is a record, show emoji
                            Text(emoji)
                                .font(.system(size: 32))
                        } else {
                            // Empty Day Circle
                            Circle()
                                .fill(circleGray)
                                .frame(width: 40, height: 40)
                        }
                        
                        Text("\(day)")
                            .font(.system(size: 12))
                            .foregroundColor(primaryPurple)
                    }
                }
            }
        }
    }
    
    private var bottomMicButton: some View {
        ZStack {
            // Note: In a real app, you would import your custom cloud vector art here.
            // Image("cloudBackground").resizable().scaledToFit()
            
            // The Mic Button
            Button(action: {
                // Trigger Recording View here
                showingRecordScreen = true
                print("Mic tapped!")
            }) {
                Image(systemName: "mic.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.mint)
                    .frame(width: 80, height: 80)
                    .background(primaryPurple)
                    .clipShape(Circle())
                    // Adds the outer ring effect
                    .overlay(Circle().strokeBorder(bgColor, lineWidth: 6))
                    .shadow(color: primaryPurple.opacity(0.3), radius: 10, y: 5)
            }
            .offset(y: -20) // Nudges the button up slightly
        }
        .frame(maxWidth: .infinity)
        // Background to simulate the clouds area for now
        .background(circleGray.opacity(0.4).ignoresSafeArea())
    }
}

#Preview {
    HomeView()
}
