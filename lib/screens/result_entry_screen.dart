// ============================================================================
// File: lib/screens/result_entry_screen.dart
// Purpose: Screen 3 - Result Entry Form and Completed Reports Viewer.
// Use: Enters test results, adds technician notes, marks completed, and views reports.
// ============================================================================

import 'package:flutter/material.dart';          // Material UI components
import '../models/order_model.dart';             // TestOrder data model
import '../services/pathology_service.dart';      // Pathology business logic service

class ResultEntryScreen extends StatefulWidget {
  const ResultEntryScreen({super.key});

  @override
  State<ResultEntryScreen> createState() => _ResultEntryScreenState();
}

class _ResultEntryScreenState extends State<ResultEntryScreen> {
  // Access singleton pathology service instance
  final PathologyService _service = PathologyService();

  // Form key for validation of result fields
  final _formKey = GlobalKey<FormState>();

  // Input controllers for result value and technician observations
  final TextEditingController _resultValueController = TextEditingController();
  final TextEditingController _technicianNotesController = TextEditingController();

  // Currently selected order number from the order picker
  String? _selectedOrderNumber;

  @override
  void dispose() {
    // Dispose text editing controllers to prevent memory leak
    _resultValueController.dispose();
    _technicianNotesController.dispose();
    super.dispose();
  }

  // Pre-fills the input fields when an order is selected
  void _onOrderSelected(TestOrder? order) {
    if (order == null) return;
    setState(() {
      _selectedOrderNumber = order.orderNumber;
      // Pre-fill result value if it was already entered previously
      _resultValueController.text = order.resultValue ?? '';
      // Pre-fill technician notes if already entered
      _technicianNotesController.text = order.technicianNotes ?? '';
    });
  }

  // Saves lab result value, notes, and marks order as Completed
  void _submitResult(TestOrder order) {
    if (_formKey.currentState?.validate() ?? false) {
      // Call service to update result and mark as Completed
      final success = _service.updateOrderResult(
        orderNumber: order.orderNumber,
        resultValue: _resultValueController.text.trim(),
        technicianNotes: _technicianNotesController.text.trim(),
      );

      if (success) {
        // Show confirmation snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order ${order.orderNumber} result marked as Completed!'),
            backgroundColor: Colors.teal[700],
          ),
        );
      }
    }
  }

  // Shows a clean dialog with the full test report details
  void _viewReportDialog(TestOrder order) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.assignment, color: Color(0xFF0F4C81)),
              const SizedBox(width: 8),
              const Text('Pathology Test Report', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: SingleChildScrollView(
            child: Container(
              width: 500, // Fixed width for comfortable desktop/web reading
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Lab Header
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F4C81).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'MOBILE PATHOLOGY LAB',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F4C81)),
                            ),
                            Text('Order Ref: ${order.orderNumber}', style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                        Text(
                          'Date: ${order.orderDate.day}/${order.orderDate.month}/${order.orderDate.year}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 24),

                  // Patient Section
                  const Text('PATIENT DETAILS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blueGrey)),
                  const SizedBox(height: 4),
                  Text('Name: ${order.patientName}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  Text('Phone: ${order.patientPhone}', style: const TextStyle(fontSize: 13)),
                  const Divider(height: 24),

                  // Test Details Section
                  const Text('TEST & RESULT DETAILS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blueGrey)),
                  const SizedBox(height: 8),
                  Table(
                    border: TableBorder.all(color: Colors.grey[300]!, borderRadius: BorderRadius.circular(6)),
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(1.5),
                      2: FlexColumnWidth(2),
                    },
                    children: [
                      TableRow(
                        decoration: BoxDecoration(color: Colors.grey[100]),
                        children: const [
                          Padding(padding: EdgeInsets.all(8.0), child: Text('Test Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          Padding(padding: EdgeInsets.all(8.0), child: Text('Reference Range', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          Padding(padding: EdgeInsets.all(8.0), child: Text('Result Value', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        ],
                      ),
                      TableRow(
                        children: [
                          Padding(padding: const EdgeInsets.all(8.0), child: Text('${order.test.name} (${order.test.code})', style: const TextStyle(fontSize: 12))),
                          Padding(padding: const EdgeInsets.all(8.0), child: Text(order.test.normalRange, style: const TextStyle(fontSize: 12))),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              order.resultValue ?? 'Pending',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: order.isCompleted ? Colors.teal[800] : Colors.orange[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Technician Notes Section
                  const Text('TECHNICIAN NOTES & REMARKS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blueGrey)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      (order.technicianNotes != null && order.technicianNotes!.isNotEmpty)
                          ? order.technicianNotes!
                          : 'No special remarks recorded.',
                      style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Status Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(
                        order.isCompleted ? Icons.verified : Icons.hourglass_empty,
                        color: order.isCompleted ? Colors.green : Colors.orange,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        order.isCompleted ? 'Report Status: Final / Completed' : 'Report Status: Pending Entry',
                        style: TextStyle(
                          color: order.isCompleted ? Colors.green[800] : Colors.orange[800],
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to changes in PathologyService to keep screen in sync
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        // Retrieve all orders from service
        final allOrders = _service.getAllOrders();

        // Get list of completed orders to display in completed section
        final completedOrders = allOrders.where((o) => o.isCompleted).toList();

        // Find the currently selected order object if any
        TestOrder? currentOrder;
        if (_selectedOrderNumber != null) {
          final matches = allOrders.where((o) => o.orderNumber == _selectedOrderNumber);
          if (matches.isNotEmpty) {
            currentOrder = matches.first;
          }
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Screen Header
              const Text(
                'Result Entry & Report',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F4C81),
                ),
              ),
              const SizedBox(height: 12),

              // Order Picker Dropdown Card
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Step 1: Select an Order to Enter Result',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),

                      if (allOrders.isEmpty)
                        const Text(
                          'No orders have been placed yet. Please create an order in "Test Orders" first.',
                          style: TextStyle(color: Colors.redAccent),
                        )
                      else
                        DropdownButtonFormField<String>(
                          initialValue: _selectedOrderNumber,
                          decoration: const InputDecoration(
                            labelText: 'Choose Order *',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.receipt),
                          ),
                          hint: const Text('Select Order Number - Patient Name'),
                          items: allOrders.map((TestOrder order) {
                            final statusText = order.isCompleted ? '✓ Completed' : '⏳ Pending';
                            return DropdownMenuItem<String>(
                              value: order.orderNumber,
                              child: Text(
                                '${order.orderNumber} - ${order.patientName} (${order.test.name}) [$statusText]',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (String? selectedNum) {
                            if (selectedNum != null) {
                              final matched = allOrders.firstWhere((o) => o.orderNumber == selectedNum);
                              _onOrderSelected(matched);
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Result Entry Form Card (Visible when an order is selected)
              if (currentOrder != null) ...[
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Step 2: Enter Result for ${currentOrder.orderNumber}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              // Status pill
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: currentOrder.isCompleted ? Colors.green[100] : Colors.orange[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  currentOrder.isCompleted ? 'Status: Completed' : 'Status: Pending',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: currentOrder.isCompleted ? Colors.green[900] : Colors.orange[900],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),

                          // Order Summary details box
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blueGrey[50],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Patient: ${currentOrder.patientName}  |  Phone: ${currentOrder.patientPhone}'),
                                const SizedBox(height: 4),
                                Text('Test: ${currentOrder.test.name} (${currentOrder.test.code})'),
                                const SizedBox(height: 4),
                                Text(
                                  'Normal Reference Range: ${currentOrder.test.normalRange}',
                                  style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0F4C81)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Test Result Value Field
                          TextFormField(
                            controller: _resultValueController,
                            decoration: InputDecoration(
                              labelText: 'Test Result Value *',
                              hintText: 'e.g. 14.2 g/dL or 95 mg/dL',
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.analytics),
                              helperText: 'Enter measured findings compared to normal range (${currentOrder.test.normalRange})',
                            ),
                            validator: (val) =>
                                (val == null || val.trim().isEmpty) ? 'Please enter test result value' : null,
                          ),
                          const SizedBox(height: 12),

                          // Technician Notes Field
                          TextFormField(
                            controller: _technicianNotesController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Technician Notes',
                              hintText: 'e.g. Test performed twice. Parameters within normal limits.',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.note_alt),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Save & Mark as Completed Button
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _submitResult(currentOrder!),
                                  icon: const Icon(Icons.check_circle_outline),
                                  label: Text(
                                    currentOrder.isCompleted ? 'Update Completed Result' : 'Mark Result as Completed',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.teal[700],
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                ),
                              ),
                              if (currentOrder.isCompleted) ...[
                                const SizedBox(width: 12),
                                OutlinedButton.icon(
                                  onPressed: () => _viewReportDialog(currentOrder!),
                                  icon: const Icon(Icons.visibility),
                                  label: const Text('View Full Report'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF0F4C81),
                                    side: const BorderSide(color: Color(0xFF0F4C81)),
                                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Section: Completed Orders List (View completed results for an order)
              Text(
                'Completed Test Reports (${completedOrders.length})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 8),

              if (completedOrders.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Text(
                    'No completed test orders yet. Enter results above and mark as Completed.',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(), // Scroll managed by parent
                  itemCount: completedOrders.length,
                  itemBuilder: (context, index) {
                    final order = completedOrders[index];
                    return Card(
                      elevation: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.teal.withValues(alpha: 0.1),
                          foregroundColor: Colors.teal[800],
                          child: const Icon(Icons.verified),
                        ),
                        title: Text(
                          '${order.orderNumber} - ${order.patientName}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Test: ${order.test.name}  |  Result: ${order.resultValue}',
                          style: TextStyle(color: Colors.grey[800], fontSize: 13),
                        ),
                        trailing: ElevatedButton.icon(
                          onPressed: () => _viewReportDialog(order),
                          icon: const Icon(Icons.description, size: 16),
                          label: const Text('View Report'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F4C81),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
