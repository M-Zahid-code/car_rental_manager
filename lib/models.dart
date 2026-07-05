class Car {
  final String plateNumber;
  final String brand;
  final String model;
  final int year;
  final String type; // SUV, Sedan, Luxury, Sports
  final double pricePerDay;
  final String status; // AVAILABLE, RENTED, MAINTENANCE
  final String fuelType;
  final String transmission;
  final int seats;
  final String specsDescription;

  Car({
    required this.plateNumber,
    required this.brand,
    required this.model,
    required this.year,
    required this.type,
    required this.pricePerDay,
    required this.status,
    required this.fuelType,
    required this.transmission,
    required this.seats,
    required this.specsDescription,
  });

  Car copyWith({
    String? plateNumber,
    String? brand,
    String? model,
    int? year,
    String? type,
    double? pricePerDay,
    String? status,
    String? fuelType,
    String? transmission,
    int? seats,
    String? specsDescription,
  }) {
    return Car(
      plateNumber: plateNumber ?? this.plateNumber,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      type: type ?? this.type,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      status: status ?? this.status,
      fuelType: fuelType ?? this.fuelType,
      transmission: transmission ?? this.transmission,
      seats: seats ?? this.seats,
      specsDescription: specsDescription ?? this.specsDescription,
    );
  }

  Map<String, dynamic> toJson() => {
        'plateNumber': plateNumber,
        'brand': brand,
        'model': model,
        'year': year,
        'type': type,
        'pricePerDay': pricePerDay,
        'status': status,
        'fuelType': fuelType,
        'transmission': transmission,
        'seats': seats,
        'specsDescription': specsDescription,
      };

  factory Car.fromJson(Map<String, dynamic> json) => Car(
        plateNumber: json['plateNumber'] as String,
        brand: json['brand'] as String,
        model: json['model'] as String,
        year: json['year'] as int,
        type: json['type'] as String,
        pricePerDay: (json['pricePerDay'] as num).toDouble(),
        status: json['status'] as String,
        fuelType: json['fuelType'] as String,
        transmission: json['transmission'] as String,
        seats: json['seats'] as int,
        specsDescription: json['specsDescription'] as String,
      );
}

class Booking {
  final String id;
  final String carPlateNumber;
  final String customerName;
  final String customerPhone;
  final String customerLicense;
  final int startDateMs;
  final int endDateMs;
  final double totalCost;
  final String status; // ACTIVE, COMPLETED, SCHEDULED, CANCELLED
  final String notes;

  Booking({
    required this.id,
    required this.carPlateNumber,
    required this.customerName,
    required this.customerPhone,
    required this.customerLicense,
    required this.startDateMs,
    required this.endDateMs,
    required this.totalCost,
    required this.status,
    required this.notes,
  });

  Booking copyWith({
    String? id,
    String? carPlateNumber,
    String? customerName,
    String? customerPhone,
    String? customerLicense,
    int? startDateMs,
    int? endDateMs,
    double? totalCost,
    String? status,
    String? notes,
  }) {
    return Booking(
      id: id ?? this.id,
      carPlateNumber: carPlateNumber ?? this.carPlateNumber,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerLicense: customerLicense ?? this.customerLicense,
      startDateMs: startDateMs ?? this.startDateMs,
      endDateMs: endDateMs ?? this.endDateMs,
      totalCost: totalCost ?? this.totalCost,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'carPlateNumber': carPlateNumber,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'customerLicense': customerLicense,
        'startDateMs': startDateMs,
        'endDateMs': endDateMs,
        'totalCost': totalCost,
        'status': status,
        'notes': notes,
      };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'] as String,
        carPlateNumber: json['carPlateNumber'] as String,
        customerName: json['customerName'] as String,
        customerPhone: json['customerPhone'] as String,
        customerLicense: json['customerLicense'] as String,
        startDateMs: json['startDateMs'] as int,
        endDateMs: json['endDateMs'] as int,
        totalCost: (json['totalCost'] as num).toDouble(),
        status: json['status'] as String,
        notes: json['notes'] as String,
      );
}
