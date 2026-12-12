import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nikah_app/data/models.dart';

void main() {
  test('username becomes the hidden login email', () {
    expect(usernameToEmail('  Ayesha01 '), 'ayesha01@members.nikah.invalid');
  });

  test('login domain matches the Cloud Functions', () {
    final src = File('../backend/functions/src/index.ts').readAsStringSync();
    expect(src, contains('LOGIN_DOMAIN = "$loginDomain"'));
  });

  test('age is counted from the date of birth', () {
    final now = DateTime.utc(2026, 12, 11);
    expect(ageFrom(DateTime.utc(2000, 12, 11), now), 26);
    expect(ageFrom(DateTime.utc(2000, 12, 12), now), 25);
  });

  test('filters', () {
    final p = Profile('x', {
      'name': 'Ayesha',
      'city': 'Shivamogga',
      'community': 'Dakhni',
      'sect': 'Sunni',
      'maritalStatus': 'never_married',
      'education': 'B.Com',
    });
    final f = BrowseFilters();
    expect(f.matches(p), isTrue);
    f.city = 'shiv';
    expect(f.matches(p), isTrue);
    f.community = 'sunni';
    expect(f.matches(p), isTrue);
    f.maritalStatus = 'divorced';
    expect(f.matches(p), isFalse);
    f.maritalStatus = '';
    f.ageFrom = 20; // no date of birth: filtered out when age is asked for
    expect(f.matches(p), isFalse);
  });

  test('English and Urdu have the same texts', () {
    Map<String, dynamic> read(String f) => jsonDecode(File('lib/l10n/$f').readAsStringSync()) as Map<String, dynamic>;
    final en = read('app_en.arb').keys.where((k) => !k.startsWith('@')).toSet();
    final ur = read('app_ur.arb').keys.where((k) => !k.startsWith('@')).toSet();
    expect(ur.difference(en), isEmpty);
    expect(en.difference(ur), isEmpty);
  });

  test('brand.json has the fields the app and Android need', () {
    final b = jsonDecode(File('brand.json').readAsStringSync()) as Map<String, dynamic>;
    for (final k in ['appName', 'appNameUrdu', 'applicationId', 'supportWhatsApp', 'privacyPolicyUrl', 'deleteAccountUrl']) {
      expect(b[k], isA<String>(), reason: k);
    }
  });
}
