import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../library/data/book_providers.dart';
import '../data/active_session_provider.dart';
import '../domain/session_service.dart';

class SessionScreen extends ConsumerStatefulWidget {
  final int bookId;
  const SessionScreen({super.key, required this.bookId});

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> with WidgetsBindingObserver {
  Timer? _displayTimer;
  final _startPageController = TextEditingController();
  final _sessionService = SessionService();
  int _totalPages = 0;
  bool _loadingBook = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadBook();
    _checkExistingSession();
    _displayTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (mounted) {
        final s = ref.read(activeSessionProvider);
        if (s != null && s.isRunning && !s.isPaused) {
          ref.read(activeSessionProvider.notifier).tick();
        }
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _displayTimer?.cancel();
    _startPageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      final s = ref.read(activeSessionProvider);
      if (s != null && s.isRunning && !s.isPaused) {
        ref.read(activeSessionProvider.notifier).checkpoint();
      }
    }
  }

  Future<void> _loadBook() async {
    final dao = ref.read(bookDaoProvider);
    final book = await dao.getBookById(widget.bookId);
    if (book != null && mounted) {
      setState(() {
        _totalPages = book.totalPages;
        _startPageController.text = book.currentPage.toString();
        _loadingBook = false;
      });
    }
  }

  void _checkExistingSession() {
    final s = ref.read(activeSessionProvider);
    if (s != null && mounted) {
      if (s.bookId != widget.bookId) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showOtherSessionWarning(s.bookTitle);
        });
      }
    }
  }

  void _showOtherSessionWarning(String otherBookTitle) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Session in Progress'),
        content: Text('You have an active session for "$otherBookTitle". End or discard it first.'),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text('OK')),
        ],
      ),
    );
  }

  void _startSession() async {
    final startPage = int.tryParse(_startPageController.text) ?? 0;
    final dao = ref.read(bookDaoProvider);
    final book = await dao.getBookById(widget.bookId);
    if (book == null) return;
    await ref.read(activeSessionProvider.notifier).start(
      widget.bookId, book.title, startPage,
    );
  }

  void _pauseSession() {
    ref.read(activeSessionProvider.notifier).pause();
  }

  void _resumeSession() {
    ref.read(activeSessionProvider.notifier).resume();
  }

  Future<void> _endSession() async {
    final s = ref.read(activeSessionProvider);
    if (s == null) return;
    await ref.read(activeSessionProvider.notifier).pause();
    final paused = ref.read(activeSessionProvider);
    if (paused == null) return;
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => _EndSessionDialog(
        startPage: paused.startPage,
        totalPages: _totalPages,
        elapsedSeconds: paused.effectiveElapsed,
      ),
    );
    if (result != null && mounted) {
      await ref.read(activeSessionProvider.notifier).end(result);
      if (mounted) context.pop();
    } else if (mounted) {
      ref.read(activeSessionProvider.notifier).resume();
    }
  }

  Future<void> _discardSession() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard Session'),
        content: const Text('This will delete the session without saving. Are you sure?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.errorContainer),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(activeSessionProvider.notifier).discard();
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeSession = ref.watch(activeSessionProvider);
    final isOnThisBook = activeSession?.bookId == widget.bookId;
    final showIdle = !isOnThisBook || activeSession == null;

    return Scaffold(
      appBar: AppBar(title: const Text('Reading Session')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: showIdle ? _buildIdle(theme) : _buildActive(theme, activeSession),
        ),
      ),
    );
  }

  Widget _buildIdle(ThemeData theme) {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Column(
              children: [
                Icon(Icons.menu_book_rounded, size: 64, color: theme.colorScheme.primary.withValues(alpha: 0.3)),
                const SizedBox(height: 16),
                Text('Ready to Read', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w300, color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.trip_origin_rounded, size: 16, color: theme.colorScheme.primary),
                    const SizedBox(width: 6),
                    Text('Start Page', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    if (_totalPages > 0)
                      Text('of $_totalPages', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.4))),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _startPageController,
                  keyboardType: TextInputType.number,
                  style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity, height: 60,
          child: FilledButton.tonalIcon(
            onPressed: _loadingBook ? null : _startSession,
            icon: const Icon(Icons.play_arrow_rounded, size: 22),
            label: Text('Start Reading', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
          ),
        ),
      ],
    );
  }

  Widget _buildActive(ThemeData theme, ActiveSessionState session) {
    final elapsed = session.effectiveElapsed;
    final formatted = _sessionService.formatDuration(elapsed);
    final isPulse = session.isRunning && !session.isPaused && elapsed.isEven;
    final timerColor = session.isRunning
        ? (session.isPaused
            ? theme.colorScheme.onSurface.withValues(alpha: 0.5)
            : (isPulse ? theme.colorScheme.primary : theme.colorScheme.primary.withValues(alpha: 0.7)))
        : theme.colorScheme.onSurface.withValues(alpha: 0.3);

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Column(
              children: [
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 500),
                  style: TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w200,
                    fontFamily: 'monospace',
                    color: timerColor,
                    letterSpacing: 6,
                  ),
                  child: Text(formatted),
                ),
                if (session.isRunning && !session.isPaused) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: 80, height: 3,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(seconds: 1),
                      alignment: Alignment(elapsed.isEven ? -1 : 1, 0),
                      child: Container(
                        width: 40, height: 3,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _StatBox(
              label: 'Started at',
              value: 'p. ${session.startPage}',
              icon: Icons.trip_origin_rounded,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            _StatBox(
              label: 'Pages read',
              value: '—',
              icon: Icons.auto_stories_rounded,
              color: Colors.teal,
            ),
            const SizedBox(width: 8),
            _StatBox(
              label: 'Speed',
              value: '—',
              icon: Icons.speed_rounded,
              color: Colors.orange,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            if (session.isPaused)
              Expanded(
                child: SizedBox(
                  height: 60,
                  child: FilledButton.icon(
                    onPressed: _resumeSession,
                    icon: const Icon(Icons.play_arrow_rounded, size: 22),
                    label: Text('Resume', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                  ),
                ),
              )
            else
              Expanded(
                child: SizedBox(
                  height: 60,
                  child: OutlinedButton.icon(
                    onPressed: _pauseSession,
                    icon: const Icon(Icons.pause_rounded, size: 22),
                    label: Text('Pause', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                  ),
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 60,
                child: FilledButton.icon(
                  onPressed: _endSession,
                  icon: const Icon(Icons.stop_rounded, size: 22),
                  label: Text('End', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.errorContainer,
                    foregroundColor: theme.colorScheme.onErrorContainer,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            onPressed: _discardSession,
            icon: Icon(Icons.delete_outline_rounded, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
            label: Text('Discard session',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.4))),
          ),
        ),
      ],
    );
  }
}

class _EndSessionDialog extends StatefulWidget {
  final int startPage;
  final int totalPages;
  final int elapsedSeconds;

  const _EndSessionDialog({
    required this.startPage,
    required this.totalPages,
    required this.elapsedSeconds,
  });

  @override
  State<_EndSessionDialog> createState() => _EndSessionDialogState();
}

class _EndSessionDialogState extends State<_EndSessionDialog> {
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
              onChanged: (v) {
                setState(() {
                  _endPage = int.tryParse(v);
                });
              },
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
                  _summaryRow(theme, 'Pages read', _isValid ? '$pagesRead' : '—', Icons.auto_stories_rounded, Colors.teal),
                  const SizedBox(height: 8),
                  _summaryRow(theme, 'Duration', _service.formatDuration(widget.elapsedSeconds), Icons.timer_rounded, theme.colorScheme.primary),
                  const SizedBox(height: 8),
                  _summaryRow(theme, 'Speed', _isValid && widget.elapsedSeconds > 0 && pagesRead > 0 ? '$speed pg/h' : '—', Icons.speed_rounded, Colors.orange),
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
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isValid ? () => Navigator.of(context).pop(_endPage!) : null,
          child: const Text('Save Session'),
        ),
      ],
    );
  }

  Widget _summaryRow(ThemeData theme, String label, String value, IconData icon, Color color) {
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

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatBox({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(height: 6),
              Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
            ],
          ),
        ),
      ),
    );
  }
}
