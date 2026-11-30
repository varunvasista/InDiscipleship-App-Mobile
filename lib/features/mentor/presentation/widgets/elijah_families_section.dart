import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/features/community/presentation/widgets/family_group_card.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import '../../providers/elijah_family_providers.dart';
import 'section_error_card.dart';
import 'section_loading_card.dart';

class ElijahFamiliesSection extends ConsumerWidget {
  const ElijahFamiliesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familiesAsync = ref.watch(elijahFamiliesStreamProvider);
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          
          localization.elijahFamiliesTitle,
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        familiesAsync.when(
          loading: () => const SectionLoadingCard(),
          error: (error, stack) => SectionErrorCard(
            onRetry: () => ref.invalidate(elijahFamiliesStreamProvider),
            errorMessage: localization.failedLoadFamilies,
          ),
          data: (families) {
            if (families.isEmpty) {
              return _buildEmptyCard(context, localization.noFamiliesAssigned);
            }
            return FamilyGroupCard(
              count: families.length,
              title: localization.elijahFamiliesCount(families.length),
              subtitle: localization.organizeDisciplesSubtitle,
              onTap: () => context.push('/elijah-families'),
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
        color: (theme.brightness == Brightness.dark
            ? theme.colorScheme.surfaceContainerHighest
            : Colors.white),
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
