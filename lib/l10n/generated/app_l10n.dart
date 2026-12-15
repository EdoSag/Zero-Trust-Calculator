import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_l10n_en.dart';
import 'app_l10n_he.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('he'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ZT Calculator'**
  String get appTitle;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @historyTooltip.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTooltip;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your calculations will appear here.'**
  String get historyEmpty;

  /// No description provided for @historyOff.
  ///
  /// In en, this message translates to:
  /// **'History is switched off. You can switch it on in Settings.'**
  String get historyOff;

  /// No description provided for @historyUse.
  ///
  /// In en, this message translates to:
  /// **'Use this answer'**
  String get historyUse;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get clearHistory;

  /// No description provided for @clearHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear history?'**
  String get clearHistoryTitle;

  /// No description provided for @clearHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Every calculation kept on this phone will be removed.'**
  String get clearHistoryBody;

  /// No description provided for @clearHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearHistoryConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @historyCleared.
  ///
  /// In en, this message translates to:
  /// **'History cleared'**
  String get historyCleared;

  /// No description provided for @keepHistory.
  ///
  /// In en, this message translates to:
  /// **'Keep history'**
  String get keepHistory;

  /// No description provided for @keepHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Your last {count} calculations stay on this phone only, encrypted. Switch off to keep none.'**
  String keepHistoryHint(int count);

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet permission'**
  String get noInternet;

  /// No description provided for @noInternetHint.
  ///
  /// In en, this message translates to:
  /// **'This app cannot connect to the internet. Every calculation is worked out on your phone.'**
  String get noInternetHint;

  /// No description provided for @copyAnswer.
  ///
  /// In en, this message translates to:
  /// **'Copy the answer'**
  String get copyAnswer;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @moreFunctions.
  ///
  /// In en, this message translates to:
  /// **'More functions'**
  String get moreFunctions;

  /// No description provided for @fewerFunctions.
  ///
  /// In en, this message translates to:
  /// **'Fewer functions'**
  String get fewerFunctions;

  /// No description provided for @angleDegrees.
  ///
  /// In en, this message translates to:
  /// **'Degrees'**
  String get angleDegrees;

  /// No description provided for @angleRadians.
  ///
  /// In en, this message translates to:
  /// **'Radians'**
  String get angleRadians;

  /// No description provided for @angleSwitchToRadians.
  ///
  /// In en, this message translates to:
  /// **'Angles are in degrees. Switch to radians'**
  String get angleSwitchToRadians;

  /// No description provided for @angleSwitchToDegrees.
  ///
  /// In en, this message translates to:
  /// **'Angles are in radians. Switch to degrees'**
  String get angleSwitchToDegrees;

  /// No description provided for @errorIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Finish the calculation first'**
  String get errorIncomplete;

  /// No description provided for @errorSyntax.
  ///
  /// In en, this message translates to:
  /// **'This is not a calculation'**
  String get errorSyntax;

  /// No description provided for @errorDivideByZero.
  ///
  /// In en, this message translates to:
  /// **'Cannot divide by zero'**
  String get errorDivideByZero;

  /// No description provided for @errorDomain.
  ///
  /// In en, this message translates to:
  /// **'There is no answer for this number'**
  String get errorDomain;

  /// No description provided for @errorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The answer is too large'**
  String get errorTooLarge;

  /// No description provided for @errorNotWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'! needs a whole number from 0 up'**
  String get errorNotWholeNumber;

  /// No description provided for @keyClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get keyClear;

  /// No description provided for @keyBackspace.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get keyBackspace;

  /// No description provided for @keyParens.
  ///
  /// In en, this message translates to:
  /// **'Brackets'**
  String get keyParens;

  /// No description provided for @keyPercent.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get keyPercent;

  /// No description provided for @keyDivide.
  ///
  /// In en, this message translates to:
  /// **'Divide'**
  String get keyDivide;

  /// No description provided for @keyMultiply.
  ///
  /// In en, this message translates to:
  /// **'Multiply'**
  String get keyMultiply;

  /// No description provided for @keySubtract.
  ///
  /// In en, this message translates to:
  /// **'Minus'**
  String get keySubtract;

  /// No description provided for @keyAdd.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get keyAdd;

  /// No description provided for @keyEquals.
  ///
  /// In en, this message translates to:
  /// **'Equals'**
  String get keyEquals;

  /// No description provided for @keyPoint.
  ///
  /// In en, this message translates to:
  /// **'Decimal point'**
  String get keyPoint;

  /// No description provided for @keySquareRoot.
  ///
  /// In en, this message translates to:
  /// **'Square root'**
  String get keySquareRoot;

  /// No description provided for @keySquare.
  ///
  /// In en, this message translates to:
  /// **'Squared'**
  String get keySquare;

  /// No description provided for @keyPower.
  ///
  /// In en, this message translates to:
  /// **'To the power of'**
  String get keyPower;

  /// No description provided for @keyFactorial.
  ///
  /// In en, this message translates to:
  /// **'Factorial'**
  String get keyFactorial;

  /// No description provided for @keySin.
  ///
  /// In en, this message translates to:
  /// **'Sine'**
  String get keySin;

  /// No description provided for @keyCos.
  ///
  /// In en, this message translates to:
  /// **'Cosine'**
  String get keyCos;

  /// No description provided for @keyTan.
  ///
  /// In en, this message translates to:
  /// **'Tangent'**
  String get keyTan;

  /// No description provided for @keyLn.
  ///
  /// In en, this message translates to:
  /// **'Natural logarithm'**
  String get keyLn;

  /// No description provided for @keyLog.
  ///
  /// In en, this message translates to:
  /// **'Logarithm to base ten'**
  String get keyLog;

  /// No description provided for @keyPi.
  ///
  /// In en, this message translates to:
  /// **'Pi'**
  String get keyPi;

  /// No description provided for @keyE.
  ///
  /// In en, this message translates to:
  /// **'Euler\'s number'**
  String get keyE;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'he'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppL10nEn();
    case 'he':
      return AppL10nHe();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
