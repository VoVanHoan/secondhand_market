
import 'package:flutter/material.dart';
import 'listing_detail_page.dart';
import '../models/listing.dart';
import '../services/listing_service.dart';
import '../theme/app_theme.dart';
import '../widgets/listing_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final categories = [
      {'name': 'Điện tử', 'icon': Icons.devices},
      {'name': 'Thời trang', 'icon': Icons.checkroom},
      {'name': 'Gia dụng', 'icon': Icons.chair},
      {'name': 'Khác', 'icon': Icons.category},
    ];

    final listingService = ListingService();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.handshake,
              color: AppTheme.primaryColor,
              size: 30,
            ),
            SizedBox(width: 8),
            Text(
              'SecondHand Market',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Thanh tìm kiếm
          TextField(
            readOnly: true,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm sản phẩm...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: const Icon(Icons.tune),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 12,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Danh mục sản phẩm
          // Danh mục sản phẩm
          Row(
            children: categories.map((category) {
              final categoryName = category['name'] as String;
              final isSelected = _selectedCategory == categoryName;

              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    setState(() {
                      _selectedCategory =
                      isSelected ? null : categoryName;
                    });
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 55,
                        height: 55,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryColor
                              : const Color(0xFFE5F3EA),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : Colors.transparent,
                          ),
                        ),
                        child: Icon(
                          category['icon'] as IconData,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.primaryColor,
                          size: 27,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        categoryName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected
                              ? AppTheme.primaryColor
                              : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          // Banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFDDF2E3),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Đồ cũ chất lượng',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text('Giá tốt bất ngờ!'),
                      SizedBox(height: 10),
                      Text(
                        'Mua sắm tiết kiệm',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.shopping_bag_outlined,
                  size: 55,
                  color: AppTheme.primaryColor,
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Tiêu đề danh sách
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedCategory == null
                    ? 'Tin mới nhất'
                    : 'Danh mục: $_selectedCategory',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_selectedCategory != null)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedCategory = null;
                    });
                  },
                  child: const Text('Xem tất cả'),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // Danh sách sản phẩm từ Firestore
          StreamBuilder<List<Listing>>(
            stream: listingService.getListings(),
            builder: (context, snapshot) {

              // Đang tải dữ liệu
              if (snapshot.connectionState ==
                  ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              // Có lỗi khi đọc dữ liệu
              if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 45,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Không thể tải danh sách sản phẩm.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          (context as Element).markNeedsBuild();
                        },
                        child: const Text('Thử tải lại'),
                      ),
                    ],
                  ),
                );
              }

              final listings = snapshot.data ?? [];

              final filteredListings = _selectedCategory == null
                  ? listings
                  : listings.where((listing) {
                return listing.category == _selectedCategory;
              }).toList();

              // Chưa có sản phẩm
              if (filteredListings.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(30),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 55,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _selectedCategory == null
                            ? 'Chưa có sản phẩm nào.'
                            : 'Chưa có sản phẩm trong danh mục $_selectedCategory.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _selectedCategory == null
                            ? 'Hãy đăng tin để sản phẩm xuất hiện tại đây.'
                            : 'Hãy thử chọn danh mục khác.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Hiển thị sản phẩm
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredListings.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.67,
                ),
                itemBuilder: (context, index) {
                  return ListingCard(
                    listing: filteredListings[index],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ListingDetailPage(
                            listing: filteredListings[index],
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
