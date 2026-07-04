import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Added to check for web
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class SubmitComplaintScreen extends StatefulWidget {
  const SubmitComplaintScreen({super.key});

  @override
  State<SubmitComplaintScreen> createState() => _SubmitComplaintScreenState();
}

class _SubmitComplaintScreenState extends State<SubmitComplaintScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  
  final supabase = Supabase.instance.client;
  final ImagePicker _picker = ImagePicker();
  
  int? _selectedCategory;
  DateTime? _incidentDate;
  
  // Changed to XFile to support both Web and Mobile
  XFile? _pickedImage; 
  
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final data = await supabase.from('Complaint_Category').select();
      setState(() {
        _categories = data;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading categories: $e')));
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _incidentDate) {
      setState(() {
        _incidentDate = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (_titleController.text.isEmpty || _descController.text.isEmpty || _locationController.text.isEmpty || _selectedCategory == null || _incidentDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields.')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authUser = supabase.auth.currentUser;
      final userData = await supabase.from('Users').select('userid').eq('authuid', authUser!.id).single();
      final userId = userData['userid'];

      // 1. Insert Complaint
      final insertedComplaint = await supabase.from('Complaint').insert({
        'complainttitle': _titleController.text.trim(),
        'complaintdesc': _descController.text.trim(),
        'incidentlocation': _locationController.text.trim(),
        'incidentdate': _incidentDate!.toIso8601String(),
        'categoryid': _selectedCategory,
        'userid': userId,
      }).select('complaintid').single();

      final complaintId = insertedComplaint['complaintid'];

      // 2. Upload Image Safely (Web vs Mobile)
      if (_pickedImage != null) {
        final fileExtension = _pickedImage!.name.split('.').last;
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExtension';
        
        if (kIsWeb) {
          // Web-safe upload using bytes
          final bytes = await _pickedImage!.readAsBytes();
          await supabase.storage.from('evidence_bucket').uploadBinary(fileName, bytes);
        } else {
          // Mobile-safe upload using File
          await supabase.storage.from('evidence_bucket').upload(fileName, File(_pickedImage!.path));
        }
        
        final imageUrl = supabase.storage.from('evidence_bucket').getPublicUrl(fileName);

        await supabase.from('Complaint_Evidence').insert({
          'imgurl': imageUrl,
          'complaintid': complaintId,
        });
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Complaint submitted successfully!')));
      Navigator.pop(context); 

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Submission failed: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit New Complaint')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Complaint Title *', border: OutlineInputBorder())),
                  const SizedBox(height: 16),
                  TextField(controller: _descController, maxLines: 3, decoration: const InputDecoration(labelText: 'Description *', border: OutlineInputBorder())),
                  const SizedBox(height: 16),
                  TextField(controller: _locationController, decoration: const InputDecoration(labelText: 'Incident Location *', border: OutlineInputBorder())),
                  const SizedBox(height: 16),
                  
                  DropdownButtonFormField<int>(
                    decoration: const InputDecoration(labelText: 'Category *', border: OutlineInputBorder()),
                    value: _selectedCategory,
                    items: _categories.map((cat) {
                      return DropdownMenuItem<int>(
                        value: cat['categoryid'] as int,
                        child: Text(cat['categoryname'].toString()),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedCategory = val),
                  ),
                  const SizedBox(height: 16),

                  OutlinedButton.icon(
                    onPressed: _selectDate,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(_incidentDate == null ? 'Select Incident Date *' : 'Date: ${_incidentDate.toString().split(' ')[0]}'),
                  ),
                  const SizedBox(height: 16),

                  OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.camera_alt),
                    label: Text(_pickedImage == null ? 'Attach Optional Photo Evidence' : 'Photo Selected - Tap to Change'),
                  ),
                  
                  // Display the image safely based on the platform
                  if (_pickedImage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: kIsWeb 
                          ? Image.network(_pickedImage!.path, height: 150, fit: BoxFit.cover) 
                          : Image.file(File(_pickedImage!.path), height: 150, fit: BoxFit.cover),
                    ),
                    
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _submit, 
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                    child: const Text('Submit Complaint')
                  ),
                ],
              ),
            ),
    );
  }
}