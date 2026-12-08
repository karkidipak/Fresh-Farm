import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/farm_model.dart';
import '../../../providers/farm_provider.dart';
import '../../../providers/auth_provider.dart';

class FarmRegistrationScreen extends ConsumerStatefulWidget {
  const FarmRegistrationScreen({super.key});

  @override
  ConsumerState<FarmRegistrationScreen> createState() => _FarmRegistrationScreenState();
}

class _FarmRegistrationScreenState extends ConsumerState<FarmRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Valley Organic Greens Farm');
  final _farmerNameController = TextEditingController(text: 'John Appleseed');
  final _descController = TextEditingController(text: 'Certified organic family farm specializing in crisp greens, heirloom tomatoes, and root crops.');
  final _addressController = TextEditingController(text: '742 Evergreen Terrace, Springfield');
  final _phoneController = TextEditingController(text: '+1 (555) 019-2834');
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _farmerNameController.dispose();
    _descController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final user = ref.read(authProvider).user;

    final newFarm = FarmModel(
      id: 'farm-1',
      farmerId: user?.id ?? 'farmer-1',
      name: _nameController.text.trim(),
      farmerName: _farmerNameController.text.trim(),
      description: _descController.text.trim(),
      address: _addressController.text.trim(),
      latitude: 37.7749,
      longitude: -122.4194,
      phone: _phoneController.text.trim(),
      images: [
        'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?auto=format&fit=crop&w=800&q=80',
      ],
      isVerified: true,
      createdAt: DateTime.now(),
    );

    await ref.read(farmRepositoryProvider).registerOrUpdateFarm(newFarm);
    ref.invalidate(farmsListProvider);

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Farm Profile Saved Successfully!')),
      );
      context.go('/farmer');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm Profile & Setup'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Register Your Farm Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              const SizedBox(height: 6),
              const Text('Help local customers discover your farm, harvest schedules, and products.', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 24),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Farm Name', prefixIcon: Icon(Icons.agriculture_rounded)),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _farmerNameController,
                decoration: const InputDecoration(labelText: 'Primary Farmer Name', prefixIcon: Icon(Icons.person_rounded)),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Farm Description', prefixIcon: Icon(Icons.description_rounded)),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Farm Address / Pickup Location', prefixIcon: Icon(Icons.location_on_rounded)),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Farm Contact Phone', prefixIcon: Icon(Icons.phone_rounded)),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _handleSave,
                  child: _isSaving ? const CircularProgressIndicator(color: Colors.white) : const Text('Save & Open Dashboard'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
