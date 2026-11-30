import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../models/journal_model.dart';
import '../../../../repositories/journal_repository.dart';
import '../../../profile/data/models/user_profile_model.dart';
import '../../../profile/providers/profile_providers.dart';
import '../../../user_progress/providers/user_progress_providers.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key, this.week, this.day});

  final int? week;
  final int? day;

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  static const _noteTypes = {'connect_notes', 'discover_notes'};
  static const _returnRoutes = {
    '/mentor-teach',
    '/journey-progress',
    '/season',
    '/today',
    '/dashboard',
    '/profile',
    '/wm-journey-progress',
    '/wm-today',
  };
  double _fontSize = 16;
  double _pinchStartFontSize = 16;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profileAsync = ref.watch(userProfileStreamProvider);
    final week = widget.week;
    final day = widget.day;

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _navigateToParent(context);
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            day != null
                ? '${_weekTitle(week!, l10n)} · ${_dayTitle(day, l10n)}'
                : week != null
                    ? _weekTitle(week, l10n)
                    : l10n.notesTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                _navigateToParent(context);
              }
            },
          ),
        ),
        body: SafeArea(
          child: profileAsync.when(
            data: (profile) => _buildNotes(context, profile),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => _buildError(
              context,
              l10n.notesLoadError,
              () => ref.invalidate(userProfileStreamProvider),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotes(
    BuildContext context,
    UserProfileModel profile,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final uid = profile.username.trim().toLowerCase();
    if (uid.isEmpty || uid == 'guest') {
      return Center(child: Text(l10n.notesLoadError));
    }

    final notesAsync = ref.watch(userJournalsStreamProvider(uid));
    final isMentor = profile.role == 'mentor';
    final completedAsync = isMentor
        ? null
        : ref.watch(completedLessonIdsStreamProvider(profile.uid));

    if (notesAsync.isLoading || completedAsync?.isLoading == true) {
      return const Center(child: CircularProgressIndicator());
    }
    if (notesAsync.hasError || completedAsync?.hasError == true) {
      return _buildError(
        context,
        l10n.notesLoadError,
        () {
          ref.invalidate(userJournalsStreamProvider(uid));
          if (!isMentor) {
            ref.invalidate(completedLessonIdsStreamProvider(profile.uid));
          }
        },
      );
    }

    final notes = (notesAsync.value ?? [])
        .where((note) => _noteTypes.contains(note.type))
        .toList();
    if (notes.isEmpty) {
      if (widget.day != null) {
        return _buildDayNotes(
          context,
          const [],
          ref,
          isMentor,
          completedAsync?.value
                  ?.contains(_lessonId(widget.week!, widget.day!)) ??
              false,
        );
      }
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.sticky_note_2_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.notesEmpty,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      );
    }

    final completedIds = completedAsync?.value ?? <String>{};
    if (widget.day != null) {
      final dayNotes = notes
          .where((note) => note.week == widget.week && note.day == widget.day)
          .toList();
      return _buildDayNotes(
        context,
        dayNotes,
        ref,
        isMentor,
        completedIds.contains(_lessonId(widget.week!, widget.day!)),
      );
    }

    if (widget.week != null) {
      final days = List.generate(5, (index) => index + 1);
      return ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: days.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final day = days[index];
          final dayNoteTypes = notes
              .where((note) => note.week == widget.week && note.day == day)
              .map((note) => note.type)
              .toSet();
          final subtitle = [
            if (dayNoteTypes.contains('connect_notes')) l10n.notesConnectLabel,
            if (dayNoteTypes.contains('discover_notes')) l10n.notesSessionLabel,
          ].join(' · ');
          return _buildBrowseTile(
            context,
            title: _dayTitle(day, l10n),
            subtitle: subtitle.isEmpty ? l10n.notesNoEntry : subtitle,
            onTap: () => context.push(
              '/notes/week/${widget.week}/day/$day${_fromQuery(context)}',
            ),
          );
        },
      );
    }

    final weeks = notes.map((note) => note.week).toSet().toList()..sort();
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: weeks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final week = weeks[index];
        final days = notes
            .where((note) => note.week == week)
            .map((note) => note.day)
            .toSet()
            .toList()
          ..sort();
        return _buildBrowseTile(
          context,
          title: _weekTitle(week, l10n),
          subtitle: days.map((day) => _dayTitle(day, l10n)).join(' · '),
          onTap: () => context.push(
            '/notes/week/$week${_fromQuery(context)}',
          ),
        );
      },
    );
  }

  Widget _buildBrowseTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Card(
      color: theme.cardTheme.color ?? theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        title: Text(title,
            style: GoogleFonts.manrope(fontWeight: FontWeight.w800)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(subtitle),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildDayNotes(
    BuildContext context,
    List<JournalModel> notes,
    WidgetRef ref,
    bool isMentor,
    bool isCompleted,
  ) {
    final connectNote = notes.where((note) => note.type == 'connect_notes');
    final sessionNote = notes.where((note) => note.type == 'discover_notes');
    final isLocked = !isMentor && isCompleted;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: _buildTextSizeControl(context),
        ),
        const SizedBox(height: 12),
        _buildNoteCard(
          context,
          ref,
          connectNote.isEmpty ? null : connectNote.first,
          title: AppLocalizations.of(context)!.notesConnectLabel,
          isLocked: isLocked,
        ),
        const SizedBox(height: 16),
        _buildNoteCard(
          context,
          ref,
          sessionNote.isEmpty ? null : sessionNote.first,
          title: AppLocalizations.of(context)!.notesSessionLabel,
          isLocked: isLocked,
        ),
      ],
    );
  }

  Widget _buildNoteCard(
    BuildContext context,
    WidgetRef ref,
    JournalModel? note, {
    required String title,
    required bool isLocked,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.manrope(
                    color: theme.colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (note == null)
                const SizedBox.shrink()
              else if (isLocked)
                Icon(
                  Icons.lock_outline,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                )
              else
                PopupMenuButton<String>(
                  tooltip: l10n.notesActions,
                  onSelected: (action) {
                    if (action == 'edit') {
                      _editNote(context, ref, note);
                    } else if (action == 'delete') {
                      _deleteNote(context, ref, note);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(l10n.notesEdit),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(l10n.notesDelete),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (note == null)
            Text(
              l10n.notesNoEntry,
              style: GoogleFonts.manrope(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: _fontSize,
                height: 1.5,
              ),
            )
          else
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onDoubleTap: _toggleFontSize,
              onScaleStart: _onScaleStart,
              onScaleUpdate: _onScaleUpdate,
              child: Text(
                note.reflection,
                style: GoogleFonts.manrope(
                  color: theme.colorScheme.onSurface,
                  fontSize: _fontSize,
                  height: 1.5,
                ),
              ),
            ),
          if (note != null && isLocked) ...[
            const SizedBox(height: 12),
            Text(
              l10n.notesCompletedReadOnly,
              style: GoogleFonts.manrope(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTextSizeControl(BuildContext context) {
    final shadowColor = Theme.of(context).colorScheme.shadow;
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: shadowColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => setState(() {
              _fontSize = (_fontSize - 2).clamp(12, 32);
            }),
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(18),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text('A-', style: TextStyle(fontSize: 13)),
            ),
          ),
          Container(
            width: 1,
            height: 16,
            color: shadowColor.withValues(alpha: 0.1),
          ),
          InkWell(
            onTap: () => setState(() {
              _fontSize = (_fontSize + 2).clamp(12, 32);
            }),
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(18),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text('A+', style: TextStyle(fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }

  void _onScaleStart(ScaleStartDetails details) {
    _pinchStartFontSize = _fontSize;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      _fontSize = (_pinchStartFontSize * details.scale).clamp(12, 32);
    });
  }

  void _toggleFontSize() {
    setState(() {
      _fontSize =
          (_fontSize <= 18 ? _fontSize + 2 : _fontSize - 2).clamp(12, 32);
    });
  }

  String _fromQuery(BuildContext context) {
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    return from != null && _returnRoutes.contains(from)
        ? '?from=${Uri.encodeComponent(from)}'
        : '';
  }

  void _navigateToParent(BuildContext context) {
    final uri = GoRouterState.of(context).uri;
    final from = uri.queryParameters['from'];
    if (widget.day != null) {
      context.go('/notes/week/${widget.week}${_fromQuery(context)}');
    } else if (widget.week != null) {
      context.go('/notes${_fromQuery(context)}');
    } else if (from != null && _returnRoutes.contains(from)) {
      context.go(from);
    } else {
      context.go('/profile');
    }
  }

  Future<void> _editNote(
    BuildContext context,
    WidgetRef ref,
    JournalModel note,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final reflection = await showDialog<String>(
      context: context,
      builder: (_) => _EditNoteDialog(
        initialText: note.reflection,
        title: l10n.notesEdit,
        cancelLabel: l10n.notesCancel,
        saveLabel: l10n.notesSave,
      ),
    );

    if (reflection == null || !context.mounted) return;
    try {
      await ref.read(journalRepositoryProvider).updateJournal(
            id: note.id,
            reflection: reflection,
          );
    } catch (error) {
      if (context.mounted) {
        _showMessage(context, '${l10n.notesUpdateError}: $error');
      }
    }
  }

  Future<void> _deleteNote(
    BuildContext context,
    WidgetRef ref,
    JournalModel note,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.notesDelete),
        content: Text(l10n.notesDeleteConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.notesCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.notesDelete),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !context.mounted) return;
    try {
      await ref.read(journalRepositoryProvider).deleteJournal(note.id);
    } catch (error) {
      if (context.mounted) {
        _showMessage(context, '${l10n.notesDeleteError}: $error');
      }
    }
  }

  Widget _buildError(
    BuildContext context,
    String message,
    VoidCallback onRetry,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context)!.notesRetry),
            ),
          ],
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _lessonId(int week, int day) =>
      'week${week.toString().padLeft(2, '0')}_day${day.toString().padLeft(2, '0')}';

  String _weekTitle(int week, AppLocalizations l10n) {
    switch (week) {
      case 1:
        return '${l10n.week1Title} · Week 1';
      case 2:
        return '${l10n.week2Title} · Week 2';
      case 3:
        return '${l10n.week3Title} · Week 3';
      case 4:
        return '${l10n.week4Title} · Week 4';
      case 5:
        return '${l10n.week5Title} · Week 5';
      case 6:
        return '${l10n.week6Title} · Week 6';
      case 7:
        return '${l10n.week7Title} · Week 7';
      case 8:
        return '${l10n.week8Title} · Week 8';
      case 9:
        return '${l10n.week9Title} · Week 9';
      case 10:
        return '${l10n.week10Title} · Week 10';
      case 11:
        return '${l10n.week11Title} · Week 11';
      case 12:
        return '${l10n.week12Title} · Week 12';
      default:
        return 'Week $week';
    }
  }

  String _dayTitle(int day, AppLocalizations l10n) {
    switch (day) {
      case 1:
        return l10n.levelDay1;
      case 2:
        return l10n.levelDay2;
      case 3:
        return l10n.levelDay3;
      case 4:
        return l10n.levelDay4;
      case 5:
        return l10n.levelDay5;
      default:
        return 'Day $day';
    }
  }
}

class _EditNoteDialog extends StatefulWidget {
  const _EditNoteDialog({
    required this.initialText,
    required this.title,
    required this.cancelLabel,
    required this.saveLabel,
  });

  final String initialText;
  final String title;
  final String cancelLabel;
  final String saveLabel;

  @override
  State<_EditNoteDialog> createState() => _EditNoteDialogState();
}

class _EditNoteDialogState extends State<_EditNoteDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 4,
        maxLines: 8,
        maxLength: 4000,
        textCapitalization: TextCapitalization.sentences,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.cancelLabel),
        ),
        ElevatedButton(
          onPressed: () {
            final value = _controller.text.trim();
            if (value.isNotEmpty) Navigator.pop(context, value);
          },
          child: Text(widget.saveLabel),
        ),
      ],
    );
  }
}
