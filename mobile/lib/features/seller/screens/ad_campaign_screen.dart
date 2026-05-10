import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class AdCampaignScreen extends StatelessWidget {
  const AdCampaignScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'Ad campaigns',
      description: 'Create, manage, budget, bidding.',
    );
  }
}
