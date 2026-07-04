import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _userIdController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  final supabase = Supabase.instance.client;

  Future<void> _register() async {
    // Validate the UserID length before attempting database insertion
    if (_userIdController.text.trim().length > 12) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User ID must be 12 characters or less.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Create the user in Supabase Auth
      final AuthResponse authRes = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      final user = authRes.user;

      if (user != null) {
        // 2. Insert record into public."Users" table with LevelID 1 (Citizen)
        await supabase.from('Users').insert({
          'authuid': user.id,
          'userid': _userIdController.text.trim(),
          'fullname': _nameController.text.trim(),
          'phonenumber': _phoneController.text.trim(),
          'email': _emailController.text.trim(),
          'levelid': 1, // Defaulting to Citizen level
        });

        if (!mounted) return;
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful!')),
        );
        
        // Navigate directly to Citizen dashboard
        Navigator.pushNamedAndRemoveUntil(context, '/citizen/dashboard', (route) => false);
      }
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registration failed: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Citizen Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _userIdController, 
                decoration: const InputDecoration(labelText: 'User ID (Max 12 chars)', border: OutlineInputBorder()),
                maxLength: 12,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController, 
                decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder())
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _phoneController, 
                decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailController, 
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController, 
                decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()), 
                obscureText: true
              ),
              const SizedBox(height: 24),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _register,
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                      child: const Text('Register'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}