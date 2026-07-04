import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OfficerDashboard extends StatefulWidget {
  const OfficerDashboard({super.key});

  @override
  State<OfficerDashboard> createState() => _OfficerDashboardState();
}

class _OfficerDashboardState extends State<OfficerDashboard> {
  final supabase = Supabase.instance.client;
  String? _officerId;
  bool _isLoading = true;
  List<dynamic> _assignments = [];

  @override
  void initState() {
    super.initState();
    _fetchAssignments();
  }

  Future<void> _fetchAssignments() async {
    try {
      final authUser = supabase.auth.currentUser;
      if (authUser == null) return;

      // 1. Get the Officer's 12-character UserID
      final userData = await supabase
          .from('Users')
          .select('userid')
          .eq('authuid', authUser.id)
          .single();
      
      _officerId = userData['userid'];

      // 2. Fetch assignments joined with the Complaint data
      final data = await supabase
          .from('Officer_Assignment')
          .select('''
            assignmentid,
            assigndate,
            Complaint:complaintid (
              complaintid,
              complainttitle,
              incidentdate,
              complaintstatus
            )
          ''')
          .eq('officerid', _officerId!);

      setState(() {
        _assignments = data;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error fetching assignments: $e')));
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
        title: const Text('Officer Assignments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _isLoading = true);
              _fetchAssignments();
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
          : _assignments.isEmpty
              ? const Center(child: Text('No complaints assigned to you.'))
              : ListView.builder(
                  itemCount: _assignments.length,
                  itemBuilder: (context, index) {
                    final assignment = _assignments[index];
                    final complaint = assignment['Complaint']; // Joined data

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text(complaint['complainttitle'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Status: ${complaint['complaintstatus']} | Date: ${complaint['incidentdate'].toString().split(' ')[0]}'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          // Route to the update screen, passing the ComplaintID and OfficerID
                          Navigator.pushNamed(
                            context, 
                            '/officer/update_status',
                            arguments: {
                              'complaintid': complaint['complaintid'],
                              'currentstatus': complaint['complaintstatus'],
                              'officerid': _officerId,
                            },
                          ).then((_) {
                            // Refresh the list when returning to this screen
                            setState(() => _isLoading = true);
                            _fetchAssignments();
                          });
                        },
                      ),
                    );
                  },
                ),
    );
  }
}