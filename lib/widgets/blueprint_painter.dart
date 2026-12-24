import 'package:flutter/material.dart';
import '../models/plan_model.dart';

class BlueprintPainter extends CustomPainter {
  final List<RoomSize> rooms;
  final double canvasWidth;
  final double canvasHeight;

  BlueprintPainter({
    required this.rooms,
    required this.canvasWidth,
    required this.canvasHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white70;

    final bgPaint = Paint()..color = const Color(0xFF0A1128);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final margin = 20.0;
    final availableWidth = size.width - margin * 2;
    final availableHeight = size.height - margin * 2;

    // Building footprint area (approx 60% of width, centered)
    final buildingWidth = availableWidth * 0.6;
    final buildingHeight = availableHeight * 0.55;
    final buildingX = margin + (availableWidth - buildingWidth) / 2;
    final buildingY = margin + (availableHeight - buildingHeight) / 4;

    // Outer building rectangle
    final buildingRect = Rect.fromLTWH(buildingX, buildingY, buildingWidth, buildingHeight);
    paint.color = const Color(0xFF1E293B);
    canvas.drawRect(buildingRect, paint);
    borderPaint.color = Colors.white;
    canvas.drawRect(buildingRect, borderPaint);

    // Title label for building
    _drawLabel(canvas, 'Building Footprint', buildingX, buildingY - 8, paint);

    // Divide building into rooms grid
    final roomCount = rooms.length;
    if (roomCount == 0) return;

    final cols = (roomCount <= 2) ? 1 : 2;
    final rows = (roomCount / cols).ceil();

    final cellWidth = buildingWidth / cols;
    final cellHeight = buildingHeight / rows;

    final colors = [
      const Color(0xFF3B82F6), // Living Room - blue
      const Color(0xFF10B981), // Kitchen - green
      const Color(0xFFF59E0B), // Bedroom - amber
      const Color(0xFFEF4444), // Bathroom - red
      const Color(0xFF8B5CF6), // Toilet - purple
    ];

    for (int i = 0; i < rooms.length && i < colors.length; i++) {
      final room = rooms[i];
      final col = i % cols;
      final row = i ~/ cols;

      final rx = buildingX + col * cellWidth + 4;
      final ry = buildingY + row * cellHeight + 4;
      final rw = cellWidth - 8;
      final rh = cellHeight - 8;

      final roomRect = Rect.fromLTWH(rx, ry, rw, rh);
      paint.color = colors[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(roomRect, const Radius.circular(6)),
        paint,
      );
      borderPaint.color = Colors.white;
      canvas.drawRRect(
        RRect.fromRectAndRadius(roomRect, const Radius.circular(6)),
        borderPaint,
      );

      // Room name
      _drawLabel(canvas, room.name, rx + 6, ry + 6, paint);
    }
  }

  void _drawLabel(Canvas canvas, String text, double x, double y, Paint paint) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(x, y));
  }

  @override
  bool shouldRepaint(covariant BlueprintPainter oldDelegate) {
    return oldDelegate.rooms != rooms ||
        oldDelegate.canvasWidth != canvasWidth ||
        oldDelegate.canvasHeight != canvasHeight;
  }
}

class BlueprintCanvas extends StatelessWidget {
  final List<RoomSize> rooms;

  const BlueprintCanvas({super.key, required this.rooms});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          painter: BlueprintPainter(
            rooms: rooms,
            canvasWidth: constraints.maxWidth,
            canvasHeight: constraints.maxHeight,
          ),
        );
      },
    );
  }
}
