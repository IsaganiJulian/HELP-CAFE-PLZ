import Foundation

// MARK: - Gemini Service
/// Calls the Google Gemini API (free tier).
/// Model: gemini-2.0-flash  —  1,500 requests/day free, no credit card needed.
/// Get your key at: https://aistudio.google.com/app/apikey
struct GeminiService {
    private let apiKey: String
    private let model = "gemini-2.0-flash"

    private var baseURL: String {
        "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent?key=\(apiKey)"
    }

    init(apiKey: String = Constants.geminiAPIKey) {
        self.apiKey = apiKey
    }

    // MARK: - Generate with Tool Use
    func generate(
        systemInstruction: String,
        contents: [GeminiContent],
        tools: [GeminiTool]
    ) async throws -> GeminiResponse {
        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30

        let body = GeminiRequest(
            systemInstruction: GeminiSystemInstruction(parts: [GeminiPart.text(systemInstruction)]),
            contents: contents,
            tools: tools.isEmpty ? nil : tools,
            generationConfig: GeminiGenerationConfig(
                temperature: 0.7,
                maxOutputTokens: 1024
            )
        )

        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw GeminiError.apiError(http.statusCode, errorBody)
        }

        return try JSONDecoder().decode(GeminiResponse.self, from: data)
    }
}

// MARK: - Request Types

struct GeminiRequest: Encodable {
    let systemInstruction: GeminiSystemInstruction
    let contents: [GeminiContent]
    let tools: [GeminiTool]?
    let generationConfig: GeminiGenerationConfig
}

struct GeminiSystemInstruction: Encodable {
    let parts: [GeminiPart]
}

struct GeminiGenerationConfig: Encodable {
    let temperature: Double
    let maxOutputTokens: Int
}

// MARK: - Content & Parts

struct GeminiContent: Codable {
    let role: String   // "user" or "model"
    let parts: [GeminiPart]

    static func user(_ text: String) -> GeminiContent {
        GeminiContent(role: "user", parts: [.text(text)])
    }

    static func model(_ text: String) -> GeminiContent {
        GeminiContent(role: "model", parts: [.text(text)])
    }

    static func userFunctionResults(_ results: [GeminiFunctionResponse]) -> GeminiContent {
        GeminiContent(role: "user", parts: results.map { .functionResponse($0) })
    }

    static func modelFunctionCalls(_ calls: [GeminiFunctionCall]) -> GeminiContent {
        GeminiContent(role: "model", parts: calls.map { .functionCall($0) })
    }
}

enum GeminiPart: Codable {
    case text(String)
    case functionCall(GeminiFunctionCall)
    case functionResponse(GeminiFunctionResponse)

    // Custom coding
    enum CodingKeys: String, CodingKey {
        case text, functionCall, functionResponse
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .text(let t):               try container.encode(t, forKey: .text)
        case .functionCall(let fc):      try container.encode(fc, forKey: .functionCall)
        case .functionResponse(let fr):  try container.encode(fr, forKey: .functionResponse)
        }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let text = try? container.decode(String.self, forKey: .text) {
            self = .text(text)
        } else if let fc = try? container.decode(GeminiFunctionCall.self, forKey: .functionCall) {
            self = .functionCall(fc)
        } else if let fr = try? container.decode(GeminiFunctionResponse.self, forKey: .functionResponse) {
            self = .functionResponse(fr)
        } else {
            self = .text("")
        }
    }

    var textValue: String? {
        if case .text(let t) = self { return t }
        return nil
    }

    var functionCallValue: GeminiFunctionCall? {
        if case .functionCall(let fc) = self { return fc }
        return nil
    }
}

// MARK: - Function Call / Response

struct GeminiFunctionCall: Codable {
    let name: String
    let args: JSONValue
}

struct GeminiFunctionResponse: Codable {
    let name: String
    let response: JSONValue
}

// MARK: - Tools

struct GeminiTool: Encodable {
    let functionDeclarations: [GeminiFunctionDeclaration]
}

struct GeminiFunctionDeclaration: Encodable {
    let name: String
    let description: String
    let parameters: GeminiParameters
}

struct GeminiParameters: Encodable {
    let type: String
    let properties: [String: GeminiProperty]
    let required: [String]
}

struct GeminiProperty: Encodable {
    let type: String
    let description: String
    var items: GeminiPropertyItems?
    var enumValues: [String]?

    enum CodingKeys: String, CodingKey {
        case type, description, items
        case enumValues = "enum"
    }
}

struct GeminiPropertyItems: Encodable {
    let type: String
}

// MARK: - Response Types

struct GeminiResponse: Decodable {
    let candidates: [GeminiCandidate]

    var firstCandidate: GeminiCandidate? { candidates.first }

    var textContent: String? {
        candidates.first?.content.parts.compactMap { $0.textValue }.joined(separator: "\n")
    }

    var functionCalls: [GeminiFunctionCall] {
        candidates.first?.content.parts.compactMap { $0.functionCallValue } ?? []
    }
}

struct GeminiCandidate: Decodable {
    let content: GeminiContent
    let finishReason: String?
}

// MARK: - JSONValue (handles heterogeneous tool args)
enum JSONValue: Codable, Sendable {
    case string(String)
    case number(Double)
    case bool(Bool)
    case array([JSONValue])
    case object([String: JSONValue])
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil()                            { self = .null }
        else if let b = try? container.decode(Bool.self)   { self = .bool(b) }
        else if let n = try? container.decode(Double.self) { self = .number(n) }
        else if let s = try? container.decode(String.self) { self = .string(s) }
        else if let a = try? container.decode([JSONValue].self) { self = .array(a) }
        else if let o = try? container.decode([String: JSONValue].self) { self = .object(o) }
        else { throw DecodingError.typeMismatch(JSONValue.self,
               .init(codingPath: decoder.codingPath, debugDescription: "Unknown JSON type")) }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let v): try container.encode(v)
        case .number(let v): try container.encode(v)
        case .bool(let v):   try container.encode(v)
        case .array(let v):  try container.encode(v)
        case .object(let v): try container.encode(v)
        case .null:          try container.encodeNil()
        }
    }

    // MARK: Accessors
    var stringValue: String?    { if case .string(let v) = self { return v }; return nil }
    var intValue: Int?          { if case .number(let v) = self { return Int(v) }; return nil }
    var doubleValue: Double?    { if case .number(let v) = self { return v }; return nil }
    var boolValue: Bool?        { if case .bool(let v) = self { return v }; return nil }
    var objectValue: [String: JSONValue]? { if case .object(let v) = self { return v }; return nil }
    var arrayValue: [JSONValue]? { if case .array(let v) = self { return v }; return nil }

    subscript(key: String) -> JSONValue? { objectValue?[key] }
}

// MARK: - Error
enum GeminiError: LocalizedError {
    case apiError(Int, String)
    case noContent

    var errorDescription: String? {
        switch self {
        case .apiError(let code, let body):
            return "Gemini API error \(code): \(body)"
        case .noContent:
            return "AI returned no response."
        }
    }
}
