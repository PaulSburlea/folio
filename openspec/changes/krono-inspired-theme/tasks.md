## 1. Dependencies & Setup

- [x] 1.1 Add `google_fonts: ^6.1.0` and `gap: ^3.0.1` to pubspec.yaml
- [x] 1.2 Create `lib/core/theme/app_theme.dart` with light and dark `ThemeData`
- [x] 1.3 Create `lib/core/theme/dark_mode_provider.dart` with `StateProvider<bool>`
- [x] 1.4 Update `main.dart` to use new theme and dark mode provider

## 2. Typography

- [x] 2.1 Apply `GoogleFonts.poppinsTextTheme()` to both light and dark `ThemeData`
- [x] 2.2 Set `ThemeData.textTheme` with Poppins at appropriate weights

## 3. Card & Container Styles

- [x] 3.1 Set `CardThemeData` with `borderRadius: 24`, `elevation: 2`, `surfaceTintColor: Colors.transparent`
- [x] 3.2 Update `DialogTheme` with `shape: RoundedRectangleBorder(borderRadius: 24)`
- [x] 3.3 Update `BottomSheetTheme` with `shape: RoundedRectangleBorder(borderRadius: vertical(top: 32))`
- [x] 3.4 Add subtle border to theme's `CardTheme` (outlineVariant at alpha 0.4)

## 4. AppBar Style

- [x] 4.1 Set global `AppBarTheme` with `backgroundColor: Colors.transparent`, `elevation: 0`, `centerTitle: false`, `surfaceTintColor: Colors.transparent`
- [x] 4.2 Remove any manual AppBar styling that overrides the global theme in screen files

## 5. Dock Restyling

- [x] 5.1 Update `floating_dock.dart`: pill shape (`BorderRadius.circular(36)`), gradient background, subtle border, shadow
- [x] 5.2 Add active dot indicator below selected tab icon
- [x] 5.3 Add `HapticFeedback.selectionClick()` on dock tab changes
- [x] 5.4 Add press animation (`AnimatedScale` 1.0→0.95) on dock items

## 6. Fade Transitions

- [x] 6.1 Apply `CustomTransitionPage` with `FadeTransition` to all `GoRoute` builders in `router.dart`

## 7. Bottom Sheets & Dialogs

- [x] 7.1 Update `quick_note_sheet.dart`: transparent container, top radius 32, drag handle
- [x] 7.2 Update any `showDialog` calls to match new theme (radius, button styles)

## 8. Gap Package Migration

- [ ] 8.1 Replace `SizedBox(height: x)` and `SizedBox(width: x)` with `Gap(x)` across all screen files
- [ ] 8.2 Verify no visual regressions from spacing changes

## 9. Verification

- [x] 9.1 Run `flutter analyze` and fix any issues
- [x] 9.2 Test both light and dark themes on all screens
- [x] 9.3 Run `flutter test` and fix broken tests
- [x] 9.4 Run `flutter build apk --debug` to verify build
