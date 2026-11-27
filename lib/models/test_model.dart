// ============================================================================
// File: lib/models/test_model.dart
// Purpose: Defines the data model for a Pathology Test in Test Master.
// Use: Represents individual pathology test details (name, code, sample type, range, price).
// ============================================================================

class PathologyTest {
  // Unique identifier for the test record
  final String id;

  // Name of the pathology test (e.g., "Complete Blood Count", "Blood Glucose")
  final String name;

  // Short code used for quick reference (e.g., "CBC", "FBS")
  final String code;

  // Type of sample required for the test (e.g., "Blood", "Urine", "Serum")
  final String sampleType;

  // Standard healthy reference range stored as a descriptive string (e.g., "13.5 - 17.5 g/dL")
  final String normalRange;

  // Monetary price or fee charged for conducting this test
  final double price;

  // Constructor to create an instance of PathologyTest with required values
  PathologyTest({
    required this.id,          // Unique ID is required
    required this.name,        // Test name is required
    required this.code,        // Test code is required
    required this.sampleType,  // Sample type is required
    required this.normalRange, // Normal range description is required
    required this.price,       // Price must be provided
  });
}
