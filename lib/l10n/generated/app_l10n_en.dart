// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ZT Calculator';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get historyTooltip => 'History';

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'Your calculations will appear here.';

  @override
  String get historyOff =>
      'History is switched off. You can switch it on in Settings.';

  @override
  String get historyUse => 'Use this answer';

  @override
  String get clearHistory => 'Clear history';

  @override
  String get clearHistoryTitle => 'Clear history?';

  @override
  String get clearHistoryBody =>
      'Every calculation kept on this phone will be removed.';

  @override
  String get clearHistoryConfirm => 'Clear';

  @override
  String get cancel => 'Cancel';

  @override
  String get historyCleared => 'History cleared';

  @override
  String get keepHistory => 'Keep history';

  @override
  String keepHistoryHint(int count) {
    return 'Your last $count calculations stay on this phone only, encrypted. Switch off to keep none.';
  }

  @override
  String get noInternet => 'No internet permission';

  @override
  String get noInternetHint =>
      'This app cannot connect to the internet. Every calculation is worked out on your phone.';

  @override
  String get copyAnswer => 'Copy the answer';

  @override
  String get copied => 'Copied';

  @override
  String get moreFunctions => 'More functions';

  @override
  String get fewerFunctions => 'Fewer functions';

  @override
  String get angleDegrees => 'Degrees';

  @override
  String get angleRadians => 'Radians';

  @override
  String get angleSwitchToRadians => 'Angles are in degrees. Switch to radians';

  @override
  String get angleSwitchToDegrees => 'Angles are in radians. Switch to degrees';

  @override
  String get errorIncomplete => 'Finish the calculation first';

  @override
  String get errorSyntax => 'This is not a calculation';

  @override
  String get errorDivideByZero => 'Cannot divide by zero';

  @override
  String get errorDomain => 'There is no answer for this number';

  @override
  String get errorTooLarge => 'The answer is too large';

  @override
  String get errorNotWholeNumber => '! needs a whole number from 0 up';

  @override
  String get keyClear => 'Clear';

  @override
  String get keyBackspace => 'Delete';

  @override
  String get keyParens => 'Brackets';

  @override
  String get keyPercent => 'Percent';

  @override
  String get keyDivide => 'Divide';

  @override
  String get keyMultiply => 'Multiply';

  @override
  String get keySubtract => 'Minus';

  @override
  String get keyAdd => 'Plus';

  @override
  String get keyEquals => 'Equals';

  @override
  String get keyPoint => 'Decimal point';

  @override
  String get keySquareRoot => 'Square root';

  @override
  String get keySquare => 'Squared';

  @override
  String get keyPower => 'To the power of';

  @override
  String get keyFactorial => 'Factorial';

  @override
  String get keySin => 'Sine';

  @override
  String get keyCos => 'Cosine';

  @override
  String get keyTan => 'Tangent';

  @override
  String get keyLn => 'Natural logarithm';

  @override
  String get keyLog => 'Logarithm to base ten';

  @override
  String get keyPi => 'Pi';

  @override
  String get keyE => 'Euler\'s number';
}
