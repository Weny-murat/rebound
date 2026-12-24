import 'dart:convert';
import 'dart:math';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'model.dart';
import 'keyboard_board.dart';
import 'profile_setup.dart';
import 'binding_editor.dart';
import 'macro_editor.dart';
import 'profile_storage.dart';
import 'character_spell_panel.dart';

void main() => runApp(const ReboundApp());

class ReboundApp extends StatelessWidget {
  const ReboundApp({super.key, this.storage});
  final ProfileStorage? storage;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Rebound · Legion keybind planner',
    locale: const Locale('en'),
    theme: ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xff10141d),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff77e0c4),
        brightness: Brightness.dark,
      ),
      cardTheme: const CardThemeData(color: Color(0xff1b2230), elevation: 0),
    ),
    home: Workshop(storage: storage),
  );
}

class Workshop extends StatefulWidget {
  const Workshop({super.key, this.storage});
  final ProfileStorage? storage;
  @override
  State<Workshop> createState() => _WorkshopState();
}

class _WorkshopState extends State<Workshop> {
  Profile profile = Profile(catalogs.keys.first)..suggest();
  late final ProfileStorage storage;
  final drafts = <String, String>{};
  final name = TextEditingController();
  bool saved = true;
  String notice = '';
  int revision = 0;
  String draftKey(String spec, String mode) => '$spec|$mode';
  @override
  void initState() {
    super.initState();
    storage = widget.storage ?? createProfileStorage();
    try {
      final raw = storage.read();
      if (raw != null) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        if (data['version'] == 1 && data['drafts'] is Map) {
          final loaded = (data['drafts'] as Map).cast<String, String>();
          final active = Profile.fromJson(loaded[data['active']]!);
          drafts.addAll(loaded);
          profile = active;
        } else {
          profile = Profile.fromJson(raw);
        }
      }
    } catch (_) {
      notice = 'Browser data could not be read. Import a JSON backup or start a new draft.';
      saved = false;
    }
    if (profile.travelMenusMigrated) notice = 'Travel destinations merged into Portal / Teleport menus on Bar 6. Individual destination keys and tracking actions were removed; other bindings are preserved.';
    name.text = profile.setName;
  }

  @override
  void dispose() {
    name.dispose();
    storage.dispose();
    super.dispose();
  }

  void _persist() {
    final key = draftKey(profile.spec, profile.pveMode);
    drafts[key] = profile.toJson();
    try {
      storage.write(
        jsonEncode({'version': 1, 'active': key, 'drafts': drafts}),
      );
      saved = true;
      storage.markUnsaved(false);
    } catch (_) {
      saved = false;
      storage.markUnsaved(true);
      notice = 'Browser storage is unavailable or full. Your edits remain here; download JSON before leaving.';
    }
  }

  void _edit(VoidCallback change) => setState(() {
    change();
    _persist();
  });

  void _switch(String spec, String mode) {
    _persist();
    final existing = drafts[draftKey(spec, mode)];
    try {
      final next = existing != null
          ? Profile.fromJson(existing)
          : spec == profile.spec
          ? Profile.fromJson(profile.toJson())
          : Profile(spec);
      if (existing == null) {
        next.keyboardLayout = profile.keyboardLayout;
        next.keyboardAppearance = profile.keyboardAppearance;
        next.sideButtons = profile.sideButtons;
        next.sharedRoleKeys = profile.sharedRoleKeys;
        next.fixedBarPositions = profile.fixedBarPositions;
        next.setName = '';
        next.movement
          ..clear()
          ..addAll(profile.movement);
        next.excludedKeys.addAll(profile.excludedKeys);
        next.movementLocked = profile.movementLocked;
        next.setPveMode(mode);
        next.suggest(preserveBindings: spec == profile.spec);
      }
      _edit(() {
        profile = next;
        name.text = next.setName;
        revision++;
      });
    } catch (_) {
      setState(
        () => notice =
            'This saved draft could not be opened. Current layout preserved.',
      );
    }
  }

  Future<void> _importJson() async {
    try {
      final file = await openFile(
        acceptedTypeGroups: [
          const XTypeGroup(label: 'Rebound profile', extensions: ['json']),
        ],
      );
      if (file == null) return;
      final raw = await file.readAsString();
      if (raw.length > 2000000) {
        throw const FormatException('Profile too large');
      }
      final next = Profile.fromJson(raw);
      if (!mounted) return;
      _persist();
      _edit(() {
        profile = next;
        name.text = next.setName;
        revision++;
        notice =
            'Imported ${file.name}${next.travelMenusMigrated ? ' · Travel destinations merged into click-only menus; old destination keys and tracking actions removed.' : ''}';
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => notice =
              'Could not import JSON. The current layout was preserved.',
        );
      }
    }
  }

  Future<void> _downloadJson() async {
    try {
      await storage.download(
        'rebound-${profile.pveMode}.json',
        Uint8List.fromList(utf8.encode(profile.toJson())),
        'application/json',
      );
      if (mounted) {
        setState(
          () => notice =
              'JSON download requested. Keep this file as your backup.',
        );
      }
    } catch (e) {
      if (mounted) setState(() => notice = 'Download failed: $e');
    }
  }

  Future<void> _addon({bool full = false}) async {
    try {
      final name = full ? 'Rebound-Legion.zip' : 'ReboundBridge.zip';
      final bytes = await rootBundle.load('assets/downloads/$name');
      await storage.download(
        name,
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        'application/zip',
      );
      if (mounted) {
        setState(
          () => notice = full
              ? 'Fresh install only. Extract all six folders into Interface/AddOns. Keep an existing newer WeakAuras installation.'
              : 'Extract ReboundBridge into WoW Interface/AddOns, then restart WoW and enable the addon.',
        );
      }
    } catch (e) {
      if (mounted) setState(() => notice = 'Addon download failed: $e');
    }
  }

  Future<void> _sheet(
    String title,
    Widget Function(StateSetter) content,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 880,
            child: SingleChildScrollView(child: content(refresh)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _export() async {
    final data = profile.exportLoadout();
    await _sheet(
      'Your set is ready',
      (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '1. Install the Rebound Bridge addon once.\n2. In WoW, open /rb and paste this text into Import text.\n3. Preview → Sets → Review / Save twice.\n4. Apply your saved Raid or M+ set in one click.',
          ),
          const SizedBox(height: 12),
          const Text(
            'Talent changes require game permission outside combat. No desktop app or access to your WoW folder is needed.',
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              try {
                await Clipboard.setData(ClipboardData(text: data));
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Import string copied.')),
                  );
                }
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Clipboard unavailable. Select and copy the text below.',
                      ),
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copy import string'),
          ),
          const SizedBox(height: 12),
          SelectableText(
            data,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _help() => _sheet(
    'From browser to Azeroth',
    (_) => const Text(
      'Build your Raid or M+ layout here. Drafts save automatically in this browser, separately for each spec and mode. Download JSON for a portable backup; clearing site data removes local drafts.\n\n'
      'Use Talents to select your build, Macros to add custom actions, and Keyboard settings for movement/layout preferences. Assign spells directly on the keyboard.\n\n'
      'Choose New install for a clean client or Update to keep your installed WeakAuras. Extract the folders into Interface/AddOns, restart WoW and enable Rebound Bridge. Then Copy to WoW → paste in /rb → Preview → save a named set → Apply.\n\n'
      'The site does not scan your computer, read your game folder, or upload your profile. Only a JSON file you explicitly select is read. No account is required.\n\n'
      'Legion 7.3.5 PvE. Game talent rules still apply. Browser/OS shortcuts may intercept some modifier or side-mouse combinations. Test the final bindings in game.',
    ),
  );

  Widget _settings(StateSetter refresh) {
    void change(VoidCallback fn) {
      _edit(fn);
      refresh(() {});
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          initialValue: profile.keyboardLayout,
          decoration: const InputDecoration(labelText: 'Keyboard layout'),
          items: keyboardLayouts.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: (v) {
            if (v != null) change(() => profile.keyboardLayout = v);
          },
        ),
        DropdownButtonFormField<String>(
          initialValue: profile.keyboardAppearance,
          decoration: const InputDecoration(labelText: 'Keyboard appearance'),
          items: const [
            DropdownMenuItem(value: 'classic', child: Text('Classic')),
            DropdownMenuItem(value: 'simple', child: Text('Simple')),
          ],
          onChanged: (v) {
            if (v != null) change(() => profile.keyboardAppearance = v);
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Two-side-button mouse'),
          value: profile.sideButtons,
          onChanged: (v) => change(() => profile.sideButtons = v),
        ),
        SwitchListTile(
          title: const Text('Fixed ElvUI positions'),
          subtitle: const Text(
            'Keep 12 columns and fixed row heights, even when rows are empty. Applied with the next saved-set import.',
          ),
          value: profile.fixedBarPositions,
          onChanged: (v) => change(() => profile.fixedBarPositions = v),
        ),
        SwitchListTile(
          title: const Text('Shared role keys across classes'),
          subtitle: const Text(
            'Interrupt: Shift+R / Mouse4 · Defense: Shift+F / Mouse5 · Movement ability: Shift+V · Healthstone: Shift+E · Combat rez: Shift+Q. Role keys take precedence over layer order. Generate skips movement, excluded and occupied keys; locks win.',
          ),
          value: profile.sharedRoleKeys,
          onChanged: (v) => change(() => profile.sharedRoleKeys = v),
        ),
        OutlinedButton.icon(
          onPressed: () => editMovement(context, profile, () => change(() {})),
          icon: const Icon(Icons.open_with),
          label: const Text('Edit movement keys'),
        ),
        const SizedBox(height: 12),
        const Text(
          'Movement is fully editable. Free S or any other movement key for a spell; exclude keys you cannot comfortably reach in the editor.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final errors = profile.errors;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              color: const Color(0xff171e29),
              child: Row(
                children: [
                  const Icon(
                    Icons.keyboard_alt_outlined,
                    color: Color(0xff77e0c4),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'REBOUND',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 3,
                            fontSize: 20,
                          ),
                        ),
                        Text(
                          'LEGION 7.3.5 · PvE',
                          style: TextStyle(
                            color: Color(0xff9baec4),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _help,
                    tooltip: 'How it works',
                    icon: const Icon(Icons.help_outline),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Profile & downloads',
                    onSelected: (v) {
                      if (v == 'import') _importJson();
                      if (v == 'json') _downloadJson();
                      if (v == 'addon') _addon();
                      if (v == 'full') _addon(full: true);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'import',
                        child: Text('Import JSON'),
                      ),
                      PopupMenuItem(
                        value: 'json',
                        child: Text('Download JSON'),
                      ),
                      PopupMenuItem(
                        value: 'full',
                        child: Text('New install · Bridge + WeakAuras 2.16.3'),
                      ),
                      PopupMenuItem(
                        value: 'addon',
                        child: Text('Update · Bridge only'),
                      ),
                    ],
                    icon: const Icon(Icons.folder_open),
                  ),
                  const SizedBox(width: 8),
                  if (MediaQuery.sizeOf(context).width < 600)
                    IconButton.filled(
                      onPressed: errors.isEmpty ? _export : null,
                      tooltip: 'Copy to WoW',
                      icon: const Icon(Icons.copy),
                    )
                  else
                    FilledButton.icon(
                      onPressed: errors.isEmpty ? _export : null,
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy to WoW'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 280,
                        child: DropdownButtonFormField<String>(
                          key: ValueKey('spec-$revision'),
                          initialValue: profile.spec,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Specialization',
                            border: OutlineInputBorder(),
                          ),
                          items: catalogs.keys
                              .map(
                                (s) =>
                                    DropdownMenuItem(value: s, child: Text(s)),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) _switch(v, profile.pveMode);
                          },
                        ),
                      ),
                      SizedBox(
                        width: 180,
                        child: DropdownButtonFormField<String>(
                          key: ValueKey('mode-$revision'),
                          initialValue: profile.pveMode,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Saved build',
                            border: OutlineInputBorder(),
                          ),
                          items: pveModes.entries
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e.key,
                                  child: Text(e.value),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) _switch(profile.spec, v);
                          },
                        ),
                      ),
                      SizedBox(
                        width: 210,
                        child: TextField(
                          key: const ValueKey('set-name'),
                          controller: name,
                          decoration: InputDecoration(
                            labelText: 'Set name',
                            hintText: profile.pveMode == 'raid' ? 'Raid' : 'M+',
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (v) => _edit(() => profile.setName = v),
                        ),
                      ),
                      Text(
                        saved
                            ? '✓ Saved in this browser'
                            : '● Not saved — download JSON',
                        style: TextStyle(
                          color: saved ? const Color(0xff77e0c4) : Colors.amber,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _sheet(
                          'Build & talents',
                          (refresh) => Column(
                            children: [
                              TalentPanel(
                                profile: profile,
                                initiallyExpanded: true,
                                onChanged: () {
                                  _edit(() {});
                                  refresh(() {});
                                },
                              ),
                            ],
                          ),
                        ),
                        icon: const Icon(Icons.account_tree_outlined),
                        label: Text(
                          'Talents · ${profile.selectedTalents.length}/7',
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _sheet('Keyboard settings', _settings),
                        icon: const Icon(Icons.tune),
                        label: const Text('Keyboard settings'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _sheet(
                          'Character spells',
                          (refresh) => CharacterSpellPanel(
                            profile: profile,
                            onChanged: () {
                              _edit(() {});
                              refresh(() {});
                            },
                          ),
                        ),
                        icon: const Icon(Icons.menu_book),
                        label: const Text('Character spells'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _sheet(
                          'Custom macros',
                          (refresh) => Column(
                            children: [
                              MacroPanel(
                                profile: profile,
                                onChanged: () {
                                  _edit(() {});
                                  refresh(() {});
                                },
                              ),
                              if (profile.available.any(
                                (a) => combatRezMacros.containsKey(a.id),
                              ))
                                CheckboxListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text(
                                    'Mouseover combat resurrection',
                                  ),
                                  subtitle: const Text(
                                    'The addon creates the required named macro when applying a saved set.',
                                  ),
                                  value: profile.mouseoverCombatRez,
                                  onChanged: (v) {
                                    _edit(
                                      () => profile.mouseoverCombatRez =
                                          v ?? false,
                                    );
                                    refresh(() {});
                                  },
                                ),
                            ],
                          ),
                        ),
                        icon: const Icon(Icons.code),
                        label: Text('Macros · ${profile.macros.length}'),
                      ),
                      TextButton.icon(
                        onPressed: errors.isEmpty
                            ? () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => Trainer(profile: profile),
                                ),
                              )
                            : null,
                        icon: const Icon(Icons.bolt),
                        label: const Text('Practice'),
                      ),
                      Text(
                        '${profile.active.length} actions',
                        style: const TextStyle(color: Color(0xff9baec4)),
                      ),
                    ],
                  ),
                  if (notice.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: SelectableText(notice),
                    ),
                  if (errors.isNotEmpty || profile.warnings.isNotEmpty)
                    Card(
                      child: ExpansionTile(
                        title: Text(
                          errors.isEmpty
                              ? 'Review game conflicts'
                              : '${errors.length} issues to fix before export',
                        ),
                        childrenPadding: const EdgeInsets.all(16),
                        children: [
                          for (final e in [...errors, ...profile.warnings])
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('• $e'),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  BindingEditor(
                    profile: profile,
                    onChanged: () => _edit(() {}),
                    onAddSpell: _customSpell,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Your browser is the workshop. The addon handles talents, macros and bindings in game.',
                      style: TextStyle(color: Color(0xff9baec4), fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _customSpell() async {
    final name = TextEditingController();
    final id = TextEditingController();
    String? error;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Custom spell'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Add an active spell using its 7.3.5 spell ID. For talent spells, use the talent selector above.',
              ),
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Spell name'),
              ),
              TextField(
                controller: id,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Spell ID',
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = int.tryParse(id.text);
                if (value == null ||
                    value <= 0 ||
                    name.text.trim().isEmpty ||
                    profile.available.any((a) => a.id == value)) {
                  update(
                    () =>
                        error = 'Enter a unique positive spell ID and a name.',
                  );
                  return;
                }
                _edit(() {
                  profile.abilities.add(
                    Ability(value, name.text.trim(), 'Talent / custom'),
                  );
                  profile.setSpellIncluded(value, true);
                });
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    // Dispose after the dialog's exit animation releases its fields.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    name.dispose();
    id.dispose();
  }
}

class Trainer extends StatefulWidget {
  const Trainer({super.key, required this.profile});
  final Profile profile;
  @override
  State<Trainer> createState() => _TrainerState();
}

class _TrainerState extends State<Trainer> {
  final focus = FocusNode();
  final clock = Stopwatch();
  final random = Random();
  late Ability target;
  int attempts = 0, hits = 0, elapsed = 0;
  bool running = false;
  String feedback =
      'Start when ready. Press the binding for the spell shown each round.';
  @override
  void initState() {
    super.initState();
    target = widget.profile.active.first;
  }

  @override
  void dispose() {
    clock.stop();
    focus.dispose();
    super.dispose();
  }

  void next() {
    final choices = widget.profile.active
        .where((a) => a.id != target.id)
        .toList();
    if (choices.isNotEmpty) {
      target = choices[random.nextInt(choices.length)];
    }
    clock
      ..reset()
      ..start();
  }

  String modified(String base) {
    final keys = HardwareKeyboard.instance;
    return '${keys.isControlPressed ? 'CTRL-' : ''}${keys.isAltPressed ? 'ALT-' : ''}${keys.isShiftPressed ? 'SHIFT-' : ''}$base';
  }

  void answer(String key) {
    if (!running) {
      return;
    }
    setState(() {
      attempts++;
      if (key == widget.profile.bindings[target.id]) {
        hits++;
        elapsed += clock.elapsedMilliseconds;
        feedback = 'Correct!';
        if (hits == 20) {
          running = false;
          clock.stop();
          feedback = 'Session complete. 20 correct answers.';
        } else {
          next();
        }
      } else {
        feedback = '$key is incorrect. Try the same spell again.';
      }
    });
  }

  KeyEventResult onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final base =
        {
          LogicalKeyboardKey.arrowUp: 'UP',
          LogicalKeyboardKey.arrowDown: 'DOWN',
          LogicalKeyboardKey.arrowLeft: 'LEFT',
          LogicalKeyboardKey.arrowRight: 'RIGHT',
        }[event.logicalKey] ??
        event.logicalKey.keyLabel.toUpperCase();
    if (!safeKeys.contains(base)) {
      return KeyEventResult.ignored;
    }
    answer(modified(base));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Speed and accuracy / 20 correct answers'),
    ),
    body: Focus(
      focusNode: focus,
      onKeyEvent: onKey,
      onFocusChange: (hasFocus) {
        if (!hasFocus && running) {
          setState(() {
            running = false;
            clock.stop();
            feedback = 'Focus lost. Start a new session when ready.';
          });
        }
      },
      child: Listener(
        onPointerDown: (event) {
          if (event.buttons & kBackMouseButton != 0) {
            answer(modified('BUTTON4'));
          }
          if (event.buttons & kForwardMouseButton != 0) {
            answer(modified('BUTTON5'));
          }
        },
        child: SizedBox.expand(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                const SizedBox(height: 40),
                if (running)
                  SpellIcon(ability: target, size: 80)
                else
                  const Icon(Icons.bolt, size: 64, color: Color(0xff77e0c4)),
                const SizedBox(height: 24),
                Text(
                  running ? target.name : 'Practice area',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  running
                      ? 'Key: ${widget.profile.bindings[target.id]}'
                      : widget.profile.spec,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 32),
                Text(feedback),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 30,
                  runSpacing: 12,
                  children: [
                    Text('Correct: $hits / 20'),
                    Text(
                      'Accuracy: ${attempts == 0 ? '—' : '${(100 * hits / attempts).round()}%'}',
                    ),
                    Text(
                      'Average: ${hits == 0 ? '—' : '${(elapsed / hits).round()} ms'}',
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      attempts = 0;
                      hits = 0;
                      elapsed = 0;
                      running = true;
                      feedback = 'Press the key bound to this spell.';
                      next();
                    });
                    focus.requestFocus();
                  },
                  child: Text(running ? 'Restart' : 'Start'),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Average time includes incorrect attempts. This is not a rotation simulator.',
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
