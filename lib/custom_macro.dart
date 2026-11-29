import 'dart:convert';

String normalizeMacroBody(String body) =>
    body.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

String macroHex(String text) => utf8
    .encode(text)
    .map((byte) => byte.toRadixString(16).padLeft(2, '0').toUpperCase())
    .join();

class CustomMacro {
  CustomMacro({
    required this.id,
    required this.label,
    required this.macroName,
    required String body,
    this.priority = 40,
    this.replacesSpellId,
  }) : body = normalizeMacroBody(body) {
    if (id > -1000000 ||
        label.trim().isEmpty ||
        label.length > 100 ||
        macroName.trim().isEmpty ||
        macroName != macroName.trim() ||
        utf8.encode(macroName).length > 64 ||
        RegExp(r'[\x00-\x1f\x7f]').hasMatch(macroName) ||
        this.body.trim().isEmpty ||
        this.body.contains('\x00') ||
        utf8.encode(this.body).length > 1024 ||
        (priority != null && (priority! < 1 || priority! > 99)) ||
        (replacesSpellId != null && replacesSpellId! <= 0)) {
      throw const FormatException(
        'Enter a label, exact in-game macro name and body, and priority 1–99.',
      );
    }
  }
  final int id;
  final String label, macroName, body;
  final int? priority;
  final int? replacesSpellId;

  String export(String key) =>
      'CUSTOM:${macroHex(macroName)}:${macroHex(body)}=$key';
  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'macroName': macroName,
    'body': body,
    'priority': priority,
    'replacesSpellId': replacesSpellId,
  };
  factory CustomMacro.fromJson(Map<String, dynamic> data) => CustomMacro(
    id: data['id'] as int,
    label: data['label'] as String,
    macroName: data['macroName'] as String,
    body: data['body'] as String,
    priority: data['priority'] as int?,
    replacesSpellId: data['replacesSpellId'] as int?,
  );
}
