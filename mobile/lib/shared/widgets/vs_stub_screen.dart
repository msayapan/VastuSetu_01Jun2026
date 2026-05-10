import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Placeholder screen for routes whose UI is scoped for a later phase.
/// Renders a centered "Coming Soon" message and the screen name.
class VsStubScreen extends StatelessWidget {
  const VsStubScreen({
    super.key,
    required this.title,
    this.description,
    this.phase = 'Phase 5',
  });

  final String title;
  final String? description;
  final String phase;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(VsSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  height: 64,
                  width: 64,
                  decoration: const BoxDecoration(
                    color: Color(0x14D2691E),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.construction_outlined,
                    color: VsColors.primary,
                    size: 32,
                  ),
                ),
                const SizedBox(height: VsSpacing.md),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: VsColors.charcoal,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (description != null) ...<Widget>[
                  const SizedBox(height: VsSpacing.xs),
                  Text(
                    description!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: VsColors.textSecondary),
                  ),
                ],
                const SizedBox(height: VsSpacing.md),
                Text(
                  'Coming in $phase',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: VsColors.textMuted,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
