import 'package:flutter/material.dart';

/// UI-only helpers for page transitions. No business logic.
class RouteUtils {
  static const Duration _defaultDuration = Duration(milliseconds: 280);

  static PageRoute<T> fade<T>(Widget page) => PageRouteBuilder<T>(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, Animation<double> a, __, Widget c) =>
            FadeTransition(opacity: a, child: c),
        transitionDuration: _defaultDuration,
      );

  static PageRoute<T> slideFromRight<T>(Widget page) => PageRouteBuilder<T>(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, Animation<double> a, __, Widget c) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          final tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: Curves.easeOutCubic),
          );
          return SlideTransition(
            position: a.drive(tween),
            child: FadeTransition(opacity: a, child: c),
          );
        },
        transitionDuration: _defaultDuration,
      );
}
