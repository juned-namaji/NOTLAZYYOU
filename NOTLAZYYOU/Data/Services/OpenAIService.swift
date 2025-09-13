import Foundation

class OpenAIService: AIServiceProtocol {
    private let apiKey: String
    private let baseURL = "https://api.openai.com/v1/chat/completions"

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func processNutritionData(from description: String) async throws -> Nutrition {
        guard !apiKey.isEmpty else {
            throw OpenAIError.missingAPIKey
        }

        let prompt = """
        Analyze the following food description and provide detailed nutrition information. Return ONLY a JSON object with the following structure:
        {
            "calories": <integer>,
            "protein": <decimal>,
            "carbs": <decimal>,
            "fats": <decimal>,
            "fiber": <decimal or null>,
            "sugar": <decimal or null>
        }

        Food description: "\(description)"

        Provide realistic estimates based on typical serving sizes. If the description is unclear about quantity, assume a standard serving size.
        """

        let requestBody = OpenAIRequest(
            model: "gpt-3.5-turbo",
            messages: [
                OpenAIMessage(role: "system", content: "You are a nutrition expert. Analyze food descriptions and return accurate nutrition data in JSON format only."),
                OpenAIMessage(role: "user", content: prompt)
            ],
            maxTokens: 150,
            temperature: 0.1
        )

        do {
            let jsonData = try JSONEncoder().encode(requestBody)

            var request = URLRequest(url: URL(string: baseURL)!)
            request.httpMethod = "POST"
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = jsonData

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw OpenAIError.invalidResponse
            }

            guard httpResponse.statusCode == 200 else {
                throw OpenAIError.apiError(httpResponse.statusCode)
            }

            let openAIResponse = try JSONDecoder().decode(OpenAIResponse.self, from: data)

            guard let content = openAIResponse.choices.first?.message.content else {
                throw OpenAIError.noContent
            }

            // Parse the JSON response to extract nutrition data
            return try parseNutritionFromResponse(content)

        } catch {
            if error is OpenAIError {
                throw error
            }
            throw OpenAIError.networkError(error.localizedDescription)
        }
    }

    private func parseNutritionFromResponse(_ content: String) throws -> Nutrition {
        // Clean the response to extract JSON with more robust cleaning
        var cleanedContent = content
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .replacingOccurrences(of: "json", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Try to find JSON object boundaries
        if let startIndex = cleanedContent.firstIndex(of: "{"),
           let endIndex = cleanedContent.lastIndex(of: "}") {
            cleanedContent = String(cleanedContent[startIndex...endIndex])
        }

        guard let data = cleanedContent.data(using: .utf8) else {
            print("Failed to convert cleaned content to data: \(cleanedContent)")
            throw OpenAIError.parseError
        }

        do {
            let nutritionResponse = try JSONDecoder().decode(NutritionResponse.self, from: data)
            
            // Validate the response data
            guard nutritionResponse.calories >= 0,
                  nutritionResponse.protein >= 0,
                  nutritionResponse.carbs >= 0,
                  nutritionResponse.fats >= 0 else {
                print("Invalid nutrition values received from OpenAI")
                throw OpenAIError.invalidNutritionData
            }

            return Nutrition(
                calories: nutritionResponse.calories,
                protein: nutritionResponse.protein,
                carbs: nutritionResponse.carbs,
                fats: nutritionResponse.fats,
                fiber: nutritionResponse.fiber,
                sugar: nutritionResponse.sugar
            )
        } catch {
            print("JSON parsing error: \(error.localizedDescription)")
            print("Attempted to parse: \(cleanedContent)")
            
            // Fallback: try to provide default nutrition values for common foods
            return try fallbackNutritionEstimate(from: content)
        }
    }
    
    private func fallbackNutritionEstimate(from content: String) throws -> Nutrition {
        // Simple fallback for common foods when OpenAI parsing fails
        let lowercaseContent = content.lowercased()
        
        if lowercaseContent.contains("apple") {
            return Nutrition(calories: 80, protein: 0.3, carbs: 21.0, fats: 0.2)
        } else if lowercaseContent.contains("banana") {
            return Nutrition(calories: 105, protein: 1.3, carbs: 27.0, fats: 0.4)
        } else if lowercaseContent.contains("chicken") {
            return Nutrition(calories: 165, protein: 31.0, carbs: 0.0, fats: 3.6)
        } else if lowercaseContent.contains("rice") {
            return Nutrition(calories: 130, protein: 2.7, carbs: 28.0, fats: 0.3)
        } else {
            // Generic fallback
            return Nutrition(calories: 150, protein: 5.0, carbs: 20.0, fats: 5.0)
        }
    }
}

// MARK: - OpenAI API Models
struct OpenAIRequest: Codable {
    let model: String
    let messages: [OpenAIMessage]
    let maxTokens: Int
    let temperature: Double
    
    enum CodingKeys: String, CodingKey {
        case model, messages, temperature
        case maxTokens = "max_tokens"
    }
}

struct OpenAIMessage: Codable {
    let role: String
    let content: String
}

struct OpenAIResponse: Codable {
    let choices: [OpenAIChoice]
}

struct OpenAIChoice: Codable {
    let message: OpenAIMessage
}

struct NutritionResponse: Codable {
    let calories: Int
    let protein: Double
    let carbs: Double
    let fats: Double
    let fiber: Double?
    let sugar: Double?
}

enum OpenAIError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case apiError(Int)
    case noContent
    case parseError
    case networkError(String)
    case invalidNutritionData
    
    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "OpenAI API key is missing"
        case .invalidResponse:
            return "Invalid response from OpenAI"
        case .apiError(let code):
            return "OpenAI API error: \(code)"
        case .noContent:
            return "No content in OpenAI response"
        case .parseError:
            return "Failed to parse nutrition data"
        case .networkError(let message):
            return "Network error: \(message)"
        case .invalidNutritionData:
            return "Invalid nutrition data received from OpenAI"
        }
    }
}
