import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import 'package:app/features/auth/viewmodels/auth_controller.dart';
import 'package:app/shared/widgets/error_view.dart';
import 'package:app/shared/widgets/loading_placeholder.dart';
import '../models/weather_data.dart';
import '../services/weather_service.dart';
import '../viewmodels/weather_viewmodel.dart';
import '../widgets/aqi_card.dart';
import '../widgets/atmospheric_grid.dart';
import '../widgets/pollutant_panel.dart';
import '../widgets/weather_hero.dart';
import '../widgets/weekly_forecast_strip.dart';

class WeatherScreen extends StatefulWidget {
  final AuthController authController;

  const WeatherScreen({super.key, required this.authController});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late final WeatherViewModel _vm;
  bool _isCelsius = true;

  @override
  void initState() {
    super.initState();
    _vm = WeatherViewModel(WeatherService(widget.authController));
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        if (_vm.isLoading) return const LoadingPlaceholder();
        if (_vm.hasError) {
          return ErrorView(
            message: _vm.errorMessage ?? 'Error desconocido',
            onRetry: _vm.load,
            icon: Icons.cloud_off,
          );
        }
        return _WeatherBody(
          data: _vm.data!,
          onRefresh: _vm.load,
          isCelsius: _isCelsius,
          onToggleUnit: () => setState(() => _isCelsius = !_isCelsius),
        );
      },
    );
  }
}

class _WeatherBody extends StatelessWidget {
  final WeatherData data;
  final Future<void> Function() onRefresh;
  final bool isCelsius;
  final VoidCallback onToggleUnit;

  const _WeatherBody({
    required this.data,
    required this.onRefresh,
    required this.isCelsius,
    required this.onToggleUnit,
  });

  /// Right-panel sections, each wrapped in a staggered fade+slide.
  /// Delays are absolute (from widget creation = data arrival), so each section
  /// appears in sequence and internal animations (bar fills, arc, counters)
  /// are coordinated to animate as their section becomes visible.
  List<Widget> _rightPanelContent() {
    return [
      if (data.weekForecast.isNotEmpty)
        _FadeSlide(
          delay: const Duration(milliseconds: 350),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionHeader('Pronóstico semanal'),
              WeeklyForecastStrip(
                  forecast: data.weekForecast, isCelsius: isCelsius),
            ],
          ),
        ),
      _FadeSlide(
        delay: const Duration(milliseconds: 650),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader('Condiciones'),
            AtmosphericGrid(data: data),
          ],
        ),
      ),
      _FadeSlide(
        delay: const Duration(milliseconds: 950),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader('Calidad del aire'),
            AqiCard(data: data),
          ],
        ),
      ),
      _FadeSlide(
        delay: const Duration(milliseconds: 1250),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader('Contaminantes'),
            PollutantPanel(
              pollutants: data.pollutants,
              // Bars start filling as the section fades in
              startDelay: const Duration(milliseconds: 1350),
            ),
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 680;

        if (isWide) {
          // ── Wide (macOS, tablet landscape): sticky left panel + scrolling right
          return Scaffold(
            backgroundColor: AppColors.surfaceSecondary,
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left panel — fixed width, fills row height via stretch
                SizedBox(
                  width: 300,
                  child: WeatherHero(
                    data: data,
                    isCelsius: isCelsius,
                    onToggleUnit: onToggleUnit,
                    isExpanded: true,
                  ),
                ),
                // Right panel — analytics, scrolls independently
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: onRefresh,
                    color: AppColors.primary,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).padding.bottom + 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _rightPanelContent(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // ── Narrow (phone portrait): vertical single-column scroll
        return Scaffold(
          backgroundColor: AppColors.surfaceSecondary,
          body: RefreshIndicator(
            onRefresh: onRefresh,
            color: AppColors.primary,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom + 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WeatherHero(
                    data: data,
                    isCelsius: isCelsius,
                    onToggleUnit: onToggleUnit,
                  ),
                  ..._rightPanelContent(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Text(
        title,
        style: AppTypography.display(
          size: 16,
          weight: FontWeight.w700,
          letterSpacing: -0.3,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

// ── Staggered section reveal — fade + subtle upward slide ────────────────────

class _FadeSlide extends StatefulWidget {
  final Widget child;
  final Duration delay;

  const _FadeSlide({required this.child, required this.delay});

  @override
  State<_FadeSlide> createState() => _FadeSlideState();
}

class _FadeSlideState extends State<_FadeSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
