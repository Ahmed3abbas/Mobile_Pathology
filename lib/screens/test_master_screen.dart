// ============================================================================
// File: lib/screens/test_master_screen.dart
// Purpose: Screen 1 - Test Master management (Create, List, and Search Pathology Tests).
// Use: Allows technicians/administrators to define tests, set prices, and search tests.
// ============================================================================

import 'dart:async';                            // Provides Timer utility for debouncing search input
import 'package:flutter/material.dart';          // Material UI components
import '../models/test_model.dart';              // PathologyTest data model
import '../services/pathology_service.dart';      // Pathology business logic service

class TestMasterScreen extends StatefulWidget {
  const TestMasterScreen({super.key});

  @override
  State<TestMasterScreen> createState() => _TestMasterScreenState();
}

class _TestMasterScreenState extends State<TestMasterScreen> {
  // Service instance providing test data operations
  final PathologyService _service = PathologyService();

  // Form key to handle form validation
  final _formKey = GlobalKey<FormState>();

  // Text editing controllers to capture user input from input fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _sampleTypeController = TextEditingController();
  final TextEditingController _normalRangeController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // Tracks current search query text entered by user
  String _searchQuery = '';

  // Timer instance used to debounce search input by 300ms
  Timer? _debounceTimer;

  // Controls whether the "Add Test" form card is visible or collapsed
  bool _isFormVisible = false;

  @override
  void dispose() {
    // Cancel debounce timer if active to prevent calling setState after dispose
    _debounceTimer?.cancel();

    // Dispose all text controllers when screen is closed to prevent memory leaks
    _nameController.dispose();
    _codeController.dispose();
    _sampleTypeController.dispose();
    _normalRangeController.dispose();
    _priceController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Handles submitting the new test form
  void _submitForm() {
    // Validate all form fields first
    if (_formKey.currentState?.validate() ?? false) {
      // Parse price safely as a double
      final double parsedPrice = double.tryParse(_priceController.text.trim()) ?? 0.0;

      // Create new PathologyTest object with values entered by user
      final newTest = PathologyTest(
        id: 'T-${DateTime.now().millisecondsSinceEpoch}', // Unique time-based ID
        name: _nameController.text.trim(),
        code: _codeController.text.trim().toUpperCase(),
        sampleType: _sampleTypeController.text.trim(),
        normalRange: _normalRangeController.text.trim(),
        price: parsedPrice,
      );

      // Save the new test using pathology service
      _service.addTest(newTest);

      // Clear the text fields after saving
      _nameController.clear();
      _codeController.clear();
      _sampleTypeController.clear();
      _normalRangeController.clear();
      _priceController.clear();

      // Collapse the form and show user confirmation feedback
      setState(() {
        _isFormVisible = false;
      });

      // Show brief success snackbar message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Test "${newTest.name}" added successfully!'),
          backgroundColor: Colors.teal[700],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to changes in PathologyService to automatically rebuild on updates
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        // Filter tests based on current search query string
        final filteredTests = _service.searchTests(_searchQuery);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header title and toggle button to show/hide add form
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pathology Test Master',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F4C81),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _isFormVisible = !_isFormVisible; // Toggle form visibility
                      });
                    },
                    icon: Icon(_isFormVisible ? Icons.close : Icons.add),
                    label: Text(_isFormVisible ? 'Close' : 'Add Test'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F4C81),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Collapsible Add Test Form Card
              if (_isFormVisible)
                Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Add New Pathology Test',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const Divider(height: 20),

                          // Row for Test Name and Test Code
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _nameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Test Name *',
                                    hintText: 'e.g. Hemoglobin',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.biotech),
                                  ),
                                  validator: (value) =>
                                      (value == null || value.trim().isEmpty) ? 'Please enter test name' : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 1,
                                child: TextFormField(
                                  controller: _codeController,
                                  decoration: const InputDecoration(
                                    labelText: 'Test Code *',
                                    hintText: 'e.g. HB01',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.tag),
                                  ),
                                  validator: (value) =>
                                      (value == null || value.trim().isEmpty) ? 'Enter code' : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Row for Sample Type and Normal Range
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _sampleTypeController,
                                  decoration: const InputDecoration(
                                    labelText: 'Sample Type *',
                                    hintText: 'e.g. Whole Blood / Serum',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.science),
                                  ),
                                  validator: (value) =>
                                      (value == null || value.trim().isEmpty) ? 'Enter sample type' : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _normalRangeController,
                                  decoration: const InputDecoration(
                                    labelText: 'Normal Range (String) *',
                                    hintText: 'e.g. 12.0 - 15.5 g/dL',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.straighten),
                                  ),
                                  validator: (value) =>
                                      (value == null || value.trim().isEmpty) ? 'Enter normal range' : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Field for Price
                          TextFormField(
                            controller: _priceController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Price (₹) *',
                              hintText: 'e.g. 250.00',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.currency_rupee),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Enter price';
                              if (double.tryParse(value.trim()) == null) return 'Enter valid number';
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Save Button
                          ElevatedButton.icon(
                            onPressed: _submitForm,
                            icon: const Icon(Icons.check_circle),
                            label: const Text('Save Test to Master'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal[700],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Search Bar to filter tests by name with 300ms debouncing
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  // Cancel any previous pending timer if user continues typing
                  _debounceTimer?.cancel();

                  // Start a fresh 300ms timer before updating search filter
                  _debounceTimer = Timer(const Duration(milliseconds: 300), () {
                    setState(() {
                      _searchQuery = value; // Update query only after 300ms pause
                    });
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Search tests by name...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _debounceTimer?.cancel(); // Cancel pending debounce timer
                            _searchController.clear();
                            setState(() {
                              _searchQuery = ''; // Clear search filter immediately
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
              ),
              const SizedBox(height: 16),

              // Count badge of matching tests
              Text(
                'Registered Tests (${filteredTests.length})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 8),

              // List of Tests or empty state
              if (filteredTests.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        'No pathology tests found matching "$_searchQuery"',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(), // Scroll handled by parent
                  itemCount: filteredTests.length,
                  itemBuilder: (context, index) {
                    final test = filteredTests[index];
                    return Card(
                      elevation: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF0F4C81).withValues(alpha: 0.1),
                          foregroundColor: const Color(0xFF0F4C81),
                          child: const Icon(Icons.science),
                        ),
                        title: Row(
                          children: [
                            Text(
                              test.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.blueGrey[50],
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.blueGrey[200]!),
                              ),
                              child: Text(
                                test.code,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blueGrey[800],
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Sample: ${test.sampleType}  |  Normal Range: ${test.normalRange}',
                            style: TextStyle(color: Colors.grey[700], fontSize: 13),
                          ),
                        ),
                        trailing: Text(
                          '₹${test.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.teal,
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
