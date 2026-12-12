import 'package:get/get.dart';
import '../../auth/models/user_model.dart';

enum NotificationStatus {
  pending,
  accepted,
  declined,
}

enum NotificationType {
  matchRequest,
}

class NotificationModel {
  final String id;
  final UserModel sender;
  final UserModel receiver;
  final String? requestId;
  final String? offerId;
  final String type;
  final String status;
  final String? message;
  final String? title; // heading sent by the server; older notices have none
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.sender,
    required this.receiver,
    this.requestId,
    this.offerId,
    required this.type,
    required this.status,
    this.message,
    this.title,
    required this.createdAt,
  });

  /// An information notice (not a customer ↔ store match). Older notices were saved as match requests
  /// sent to oneself, so those count as system notices too.
  bool get isSystem =>
      sender.id == receiver.id || !const {'match_request', 'match_accepted', 'match_declined'}.contains(type);

  String get displayStatus {
    if (Get.locale?.languageCode == 'ar') {
      switch (status.toLowerCase()) {
        case 'pending':
          return 'قيد الانتظار';
        case 'accepted':
          return 'مقبول';
        case 'declined':
          return 'مرفوض';
        default:
          return status;
      }
    }
    return status.toUpperCase();
  }

  String get displayMessage {
    final rawMsg = message?.trim() ?? '';
    final senderName = sender.fullName.trim();

    if (Get.locale?.languageCode == 'ar') {
      if (rawMsg.isEmpty) {
        return 'طلب تطابق جديد لقطعة الغيار.';
      }

      final lower = rawMsg.toLowerCase();

      // Pattern 1: Great news! [Name] accepted your match request...
      if (lower.contains('accepted your match request') || lower.contains('great news!')) {
        return '🎉 خبر سار! قام $senderName بقبول طلب التطابق معك! يمكنك الآن عرض تفاصيل التواصل الخاصة به والاتصال به مباشرة.';
      }

      // Pattern 2: Wants to match and connect with you
      if (lower.contains('wants to match and connect with you') || lower.contains('hey!')) {
        return 'مرحباً! يرغب $senderName في التطابق والتواصل معك حول قطعة الغيار.';
      }

      // Pattern 3: You received a new offer...
      if (lower.contains('received a new offer')) {
        return rawMsg
            .replaceAll('You received a new offer', 'لقد استلمت عرضاً جديداً')
            .replaceAll('from', 'من')
            .replaceAll('for your', 'لطلبك')
            .replaceAll('request!', '!');
      }

      // Pattern 4: Match deleted by admin
      if (lower.contains('deleted by the administrator') || lower.contains('returned to pending')) {
        return '⚠️ تم إلغاء التطابق من قبل إدارة المنصة، وتمت إعادة الطلب إلى قائمة الانتظار.';
      }

      // Pattern 5: User joined Spurgo
      if (lower.contains('joined spurgo') || lower.contains('user joined')) {
        return 'انضم $senderName إلى منصة سبورجو.';
      }

      // Pattern 6: Direct translation lookup or generic English string replacement
      final trVal = rawMsg.tr;
      if (trVal != rawMsg) return trVal;

      return rawMsg
          .replaceAll('New match request', 'طلب تطابق جديد')
          .replaceAll('Match accepted', 'تم قبول التطابق')
          .replaceAll('Match declined', 'تم رفض التطابق')
          .replaceAll('New offer received', 'تم استلام عرض جديد');
    }

    return rawMsg.isEmpty ? 'New match request.' : rawMsg;
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    UserModel parseUser(dynamic userJson) {
      if (userJson is Map<String, dynamic>) {
        try {
          return UserModel.fromJson(userJson);
        } catch (_) {
          return UserModel(
            id: userJson['id']?.toString() ?? userJson['userId']?.toString() ?? 'unknown',
            email: userJson['email']?.toString() ?? '',
            fullName: userJson['fullName']?.toString() ?? userJson['name']?.toString() ?? 'مستخدم سبورجو',
            role: userJson['role']?.toString() ?? 'customer',
            phoneNumber: userJson['phoneNumber']?.toString(),
            whatsapp: userJson['whatsapp']?.toString(),
            companyName: userJson['companyName']?.toString(),
            companyLogo: userJson['companyLogo']?.toString(),
            avatar: userJson['avatar']?.toString(),
            points: (userJson['points'] as num?)?.toInt() ?? 0,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
        }
      }
      return UserModel(
        id: 'unknown',
        email: '',
        fullName: 'مستخدم سبورجو',
        role: 'customer',
        points: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }

    return NotificationModel(
      id: json['id']?.toString() ?? '',
      sender: parseUser(json['sender']),
      receiver: parseUser(json['receiver']),
      requestId: json['requestId']?.toString(),
      offerId: json['offerId']?.toString(),
      type: json['type']?.toString() ?? 'match_request',
      status: json['status']?.toString() ?? 'pending',
      message: json['message']?.toString(),
      title: (json['title']?.toString().trim().isEmpty ?? true) ? null : json['title'].toString(),
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender': sender.toJson(),
      'receiver': receiver.toJson(),
      'requestId': requestId,
      'offerId': offerId,
      'type': type,
      'status': status,
      'message': message,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
