import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// English or Urdu, remembered on the phone.
class LocaleController extends ChangeNotifier {
  Locale? locale;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('lang');
    if (code != null) locale = Locale(code);
  }

  Future<void> set(String code) async {
    locale = Locale(code);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', code);
  }
}
