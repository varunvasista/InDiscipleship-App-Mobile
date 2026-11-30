import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/data/models/participant_response_model.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/presentation/widgets/challenge_summary_card.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/presentation/widgets/participant_response_card.dart';
import 'package:indiscipleship/features/lesson_flow/challenge/providers/participant_response_providers.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/models/attendance_model.dart';
import 'package:indiscipleship/repositories/attendance_repository.dart';

class ParticipantResponsesSection extends ConsumerWidget {
  final String familyId;
  final String lessonId;
  final int week;
  final int day;
  final List<UserProfileModel> disciples;

  const ParticipantResponsesSection({
    super.key,
    required this.familyId,
    required this.lessonId,
    required this.week,
    required this.day,
    required this.disciples,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final responseStates = [
      for (final disciple in disciples)
        ref.watch(
          discipleResponseStreamProvider(
            '$familyId|$lessonId|${disciple.uid}',
          ),
        ),
    ];
    final attendanceState = ref.watch(
      familyAttendanceStreamProvider((
        familyId: familyId,
        lessonId: lessonId,
        week: week,
        day: day,
      )),
    );

    final responseError = responseStates.where((state) => state.hasError);
    if (responseError.isNotEmpty) {
      return Text(
        'Could not load participant responses: ${responseError.first.error}',
        style: TextStyle(color: theme.colorScheme.error),
      );
    }
    if (attendanceState.hasError) {
      return Text(
        'Could not load attendance: ${attendanceState.error}',
        style: TextStyle(color: theme.colorScheme.error),
      );
    }
    if (attendanceState.isLoading ||
        responseStates.any((state) => state.isLoading)) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    final attendance = attendanceState.value;
    final absentDiscipleIds = attendance == null
        ? <String>{}
        : attendance.records.entries
            .where(
              (entry) => entry.value.status == AttendanceStatus.absent,
            )
            .map((entry) => entry.key)
            .toSet();
    final responses = <String, ParticipantResponseModel>{};
    for (var index = 0; index < disciples.length; index++) {
      final response = responseStates[index].value;
      final discipleId = disciples[index].uid;
      if (response != null && !absentDiscipleIds.contains(discipleId)) {
        responses[discipleId] = response;
      }
    }
    final submittedResponses = responses.values.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localization.participantResponses,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 24),
        ...disciples.map((disciple) {
          if (absentDiscipleIds.contains(disciple.uid)) {
            return _AbsentParticipant(name: disciple.fullName);
          }

          final response = responses[disciple.uid];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ParticipantResponseCard(
                name: disciple.fullName,
                response: response?.response ?? ParticipantResponse.none,
                showSymbols: true,
                onChanged: (_) {},
              ),
              if (response == null)
                Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 16),
                  child: Text(
                    'Awaiting response',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              if (response != null && response.reflection.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 16),
                  child: Text(
                    'Reflection:\n${response.reflection}',
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          );
        }),
        const SizedBox(height: 16),
        ChallengeSummaryCard(
          yesCount: submittedResponses
              .where((r) => r.response == ParticipantResponse.yes)
              .length,
          maybeCount: submittedResponses
              .where((r) => r.response == ParticipantResponse.maybe)
              .length,
          noCount: submittedResponses
              .where((r) => r.response == ParticipantResponse.no)
              .length,
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _AbsentParticipant extends StatelessWidget {
  final String name;

  const _AbsentParticipant({required this.name});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            child: Text(initial),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          Text(
            'Absent',
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }
}
