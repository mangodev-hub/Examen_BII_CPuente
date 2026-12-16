import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/services/fall_detector.dart';

/// Gráfica de los últimos segundos con las líneas de umbral:
/// caída libre (abajo), gravedad en reposo y golpe (arriba).
class AccelerationChart extends StatelessWidget {
  const AccelerationChart({
    super.key,
    required this.values,
    required this.capacity,
    this.config = const FallDetectorConfig(),
    this.maxValue = 40,
    this.height = 160,
  });

  final List<double> values;
  final int capacity;
  final FallDetectorConfig config;
  final double maxValue;
  final double height;

  static const double gravity = 9.81;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Gráfica de aceleración de los últimos segundos',
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.fromHeight(height),
          painter: _ChartPainter(
            values: values,
            capacity: capacity,
            maxValue: maxValue,
            freeFall: config.freeFallThreshold,
            impact: config.impactThreshold,
          ),
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.values,
    required this.capacity,
    required this.maxValue,
    required this.freeFall,
    required this.impact,
  });

  final List<double> values;
  final int capacity;
  final double maxValue;
  final double freeFall;
  final double impact;

  double _y(Size size, double v) {
    return size.height - (v.clamp(0, maxValue) / maxValue) * size.height;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _threshold(canvas, size, impact, AppColors.danger, 'Golpe');
    _threshold(
      canvas,
      size,
      AccelerationChart.gravity,
      AppColors.textSecondary,
      'Reposo',
    );
    _threshold(canvas, size, freeFall, AppColors.warning, 'Caída libre');

    if (values.length < 2) return;

    final double step = size.width / (capacity - 1);
    final double offsetX = (capacity - values.length) * step;
    final Path path = Path();

    for (int i = 0; i < values.length; i++) {
      final double x = offsetX + i * step;
      final double y = _y(size, values[i]);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _threshold(
    Canvas canvas,
    Size size,
    double value,
    Color color,
    String label,
  ) {
    final double y = _y(size, value);
    final Paint paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 1;

    const double dash = 4;
    for (double x = 0; x < size.width; x += dash * 2) {
      canvas.drawLine(Offset(x, y), Offset(x + dash, y), paint);
    }

    final TextPainter text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(fontFamily: 'Poppins', fontSize: 10, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, Offset(size.width - text.width, y - text.height - 1));
  }

  @override
  bool shouldRepaint(_ChartPainter old) => old.values != values;
}
