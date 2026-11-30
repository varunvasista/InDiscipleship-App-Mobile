import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/features/lesson_flow/shared/providers/active_lesson_session_provider.dart';
import 'package:indiscipleship/features/mentor/providers/elijah_family_providers.dart';
import 'package:indiscipleship/features/mentor/providers/teaching_providers.dart';
import 'package:indiscipleship/features/lesson_flow/check_in/providers/attendance_notifier.dart';
import 'package:indiscipleship/models/attendance_model.dart';

class AttendanceCard extends ConsumerWidget {
  const AttendanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final session = ref.watch(activeLessonSessionProvider);

    if (!session.isTeaching ||
        session.teachingFamilyId == null ||
        session.userProgress == null) {
      return const SizedBox.shrink();
    }

    final familyId = session.teachingFamilyId!;
    final specialDiscipleId = ref.watch(teachingSpecialDiscipleIdProvider);
    final lessonId = session.userProgress!.currentLessonId;
    final week = session.userProgress!.currentWeek;
    final day = session.userProgress!.currentDay;

    final membersAsync = ref.watch(elijahFamilyMembersProvider(familyId));

    Future.microtask(() {
      ref
          .read(attendanceNotifierProvider.notifier)
          .load(familyId, lessonId, week, day);
    });

    final attendanceState = ref.watch(attendanceNotifierProvider);

    final isCompleted =
        attendanceState.documentStatus == AttendanceDocumentStatus.completed;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.surfaceContainerHighest
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      padding: const EdgeInsets.all(24.0),
      child: membersAsync.when(
        data: (members) {
          final allDisciples = members
              .where((m) =>
                  m.role == 'disciple' &&
                  m.mentorConnected &&
                  m.elijahFamilyId == familyId)
              .toList();
          final disciples = specialDiscipleId == null
              ? allDisciples
              : allDisciples
                  .where((member) => member.uid == specialDiscipleId)
                  .toList();

          if (disciples.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localization.markAttendance,
                  style: GoogleFonts.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "No disciples have been assigned to this Elijah Family.",
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          }

          int presentCount = 0;
          int absentCount = 0;
          int unmarkedCount = 0;

          for (final d in disciples) {
            final status =
                attendanceState.selections[d.uid] ?? AttendanceStatus.unmarked;
            if (status == AttendanceStatus.present) {
              presentCount++;
            } else if (status == AttendanceStatus.absent) {
              absentCount++;
            } else {
              unmarkedCount++;
            }
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    localization.markAttendance,
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  if (isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "Attendance Recorded",
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    )
                  else
                    Text(
                      localization.tapToToggle,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              if (isCompleted) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _buildSummaryBadge(
                        context, "Present", presentCount, Colors.green),
                    const SizedBox(width: 8),
                    _buildSummaryBadge(
                        context, "Absent", absentCount, Colors.red),
                    const SizedBox(width: 8),
                    _buildSummaryBadge(
                        context, "Unmarked", unmarkedCount, Colors.grey),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              if (attendanceState.isLoading)
                const Center(child: CircularProgressIndicator())
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.8,
                  ),
                  itemCount: disciples.length,
                  itemBuilder: (context, index) {
                    final member = disciples[index];
                    final status = attendanceState.selections[member.uid] ??
                        AttendanceStatus.unmarked;

                    Color borderColor;
                    Color backgroundColor;
                    Color iconColor;
                    IconData iconData;

                    final original =
                        attendanceState.originalSelections[member.uid] ??
                            AttendanceStatus.unmarked;
                    final isPresentLocked =
                        isCompleted && original == AttendanceStatus.present;

                    if (status == AttendanceStatus.present) {
                      borderColor = isPresentLocked
                          ? Colors.green.shade300.withValues(alpha: 0.5)
                          : Colors.green.shade400;
                      backgroundColor = isDark
                          ? (isPresentLocked
                              ? Colors.green.withValues(alpha: 0.1)
                              : Colors.green.withValues(alpha: 0.2))
                          : (isPresentLocked
                              ? Colors.green.shade50.withValues(alpha: 0.5)
                              : Colors.green.shade50);
                      iconColor = isPresentLocked
                          ? Colors.green.shade300
                          : Colors.green.shade500;
                      iconData = Icons.check_circle;
                    } else if (status == AttendanceStatus.absent) {
                      borderColor = Colors.red.shade400;
                      backgroundColor = isDark
                          ? Colors.red.withValues(alpha: 0.2)
                          : Colors.red.shade50;
                      iconColor = Colors.red.shade500;
                      iconData = Icons.cancel;
                    } else {
                      borderColor = theme.colorScheme.outlineVariant
                          .withValues(alpha: 0.5);
                      backgroundColor = theme.colorScheme.surface;
                      iconColor = theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.3);
                      iconData = Icons.radio_button_unchecked;
                    }

                    return GestureDetector(
                      onTap: () {
                        if (!isPresentLocked) {
                          ref
                              .read(attendanceNotifierProvider.notifier)
                              .toggleStatus(member.uid);
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: borderColor,
                            width:
                                status != AttendanceStatus.unmarked ? 1.5 : 1.0,
                          ),
                          boxShadow: (status != AttendanceStatus.unmarked ||
                                  isPresentLocked)
                              ? []
                              : [
                                  BoxShadow(
                                    color: theme.colorScheme.shadow
                                        .withValues(alpha: 0.02),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              transitionBuilder:
                                  (Widget child, Animation<double> animation) {
                                return ScaleTransition(
                                    scale: animation, child: child);
                              },
                              child: Icon(
                                iconData,
                                key: ValueKey(status),
                                color: iconColor,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              member.fullName,
                              style: GoogleFonts.manrope(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isPresentLocked
                                    ? theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5)
                                    : theme.colorScheme.onSurface,
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Text('Error loading members: $error'),
      ),
    );
  }

  Widget _buildSummaryBadge(
      BuildContext context, String label, int count, MaterialColor color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        "$label: $count",
        style: GoogleFonts.manrope(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color.shade700,
        ),
      ),
    );
  }
}
