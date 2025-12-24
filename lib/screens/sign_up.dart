import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'profile_setup_basic.dart';

class SignUpPage extends StatefulWidget {
  final SupabaseClient supabase;
  final VoidCallback? onSignup;

  const SignUpPage({
    super.key,
    required this.supabase,
    this.onSignup,
  });

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;

  String nameError = '';
  String emailError = '';
  String passwordError = '';
  String generalError = '';

  Future<void> handleSubmit() async {
    setState(() {
      nameError = '';
      emailError = '';
      passwordError = '';
      generalError = '';
    });

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (name.isEmpty) {
      setState(() => nameError = 'Name required');
      return;
    }
    if (email.isEmpty) {
      setState(() => emailError = 'Email required');
      return;
    }
    if (password.isEmpty) {
      setState(() => passwordError = 'Password required');
      return;
    }

    setState(() => loading = true);

    try {
      final existing = await widget.supabase
          .from('profiles')
          .select('id')
          .eq('email', email)
          .maybeSingle();

      if (existing != null) {
        setState(() => generalError = 'User already exists');
        return;
      }

      final authRes = await widget.supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (authRes.user == null) {
        setState(() => generalError = 'Signup failed');
        return;
      }

      await widget.supabase.from('profiles').insert({
        'fullname': name,
        'email': email,
      });

      widget.onSignup?.call();

      if (!mounted) return;
      Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (context) => ProfileSetupBasic(
      supabase: widget.supabase, // Pass SupabaseClient
      email: email,              // Pass signed-up user email
    ),
  ),
);

    } on AuthException catch (e) {
      setState(() => generalError = e.message);
    } catch (_) {
      setState(() => generalError = 'Unexpected error');
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF0FF),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 520,
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6FF),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text(
                  'Sign Up',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF444EE7),
                  ),
                ),
                const SizedBox(height: 32),
                _buildField('Full Name', nameController, nameError, false),
                const SizedBox(height: 24),
                _buildField('Email', emailController, emailError, false),
                const SizedBox(height: 24),
                _buildField(
                    'Password', passwordController, passwordError, true),
                if (generalError.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      generalError,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: loading ? null : handleSubmit,
                      child: Text(loading ? 'Signing Up...' : 'Sign Up'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Already have an account?'),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    String error,
    bool obscure,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            errorText: error.isEmpty ? null : error,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
