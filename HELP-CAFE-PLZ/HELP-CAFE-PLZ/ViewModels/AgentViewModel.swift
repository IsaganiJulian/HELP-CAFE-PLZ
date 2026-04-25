import Foundation
import SwiftData
import CoreLocation
import Observation

@MainActor
@Observable
final class AgentViewModel {
    let conversationManager = ConversationManager()

    private let locationService = LocationService()
    private let overpassService = OverpassService()

    func setup(context: ModelContext) {
        let repo = NotesRepository(context: context)
        let executor = ToolExecutor(
            notesRepo: repo,
            overpassService: overpassService,
            userLocation: locationService.currentLocation
        )
        conversationManager.toolExecutor = executor

        // Refresh location asynchronously
        Task {
            if let loc = try? await locationService.fetchLocation() {
                conversationManager.toolExecutor?.userLocation = loc
            }
        }
    }

    func send(_ text: String) async {
        await conversationManager.send(userText: text)
    }

    func clear() {
        conversationManager.clearHistory()
    }
}
