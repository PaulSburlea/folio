import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:drift/drift.dart' hide Column;
import '../../../core/api/notification_service.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/dark_mode_provider.dart';
import '../data/goal_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  TimeOfDay _reminderTime = const TimeOfDay(hour: 19, minute: 0);
  bool _reminderEnabled = false;

  static const _reminderHourKey = 'reminder_hour';
  static const _reminderMinuteKey = 'reminder_minute';
  static const _reminderEnabledKey = 'reminder_enabled';

  @override
  void initState() {
    super.initState();
    _loadReminderPrefs();
  }

  Future<void> _loadReminderPrefs() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final hour = prefs.getInt(_reminderHourKey) ?? 19;
    final minute = prefs.getInt(_reminderMinuteKey) ?? 0;
    final enabled = prefs.getBool(_reminderEnabledKey) ?? false;
    if (mounted) {
      setState(() {
        _reminderTime = TimeOfDay(hour: hour, minute: minute);
        _reminderEnabled = enabled;
      });
      if (enabled) {
        NotificationService().scheduleDailyReminder(hour, minute);
      }
    }
  }

  Future<void> _saveReminderPrefs() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_reminderHourKey, _reminderTime.hour);
    await prefs.setInt(_reminderMinuteKey, _reminderTime.minute);
    await prefs.setBool(_reminderEnabledKey, _reminderEnabled);
  }

  Future<void> _pickReminderTime() async {
    final time = await showTimePicker(context: context, initialTime: _reminderTime);
    if (time != null) {
      setState(() => _reminderTime = time);
      await _saveReminderPrefs();
      if (_reminderEnabled) {
        await NotificationService().scheduleDailyReminder(time.hour, time.minute);
      }
    }
  }

  void _toggleReminder(bool enabled) {
    setState(() => _reminderEnabled = enabled);
    _saveReminderPrefs();
    if (enabled) {
      NotificationService().scheduleDailyReminder(_reminderTime.hour, _reminderTime.minute);
    } else {
      NotificationService().cancelDailyReminder();
    }
  }

  void _showAccentSheet() {
    final current = ref.read(accentColorProvider);
    final theme = Theme.of(context);
    final rootContext = Navigator.of(context, rootNavigator: true).context;
    showModalBottomSheet(
      context: rootContext,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Accent Color', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Choose a color for the app theme',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: availableAccents.take(4).map((color) => _AccentCircle(
                  color: color, isSelected: current.toARGB32() == color.toARGB32(),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ref.read(accentColorProvider.notifier).setAccentColor(color);
                    Navigator.pop(sheetContext);
                  },
                )).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: availableAccents.skip(4).take(4).map((color) => _AccentCircle(
                  color: color, isSelected: current.toARGB32() == color.toARGB32(),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ref.read(accentColorProvider.notifier).setAccentColor(color);
                    Navigator.pop(sheetContext);
                  },
                )).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentAccent = ref.watch(accentColorProvider);

    final bottom = MediaQuery.of(context).padding.bottom;
    final listBottom = 72.0 + (bottom > 0 ? bottom + 8 : 24.0) + 16.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 10, 20, listBottom),
        physics: const BouncingScrollPhysics(),
        children: [
          _FolioSection(
            title: 'Appearance',
            children: [
              _FolioTile(
                icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                iconColor: isDark ? Colors.amber : Colors.indigo,
                title: 'Dark Mode',
                subtitle: isDark ? 'OLED optimized' : 'Light and clean',
                trailing: Switch.adaptive(
                  value: isDark,
                  activeTrackColor: theme.colorScheme.primary.withValues(alpha: 0.4),
                  onChanged: (_) {
                    HapticFeedback.lightImpact();
                    ref.read(themeNotifierProvider.notifier).toggleTheme();
                  },
                ),
                onTap: () {
                  HapticFeedback.lightImpact();
                  ref.read(themeNotifierProvider.notifier).toggleTheme();
                },
              ),
              _FolioTile(
                icon: Icons.colorize_rounded,
                iconColor: currentAccent,
                title: 'Accent Color',
                subtitle: 'Customize the app theme',
                trailing: Container(
                  width: 24, height: 24,
                  decoration: BoxDecoration(
                    color: currentAccent,
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.1)),
                  ),
                ),
                onTap: () => _showAccentSheet(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _FolioSection(
            title: 'Reading Goals',
            children: [
              _FolioTile(
                icon: Icons.flag_rounded,
                iconColor: Colors.green,
                title: 'Reading Goals',
                subtitle: 'Daily pages, minutes & yearly target',
                 onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => _ReadingGoalsScreen())),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _FolioSection(
            title: 'Reminders',
            children: [
              _FolioTile(
                icon: _reminderEnabled ? Icons.notifications_active_rounded : Icons.notifications_off_outlined,
                iconColor: _reminderEnabled ? Colors.purple : theme.colorScheme.onSurface.withValues(alpha: 0.3),
                title: 'Daily Reminder',
                subtitle: _reminderEnabled ? _reminderTime.format(context) : 'Tap to enable',
                trailing: Switch.adaptive(
                  value: _reminderEnabled,
                  activeTrackColor: Colors.purple.withValues(alpha: 0.4),
                  onChanged: _toggleReminder,
                ),
                onTap: _pickReminderTime,
              ),
            ],
          ),
          const SizedBox(height: 48),
          Center(
            child: Text('Folio v1.0.0',
                style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.25))),
          ),
        ],
      ),
    );
  }
}

// ── Reusable components ──

class _FolioSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _FolioSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: colorScheme.primary.withValues(alpha: 0.7),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? Colors.transparent : colorScheme.outline.withValues(alpha: 0.15),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: isDark
                ? colorScheme.surfaceContainerLow
                : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: _separateWithDividers(theme),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _separateWithDividers(ThemeData theme) {
    if (children.isEmpty) return [];
    final isDark = theme.brightness == Brightness.dark;
    final items = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      items.add(children[i]);
      if (i < children.length - 1) {
        items.add(
          Divider(
            height: 1,
            indent: 56,
            endIndent: 16,
            color: theme.dividerColor.withValues(alpha: isDark ? 0.08 : 0.15),
          ),
        );
      }
    }
    return items;
  }
}

class _FolioTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _FolioTile({
    required this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = iconColor ?? colorScheme.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: accent.withValues(alpha: 0.1),
        highlightColor: accent.withValues(alpha: 0.05),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.1 : 0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? Colors.transparent : accent.withValues(alpha: 0.1),
                    width: 0.5,
                  ),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                      color: isDark ? colorScheme.onSurface : colorScheme.onSurface.withValues(alpha: 0.9),
                    )),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant.withValues(alpha: isDark ? 0.7 : 0.85),
                      )),
                    ],
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onTap != null)
                Icon(Icons.chevron_right_rounded,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.3), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentCircle extends StatelessWidget {
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _AccentCircle({required this.color, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: isSelected ? color : Colors.transparent, width: 2.5),
        ),
        child: CircleAvatar(
          radius: 22, backgroundColor: color,
          child: isSelected ? const Icon(Icons.check_rounded, color: Colors.white, size: 20) : null,
        ),
      ),
    );
  }
}

class _ReadingGoalsScreen extends ConsumerStatefulWidget {
  const _ReadingGoalsScreen();

  @override
  ConsumerState<_ReadingGoalsScreen> createState() => _ReadingGoalsScreenState();
}

class _ReadingGoalsScreenState extends ConsumerState<_ReadingGoalsScreen> {
  final _dailyPagesCtrl = TextEditingController();
  final _dailyMinutesCtrl = TextEditingController();
  final _yearlyBooksCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() async {
    final goal = await ref.read(goalDaoProvider).getGoal();
    if (goal != null && mounted) {
      _dailyPagesCtrl.text = goal.dailyPages?.toString() ?? '';
      _dailyMinutesCtrl.text = goal.dailyMinutes?.toString() ?? '';
      _yearlyBooksCtrl.text = goal.yearlyBooks.toString();
    }
  }

  @override
  void dispose() {
    _dailyPagesCtrl.dispose();
    _dailyMinutesCtrl.dispose();
    _yearlyBooksCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    await ref.read(goalDaoProvider).setGoal(GoalsCompanion(
      dailyPages: Value(int.tryParse(_dailyPagesCtrl.text)),
      dailyMinutes: Value(int.tryParse(_dailyMinutesCtrl.text)),
      yearlyBooks: Value(int.tryParse(_yearlyBooksCtrl.text) ?? 0),
    ));
    if (mounted) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Goals saved'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Reading Goals')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _GoalField(controller: _dailyPagesCtrl, label: 'Daily pages', hint: '30', icon: Icons.menu_book_rounded, color: theme.colorScheme.primary),
          _GoalField(controller: _dailyMinutesCtrl, label: 'Daily minutes', hint: '30', icon: Icons.timer_rounded, color: Colors.orange),
          _GoalField(controller: _yearlyBooksCtrl, label: 'Yearly books', hint: '12', icon: Icons.auto_stories_rounded, color: Colors.teal),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity, height: 50,
            child: FilledButton.tonal(
              onPressed: _save,
              style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: const Text('Save Goals'),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final Color color;

  const _GoalField({required this.controller, required this.label, required this.hint, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.1 : 0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? Colors.transparent : color.withValues(alpha: 0.1),
                    width: 0.5,
                  ),
                ),
                child: Icon(icon, size: 22, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    labelText: label,
                    hintText: hint,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                    labelStyle: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
