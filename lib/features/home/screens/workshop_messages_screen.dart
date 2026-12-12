import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/spurgo_back_button.dart';
import '../services/workshop_api_service.dart';
import 'workshop_share_screen.dart';

class WorkshopMessagesScreen extends StatefulWidget {
  const WorkshopMessagesScreen({super.key});

  @override
  State<WorkshopMessagesScreen> createState() => _WorkshopMessagesScreenState();
}

class _WorkshopMessagesScreenState extends State<WorkshopMessagesScreen> {
  static const _orange = Color(0xFFFF7A00);
  static const _orangeSoft = Color(0xFFFFF7ED);
  static const _orangeBorder = Color(0xFFFFEDD5);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _bg = Color(0xFFF8FAFC);
  static const _green = Color(0xFF16A34A);

  late final WorkshopApiService _api = Get.isRegistered<WorkshopApiService>()
      ? Get.find<WorkshopApiService>()
      : Get.put(WorkshopApiService());

  bool _loading = true;
  int _unreadCount = 0;
  List<Map<String, dynamic>> _messages = [];

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');
  String _t(String ar, String en) => _isAr ? ar : en;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() => _loading = true);
    final res = await _api.fetchMessages();
    if (!mounted) return;
    if (res.isSuccess && res.data != null) {
      final list = (res.data!['messages'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      setState(() {
        _messages = list;
        _unreadCount = (res.data!['unreadCount'] as num?)?.toInt() ?? 0;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      AppSnackbar.error(
        res.error ?? _t('تعذر تحميل رسائل الورشة', 'Failed to load messages'),
      );
    }
  }

  Future<void> _markRead(String id) async {
    final res = await _api.markRead(id);
    if (res.isSuccess) await _loadMessages();
  }

  Future<void> _deleteMessage(String id) async {
    final res = await _api.deleteMessage(id);
    if (res.isSuccess) {
      AppSnackbar.success(_t('تم حذف الرسالة', 'Message deleted'));
      await _loadMessages();
    } else {
      AppSnackbar.error(
        res.error ?? _t('تعذر حذف الرسالة', 'Failed to delete message'),
      );
    }
  }

  Future<void> _showReplyDialog(Map<String, dynamic> msg) async {
    final controller =
        TextEditingController(text: (msg['reply'] ?? '').toString());
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        title: Text(
          _t('الرد على ${msg['senderName']}', 'Reply to ${msg['senderName']}'),
          style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: _t('اكتب ردك هنا...', 'Write your reply...'),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_t('إلغاء', 'Cancel'), style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _orange,
              foregroundColor: Colors.white,
            ),
            child: Text(
              _t('حفظ الرد', 'Save Reply'),
              style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    final replyText = controller.text.trim();
    controller.dispose();

    if (confirmed == true && replyText.isNotEmpty) {
      final res = await _api.reply(msg['id'].toString(), replyText);
      if (res.isSuccess) {
        AppSnackbar.success(_t('تم حفظ الرد بنجاح', 'Reply saved'));
        await _loadMessages();
      } else {
        AppSnackbar.error(
          res.error ?? _t('تعذر حفظ الرد', 'Failed to save reply'),
        );
      }
    }
  }

  Future<void> _launch(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leadingWidth: 56,
        leading: const SpurgoBackButton(),
        shape: const Border(bottom: BorderSide(color: _line, width: 1.2)),
        titleSpacing: 4,
        title: Row(
          children: [
            Text(
              _t('رسائل الورشة', 'Workshop Messages'),
              style: GoogleFonts.cairo(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
            if (_unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _orange,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  '$_unreadCount',
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: IconButton(
              tooltip: _t('مشاركة الورشة', 'Share Workshop'),
              onPressed: () => Get.to(() => const WorkshopShareScreen()),
              icon: const Icon(Icons.share_rounded, color: _orange),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadMessages,
        color: _orange,
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: _orange))
            : _messages.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, index) =>
                        _buildMessageCard(_messages[index]),
                  ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 60),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _line, width: 1.2),
          ),
          child: Column(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: _orangeSoft,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _orangeBorder),
                ),
                child: const Icon(Icons.inbox_rounded, color: _orange, size: 28),
              ),
              const SizedBox(height: 14),
              Text(
                _t('لا توجد رسائل واردة بعد', 'No incoming messages yet'),
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _t(
                  'شارك صفحة ورشتك أونلاين ليتمكن العملاء من مراسلتك مباشرة.',
                  'Share your workshop online so customers can message you directly.',
                ),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(fontSize: 12.5, color: _muted),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => Get.to(() => const WorkshopShareScreen()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _orange,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                icon: const Icon(Icons.share_rounded, size: 18),
                label: Text(
                  _t('مشاركة الورشة أونلاين', 'Share Workshop Online'),
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageCard(Map<String, dynamic> msg) {
    final isRead = msg['isRead'] == true;
    final phone = (msg['senderPhone'] ?? '').toString().trim();
    final reply = (msg['reply'] ?? '').toString().trim();
    final createdAt = (msg['createdAt'] ?? '').toString();
    final dateLabel = createdAt.length >= 16
        ? createdAt.substring(0, 16).replaceFirst('T', ' ')
        : createdAt;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isRead ? _line : _orange,
          width: isRead ? 1.2 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  (msg['senderName'] ?? '').toString(),
                  style: GoogleFonts.cairo(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
              ),
              if (!isRead)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _orangeSoft,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: _orangeBorder),
                  ),
                  child: Text(
                    _t('جديدة', 'New'),
                    style: GoogleFonts.cairo(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: _orange,
                    ),
                  ),
                ),
            ],
          ),
          if (dateLabel.isNotEmpty)
            Text(
              dateLabel,
              textDirection: TextDirection.ltr,
              style: GoogleFonts.cairo(fontSize: 11, color: _muted),
            ),
          const SizedBox(height: 8),
          Text(
            (msg['message'] ?? '').toString(),
            style: GoogleFonts.cairo(fontSize: 13.5, color: _ink, height: 1.45),
          ),
          if (reply.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _green.withOpacity(0.08),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: _green.withOpacity(0.25)),
              ),
              child: Text(
                '${_t('ردك:', 'Your reply:')} $reply',
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: _green,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (phone.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => _launch('tel:$phone'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _ink,
                    side: const BorderSide(color: _line),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  icon: const Icon(Icons.phone_outlined, size: 16),
                  label: Text(
                    phone,
                    textDirection: TextDirection.ltr,
                    style: GoogleFonts.cairo(fontSize: 12),
                  ),
                ),
              ElevatedButton.icon(
                onPressed: () => _showReplyDialog(msg),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _orange,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                ),
                icon: const Icon(Icons.reply_rounded, size: 16),
                label: Text(
                  _t('رد', 'Reply'),
                  style: GoogleFonts.cairo(
                      fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
              if (!isRead)
                TextButton(
                  onPressed: () => _markRead(msg['id'].toString()),
                  child: Text(
                    _t('تمييز كمقروء', 'Mark read'),
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _muted,
                    ),
                  ),
                ),
              IconButton(
                tooltip: _t('حذف', 'Delete'),
                onPressed: () => _deleteMessage(msg['id'].toString()),
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.redAccent, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
