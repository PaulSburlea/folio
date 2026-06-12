class StreakService {
  int calculateStreak(Set<DateTime> sessionDates) {
    final sorted = sessionDates.toList()..sort();
    if (sorted.isEmpty) return 0;

    int streak = 0;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    var checkDate = todayDate;

    while (sorted.contains(checkDate)) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    if (streak == 0 && sorted.contains(todayDate.subtract(const Duration(days: 1)))) {
      checkDate = todayDate.subtract(const Duration(days: 1));
      while (sorted.contains(checkDate)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      }
    }

    return streak;
  }

  int calculateLongestStreak(Set<DateTime> sessionDates) {
    final sorted = sessionDates.toList()..sort();
    if (sorted.isEmpty) return 0;

    int longest = 1;
    int current = 1;

    for (int i = 1; i < sorted.length; i++) {
      final diff = sorted[i].difference(sorted[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > longest) longest = current;
      } else {
        current = 1;
      }
    }

    return longest > 1 || sorted.length == 1 ? longest : 0;
  }
}
