// lib/widgets/chart/simple_price_chart.dart
import 'package:flutter/material.dart';

class SimplePriceChart extends StatelessWidget {
  final List<double> prices;

  const SimplePriceChart({super.key, required this.prices});

  @override
  Widget build(BuildContext context) {
    if (prices.isEmpty) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Text(
            'Sin datos',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(8),
      child: CustomPaint(
        painter: PriceChartPainter(prices),
        size: Size.infinite,
      ),
    );
  }
}

class PriceChartPainter extends CustomPainter {
  final List<double> prices;
  final Paint linePaint;

  PriceChartPainter(this.prices)
      : linePaint = Paint()
          ..color = Colors.blue
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    if (prices.length < 2) return;

    final double width = size.width;
    final double height = size.height;
    final double minPrice = prices.reduce((a, b) => a < b ? a : b);
    final double maxPrice = prices.reduce((a, b) => a > b ? a : b);
    final double priceRange = maxPrice - minPrice;

    if (priceRange == 0) return;

    final List<Offset> points = [];
    for (int i = 0; i < prices.length; i++) {
      final double x = (i / (prices.length - 1)) * width;
      final double y = height - ((prices[i] - minPrice) / priceRange) * height;
      points.add(Offset(x, y));
    }

    final Path path = Path();
    path.addPolygon(points, false); // ✅ Usa addPolygon, no addPoints
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}