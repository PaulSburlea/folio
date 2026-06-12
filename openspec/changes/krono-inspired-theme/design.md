## Context

Folio currently uses default Material 3 theming: plain `ColorScheme.fromSeed(seedColor: Colors.indigo)`, default font, standard card shapes (radius ~12), and a basic dock. The user also built Krono, which has a mature design system (Poppins font, `radius: 24`, transparent AppBars, floating pill dock, OLED dark theme). This design adapts Krono's system to Folio.

## Goals / Non-Goals

**Goals:**
- Apply Krono's signature visual language to Folio (font, radius, dark mode, dock styling)
- Zero functional changes — only ThemeData, widget styling, and transitions
- Dark mode toggle persists across sessions
- Consistent visual identity across all screens

**Non-Goals:**
- No layout changes (screens keep their current structure)
- No new features
- No animation overhauls beyond transitions and haptics

## Design Tokens

### Colors
```
Accent seed:   #6366F1  (Krono Indigo)
Light bg:      from ColorScheme  (M3 surface)
Dark bg:       #0D0D0D   (OLED black)
Dark card:     #1A1A1A   (elevated surface)
```

### Typography
```
Font:    Poppins (Google Fonts)
Weights: w900 for headings, w600 for body, w500 for subtle text
```

### Spacing
```
xs: 4, sm: 8, md: 16, lg: 20, xl: 24, xxl: 32
```

### Radius
```
card:      24  (cards, containers, sections)
dialog:    24
sheet-top: 32  (bottom sheets)
dock:      height/2  (pill shape)
```

## Decisions

### D1: Theme extension for design tokens
A custom `ThemeExtension` stores `accentColor` so it's accessible without rerunning theme creation. This is used by settings tiles and other accent-aware widgets.

### D2: Dark mode via StateProvider
`isDarkModeProvider` is a `StateProvider<bool>` persisted to Drift Goals table (or SharedPreferences). The `FolioApp` reads this and switches `ThemeData` accordingly.

### D3: Fade transitions via PageBuilder
All `GoRoute` builders that navigate to new screens use `CustomTransitionPage` with `FadeTransition` instead of the default slide. Already done for Search — extend to other routes.

### D4: Gap package for spacing
Replace `SizedBox(width: x)` / `SizedBox(height: x)` with `Gap(x)`. This is purely syntactic but improves readability and is used consistently in Krono.

### D5: Haptic feedback
Add `HapticFeedback.selectionClick()` on dock tab changes and `HapticFeedback.mediumImpact()` on the add button. Other screens can be enhanced incrementally.

## Risks / Trade-offs

| Risk | Mitigation |
|------|-----------|
| Poppins font adds ~500KB to APK size | Acceptable — APK is still small for a reading app |
| Dark mode inverts some color assumptions | Test all screens; most use M3 color tokens which adapt |
| Transparent AppBars may cause content overlap below status bar | Use `SafeArea` or system padding in screens that need it |
| Existing custom theme overrides may conflict | Audit `main.dart` ThemeData after applying changes |

## Migration Plan

1. Add `google_fonts` and `gap` dependencies
2. Extract theme into `lib/core/theme/app_theme.dart` with light/dark variants
3. Update `main.dart` to use new theme and dark mode provider
4. Restyle dock (gradient, pill shape, dot indicator, haptics)
5. Update AppBar style across all screens
6. Add fade transitions to remaining routes
7. Restyle bottom sheets and dialogs
8. Replace `SizedBox` gaps with `Gap`
9. Add subtle borders to cards
10. Test both themes on all screens
