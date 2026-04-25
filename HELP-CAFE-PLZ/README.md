

# HELP-CAFE-PLZ

HELP-CAFE-PLZ is a US-centric coffee shop and cafe discovery app focused on helping users find curated, high-quality coffee spots. The app blends user-driven ratings, notes, and favorites with a clean, modular interface—making it easy to discover, log, and remember the best places for coffee. Designed for easy expansion, it lays the groundwork for future explainable AI (XAI) recommendations and personalized spot curation.

## Features & Core Goals
- **Curated Discovery**: Find the best coffee shops and cafes by state and city, with a focus on quality and user curation.
- **Personal Logging**: Log drinks, add notes, and rate shops and menu items to build your own coffee journey.
- **Favorites & Pinning**: Save and pin your favorite spots for quick access and trip planning.
- **Modular, Theme-Driven UI**: Enjoy a clean, customizable interface that’s easy to expand and restyle.
- **Future-Ready AI**: Built for future explainable AI (XAI) recommendations, so you’ll get smarter, more personalized suggestions as the app evolves.

## Getting Started
1. Clone this repo: `git clone https://github.com/IsaganiJulian/HELP-CAFE-PLZ.git`
2. Open in VS Code
3. Follow the project outline in `PROJECT_OUTLINE.md`

## Project Outline
- **Models**: Core data models (CoffeeShopModel, MenuItem, UserDrinkPreference, FilterPreferences)
- **ViewModels**: State and logic for each screen (Discovery, Detail, Saved/Favorites)
- **Views**: SwiftUI screens and modular components (Discovery, Shop Detail, Saved/Favorites)
- **Services**: Data fetching (Overpass API), AI (Gemini), location, and notes repository
- **Design**: Theme and style files for a consistent, modern look

## Contributing
Pull requests and issues are welcome!

## License
MIT
├── StudySpotApp.swift
├── ContentView.swift
├── Design/
│   ├── Theme.swift
│   └── DoodleComponents.swift
├── Models/
│   ├── StudySpotModel.swift
│   ├── PersonalNote.swift
│   ├── PlaceResult.swift
│   └── FilterPreferences.swift
├── Services/
│   ├── LocationService.swift
│   ├── OverpassService.swift
│   ├── GeminiService.swift
│   ├── NotesRepository.swift
│   └── Constants.swift
├── Agent/
│   ├── AgentTools.swift
│   ├── ToolExecutor.swift
│   └── ConversationManager.swift
├── ViewModels/
│   ├── DiscoveryViewModel.swift
│   ├── NoteEditorViewModel.swift
│   └── AgentViewModel.swift
└── Views/
    ├── Discovery/
    │   ├── DiscoveryView.swift
    │   ├── SpotCardView.swift
    │   ├── FilterSheetView.swift
    │   └── SpotDetailView.swift
    ├── Notes/
    │   ├── NotesListView.swift
    │   └── NoteEditorView.swift
    ├── Agent/
    │   ├── AgentChatView.swift
    │   └── ChatBubbleView.swift
    └── Saved/
        └── SavedSpotsView.swift
```

### Step 4 — Add your Gemini API key

Open `Services/Constants.swift` and replace the placeholder:

```swift
static let geminiAPIKey = "YOUR_GEMINI_API_KEY_HERE"
// Replace with your actual key, e.g.:
static let geminiAPIKey = "AIzaSy..."
```

### Step 5 — Configure Info.plist permissions

The app needs location access. In Xcode:

1. Click your project in the navigator → Select the **StudySpot target** → **Info** tab
2. Add these two keys (click the `+` button):

| Key | Value |
|---|---|
| `NSLocationWhenInUseUsageDescription` | "StudySpot uses your location to find cafes and study spots near you." |

### Step 6 — Set Deployment Target

1. Select your project → **StudySpot target** → **General** tab
2. Set **Minimum Deployments** to **iOS 17.0**

### Step 7 — Build and Run

1. Select a simulator (iPhone 15 or later recommended) or your physical device
2. Press **⌘R** to build and run
3. When prompted, allow location access

---

## How the AI Feature Works

1. Visit a spot and write a note: *"The strawberry chai cold foam was a 10/10!"*
2. Tag it: `strawberry chai`, `cold foam`
3. Rate the drink: **10/10**
4. Later, open **Ask AI** and type: *"Find me somewhere with a 10/10 chai drink"*
5. The AI will:
   - Search your notes for high-rated chai spots
   - Check what's currently open nearby
   - Recommend the specific spot, quoting your own review back to you

The AI can call multiple tools in one response:
- `search_user_notes` — searches your personal notes
- `get_nearby_spots` — fetches live data from OpenStreetMap
- `get_preferences_summary` — summarizes your taste profile
- `get_spot_notes` — deep-dives into notes for a specific place

---

## App Architecture

```
SwiftUI Views
    ↓
ViewModels (@Observable)
    ↓
Services                          Agent
├── LocationService (CoreLocation) ├── ConversationManager
├── OverpassService (OSM API)      ├── ToolExecutor
├── GeminiService (Gemini API)     └── AgentTools
└── NotesRepository (SwiftData)
    ↓
SwiftData (local persistence)
├── StudySpotModel
└── PersonalNote
```

---

## Design System

The doodle aesthetic is built from:
- **Font**: SF Pro Rounded (`.fontDesign(.rounded)`) — bold weights for headings
- **Colors**: Warm cream background, coffee browns, sage green, dusty pink, warm yellow, lavender
- **Borders**: Dashed stroke style (`StrokeStyle(lineWidth: 1.8, dash: [8, 5])`) on all cards and buttons
- **Shadows**: Soft warm drop shadows offset slightly right-down for a hand-drawn depth effect
- **Decorations**: Canvas-drawn doodle icons (coffee cup, stars, hearts, sparkles)

---

## Troubleshooting

**"No spots found" in Discover**
- Make sure location is enabled in Settings → Privacy → Location Services → StudySpot
- Try increasing the search radius in filters
- The Overpass API may occasionally be slow — retry after a few seconds

**AI gives error responses**
- Double-check your Gemini API key in `Constants.swift`
- The free tier allows 1,500 requests/day — unlikely to hit this in personal use
- Make sure you have an internet connection

**Build errors**
- Confirm deployment target is iOS 17.0+
- Make sure all files were added to the correct target (check the "Target Membership" checkbox in the file inspector)
