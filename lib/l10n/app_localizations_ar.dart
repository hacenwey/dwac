// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'دوائك';

  @override
  String get tagline => 'صحتك.. أولويتنا';

  @override
  String get selectRole => 'أنا...';

  @override
  String get roleCustomer => 'زبون';

  @override
  String get roleCustomerDesc => 'ابحث عن الأدوية بسرعة';

  @override
  String get rolePharmacy => 'صيدلية';

  @override
  String get rolePharmacyDesc => 'الرد على طلبات الزبائن';

  @override
  String get roleAdmin => 'مشرف';

  @override
  String get roleAdminDesc => 'إدارة الطلبات';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get signup => 'إنشاء حساب';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get name => 'الاسم';

  @override
  String get pharmacyName => 'اسم الصيدلية';

  @override
  String get phone => 'الهاتف';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get submit => 'إرسال';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get newRequest => 'طلب جديد';

  @override
  String get uploadPrescription => 'صورة الوصفة الطبية';

  @override
  String get typeMedicines => 'كتابة الأدوية';

  @override
  String get addMedicine => 'إضافة دواء';

  @override
  String get medicineName => 'اسم الدواء';

  @override
  String get notes => 'ملاحظات (اختياري)';

  @override
  String get sendRequest => 'إرسال الطلب';

  @override
  String get myRequests => 'طلباتي';

  @override
  String get noRequests => 'لا توجد طلبات حاليا';

  @override
  String get requestStatus => 'الحالة';

  @override
  String get statusPending => 'في الانتظار';

  @override
  String get statusUnderReview => 'قيد المعالجة';

  @override
  String get statusResponded => 'ردت الصيدلية';

  @override
  String get statusValidated => 'مؤكد';

  @override
  String get statusRejected => 'مرفوض';

  @override
  String get available => 'متوفر';

  @override
  String get unavailable => 'غير متوفر';

  @override
  String get pharmacyInbox => 'الطلبات الواردة';

  @override
  String get respondToRequest => 'الرد';

  @override
  String get additionalInfo => 'معلومات إضافية';

  @override
  String get markAllAvailable => 'تحديد الكل كمتوفر';

  @override
  String get adminPanel => 'لوحة الإدارة';

  @override
  String get pendingValidation => 'بانتظار التحقق';

  @override
  String get validateAndSend => 'تأكيد وإرسال';

  @override
  String get rejectResponse => 'رفض';

  @override
  String get history => 'السجل';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get french => 'Français';

  @override
  String get arabic => 'العربية';

  @override
  String get viewPhoto => 'عرض الصورة';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get fromGallery => 'من المعرض';

  @override
  String get fieldRequired => 'حقل مطلوب';

  @override
  String get phoneInvalid => 'رقم غير صالح';

  @override
  String get passwordTooShort => '6 أحرف على الأقل';

  @override
  String get passwordsDontMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get loginFailed => 'بيانات الدخول غير صحيحة';

  @override
  String get accountExists => 'يوجد حساب بهذا الرقم';

  @override
  String get welcome => 'مرحبا';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get alreadyHaveAccount => 'لديك حساب؟ تسجيل الدخول';

  @override
  String get noAccount => 'ليس لديك حساب؟ التسجيل';

  @override
  String get requestSent => 'تم إرسال الطلب!';

  @override
  String get responseSent => 'تم إرسال الرد إلى المشرف';

  @override
  String get responseValidated => 'تم إرسال الرد إلى الزبون';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get ok => 'موافق';

  @override
  String get confirm => 'تأكيد';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get request => 'طلب';

  @override
  String get response => 'رد';

  @override
  String get client => 'الزبون';

  @override
  String get from => 'من';

  @override
  String get to => 'إلى';

  @override
  String get createdAt => 'تم الإنشاء في';

  @override
  String medicineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دواء',
      many: '$count دواء',
      few: '$count أدوية',
      two: 'دواءان',
      one: 'دواء واحد',
      zero: 'لا يوجد دواء',
    );
    return '$_temp0';
  }

  @override
  String get statTotal => 'الإجمالي';

  @override
  String get statToValidate => 'بانتظار التحقق';

  @override
  String get statInProgress => 'قيد المعالجة';

  @override
  String get statValidated => 'مؤكدة';

  @override
  String get call => 'اتصال';

  @override
  String get whatsapp => 'واتساب';

  @override
  String get allOrderAvailable => 'جميع أدوية الوصفة';

  @override
  String get allMedsAvailableTitle => 'الكل متوفر';

  @override
  String get allMedsAvailableOn => 'جميع أدوية الوصفة متوفرة';

  @override
  String get allMedsAvailableOff => 'فعّل لتأكيد كل الوصفة دفعة واحدة';

  @override
  String get addressOrArea => 'العنوان / المنطقة';

  @override
  String get pharmacyAddress => 'عنوان الصيدلية';

  @override
  String get details => 'التفاصيل';

  @override
  String get submitToAdmin => 'إرسال إلى المشرف';

  @override
  String get noPendingResponses => 'لا توجد ردود في الانتظار';
}
