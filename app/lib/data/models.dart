import 'package:cloud_firestore/cloud_firestore.dart';

/// Must match LOGIN_DOMAIN in backend/functions/src/index.ts.
const loginDomain = 'members.nikah.invalid';

String usernameToEmail(String username) => '${username.trim().toLowerCase()}@$loginDomain';

int ageFrom(DateTime dob, [DateTime? now]) {
  final n = (now ?? DateTime.now()).toUtc();
  var age = n.year - dob.year;
  if (n.month < dob.month || (n.month == dob.month && n.day < dob.day)) age--;
  return age;
}

class Profile {
  Profile(this.id, this.data);
  final String id;
  final Map<String, dynamic> data;

  factory Profile.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) => Profile(d.id, d.data() ?? {});

  String _s(String k) => (data[k] as String?) ?? '';
  String get code => _s('code');
  String get name => _s('name');
  String get gender => _s('gender');
  DateTime? get dob => (data['dob'] as Timestamp?)?.toDate().toUtc();
  int? get age => dob == null ? null : ageFrom(dob!);
  int? get heightCm => (data['heightCm'] as num?)?.toInt();
  String get maritalStatus => _s('maritalStatus');
  String get sect => _s('sect');
  String get community => _s('community');
  String get motherTongue => _s('motherTongue');
  String get education => _s('education');
  String get occupation => _s('occupation');
  String get income => _s('income');
  String get city => _s('city');
  String get district => _s('district');
  String get familyDetails => _s('familyDetails');
  String get religiousPractice => _s('religiousPractice');
  String get about => _s('about');
  String get partnerPreferences => _s('partnerPreferences');
  String get status => _s('status');
  String get ownerUid => _s('ownerUid');
  DateTime? get createdAt => (data['createdAt'] as Timestamp?)?.toDate();

  bool matches(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return true;
    return code.toLowerCase().contains(s) || name.toLowerCase().contains(s) || city.toLowerCase().contains(s);
  }
}

class Interest {
  Interest(this.id, this.data);
  final String id;
  final Map<String, dynamic> data;

  factory Interest.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) => Interest(d.id, d.data() ?? {});

  String get fromProfileId => data['fromProfileId'] as String? ?? '';
  String get toProfileId => data['toProfileId'] as String? ?? '';
  String get fromCode => data['fromCode'] as String? ?? '';
  String get toCode => data['toCode'] as String? ?? '';
  String get fromUid => data['fromUid'] as String? ?? '';
  String get toUid => data['toUid'] as String? ?? '';
  String get status => data['status'] as String? ?? 'pending';
  bool get feeApplies => data['feeApplies'] == true;
  int get feeInr => (data['feeInr'] as num?)?.toInt() ?? 0;
  bool get feePaid => data['feePaid'] == true;
  bool get contactsShared => data['contactsShared'] == true;
  DateTime? get createdAt => (data['createdAt'] as Timestamp?)?.toDate();
}

class AppConfig {
  AppConfig(this.data);
  final Map<String, dynamic> data;
  DateTime? get freeUntil => (data['freeUntil'] as Timestamp?)?.toDate();
  int get connectFeeInr => (data['connectFeeInr'] as num?)?.toInt() ?? 100;
  String get supportWhatsApp => data['supportWhatsApp'] as String? ?? '';
  bool get feeNow => freeUntil != null && DateTime.now().isAfter(freeUntil!);
}

/// Filters on the browse screen. Applied on the phone after loading,
/// which is fine for a few thousand profiles.
class BrowseFilters {
  int? ageFrom;
  int? ageTo;
  String city = '';
  String community = '';
  String maritalStatus = '';
  String education = '';

  bool get isEmpty =>
      ageFrom == null && ageTo == null && city.isEmpty && community.isEmpty && maritalStatus.isEmpty && education.isEmpty;

  bool matches(Profile p) {
    final a = p.age;
    if (ageFrom != null && (a == null || a < ageFrom!)) return false;
    if (ageTo != null && (a == null || a > ageTo!)) return false;
    bool has(String field, String q) => q.isEmpty || field.toLowerCase().contains(q.trim().toLowerCase());
    if (!has(p.city, city) && !has(p.district, city)) return false;
    if (!has(p.community, community) && !has(p.sect, community)) return false;
    if (maritalStatus.isNotEmpty && p.maritalStatus != maritalStatus) return false;
    if (!has(p.education, education)) return false;
    return true;
  }
}
