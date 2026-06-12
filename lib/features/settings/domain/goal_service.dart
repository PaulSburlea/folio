class GoalService {
  double dailyProgress(int todayMinutes, int dailyGoalMinutes) {
    if (dailyGoalMinutes <= 0) return 0.0;
    return (todayMinutes / dailyGoalMinutes).clamp(0.0, 1.0);
  }

  double yearlyProgress(int booksRead, int yearlyGoal) {
    if (yearlyGoal <= 0) return 0.0;
    return (booksRead / yearlyGoal).clamp(0.0, 1.0);
  }

  bool isDailyGoalMet(int todayMinutes, int dailyGoalMinutes) =>
    dailyGoalMinutes > 0 && todayMinutes >= dailyGoalMinutes;

  bool isYearlyGoalMet(int booksRead, int yearlyGoal) =>
    yearlyGoal > 0 && booksRead >= yearlyGoal;
}
