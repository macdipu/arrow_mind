// Host side of integration_test/store_screenshots_test.dart: writes each
// screenshot and the feature graphic into docs/store (T8.4).
import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    File('docs/store/screenshots/$name.png')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes);
    return true;
  },
  responseDataCallback: (data) async {
    final graphic = data?['feature_graphic'];
    if (graphic is String) {
      File('docs/store/feature-graphic.png')
          .writeAsBytesSync(base64Decode(graphic));
    }
  },
);
