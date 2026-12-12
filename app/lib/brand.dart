import 'dart:convert';

import 'package:flutter/services.dart';

/// The app's name and links, read from `brand.json` (the one place to
/// change them). Android reads the same file for the app name.
class Brand {
  Brand._(this._data);
  final Map<String, dynamic> _data;

  static Brand _instance = Brand._(const {});
  static Brand get i => _instance;

  static Future<void> load() async {
    final raw = await rootBundle.loadString('brand.json');
    _instance = Brand._(jsonDecode(raw) as Map<String, dynamic>);
  }

  String _s(String key, String fallback) => (_data[key] as String?) ?? fallback;

  String get appName => _s('appName', 'Nikah App');
  String get appNameUrdu => _s('appNameUrdu', appName);
  String nameFor(String languageCode) => languageCode == 'ur' ? appNameUrdu : appName;
  /// Set from the Rishta Coordinator's Settings screen once logged in; wins over brand.json.
  String supportOverride = '';
  String get supportWhatsApp => supportOverride.isNotEmpty ? supportOverride : _s('supportWhatsApp', '');
  String get privacyPolicyUrl => _s('privacyPolicyUrl', '');
  String get termsUrl => _s('termsUrl', '');
  String get deleteAccountUrl => _s('deleteAccountUrl', '');
}
