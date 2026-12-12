// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LEn extends L {
  LEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get urdu => 'اردو';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get send => 'Send';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get apply => 'Apply';

  @override
  String get any => 'Any';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get continueButton => 'Continue';

  @override
  String get notConfigured =>
      'The app is not connected to Firebase yet. See app/README.md.';

  @override
  String get errGeneric =>
      'Something went wrong. Please check your internet and try again.';

  @override
  String get loginTitle => 'Log in';

  @override
  String get loginSubtitle =>
      'Only families checked by our Rishta Coordinator can log in.';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get loginButton => 'Log in';

  @override
  String get loginFailed => 'Wrong username or password.';

  @override
  String get loginDisabled =>
      'This login is switched off. Please message us on WhatsApp.';

  @override
  String get forgotPassword => 'Forgot your password? Message us on WhatsApp';

  @override
  String get notMemberYet => 'Not a member yet? Send your details on WhatsApp';

  @override
  String get noAccount =>
      'This login has no profile. Please message us on WhatsApp.';

  @override
  String get setPasswordTitle => 'Set your own password';

  @override
  String get setPasswordBody =>
      'For safety, choose a new password that only your family knows.';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'New password again';

  @override
  String get passwordTooShort => 'Use at least 8 characters.';

  @override
  String get passwordsDontMatch => 'The two passwords are not the same.';

  @override
  String get loginAgain =>
      'Please log out and log in again, then set your password.';

  @override
  String get termsTitle => 'Before you start';

  @override
  String get termsBody =>
      '• Every family here was checked by our Rishta Coordinator by phone.\n• Photos and phone numbers are never shown in the app.\n• Be respectful. Never ask anyone for money.\n• Report anything that feels wrong.';

  @override
  String get termsAge =>
      'I am 18 or older, and I use this app to find a nikah match for myself or my family.';

  @override
  String get termsAgree => 'I agree to the terms and the privacy policy.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get terms => 'Terms';

  @override
  String get tabBrowse => 'Profiles';

  @override
  String get tabInterests => 'Interests';

  @override
  String get tabAccount => 'My account';

  @override
  String get tabCoordinator => 'Rishta Coordinator';

  @override
  String get browseEmpty => 'No profiles match. Try fewer filters.';

  @override
  String get filters => 'Filters';

  @override
  String get clearFilters => 'Clear';

  @override
  String get ageFrom => 'Age from';

  @override
  String get ageTo => 'Age to';

  @override
  String get maritalStatus => 'Marital status';

  @override
  String get educationContains => 'Education has';

  @override
  String get loadMore => 'Show more';

  @override
  String yearsOld(int age) {
    return '$age years';
  }

  @override
  String get fieldCode => 'Profile code';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldGender => 'Gender';

  @override
  String get fieldAge => 'Age';

  @override
  String get fieldDob => 'Date of birth';

  @override
  String get fieldHeight => 'Height';

  @override
  String get fieldMaritalStatus => 'Marital status';

  @override
  String get fieldSect => 'Sect';

  @override
  String get fieldCommunity => 'Community';

  @override
  String get fieldMotherTongue => 'Mother tongue';

  @override
  String get fieldEducation => 'Education';

  @override
  String get fieldOccupation => 'Job or business';

  @override
  String get fieldIncome => 'Income';

  @override
  String get fieldCity => 'City or town';

  @override
  String get fieldDistrict => 'District';

  @override
  String get fieldFamily => 'Family details';

  @override
  String get fieldReligious => 'Deen and practice';

  @override
  String get fieldAbout => 'About';

  @override
  String get fieldPartner => 'Looking for';

  @override
  String heightCm(int cm) {
    return '$cm cm';
  }

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get neverMarried => 'Never married';

  @override
  String get divorced => 'Divorced';

  @override
  String get widowed => 'Widowed';

  @override
  String get statusActive => 'Active';

  @override
  String get statusEngaged => 'Engaged';

  @override
  String get statusOnHold => 'On hold';

  @override
  String get statusMarried => 'Married';

  @override
  String get statusRemoved => 'Removed';

  @override
  String get verifiedBadge => 'Checked by our Rishta Coordinator';

  @override
  String get noPhotosNote =>
      'Photos and phone numbers are not shown in the app. If both families agree, our Rishta Coordinator shares them on WhatsApp.';

  @override
  String get sendInterest => 'Send interest';

  @override
  String get interestSent => 'Interest sent';

  @override
  String interestSentLeft(int left) {
    return 'Interest sent. You can send $left more today.';
  }

  @override
  String get interestAlreadySent => 'You already sent interest';

  @override
  String get interestConfirmTitle => 'Send interest?';

  @override
  String get interestConfirmFree =>
      'It is free. If they accept, our Rishta Coordinator will contact both families on WhatsApp.';

  @override
  String interestConfirmFee(int fee) {
    return 'If they accept, you pay ₹$fee by UPI before our Rishta Coordinator shares contacts. If they don\'t, you pay nothing.';
  }

  @override
  String get errDailyLimit =>
      'You can send 5 interests a day. Please try again tomorrow.';

  @override
  String get errAlreadySent => 'You already sent interest to this family.';

  @override
  String get errNotAvailable => 'This profile is not available right now.';

  @override
  String get errTheySentYou =>
      'This family already sent you an interest. Please answer it in the Interests tab.';

  @override
  String get errYourProfileNotActive =>
      'Your profile is paused, so you can\'t send interest. Please message us.';

  @override
  String get interestsReceived => 'Received';

  @override
  String get interestsSent => 'Sent';

  @override
  String get noInterestsReceived => 'No interests yet.';

  @override
  String get noInterestsSent => 'You haven\'t sent any interest yet.';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get acceptConfirm =>
      'Accept this interest? Our Rishta Coordinator will share both families\' phone numbers on WhatsApp.';

  @override
  String get declineConfirm =>
      'Decline politely? The other family will only see \"Not available\".';

  @override
  String get statusWaiting => 'Waiting for reply';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusNotAvailable => 'Not available';

  @override
  String get statusDeclinedByYou => 'You declined';

  @override
  String get acceptedNextStep =>
      'Our Rishta Coordinator will contact both families on WhatsApp.';

  @override
  String feeDue(int fee) {
    return '₹$fee to pay by UPI when our Rishta Coordinator asks.';
  }

  @override
  String get feeNotDue => 'No fee for this one.';

  @override
  String get withdraw => 'Take back';

  @override
  String get viewProfile => 'View profile';

  @override
  String get report => 'Report profile';

  @override
  String get reportTitle => 'What is wrong?';

  @override
  String get reasonFake => 'Fake or wrong details';

  @override
  String get reasonMoney => 'Asked for money';

  @override
  String get reasonRude => 'Rude or bad behaviour';

  @override
  String get reasonMarried => 'Already married or engaged';

  @override
  String get reasonOther => 'Something else';

  @override
  String get reportDetails => 'More details (optional)';

  @override
  String get reportSent =>
      'Thank you. Our Rishta Coordinator will look into it.';

  @override
  String get block => 'Block';

  @override
  String get unblock => 'Unblock';

  @override
  String get blockConfirm =>
      'Block this profile? You won\'t see it, and they can\'t send you interest.';

  @override
  String get blockedProfiles => 'Blocked profiles';

  @override
  String get noBlocked => 'You haven\'t blocked anyone.';

  @override
  String get myProfile => 'My profile';

  @override
  String myProfileHidden(String status) {
    return 'Your profile is \"$status\" and hidden from other families.';
  }

  @override
  String get editViaWhatsApp => 'To change anything, message us on WhatsApp.';

  @override
  String get changePassword => 'Change password';

  @override
  String get contactUs => 'Message us on WhatsApp';

  @override
  String get logout => 'Log out';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteConfirmBody =>
      'This removes your profile, your interests and your login for ever. It cannot be undone.';

  @override
  String get deleteTypeHint => 'Type DELETE to confirm';

  @override
  String get deleteDone => 'Your account has been deleted.';

  @override
  String pricingFree(String date, int fee) {
    return 'Free until $date. After that, ₹$fee only when a family accepts your interest.';
  }

  @override
  String pricingFee(int fee) {
    return 'Joining and looking are free. You pay ₹$fee only when a family accepts your interest.';
  }

  @override
  String get adminProfiles => 'Profiles';

  @override
  String get adminAccepted => 'Accepted';

  @override
  String get adminReports => 'Reports';

  @override
  String get adminSettings => 'Settings';

  @override
  String get addProfile => 'Add profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get searchHint => 'Search by code, name or city';

  @override
  String get requiredField => 'Required';

  @override
  String get verifiedCheck => 'I checked this family by phone and saw one ID';

  @override
  String get privateSection =>
      'Private (only the Rishta Coordinator sees this)';

  @override
  String get phone => 'Phone (WhatsApp)';

  @override
  String get guardianName => 'Parent or guardian name';

  @override
  String get guardianRelation => 'Relation';

  @override
  String get guardianPhone => 'Parent or guardian phone';

  @override
  String get idCheckNote => 'ID check note (never type the ID number)';

  @override
  String get notes => 'Notes';

  @override
  String get usernameHint => '4 to 20 small letters or numbers, no spaces';

  @override
  String get loginCreatedTitle => 'Login created';

  @override
  String loginMessage(String app, String username, String password) {
    return 'Assalamu alaikum. Your $app login:\nUsername: $username\nPassword: $password\nPlease set your own password when you first log in. Never share it.';
  }

  @override
  String get sendOnWhatsApp => 'Send on WhatsApp';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get resetConfirm => 'Make a new first password for this family?';

  @override
  String get changeStatus => 'Change status';

  @override
  String get statusNote => 'Note (why)';

  @override
  String get statusHelp =>
      'Engaged or On hold hide the profile. Married or Removed also switch off the login.';

  @override
  String get deleteForever => 'Delete for ever';

  @override
  String get deleteForeverConfirm =>
      'Delete this profile and its login for ever? Only do this if the family asked, or for a scammer.';

  @override
  String get contactsShared => 'Contacts shared';

  @override
  String get feePaid => 'Fee paid';

  @override
  String get noFee => 'Free';

  @override
  String get noAccepted => 'No accepted interests to handle.';

  @override
  String get showHandled => 'Show handled';

  @override
  String get noReports => 'No open reports.';

  @override
  String get markHandled => 'Mark handled';

  @override
  String get freeUntil => 'Free until';

  @override
  String get connectFee => 'Fee per accepted interest (₹)';

  @override
  String get supportNumber => 'Support WhatsApp number (with 91)';

  @override
  String get pickDate => 'Pick date';

  @override
  String get notSet => 'Not set';

  @override
  String get reportedBy => 'Reported profile';

  @override
  String waitingCount(int count) {
    return '$count waiting for a reply';
  }
}
