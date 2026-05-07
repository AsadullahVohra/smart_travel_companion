import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/place_model.dart';
import '../../../providers/map_focus_provider.dart';
import '../../../providers/places_provider.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  PlaceModel? _selectedPlace;
  int _selectedIndex = -1;

  static const LatLng _initialCenter = LatLng(20.0, 10.0);

  void _selectPlace(PlaceModel place, int index) {
    setState(() {
      _selectedPlace = place;
      _selectedIndex = index;
    });
    _mapController.move(
      LatLng(place.latitude, place.longitude),
      6.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(placesProvider);

    ref.listen<PlaceModel?>(mapFocusProvider, (_, focused) {
      if (focused == null) return;
      final index = state.places.indexWhere((p) => p.id == focused.id);
      if (index >= 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _selectPlace(focused, index);
        });
      }
      ref.read(mapFocusProvider.notifier).state = null;
    });

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(isDark),
            Expanded(
              child: Stack(
                children: [
                  _buildMap(state, isDark),
                  if (_selectedPlace != null)
                    Positioned(
                      bottom: 170,
                      left: 16,
                      right: 16,
                      child: _buildSelectedCard(context, isDark),
                    ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: _buildPlacesStrip(context, state, isDark),
                  ),
                  Positioned(
                    top: 16,
                    right: 16,
                    child: _buildMapControls(isDark),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          Text(
            'Explore Map',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
          ),
          const Spacer(),
          if (_selectedPlace != null)
            GestureDetector(
              onTap: () => setState(() {
                _selectedPlace = null;
                _selectedIndex = -1;
                _mapController.move(_initialCenter, 2.0);
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Reset',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildMap(PlacesState state, bool isDark) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(0)),
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: _initialCenter,
          initialZoom: 2.0,
          minZoom: 1.0,
          maxZoom: 18.0,
          onTap: (_, __) => setState(() {
            _selectedPlace = null;
            _selectedIndex = -1;
          }),
        ),
        children: [
          TileLayer(
            urlTemplate: isDark
                ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
                : 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
            subdomains: const ['a', 'b', 'c', 'd'],
            userAgentPackageName: 'com.travel.smart_travel_companion',
          ),
          MarkerLayer(
            markers: state.places
                .asMap()
                .entries
                .map((e) => _buildMarker(e.value, e.key))
                .toList(),
          ),
        ],
      ),
    );
  }

  Marker _buildMarker(PlaceModel place, int index) {
    final isSelected = _selectedIndex == index;
    return Marker(
      point: LatLng(place.latitude, place.longitude),
      width: isSelected ? 48 : 36,
      height: isSelected ? 56 : 44,
      child: GestureDetector(
        onTap: () => _selectPlace(place, index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: isSelected ? 44 : 32,
                height: isSelected ? 44 : 32,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: (isSelected ? AppColors.primary : AppColors.accent)
                          .withValues(alpha: 0.5),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.location_on_rounded,
                  color: Colors.white,
                  size: isSelected ? 22 : 16,
                ),
              ),
              Container(
                width: 2,
                height: 8,
                color: isSelected ? AppColors.primary : AppColors.accent,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedCard(BuildContext context, bool isDark) {
    final place = _selectedPlace!;
    return GestureDetector(
      onTap: () => context.push('/detail', extra: place),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: place.thumbnailUrl,
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  width: 70,
                  height: 70,
                  color: AppColors.primary.withValues(alpha: 0.2),
                  child: const Icon(Icons.image_not_supported_outlined, color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.darkText : AppColors.lightText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, size: 13, color: AppColors.primary),
                      const SizedBox(width: 3),
                      Text(
                        place.country,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          place.category,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.star_rounded, size: 13, color: AppColors.warning),
                      const SizedBox(width: 3),
                      Text(
                        place.rating.toStringAsFixed(1),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.darkText : AppColors.lightText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.2, end: 0, duration: 300.ms, curve: Curves.easeOut);
  }

  Widget _buildMapControls(bool isDark) {
    return Column(
      children: [
        _controlBtn(isDark, Icons.add_rounded, () => _mapController.move(
          _mapController.camera.center,
          _mapController.camera.zoom + 1,
        )),
        const SizedBox(height: 8),
        _controlBtn(isDark, Icons.remove_rounded, () => _mapController.move(
          _mapController.camera.center,
          _mapController.camera.zoom - 1,
        )),
        const SizedBox(height: 8),
        _controlBtn(isDark, Icons.my_location_rounded, () => _mapController.move(_initialCenter, 2.0)),
      ],
    );
  }

  Widget _controlBtn(bool isDark, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: isDark ? AppColors.darkText : AppColors.lightText),
      ),
    );
  }

  Widget _buildPlacesStrip(BuildContext context, PlacesState state, bool isDark) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.transparent, (isDark ? AppColors.darkBg : AppColors.lightBg).withValues(alpha: 0.95)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: const EdgeInsets.only(bottom: 8),
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        height: 130,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: state.places.length,
          itemBuilder: (context, index) {
            final place = state.places[index];
            final isSelected = _selectedIndex == index;
            return GestureDetector(
              onTap: () => _selectPlace(place, index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 150,
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? AppColors.darkCard : AppColors.lightCard),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : Colors.black.withValues(alpha: 0.08),
                      blurRadius: isSelected ? 12 : 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.2)
                                : AppColors.primary.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.location_on_rounded,
                            size: 16,
                            color: isSelected ? Colors.white : AppColors.primary,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          place.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 15,
                          color: place.isFavorite
                              ? (isSelected ? Colors.white : AppColors.accent)
                              : (isSelected ? Colors.white54 : AppColors.darkTextSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      place.name,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : (isDark ? AppColors.darkText : AppColors.lightText),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      place.country,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: isSelected ? Colors.white70 : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(Icons.star_rounded, size: 11,
                            color: isSelected ? Colors.white70 : AppColors.warning),
                        const SizedBox(width: 2),
                        Text(
                          place.rating.toStringAsFixed(1),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : (isDark ? AppColors.darkText : AppColors.lightText),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
