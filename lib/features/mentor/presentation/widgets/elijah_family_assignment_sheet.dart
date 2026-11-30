import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/features/mentor/domain/models/elijah_family_model.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';

enum _AssignmentMode { existing, createNew }

class ElijahFamilyAssignmentResult {
  final String? familyId;
  final String? newFamilyName;
  final String? newFamilyDescription;
  final String? familyName;

  ElijahFamilyAssignmentResult({
    this.familyId,
    this.newFamilyName,
    this.newFamilyDescription,
    this.familyName,
  });
}

class ElijahFamilyAssignmentSheet extends ConsumerStatefulWidget {
  final Future<void> Function(ElijahFamilyAssignmentResult)? onAssign;
  final String existingFamilyLabel;
  final String newFamilyLabel;
  final String? excludedFamilyId;

  const ElijahFamilyAssignmentSheet({
    super.key,
    this.onAssign,
    this.existingFamilyLabel = 'Accept & Add to Family',
    this.newFamilyLabel = 'Create Family & Accept Disciple',
    this.excludedFamilyId,
  });

  @override
  ConsumerState<ElijahFamilyAssignmentSheet> createState() =>
      _ElijahFamilyAssignmentSheetState();
}

class _ElijahFamilyAssignmentSheetState
    extends ConsumerState<ElijahFamilyAssignmentSheet> {
  _AssignmentMode _mode = _AssignmentMode.existing;
  String? _selectedFamilyId;
  final _nameController = TextEditingController();
  final _descController = TextEditingController();

  bool _isSaving = false;
  bool _isSuccess = false;
  String _successFamilyName = '';

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit(List<ElijahFamilyModel> families) async {
    if (_isSaving) return; // Prevent double requests

    ElijahFamilyAssignmentResult result;
    if (_mode == _AssignmentMode.existing) {
      if (_selectedFamilyId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an Elijah Family')),
        );
        return;
      }
      final familyName =
          families.firstWhere((f) => f.id == _selectedFamilyId).familyName;
      result = ElijahFamilyAssignmentResult(
        familyId: _selectedFamilyId,
        familyName: familyName,
      );
    } else {
      final name = _nameController.text.trim();
      if (name.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a family name')),
        );
        return;
      }
      result = ElijahFamilyAssignmentResult(
        newFamilyName: name,
        newFamilyDescription: _descController.text.trim(),
        familyName: name,
      );
    }

    if (widget.onAssign != null) {
      setState(() => _isSaving = true);
      try {
        await widget.onAssign!(result);
        if (mounted) {
          setState(() {
            _isSaving = false;
            _isSuccess = true;
            _successFamilyName = result.familyName ?? '';
          });
          // Close after 700ms
          Future.delayed(const Duration(milliseconds: 700), () {
            if (mounted) {
              Navigator.pop(context, true);
            }
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      }
    } else {
      // Legacy behavior just in case
      Navigator.pop(context, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final familiesAsync = ref.watch(elijahFamiliesStreamProvider);

    return PopScope(
      canPop: !_isSaving,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: _isSuccess
            ? _buildSuccessState(theme)
            : _buildForm(theme, familiesAsync),
      ),
    );
  }

  Widget _buildSuccessState(ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        const Icon(Icons.check_circle_outline, color: Colors.green, size: 64),
        const SizedBox(height: 16),
        Text(
          'Success',
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Disciple has been added to\n$_successFamilyName.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 48),
      ],
    );
  }

  Widget _buildForm(
      ThemeData theme, AsyncValue<List<ElijahFamilyModel>> familiesAsync) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Assign to Elijah Family',
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (!_isSaving)
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              )
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Where would you like to place this disciple?',
          style: TextStyle(
            fontSize: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        familiesAsync.when(
          data: (allFamilies) {
            final families = widget.excludedFamilyId != null
                ? allFamilies
                    .where((f) => f.id != widget.excludedFamilyId)
                    .toList()
                : allFamilies;

            if (families.isEmpty) {
              // Force create new if no families exist
              _mode = _AssignmentMode.createNew;
              return _buildCreateNewForm(theme);
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<_AssignmentMode>(
                  segments: const [
                    ButtonSegment(
                      value: _AssignmentMode.existing,
                      label: Text('Existing'),
                      icon: Icon(Icons.list),
                    ),
                    ButtonSegment(
                      value: _AssignmentMode.createNew,
                      label: Text('Create New'),
                      icon: Icon(Icons.add),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: _isSaving
                      ? null
                      : (Set<_AssignmentMode> newSelection) {
                          setState(() {
                            _mode = newSelection.first;
                          });
                        },
                ),
                const SizedBox(height: 24),
                if (_mode == _AssignmentMode.existing)
                  _buildExistingSelection(theme, families)
                else
                  _buildCreateNewForm(theme),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Text('Error loading families: $e'),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: (familiesAsync.isLoading || _isSaving)
              ? null
              : () => _submit(familiesAsync.value ?? []),
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary, // App Primary Yellow
            foregroundColor: Colors.black, // Text color
            disabledBackgroundColor: theme.colorScheme.primary
                .withValues(alpha: 0.5), // Greyed Yellow
            disabledForegroundColor: Colors.black54,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isSaving) ...[
                const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    color: Colors.black,
                    strokeWidth: 2.5,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Text(
                _isSaving
                    ? (_mode == _AssignmentMode.existing
                        ? 'Saving...'
                        : 'Creating Family...')
                    : (_mode == _AssignmentMode.existing
                        ? widget.existingFamilyLabel
                        : widget.newFamilyLabel),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildExistingSelection(
      ThemeData theme, List<ElijahFamilyModel> families) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: 'Select Elijah Family',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      initialValue: _selectedFamilyId,
      items: families.map((family) {
        final membersAsync = ref.watch(elijahFamilyMembersProvider(family.id));
        final actualCount = membersAsync.maybeWhen(
          data: (m) => m.length,
          orElse: () => family.memberCount,
        );
        final isFull = actualCount >= family.maxMembers;

        return DropdownMenuItem<String>(
          value: family.id,
          enabled: !isFull,
          child: Text(
            '${family.familyName} ($actualCount/${family.maxMembers})${isFull ? ' - Full' : ''}',
          ),
        );
      }).toList(),
      onChanged: _isSaving
          ? null
          : (val) {
              setState(() {
                _selectedFamilyId = val;
              });
            },
    );
  }

  Widget _buildCreateNewForm(ThemeData theme) {
    return Column(
      children: [
        TextFormField(
          controller: _nameController,
          enabled: !_isSaving,
          decoration: InputDecoration(
            labelText: 'Family Name *',
            hintText: 'e.g., Batch 1',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descController,
          enabled: !_isSaving,
          decoration: InputDecoration(
            labelText: 'Description (Optional)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          textCapitalization: TextCapitalization.sentences,
          maxLines: 2,
        ),
      ],
    );
  }
}
