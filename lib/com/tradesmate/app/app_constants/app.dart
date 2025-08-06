import 'package:flutter/material.dart';

class App {
  App._();

  static BuildContext? context;
  // static AppLocalizations get locale => context!.l10n;

  static showOnScreenDialog({
    required Widget child,
    bool barrierDismissible = true,
  }) {
    if (_isOnScreenDialogVisible) {
      return;
    }
    _isOnScreenDialogVisible = true;
    showDialog(
      context: context!,
      builder:
          (context) =>
              Material(color: Colors.transparent, child: Center(child: child)),
      barrierDismissible: barrierDismissible,
    );
    _isOnScreenDialogVisible = false;
  }

  static bool _isOnScreenDialogVisible = false;

  static showBottomSheet({required Widget child}) {
    showModalBottomSheet(
      context: context!,
      backgroundColor: Colors.transparent,
      builder: (context) => child,
    );
  }
}
