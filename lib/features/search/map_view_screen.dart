import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/services/call_service.dart';
import 'providers/search_provider.dart';

class MapViewScreen extends ConsumerStatefulWidget {
  final double lat;
  final double lng;
  final String category;
  final double radius;

  const MapViewScreen({
    super.key,
    required this.lat,
    required this.lng,
    required this.category,
    required this.radius,
  });

  @override
  ConsumerState<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends ConsumerState<MapViewScreen> {
  late final MapController _mapController;
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  int _downloadedTiles = 0;
  String _cacheStatus = 'Checking...';
  bool _cacheChecked = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _checkCacheStatus();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _checkCacheStatus() async {
    try {
      final stats = await FMTCStore('offlineMapStore').stats.all;
      final tileCount = stats.length;
      setState(() {
        _cacheChecked = true;
        if (tileCount > 0) {
          // stats.size is usually in bytes
          final sizeMB = (stats.size / (1024 * 1024)).toStringAsFixed(1);
          _cacheStatus = '✅ $tileCount tiles (~$sizeMB MB) cached';
        } else {
          _cacheStatus = '⚠️ No tiles cached yet';
        }
      });
    } catch (_) {
      setState(() {
        _cacheChecked = true;
        _cacheStatus = '⚠️ Cache not available';
      });
    }
  }

  Future<void> _downloadRegion() async {
    if (_isDownloading) return;
    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
      _downloadedTiles = 0;
    });

    try {
      // Define a 20km radius bounding box around user location
      final double delta = 0.18; // ~20km
      final region = RectangleRegion(LatLngBounds(
        LatLng(widget.lat - delta, widget.lng - delta),
        LatLng(widget.lat + delta, widget.lng + delta),
      ));

      final downloadable = region.toDownloadable(
        minZoom: 10,
        maxZoom: 16,
        options: TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.roadsos.road_sos',
        ),
      );

      await FMTCStore('offlineMapStore').download.startForeground(
        region: downloadable,
        parallelThreads: 5,
        maxBufferLength: 200,
        skipExistingTiles: true,
        skipSeaTiles: true,
      ).downloadProgress.listen((progress) {
        if (!mounted) return;
        setState(() {
          _downloadProgress = progress.percentageProgress / 100;
        });
      }).asFuture();

      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
        _checkCacheStatus();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ $_downloadedTiles tiles downloaded offline!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDownloading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _clearCache() async {
    await FMTCStore('offlineMapStore').manage.reset();
    _checkCacheStatus();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🗑️ Offline map cache cleared.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);

    final List<Marker> markers = [
      // User location
      Marker(
        point: LatLng(widget.lat, widget.lng),
        width: 48,
        height: 48,
        child: _buildUserMarker(),
      ),
      // Service markers
      ...searchState.services.map((item) {
        final s = item.service;
        return Marker(
          point: LatLng(s.latitude, s.longitude),
          width: 44,
          height: 44,
          child: GestureDetector(
            onTap: () => _showServiceSheet(context, item),
            child: _buildServiceMarker(s.type),
          ),
        );
      }),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Map ───────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(widget.lat, widget.lng),
              initialZoom: 14.0,
              minZoom: 5,
              maxZoom: 18,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.roadsos.road_sos',
                tileProvider: FMTCStore('offlineMapStore').getTileProvider(),
              ),
              CircleLayer(circles: [
                CircleMarker(
                  point: LatLng(widget.lat, widget.lng),
                  radius: widget.radius * 1000,
                  useRadiusInMeter: true,
                  color: AppColors.primary.withOpacity(0.07),
                  borderColor: AppColors.primary.withOpacity(0.35),
                  borderStrokeWidth: 1.5,
                ),
              ]),
              MarkerLayer(markers: markers),
            ],
          ),

          // ── Top AppBar ─────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    _glassButton(
                      onTap: () => context.pop(),
                      child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.65),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            const Icon(Icons.map_rounded, color: AppColors.primary, size: 15),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Nearby Services',
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodyMedium.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${searchState.services.length} found',
                                style: AppTextStyles.labelSmall.copyWith(
                                    color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 10),
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => _showCacheSheet(context),
                              child: const Icon(Icons.download_rounded, color: Colors.white70, size: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Download progress bar ──────────────────────────
          if (_isDownloading)
            Positioned(
              bottom: 160,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.primary),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Downloading offline tiles...',
                          style: AppTextStyles.labelSmall
                              .copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        Text(
                          '${(_downloadProgress * 100).toStringAsFixed(0)}%',
                          style: AppTextStyles.labelSmall
                              .copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _downloadProgress,
                        color: AppColors.primary,
                        backgroundColor: Colors.white12,
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$_downloadedTiles tiles cached',
                      style: AppTextStyles.bodySmall.copyWith(color: Colors.white54),
                    ),
                  ],
                ),
              ),
            ),

          // ── Re-center button ───────────────────────────────
          Positioned(
            bottom: 24,
            right: 16,
            child: Column(
              children: [
                _glassButton(
                  onTap: () {
                    _mapController.move(LatLng(widget.lat, widget.lng), 14.0);
                  },
                  child: const Icon(Icons.my_location_rounded,
                      color: AppColors.primary, size: 22),
                ),
                const SizedBox(height: 10),
                _glassButton(
                  onTap: () {
                    _mapController.move(
                      _mapController.camera.center,
                      _mapController.camera.zoom + 1,
                    );
                  },
                  child: const Icon(Icons.add, color: Colors.white, size: 22),
                ),
                const SizedBox(height: 6),
                _glassButton(
                  onTap: () {
                    _mapController.move(
                      _mapController.camera.center,
                      _mapController.camera.zoom - 1,
                    );
                  },
                  child: const Icon(Icons.remove, color: Colors.white, size: 22),
                ),
              ],
            ),
          ),

          // ── Legend ─────────────────────────────────────────
          Positioned(
            bottom: 24,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.72),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _legendRow('🏥', 'Hospital'),
                  _legendRow('🚔', 'Police'),
                  _legendRow('🚗', 'Towing'),
                  _legendRow('🔧', 'Repair'),
                  if (_cacheChecked) ...[
                    const Divider(color: Colors.white12, height: 10),
                    Row(children: [
                      const Icon(Icons.offline_bolt_rounded,
                          size: 12, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(_cacheStatus,
                          style: AppTextStyles.bodySmall
                              .copyWith(color: Colors.white70, fontSize: 10)),
                    ]),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserMarker() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2.5),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withOpacity(0.4),
              blurRadius: 12,
              spreadRadius: 2)
        ],
      ),
      child: const Center(
        child: Icon(Icons.person_pin_circle_rounded,
            color: AppColors.primary, size: 26),
      ),
    );
  }

  Widget _buildServiceMarker(String type) {
    final color = AppColors.getCategoryColor(type);
    final emoji = type == 'hospital'
        ? '🏥'
        : type == 'police'
            ? '🚔'
            : type == 'towing'
                ? '🚗'
                : '🔧';
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(color: Colors.black38, blurRadius: 4, offset: const Offset(0, 2))
        ],
      ),
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 18)),
      ),
    );
  }

  Widget _glassButton({required VoidCallback onTap, required Widget child}) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.65),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white12),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }

  Widget _legendRow(String emoji, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 6),
          Text(label,
              style: AppTextStyles.bodySmall
                  .copyWith(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }

  void _showCacheSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('📡 Offline Map Manager',
                    style: AppTextStyles.titleLarge
                        .copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  'Download the map tiles for your area so they load instantly — even without mobile data.',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.offline_bolt_rounded,
                          color: Colors.amber, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Cache Status',
                                style: AppTextStyles.labelSmall
                                    .copyWith(fontWeight: FontWeight.w600)),
                            Text(_cacheStatus,
                                style: AppTextStyles.bodySmall
                                    .copyWith(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.download_rounded, color: Colors.white),
                    label: Text(
                      'Download Area (~20 km radius)',
                      style: AppTextStyles.labelLarge
                          .copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    onPressed: _isDownloading
                        ? null
                        : () {
                            Navigator.pop(context);
                            _downloadRegion();
                          },
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: BorderSide(color: AppColors.error.withOpacity(0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Clear Offline Cache'),
                    onPressed: () {
                      Navigator.pop(context);
                      _clearCache();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showServiceSheet(BuildContext context, dynamic item) {
    final s = item.service;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      s.type == 'hospital'
                          ? '🏥'
                          : s.type == 'police'
                              ? '🚔'
                              : s.type == 'towing'
                                  ? '🚗'
                                  : '🔧',
                      style: const TextStyle(fontSize: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.name,
                              style: AppTextStyles.titleLarge
                                  .copyWith(fontWeight: FontWeight.bold)),
                          Text(
                            '${item.distanceInKm.toStringAsFixed(1)} km away  ·  ⭐ ${s.rating}',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(s.address,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.phone_in_talk_rounded,
                            color: Colors.white),
                        label: Text('Call',
                            style: AppTextStyles.labelLarge
                                .copyWith(color: Colors.white)),
                        onPressed: () {
                          Navigator.pop(ctx);
                          CallService.instance.makePhoneCall(s.phone);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.info_outline_rounded),
                        label: const Text('Details'),
                        onPressed: () {
                          Navigator.pop(ctx);
                          context.push('/service-detail?id=${s.id}');
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
