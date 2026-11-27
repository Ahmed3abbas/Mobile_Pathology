// ============================================================================
// File: lib/screens/test_order_screen.dart
// Purpose: Screen 2 - Test Order / Lab Request management.
// Use: Creates new patient orders, assigns unique numbers, and lists orders for today.
// ============================================================================

import 'package:flutter/material.dart';          // Material UI components
import 'package:flutter/services.dart';          // Provides input formatters (digitsOnly, length limits)
import '../models/test_model.dart';              // PathologyTest data model
import '../models/order_model.dart';             // TestOrder data model
import '../services/pathology_service.dart';      // Pathology business logic service

class TestOrderScreen extends StatefulWidget {
  const TestOrderScreen({super.key});

  @override
  State<TestOrderScreen> createState() => _TestOrderScreenState();
}

class _TestOrderScreenState extends State<TestOrderScreen> {
  // Access singleton pathology service instance
  final PathologyService _service = PathologyService();

  // Form key for validation of patient details
  final _formKey = GlobalKey<FormState>();

  // Input controllers for patient name and phone number
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  // Holds currently selected pathology test from dropdown
  PathologyTest? _selectedTest;

  // Holds order date (defaults to today's current date)
  DateTime _selectedDate = DateTime.now();

  // Toggle state to switch between today's orders and all orders
  bool _showOnlyToday = true;

  @override
  void dispose() {
    // Clean up controllers when widget is unmounted
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // Opens date picker allowing user to select order date
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked; // Update selected date state
      });
    }
  }

  // Handles submitting the new order form
  void _submitOrder() {
    // Validate form inputs
    if (_formKey.currentState?.validate() ?? false) {
      // Ensure a test has been chosen from dropdown
      if (_selectedTest == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a pathology test from the list.'),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      // Formats the 10-digit Indian mobile number with the default +91 country code
      final String formattedPhone = '+91 ${_phoneController.text.trim()}';

      // Create and save new order in service
      _service.createOrder(
        patientName: _nameController.text.trim(),
        patientPhone: formattedPhone,
        test: _selectedTest!,
        orderDate: _selectedDate,
      );

      // Display feedback with success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order created successfully for ${_nameController.text.trim()}!'),
          backgroundColor: Colors.teal[700],
        ),
      );

      // Reset form fields
      _nameController.clear();
      _phoneController.clear();
      setState(() {
        _selectedTest = null;
        _selectedDate = DateTime.now();
      });
    }
  }

  // Helper function to format DateTime object into a clean readable date string
  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    // Listen to changes in PathologyService to automatically update on order additions
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        // Fetch list of available tests for dropdown selection
        final availableTests = _service.getAllTests();

        // Get orders based on filter (Today's orders as required by doc, or all)
        final List<TestOrder> displayOrders =
            _showOnlyToday ? _service.getTodayOrders() : _service.getAllOrders();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Screen Title
              const Text(
                'Test Order / Lab Request',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F4C81),
                ),
              ),
              const SizedBox(height: 12),

              // Create Order Form Card
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Create New Test Order',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const Divider(height: 20),

                        // Row for Patient Name and Phone
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _nameController,
                                // Input formatter allowing only letters (a-z, A-Z) and spaces (disallows numbers & symbols)
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Patient Name *',
                                  hintText: 'e.g. Alex Morgan',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.person),
                                ),
                                validator: (val) {
                                  // 1. Check if patient name is empty
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Enter patient name';
                                  }
                                  // 2. Ensure only alphabetic characters and spaces (no numbers or special characters)
                                  final nameRegex = RegExp(r'^[a-zA-Z\s]+$');
                                  if (!nameRegex.hasMatch(val.trim())) {
                                    return 'Name can only contain letters and spaces';
                                  }
                                  // 3. Check for reasonable minimum name length
                                  if (val.trim().length < 2) {
                                    return 'Name must be at least 2 characters';
                                  }
                                  return null; // Valid
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 1,
                              child: TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone, // Opens numeric phone keypad
                                maxLength: 10,                      // Restricts input to 10 digits
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly, // Only allows numeric digits 0-9
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Mobile Number *',
                                  hintText: '9876543210',
                                  prefixText: '+91 ',              // Default India country code prefix
                                  prefixStyle: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F4C81),
                                  ),
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.phone),
                                  counterText: '',                 // Hides character counter to keep UI clean
                                ),
                                validator: (val) {
                                  // Check if input is empty
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Enter 10-digit mobile number';
                                  }
                                  // Check if phone number is exactly 10 digits
                                  if (val.trim().length != 10) {
                                    return 'Must be exactly 10 digits';
                                  }
                                  // Validate standard Indian mobile number format (starts with 6, 7, 8, or 9)
                                  final indiaMobileRegex = RegExp(r'^[6-9]\d{9}$');
                                  if (!indiaMobileRegex.hasMatch(val.trim())) {
                                    return 'Enter valid Indian number (starts with 6-9)';
                                  }
                                  return null; // Valid
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Dropdown to Select Pathology Test
                        DropdownButtonFormField<PathologyTest>(
                          initialValue: _selectedTest,
                          decoration: const InputDecoration(
                            labelText: 'Select Pathology Test *',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.biotech),
                          ),
                          hint: const Text('Choose a test from Test Master'),
                          items: availableTests.map((PathologyTest test) {
                            return DropdownMenuItem<PathologyTest>(
                              value: test,
                              child: Text('${test.name} (${test.code}) - ₹${test.price.toStringAsFixed(0)}'),
                            );
                          }).toList(),
                          onChanged: (PathologyTest? newTest) {
                            setState(() {
                              _selectedTest = newTest; // Save selected test
                            });
                          },
                        ),
                        const SizedBox(height: 12),

                        // Order Date Selector Row
                        InkWell(
                          onTap: _pickDate,
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Order Date *',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.calendar_today),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_formatDate(_selectedDate)),
                                const Text(
                                  'Change Date',
                                  style: TextStyle(color: Color(0xFF0F4C81), fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Create Order Button
                        ElevatedButton.icon(
                          onPressed: _submitOrder,
                          icon: const Icon(Icons.add_shopping_cart),
                          label: const Text('Create Test Order (Assign Unique Number)'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F4C81),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Header for List of Orders with filter toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _showOnlyToday
                        ? "Today's Orders (${displayOrders.length})"
                        : "All Orders (${displayOrders.length})",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      const Text('Today only', style: TextStyle(fontSize: 13)),
                      Switch(
                        value: _showOnlyToday,
                        activeThumbColor: const Color(0xFF0F4C81),
                        onChanged: (val) {
                          setState(() {
                            _showOnlyToday = val; // Switch list filter between today and all
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Orders List or Empty State
              if (displayOrders.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Icon(Icons.inbox, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        _showOnlyToday
                            ? 'No orders placed today yet.'
                            : 'No orders available in the system.',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(), // Scroll managed by parent
                  itemCount: displayOrders.length,
                  itemBuilder: (context, index) {
                    final order = displayOrders[index];
                    return Card(
                      elevation: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Order Number badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F4C81).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                children: [
                                  const Icon(Icons.receipt_long, color: Color(0xFF0F4C81), size: 20),
                                  const SizedBox(height: 4),
                                  Text(
                                    order.orderNumber,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F4C81),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Order and Patient Information
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.patientName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Phone: ${order.patientPhone}  •  Date: ${_formatDate(order.orderDate)}',
                                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Test: ${order.test.name} (${order.test.code})',
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Status badge (Pending / Completed)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: order.isCompleted
                                    ? Colors.green.withValues(alpha: 0.1)
                                    : Colors.orange.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: order.isCompleted ? Colors.green : Colors.orange,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    order.isCompleted ? Icons.check_circle : Icons.pending,
                                    size: 14,
                                    color: order.isCompleted ? Colors.green[800] : Colors.orange[800],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    order.isCompleted ? 'Completed' : 'Pending',
                                    style: TextStyle(
                                      color: order.isCompleted ? Colors.green[800] : Colors.orange[800],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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
