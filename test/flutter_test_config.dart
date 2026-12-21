import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Cairo is bundled with the app: load it once up front, or it arrives in the middle of a test and fails it.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  for (final weight in FontWeight.values.where((w) => w.value >= 400)) {
    GoogleFonts.cairo(fontWeight: weight);
  }
  await GoogleFonts.pendingFonts();
  await testMain();
}
