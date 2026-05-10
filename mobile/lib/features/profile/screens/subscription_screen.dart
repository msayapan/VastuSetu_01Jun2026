import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'Subscription',
      description: 'View tier, upgrade, billing history.',
    );
  }
}
