import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state_manager.dart';
import 'models.dart';

class RentalsScreen extends StatefulWidget {
  const RentalsScreen({super.key});

  @override
  State<RentalsScreen> createState() => _RentalsScreenState();
}

class _RentalsScreenState extends State<RentalsScreen> {
  String _activeFilter = "All";

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CarRentalState>();

    final filteredBookings = state.bookings.where((b) {
      if (_activeFilter == "All") return true;
      return b.status.toLowerCase() == _activeFilter.toLowerCase();
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings & Rentals Log', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Filter pills
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: ["All", "Active", "Scheduled", "Completed", "Cancelled"].map((status) {
                final isSelected = _activeFilter == status;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(status),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _activeFilter = status;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: filteredBookings.isEmpty
                ? const Center(child: Text('No matching rental logs.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredBookings.length,
                    itemBuilder: (context, index) {
                      final booking = filteredBookings[index];
                      final car = state.cars.firstWhere(
                        (c) => c.plateNumber == booking.carPlateNumber,
                        orElse: () => Car(
                          plateNumber: booking.carPlateNumber,
                          brand: 'Unknown',
                          model: 'Vehicle',
                          year: 2024,
                          type: 'Sedan',
                          pricePerDay: 0,
                          status: 'RENTED',
                          fuelType: 'Gas',
                          transmission: 'Auto',
                          seats: 5,
                          specsDescription: '',
                        ),
                      );
                      return _buildBookingCard(context, booking, car, state);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddBookingDialog(context),
        icon: const Icon(Icons.add_task),
        label: const Text('Log Booking'),
      ),
    );
  }

  Widget _buildBookingCard(BuildContext context, Booking booking, Car car, CarRentalState state) {
    Color statusColor;
    switch (booking.status) {
      case "ACTIVE":
        statusColor = Colors.green;
        break;
      case "SCHEDULED":
        statusColor = Colors.orange;
        break;
      case "COMPLETED":
        statusColor = Colors.grey;
        break;
      default:
        statusColor = Colors.red;
    }

    final startStr = DateTime.fromMillisecondsSinceEpoch(booking.startDateMs).toLocal().toString().split(' ').first;
    final endStr = DateTime.fromMillisecondsSinceEpoch(booking.endDateMs).toLocal().toString().split(' ').first;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${car.brand} ${car.model}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    booking.status,
                    style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('Plate Number: ${booking.carPlateNumber}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.blue),
                const SizedBox(width: 8),
                Text(booking.customerName, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.phone, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(booking.customerPhone, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.badge, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text('License: ${booking.customerLicense}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.date_range, size: 16, color: Colors.orange),
                const SizedBox(width: 8),
                Text('$startStr  ➔  $endStr', style: const TextStyle(fontSize: 12)),
              ],
            ),
            if (booking.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Notes: ${booking.notes}', style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey)),
            ],
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Billing Total: ${state.currencySymbol}${booking.totalCost.toStringAsFixed(1)}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                Row(
                  children: [
                    if (booking.status == "ACTIVE") ...[
                      TextButton(
                        onPressed: () {
                          state.updateBookingStatus(booking.id, "COMPLETED");
                        },
                        child: const Text('Complete'),
                      ),
                    ] else if (booking.status == "SCHEDULED") ...[
                      TextButton(
                        onPressed: () {
                          state.updateBookingStatus(booking.id, "ACTIVE");
                        },
                        child: const Text('Start Trip'),
                      ),
                      TextButton(
                        onPressed: () {
                          state.updateBookingStatus(booking.id, "CANCELLED");
                        },
                        child: const Text('Cancel', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                    IconButton(
                      icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
                      onPressed: () {
                        state.deleteBooking(booking);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Log deleted successfully.')),
                        );
                      },
                    ),
                  ],
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  void _showAddBookingDialog(BuildContext context) {
    final state = context.read<CarRentalState>();
    // Maintenance cars genuinely can't be booked. Cars that are currently
    // RENTED can still be booked for a *future* date range as long as it
    // doesn't overlap their existing bookings — that overlap is checked
    // live below as the user picks dates.
    final bookableCars = state.cars.where((c) => c.status != "MAINTENANCE").toList();

    if (bookableCars.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('No Vehicles Available'),
          content: const Text('All cars in your database are in maintenance. Set vehicles as Available first.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
          ],
        ),
      );
      return;
    }

    final clientC = TextEditingController();
    final phoneC = TextEditingController();
    final licenseC = TextEditingController();
    final notesC = TextEditingController();
    int activeSelectionIndex = 0;
    int durationDays = 3;

    // Defaults to today; user can push this into the future for an
    // advance/future booking instead of an immediate rental.
    DateTime selectedStartDate = DateTime.now();

    bool isSameCalendarDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final chosenCar = bookableCars[activeSelectionIndex];
            final cost = chosenCar.pricePerDay * durationDays;
            final isFutureBooking = !isSameCalendarDay(selectedStartDate, DateTime.now());
            final dateLabel =
                '${selectedStartDate.day.toString().padLeft(2, '0')}/${selectedStartDate.month.toString().padLeft(2, '0')}/${selectedStartDate.year}';

            final proposedStartMs = selectedStartDate.millisecondsSinceEpoch;
            final proposedEndMs = selectedStartDate.add(Duration(days: durationDays)).millisecondsSinceEpoch;
            final hasConflict = state.hasBookingConflict(chosenCar.plateNumber, proposedStartMs, proposedEndMs);
            final carUpcoming = state.upcomingBookingsForCar(chosenCar.plateNumber);

            return AlertDialog(
              title: const Text('Log New Lease Booking'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: activeSelectionIndex,
                      items: bookableCars.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final car = entry.value;
                        final tag = car.status == "RENTED" ? '  •  currently rented' : '';
                        return DropdownMenuItem(
                          value: idx,
                          child: Text(
                            '${car.brand} ${car.model} (${state.currencySymbol}${car.pricePerDay.toStringAsFixed(0)}/day)$tag',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setDialogState(() {
                          activeSelectionIndex = val!;
                        });
                      },
                      decoration: const InputDecoration(labelText: 'Car Lease Assignment'),
                    ),
                    if (carUpcoming.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Existing bookings for this car:',
                          style: TextStyle(fontSize: 11, color: Colors.grey[700], fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 4),
                      ...carUpcoming.map((b) {
                        final s = DateTime.fromMillisecondsSinceEpoch(b.startDateMs);
                        final e = DateTime.fromMillisecondsSinceEpoch(b.endDateMs);
                        String fmt(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            '• ${fmt(s)} – ${fmt(e)}  (${b.status.toLowerCase()}) — ${b.customerName}',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        );
                      }),
                      const SizedBox(height: 4),
                    ],
                    TextField(controller: clientC, decoration: const InputDecoration(labelText: 'Client Full Name')),
                    TextField(controller: phoneC, decoration: const InputDecoration(labelText: 'Contact Number/Phone')),
                    TextField(controller: licenseC, decoration: const InputDecoration(labelText: 'License Reference #')),
                    TextField(controller: notesC, decoration: const InputDecoration(labelText: 'Special operational notes')),
                    const SizedBox(height: 16),

                    // --- Start date picker (this is what enables future bookings) ---
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedStartDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 1)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setDialogState(() {
                            selectedStartDate = DateTime(picked.year, picked.month, picked.day,
                                DateTime.now().hour, DateTime.now().minute);
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Rental Start Date',
                          prefixIcon: Icon(Icons.calendar_today, size: 18),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(dateLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
                            const Icon(Icons.edit_calendar, size: 18, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                    if (isFutureBooking) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.event_available, size: 14, color: Colors.orange),
                              SizedBox(width: 6),
                              Text(
                                'This will be saved as a future booking (Scheduled), not an active rental.',
                                style: TextStyle(fontSize: 11, color: Colors.orange),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (hasConflict) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.warning_amber_rounded, size: 14, color: Colors.red),
                              SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'This car is already booked for an overlapping date range. Pick a different date or car.',
                                  style: TextStyle(fontSize: 11, color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Lease Duration Days:'),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () {
                                if (durationDays > 1) {
                                  setDialogState(() => durationDays--);
                                }
                              },
                            ),
                            Text('$durationDays Days', style: const TextStyle(fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                setDialogState(() => durationDays++);
                              },
                            ),
                          ],
                        )
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Calculated Cost (${durationDays}d):', style: const TextStyle(fontSize: 14)),
                        Text(
                          '${state.currencySymbol}${cost.toStringAsFixed(1)}',
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Theme.of(context).colorScheme.primary),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: hasConflict
                      ? null
                      : () {
                          if (clientC.text.isEmpty || phoneC.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name & phone are compulsory.')));
                            return;
                          }
                          final startMs = selectedStartDate.millisecondsSinceEpoch;
                          final endMs = selectedStartDate.add(Duration(days: durationDays)).millisecondsSinceEpoch;

                          // Re-check right before saving in case dialog state is stale.
                          if (state.hasBookingConflict(chosenCar.plateNumber, startMs, endMs)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('This car was just booked for an overlapping date range.')),
                            );
                            return;
                          }

                          final bookingStatus = isFutureBooking ? "SCHEDULED" : "ACTIVE";

                          state.addBooking(Booking(
                            id: 'B-${DateTime.now().millisecondsSinceEpoch}',
                            carPlateNumber: chosenCar.plateNumber,
                            customerName: clientC.text.trim(),
                            customerPhone: phoneC.text.trim(),
                            customerLicense: licenseC.text.trim().toUpperCase(),
                            startDateMs: startMs,
                            endDateMs: endMs,
                            totalCost: cost,
                            status: bookingStatus,
                            notes: notesC.text.trim(),
                          ));
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(isFutureBooking
                                ? 'Future booking scheduled for $dateLabel.'
                                : 'Active rental booked successfully.')),
                          );
                        },
                  child: const Text('Add Ride'),
                )
              ],
            );
          },
        );
      },
    );
  }
}
