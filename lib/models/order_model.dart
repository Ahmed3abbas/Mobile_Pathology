// ============================================================================
// File: lib/models/order_model.dart
// Purpose: Defines the data model for a Pathology Test Order / Lab Request.
// Use: Stores patient details, selected test, order date, unique number, and results.
// ============================================================================

import 'test_model.dart'; // Imports the PathologyTest model for test association

class TestOrder {
  // Unique system-generated order number (e.g., "ORD-1001")
  final String orderNumber;

  // Full name of the patient requesting the test
  final String patientName;

  // Contact phone number of the patient
  final String patientPhone;

  // The specific pathology test ordered for this patient
  final PathologyTest test;

  // The calendar date when this order was placed
  final DateTime orderDate;

  // Measured lab result value entered by technician (e.g., "14.2 g/dL")
  String? resultValue;

  // Additional remarks or observations noted by technician
  String? technicianNotes;

  // Status flag indicating whether result has been entered and finalized
  bool isCompleted;

  // Constructor to create an order with mandatory patient and test info
  TestOrder({
    required this.orderNumber,     // Unique order number is required
    required this.patientName,     // Patient name is required
    required this.patientPhone,    // Patient phone number is required
    required this.test,            // Selected pathology test is required
    required this.orderDate,       // Date of the order is required
    this.resultValue,              // Result value is optional at creation
    this.technicianNotes,          // Technician notes are optional at creation
    this.isCompleted = false,      // Defaults to false (Pending) until completed
  });
}
