# App + Backend Workflow Diagram

Below is a high-level workflow diagram for how the app, backend, and external services interact. You can edit this Mermaid diagram as your architecture evolves.

```mermaid
flowchart TD
    A[User App (iOS/macOS)] -->|Fetches coffee shop data| B[Overpass API / Backend API]
    A -->|Logs drink, rating, note| C[Local Storage (SwiftData/CoreData)]
    C -->|Syncs data| B
    A -->|Uploads photo| D[Cloud Storage (e.g., S3, Firebase)]
    A -->|Requests recommendations| E[AI/Recommendation Service]
    E -->|Returns suggestions| A
    B -->|Provides shop/menu data| A
    D -->|Returns image URL| A
    B -->|Stores user data, ratings, notes| F[Database (Postgres, Firestore, etc.)]
    D -->|Stores images| F
    E -->|Reads user/shop data| F
```

- **Edit this diagram as your backend grows.**
- Use [Mermaid Live Editor](https://mermaid.live/) to preview and tweak the diagram visually.
