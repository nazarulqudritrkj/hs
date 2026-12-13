import 'package:flutter_web_plugins/url_strategy.dart';

/// Enables hashless path URLs (e.g. `/hs/beranda`, `/hs/distribusi`) on Web.
void configureUrlStrategy() {
  usePathUrlStrategy();
}
