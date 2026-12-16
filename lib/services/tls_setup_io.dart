import 'dart:io';
import 'package:flutter/services.dart';

/// Android 6 predates ISRG Root X1 in the system trust store. Add the official
/// public root for both HTTPS and MQTT WSS; retain all normal TLS validation.
Future<void> configureTrustedRoots() async {
  if (!Platform.isAndroid) return;

  final certificate = await rootBundle.load(
    'assets/certificates/isrgrootx1.pem',
  );
  SecurityContext.defaultContext.setTrustedCertificatesBytes(
    certificate.buffer.asUint8List(
      certificate.offsetInBytes,
      certificate.lengthInBytes,
    ),
  );
}
