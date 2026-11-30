import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import '../../domain/models/mentor_invite_model.dart';
import '../../providers/mentor_providers.dart';
import '../../providers/elijah_family_providers.dart';
import '../../../community/providers/family_chat_providers.dart';
import 'elijah_family_assignment_sheet.dart';

class MentorInviteCard extends ConsumerStatefulWidget {
  final MentorInviteModel invite;

  const MentorInviteCard({
    super.key,
    required this.invite,
  });

  @override
  ConsumerState<MentorInviteCard> createState() => _MentorInviteCardState();
}

class _MentorInviteCardState extends ConsumerState<MentorInviteCard> {
  bool _isProcessing = false;

  Future<void> _handleAccept(BuildContext context) async {
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ElijahFamilyAssignmentSheet(
        existingFamilyLabel: 'Accept & Add to Family',
        newFamilyLabel: 'Create Family & Accept Disciple',
        onAssign: (result) async {
          await ref.read(mentorRepositoryProvider).acceptInvite(
                widget.invite.id,
                familyId: result.familyId,
                newFamilyName: result.newFamilyName,
                newFamilyDescription: result.newFamilyDescription,
              );
        },
      ),
    );

    if (accepted != true || !mounted) return;

    ref.invalidate(mentorInvitesProvider(InviteStatus.pending));
    ref.invalidate(mentorInvitesProvider(InviteStatus.accepted));
    ref.invalidate(mentorPendingInvitesCountStreamProvider);
    ref.invalidate(elijahFamiliesStreamProvider);
    ref.invalidate(elishaPeopleStreamProvider);
    ref.invalidate(mentorFamilyChatsProvider);
  }

  Future<void> _handleReject(BuildContext context) async {
    if (_isProcessing) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isProcessing = true);

    try {
      await ref.read(mentorRepositoryProvider).rejectInvite(widget.invite.id);

      // Invalidate both pending and rejected providers to refresh UI lists immediately
      ref.invalidate(mentorInvitesProvider(InviteStatus.pending));
      ref.invalidate(mentorInvitesProvider(InviteStatus.rejected));

      if (context.mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text("Invitation rejected successfully.")),
        );
      }
    } catch (e) {
      if (context.mounted) {
        messenger.showSnackBar(
          const SnackBar(
              content: Text("Failed to reject invitation. Please try again.")),
        );
      }
    } finally {
      if (context.mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final dateStr =
        "${widget.invite.requestedAt.day}/${widget.invite.requestedAt.month}/${widget.invite.requestedAt.year}";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:
            isDark ? theme.colorScheme.surfaceContainerHighest : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Circle Avatar
          CircleAvatar(
            radius: 24,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              widget.invite.discipleName.isNotEmpty
                  ? widget.invite.discipleName.substring(0, 1).toUpperCase()
                  : 'D',
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onPrimaryContainer,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Details & Actions
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.invite.discipleName,
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      widget.invite.journeyLevel,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "•",
                      style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.5)),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      dateStr,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildActionArea(context, l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionArea(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);

    switch (widget.invite.status) {
      case InviteStatus.pending:
        return Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _isProcessing ? null : () => _handleAccept(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        l10n.acceptBtnLabel,
                        style: GoogleFonts.manrope(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: _isProcessing ? null : () => _handleReject(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                  side: BorderSide(color: theme.colorScheme.error),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                child: _isProcessing
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              theme.colorScheme.error),
                        ),
                      )
                    : Text(
                        l10n.rejectBtnLabel,
                        style: GoogleFonts.manrope(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
          ],
        );

      case InviteStatus.accepted:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFDCFCE7),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            l10n.acceptedTab,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF15803D),
            ),
          ),
        );

      case InviteStatus.rejected:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFEE2E2),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            l10n.rejectedTab,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: const Color(0xFFB91C1C),
            ),
          ),
        );

      case InviteStatus.cancelled:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            'Cancelled',
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF4B5563),
            ),
          ),
        );
    }
  }
}
