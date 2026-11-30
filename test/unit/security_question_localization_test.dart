import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indiscipleship/core/localization/l10n_extension.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';

void main() {
  test('only exposes the first two security question labels', () async {
    final localization =
        await AppLocalizations.delegate.load(const Locale('en'));

    expect(
      localization.securityQuestionForOrder(1),
      localization.security_q1,
    );
    expect(
      localization.securityQuestionForOrder(2),
      localization.security_q2,
    );
    expect(localization.securityQuestionForOrder(3), isEmpty);
  });
}
