/// Arabic texts used in more than one place, so screens and tests agree.
class AppStrings {
  AppStrings._();

  static const appName = 'سند';
  static const appSubtitle = 'نظام إدارة مخيمات النزوح';

  static const email = 'البريد الإلكتروني';
  static const password = 'كلمة المرور';
  static const signIn = 'تسجيل الدخول';
  static const signOut = 'تسجيل الخروج';

  static const fieldRequired = 'هذا الحقل مطلوب';
  static const invalidEmail = 'أدخل بريداً إلكترونياً صحيحاً';
  static const wrongCredentials = 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
  static const accountDeactivated =
      'تم إيقاف هذا الحساب. تواصل مع إدارة المخيم.';
  static const missingProfile =
      'لم يُحدَّد دور لهذا الحساب بعد. تواصل مع إدارة المخيم.';
  static const networkError =
      'تعذّر الاتصال بالخادم. تحقّق من الإنترنت وحاول مجدداً.';

  // Users page (US-02)
  static const users = 'المستخدمون';
  static const createAccount = 'إنشاء حساب';
  static const create = 'إنشاء';
  static const cancel = 'إلغاء';
  static const fullName = 'الاسم الكامل';
  static const role = 'الدور';
  static const active = 'فعّال';
  static const deactivated = 'موقوف';
  static const changeRole = 'تغيير الدور';
  static const deactivate = 'إيقاف الحساب';
  static const activate = 'إعادة تفعيل الحساب';
  static const passwordTooShort = 'كلمة المرور 8 أحرف على الأقل';
  static const emailExists = 'يوجد حساب بهذا البريد الإلكتروني مسبقاً';
  static const notAllowed = 'هذه العملية للمدير فقط';
  static const noAccounts = 'لا توجد حسابات بعد';
  static const retry = 'إعادة المحاولة';
  static const deactivateConfirm =
      'لن يتمكن صاحب الحساب من الدخول، وتبقى سجلاته محفوظة. هل تريد المتابعة؟';

  // Family registry (US-03)
  static const newFamily = 'تسجيل أسرة جديدة';
  static const headName = 'اسم رب الأسرة';
  static const idNumber = 'رقم الهوية';
  static const phone = 'رقم الهاتف';
  static const save = 'حفظ';
  static const familyRegistered = 'تم تسجيل الأسرة بنجاح';
  static const idNumberDigits = 'رقم الهوية يجب أن يكون 9 أرقام';
  static const idNumberUsed = 'رقم الهوية هذا مسجّل مسبقاً';
  static String idNumberUsedBy(String headName) =>
      'رقم الهوية هذا مسجّل مسبقاً باسم $headName';

  // Family members and special needs (US-04)
  static const familyRegistry = 'سجل الأسر';
  static const noFamilies = 'لا توجد أسر مسجّلة بعد';
  static const showMore = 'عرض المزيد';
  static const familySize = 'عدد أفراد الأسرة';
  static const familyNotFound = 'هذه الأسرة غير موجودة في السجل';
  static const vulnerable = 'أسرة أكثر احتياجاً';
  static const infant = 'رضيع';
  static const members = 'أفراد الأسرة (غير رب الأسرة)';
  static const noMembers = 'لم يُضف أفراد لهذه الأسرة بعد';
  static const addMember = 'إضافة فرد';
  static const removeMember = 'حذف الفرد';
  static const remove = 'حذف';
  static const dateOfBirth = 'تاريخ الميلاد';
  static const gender = 'الجنس';
  static const specialNeeds = 'الاحتياجات الخاصة';
  static const headSpecialNeeds = 'الاحتياجات الخاصة لرب الأسرة';
  static const infantNote = 'من عمره أقل من سنتين يُسجَّل رضيعاً تلقائياً.';
  static String removeMemberConfirm(String name) =>
      'سيُحذف $name من الأسرة. هل تريد المتابعة؟';

  // Search for a family (US-05)
  static const searchFamily = 'البحث عن أسرة';
  static const searchHint = 'رقم الهوية أو اسم رب الأسرة';
  static const searchMinLength = 'اكتب رقم الهوية كاملاً أو 3 أحرف من الاسم';
  static const noFamilyFound = 'لم يتم العثور على أسرة – تحقّق من رقم الهوية';
  static const tent = 'الخيمة';
  static const noTentYet = 'لا توجد خيمة بعد';

  // Edit a family record (US-13)
  static const editFamily = 'تعديل بيانات الأسرة';
  static const familyUpdated = 'تم حفظ التعديلات';

  static const noPermission = 'ليس لديك صلاحية لعرض هذه الصفحة';
  static const backToMyHome = 'العودة إلى صفحتي';
}
