import 'package:flutter/widgets.dart';

import '../engine/value.dart';
import 'generated/app_l10n.dart';

export 'generated/app_l10n.dart';

extension AppL10nContext on BuildContext {
  /// The app's texts in the current language.
  AppL10n get l10n => AppL10n.of(this);
}

extension CalcErrorText on AppL10n {
  /// Why a calculation has no answer, in words.
  String error(CalcError error) => switch (error) {
    CalcError.incomplete => errorIncomplete,
    CalcError.syntax => errorSyntax,
    CalcError.divideByZero => errorDivideByZero,
    CalcError.domain => errorDomain,
    CalcError.tooLarge => errorTooLarge,
    CalcError.notWholeNumber => errorNotWholeNumber,
  };
}
