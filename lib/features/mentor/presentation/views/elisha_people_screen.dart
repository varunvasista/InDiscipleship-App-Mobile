import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/features/mentor/presentation/widgets/elijah_family_assignment_sheet.dart';

class ElishaPeopleScreen extends ConsumerStatefulWidget {
  const ElishaPeopleScreen({super.key});

  @override
  ConsumerState<ElishaPeopleScreen> createState() => _ElishaPeopleScreenState();
}

class _ElishaPeopleScreenState extends ConsumerState<ElishaPeopleScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  // Bulk selection
  bool _isBulkMode = false;
  final Set<String> _selectedUids = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleBulkMode() {
    setState(() {
      _isBulkMode = !_isBulkMode;
      _selectedUids.clear();
    });
  }

  void _toggleSelection(String uid) {
    setState(() {
      if (_selectedUids.contains(uid)) {
        _selectedUids.remove(uid);
      } else {
        _selectedUids.add(uid);
      }
    });
  }

  void _assignFamilyToSelected(List<UserProfileModel> allPeople) async {
    if (_selectedUids.isEmpty) return;

    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ElijahFamilyAssignmentSheet(
        existingFamilyLabel: 'Assign to Family',
        newFamilyLabel: 'Create Family & Accept Disciple',
        onAssign: (result) async {
          if (result.familyId == null) {
            throw Exception('Bulk creating new families is not supported yet.');
          }
          for (final uid in _selectedUids) {
            await assignDiscipleToFamilyAndNotify(ref,
                discipleId: uid, familyId: result.familyId!);
          }
          if (mounted) {
            setState(() {
              _isBulkMode = false;
              _selectedUids.clear();
            });
          }
        },
      ),
    );
  }

  void _assignSingle(UserProfileModel disciple) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ElijahFamilyAssignmentSheet(
        existingFamilyLabel: 'Assign to Family',
        newFamilyLabel: 'Create Family & Accept Disciple',
        onAssign: (result) async {
          if (result.familyId == null) {
            throw Exception('Please select an existing family.');
          }
          await assignDiscipleToFamilyAndNotify(ref,
              discipleId: disciple.uid, familyId: result.familyId!);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final peopleAsync = ref.watch(elishaPeopleStreamProvider);
    final familiesAsync = ref.watch(elijahFamiliesStreamProvider);

    // We want a map of familyId -> familyName
    final familyNames = <String, String>{};
    familiesAsync.whenData((families) {
      for (final f in families) {
        familyNames[f.id] = f.familyName;
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: _isBulkMode
            ? Text('${_selectedUids.length} Selected')
            : Text(
                'Elisha People',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
              ),
        leading: _isBulkMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: _toggleBulkMode,
              )
            : const BackButton(),
        actions: [
          if (_isBulkMode)
            IconButton(
              icon: const Icon(Icons.group_add),
              onPressed: _selectedUids.isEmpty
                  ? null
                  : () {
                      peopleAsync.whenData(
                          (people) => _assignFamilyToSelected(people));
                    },
            )
          else
            IconButton(
              icon: const Icon(Icons.checklist),
              onPressed: _toggleBulkMode,
            ),
        ],
      ),
      body: Column(
        children: [
          if (!_isBulkMode)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search disciples...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
              ),
            ),
          Expanded(
            child: peopleAsync.when(
              data: (people) {
                final filtered = people.where((p) {
                  return p.fullName.toLowerCase().contains(_searchQuery) ||
                      p.username.toLowerCase().contains(_searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      _searchQuery.isEmpty
                          ? 'No Elisha People found.'
                          : 'No disciples matching "$_searchQuery".',
                      style:
                          TextStyle(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final disciple = filtered[index];
                    final isSelected = _selectedUids.contains(disciple.uid);
                    final familyName = disciple.elijahFamilyId != null
                        ? familyNames[disciple.elijahFamilyId] ??
                            'Unknown Family'
                        : null;

                    return ListTile(
                      onTap: _isBulkMode
                          ? () => _toggleSelection(disciple.uid)
                          : () =>
                              context.push('/disciple-details/${disciple.uid}'),
                      selected: isSelected,
                      selectedTileColor: theme.colorScheme.primaryContainer
                          .withValues(alpha: 0.3),
                      leading: _isBulkMode
                          ? Checkbox(
                              value: isSelected,
                              onChanged: (_) => _toggleSelection(disciple.uid),
                            )
                          : CircleAvatar(
                              backgroundColor: theme.colorScheme.primary,
                              child: Text(disciple.fullName.isNotEmpty
                                  ? disciple.fullName[0].toUpperCase()
                                  : '?'),
                            ),
                      title: Text(disciple.fullName),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              'Week ${disciple.currentWeek} • Day ${disciple.currentDay}'),
                          if (familyName != null)
                            Text(
                              'Assigned to: $familyName',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            )
                          else
                            Text(
                              'No Elijah Family Assigned',
                              style: TextStyle(
                                color: theme.colorScheme.error,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                      trailing: _isBulkMode
                          ? null
                          : TextButton(
                              onPressed: () => _assignSingle(disciple),
                              child: Text(
                                  familyName == null ? 'Assign' : 'Change'),
                            ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
