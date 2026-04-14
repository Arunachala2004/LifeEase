import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/widgets/home_style_background.dart';
import '../../shared/providers/smart_home_provider.dart';

const double horizontalPadding = 16;
const double cardRadius = 16;
const Color primaryGreen = Color(0xFF8FAE9A);
const Color bgColor = Color(0xFFF6F7F5);
const Color premiumInk = Color(0xFF111318);
const Color premiumSubtle = Color(0xFF6A7480);

class SplashScreenOne extends StatelessWidget {
  const SplashScreenOne({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SplashScreenOneView();
  }
}

class SplashScreenTwo extends StatelessWidget {
  const SplashScreenTwo({super.key});

  @override
  Widget build(BuildContext context) {
    return _OnboardingPage(
      imagePath: AssetPaths.splashFamily,
      imageWidth: 200,
      fallbackIcon: Icons.family_restroom_rounded,
      title: 'LifeEase',
      description: 'Set up once and control your comfort\nfrom anywhere with one tap.',
      buttonLabel: 'GET STARTED',
      activeStep: 1,
      onPressed: () => Navigator.of(context).pushReplacementNamed('/login'),
    );
  }
}

class _SplashScreenOneView extends StatefulWidget {
  const _SplashScreenOneView();

  @override
  State<_SplashScreenOneView> createState() => _SplashScreenOneViewState();
}

class _SplashScreenOneViewState extends State<_SplashScreenOneView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _nodeCountController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final provider = SmartHomeProvider.instance;
    _addressController.text = provider.webSocketAddress;
    _nodeCountController.text = provider.relayNodeCount > 0 ? provider.relayNodeCount.toString() : '8';
  }

  @override
  void dispose() {
    _addressController.dispose();
    _nodeCountController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_isSubmitting) {
      return;
    }

    FocusScope.of(context).unfocus();
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid websocket address and node count.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final relayNodes = int.tryParse(_nodeCountController.text.trim()) ?? 8;
    final address = _addressController.text.trim();

    // Route immediately so backend/config latency never blocks onboarding flow.
    Navigator.of(context).pushReplacementNamed('/splash2');
    unawaited(_saveConfigAndConnect(address: address, relayNodes: relayNodes));
  }

  Future<void> _saveConfigAndConnect({
    required String address,
    required int relayNodes,
  }) async {
    try {
      await SmartHomeProvider.instance.setConnectionConfig(
        address: address,
        relayNodeCount: relayNodes,
      );
      await SmartHomeProvider.instance.connectWebSocket();
    } catch (_) {
      // Do not block navigation for transient backend/ws setup failures.
    }
  }

  String? _validateAddress(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Enter your websocket IP address';
    }

    final candidate = text.contains('://') ? text : 'ws://$text';
    final uri = Uri.tryParse(candidate);
    if (uri == null || uri.host.isEmpty) {
      return 'Use a valid IP/host, optionally with ws:// and port';
    }

    final hasValidScheme = uri.scheme == 'ws' || uri.scheme == 'wss';
    if (text.contains('://') && !hasValidScheme) {
      return 'Use ws:// or wss:// for websocket addresses';
    }

    return null;
  }

  String? _validateNodeCount(String? value) {
    final count = int.tryParse(value?.trim() ?? '');
    if (count == null || count <= 0) {
      return 'Enter number of relay nodes';
    }
    if (count > 128) {
      return 'Node count looks too high';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: HomeStyleBackground(
        padding: const EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutCubic,
          tween: Tween(begin: 0, end: 1),
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 18 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Column(
            children: [
              const SizedBox(height: 56),
              _SplashHero(
                imagePath: AssetPaths.splashHouse,
                imageWidth: 180,
                fallbackIcon: Icons.home_rounded,
              ),
              const SizedBox(height: 26),
              const _SplashMessage(
                title: 'LifeEase',
                description:
                    'No matter how far you go,\n'
                    'home will be your destination to return to.\n'
                    'Let\'s make your home comfortable',
              ),
              const SizedBox(height: 18),
              Form(
                key: _formKey,
                child: _WebSocketAddressCard(
                  addressController: _addressController,
                  addressValidator: _validateAddress,
                  nodeCountController: _nodeCountController,
                  nodeCountValidator: _validateNodeCount,
                ),
              ),
              const Spacer(),
              _ActionCard(
                buttonLabel: 'CONTINUE',
                onPressed: _continue,
                activeStep: 0,
                isLoading: _isSubmitting,
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.imagePath,
    required this.imageWidth,
    required this.fallbackIcon,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.activeStep,
    required this.onPressed,
  });

  final String imagePath;
  final double imageWidth;
  final IconData fallbackIcon;
  final String title;
  final String description;
  final String buttonLabel;
  final int activeStep;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: HomeStyleBackground(
        padding: const EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutCubic,
          tween: Tween(begin: 0, end: 1),
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 18 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Column(
            children: [
              const SizedBox(height: 56),
              _SplashHero(
                imagePath: imagePath,
                imageWidth: imageWidth,
                fallbackIcon: fallbackIcon,
              ),
              const SizedBox(height: 26),
              _SplashMessage(title: title, description: description),
              const Spacer(),
              _ActionCard(
                buttonLabel: buttonLabel,
                onPressed: onPressed,
                activeStep: activeStep,
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplashHero extends StatelessWidget {
  const _SplashHero({
    required this.imagePath,
    required this.imageWidth,
    required this.fallbackIcon,
  });

  final String imagePath;
  final double imageWidth;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0x99FFFFFF), Color(0x6BD6E3EC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xAAFFFFFF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A0F1720),
            blurRadius: 30,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -16,
            right: -10,
            child: Container(
              width: 92,
              height: 92,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x77FFFFFF),
              ),
            ),
          ),
          Center(
            child: Image.asset(
              imagePath,
              width: imageWidth,
              height: imageWidth,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return SizedBox(
                  width: imageWidth,
                  height: imageWidth,
                  child: Center(
                    child: Icon(
                      fallbackIcon,
                      size: 64,
                      color: primaryGreen,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashMessage extends StatelessWidget {
  const _SplashMessage({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: const Color(0x99FFFFFF)),
            ),
            child: const Text(
              'PREMIUM SMART LIVING',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.9,
                color: premiumSubtle,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
              color: premiumInk,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              height: 1.55,
              fontWeight: FontWeight.w400,
              color: premiumSubtle,
            ),
          ),
        ],
      ),
    );
  }
}

class _WebSocketAddressCard extends StatelessWidget {
  const _WebSocketAddressCard({
    required this.addressController,
    required this.addressValidator,
    required this.nodeCountController,
    required this.nodeCountValidator,
  });

  final TextEditingController addressController;
  final String? Function(String?) addressValidator;
  final TextEditingController nodeCountController;
  final String? Function(String?) nodeCountValidator;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.68),
        border: Border.all(color: const Color(0xAAFFFFFF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140E1A24),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'WebSocket address',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              color: premiumInk,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: addressController,
            validator: addressValidator,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: '192.168.1.10:8080',
              hintStyle: const TextStyle(color: Color(0x805E6872)),
              filled: true,
              fillColor: const Color(0xFFFFFFFF),
              prefixIcon: const Icon(Icons.link_rounded, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFE3E8EC)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF1A1F26), width: 1.2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 16,
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: nodeCountController,
            validator: nodeCountValidator,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: '8',
              hintStyle: const TextStyle(color: Color(0x805E6872)),
              filled: true,
              fillColor: const Color(0xFFFFFFFF),
              prefixIcon: const Icon(Icons.hub_rounded, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFE3E8EC)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF1A1F26), width: 1.2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 16,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Enter ESP32 websocket host and relay node count.',
            style: TextStyle(
              fontSize: 12,
              height: 1.35,
              color: premiumSubtle,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.buttonLabel,
    required this.onPressed,
    required this.activeStep,
    this.isLoading = false,
  });

  final String buttonLabel;
  final VoidCallback onPressed;
  final int activeStep;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.68),
        border: Border.all(color: const Color(0xAAFFFFFF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140E1A24),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: isLoading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: const Color(0xFF12171E),
                disabledBackgroundColor: const Color(0xFF6F7780),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      buttonLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          _SplashProgressDots(activeStep: activeStep),
        ],
      ),
    );
  }
}

class _SplashProgressDots extends StatelessWidget {
  const _SplashProgressDots({required this.activeStep});

  final int activeStep;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(2, (index) {
        final active = index == activeStep;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: EdgeInsets.only(right: index == 0 ? 8 : 0),
          width: active ? 20 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? const Color(0xFF1A1F26) : const Color(0xFFD0D9DF),
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }),
    );
  }
}

