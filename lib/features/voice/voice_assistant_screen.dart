import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/widgets/glass_container.dart';
import '../../core/widgets/home_style_background.dart';
import '../../shared/providers/smart_home_provider.dart';

class VoiceAssistantScreen extends StatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen> {
  final SmartHomeProvider _provider = SmartHomeProvider.instance;
  final TextEditingController _magicWordController = TextEditingController();
  final TextEditingController _commandController = TextEditingController();

  String _feedback = 'Say your magic word + command to control a room or device.';

  @override
  void initState() {
    super.initState();
    _provider.initialize();
    _magicWordController.text = _provider.magicWord;
  }

  @override
  void dispose() {
    _magicWordController.dispose();
    _commandController.dispose();
    super.dispose();
  }

  Future<void> _executeCommand() async {
    final ok = await _provider.executeVoiceCommand(_commandController.text);
    setState(() {
      _feedback = ok
          ? 'Command executed successfully.'
          : 'Command not recognized. Example: ${_provider.magicWord} turn off living room';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HomeStyleBackground(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: AnimatedBuilder(
          animation: _provider,
          builder: (context, _) {
            return Stack(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Voice Control',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Set your magic word and trigger room/device commands.',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      GlassContainer(
                        borderRadius: 16,
                        tintOpacity: 0.3,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              TextField(
                                controller: _magicWordController,
                                decoration: const InputDecoration(
                                  labelText: 'Magic Word',
                                  hintText: 'liftease',
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => _provider.setMagicWord(_magicWordController.text),
                                  child: const Text('Save Magic Word'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: GlassContainer(
                    borderRadius: 28,
                    tintOpacity: 0.34,
                    child: SizedBox(
                      width: 320,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.mic_rounded, size: 34, color: Color(0xFF5E7665)),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _commandController,
                              decoration: InputDecoration(
                                labelText: 'Command',
                                hintText: '${_provider.magicWord} turn off bedroom',
                              ),
                              onSubmitted: (_) => _executeCommand(),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _executeCommand,
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('Run Command'),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _feedback,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    height: 120,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        AssetPaths.backgroundWave,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        opacity: const AlwaysStoppedAnimation(0.3),
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF8FAE9A).withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(24),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
