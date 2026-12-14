
import 'package:cloud_firestore/cloud_firestore.dart';

class Listing {
  final String id;
  final String title;
  final int price;
  final String category;
  final String description;
  final String imageUrl;
  final String location;
  final String sellerId;
  final String sellerName;
  final DateTime createdAt;

  Listing({
    required this.id,
    required this.title,
    required this.price,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.location,
    required this.sellerId,
    required this.sellerName,
    required this.createdAt,
  });

  factory Listing.fromMap(
      Map<String, dynamic> map,
      String documentId,
      ) {
    final timestamp = map['createdAt'];

    DateTime date;

    if (timestamp is Timestamp) {
      date = timestamp.toDate();
    } else if (timestamp is DateTime) {
      date = timestamp;
    } else {
      date = DateTime.now();
    }

    return Listing(
      id: documentId,
      title: map['title'] as String? ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      category: map['category'] as String? ?? '',
      description: map['description'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      location: map['location'] as String? ?? '',
      sellerId: map['sellerId'] as String? ?? '',
      sellerName: map['sellerName'] as String? ?? '',
      createdAt: date,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'price': price,
      'category': category,
      'description': description,
      'imageUrl': imageUrl,
      'location': location,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
