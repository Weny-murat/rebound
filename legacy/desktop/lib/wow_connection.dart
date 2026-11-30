import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';

import 'legion_catalog.dart';
import 'model.dart';
import 'wow_install.dart';
import 'character_snapshot.dart';
import 'game_library.dart';

File get wowFolderSettings => File(
  '${Platform.environment['APPDATA'] ?? Directory.current.path}/Rebound/wow-folder.txt',
);

Future<String?> openWowLibrary({
  required BuildContext context,
  required Profile profile,
  required Future<bool> Function(CharacterSnapshot) onLoad,
  required VoidCallback onChanged,
  String? path,
}) async {
  try {
    if (path == null && await wowFolderSettings.exists()) {
      path = (await wowFolderSettings.readAsString()).trim();
    }
    if (path == null || path.isEmpty || !await Directory(path).exists()) {
      path = await getDirectoryPath(confirmButtonText: 'Select WoW folder');
      if (path == null) return null;
      path = (await WowInstaller().validate(path)).path;
      await wowFolderSettings.parent.create(recursive: true);
      await wowFolderSettings.writeAsString(path, flush: true);
    }
    final scan = await readCharacters(path);
    if (!context.mounted) return null;
    if (scan.characters.isEmpty) {
      return 'No saved macros or character snapshots found in $path. Log into the character and /reload, then try again. ${scan.errors.length} unreadable file(s).';
    }
    await showDialog<void>(
      context: context,
      builder: (_) => GameLibrary(
        scan: scan,
        profile: profile,
        onLoad: onLoad,
        onChanged: onChanged,
      ),
    );
    return null;
  } catch (error) {
    return 'Could not read WoW macros: $error';
  }
}

class WowConnection extends StatefulWidget {
  const WowConnection({
    super.key,
    required this.profile,
    required this.onLoad,
    required this.onChanged,
  });
  final Profile profile;
  final Future<bool> Function(CharacterSnapshot) onLoad;
  final VoidCallback onChanged;
  @override
  State<WowConnection> createState() => _WowConnectionState();
}

class _WowConnectionState extends State<WowConnection> {
  String? path;
  String message = '';
  bool busy = false;
  final installer = WowInstaller();
  File get settings => wowFolderSettings;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant WowConnection oldWidget) {
    super.didUpdateWidget(oldWidget);
    _load();
  }

  Future<void> _load() async {
    try {
      if (await settings.exists()) {
        final saved = await settings.readAsString();
        if (mounted && path != saved && !busy) setState(() => path = saved);
      }
    } catch (_) {
      // Folder selection remains available when preferences cannot be read.
    }
  }

  Future<void> choose() async {
    setState(() => busy = true);
    try {
      final selected = await getDirectoryPath(
        confirmButtonText: 'Select WoW folder',
      );
      if (selected == null) return;
      final root = await installer.validate(selected);
      if (mounted) setState(() => path = root.path);
      await settings.parent.create(recursive: true);
      await settings.writeAsString(root.path, flush: true);
      if (mounted) {
        setState(
          () => message = 'Folder selected. Reading saved character snapshots…',
        );
      }
      if (mounted) await read();
    } catch (error) {
      if (mounted) {
        setState(() => message = 'Could not select/save folder: $error');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> send() async {
    final target = path;
    if (target == null || widget.profile.errors.isNotEmpty) return;
    final payload = widget.profile.exportLoadout();
    final specId = legionSpecs[widget.profile.spec]!['id'] as int;
    setState(() => busy = true);
    try {
      final result = await installer.send(target, payload, specId);
      if (mounted) {
        setState(
          () => message =
              'Sent to ${result.path}. '
              '${result.restartRequired ? 'Fully restart WoW and enable Rebound Bridge (first install/update).' : 'In WoW, run /reload.'} '
              'Then /rebound → Load desktop → Preview → Sets: Review / Save twice, then Apply the saved set. '
              '${result.backupPath == null ? '' : 'Previous addon files: ${result.backupPath}.'}',
        );
      }
    } catch (error) {
      if (mounted) setState(() => message = 'Send failed: $error');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> read() async {
    if (path == null) return;
    setState(() => busy = true);
    try {
      final error = await openWowLibrary(
        context: context,
        profile: widget.profile,
        onLoad: widget.onLoad,
        onChanged: widget.onChanged,
        path: path,
      );
      if (mounted && error != null) setState(() => message = error);
    } catch (e) {
      if (mounted) setState(() => message = 'Could not read characters: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 20),
      Text(
        'WoW folder connection',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const Text(
        'Read your character build and macros after /reload. Send your layout back to WoW; create missing macros and apply bindings there. First Bridge 0.8 installation requires a full game restart.',
      ),
      if (path != null) SelectableText(path!),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          OutlinedButton(
            onPressed: busy ? null : choose,
            child: const Text('Select WoW folder'),
          ),
          OutlinedButton(
            onPressed: busy || path == null ? null : read,
            child: const Text('Read characters'),
          ),
          FilledButton(
            onPressed: busy || path == null || widget.profile.errors.isNotEmpty
                ? null
                : send,
            child: Text(busy ? 'Working…' : 'Send to WoW'),
          ),
        ],
      ),
      if (message.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: SelectableText(message),
        ),
    ],
  );
}
