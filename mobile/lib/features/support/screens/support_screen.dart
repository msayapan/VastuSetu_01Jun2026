import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'Support',
      description: 'Chat, FAQ quick links, escalation.',
    );
  }
}
