import 'package:flutter/material.dart';

import '../../../shared/widgets/vs_stub_screen.dart';

class KycUploadScreen extends StatelessWidget {
  const KycUploadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VsStubScreen(
      title: 'KYC Upload',
      description: 'Upload identity and address proof for verification.',
    );
  }
}
