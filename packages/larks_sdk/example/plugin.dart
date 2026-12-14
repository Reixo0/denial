@Plugin()
library;

import 'package:larks_sdk/larks_sdk.dart';

import 'contracts.dart';

@Provides(ApplicationLabel)
final class NamedApplicationLabel implements ApplicationLabel {
  const NamedApplicationLabel();

  @override
  String label(DesktopApp application) => application.name;
}
