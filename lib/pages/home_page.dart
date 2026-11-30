import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../app_theme.dart';
import '../widgets/confirmation_dialog.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          final user = snapshot.data;
          return SafeArea(
            child: LayoutBuilder(builder: (context, constraints) {
              final wide = constraints.maxWidth > 650;
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: wide ? 36 : 24, vertical: 28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Container(width: 44, height: 44, decoration: BoxDecoration(color: teal, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.hub_rounded, color: Colors.white, size: 25)),
                              const SizedBox(width: 12),
                              const Text('NEXA', style: TextStyle(color: ink, fontSize: 18, letterSpacing: 2.5, fontWeight: FontWeight.w900)),
                              const Spacer(),
                              Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)), child: Row(children: [Icon(Icons.circle, size: 8, color: user == null ? Colors.orange : teal), const SizedBox(width: 7), Text(user == null ? 'GUEST' : 'SIGNED IN', style: const TextStyle(fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.w800, color: ink))])),
                            ]),
                            const SizedBox(height: 58),
                            Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: const Color(0xFFDDF4F0), borderRadius: BorderRadius.circular(18)), child: const Icon(Icons.dashboard_customize_rounded, color: teal, size: 34)),
                            const SizedBox(height: 25),
                            Text(user == null ? 'Everything you need,\nin one place.' : 'Welcome back.\nLet’s get things done.', style: const TextStyle(fontSize: 36, height: 1.13, fontWeight: FontWeight.w900, color: ink, letterSpacing: -1.2)),
                            const SizedBox(height: 15),
                            Text(user == null ? 'A simple space to manage your services securely.' : 'Your service workspace is ready when you are.', style: const TextStyle(fontSize: 15, height: 1.6, color: Color(0xFF6D7F89))),
                            const SizedBox(height: 38),
                            if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData)
                              const Center(child: CircularProgressIndicator(color: teal))
                            else if (user == null) ...[
                              _ActionButton(label: 'Create an account', icon: Icons.person_add_alt_1_rounded, onTap: () => Navigator.pushNamed(context, '/signup')),
                              const SizedBox(height: 12),
                              _ActionButton(label: 'Sign in', icon: Icons.arrow_forward_rounded, outlined: true, onTap: () => Navigator.pushNamed(context, '/login')),
                            ] else ...[
                              _ActionButton(label: 'Open service workspace', icon: Icons.grid_view_rounded, onTap: () => Navigator.pushNamed(context, '/service')),
                              const SizedBox(height: 12),
                              _ActionButton(label: 'Sign out', icon: Icons.logout_rounded, outlined: true, onTap: () async {
                                final confirmed = await confirmAction(context,
                                  title: 'Sign out of Nexa?',
                                  message: 'You will be signed out of your account on this device.',
                                  confirmLabel: 'Sign out',
                                  destructive: true,
                                );
                                if (confirmed && context.mounted) {
                                  await FirebaseAuth.instance.signOut();
                                }
                              }),
                            ],
                            const SizedBox(height: 42),
                            const Divider(color: Color(0xFFE2E9EC)),
                            const SizedBox(height: 14),
                            const Row(children: [Icon(Icons.lock_outline_rounded, size: 15, color: Color(0xFF84949C)), SizedBox(width: 8), Text('Secure access powered by Firebase', style: TextStyle(fontSize: 12, color: Color(0xFF84949C)))]),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.icon, required this.onTap, this.outlined = false});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool outlined;
  @override
  Widget build(BuildContext context) => SizedBox(width: double.infinity, height: 56, child: outlined
      ? OutlinedButton.icon(onPressed: onTap, icon: Icon(icon), label: Text(label), style: OutlinedButton.styleFrom(foregroundColor: ink, side: const BorderSide(color: Color(0xFFD8E2E6)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), textStyle: const TextStyle(fontWeight: FontWeight.w700)))
      : ElevatedButton.icon(onPressed: onTap, icon: Icon(icon), label: Text(label)));
}
