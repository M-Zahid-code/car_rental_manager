import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class CarRentalState extends ChangeNotifier {
  // Database Seeding
  final List<Car> _cars = [];
  final List<Booking> _bookings = [];

  // Settings & Preferences
  String _ownerName = "Muhammad Zahid";
  bool? _isDarkMode; // null means follow system
  String _currencyUnit = "USD";
  String? _profileImagePath;

  List<Car> get cars => List.unmodifiable(_cars);
  List<Booking> get bookings => List.unmodifiable(_bookings);

  String get ownerName => _ownerName;
  bool? get isDarkMode => _isDarkMode;
  String get currencyUnit => _currencyUnit;
  String? get profileImagePath => _profileImagePath;

  String get currencySymbol {
    switch (_currencyUnit) {
      case "PKR":
        return "Rs.";
      case "EUR":
        return "€";
      case "GBP":
        return "£";
      default:
        return "\$";
    }
  }

  // Active filters and query parameters
  String carSearchQuery = "";
  String selectedCategoryFilter = "All";
  String selectedStatusFilter = "All";

  CarRentalState() {
    _initialize();
  }

  static const _kOwnerNameKey = 'owner_name';
  static const _kDarkModeKey = 'dark_mode';
  static const _kCurrencyKey = 'currency_unit';
  static const _kProfileImageKey = 'profile_image_path';
  static const _kCarsKey = 'saved_cars';
  static const _kBookingsKey = 'saved_bookings';
  static const _kHasLaunchedBeforeKey = 'has_launched_before';
  static const _kIsLoggedInKey = 'is_logged_in';
  static const _kUsernameKey = 'login_username';
  static const _kPasswordKey = 'login_password';

  bool _isReady = false;
  bool get isReady => _isReady;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  bool _hasAccount = false;
  bool get hasAccount => _hasAccount;

  Future<void> _initialize() async {
    final prefs = await SharedPreferences.getInstance();

    final hasLaunchedBefore = prefs.getBool(_kHasLaunchedBeforeKey) ?? false;

    if (!hasLaunchedBefore) {
      // Genuine first-ever launch: seed demo data once, then persist it
      // immediately so every later launch loads from saved storage instead.
      _seedSampleData();
      await _persistCars(prefs);
      await _persistBookings(prefs);
      await prefs.setBool(_kHasLaunchedBeforeKey, true);
    } else {
      _loadCarsFromPrefs(prefs);
      _loadBookingsFromPrefs(prefs);
    }

    _ownerName = prefs.getString(_kOwnerNameKey) ?? _ownerName;
    _currencyUnit = prefs.getString(_kCurrencyKey) ?? _currencyUnit;
    final darkModeValue = prefs.getString(_kDarkModeKey);
    if (darkModeValue == 'true') {
      _isDarkMode = true;
    } else if (darkModeValue == 'false') {
      _isDarkMode = false;
    } else {
      _isDarkMode = null;
    }

    final savedImagePath = prefs.getString(_kProfileImageKey);
    if (savedImagePath != null) {
      final file = File(savedImagePath);
      if (await file.exists()) {
        _profileImagePath = savedImagePath;
      }
    }

    _hasAccount = prefs.getString(_kUsernameKey) != null;
    _isLoggedIn = prefs.getBool(_kIsLoggedInKey) ?? false;

    _isReady = true;
    notifyListeners();
  }

  void _loadCarsFromPrefs(SharedPreferences prefs) {
    final raw = prefs.getString(_kCarsKey);
    _cars.clear();
    if (raw != null && raw.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(raw);
      _cars.addAll(decoded.map((e) => Car.fromJson(e as Map<String, dynamic>)));
    }
  }

  void _loadBookingsFromPrefs(SharedPreferences prefs) {
    final raw = prefs.getString(_kBookingsKey);
    _bookings.clear();
    if (raw != null && raw.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(raw);
      _bookings.addAll(decoded.map((e) => Booking.fromJson(e as Map<String, dynamic>)));
    }
  }

  Future<void> _persistCars([SharedPreferences? injected]) async {
    final prefs = injected ?? await SharedPreferences.getInstance();
    final encoded = jsonEncode(_cars.map((c) => c.toJson()).toList());
    await prefs.setString(_kCarsKey, encoded);
  }

  Future<void> _persistBookings([SharedPreferences? injected]) async {
    final prefs = injected ?? await SharedPreferences.getInstance();
    final encoded = jsonEncode(_bookings.map((b) => b.toJson()).toList());
    await prefs.setString(_kBookingsKey, encoded);
  }

  // --- Authentication (local, on-device only) ---

  /// Creates the local account on first-time setup. Call once from the
  /// login/signup screen. Password is stored locally for demo purposes;
  /// this app has no backend server.
  Future<void> createAccount(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUsernameKey, username.trim());
    await prefs.setString(_kPasswordKey, password);
    await prefs.setBool(_kIsLoggedInKey, true);
    _hasAccount = true;
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final savedUsername = prefs.getString(_kUsernameKey);
    final savedPassword = prefs.getString(_kPasswordKey);
    final success = savedUsername == username.trim() && savedPassword == password;
    if (success) {
      await prefs.setBool(_kIsLoggedInKey, true);
      _isLoggedIn = true;
      notifyListeners();
    }
    return success;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsLoggedInKey, false);
    _isLoggedIn = false;
    notifyListeners();
  }

  void _seedSampleData() {
    _cars.clear();
    _bookings.clear();

    _cars.addAll([
      Car(
        plateNumber: "LEB-772A",
        brand: "Tesla",
        model: "Model S Plaid",
        year: 2023,
        type: "Luxury",
        pricePerDay: 180.0,
        status: "AVAILABLE",
        fuelType: "Electric",
        transmission: "Automatic",
        seats: 5,
        specsDescription: "Triple Motor All-Wheel Drive, 1020 horsepower, 0-60 in 1.99s, premium sound system, autopilot ready.",
      ),
      Car(
        plateNumber: "MNS-009D",
        brand: "Ford",
        model: "Mustang GT",
        year: 2022,
        type: "Sports",
        pricePerDay: 130.0,
        status: "AVAILABLE",
        fuelType: "Petrol (V8)",
        transmission: "Manual",
        seats: 4,
        specsDescription: "5.0L Coyote V8 engine, sports exhaust, custom leather interiors, magnetic ride dampers.",
      ),
      Car(
        plateNumber: "KRI-9988",
        brand: "Toyota",
        model: "RAV4 AWD",
        year: 2021,
        type: "SUV",
        pricePerDay: 85.0,
        status: "RENTED",
        fuelType: "Hybrid",
        transmission: "Automatic",
        seats: 5,
        specsDescription: "Comfortable dynamic drive, spacious cargo area, multi-terrain select, standard safety sense suite.",
      ),
      Car(
        plateNumber: "LHR-1122",
        brand: "Honda",
        model: "Civic RS",
        year: 2022,
        type: "Sedan",
        pricePerDay: 70.0,
        status: "MAINTENANCE",
        fuelType: "Petrol",
        transmission: "Automatic",
        seats: 5,
        specsDescription: "Sporty aesthetic trim, fuel efficient, adaptive cruise control, lane-keeping assistance system.",
      ),
    ]);

    // Add some premium preset bookings
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    const dayMs = 24 * 60 * 60 * 1000;

    _bookings.addAll([
      Booking(
        id: "B-201",
        carPlateNumber: "KRI-9988",
        customerName: "Salman Khan",
        customerPhone: "+92 300 1234567",
        customerLicense: "LIC-PK-8877",
        startDateMs: nowMs - (2 * dayMs),
        endDateMs: nowMs + (3 * dayMs),
        totalCost: 425.0,
        status: "ACTIVE",
        notes: "Requested visual inspection upon delivery orientation. Fuel tank pre-negotiated.",
      ),
      Booking(
        id: "B-202",
        carPlateNumber: "LEB-772A",
        customerName: "Zahid Malik",
        customerPhone: "+92 321 9876543",
        customerLicense: "LIC-PK-0012",
        startDateMs: nowMs + (5 * dayMs),
        endDateMs: nowMs + (8 * dayMs),
        totalCost: 540.0,
        status: "SCHEDULED",
        notes: "Wedding anniversary booking. Ensure car is fully detailed and charged at 100%.",
      ),
    ]);
  }

  // --- CRUD Functions ---

  void addCar(Car car) {
    _cars.add(car);
    notifyListeners();
    _persistCars();
  }

  void updateCarStatus(String plateNumber, String newStatus) {
    final index = _cars.indexWhere((c) => c.plateNumber == plateNumber);
    if (index != -1) {
      _cars[index] = _cars[index].copyWith(status: newStatus);
      notifyListeners();
      _persistCars();
    }
  }

  void updateCarPrice(String plateNumber, double newPrice) {
    final index = _cars.indexWhere((c) => c.plateNumber == plateNumber);
    if (index != -1) {
      _cars[index] = _cars[index].copyWith(pricePerDay: newPrice);
      notifyListeners();
      _persistCars();
    }
  }

  void deleteCar(Car car) {
    _cars.removeWhere((c) => c.plateNumber == car.plateNumber);
    // Cancel or unassign active bookings connected to this plate
    _bookings.removeWhere((b) => b.carPlateNumber == car.plateNumber && b.status == "SCHEDULED");
    notifyListeners();
    _persistCars();
    _persistBookings();
  }

  void addBooking(Booking booking) {
    _bookings.add(booking);
    // Mark associated car as RENTED if state is starting ACTIVE
    if (booking.status == "ACTIVE") {
      updateCarStatus(booking.carPlateNumber, "RENTED");
    }
    notifyListeners();
    _persistBookings();
  }

  void updateBookingStatus(String bookingId, String newStatus) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      final booking = _bookings[index];
      _bookings[index] = booking.copyWith(status: newStatus);

      if (newStatus == "COMPLETED" || newStatus == "CANCELLED") {
        updateCarStatus(booking.carPlateNumber, "AVAILABLE");
      } else if (newStatus == "ACTIVE") {
        // Covers both starting an immediate rental and starting a
        // previously-scheduled future booking on its start date.
        updateCarStatus(booking.carPlateNumber, "RENTED");
      }
      notifyListeners();
      _persistBookings();
    }
  }

  void deleteBooking(Booking booking) {
    _bookings.removeWhere((b) => b.id == booking.id);
    if (booking.status == "ACTIVE") {
      updateCarStatus(booking.carPlateNumber, "AVAILABLE");
    }
    notifyListeners();
    _persistBookings();
  }

  // --- Preference Setters ---

  void updateOwnerName(String newName) {
    _ownerName = newName.trim().isEmpty ? "Muhammad Zahid" : newName.trim();
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) => prefs.setString(_kOwnerNameKey, _ownerName));
  }

  void updateDarkMode(bool? dark) {
    _isDarkMode = dark;
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) {
      if (dark == null) {
        prefs.remove(_kDarkModeKey);
      } else {
        prefs.setString(_kDarkModeKey, dark.toString());
      }
    });
  }

  void updateCurrencyUnit(String unit) {
    _currencyUnit = unit;
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) => prefs.setString(_kCurrencyKey, _currencyUnit));
  }

  /// Saves the new profile photo path (already copied into permanent
  /// app storage by the caller) and persists it so it survives restarts.
  void updateProfileImage(String newPath) {
    final oldPath = _profileImagePath;
    _profileImagePath = newPath;
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) => prefs.setString(_kProfileImageKey, newPath));
    // Clean up the previous photo file, if any, so storage doesn't pile up.
    if (oldPath != null && oldPath != newPath) {
      final oldFile = File(oldPath);
      oldFile.exists().then((exists) {
        if (exists) oldFile.delete();
      });
    }
  }

  void removeProfileImage() {
    final oldPath = _profileImagePath;
    _profileImagePath = null;
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) => prefs.remove(_kProfileImageKey));
    if (oldPath != null) {
      final oldFile = File(oldPath);
      oldFile.exists().then((exists) {
        if (exists) oldFile.delete();
      });
    }
  }

  void resetToDefaults() {
    _seedSampleData();
    _ownerName = "Muhammad Zahid";
    _isDarkMode = null;
    _currencyUnit = "USD";
    notifyListeners();
    _persistCars();
    _persistBookings();
    SharedPreferences.getInstance().then((prefs) {
      prefs.remove(_kOwnerNameKey);
      prefs.remove(_kDarkModeKey);
      prefs.remove(_kCurrencyKey);
      // Profile photo and login account intentionally preserved across a data reset.
    });
  }

  // --- Computed Metrics ---

  /// Returns true if [plateNumber] already has a SCHEDULED or ACTIVE
  /// booking whose date range overlaps [startMs]..[endMs]. Used to block
  /// double-booking the same car for overlapping date ranges, including
  /// future bookings.
  bool hasBookingConflict(
    String plateNumber,
    int startMs,
    int endMs, {
    String? excludingBookingId,
  }) {
    for (final b in _bookings) {
      if (b.carPlateNumber != plateNumber) continue;
      if (b.id == excludingBookingId) continue;
      if (b.status != "ACTIVE" && b.status != "SCHEDULED") continue;
      final overlaps = startMs < b.endDateMs && endMs > b.startDateMs;
      if (overlaps) return true;
    }
    return false;
  }

  /// All bookings (SCHEDULED/ACTIVE) for a given car, soonest first —
  /// handy for showing "already booked on these dates" to the user.
  List<Booking> upcomingBookingsForCar(String plateNumber) {
    final list = _bookings
        .where((b) => b.carPlateNumber == plateNumber && (b.status == "ACTIVE" || b.status == "SCHEDULED"))
        .toList();
    list.sort((a, b) => a.startDateMs.compareTo(b.startDateMs));
    return list;
  }

  double get totalEarnings {
    return _bookings
        .where((b) => b.status == "ACTIVE" || b.status == "COMPLETED")
        .fold(0.0, (sum, item) => sum + item.totalCost);
  }

  int get activeRentalsCount {
    return _bookings.where((b) => b.status == "ACTIVE").length;
  }

  int get availableCarsCount {
    return _cars.where((c) => c.status == "AVAILABLE").length;
  }

  int get futureBookingsCount {
    return _bookings.where((b) => b.status == "SCHEDULED").length;
  }

  int get maintenanceCarsCount {
    return _cars.where((c) => c.status == "MAINTENANCE").length;
  }
}
