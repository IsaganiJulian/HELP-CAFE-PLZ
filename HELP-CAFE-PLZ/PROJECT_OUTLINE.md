# Coffee Shop Finder MVP – Project Outline

## Problem Statement & Vision

Finding a coffee shop that matches my personal preferences is difficult. I want an app that:
- Recommends coffee shops and cafes based on my taste and preferences
- Lets me log, rate, and review the coffee and drinks I try at each shop
- Tracks my ratings and notes to analyze trends and consistency
- Uses my data to help me make better coffee purchasing decisions over time

The MVP will focus on:
- Simple shop discovery and filtering
- Logging and rating drinks at each shop
- Clean, modular UI for easy expansion

This project is designed for phased growth, with future features planned for deeper analytics, smarter recommendations, and more social or sharing options as the app evolves.

---

## 1. Project Setup & Foundation

- **Define project goals and MVP scope**
  - Coffee shop/cafe only (no libraries or generic study spots)
  - Highlight best coffees and drinks based on user preferences
  - Simple, clean, and modular UI for easy future restyling

- **Set up clean, modular SwiftUI architecture**
  - Use MVVM (Model-View-ViewModel) pattern
  - Organize code into Models, ViewModels, Views, and Services
  - Keep components reusable and well-documented

- **Centralize theme/colors/typography for easy UI changes**
  - Use a single Theme.swift for all colors, fonts, and spacing
  - Avoid hardcoded styles in views
  - Make it easy to swap in Figma-inspired designs later

---

## 2. Core Data Models
- CoffeeShopModel: shop details, amenities, specialty
- MenuItem: drinks/food with ratings
- UserDrinkPreference: user-specific drink ratings/notes
- FilterPreferences: user filters for shop/drink discovery

## 3. Services & Data Layer
- Service to fetch coffee shop/cafe data (API or static for MVP)
- Service for menu items and user preferences
- Local persistence for favorites and notes

## 4. View Models
- DiscoveryViewModel: handles shop search, filtering, and display
- DetailViewModel: handles shop details, menu, and user notes
- SavedViewModel: manages favorites

## 5. UI/UX
- Clean, retro, modular UI using AppTheme
- Discovery screen: search, filter, list/map toggle
- Shop detail screen: menu, ratings, notes
- Saved/favorites screen
- Modular components: cards, pills, buttons, etc.

## 6. Testing & Quality
- Unit tests for models and view models
- UI/UX review for clarity and consistency

## 7. Future-Proofing
- Document how to swap UI with Figma designs
- Plan for future features: user accounts, advanced recommendations, social/sharing

## Data Source Setup: Overpass API

For real-world coffee shop/cafe data, use the Overpass API (OpenStreetMap):

### Example Overpass Query (for cafes/coffee shops in a bounding box)

```
[out:json][timeout:25];
(
  node["amenity"~"cafe|coffee_shop"](LAT1,LON1,LAT2,LON2);
  way["amenity"~"cafe|coffee_shop"](LAT1,LON1,LAT2,LON2);
  relation["amenity"~"cafe|coffee_shop"](LAT1,LON1,LAT2,LON2);
);
out body;
>;
out skel qt;
```
- Replace `LAT1,LON1,LAT2,LON2` with your desired bounding box coordinates.
- You can test queries at: https://overpass-turbo.eu/

### Integration Steps
1. Use Overpass Turbo to test and refine your query.
2. Use the Overpass API endpoint in your app to fetch data:
   - API endpoint: `https://overpass-api.de/api/interpreter`
   - Send your query as POST data.
3. Parse the JSON response to extract shop details (name, address, location, etc.).
4. Supplement with manual/sample menu data for MVP.

### Resources
- [Overpass Turbo](https://overpass-turbo.eu/)
- [Overpass API Documentation](https://wiki.openstreetmap.org/wiki/Overpass_API)
- [OpenStreetMap Tagging: amenity=cafe](https://wiki.openstreetmap.org/wiki/Tag:amenity%3Dcafe)

---

## Step-by-Step Development Plan

### Phase 1: Foundation & Setup
1. Define MVP goals and problem statement
2. Set up SwiftUI project structure (folders for Models, Views, ViewModels, Services)
3. Implement centralized theme (Theme.swift) for colors, fonts, and spacing
4. Add sample/mock data for initial UI development

### Phase 2: Core Features – Detailed Checklist

**2.1 Models**
- [x] Finalize CoffeeShopModel (shop details, amenities, specialty)
- [x] Finalize MenuItem (drinks/food with ratings)
- [x] Finalize UserDrinkPreference (user-specific drink ratings/notes)
- [x] Finalize FilterPreferences (user filters for shop/drink discovery)

**2.2 Discovery Screen**
- [ ] Set up DiscoveryView and DiscoveryViewModel
- [ ] Implement search bar and filter controls
- [ ] Display list of coffee shops/cafes (using mock/sample data)
- [ ] Add map/list toggle functionality
- [ ] Style with AppTheme for clean, retro look

**2.3 Shop Detail Screen**
- [ ] Set up ShopDetailView and ViewModel
- [ ] Show shop details, menu, and user notes/ratings
- [ ] Allow logging and rating drinks

**2.4 Saved/Favorites Screen**
- [ ] Set up SavedSpotsView and ViewModel
- [ ] Display list of favorited shops

**2.5 General**
- [ ] Ensure all UI is modular and easy to restyle
- [ ] Test navigation and data flow between screens

### UI Polish Checklist (MVP)

- [ ] Discovery screen: clean layout, modular components, AppTheme-only styling
- [ ] SpotCardView: placeholder image, spacing, accessibility, Figma customization comment
- [ ] MapView: simple, clear pins and user location, AppTheme colors
- [ ] FilterSheetView: easy toggles/sliders, clear labels, AppTheme styling
- [ ] Shop Detail screen: modular info sections, placeholder for menu/photos, AppTheme styling
- [ ] Logging/rating UI: intuitive star selector, note input, tag picker, photo upload placeholder
- [ ] Saved/Favorites screen: clean list, easy navigation, AppTheme styling
- [ ] Consistent padding, spacing, and font sizes throughout
- [ ] Accessibility: readable fonts, good contrast, VoiceOver labels
- [ ] Add comments in code for Figma-inspired customization points

Check off each item as you polish and modularize the UI. This will make future Figma restyling fast and easy.

---

Check off each item as you complete it to stay organized and focused during Phase 2.

### Phase 3: Data Integration
10. Integrate Overpass API for real-world coffee shop/cafe data
11. Parse and display Overpass data in the app
12. Supplement with manual/sample menu data for MVP

### Phase 4: Analytics & AI Prep
13. Add basic analytics (visit counts, favorite drinks, average ratings)
14. Modularize recommendation logic for future AI integration
15. Design and stub an "Ask AI" chat screen

### Phase 5: Polish & Prepare for Expansion
16. Refine UI for clarity, retro style, and modularity
17. Write documentation for onboarding and future feature planning
18. List and prioritize next-phase features (advanced analytics, social, sharing, AI chatbot, etc.)

---

## Future Feature: Explainable AI (XAI) Recommendations

After the MVP foundation is complete, add an XAI-powered recommendation system that provides both suggestions and clear, interpretable reasoning for users. 

### XAI Feature Plan
1. **Design Recommendation Flow**
   - Define what the AI will recommend (shops, drinks, trends).
   - Specify which user data will be used (ratings, notes, tags, visit history).

2. **Choose/Build XAI Model**
   - Use a model/service that returns both recommendations and explanations (e.g., OpenAI GPT-4, Gemini, or custom Python model with SHAP/LIME).

3. **Integrate XAI Service**
   - Add a backend or in-app service to send user data and receive recommendations + explanations.
   - Example: POST user profile to `/recommend`, receive `{recommendations, explanations}`.

4. **UI for Explanations**
   - Design an "Ask AI" or "Why this?" interface.
   - Show both the recommendation and a clear, user-friendly explanation (e.g., "Because you like strong coffee and outdoor seating").

5. **Iterate and Test**
   - Gather user feedback on clarity and usefulness.
   - Refine prompts, model logic, and UI as needed.

---

*This feature will be implemented after the MVP foundation is stable and user feedback is collected.*

---

Work through each phase in order, testing and refining as you go. This approach keeps your MVP focused and makes future expansion easy.
