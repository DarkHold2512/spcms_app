import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ComplaintDetailScreen extends StatefulWidget {
  const ComplaintDetailScreen({super.key});

  @override
  State<ComplaintDetailScreen> createState() => _ComplaintDetailScreenState();
}

class _ComplaintDetailScreenState extends State<ComplaintDetailScreen> {
  final supabase = Supabase.instance.client;
  
  Map<String, dynamic>? _complaint;
  bool _isLoading = true;
  List<dynamic> _evidenceImages = [];
  List<dynamic> _statusHistory = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Extract the raw complaint map passed from the previous screen
    if (_complaint == null) {
      _complaint = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      _fetchComplaintDetails();
    }
  }

  Future<void> _fetchComplaintDetails() async {
    try {
      final complaintId = _complaint!['complaintid'];

      // 1. Fetch any uploaded image evidence for this complaint
      final evidenceData = await supabase
          .from('Complaint_Evidence')
          .select('imgurl, uploaddate')
          .eq('complaintid', complaintId);

      // 2. Fetch the timeline of status updates, ordered by newest first
      final historyData = await supabase
          .from('Status_History')
          .select('status, remarks, updateat, userid')
          .eq('complaintid', complaintId)
          .order('updateat', ascending: false);

      if (mounted) {
        setState(() {
          _evidenceImages = evidenceData;
          _statusHistory = historyData;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading details: $e')),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_complaint == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('No complaint data provided.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Complaint #${_complaint!['complaintid']}'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Core Details Section ---
                  Text(
                    _complaint!['complainttitle'] ?? 'No Title',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(Icons.info_outline, 'Status', _complaint!['complaintstatus']),
                  _buildDetailRow(Icons.location_on_outlined, 'Location', _complaint!['incidentlocation']),
                  _buildDetailRow(
                    Icons.calendar_today_outlined, 
                    'Incident Date', 
                    _complaint!['incidentdate'].toString().split(' ')[0]
                  ),
                  const SizedBox(height: 16),
                  const Text('Description:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(_complaint!['complaintdesc'] ?? 'No description provided.'),
                  ),
                  const Divider(height: 48, thickness: 1),

                  // --- Evidence Section ---
                  const Text('Photo Evidence', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 12),
                  if (_evidenceImages.isEmpty)
                    const Text('No photos attached to this complaint.', style: TextStyle(fontStyle: FontStyle.italic))
                  else
                    SizedBox(
                      height: 150,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _evidenceImages.length,
                        itemBuilder: (context, index) {
                          final imgUrl = _evidenceImages[index]['imgurl'];
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                imgUrl,
                                width: 150,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => 
                                  const Icon(Icons.broken_image, size: 50),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const Divider(height: 48, thickness: 1),

                  // --- Status History Section ---
                  const Text('Status History Timeline', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 12),
                  if (_statusHistory.isEmpty)
                    const Text('No status updates recorded yet.', style: TextStyle(fontStyle: FontStyle.italic))
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _statusHistory.length,
                      itemBuilder: (context, index) {
                        final history = _statusHistory[index];
                        final rawDate = history['updateat'].toString();
                        // Format the timestamp slightly for readability
                        final formattedDate = rawDate.contains('.') ? rawDate.split('.')[0] : rawDate;

                        return Card(
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 8.0),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      history['status'],
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent),
                                    ),
                                    Text(
                                      formattedDate,
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  history['remarks']?.isNotEmpty == true 
                                      ? history['remarks'] 
                                      : 'No remarks provided.',
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Updated by User: ${history['userid']}',
                                  style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }

  // Helper widget to build consistent detail rows
  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[700]),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87, fontSize: 15),
                children: [
                  TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}