import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class SellPropertyScreen extends StatelessWidget {
  const SellPropertyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'List property',
      description: 'Multi-step listing wizard with photo upload.',
    );
  }
}
