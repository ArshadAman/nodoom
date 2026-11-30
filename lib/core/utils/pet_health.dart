import '../../shared/widgets/pip_mascot.dart';

enum PetStage {
  healthy,
  wilting,
  dying,
  dead,
  cured,
}

enum PetAge {
  baby,
  adult,
  elder,
  dead,
}

enum PookieLifeStage {
  camp,     // Day 0-2: Cozy camp
  house,    // Day 3-6: Builds house
  married,  // Day 7-13: Marries partner
  cooking,  // Day 14-20: Cooks food together & garden
  children, // Day 21+: Has children
}

enum PookieBiome {
  meadow,        // Day 0-27
  springBlossom, // Day 28+ (Treehouse)
  goldenAutumn,  // Day 35+ (Windmill)
  starryNight,   // Day 42+ (Greenhouse / Lantern Bridge)
}

/// Deterministic pet-health & aging calculator mapping daily restricted-app
/// screen time (0h to 8h) to Pookie's age, vitality percentage, and visual mood.
abstract final class PetHealthCalculator {
  static const int wiltingThresholdMinutes = 120; // 2h -> Adult
  static const int dyingThresholdMinutes = 300;   // 5h -> Elder
  static const int deathThresholdMinutes = 480;   // 8h -> Dead
  static const Duration reviveWindow = Duration(hours: 3);
  static const int bonusMinutesPerCleanDay = 5;
  static const int maxBonusMinutesBank = 30;

  static PookieLifeStage lifeStageForStreak(int streakDays) {
    if (streakDays >= 21) return PookieLifeStage.children;
    if (streakDays >= 14) return PookieLifeStage.cooking;
    if (streakDays >= 7) return PookieLifeStage.married;
    if (streakDays >= 3) return PookieLifeStage.house;
    return PookieLifeStage.camp;
  }

  static String lifeStageLabel(PookieLifeStage stage) {
    return switch (stage) {
      PookieLifeStage.camp => 'Cozy Camp',
      PookieLifeStage.house => 'Built a Home',
      PookieLifeStage.married => 'Married Life',
      PookieLifeStage.cooking => 'Home Kitchen',
      PookieLifeStage.children => 'Happy Family',
    };
  }

  /// Post-Day-21 Village Landmark tier (0..4) — never resets on success.
  static int villageTierForStreak(int streakDays) {
    if (streakDays >= 49) return 4;
    if (streakDays >= 42) return 3;
    if (streakDays >= 35) return 2;
    if (streakDays >= 28) return 1;
    return 0;
  }

  static PookieBiome biomeForStreak(int streakDays) {
    if (streakDays >= 42) return PookieBiome.starryNight;
    if (streakDays >= 35) return PookieBiome.goldenAutumn;
    if (streakDays >= 28) return PookieBiome.springBlossom;
    return PookieBiome.meadow;
  }

  static String biomeLabel(PookieBiome biome) {
    return switch (biome) {
      PookieBiome.meadow => 'Meadow',
      PookieBiome.springBlossom => 'Spring Blossom',
      PookieBiome.goldenAutumn => 'Golden Autumn',
      PookieBiome.starryNight => 'Starry Night',
    };
  }

  /// Post-Day-49 multi-year Legacy Tier (0..7) for Day 60 -> 1000+.
  static int legacyTierForStreak(int streakDays) {
    if (streakDays >= 1000) return 7;
    if (streakDays >= 730) return 6;
    if (streakDays >= 500) return 5;
    if (streakDays >= 365) return 4;
    if (streakDays >= 180) return 3;
    if (streakDays >= 100) return 2;
    if (streakDays >= 60) return 1;
    return 0;
  }

  static (int targetDays, String label) nextMilestoneForStreak(int streakDays) {
    if (streakDays < 3) return (3, 'House');
    if (streakDays < 7) return (7, 'Marriage');
    if (streakDays < 14) return (14, 'Kitchen');
    if (streakDays < 21) return (21, 'Family');
    if (streakDays < 28) return (28, 'Treehouse');
    if (streakDays < 35) return (35, 'Windmill');
    if (streakDays < 42) return (42, 'Greenhouse');
    if (streakDays < 49) return (49, 'Lantern Bridge');
    if (streakDays < 60) return (60, 'Observatory');
    if (streakDays < 100) return (100, '100-Day Centurion');
    if (streakDays < 180) return (180, 'Lantern Festival');
    if (streakDays < 365) return (365, '1-Year Aurora');
    if (streakDays < 500) return (500, 'Grand Sanctuary');
    if (streakDays < 730) return (730, '2-Year Guardian');
    if (streakDays < 1000) return (1000, '1000-Day Mythic');
    final nextCentury = ((streakDays ~/ 100) + 1) * 100;
    return (nextCentury, 'Mythic Era');
  }

  static int effectiveMinutes(
    int totalUsedMinutes, {
    required bool curedToday,
    int curedAtMinutes = 0,
  }) {
    if (!curedToday) return totalUsedMinutes.clamp(0, 1440);
    return (totalUsedMinutes - curedAtMinutes).clamp(0, 1440);
  }

  static PetStage computeStage(
    int totalUsedMinutes, {
    required bool curedToday,
    int curedAtMinutes = 0,
  }) {
    final effective = effectiveMinutes(
      totalUsedMinutes,
      curedToday: curedToday,
      curedAtMinutes: curedAtMinutes,
    );
    if (effective >= deathThresholdMinutes) return PetStage.dead;
    if (effective >= dyingThresholdMinutes) return PetStage.dying;
    if (effective >= wiltingThresholdMinutes) return PetStage.wilting;
    return PetStage.healthy;
  }

  static PetAge computeAge(
    int totalUsedMinutes, {
    required bool curedToday,
    int curedAtMinutes = 0,
  }) {
    final effective = effectiveMinutes(
      totalUsedMinutes,
      curedToday: curedToday,
      curedAtMinutes: curedAtMinutes,
    );
    if (effective >= deathThresholdMinutes) return PetAge.dead;
    if (effective >= dyingThresholdMinutes) return PetAge.elder;
    if (effective >= wiltingThresholdMinutes) return PetAge.adult;
    return PetAge.baby;
  }

  static int computeVitalityPercent(
    int totalUsedMinutes, {
    required bool curedToday,
    int curedAtMinutes = 0,
    int maxMinutes = deathThresholdMinutes,
  }) {
    final cap = maxMinutes > 0 ? maxMinutes : deathThresholdMinutes;
    final effective = effectiveMinutes(
      totalUsedMinutes,
      curedToday: curedToday,
      curedAtMinutes: curedAtMinutes,
    );
    if (effective <= 0) return 100;
    if (effective >= cap) return 0;
    final remaining = cap - effective;
    return ((remaining / cap) * 100).round().clamp(1, 100);
  }

  static String stageLabel(PetStage stage) {
    return switch (stage) {
      PetStage.healthy => 'Baby',
      PetStage.wilting => 'Adult',
      PetStage.dying => 'Elder',
      PetStage.dead => 'Fainted',
      PetStage.cured => 'Rejuvenated',
    };
  }

  static String ageLabel(PetAge age) {
    return switch (age) {
      PetAge.baby => 'Baby',
      PetAge.adult => 'Adult',
      PetAge.elder => 'Elder',
      PetAge.dead => 'Fainted',
    };
  }

  static PipMood defaultMoodForStage(PetStage stage) {
    return switch (stage) {
      PetStage.healthy => PipMood.dancing,
      PetStage.wilting => PipMood.wilted,
      PetStage.dying => PipMood.dying,
      PetStage.dead => PipMood.dead,
      PetStage.cured => PipMood.cheering,
    };
  }
}
