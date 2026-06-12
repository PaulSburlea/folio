import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

enum DockTab { library, insights }

class DockAction {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool enabled;

  const DockAction({
    required this.icon,
    required this.label,
    this.onTap,
    this.enabled = true,
  });
}

class FloatingDock extends StatelessWidget {
  final DockTab? activeTab;
  final ValueChanged<DockTab> onTabChanged;
  final VoidCallback? onSettingsTap;
  final List<DockAction> actions;
  final bool isSearchActive;
  final bool isSettingsActive;

  const FloatingDock({
    super.key,
    required this.activeTab,
    required this.onTabChanged,
    this.onSettingsTap,
    this.actions = const [],
    this.isSearchActive = false,
    this.isSettingsActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final opacity = 0.98;
    final glassBaseColor = colorScheme.surface;

    return Container(
      height: 72,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            glassBaseColor.withValues(alpha: opacity),
            glassBaseColor.withValues(alpha: opacity - 0.03),
          ],
        ),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.15)
              : Colors.black.withValues(alpha: 0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.15),
            blurRadius: 30,
            spreadRadius: 0,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _DockTab(
            icon: Icons.menu_book_rounded,
            isActive: activeTab == DockTab.library,
            accentColor: colorScheme.primary,
            onTap: () { HapticFeedback.selectionClick(); onTabChanged(DockTab.library); },
          ),
          _DockTab(
            icon: Icons.insights_rounded,
            isActive: activeTab == DockTab.insights,
            accentColor: colorScheme.primary,
            onTap: () { HapticFeedback.selectionClick(); onTabChanged(DockTab.insights); },
          ),
          if (actions.isNotEmpty) ...[
            ...actions.map((a) => _ActionItem(action: a, isActive: isSearchActive && a.icon == Icons.search_rounded)),
          ],
          _DockTab(
            icon: Icons.settings_rounded,
            isActive: isSettingsActive,
            accentColor: colorScheme.primary,
            onTap: () { HapticFeedback.selectionClick(); onSettingsTap?.call(); },
          ),
        ],
      ),
    );
  }
}

class _DockTab extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final Color accentColor;
  final VoidCallback onTap;

  const _DockTab({required this.icon, required this.isActive, required this.accentColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isActive ? accentColor : theme.colorScheme.onSurface.withValues(alpha: 0.4);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: accentColor.withValues(alpha: 0.1),
        highlightColor: accentColor.withValues(alpha: 0.05),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 26, color: color),
              const Gap(4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 4,
                width: 4,
                decoration: BoxDecoration(
                  color: isActive ? accentColor : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  final DockAction action;
  final bool isActive;
  const _ActionItem({required this.action, this.isActive = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.colorScheme.primary;
    final color = isActive ? accentColor : theme.colorScheme.onSurface.withValues(alpha: 0.4);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: action.enabled ? action.onTap : null,
        borderRadius: BorderRadius.circular(20),
        splashColor: accentColor.withValues(alpha: 0.1),
        highlightColor: accentColor.withValues(alpha: 0.05),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(action.icon, size: 26, color: color),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 4,
                width: 4,
                decoration: BoxDecoration(
                  color: isActive ? accentColor : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
