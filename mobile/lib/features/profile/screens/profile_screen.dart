import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'Profile',
      description: 'Account info, KYC status, edit profile.',
    );
  }
}
