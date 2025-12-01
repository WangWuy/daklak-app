import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'app.dart';
import 'core/storage/app_prefs.dart';
import 'core/storage/token_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Preload preferences/token before the app starts.
  await AppPrefs.instance.init();
  final tokenStorage = TokenStorage();
  await tokenStorage.init();

  runApp(
    ProviderScope(
      overrides: [
        tokenStorageProvider.overrideWithValue(tokenStorage),
      ],
      child: const App(),
    ),
  );
}
