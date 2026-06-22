# BYOS — Build Your Own Software

macOS native app that turns document-processing pain into a one-click automation — designed for air-gapped public-sector networks (행정망·업무망 망분리 환경).

## How it works

| Phase | Where | What happens |
|-------|-------|-------------|
| **1 — Pick** | In-app | Choose an automation template (e.g. 정산 PDF → Excel) |
| **2 — Generate** | Online (1 API call) | AI writes the automation program |
| **3 — Run** | Fully offline | The program runs locally: no network, no cost, no data leaves the machine |

Phase 3 is what differentiates BYOS: once generated, the automation runs forever with zero API dependency.

## Requirements

- macOS 14 Sonoma or later
- Swift 5.9+ — install via [Xcode](https://developer.apple.com/xcode/) or [swift.org](https://www.swift.org/download/)

No other dependencies. The project has zero Swift Package dependencies.

## Build & run

```bash
git clone <repo-url>
cd app
bash make-app.sh      # compiles Swift + creates BYOS.app
open BYOS.app
```

To install permanently:

```bash
cp -R BYOS.app /Applications/
```

### App icon

`make-app.sh` looks for `byos-icon-1.svg` in the `app/` directory or one level up. Drop your own SVG there before building if you want a custom icon.

## Project structure

```
app/
├── Package.swift                    # SPM manifest (zero external deps)
├── make-app.sh                      # build + bundle script
└── Sources/BYOS/
    ├── BYOSApp.swift                # @main entry point
    ├── AppFlow/
    │   ├── AppFlowViewModel.swift   # global @Observable state, navigation
    │   └── RootView.swift           # persistent sidebar + main content switch
    ├── Core/
    │   ├── Converters/
    │   │   ├── TableExtractor.swift         # PDFKit text → structured table
    │   │   ├── SettlementPDFConverter.swift # PDF → XLSX orchestration
    │   │   └── XLSXWriter.swift             # pure-Swift OOXML/ZIP writer
    │   ├── DesignSystem/
    │   │   ├── BYOSTheme.swift      # color tokens, shared atoms
    │   │   └── RadixIcon.swift      # SVG icon loader (Radix UI icons)
    │   ├── IO/
    │   │   └── FileIOHelper.swift   # NSOpenPanel / NSSavePanel wrappers
    │   └── Models/
    │       ├── Template.swift
    │       ├── GenerationStep.swift
    │       └── ConversionResult.swift
    └── Features/
        ├── Sidebar/                 # PersistentSidebarView (always visible)
        ├── NaturalLanguage/         # MacTextEditor + NaturalLanguageView
        ├── Generation/              # Simulated AI build log + phase stepper
        ├── Result/                  # PDF→XLSX conversion + download
        └── TemplateSelect/          # Template detail + file drop zone
```

## Tech stack

- **SwiftUI + AppKit** — macOS 14+ native, no Catalyst
- **MVVM** with Swift 5.9 `@Observable` (no Combine)
- **PDFKit** — text-layer extraction from PDF
- **Pure-Swift OOXML writer** — builds `.xlsx` as a PKZip archive, zero dependencies
- **Radix UI icons** — SVG assets bundled via SPM `.process("Resources")`
- **NSViewRepresentable** — `MacTextEditor` wraps `NSTextView` for reliable focus on macOS

## Environment / secrets

None. Phase 3 (document conversion) runs entirely offline.  
Phase 2 AI generation is a demo simulation in this build — no API key required.

## License

MIT
