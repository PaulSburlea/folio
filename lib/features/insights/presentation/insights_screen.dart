import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../../../shared/widgets/book_cover.dart';
import '../../library/data/book_providers.dart';
import '../../session/data/session_providers.dart';
import '../../settings/data/goal_providers.dart';
import '../../stats/domain/streak_service.dart';

final _insightsProvider = FutureProvider<InsightsData>((ref) async {
  final bookDao = ref.watch(bookDaoProvider);
  final sessionDao = ref.watch(sessionDaoProvider);
  final goalDao = ref.watch(goalDaoProvider);
  ref.watch(goalStreamProvider);
  ref.watch(sessionStreamProvider);

  final now = DateTime.now();
  final monthStart = DateTime(now.year, now.month, 1);

  final reading = await bookDao.getBooksByShelf(Shelf.reading);
  final allSessions = await sessionDao.getAllSessions();
  final goal = await goalDao.getGoal();

  final sessionDates = allSessions
      .where((s) => s.endTime != null)
      .map((s) => DateTime(s.startTime.year, s.startTime.month, s.startTime.day))
      .toSet();
  final streakService = StreakService();
  final currentStreak = streakService.calculateStreak(sessionDates);
  final longestStreak = streakService.calculateLongestStreak(sessionDates);

  final todayMinutes = allSessions
      .where((s) => s.startTime.isAfter(monthStart) && s.startTime.isBefore(now))
      .fold<int>(0, (sum, s) => sum + (s.durationSeconds ?? 0)) ~/ 60;

  final allBooks = await bookDao.getAllBooks();
  final readBooks = allBooks.where((b) => b.shelf == Shelf.read).toList();
  final totalPages = allBooks.fold<int>(0, (sum, b) => sum + b.currentPage);
  final totalHours = allSessions.fold<int>(0, (sum, s) => sum + (s.durationSeconds ?? 0)) ~/ 3600;

  final booksByMonth = await bookDao.getBooksFinishedByMonth(now.year);
  final monthEnd = DateTime(now.year, now.month + 1, 1);
  final pagesPerDay = await sessionDao.getPagesPerDay(start: monthStart, end: monthEnd);
  final yearlyBooks = await goalDao.getYearlyBooksCount(now.year);

  return InsightsData(
    currentStreak: currentStreak,
    longestStreak: longestStreak,
    todayMinutes: todayMinutes,
    dailyGoal: goal?.dailyMinutes ?? 30,
    yearlyGoal: goal?.yearlyBooks ?? 12,
    yearlyBooks: yearlyBooks,
    currentlyReading: reading,
    totalBooksRead: readBooks.length,
    totalPagesRead: totalPages,
    totalReadingHours: totalHours,
    totalSessions: allSessions.length,
    booksByMonth: booksByMonth,
    pagesPerDay: pagesPerDay,
  );
});

class InsightsData {
  final int currentStreak, longestStreak, todayMinutes, dailyGoal;
  final int yearlyGoal, yearlyBooks, totalBooksRead, totalPagesRead;
  final int totalReadingHours, totalSessions;
  final List<Book> currentlyReading;
  final Map<int, int> booksByMonth;
  final Map<DateTime, int> pagesPerDay;

  InsightsData({
    required this.currentStreak, required this.longestStreak,
    required this.todayMinutes, required this.dailyGoal,
    required this.yearlyGoal, required this.yearlyBooks,
    required this.currentlyReading, required this.totalBooksRead,
    required this.totalPagesRead, required this.totalReadingHours,
    required this.totalSessions, required this.booksByMonth,
    required this.pagesPerDay,
  });
}

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(_insightsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Folio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () => _showFullStats(context, ref),
          ),
        ],
      ),
      body: data.when(
        data: (data) => RefreshIndicator(
          onRefresh: () => ref.refresh(_insightsProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
            children: [
              const SizedBox(height: 8),
              _StreakSection(
                currentStreak: data.currentStreak,
                longestStreak: data.longestStreak,
              ),
              const SizedBox(height: 16),
              _GoalProgress(
                todayMinutes: data.todayMinutes,
                dailyGoal: data.dailyGoal,
                yearlyBooks: data.yearlyBooks,
                yearlyGoal: data.yearlyGoal,
              ),
              const SizedBox(height: 16),
              _CurrentlyReading(books: data.currentlyReading),
              const SizedBox(height: 16),
              _MiniChart(
                title: 'Pages this month',
                pagesPerDay: data.pagesPerDay,
                accentColor: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              _SummaryCards(
                books: data.totalBooksRead,
                pages: data.totalPagesRead,
                hours: data.totalReadingHours,
                sessions: data.totalSessions,
              ),
            ],
          ),
        ),
        error: (e, _) => Center(child: EmptyState(icon: Icons.cloud_off_rounded, title: 'Could not load insights', subtitle: e.toString())),
        loading: () => const Center(child: ShimmerBox(height: 200)),
      ),
    );
  }

  void _showFullStats(BuildContext context, WidgetRef ref) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => const _FullStatsScreen(),
    ));
  }
}

class _StreakSection extends StatelessWidget {
  final int currentStreak, longestStreak;
  const _StreakSection({required this.currentStreak, required this.longestStreak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: const Text('🔥', style: TextStyle(fontSize: 24)),
                  ),
                  const SizedBox(height: 8),
                  Text('$currentStreak', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
                  Text('day streak', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.purple.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: const Text('🏆', style: TextStyle(fontSize: 24)),
                  ),
                  const SizedBox(height: 8),
                  Text('$longestStreak', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
                  Text('best streak', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GoalProgress extends StatelessWidget {
  final int todayMinutes, dailyGoal, yearlyBooks, yearlyGoal;
  const _GoalProgress({required this.todayMinutes, required this.dailyGoal, required this.yearlyBooks, required this.yearlyGoal});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dailyPct = dailyGoal > 0 ? (todayMinutes / dailyGoal).clamp(0.0, 1.0) : 0.0;
    final yearlyPct = yearlyGoal > 0 ? (yearlyBooks / yearlyGoal).clamp(0.0, 1.0) : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.today_rounded, size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text('Today', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: dailyPct, minHeight: 8,
                backgroundColor: theme.colorScheme.surfaceContainerHighest),
            ),
            const SizedBox(height: 4),
            Text('$todayMinutes / $dailyGoal min', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.auto_stories_rounded, size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text('Yearly', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: yearlyPct, minHeight: 8,
                backgroundColor: theme.colorScheme.surfaceContainerHighest),
            ),
            const SizedBox(height: 4),
            Text('$yearlyBooks / $yearlyGoal books', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
          ],
        ),
      ),
    );
  }
}

class _CurrentlyReading extends StatelessWidget {
  final List<Book> books;
  const _CurrentlyReading({required this.books});

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Currently Reading', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SizedBox(
              height: 170,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: books.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final b = books[i];
                  final pct = b.totalPages > 0 ? b.currentPage / b.totalPages : 0.0;
                  return SizedBox(
                    width: 100,
                    child: Column(
                      children: [
                        BookCover(imageUrl: b.coverUrl, width: 80, height: 120),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(value: pct),
                        Text('${(pct * 100).toInt()}%', style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniChart extends StatelessWidget {
  final String title;
  final Map<DateTime, int> pagesPerDay;
  final Color accentColor;
  const _MiniChart({required this.title, required this.pagesPerDay, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = DateTime(now.year, now.month + 1, 0).day;
    final spots = List.generate(days, (i) {
      final day = DateTime(now.year, now.month, i + 1);
      return FlSpot((i + 1).toDouble(), (pagesPerDay[day] ?? 0).toDouble());
    });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: LineChart(LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    preventCurveOverShooting: true,
                    color: accentColor,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: true, color: accentColor.withAlpha(25)),
                  ),
                ],
              )),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCards extends StatelessWidget {
  final int books, pages, hours, sessions;
  const _SummaryCards({required this.books, required this.pages, required this.hours, required this.sessions});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        _miniStat(context: context, icon: Icons.menu_book_rounded, value: '$books', label: 'Books', color: theme.colorScheme.primary),
        _miniStat(context: context, icon: Icons.auto_stories_rounded, value: '$pages', label: 'Pages', color: Colors.teal),
        _miniStat(context: context, icon: Icons.timer_rounded, value: '${hours}h', label: 'Read', color: Colors.orange),
        _miniStat(context: context, icon: Icons.repeat_rounded, value: '$sessions', label: 'Sessions', color: Colors.purple),
      ].map((w) => Expanded(child: w)).toList(),
    );
  }
}

Widget _miniStat({required BuildContext context, required IconData icon, required String value, required String label, required Color color}) {
  final theme = Theme.of(context);
  return Card(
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
          Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
        ],
      ),
    ),
  );
}

class _FullStatsScreen extends ConsumerWidget {
  const _FullStatsScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(_insightsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Full Statistics')),
      body: data.when(
        data: (d) => ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
          children: [
            _YearlyHeatmap(sessionDates: d.currentlyReading.map((b) => DateTime.now()).toSet()),
            const SizedBox(height: 24),
            Text('Books per Month', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _BooksPerMonthChart(booksByMonth: d.booksByMonth),
          ],
        ),
        error: (e, _) => Center(child: EmptyState(icon: Icons.cloud_off_rounded, title: 'Could not load stats', subtitle: e.toString())),
        loading: () => const Center(child: ShimmerBox(height: 200)),
      ),
    );
  }
}

class _BooksPerMonthChart extends StatelessWidget {
  final Map<int, int> booksByMonth;
  const _BooksPerMonthChart({required this.booksByMonth});

  static const _labels = ['J','F','M','A','M','J','J','A','S','O','N','D'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: BarChart(BarChartData(
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, _) => v >= 1 && v <= 12 ? Text(_labels[v.toInt()-1], style: const TextStyle(fontSize: 10)) : const SizedBox())),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(12, (i) {
          final m = i + 1;
          return BarChartGroupData(x: m, barRods: [
            BarChartRodData(toY: (booksByMonth[m] ?? 0).toDouble(), color: Theme.of(context).colorScheme.primary, width: 12, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
          ]);
        }),
      )),
    );
  }
}

class _YearlyHeatmap extends StatelessWidget {
  final Set<DateTime> sessionDates;
  const _YearlyHeatmap({required this.sessionDates});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Activity', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            SizedBox(
              height: 80,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 53, mainAxisSpacing: 2, crossAxisSpacing: 2),
                itemCount: DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays + 1,
                itemBuilder: (context, i) {
                  final day = DateTime(DateTime.now().year, 1, 1).add(Duration(days: i));
                  return Container(
                    decoration: BoxDecoration(
                      color: sessionDates.contains(day)
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text('${sessionDates.length} reading days', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
