import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/auth/auth_state.dart';

/// Splash screen — first thing the user sees while we read secure storage
/// to figure out whether they are signed in.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Hand off to welcome / home as soon as auth status resolves.
    ref.listen<AuthState>(authStateProvider, (AuthState? prev, AuthState next) {
      if (next.status == AuthStatus.unknown || !mounted) return;
      // Tiny delay so the logo animation can settle.
      Future<void>.delayed(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        if (next.status == AuthStatus.authenticated) {
          context.go(VsRoutes.home);
        } else {
          context.go(VsRoutes.welcome);
        }
      });
    });

    return Scaffold(
      backgroundColor: VsColors.background,
      body: Center(
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
          ),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.85, end: 1.0).animate(
              CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  height: 96,
                  width: 96,
                  decoration: BoxDecoration(
                    color: VsColors.primary,
                    borderRadius: VsRadius.lg,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: VsColors.primary.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'V',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                    children: <InlineSpan>[
                      TextSpan(
                        text: 'Vastu',
                        style: TextStyle(color: VsColors.charcoal),
                      ),
                      TextSpan(
                        text: 'Setu',
                        style: TextStyle(color: VsColors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'India\'s trusted real estate platform',
                  style: TextStyle(
                    color: VsColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 36),
                const SizedBox(
                  height: 28,
                  width: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(VsColors.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
