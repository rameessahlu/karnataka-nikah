import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../brand.dart';
import '../data/api.dart';
import '../data/models.dart';

enum SessionState { loading, signedOut, noAccount, needsPassword, needsTerms, ready }

/// Who is logged in, and what they still have to do before using the app.
class Session extends ChangeNotifier {
  Session() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen(_onUser);
  }

  late final StreamSubscription<User?> _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;
  StreamSubscription<AppConfig>? _configSub;

  User? user;
  bool isAdmin = false;
  Map<String, dynamic>? userDoc;
  Profile? myProfile;
  SessionState state = SessionState.loading;

  String get uid => user?.uid ?? '';
  bool get isMember => userDoc != null;
  List<String> get blocked => List<String>.from(userDoc?['blockedProfileIds'] as List? ?? const []);
  String get oppositeGender => myProfile?.gender == 'male' ? 'female' : 'male';

  Future<void> _onUser(User? u) async {
    await _userSub?.cancel();
    await _configSub?.cancel();
    _userSub = null;
    _configSub = null;
    user = u;
    userDoc = null;
    myProfile = null;
    isAdmin = false;
    if (u == null) {
      state = SessionState.signedOut;
      notifyListeners();
      return;
    }
    state = SessionState.loading;
    notifyListeners();
    _configSub = Api.config().listen((c) => Brand.i.supportOverride = c.supportWhatsApp, onError: (_) {});
    try {
      final admin = await Api.db.doc('admins/${u.uid}').get();
      isAdmin = admin.exists;
    } catch (_) {
      isAdmin = false;
    }
    _userSub = Api.db.doc('users/${u.uid}').snapshots().listen((d) async {
      userDoc = d.exists ? d.data() : null;
      final pid = userDoc?['profileId'] as String?;
      if (pid != null && myProfile?.id != pid) myProfile = await Api.profile(pid);
      _updateState();
    }, onError: (_) {
      userDoc = null;
      _updateState();
    });
  }

  void _updateState() {
    if (user == null) {
      state = SessionState.signedOut;
    } else if (userDoc == null) {
      state = isAdmin ? SessionState.ready : SessionState.noAccount;
    } else if (userDoc!['mustChangePassword'] == true) {
      state = SessionState.needsPassword;
    } else if (userDoc!['termsAcceptedAt'] == null) {
      state = SessionState.needsTerms;
    } else {
      state = SessionState.ready;
    }
    notifyListeners();
  }

  Future<void> refreshMyProfile() async {
    final pid = userDoc?['profileId'] as String?;
    if (pid != null) {
      myProfile = await Api.profile(pid);
      notifyListeners();
    }
  }

  /// Throws FirebaseAuthException on a wrong password.
  Future<void> logIn(String username, String password) =>
      FirebaseAuth.instance.signInWithEmailAndPassword(email: usernameToEmail(username), password: password);

  Future<void> logOut() => FirebaseAuth.instance.signOut();

  Future<void> setOwnPassword(String password) async {
    await user!.updatePassword(password);
    if (userDoc != null && userDoc!['mustChangePassword'] == true) {
      await Api.db.doc('users/$uid').update({'mustChangePassword': false});
    }
  }

  Future<void> acceptTerms() => Api.db.doc('users/$uid').update({'termsAcceptedAt': FieldValue.serverTimestamp()});

  Future<void> deleteMyAccount() async {
    await Api.call('deleteMyAccount');
    await logOut();
  }

  @override
  void dispose() {
    _authSub.cancel();
    _userSub?.cancel();
    _configSub?.cancel();
    super.dispose();
  }
}
