import { UserRole } from '../modules/users/entities/user.entity';

export type Permission =
  | 'overview'
  | 'notifications'
  | 'notifications_broadcast'
  | 'requests'
  | 'offers'
  | 'matches'
  | 'flags'
  | 'marketplace'
  | 'categories'
  | 'users'
  | 'verify_suppliers'
  | 'staff'
  | 'permissions'
  | 'payments'
  | 'plans'
  | 'payment_gateway'
  | 'popups'
  | 'reports'
  | 'whatsapp'
  | 'legal'
  | 'settings'
  | 'texts';

export interface PermissionDefinition {
  key: Permission;
  group: 'main' | 'operations' | 'users' | 'finance' | 'system';
  groupLabelAr: string;
  labelAr: string;
  descriptionAr: string;
}

export const PERMISSION_CATALOG: PermissionDefinition[] = [
  // الرئيسية
  {
    key: 'overview',
    group: 'main',
    groupLabelAr: 'الرئيسية',
    labelAr: 'نظرة عامة والإحصائيات',
    descriptionAr: 'عرض مؤشرات الأداء العامة وإحصائيات المنصة.',
  },
  {
    key: 'notifications',
    group: 'main',
    groupLabelAr: 'الرئيسية',
    labelAr: 'مركز الإشعارات',
    descriptionAr: 'الاطلاع على تنبيهات وإشعارات التشغيل اليومية.',
  },
  {
    key: 'notifications_broadcast',
    group: 'main',
    groupLabelAr: 'الرئيسية',
    labelAr: 'إرسال إشعارات جماعية',
    descriptionAr: 'بث إشعارات فورية للعملاء أو المتاجر أو المندوبين.',
  },

  // العمليات
  {
    key: 'requests',
    group: 'operations',
    groupLabelAr: 'العمليات',
    labelAr: 'الطلبات والمندوبون',
    descriptionAr: 'متابعة طلبات القطع، توجيه المتاجر، إضافة الملاحظات، وإلغاء الطلبات.',
  },
  {
    key: 'offers',
    group: 'operations',
    groupLabelAr: 'العمليات',
    labelAr: 'إدارة العروض',
    descriptionAr: 'عرض وإدارة عروض الأسعار المقدمة من المتاجر.',
  },
  {
    key: 'matches',
    group: 'operations',
    groupLabelAr: 'العمليات',
    labelAr: 'تتبع المطابقات',
    descriptionAr: 'متابعة وتدقيق المطابقات بين الطلبات والعروض.',
  },
  {
    key: 'flags',
    group: 'operations',
    groupLabelAr: 'العمليات',
    labelAr: 'المحتوى المبلّغ عنه',
    descriptionAr: 'مراجعة البلاغات والشكاوى واتخاذ إجراءات بحقها.',
  },
  {
    key: 'marketplace',
    group: 'operations',
    groupLabelAr: 'العمليات',
    labelAr: 'سوق سبورجو (القطع للبيع)',
    descriptionAr: 'إدارة قطع الغيار المعروضة في السوق وطلبات الاستفسار.',
  },
  {
    key: 'categories',
    group: 'operations',
    groupLabelAr: 'العمليات',
    labelAr: 'الفئات والتصنيفات',
    descriptionAr: 'إضافة وتعديل وترتيب فئات قطع الغيار.',
  },

  // المستخدمون والصلاحيات
  {
    key: 'users',
    group: 'users',
    groupLabelAr: 'المستخدمون والصلاحيات',
    labelAr: 'دليل المستخدمين',
    descriptionAr: 'استعراض جميع المستخدمين وإدارة نقاطهم وحالاتهم.',
  },
  {
    key: 'verify_suppliers',
    group: 'users',
    groupLabelAr: 'المستخدمون والصلاحيات',
    labelAr: 'توثيق الموردين',
    descriptionAr: 'مراجعة مستندات المتاجر والموافقة عليها أو رفضها.',
  },
  {
    key: 'staff',
    group: 'users',
    groupLabelAr: 'المستخدمون والصلاحيات',
    labelAr: 'إدارة الموظفين والمندوبين',
    descriptionAr: 'تسجيل مشرفين ومندوبين جدد وتحديث أدوارهم وكلمات مرورهم.',
  },
  {
    key: 'permissions',
    group: 'users',
    groupLabelAr: 'المستخدمون والصلاحيات',
    labelAr: 'إدارة الصلاحيات',
    descriptionAr: 'تخصيص والتحكم في صلاحيات كل مستخدم على حدة.',
  },

  // المالية
  {
    key: 'payments',
    group: 'finance',
    groupLabelAr: 'المالية',
    labelAr: 'المدفوعات والمعاملات',
    descriptionAr: 'عرض سجل المعاملات المالية والإيرادات.',
  },
  {
    key: 'plans',
    group: 'finance',
    groupLabelAr: 'المالية',
    labelAr: 'الأسعار والباقات',
    descriptionAr: 'إنشاء وتعديل باقات النقاط والاشتراكات.',
  },
  {
    key: 'payment_gateway',
    group: 'finance',
    groupLabelAr: 'المالية',
    labelAr: 'بوابة الدفع',
    descriptionAr: 'إعداد واختبار بوابة الدفع الإلكتروني.',
  },

  // النظام
  {
    key: 'popups',
    group: 'system',
    groupLabelAr: 'النظام',
    labelAr: 'النوافذ المنبثقة',
    descriptionAr: 'إدارة الرسائل والنوافذ المنبثقة داخل التطبيق.',
  },
  {
    key: 'reports',
    group: 'system',
    groupLabelAr: 'النظام',
    labelAr: 'التقارير والتصدير',
    descriptionAr: 'توليد التقارير وتصدير بيانات النظام.',
  },
  {
    key: 'whatsapp',
    group: 'system',
    groupLabelAr: 'النظام',
    labelAr: 'ربط واتساب والرسائل',
    descriptionAr: 'تهيئة إعدادات واتساب ورسائل التحقق OTP.',
  },
  {
    key: 'legal',
    group: 'system',
    groupLabelAr: 'النظام',
    labelAr: 'الشروط والسياسات',
    descriptionAr: 'تعديل سياسة الخصوصية وشروط الاستخدام.',
  },
  {
    key: 'settings',
    group: 'system',
    groupLabelAr: 'النظام',
    labelAr: 'إعدادات النظام',
    descriptionAr: 'ضبط قواعد النقاط، فترات التجربة، وساعات العمل.',
  },
  {
    key: 'texts',
    group: 'system',
    groupLabelAr: 'النظام',
    labelAr: 'محرر نصوص اللوحة',
    descriptionAr: 'تخصيص نصوص وعناوين لوحة الإدارة.',
  },
];

export const ALL_PERMISSIONS: Permission[] = PERMISSION_CATALOG.map((p) => p.key);
const VALID_PERMISSION_SET = new Set<string>(ALL_PERMISSIONS);

// Dedicated default permissions per role (used when user.permissions is null).
// Mandoub (staff) ONLY gets dedicated agent operations: requests, matches, and notifications.
export const ROLE_DEFAULT_PERMISSIONS: Record<UserRole, Permission[]> = {
  [UserRole.ADMIN]: [...ALL_PERMISSIONS],
  [UserRole.STAFF]: ['requests', 'matches', 'notifications'],
  [UserRole.MODERATOR]: [
    'overview',
    'matches',
    'flags',
    'marketplace',
    'users',
    'verify_suppliers',
    'reports',
  ],
  [UserRole.SUPPLIER]: [],
  [UserRole.CUSTOMER]: [],
};

export function isValidPermission(value: string): value is Permission {
  return VALID_PERMISSION_SET.has(value);
}

export function sanitizePermissions(perms: unknown): Permission[] {
  if (!Array.isArray(perms)) return [];
  const seen = new Set<Permission>();
  for (const item of perms) {
    if (typeof item === 'string' && isValidPermission(item)) {
      seen.add(item);
    }
  }
  return Array.from(seen);
}

export function resolveUserPermissions(
  role: UserRole | string,
  customPermissions?: string[] | null,
): Permission[] {
  if (role === UserRole.ADMIN) {
    return [...ALL_PERMISSIONS];
  }
  if (Array.isArray(customPermissions)) {
    return sanitizePermissions(customPermissions);
  }
  return [...(ROLE_DEFAULT_PERMISSIONS[role as UserRole] ?? [])];
}
