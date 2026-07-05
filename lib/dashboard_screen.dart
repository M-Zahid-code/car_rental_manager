import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state_manager.dart';
import 'models.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onNavigateToFleet;
  final VoidCallback onNavigateToRentals;

  const DashboardScreen({
    super.key,
    required this.onNavigateToFleet,
    required this.onNavigateToRentals,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CarRentalState>();
    final activeBookingsList = state.bookings.where((b) => b.status == "ACTIVE").toList();
    final upcomingBookingsList = state.bookings.where((b) => b.status == "SCHEDULED").toList()
      ..sort((a, b) => a.startDateMs.compareTo(b.startDateMs));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 40.0, bottom: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white24, width: 1.5),
                            ),
                            child: ClipOval(
                              child: state.profileImagePath != null
                                  ? Image.file(
                                      File(state.profileImagePath!),
                                      width: 44,
                                      height: 44,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Container(
                                        color: Colors.white24,
                                        child: const Icon(Icons.person, color: Colors.white, size: 26),
                                      ),
                                    )
                                  : Container(
                                      color: Colors.white24,
                                      child: const Icon(Icons.person, color: Colors.white, size: 26),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Welcome Back, ${state.ownerName}!',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Car Rental Fleet Manager',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Revenue (Active & Settled)',
                            style: TextStyle(color: Colors.white60, fontSize: 13),
                          ),
                          Text(
                            '${state.currencySymbol}${state.totalEarnings.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const Text(
                  'Operations Summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                // 2x2 grid
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        context: context,
                        title: 'Active Rentals',
                        value: state.activeRentalsCount.toString(),
                        icon: Icons.directions_car,
                        color: Colors.blue,
                        onTap: onNavigateToRentals,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        context: context,
                        title: 'Available Cars',
                        value: state.availableCarsCount.toString(),
                        icon: Icons.check_circle,
                        color: Colors.green,
                        onTap: onNavigateToFleet,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        context: context,
                        title: 'Future Bookings',
                        value: state.futureBookingsCount.toString(),
                        icon: Icons.calendar_today,
                        color: Colors.orange,
                        onTap: onNavigateToRentals,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        context: context,
                        title: 'In Maintenance',
                        value: state.maintenanceCarsCount.toString(),
                        icon: Icons.build_outlined,
                        color: Colors.redAccent,
                        onTap: onNavigateToFleet,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Action Panel',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _buildQuickActionCard(context),
                const SizedBox(height: 24),
                const Text(
                  'On Route (Active Rentals)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                if (activeBookingsList.isEmpty)
                  _buildEmptyState()
                else
                  ...activeBookingsList.map((booking) {
                    final car = state.cars.firstWhere(
                      (c) => c.plateNumber == booking.carPlateNumber,
                      orElse: () => Car(
                        plateNumber: 'Unknown',
                        brand: 'Unknown',
                        model: 'Unknown',
                        year: 2024,
                        type: 'Standard',
                        pricePerDay: 0,
                        status: 'RENTED',
                        fuelType: 'Petrol',
                        transmission: 'Auto',
                        seats: 5,
                        specsDescription: '',
                      ),
                    );
                    return _buildRentalListItem(context, booking, car, state);
                  }),
                const SizedBox(height: 24),
                const Text(
                  'Upcoming (Future Bookings)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                if (upcomingBookingsList.isEmpty)
                  _buildEmptyState(message: 'No future bookings scheduled yet.')
                else
                  ...upcomingBookingsList.map((booking) {
                    final car = state.cars.firstWhere(
                      (c) => c.plateNumber == booking.carPlateNumber,
                      orElse: () => Car(
                        plateNumber: 'Unknown',
                        brand: 'Unknown',
                        model: 'Unknown',
                        year: 2024,
                        type: 'Standard',
                        pricePerDay: 0,
                        status: 'RENTED',
                        fuelType: 'Petrol',
                        transmission: 'Auto',
                        seats: 5,
                        specsDescription: '',
                      ),
                    );
                    return _buildUpcomingBookingItem(context, booking, car, state);
                  }),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 12),
              Text(
                value,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                title,
                style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.4),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Icon(Icons.flash_on, color: Colors.amber, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fleet Setup Actions',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    'Directly manage fleet availability or create logistics logs.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onNavigateToFleet,
              child: const Text('Go to Fleet'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({String? message}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 16.0),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.directions_car_filled_outlined, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                message == null ? 'No active fleet rentals on route.' : 'Nothing here yet',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                message ?? 'Log active rides in the Bookings tab to track them here.',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRentalListItem(BuildContext context, Booking booking, Car car, CarRentalState state) {
    final start = DateTime.fromMillisecondsSinceEpoch(booking.startDateMs);
    final end = DateTime.fromMillisecondsSinceEpoch(booking.endDateMs);
    String fmt(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.key, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${car.brand} ${car.model}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Plate: ${booking.carPlateNumber}',
                    style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
                  ),
                  Text(
                    'Client: ${booking.customerName}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.date_range, size: 13, color: Theme.of(context).hintColor),
                      const SizedBox(width: 4),
                      Text(
                        '${fmt(start)}  ➔  ${fmt(end)}',
                        style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${state.currencySymbol}${booking.totalCost.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                TextButton(
                  onPressed: () {
                    context.read<CarRentalState>().updateBookingStatus(booking.id, 'COMPLETED');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Rental designated as COMPLETED')),
                    );
                  },
                  child: const Text('Complete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingBookingItem(BuildContext context, Booking booking, Car car, CarRentalState state) {
    final start = DateTime.fromMillisecondsSinceEpoch(booking.startDateMs);
    final end = DateTime.fromMillisecondsSinceEpoch(booking.endDateMs);
    String fmt(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    final daysAway = start.difference(DateTime.now()).inDays;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.event_available, color: Colors.orange),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${car.brand} ${car.model}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Plate: ${booking.carPlateNumber} • Client: ${booking.customerName}',
                    style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.date_range, size: 13, color: Colors.orange),
                      const SizedBox(width: 4),
                      Text(
                        '${fmt(start)}  ➔  ${fmt(end)}',
                        style: const TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  Text(
                    daysAway <= 0 ? 'Starts today' : 'Starts in $daysAway day(s)',
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${state.currencySymbol}${booking.totalCost.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                TextButton(
                  onPressed: () {
                    context.read<CarRentalState>().updateBookingStatus(booking.id, 'ACTIVE');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Booking started — car marked as Rented.')),
                    );
                  },
                  child: const Text('Start Trip'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

extension LetExtension<T> on T {
  R let<R>(R Function(T) block) => block(this);
}
