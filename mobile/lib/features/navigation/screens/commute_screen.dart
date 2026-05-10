import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class CommuteScreen extends StatelessWidget {
  const CommuteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'Commute',
      description: 'Nearby amenities and commute time calculator.',
    );
  }
}
