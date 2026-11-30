import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/navigation/app_router.dart';

class NotificationNavigationService {
  static String? _pendingRoute;
  static Object? _pendingExtra;
  static bool _isSplashFinished = false;
  static String? _lastProcessedMessageId;

  /// Call this when the splash screen is done determining the default route.
  static void navigateFromSplash(BuildContext context, String defaultRoute) {
    _isSplashFinished = true;
    if (_pendingRoute != null) {
      context.go(_pendingRoute!, extra: _pendingExtra);
      _pendingRoute = null;
      _pendingExtra = null;
    } else {
      context.go(defaultRoute);
    }
  }

  /// Unified handler for all notification entry points.
  static void handleNotificationMessage(
      Map<String, dynamic> data, String? messageId) {
    if (messageId != null && messageId == _lastProcessedMessageId) {
      return; // Prevent duplicate processing
    }
    if (messageId != null) {
      _lastProcessedMessageId = messageId;
    }

    if (data.isEmpty) return;

    final type = data['type'];
    String? route;
    Object? extra;

    if (type == 'mentor_online' || type == 'mentor_offline') {
      if (data['mentorId'] != null) {
        route = '/mentor-details/${data['mentorId']}';
      } else {
        route = '/dashboard';
      }
    } else if ((type == 'chat' || type == 'family_chat') &&
        data['familyId'] != null) {
      route = '/family-chat/${data['familyId']}';
    } else if (type == 'family_changed' || data['screen'] == 'community') {
      route = '/community';
    } else if (type == 'lesson_started') {
      route = '/today';
    }

    if (route != null) {
      if (!_isSplashFinished) {
        // App is still in splash screen, queue it
        _pendingRoute = route;
        _pendingExtra = extra;
      } else {
        // App has finished splash, navigate immediately
        appRouter.go(route, extra: extra);
      }
    }
  }

  static bool isCurrentRoute(String route) {
    if (!_isSplashFinished && _pendingRoute == route) return true;
    final currentPath = appRouter.routerDelegate.currentConfiguration.uri.path;
    return currentPath == route;
  }
}
