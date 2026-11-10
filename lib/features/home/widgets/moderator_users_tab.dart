import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/common_widgets.dart';
import '../controllers/moderator_controller.dart';

class ModeratorUsersTab extends StatefulWidget {
  final ModeratorController controller;

  const ModeratorUsersTab({super.key, required this.controller});

  @override
  State<ModeratorUsersTab> createState() => _ModeratorUsersTabState();
}

class _ModeratorUsersTabState extends State<ModeratorUsersTab> {
  String _selectedRoleFilter = 'all';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Smart Search Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: widget.controller.userSearchController,
              onChanged: (value) {
                widget.controller.triggerUserSearch(value);
              },
              style: GoogleFonts.cairo(
                fontSize: 13,
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'search_by_name_email_phone'.tr,
                hintStyle: GoogleFonts.cairo(
                  color: const Color(0xFF94A3B8),
                  fontSize: 12,
                ),
                prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFFF7A00), size: 20),
                suffixIcon: Obx(() {
                  final isQueryNotEmpty = widget.controller.userSearchQuery.value.isNotEmpty;
                  return isQueryNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, color: Color(0xFF94A3B8), size: 18),
                          onPressed: () {
                            widget.controller.userSearchController.clear();
                            widget.controller.triggerUserSearch('');
                          },
                        )
                      : const SizedBox.shrink();
                }),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ),

        // Role Filter Chips Row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Row(
            children: [
              _buildFilterChip('all', 'الجميع'),
              const SizedBox(width: 6),
              _buildFilterChip('customer', 'العملاء'),
              const SizedBox(width: 6),
              _buildFilterChip('supplier', 'الموردون'),
              const SizedBox(width: 6),
              _buildFilterChip('moderator', 'المشرفون'),
              const SizedBox(width: 6),
              _buildFilterChip('staff', 'الموظفون'),
            ],
          ),
        ),

        const SizedBox(height: 4),

        // Users List
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => widget.controller.loadUsers(refresh: true),
            color: const Color(0xFFFF7A00),
            child: Obx(() {
              if (widget.controller.users.isEmpty && widget.controller.isUsersLoading.value) {
                return const LoadingWidget();
              }

              // Local role filtering
              final filteredUsers = widget.controller.users.where((user) {
                final role = (user['role'] ?? 'customer').toString().toLowerCase();
                if (_selectedRoleFilter == 'all') return true;
                if (_selectedRoleFilter == 'customer') return role == 'customer';
                if (_selectedRoleFilter == 'supplier') return role == 'supplier';
                if (_selectedRoleFilter == 'moderator') return role == 'moderator';
                if (_selectedRoleFilter == 'staff') return role == 'staff' || role == 'admin';
                return true;
              }).toList();

              if (filteredUsers.isEmpty) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.45,
                    alignment: Alignment.center,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off_rounded, size: 56, color: Color(0xFFCBD5E1)),
                          const SizedBox(height: 12),
                          Text(
                            widget.controller.userSearchQuery.value.isEmpty
                                ? 'لا يوجد مستخدمون حالياً في هذه الفئة'
                                : 'no_users_found_matching'.trParams({'query': widget.controller.userSearchQuery.value}),
                            style: GoogleFonts.cairo(
                              color: const Color(0xFF64748B),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                itemCount: filteredUsers.length + 1,
                itemBuilder: (context, index) {
                  if (index < filteredUsers.length) {
                    final user = filteredUsers[index];
                    final String name = user['fullName'] ?? 'مستخدم';
                    final String email = user['email'] ?? '';
                    final String role = user['role'] ?? 'customer';
                    final int points = user['points'] ?? 0;
                    final String rawPhone = user['phoneNumber'] ?? '';
                    final String formattedPhone = rawPhone.replaceAll('+', '').trim();
                    final String? specializations = user['specializations'] as String?;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: InkWell(
                        onTap: () => _showUserOptionsSheet(context, user),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Role Avatar Icon
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: _getRoleColor(role).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: _getRoleColor(role).withOpacity(0.2)),
                                ),
                                child: Icon(
                                  _getRoleIcon(role),
                                  color: _getRoleColor(role),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              // User Details Column
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Row 1: Name + Role Tag
                                    Wrap(
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        Text(
                                          name,
                                          style: GoogleFonts.cairo(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: const Color(0xFF0F172A),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: _getRoleColor(role).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            _getRoleArabicLabel(role),
                                            style: GoogleFonts.cairo(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: _getRoleColor(role),
                                            ),
                                          ),
                                        ),
                                        if (user['isActive'] == false)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEF2F2),
                                              border: Border.all(color: const Color(0xFFFEE2E2)),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              'معطل',
                                              style: GoogleFonts.cairo(
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                                color: const Color(0xFFEF4444),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    // Row 2: Email (One line with ellipsis)
                                    Row(
                                      children: [
                                        const Icon(Icons.mail_outline_rounded, size: 12, color: Color(0xFF94A3B8)),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            email,
                                            style: GoogleFonts.cairo(
                                              fontSize: 11,
                                              color: const Color(0xFF64748B),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    // Row 3: Phone Number
                                    if (formattedPhone.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(Icons.phone_outlined, size: 12, color: Color(0xFF94A3B8)),
                                          const SizedBox(width: 4),
                                          Directionality(
                                            textDirection: TextDirection.ltr,
                                            child: Text(
                                              '+$formattedPhone',
                                              style: GoogleFonts.cairo(
                                                fontSize: 11,
                                                color: const Color(0xFF94A3B8),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                    // Row 4: Specializations (Suppliers)
                                    if (role == 'supplier' && specializations != null && specializations.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF0FDF4),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: const Color(0xFFDCFCE7)),
                                        ),
                                        child: Text(
                                          'التخصصات: $specializations',
                                          style: GoogleFonts.cairo(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF16A34A),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Trailing: Points & Arrow
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF7ED),
                                      border: Border.all(color: const Color(0xFFFFEDD5)),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.stars_rounded, color: Color(0xFFFF7A00), size: 12),
                                        const SizedBox(width: 3),
                                        Text(
                                          '$points نقطة',
                                          style: GoogleFonts.cairo(
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFFFF7A00),
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Icon(
                                    Icons.chevron_left_rounded,
                                    color: Color(0xFFCBD5E1),
                                    size: 18,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  } else {
                    return Obx(() {
                      if (!widget.controller.hasMoreUsers.value) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Text(
                              'showing_all_users_count'.trParams({'count': widget.controller.totalUsersCount.value.toString()}),
                              style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 12),
                            ),
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: widget.controller.isUsersLoading.value
                              ? const CircularProgressIndicator(color: Color(0xFFFF7A00))
                              : SizedBox(
                                  width: 160,
                                  height: 38,
                                  child: OutlinedButton(
                                    onPressed: () => widget.controller.loadUsers(),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Color(0xFFFF7A00)),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                    ),
                                    child: Text(
                                      'see_more'.tr,
                                      style: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ),
                                ),
                        ),
                      );
                    });
                  }
                },
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final isSelected = _selectedRoleFilter == key;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedRoleFilter = key;
        });
      },
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF7A00) : Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  String _getRoleArabicLabel(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'مسؤول';
      case 'moderator':
        return 'مشرف';
      case 'staff':
        return 'موظف';
      case 'supplier':
        return 'مورد';
      default:
        return 'عميل';
    }
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return const Color(0xFFDC2626);
      case 'moderator':
        return const Color(0xFFFF7A00);
      case 'staff':
        return const Color(0xFF2563EB);
      case 'supplier':
        return const Color(0xFF16A34A);
      default:
        return const Color(0xFF64748B);
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Icons.admin_panel_settings_rounded;
      case 'moderator':
        return Icons.shield_outlined;
      case 'staff':
        return Icons.badge_outlined;
      case 'supplier':
        return Icons.storefront_rounded;
      default:
        return Icons.person_outline_rounded;
    }
  }

  void _showUserOptionsSheet(BuildContext context, dynamic user) {
    final String name = user['fullName'] ?? 'مستخدم';
    final String email = user['email'] ?? '';
    final String phone = user['phoneNumber'] ?? '';
    final String role = user['role'] ?? 'customer';
    final int points = user['points'] ?? 0;
    final String userId = user['id'] ?? '';
    final String specializations = user['specializations'] ?? '';

    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _getRoleColor(role).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _getRoleColor(role).withOpacity(0.2)),
                    ),
                    child: Icon(_getRoleIcon(role), color: _getRoleColor(role), size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          email,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: const Color(0xFF64748B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (phone.isNotEmpty)
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '+${phone.replaceAll('+', '').trim()}',
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                color: const Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _getRoleColor(role).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _getRoleArabicLabel(role),
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: _getRoleColor(role),
                      ),
                    ),
                  ),
                ],
              ),
              if (role == 'supplier' && specializations.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFDCFCE7)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome_motion_outlined, color: Color(0xFF16A34A), size: 14),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'التخصصات: $specializations',
                          style: GoogleFonts.cairo(color: const Color(0xFF16A34A), fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              const SizedBox(height: 12),
              
              Text(
                'account_actions'.tr,
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF94A3B8),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),

              _buildActionTile(
                icon: Icons.stars_rounded,
                title: 'adjust_points_balance'.tr,
                subtitle: 'current_balance_pts'.trParams({'points': points.toString()}),
                iconColor: const Color(0xFFFF7A00),
                onTap: () {
                  Get.back();
                  _showPointsAdjustDialog(context, userId, name, points);
                },
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        leading: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF0F172A)),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF64748B)),
        ),
        trailing: const Icon(Icons.chevron_left_rounded, color: Color(0xFF94A3B8), size: 18),
        onTap: onTap,
      ),
    );
  }

  void _showPointsAdjustDialog(BuildContext context, String userId, String userName, int currentPoints) {
    final textController = TextEditingController(text: currentPoints.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: Row(
            children: [
              const Icon(Icons.stars_rounded, color: Color(0xFFFF7A00), size: 24),
              const SizedBox(width: 8),
              Text('adjust_points'.tr, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${'set_points_balance_for'.tr} $userName:', style: GoogleFonts.cairo(fontSize: 13)),
              const SizedBox(height: 14),
              TextField(
                controller: textController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  labelText: 'points_balance_label'.tr,
                  labelStyle: GoogleFonts.cairo(color: const Color(0xFFFF7A00), fontSize: 12),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('cancel'.tr, style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () {
                final pointsVal = int.tryParse(textController.text);
                if (pointsVal != null && pointsVal >= 0) {
                  Navigator.pop(context);
                  widget.controller.updatePoints(userId, pointsVal);
                } else {
                  Get.snackbar('invalid_input'.tr, 'enter_valid_points'.tr);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                elevation: 0,
              ),
              child: Text('save_changes'.tr, style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
