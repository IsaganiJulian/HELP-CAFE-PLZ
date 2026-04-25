# StudySpot — iOS App

A cute doodle-aesthetic iOS app that helps you find the perfect cafe or study spot,
powered by OpenStreetMap (free, no key) and the Gemini AI free tier.

---

## Features
- **Discover** — Find cafes, libraries, and study spots near you via OpenStreetMap (100% free)
- **Filter** — By WiFi, parking, outdoor seating, wheelchair access, transport mode, distance
- **Map + List** — Toggle between map pins and a card list view
- **My Notes** — Write personal notes about spots: drink ordered, ratings (1–10), tags, date
- **Ask AI** — Chat with a Gemini-powered agent that reads your notes and recommends spots
- **Saved** — Bookmark your favorite spots

---

## APIs Used (All Free)

| Service | Cost | Sign-up |
|---|---|---|
| OpenStreetMap Overpass API | Free, no key | None |
| Google Gemini API (gemini-2.0-flash) | Free tier: 1,500 req/day | Google account only |
| Apple MapKit | Free | Apple Developer account |

---

## Setup Instructions

### Step 1 — Get your free Gemini API key

1. Go to **https://aistudio.google.com/app/apikey**
2. Sign in with your Google account
3. Click **"Create API key"**
4. Copy the key

### Step 2 — Create the Xcode project

1. Open **Xcode** (14.0 or later)
2. **File → New → Project**
3. Choose **iOS → App**
4. Set:
   - **Product Name**: `StudySpot`
   - **Bundle Identifier**: `com.yourname.studyspot` (or anything you like)
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Storage**: None (we handle SwiftData ourselves)
5. **Uncheck** "Include Tests" (optional)
6. Save the project somewhere — the default location is fine

### Step 3 — Add the source files

1. In Xcode's project navigator, **delete** the default `ContentView.swift` and `StudySpotApp.swift` that Xcode created
2. Right-click the `StudySpot` group → **Add Files to "StudySpot"**
3. Navigate to `/Users/isaganijulian/StudySpot/StudySpot/`
4. Select **all files and folders**, make sure **"Create groups"** is selected, then click **Add**

The folder structure you're adding:
```
StudySpot/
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
