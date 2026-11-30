# Metal Detector iOS — Design System

A calm, instrument-grade system: one blue accent, four signal colours used only for relative intensity, SF type with tabular numerals, 20 pt margins on a 4 pt grid, and equal-quality light and dark themes.

---

## Core Rules

1. **Equal-Quality Light & Dark Themes**
   - Supports **System**, **Light**, and **Dark** theme modes via `ThemeManager`.
2. **Accessible Blue Fills vs. Brand Strokes**
   - Filled primary buttons use `#1068F5` so white `17 pt` Semibold text clears **4.5:1** WCAG AA contrast (`4.86:1`).
   - Brand `#1677FF` is reserved for strokes, gauge arcs, highlights, active slider track, and global tint (`AccentColor`).
3. **Signal Colours Strictly for Relative Magnetic Response**
   - Green (`Low`), Yellow (`Medium`), Orange (`High`), and Red (`Peak`) mean **relative magnetic response only**.
   - **Never use colour alone**: every signal indicator must be paired with its human-readable text label (`MDSignalBadge`).
4. **SF Pro + Tabular Numerals**
   - Live magnetic readings (`µT`) use `48 pt` Semibold SF Pro with `.monospacedDigit()` so digits never shift horizontally during updates.
5. **4 pt Grid & Touch Targets**
   - Spacing scale: `4 · 8 · 12 · 16 · 20 · 24 · 32 · 40 pt`.
   - Screen horizontal margins: `20 pt`. Card padding: `16 pt`.
   - Corner radii: Cards `22 pt`, Grouped lists `18 pt`, Buttons `16 pt`, Segmented tracks `12 pt` (items `9 pt`).
   - Controls: `54 pt` button height, `44 pt` minimum interactive tap target.

---

## Colour Tokens

### Neutral Surfaces & Text

| Token (`AppColors`) | Light Theme | Dark Theme | Usage |
| :--- | :--- | :--- | :--- |
| `background` | `#F7F8FC` | `#0A121F` | Screen canvas background |
| `surface` | `#FFFFFF` | `#161F30` | Cards, grouped lists, elevated containers |
| `surface2` | `#EEF3F9` | `#1C293B` | Secondary surfaces, secondary buttons |
| `border` | `#E3EAF2` | `#28374A` | `1 pt` card strokes, outline button borders, dividers |
| `textPrimary` | `#101727` | `#F9FAFC` | Headings, readings, primary labels |
| `textSecondary` | `#5B677D` | `#A7B2C5` | Supporting text, captions, units (`µT`) |

### Brand, Instrument Accents & Signals

| Token (`AppColors`) | Light Theme | Dark Theme | Usage |
| :--- | :--- | :--- | :--- |
| `brandBlue` | `#1677FF` | `#1677FF` | Strokes, arcs, highlights, active slider track |
| `primaryFill` | `#1068F5` | `#1068F5` | Filled primary button background |
| `accentCyan` | `#06B6D4` | `#22D3EE` | Secondary instrument accent |
| `accentPurple` | `#755CFF` | `#755CFF` | Tertiary instrument accent |
| `signalLow` | `#22C55E` | `#22C55E` | Low magnetic response & Toggle ON |
| `signalMedium` | `#EAB308` | `#EAB308` | Medium magnetic response |
| `signalHigh` | `#F97316` | `#F97316` | High magnetic response |
| `signalPeak` | `#EF4444` | `#EF4444` | Peak magnetic response |

### Controls & Badges

| Component | Light Fill / Track | Light Text / Tint | Dark Fill / Track | Dark Text / Tint |
| :--- | :--- | :--- | :--- | :--- |
| **Primary Button** | `#1068F5` | `#FFFFFF` | `#1068F5` | `#FFFFFF` |
| **Secondary Button** | `#EEF3F9` | `#101727` | `#1C293B` | `#F9FAFC` |
| **Outline Button** | Clear (`1 pt` `#E3EAF2`) | `#1068F5` | Clear (`1 pt` `#28374A`) | `#6DA5FF` |
| **Destructive Button** | `#F4E3E9` | `#A9201E` | `#301A26` | `#FA8E9E` |
| **Disabled Button** | `#97BEF9` | `#FFFFFF` | `#0C3374` | `#6C7FA7` |
| **Text Button** | Clear | `#1068F5` | Clear | `#6DA5FF` |
| **Badge: Low** | `#D4F2E4` | `#1F6D45` | `#0D2E27` | `#6DD3A3` |
| **Badge: Medium** | `#F3ECD2` | `#675200` | `#2D2A1B` | `#F5D75B` |
| **Badge: High** | `#F2E7DF` | `#AB3D0C` | `#31221D` | `#F8AF6B` |
| **Badge: Peak** | `#F3E4E9` | `#952B2F` | `#311A24` | `#FE778D` |
| **Badge: Estimate** | `#D2E2FE` | `#0363C1` | `#0C2345` | `#6EACFF` |
| **Badge: Stable** | `#E7EAF0` | `#555B67` | `#1E2738` | `#B8C0D4` |
| **Segmented Control** | Track `#E7EAEF`, Active `#FFFFFF` | Active `#101727`, Inactive `#5B677D` | Track `#1E2738`, Active `#161F30` | Active `#F9FAFC`, Inactive `#A7B2C5` |
| **Toggle Switch** | ON `#22C55E`, OFF `#CAD3E2` | Thumb `#FFFFFF` | ON `#22C55E`, OFF `#3B4B62` | Thumb `#FFFFFF` |
| **Slider** | Active `#1677FF`, Inactive `#C9D3E3` | Thumb `#FFFFFF` | Active `#1677FF`, Inactive `#3A4C64` | Thumb `#FFFFFF` |

---

## Typography (`AppTypography` / `.mdTextStyle(...)`)

| Style | Size | Weight | Notes |
| :--- | :--- | :--- | :--- |
| `.reading` | `48 pt` | Semibold | `.monospacedDigit()` tabular numerals |
| `.readingUnit` | `20 pt` | Regular | Default `textSecondary` (`µT`) |
| `.largeTitle` | `34 pt` | Bold | Screen hero titles |
| `.sectionTitle` | `22 pt` | Bold | Section headers |
| `.headline` | `17 pt` | Semibold | Card headlines, button labels, row titles |
| `.supporting` | `15 pt` | Regular | Default `textSecondary`, body & row descriptions |
| `.caption` | `13 pt` | Semibold | Pills, segmented control items |
| `.overline` | `11 pt` | Semibold | Uppercase, `+0.8 pt` tracking, default `textSecondary` |

---

## Spacing & Radii (`AppSpacing`, `AppRadius`)

- **Grid**: `s4` (4), `s8` (8), `s12` (12), `s16` (16), `s20` (20), `s24` (24), `s32` (32), `s40` (40)
- **Layout**: `screenMargin` (20), `cardPadding` (16), `buttonHeight` (54), `minTapTarget` (44)
- **Radii**: `card` (22), `groupedList` (18), `button` (16), `segmentedTrack` (12), `segmentedItem` (9)

---

## SwiftUI Component Quick Reference

```swift
// Screen wrapper
ScrollView {
    VStack(spacing: AppSpacing.s16) {
        MDCard {
            VStack(alignment: .leading, spacing: AppSpacing.s12) {
                Text("Reading")
                    .mdTextStyle(.overline)
                HStack(alignment: .firstTextBaseline, spacing: AppSpacing.s4) {
                    Text("48.2")
                        .mdTextStyle(.reading)
                    Text("µT")
                        .mdTextStyle(.readingUnit)
                }
                MDSignalBadge(level: .low)
            }
        }

        Button("Calibrate") { }
            .buttonStyle(.md(.primary))

        MDSegmentedControl(
            options: AppThemeMode.allCases,
            selection: $mode,
            title: \.displayName
        )

        Toggle("Audio Feedback", isOn: $audioEnabled)
            .toggleStyle(MDToggleStyle())

        MDSlider(value: $sensitivity, in: 0...100, accessibilityLabel: "Sensitivity")
    }
    .mdScreenMargin()
}
.mdCanvasBackground()
```
