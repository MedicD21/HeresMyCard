# HeresMyCard

A polished iOS digital business card app built with SwiftUI, CoreNFC, PassKit, and AppIntents.

---

## Features

### Business Cards
- Create unlimited digital business cards with full contact details
- **Custom fields** — add any label/value pair (Fax, Skype, Pronouns, Calendly, etc.)
- Quick-add from a preset field library
- Drag to reorder custom fields
- Grid and list view of all cards

### 6 Pre-styled Templates
| Template | Style |
|---|---|
| **Classic** | Clean white, black type, accent top line |
| **Executive** | Dark navy gradient, gold accents, monospaced title |
| **Creative** | Colorful sidebar, diagonal cut, modern |
| **Tech** | Pure black, grid pattern, neon accent tags |
| **Elegant** | Ivory gradient, ornamental divider, serif feel |
| **Modern** | Bold oversized typography, geometric accent block |

### Logo Editor
- Pick from Photos library
- Resize via pinch-to-zoom slider (30%–300%)
- Reposition via drag offset controls
- Live preview directly on the card

### Accent Colors
- 14 curated color swatches
- Full custom color picker (any color)
- Per-template default accent

### NFC Sharing
- **Write** your vCard to any NDEF-compatible NFC tag (NTAG213/NTAG215/NTAG216)
- **Read** HeresMyCard NFC tags to import contacts
- Animated scanning UI with real-time status
- Full CoreNFC with NDEF write/query/connect flow

### QR Code
- Full vCard encoded in QR
- **Customizable**: foreground color, background color, corner style (square/rounded/dots)
- Logo overlay in center (uses error correction level H)
- Error correction: Low / Medium / High / Max
- Adjustable resolution (120–400pt)
- Share sheet + save to Photos

### Wallet (Apple Wallet)
- Generates `pass.json` structured for PassKit Generic pass
- Exports signed pass JSON for server-side signing
- Step-by-step instructions for creating a valid `.pkpass`
- Visual Wallet card preview matching your accent color

### Apple Shortcuts / Action Button
Three App Shortcuts registered via `AppShortcutsProvider`:

| Shortcut | Description |
|---|---|
| **Show My Card QR** | Opens QR code view — perfect for Action Button |
| **NFC Share** | Opens NFC writer for instant card tap |
| **Copy Contact** | Copies vCard to clipboard (no UI needed) |
| **Get Card Info** | Returns specific field (name, email, phone…) |

To assign to **Action Button** (iPhone 15 Pro / 16 series):
1. Settings → Action Button
2. Swipe to Shortcut
3. Tap "Choose a Shortcut"
4. Select "Show My Card QR" or "NFC Share"

---

## Requirements
- Xcode 15+
- iOS 17.0+
- Apple Developer account (for NFC + PassKit entitlements)
- Physical iPhone for NFC testing (Simulator does not support CoreNFC)

---

## Getting Started

### 1. Generate Xcode Project (XcodeGen)
```bash
brew install xcodegen
cd HeresMyCard
xcodegen generate
open HeresMyCard.xcodeproj
```

### 2. Configure Signing
- Open project settings → Signing & Capabilities
- Set your Team
- Update `DEVELOPMENT_TEAM` in `project.yml`

### 3. Enable Capabilities (already in entitlements)
- Near Field Communication Tag Reading
- Wallet (for PassKit)

### 4. Set Pass Type Identifier
- In Apple Developer Portal: create `pass.com.heresmycard.contactcard`
- Update `WalletService.swift` → `passTypeID`
- Update `WalletService.swift` → `teamID`

---

## Architecture

```
HeresMyCard/
├── Models/
│   ├── BusinessCard.swift       # Core data model + vCard generation
│   ├── CustomField.swift        # Custom field model + presets
│   ├── CardTemplate.swift       # Template enum (6 styles)
│   └── QRCustomization.swift    # QR styling options
├── ViewModels/
│   ├── CardStore.swift          # @Observable store, JSON persistence
│   └── CardEditorViewModel.swift # Edit session state
├── Services/
│   ├── NFCService.swift         # CoreNFC read/write NDEF
│   ├── QRCodeService.swift      # CoreImage QR generation
│   └── WalletService.swift      # PassKit pass.json builder
├── Views/
│   ├── Home/                    # HomeView, CardDetailView, gallery cells
│   ├── Editor/                  # CardEditorView + sections (Basic, Social, Custom, Design)
│   ├── Templates/               # 6 template views + picker + router
│   ├── NFC/                     # NFCShareView
│   ├── QR/                      # QRCodeView + QRCustomizationPanel
│   ├── Wallet/                  # WalletView
│   └── Shared/                  # AppTheme, view modifiers, InfoRow
├── AppIntents/
│   └── CardShortcuts.swift      # Shortcuts + Action Button integration
├── HeresMyCardApp.swift
├── ContentView.swift            # TabView root
└── Info.plist / .entitlements
```

**Design Patterns**
- `@Observable` (iOS 17) for all view models and stores
- `@Environment` for dependency injection
- Environment-driven theming (automatic light/dark)
- Geometry-relative sizing for all card templates (scales correctly at any width)
- JSON file persistence (Documents directory, `cards.json`)

---

## NFC Notes

NFC tag writing requires a **physical NDEF-compatible NFC tag**. Recommended tags:
- NTAG213 (144 bytes — sufficient for a basic vCard)
- NTAG215 (504 bytes — recommended for cards with custom fields)
- NTAG216 (888 bytes — maximum capacity)

The written NDEF record uses `text/vcard` media type, which most Android and iOS devices recognize and offer to save as a contact.

---

## PassKit / Wallet Notes

Apple Wallet passes require:
1. A **Pass Type ID** (create at developer.apple.com → Certificates, IDs & Profiles)
2. A **signing certificate** downloaded and installed in Keychain
3. The `signpass` tool (from Apple) or a PassKit signing service

The app exports `pass.json` with all required fields. Sign it externally to create a `.pkpass` bundle.

---

## License

MIT License.