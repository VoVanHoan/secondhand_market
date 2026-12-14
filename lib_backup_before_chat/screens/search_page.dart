
import 'package:flutter/material.dart';

import '../models/listing.dart';
import '../services/listing_service.dart';
import '../widgets/listing_card.dart';
import 'listing_detail_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final ListingService _listingService = ListingService();
  final TextEditingController _searchController =
  TextEditingController();

  final List<String> _categories = [
    'Tất cả',
    'Điện tử',
    'Thời trang',
    'Gia dụng',
    'Khác',
  ];

  String _keyword = '';
  String _selectedCategory = 'Tất cả';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Listing> _filterListings(List<Listing> listings) {
    return listings.where((listing) {
      final keyword = _keyword.toLowerCase().trim();

      final matchesKeyword = keyword.isEmpty ||
          listing.title.toLowerCase().contains(keyword) ||
          listing.description.toLowerCase().contains(keyword) ||
          listing.location.toLowerCase().contains(keyword) ||
          listing.sellerName.toLowerCase().contains(keyword);

      final matchesCategory = _selectedCategory == 'Tất cả' ||
          listing.category == _selectedCategory;

      return matchesKeyword && matchesCategory;
    }).toList();
  }

  void _openDetail(BuildContext context, Listing listing) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ListingDetailPage(listing: listing),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tìm kiếm sản phẩm',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _keyword = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Tên sản phẩm, địa điểm...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _keyword.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _keyword = '';
                    });
                  },
                  icon: const Icon(Icons.close),
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];

                return ChoiceChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: StreamBuilder<List<Listing>>(
              stream: _listingService.getListings(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Không thể tải sản phẩm.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                final listings =
                _filterListings(snapshot.data ?? []);

                if (listings.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off,
                            size: 60,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _keyword.isEmpty &&
                                _selectedCategory == 'Tất cả'
                                ? 'Chưa có sản phẩm nào.'
                                : 'Không tìm thấy sản phẩm phù hợp.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: listings.length,
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.67,
                  ),
                  itemBuilder: (context, index) {
                    final listing = listings[index];

                    return ListingCard(
                      listing: listing,
                      onTap: () => _openDetail(context, listing),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
