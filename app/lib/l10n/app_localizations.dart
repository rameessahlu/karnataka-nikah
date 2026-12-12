import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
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
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @urdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get urdu;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @notConfigured.
  ///
  /// In en, this message translates to:
  /// **'The app is not connected to Firebase yet. See app/README.md.'**
  String get notConfigured;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please check your internet and try again.'**
  String get errGeneric;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only families checked by our Rishta Coordinator can log in.'**
  String get loginSubtitle;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginButton;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password.'**
  String get loginFailed;

  /// No description provided for @loginDisabled.
  ///
  /// In en, this message translates to:
  /// **'This login is switched off. Please message us on WhatsApp.'**
  String get loginDisabled;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password? Message us on WhatsApp'**
  String get forgotPassword;

  /// No description provided for @notMemberYet.
  ///
  /// In en, this message translates to:
  /// **'Not a member yet? Send your details on WhatsApp'**
  String get notMemberYet;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'This login has no profile. Please message us on WhatsApp.'**
  String get noAccount;

  /// No description provided for @setPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your own password'**
  String get setPasswordTitle;

  /// No description provided for @setPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'For safety, choose a new password that only your family knows.'**
  String get setPasswordBody;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'New password again'**
  String get confirmPassword;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get passwordTooShort;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The two passwords are not the same.'**
  String get passwordsDontMatch;

  /// No description provided for @loginAgain.
  ///
  /// In en, this message translates to:
  /// **'Please log out and log in again, then set your password.'**
  String get loginAgain;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get termsTitle;

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'• Every family here was checked by our Rishta Coordinator by phone.\n• Photos and phone numbers are never shown in the app.\n• Be respectful. Never ask anyone for money.\n• Report anything that feels wrong.'**
  String get termsBody;

  /// No description provided for @termsAge.
  ///
  /// In en, this message translates to:
  /// **'I am 18 or older, and I use this app to find a nikah match for myself or my family.'**
  String get termsAge;

  /// No description provided for @termsAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree to the terms and the privacy policy.'**
  String get termsAgree;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get terms;

  /// No description provided for @tabBrowse.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get tabBrowse;

  /// No description provided for @tabInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get tabInterests;

  /// No description provided for @tabAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get tabAccount;

  /// No description provided for @tabCoordinator.
  ///
  /// In en, this message translates to:
  /// **'Rishta Coordinator'**
  String get tabCoordinator;

  /// No description provided for @browseEmpty.
  ///
  /// In en, this message translates to:
  /// **'No profiles match. Try fewer filters.'**
  String get browseEmpty;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearFilters;

  /// No description provided for @ageFrom.
  ///
  /// In en, this message translates to:
  /// **'Age from'**
  String get ageFrom;

  /// No description provided for @ageTo.
  ///
  /// In en, this message translates to:
  /// **'Age to'**
  String get ageTo;

  /// No description provided for @maritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Marital status'**
  String get maritalStatus;

  /// No description provided for @educationContains.
  ///
  /// In en, this message translates to:
  /// **'Education has'**
  String get educationContains;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get loadMore;

  /// No description provided for @yearsOld.
  ///
  /// In en, this message translates to:
  /// **'{age} years'**
  String yearsOld(int age);

  /// No description provided for @fieldCode.
  ///
  /// In en, this message translates to:
  /// **'Profile code'**
  String get fieldCode;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get fieldGender;

  /// No description provided for @fieldAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get fieldAge;

  /// No description provided for @fieldDob.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get fieldDob;

  /// No description provided for @fieldHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get fieldHeight;

  /// No description provided for @fieldMaritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Marital status'**
  String get fieldMaritalStatus;

  /// No description provided for @fieldSect.
  ///
  /// In en, this message translates to:
  /// **'Sect'**
  String get fieldSect;

  /// No description provided for @fieldCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get fieldCommunity;

  /// No description provided for @fieldMotherTongue.
  ///
  /// In en, this message translates to:
  /// **'Mother tongue'**
  String get fieldMotherTongue;

  /// No description provided for @fieldEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get fieldEducation;

  /// No description provided for @fieldOccupation.
  ///
  /// In en, this message translates to:
  /// **'Job or business'**
  String get fieldOccupation;

  /// No description provided for @fieldIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get fieldIncome;

  /// No description provided for @fieldCity.
  ///
  /// In en, this message translates to:
  /// **'City or town'**
  String get fieldCity;

  /// No description provided for @fieldDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get fieldDistrict;

  /// No description provided for @fieldFamily.
  ///
  /// In en, this message translates to:
  /// **'Family details'**
  String get fieldFamily;

  /// No description provided for @fieldReligious.
  ///
  /// In en, this message translates to:
  /// **'Deen and practice'**
  String get fieldReligious;

  /// No description provided for @fieldAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get fieldAbout;

  /// No description provided for @fieldPartner.
  ///
  /// In en, this message translates to:
  /// **'Looking for'**
  String get fieldPartner;

  /// No description provided for @heightCm.
  ///
  /// In en, this message translates to:
  /// **'{cm} cm'**
  String heightCm(int cm);

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @neverMarried.
  ///
  /// In en, this message translates to:
  /// **'Never married'**
  String get neverMarried;

  /// No description provided for @divorced.
  ///
  /// In en, this message translates to:
  /// **'Divorced'**
  String get divorced;

  /// No description provided for @widowed.
  ///
  /// In en, this message translates to:
  /// **'Widowed'**
  String get widowed;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusEngaged.
  ///
  /// In en, this message translates to:
  /// **'Engaged'**
  String get statusEngaged;

  /// No description provided for @statusOnHold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get statusOnHold;

  /// No description provided for @statusMarried.
  ///
  /// In en, this message translates to:
  /// **'Married'**
  String get statusMarried;

  /// No description provided for @statusRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get statusRemoved;

  /// No description provided for @verifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Checked by our Rishta Coordinator'**
  String get verifiedBadge;

  /// No description provided for @noPhotosNote.
  ///
  /// In en, this message translates to:
  /// **'Photos and phone numbers are not shown in the app. If both families agree, our Rishta Coordinator shares them on WhatsApp.'**
  String get noPhotosNote;

  /// No description provided for @sendInterest.
  ///
  /// In en, this message translates to:
  /// **'Send interest'**
  String get sendInterest;

  /// No description provided for @interestSent.
  ///
  /// In en, this message translates to:
  /// **'Interest sent'**
  String get interestSent;

  /// No description provided for @interestSentLeft.
  ///
  /// In en, this message translates to:
  /// **'Interest sent. You can send {left} more today.'**
  String interestSentLeft(int left);

  /// No description provided for @interestAlreadySent.
  ///
  /// In en, this message translates to:
  /// **'You already sent interest'**
  String get interestAlreadySent;

  /// No description provided for @interestConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Send interest?'**
  String get interestConfirmTitle;

  /// No description provided for @interestConfirmFree.
  ///
  /// In en, this message translates to:
  /// **'It is free. If they accept, our Rishta Coordinator will contact both families on WhatsApp.'**
  String get interestConfirmFree;

  /// No description provided for @interestConfirmFee.
  ///
  /// In en, this message translates to:
  /// **'If they accept, you pay ₹{fee} by UPI before our Rishta Coordinator shares contacts. If they don\'t, you pay nothing.'**
  String interestConfirmFee(int fee);

  /// No description provided for @errDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You can send 5 interests a day. Please try again tomorrow.'**
  String get errDailyLimit;

  /// No description provided for @errAlreadySent.
  ///
  /// In en, this message translates to:
  /// **'You already sent interest to this family.'**
  String get errAlreadySent;

  /// No description provided for @errNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This profile is not available right now.'**
  String get errNotAvailable;

  /// No description provided for @errTheySentYou.
  ///
  /// In en, this message translates to:
  /// **'This family already sent you an interest. Please answer it in the Interests tab.'**
  String get errTheySentYou;

  /// No description provided for @errYourProfileNotActive.
  ///
  /// In en, this message translates to:
  /// **'Your profile is paused, so you can\'t send interest. Please message us.'**
  String get errYourProfileNotActive;

  /// No description provided for @interestsReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get interestsReceived;

  /// No description provided for @interestsSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get interestsSent;

  /// No description provided for @noInterestsReceived.
  ///
  /// In en, this message translates to:
  /// **'No interests yet.'**
  String get noInterestsReceived;

  /// No description provided for @noInterestsSent.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t sent any interest yet.'**
  String get noInterestsSent;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @acceptConfirm.
  ///
  /// In en, this message translates to:
  /// **'Accept this interest? Our Rishta Coordinator will share both families\' phone numbers on WhatsApp.'**
  String get acceptConfirm;

  /// No description provided for @declineConfirm.
  ///
  /// In en, this message translates to:
  /// **'Decline politely? The other family will only see \"Not available\".'**
  String get declineConfirm;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for reply'**
  String get statusWaiting;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// No description provided for @statusNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get statusNotAvailable;

  /// No description provided for @statusDeclinedByYou.
  ///
  /// In en, this message translates to:
  /// **'You declined'**
  String get statusDeclinedByYou;

  /// No description provided for @acceptedNextStep.
  ///
  /// In en, this message translates to:
  /// **'Our Rishta Coordinator will contact both families on WhatsApp.'**
  String get acceptedNextStep;

  /// No description provided for @feeDue.
  ///
  /// In en, this message translates to:
  /// **'₹{fee} to pay by UPI when our Rishta Coordinator asks.'**
  String feeDue(int fee);

  /// No description provided for @feeNotDue.
  ///
  /// In en, this message translates to:
  /// **'No fee for this one.'**
  String get feeNotDue;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get withdraw;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get viewProfile;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report profile'**
  String get report;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get reportTitle;

  /// No description provided for @reasonFake.
  ///
  /// In en, this message translates to:
  /// **'Fake or wrong details'**
  String get reasonFake;

  /// No description provided for @reasonMoney.
  ///
  /// In en, this message translates to:
  /// **'Asked for money'**
  String get reasonMoney;

  /// No description provided for @reasonRude.
  ///
  /// In en, this message translates to:
  /// **'Rude or bad behaviour'**
  String get reasonRude;

  /// No description provided for @reasonMarried.
  ///
  /// In en, this message translates to:
  /// **'Already married or engaged'**
  String get reasonMarried;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reasonOther;

  /// No description provided for @reportDetails.
  ///
  /// In en, this message translates to:
  /// **'More details (optional)'**
  String get reportDetails;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Our Rishta Coordinator will look into it.'**
  String get reportSent;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @blockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Block this profile? You won\'t see it, and they can\'t send you interest.'**
  String get blockConfirm;

  /// No description provided for @blockedProfiles.
  ///
  /// In en, this message translates to:
  /// **'Blocked profiles'**
  String get blockedProfiles;

  /// No description provided for @noBlocked.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone.'**
  String get noBlocked;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @myProfileHidden.
  ///
  /// In en, this message translates to:
  /// **'Your profile is \"{status}\" and hidden from other families.'**
  String myProfileHidden(String status);

  /// No description provided for @editViaWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'To change anything, message us on WhatsApp.'**
  String get editViaWhatsApp;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Message us on WhatsApp'**
  String get contactUs;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccount;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes your profile, your interests and your login for ever. It cannot be undone.'**
  String get deleteConfirmBody;

  /// No description provided for @deleteTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm'**
  String get deleteTypeHint;

  /// No description provided for @deleteDone.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get deleteDone;

  /// No description provided for @pricingFree.
  ///
  /// In en, this message translates to:
  /// **'Free until {date}. After that, ₹{fee} only when a family accepts your interest.'**
  String pricingFree(String date, int fee);

  /// No description provided for @pricingFee.
  ///
  /// In en, this message translates to:
  /// **'Joining and looking are free. You pay ₹{fee} only when a family accepts your interest.'**
  String pricingFee(int fee);

  /// No description provided for @adminProfiles.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get adminProfiles;

  /// No description provided for @adminAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get adminAccepted;

  /// No description provided for @adminReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get adminReports;

  /// No description provided for @adminSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get adminSettings;

  /// No description provided for @addProfile.
  ///
  /// In en, this message translates to:
  /// **'Add profile'**
  String get addProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by code, name or city'**
  String get searchHint;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @verifiedCheck.
  ///
  /// In en, this message translates to:
  /// **'I checked this family by phone and saw one ID'**
  String get verifiedCheck;

  /// No description provided for @privateSection.
  ///
  /// In en, this message translates to:
  /// **'Private (only the Rishta Coordinator sees this)'**
  String get privateSection;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone (WhatsApp)'**
  String get phone;

  /// No description provided for @guardianName.
  ///
  /// In en, this message translates to:
  /// **'Parent or guardian name'**
  String get guardianName;

  /// No description provided for @guardianRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get guardianRelation;

  /// No description provided for @guardianPhone.
  ///
  /// In en, this message translates to:
  /// **'Parent or guardian phone'**
  String get guardianPhone;

  /// No description provided for @idCheckNote.
  ///
  /// In en, this message translates to:
  /// **'ID check note (never type the ID number)'**
  String get idCheckNote;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'4 to 20 small letters or numbers, no spaces'**
  String get usernameHint;

  /// No description provided for @loginCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Login created'**
  String get loginCreatedTitle;

  /// No description provided for @loginMessage.
  ///
  /// In en, this message translates to:
  /// **'Assalamu alaikum. Your {app} login:\nUsername: {username}\nPassword: {password}\nPlease set your own password when you first log in. Never share it.'**
  String loginMessage(String app, String username, String password);

  /// No description provided for @sendOnWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get sendOnWhatsApp;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @resetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Make a new first password for this family?'**
  String get resetConfirm;

  /// No description provided for @changeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get changeStatus;

  /// No description provided for @statusNote.
  ///
  /// In en, this message translates to:
  /// **'Note (why)'**
  String get statusNote;

  /// No description provided for @statusHelp.
  ///
  /// In en, this message translates to:
  /// **'Engaged or On hold hide the profile. Married or Removed also switch off the login.'**
  String get statusHelp;

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete for ever'**
  String get deleteForever;

  /// No description provided for @deleteForeverConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this profile and its login for ever? Only do this if the family asked, or for a scammer.'**
  String get deleteForeverConfirm;

  /// No description provided for @contactsShared.
  ///
  /// In en, this message translates to:
  /// **'Contacts shared'**
  String get contactsShared;

  /// No description provided for @feePaid.
  ///
  /// In en, this message translates to:
  /// **'Fee paid'**
  String get feePaid;

  /// No description provided for @noFee.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get noFee;

  /// No description provided for @noAccepted.
  ///
  /// In en, this message translates to:
  /// **'No accepted interests to handle.'**
  String get noAccepted;

  /// No description provided for @showHandled.
  ///
  /// In en, this message translates to:
  /// **'Show handled'**
  String get showHandled;

  /// No description provided for @noReports.
  ///
  /// In en, this message translates to:
  /// **'No open reports.'**
  String get noReports;

  /// No description provided for @markHandled.
  ///
  /// In en, this message translates to:
  /// **'Mark handled'**
  String get markHandled;

  /// No description provided for @freeUntil.
  ///
  /// In en, this message translates to:
  /// **'Free until'**
  String get freeUntil;

  /// No description provided for @connectFee.
  ///
  /// In en, this message translates to:
  /// **'Fee per accepted interest (₹)'**
  String get connectFee;

  /// No description provided for @supportNumber.
  ///
  /// In en, this message translates to:
  /// **'Support WhatsApp number (with 91)'**
  String get supportNumber;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get pickDate;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @reportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported profile'**
  String get reportedBy;

  /// No description provided for @waitingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting for a reply'**
  String waitingCount(int count);
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return LEn();
    case 'ur':
      return LUr();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
