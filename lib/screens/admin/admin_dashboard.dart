import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final supabase = Supabase.instance.client;
  bool _isLoading = true;
  List<dynamic> _allComplaints = [];

  @override
  void initState() {
    super.initState();
    _fetchAllComplaints();
  }

  Future<void> _fetchAllComplaints() async {
    try {
      final data = await supabase
          .from('Complaint')
          .select()
          .order('createdat', ascending: false);
          
      setState(() {
        _allComplaints = data;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error fetching complaints: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _isLoading = true);
              _fetchAllComplaints();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          )
        ],
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : _allComplaints.isEmpty
              ? const Center(child: Text('No complaints in the system.'))
              : ListView.builder(
                  itemCount: _allComplaints.length,
                  itemBuilder: (context, index) {
                    final complaint = _allComplaints[index];
                    
                    Color statusColor = Colors.grey;
                    if (complaint['complaintstatus'] == 'Pending') statusColor = Colors.redAccent;
                    if (complaint['complaintstatus'] == 'Assigned') statusColor = Colors.blue;
                    if (complaint['complaintstatus'] == 'Resolved') statusColor = Colors.green;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text(complaint['complainttitle'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('ID: ${complaint['complaintid']} | Date: ${complaint['incidentdate'].toString().split(' ')[0]}'),
                        trailing: Chip(
                          label: Text(
                            complaint['complaintstatus'],
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          backgroundColor: statusColor,
                        ),
                        onTap: () {
                          // Only allow assignment if the status is Pending
                          if (complaint['complaintstatus'] == 'Pending') {
                            Navigator.pushNamed(
                              context, 
                              '/admin/assign_officer',
                              arguments: complaint,
                            ).then((_) {
                              setState(() => _isLoading = true);
                              _fetchAllComplaints();
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('This complaint is already assigned or closed.'))
                            );
                          }
                        },
                      ),
                    );
                  },
                ),
    );
  }
}