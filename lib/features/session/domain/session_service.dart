class SessionService {
  int computePagesRead(int pagesStart, int pagesEnd) {
    final read = pagesEnd - pagesStart;
    return read < 0 ? 0 : read;
  }

  double computeReadingSpeed(int pagesRead, int durationSeconds) {
    if (durationSeconds <= 0 || pagesRead <= 0) return 0.0;
    final hours = durationSeconds / 3600.0;
    return pagesRead / hours;
  }

  String formatDuration(int totalSeconds) {
    if (totalSeconds <= 0) return '0h 00m 00s';
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
  }
}
