import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class SellerDashboardScreen extends StatelessWidget {
  const SellerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'Seller dashboard',
      description: 'Active listings, inquiries, performance.',
    );
  }
}
