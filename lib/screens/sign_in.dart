import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'sign_up.dart';

class SignInPage extends StatefulWidget {
  final SupabaseClient supabase;

  const SignInPage({super.key, required this.supabase});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;

  String emailError = '';
  String passwordError = '';
  String generalError = '';

  Future<void> handleSubmit() async {
    setState(() {
      emailError = '';
      passwordError = '';
      generalError = '';
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty) {
      setState(() => emailError = 'Email is required');
      return;
    }

    if (password.isEmpty) {
      setState(() => passwordError = 'Password is required');
      return;
    }

    setState(() => _loading = true);

    try {
      final res = await widget.supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = res.user;
      if (user == null) {
        setState(() => generalError = 'Invalid login credentials');
        return;
      }

      final profile = await widget.supabase
          .from('profiles')
          .select()
          .eq('email', user.email!)
          .single();

      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        '/dashboard',
        arguments: {
          'userName': profile['fullname'] ?? 'User',
          'email': user.email,
          'qualification': profile['qualification'],
        },
      );
    } on AuthException catch (e) {
      setState(() => generalError = e.message);
    } catch (_) {
      setState(() => generalError = 'Something went wrong');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF0FF),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(40),
            width: 500,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6FF),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFC7CBFF), width: 2),
            ),
            child: Column(
              children: [
                const Text(
                  'Sign In',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF444EE7),
                  ),
                ),
                const SizedBox(height: 32),

                _buildInput('Email', _emailController, emailError, false),
                const SizedBox(height: 24),
                _buildInput('Password', _passwordController, passwordError, true),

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
                      onPressed: _loading ? null : handleSubmit,
                      child: Text(_loading ? 'Signing In...' : 'Sign In'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SignUpPage(
                              supabase: widget.supabase,
                            ),
                          ),
                        );
                      },
                      child: const Text('Create an account'),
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

  Widget _buildInput(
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
