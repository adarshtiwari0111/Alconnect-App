import 'dart:io';

/// Applies built-in Kotlin Gradle patches to Flutter plugins in the pub cache.
///
/// Run after `flutter pub get`:
///   dart run tool/patch_android_plugins.dart
void main() {
  final projectRoot = Directory.current;
  if (!File('${projectRoot.path}/pubspec.yaml').existsSync()) {
    stderr.writeln('Run from the Flutter project root.');
    exit(1);
  }

  final lockFile = File('${projectRoot.path}/pubspec.lock');
  if (!lockFile.existsSync()) {
    stderr.writeln('pubspec.lock not found. Run flutter pub get first.');
    exit(1);
  }

  final lock = lockFile.readAsStringSync();
  final cacheRoot = _pubCacheRoot();
  final patchesDir = Directory('${projectRoot.path}/android/plugin_patches');

  final plugins = <String, String>{
    'emoji_picker_flutter': 'build.gradle',
    'shared_preferences_android': 'build.gradle',
    'video_player_android': 'build.gradle.kts',
  };

  var patched = 0;
  for (final entry in plugins.entries) {
    final package = entry.key;
    final gradleFile = entry.value;
    final version = _lockVersion(lock, package);
    if (version == null) {
      stdout.writeln('Skip $package (not in pubspec.lock)');
      continue;
    }

    final source = File('${patchesDir.path}/$package/$gradleFile');
    if (!source.existsSync()) {
      stderr.writeln('Missing patch: ${source.path}');
      exit(1);
    }

    final targetDir = Directory('$cacheRoot/$package-$version/android');
    final target = File('${targetDir.path}/$gradleFile');
    if (!target.existsSync()) {
      stderr.writeln('Plugin android folder not found: ${target.path}');
      stderr.writeln('Run flutter pub get, then retry.');
      exit(1);
    }

    source.copySync(target.path);
    patched++;
    stdout.writeln('Patched $package-$version');
  }

  stdout.writeln('Done. Patched $patched plugin(s).');
}

String _pubCacheRoot() {
  final env = Platform.environment['PUB_CACHE'];
  if (env != null && env.isNotEmpty) {
    return '$env/hosted/pub.dev';
  }
  if (Platform.isWindows) {
    final local = Platform.environment['LOCALAPPDATA'];
    if (local != null) {
      return '$local/Pub/Cache/hosted/pub.dev';
    }
  }
  final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
  return '$home/.pub-cache/hosted/pub.dev';
}

String? _lockVersion(String lock, String package) {
  final pattern = RegExp(
    r'  ' + RegExp.escape(package) + r':\n(?:.*\n)*?    version: "([^"]+)"',
    multiLine: true,
  );
  return pattern.firstMatch(lock)?.group(1);
}
