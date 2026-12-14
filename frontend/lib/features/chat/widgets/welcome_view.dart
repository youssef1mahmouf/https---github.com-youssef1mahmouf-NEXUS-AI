import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import 'holographic_orb.dart';

class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final strings = AppStrings.of(context);
    final width = MediaQuery.of(context).size.width;
    final orbSize = (width * 0.32).clamp(180.0, 260.0);
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HolographicOrb(size: orbSize),
            const SizedBox(height: 32),
            Text(
              'NEXUS AI',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 4,
                foreground: Paint()
                  ..shader = const LinearGradient(
                    colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
                  ).createShader(const Rect.fromLTWH(0, 0, 260, 60)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              strings.welcomeSubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: (isDark ? Colors.white : scheme.primary).withValues(
                  alpha: isDark ? 0.06 : 0.08,
                ),
                border: Border.all(
                  color: scheme.primary.withValues(alpha: 0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: scheme.primary.withValues(alpha: 0.15),
                    blurRadius: 30,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Text(
                strings.startConversationHint,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
