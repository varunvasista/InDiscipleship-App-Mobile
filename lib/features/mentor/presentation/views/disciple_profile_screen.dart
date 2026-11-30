import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/widgets/app_header.dart';
import '../../domain/models/disciple_details_model.dart';
import '../../providers/mentor_providers.dart';
import '../../providers/elijah_family_providers.dart';
import '../widgets/elijah_family_assignment_sheet.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';

class DiscipleProfileScreen extends ConsumerWidget {
  final String discipleId;

  const DiscipleProfileScreen({
    super.key,
    required this.discipleId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final discipleAsync = ref.watch(discipleDetailsProvider(discipleId));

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
              child: discipleAsync.when(
                data: (disciple) {
                  if (disciple == null) {
                    return _buildErrorState(context, 'Disciple not found');
                  }
                  return _buildProfileContent(context, ref, disciple);
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) =>
                    _buildErrorState(context, 'Failed to load profile: $error'),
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
        ],
      ),
    );
  }

  Widget _buildProfileContent(
      BuildContext context, WidgetRef ref, DiscipleDetailsModel disciple) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, disciple),
          const SizedBox(height: 32),
          _buildProgressSection(context, disciple),
          const SizedBox(height: 24),
          _buildInfoSection(context, disciple),
          const SizedBox(height: 24),
          _buildActionButtons(context, ref, disciple),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, DiscipleDetailsModel disciple) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              disciple.fullName.isNotEmpty
                  ? disciple.fullName[0].toUpperCase()
                  : '?',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            disciple.fullName,
            style: GoogleFonts.manrope(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          if (disciple.email.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              disciple.email,
              style: GoogleFonts.manrope(
                fontSize: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressSection(
      BuildContext context, DiscipleDetailsModel disciple) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Journey Progress',
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildProgressStat(
                  context, 'Week', disciple.currentWeek.toString()),
              _buildProgressStat(
                  context, 'Day', disciple.currentDay.toString()),
              _buildProgressStat(context, 'Completed',
                  '${disciple.completionPercentage.toStringAsFixed(1)}%'),
            ],
          ),
          if (disciple.currentLesson != null) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Current Lesson',
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              disciple.currentLesson!,
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressStat(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection(
      BuildContext context, DiscipleDetailsModel disciple) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoTile(
          context,
          icon: Icons.groups,
          title: 'Elijah Family',
          subtitle: disciple.elijahFamilyName ?? 'Not assigned to a family',
        ),
        if (disciple.country != null && disciple.country!.isNotEmpty)
          _buildInfoTile(
            context,
            icon: Icons.public,
            title: 'Location',
            subtitle: disciple.country!,
          ),
        if (disciple.language != null && disciple.language!.isNotEmpty)
          _buildInfoTile(
            context,
            icon: Icons.language,
            title: 'Language',
            subtitle: disciple.language!,
          ),
      ],
    );
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: theme.colorScheme.primary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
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

  Widget _buildActionButtons(
      BuildContext context, WidgetRef ref, DiscipleDetailsModel disciple) {
    return Column(
      children: [
        _buildActionBtn(
          context,
          icon: Icons.sync_alt,
          label: 'Change Elijah Family',
          onTap: () async {
            await showModalBottomSheet<bool>(
              context: context,
              isScrollControlled: true,
              builder: (context) => ElijahFamilyAssignmentSheet(
                existingFamilyLabel: 'Move to Family',
                newFamilyLabel: 'Create Family & Accept Disciple',
                excludedFamilyId: disciple.elijahFamilyId,
                onAssign: (result) async {
                  String targetFamilyId = result.familyId ?? '';

                  if (result.newFamilyName != null &&
                      result.newFamilyName!.isNotEmpty) {
                    final prefs = ref.read(sharedPreferencesProvider);
                    final mentorId =
                        prefs.getString('current_username')?.toLowerCase() ??
                            '';
                    targetFamilyId = await ref
                        .read(elijahFamilyRepositoryProvider)
                        .createFamily(
                          mentorId: mentorId,
                          familyName: result.newFamilyName!,
                          description: result.newFamilyDescription,
                        );
                  }

                  if (targetFamilyId.isNotEmpty) {
                    await assignDiscipleToFamilyAndNotify(ref,
                        discipleId: disciple.uid, familyId: targetFamilyId);
                  } else {
                    throw Exception("Failed to determine target family.");
                  }
                },
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildActionBtn(
          context,
          icon: Icons.timeline,
          label: 'View Progress Timeline',
          onTap: () {
            context.push('/mentor-disciple-timeline/${disciple.uid}');
          },
        ),
        const SizedBox(height: 12),
        _buildActionBtn(
          context,
          icon: Icons.person_remove,
          label: 'Remove from Family',
          isDestructive: true,
          onTap: () async {
            final bool? confirm = await showDialog<bool>(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text('Change Elijah Family'),
                  content: const Text(
                    'Every Elisha Person must belong to an Elijah Family.\n\nTo remove this disciple from the current Elijah Family, you must first assign them to another Elijah Family.\n\nWould you like to continue?',
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Continue'),
                    ),
                  ],
                );
              },
            );

            if (confirm == true && context.mounted) {
              await showModalBottomSheet<bool>(
                context: context,
                isScrollControlled: true,
                builder: (context) => ElijahFamilyAssignmentSheet(
                  existingFamilyLabel: 'Move to Family',
                  newFamilyLabel: 'Create Family & Accept Disciple',
                  excludedFamilyId: disciple.elijahFamilyId,
                  onAssign: (result) async {
                    String targetFamilyId = result.familyId ?? '';

                    if (result.newFamilyName != null &&
                        result.newFamilyName!.isNotEmpty) {
                      final prefs = ref.read(sharedPreferencesProvider);
                      final mentorId =
                          prefs.getString('current_username')?.toLowerCase() ??
                              '';
                      targetFamilyId = await ref
                          .read(elijahFamilyRepositoryProvider)
                          .createFamily(
                            mentorId: mentorId,
                            familyName: result.newFamilyName!,
                            description: result.newFamilyDescription,
                          );
                    }

                    if (targetFamilyId.isNotEmpty) {
                      await assignDiscipleToFamilyAndNotify(ref,
                          discipleId: disciple.uid, familyId: targetFamilyId);
                    } else {
                      throw Exception("Failed to determine target family.");
                    }
                  },
                ),
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildActionBtn(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final theme = Theme.of(context);
    final color =
        isDestructive ? theme.colorScheme.error : theme.colorScheme.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: color.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right, color: color.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }
}
