import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/glass_container.dart';
import '../../shared/providers/smart_home_provider.dart';
import '../../shared/services/google_auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GoogleAuthService _authService = GoogleAuthService.instance;
  final SmartHomeProvider _provider = SmartHomeProvider.instance;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _authService.currentUser.addListener(_syncProviderUserScope);
    _restore();
  }

  @override
  void dispose() {
    _authService.currentUser.removeListener(_syncProviderUserScope);
    super.dispose();
  }

  void _syncProviderUserScope() {
    final user = _authService.currentUser.value;
    final userId = user?.email ?? 'guest';
    _provider.setCurrentUserId(userId);
  }

  Future<void> _restore() async {
    setState(() => _loading = true);
    await _authService.restoreSession();
    _syncProviderUserScope();
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _handleSignIn() async {
    setState(() => _loading = true);
    try {
      await _authService.signIn();
    } on GoogleSignInException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Google sign-in failed: ${error.description ?? error.code.name}')),
      );
    } finally {
      _syncProviderUserScope();
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _handleSignOut() async {
    setState(() => _loading = true);
    try {
      await _authService.signOut();
    } finally {
      _syncProviderUserScope();
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GoogleSignInAccount?>(
      valueListenable: _authService.currentUser,
      builder: (context, user, _) {
        return AppScaffold(
          title: 'Profile',
          subtitle: 'Account settings and sign-in status.',
          children: [
            GlassContainer(
              borderRadius: 24,
              tintOpacity: 0.24,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundImage: user?.photoUrl != null
                          ? NetworkImage(user!.photoUrl!)
                          : null,
                      child: user?.photoUrl == null
                          ? const Icon(Icons.person, size: 28)
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user?.displayName ?? 'Not signed in',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ??
                          'Sign in with Google to sync your account.',
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.65),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _loading
                            ? null
                            : user == null
                                ? _handleSignIn
                                : _handleSignOut,
                        icon: Icon(user == null ? Icons.login : Icons.logout),
                        label: Text(
                          _loading
                              ? 'Please wait...'
                              : user == null
                                  ? 'Continue with Google'
                                  : 'Sign out',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
