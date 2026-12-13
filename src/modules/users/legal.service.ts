import { Injectable, OnModuleInit, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { SystemConfig } from './entities/system-config.entity';

export const DEFAULT_PRIVACY_AR = `# سياسة الخصوصية لمنصة سبورجو (Spurgo)

مرحباً بك في منصة سبورجو. نحن نلتزم بحماية معلوماتك الشخصية وحقك في الخصوصية. توضح هذه السياسة كيفية جمع واستخدام وحماية ومشاركة بياناتك الشخصية عند استخدامك لتطبيق وموقع سبورجو.

### 1. المعلومات التي نجمعها
نقوم بجمع المعلومات الشخصية التي تقدمها لنا طواعية عند التسجيل أو استخدام خدمات المنصة:
- بيانات الحساب الشخصي: الاسم الكامل، عنوان البريد الإلكتروني، رقم الهاتف، وكلمة المرور المشفرة.
- بيانات التواصل المباشر: رقم هاتف واتساب (WhatsApp) لتسهيل التواصل وإتمام الصفقات.
- بيانات الموردين والمتاجر: اسم الشركة/المتجر، الرقم الضريبي (Tax ID)، وثائق السجل التجاري، التخصصات في قطع الغيار، وموقع المتجر الجغرافي.
- بيانات المعاملات والطلبات: تفاصيل طلبات قطع الغيار، ماركة وموديل وسنة المركبة، عروض الموردين، والأسعار.

### 2. كيف نستخدم معلوماتك
نستخدم المعلومات المجمعة للأغراض التشغيلية التالية:
- ربط ومطابقة طلبات العملاء مع عروض المتاجر والموردين المناسبين.
- إدارة ومتابعة رصيد نقاط المحفظة، عمليات الشحن، والاشتراكات.
- إرسال الإشعارات والتنبيهات المباشرة حول حالة الطلبات، العروض الجديدة، والرسائل الإدارية.
- مكافحة الاحتيال، التحقق من هوية الموردين، وضمان أمان المعاملات بين الأطراف.

### 3. مشاركة المعلومات مع الأطراف الأخرى
- منصة سبورجو هي منصة وسيطة لربط العملاء بموردي قطع الغيار؛ وبناءً على ذلك، عند قبول العرض أو مطابقة الطلب، يتم تبادل بيانات التواصل الضرورية (مثل رقم الهاتف ورابط واتساب) بين الطرفين لتسهيل استلام القطعة وإتمام الصفقة.
- نحن لا نقوم ببيع أو تأجير بياناتك الشخصية لأي شركات تسويق أو أطراف ثالثة خارجية تحت أي ظرف.

### 4. أمان وحماية البيانات
نحن نطبق أعلى معايير الأمان التقنية والتنظيمية لحماية بياناتك من الوصول غير المصرح به أو التعديل أو التسريب، بما في ذلك التشفير وتأمين الاتصالات عبر بروتوكولات SSL/TLS.

### 5. حقوق المستخدم وحذف الحساب
يحق لك في أي وقت:
- الاطلاع على بياناتك وتعديلها من خلال الملف الشخصي.
- طلب حذف حسابك نهائياً وجميع البيانات المرتبطة به عبر إعدادات التطبيق أو عبر التواصل مع فريق الدعم الفني.

### 6. التواصل معنا
إذا كانت لديك أية استفسارات أو ملاحظات بخصوص سياسة الخصوصية، يرجى التواصل مع فريق الدعم عبر البريد الإلكتروني أو الدعم المباشر داخل التطبيق.`;

export const DEFAULT_PRIVACY_EN = `# Spurgo Privacy Policy

Welcome to Spurgo. We are committed to protecting your personal information and respecting your privacy rights. This Privacy Policy outlines how we collect, use, protect, and handle your data when using the Spurgo mobile app and platform.

### 1. Information We Collect
We collect personal information that you provide voluntarily when registering or interacting with our services:
- Account Data: Full name, email address, phone number, and encrypted password.
- Direct Contact Information: WhatsApp phone number for transaction coordination and inquiries.
- Supplier & Store Details: Company/store name, tax registration number (Tax ID), commercial documents, parts specializations, and physical location.
- Requests & Listings: Vehicle brand, model, year, accessory descriptions, parts photos, supplier offers, and pricing.

### 2. How We Use Your Information
We use the collected information for the following core operations:
- Matching customer accessory requests with relevant parts suppliers and stores.
- Managing wallet credit points, transactions, and subscription plans.
- Dispatching real-time notifications regarding offer updates, match statuses, and platform announcements.
- Ensuring platform integrity, verifying supplier authenticity, and preventing fraudulent activities.

### 3. Sharing of Information
- Spurgo acts as a matching marketplace. Once a customer request matches an offer, direct contact details (phone and WhatsApp) are securely shared between the customer and the supplier to finalize the purchase.
- We do NOT sell, rent, or trade your personal data to third-party marketers or advertisers under any circumstances.

### 4. Data Security
We implement strict industry-standard security measures, including end-to-end encryption and secure SSL/TLS transmission, to protect your personal information against unauthorized access, alteration, or disclosure.

### 5. Your Rights & Account Deletion
You retain complete control over your personal data. In compliance with mobile app store policies, you can request account deletion at any time directly through the app settings or by contacting our support team. Upon deletion, your profile, contact links, and listings are permanently removed.

### 6. Contact Us
For any questions, clarifications, or requests regarding this Privacy Policy, please contact our support team via email or in-app support channels.`;

export const DEFAULT_TERMS_AR = `# شروط وأحكام استخدام تطبيق سبورجو
وثيقة تنظيم العلاقة مع المستخدمين والتجار.
الجهة المالكة والمشغّلة: شركة المجموعة الأولى.

## تعريفات عامة
- سبورجو: تطبيق سبورجو والمنصات والقنوات الرقمية التابعة له، التي تديرها شركة المجموعة الأولى.
- الشركة: شركة المجموعة الأولى، المالكة لتطبيق سبورجو.
- المستخدم: الشخص الطبيعي الذي يسجل أو يتصفح أو يستخدم خدمات التطبيق.
- التاجر أو المحل: النشاط التجاري أو مقدم الخدمة الذي ينضم إلى سبورجو لعرض المنتجات أو استقبال الطلبات أو تقديم العروض.
- الطلب: طلب البحث الذي يرسله المستخدم عبر التطبيق للحصول على عروض من المحلات ذات الصلة.
- العرض: السعر والمعلومات التي يقدمها المحل استجابة لطلب المستخدم أو ضمن متجره داخل التطبيق.

## الجزء الأول: شروط وأحكام استخدام سبورجو للمستخدمين (B2C)
تنظم هذه الشروط استخدام الأفراد لتطبيق سبورجو، بما في ذلك تصفح المتاجر والعروض، وإرسال طلبات البحث، والاشتراك في خدمات البحث، والتواصل مع المحلات، والاستفادة من خدمات التوصيل عند توفرها.

### 1. قبول الشروط ونطاق الخدمة
- باستخدام التطبيق أو إنشاء حساب فيه، يقر المستخدم بأنه اطلع على هذه الشروط ووافق على الالتزام بها.
- يعمل سبورجو كوسيط ومنصة رقمية لربط المستخدمين بالمحلات والأنشطة التجارية، ولا يُعد بائعاً للمنتجات ولا طرفاً في عقد البيع الذي يتم مباشرة بين المستخدم والمحل.
- يجوز لسبورجو إضافة خدمات أو تعديلها أو إيقاف بعضها وفق احتياجات التشغيل والتطوير، مع مراعاة إشعار المستخدم عند الاقتضاء.

### 2. إنشاء الحساب والتسجيل
- التسجيل متاح للأفراد والأنشطة التجارية وفق متطلبات التطبيق.
- يشترط تقديم الاسم ورقم هاتف ليبي صالح، وتأكيد الرقم من خلال رمز تحقق.
- يمكن للمستخدم تغيير رقم هاتفه مع الاحتفاظ بالحساب والبيانات والنقاط المكتسبة، وفق إجراءات التحقق التي تحددها سبورجو.
- يشترط ألا يقل عمر المستخدم عن 18 عاماً.
- يحق لسبورجو طلب تحديث البيانات أو التحقق من صحتها عند الضرورة.

### 3. التزامات المستخدم والسلوك المحظور
- يلتزم المستخدم بتقديم معلومات صحيحة ودقيقة عند إنشاء الحساب أو إرسال طلب بحث.
- يحظر استخدام التطبيق في النصب أو الغش أو التضليل أو تقديم معلومات كاذبة أو إساءة استخدام خدماته.
- يحظر تقديم مواصفات مضللة أو صور لا تمثل القطعة المطلوبة على نحو صحيح.
- لا يتيح التطبيق للمستخدم نشر إعلانات مستقلة أو محتوى تجاري من تلقاء نفسه.
- يحق لسبورجو حذف المحتوى المخالف أو المضلل، وتعليق الحساب مؤقتاً أو إغلاقه نهائياً عند مخالفة الشروط أو إساءة الاستخدام.
- يتم إشعار المستخدم بقرار التعليق أو الإغلاق وبيانات التواصل مع سبورجو.

### 4. تصفح المتاجر والعروض
- يمكن للمستخدم تصفح المتاجر والمنتجات والعروض المنشورة داخل التطبيق دون اشتراك.
- يمكن للمستخدم الاطلاع على الأسعار والمعلومات الأساسية المنشورة للمنتجات والعروض.
- تظهر بيانات العرض الأساسية، مثل السعر وحالة القطعة والموقع الجغرافي للمحل، بحسب المعلومات التي يوفرها التاجر.
- لا تظهر بيانات التواصل الخاصة بالمحل إلا بعد الاشتراك الذي يتيح كشف بيانات أصحاب العروض، أو خلال الفترة المجانية المحددة.
- يمكن للمستخدم التواصل المباشر مع المحل في مسار قطع الغيار وفق آلية التطبيق.

### 5. الاشتراكات والدفع
- تتوفر خدمة البحث العادي مقابل 10 د.ل لمدة سبعة أيام، وخدمة البحث الذكي مقابل 20 د.ل لمدة سبعة أيام.
- تبدأ مدة الاشتراك من تاريخ الدفع، ويكون التجديد يدوياً بناءً على رغبة المستخدم.
- تتيح فترة مجانية مدتها أربع ساعات للمستخدم معرفة أصحاب العروض وفق الضوابط التي تحددها سبورجو.
- لا يحق للمستخدم استرداد قيمة الاشتراك في حال عدم تلقي رد أو عدم توفر القطعة؛ إذ إن المقابل هو إتاحة خدمة البحث والوصول إلى العروض وبيانات المحلات وفق الباقة، وليس ضمان إتمام عملية شراء أو توفر المنتج.
- الاشتراك لا يعني ضمان شراء المنتج أو توفره أو ثبات سعره.

### 6. الطلبات وعروض الأسعار
- يلتزم المستخدم بتقديم وصف تفصيلي وصورة واضحة للقطعة المطلوبة كلما تطلبت طبيعة الطلب ذلك.
- يتحمل المستخدم مسؤولية صحة المعلومات والمواصفات والصور التي يقدمها.
- يرسل المستخدم طلباً واحداً عبر التطبيق، ويقوم النظام بإتاحته للمحلات ذات الصلة، ثم يستقبل المستخدم العروض الواردة.
- يحق للمستخدم إلغاء الطلب وإرسال طلب جديد، كما يحق له قبول العرض أو رفضه دون التزام بإتمام الشراء.
- مدة صلاحية العرض يحددها المحل، ويتعين على المستخدم مراعاة المدة الموضحة.
- لا يضمن سبورجو صحة السعر المقدم من المحل أو استمرار توفر القطعة، ويتعين على المستخدم التأكد من التفاصيل النهائية مباشرة مع المحل قبل الشراء.
- يستمر الطلب غير المكتمل لمدة سبعة أيام، ثم يُلغى وينتقل إلى قائمة العروض غير المكتملة في حساب المستخدم.
- يمكن ترحيل الطلب عند الاشتراك التالي وفق آلية التطبيق.

### 7. التواصل المباشر بين المستخدم والمحل
- بعد اشتراك المستخدم وإتاحة بيانات المحل، يختار المستخدم المحل الذي يرغب في التواصل معه.
- عند بدء التواصل المباشر، قد يحصل المحل على رقم هاتف المستخدم لغرض متابعة الطلب والتنسيق بشأن المنتج.
- بعد انتقال التواصل إلى الطرفين مباشرة، تتم المعاملة التجارية بينهما، ويتحمل كل طرف مسؤولية استخدام بيانات الاتصال في حدود الغرض المشروع والمتفق عليه.
- لا يجوز استخدام بيانات الاتصال لأغراض مضللة أو غير مرتبطة بالطلب أو بما يخالف القوانين.

### 8. التوصيل والاستلام
- يكون التوصيل من خلال المحل متى كانت لديه خدمة متاحة، وتكون الأولوية له في تنفيذ التوصيل.
- إذا لم تتوفر خدمة التوصيل لدى المحل، يجوز لسبورجو توفير أو تنسيق التوصيل متى كانت الإمكانية متاحة.
- يتحمل المستخدم تكلفة التوصيل، ويتم توضيحها له قبل تأكيد الخدمة.
- يتحمل الناقل مسؤولية فقدان المنتج أو تلفه أثناء وجوده في عهدته، سواء كان الناقل تابعاً للمحل أو من خلال خدمة تنسقها سبورجو، وفق سياسة التوصيل والقانون.
- يحق للمستخدم رفض استلام المنتج إذا ثبت أنه مخالف فعلياً للمواصفات التي طلبها، شريطة ألا يكون سبب المخالفة راجعاً إلى معلومات أو مواصفات خاطئة قدمها المستخدم.

### 9. دور سبورجو وحدود المسؤولية
- سبورجو وسيط رقمي يتيح بيئة للتواصل بين المستخدمين والمحلات، ولا يبيع المنتجات ولا يتقاضى قيمتها نيابة عن المحلات.
- تتم قيمة المنتجات والمعاملة التجارية مباشرة بين المستخدم والمحل.
- يتحمل المحل مسؤولية جودة القطعة ومطابقتها وصحة وصفها وسعرها وتوفرها، ويتحمل المستخدم مسؤولية التحقق من ملاءمة القطعة قبل إتمام الشراء.
- لا يضمن سبورجو صحة العروض أو استمرار توفر المنتجات أو الأسعار، ولا يضمن إتمام المعاملة التجارية بين الطرفين.
- يمكن للمستخدم تقديم شكوى إلى سبورجو بصفته مشغّل المنصة وبيئة التواصل، ولا يعني ذلك أن سبورجو طرف في البيع أو ملتزم بقيمة المنتج أو التعويض عنه، مع عدم الإخلال بالمسؤوليات التي يفرضها القانون.

### 10. النقاط والمكافآت
- قد ترتبط بعض العمليات أو الأنشطة داخل التطبيق بنظام نقاط يُسجل على حساب المستخدم.
- لا يجوز إنشاء حسابات متعددة للتحايل على نظام النقاط أو جمعها بصورة غير مشروعة.

### 11. الخصوصية والبيانات
- يجمع التطبيق البيانات الأساسية اللازمة لتقديم الخدمة، ومنها الاسم ورقم الهاتف.
- يجوز استخدام البيانات لأغراض تشغيل الخدمة وتحليلها وتطويرها، وفق سياسة الخصوصية.
- يجوز الاحتفاظ ببعض البيانات بعد حذف الحساب دون استخدامها، متى اقتضت متطلبات الحفظ أو الالتزامات القانونية ذلك.
- يجوز استخدام بيانات إحصائية غير شخصية أو مجهولة الهوية لأغراض التحليل والتطوير.
- لا يتيح سبورجو للمستخدم طلب نسخة من بياناته المسجلة وفق السياسة الحالية، مع مراعاة أي حقوق يقررها القانون واجب التطبيق.
- يمكن للمستخدم طلب حذف حسابه، وتتم معالجة الطلب وفق إجراءات الشركة والالتزامات القانونية المتعلقة بالاحتفاظ بالسجلات.
- يوافق المستخدم على تلقي الإشعارات والعروض الترويجية عبر التطبيق والرسائل النصية وواتساب. ويمكنه إلغاء الرسائل النصية وواتساب، بينما تبقى إشعارات التطبيق مفعلة وفق سياسة سبورجو.

### 12. تعديل الشروط وإنهاء الاستخدام
- يحق للشركة تعديل هذه الشروط أو تحديثها، مع إشعار المستخدمين بالتعديلات وفق الوسائل المعتمدة.
- استمرار المستخدم في استخدام التطبيق بعد سريان التعديلات يعد قبولاً بها، بالقدر الذي يسمح به القانون.

## الجزء الثاني: شروط وأحكام انضمام واستخدام سبورجو للمحلات والتجار (B2B)
تنظم هذه الشروط انضمام المحلات والأنشطة التجارية إلى سبورجو، واستخدامها لخدمات عرض المنتجات واستقبال طلبات العملاء وتقديم عروض الأسعار والاستفادة من الخدمات التسويقية والتوصيل.

### 1. التسجيل والتحقق من النشاط
- يشترط للانضمام أن يكون النشاط التجاري قائماً وحقيقياً ويمارس نشاطاً ذا صلة بالخدمات المتاحة في سبورجو.
- يقدم النشاط نموذج اشتراك ورقياً أو إلكترونياً وفق النموذج المعتمد للتحقق من بياناته وإدارته.
- يقر صاحب النشاط بوجود سجل تجاري والتراخيص اللازمة لممارسة النشاط، ولا يشترط في الوقت الحالي إرفاق نسخ منها، مع احتفاظ سبورجو بحق طلبها عند الضرورة.
- يقر مقدم الطلب بأنه صاحب النشاط أو المفوض قانوناً بالتوقيع عنه.
- يجوز اعتماد التطبيق على الهاتف الشخصي لصاحب المحل أو الشخص المخول وفق إجراءات التسجيل.
- يحق لسبورجو قبول أو رفض طلب الانضمام أو تعليق الحساب عند وجود أسباب تشغيلية أو مخالفة للشروط.
- يمكن للنشاط تسجيل أكثر من حساب أو فرع وفق اشتراك إجمالي، مع تطبيق الخصومات التي تحددها سبورجو.
- يتحمل التاجر المسؤولية عن صحة بيانات النشاط والفروع ووسائل الاتصال والمعلومات المقدمة.

### 2. الاشتراكات والباقات والخدمات
- تتوفر مدد اشتراك ربع سنوية ونصف سنوية وسنوية.
- تتضمن مستويات الاشتراك: عادي، واحترافي، ومتقدم.
- تحدد كل باقة الخدمات التسويقية ومزايا الظهور وأولوية الوصول إلى الطلبات وعدد المنتجات المسموح بنشرها.
- قد تشمل الباقات نشر المنتجات داخل التطبيق، وإرسال إشعارات ترويجية للمستخدمين، والنشر عبر منصات سبورجو الاجتماعية وفق تفاصيل كل باقة.
- يجوز توفير خدمات إضافية مدفوعة خارج نطاق الاشتراك الأساسي.
- لا يحق للتاجر استرداد قيمة الاشتراك بعد الدفع، ويجوز له طلب إلغاء الاشتراك وفق إجراءات الشركة، دون أن يترتب على الإلغاء استرداد المبلغ المدفوع.
- عند انتهاء الاشتراك تبقى بيانات التاجر محفوظة لدى سبورجو، لكنها لا تكون متاحة للمستخدمين، وتتوقف العروض تلقائياً.

### 3. عرض المنتجات وإدارة المتجر
- يجوز للتاجر عرض المنتجات التي يرغب في ترويجها أو تقديم عروض عليها ضمن حدود الباقة.
- يلتزم التاجر باستخدام صور حقيقية للمنتجات أو صور مصدرية تمثل المنتج المعروض تمثيلاً صحيحاً، ويتحمل مسؤولية صحة الصور والمعلومات.
- لا يشترط أن يعرض التاجر سعر كل منتج في صفحة المتجر، على أن يوضح السعر عند التواصل أو تقديم العرض بحسب مسار الخدمة.
- يلتزم التاجر بتحديد حالة القطعة بوضوح، مثل جديدة أو مستعملة أو غير ذلك من الحالات المعتمدة.
- يتحمل التاجر مسؤولية وصف المنتج ومواصفاته وحالته وكميته وسعره وأي معلومات ينشرها.
- يلتزم التاجر بتحديث حالة المنتج عند نفاده أو تغير الكمية المتوفرة أو تغير أي معلومة مؤثرة.
- يحق لسبورجو حذف أي منتج مخالف أو مضلل أو غير متوافق مع سياسات التطبيق.
- يحق للتاجر تعديل المنتجات أو حذفها وفق إمكانات التطبيق وشروط الباقة.
- يمكن للتاجر تحديد مناطق البيع أو نطاق الخدمة التي يغطيها.

### 4. طلبات العملاء وعروض الأسعار
- تصل طلبات المستخدمين إلى المحلات ذات الصلة من خلال نظام سبورجو، ويجوز للتاجر الاطلاع عليها وتقديم عرض وفق إمكاناته.
- لا يلتزم التاجر بالرد على كل طلب، على أن يلتزم بمدة الرد المستهدفة التي تعتمدها سبورجو عند تحديدها.
- يلتزم التاجر بصحة السعر والمواصفات والحالة والتوفر الواردة في العرض الذي يقدمه.
- يعد السعر الذي يقدمه التاجر التزاماً منه تجاه المستخدم خلال مدة صلاحية العرض التي يحددها، ما لم يطرأ سبب مشروع أو خطأ مادي واضح تتم معالجته وفق السياسة المعتمدة.
- يجوز للتاجر إلغاء العرض بعد تقديمه وفق ضوابط الإلغاء التي تعتمدها سبورجو.
- لا يجوز للتاجر التواصل مع المستخدم أو استخدام بياناته إلا بعد اختيار المستخدم التواصل معه أو إتاحة بياناته وفق آلية التطبيق.
- يتحمل المستخدم مسؤولية صحة مواصفات الطلب، ويتحمل التاجر مسؤولية صحة مواصفات القطعة التي يعرضها ومدى مطابقتها للعرض.
- يلتزم التاجر بتوضيح سياسة الاستبدال أو الاسترجاع، أو التصريح بعدم توفرها، قبل إتمام المعاملة.

### 5. التسويق والإعلانات والترويج
- تتيح سبورجو للتاجر نشر المنتجات داخل التطبيق وفق الباقة وعدد المنتجات المسموح به.
- قد يرسل التطبيق إشعاراً للمستخدمين بوجود منتجات جديدة في متجر التاجر وفق إعدادات الخدمة.
- تخضع الإشعارات الترويجية المباشرة (Push Notifications) للباقة المشترك بها التاجر أو لخدمة مدفوعة مستقلة.
- يجوز إتاحة استهداف شرائح أو مناطق جغرافية محددة عند توفر الإمكانات والبيانات التشغيلية المناسبة.
- يجوز للتاجر الموافقة على نشر عروضه عبر منصات سبورجو الاجتماعية.
- يحق لسبورجو تحرير صيغة الإعلان أو تعديل التصميم بما يلائم هوية المنصة، مع المحافظة على صحة المعلومات الأساسية المقدمة من التاجر.
- يلتزم التاجر بتوفير صور ومعلومات ومواد إعلانية صحيحة وكافية عن المنتج أو الخدمة.
- يحق لسبورجو رفض أي حملة أو منتج مخالف أو مضلل أو غير مناسب لسياسات المنصة.
- لا تضمن سبورجو عدداً محدداً من المشاهدات أو التفاعلات أو المبيعات أو فرص الظهور.
- يمكن للتاجر طلب إيقاف حملة إعلانية بعد الموافقة عليها وفق آلية الإيقاف المعتمدة.

### 6. التوصيل والمسؤولية التجارية
- يجوز للتاجر تقديم خدمة التوصيل للمنتجات التي يبيعها، وتكون الأولوية له متى كانت الخدمة متاحة.
- إذا لم تتوفر خدمة التوصيل لدى التاجر، يجوز لسبورجو توفير أو تنسيق التوصيل متى أمكن ذلك.
- يتحمل المستخدم طالب التوصيل تكلفته، ويتم إبلاغه بالتكلفة قبل تأكيد الخدمة.
- يلتزم التاجر بتجهيز المنتج وتسليمه في عبوة مناسبة وسليمة تحميه من التلف أو السقوط أثناء النقل.
- تتم عملية بيع المنتج والدفع بين التاجر والمستخدم مباشرة، ولا تحصل سبورجو قيمة المنتج نيابة عن التاجر.
- تخضع مسؤولية المنتج بعد التسليم، ومسؤولية الناقل، والمرتجعات والشكاوى للسياسات التفصيلية التي تعتمدها سبورجو والقوانين ذات الصلة.

### 7. المستحقات والعلاقة المالية
- يلتزم التاجر بسداد قيمة الاشتراك والخدمات الإضافية التي يطلبها وفق الأسعار المعتمدة.
- لا تستحق سبورجو عمولة على قيمة مبيعات المنتجات، وتتم المدفوعات الخاصة بالمنتجات مباشرة بين المستخدم والتاجر.
- قد تستحق سبورجو نسبة أو مقابلاً عن خدمات التوصيل التي توفرها أو تنسقها، وفق ما يتم الإعلان عنه قبل طلب الخدمة.
- لا يتحمل التاجر رسوماً إضافية خارج قيمة باقته إلا مقابل خدمات إضافية طلبها أو وافق عليها.
- يحق لسبورجو تعديل أسعار الباقات والخدمات، مع إشعار التجار بالتعديلات وفق الآلية المعتمدة.

### 8. حقوق التاجر والتزاماته
- يحق للتاجر الاستفادة من مزايا الباقة التي اشترك بها طوال مدة سريان الاشتراك، وفق حدود الخدمة وإمكاناتها.
- يحق للتاجر إدارة المنتجات والعروض وبيانات متجره وتعديلها أو حذفها وفق إمكانات التطبيق.
- يلتزم التاجر بالمحافظة على سرية بيانات الدخول وعدم تمكين غير المخولين من استخدام حسابه.
- يلتزم التاجر بعدم إساءة استخدام بيانات المستخدمين أو التواصل معهم خارج الغرض المرتبط بالطلب.
- يلتزم التاجر بالامتثال للقوانين والتراخيص والاشتراطات المنظمة لنشاطه، وبصحة المنتجات والمعلومات والإعلانات التي يقدمها.
- يحق لسبورجو اتخاذ الإجراءات المناسبة عند مخالفة التاجر للشروط، بما في ذلك إزالة المحتوى أو تعليق الحساب أو إنهاء الاشتراك.

### 9. انتهاء الاشتراك وإنهاء العلاقة
- عند انتهاء الاشتراك، تبقى بيانات التاجر محفوظة لدى سبورجو، لكنها تصبح غير متاحة للمستخدمين، وتتوقف العروض تلقائياً.
- يجوز للتاجر طلب إلغاء الاشتراك وفق إجراءات الشركة، ولا يترتب على ذلك استرداد المبلغ المدفوع.
- يجوز لسبورجو تعليق أو إنهاء حساب التاجر عند مخالفة الشروط أو تقديم بيانات أو منتجات مضللة أو إساءة استخدام المنصة.

### 10. البيانات والسرية
- يلتزم التاجر بتقديم بيانات صحيحة عن نشاطه وفروعه ووسائل الاتصال والمنتجات والخدمات.
- لا يجوز للتاجر استخدام بيانات المستخدم التي يحصل عليها من خلال سبورجو إلا لغرض متابعة الطلب أو تنفيذ المعاملة التي اختار المستخدم التواصل بشأنها.
- يلتزم التاجر بعدم بيع بيانات المستخدم أو مشاركتها أو استخدامها لأغراض تسويقية مستقلة دون أساس مشروع وموافقة لازمة.
- يجوز لسبورجو استخدام البيانات التشغيلية والإحصائية غير الشخصية أو مجهولة الهوية لتحليل الخدمة وتطويرها.

### 11. تعديل الشروط وتسوية النزاعات
- يحق للشركة تعديل هذه الشروط أو تحديثها، مع إشعار التاجر بالتعديلات وفق الوسائل المعتمدة.
- تخضع العلاقة بين الشركة والتاجر للقوانين الليبية.

## أحكام عامة مشتركة
- الجهة المالكة والمشغّلة للتطبيق هي شركة المجموعة الأولى، ويعود حق ملكية التطبيق والعلامة التجارية والحقوق الفكرية المرتبطة به إلى الشركة في شخص المدير العام، وفق المستندات القانونية المعتمدة.
- تخضع هذه الشروط للقوانين واللوائح النافذة في دولة ليبيا.
- يحق للشركة تعديل شروط الاستخدام مع إشعار المستخدمين والتجار بالتعديلات.
- لا تُفسر هذه الشروط على أنها تنشئ شراكة أو وكالة أو علاقة عمل بين سبورجو والمستخدم أو التاجر.
- لا يؤثر بطلان أي بند من هذه الشروط على بقية البنود، بالقدر الذي يسمح به القانون.`;

export const DEFAULT_TERMS_EN = `# Spurgo App Terms and Conditions of Use
These terms govern Spurgo's relationship with its users and merchants.
Owner and operator: First Group Company (شركة المجموعة الأولى).

## Definitions
- Spurgo: the Spurgo app and its related digital platforms and channels, operated by First Group Company.
- The Company: First Group Company, owner of the Spurgo app.
- User: any natural person who registers with, browses or uses the app's services.
- Merchant or Shop: a business or service provider that joins Spurgo to list products, receive requests or submit offers.
- Request: a search request a user sends through the app to receive offers from relevant shops.
- Offer: the price and details a shop provides in response to a user's request, or within its store in the app.

## Part One: Terms and Conditions for Users (B2C)
These terms govern individuals' use of the Spurgo app, including browsing stores and offers, sending search requests, subscribing to search services, contacting shops, and using delivery services where available.

### 1. Acceptance of Terms and Scope of Service
- By using the app or creating an account, the user confirms they have read these terms and agree to be bound by them.
- Spurgo acts as an intermediary and digital platform connecting users with shops and businesses. It is not a seller of products and is not a party to the sale, which takes place directly between the user and the shop.
- Spurgo may add, modify or discontinue services according to operational and development needs, notifying users where appropriate.

### 2. Account Creation and Registration
- Registration is open to individuals and businesses according to the app's requirements.
- A name and a valid Libyan phone number are required, and the number must be confirmed with a verification code.
- Users may change their phone number while keeping their account, data and earned points, subject to the verification procedures Spurgo sets.
- Users must be at least 18 years old.
- Spurgo may ask users to update their information, or may verify it, when necessary.

### 3. User Obligations and Prohibited Conduct
- Users must provide true and accurate information when creating an account or sending a search request.
- Using the app for fraud, cheating or deception, providing false information, or misusing its services is prohibited.
- Providing misleading specifications or images that do not accurately represent the requested part is prohibited.
- The app does not allow users to publish independent advertisements or commercial content on their own.
- Spurgo may remove violating or misleading content, and may suspend an account temporarily or close it permanently for breach of these terms or misuse.
- Users will be notified of any suspension or closure decision, along with Spurgo's contact details.

### 4. Browsing Stores and Offers
- Users can browse the stores, products and offers published in the app without a subscription.
- Users can view the prices and basic information published for products and offers.
- Basic offer details, such as price, part condition and the shop's location, are shown according to the information the merchant provides.
- A shop's contact details are shown only after a subscription that reveals who submitted the offers, or during the specified free period.
- Users can contact the shop directly in the spare-parts flow, according to the app's mechanism.

### 5. Subscriptions and Payment
- The standard search service costs 10 LYD for seven days, and the smart search service costs 20 LYD for seven days.
- The subscription period starts on the payment date, and renewal is manual, at the user's choice.
- A free period of four hours lets users see who submitted offers, under the rules Spurgo sets.
- Users are not entitled to a refund if they receive no reply or the part is unavailable, because what they pay for is access to the search service, offers and shop details according to their plan, not a guarantee that a purchase will be completed or that a product will be available.
- A subscription does not guarantee the purchase of a product, its availability or a fixed price.

### 6. Requests and Price Offers
- Users must provide a detailed description and a clear photo of the requested part whenever the nature of the request calls for it.
- Users are responsible for the accuracy of the information, specifications and images they provide.
- The user sends one request through the app, the system makes it available to relevant shops, and the user then receives their offers.
- Users may cancel a request and send a new one, and may accept or reject an offer without any obligation to buy.
- The validity period of an offer is set by the shop, and users must observe the stated period.
- Spurgo does not guarantee the accuracy of a shop's price or the continued availability of a part; users must confirm the final details directly with the shop before buying.
- An incomplete request stays open for seven days, then is cancelled and moved to the incomplete offers list in the user's account.
- A request can be carried over to the next subscription, according to the app's mechanism.

### 7. Direct Contact Between User and Shop
- After the user subscribes and the shop's details are made available, the user chooses which shop to contact.
- Once direct contact begins, the shop may receive the user's phone number to follow up on the request and coordinate on the product.
- Once contact moves directly between the two parties, the transaction takes place between them, and each party is responsible for using contact details only for the legitimate, agreed purpose.
- Contact details may not be used for misleading purposes, for purposes unrelated to the request, or in violation of the law.

### 8. Delivery and Receipt
- Delivery is handled by the shop when it offers the service, and the shop has priority in carrying it out.
- If the shop does not offer delivery, Spurgo may provide or arrange delivery when possible.
- The user bears the delivery cost, which is made clear before the service is confirmed.
- The carrier is responsible for loss of or damage to the product while in its custody, whether the carrier belongs to the shop or is arranged by Spurgo, in accordance with the delivery policy and the law.
- Users may refuse to accept a product if it is proven to actually differ from the specifications they requested, provided the difference is not due to incorrect information or specifications the user provided.

### 9. Spurgo's Role and Limits of Liability
- Spurgo is a digital intermediary that provides an environment for communication between users and shops. It does not sell products or collect their price on behalf of shops.
- Payment for products and the transaction itself take place directly between the user and the shop.
- The shop is responsible for the part's quality, conformity, accurate description, price and availability; the user is responsible for checking that the part is suitable before completing the purchase.
- Spurgo does not guarantee the accuracy of offers, the continued availability of products or prices, or the completion of any transaction between the two parties.
- Users may file a complaint with Spurgo as operator of the platform and communication environment. This does not make Spurgo a party to the sale or liable for the product's value or for compensation, without prejudice to any liability imposed by law.

### 10. Points and Rewards
- Some operations or activities in the app may be linked to a points system recorded on the user's account.
- Creating multiple accounts to game the points system, or collecting points unlawfully, is prohibited.

### 11. Privacy and Data
- The app collects the basic data needed to provide the service, including name and phone number.
- Data may be used to operate, analyse and improve the service, in accordance with the privacy policy.
- Some data may be retained, but not used, after an account is deleted where retention requirements or legal obligations require it.
- Non-personal or anonymised statistical data may be used for analysis and development.
- Under the current policy, Spurgo does not offer users a copy of their stored data, subject to any rights granted by applicable law.
- Users can request deletion of their account; the request is processed according to the Company's procedures and its legal record-keeping obligations.
- Users agree to receive notifications and promotional offers through the app, SMS and WhatsApp. They can opt out of SMS and WhatsApp messages, while in-app notifications remain active according to Spurgo's policy.

### 12. Changes to the Terms and End of Use
- The Company may amend or update these terms, notifying users of changes through the approved channels.
- Continued use of the app after changes take effect constitutes acceptance of them, to the extent permitted by law.

## Part Two: Terms and Conditions for Shops and Merchants (B2B)
These terms govern how shops and businesses join Spurgo and use it to list products, receive customer requests, submit price offers, and use marketing and delivery services.

### 1. Registration and Business Verification
- To join, the business must be genuine, operating, and active in a field related to the services available on Spurgo.
- The business submits a paper or electronic subscription form, using the approved form, so its details and management can be verified.
- The business owner confirms that the business holds a commercial register and the licences required to operate. Copies are not currently required, but Spurgo reserves the right to request them when necessary.
- The applicant confirms they are the business owner or are legally authorised to sign on its behalf.
- The app may be activated on the personal phone of the shop owner or an authorised person, according to the registration procedures.
- Spurgo may accept or reject an application, or suspend an account, for operational reasons or breach of these terms.
- A business may register more than one account or branch under a combined subscription, with discounts set by Spurgo.
- The merchant is responsible for the accuracy of the business, branch and contact details and any other information provided.

### 2. Subscriptions, Plans and Services
- Subscriptions are available for three, six or twelve months.
- Subscription tiers are Standard, Professional and Advanced.
- Each plan sets the marketing services, visibility benefits, priority access to requests and the number of products that may be listed.
- Plans may include listing products in the app, sending promotional notifications to users, and posting on Spurgo's social media channels, according to each plan's details.
- Additional paid services may be offered outside the basic subscription.
- Merchants are not entitled to a refund after payment. They may request cancellation according to the Company's procedures, but cancellation does not entitle them to a refund.
- When a subscription ends, the merchant's data stays stored with Spurgo but is no longer visible to users, and offers stop automatically.

### 3. Product Listings and Store Management
- Merchants may list the products they want to promote or make offers on, within the limits of their plan.
- Merchants must use real product photos, or source images that accurately represent the listed product, and are responsible for the accuracy of images and information.
- Merchants do not have to show the price of every product on their store page, but must state the price when contacted or when making an offer, depending on the service flow.
- Merchants must clearly state the part's condition, such as new, used or another approved condition.
- Merchants are responsible for the description, specifications, condition, quantity, price and any other information they publish about a product.
- Merchants must update a product's status when it sells out, when the available quantity changes, or when any material information changes.
- Spurgo may remove any product that is non-compliant, misleading or inconsistent with the app's policies.
- Merchants may edit or delete products according to the app's capabilities and the plan's terms.
- Merchants may set the sales areas or service coverage they serve.

### 4. Customer Requests and Price Offers
- User requests reach relevant shops through Spurgo's system. Merchants may view them and submit an offer according to their capabilities.
- Merchants are not required to reply to every request, but must meet the target response time Spurgo sets once it is defined.
- Merchants are responsible for the accuracy of the price, specifications, condition and availability stated in their offers.
- A price a merchant offers is a commitment to the user for the offer's validity period set by the merchant, unless a legitimate reason or an obvious material error arises, which is handled under the approved policy.
- Merchants may cancel an offer after submitting it, under the cancellation rules Spurgo sets.
- Merchants may not contact a user or use their data unless the user chooses to contact them or their details are made available through the app's mechanism.
- The user is responsible for the accuracy of the request's specifications; the merchant is responsible for the accuracy of the offered part's specifications and how well it matches the offer.
- Merchants must state their exchange or return policy, or state that none is offered, before completing a transaction.

### 5. Marketing, Advertising and Promotion
- Spurgo lets merchants list products in the app according to their plan and the number of products allowed.
- The app may notify users when a merchant's store has new products, according to the service settings.
- Direct promotional notifications (push notifications) depend on the merchant's plan or on a separate paid service.
- Targeting of specific segments or geographic areas may be offered when the capabilities and operational data allow.
- Merchants may agree to have their offers posted on Spurgo's social media channels.
- Spurgo may edit an ad's wording or design to suit the platform's identity, while keeping the merchant's essential information accurate.
- Merchants must provide accurate and sufficient images, information and advertising material about the product or service.
- Spurgo may reject any campaign or product that is non-compliant, misleading or unsuitable under the platform's policies.
- Spurgo does not guarantee any specific number of views, interactions, sales or impressions.
- Merchants may ask to stop an advertising campaign after it has been approved, through the approved procedure.

### 6. Delivery and Commercial Responsibility
- Merchants may offer delivery for the products they sell, and have priority when the service is available.
- If the merchant does not offer delivery, Spurgo may provide or arrange it when possible.
- The user who requests delivery bears its cost and is told the cost before the service is confirmed.
- Merchants must prepare and hand over products in suitable, sound packaging that protects them from damage or falls during transport.
- The sale and payment take place directly between the merchant and the user; Spurgo does not collect the product's price on the merchant's behalf.
- Responsibility for the product after delivery, carrier liability, returns and complaints are governed by Spurgo's detailed policies and the applicable laws.

### 7. Fees and Financial Relationship
- Merchants must pay for their subscription and any additional services they request, at the approved prices.
- Spurgo takes no commission on product sales; payments for products are made directly between the user and the merchant.
- Spurgo may charge a percentage or fee for delivery services it provides or arranges, as announced before the service is requested.
- Merchants pay no fees beyond their plan's price, except for additional services they request or approve.
- Spurgo may change plan and service prices, notifying merchants of changes through the approved procedure.

### 8. Merchant Rights and Obligations
- Merchants are entitled to the benefits of their plan for the whole subscription period, within the service's limits and capabilities.
- Merchants may manage, edit or delete their products, offers and store details according to the app's capabilities.
- Merchants must keep their login details confidential and must not allow unauthorised people to use their account.
- Merchants must not misuse users' data or contact users for purposes unrelated to the request.
- Merchants must comply with the laws, licences and requirements that govern their business, and are responsible for the accuracy of the products, information and ads they provide.
- Spurgo may take appropriate action if a merchant breaches these terms, including removing content, suspending the account or ending the subscription.

### 9. End of Subscription and Termination
- When a subscription ends, the merchant's data stays stored with Spurgo but is no longer visible to users, and offers stop automatically.
- Merchants may request cancellation according to the Company's procedures; this does not entitle them to a refund.
- Spurgo may suspend or terminate a merchant's account for breach of these terms, for providing misleading data or products, or for misuse of the platform.

### 10. Data and Confidentiality
- Merchants must provide accurate information about their business, branches, contact details, products and services.
- Merchants may use user data obtained through Spurgo only to follow up on the request or complete the transaction the user chose to contact them about.
- Merchants must not sell or share user data, or use it for independent marketing, without a legitimate basis and the necessary consent.
- Spurgo may use non-personal or anonymised operational and statistical data to analyse and improve the service.

### 11. Changes to the Terms and Dispute Resolution
- The Company may amend or update these terms, notifying merchants of changes through the approved channels.
- The relationship between the Company and the merchant is governed by Libyan law.

## General Provisions
- The owner and operator of the app is First Group Company. Ownership of the app, the trademark and the related intellectual property belongs to the Company, represented by its General Manager, under the approved legal documents.
- These terms are governed by the laws and regulations in force in Libya.
- The Company may amend these terms of use, notifying users and merchants of the changes.
- Nothing in these terms creates a partnership, agency or employment relationship between Spurgo and any user or merchant.
- If any provision of these terms is found invalid, the remaining provisions stay in effect to the extent permitted by law.`;

@Injectable()
export class LegalService implements OnModuleInit {
  private readonly logger = new Logger(LegalService.name);

  constructor(
    @InjectRepository(SystemConfig)
    private readonly configRepository: Repository<SystemConfig>,
  ) {}

  async onModuleInit() {
    await this.seedDefaultLegal();
  }

  private async seedDefaultLegal(): Promise<void> {
    await this.ensureConfig('legal.privacy_policy.ar', DEFAULT_PRIVACY_AR);
    await this.ensureConfig('legal.privacy_policy.en', DEFAULT_PRIVACY_EN);
    await this.ensureConfig('legal.terms_of_service.ar', DEFAULT_TERMS_AR);
    await this.ensureConfig('legal.terms_of_service.en', DEFAULT_TERMS_EN);
    await this.ensureConfig('legal.privacy_policy.updatedAt', new Date().toISOString());
    await this.ensureConfig('legal.terms_of_service.updatedAt', new Date().toISOString());
    await this.replaceFirstTerms();
  }

  // ponytail: one-time swap to the client's Dec 2026 terms. Runs only while the stored text still has the
  // first default's title, so it never overwrites terms an admin wrote.
  private async replaceFirstTerms(): Promise<void> {
    try {
      const ar = await this.configRepository.findOne({ where: { key: 'legal.terms_of_service.ar' } });
      if (!ar?.value.startsWith('# شروط الاستخدام والخدمة لمنصة سبورجو')) return;
      await this.configRepository.save([
        { key: 'legal.terms_of_service.ar', value: DEFAULT_TERMS_AR },
        { key: 'legal.terms_of_service.en', value: DEFAULT_TERMS_EN },
        { key: 'legal.terms_of_service.updatedAt', value: new Date().toISOString() },
      ]);
      this.logger.log('Replaced the first default terms of service with the current text');
    } catch (e: any) {
      this.logger.error(`Error replacing terms of service: ${e.message}`);
    }
  }

  private async ensureConfig(key: string, defaultValue: string): Promise<void> {
    try {
      const exists = await this.configRepository.findOne({ where: { key } });
      if (!exists) {
        await this.configRepository.save({ key, value: defaultValue });
      }
    } catch (e: any) {
      this.logger.error(`Error ensuring legal config for ${key}: ${e.message}`);
    }
  }

  async getPrivacyPolicy() {
    const ar = await this.configRepository.findOne({ where: { key: 'legal.privacy_policy.ar' } });
    const en = await this.configRepository.findOne({ where: { key: 'legal.privacy_policy.en' } });
    const updated = await this.configRepository.findOne({ where: { key: 'legal.privacy_policy.updatedAt' } });

    return {
      contentAr: ar?.value || DEFAULT_PRIVACY_AR,
      contentEn: en?.value || DEFAULT_PRIVACY_EN,
      updatedAt: updated?.value || new Date().toISOString(),
    };
  }

  async getTermsOfService() {
    const ar = await this.configRepository.findOne({ where: { key: 'legal.terms_of_service.ar' } });
    const en = await this.configRepository.findOne({ where: { key: 'legal.terms_of_service.en' } });
    const updated = await this.configRepository.findOne({ where: { key: 'legal.terms_of_service.updatedAt' } });

    return {
      contentAr: ar?.value || DEFAULT_TERMS_AR,
      contentEn: en?.value || DEFAULT_TERMS_EN,
      updatedAt: updated?.value || new Date().toISOString(),
    };
  }

  async getAllForAdmin() {
    const privacy = await this.getPrivacyPolicy();
    const terms = await this.getTermsOfService();

    return {
      privacyPolicyAr: privacy.contentAr,
      privacyPolicyEn: privacy.contentEn,
      privacyUpdatedAt: privacy.updatedAt,
      termsOfServiceAr: terms.contentAr,
      termsOfServiceEn: terms.contentEn,
      termsUpdatedAt: terms.updatedAt,
    };
  }

  async updateLegal(data: {
    privacyPolicyAr?: string;
    privacyPolicyEn?: string;
    termsOfServiceAr?: string;
    termsOfServiceEn?: string;
  }) {
    const now = new Date().toISOString();

    if (data.privacyPolicyAr !== undefined) {
      await this.configRepository.save({ key: 'legal.privacy_policy.ar', value: data.privacyPolicyAr });
      await this.configRepository.save({ key: 'legal.privacy_policy.updatedAt', value: now });
    }
    if (data.privacyPolicyEn !== undefined) {
      await this.configRepository.save({ key: 'legal.privacy_policy.en', value: data.privacyPolicyEn });
      await this.configRepository.save({ key: 'legal.privacy_policy.updatedAt', value: now });
    }
    if (data.termsOfServiceAr !== undefined) {
      await this.configRepository.save({ key: 'legal.terms_of_service.ar', value: data.termsOfServiceAr });
      await this.configRepository.save({ key: 'legal.terms_of_service.updatedAt', value: now });
    }
    if (data.termsOfServiceEn !== undefined) {
      await this.configRepository.save({ key: 'legal.terms_of_service.en', value: data.termsOfServiceEn });
      await this.configRepository.save({ key: 'legal.terms_of_service.updatedAt', value: now });
    }

    return {
      success: true,
      message: 'تم تحديث الشروط والسياسات بنجاح.',
      updatedAt: now,
    };
  }
}

