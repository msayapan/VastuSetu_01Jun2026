import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class PropertyListScreen extends StatelessWidget {
  const PropertyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'Properties',
      description: 'Filterable property list with map toggle.',
    );
  }
}
