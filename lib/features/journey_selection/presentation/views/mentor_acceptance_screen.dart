import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/mentor/providers/mentor_providers.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';

class MentorAcceptanceScreen extends ConsumerStatefulWidget {
  final String? mentorId;
  final String? mentorName;
  final String? elijahFamilyId;
  final String? elijahFamilyName;

  const MentorAcceptanceScreen({
    super.key,
    this.mentorId,
    this.mentorName,
    this.elijahFamilyId,
    this.elijahFamilyName,
  });

  @override
  ConsumerState<MentorAcceptanceScreen> createState() =>
      _MentorAcceptanceScreenState();
}

class _MentorAcceptanceScreenState
    extends ConsumerState<MentorAcceptanceScreen> {
  bool _isProcessing = false;

  void _handleContinue() async {
    final profile = ref.read(profileProvider).value;
    if (profile == null) return;
    final mentorId = widget.mentorId ?? profile.mentorId;
    if (mentorId == null || mentorId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The assigned mentor could not be found.')),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final isMentorOnline =
          await ref.read(mentorRepositoryProvider).isMentorOnline(mentorId);
      await ref
          .read(profileRepositoryProvider)
          .markMentorAcceptanceSeen(profile.uid);
      if (!mounted) return;

      if (isMentorOnline) {
        context.go('/dashboard');
      } else {
        context.go('/mentor-unavailable');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final profileAsync = ref.watch(profileProvider);

    return profileAsync.when(
      loading: () => Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: const Center(child: Text('Error loading profile')),
      ),
      data: (profile) {
        // Stale notification redirect
        if (profile.mentorAcceptanceSeen) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              context.go('/dashboard');
            }
          });
          return Scaffold(
            backgroundColor: theme.colorScheme.surface,
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final mId = widget.mentorId ?? profile.mentorId ?? '';
        final fId = widget.elijahFamilyId ?? profile.elijahFamilyId ?? '';

        final mentorDetails = ref.watch(mentorDetailsStreamProvider(mId)).value;
        final familyDetails =
            ref.watch(elijahFamilyDetailsStreamProvider(fId)).value;

        final displayMentorName =
            mentorDetails?.fullName ?? widget.mentorName ?? 'Your Mentor';
        final displayFamilyName = familyDetails?.familyName ??
            widget.elijahFamilyName ??
            'your Elijah Family';
        final displayFamilyDesc = familyDetails?.description;
        return Scaffold(
          backgroundColor: theme.colorScheme.surface,
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  theme.colorScheme.primary
                      .withValues(alpha: isDark ? 0.08 : 0.15),
                  theme.colorScheme.primary.withValues(alpha: 0.0),
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    Icon(
                      Icons.celebration,
                      size: 100,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Congratulations!',
                      style: GoogleFonts.outfit(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$displayMentorName has accepted your request!\n\nYou have been added to\n$displayFamilyName.',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (displayFamilyDesc != null &&
                        displayFamilyDesc.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        '"$displayFamilyDesc"',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.8),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isProcessing ? null : _handleContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isProcessing
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : Text(
                                'Continue',
                                style: GoogleFonts.outfit(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
