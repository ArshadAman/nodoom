import 'package:flutter_test/flutter_test.dart';
import 'package:no_doom/core/utils/insight_engine.dart';

void main() {
  group('Daily limit & Focus Score calculation', () {
    test('returns 100 when no apps are restricted', () {
      final score = InsightEngine.computeFocusScore(
        totalLimitMinutes: 0,
        totalUsedMinutes: 0,
        restrictedAppCount: 0,
      );
      expect(score, 100);
    });

    test('returns 100 when usage is within 25% of daily limit', () {
      final score = InsightEngine.computeFocusScore(
        totalLimitMinutes: 120,
        totalUsedMinutes: 30,
        restrictedAppCount: 2,
      );
      expect(score, 100);
    });

    test('decreases proportionally as usage approaches limit and clamps at 45', () {
      final midScore = InsightEngine.computeFocusScore(
        totalLimitMinutes: 100,
        totalUsedMinutes: 75,
        restrictedAppCount: 2,
      );
      expect(midScore, lessThan(100));
      expect(midScore, greaterThan(45));

      final overScore = InsightEngine.computeFocusScore(
        totalLimitMinutes: 60,
        totalUsedMinutes: 90,
        restrictedAppCount: 1,
      );
      expect(overScore, 45);
    });

    test('generates supportive deterministic weekly insight', () {
      final insight = InsightEngine.generateWeeklyInsight(
        totalMinutesSaved: 180,
        breakPassesUsed: 1,
        activeDaysWithinLimit: 6,
        topAppName: 'Instagram',
        topAppAvgMinutes: 35,
      );
      expect(insight, contains('6 days'));
      expect(insight, contains('180m'));
    });
  });
}
