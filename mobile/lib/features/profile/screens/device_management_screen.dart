import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class DeviceManagementScreen extends StatelessWidget {
  const DeviceManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'Devices',
      description: 'Logout other devices, security check.',
    );
  }
}
