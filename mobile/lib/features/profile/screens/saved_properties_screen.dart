import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class SavedPropertiesScreen extends StatelessWidget {
  const SavedPropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'Saved',
      description: 'Wishlist organized by folders.',
    );
  }
}
