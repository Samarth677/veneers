import 'package:flutter/material.dart';
import 'package:veneers_app/core/theme.dart';

class MascotAvatar extends StatelessWidget {
  const MascotAvatar({
    super.key,
    required this.winkProgress,
    this.size = 180,
  });

  final double winkProgress;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MascotPainter(winkProgress: winkProgress),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  _MascotPainter({required this.winkProgress});

  final double winkProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final backgroundPaint = Paint()
      ..shader = AppGradients.background.createShader(bounds)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);

    final circleCenter = size.center(Offset.zero);
    final radius = size.width * 0.48;
    canvas.drawCircle(circleCenter, radius, backgroundPaint);

    final toothTop = Offset(size.width / 2, size.height * 0.32);
    final toothWidth = size.width * 0.46;
    final toothHeight = size.height * 0.5;

    final toothPath = Path()
      ..moveTo(toothTop.dx, toothTop.dy)
      ..cubicTo(
        toothTop.dx + toothWidth * 0.34,
        toothTop.dy - toothHeight * 0.2,
        toothTop.dx + toothWidth * 0.6,
        toothTop.dy + toothHeight * 0.18,
        toothTop.dx + toothWidth * 0.3,
        toothTop.dy + toothHeight * 0.56,
      )
      ..lineTo(
        toothTop.dx + toothWidth * 0.25,
        toothTop.dy + toothHeight * 0.95,
      )
      ..quadraticBezierTo(
        toothTop.dx + toothWidth * 0.05,
        toothTop.dy + toothHeight * 1.1,
        toothTop.dx,
        toothTop.dy + toothHeight * 0.9,
      )
      ..quadraticBezierTo(
        toothTop.dx - toothWidth * 0.05,
        toothTop.dy + toothHeight * 1.1,
        toothTop.dx - toothWidth * 0.25,
        toothTop.dy + toothHeight * 0.95,
      )
      ..lineTo(
        toothTop.dx - toothWidth * 0.3,
        toothTop.dy + toothHeight * 0.56,
      )
      ..cubicTo(
        toothTop.dx - toothWidth * 0.6,
        toothTop.dy + toothHeight * 0.18,
        toothTop.dx - toothWidth * 0.34,
        toothTop.dy - toothHeight * 0.2,
        toothTop.dx,
        toothTop.dy,
      );

    final toothPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFFF2F6FF)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(toothPath.getBounds())
      ..style = PaintingStyle.fill;
    canvas.drawPath(toothPath, toothPaint);

    final toothOutline = Paint()
      ..color = const Color(0xFFD8E0FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawPath(toothPath, toothOutline);

    final eyePaint = Paint()
      ..color = const Color(0xFF1E1E4F)
      ..style = PaintingStyle.fill;

    final leftEye = Offset(
      toothTop.dx - toothWidth * 0.18,
      toothTop.dy + toothHeight * 0.3,
    );
    canvas.drawCircle(leftEye, toothWidth * 0.05, eyePaint);

    final winkValue = winkProgress.clamp(0, 1);
    final rightEyeCenter = Offset(
      toothTop.dx + toothWidth * 0.2,
      toothTop.dy + toothHeight * 0.3,
    );
    if (winkValue < 0.7) {
      final winkRadius = toothWidth * 0.05 * (1 - winkValue * 0.4);
      canvas.drawCircle(rightEyeCenter, winkRadius, eyePaint);
    } else {
      final winkStroke = Paint()
        ..color = const Color(0xFF1E1E4F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      final winkLength = toothWidth * 0.16;
      canvas.drawLine(
        Offset(rightEyeCenter.dx - winkLength / 2, rightEyeCenter.dy),
        Offset(rightEyeCenter.dx + winkLength / 2, rightEyeCenter.dy),
        winkStroke,
      );
    }

    final smilePaint = Paint()
      ..color = const Color(0xFFEE6F8F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final mouthRect = Rect.fromCenter(
      center: Offset(toothTop.dx, toothTop.dy + toothHeight * 0.48),
      width: toothWidth * 0.5,
      height: toothHeight * 0.3,
    );
    canvas.drawArc(mouthRect, 0.1, 3.0, false, smilePaint);

    final stethPaint = Paint()
      ..color = const Color(0xFF6C63FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final stethPath = Path()
      ..moveTo(toothTop.dx - toothWidth * 0.5, toothTop.dy + toothHeight * 0.2)
      ..quadraticBezierTo(
        toothTop.dx - toothWidth * 0.7,
        toothTop.dy + toothHeight * 0.4,
        toothTop.dx - toothWidth * 0.45,
        toothTop.dy + toothHeight * 0.7,
      )
      ..lineTo(toothTop.dx - toothWidth * 0.35, toothTop.dy + toothHeight * 0.92);
    canvas.drawPath(stethPath, stethPaint);

    final chestPieceCenter = Offset(
      toothTop.dx - toothWidth * 0.25,
      toothTop.dy + toothHeight * 1.0,
    );
    canvas.drawCircle(
      chestPieceCenter,
      toothWidth * 0.08,
      Paint()
        ..color = const Color(0xFFF9FBFF)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(chestPieceCenter, toothWidth * 0.08, stethPaint);
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) {
    return oldDelegate.winkProgress != winkProgress;
  }
}
