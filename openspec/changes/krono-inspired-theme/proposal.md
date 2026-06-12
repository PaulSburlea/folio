## Why

Folio is functional but visually sterile — default Material widgets, no personality, no dark mode. Meanwhile, the user's other app Krono has a polished, cohesive design system (Poppins font, large border radius, floating dock, OLED dark theme, subtle borders). This change brings Krono's visual DNA to Folio, making it feel like a premium app.

## What Changes

- **Theme system**: Replace inline indigo seed with `colorSchemeSeed` from a configurable accent color (default: `#6366F1` — Krono's indigo)
- **Poppins font**: Add `google_fonts` package, apply globally via `GoogleFonts.poppinsTextTheme()`
- **Dark mode**: Add full dark theme support with OLED-optimized background (`#0D0D0D`) and card surfaces (`#1A1A1A`)
- **AppBar style**: Make all AppBars transparent (`Colors.transparent`), no elevation, `centerTitle: false`
- **Card radius**: Set default card radius to 24 (matching Krono's signature)
- **Dock restyling**: Apply gradient, pill shape (`borderRadius: height/2`), subtle border, shadow, active dot indicator
- **Subtle borders**: Add thin borders at low alpha to cards and containers
- **Fade transitions**: Replace default slide transitions with `FadeTransition`
- **Spacing**: Convert `SizedBox` gaps to `Gap` widget via `gap` package
- **Haptic feedback**: Add `HapticFeedback.selectionClick()` on dock tab switches and important interactions
- **Bottom sheets**: Update to Krono's style (transparent background container, 32 top radius, drag handle)
- **Settings tiles**: Restyle to match Krono's settings tile pattern (icon container, title/subtitle layout, dividers)

**No functional changes** — this is a pure visual/UX refresh.

## Capabilities

### New Capabilities
- *(none — visual changes don't introduce new functional capabilities)*

### Modified Capabilities
- *(none — visual changes don't modify functional requirements)*

## Impact

- **New dependency**: `google_fonts: ^6.1.0`, `gap: ^3.0.1`
- **Modified files**: `main.dart` (ThemeData), all screen files (AppBar removal, card radius), `router.dart` (dock styling, fade transitions), `floating_dock.dart` (complete restyle), `quick_note_sheet.dart` (bottom sheet style), all screens with `SizedBox` → `Gap`
- **No functional changes**: All business logic, data flow, navigation, and state management remain untouched
