import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'Search',
      description: 'Search bar, recent queries, popular cities.',
    );
  }
}
