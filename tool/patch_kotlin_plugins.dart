// Applies built-in Kotlin patches to Flutter Android plugins in the pub cache.
// Run automatically from settings.gradle.kts before Gradle configures plugins.
//
// Usage: dart run tool/patch_kotlin_plugins.dart

import 'dart:io';

const _plugins = {
  'emoji_picker_flutter': 'build.gradle',
  'shared_preferences_android': 'build.gradle',
  'video_player_android': 'build.gradle.kts',
};

Future<void> main() async {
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

  final lockContent = await lockFile.readAsString();
  final cacheRoot = _pubCacheRoot();
  var patched = 0;

  for (final entry in _plugins.entries) {
    final package = entry.key;
    final gradleFile = entry.value;
    final version = _readLockedVersion(lockContent, package);
    if (version == null) {
      stdout.writeln('Skip $package (not in pubspec.lock)');
      continue;
    }

    final patchSource = File(
      '${projectRoot.path}/android/plugin_patches/$package/$gradleFile',
    );
    if (!patchSource.existsSync()) {
      stderr.writeln('Missing patch file: ${patchSource.path}');
      exit(1);
    }

    final targetDir = Directory('$cacheRoot/$package-$version/android');
    final targetFile = File('${targetDir.path}/$gradleFile');
    if (!targetFile.existsSync()) {
      stderr.writeln('Plugin android folder not found: ${targetDir.path}');
      stderr.writeln('Run flutter pub get, then retry.');
      exit(1);
    }

    await patchSource.copy(targetFile.path);
    patched++;
    stdout.writeln('Patched $package-$version');
  }

  stdout.writeln('Applied $patched plugin patch(es).');
}

String _pubCacheRoot() {
  final env = Platform.environment['PUB_CACHE'];
  if (env != null && env.isNotEmpty) {
    return '$env/hosted/pub.dev';
  }
  final home = Platform.environment['LOCALAPPDATA'] ??
      Platform.environment['HOME'] ??
      '';
  if (Platform.isWindows) {
    return '$home/Pub/Cache/hosted/pub.dev';
  }
  return '$home/.pub-cache/hosted/pub.dev';
}

String? _readLockedVersion(String lockContent, String packageName) {
  final lines = lockContent.split('\n');
  for (var i = 0; i < lines.length; i++) {
    if (lines[i].trim() == '$packageName:') {
      for (var j = i + 1; j < lines.length && j < i + 12; j++) {
        final line = lines[j].trim();
        if (line.startsWith('version:')) {
          return line.substring('version:'.length).trim().replaceAll('"', '');
        }
        if (line.endsWith(':') && !line.startsWith(' ')) break;
      }
    }
  }
  return null;
}
