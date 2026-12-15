// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppL10nHe extends AppL10n {
  AppL10nHe([String locale = 'he']) : super(locale);

  @override
  String get appTitle => 'ZT Calculator';

  @override
  String get settingsTooltip => 'הגדרות';

  @override
  String get historyTooltip => 'היסטוריה';

  @override
  String get historyTitle => 'היסטוריה';

  @override
  String get historyEmpty => 'החישובים שלך יופיעו כאן.';

  @override
  String get historyOff => 'ההיסטוריה כבויה. אפשר להפעיל אותה בהגדרות.';

  @override
  String get historyUse => 'שימוש בתשובה הזו';

  @override
  String get clearHistory => 'ניקוי ההיסטוריה';

  @override
  String get clearHistoryTitle => 'לנקות את ההיסטוריה?';

  @override
  String get clearHistoryBody => 'כל החישובים השמורים בטלפון הזה יימחקו.';

  @override
  String get clearHistoryConfirm => 'ניקוי';

  @override
  String get cancel => 'ביטול';

  @override
  String get historyCleared => 'ההיסטוריה נוקתה';

  @override
  String get keepHistory => 'שמירת היסטוריה';

  @override
  String keepHistoryHint(int count) {
    return '$count החישובים האחרונים נשמרים בטלפון הזה בלבד, מוצפנים. אפשר לכבות כדי לא לשמור דבר.';
  }

  @override
  String get noInternet => 'ללא הרשאת אינטרנט';

  @override
  String get noInternetHint =>
      'האפליקציה לא יכולה להתחבר לאינטרנט. כל חישוב נעשה בטלפון שלך.';

  @override
  String get copyAnswer => 'העתקת התשובה';

  @override
  String get copied => 'הועתק';

  @override
  String get moreFunctions => 'פונקציות נוספות';

  @override
  String get fewerFunctions => 'פחות פונקציות';

  @override
  String get angleDegrees => 'מעלות';

  @override
  String get angleRadians => 'רדיאנים';

  @override
  String get angleSwitchToRadians => 'הזוויות במעלות. מעבר לרדיאנים';

  @override
  String get angleSwitchToDegrees => 'הזוויות ברדיאנים. מעבר למעלות';

  @override
  String get errorIncomplete => 'החישוב עוד לא גמור';

  @override
  String get errorSyntax => 'זה לא חישוב תקין';

  @override
  String get errorDivideByZero => 'אי אפשר לחלק באפס';

  @override
  String get errorDomain => 'אין תשובה למספר הזה';

  @override
  String get errorTooLarge => 'התשובה גדולה מדי';

  @override
  String get errorNotWholeNumber => 'עצרת (!) דורשת מספר שלם מ-0 ומעלה';

  @override
  String get keyClear => 'ניקוי';

  @override
  String get keyBackspace => 'מחיקה';

  @override
  String get keyParens => 'סוגריים';

  @override
  String get keyPercent => 'אחוז';

  @override
  String get keyDivide => 'חילוק';

  @override
  String get keyMultiply => 'כפל';

  @override
  String get keySubtract => 'מינוס';

  @override
  String get keyAdd => 'פלוס';

  @override
  String get keyEquals => 'שווה';

  @override
  String get keyPoint => 'נקודה עשרונית';

  @override
  String get keySquareRoot => 'שורש ריבועי';

  @override
  String get keySquare => 'בריבוע';

  @override
  String get keyPower => 'בחזקת';

  @override
  String get keyFactorial => 'עצרת';

  @override
  String get keySin => 'סינוס';

  @override
  String get keyCos => 'קוסינוס';

  @override
  String get keyTan => 'טנגנס';

  @override
  String get keyLn => 'לוגריתם טבעי';

  @override
  String get keyLog => 'לוגריתם בבסיס עשר';

  @override
  String get keyPi => 'פאי';

  @override
  String get keyE => 'המספר e';
}
