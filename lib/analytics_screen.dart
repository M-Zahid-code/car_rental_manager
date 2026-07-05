import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state_manager.dart';
import 'models.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CarRentalState>();

    // Calculate metrics
    final totalVehicles = state.cars.length;
    final rentedCount = state.cars.where((c) => c.status == "RENTED").length;
    final utilization = totalVehicles == 0 ? 0.0 : (rentedCount / totalVehicles) * 100;

    final settledBookings = state.bookings.where((b) => b.status == "COMPLETED" || b.status == "ACTIVE").toList();
    final avgCost = settledBookings.isEmpty
        ? 0.0
        : settledBookings.fold(0.0, (sum, item) => sum + item.totalCost) / settledBookings.length;

    // Leaderboard
    final carEarnings = <String, double>{};
    for (var b in state.bookings) {
      if (b.status == "ACTIVE" || b.status == "COMPLETED") {
        carEarnings[b.carPlateNumber] = (carEarnings[b.carPlateNumber] ?? 0.0) + b.totalCost;
      }
    }

    final sortedEntries = carEarnings.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fleet Intelligence', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Business Core Indicators',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            // Row metrics
            Row(
              children: [
                Expanded(
                  child: _buildMetricBlock(
                    context: context,
                    title: 'Utilization Rate',
                    value: '${utilization.toStringAsFixed(1)}%',
                    icon: Icons.pie_chart,
                    color: Colors.purple,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricBlock(
                    context: context,
                    title: 'Average Ticket',
                    value: '${state.currencySymbol}${avgCost.toStringAsFixed(0)}',
                    icon: Icons.analytics_rounded,
                    color: Colors.indigo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Bar Chart Container
            const Text(
              'Revenue Growth Scale (Demo Logs)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                child: SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: RevenueBarPainter(
                      data: [3500, 4800, 4200, 6100, 5200, state.totalEarnings],
                      labels: const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Current'],
                      primaryColor: Theme.of(context).colorScheme.primary,
                      gridColor: Theme.of(context).dividerColor.withOpacity(0.4),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Vehicles Leaderboard
            const Text(
              'Leaderboard (Top Vehicle Earnings)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (sortedEntries.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(child: Text('No earnings logged yet.')),
                ),
              )
            else
              Card(
                child: ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: min(sortedEntries.length, 3),
                  separatorBuilder: (context, idx) => const Divider(height: 1),
                  itemBuilder: (context, idx) {
                    final entry = sortedEntries[idx];
                    final plate = entry.key;
                    final earnings = entry.value;

                    final matchingCar = state.cars.firstWhere(
                      (c) => c.plateNumber == plate,
                      orElse: () => Car(
                        plateNumber: plate,
                        brand: 'Unknown',
                        model: 'Vehicle ID',
                        year: 2024,
                        type: 'Dynamic',
                        pricePerDay: 0,
                        status: 'RENTED',
                        fuelType: 'Petrol',
                        transmission: 'Auto',
                        seats: 5,
                        specsDescription: '',
                      ),
                    );

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        child: Text('#${idx + 1}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                      ),
                      title: Text('${matchingCar.brand} ${matchingCar.model}'),
                      subtitle: Text('Plate Number: $plate'),
                      trailing: Text(
                        '${state.currencySymbol}${earnings.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricBlock({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                  ),
                  Text(
                    title,
                    style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class RevenueBarPainter extends CustomPainter {
  final List<double> data;
  final List<String> labels;
  final Color primaryColor;
  final Color gridColor;

  RevenueBarPainter({
    required this.data,
    required this.labels,
    required this.primaryColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final maxVal = data.reduce(max);
    final limit = maxVal == 0 ? 100.0 : maxVal * 1.15;

    final axisPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.0;

    final barPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;

    // Draw reference horizontal grid lines
    const gridLines = 4;
    for (int i = 0; i <= gridLines; i++) {
      final y = size.height - (i * (size.height - 20) / gridLines) - 20;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), axisPaint);
    }

    final barCount = data.length;
    final spacing = size.width / (barCount * 1.5);
    final barWidth = (size.width - (spacing * (barCount + 1))) / barCount;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (int i = 0; i < barCount; i++) {
      final x = spacing + i * (barWidth + spacing);
      final rawHeight = (data[i] / limit) * (size.height - 30);
      final y = size.height - 20 - rawHeight;

      // Paint Bar rect
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barWidth, rawHeight),
        const Radius.circular(4),
      );
      canvas.drawRRect(rect, barPaint);

      // Paint Labels text
      textPainter.text = TextSpan(
        text: labels[i],
        style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x + (barWidth - textPainter.width) / 2, size.height - 16));

      // Paint Value labels on top of the bars
      textPainter.text = TextSpan(
        text: '\$${data[i].toStringAsFixed(0)}',
        style: TextStyle(fontSize: 8, color: primaryColor, fontWeight: FontWeight.bold),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x + (barWidth - textPainter.width) / 2, y - 12));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
