import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'profile_storage.dart';

ProfileStorage createStorage() => BrowserProfileStorage();

class BrowserProfileStorage extends ProfileStorage {
  static const key = 'rebound.profile.v1';
  bool unsaved = false;
  late final JSFunction listener;
  BrowserProfileStorage() {
    listener = ((web.Event event) {
      if (unsaved) {
        event.preventDefault();
        (event as web.BeforeUnloadEvent).returnValue = '';
      }
    }).toJS;
    web.window.addEventListener('beforeunload', listener);
  }
  @override
  String? read() => web.window.localStorage.getItem(key);
  @override
  void write(String value) => web.window.localStorage.setItem(key, value);
  @override
  void markUnsaved(bool value) => unsaved = value;
  @override
  Future<void> download(String name, Uint8List bytes, String mime) async {
    final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mime));
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = name;
    web.document.body!.append(anchor);
    anchor.click();
    anchor.remove();
    Timer(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
  }

  @override
  void dispose() => web.window.removeEventListener('beforeunload', listener);
}
