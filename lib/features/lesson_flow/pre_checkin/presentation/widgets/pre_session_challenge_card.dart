import 'package:flutter/material.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../data/models/checklist_item_model.dart';

class PreSessionChallengeCard extends StatefulWidget {
  final String title;
  final String description;
  final List<ChecklistItemModel> items;

  const PreSessionChallengeCard({
    super.key,
    required this.title,
    required this.description,
    required this.items,
  });

  @override
  State<PreSessionChallengeCard> createState() =>
      _PreSessionChallengeCardState();
}

class _PreSessionChallengeCardState extends State<PreSessionChallengeCard> {
  late List<bool> _checkedStates;

  @override
  void initState() {
    super.initState();
    _checkedStates = widget.items.map((e) => e.isCompleted).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    String getLocalizedChecklistItem(String key, AppLocalizations l10n) {
      switch (key) {
        case 'prayer':
          return l10n.preCheckInChecklistPrayer;
        case 'outreach':
          return l10n.preCheckInChecklistOutreach;
        case 'call':
          return l10n.preCheckInChecklistCall;
        default:
          return key;
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(widget.items.length, (index) {
            final item = widget.items[index];
            // Since we need to look up localized strings, we assume the parent passes the localized text via localizedKey field in this widget for simplicity,
            // but the mock data actually passes the key. Let's assume the parent passes the localized string in localizedKey.
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: Checkbox(
                      value: _checkedStates[index],
                      activeColor: AppColors.primaryGold,
                      onChanged: (val) {
                        setState(() {
                          _checkedStates[index] = val ?? false;
                        });
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      side: BorderSide(
                        color: theme.colorScheme.outlineVariant,
                        width: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      getLocalizedChecklistItem(item.contentKey, l10n),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
