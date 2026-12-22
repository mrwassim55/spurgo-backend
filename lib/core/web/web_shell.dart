import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../features/auth/controllers/auth_controller.dart';
import '../../features/home/controllers/admin_controller.dart';
import '../../features/home/controllers/dashboard_controller.dart';
import '../../features/home/controllers/moderator_controller.dart';
import '../../features/home/controllers/staff_controller.dart';
import '../../routes/app_routes.dart';
import '../utils/app_storage.dart';
import '../widgets/common_widgets.dart';
import '../widgets/spurgo_top_bar.dart';

// The web app is the phone app plus this file. On a wide browser window the pages keep their own
// navigator and sit next to a fixed sidebar and header; on a phone-size window, and in the Android
// and iOS apps, nothing here is used.

const _orange = Color(0xFFFF7A00);
const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF64748B);
const _line = Color(0xFFE2E8F0);
const _pageBg = Color(0xFFF8FAFC);

// The landing page's colours, for the pages before sign-in.
const _warmInk = Color(0xFF16130F);
const _sand = Color(0xFFF6F2EB);
const _sandLine = Color(0xFFE7E0D4);

/// True when the sidebar is (or would be) on screen: screens drop their own top bar and bottom tabs.
bool isDesktopWeb(BuildContext context) => kIsWeb && MediaQuery.sizeOf(context).width >= 900;

/// Fonts and logo, loaded while the loading screen is still up. Without this the first frames show Arabic as
/// empty boxes, and the page jumps when the real font arrives.
Future<void> preloadFirstPage() async {
  for (final weight in FontWeight.values.where((w) => w.value >= 400)) {
    GoogleFonts.cairo(fontWeight: weight);
  }
  final logo = Completer<void>();
  void done() => logo.isCompleted ? null : logo.complete();
  const AssetImage('lib/assets/spurgo_mark_tile.png')
      .resolve(ImageConfiguration.empty)
      .addListener(ImageStreamListener((_, __) => done(), onError: (_, __) => done()));
  try {
    await Future.wait([GoogleFonts.pendingFonts(), logo.future]).timeout(const Duration(seconds: 8));
  } catch (_) {
    // Slow or failed download: start anyway, they appear when they arrive.
  }
}

/// Pages before sign-in: a form on a card under the landing page's navbar, without the sidebar.
const _authPages = {
  AppRoutes.splash,
  AppRoutes.onboarding,
  AppRoutes.login,
  AppRoutes.registerCustomer,
  AppRoutes.registerSupplier,
  AppRoutes.forgotPassword,
  AppRoutes.forgotPasswordOtp,
  AppRoutes.resetPassword,
  AppRoutes.otpVerification,
};

/// Text-heavy pages that use a comfortable reading width on desktop web.
const _readingWidthPages = {
  AppRoutes.terms,
  AppRoutes.privacy,
};

/// Lists and grids use the width; every other page (forms, details, text) stays a readable column.
const _widePages = {
  AppRoutes.dashboard,
  AppRoutes.marketplace,
  AppRoutes.workshops,
  AppRoutes.scrapyards,
  AppRoutes.myStore,
  AppRoutes.manageOffers,
  AppRoutes.offersHub,
  AppRoutes.requestHistory,
  AppRoutes.profile,
  AppRoutes.support,
  AppRoutes.workshopDetails,
  AppRoutes.scrapyardDetails,
  AppRoutes.scrapyardCar,
  AppRoutes.choosePlan,
  AppRoutes.createRequestStep1,
};

/// Wide too, but they need the page before them, so they cannot be opened on their own.
const _wideSteps = {AppRoutes.createRequestStep2, AppRoutes.createRequestStep3, AppRoutes.createRequestSuccess};

/// Page the browser was on when it loaded (refresh, bookmark, link from the landing page).
/// Every load still starts at the splash, which restores the session first; then this is opened.
class WebLink {
  WebLink._();

  static Uri? _start;

  /// Pages that can be opened on their own. The others need data from the page before them.
  static const _signedIn = {
    ..._widePages,
    AppRoutes.notifications,
    AppRoutes.editProfile,
    AppRoutes.terms,
    AppRoutes.privacy,
    AppRoutes.workspaceSetup,
    AppRoutes.workshopShare,
    AppRoutes.workshopMessages,
  };
  static const _signedOut = {
    AppRoutes.login,
    AppRoutes.onboarding,
    AppRoutes.registerCustomer,
    AppRoutes.registerSupplier,
    AppRoutes.forgotPassword,
    AppRoutes.terms,
    AppRoutes.privacy,
  };

  /// Call before runApp.
  static Future<void> capture() async {
    if (!kIsWeb) return;
    _start = Uri.tryParse(Uri.base.fragment);
    await SystemNavigator.routeInformationUpdated(uri: Uri.parse(AppRoutes.splash), replace: true);
  }

  static int get tab => int.tryParse(_start?.queryParameters['tab'] ?? '') ?? 0;

  /// The page to open after the session check, once; null on phones or when there is nothing to restore.
  static String? take({required bool signedIn}) {
    final path = _start?.path;
    _start = null;
    if (path == AppRoutes.dashboard) return null;
    // What these show came from the list, so a refresh goes back there.
    if (signedIn && path == AppRoutes.workshopDetails) return AppRoutes.workshops;
    if (signedIn && (path ?? '').startsWith(AppRoutes.scrapyardDetails)) return AppRoutes.scrapyards;
    return (signedIn ? _signedIn : _signedOut).contains(path) ? path : null;
  }
}

/// The tab a dashboard opens on (passed with the route, e.g. after a refresh), kept within its tabs.
int initialTab(int tabCount) {
  final args = Get.arguments;
  final tab = args is Map ? args['initialIndex'] : null;
  return tab is int && tab > 0 && tab < tabCount ? tab : 0;
}

/// Follows the navigator for the sidebar: which page is on top, and whether a dialog or sheet covers it.
class WebShellObserver extends NavigatorObserver {
  static final instance = WebShellObserver();

  final page = AppRoutes.splash.obs;
  final scrim = Rx<Color?>(null);
  final _routes = <Route<dynamic>>[];

  bool get hasDashboard => _routes.any((r) => r.settings.name == AppRoutes.dashboard);

  @override
  void didPush(Route route, Route? previousRoute) => _update(() => _routes.add(route));
  @override
  void didPop(Route route, Route? previousRoute) => _update(() => _routes.remove(route));
  @override
  void didRemove(Route route, Route? previousRoute) => _update(() => _routes.remove(route));
  @override
  void didReplace({Route? newRoute, Route? oldRoute}) => _update(() {
        final i = oldRoute == null ? -1 : _routes.indexOf(oldRoute);
        if (newRoute == null) return;
        i < 0 ? _routes.add(newRoute) : _routes[i] = newRoute;
      });

  void _update(VoidCallback change) {
    if (!kIsWeb) return;
    change();
    // The navigator reports while it builds, when nothing may be marked for rebuild.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final top = _routes.lastOrNull;
      scrim.value = top is ModalRoute && top is! PageRoute ? top.barrierColor : null;
      page.value = _routes.whereType<PageRoute>().lastOrNull?.settings.name ?? AppRoutes.splash;
      syncUrl();
    });
    SchedulerBinding.instance.scheduleFrame();
  }

  /// Keeps the address bar on something a refresh can reopen: the dashboard carries its tab, and pages
  /// opened without a route name (their class name would show) leave the dashboard's address.
  void syncUrl() {
    final known = Get.routeTree.routes.any((r) => r.name == page.value);
    final tab = _tabOf(_role)?.call() ?? 0;
    SystemNavigator.routeInformationUpdated(
      uri: known && page.value != AppRoutes.dashboard
          ? Uri.parse(page.value)
          : Uri(path: AppRoutes.dashboard, queryParameters: tab > 0 ? {'tab': '$tab'} : null),
      replace: true,
    );
  }
}

String? get _role => Get.isRegistered<AuthController>() ? Get.find<AuthController>().currentUser.value?.role : null;

/// Reads the selected dashboard tab of a role; null until that dashboard has been opened.
int Function()? _tabOf(String? role) {
  switch (role) {
    case 'admin':
      return Get.isRegistered<AdminController>() ? () => Get.find<AdminController>().selectedViewIndex.value : null;
    case 'moderator':
      return Get.isRegistered<ModeratorController>()
          ? () => Get.find<ModeratorController>().selectedViewIndex.value
          : null;
    case 'staff':
      return Get.isRegistered<StaffController>() ? () => Get.find<StaffController>().tabIndex.value : null;
    default:
      return Get.isRegistered<DashboardController>() ? () => Get.find<DashboardController>().currentIndex : null;
  }
}

void _setTab(String? role, int index) {
  switch (role) {
    case 'admin':
      Get.find<AdminController>().selectedViewIndex.value = index;
    case 'moderator':
      Get.find<ModeratorController>().selectedViewIndex.value = index;
    case 'staff':
      Get.find<StaffController>().tabIndex.value = index;
    default:
      Get.find<DashboardController>().changeIndex(index);
  }
}

/// The plans page shown once after the first sign-in has no dashboard under it. Leaving it through the
/// sidebar counts as "skip", or every refresh would show it again.
void _leavePlans() => Get.find<AuthController>().markPlansAsSeen();

/// Opens a dashboard tab from any page.
void _openTab(String? role, int index) {
  if (!WebShellObserver.instance.hasDashboard) {
    _leavePlans();
    Get.offAllNamed(AppRoutes.dashboard, arguments: {'initialIndex': index});
    return;
  }
  Get.until((r) => r.settings.name == AppRoutes.dashboard);
  _setTab(role, index);
}

/// Opens a page straight on top of the dashboard, so moving around the sidebar never piles pages up.
void _openPage(String route) {
  if (WebShellObserver.instance.page.value == route) return;
  if (WebShellObserver.instance.hasDashboard) {
    Get.until((r) => r.settings.name == AppRoutes.dashboard);
    Get.toNamed(route);
  } else {
    _leavePlans();
    Get.offAllNamed(AppRoutes.dashboard);
    SchedulerBinding.instance.addPostFrameCallback((_) => Get.toNamed(route));
  }
}

/// Every page change in the browser: a short fade, with the page centred at its reading width.
class WebPageTransition extends CustomTransition {
  @override
  Widget buildTransition(BuildContext context, Curve? curve, Alignment? alignment, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final name = ModalRoute.of(context)?.settings.name;
    final maxWidth = _authPages.contains(name)
        ? double.infinity // AuthLook.padding sets the width, so the whole page scrolls
        : _widePages.contains(name) || _wideSteps.contains(name)
            ? 1600.0
            : _readingWidthPages.contains(name)
                ? 760.0
                : 540.0;
    return FadeTransition(
      opacity: animation,
      child: ColoredBox(
        color: _authPages.contains(name) ? _sand : _pageBg,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
        ),
      ),
    );
  }
}

/// Sidebar + header around the app's navigator ([child]).
class WebShell extends StatefulWidget {
  final Widget child;
  const WebShell({super.key, required this.child});

  @override
  State<WebShell> createState() => _WebShellState();
}

class _WebShellState extends State<WebShell> {
  // Same element whatever surrounds it, so resizing the window never resets the open page.
  final _contentKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final content = KeyedSubtree(key: _contentKey, child: widget.child);
    final isDesktop = isDesktopWeb(context);

    return Material(
      color: _pageBg,
      child: Obx(() {
        final page = WebShellObserver.instance.page.value;
        final role = _role;
        // Watched here so the address follows every tab change, including links inside the pages.
        _tabOf(role)?.call();
        SchedulerBinding.instance.addPostFrameCallback((_) => WebShellObserver.instance.syncUrl());

        if (!isDesktop || page == AppRoutes.splash) return content;
        if (_authPages.contains(page)) {
          return Stack(children: [
            Positioned.fill(child: content),
            Positioned(top: 0, left: 0, right: 0, child: _AuthNavbar(isLogin: page == AppRoutes.login)),
          ]);
        }
        final isInternal = role == 'admin' || role == 'moderator' || role == 'staff';
        return Row(children: [
          _Scrim(child: _Sidebar(role: role, page: page)),
          Expanded(
            child: Column(children: [
              // Staff screens have their own titled bar.
              if (!isInternal) const _Scrim(child: SpurgoTopBar.desktopHeader()),
              Expanded(child: content),
            ]),
          ),
        ]);
      }),
    );
  }
}

/// Dialogs open inside the page area; this dims the sidebar and header with them, and blocks their clicks.
class _Scrim extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  const _Scrim({required this.child, this.borderRadius});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final color = WebShellObserver.instance.scrim.value;
      return AbsorbPointer(
        absorbing: color != null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          foregroundDecoration: BoxDecoration(color: color ?? Colors.transparent, borderRadius: borderRadius),
          child: child,
        ),
      );
    });
  }
}

class _NavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int? tab;
  final String? route;
  const _NavItem.tab(this.tab, this.icon, this.selectedIcon, this.label) : route = null;
  const _NavItem.page(this.route, this.icon, this.selectedIcon, this.label) : tab = null;
}

class _Sidebar extends StatelessWidget {
  final String? role;
  final String page;
  const _Sidebar({required this.role, required this.page});

  static bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');
  static String _t(String ar, String en) => _isAr ? ar : en;

  List<_NavItem> get _main => switch (role) {
        'admin' => [
            _NavItem.tab(0, Icons.dashboard_outlined, Icons.dashboard_rounded, 'bottom_home'.tr),
            _NavItem.tab(1, Icons.people_alt_outlined, Icons.people_alt_rounded, 'users_management'.tr),
            _NavItem.tab(6, Icons.verified_user_outlined, Icons.verified_user_rounded, 'verify_new_suppliers'.tr),
            _NavItem.tab(3, Icons.alt_route_rounded, Icons.alt_route_rounded, 'track_matches'.tr),
            _NavItem.tab(4, Icons.flag_outlined, Icons.flag_rounded, 'flags_screen'.tr),
            _NavItem.tab(2, Icons.person_add_alt_outlined, Icons.person_add_alt_1_rounded,
                _t('إضافة موظف / مشرف', 'Add staff')),
            _NavItem.tab(5, Icons.settings_outlined, Icons.settings_rounded, 'system_settings'.tr),
          ],
        'moderator' => [
            _NavItem.tab(0, Icons.dashboard_outlined, Icons.dashboard_rounded, 'bottom_home'.tr),
            _NavItem.tab(1, Icons.people_alt_outlined, Icons.people_alt_rounded, 'users_management'.tr),
            _NavItem.tab(4, Icons.verified_user_outlined, Icons.verified_user_rounded, 'verify_new_suppliers'.tr),
            _NavItem.tab(2, Icons.sync_alt_outlined, Icons.sync_alt_rounded, 'assigned_matches'.tr),
            _NavItem.tab(3, Icons.flag_outlined, Icons.flag_rounded, 'flags_screen'.tr),
          ],
        'staff' => [
            _NavItem.tab(0, Icons.assignment_outlined, Icons.assignment_rounded, 'agent_requests'.tr),
            _NavItem.tab(1, Icons.sync_alt_outlined, Icons.sync_alt_rounded, 'system_matches'.tr),
            _NavItem.tab(2, Icons.person_outline_rounded, Icons.person_rounded, 'profile'.tr),
          ],
        'supplier' => [
            _NavItem.tab(0, Icons.home_outlined, Icons.home_rounded, 'bottom_home'.tr),
            _NavItem.tab(1, Icons.people_alt_outlined, Icons.people_alt_rounded, 'bottom_demands'.tr),
            _NavItem.tab(2, Icons.local_shipping_outlined, Icons.local_shipping_rounded, 'bottom_track'.tr),
            _NavItem.page(AppRoutes.manageOffers, Icons.sell_outlined, Icons.sell_rounded, 'bottom_offers'.tr),
          ],
        _ => [
            _NavItem.tab(0, Icons.home_outlined, Icons.home_rounded, 'bottom_home'.tr),
            _NavItem.tab(1, Icons.storefront_outlined, Icons.storefront_rounded, 'bottom_marketplace'.tr),
            _NavItem.tab(2, Icons.sell_outlined, Icons.sell_rounded, 'bottom_offers'.tr),
            _NavItem.tab(3, Icons.assignment_outlined, Icons.assignment_rounded, 'bottom_my_requests'.tr),
            _NavItem.page(AppRoutes.workshops, Icons.handyman_outlined, Icons.handyman_rounded,
                _t('الورش', 'Workshops')),
            _NavItem.page(AppRoutes.scrapyards, Icons.car_repair_outlined, Icons.car_repair_rounded,
                _t('الروابش', 'Scrapyards')),
          ],
      };

  List<_NavItem> get _account {
    if (role == 'admin' || role == 'moderator' || role == 'staff') return const [];
    final type = Get.find<AuthController>().currentUser.value?.supplierType;
    final isWorkshop = role == 'supplier' && type == 'workshop';
    final isScrapyard = role == 'supplier' && type == 'scrapyard';
    return [
      if (isWorkshop || isScrapyard)
        _NavItem.page(AppRoutes.workspaceSetup, Icons.location_on_outlined, Icons.location_on_rounded,
            isWorkshop ? _t('موقع الورشة', 'Workshop location') : _t('الموقع والسيارات', 'Location & cars')),
      if (isWorkshop) ...[
        _NavItem.page(AppRoutes.workshopMessages, Icons.mail_outline_rounded, Icons.mail_rounded,
            _t('رسائل الورشة', 'Messages')),
        _NavItem.page(AppRoutes.workshopShare, Icons.share_outlined, Icons.share_rounded,
            _t('مشاركة الورشة', 'Share workshop')),
      ],
      _NavItem.page(
          AppRoutes.support, Icons.headset_mic_outlined, Icons.headset_mic_rounded, _t('الدعم والمساعدة', 'Support')),
      if (role == 'supplier')
        _NavItem.tab(3, Icons.grid_view_outlined, Icons.grid_view_rounded, _t('حسابي', 'My account'))
      else
        _NavItem.page(AppRoutes.profile, Icons.person_outline_rounded, Icons.person_rounded, _t('حسابي', 'My account')),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final account = _account;
    return Container(
      width: 248,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: BorderDirectional(end: BorderSide(color: _line, width: 1.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset('lib/assets/spurgo_mark_tile.png', width: 40, height: 40),
              ),
              const SizedBox(width: 10),
              Text('Spurgo',
                  style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w900, color: _orange, height: 1.2)),
            ]),
          ),
          if (role == null || role == 'customer')
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: FilledButton.icon(
                onPressed: () => _openPage(AppRoutes.createRequestStep1),
                style: FilledButton.styleFrom(
                  backgroundColor: _orange,
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text('request_part_btn'.tr,
                    style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w800)),
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              children: [
                for (final item in _main) _tile(item),
                if (account.isNotEmpty) ...[
                  const Divider(height: 25, color: _line),
                  for (final item in account) _tile(item),
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: _line),
          _userFooter(),
        ],
      ),
    );
  }

  Widget _tile(_NavItem item) {
    return Obx(() {
      final current = WebShellObserver.instance.page.value;
      final selected = item.route != null
          ? current == item.route || current.startsWith('${item.route}/details')
          : current == AppRoutes.dashboard && (_tabOf(role)?.call() ?? 0) == item.tab;
      final color = selected ? _orange : const Color(0xFF334155);
      return Semantics(
        button: true,
        selected: selected,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Material(
            color: selected ? const Color(0xFFFFF7ED) : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: BorderSide(color: selected ? const Color(0xFFFFEDD5) : Colors.transparent),
            ),
            child: InkWell(
              onTap: () => item.route != null ? _openPage(item.route!) : _openTab(role, item.tab!),
              hoverColor: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(children: [
                  Icon(selected ? item.selectedIcon : item.icon, size: 21, color: selected ? _orange : _muted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                            fontSize: 14,
                            height: 1.5,
                            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                            color: color)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _userFooter() {
    return Obx(() {
      final auth = Get.find<AuthController>();
      final user = auth.currentUser.value;
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 8, 10),
        child: Row(children: [
          SafeNetworkAvatar(url: user?.avatar, radius: 18, fallbackIcon: Icons.person_rounded),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.fullName ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w800, color: _ink, height: 1.4)),
                Text(user?.email ?? user?.phoneNumber ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(fontSize: 11, color: _muted, height: 1.4)),
              ],
            ),
          ),
          Semantics(
            label: 'logout'.tr,
            child: IconButton(
              onPressed: auth.isLoading.value ? null : auth.logout,
              icon: const Icon(Icons.logout_rounded, size: 19, color: Color(0xFFE11D48)),
            ),
          ),
        ]),
      );
    });
  }
}

/// The landing page's navbar, so the two read as one site.
/// ponytail: a copy of landing/src/app/components/nav with its texts and colours; change both together.
class _AuthNavbar extends StatelessWidget {
  final bool isLogin;
  const _AuthNavbar({required this.isLogin});

  static const _links = [
    ('how', 'كيف يعمل', 'How it works'),
    ('features', 'المزايا', 'Features'),
    ('pricing', 'الباقات', 'Pricing'),
    ('reviews', 'الآراء', 'Reviews'),
    ('faq', 'الأسئلة', 'FAQ'),
  ];

  static void _openSite(String path) => launchUrl(Uri.base.resolve(path), webOnlyWindowName: '_self');

  static TextStyle _text(double size, FontWeight weight, Color color) =>
      GoogleFonts.cairo(fontSize: size, fontWeight: weight, color: color, height: 1.2);

  @override
  Widget build(BuildContext context) {
    const t = _Sidebar._t;
    final isAr = _Sidebar._isAr;
    final radius = BorderRadius.circular(32);
    // Between 900 and 1040 px there is no room for both buttons next to the links.
    final showDownload = isLogin || MediaQuery.sizeOf(context).width >= 1040;

    final logo = InkWell(
      onTap: () => _openSite('/'),
      borderRadius: BorderRadius.circular(10),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset('lib/assets/spurgo_mark_tile.png', width: 36, height: 36),
        ),
        const SizedBox(width: 11),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t('سبورغو', 'Spurgo'), style: _text(20, FontWeight.w800, _warmInk).copyWith(height: 1.05)),
            const SizedBox(height: 2),
            Text(t('قطع غيار بذكاء', 'Smart Car Parts'), style: _text(11, FontWeight.w700, const Color(0xFFE05300))),
          ],
        ),
      ]),
    );

    // Not a Tooltip: those need the navigator's overlay, and this sits above the navigator.
    final language = Semantics(
      label: isAr ? 'English' : 'العربية',
      child: Material(
        color: _sand,
        shape: const CircleBorder(side: BorderSide(color: _sandLine)),
        child: InkWell(
          onTap: _toggleLanguage,
          customBorder: const CircleBorder(),
          child: SizedBox.square(
            dimension: 40,
            child: Center(child: Text(isAr ? 'EN' : 'ع', style: _text(13, FontWeight.w800, _warmInk))),
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: _Scrim(
            borderRadius: radius,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: const [BoxShadow(color: Color(0x2E14100A), blurRadius: 34, spreadRadius: -14, offset: Offset(0, 12))],
              ),
              child: Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: radius, side: const BorderSide(color: _sandLine)),
                child: Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    logo,
                    Row(children: [
                      for (final (id, ar, en) in _links)
                        TextButton(
                          onPressed: () => _openSite('/#$id'),
                          style: TextButton.styleFrom(
                            foregroundColor: _warmInk,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            minimumSize: Size.zero,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(t(ar, en), style: _text(15, FontWeight.w700, _warmInk)),
                        ),
                    ]),
                    Row(children: [
                      language,
                      if (!isLogin) ...[
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => Get.offAllNamed(AppRoutes.login),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _warmInk,
                            side: const BorderSide(color: _sandLine),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            minimumSize: const Size(0, 42),
                            visualDensity: VisualDensity.standard,
                            shape: const StadiumBorder(),
                          ),
                          child: Text('sign_in'.tr, style: _text(15, FontWeight.w700, _warmInk)),
                        ),
                      ],
                      if (showDownload) ...[
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () => _openSite('/#download'),
                          style: FilledButton.styleFrom(
                            backgroundColor: _warmInk,
                            foregroundColor: _sand,
                            padding: const EdgeInsets.symmetric(horizontal: 22),
                            minimumSize: const Size(0, 42),
                            visualDensity: VisualDensity.standard,
                            shape: const StadiumBorder(),
                          ),
                          child: Row(children: [
                            Text(t('حمّل مجاناً', 'Get it free'), style: _text(15, FontWeight.w700, _sand)),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 16), // mirrors itself in Arabic
                          ]),
                        ),
                      ],
                    ]),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _toggleLanguage() async {
  final nextLang = _Sidebar._isAr ? 'en' : 'ar';
  await AppStorage.setString('language_code', nextLang);
  await Get.updateLocale(Locale(nextLang));
}

/// A photo from front/web/img (not the assets: the phone apps never show it). Fills its space, which is there before
/// the photo arrives.
class WebPhoto extends StatelessWidget {
  final String file;
  final Alignment alignment;
  const WebPhoto(this.file, {super.key, this.alignment = Alignment.center});

  /// Downloads a photo a later page will show.
  static void preload(BuildContext context, String file) =>
      precacheImage(NetworkImage('img/$file'), context, onError: (_, __) {});

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: _sandLine,
        // Positioned, so the photo's own size never stretches what is around it.
        child: Stack(children: [
          const SizedBox.expand(),
          Positioned.fill(
            child: Image.network(
              'img/$file',
              fit: BoxFit.cover,
              alignment: alignment,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              frameBuilder: (_, image, frame, __) => AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 300),
                child: image,
              ),
            ),
          ),
        ]),
      );
}

/// How the sign-in and sign-up pages look in a wide browser window: the landing page's warm background, white cards
/// and round buttons, orange only on the main one. On phones every value is the app's usual one.
class AuthLook {
  final Size _window;
  final bool minimal;
  AuthLook.of(BuildContext context)
      : _window = MediaQuery.sizeOf(context),
        minimal = isDesktopWeb(context);

  /// Height the navbar takes at the top; pages scroll under it.
  static const navSpace = 96.0;

  /// The same, for messages shown at the top of the page.
  static double get bannerSpace =>
      kIsWeb && Get.width >= 900 && _authPages.contains(WebShellObserver.instance.page.value) ? navSpace : 0;

  /// Width of the navbar, and of pages as wide as it.
  double get width => math.min(_window.width - 48, 1240);

  Color get accent => minimal ? _warmInk : _orange;

  /// Outline of the chosen card.
  Color get picked => minimal ? _orange.withValues(alpha: 0.55) : _orange;
  Color get tint => minimal ? const Color(0xFFFBF9F6) : const Color(0xFFFFF7ED);
  Color get page => minimal ? _sand : _pageBg;

  /// Input fields.
  Color get fill => minimal ? const Color(0xFFFBF9F6) : _pageBg;
  Color get line => minimal ? const Color(0xFFDDD4C6) : _line;
  double get radius => minimal ? 14 : 6;
  TextAlign get titleAlign => minimal ? TextAlign.start : TextAlign.center;
  CrossAxisAlignment get column => minimal ? CrossAxisAlignment.start : CrossAxisAlignment.center;

  static final webCard = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(28),
    border: Border.all(color: _sandLine),
    boxShadow: const [BoxShadow(color: Color(0x2414100A), blurRadius: 48, spreadRadius: -22, offset: Offset(0, 20))],
  );
  BoxDecoration card(BoxDecoration phone) => minimal ? webCard : phone;
  EdgeInsets cardPadding(EdgeInsets phone) => minimal ? const EdgeInsets.all(36) : phone;

  static const _formWidth = 680.0;
  bool get _photoFits => minimal && _window.width >= 1240;
  double get _side => (_window.width - width) / 2;

  /// The long sign-up forms: in the middle, or beside the photo of [withPhoto] when the window has room for it.
  EdgeInsetsGeometry formPadding(EdgeInsets phone) => _photoFits
      ? EdgeInsetsDirectional.fromSTEB(_side, navSpace + 40, _side + width - _formWidth, 40)
      : padding(phone, width: _formWidth, long: true);

  /// Adds a photo that stays in place while the form scrolls.
  Widget withPhoto(String file, Widget form) => !_photoFits
      ? form
      : Stack(children: [
          Positioned.fill(child: form),
          PositionedDirectional(
            end: _side,
            top: navSpace + 40,
            bottom: 32,
            width: width - _formWidth - 24,
            // The mouse wheel scrolls the form from here too.
            child: IgnorePointer(child: ClipRRect(borderRadius: BorderRadius.circular(28), child: WebPhoto(file))),
          ),
        ]);

  /// Keeps the form [width] wide in the middle of a browser window. Short forms all start at the same height;
  /// [long] ones start near the top.
  EdgeInsets padding(EdgeInsets phone, {double width = 480, bool long = false}) {
    if (!kIsWeb) return phone;
    final side = math.max(phone.left, (_window.width - width) / 2);
    final top = !minimal ? phone.top : navSpace + (long ? 40 : ((_window.height - navSpace - 600) / 2).clamp(24.0, 120.0));
    return EdgeInsets.fromLTRB(side, top, side, minimal ? 40 : phone.bottom);
  }
}
