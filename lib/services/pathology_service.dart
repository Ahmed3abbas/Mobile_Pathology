// ============================================================================
// File: lib/services/pathology_service.dart
// Purpose: Centralized state management and business logic for the Pathology App.
// Use: Manages list of tests, orders, auto-increments order numbers, and notifies UI.
// ============================================================================

import 'package:flutter/foundation.dart'; // Provides ChangeNotifier for state notification
import '../models/test_model.dart';         // Imports PathologyTest data structure
import '../models/order_model.dart';        // Imports TestOrder data structure

class PathologyService extends ChangeNotifier {
  // Singleton pattern instance to provide a shared central access point
  static final PathologyService _instance = PathologyService._internal();

  // Factory constructor returns the same singleton instance
  factory PathologyService() => _instance;

  // Internal private constructor initializes sample data for demo-ready presentation
  PathologyService._internal() {
    _initializeSampleData(); // Pre-load realistic data so interviewer can test right away
  }

  // Private list storing all configured pathology tests in memory
  final List<PathologyTest> _tests = [];

  // Private list storing all created patient orders in memory
  final List<TestOrder> _orders = [];

  // Counter variable used to guarantee unique, sequential order numbers
  int _orderCounter = 1000;

  // --------------------------------------------------------------------------
  // TEST MASTER METHODS
  // --------------------------------------------------------------------------

  // Getter to return an unmodifiable or complete copy of all registered tests
  List<PathologyTest> getAllTests() {
    return List.unmodifiable(_tests); // Returns immutable view for data integrity
  }

  // Searches tests by comparing query string with test name (case-insensitive)
  List<PathologyTest> searchTests(String query) {
    // If search text is empty, return the entire list of tests
    if (query.trim().isEmpty) {
      return List.unmodifiable(_tests);
    }
    // Filter tests whose names contain the user search string
    final lowerQuery = query.toLowerCase().trim();
    return _tests.where((t) => t.name.toLowerCase().contains(lowerQuery)).toList();
  }

  // Adds a new pathology test to the repository and updates UI
  void addTest(PathologyTest test) {
    _tests.add(test);     // Appends new test to internal collection
    notifyListeners();    // Triggers rebuild of all listening widgets
  }

  // --------------------------------------------------------------------------
  // ORDER / LAB REQUEST METHODS
  // --------------------------------------------------------------------------

  // Generates the next unique, human-friendly order number (e.g. "ORD-1001")
  String generateNextOrderNumber() {
    _orderCounter++;                    // Increment counter to ensure uniqueness
    return 'ORD-$_orderCounter';        // Format with clean prefix
  }

  // Creates a new patient order and saves it
  void createOrder({
    required String patientName,
    required String patientPhone,
    required PathologyTest test,
    required DateTime orderDate,
  }) {
    // Generate guaranteed unique order number
    final orderNum = generateNextOrderNumber();

    // Create the new TestOrder instance
    final newOrder = TestOrder(
      orderNumber: orderNum,
      patientName: patientName,
      patientPhone: patientPhone,
      test: test,
      orderDate: orderDate,
      isCompleted: false, // Initial status is pending
    );

    _orders.add(newOrder); // Add to orders collection
    notifyListeners();     // Notify all active listeners to refresh UI
  }

  // Returns orders placed today (matching Year, Month, and Day)
  List<TestOrder> getTodayOrders() {
    final now = DateTime.now(); // Current device timestamp
    return _orders.where((order) {
      // Compare year, month, and day to accurately identify today's orders
      return order.orderDate.year == now.year &&
             order.orderDate.month == now.month &&
             order.orderDate.day == now.day;
    }).toList();
  }

  // Returns all orders regardless of date
  List<TestOrder> getAllOrders() {
    return List.unmodifiable(_orders); // Returns copy of all orders
  }

  // --------------------------------------------------------------------------
  // RESULT ENTRY METHODS
  // --------------------------------------------------------------------------

  // Updates result values and marks the order as Completed
  bool updateOrderResult({
    required String orderNumber,
    required String resultValue,
    required String technicianNotes,
  }) {
    // Find index of the order matching the provided orderNumber
    final index = _orders.indexWhere((o) => o.orderNumber == orderNumber);

    // If order was found, update its fields
    if (index != -1) {
      _orders[index].resultValue = resultValue;         // Save measured lab result
      _orders[index].technicianNotes = technicianNotes; // Save technician notes
      _orders[index].isCompleted = true;                // Mark status as Completed
      notifyListeners();                                // Rebuild UI with updated data
      return true;                                      // Indicate success
    }
    return false; // Order not found
  }

  // --------------------------------------------------------------------------
  // DEMO DATA INITIALIZATION
  // --------------------------------------------------------------------------

  // Pre-populates sample tests and sample orders for instant demo capability
  void _initializeSampleData() {
    // Sample Test 1: Complete Blood Count
    final testCBC = PathologyTest(
      id: 'T-1',
      name: 'Complete Blood Count (CBC)',
      code: 'CBC-01',
      sampleType: 'Blood',
      normalRange: '13.5 - 17.5 g/dL (Hb)',
      price: 350.0,
    );

    // Sample Test 2: Fasting Blood Sugar
    final testGlucose = PathologyTest(
      id: 'T-2',
      name: 'Fasting Blood Glucose',
      code: 'FBG-02',
      sampleType: 'Blood (Fasting)',
      normalRange: '70 - 99 mg/dL',
      price: 150.0,
    );

    // Sample Test 3: Lipid Profile
    final testLipid = PathologyTest(
      id: 'T-3',
      name: 'Lipid Profile Screen',
      code: 'LIP-03',
      sampleType: 'Serum',
      normalRange: 'Total Cholesterol < 200 mg/dL',
      price: 600.0,
    );

    // Add sample tests to list
    _tests.addAll([testCBC, testGlucose, testLipid]);

    // Sample Order 1: Placed today (Pending result entry)
    _orders.add(
      TestOrder(
        orderNumber: 'ORD-1001',
        patientName: 'John Doe',
        patientPhone: '+91 9876543210',
        test: testCBC,
        orderDate: DateTime.now(),
        isCompleted: false, // Pending
      ),
    );

    // Sample Order 2: Placed today (Already completed with results)
    _orders.add(
      TestOrder(
        orderNumber: 'ORD-1002',
        patientName: 'Jane Smith',
        patientPhone: '+91 9123456780',
        test: testGlucose,
        orderDate: DateTime.now(),
        resultValue: '88 mg/dL',
        technicianNotes: 'Normal fasting level observed.',
        isCompleted: true, // Completed
      ),
    );

    // Update counter beyond pre-seeded orders to avoid collision
    _orderCounter = 1002;
  }
}
