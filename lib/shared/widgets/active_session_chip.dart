import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/session/data/active_session_provider.dart';
import '../../features/session/domain/session_service.dart';

class ActiveSessionChip extends ConsumerStatefulWidget {
  const ActiveSessionChip({super.key});

  @override
  ConsumerState<ActiveSessionChip> createState() => _ActiveSessionChipState();
}

class _ActiveSessionChipState extends ConsumerState<ActiveSessionChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slideController;
  late final Animation<Offset> _slideAnimation;
  final _service = SessionService();
  bool _wasVisible = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(activeSessionProvider);
    final location = GoRouterState.of(context).uri.toString();
    final isOnSessionScreen = session != null &&
        location == '/library/${session.bookId}/session';

    final isVisible = session != null && !isOnSessionScreen;

    if (isVisible && !_wasVisible) {
      _slideController.forward();
    } else if (!isVisible && _wasVisible) {
      _slideController.reverse();
    }
    _wasVisible = isVisible;

    if (!isVisible) return const SizedBox.shrink();

    final elapsed = session.effectiveElapsed;
    final formatted = _service.formatDuration(elapsed);
    final bookTitle = session.bookTitle;

    return SlideTransition(
      position: _slideAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(20),
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.go('/library/${session.bookId}/session'),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.menu_book_rounded, size: 18, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      bookTitle,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatted,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => _EndSessionDialog(
                          startPage: session.startPage,
                          elapsedSeconds: session.effectiveElapsed,
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close_rounded, size: 14, color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EndSessionDialog extends ConsumerStatefulWidget {
  final int startPage;
  final int elapsedSeconds;

  const _EndSessionDialog({required this.startPage, required this.elapsedSeconds});

  @override
  ConsumerState<_EndSessionDialog> createState() => _EndSessionDialogState();
}

class _EndSessionDialogState extends ConsumerState<_EndSessionDialog> {
  final _controller = TextEditingController();
  final _service = SessionService();
  int? _endPage;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.startPage.toString();
    _endPage = widget.startPage;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isValid => _endPage != null && _endPage! >= widget.startPage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pagesRead = _isValid ? _endPage! - widget.startPage : 0;
    final speed = _service.computeReadingSpeed(pagesRead, widget.elapsedSeconds).round();

    return AlertDialog(
      title: const Text('End Session'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                labelText: 'End page',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (v) => setState(() => _endPage = int.tryParse(v)),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _row(theme, 'Pages read', _isValid ? '$pagesRead' : '—', Icons.auto_stories_rounded, Colors.teal),
                  const SizedBox(height: 8),
                  _row(theme, 'Duration', _service.formatDuration(widget.elapsedSeconds), Icons.timer_rounded, theme.colorScheme.primary),
                  const SizedBox(height: 8),
                  _row(theme, 'Speed', _isValid && widget.elapsedSeconds > 0 && pagesRead > 0 ? '$speed pg/h' : '—', Icons.speed_rounded, Colors.orange),
                ],
              ),
            ),
            if (!_isValid && _endPage != null) ...[
              const SizedBox(height: 8),
              Text('End page cannot be less than start page (${widget.startPage})',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton.tonal(
          onPressed: _isValid
              ? () async {
                  final nav = Navigator.of(context);
                  await ref.read(activeSessionProvider.notifier).end(_endPage!);
                  if (mounted) nav.pop();
                }
              : null,
          child: const Text('Save Session'),
        ),
      ],
    );
  }

  Widget _row(ThemeData theme, String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
        const Spacer(),
        Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
