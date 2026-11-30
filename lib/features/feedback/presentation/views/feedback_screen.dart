import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../profile/data/models/user_profile_model.dart';
import '../../../profile/providers/profile_providers.dart';
import '../../data/models/feedback_submission.dart';
import '../../providers/feedback_providers.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _messageController = TextEditingController();
  int? _rating;
  FeedbackCategory? _category;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  String _categoryLabel(FeedbackCategory category, AppLocalizations l10n) {
    switch (category) {
      case FeedbackCategory.appExperience:
        return l10n.feedbackCategoryAppExperience;
      case FeedbackCategory.bibleLessons:
        return l10n.feedbackCategoryBibleLessons;
      case FeedbackCategory.mentorExperience:
        return l10n.feedbackCategoryMentorExperience;
      case FeedbackCategory.technicalIssue:
        return l10n.feedbackCategoryTechnicalIssue;
      case FeedbackCategory.otherSuggestions:
        return l10n.feedbackCategoryOtherSuggestions;
    }
  }

  String _ratingLabel(int rating, AppLocalizations l10n) {
    switch (rating) {
      case 1:
        return l10n.feedbackRatingVeryPoor;
      case 2:
        return l10n.feedbackRatingPoor;
      case 3:
        return l10n.feedbackRatingOkay;
      case 4:
        return l10n.feedbackRatingGood;
      case 5:
        return l10n.feedbackRatingExcellent;
      default:
        return '';
    }
  }

  Future<void> _submitFeedback(UserProfileModel profile) async {
    final l10n = AppLocalizations.of(context)!;
    if (_rating == null) {
      _showMessage(l10n.feedbackRatingRequired);
      return;
    }
    if (_category == null) {
      _showMessage(l10n.feedbackCategoryRequired);
      return;
    }
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      _showMessage(l10n.feedbackDetailsRequired);
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage(l10n.feedbackSignInRequired);
      return;
    }
    final name = profile.fullName.trim();
    final username = profile.username.trim();
    if (name.isEmpty ||
        username.isEmpty ||
        name.toLowerCase() == 'guest' ||
        username.toLowerCase() == 'guest') {
      _showMessage(l10n.feedbackProfileRequired);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref.read(feedbackRepositoryProvider).submitFeedback(
            FeedbackSubmission(
              uid: user.uid,
              name: name,
              username: username.toLowerCase(),
              rating: _rating!,
              category: _category!,
              categoryLabel: _categoryLabel(_category!, l10n),
              message: message,
            ),
          );
      if (!mounted) return;
      setState(() {
        _rating = null;
        _category = null;
        _messageController.clear();
      });
      _showMessage(l10n.feedbackSubmitSuccess);
    } catch (error) {
      debugPrint('Feedback submission failed: $error');
      if (mounted) {
        _showMessage(l10n.feedbackSubmitError(error.toString()));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final profileAsync = ref.watch(userProfileStreamProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          l10n.feedback,
          style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/profile');
            }
          },
        ),
      ),
      body: SafeArea(
        child: profileAsync.when(
          data: (profile) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardTheme.color ?? theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.rate_review_outlined,
                        color: AppColors.primaryGold,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.feedbackShareTitle,
                          style: GoogleFonts.manrope(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.feedbackIntroTitle,
                    style: GoogleFonts.manrope(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.feedbackIntroDescription,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _buildQuestionLabel(
                    context,
                    '1.',
                    l10n.feedbackExperienceQuestion,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runSpacing: 8,
                    children: [
                      for (var rating = 1; rating <= 5; rating++)
                        _buildRatingOption(context, rating, l10n),
                    ],
                  ),
                  if (_rating != null) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        _ratingLabel(_rating!, l10n),
                        style: GoogleFonts.manrope(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  _buildQuestionLabel(
                    context,
                    '2.',
                    l10n.feedbackTopicQuestion,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                    child: Column(
                      children: FeedbackCategory.values.map((category) {
                        final isSelected = _category == category;
                        return InkWell(
                          onTap: _isSubmitting
                              ? null
                              : () => setState(() => _category = category),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_unchecked,
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.onSurfaceVariant,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _categoryLabel(category, l10n),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _buildQuestionLabel(
                    context,
                    '3.',
                    l10n.feedbackDetailsQuestion,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _messageController,
                    enabled: !_isSubmitting,
                    minLines: 5,
                    maxLines: 8,
                    maxLength: 2000,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: l10n.feedbackDetailsHint,
                      filled: true,
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed:
                        _isSubmitting ? null : () => _submitFeedback(profile),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGold,
                      foregroundColor: AppColors.darkText,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(
                                AppColors.darkText,
                              ),
                            ),
                          )
                        : Text(
                            l10n.feedbackSubmitButton,
                            style: GoogleFonts.manrope(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.feedbackProfileLoadError),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => ref.invalidate(userProfileStreamProvider),
                    child: Text(l10n.feedbackRetry),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionLabel(
    BuildContext context,
    String number,
    String label,
  ) {
    final theme = Theme.of(context);
    return Text(
      '$number $label',
      style: GoogleFonts.manrope(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: theme.colorScheme.onSurface,
      ),
    );
  }

  Widget _buildRatingOption(
    BuildContext context,
    int rating,
    AppLocalizations l10n,
  ) {
    const emojis = ['😞', '😟', '😐', '🙂', '😍'];
    final theme = Theme.of(context);
    final isSelected = _rating == rating;
    final label = _ratingLabel(rating, l10n);

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: _isSubmitting ? null : () => setState(() => _rating = rating),
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? AppColors.primaryGold.withValues(alpha: 0.2)
                  : Colors.transparent,
              border: Border.all(
                color: isSelected
                    ? AppColors.primaryGold
                    : theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child:
                Text(emojis[rating - 1], style: const TextStyle(fontSize: 23)),
          ),
        ),
      ),
    );
  }
}
