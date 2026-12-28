import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_strings.dart';

class LocaleProvider extends ChangeNotifier {
  static const _prefKey = 'nephub_locale_code';
  String _languageCode = 'en';

  LocaleProvider() {
    _load();
  }

  String get languageCode => _languageCode;
  bool get isArabic => _languageCode == 'ar';
  Locale get locale => Locale(_languageCode);
  AppStrings get strings => AppStrings(isArabic);

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved == 'ar' || saved == 'en') {
      _languageCode = saved!;
      notifyListeners();
    }
  }

  Future<void> toggleLanguage() async {
    _languageCode = isArabic ? 'en' : 'ar';
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, _languageCode);
  }
}
