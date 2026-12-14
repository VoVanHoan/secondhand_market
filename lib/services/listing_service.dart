
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/listing.dart';

class ListingService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>>
  get _listingsCollection =>
      _firestore.collection('listings');

  // Lấy danh sách tất cả sản phẩm
  Stream<List<Listing>> getListings() {
    return _listingsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Listing.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Lấy sản phẩm của người dùng hiện tại
  Stream<List<Listing>> getMyListings() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value([]);
    }

    return _listingsCollection
        .where('sellerId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
      final listings = snapshot.docs.map((doc) {
        return Listing.fromMap(doc.data(), doc.id);
      }).toList();

      listings.sort(
            (a, b) => b.createdAt.compareTo(a.createdAt),
      );

      return listings;
    });
  }

  // Thêm sản phẩm mới
  Future<void> addListing({
    required String title,
    required int price,
    required String category,
    required String description,
    required String imageUrl,
    required String location,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Bạn cần đăng nhập để đăng tin.');
    }

    final listingRef = _listingsCollection.doc();

    await listingRef.set({
      'title': title.trim(),
      'price': price,
      'category': category,
      'description': description.trim(),
      'imageUrl': imageUrl.trim(),
      'location': location.trim(),
      'sellerId': user.uid,
      'sellerName': user.displayName ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Cập nhật sản phẩm
  Future<void> updateListing({
    required String listingId,
    required String title,
    required int price,
    required String category,
    required String description,
    required String imageUrl,
    required String location,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Bạn cần đăng nhập.');
    }

    final document = await _listingsCollection
        .doc(listingId)
        .get();

    if (!document.exists) {
      throw Exception('Tin đăng không tồn tại.');
    }

    if (document.data()?['sellerId'] != user.uid) {
      throw Exception('Bạn không có quyền sửa tin đăng này.');
    }

    await _listingsCollection.doc(listingId).update({
      'title': title.trim(),
      'price': price,
      'category': category,
      'description': description.trim(),
      'imageUrl': imageUrl.trim(),
      'location': location.trim(),
    });
  }

  // Xóa sản phẩm
  Future<void> deleteListing(String listingId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Bạn cần đăng nhập.');
    }

    final document = await _listingsCollection
        .doc(listingId)
        .get();

    if (!document.exists) {
      throw Exception('Tin đăng không tồn tại.');
    }

    if (document.data()?['sellerId'] != user.uid) {
      throw Exception('Bạn không có quyền xóa tin đăng này.');
    }

    await _listingsCollection.doc(listingId).delete();
  }
}
