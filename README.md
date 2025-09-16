# Flutter Interview Project: AI-Powered Meal Analyzer & Planner

## 🎯 Overview
A Flutter mobile application that uses Google Gemini AI to (1) analyze meal photos for nutrition + ingredients and (2) generate personalized multi‑day meal plans based on user dietary preferences and macro goals. Built to demonstrate clean architecture, robust API integration, state management with Riverpod, offline persistence, and resilient UI/UX patterns.

## ✨ Feature Summary
| Tab | Name | Core Functions |
|-----|------|----------------|
| 1 | Meal Analysis | Capture/import photo, send to Gemini, extract meal name, ingredients, nutrition (calories, protein, carbs, fat, fiber), persist history |
| 2 | Meal Planner | User preferences (diet, meals included, macro ratios, calorie target), AI meal plan generation (7‑day), nutrition aggregation |
| 3 | History & Analytics | List past analyses & generated plans (DB backed), (placeholder) future charts & trends |

## 🧱 Architecture
**Pattern:** Layered + feature folders.
- `lib/src/common/` – Shared services, models, widgets
- `lib/src/features/analysis/` – Meal photo analysis flow
- `lib/src/features/planner/` – Meal planning assistant flow
- `lib/src/features/history/` – (Placeholder) history & analytics
- **State Management:** Riverpod (fine‑grained reactive providers)
- **Networking:** `dio` with logging + retry/backoff for 429
- **Persistence:** `sqflite` (meal analyses & generated plans)
- **Environment & Keys:** `.env` + secure storage (runtime override)

## 🧪 Data Flow (Example: Meal Analysis)
1. User selects/takes image → `MealAnalysisNotifier.analyzeMeal()`
2. Image bytes → Gemini `generateContent` (vision request)
3. Raw model text → heuristic + JSON fallback parser → structured model
4. Parsed result → local DB insert → UI render → history accessible

## 🛠 Tech Stack
| Area | Choice | Rationale |
|------|--------|-----------|
| SDK | Flutter (stable) | Cross‑platform rapid UI |
| State | Riverpod | Compile‑safe, granular dependencies |
| HTTP | dio | Interceptors, timeout control, flexible options |
| AI | Google Gemini (Vision + Text) | Unified multimodal + planning |
| Storage | sqflite | Relational persistence & queries |
| Images | image_picker | Simplicity for camera/gallery |
| Env | flutter_dotenv + secure storage | Runtime key override |

## 🔐 API Key & Environment Setup
Create a `.env` file in project root:
```
GEMINI_BASE_URL=https://generativelanguage.googleapis.com/v1beta
GEMINI_FALLBACK_BASE_URL=https://generativelanguage.googleapis.com/v1beta
GEMINI_MODEL=gemini-pro
GEMINI_API_KEY=REPLACE_WITH_YOUR_KEY
```
**Important:** Do NOT commit real keys. For review builds, you can use a runtime override UI (already supported via secure storage) or pass a temporary key with:
```
flutter run --dart-define=GEMINI_API_KEY=YOUR_KEY_HERE
```

## 📡 Gemini API Notes
| Concern | Handling |
|---------|----------|
| 404 model mismatch | Auto retry strips `-latest`, switches `/v1` → `/v1beta` |
| 429 rate limit | Exponential backoff (2s / 4s / 8s) then fail |
| Quota exhaustion | Surfaces structured `GeminiApiException` |
| Vision + Text | Separate request builders (image vs prompt) |
| Parsing robustness | Flexible JSON extraction → heuristic Markdown parser |

## 🧬 Parsing Strategies
**Meal Analysis:**
- Handles inline ranges (e.g. `300–400 calories` → averaged)
- Extracts ingredients via bullet / short-line heuristics
- Fallback macro estimation if only protein/carbs/fat present

**Meal Plan Generation:**
- Gemini returns free‑form text; parser extracts `## Day N` headers & lines like `- Breakfast - Oats - 400 calories`
- Aggregates weekly nutrition automatically
- UI gracefully handles missing pieces (no null crashes)

## 🚦 Error Handling & Resilience
| Layer | Strategy |
|-------|----------|
| Network | Timeouts, retries for 429, graceful 404 fallback |
| Parsing | Try JSON → heuristic; safe null checks |
| UI | Loading spinners, ErrorCard with retry, no unsafe `!` derefs |
| Storage | DB failures logged but don’t block UI success |
| DNS / Connectivity | Pre-flight host resolution with user-friendly exception |

## 📂 Folder Structure (Key Parts)
```
lib/
  src/
    common/
      services/        # API client, env, DB, mocks
      models/          # Data models + parsers
      widgets/         # Reusable UI components
    features/
      analysis/        # Meal photo analysis flow
      planner/         # Meal planning flow
      history/         # Future analytics/history UI
```

## ▶️ Running
```bash
flutter pub get
flutter run --dart-define=GEMINI_API_KEY=YOUR_KEY
```
(Optional) specify a different model:
```bash
flutter run --dart-define=GEMINI_MODEL=gemini-1.5-flash
```

## 📦 Building Release (Android)
```bash
flutter build apk --release --dart-define=GEMINI_API_KEY=YOUR_KEY
# Output: build/app/outputs/flutter-apk/app-release.apk
```
Sign as needed per standard Flutter release docs.

## 🧪 Suggested Tests (Not Included Yet)
| Test Type | Examples |
|-----------|----------|
| Unit | Meal analysis parser (ranges, missing macros) |
| Widget | Analyze screen loading → result path |
| Integration | Mock Gemini responses for planner & analyzer |

## 🛡 Security Considerations
- Avoid bundling long‑term production keys in binary
- Use short‑lived keys or proxy for production hardening
- Minimal PII; nutritional & preference data only

## 📊 Future Enhancements
- Charts (weekly macro trends) with `fl_chart`
- Offline AI fallback (cached typical meals)
- User auth & cloud sync
- Macro goal compliance scoring
- Accessibility pass (semantics, high contrast modes)

## 📸 Screenshots (Placeholders)
Add these before submission:
1. Camera / Picker screen
2. Meal analysis result
3. Meal planner input form
4. Generated 7‑day plan
5. History list
6. Error state (e.g. quota exceeded)

## 🗂 Dependencies (Core)
| Package | Purpose |
|---------|---------|
| dio | HTTP client + interceptors |
| flutter_riverpod | State management |
| image_picker | Camera / gallery selection |
| sqflite / path | Local persistence |
| flutter_secure_storage | Secure API key override |
| flutter_dotenv | Environment loading |
| json_annotation / build_runner | Model serialization |

Run code generation if models updated:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## 🚀 Performance Notes
- Uses Wrap + lazy ListView for scalable UI
- Avoids unnecessary rebuilds via provider granularity
- Limits image resolution & JPEG quality for upload efficiency

## 🧾 Commit & Versioning Guidelines
- Conventional concise commit messages (e.g. `feat(analysis): add range parser`)
- Group refactors separate from functional changes

## ❗ Troubleshooting
| Issue | Fix |
|-------|-----|
| 404 model | Ensure `GEMINI_MODEL` valid; fallback uses `gemini-pro` |
| 429 quota | Wait, reduce frequency, or upgrade plan |
| Empty plan | Model returned narrative; regenerate with stricter prompt |
| Null weekly nutrition | Parser fallback aggregates dynamically |
| Physical device failures | Check internet + DNS + valid key |

## 📄 License
For interview evaluation only. All third‑party licenses apply to their respective owners.

---
**End of README**
