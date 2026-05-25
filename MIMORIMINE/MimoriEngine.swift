//
//  MimoriEngine.swift
//  MIMORIMINE
//
//  Created by Hanif Nur Ilham Sanjaya on 22/05/26.
//

import Foundation
import AVFoundation
import Speech
import Observation

@Observable
class MimoriEngine: NSObject, AVAudioRecorderDelegate, AVAudioPlayerDelegate {
    
    // MARK: - Published Variables (UI reacts to these)
    var isRecording = false
    var isPlaying = false
    var currentTranscript = ""
    var currentSummary = ""
    var recordingTimer = "00:00"
    
    // MARK: - Private Variables (Internal engine parts)
    private var audioRecorder: AVAudioRecorder?
    private var audioPlayer: AVAudioPlayer?
    var recordingURL: URL?
    private var timer: Timer?
    private var recordDuration = 0
    
    // We will initialize the audio session here
    override init() {
        super.init()
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: .defaultToSpeaker)
            try session.setActive(true)
            
            // Ask user for mic permission
            if #available(iOS 17.0, *) {
                AVAudioApplication.requestRecordPermission { allowed in
                    if !allowed {
                        print("Microphone permission denied.")
                    }
                }
            } else {
                session.requestRecordPermission { allowed in
                    if !allowed {
                        print("Microphone permission denied.")
                    }
                }
            }
        } catch {
            print("Failed to set up audio session: \(error)")
        }
    }
    
// MARK: - Audio Recording Controls
    func startRecording() {
        let documentPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        recordingURL = documentPath.appendingPathComponent("\(UUID().uuidString).m4a")
        
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 12000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: recordingURL!, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.record()
            
            isRecording = true
            startTimer()
        } catch {
            print("Could not start recording: \(error)")
        }
    }
    
    func stopRecording() {
        audioRecorder?.stop()
        isRecording = false
        stopTimer()
        
        // Once recording stops, automatically kick off transcription
        if let url = recordingURL {
            transcribeAudio(url: url)
        }
    }

    private func startTimer() {
        recordDuration = 0
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.recordDuration += 1
            let minutes = self.recordDuration / 60
            let seconds = self.recordDuration % 60
            self.recordingTimer = String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
// MARK: - AI & Transcription
    private func transcribeAudio(url: URL) {
        // Request permission for speech recognition
        SFSpeechRecognizer.requestAuthorization { authStatus in
            guard authStatus == .authorized else { return }
            
            // Safely initialize with the Indonesian Locale
            guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "id-ID")) else {
                print("Bahasa Indonesia speech recognition not supported on this device.")
                return
            }
            
            let request = SFSpeechURLRecognitionRequest(url: url)
            
            recognizer.recognitionTask(with: request) { [weak self] result, error in
                guard let self = self else { return }
                
                if let result = result {
                    // Update transcript as it processes
                    self.currentTranscript = result.bestTranscription.formattedString
                    
                    if result.isFinal {
                        // When done, trigger the summarizer
                        self.generateSummary(from: self.currentTranscript)
                    }
                }
            }
        }
    }
    
    private func generateSummary(from text: String) {
        // Note for CE Student:
        // Real on-device summarization usually requires importing an MLModel via CoreML
        // or using an external API request (like OpenAI).
        // For now, we will simulate a network delay and generate a placeholder string
        // so you can build the UI without getting blocked by machine learning architecture.
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.currentSummary = "Summary generated: You and your child discussed what they want to be when they grow up. They felt happy about the idea of being an astronaut."
        }
    }
}
