import Foundation
import SwiftData
import CoreLocation

// MARK: - Chat Message Model
struct ChatMessage: Identifiable {
    let id: UUID = UUID()
    let role: ChatRole
    var content: String
    var toolSteps: [ToolStep] = []
    let timestamp: Date = Date()

    enum ChatRole { case user, assistant }
}

struct ToolStep: Identifiable {
    let id: UUID = UUID()
    let toolName: String
    var status: Status = .running

    enum Status { case running, done }

    var displayName: String {
        switch toolName {
        case "search_user_notes":       return "Checking your notes..."
        case "get_nearby_spots":        return "Finding nearby spots..."
        case "get_preferences_summary": return "Reading your preferences..."
        case "get_spot_notes":          return "Looking up that spot..."
        default:                        return "Thinking..."
        }
    }

    var doneLabel: String { displayName.replacingOccurrences(of: "...", with: " ✓") }
}

// MARK: - Conversation Manager
@MainActor
@Observable
final class ConversationManager {
    var messages: [ChatMessage] = []
    var isThinking = false
    var errorMessage: String?

    private let geminiService = GeminiService()
    private var geminiHistory: [GeminiContent] = []
    var toolExecutor: ToolExecutor?

    private let systemPrompt = """
    You are StudySpot AI — a warm, decisive personal assistant that helps the user find the perfect cafe or study spot.

    You have access to:
    1. The user's personal notes and ratings from past visits (via search_user_notes and get_spot_notes)
    2. Nearby study spots from OpenStreetMap (via get_nearby_spots)
    3. A summary of their preferences (via get_preferences_summary)

    Personality:
    - Warm, encouraging, and a little playful
    - Decisive — always give ONE clear top recommendation, then 1–2 alternatives at most
    - Reference the user's own words back to them (e.g. "you called it a 10/10 strawberry chai")
    - If the user mentions a specific drink or vibe, search their notes for it first

    Rules:
    - ALWAYS call at least one tool before making a recommendation
    - Never make up spot details — only recommend places from tool results
    - Keep responses concise (3–5 sentences max unless asked for more)
    - Use fun, warm language — like a knowledgeable friend, not a directory
    """

    // MARK: - Send Message

    func send(userText: String) async {
        guard let executor = toolExecutor else {
            errorMessage = "Agent not configured yet."
            return
        }

        // Add user message to UI
        let userMsg = ChatMessage(role: .user, content: userText)
        messages.append(userMsg)
        isThinking = true
        errorMessage = nil

        // Add to Gemini history
        geminiHistory.append(.user(userText))

        // Add placeholder assistant message for tool steps display
        var assistantMsg = ChatMessage(role: .assistant, content: "")
        messages.append(assistantMsg)

        do {
            let responseText = try await runAgentLoop(executor: executor, assistantMsgIndex: messages.count - 1)
            messages[messages.count - 1].content = responseText
            geminiHistory.append(.model(responseText))
        } catch {
            messages[messages.count - 1].content = "Hmm, something went wrong. Try again?"
            errorMessage = error.localizedDescription
        }

        isThinking = false
    }

    // MARK: - Agentic Loop

    private func runAgentLoop(executor: ToolExecutor, assistantMsgIndex: Int, depth: Int = 0) async throws -> String {
        guard depth < 5 else { return "I got a bit turned around. Could you rephrase that?" }

        let response = try await geminiService.generate(
            systemInstruction: systemPrompt,
            contents: geminiHistory,
            tools: AgentTools.all
        )

        let functionCalls = response.functionCalls

        if functionCalls.isEmpty {
            // No more tool calls — return the text
            return response.textContent ?? "I'm not sure what to recommend. Try adding more notes about places you've visited!"
        }

        // Execute each tool call
        var toolResults: [GeminiFunctionResponse] = []

        for call in functionCalls {
            // Add tool step to the assistant message UI
            var step = ToolStep(toolName: call.name)
            messages[assistantMsgIndex].toolSteps.append(step)
            let stepIndex = messages[assistantMsgIndex].toolSteps.count - 1

            let result = await executor.execute(functionCall: call)
            toolResults.append(GeminiFunctionResponse(name: call.name, response: result))

            // Mark step done
            messages[assistantMsgIndex].toolSteps[stepIndex].status = .done
        }

        // Add function calls + results to history
        geminiHistory.append(.modelFunctionCalls(functionCalls))
        geminiHistory.append(.userFunctionResults(toolResults))

        // Recurse for the next turn
        return try await runAgentLoop(executor: executor, assistantMsgIndex: assistantMsgIndex, depth: depth + 1)
    }

    // MARK: - Reset

    func clearHistory() {
        messages = []
        geminiHistory = []
        errorMessage = nil
    }
}
