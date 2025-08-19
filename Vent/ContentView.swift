import SwiftUI

struct ContentView: View {
    @State private var isVenting = false
    @State private var ventStartTime: Date?
    @State private var ventDuration: TimeInterval = 0
    @State private var ventHistory: [VentSession] = []
    @State private var frustrationText = ""
    @StateObject private var moodService = MoodAnalysisService()
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.green.opacity(0.3), Color.yellow.opacity(0.3),Color.blue.opacity(0.3)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                // Title
                Text("Vent")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .padding(.top, 60)
                
                // Text input for frustrations
                VStack(alignment: .leading, spacing: 12) {
                    Text("What's on your mind?")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .padding(.horizontal,75)
                    
                    TextField("Type your frustrations here...", text: $frustrationText, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(3...6)
                        .padding(.horizontal, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(.ultraThinMaterial)
                        )
                        .disabled(isVenting)
                    
                    // Mood Analysis Button
                    Button(action: {
                        Task {
                            // Test network connectivity first
                            let isConnected = await moodService.testNetworkConnectivity()
                            if isConnected {
                                await moodService.analyzeMood(from: frustrationText)
                            } else {
                                await MainActor.run {
                                    moodService.currentMood = "No Internet"
                                    moodService.moodConfidence = 0.0
                                    moodService.moodInsights = "Please check your internet connection."
                                }
                            }
                        }
                    }) {
                        HStack {
                            if moodService.isAnalyzing {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .foregroundColor(.white)
                            } else {
                                Image(systemName: "brain.head.profile")
                                    .foregroundColor(.white)
                            }
                            Text(moodService.isAnalyzing ? "Analyzing..." : "Analyze Mood")
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                                                .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(
                                    moodService.isAnalyzing ? 
                                    LinearGradient(colors: [Color.gray, Color.gray], startPoint: .leading, endPoint: .trailing) :
                                    LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing)
                                )
                        )
                    }
                    .disabled(frustrationText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || moodService.isAnalyzing)
                    
                    // Mood Analysis Results
                    if !moodService.currentMood.isEmpty && !moodService.isAnalyzing {
                        VStack(spacing: 8) {
                            HStack {
                                Text("Detected Mood:")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(moodService.currentMood)
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                            }
                            
                            if !moodService.moodInsights.isEmpty {
                                Text(moodService.moodInsights)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.top, 4)
                            }
                            
                            // Confidence bar
                            HStack {
                                Text("Confidence:")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Spacer()
                                ProgressView(value: moodService.moodConfidence)
                                    .frame(width: 60)
                                Text("\(Int(moodService.moodConfidence * 100))%")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(.ultraThinMaterial)
                        )
                        .transition(.opacity.combined(with: .scale))
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Main vent button
                Button(action: {
                    if isVenting {
                        stopVenting()
                    } else {
                        startVenting()
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(
                                isVenting ? 
                                LinearGradient(colors: [.red, .orange], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .frame(width: 200, height: 200)
                            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                        
                        VStack(spacing: 8) {
                            if isVenting {
                                   Image("lotus")   // custom asset
                                       .resizable()
                                       .scaledToFit()
                                       .frame(width: 60, height: 60)
                                       .foregroundColor(.white)
                               } else {
                                   Image(systemName: "mic.fill")   // SF Symbol
                                       .font(.system(size: 60))
                                       .foregroundColor(.white)
                               }
                            
                            Text(isVenting ? "Stop" : "Vent")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                    }
                }
                .scaleEffect(isVenting ? 1.1 : 1.0)
                .animation(.easeInOut(duration: 0.2), value: isVenting)
                
                // Vent duration display
                if isVenting {
                    VStack(spacing: 8) {
                        Text("Venting for:")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text(formatDuration(ventDuration))
                            .font(.system(size: 36, weight: .bold, design: .monospaced))
                            .foregroundColor(.primary)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(.ultraThinMaterial)
                    )
                }
                
                Spacer()
                
                // Vent history
                if !ventHistory.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent Vents")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(ventHistory.prefix(5), id: \.id) { session in
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            VStack(alignment: .leading) {
                                                Text(session.date, style: .time)
                                                    .font(.subheadline)
                                                    .foregroundColor(.secondary)
                                                Text(formatDuration(session.duration))
                                                    .font(.caption)
                                                    .foregroundColor(.primary)
                                            }
                                            
                                            Spacer()
                                            
                                            Image(systemName: "clock")
                                                .foregroundColor(.blue)
                                        }
                                        
                                        if !session.text.isEmpty {
                                            Text(session.text)
                                                .font(.caption)
                                                .foregroundColor(.primary)
                                                .lineLimit(2)
                                                .padding(.top, 4)
                                        }
                                        
                                        if !session.mood.isEmpty {
                                            HStack {
                                                Text("Mood: \(session.mood)")
                                                    .font(.caption)
                                                    .foregroundColor(.blue)
                                                Spacer()
                                                Text("\(Int(session.moodConfidence * 100))%")
                                                    .font(.caption2)
                                                    .foregroundColor(.secondary)
                                            }
                                            .padding(.top, 2)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(.ultraThinMaterial)
                                    )
                                }
                            }
                        }
                        .frame(maxHeight: 200)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            if isVenting {
                ventDuration = Date().timeIntervalSince(ventStartTime ?? Date())
            }
        }
    }
    
    private func startVenting() {
        isVenting = true
        ventStartTime = Date()
        ventDuration = 0
    }
    
    private func stopVenting() {
        isVenting = false
        
        if let startTime = ventStartTime {
            let session = VentSession(
                id: UUID(),
                date: startTime,
                duration: ventDuration,
                text: frustrationText,
                mood: moodService.currentMood,
                moodConfidence: moodService.moodConfidence
            )
            ventHistory.insert(session, at: 0)
            
            // Keep only last 20 sessions
            if ventHistory.count > 20 {
                ventHistory = Array(ventHistory.prefix(20))
            }
        }
        
        ventStartTime = nil
        ventDuration = 0
        frustrationText = ""
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct VentSession {
    let id: UUID
    let date: Date
    let duration: TimeInterval
    let text: String
    let mood: String
    let moodConfidence: Double
}

#Preview {
    ContentView()
}
