import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/common_widgets.dart';
import '../controllers/admin_controller.dart';
import '../../../core/services/libya_location_repository.dart';

class AdminUsersTab extends StatefulWidget {
  final AdminController controller;

  const AdminUsersTab({super.key, required this.controller});

  @override
  State<AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends State<AdminUsersTab> {
  String _selectedRoleFilter = 'all';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Smart Search Bar Container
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
                hintText: 'البحث باسم المستخدم، البريد، أو رقم الهاتف...',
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

        // Role Filter Chips Horizontal Row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Row(
            children: [
              _buildFilterChip('all', 'الجميع'),
              const SizedBox(width: 6),
              _buildFilterChip('customer', 'العملاء (المشترون)'),
              const SizedBox(width: 6),
              _buildFilterChip('supplier', 'الموردون (التجار)'),
              const SizedBox(width: 6),
              _buildFilterChip('staff', 'الموظفون والمشرفون'),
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

              // Filter users locally based on role filter chip
              final filteredUsers = widget.controller.users.where((user) {
                final role = (user['role'] ?? 'customer').toString().toLowerCase();
                if (_selectedRoleFilter == 'all') return true;
                if (_selectedRoleFilter == 'customer') return role == 'customer';
                if (_selectedRoleFilter == 'supplier') return role == 'supplier';
                if (_selectedRoleFilter == 'staff') return role == 'staff' || role == 'moderator' || role == 'admin';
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
                                : 'لا يوجد مستخدمون يطابقون: ${widget.controller.userSearchQuery.value}',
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
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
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
                              // Role Icon Avatar (Right side in RTL)
                              Container(
                                width: 44,
                                height: 44,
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
                              // User Info Column
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Top Row: User Name & Role Badge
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
                                    // Email Row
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
                                    if (formattedPhone.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(Icons.phone_outlined, size: 12, color: Color(0xFF94A3B8)),
                                          const SizedBox(width: 4),
                                          Text(
                                            formattedPhone,
                                            style: GoogleFonts.cairo(
                                              fontSize: 11,
                                              color: const Color(0xFF94A3B8),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Trailing Column: Points & Arrow (Left side in RTL)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (role == 'customer') ...[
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
                                  ],
                                  const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFCBD5E1), size: 12),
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
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              'عرض جميع المستخدمين (${widget.controller.totalUsersCount.value})',
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF94A3B8),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: widget.controller.isUsersLoading.value
                              ? const CircularProgressIndicator(color: Color(0xFFFF7A00))
                              : Container(
                                  width: double.infinity,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7ED),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFFF7A00)),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFFF7A00).withOpacity(0.08),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: InkWell(
                                    onTap: () => widget.controller.loadUsers(),
                                    borderRadius: BorderRadius.circular(6),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.add_circle_outline_rounded, color: Color(0xFFFF7A00), size: 18),
                                        const SizedBox(width: 8),
                                        Text(
                                          'عرض المزيد من المستخدمين',
                                          style: GoogleFonts.cairo(
                                            color: const Color(0xFFFF7A00),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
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
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRoleFilter = key;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF7A00) : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF7A00).withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return const Color(0xFFEF4444);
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
    switch (role) {
      case 'admin':
        return Icons.admin_panel_settings_rounded;
      case 'moderator':
        return Icons.shield_outlined;
      case 'staff':
        return Icons.badge_outlined;
      case 'supplier':
        return Icons.storefront_rounded;
      default:
        return Icons.person_outline;
    }
  }

  String _getRoleArabicLabel(String role) {
    switch (role) {
      case 'admin':
        return 'مدير النظام';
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

  void _showUserOptionsSheet(BuildContext context, dynamic user) {
    final String name = user['fullName'] ?? 'مستخدم';
    final String email = user['email'] ?? '';
    final String phone = user['phoneNumber'] ?? '';
    final String role = user['role'] ?? 'customer';
    final int points = user['points'] ?? 0;
    final String userId = user['id'] ?? '';

    final bool isActive = user['isActive'] != false;
    final String whatsapp = user['whatsapp'] ?? '';
    final String region = user['region'] ?? '';
    final String city = user['city'] ?? '';
    final String companyName = user['companyName'] ?? '';
    final String specializations = user['specializations'] ?? '';
    final String createdAtStr = user['createdAt'] != null ? user['createdAt'].toString().substring(0, 10) : 'غير متوفر';
    final isAdmin = widget.controller.authController.currentUser.value?.role == 'admin';

    Widget buildDetailRow(String label, String value, bool isMissing) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontSize: 12)),
            const SizedBox(width: 12),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: isMissing
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          border: Border.all(color: const Color(0xFFFEE2E2)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 10),
                            const SizedBox(width: 4),
                            Text(
                              'غير مكتمل',
                              style: GoogleFonts.cairo(color: const Color(0xFFEF4444), fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )
                    : Text(
                        value,
                        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF0F172A)),
                        textAlign: TextAlign.right,
                      ),
              ),
            ),
          ],
        ),
      );
    }

    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                name,
                                style: GoogleFonts.cairo(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 12),

                // USER PROFILE DETAILS
                Text(
                  'تفاصيل الحساب',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      buildDetailRow('الهاتف', phone, phone.isEmpty),
                      const Divider(height: 12, color: Color(0xFFE2E8F0)),
                      buildDetailRow('واتساب', whatsapp, whatsapp.isEmpty),
                      const Divider(height: 12, color: Color(0xFFE2E8F0)),
                      (() {
                        final locRepo = Get.find<LibyaLocationRepository>();
                        final cityName = locRepo.getCityName(region, city);
                        final regionName = locRepo.getRegionName(region);
                        final resolvedLoc = [
                          cityName.isNotEmpty ? cityName : city,
                          regionName.isNotEmpty ? regionName : region,
                        ].where((s) => s.isNotEmpty).join(', ');
                        return buildDetailRow(
                          'العنوان والمدينة',
                          resolvedLoc,
                          resolvedLoc.isEmpty,
                        );
                      })(),
                      const Divider(height: 12, color: Color(0xFFE2E8F0)),
                      buildDetailRow('تاريخ التسجيل', createdAtStr, false),
                      if (role == 'supplier') ...[
                        const Divider(height: 12, color: Color(0xFFE2E8F0)),
                        buildDetailRow('اسم الشركة / المحل', companyName, companyName.isEmpty),
                        const Divider(height: 12, color: Color(0xFFE2E8F0)),
                        buildDetailRow('التخصصات', specializations, specializations.isEmpty),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 12),

                Text(
                  'تغيير دور المستخدم',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 8),

                if (role != 'moderator')
                  _buildActionTile(
                    icon: Icons.shield_outlined,
                    title: 'تعيين كـ مشرف',
                    subtitle: 'منح صلاحيات الإشراف الإداري',
                    iconColor: const Color(0xFFFF7A00),
                    onTap: () {
                      Get.back();
                      widget.controller.updateUserRole(userId, 'moderator');
                    },
                  ),

                if (role != 'staff')
                  _buildActionTile(
                    icon: Icons.badge_outlined,
                    title: 'تعيين كـ موظف',
                    subtitle: 'منح صلاحيات الموظف التشغيلي',
                    iconColor: const Color(0xFF2563EB),
                    onTap: () {
                      Get.back();
                      widget.controller.updateUserRole(userId, 'staff');
                    },
                  ),

                if (role != 'customer')
                  _buildActionTile(
                    icon: Icons.person_outline_rounded,
                    title: 'تحويل إلى عميل (مشتري)',
                    subtitle: 'إعادة الحساب لحساب مشتري عادي',
                    iconColor: const Color(0xFF64748B),
                    onTap: () {
                      Get.back();
                      widget.controller.updateUserRole(userId, 'customer');
                    },
                  ),

                if (role != 'supplier')
                  _buildActionTile(
                    icon: Icons.storefront_outlined,
                    title: 'تحويل إلى مورد (تاجر)',
                    subtitle: 'تعديل الحساب إلى مورد قطع غيار',
                    iconColor: const Color(0xFF16A34A),
                    onTap: () {
                      Get.back();
                      widget.controller.updateUserRole(userId, 'supplier');
                    },
                  ),

                if (role == 'customer') ...[
                  const SizedBox(height: 8),
                  _buildActionTile(
                    icon: Icons.stars_rounded,
                    title: 'تعديل رصيد النقاط',
                    subtitle: 'الرصيد الحالي: $points نقطة',
                    iconColor: const Color(0xFFFF7A00),
                    onTap: () {
                      Get.back();
                      _showPointsAdjustDialog(context, userId, name, points);
                    },
                  ),
                ],

                if (isAdmin) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        widget.controller.toggleUserActive(userId, !isActive);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isActive ? const Color(0xFFEF4444) : const Color(0xFF16A34A),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      child: Text(
                        isActive ? 'تعطيل الحساب' : 'إعادة تفعيل الحساب',
                        style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ],
            ),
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
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFCBD5E1), size: 12),
            ],
          ),
        ),
      ),
    );
  }

  void _showPointsAdjustDialog(BuildContext context, String userId, String userName, int currentPoints) {
    final textController = TextEditingController(text: currentPoints.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          title: Row(
            children: [
              const Icon(Icons.stars_rounded, color: Color(0xFFFF7A00), size: 24),
              const SizedBox(width: 8),
              Text(
                'تعديل رصيد النقاط',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF0F172A)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'حدد رصيد النقاط الجديد للمستخدم ($userName):',
                style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF64748B)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textController,
                keyboardType: TextInputType.number,
                style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                decoration: InputDecoration(
                  labelText: 'عدد النقاط',
                  labelStyle: GoogleFonts.cairo(color: const Color(0xFFFF7A00)),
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
              child: Text(
                'إلغاء',
                style: GoogleFonts.cairo(color: const Color(0xFF64748B), fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final pointsVal = int.tryParse(textController.text);
                if (pointsVal != null && pointsVal >= 0) {
                  Navigator.pop(context);
                  widget.controller.updatePoints(userId, pointsVal);
                } else {
                  Get.snackbar('خطأ', 'يرجى إدخال عدد نقاط صحيح');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: Text(
                'حفظ التغييرات',
                style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }
}
