import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nav_section.dart';

/// Holds the active top-level navigation section.
class NavigationController extends Notifier<PhishGuardSection> {
  @override
  PhishGuardSection build() => PhishGuardSection.check;

  void selectSection(PhishGuardSection section) {
    state = section;
  }
}

final navigationControllerProvider =
    NotifierProvider<NavigationController, PhishGuardSection>(
      NavigationController.new,
    );
