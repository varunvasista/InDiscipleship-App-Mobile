import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'package:indiscipleship/features/community/presentation/widgets/family_group_card.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

import '../../providers/elijah_family_providers.dart';
import 'section_error_card.dart';
import 'section_loading_card.dart';

class ElishaPeopleSection extends ConsumerWidget {
  const ElishaPeopleSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disciplesAsync = ref.watch(elishaPeopleStreamProvider);
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              localization.elishaPeopleTitle,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Handle loading, error, empty, and success states.
        disciplesAsync.when(
          loading: () => const SectionLoadingCard(),

          error: (error, stack) => SectionErrorCard(
            onRetry: () {
              ref.invalidate(elishaPeopleStreamProvider);
            },
            errorMessage: localization.failedLoadDisciples,
          ),

          data: (disciples) {
            // Empty state.
            if (disciples.isEmpty) {
              return _buildEmptyCard(
                context,
                localization.noDisciplesAssigned,
              );
            }

            // Summary card matching the Elijah Families section.
            return FamilyGroupCard(
              count: disciples.length,
              title: localization.disciplesCount(disciples.length),
              subtitle: localization.communityViewAllFlockMembers,
              buttonLabel: localization.communityViewDisciples,
              onTap: () {
                context.push('/elisha-people');
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyCard(BuildContext context, String message) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? theme.colorScheme.surfaceContainerHighest
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}