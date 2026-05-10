import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class SearchAlertsScreen extends StatelessWidget {
  const SearchAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'Alerts',
      description: 'Saved searches and email digest settings.',
    );
  }
}
