import 'dart:typed_data';

import 'profile_storage_stub.dart'
    if (dart.library.js_interop) 'profile_storage_web.dart'
    as platform;

abstract class ProfileStorage {
  String? read();
  void write(String value);
  Future<void> download(String name, Uint8List bytes, String mime);
  void markUnsaved(bool value) {}
  void dispose() {}
}

ProfileStorage createProfileStorage() => platform.createStorage();

/// Test harness; the production client is web-only.
class MemoryProfileStorage extends ProfileStorage {
  String? value;
  bool failWrites = false;
  String? downloadedName;
  Uint8List? downloadedBytes;
  @override
  String? read() => value;
  @override
  void write(String value) {
    if (failWrites) throw StateError('Storage unavailable');
    this.value = value;
  }

  @override
  Future<void> download(String name, Uint8List bytes, String mime) async {
    downloadedName = name;
    downloadedBytes = bytes;
  }
}
