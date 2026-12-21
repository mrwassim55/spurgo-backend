import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/web/web_shell.dart';
import '../controllers/staff_controller.dart';
import '../widgets/staff_matches_tab.dart';
import '../widgets/staff_profile_tab.dart';
import '../widgets/agent_requests_tab.dart';

class StaffDashboardScreen extends StatefulWidget {
  const StaffDashboardScreen({super.key});

  @override
  State<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  static const _orange = Color(0xFFFF7A00);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);

  late final StaffController _controller;
  int get _currentIndex => _controller.tabIndex.value;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(StaffController());
  }

  void _setTab(int index) => _controller.tabIndex.value = index;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: _line, width: 1.2)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.1,
                  child: SizedBox(
                    height: 40,
                    child: Row(
                      children: [
                        // 1. Spurgo square mark tile (matches SpurgoTopBar)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.asset(
                            'lib/assets/spurgo_mark_tile.png',
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 10),

                        // 2. Title + live status
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'spurgo_agent'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.cairo(
                                  color: _ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                  height: 1.15,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF16A34A),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'connected'.tr,
                                    style: GoogleFonts.cairo(
                                      color: const Color(0xFF16A34A),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10.5,
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // 3. Refresh square button (matches SpurgoTopBar squares)
                        Obx(() {
                          final busy = _controller.isRequestsLoading.value ||
                              _controller.isMatchesLoading.value;
                          return _topSquare(
                            onTap: busy ? null : _controller.refreshAll,
                            child: busy
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: _orange,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded,
                                    size: 20, color: _ink),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        body: Obx(() => IndexedStack(
          index: _currentIndex,
          children: [
            AgentRequestsTab(controller: _controller),
            StaffMatchesTab(controller: _controller),
            StaffProfileTab(controller: _controller, onSelectTab: _setTab),
          ],
        )),
        bottomNavigationBar: isDesktopWeb(context) ? null : Obx(() {
          final reqCount = _controller.requests.length;
          final matchCount = _controller.matches.length;
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: const Border(top: BorderSide(color: _line, width: 1.2)),
              boxShadow: [
                BoxShadow(
                  color: _ink.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    _buildNavItem(
                      index: 0,
                      icon: Icons.assignment_rounded,
                      unselectedIcon: Icons.assignment_outlined,
                      label: 'agent_requests'.tr,
                      badge: reqCount,
                    ),
                    _buildNavItem(
                      index: 1,
                      icon: Icons.sync_alt_rounded,
                      unselectedIcon: Icons.sync_alt_rounded,
                      label: 'system_matches'.tr,
                      badge: matchCount,
                    ),
                    _buildNavItem(
                      index: 2,
                      icon: Icons.person_rounded,
                      unselectedIcon: Icons.person_outline_rounded,
                      label: 'profile'.tr,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _topSquare({required VoidCallback? onTap, required Widget child}) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: _line, width: 1.2),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(child: child),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData unselectedIcon,
    required String label,
    int badge = 0,
  }) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => _setTab(index),
        splashColor: _orange.withOpacity(0.08),
        highlightColor: Colors.transparent,
        child: Center(
          heightFactor: 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 3),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFFFF7ED) : Colors.transparent,
              borderRadius: BorderRadius.circular(5),
              border: isSelected
                  ? Border.all(color: const Color(0xFFFFEDD5), width: 1)
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 56,
                  height: 28,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        isSelected ? icon : unselectedIcon,
                        color: isSelected ? _orange : _muted,
                        size: 22,
                      ),
                      if (badge > 0)
                        PositionedDirectional(
                          top: -3,
                          end: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 0.5),
                            decoration: BoxDecoration(
                              color: isSelected ? _orange : _ink,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '$badge',
                              style: GoogleFonts.cairo(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? _orange : _muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
