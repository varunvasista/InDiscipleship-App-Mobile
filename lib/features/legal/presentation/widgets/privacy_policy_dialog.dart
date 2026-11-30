import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/features/legal/presentation/providers/privacy_policy_provider.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

Future<void> showPrivacyPolicyDialog(BuildContext context) {
  return _showLegalContentDialog(
    context,
    documentId: 'privacy',
    title: AppLocalizations.of(context)!.privacyPolicy,
  );
}

Future<void> showTermsConditionsDialog(BuildContext context) {
  return _showLegalContentDialog(
    context,
    documentId: 'terms',
    title: AppLocalizations.of(context)!.privacyTerms,
  );
}

Future<void> _showLegalContentDialog(
  BuildContext context, {
  required String documentId,
  required String title,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => LegalContentDialog(
      documentId: documentId,
      title: title,
    ),
  );
}

class LegalContentDialog extends ConsumerWidget {
  const LegalContentDialog({
    required this.documentId,
    required this.title,
    super.key,
  });

  final String documentId;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final document = ref.watch(legalContentProvider(documentId));
    final height = MediaQuery.sizeOf(context).height;

    return AlertDialog(
      title: Text(
        title,
        style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 600,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: height * 0.65),
          child: document.when(
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (error, stackTrace) => Center(
              child: Text(
                'Unable to load $title. Please try again.',
                style: GoogleFonts.manrope(
                  color: theme.colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            data: (content) {
              if (content == null || content.trim().isEmpty) {
                return Center(
                  child: Text(
                    '$title is not available right now.',
                    style: GoogleFonts.manrope(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                );
              }
              return SingleChildScrollView(
                child: SelectableText(
                  content,
                  style: GoogleFonts.manrope(
                    height: 1.6,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      actions: [
        if (document.hasError)
          TextButton(
            onPressed: () =>
                ref.invalidate(legalContentProvider(documentId)),
            child: const Text('Retry'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    );
  }
}
