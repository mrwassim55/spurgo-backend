import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher.dart';
import '../../../core/network/api_result.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../requests/models/accessory_request_model.dart';
import '../../offers/services/offer_api_service.dart';
import '../controllers/staff_controller.dart';

const _orange = Color(0xFFFF7A00);
const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF64748B);

String _date(dynamic v) {
  final d = DateTime.tryParse('${v ?? ''}')?.toLocal();
  return d == null ? '' : DateFormat('dd/MM • hh:mm a').format(d);
}

Future<void> _call(String? phone) async {
  if (phone == null || phone.isEmpty) return;
  await launchUrl(Uri.parse('tel:$phone'));
}

Color _statusColor(String s) => switch (s) {
      'offered' || 'completed' => const Color(0xFF059669),
      'declined' => const Color(0xFFDC2626),
      'unavailable' => _muted,
      _ => const Color(0xFFD97706),
    };

Widget _chip(String status) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _statusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('target_status_$status'.tr,
          style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold, color: _statusColor(status))),
    );

/// Agent (مندوب) inbox: every request the moment it is created, in parallel with the stores (client doc §6).
class AgentRequestsTab extends StatelessWidget {
  final StaffController controller;
  const AgentRequestsTab({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = controller.requests;
      return RefreshIndicator(
        color: _orange,
        onRefresh: controller.loadRequests,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Row(
              children: [
                Expanded(child: Text('agent_requests_hint'.tr, style: GoogleFonts.cairo(fontSize: 12, color: _muted))),
                Text('show_closed'.tr, style: GoogleFonts.cairo(fontSize: 12, color: _muted)),
                Switch(
                  value: controller.showClosed.value,
                  activeColor: _orange,
                  onChanged: (v) {
                    controller.showClosed.value = v;
                    controller.loadRequests();
                  },
                ),
              ],
            ),
            if (controller.isRequestsLoading.value && list.isEmpty)
              const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: _orange))),
            if (!controller.isRequestsLoading.value && list.isEmpty)
              Padding(
                padding: const EdgeInsets.all(40),
                child: Center(child: Text('no_requests_now'.tr, style: GoogleFonts.cairo(color: _muted))),
              ),
            for (final r in list) _RequestCard(r: r, onTap: () => Get.to(() => AgentRequestDetail(requestId: r['id'], controller: controller))),
          ],
        ),
      );
    });
  }
}

class _RequestCard extends StatelessWidget {
  final Map<String, dynamic> r;
  final VoidCallback onTap;
  const _RequestCard({required this.r, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final targets = (r['targets'] as List? ?? []);
    final answered = targets.where((t) => t['status'] != 'pending').length;
    final offers = (r['offers'] as List? ?? []).length;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFFE2E8F0))),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('#${r['ref']}', style: GoogleFonts.cairo(fontWeight: FontWeight.w900, color: _orange)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('${r['vehicleBrand']} ${r['vehicleModel']} ${r['vehicleYear']}',
                        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: _ink), overflow: TextOverflow.ellipsis),
                  ),
                  _chip('${r['status']}'),
                ],
              ),
              Text('${'${r['category']}'.tr} · ${r['description']}',
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.cairo(fontSize: 12, color: _muted)),
              const SizedBox(height: 6),
              Text(
                '${_date(r['createdAt'])}  ·  ${'stores_answered'.trParams({'n': '$answered', 'total': '${targets.length}'})}  ·  ${'offers_count'.trParams({'n': '$offers'})}',
                style: GoogleFonts.cairo(fontSize: 11.5, color: _muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AgentRequestDetail extends StatelessWidget {
  final String requestId;
  final StaffController controller;
  const AgentRequestDetail({super.key, required this.requestId, required this.controller});

  Future<void> _guard(Future<void> Function() action, String okKey) async {
    try {
      await action();
      AppSnackbar.success(okKey.tr);
    } on DioException catch (e) {
      AppSnackbar.error(dioErrorMessage(e));
    }
  }

  Future<void> _addLog(BuildContext context, String presetType) async {
    var type = presetType;
    final note = TextEditingController();
    final ok = await Get.dialog<bool>(StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(presetType == 'update' ? 'send_customer_update'.tr : 'add_follow_up'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (presetType != 'update')
              DropdownButton<String>(
                value: type,
                isExpanded: true,
                items: [
                  for (final t in ['store_contact', 'customer_contact'])
                    DropdownMenuItem(value: t, child: Text('log_type_$t'.tr)),
                ],
                onChanged: (v) => setState(() => type = v ?? type),
              ),
            TextField(controller: note, maxLines: 3, decoration: InputDecoration(hintText: 'what_happened'.tr)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('cancel'.tr)),
          ElevatedButton(onPressed: () => Get.back(result: true), child: Text('send'.tr)),
        ],
      ),
    ));
    if (ok == true && note.text.trim().isNotEmpty) {
      await _guard(() => controller.addLog(requestId, type, note.text.trim()), 'saved_successfully');
    }
  }

  Future<void> _addStore() async {
    final query = TextEditingController();
    final results = <Map<String, dynamic>>[].obs;
    final picked = await Get.dialog<String>(AlertDialog(
      title: Text('send_to_store'.tr),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: query,
              decoration: InputDecoration(hintText: 'search_store_hint'.tr, prefixIcon: const Icon(Icons.search)),
              onChanged: (q) async {
                if (q.trim().length < 2) return results.clear();
                try {
                  results.assignAll(await controller.searchStores(q.trim()));
                } catch (_) {}
              },
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: Obx(() => ListView(
                    shrinkWrap: true,
                    children: [
                      for (final s in results)
                        ListTile(
                          dense: true,
                          title: Text('${s['companyName'] ?? s['fullName']}'),
                          subtitle: Text('${s['phoneNumber'] ?? ''} · ${s['city'] ?? ''}'),
                          onTap: () => Get.back(result: s['id'].toString()),
                        ),
                    ],
                  )),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr))],
    ));
    if (picked != null) {
      await _guard(() => controller.addTarget(requestId, picked), 'store_added');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: _ink),
        title: Obx(() => Text('#${controller.requestById(requestId)?['ref'] ?? ''}',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: _ink))),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: controller.loadRequests)],
      ),
      body: Obx(() {
        final r = controller.requestById(requestId);
        if (r == null) return Center(child: Text('no_requests_now'.tr));
        final user = r['user'] as Map?;
        final targets = (r['targets'] as List? ?? []);
        final offers = (r['offers'] as List? ?? []);
        final logs = (r['logs'] as List? ?? []);
        return ListView(
          padding: const EdgeInsets.all(14),
          children: [
            _section(
              '${r['vehicleBrand']} ${r['vehicleModel']} ${r['vehicleYear']}',
              [
                Text('${'${r['category']}'.tr} · ${r['description']}', style: GoogleFonts.cairo(color: _ink)),
                if ((r['partNumber'] ?? '').toString().isNotEmpty) Text('${'part_number'.tr}: ${r['partNumber']}'),
                if ((r['quantity'] ?? 1) != 1) Text('${'quantity'.tr}: ${r['quantity']}'),
                if (r['offersDeadline'] != null) Text('${'offers_until'.tr}: ${_date(r['offersDeadline'])}', style: GoogleFonts.cairo(color: _muted)),
                const Divider(),
                Row(
                  children: [
                    Expanded(child: Text('${'customer'.tr}: ${user?['fullName'] ?? ''}', style: GoogleFonts.cairo(fontWeight: FontWeight.bold))),
                    IconButton(icon: const Icon(Icons.call, color: Color(0xFF059669)), onPressed: () => _call(user?['phoneNumber'] ?? r['phoneNumber'])),
                  ],
                ),
                Wrap(spacing: 8, children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.campaign_outlined, size: 18),
                    label: Text('send_customer_update'.tr),
                    onPressed: () => _addLog(context, 'update'),
                  ),
                ]),
              ],
            ),
            _section('target_stores'.tr, [
              for (final t in targets)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${t['supplier']?['companyName'] ?? t['supplier']?['fullName'] ?? ''}',
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                  subtitle: Text('${t['supplier']?['phoneNumber'] ?? ''} · ${t['supplier']?['city'] ?? ''}${(t['nudges'] ?? 0) > 0 ? ' · 🔔${t['nudges']}' : ''}'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    _chip('${t['status']}'),
                    IconButton(icon: const Icon(Icons.call, size: 20), onPressed: () => _call(t['supplier']?['phoneNumber'])),
                  ]),
                ),
              Row(children: [
                TextButton.icon(onPressed: _addStore, icon: const Icon(Icons.add_business_outlined), label: Text('send_to_store'.tr)),
                TextButton.icon(
                  onPressed: () => _addLog(context, 'store_contact'),
                  icon: const Icon(Icons.edit_note),
                  label: Text('add_follow_up'.tr),
                ),
              ]),
            ]),
            _section('offers'.tr, [
              if (offers.isEmpty) Text('no_offers_yet'.tr, style: GoogleFonts.cairo(color: _muted)),
              for (final o in offers)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${o['price']} ${'lyd'.tr} · ${'${o['condition']}'.tr}', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                  subtitle: Text('${o['supplier']?['companyName'] ?? o['supplier']?['fullName'] ?? ''} · ${o['deliveryTime'] ?? ''}'
                      '${(o['notes'] ?? '').toString().isNotEmpty ? '\n${o['notes']}' : ''}'),
                  trailing: o['completedAt'] != null
                      ? _chip('completed')
                      : (r['status'] == 'pending'
                          ? TextButton(
                              onPressed: () => _guard(() async {
                                await Get.find<OfferApiService>().completeOffer('${o['id']}');
                                await controller.loadRequests();
                              }, 'purchase_confirmed'),
                              child: Text('confirm_sale'.tr),
                            )
                          : null),
                ),
              if (r['status'] == 'pending')
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text('add_offer_for_store'.tr),
                  onPressed: () async {
                    final storeId = targets.isEmpty ? null : await _pickTargetStore(targets);
                    if (storeId == null) return;
                    Get.toNamed(AppRoutes.createOfferStep4, arguments: {
                      'requestId': requestId,
                      'request': AccessoryRequest.fromJson(r),
                      'supplierId': storeId,
                    });
                  },
                ),
            ]),
            _section('follow_up_log'.tr, [
              if (logs.isEmpty) Text('—', style: GoogleFonts.cairo(color: _muted)),
              for (final l in logs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${_date(l['createdAt'])} · ${'log_type_${l['type']}'.tr} · ${l['author']?['fullName'] ?? ''}',
                          style: GoogleFonts.cairo(fontSize: 11.5, color: _muted)),
                      Text('${l['note']}', style: GoogleFonts.cairo(color: _ink)),
                    ],
                  ),
                ),
            ]),
          ],
        );
      }),
    );
  }

  Future<String?> _pickTargetStore(List targets) => Get.dialog<String>(SimpleDialog(
        title: Text('choose_store'.tr),
        children: [
          for (final t in targets)
            SimpleDialogOption(
              onPressed: () => Get.back(result: t['supplier']?['id']?.toString()),
              child: Text('${t['supplier']?['companyName'] ?? t['supplier']?['fullName'] ?? ''}'),
            ),
        ],
      ));

  Widget _section(String title, List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w800, color: _ink)),
            const SizedBox(height: 6),
            ...children,
          ],
        ),
      );
}
