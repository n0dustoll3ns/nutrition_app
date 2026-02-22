import 'dart:developer' show log;
import 'package:flutter/material.dart';

/// Типы снекбаров для разных видов сообщений
enum SnackBarType { success, error, warning, info }

/// Сервис для показа снекбаров с поддержкой разных типов и тем
class SnackBarService {
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey;

  SnackBarService(this.scaffoldMessengerKey);

  /// Показывает снекбар с указанным типом и сообщением
  void showSnackBar({
    required String message,
    required SnackBarType type,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
  }) {
    final context = scaffoldMessengerKey.currentContext;
    if (context == null) {
      log('SnackBarService: ScaffoldMessenger context is not available');
      return;
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (type) {
      case SnackBarType.success:
        backgroundColor = colorScheme.primaryContainer;
        textColor = colorScheme.onPrimaryContainer;
        icon = Icons.check_circle_outline;
        break;
      case SnackBarType.error:
        backgroundColor = colorScheme.errorContainer;
        textColor = colorScheme.onErrorContainer;
        icon = Icons.error_outline;
        break;
      case SnackBarType.warning:
        backgroundColor = colorScheme.tertiaryContainer;
        textColor = colorScheme.onTertiaryContainer;
        icon = Icons.warning_amber_outlined;
        break;
      case SnackBarType.info:
        backgroundColor = colorScheme.secondaryContainer;
        textColor = colorScheme.onSecondaryContainer;
        icon = Icons.info_outline;
        break;
    }

    final snackBar = SnackBar(
      content: Row(
        children: [
          Padding(padding: const EdgeInsets.only(right: 12.0), child: Icon(icon, color: textColor)),
          Expanded(child: Text(message, style: TextStyle(color: textColor))),
        ],
      ),
      backgroundColor: backgroundColor,
      duration: duration,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      action: actionLabel != null ? SnackBarAction(label: actionLabel, textColor: textColor, onPressed: onAction ?? () {}) : null,
    );

    scaffoldMessengerKey.currentState?.showSnackBar(snackBar);
  }

  /// Показать снекбар успеха
  void showSuccess(String message, {String? actionLabel, VoidCallback? onAction}) {
    showSnackBar(message: message, type: SnackBarType.success, actionLabel: actionLabel, onAction: onAction);
  }

  /// Показать снекбар ошибки
  void showError(String message, {String? actionLabel, VoidCallback? onAction}) {
    showSnackBar(message: message, type: SnackBarType.error, actionLabel: actionLabel, onAction: onAction);
  }

  /// Показать снекбар предупреждения
  void showWarning(String message, {String? actionLabel, VoidCallback? onAction}) {
    showSnackBar(message: message, type: SnackBarType.warning, actionLabel: actionLabel, onAction: onAction);
  }

  /// Показать информационный снекбар
  void showInfo(String message, {String? actionLabel, VoidCallback? onAction}) {
    showSnackBar(message: message, type: SnackBarType.info, actionLabel: actionLabel, onAction: onAction);
  }

  /// Скрыть текущий снекбар
  void hideCurrentSnackBar() {
    scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
  }

  /// Очистить все снекбары
  void clearSnackBars() {
    scaffoldMessengerKey.currentState?.clearSnackBars();
  }
}
