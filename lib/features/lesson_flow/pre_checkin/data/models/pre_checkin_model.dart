import 'checklist_item_model.dart';

class PreCheckInModel {
  final String journeyHeaderKey;
  final String lessonBadgeKey;
  final String lessonTitleKey;
  final String lessonDescKey;
  final String challengeTitleKey;
  final String challengeDescKey;
  final List<ChecklistItemModel> challengeChecklist;
  final String verseTitleKey;
  final String verseContentKey;
  final String prepareHeartTitleKey;
  final String prepareHeartContent1Key;
  final String prepareHeartContent2Key;
  final String prayerTitleKey;
  final String prayerHintKey;

  const PreCheckInModel({
    required this.journeyHeaderKey,
    required this.lessonBadgeKey,
    required this.lessonTitleKey,
    required this.lessonDescKey,
    required this.challengeTitleKey,
    required this.challengeDescKey,
    required this.challengeChecklist,
    required this.verseTitleKey,
    required this.verseContentKey,
    required this.prepareHeartTitleKey,
    required this.prepareHeartContent1Key,
    required this.prepareHeartContent2Key,
    required this.prayerTitleKey,
    required this.prayerHintKey,
  });
}
