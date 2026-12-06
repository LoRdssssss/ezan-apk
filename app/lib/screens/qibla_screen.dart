import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:vakit_rehberi/services/app_state.dart';
import 'package:vakit_rehberi/services/native_bridge.dart';

class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final qiblaAngle = state.qiblaBearing();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('${state.selectedCity.name} • Kıble')),
      body: SafeArea(
        child: StreamBuilder<CompassSample>(
          stream: state.compassStream(),
          builder: (context, snapshot) {
            final sample = snapshot.data;
            final hasSensor = sample?.available ?? false;
            final azimuth = sample?.azimuth ?? 0.0;
            final delta = ((qiblaAngle - azimuth + 540) % 360) - 180;
            final aligned = hasSensor && delta.abs() < 5.0;

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          'Kıble Açısı: ${qiblaAngle.toStringAsFixed(1)}° (Kuzeyden Saat Yönü)',
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: 240,
                          height: 240,
                          child: CustomPaint(
                            painter: _CompassPainter(
                              azimuthDeg: azimuth,
                              qiblaDeg: qiblaAngle,
                              primaryColor: scheme.primary,
                              aligned: aligned,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (hasSensor)
                          Text(
                            aligned
                                ? 'Kıble yönü hizalandı'
                                : '${delta > 0 ? "Sağa" : "Sola"} ${delta.abs().toStringAsFixed(0)}° dönün',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: aligned ? scheme.primary : null,
                                ),
                          )
                        else
                          Text(
                            'Bu cihazda/emülatörde manyetometre sensörü yok. Güneş veya harita yönüne göre Kuzeyden ${qiblaAngle.toStringAsFixed(1)}° açısını kullanabilirsiniz.',
                            textAlign: TextAlign.center,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Kalibrasyon uyarısı: Metal yüzeylerden ve mıknatıslı kılıflardan uzaklaşın; telefonu 8 şeklinde birkaç kez hareket ettirin.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter({
    required this.azimuthDeg,
    required this.qiblaDeg,
    required this.primaryColor,
    required this.aligned,
  });

  final double azimuthDeg;
  final double qiblaDeg;
  final Color primaryColor;
  final bool aligned;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = aligned ? 6 : 3
      ..color = aligned ? primaryColor : primaryColor.withValues(alpha: 0.35);
    canvas.drawCircle(center, radius, ringPaint);

    // Draw Qibla needle relative to device heading.
    final angleRad = (qiblaDeg - azimuthDeg - 90) * math.pi / 180.0;
    final tip = Offset(
      center.dx + (radius - 18) * math.cos(angleRad),
      center.dy + (radius - 18) * math.sin(angleRad),
    );
    final needlePaint = Paint()
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = primaryColor;
    canvas.drawLine(center, tip, needlePaint);
    canvas.drawCircle(tip, 8, Paint()..color = primaryColor);
    canvas.drawCircle(center, 6, Paint()..color = primaryColor);
  }

  @override
  bool shouldRepaint(covariant _CompassPainter oldDelegate) =>
      oldDelegate.azimuthDeg != azimuthDeg || oldDelegate.aligned != aligned;
}
