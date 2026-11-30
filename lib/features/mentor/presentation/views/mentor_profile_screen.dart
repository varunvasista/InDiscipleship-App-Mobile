import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/widgets/app_header.dart';
import '../../domain/models/mentor_details_model.dart';
import '../../domain/models/mentor_invite_model.dart';
import '../../providers/mentor_providers.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

class MentorProfileScreen extends ConsumerStatefulWidget {
  final String mentorId;

  const MentorProfileScreen({
    super.key,
    required this.mentorId,
  });

  @override
  ConsumerState<MentorProfileScreen> createState() =>
      _MentorProfileScreenState();
}

class _MentorProfileScreenState extends ConsumerState<MentorProfileScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mentorAsync = ref.watch(mentorDetailsStreamProvider(widget.mentorId));

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              showBackButton: true,
              showHelpIcon: false,
              onBackPressed: () => context.pop(),
            ),
            Expanded(
              child: mentorAsync.when(
                data: (mentor) {
                  if (mentor == null ||
                      !mentor.mentorAvailable ||
                      !mentor.isActive) {
                    return _buildErrorState(context, 'Mentor not available');
                  }
                  return _buildProfileContent(context, ref, mentor);
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) =>
                    _buildErrorState(context, 'Failed to load profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off_outlined,
              size: 64, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(
            message,
            style: GoogleFonts.manrope(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => context.pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: Text(
                'Go Back',
                style: GoogleFonts.manrope(
                    fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileContent(
      BuildContext context, WidgetRef ref, MentorDetailsModel mentor) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, mentor),
                if (mentor.aboutYourself.trim().isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _buildAboutSection(context, mentor),
                ],
                const SizedBox(height: 24),
                _buildDetailsSection(context, mentor),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
        _buildBottomButtons(context, ref, mentor),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, MentorDetailsModel mentor) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.person_outline,
                  size: 40,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: mentor.isOnline ? Colors.green : Colors.grey,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.scaffoldBackgroundColor,
                      width: 3,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            mentor.fullName,
            style: GoogleFonts.manrope(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            mentor.title,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: mentor.isOnline
                  ? Colors.green.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              mentor.isOnline ? 'Online' : 'Offline',
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: mentor.isOnline ? Colors.green : Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context, MentorDetailsModel mentor) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About Yourself',
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            mentor.aboutYourself,
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsSection(BuildContext context, MentorDetailsModel mentor) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Details',
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        _buildDetailRow(
            context,
            Icons.language,
            'Languages',
            mentor.languages.isEmpty
                ? 'Not specified'
                : mentor.languages.join(', ')),
        _buildDetailRow(context, Icons.work_history_outlined,
            'Years of Experience', '${mentor.yearsOfExperience}'),
        _buildDetailRow(context, Icons.public, 'Country',
            mentor.country.isEmpty ? 'Not specified' : mentor.country),
        _buildDetailRow(
            context,
            Icons.access_time,
            'Daily Available Timings',
            mentor.dailyAvailableTimings.isEmpty
                ? 'Not specified'
                : mentor.dailyAvailableTimings.join(', ')),
        _buildDetailRow(context, Icons.people_outline, 'Disciples Mentored',
            '${mentor.disciplesMentored}'),
        _buildDetailRow(context, Icons.family_restroom_outlined,
            'Families Connected', '${mentor.familiesConnected}'),
        _buildDetailRow(
            context,
            Icons.calendar_today_outlined,
            'Weeks Completed',
            '${mentor.weeksCompleted > 0 ? mentor.weeksCompleted : 12}'),
      ],
    );
  }

  Widget _buildDetailRow(
      BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.manrope(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons(
      BuildContext context, WidgetRef ref, MentorDetailsModel mentor) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final inviteAsync =
        ref.watch(discipleMentorInviteStreamProvider(mentor.uid));
    final profileAsync = ref.watch(userProfileStreamProvider);

    final profile = profileAsync.value;
    final isCurrentlyConnectedMentor = profile?.mentorConnected == true &&
        ((profile?.mentorId != null &&
                profile!.mentorId!.toLowerCase() == mentor.uid.toLowerCase()) ||
            (profile?.mentorName != null &&
                profile!.mentorName!.toLowerCase() ==
                    mentor.fullName.toLowerCase()));
    debugPrint(
        'DEBUG MentorProfileScreen: mentorConnected=${profile?.mentorConnected}, profileMentorId=${profile?.mentorId}, mentorUid=${mentor.uid}');

    String buttonText = _isLoading ? 'Sending Request...' : 'Request';
    bool isButtonDisabled = _isLoading;

    if (isCurrentlyConnectedMentor) {
      buttonText = 'Connected';
      isButtonDisabled = true;
    } else {
      inviteAsync.whenData((invite) {
        if (invite != null) {
          if (invite.status == InviteStatus.pending) {
            buttonText = 'Request Sent';
            isButtonDisabled = true;
          } else if (invite.status == InviteStatus.rejected ||
              invite.status == InviteStatus.cancelled) {
            // Keep default 'Request' if not loading
          }
        }
      });
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, -4),
            blurRadius: 16,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 56,
              child: OutlinedButton(
                onPressed: () => context.pop(),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: theme.colorScheme.outline),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Go Back',
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: isButtonDisabled
                    ? null
                    : () async {
                        if (profile?.mentorConnected == true) {
                          final shouldSend = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(
                                localization.changeMentorQuestion,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              content: Text(
                                'You are currently connected with your current mentor.\n\nDo you want to send a mentor request to ${mentor.fullName}?\n\nIf the new mentor accepts your request, your current mentor connection will automatically be replaced.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.manrope(
                                  fontSize: 14,
                                  color: theme.colorScheme.onSurfaceVariant,
                                  height: 1.5,
                                ),
                              ),
                              actionsAlignment: MainAxisAlignment.center,
                              actions: [
                                OutlinedButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: Text('Cancel',
                                      style: GoogleFonts.manrope(
                                          fontWeight: FontWeight.bold)),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  child: Text('Send Request',
                                      style: GoogleFonts.manrope(
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );

                          if (shouldSend != true) {
                            return;
                          }
                        }

                        final username = profile?.username ?? '';
                        if (username.isNotEmpty) {
                          setState(() {
                            _isLoading = true;
                          });
                          try {
                            await ref
                                .read(mentorRepositoryProvider)
                                .sendMentorInvite(
                                  mentorId: mentor.uid,
                                  discipleId: username.toLowerCase(),
                                );
                            if (!context.mounted) return;
                            if (mounted) {
                              setState(() {
                                _isLoading = false;
                              });
                              showDialog<void>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text(
                                    'Request Sent',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
                                      fontWeight: FontWeight.w800,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  content: Text(
                                    profile?.mentorConnected == true
                                        ? 'Your mentor change request has been sent to ${mentor.fullName}.\n\nYou will continue with your current mentor until the new mentor accepts your request.\n\nWe\'ll notify you once a decision has been made.'
                                        : 'Your mentor request has been sent to ${mentor.fullName}.\n\nWe will notify you as soon as they respond to your request.\n\nYou can continue exploring the app while you wait.',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
                                      fontSize: 14,
                                      color: theme.colorScheme.onSurfaceVariant,
                                      height: 1.5,
                                    ),
                                  ),
                                  actionsAlignment: MainAxisAlignment.center,
                                  actions: [
                                    FilledButton(
                                      onPressed: () => Navigator.of(ctx).pop(),
                                      child: Text(
                                        'OK',
                                        style: GoogleFonts.manrope(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                          } catch (e, stackTrace) {
                            debugPrint(
                                'sendMentorInvite failed:\nException: $e\nStackTrace: $stackTrace\nDisciple ID: $username\nCurrent Mentor ID: ${profile?.mentorId}\nRequested Mentor ID: ${mentor.uid}');

                            if (!context.mounted) return;
                            if (mounted) {
                              setState(() {
                                _isLoading = false;
                              });
                              showDialog<void>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text(
                                    'sendMentorInvite failed',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.manrope(
                                      fontWeight: FontWeight.w800,
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                  content: SingleChildScrollView(
                                    child: Text(
                                      'Exception: $e\n\nDisciple ID: $username\nCurrent Mentor ID: ${profile?.mentorId}\nRequested Mentor ID: ${mentor.uid}',
                                      style: GoogleFonts.manrope(
                                        fontSize: 12,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                  actionsAlignment: MainAxisAlignment.center,
                                  actions: [
                                    FilledButton(
                                      onPressed: () => Navigator.of(ctx).pop(),
                                      child: Text(
                                        'OK',
                                        style: GoogleFonts.manrope(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  disabledBackgroundColor:
                      theme.colorScheme.surfaceContainerHighest,
                  disabledForegroundColor: theme.colorScheme.onSurfaceVariant,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(
                        buttonText,
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
