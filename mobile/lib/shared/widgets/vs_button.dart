import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Branded primary/secondary button with built-in loading spinner.
///
/// Use [VsButton.primary] for the dominant action, [VsButton.secondary] for
/// the alternate (outlined) action.
class VsButton extends StatelessWidget {
  const VsButton._({
    required this.label,
    required this.onPressed,
    required this._variant,
    this.icon,
    this.loading = false,
    this.expand = true,
    super.key,
  });

  factory VsButton.primary({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    bool loading = false,
    bool expand = true,
  }) =>
      VsButton._(
        key: key,
        label: label,
        onPressed: onPressed,
        icon: icon,
        loading: loading,
        expand: expand,
        _variant: _Variant.primary,
      );

  factory VsButton.secondary({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    bool loading = false,
    bool expand = true,
  }) =>
      VsButton._(
        key: key,
        label: label,
        onPressed: onPressed,
        icon: icon,
        loading: loading,
        expand: expand,
        _variant: _Variant.secondary,
      );

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final _Variant _variant;

  @override
  Widget build(BuildContext context) {
    final Widget child = loading
        ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    final VoidCallback? handler = loading ? null : onPressed;

    final Widget button = _variant == _Variant.primary
        ? ElevatedButton(onPressed: handler, child: child)
        : OutlinedButton(
            onPressed: handler,
            style: OutlinedButton.styleFrom(
              foregroundColor: VsColors.primary,
              side: BorderSide(
                color: handler == null
                    ? VsColors.border
                    : VsColors.primary,
                width: 1.4,
              ),
            ),
            child: child,
          );

    if (!expand) return button;
    return SizedBox(width: double.infinity, height: 52, child: button);
  }
}

enum _Variant { primary, secondary }
