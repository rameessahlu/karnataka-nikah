// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class LUr extends L {
  LUr([String locale = 'ur']) : super(locale);

  @override
  String get language => 'زبان';

  @override
  String get english => 'English';

  @override
  String get urdu => 'اردو';

  @override
  String get loading => 'لوڈ ہو رہا ہے…';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get cancel => 'رہنے دیں';

  @override
  String get send => 'بھیجیں';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get saved => 'محفوظ ہو گیا';

  @override
  String get apply => 'لاگو کریں';

  @override
  String get any => 'کوئی بھی';

  @override
  String get copy => 'کاپی کریں';

  @override
  String get copied => 'کاپی ہو گیا';

  @override
  String get continueButton => 'آگے بڑھیں';

  @override
  String get notConfigured =>
      'ایپ ابھی Firebase سے نہیں جڑی۔ app/README.md دیکھیں۔';

  @override
  String get errGeneric => 'کچھ غلط ہو گیا۔ انٹرنیٹ دیکھ کر دوبارہ کوشش کریں۔';

  @override
  String get loginTitle => 'لاگ اِن';

  @override
  String get loginSubtitle =>
      'صرف وہی خاندان لاگ اِن کر سکتے ہیں جن کی جانچ ہماری رشتہ کوآرڈینیٹر نے کی ہے۔';

  @override
  String get username => 'یوزر نیم';

  @override
  String get password => 'پاس ورڈ';

  @override
  String get loginButton => 'لاگ اِن کریں';

  @override
  String get loginFailed => 'یوزر نیم یا پاس ورڈ غلط ہے۔';

  @override
  String get loginDisabled =>
      'یہ لاگ اِن بند ہے۔ ہمیں واٹس ایپ پر پیغام بھیجیں۔';

  @override
  String get forgotPassword =>
      'پاس ورڈ بھول گئے؟ ہمیں واٹس ایپ پر پیغام بھیجیں';

  @override
  String get notMemberYet => 'ابھی ممبر نہیں؟ اپنی تفصیل واٹس ایپ پر بھیجیں';

  @override
  String get noAccount =>
      'اس لاگ اِن کا کوئی پروفائل نہیں۔ ہمیں واٹس ایپ پر پیغام بھیجیں۔';

  @override
  String get setPasswordTitle => 'اپنا پاس ورڈ بنائیں';

  @override
  String get setPasswordBody =>
      'حفاظت کے لیے نیا پاس ورڈ چنیں جو صرف آپ کا خاندان جانتا ہو۔';

  @override
  String get newPassword => 'نیا پاس ورڈ';

  @override
  String get confirmPassword => 'نیا پاس ورڈ دوبارہ';

  @override
  String get passwordTooShort => 'کم از کم 8 حروف رکھیں۔';

  @override
  String get passwordsDontMatch => 'دونوں پاس ورڈ ایک جیسے نہیں ہیں۔';

  @override
  String get loginAgain =>
      'لاگ آؤٹ کر کے دوبارہ لاگ اِن کریں، پھر پاس ورڈ بنائیں۔';

  @override
  String get termsTitle => 'شروع کرنے سے پہلے';

  @override
  String get termsBody =>
      '• یہاں ہر خاندان کی جانچ ہماری رشتہ کوآرڈینیٹر نے فون پر کی ہے۔\n• تصویریں اور فون نمبر ایپ میں کبھی نہیں دکھائے جاتے۔\n• ادب سے بات کریں۔ کسی سے کبھی پیسے نہ مانگیں۔\n• کچھ غلط لگے تو رپورٹ کریں۔';

  @override
  String get termsAge =>
      'میری عمر 18 سال یا اس سے زیادہ ہے، اور میں یہ ایپ اپنے یا اپنے گھر والوں کے نکاح کے رشتے کے لیے استعمال کرتا/کرتی ہوں۔';

  @override
  String get termsAgree => 'میں شرائط اور پرائیویسی پالیسی سے متفق ہوں۔';

  @override
  String get privacyPolicy => 'پرائیویسی پالیسی';

  @override
  String get terms => 'شرائط';

  @override
  String get tabBrowse => 'رشتے';

  @override
  String get tabInterests => 'دلچسپی';

  @override
  String get tabAccount => 'میرا اکاؤنٹ';

  @override
  String get tabCoordinator => 'رشتہ کوآرڈینیٹر';

  @override
  String get browseEmpty => 'کوئی پروفائل نہیں ملا۔ کم فلٹر لگا کر دیکھیں۔';

  @override
  String get filters => 'فلٹر';

  @override
  String get clearFilters => 'صاف کریں';

  @override
  String get ageFrom => 'عمر سے';

  @override
  String get ageTo => 'عمر تک';

  @override
  String get maritalStatus => 'ازدواجی حیثیت';

  @override
  String get educationContains => 'تعلیم میں';

  @override
  String get loadMore => 'اور دکھائیں';

  @override
  String yearsOld(int age) {
    return '$age سال';
  }

  @override
  String get fieldCode => 'پروفائل کوڈ';

  @override
  String get fieldName => 'نام';

  @override
  String get fieldGender => 'جنس';

  @override
  String get fieldAge => 'عمر';

  @override
  String get fieldDob => 'تاریخ پیدائش';

  @override
  String get fieldHeight => 'قد';

  @override
  String get fieldMaritalStatus => 'ازدواجی حیثیت';

  @override
  String get fieldSect => 'مسلک';

  @override
  String get fieldCommunity => 'برادری';

  @override
  String get fieldMotherTongue => 'مادری زبان';

  @override
  String get fieldEducation => 'تعلیم';

  @override
  String get fieldOccupation => 'نوکری یا کاروبار';

  @override
  String get fieldIncome => 'آمدنی';

  @override
  String get fieldCity => 'شہر یا قصبہ';

  @override
  String get fieldDistrict => 'ضلع';

  @override
  String get fieldFamily => 'خاندان کی تفصیل';

  @override
  String get fieldReligious => 'دین داری';

  @override
  String get fieldAbout => 'تعارف';

  @override
  String get fieldPartner => 'کیسا رشتہ چاہیے';

  @override
  String heightCm(int cm) {
    return '$cm سینٹی میٹر';
  }

  @override
  String get male => 'لڑکا';

  @override
  String get female => 'لڑکی';

  @override
  String get neverMarried => 'غیر شادی شدہ';

  @override
  String get divorced => 'طلاق یافتہ';

  @override
  String get widowed => 'بیوہ / رنڈوا';

  @override
  String get statusActive => 'فعال';

  @override
  String get statusEngaged => 'منگنی ہو گئی';

  @override
  String get statusOnHold => 'رکا ہوا';

  @override
  String get statusMarried => 'نکاح ہو گیا';

  @override
  String get statusRemoved => 'ہٹا دیا گیا';

  @override
  String get verifiedBadge => 'ہماری رشتہ کوآرڈینیٹر سے تصدیق شدہ';

  @override
  String get noPhotosNote =>
      'تصویریں اور فون نمبر ایپ میں نہیں دکھائے جاتے۔ دونوں خاندان راضی ہوں تو ہماری رشتہ کوآرڈینیٹر واٹس ایپ پر بھیج دیتی ہیں۔';

  @override
  String get sendInterest => 'دلچسپی بھیجیں';

  @override
  String get interestSent => 'دلچسپی بھیج دی گئی';

  @override
  String interestSentLeft(int left) {
    return 'دلچسپی بھیج دی گئی۔ آج آپ $left اور بھیج سکتے ہیں۔';
  }

  @override
  String get interestAlreadySent => 'آپ دلچسپی بھیج چکے ہیں';

  @override
  String get interestConfirmTitle => 'دلچسپی بھیجیں؟';

  @override
  String get interestConfirmFree =>
      'یہ مفت ہے۔ اگر وہ قبول کریں تو ہماری رشتہ کوآرڈینیٹر دونوں خاندانوں سے واٹس ایپ پر رابطہ کریں گی۔';

  @override
  String interestConfirmFee(int fee) {
    return 'اگر وہ قبول کریں تو رابطہ دینے سے پہلے آپ UPI سے ₹$fee ادا کریں گے۔ اگر قبول نہ کریں تو کچھ نہیں دینا۔';
  }

  @override
  String get errDailyLimit =>
      'آپ ایک دن میں 5 دلچسپیاں بھیج سکتے ہیں۔ کل دوبارہ کوشش کریں۔';

  @override
  String get errAlreadySent => 'آپ اس خاندان کو پہلے ہی دلچسپی بھیج چکے ہیں۔';

  @override
  String get errNotAvailable => 'یہ پروفائل ابھی دستیاب نہیں۔';

  @override
  String get errTheySentYou =>
      'اس خاندان نے آپ کو پہلے ہی دلچسپی بھیجی ہے۔ دلچسپی والے حصے میں جواب دیں۔';

  @override
  String get errYourProfileNotActive =>
      'آپ کا پروفائل رکا ہوا ہے، اس لیے آپ دلچسپی نہیں بھیج سکتے۔ ہمیں پیغام بھیجیں۔';

  @override
  String get interestsReceived => 'آئی ہوئی';

  @override
  String get interestsSent => 'بھیجی ہوئی';

  @override
  String get noInterestsReceived => 'ابھی کوئی دلچسپی نہیں آئی۔';

  @override
  String get noInterestsSent => 'آپ نے ابھی کوئی دلچسپی نہیں بھیجی۔';

  @override
  String get accept => 'قبول';

  @override
  String get decline => 'معذرت';

  @override
  String get acceptConfirm =>
      'یہ دلچسپی قبول کریں؟ ہماری رشتہ کوآرڈینیٹر دونوں خاندانوں کے فون نمبر واٹس ایپ پر بھیجیں گی۔';

  @override
  String get declineConfirm =>
      'ادب سے معذرت کریں؟ دوسرے خاندان کو صرف \"دستیاب نہیں\" دکھے گا۔';

  @override
  String get statusWaiting => 'جواب کا انتظار';

  @override
  String get statusAccepted => 'قبول ہو گئی';

  @override
  String get statusNotAvailable => 'دستیاب نہیں';

  @override
  String get statusDeclinedByYou => 'آپ نے معذرت کی';

  @override
  String get acceptedNextStep =>
      'ہماری رشتہ کوآرڈینیٹر دونوں خاندانوں سے واٹس ایپ پر رابطہ کریں گی۔';

  @override
  String feeDue(int fee) {
    return 'رشتہ کوآرڈینیٹر کے کہنے پر UPI سے ₹$fee ادا کرنا ہے۔';
  }

  @override
  String get feeNotDue => 'اس کی کوئی فیس نہیں۔';

  @override
  String get withdraw => 'واپس لیں';

  @override
  String get viewProfile => 'پروفائل دیکھیں';

  @override
  String get report => 'پروفائل رپورٹ کریں';

  @override
  String get reportTitle => 'کیا غلط ہے؟';

  @override
  String get reasonFake => 'جعلی یا غلط تفصیل';

  @override
  String get reasonMoney => 'پیسے مانگے';

  @override
  String get reasonRude => 'بدتمیزی یا برا رویہ';

  @override
  String get reasonMarried => 'پہلے سے شادی یا منگنی ہو چکی';

  @override
  String get reasonOther => 'کچھ اور';

  @override
  String get reportDetails => 'مزید تفصیل (اختیاری)';

  @override
  String get reportSent => 'شکریہ۔ ہماری رشتہ کوآرڈینیٹر اسے دیکھیں گی۔';

  @override
  String get block => 'بلاک کریں';

  @override
  String get unblock => 'ان بلاک کریں';

  @override
  String get blockConfirm =>
      'یہ پروفائل بلاک کریں؟ یہ آپ کو نہیں دکھے گا، اور وہ آپ کو دلچسپی نہیں بھیج سکیں گے۔';

  @override
  String get blockedProfiles => 'بلاک کیے ہوئے پروفائل';

  @override
  String get noBlocked => 'آپ نے کسی کو بلاک نہیں کیا۔';

  @override
  String get myProfile => 'میرا پروفائل';

  @override
  String myProfileHidden(String status) {
    return 'آپ کا پروفائل \"$status\" ہے اور دوسرے خاندانوں سے چھپا ہوا ہے۔';
  }

  @override
  String get editViaWhatsApp =>
      'کچھ بدلنا ہو تو ہمیں واٹس ایپ پر پیغام بھیجیں۔';

  @override
  String get changePassword => 'پاس ورڈ بدلیں';

  @override
  String get contactUs => 'ہمیں واٹس ایپ پر پیغام بھیجیں';

  @override
  String get logout => 'لاگ آؤٹ';

  @override
  String get deleteAccount => 'میرا اکاؤنٹ ختم کریں';

  @override
  String get deleteConfirmBody =>
      'اس سے آپ کا پروفائل، آپ کی دلچسپیاں اور لاگ اِن ہمیشہ کے لیے ختم ہو جائیں گے۔ یہ واپس نہیں ہو سکتا۔';

  @override
  String get deleteTypeHint => 'تصدیق کے لیے DELETE لکھیں';

  @override
  String get deleteDone => 'آپ کا اکاؤنٹ ختم کر دیا گیا۔';

  @override
  String pricingFree(String date, int fee) {
    return '$date تک مفت۔ اس کے بعد صرف تب ₹$fee جب کوئی خاندان آپ کی دلچسپی قبول کرے۔';
  }

  @override
  String pricingFee(int fee) {
    return 'جڑنا اور دیکھنا مفت ہے۔ ₹$fee صرف تب جب کوئی خاندان آپ کی دلچسپی قبول کرے۔';
  }

  @override
  String get adminProfiles => 'پروفائل';

  @override
  String get adminAccepted => 'قبول شدہ';

  @override
  String get adminReports => 'رپورٹیں';

  @override
  String get adminSettings => 'سیٹنگز';

  @override
  String get addProfile => 'پروفائل جوڑیں';

  @override
  String get editProfile => 'پروفائل بدلیں';

  @override
  String get searchHint => 'کوڈ، نام یا شہر سے تلاش کریں';

  @override
  String get requiredField => 'ضروری ہے';

  @override
  String get verifiedCheck =>
      'میں نے اس خاندان سے فون پر بات کی اور ایک شناختی کارڈ دیکھا';

  @override
  String get privateSection => 'نجی (صرف رشتہ کوآرڈینیٹر دیکھ سکتی ہیں)';

  @override
  String get phone => 'فون (واٹس ایپ)';

  @override
  String get guardianName => 'والد، والدہ یا سرپرست کا نام';

  @override
  String get guardianRelation => 'رشتہ';

  @override
  String get guardianPhone => 'سرپرست کا فون';

  @override
  String get idCheckNote => 'شناختی کارڈ کا نوٹ (کارڈ نمبر کبھی نہ لکھیں)';

  @override
  String get notes => 'نوٹ';

  @override
  String get usernameHint => '4 سے 20 چھوٹے انگریزی حروف یا نمبر، بغیر جگہ کے';

  @override
  String get loginCreatedTitle => 'لاگ اِن بن گیا';

  @override
  String loginMessage(String app, String username, String password) {
    return 'السلام علیکم۔ آپ کا $app لاگ اِن:\nیوزر نیم: $username\nپاس ورڈ: $password\nپہلی بار لاگ اِن کرتے وقت اپنا پاس ورڈ بنا لیں۔ کسی کو نہ بتائیں۔';
  }

  @override
  String get sendOnWhatsApp => 'واٹس ایپ پر بھیجیں';

  @override
  String get resetPassword => 'پاس ورڈ ری سیٹ کریں';

  @override
  String get resetConfirm => 'اس خاندان کے لیے نیا پہلا پاس ورڈ بنائیں؟';

  @override
  String get changeStatus => 'حیثیت بدلیں';

  @override
  String get statusNote => 'نوٹ (کیوں)';

  @override
  String get statusHelp =>
      'منگنی یا رکا ہوا: پروفائل چھپ جاتا ہے۔ نکاح یا ہٹایا گیا: لاگ اِن بھی بند ہو جاتا ہے۔';

  @override
  String get deleteForever => 'ہمیشہ کے لیے ختم کریں';

  @override
  String get deleteForeverConfirm =>
      'یہ پروفائل اور لاگ اِن ہمیشہ کے لیے ختم کریں؟ صرف خاندان کے کہنے پر یا دھوکے باز کے لیے کریں۔';

  @override
  String get contactsShared => 'رابطہ دے دیا';

  @override
  String get feePaid => 'فیس مل گئی';

  @override
  String get noFee => 'مفت';

  @override
  String get noAccepted => 'کوئی قبول شدہ دلچسپی باقی نہیں۔';

  @override
  String get showHandled => 'مکمل شدہ بھی دکھائیں';

  @override
  String get noReports => 'کوئی کھلی رپورٹ نہیں۔';

  @override
  String get markHandled => 'مکمل';

  @override
  String get freeUntil => 'مفت کب تک';

  @override
  String get connectFee => 'ہر قبول شدہ دلچسپی کی فیس (₹)';

  @override
  String get supportNumber => 'مدد کا واٹس ایپ نمبر (91 کے ساتھ)';

  @override
  String get pickDate => 'تاریخ چنیں';

  @override
  String get notSet => 'طے نہیں';

  @override
  String get reportedBy => 'رپورٹ کیا گیا پروفائل';

  @override
  String waitingCount(int count) {
    return '$count جواب کے انتظار میں';
  }
}
