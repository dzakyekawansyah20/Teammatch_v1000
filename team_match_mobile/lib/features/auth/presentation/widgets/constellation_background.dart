import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Titik dalam offset dp dari pojok (dx ke arah dalam horizontal, dy ke arah dalam vertikal).
class _Dot {
  final double dx, dy, r;
  final bool big;
  const _Dot(this.dx, this.dy, this.r, {this.big = false});
}

class _Cluster {
  final List<_Dot> dots;
  final List<List<int>> edges;
  const _Cluster(this.dots, this.edges);
}

// 3 titik (kiri atas, dan kanan bawah setelah diputar)
const _three = _Cluster(
  [
    _Dot(14, 18, 3),
    _Dot(50, 10, 4.5, big: true),
    _Dot(78, 34, 3),
  ],
  [
    [0, 1],
    [1, 2],
  ],
);

// 4 titik (kanan atas, dan kiri bawah setelah diputar)
const _four = _Cluster(
  [
    _Dot(12, 14, 3),
    _Dot(40, 36, 3.5),
    _Dot(74, 12, 4.5, big: true),
    _Dot(96, 40, 3),
  ],
  [
    [0, 1],
    [1, 2],
    [2, 3],
    [1, 3],
  ],
);

class ConstellationPainter extends CustomPainter {
  ConstellationPainter(this.t, {this.topInset = 0, this.bottomInset = 0});
  final double t;
  final double topInset; // ruang status bar / notch, tambahkan agar tidak tertutup
  final double bottomInset; // ruang gesture bar

  Offset _place(_Dot d, Size s, bool right, bool bottom) {
    final x = right ? s.width - d.dx : d.dx;
    final y = bottom ? s.height - bottomInset - d.dy : topInset + d.dy;
    return Offset(x, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xFF60A5FA).withValues(alpha: 0.40)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;

    // (cluster, right, bottom)
    final placements = <(_Cluster, bool, bool)>[
      (_three, false, false), // kiri atas : 3
      (_four, true, false), // kanan atas: 4
      (_four, false, true), // kiri bawah: 4 (dibalik)
      (_three, true, true), // kanan bawah: 3 (dibalik)
    ];

    var seed = 0;
    for (final (cluster, right, bottom) in placements) {
      final pts = [
        for (final d in cluster.dots) _place(d, size, right, bottom),
      ];
      for (final e in cluster.edges) {
        canvas.drawLine(pts[e[0]], pts[e[1]], line);
      }
      for (var i = 0; i < pts.length; i++) {
        final d = cluster.dots[i];
        final o = pts[i];
        final tw =
            (0.75 + 0.25 * math.sin(t * 2 * math.pi + (seed++) * 1.7))
                .clamp(0.0, 1.0);
        canvas.drawCircle(
          o,
          d.r * 3.0,
          Paint()
            ..color = const Color(0xFF3B82F6)
                .withValues(alpha: (0.25 * tw).clamp(0.0, 1.0))
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
        if (d.big) {
          canvas.drawCircle(
            o,
            d.r * 2.0,
            Paint()
              ..color = const Color(0xFF93C5FD)
                  .withValues(alpha: (0.7 * tw).clamp(0.0, 1.0))
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1,
          );
        }
        canvas.drawCircle(o, d.r, Paint()..color = const Color(0xFF3B82F6));
      }
    }
  }

  @override
  bool shouldRepaint(ConstellationPainter old) =>
      old.t != t || old.topInset != topInset || old.bottomInset != bottomInset;
}

class ConstellationBackground extends StatefulWidget {
  const ConstellationBackground({super.key});
  @override
  State<ConstellationBackground> createState() =>
      _ConstellationBackgroundState();
}

class _ConstellationBackgroundState extends State<ConstellationBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(seconds: 7));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    if (MediaQuery.of(context).disableAnimations || isTest) {
      _ctrl.stop();
    } else if (!_ctrl.isAnimating) {
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).padding;
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: ConstellationPainter(
              _ctrl.value,
              topInset: pad.top,
              bottomInset: pad.bottom,
            ),
          ),
        ),
      ),
    );
  }
}
