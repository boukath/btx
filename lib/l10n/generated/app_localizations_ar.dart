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
  String get noTableSelected => 'لم يتم اختيار طاولة';

  @override
  String get chooseTable => 'اختر طاولة';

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
  String get drinks => 'المشروبات';

  @override
  String get specialInstructions => 'تعليمات خاصة';

  @override
  String get addToOrder => 'إضافة إلى الطلب';

  @override
  String get noOrderYet => 'لا يوجد طلب بعد. أضف أصنافاً من القائمة.';

  @override
  String get clearOrder => 'إفراغ الطلب';

  @override
  String get clearOrderConfirm => 'إفراغ الطلب بالكامل؟';

  @override
  String get splitAndPay => 'تقسيم ودفع';

  @override
  String get sendToKitchen => 'إرسال للمطبخ';

  @override
  String get fired => 'بدأ';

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
  String get discount => 'تخفيض';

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
  String get manageUsers => 'إدارة المستخدمين';

  @override
  String get addUser => 'إضافة مستخدم';

  @override
  String get editUser => 'تعديل المستخدم';

  @override
  String get deleteUser => 'حذف المستخدم';

  @override
  String get deleteUserConfirm => 'هل أنت متأكد من حذف هذا المستخدم؟';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get password => 'كلمة المرور';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get role => 'الدور';

  @override
  String get adminRole => 'مسؤول';

  @override
  String get waiterRole => 'نادل';

  @override
  String get chefRole => 'طاهٍ';

  @override
  String get isActive => 'نشط';

  @override
  String get userSaved => 'تم حفظ المستخدم';

  @override
  String get userDeleted => 'تم حذف المستخدم';

  @override
  String get save => 'حفظ';

  @override
  String get menuManagement => 'إدارة القائمة';

  @override
  String get addItem => 'إضافة صنف';

  @override
  String get addMenuItem => 'إضافة صنف منيو';

  @override
  String get editMenuItem => 'تعديل صنف منيو';

  @override
  String get quickAdd => 'إضافة سريعة';

  @override
  String get generateMenuQR => 'توليد رمز QR للمنيو';

  @override
  String get searchMenu => 'البحث في القائمة...';

  @override
  String get editItem => 'تعديل الصنف';

  @override
  String get duplicateItem => 'تكرار الصنف';

  @override
  String get deleteItem => 'حذف الصنف';

  @override
  String get deleteItemConfirm => 'حذف هذا الصنف؟';

  @override
  String get toggleAvailability => 'تبديل التوفر';

  @override
  String get itemName => 'اسم الصنف';

  @override
  String get dishName => 'اسم الطبق';

  @override
  String get category => 'الفئة';

  @override
  String get allCategories => 'جميع الفئات';

  @override
  String get itemUnavailable => 'غير متوفر';

  @override
  String get newCategory => 'فئة جديدة';

  @override
  String get price => 'السعر';

  @override
  String get description => 'الوصف';

  @override
  String get photo => 'الصورة';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String get dietaryTags => 'العلامات الغذائية';

  @override
  String get prepTime => 'وقت التحضير (دقيقة)';

  @override
  String get prepTimeMinutes => 'وقت التحضير (دقيقة)';

  @override
  String get spiceLevel => 'مستوى الحار';

  @override
  String get calories => 'السعرات الحرارية';

  @override
  String get caloriesKcal => 'السعرات الحرارية';

  @override
  String get availability => 'متوفر';

  @override
  String get manageModifiers => 'إدارة الإضافات';

  @override
  String get noMenuItems =>
      'لا توجد أصناف في القائمة بعد. اضغط على + لإضافة أول صنف.';

  @override
  String get menuQRTitle => 'رمز QR للمنيو';

  @override
  String get scanToView => 'امسح لمشاهدة المنيو';

  @override
  String get viewFullMenu => 'عرض القائمة كاملة';

  @override
  String get showMenu => 'عرض القائمة';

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
  String get selectTableTitle => 'اختر طاولة';

  @override
  String get demoMode => 'استخدام الوضع التجريبي';

  @override
  String get orderReady => 'الطلب جاهز';

  @override
  String itemReady(String item, String table) {
    return 'الطبق جاهز: $item (طاولة $table)';
  }

  @override
  String get markAsServed => 'تمييز كمقدم';

  @override
  String get waitingPreparation => 'في انتظار التحضير';

  @override
  String get markItemServed => 'تم التقديم';

  @override
  String get markReady => 'جاهز';

  @override
  String get serve => 'تقديم';

  @override
  String get chefAppBarTitle => 'المطبخ – بويتكس';

  @override
  String get markItemReady => 'جاهز';

  @override
  String itemReadyNotification(Object item, Object table) {
    return '$item جاهز (طاولة $table)';
  }

  @override
  String get waitingForService => 'في انتظار التقديم';

  @override
  String get noActiveTickets => 'لا توجد طلبات نشطة';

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
