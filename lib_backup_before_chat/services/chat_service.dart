
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/listing.dart';
import '../models/conversation.dart';
import '../models/chat_message.dart';

class ChatService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>>
  get _conversations =>
      _firestore.collection('conversations');

  // Tạo hoặc mở cuộc trò chuyện với người bán
  Future<String> openConversation(Listing listing) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Bạn cần đăng nhập để nhắn tin.');
    }

    if (user.uid == listing.sellerId) {
      throw Exception('Bạn không thể nhắn tin với chính mình.');
    }

    // Tạo ID cố định để tránh tạo nhiều cuộc trò chuyện
    // giữa cùng một người mua và một tin đăng.
    final conversationId =
        '${listing.id}_${user.uid}_${listing.sellerId}';

    final conversationRef =
    _conversations.doc(conversationId);

    final existingConversation =
    await conversationRef.get();

    if (existingConversation.exists) {
      return conversationId;
    }

    await conversationRef.set({
      'participants': [
        user.uid,
        listing.sellerId,
      ],
      'buyerId': user.uid,
      'sellerId': listing.sellerId,
      'listingId': listing.id,
      'listingTitle': listing.title,
      'listingImage': listing.imageUrl,
      'buyerName': user.displayName ?? '',
      'sellerName': listing.sellerName,
      'lastMessage': '',
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastSenderId': user.uid,
    });

    return conversationId;
  }

  // Lấy danh sách cuộc trò chuyện của người dùng
  Stream<List<Conversation>> getMyConversations() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value([]);
    }

    return _conversations
        .where(
      'participants',
      arrayContains: user.uid,
    )
        .snapshots()
        .map((snapshot) {
      final conversations = snapshot.docs.map((doc) {
        return Conversation.fromMap(
          doc.data(),
          doc.id,
        );
      }).toList();

      conversations.sort((a, b) {
        final dateA = a.lastMessageAt;
        final dateB = b.lastMessageAt;

        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;

        return dateB.compareTo(dateA);
      });

      return conversations;
    });
  }

  // Theo dõi tin nhắn trong một cuộc trò chuyện
  Stream<List<ChatMessage>> getMessages(
      String conversationId,
      ) {
    return _conversations
        .doc(conversationId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ChatMessage.fromMap(
          doc.data(),
          doc.id,
        );
      }).toList();
    });
  }

  // Gửi tin nhắn
  Future<void> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Bạn cần đăng nhập để gửi tin nhắn.');
    }

    final messageText = text.trim();

    if (messageText.isEmpty) {
      throw Exception('Nội dung tin nhắn không được để trống.');
    }

    if (messageText.length > 2000) {
      throw Exception('Tin nhắn không được vượt quá 2000 ký tự.');
    }

    final conversationRef =
    _conversations.doc(conversationId);

    final messageRef =
    conversationRef.collection('messages').doc();

    // Ghi tin nhắn và cập nhật tin nhắn cuối cùng
    // trong cùng một giao dịch batch.
    final batch = _firestore.batch();

    batch.set(messageRef, {
      'senderId': user.uid,
      'text': messageText,
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.update(conversationRef, {
      'lastMessage': messageText,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastSenderId': user.uid,
    });

    await batch.commit();
  }
}
