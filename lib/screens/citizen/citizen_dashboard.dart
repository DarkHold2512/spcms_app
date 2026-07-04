import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CitizenDashboard extends StatefulWidget {
  const CitizenDashboard({super.key});

  @override
  State<CitizenDashboard> createState() => _CitizenDashboardState();
}

class _CitizenDashboardState extends State<CitizenDashboard> {
  final supabase = Supabase.instance.client;
  String? _customUserId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserId();
  }

  // Retrieve the VARCHAR(12) UserID associated with the authenticated user
  Future<void> _fetchUserId() async {
    final authUser = supabase.auth.currentUser;
    if (authUser == null) return;

    try {
      final userData = await supabase
          .from('Users')
          .select('userid')
          .eq('authuid', authUser.id)
          .single();
          
      setState(() {
        _customUserId = userData['userid'];
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error fetching user data: $e')));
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
        title: const Text('My Complaints'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : StreamBuilder<List<Map<String, dynamic>>>(
            // Stream complaints specific to this user, ordered by newest first
            stream: supabase
                .from('Complaint')
                .stream(primaryKey: ['complaintid'])
                .eq('userid', _customUserId!)
                .order('createdat', ascending: false),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              
              final complaints = snapshot.data ?? [];
              
              if (complaints.isEmpty) {
                return const Center(child: Text('No complaints submitted yet.'));
              }

              return ListView.builder(
                itemCount: complaints.length,
                itemBuilder: (context, index) {
                  final complaint = complaints[index];
                  // Determine color based on the ComplaintStatus check constraints
                  Color statusColor = Colors.grey;
                  if (complaint['complaintstatus'] == 'Resolved') statusColor = Colors.green;
                  if (complaint['complaintstatus'] == 'Under Investigation') statusColor = Colors.orange;
                  if (complaint['complaintstatus'] == 'Rejected') statusColor = Colors.red;

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      title: Text(complaint['complainttitle'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Date: ${complaint['incidentdate'].toString().split(' ')[0]}'),
                      trailing: Chip(
                        label: Text(
                          complaint['complaintstatus'],
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        backgroundColor: statusColor,
                      ),
                      onTap: () {
                        // Pass the raw map to the detail screen (can map to model later)
                        Navigator.pushNamed(
                          context, 
                          '/complaint_detail',
                          arguments: complaint,
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/citizen/submit_complaint'),
        child: const Icon(Icons.add),
      ),
    );
  }
}