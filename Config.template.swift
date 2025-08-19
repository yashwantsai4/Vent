import Foundation

struct Config {
    // Replace this with your actual OpenAI API key
    // Get one from: https://platform.openai.com/api-keys
    static let openAIApiKey = "YOUR_OPENAI_API_KEY_HERE"
    
    // You can also add other configuration values here
    static let maxVentHistory = 20
    static let moodAnalysisEnabled = true
    
    // ChatGPT Configuration
    static let chatGPTModel = "gpt-3.5-turbo"
    static let maxTokens = 150
    static let temperature = 0.3
}
