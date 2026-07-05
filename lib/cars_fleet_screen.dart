import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state_manager.dart';
import 'models.dart';

class CarsFleetScreen extends StatefulWidget {
  const CarsFleetScreen({super.key});

  @override
  State<CarsFleetScreen> createState() => _CarsFleetScreenState();
}

class _CarsFleetScreenState extends State<CarsFleetScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = "All";
  String _selectedStatus = "All";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CarRentalState>();

    // Apply client filters
    final filteredCars = state.cars.where((car) {
      final matchesSearch = car.brand.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          car.model.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          car.plateNumber.toLowerCase().contains(_searchController.text.toLowerCase());

      final matchesCategory = _selectedCategory == "All" || car.type.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesStatus = _selectedStatus == "All" || car.status.toLowerCase() == _selectedStatus.toLowerCase();

      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fleet Database', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Search & Filter Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search brand, model, or plate...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),

          // Category Pills Selector
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ["All", "Sedan", "SUV", "Luxury", "Sports"].map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    selected: isSelected,
                    label: Text(cat),
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = cat;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),

          // Status Divider
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ["All", "Available", "Rented", "Maintenance"].map((status) {
                final isSelected = _selectedStatus == status;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(status),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedStatus = status;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 12),

          // Grid List
          Expanded(
            child: filteredCars.isEmpty
                ? const Center(child: Text('No vehicles found in fleet.'))
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: filteredCars.length,
                    itemBuilder: (context, index) {
                      final car = filteredCars[index];
                      return _buildCarGridCard(context, car, state);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCarDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Vehicle'),
      ),
    );
  }

  Widget _buildCarGridCard(BuildContext context, Car car, CarRentalState state) {
    Color statusColor;
    if (car.status == "AVAILABLE") {
      statusColor = Colors.green;
    } else if (car.status == "RENTED") {
      statusColor = Colors.blue;
    } else {
      statusColor = Colors.orange;
    }

    return Card(
      child: InkWell(
        onTap: () => _showCarDetailsDialog(context, car, state),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  car.status,
                  style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
              const Spacer(),
              Text(
                '${car.brand} ${car.model}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${car.year} • ${car.type}',
                style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(Icons.airline_seat_recline_normal, size: 16, color: Theme.of(context).hintColor),
                  Text('${car.seats} Seats', style: const TextStyle(fontSize: 11)),
                  Icon(Icons.local_gas_station_outlined, size: 16, color: Theme.of(context).hintColor),
                  Text(car.transmission, style: const TextStyle(fontSize: 11)),
                ],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${state.currencySymbol}${car.pricePerDay.toStringAsFixed(0)}/d',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 10),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCarDetailsDialog(BuildContext context, Car car, CarRentalState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${car.brand} ${car.model}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  IconButton(
                    onPressed: () {
                      state.deleteCar(car);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${car.brand} removed from fleet.')),
                      );
                    },
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  )
                ],
              ),
              Text('License Plate: ${car.plateNumber}', style: const TextStyle(color: Colors.grey)),
              const Divider(height: 24),
              _buildDetailRow('Vehicle Year', car.year.toString()),
              _buildDetailRow('Category Type', car.type),
              _buildDetailRow('Fuel Delivery', car.fuelType),
              _buildDetailRow('Transmission', car.transmission),
              _buildDetailRow('Seats Capacity', '${car.seats} Seats'),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tariff Rates', style: TextStyle(color: Colors.grey)),
                    Row(
                      children: [
                        Text('${state.currencySymbol}${car.pricePerDay.toStringAsFixed(2)} / day', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            _showChangePriceDialog(context, car, state);
                          },
                          child: const Icon(Icons.edit, size: 16, color: Colors.blue),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (car.specsDescription.isNotEmpty) ...[
                const Text('Functional Description', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(car.specsDescription, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // Change Status loop
                        final nextStatus = car.status == "AVAILABLE" ? "MAINTENANCE" : "AVAILABLE";
                        state.updateCarStatus(car.plateNumber, nextStatus);
                        Navigator.pop(context);
                      },
                      child: Text(car.status == "AVAILABLE" ? 'Send to Shop' : 'Ready / Active'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showChangePriceDialog(BuildContext context, Car car, CarRentalState state) {
    final priceController = TextEditingController(text: car.pricePerDay.toString());
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit Price: ${car.brand} ${car.model}'),
          content: TextField(
            controller: priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Price per day (${state.currencySymbol})',
              prefixText: state.currencySymbol,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final newPrice = double.tryParse(priceController.text);
                if (newPrice != null && newPrice > 0) {
                  state.updateCarPrice(car.plateNumber, newPrice);
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Close bottom sheet to refresh state
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Price updated to ${state.currencySymbol}${newPrice.toStringAsFixed(2)}/day')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid price.')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showAddCarDialog(BuildContext context) {
    final state = context.read<CarRentalState>();
    final brandC = TextEditingController();
    final modelC = TextEditingController();
    final plateC = TextEditingController();
    final priceC = TextEditingController();
    final seatsC = TextEditingController(text: "5");
    final specsC = TextEditingController();
    String typeValue = "Sedan";
    String fuelValue = "Electric";
    String transValue = "Automatic";

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Vehicle to Fleet'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: brandC, decoration: const InputDecoration(labelText: 'Brand (e.g. Tesla)')),
                    TextField(controller: modelC, decoration: const InputDecoration(labelText: 'Model (e.g. Model X)')),
                    TextField(controller: plateC, decoration: const InputDecoration(labelText: 'License Plate (e.g. ABCDR)')),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: typeValue,
                            items: ["Sedan", "SUV", "Luxury", "Sports"]
                                .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                .toList(),
                            onChanged: (val) => setDialogState(() => typeValue = val!),
                            decoration: const InputDecoration(labelText: 'Type'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                              controller: priceC,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(labelText: 'Rate / Day (${state.currencySymbol})')),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: fuelValue,
                            items: ["Electric", "Petrol", "Diesel", "Hybrid"]
                                .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                .toList(),
                            onChanged: (val) => setDialogState(() => fuelValue = val!),
                            decoration: const InputDecoration(labelText: 'Fuel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: transValue,
                            items: ["Automatic", "Manual"]
                                .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                .toList(),
                            onChanged: (val) => setDialogState(() => transValue = val!),
                            decoration: const InputDecoration(labelText: 'Gearbox'),
                          ),
                        ),
                      ],
                    ),
                    TextField(controller: seatsC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Seats')),
                    TextField(controller: specsC, decoration: const InputDecoration(labelText: 'Specs/Details description')),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    if (brandC.text.isEmpty || modelC.text.isEmpty || plateC.text.isEmpty || priceC.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill compulsory fields.')));
                      return;
                    }
                    final newPlate = plateC.text.trim().toUpperCase();
                    final plateExists = state.cars.any((c) => c.plateNumber.toUpperCase() == newPlate);
                    if (plateExists) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('A car with this plate number already exists.')),
                      );
                      return;
                    }
                    state.addCar(Car(
                      plateNumber: newPlate,
                      brand: brandC.text.trim(),
                      model: modelC.text.trim(),
                      year: DateTime.now().year,
                      type: typeValue,
                      pricePerDay: double.tryParse(priceC.text) ?? 50,
                      status: "AVAILABLE",
                      fuelType: fuelValue,
                      transmission: transValue,
                      seats: int.tryParse(seatsC.text) ?? 5,
                      specsDescription: specsC.text.trim(),
                    ));
                    Navigator.pop(context);
                  },
                  child: const Text('Save'),
                )
              ],
            );
          },
        );
      },
    );
  }
}
