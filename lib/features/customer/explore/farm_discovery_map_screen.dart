import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/farm_model.dart';
import '../../../providers/farm_provider.dart';

class FarmDiscoveryMapScreen extends ConsumerStatefulWidget {
  const FarmDiscoveryMapScreen({super.key});

  @override
  ConsumerState<FarmDiscoveryMapScreen> createState() => _FarmDiscoveryMapScreenState();
}

class _FarmDiscoveryMapScreenState extends ConsumerState<FarmDiscoveryMapScreen> {
  FarmModel? _selectedFarm;

  @override
  Widget build(BuildContext context) {
    final farmsAsync = ref.watch(farmsListProvider);

    return Scaffold(
      body: Stack(
        children: [
          // Simulated Interactive Map canvas with coordinates grid & styled vector landscape
          Container(
            color: const Color(0xFFE5ECE2),
            child: CustomPaint(
              size: Size.infinite,
              painter: MapLandscapePainter(),
            ),
          ),

          // Top Info Banner
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
                ],
              ),
              child: const Row(
                children: [
                  Icon(Icons.near_me_rounded, color: AppColors.primary),
                  SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Discover Farms Near You', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text('Showing 2 local verified organic farms', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Farm Location Pin Markers
          farmsAsync.when(
            data: (farms) {
              return Stack(
                children: [
                  // Farm 1 Marker Pin
                  if (farms.isNotEmpty)
                    Positioned(
                      top: 180,
                      left: 120,
                      child: _buildMapPin(farms[0]),
                    ),

                  // Farm 2 Marker Pin
                  if (farms.length > 1)
                    Positioned(
                      top: 320,
                      right: 90,
                      child: _buildMapPin(farms[1]),
                    ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, s) => const SizedBox(),
          ),

          // Selected Farm Details Card Overlay
          if (_selectedFarm != null)
            Positioned(
              bottom: 24,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        _selectedFarm!.images.isNotEmpty ? _selectedFarm!.images.first : '',
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(color: AppColors.secondary, width: 70, height: 70),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_selectedFarm!.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(_selectedFarm!.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                              Text(' ${_selectedFarm!.rating}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 12),
                              const Icon(Icons.directions_car_rounded, color: AppColors.primary, size: 14),
                              const Text(' 3.2 km', style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary, size: 18),
                      onPressed: () => context.push('/farm-details/${_selectedFarm!.id}'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMapPin(FarmModel farm) {
    final isSelected = _selectedFarm?.id == farm.id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFarm = farm;
        });
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.agriculture_rounded, size: 14, color: isSelected ? Colors.white : AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  farm.name,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.location_on_rounded,
            size: isSelected ? 40 : 32,
            color: isSelected ? AppColors.primary : const Color(0xFF2E7D32),
          ),
        ],
      ),
    );
  }
}

class MapLandscapePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintRoad = Paint()
      ..color = Colors.white
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;

    final pathRoad = Path();
    pathRoad.moveTo(0, size.height * 0.3);
    pathRoad.quadraticBezierTo(size.width * 0.5, size.height * 0.4, size.width, size.height * 0.2);

    final pathRoad2 = Path();
    pathRoad2.moveTo(size.width * 0.4, 0);
    pathRoad2.quadraticBezierTo(size.width * 0.45, size.height * 0.5, size.width * 0.6, size.height);

    canvas.drawPath(pathRoad, paintRoad);
    canvas.drawPath(pathRoad2, paintRoad);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
