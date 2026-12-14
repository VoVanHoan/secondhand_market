
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/cloudinary_service.dart';
import '../services/listing_service.dart';
import '../theme/app_theme.dart';

class CreateListingPage extends StatefulWidget {
  final VoidCallback? onListingCreated;

  const CreateListingPage({
    super.key,
    this.onListingCreated,
  });

  @override
  State<CreateListingPage> createState() =>
      _CreateListingPageState();
}

class _CreateListingPageState extends State<CreateListingPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  final CloudinaryService _cloudinaryService =
  CloudinaryService();

  final ListingService _listingService = ListingService();

  final List<String> _categories = [
    'Điện tử',
    'Thời trang',
    'Gia dụng',
    'Khác',
  ];

  String? _selectedCategory;
  XFile? _selectedImage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final image = await _cloudinaryService.pickImage();

      if (image == null || !mounted) return;

      final bytes = await image.length();

      if (bytes > 5 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ảnh không được vượt quá 5 MB.'),
          ),
        );
        return;
      }

      setState(() {
        _selectedImage = image;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể chọn ảnh: $e')),
      );
    }
  }

  Future<void> _submitListing() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ảnh sản phẩm.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // 1. Upload ảnh lên Cloudinary
      final imageUrl = await _cloudinaryService.uploadImage(
        _selectedImage!,
      );

      // 2. Lưu thông tin sản phẩm lên Firestore
      await _listingService.addListing(
        title: _titleController.text.trim(),
        price: int.parse(_priceController.text.trim()),
        category: _selectedCategory!,
        description: _descriptionController.text.trim(),
        imageUrl: imageUrl,
        location: _locationController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đăng sản phẩm thành công!'),
          backgroundColor: Colors.green,
        ),
      );

      // 3. Xóa dữ liệu biểu mẫu
      _formKey.currentState!.reset();

      _titleController.clear();
      _priceController.clear();
      _locationController.clear();
      _descriptionController.clear();

      setState(() {
        _selectedCategory = null;
        _selectedImage = null;
      });

      // 4. Quay về trang chủ
      widget.onListingCreated?.call();

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đăng sản phẩm thất bại: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppTheme.textColor,
        ),
      ),
    );
  }

  Widget _imagePicker() {
    return InkWell(
      onTap: _isSubmitting ? null : _pickImage,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        height: 190,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: _selectedImage == null
            ? const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 48,
              color: AppTheme.primaryColor,
            ),
            SizedBox(height: 10),
            Text(
              'Chọn ảnh sản phẩm',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'JPG, PNG hoặc WEBP - tối đa 5 MB',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.secondaryTextColor,
              ),
            ),
          ],
        )
            : Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              File(_selectedImage!.path),
              fit: BoxFit.cover,
            ),
            Positioned(
              right: 10,
              top: 10,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  onPressed: () {
                    setState(() {
                      _selectedImage = null;
                    });
                  },
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required String error,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(hintText: hint),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return error;
        }

        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Đăng tin sản phẩm',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _label('Hình ảnh sản phẩm *'),
            _imagePicker(),

            const SizedBox(height: 22),

            _label('Tên sản phẩm *'),
            _textField(
              controller: _titleController,
              hint: 'Ví dụ: Laptop Dell Inspiron',
              error: 'Vui lòng nhập tên sản phẩm.',
            ),

            const SizedBox(height: 18),

            _label('Giá bán (VNĐ) *'),
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Nhập giá bán',
              ),
              validator: (value) {
                final price = int.tryParse(value ?? '');

                if (price == null || price <= 0) {
                  return 'Vui lòng nhập giá hợp lệ.';
                }

                return null;
              },
            ),

            const SizedBox(height: 18),

            _label('Danh mục *'),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              isExpanded: true,
              decoration: const InputDecoration(
                hintText: 'Chọn danh mục',
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: _isSubmitting
                  ? null
                  : (value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Vui lòng chọn danh mục.';
                }

                return null;
              },
            ),

            const SizedBox(height: 18),

            _label('Địa điểm *'),
            _textField(
              controller: _locationController,
              hint: 'Nhập địa điểm',
              error: 'Vui lòng nhập địa điểm.',
            ),

            const SizedBox(height: 18),

            _label('Mô tả sản phẩm *'),
            _textField(
              controller: _descriptionController,
              hint: 'Mô tả tình trạng và đặc điểm sản phẩm...',
              error: 'Vui lòng nhập mô tả.',
              maxLines: 5,
            ),

            const SizedBox(height: 28),

            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitListing,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Text(
                  'ĐĂNG SẢN PHẨM',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
