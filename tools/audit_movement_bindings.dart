import 'dart:io';

import 'package:rebound/model.dart';

void main() {
  var scenarios = 0;
  final rows = <String>[];
  final layouts = [
    defaultMovement,
    {'MOVEFORWARD': 'W', 'STRAFELEFT': 'A', 'STRAFERIGHT': 'D'},
    {'MOVEFORWARD': 'E', 'STRAFELEFT': 'S', 'STRAFERIGHT': 'F'},
  ];
  for (final spec in catalogs.keys) {
    var checked = 0;
    for (final layout in layouts) {
      for (final mouse in [false, true]) {
        final tree = talentTrees[spec]!;
        for (var tier = 0; tier < tree.length; tier++) {
          for (final talent in tree[tier]) {
            final p = Profile(spec)..sideButtons = mouse;
            p.movement
              ..clear()
              ..addAll(layout);
            p.selectTalent(tier, talent.id);
            p.suggest();
            if (p.errors.isNotEmpty) throw StateError('$spec: ${p.errors}');
            for (final a in p.active) {
              final key = p.bindings[a.id]!;
              if (!p.suitableSuggestedKey(a, key)) {
                throw StateError('$spec ${a.name}: unsuitable $key');
              }
              if (key.contains('-') && p.sharedRoleKey(a) != key) {
                const bases = [
                  'S',
                  'A',
                  'D',
                  'W',
                  'E',
                  'Q',
                  'R',
                  'F',
                  '1',
                  '2',
                  '3',
                  '4',
                  'T',
                  'G',
                  'Z',
                  'X',
                  'C',
                  'V',
                  '5',
                ];
                const layers = ['', 'SHIFT-', 'ALT-', 'CTRL-'];
                final level = key.startsWith('CTRL-')
                    ? 3
                    : key.startsWith('ALT-')
                    ? 2
                    : 1;
                for (var lower = 0; lower < level; lower++) {
                  for (final base in bases) {
                    final candidate = '${layers[lower]}$base';
                    if (!p.movement.containsValue(base) &&
                        !p.isKeyExcluded(candidate) &&
                        p.suitableSuggestedKey(a, candidate) &&
                        !p.bindings.containsValue(candidate)) {
                      throw StateError(
                        '$spec ${a.name}: $key skips free $candidate',
                      );
                    }
                  }
                }
              }
            }
            checked++;
            scenarios++;
          }
        }
      }
    }
    final p = Profile(spec);
    p.movement
      ..clear()
      ..addAll(layouts[1]);
    p.suggest();
    final stationary = p.active
        .where(p.prefersStationaryKey)
        .map((a) => '${a.name}=${p.bindings[a.id]}')
        .join(', ');
    final mobile = p.active
        .where((a) => !p.prefersStationaryKey(a))
        .take(5)
        .map((a) => '${a.name}=${p.bindings[a.id]}')
        .join(', ');
    rows.add(
      '| $spec | $checked | ${stationary.isEmpty ? '—' : stationary} | $mobile |',
    );
  }
  File('docs/MOVEMENT_BINDING_AUDIT.tr.md')
      .writeAsStringSync('''# Hareket ve tuş uygunluğu — 7 Aralık 2026

Üretici: `dart run tools/audit_movement_bindings.dart`.
$scenarios senaryo: 36 spec × 21 tek-talent değişimi × 2 mouse × 3 hareket düzeni.
Varsayılan Q/E strafe, W/A/D ve E/S/F düzenleri; çakışma, boşta aksiyon ve
otomatik tuşun hareket uygunluğu doğrulanır. Bu tüm talent kombinasyonları veya
canlı el ergonomisi testi değildir. Aşağıdaki örnekler W/A/D, standart mouse,
varsayılan talent seçimidir; spell sırası rotasyon tavsiyesi değildir.

Orta parmak W/2/S/X; yüzük 1/Q/A/Z; işaret E/R/T/D/F/G/C/V/3/4/5 varsayılır.
S yalnız durağan cast için ayrılır. 2/X dahil diğer parmak çakışmaları yalnız
aynı katmandaki tercih sırasını etkiler; uygun normal tuş boşken modifier atlanmaz.
Normal → Shift → Alt → Ctrl sırası uygun tuşlar arasında korunur. Manuel/kilitli
atamalar korunur. Bilinmeyen spell/macro hareketli kabul edilir; ileri hareket
parmağı aynı katmanda daha az tercih edilir, fakat yasaklanmaz. Geçici instant proc/gear istisnaları canlı simüle edilmez.
S durağan kullanım önceliğini korur. Scorch, Penance, Fists of Fury, Demonwrath,
Tranquility (Legion artifact), proc odaklı Pyroblast/Flurry hareketli taraftadır.

| Spec | Kontrol | Durağan örnekler | Hareketli/belirsiz ilk örnekler |
| --- | ---: | --- | --- |
${rows.join('\n')}
''');
  stdout.writeln(
    'PASS: $scenarios movement/talent/mouse scenarios across ${catalogs.length} specs; docs/MOVEMENT_BINDING_AUDIT.tr.md',
  );
}
