import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class BuilderProfileScreen extends StatelessWidget {
  const BuilderProfileScreen({super.key, required this.builderId});

  final String builderId;

  @override
  Widget build(BuildContext context) {
    return VsStubScreen(
      title: 'Builder',
      description: '5-star ratings, projects, contact form. (id: $builderId)',
    );
  }
}
