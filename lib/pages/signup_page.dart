import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_page.dart';
import '../app_theme.dart';
import '../widgets/confirmation_dialog.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() { nameController.dispose(); emailController.dispose(); passwordController.dispose(); super.dispose(); }

  Future<void> signUpUser() async {
    if (!_formKey.currentState!.validate()) return;
    final confirmed = await confirmAction(context,
      title: 'Create your account?',
      message: 'Please confirm that you want to register with the details entered.',
      confirmLabel: 'Create account',
    );
    if (!confirmed || !mounted) return;
    setState(() => _isLoading = true);
    try {
      await _auth.createUserWithEmailAndPassword(email: emailController.text.trim(), password: passwordController.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your account has been created.')));
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
    } on FirebaseAuthException catch (e) {
      final message = switch (e.code) {
        'email-already-in-use' => 'An account already exists for this email.',
        'weak-password' => 'Choose a stronger password (at least 6 characters).',
        'invalid-email' => 'Please enter a valid email address.',
        'network-request-failed' => 'Network error. Check your connection and try again.',
        _ => e.message ?? 'Unable to create your account. Please try again.',
      };
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Something went wrong. Please try again.')));
    } finally { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: LayoutBuilder(builder: (context, c) => SingleChildScrollView(child: ConstrainedBox(
    constraints: BoxConstraints(minHeight: c.maxHeight), child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 500), child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 28), child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded, color: ink), padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
        const SizedBox(height: 24),
        Row(children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: teal, borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.hub_rounded, color: Colors.white)), const SizedBox(width: 11), const Text('NEXA', style: TextStyle(fontSize: 17, letterSpacing: 2.5, fontWeight: FontWeight.w900, color: ink))]),
        const SizedBox(height: 37), const Text('GET STARTED', style: TextStyle(color: teal, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 1.8)),
        const SizedBox(height: 12), const Text('Create your\nNexa account.', style: TextStyle(fontSize: 36, height: 1.12, fontWeight: FontWeight.w900, letterSpacing: -1, color: ink)),
        const SizedBox(height: 12), const Text('Set up your details to access your service workspace.', style: TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF71828B))),
        const SizedBox(height: 30), Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: ink.withOpacity(.06), blurRadius: 24, offset: const Offset(0, 9))]), child: Form(key: _formKey, child: Column(children: [
          TextFormField(controller: nameController, textCapitalization: TextCapitalization.words, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline_rounded)), validator: (v) => v == null || v.trim().isEmpty ? 'Enter your full name' : null),
          const SizedBox(height: 14),
          TextFormField(controller: emailController, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.mail_outline_rounded)), validator: (v) { if (v == null || v.trim().isEmpty) return 'Enter your email address'; if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) return 'Enter a valid email address'; return null; }),
          const SizedBox(height: 14),
          TextFormField(controller: passwordController, obscureText: _obscurePassword, textInputAction: TextInputAction.done, onFieldSubmitted: (_) => signUpUser(), decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline_rounded), suffixIcon: IconButton(onPressed: () => setState(() => _obscurePassword = !_obscurePassword), icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined))), validator: (v) => v == null || v.length < 6 ? 'Use at least 6 characters' : null),
          const SizedBox(height: 22),
          SizedBox(width: double.infinity, height: 54, child: ElevatedButton(onPressed: _isLoading ? null : signUpUser, child: _isLoading ? const SizedBox(width: 21, height: 21, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Create account'), SizedBox(width: 9), Icon(Icons.arrow_forward_rounded, size: 18)]))),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('Already registered? ', style: TextStyle(color: Color(0xFF71828B))), TextButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())), child: const Text('Sign in', style: TextStyle(color: teal, fontWeight: FontWeight.w800)))]),
        ]))),
        const SizedBox(height: 24), const Center(child: Text('SECURE ACCESS  •  NEXA SERVICES', style: TextStyle(fontSize: 10, letterSpacing: 1.3, color: Color(0xFF9AA8AE), fontWeight: FontWeight.w700))),
      ]),
    ))),
  )))));
}
