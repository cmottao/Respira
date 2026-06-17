import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import '../models/weather_data.dart';

/// AQI section — colored gradient header with a decorative blob, a numeric AQI
/// in DM Mono, and a bottom scale with color-coded EPA category labels.
class AqiCard extends StatefulWidget {
  final WeatherData data;

  const AqiCard({super.key, required this.data});

  @override
  State<AqiCard> createState() => _AqiCardState();
}

class _AqiCardState extends State<AqiCard> with TickerProviderStateMixin {
  late final AnimationController _markerCtrl;
  late final Animation<double> _markerAnim;
  late final AnimationController _counterCtrl;
  late final Animation<double> _counterAnim;

  @override
  void initState() {
    super.initState();

    // Scale marker — springs in at section reveal time
    _markerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _markerAnim = CurvedAnimation(
      parent: _markerCtrl,
      curve: const Cubic(0.34, 1.56, 0.64, 1),
    );
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) _markerCtrl.forward();
    });

    // AQI number counts up from 0
    _counterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _counterAnim = Tween<double>(
      begin: 0,
      end: (widget.data.aqi ?? 0).toDouble(),
    ).animate(CurvedAnimation(parent: _counterCtrl, curve: Curves.easeOut));
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) _counterCtrl.forward();
    });
  }

  @override
  void dispose() {
    _markerCtrl.dispose();
    _counterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          children: [
            _AqiTop(data: widget.data, counterAnim: _counterAnim),
            _AqiScale(aqi: widget.data.aqi, anim: _markerAnim),
          ],
        ),
      ),
    );
  }
}

class _AqiTop extends StatelessWidget {
  final WeatherData data;
  final Animation<double> counterAnim;
  const _AqiTop({required this.data, required this.counterAnim});

  LinearGradient _gradient(int? aqi) {
    if (aqi == null || aqi <= 50) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF065F46), AppColors.semanticGood],
      );
    }
    if (aqi <= 100) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.aqiTopStart, AppColors.aqiTopEnd],
      );
    }
    if (aqi <= 150) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFBF360C), Color(0xFFE65100)],
      );
    }
    if (aqi <= 200) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFB71C1C), AppColors.semanticDanger],
      );
    }
    if (aqi <= 300) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF4A148C), AppColors.hazardousPurple],
      );
    }
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF880E4F), AppColors.aqiExtreme],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: _gradient(data.aqi)),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Decorative blob — top right, mockup .aqi-top::after
          Positioned(
            top: -30,
            right: -20,
            child: IgnorePointer(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: counterAnim,
                  builder: (_, _) => Text(
                    data.aqi == null ? '—' : counterAnim.value.toInt().toString(),
                    style: AppTypography.mono(
                      size: 52,
                      weight: FontWeight.w500,
                      letterSpacing: -1,
                      height: 1,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ÍNDICE AQI',
                        style: AppTypography.body(
                          size: 10,
                          weight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data.aqiStatus ?? '—',
                        style: AppTypography.display(
                          size: 21,
                          weight: FontWeight.w800,
                          letterSpacing: -0.2,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data.aqiMessage ?? '',
                        style: AppTypography.body(
                          size: 11.5,
                          weight: FontWeight.w400,
                          height: 1.45,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AqiScale extends StatelessWidget {
  final int? aqi;
  final Animation<double> anim;
  const _AqiScale({required this.aqi, required this.anim});

  double get _markerPosition => ((aqi ?? 0) / 300).clamp(0.0, 1.0);

  Color _markerBorder() {
    final a = aqi ?? 0;
    if (a <= 50) return AppColors.semanticGood;
    if (a <= 100) return AppColors.aqiTopEnd;
    if (a <= 150) return const Color(0xFFE65100);
    if (a <= 200) return AppColors.semanticDanger;
    if (a <= 300) return AppColors.hazardousPurple;
    return AppColors.aqiExtreme;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      color: Colors.white,
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final markerLeft = _markerPosition * constraints.maxWidth;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.aqiGood,
                          AppColors.aqiModerate,
                          AppColors.aqiUnhealthySensitive,
                          AppColors.aqiUnhealthy,
                          AppColors.aqiVeryUnhealthy,
                          AppColors.aqiHazardous,
                          AppColors.aqiExtreme,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: markerLeft - 8,
                    top: -4,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.3, end: 1).animate(anim),
                      child: FadeTransition(
                        opacity: anim,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(
                              color: _markerBorder(),
                              width: 2.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ScaleLabel('Buena',        color: AppColors.semanticGood),
              _ScaleLabel('Moderada',     color: AppColors.semanticWarn),
              _ScaleLabel('No saludable', color: AppColors.semanticDanger),
              _ScaleLabel('Peligrosa',    color: AppColors.hazardousPurple),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScaleLabel extends StatelessWidget {
  final String text;
  final Color color;
  const _ScaleLabel(this.text, {required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.mono(
        size: 9,
        weight: FontWeight.w500,
        color: color,
      ),
    );
  }
}
