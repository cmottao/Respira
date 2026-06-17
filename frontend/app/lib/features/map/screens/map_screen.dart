import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import 'package:app/shared/widgets/error_view.dart';
import '../models/place.dart';
import '../services/map_service.dart';
import '../viewmodels/map_viewmodel.dart';

// Default center: Bogotá
const _bogota = LatLng(4.6097, -74.0817);

const _filters = <(String, String, IconData)>[
  ('todos',      'Todos',     Icons.apps_rounded),
  ('hospital',   'Hospital',  Icons.local_hospital_outlined),
  ('urgencias',  'Urgencias', Icons.emergency_outlined),
  ('clinica',    'Clínica',   Icons.home_work_outlined),
  ('farmacia',   'Farmacia',  Icons.local_pharmacy_outlined),
];

class MapScreen extends StatefulWidget {
  final AuthController authController;

  const MapScreen({super.key, required this.authController});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  late final MapViewModel _vm;
  final _mapController = MapController();
  final _listScrollController = ScrollController();
  final _searchController = TextEditingController();
  String _searchQuery = '';
  AnimationController? _flyController;

  @override
  void initState() {
    super.initState();
    _vm = MapViewModel(MapService(widget.authController));
    _searchController.addListener(
      () => setState(() => _searchQuery = _searchController.text),
    );
    _vm.addListener(_onVmChanged);
  }

  @override
  void dispose() {
    _flyController?.dispose();
    _vm.removeListener(_onVmChanged);
    _mapController.dispose();
    _listScrollController.dispose();
    _searchController.dispose();
    _vm.dispose();
    super.dispose();
  }

  void _flyTo(LatLng target, {double zoom = 17.5}) {
    _flyController?.dispose();
    final camera = _mapController.camera;
    final startLat = camera.center.latitude;
    final startLon = camera.center.longitude;
    final startZoom = camera.zoom;

    _flyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    final curve = CurvedAnimation(
      parent: _flyController!,
      curve: Curves.easeInOutCubic,
    );
    final latTween = Tween<double>(begin: startLat, end: target.latitude);
    final lonTween = Tween<double>(begin: startLon, end: target.longitude);
    final zoomTween = Tween<double>(begin: startZoom, end: zoom);

    _flyController!.addListener(() {
      _mapController.move(
        LatLng(latTween.evaluate(curve), lonTween.evaluate(curve)),
        zoomTween.evaluate(curve),
      );
    });
    _flyController!.forward();
  }

  // Fit the map once places first arrive, without waiting for the next frame
  // that would require a full rebuild.
  void _onVmChanged() {
    if (_vm.state == MapState.loaded && _vm.hasPlaces) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitMapToResults();
      });
    }
  }

  List<Place> get _filteredPlaces {
    if (_searchQuery.isEmpty) return _vm.places;
    final q = _searchQuery.toLowerCase();
    return _vm.places
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.address.toLowerCase().contains(q),
        )
        .toList();
  }

  void _onPinTap(Place place) {
    _vm.selectPlace(place.id);
    _flyTo(LatLng(place.lat, place.lon));
    _scrollToCard(place.id);
  }

  void _onCardTap(Place place) {
    _vm.selectPlace(place.id);
    _flyTo(LatLng(place.lat, place.lon));
  }

  void _scrollToCard(String placeId) {
    final idx = _filteredPlaces.indexWhere((p) => p.id == placeId);
    if (idx >= 0) {
      // ~100 = card height with address row + 6 margin; 48 = count row
      _listScrollController.animateTo(
        48.0 + idx * 100.0,
        duration: const Duration(milliseconds: 400),
        curve: const Cubic(0.23, 1, 0.32, 1),
      );
    }
  }

  void _recenterToUser() {
    if (_vm.userLocation != null) _flyTo(_vm.userLocation!, zoom: 15);
  }

  void _fitMapToResults() {
    if (_vm.places.isEmpty) return;
    final points = [
      if (_vm.userLocation != null) _vm.userLocation!,
      ..._vm.places.map((p) => LatLng(p.lat, p.lon)),
    ];
    if (points.length < 2) {
      _mapController.move(points.first, 14);
      return;
    }
    final bounds = LatLngBounds.fromPoints(points);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(52),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (_, child) {
        return Scaffold(
          backgroundColor: AppColors.surfaceSecondary,
          body: Column(
            children: [
              _MapHeader(
                searchController: _searchController,
                showSearch: _vm.state == MapState.loaded,
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    switch (_vm.state) {
      case MapState.idle:
        return _IdleView(onStart: _vm.locateAndLoad);

      case MapState.locating:
        return _StatusView(
          icon: Icons.my_location,
          message: 'Obteniendo tu ubicación...',
          isLoading: true,
        );

      case MapState.locationDenied:
        return ErrorView(
          icon: Icons.location_off_outlined,
          message: _vm.errorMessage ?? 'Ubicación no disponible.',
          onRetry: _vm.retry,
        );

      case MapState.error:
        if (!_vm.hasPlaces) {
          return ErrorView(
            message: _vm.errorMessage ?? 'Error al cargar los centros.',
            onRetry: _vm.retry,
          );
        }
        // Has previous places → fall through to show map with error banner
        return _buildMapAndList(showErrorBanner: true);

      case MapState.loading:
      case MapState.loaded:
        // Show the map immediately so tiles start loading in parallel with the
        // places API call — the list area shows a spinner until places arrive.
        return _buildMapAndList();
    }
  }

  Widget _buildMapAndList({bool showErrorBanner = false}) {
    final places = _filteredPlaces;
    final userLoc = _vm.userLocation;
    final isSearching = _vm.state == MapState.loading;

    return Column(
      children: [
        // Error banner across the full width
        if (showErrorBanner)
          Container(
            width: double.infinity,
            color: AppColors.badgeBadBg,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              _vm.errorMessage ??
                  'Error al actualizar. Mostrando resultados anteriores.',
              style: const TextStyle(fontSize: 12, color: AppColors.badgeBadFg),
            ),
          ),

        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Left panel: vertical filters + compact list ──────────
              SizedBox(
                width: 270,
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      right: BorderSide(color: AppColors.divider),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _FilterChipsColumn(
                        activeFilter: _vm.activeFilter,
                        isLoading: isSearching,
                        onFilter: _vm.setFilter,
                      ),
                      const Divider(height: 1, color: AppColors.divider),
                      Expanded(
                        child: isSearching && places.isEmpty
                            ? const _CategoryLoader()
                            : places.isEmpty
                                ? _EmptySearch(query: _searchQuery)
                                : ListView.builder(
                                    controller: _listScrollController,
                                    padding: const EdgeInsets.fromLTRB(
                                        8, 4, 8, 16),
                                    itemCount: places.length + 1,
                                    itemBuilder: (_, i) {
                                      if (i == 0) {
                                        return Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              4, 8, 4, 4),
                                          child: Text(
                                            '${places.length} centro${places.length == 1 ? '' : 's'}',
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        );
                                      }
                                      final place = places[i - 1];
                                      return _CompactFacilityCard(
                                        place: place,
                                        isSelected:
                                            _vm.selectedPlaceId == place.id,
                                        onTap: () => _onCardTap(place),
                                      );
                                    },
                                  ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Right panel: map ─────────────────────────────────────
              Expanded(
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: userLoc ?? _bogota,
                        initialZoom: 13,
                        onMapReady: () {
                          if (_vm.hasPlaces) _fitMapToResults();
                        },
                        onTap: (_, _) => _vm.selectPlace(null),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
                          subdomains: const ['a', 'b', 'c', 'd'],
                          userAgentPackageName: 'co.bogota.respiratoria',
                          maxNativeZoom: 18,
                          maxZoom: 19,
                        ),
                        // Sonar-style expanding radius during search
                        if (isSearching && userLoc != null)
                          _ExpandingRadiusLayer(center: userLoc),
                        // Place markers
                        MarkerLayer(
                          markers: _vm.places.map((place) {
                            final isSelected = _vm.selectedPlaceId == place.id;
                            return Marker(
                              point: LatLng(place.lat, place.lon),
                              width: 40,
                              height: 48,
                              alignment: Alignment.bottomCenter,
                              child: GestureDetector(
                                onTap: () => _onPinTap(place),
                                child: _MapPin(place: place, isSelected: isSelected),
                              ),
                            );
                          }).toList(),
                        ),
                        // User location dot
                        if (userLoc != null)
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: userLoc,
                                width: 20,
                                height: 20,
                                child: const _UserDot(),
                              ),
                            ],
                          ),
                      ],
                    ),
                    // Recenter button
                    if (userLoc != null)
                      Positioned(
                        right: 12,
                        bottom: 16,
                        child: _RecenterButton(onTap: _recenterToUser),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _MapHeader extends StatelessWidget {
  final TextEditingController searchController;
  final bool showSearch;

  const _MapHeader({
    required this.searchController,
    required this.showSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.mapHeaderStart,
            AppColors.mapHeaderMid,
            AppColors.mapHeaderEnd,
          ],
          stops: [0.0, 0.6, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Centros de Salud',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              ),
              if (showSearch) ...[
                const SizedBox(height: 10),
                Container(
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: TextField(
                    controller: searchController,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Colors.white,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Buscar centro de salud...',
                      hintStyle: TextStyle(
                        fontSize: 13.5,
                        color: Colors.white.withValues(alpha: 0.65),
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        size: 18,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                      suffixIcon: searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                size: 16,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                              onPressed: searchController.clear,
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 9),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Vertical filter column for the left panel ─────────────────────────────────

class _FilterChipsColumn extends StatelessWidget {
  final String activeFilter;
  final bool isLoading;
  final ValueChanged<String> onFilter;

  const _FilterChipsColumn({
    required this.activeFilter,
    required this.isLoading,
    required this.onFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _filters.map((f) {
          final (keyword, label, icon) = f;
          final isActive = activeFilter == keyword;
          return GestureDetector(
            onTap: isLoading ? null : () => onFilter(keyword),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              margin: const EdgeInsets.only(bottom: 3),
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.mapHeaderMid
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 14,
                    color: isActive ? Colors.white : AppColors.textMuted,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: isActive ? Colors.white : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Map pin ───────────────────────────────────────────────────────────────────

class _MapPin extends StatelessWidget {
  final Place place;
  final bool isSelected;

  const _MapPin({required this.place, required this.isSelected});

  Color get _color {
    final t = place.type.toLowerCase();
    if (t.contains('hospital') || t.contains('urgencia')) {
      return AppColors.pinHospital;
    }
    if (t.contains('farm') || t.contains('pharm')) return AppColors.pinFarmacia;
    return AppColors.pinClinic;
  }

  IconData get _icon {
    final t = place.type.toLowerCase();
    if (t.contains('hospital') || t.contains('urgencia')) return Icons.add;
    if (t.contains('farm') || t.contains('pharm')) return Icons.local_pharmacy;
    return Icons.home_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final size = isSelected ? 36.0 : 30.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: _color,
            shape: BoxShape.circle,
            border: isSelected
                ? Border.all(color: Colors.white, width: 2.5)
                : null,
            boxShadow: [
              BoxShadow(
                color: _color.withValues(alpha: isSelected ? 0.5 : 0.3),
                blurRadius: isSelected ? 12 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            _icon,
            color: Colors.white,
            size: isSelected ? 18 : 15,
          ),
        ),
        // Pin tail triangle
        CustomPaint(
          size: const Size(10, 6),
          painter: _TailPainter(_color),
        ),
      ],
    );
  }
}

class _TailPainter extends CustomPainter {
  final Color color;
  const _TailPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      ui.Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width / 2, size.height)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.color != color;
}

// ── User location dot ─────────────────────────────────────────────────────────

class _UserDot extends StatelessWidget {
  const _UserDot();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: const Color(0xFF2196F3).withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: const Color(0xFF2196F3),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x442196F3),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Idle / empty / status views ───────────────────────────────────────────────

class _IdleView extends StatefulWidget {
  final VoidCallback onStart;
  const _IdleView({required this.onStart});

  @override
  State<_IdleView> createState() => _IdleViewState();
}

class _IdleViewState extends State<_IdleView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Full-bleed photo — reduced contrast so scrim text reads cleanly
        ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.75, 0,    0,    0, 32,
            0,    0.75, 0,    0, 32,
            0,    0,    0.75, 0, 32,
            0,    0,    0,    1, 0,
          ]),
          child: Image.asset(
            'assets/images/large.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),

        // Gradient scrim: transparent → dark shell
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.30, 0.60, 1.0],
              colors: [
                Colors.transparent,
                AppColors.shellBackground.withValues(alpha: 0.15),
                AppColors.shellBackground.withValues(alpha: 0.72),
                AppColors.shellBackground,
              ],
            ),
          ),
        ),

        // Content — bottom, left-aligned
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Eyebrow
                    Text(
                      'CENTROS DE SALUD',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.0,
                        color: AppColors.mapHeaderEnd,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Headline
                    const Text(
                      'Atención médica\ncerca de ti.',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.1,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Subtext
                    Text(
                      'Hospitales, clínicas y farmacias\na menos de 750 m de tu ubicación.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Colors.white.withValues(alpha: 0.60),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // CTA — white fill, green text for contrast on dark scrim
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: widget.onStart,
                        icon: const Icon(Icons.my_location_rounded, size: 18),
                        label: const Text('Buscar centros cercanos'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.mapHeaderMid,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          textStyle: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusView extends StatelessWidget {
  final IconData icon;
  final String message;
  final bool isLoading;

  const _StatusView({
    required this.icon,
    required this.message,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            const SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.mapHeaderMid,
              ),
            )
          else
            Icon(icon, size: 36, color: AppColors.mapHeaderMid),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  final String query;
  const _EmptySearch({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          query.isEmpty
              ? 'No hay centros\nen esta área.'
              : 'Sin resultados\npara "$query".',
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// ── Orbiting category loader ──────────────────────────────────────────────────

class _CategoryLoader extends StatefulWidget {
  const _CategoryLoader();

  @override
  State<_CategoryLoader> createState() => _CategoryLoaderState();
}

class _CategoryLoaderState extends State<_CategoryLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  static const _items = <(IconData, Color)>[
    (Icons.local_hospital_outlined, AppColors.pinHospital),
    (Icons.emergency_outlined,      Color(0xFFF97316)),
    (Icons.home_work_outlined,      AppColors.pinClinic),
    (Icons.local_pharmacy_outlined, Color(0xFF8B5CF6)),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 110,
            height: 110,
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, _) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Center dot
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.mapHeaderMid,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.mapHeaderMid.withValues(alpha: 0.5),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    // 4 orbiting icons
                    ...List.generate(4, (i) {
                      final angle =
                          (_ctrl.value * 2 * pi) + (i * pi / 2);
                      const r = 40.0;
                      final x = 55 + cos(angle) * r - 16;
                      final y = 55 + sin(angle) * r - 16;
                      final phase = (_ctrl.value + i / 4) % 1.0;
                      final opacity = 0.55 + phase * 0.45;
                      final (icon, color) = _items[i];
                      return Positioned(
                        left: x,
                        top: y,
                        child: Opacity(
                          opacity: opacity,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.35),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Icon(icon, color: Colors.white, size: 15),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Buscando centros...',
            style: TextStyle(
              fontSize: 11.5,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sonar expanding-radius map layer ─────────────────────────────────────────

class _ExpandingRadiusLayer extends StatefulWidget {
  final LatLng center;

  const _ExpandingRadiusLayer({required this.center});

  @override
  State<_ExpandingRadiusLayer> createState() => _ExpandingRadiusLayerState();
}

class _ExpandingRadiusLayerState extends State<_ExpandingRadiusLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _radius;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    _radius = Tween<double>(begin: 80, end: 750).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _radius,
      builder: (_, _) => CircleLayer(
        circles: [
          CircleMarker(
            point: widget.center,
            radius: _radius.value,
            useRadiusInMeter: true,
            color: AppColors.primary.withValues(alpha: 0.07),
            borderColor: AppColors.primary.withValues(alpha: 0.28),
            borderStrokeWidth: 1.5,
          ),
        ],
      ),
    );
  }
}

// ── Recenter button ───────────────────────────────────────────────────────────

class _RecenterButton extends StatelessWidget {
  final VoidCallback onTap;
  const _RecenterButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(
          Icons.my_location_rounded,
          size: 20,
          color: AppColors.mapHeaderMid,
        ),
      ),
    );
  }
}

// ── Compact facility card for the left panel ─────────────────────────────────

class _CompactFacilityCard extends StatelessWidget {
  final Place place;
  final bool isSelected;
  final VoidCallback onTap;

  const _CompactFacilityCard({
    required this.place,
    required this.isSelected,
    required this.onTap,
  });

  Color get _pinColor {
    final t = place.type.toLowerCase();
    if (t.contains('hospital') || t.contains('urgencia')) {
      return AppColors.pinHospital;
    }
    if (t.contains('farm') || t.contains('pharm')) return AppColors.pinFarmacia;
    return AppColors.pinClinic;
  }

  IconData get _icon {
    final t = place.type.toLowerCase();
    if (t.contains('hospital') || t.contains('urgencia')) {
      return Icons.local_hospital_outlined;
    }
    if (t.contains('farm') || t.contains('pharm')) {
      return Icons.local_pharmacy_outlined;
    }
    return Icons.home_work_outlined;
  }

  String get _typeLabel {
    final t = place.type.toLowerCase();
    if (t == 'hospital') return 'Hospital';
    if (t.contains('urgencia')) return 'Urgencias';
    if (t.contains('clinic') || t == 'clinica') return 'Clínica';
    if (t.contains('farm') || t.contains('pharm')) return 'Farmacia';
    return 'Centro médico';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected
              ? _pinColor.withValues(alpha: 0.07)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? _pinColor.withValues(alpha: 0.35)
                : AppColors.divider,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: _pinColor.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 3))]
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _pinColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, size: 16, color: _pinColor),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  // Type + distance
                  Row(
                    children: [
                      Text(
                        _typeLabel,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: _pinColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '·',
                        style: TextStyle(fontSize: 10, color: AppColors.textMuted.withValues(alpha: 0.5)),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${place.distanceKm.toStringAsFixed(place.distanceKm < 10 ? 1 : 0)} km',
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  // Address
                  if (place.address.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.location_on_outlined, size: 11, color: AppColors.textMuted.withValues(alpha: 0.6)),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            place.address,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textMuted,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
