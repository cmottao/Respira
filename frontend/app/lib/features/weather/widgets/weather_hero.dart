import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_typography.dart';
import '../models/weather_data.dart';

/// Left-panel hero. In narrow layout (isExpanded: false) it is a fixed-height
/// 380 px banner at the top of the scroll. In wide layout (isExpanded: true)
/// it fills the full height of its parent column — use inside a Row with
/// CrossAxisAlignment.stretch and a SizedBox(width: …) wrapper.
///
/// City image (assets/images/large.jpg) is composited below a brand-purple
/// gradient so the image is atmospheric rather than dominant. Falls back to
/// a solid primaryDark if the asset is missing.
class WeatherHero extends StatelessWidget {
  final WeatherData data;
  final bool isCelsius;
  final VoidCallback onToggleUnit;

  /// True when placed in the fixed-width left panel of a wide (≥680 px) layout.
  /// Switches SizedBox(height:380) → StackFit.expand + Spacer-based column.
  final bool isExpanded;

  const WeatherHero({
    super.key,
    required this.data,
    required this.isCelsius,
    required this.onToggleUnit,
    this.isExpanded = false,
  });

  bool get _isSunny {
    final c = data.condition?.toLowerCase() ?? '';
    return c.contains('sol') ||
        c.contains('sun') ||
        c.contains('clear') ||
        c.contains('despej') ||
        c.contains('soleado');
  }

  @override
  Widget build(BuildContext context) {
    final stack = Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.hardEdge,
      children: [
        // ── City image background ───────────────────────────────────────────
        Image.asset(
          'assets/images/large.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              Container(color: AppColors.primaryDark),
        ),
        // ── Brand gradient overlay — tints the photo purple ─────────────────
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: const [0.0, 0.55, 1.0],
              colors: [
                AppColors.primaryDark.withValues(alpha: 0.94),
                AppColors.primary.withValues(alpha: 0.85),
                AppColors.primaryLight.withValues(alpha: 0.78),
              ],
            ),
          ),
        ),
        // ── Decorative blobs ────────────────────────────────────────────────
        Positioned(
          top: -50,
          right: -50,
          child: _Blob(size: 180, opacity: 0.06),
        ),
        Positioned(
          bottom: 10,
          left: -40,
          child: _Blob(size: 120, opacity: 0.04),
        ),
        // ── Content ─────────────────────────────────────────────────────────
        SafeArea(
          bottom: !isExpanded,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LocationRow(isCelsius: isCelsius, onToggle: onToggleUnit),
                // In expanded mode, Spacers distribute vertical space.
                // In narrow mode, fixed gaps keep the layout compact.
                if (isExpanded)
                  const Spacer(flex: 2)
                else
                  const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _TempBlock(data: data, isCelsius: isCelsius)),
                    const SizedBox(width: 12),
                    if (_isSunny) const _SunIcon() else const _RainCloudIcon(),
                  ],
                ),
                if (isExpanded)
                  const Spacer(flex: 3)
                else
                  const SizedBox(height: 10),
                _StatsRow(data: data),
              ],
            ),
          ),
        ),
      ],
    );

    // In expanded mode the parent (SizedBox in a Row with stretch) supplies
    // bounded constraints — return the Stack directly so it fills them.
    if (isExpanded) return stack;

    // Narrow mode: pin to a fixed height so the Stack has bounded constraints.
    return SizedBox(
      width: double.infinity,
      height: 380,
      child: stack,
    );
  }
}

// ── Decorative blob ───────────────────────────────────────────────────────────

class _Blob extends StatelessWidget {
  final double size;
  final double opacity;
  const _Blob({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: opacity),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

// ── Location row + C/F toggle ─────────────────────────────────────────────────

class _LocationRow extends StatelessWidget {
  final bool isCelsius;
  final VoidCallback onToggle;
  const _LocationRow({required this.isCelsius, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.location_on_outlined,
          color: Colors.white.withValues(alpha: 0.85),
          size: 13,
        ),
        const SizedBox(width: 6),
        Text(
          'Bogotá, Colombia',
          style: AppTypography.body(
            size: 12,
            weight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
        const Spacer(),
        _UnitToggle(isCelsius: isCelsius, onToggle: onToggle),
      ],
    );
  }
}

// ── C / F segmented pill ──────────────────────────────────────────────────────

class _UnitToggle extends StatelessWidget {
  final bool isCelsius;
  final VoidCallback onToggle;
  const _UnitToggle({required this.isCelsius, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _UnitOption(label: '°C', selected: isCelsius),
            _UnitOption(label: '°F', selected: !isCelsius),
          ],
        ),
      ),
    );
  }
}

class _UnitOption extends StatelessWidget {
  final String label;
  final bool selected;
  const _UnitOption({required this.label, required this.selected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: selected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: AppTypography.mono(
          size: 11,
          weight: FontWeight.w600,
          color: selected
              ? AppColors.primary
              : Colors.white.withValues(alpha: 0.65),
        ),
      ),
    );
  }
}

// ── Temperature block — counts up from 0 to actual value on mount ────────────

class _TempBlock extends StatefulWidget {
  final WeatherData data;
  final bool isCelsius;
  const _TempBlock({required this.data, required this.isCelsius});

  @override
  State<_TempBlock> createState() => _TempBlockState();
}

class _TempBlockState extends State<_TempBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _tempAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _tempAnim = Tween<double>(
      begin: 0,
      end: widget.data.temperature ?? 0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // Converts the animated raw-Celsius value to the display unit.
  double get _displayTemp {
    final raw = _tempAnim.value;
    return widget.isCelsius ? raw : raw * 9 / 5 + 32;
  }

  double? get _feelsLike {
    final raw = widget.data.feelsLike;
    if (raw == null) return null;
    return widget.isCelsius ? raw : raw * 9 / 5 + 32;
  }

  String get _unit => widget.isCelsius ? '°C' : '°F';

  String get _timeStr {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _tempAnim,
      builder: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: _displayTemp.toStringAsFixed(0),
                  style: AppTypography.mono(
                    size: 72,
                    weight: FontWeight.w400,
                    letterSpacing: -2,
                    height: 1,
                    color: Colors.white,
                  ),
                ),
                TextSpan(
                  text: _unit,
                  style: AppTypography.mono(
                    size: 26,
                    weight: FontWeight.w400,
                    height: 1,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            widget.data.condition ?? '—',
            style: AppTypography.body(
              size: 14,
              weight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$_timeStr  ·  Sensación ${_feelsLike?.toStringAsFixed(0) ?? '—'}$_unit',
            style: AppTypography.body(
              size: 11,
              color: Colors.white.withValues(alpha: 0.58),
            ),
          ),
          if (widget.data.rainProbability != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.water_drop_outlined,
                  size: 11,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
                const SizedBox(width: 4),
                Text(
                  '${widget.data.rainProbability}% lluvia',
                  style: AppTypography.body(
                    size: 11,
                    weight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ── Stats grid — top-bordered 2×2 ────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final WeatherData data;
  const _StatsRow({required this.data});

  @override
  Widget build(BuildContext context) {
    final divH = Container(
      height: 1,
      color: Colors.white.withValues(alpha: 0.14),
    );
    final divV = Container(
      width: 1,
      color: Colors.white.withValues(alpha: 0.18),
    );
    return Container(
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.20),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _StatCell(
                    value: '${data.altitude?.toString() ?? '—'} m',
                    label: 'Altitud',
                  ),
                ),
                divV,
                Expanded(
                  child: _StatCell(
                    value: 'UV ${data.uvIndex?.toString() ?? '—'}',
                    label: 'Índice UV',
                    valueColor: AppColors.statTintAmber,
                  ),
                ),
              ],
            ),
          ),
          divH,
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _StatCell(
                    value: '${data.pressure?.toStringAsFixed(0) ?? '—'} hPa',
                    label: 'Presión',
                  ),
                ),
                divV,
                Expanded(
                  child: _StatCell(
                    value: '${data.visibility?.toStringAsFixed(1) ?? '—'} km',
                    label: 'Visibilidad',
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

class _StatCell extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;

  const _StatCell({
    required this.value,
    required this.label,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTypography.mono(
              size: 13,
              weight: FontWeight.w500,
              color: valueColor ?? Colors.white.withValues(alpha: 0.92),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: AppTypography.body(
              size: 10,
              color: Colors.white.withValues(alpha: 0.52),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sun icon — gently pulsing circle with rays ────────────────────────────────

class _SunIcon extends StatefulWidget {
  const _SunIcon();

  @override
  State<_SunIcon> createState() => _SunIconState();
}

class _SunIconState extends State<_SunIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      height: 88,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (_, _) => CustomPaint(
          painter: _SunPainter(pulse: _pulse.value),
        ),
      ),
    );
  }
}

class _SunPainter extends CustomPainter {
  final double pulse; // 0..1 (ease in-out)
  const _SunPainter({required this.pulse});

  static const double _coreR = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Soft outer glow — breathes with pulse
    canvas.drawCircle(
      center,
      _coreR + 10 + 4 * pulse,
      Paint()
        ..color =
            AppColors.sunGold.withValues(alpha: 0.10 + 0.08 * pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Core disc
    canvas.drawCircle(
      center,
      _coreR + 1.5 * pulse,
      Paint()
        ..color = AppColors.sunGold.withValues(alpha: 0.88)
        ..style = PaintingStyle.fill,
    );

    // Inner highlight
    canvas.drawCircle(
      center,
      _coreR * 0.52,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.30 + 0.15 * pulse)
        ..style = PaintingStyle.fill,
    );

    // 8 rays — length breathes
    final rayPaint = Paint()
      ..color = AppColors.sunGold.withValues(alpha: 0.48 + 0.28 * pulse)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const innerR = _coreR + 5;
    final outerR = _coreR + 13 + 4 * pulse;
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      canvas.drawLine(
        Offset(
          center.dx + innerR * math.cos(angle),
          center.dy + innerR * math.sin(angle),
        ),
        Offset(
          center.dx + outerR * math.cos(angle),
          center.dy + outerR * math.sin(angle),
        ),
        rayPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_SunPainter old) => old.pulse != pulse;
}

// ── Rain cloud icon — 5 staggered drops falling from the cloud ────────────────

class _RainCloudIcon extends StatefulWidget {
  const _RainCloudIcon();

  @override
  State<_RainCloudIcon> createState() => _RainCloudIconState();
}

class _RainCloudIconState extends State<_RainCloudIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      height: 88,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) => CustomPaint(
          painter: _RainCloudPainter(progress: _ctrl.value),
        ),
      ),
    );
  }
}

class _RainCloudPainter extends CustomPainter {
  final double progress;
  _RainCloudPainter({required this.progress});

  static const List<({Offset start, Offset end, double phase})> _drops = [
    (start: Offset(22, 46), end: Offset(20, 52), phase: 0.00),
    (start: Offset(30, 46), end: Offset(28, 52), phase: 0.20),
    (start: Offset(38, 46), end: Offset(36, 52), phase: 0.40),
    (start: Offset(26, 52), end: Offset(24, 58), phase: 0.10),
    (start: Offset(34, 52), end: Offset(32, 58), phase: 0.30),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 64;
    canvas.save();
    canvas.scale(scale);

    final cloudFill = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;
    final cloudStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final cloud = Path()
      ..moveTo(16, 38)
      ..arcToPoint(
        const Offset(20, 18.9),
        radius: const Radius.circular(10),
        clockwise: false,
      )
      ..arcToPoint(
        const Offset(46, 38),
        radius: const Radius.circular(14),
        clockwise: false,
      )
      ..close();
    canvas.drawPath(cloud, cloudFill);
    canvas.drawPath(cloud, cloudStroke);

    final dropPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (final d in _drops) {
      final t = (progress + d.phase) % 1.0;
      double opacity;
      double dy;
      if (t < 0.65) {
        final eased = (1 - math.cos(t / 0.65 * math.pi)) / 2;
        dy = 5 * eased;
        opacity = 1.0 - (eased * 0.9);
      } else {
        dy = 0;
        opacity = 0;
      }
      dropPaint.color = Colors.white.withValues(alpha: opacity);
      canvas.drawLine(
        Offset(d.start.dx, d.start.dy + dy),
        Offset(d.end.dx, d.end.dy + dy),
        dropPaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_RainCloudPainter old) => old.progress != progress;
}
