import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'Permissions',
      description: 'Grant location, camera, and notification access.',
    );
  }
}
