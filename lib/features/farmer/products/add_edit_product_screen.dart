import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_locale.dart';
import '../../../core/localization/app_translations.dart';
import '../../../core/services/supabase_service.dart';
import '../../../models/product_model.dart';
import '../../../providers/product_provider.dart';

class AddEditProductScreen extends ConsumerStatefulWidget {
  final String? productId;

  const AddEditProductScreen({super.key, this.productId});

  @override
  ConsumerState<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _storageController = TextEditingController(text: 'Refrigerate at 4°C. Best within 5 days.');
  final _imageUrlController = TextEditingController(text: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=800&q=80');

  final ImagePicker _picker = ImagePicker();
  Uint8List? _selectedImageBytes;
  bool _isUploadingImage = false;

  String _selectedCategory = AppConstants.categories.first;
  String _selectedUnit = AppConstants.units.first;
  bool _isOrganic = true;
  bool _isPickupAvailable = true;
  bool _isShippingEligible = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.productId != null) {
      _loadProductData();
    }
  }

  void _loadProductData() async {
    final prod = await ref.read(productRepositoryProvider).getProductById(widget.productId!);
    if (prod != null) {
      _nameController.text = prod.name;
      _descController.text = prod.description;
      _priceController.text = prod.price.toString();
      _stockController.text = prod.availableQuantity.toString();
      _storageController.text = prod.storageInstructions;
      if (prod.images.isNotEmpty) _imageUrlController.text = prod.images.first;
      setState(() {
        _selectedCategory = prod.category;
        _selectedUnit = prod.unit;
        _isOrganic = prod.isOrganic;
        _isPickupAvailable = prod.isPickupAvailable;
        _isShippingEligible = prod.isShippingEligible;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _storageController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      setState(() => _isUploadingImage = true);
      final bytes = await pickedFile.readAsBytes();

      if (SupabaseService.isInitialized) {
        try {
          final fileName = 'prod_${DateTime.now().millisecondsSinceEpoch}.jpg';
          await SupabaseService.client.storage
              .from('product-images')
              .uploadBinary(fileName, bytes);

          final publicUrl = SupabaseService.client.storage
              .from('product-images')
              .getPublicUrl(fileName);

          _imageUrlController.text = publicUrl;
          setState(() {
            _selectedImageBytes = bytes;
            _isUploadingImage = false;
          });
          return;
        } catch (e) {
          debugPrint('Supabase storage upload fallback: $e');
        }
      }

      // Local base64 data URL fallback if offline
      final base64Str = base64Encode(bytes);
      _imageUrlController.text = 'data:image/jpeg;base64,$base64Str';

      setState(() {
        _selectedImageBytes = bytes;
        _isUploadingImage = false;
      });
    } catch (e) {
      setState(() => _isUploadingImage = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image selection failed: $e')),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select Produce Photo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(backgroundColor: AppColors.secondary, child: Icon(Icons.photo_library_rounded, color: AppColors.primary)),
                title: const Text('Choose from Gallery / Photo Library'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              const Divider(),
              ListTile(
                leading: const CircleAvatar(backgroundColor: AppColors.secondary, child: Icon(Icons.camera_alt_rounded, color: AppColors.primary)),
                title: const Text('Take Photo with Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final currentUser = SupabaseService.client.auth.currentUser;
      final userId = currentUser?.id;

      String targetFarmId = 'farm-1';
      String targetFarmName = 'Valley Organic Greens Farm';

      if (SupabaseService.isInitialized && userId != null) {
        final farm = await SupabaseService.client
            .from('farms')
            .select('id, name')
            .eq('farmer_id', userId)
            .maybeSingle();

        if (farm != null) {
          targetFarmId = farm['id'];
          targetFarmName = farm['name'] ?? 'My Organic Farm';
        } else {
          final farmInsert = await SupabaseService.client.from('farms').insert({
            'farmer_id': userId,
            'name': 'Valley Organic Greens Farm',
            'farmer_name': currentUser?.userMetadata?['full_name'] ?? 'John Appleseed',
            'description': 'Fresh local organic farm produce',
            'address': 'Seoul, Gangnam-gu, Yangjae-dong 104',
            'phone': '010-3928-1829',
          }).select('id, name').single();

          targetFarmId = farmInsert['id'];
          targetFarmName = farmInsert['name'];
        }
      }

      final product = ProductModel(
        id: widget.productId ?? '',
        farmId: targetFarmId,
        farmName: targetFarmName,
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        category: _selectedCategory,
        price: double.parse(_priceController.text.trim()),
        availableQuantity: double.parse(_stockController.text.trim()),
        unit: _selectedUnit,
        images: [_imageUrlController.text.trim()],
        harvestDate: DateTime.now(),
        storageInstructions: _storageController.text.trim(),
        isOrganic: _isOrganic,
        isPickupAvailable: _isPickupAvailable,
        isShippingEligible: _isShippingEligible,
        isAvailable: true,
        createdAt: DateTime.now(),
      );

      if (widget.productId != null && widget.productId!.isNotEmpty) {
        await ref.read(productRepositoryProvider).updateProduct(product);
      } else {
        await ref.read(productRepositoryProvider).addProduct(product);
      }

      ref.invalidate(productsListProvider);

      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Product ${widget.productId != null ? "Updated" : "Created"} Successfully!'),
            backgroundColor: AppColors.primary,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save product: ${e.toString()}'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.productId != null;
    final currentLocale = ref.watch(localeProvider);
    String tr(String key) => AppTranslations.get(currentLocale.languageCode, key);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? tr('editProduct') : tr('addNewProduce')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Interactive Image Upload Box
              GestureDetector(
                onTap: _isUploadingImage ? null : _showImageSourceDialog,
                child: Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                  child: _isUploadingImage
                      ? const Center(child: CircularProgressIndicator())
                      : _selectedImageBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Image.memory(_selectedImageBytes!, fit: BoxFit.cover, width: double.infinity, height: 160),
                            )
                          : _imageUrlController.text.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.network(
                                    _imageUrlController.text,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: 160,
                                    errorBuilder: (c, e, s) => _buildPlaceholderUploadBox(),
                                  ),
                                )
                              : _buildPlaceholderUploadBox(),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: tr('productName'), prefixIcon: const Icon(Icons.eco_rounded)),
                validator: (v) => v == null || v.isEmpty ? 'Please enter product name' : null,
              ),
              const SizedBox(height: 16),

              // Category & Unit Row
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedCategory,
                      decoration: InputDecoration(labelText: tr('category')),
                      items: AppConstants.categories.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12)))).toList(),
                      onChanged: (val) => setState(() => _selectedCategory = val!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedUnit,
                      decoration: InputDecoration(labelText: tr('unit')),
                      items: AppConstants.units.map((u) => DropdownMenuItem(value: u, child: Text(u, style: const TextStyle(fontSize: 12)))).toList(),
                      onChanged: (val) => setState(() => _selectedUnit = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Price & Stock Quantity
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: tr('price'), prefixIcon: const Icon(Icons.attach_money_rounded)),
                      validator: (v) => v == null || double.tryParse(v) == null ? 'Valid price required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stockController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: tr('availableStock'), prefixIcon: const Icon(Icons.inventory_2_rounded)),
                      validator: (v) => v == null || double.tryParse(v) == null ? 'Valid stock required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: InputDecoration(labelText: tr('description'), prefixIcon: const Icon(Icons.description_rounded)),
                validator: (v) => v == null || v.isEmpty ? 'Description required' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _storageController,
                decoration: InputDecoration(labelText: tr('storageInstructions'), prefixIcon: const Icon(Icons.ac_unit_rounded)),
              ),
              const SizedBox(height: 16),

              // Options Checkboxes
              CheckboxListTile(
                title: Text(tr('certifiedOrganic')),
                value: _isOrganic,
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
                onChanged: (v) => setState(() => _isOrganic = v ?? true),
              ),
              CheckboxListTile(
                title: Text(tr('farmPickup')),
                value: _isPickupAvailable,
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
                onChanged: (v) => setState(() => _isOrganic = v ?? true),
              ),
              CheckboxListTile(
                title: Text(tr('eligibleShipping')),
                value: _isShippingEligible,
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
                onChanged: (v) => setState(() => _isShippingEligible = v ?? true),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _handleSave,
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(isEdit ? tr('saveChanges') : tr('publishProduce')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderUploadBox() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.add_a_photo_rounded, size: 38, color: AppColors.primary),
        const SizedBox(height: 8),
        const Text('Tap to Select Produce Photo', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 14)),
        const SizedBox(height: 2),
        const Text('Choose from Photo Library or Take Photo', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ],
    );
  }
}
