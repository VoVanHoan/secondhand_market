
import 'package:cloud_firestore/cloud_firestore.dart';

class Conversation {
  final String id;
  final String buyerId;
  final String sellerId;
  final List<String> participants;
  final String listingId;
  final String listingTitle;
  final String listingImage;
  final String buyerName;
  final String sellerName;
  final String lastMessage;
  final DateTime? lastMessageAt;

  Conversation({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.participants,
    required this.listingId,
    required this.listingTitle,
    required this.listingImage,
    required this.buyerName,
    required this.sellerName,
    required this.lastMessage,
    required this.lastMessageAt,
  });

  factory Conversation.fromMap(
      Map<String, dynamic> map,
      String documentId,
      ) {
    final timestamp = map['lastMessageAt'];

    DateTime? date;

    if (timestamp is Timestamp) {
      date = timestamp.toDate();
    } else if (timestamp is DateTime) {
      date = timestamp;
    }

    return Conversation(
      id: documentId,
      buyerId: map['buyerId'] as String? ?? '',
      sellerId: map['sellerId'] as String? ?? '',
      participants: List<String>.from(
        map['participants'] ?? [],
      ),
      listingId: map['listingId'] as String? ?? '',
      listingTitle: map['listingTitle'] as String? ?? '',
      listingImage: map['listingImage'] as String? ?? '',
      buyerName: map['buyerName'] as String? ?? '',
      sellerName: map['sellerName'] as String? ?? '',
      lastMessage: map['lastMessage'] as String? ?? '',
      lastMessageAt: date,
    );
  }
}
