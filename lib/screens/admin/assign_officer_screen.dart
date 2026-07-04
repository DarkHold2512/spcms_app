import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AssignOfficerScreen extends StatefulWidget {
  const AssignOfficerScreen({super.key});

  @override
  State<AssignOfficerScreen> createState() => _AssignOfficerScreenState();
}

class _AssignOfficerScreenState extends State<AssignOfficerScreen> {
  final supabase = Supabase.instance.client;
  
  String? _selectedOfficerId;
  bool _isLoading = true;
  bool _isSubmitting = false;
  List<dynamic> _officers = [];
  Map<String, dynamic>? _complaint;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_complaint == null) {
      _complaint = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      _fetchOfficers();
    }
  }

  Future<void> _fetchOfficers() async {
    try {
      // Query the Users table for LevelID 2 (Officers)
      final data = await supabase
          .from('Users')
          .select('UserID, FullName')
          .eq('LevelID', 2);
          
      setState(() {
        _officers = data;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading officers: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _assignOfficer() async {
    if (_selectedOfficerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an officer.')));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final complaintId = _complaint!['ComplaintID'];

      // 1. Insert record into Officer_Assignment
      await supabase.from('Officer_Assignment').insert({
        'ComplaintID': complaintId,
        'OfficerID': _selectedOfficerId,
      });

      // 2. Update ComplaintStatus to 'Assigned' in the Complaint table
      await supabase
          .from('Complaint')
          .update({'ComplaintStatus': 'Assigned'})
          .eq('ComplaintID', complaintId);
          
      // 3. Log the status change in Status_History
      final authUser = supabase.auth.currentUser;
      final adminData = await supabase.from('Users').select('UserID').eq('AuthUID', authUser!.id).single();
      
      await supabase.from('Status_History').insert({
        'Status': 'Assigned',
        'Remarks': 'Assigned to officer $_selectedOfficerId',
        'ComplaintID': complaintId,
        'UserID': adminData['UserID'],
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Officer assigned successfully!')));
      Navigator.pop(context); // Return to Admin Dashboard
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Assignment failed: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assign Officer')),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Assigning Complaint: ${_complaint?['ComplaintTitle'] ?? ''}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('Location: ${_complaint?['IncidentLocation'] ?? ''}'),
                  const SizedBox(height: 24),
                  
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Select Officer *', 
                      border: OutlineInputBorder()
                    ),
                    value: _selectedOfficerId,
                    items: _officers.map((officer) {
                      return DropdownMenuItem<String>(
                        value: officer['UserID'].toString(),
                        child: Text('${officer['FullName']} (${officer['UserID']})'),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedOfficerId = val),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  _isSubmitting
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                          onPressed: _assignOfficer, 
                          style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                          child: const Text('Assign Task')
                        ),
                ],
              ),
            ),
    );
  }
}