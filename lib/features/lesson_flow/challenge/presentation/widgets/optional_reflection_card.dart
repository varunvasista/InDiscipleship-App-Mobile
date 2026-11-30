import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

class OptionalReflectionCard extends StatefulWidget {
  final String? initialText;
  final ValueChanged<String>? onChanged;
  final bool readOnly;

  const OptionalReflectionCard({
    super.key,
    this.initialText,
    this.onChanged,
    this.readOnly = false,
  });

  @override
  State<OptionalReflectionCard> createState() => _OptionalReflectionCardState();
}

class _OptionalReflectionCardState extends State<OptionalReflectionCard> {
  late TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText ?? '');
  }

  @override
  void didUpdateWidget(OptionalReflectionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialText != oldWidget.initialText &&
        widget.initialText != _controller.text) {
      // Only update if the external text changed and is different from current.
      // This prevents the cursor from jumping while typing if the stream updates.
      final currentSelection = _controller.selection;
      _controller.text = widget.initialText ?? '';

      // Try to restore selection if possible
      if (currentSelection.isValid &&
          currentSelection.end <= _controller.text.length) {
        _controller.selection = currentSelection;
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    if (widget.onChanged == null) return;

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(seconds: 1), () {
      widget.onChanged!(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localization.optionalReflection,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          onChanged: _onTextChanged,
          readOnly: widget.readOnly,
          maxLines: null,
          minLines: 5, // Approximate 140px
          style: GoogleFonts.manrope(
            fontSize: 15,
            color: theme.colorScheme.onSurface,
          ),
          decoration: InputDecoration(
            hintText: localization.optionalReflectionHint,
            hintStyle: GoogleFonts.manrope(
              fontSize: 15,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: theme.colorScheme.primary,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.all(20),
          ),
        ),
      ],
    );
  }
}
