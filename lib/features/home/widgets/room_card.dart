import 'package:flutter/material.dart';

import '../../../core/widgets/glass_container.dart';

class RoomCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final IconData icon;
  final String? imagePath;
  final VoidCallback? onTap;

  const RoomCard({
    super.key,
    required this.name,
    this.subtitle = '3 devices',
    this.icon = Icons.home,
    this.imagePath,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final activeText = subtitle.split('/').first;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: GlassContainer(
          borderRadius: 16,
          blur: 12,
          tintColor: const Color(0xFFE8F0EA),
          tintOpacity: 1,
          borderOpacity: 0,
          shadowOpacity: 0.06,
          child: SizedBox(
            height: 110,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8FAE9A).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: imagePath == null
                        ? Icon(icon, size: 20, color: const Color(0xFF5E7665))
                        : Padding(
                            padding: const EdgeInsets.all(8),
                            child: Image.asset(
                              imagePath!,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(icon,
                                    size: 20, color: const Color(0xFF5E7665));
                              },
                            ),
                          ),
                  ),
                  const Spacer(),
                  Text(
                    name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: colors.onSurface.withValues(alpha: 0.6),
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$activeText active',
                        style: TextStyle(
                          color: colors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
