import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/app.dart';
import 'src/common/services/env_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize environment service
  await EnvService.init();

  // If .env missing key, fall back to provided key
  if (EnvService.geminiApiKey?.isEmpty ?? true) {
    await EnvService.setCustomApiKey('AIzaSyCwQ74i6C_TLyNfXHTGidKsyq62_7WAAgQ');
  }

  runApp(const ProviderScope(child: App()));
}
