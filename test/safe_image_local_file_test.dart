import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spurgo/core/widgets/common_widgets.dart';

// A photo the user just picked is an absolute path (iOS: /private/var/… or /Users/…).
// It must render from disk, not be sent to the server as "/<path>".
void main() {
  testWidgets('SafeNetworkImage shows a picked local photo from disk', (tester) async {
    final file = File('${Directory.systemTemp.createTempSync('spurgo').path}/car.png')
      ..writeAsBytesSync(base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=='));
    await tester.pumpWidget(MaterialApp(home: SafeNetworkImage(url: file.path, width: 50, height: 50)));
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<FileImage>());
  });
}
