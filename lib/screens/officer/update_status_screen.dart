import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UpdateStatusScreen extends StatefulWidget {
  const UpdateStatusScreen({super.key});

  @override
  State<UpdateStatusScreen> createState() => _UpdateStatusScreenState();
}

class _UpdateStatusScreenState extends State<UpdateStatusScreen> {
  final supabase = Supabase.instance.client;
  final _remarksController = TextEditingController();
  
  String? _selectedStatus;
  bool _isLoading = false;
  Map<String, dynamic>? _args;

  // The valid statuses according to the SQL CHECK constraint
  final List<String> _validStatuses = [
    'Under Investigation',
    'Resolved',
    'Rejected',
    'Closed'
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Retrieve the arguments passed from the Officer Dashboard
    if (_args == null) {
      _args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      // Set the initial dropdown value if it's one of the valid officer statuses
      if (_validStatuses.contains(_args!['currentstatus'])) {
        _selectedStatus = _args!['currentstatus'];
      }
    }
  }

  Future<void> _updateStatus() async {
    if (_selectedStatus == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a status.')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final complaintId = _args!['complaintid'];
      final officerId = _args!['officerid'];

      // 1. Update the Complaint table Status
      await supabase
          .from('Complaint')
          .update({'complaintstatus': _selectedStatus})
          .eq('complaintid', complaintId);

      // 2. Insert record into Status_History for auditing
      await supabase.from('Status_History').insert({
        'status': _selectedStatus,
        'remarks': _remarksController.text.trim(),
        'complaintid': complaintId,
        'userid': officerId,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status updated successfully!')));
      Navigator.pop(context); // Return to Dashboard
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update Complaint Status')),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Updating Complaint ID: ${_args?['complaintid'] ?? ''}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'New Status *', 
                      border: OutlineInputBorder()
                    ),
                    value: _selectedStatus,
                    items: _validStatuses.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedStatus = val),
                  ),
                  const SizedBox(height: 16),
                  
                  TextField(
                    controller: _remarksController, 
                    maxLines: 4, 
                    decoration: const InputDecoration(
                      labelText: 'Remarks (Optional)', 
                      border: OutlineInputBorder()
                    )
                  ),
                  const SizedBox(height: 24),
                  
                  ElevatedButton(
                    onPressed: _updateStatus, 
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                    child: const Text('Save Update')
                  ),
                ],
              ),
            ),
    );
  }
}