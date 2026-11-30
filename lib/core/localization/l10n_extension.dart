import 'package:flutter/widgets.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

extension L10nExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

extension SecurityQuestionsL10n on AppLocalizations {
  String get securityQ1 => security_q1;
  String get securityQ2 => security_q2;

  String securityQuestionForOrder(int order) {
    switch (order) {
      case 1:
        return securityQ1;
      case 2:
        return securityQ2;
      default:
        return '';
    }
  }
}
