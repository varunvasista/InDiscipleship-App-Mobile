import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/features/mentor/domain/models/elijah_family_model.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/features/mentor/presentation/widgets/disciple_selection_sheet.dart';
import 'package:indiscipleship/features/mentor/presentation/widgets/elijah_family_assignment_sheet.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';

class ElijahFamilyDetailsScreen extends ConsumerStatefulWidget {
  final String familyId;
  const ElijahFamilyDetailsScreen({super.key, required this.familyId});

  @override
  ConsumerState<ElijahFamilyDetailsScreen> createState() =>
      _ElijahFamilyDetailsScreenState();
}

class _ElijahFamilyDetailsScreenState
    extends ConsumerState<ElijahFamilyDetailsScreen> {
  void _editFamilyName(ElijahFamilyModel family) {
    final nameController = TextEditingController(text: family.familyName);
    final descController = TextEditingController(text: family.description);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rename Family'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Family Name'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = nameController.text.trim();
              final desc = descController.text.trim();
              if (newName.isEmpty) return;
              try {
                if (newName != family.familyName) {
                  await ref.read(elijahFamilyRepositoryProvider).renameFamily(
                        family.id,
                        newName,
                        family.mentorId,
                      );
                }
                if (desc != family.description) {
                  await ref.read(elijahFamilyRepositoryProvider).updateFamily(
                        family.id,
                        description: desc,
                      );
                }
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Family updated.')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed: $e')),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteFamily(ElijahFamilyModel family, int memberCount) {
    if (memberCount > 0) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Cannot Delete'),
          content: const Text(
            'This family still contains disciples.\n\n'
            'Move all disciples to another Elijah Family before deleting this family.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Move Members (Go Back)'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Family?'),
        content: const Text('Are you sure you want to delete this family?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await ref
                    .read(elijahFamilyRepositoryProvider)
                    .deleteFamily(family.id);
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext); // close dialog
                }
                if (mounted) {
                  Navigator.pop(context); // go back
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed: $e')),
                  );
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _moveDisciple(UserProfileModel disciple) async {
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
            String mentorId = '';
            final prefs = ref.read(sharedPreferencesProvider);
            mentorId = prefs.getString('current_username') ?? '';

            targetFamilyId =
                await ref.read(elijahFamilyRepositoryProvider).createFamily(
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

  void _removeDisciple(UserProfileModel disciple) async {
    final String? choice = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Remove or Change Elijah Family'),
          content: const Text(
            'Would you like to move this disciple to another Elijah Family or remove them from their current Elijah Family?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop('cancel'),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('remove'),
              child: const Text('Remove from Family',
                  style: TextStyle(color: Colors.red)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop('move'),
              child: const Text('Move Family'),
            ),
          ],
        );
      },
    );

    if (choice == 'move') {
      _moveDisciple(disciple);
    } else if (choice == 'remove') {
      try {
        await removeDiscipleFromFamilyAndNotify(ref,
            discipleId: disciple.uid, familyId: widget.familyId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Disciple removed from Elijah Family.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final familiesAsync = ref.watch(elijahFamiliesStreamProvider);
    final membersAsync =
        ref.watch(elijahFamilyMembersProvider(widget.familyId));
    final theme = Theme.of(context);

    return familiesAsync.when(
      data: (families) {
        final family = families.firstWhere(
          (f) => f.id == widget.familyId,
          orElse: () => ElijahFamilyModel(
            id: '',
            mentorId: '',
            familyName: 'Not Found',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        if (family.id.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Family not found.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              family.familyName,
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            ),
            actions: const [], // Removed to put actions in body
          ),
          body: membersAsync.when(
            data: (members) {
              // Calculate dynamic stats
              double totalCompletion = 0;
              double totalWeek = 0;
              final Map<int, int> weekDistribution = {};

              for (final m in members) {
                totalWeek += m.currentWeek;
                totalCompletion += (m.weeksCompleted / 52.0) * 100;
                weekDistribution[m.currentWeek] =
                    (weekDistribution[m.currentWeek] ?? 0) + 1;
              }

              final averageWeek =
                  members.isEmpty ? 0 : (totalWeek / members.length).round();
              final averageCompletion = members.isEmpty
                  ? 0
                  : (totalCompletion / members.length).round();

              return Column(
                children: [
                  // Quick Action Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _QuickActionButton(
                          icon: Icons.edit,
                          label: 'Rename',
                          onTap: () => _editFamilyName(family),
                        ),
                        _QuickActionButton(
                          icon: Icons.person_add,
                          label: 'Add',
                          onTap: () async {
                            final discipleId =
                                await showModalBottomSheet<String>(
                              context: context,
                              isScrollControlled: true,
                              builder: (context) => DiscipleSelectionSheet(
                                familyId: family.id,
                                familyName: family.familyName,
                              ),
                            );

                            if (discipleId != null && context.mounted) {
                              try {
                                await assignDiscipleToFamilyAndNotify(ref,
                                    discipleId: discipleId,
                                    familyId: family.id);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Disciple added successfully.')),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(e
                                            .toString()
                                            .replaceAll('Exception: ', '')),
                                        backgroundColor: Colors.red),
                                  );
                                }
                              }
                            }
                          },
                        ),
                        _QuickActionButton(
                          icon: Icons.drive_file_move,
                          label: 'Move',
                          onTap: members.isEmpty
                              ? null
                              : () {
                                  // Can't move 'all' members easily without a new UI, but we provide the button for single move or future bulk move.
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content:
                                              Text('Use member menu to move')));
                                },
                        ),
                        _QuickActionButton(
                          icon: Icons.delete,
                          label: 'Delete',
                          isDestructive: true,
                          onTap: members.isEmpty
                              ? () => _deleteFamily(family, family.memberCount)
                              : null,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    width: double.infinity,
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (family.description != null &&
                            family.description!.isNotEmpty) ...[
                          Text(
                            family.description!,
                            style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Members: ${members.length} / 6',
                              style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              'Created: ${family.createdAt.year}-${family.createdAt.month.toString().padLeft(2, '0')}-${family.createdAt.day.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Average Week: $averageWeek  •  Average Completion: $averageCompletion%',
                          style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        const SizedBox(height: 12),
                        Text(
                          'Current Week Distribution',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ...weekDistribution.entries.map(
                          (e) => Text('Week ${e.key} : ${e.value} disciple(s)'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: members.isEmpty
                        ? const Center(child: Text('No members yet.'))
                        : ListView.builder(
                            itemCount: members.length,
                            itemBuilder: (context, index) {
                              final disciple = members[index];
                              return ListTile(
                                onTap: () => context
                                    .push('/disciple-details/${disciple.uid}'),
                                leading: CircleAvatar(
                                  backgroundColor: theme.colorScheme.primary,
                                  child: Text(disciple.fullName.isNotEmpty
                                      ? disciple.fullName[0].toUpperCase()
                                      : '?'),
                                ),
                                title: Text(disciple.fullName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        'Week ${disciple.currentWeek} - Day ${disciple.currentDay}'),
                                    Text('Lesson: Walking with Christ',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: theme.colorScheme
                                                .onSurfaceVariant)), // Mocked lesson for now
                                  ],
                                ),
                                isThreeLine: true,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _MiniStatusChip(disciple: disciple),
                                    PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'move') {
                                          _moveDisciple(disciple);
                                        } else if (value == 'remove') {
                                          _removeDisciple(disciple);
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(
                                          value: 'move',
                                          child: Text('Move to Another Family'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'remove',
                                          child: Text('Remove From Family'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error: $e')),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isDestructive;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = onTap == null
        ? theme.disabledColor
        : (isDestructive ? Colors.red : theme.colorScheme.primary);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _MiniStatusChip extends StatelessWidget {
  final UserProfileModel disciple;
  const _MiniStatusChip({required this.disciple});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final diff = now.difference(disciple.updatedAt).inDays;

    Color color;
    if (diff < 7) {
      color = Colors.green;
    } else if (diff < 14) {
      color = Colors.orange;
    } else {
      color = Colors.red;
    }

    return Container(
      margin: const EdgeInsets.only(right: 8),
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
