import 'package:flutter/material.dart';

import 'auth_service.dart';
import 'profile_service.dart';

class ServiceScope extends InheritedWidget {
  const ServiceScope({
    super.key,
    required this.authService,
    required this.profileService,
    required super.child,
  });

  final AuthService authService;
  final ProfileService profileService;

  static ServiceScope of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<ServiceScope>();
    if (result == null) {
      throw StateError('ServiceScope is missing in the widget tree.');
    }
    return result;
  }

  @override
  bool updateShouldNotify(ServiceScope oldWidget) {
    return authService != oldWidget.authService ||
        profileService != oldWidget.profileService;
  }
}
