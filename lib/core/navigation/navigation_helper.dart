import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NavigationHelper {
  static Map<String, String> _specialSessionParameters(
    BuildContext context,
  ) {
    final parameters = GoRouterState.of(context).uri.queryParameters;
    if (!parameters.containsKey('specialSessionId')) return {};
    return {
      for (final key in const [
        'specialSessionId',
        'discipleId',
        'lessonId',
        'week',
        'day',
      ])
        if (parameters[key] != null) key: parameters[key]!,
    };
  }

  static void goToDashboard(BuildContext context, String journeyType,
      {String? familyId}) {
    if (journeyType == 'without_mentor') {
      context.go('/wm-dashboard');
    } else if (journeyType == 'mentor_teach') {
      context.go('/mentor-teach-lesson/$familyId/season');
    } else {
      context.go('/dashboard');
    }
  }

  static void goToSeason(BuildContext context, String journeyType,
      {String? familyId}) {
    if (journeyType == 'without_mentor') {
      context.go('/wm-season');
    } else if (journeyType == 'mentor_teach') {
      context.go('/mentor-teach-lesson/$familyId/season');
    } else {
      context.go('/season');
    }
  }

  static void goToToday(BuildContext context, String journeyType,
      {String? familyId, int? week, int? day, String? lessonId}) {
    final queryParams = <String, String>{
      if (week != null) 'week': '$week',
      if (day != null) 'day': '$day',
      if (lessonId != null) 'lessonId': lessonId,
      ..._specialSessionParameters(context),
    };
    final query = queryParams.isEmpty
        ? ''
        : '?${Uri(queryParameters: queryParams).query}';

    if (journeyType == 'without_mentor') {
      context.push('/wm-today$query');
    } else if (journeyType == 'mentor_teach') {
      context.push('/mentor-teach-lesson/$familyId/today$query');
    } else {
      context.push('/today$query');
    }
  }

  static void goToJourneyProgress(BuildContext context, String journeyType,
      {String? familyId, int? week}) {
    String query = '';
    if (week != null) {
      query = '?week=$week';
    }

    if (journeyType == 'without_mentor') {
      context.push('/wm-journey-progress$query');
    } else if (journeyType == 'mentor_teach') {
      if (familyId != null) {
        context.push(
            '/mentor-teach-lesson/$familyId/journey-progress$query'); // if it exists, else maybe stay?
      }
    } else {
      context.push('/journey-progress$query');
    }
  }

  static void goToTeachingLesson(
    BuildContext context, {
    required int week,
    required int day,
    required String lessonId,
    required String familyId,
  }) {
    goToSeason(context, 'mentor_teach', familyId: familyId);
  }

  static void pushLessonRoute(
    BuildContext context, {
    required bool isTeaching,
    required String routePath,
    String? familyId,
    bool isReview = false,
    String? lessonId,
  }) {
    final queryParams = <String, String>{};
    if (isReview && lessonId != null) {
      queryParams['reviewMode'] = 'true';
      queryParams['lessonId'] = lessonId;
    }
    queryParams.addAll(_specialSessionParameters(context));
    final query = queryParams.isEmpty
        ? ''
        : '?${Uri(queryParameters: queryParams).query}';

    if (isTeaching && familyId != null) {
      context.push('/mentor-teach-lesson/$familyId$routePath$query');
    } else {
      context.push('$routePath$query');
    }
  }
}
