import 'package:indiscipleship/features/user_progress/data/models/user_progress_model.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

class JourneyLevel {
  final int levelNumber;
  final String levelName;

  const JourneyLevel({
    required this.levelNumber,
    required this.levelName,
  });
}

class JourneyLevelHelper {
  static JourneyLevel getJourneyLevel(
      UserProgressModel progress, AppLocalizations l10n) {
    final int currentWeek = progress.currentWeek.clamp(1, 12);

    String levelName;
    switch (currentWeek) {
      case 1:
        levelName = l10n.week1Title;
        break;
      case 2:
        levelName = l10n.week2Title;
        break;
      case 3:
        levelName = l10n.week3Title;
        break;
      case 4:
        levelName = l10n.week4Title;
        break;
      case 5:
        levelName = l10n.week5Title;
        break;
      case 6:
        levelName = l10n.week6Title;
        break;
      case 7:
        levelName = l10n.week7Title;
        break;
      case 8:
        levelName = l10n.week8Title;
        break;
      case 9:
        levelName = l10n.week9Title;
        break;
      case 10:
        levelName = l10n.week10Title;
        break;
      case 11:
        levelName = l10n.week11Title;
        break;
      case 12:
      default:
        levelName = l10n.week12Title;
        break;
    }

    return JourneyLevel(
      levelNumber: currentWeek,
      levelName: levelName,
    );
  }
}
