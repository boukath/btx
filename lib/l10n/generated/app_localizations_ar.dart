// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'بويتكس بوس';

  @override
  String get loginTitle => 'نقطة بيع المطعم';

  @override
  String get restaurantIdLabel => 'معرف المطعم';

  @override
  String get usernameLabel => 'اسم المستخدم';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get rememberMe => 'تذكرني';

  @override
  String get forgotPin => 'نسيت رمز PIN؟';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get invalidCredentials => 'بيانات الاعتماد غير صالحة';

  @override
  String get fieldRequired => 'مطلوب';

  @override
  String get contactAdmin => 'اتصل بالمسؤول';

  @override
  String get floorPlan => 'مخطط الطوابق';

  @override
  String get orders => 'الطلبات';

  @override
  String get payments => 'المدفوعات';

  @override
  String get kitchen => 'المطبخ';

  @override
  String get dashboard => 'لوحة القيادة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get myOrders => 'طلباتي';

  @override
  String get all => 'الكل';

  @override
  String get available => 'متاح';

  @override
  String get occupied => 'مشغول';

  @override
  String get dirty => 'غير نظيف';

  @override
  String get reserved => 'محجوز';

  @override
  String get paying => 'قيد الدفع';

  @override
  String get searchTables => 'بحث عن طاولات أو ضيوف…';

  @override
  String get addTable => 'إضافة طاولة';

  @override
  String get tableNumber => 'رقم الطاولة';

  @override
  String get seats => 'مقاعد';

  @override
  String get table => 'طاولة';

  @override
  String get openTable => 'فتح الطاولة';

  @override
  String get markOccupied => 'تعيين كمشغول';

  @override
  String get markDirty => 'تعيين كغير نظيف';

  @override
  String get markAvailable => 'تعيين كمتاح';

  @override
  String get reserveTable => 'حجز الطاولة';

  @override
  String get transferTable => 'نقل الطاولة';

  @override
  String get splitTable => 'تقسيم الطاولة';

  @override
  String get mergeTables => 'دمج الطاولات';

  @override
  String get changeSeats => 'تغيير المقاعد';

  @override
  String get assignServer => 'تعيين نادل';

  @override
  String get printBill => 'طباعة الفاتورة';

  @override
  String get closeTable => 'إغلاق الطاولة';

  @override
  String get deleteTable => 'حذف الطاولة';

  @override
  String get qrCode => 'رمز QR';

  @override
  String get copyUrl => 'نسخ الرابط';

  @override
  String get editTable => 'تعديل الطاولة';

  @override
  String get addNewTable => 'إضافة طاولة جديدة';

  @override
  String get tableNumberHint => 'مثال: T5';

  @override
  String get numberOfSeats => 'عدد المقاعد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get delete => 'حذف';

  @override
  String orderForTable(String tableNumber) {
    return 'طلب – طاولة $tableNumber';
  }

  @override
  String get menu => 'القائمة';

  @override
  String get order => 'الطلب';

  @override
  String get seat => 'مقعد';

  @override
  String get course => 'طبق';

  @override
  String get appetizer => 'مقبلات';

  @override
  String get main => 'طبق رئيسي';

  @override
  String get dessert => 'حلويات';

  @override
  String get drinks => 'مشروبات';

  @override
  String get specialInstructions => 'تعليمات خاصة';

  @override
  String get addToOrder => 'إضافة إلى الطلب';

  @override
  String get noOrderYet => 'لا يوجد طلب بعد. أضف أصنافاً من القائمة.';

  @override
  String get splitAndPay => 'تقسيم ودفع';

  @override
  String get sendToKitchen => 'إرسال للمطبخ';

  @override
  String get fireAppetizers => 'بدء المقبلات';

  @override
  String get fireMains => 'بدء الأطباق الرئيسية';

  @override
  String get fireDesserts => 'بدء الحلويات';

  @override
  String get fired => 'بدأ';

  @override
  String courseFired(String course) {
    return 'بدأ تحضير $course!';
  }

  @override
  String get sendToCashier => 'إرسال للمحاسب';

  @override
  String get pendingCustomerOrder => 'طلب عميل قيد الانتظار – مراجعة وتأكيد';

  @override
  String get confirmOrder => 'تأكيد الطلب';

  @override
  String get modifiers => 'إضافات';

  @override
  String get required => 'مطلوب';

  @override
  String get selectOption => 'اختر خياراً';

  @override
  String get splitCheck => 'تقسيم الفاتورة';

  @override
  String get splitBySeat => 'تقسيم حسب المقعد';

  @override
  String get customSplit => 'تقسيم مخصص';

  @override
  String get equalSplit => 'تقسيم بالتساوي';

  @override
  String get numberOfGuests => 'عدد الضيوف';

  @override
  String get createChecks => 'إنشاء الفواتير';

  @override
  String get check => 'فاتورة';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get tip => 'إكرامية';

  @override
  String get total => 'المجموع';

  @override
  String get pay => 'دفع';

  @override
  String confirmPayment(String amount) {
    return 'تأكيد دفع $amount؟';
  }

  @override
  String get paymentSuccessful => 'تم الدفع بنجاح';

  @override
  String get noChecksCreated => 'لم يتم إنشاء فواتير. قم بتقسيم الطلب أولاً.';

  @override
  String get paymentProcessedMainOnly =>
      'يمكن معالجة الدفع فقط على الجهاز الرئيسي';

  @override
  String get dashboardTitle => 'لوحة القيادة';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get todayRevenue => 'إيرادات اليوم';

  @override
  String get activeOrders => 'الطلبات النشطة';

  @override
  String get occupancyRate => 'معدل الإشغال';

  @override
  String get pendingPayments => 'مدفوعات معلقة';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get newOrder => 'طلب جديد';

  @override
  String get manageTables => 'إدارة الطاولات';

  @override
  String get takePayment => 'استلام الدفع';

  @override
  String get reservations => 'الحجوزات';

  @override
  String get printReports => 'طباعة التقارير';

  @override
  String get liveFloorStatus => 'حالة الصالة المباشرة';

  @override
  String get activeOrdersFeed => 'الطلبات النشطة';

  @override
  String get noOrders => 'لا توجد طلبات نشطة';

  @override
  String get dining => 'تناول الطعام';

  @override
  String get ordering => 'طلب';

  @override
  String get seated => 'جالس';

  @override
  String minutesShort(String minutes) {
    return '$minutes د';
  }

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get restaurantInfo => 'معلومات المطعم';

  @override
  String get restaurantName => 'اسم المطعم';

  @override
  String get currency => 'العملة';

  @override
  String get manageUsers => 'إدارة المستخدمين';

  @override
  String get manageMenu => 'إدارة القائمة';

  @override
  String get editFloorPlan => 'تعديل مخطط الطوابق';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get userManagement => 'إدارة المستخدمين';

  @override
  String get addUser => 'إضافة مستخدم';

  @override
  String get editUser => 'تعديل المستخدم';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get role => 'الدور';

  @override
  String get admin => 'مسؤول';

  @override
  String get waiter => 'نادل';

  @override
  String get isActive => 'نشط';

  @override
  String get active => 'نشط';

  @override
  String get inactive => 'غير نشط';

  @override
  String get save => 'حفظ';

  @override
  String get menuManagement => 'إدارة القائمة';

  @override
  String get addItem => 'إضافة صنف';

  @override
  String get editItem => 'تعديل الصنف';

  @override
  String get itemName => 'اسم الصنف';

  @override
  String get category => 'الفئة';

  @override
  String get price => 'السعر';

  @override
  String get modifierGroups => 'مجموعات الإضافات';

  @override
  String get addModifierGroup => 'إضافة مجموعة إضافات';

  @override
  String get groupName => 'اسم المجموعة';

  @override
  String get isRequired => 'مطلوب';

  @override
  String get minSelection => 'أقل اختيار';

  @override
  String get maxSelection => 'أكثر اختيار';

  @override
  String get options => 'الخيارات';

  @override
  String get addOption => 'إضافة خيار';

  @override
  String get optionName => 'اسم الخيار';

  @override
  String get priceAdjustment => 'تعديل السعر';

  @override
  String get noModifiers => 'لا توجد إضافات';

  @override
  String get kitchenDisplay => 'شاشة المطبخ';

  @override
  String get noFiredItems => 'لا توجد أصناف قيد التحضير';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get pendingCustomerOrders => 'طلبات العملاء المعلقة';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get reservationsTitle => 'الحجوزات';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get floorEditor => 'محرر مخطط الطوابق';

  @override
  String get phoneEditorDisabled =>
      'يرجى استخدام تابلت أو كمبيوتر لتعديل مخطط الطوابق.';

  @override
  String get connectionTitle => 'الاتصال';

  @override
  String get mainPos => 'الجهاز الرئيسي (خادم)';

  @override
  String get commandePos => 'جهاز الطلب (عميل)';

  @override
  String get startServer => 'بدء الخادم';

  @override
  String serverRunning(String ip, String port) {
    return 'الخادم يعمل على $ip:$port';
  }

  @override
  String get connect => 'اتصال';

  @override
  String get connecting => 'جاري الاتصال…';

  @override
  String get connectionFailed =>
      'تعذر الوصول للخادم. تأكد من أن الجهازين على نفس الشبكة ومن صحة IP.';

  @override
  String get help => 'مساعدة';

  @override
  String get connectionHelp =>
      '1. تأكد من سماح جدار حماية الجهاز الرئيسي بالمنفذ 8080.\n2. تأكد من اتصال الهاتف/التابلت بنفس الراوتر.\n3. استخدم IP الموضح على شاشة الجهاز الرئيسي.';

  @override
  String get demoMode => 'استخدام الوضع التجريبي';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get ok => 'موافق';

  @override
  String get error => 'خطأ';

  @override
  String get success => 'نجاح';
}
