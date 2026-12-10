import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'app/app.dart';

void main() {
  // Development-only: the local backend uses a self-signed HTTPS certificate.
  // Never accept invalid certificates in release builds.
  if (kDebugMode) {
    HttpOverrides.global = _DevelopmentHttpOverrides();
  }
  runApp(const EFBSApp());
}

class _DevelopmentHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (cert, host, port) => true;
  }
}
