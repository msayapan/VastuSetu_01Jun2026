import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// BuildContext shorthands. Imported wherever screens want short,
/// readable access to theme + media query.
extension VsContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
  MediaQueryData get mq => MediaQuery.of(this);
  Size get screenSize => MediaQuery.sizeOf(this);
  double get bottomInset => MediaQuery.viewInsetsOf(this).bottom;

  void showSnack(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }
}

/// Formats integer rupee amounts in Indian-grouping (lakh / crore).
class VsFormat {
  const VsFormat._();

  static final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: 'Rs. ',
    decimalDigits: 0,
  );

  /// Formats absolute price compactly: 1.85 Cr, 97.5 L, 65,000.
  static String priceShort(int rupees) {
    if (rupees >= 10000000) {
      final double cr = rupees / 10000000;
      return 'Rs. ${cr.toStringAsFixed(cr >= 10 ? 1 : 2)} Cr';
    }
    if (rupees >= 100000) {
      final double l = rupees / 100000;
      return 'Rs. ${l.toStringAsFixed(l >= 10 ? 1 : 2)} L';
    }
    return _inr.format(rupees);
  }

  static String priceFull(int rupees) => _inr.format(rupees);
}
