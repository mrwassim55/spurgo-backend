part of 'profile_screen.dart';

// Desktop layout of the account page; phones keep the single column in profile_screen.dart.

const _orange = Color(0xFFFF7A00);
const _red = Color(0xFFDC2626);

extension _ProfileWeb on ProfileScreen {
  Widget _web() => Obx(() {
        final user = controller.currentUser.value;
        final customer = user?.role == 'customer';
        return WebPage(
          title: _tr('my_account', 'My account', 'حسابي'),
          sideFirst: true,
          side: [_webSummary(user)],
          main: [
            if (customer) _webUnlock(user?.searchCredits ?? 0),
            _webInfo(user),
            _webLinks(customer),
            if (user?.role != 'admin') _webDelete(),
          ],
        );
      });

  String _webPlace(UserModel? user) {
    final places = Get.find<LibyaLocationRepository>();
    return [places.getCityName(user?.region, user?.city), places.getRegionName(user?.region)]
        .where((s) => s.isNotEmpty)
        .join('، ');
  }

  Widget _webSummary(UserModel? user) => Container(
        padding: const EdgeInsets.all(24),
        decoration: webBox(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: SafeNetworkAvatar(
                url: user?.avatar,
                radius: 52,
                fallbackIcon: Icons.person_rounded,
                iconColor: _orange,
                iconSize: 52,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user?.fullName ?? _tr('guest_user', 'Valued Customer', 'عميل محترم'),
              textAlign: TextAlign.center,
              style: webText(19, webInk, FontWeight.w800, 1.3),
            ),
            const SizedBox(height: 2),
            Text(
              user?.email ?? user?.phoneNumber ?? '',
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: webText(13, webMuted),
            ),
            const SizedBox(height: 20),
            _webButton(Icons.edit_outlined, _tr('edit_profile', 'Edit Profile', 'تعديل الملف الشخصي'),
                () => Get.toNamed(AppRoutes.editProfile)),
            const SizedBox(height: 10),
            _webButton(Icons.logout_rounded, _tr('log_out', 'Log Out', 'تسجيل الخروج'), _confirmLogout, color: _red),
          ],
        ),
      );

  Widget _webButton(IconData icon, String label, VoidCallback onTap, {Color color = webInk}) => SizedBox(
        height: 42,
        child: OutlinedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 17, color: color),
          label: Text(label, style: webText(13, color, FontWeight.w700)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: webLine),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      );

  /// Searches already paid for and not used yet, with the way to buy one.
  Widget _webUnlock(int paid) => Container(
        padding: const EdgeInsets.all(24),
        decoration: webBox(border: const Color(0xFFFFEDD5)).copyWith(color: const Color(0xFFFFF7ED)),
        child: Row(
          children: [
            const Icon(Icons.lock_open_rounded, color: _orange, size: 36),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('unlock_offer'.tr, style: webText(16, webInk, FontWeight.w800)),
                  Text(paid > 0 ? 'unlock_paid_left'.trParams({'count': '$paid'}) : 'unlock_offer_desc'.tr,
                      style: webText(13, webMuted)),
                ],
              ),
            ),
            SizedBox(
              height: 44,
              child: ElevatedButton(
                onPressed: () => Get.toNamed(AppRoutes.choosePlan),
                child: Text(_tr('see_price', 'See the price', 'عرض السعر'),
                    style: webText(13.5, Colors.white, FontWeight.w800)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _orange,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _webInfo(UserModel? user) {
    Widget field(String label, String? value, {bool ltr = false}) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: webText(12, webMuted)),
              const SizedBox(height: 2),
              Text(
                value == null || value.trim().isEmpty ? _tr('not_added', 'Not added', 'غير مضاف') : value,
                textDirection: ltr && value != null && value.isNotEmpty ? TextDirection.ltr : null,
                style: webText(14.5, webInk, FontWeight.w700),
              ),
            ],
          ),
        );
    return WebSection(
      title: _tr('personal_info', 'Personal information', 'المعلومات الشخصية'),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          field(_tr('full_name', 'Full name', 'الاسم الكامل'), user?.fullName),
          const SizedBox(width: 16),
          field(_tr('email', 'Email', 'البريد الإلكتروني'), user?.email, ltr: true),
        ]),
        const Divider(height: 33, color: webSoft),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          field(_tr('phone', 'Phone', 'رقم الهاتف'), user?.phoneNumber, ltr: true),
          const SizedBox(width: 16),
          field(_tr('city_region', 'City', 'المدينة'), _webPlace(user)),
        ]),
      ]),
    );
  }

  Widget _webLinks(bool customer) {
    Widget link(IconData icon, String title, String subtitle, String route) =>
        WebLinkCard(icon, title, subtitle, () => Get.toNamed(route));
    return WebSection(
      title: _tr('account_settings', 'Account Settings', 'إعدادات الحساب'),
      child: GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 560, mainAxisExtent: 76, mainAxisSpacing: 12, crossAxisSpacing: 12),
        children: [
          if (customer)
            link(Icons.history_rounded, _tr('requests_history', 'Requests History', 'سجل الطلبات'),
                _tr('requests_history_desc', 'Your past requests and their status', 'طلباتك السابقة وحالتها'), AppRoutes.requestHistory),
          link(Icons.headset_mic_outlined, _tr('contact_support', 'Contact Support', 'التواصل مع الدعم'),
              _tr('contact_support_desc', 'Questions and problems', 'للأسئلة والمشاكل'), AppRoutes.support),
          link(Icons.description_outlined, _tr('terms_conditions', 'Terms & Conditions', 'الشروط والأحكام'),
              _tr('terms_desc', 'The rules for using Spurgo', 'قواعد استخدام المنصة'), AppRoutes.terms),
          link(Icons.shield_outlined, _tr('privacy_policy', 'Privacy Policy', 'سياسة الخصوصية'),
              _tr('privacy_desc', 'How your data is used', 'كيف نستخدم بياناتك'), AppRoutes.privacy),
        ],
      ),
    );
  }

  Widget _webDelete() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        decoration: webBox(),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_tr('delete_account', 'Delete My Account', 'حذف حسابي'), style: webText(14, webInk, FontWeight.w800)),
                  Text(_tr('delete_account_desc', 'Permanently delete your account and data', 'حذف حسابك وبياناتك نهائياً'),
                      style: webText(12, webMuted)),
                ],
              ),
            ),
            TextButton(
              onPressed: _confirmDelete,
              child: Text(_tr('delete', 'Delete', 'حذف'), style: webText(13.5, _red, FontWeight.w800)),
            ),
          ],
        ),
      );
}
