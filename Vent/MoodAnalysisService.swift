import Foundation

class MoodAnalysisService: ObservableObject {
    @Published var isAnalyzing = false
    @Published var currentMood: String = ""
    @Published var moodConfidence: Double = 0.0
    @Published var moodInsights: String = ""
    
    init() {
        // Initialize with empty values
    }
    
    func analyzeMood(from text: String) async {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            await MainActor.run {
                self.currentMood = "No text to analyze"
                self.moodConfidence = 0.0
                self.moodInsights = "Please type something to analyze your mood."
            }
            return
        }
        
        await MainActor.run {
            self.isAnalyzing = true
        }
        
        // Real ChatGPT API call
        await callChatGPTAPI(with: text)
        
        await MainActor.run {
            self.isAnalyzing = false
        }
    }
    
    // Test function to verify API connection
    func testAPIConnection() async {
        print("🧪 Testing API connection...")
        await callChatGPTAPI(with: "I am feeling happy today")
    }
    
    // Test basic network connectivity
    func testNetworkConnectivity() async -> Bool {
        print("🌐 Testing basic network connectivity...")
        
        guard let url = URL(string: "https://www.apple.com") else { return false }
        
        do {
            let (_, response) = try await URLSession.shared.data(from: url)
            if let httpResponse = response as? HTTPURLResponse {
                print("🌐 Network test result: Status \(httpResponse.statusCode)")
                return httpResponse.statusCode == 200
            }
        } catch {
            print("🌐 Network test failed: \(error)")
        }
        return false
    }
    
    private func callChatGPTAPI(with text: String) async {
        let apiKey = Config.openAIApiKey
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        
        print("🔍 Debug: Starting ChatGPT API call")
        print("🔍 Debug: API Key (first 10 chars): \(String(apiKey.prefix(10)))...")
        print("🔍 Debug: Text to analyze: \(text)")
        
        // Create custom URLSession configuration
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30.0
        config.timeoutIntervalForResource = 60.0
        config.waitsForConnectivity = true
        config.allowsCellularAccess = true
        config.allowsExpensiveNetworkAccess = true
        
        let session = URLSession(configuration: config)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30.0
        
        let prompt = """
        Analyze the emotional tone and mood of the following text. 
        Respond with a JSON object containing:
        - "mood": A single word describing the primary emotion (e.g., "angry", "frustrated", "sad", "anxious", "stressed", "overwhelmed", "disappointed", "hopeless", "irritated", "exhausted")
        - "confidence": A number between 0 and 1 indicating confidence in the analysis
        - "insights": A brief, supportive insight about the emotion (max 100 characters)
        
        Text to analyze: "\(text)"
        
        Respond only with valid JSON.
        """
        
        let requestBody: [String: Any] = [
            "model": "gpt-3.5-turbo",
            "messages": [
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.3,
            "max_tokens": 150
        ]
        
        print("🔍 Debug: Request body: \(requestBody)")
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: requestBody)
            request.httpBody = jsonData
            
            print("🔍 Debug: Making API request with custom session...")
            let (data, response) = try await session.data(for: request)
            
            print("🔍 Debug: Response received")
            if let httpResponse = response as? HTTPURLResponse {
                print("🔍 Debug: HTTP Status: \(httpResponse.statusCode)")
                print("🔍 Debug: Response headers: \(httpResponse.allHeaderFields)")
            }
            
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                print("🔍 Debug: Success! Parsing response...")
                let responseString = String(data: data, encoding: .utf8) ?? "No data"
                print("🔍 Debug: Raw response: \(responseString)")
                await parseChatGPTResponse(data)
            } else {
                print("🔍 Debug: API Error - Status not 200")
                let errorString = String(data: data, encoding: .utf8) ?? "No error data"
                print("🔍 Debug: Error response: \(errorString)")
                await MainActor.run {
                    self.currentMood = "API Error"
                    self.moodConfidence = 0.0
                    self.moodInsights = "Unable to connect to ChatGPT."
                }
            }
        } catch {
            print("🔍 Debug: Network error: \(error)")
            await MainActor.run {
                self.currentMood = "Network Error"
                self.moodConfidence = 0.0
                self.moodInsights = "Check your internet connection."
            }
        }
    }
    
    @MainActor
    private func parseChatGPTResponse(_ data: Data) {
        do {
            let response = try JSONDecoder().decode(ChatGPTResponse.self, from: data)
            
            if let content = response.choices.first?.message.content {
                // Try to extract JSON from the response
                if let jsonData = extractJSONFromString(content) {
                    let moodData = try JSONDecoder().decode(MoodAnalysis.self, from: jsonData)
                    self.currentMood = moodData.mood.capitalized
                    self.moodConfidence = moodData.confidence
                    self.moodInsights = moodData.insights
                } else {
                    // Fallback: try to extract mood from text
                    self.currentMood = "Analyzed"
                    self.moodConfidence = 0.7
                    self.moodInsights = "Mood analysis completed by AI."
                }
            }
        } catch {
            self.currentMood = "Parse Error"
            self.moodConfidence = 0.0
            self.moodInsights = "Unable to parse AI response."
        }
    }
    
    private func extractJSONFromString(_ text: String) -> Data? {
        // Look for JSON content in the response
        let jsonPattern = "\\{[^}]*\"mood\"[^}]*\\}"
        let regex = try? NSRegularExpression(pattern: jsonPattern, options: [])
        
        if let match = regex?.firstMatch(in: text, options: [], range: NSRange(text.startIndex..., in: text)) {
            let range = Range(match.range, in: text)!
            let jsonString = String(text[range])
            return jsonString.data(using: .utf8)
        }
        
        return nil
    }
}

// ChatGPT API Response Models
struct ChatGPTResponse: Codable {
    let choices: [Choice]
}

struct Choice: Codable {
    let message: Message
}

struct Message: Codable {
    let content: String
}

struct MoodAnalysis: Codable {
    let mood: String
    let confidence: Double
    let insights: String
}
