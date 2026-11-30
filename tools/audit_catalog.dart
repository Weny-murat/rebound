import 'dart:convert';
import 'dart:io';

import 'package:rebound/model.dart';
import 'package:rebound/legion_catalog.dart';

void main() {
  final data = <String, dynamic>{};
  for (final spec in catalogs.keys) {
    final p = Profile(spec);
    data[spec] = {
      'id': legionSpecs[spec]!['id'],
      'menus': [
        for (final a in p.abilities)
          if (a.isFlyout) a.flyout,
      ],
      'base': p.abilities
          .where((a) => !a.isItem && !a.isFlyout)
          .map((a) => {'id': a.id, 'name': a.name})
          .toList(),
      'talents': [
        for (final row in p.talentRows)
          for (final t in row)
            {
              'id': t.id,
              'name': t.name,
              'grants': [
                for (final a in t.grants) {'id': a.id, 'name': a.name},
              ],
            },
      ],
    };
  }
  File('build/catalog-audit-runtime.json').writeAsStringSync(jsonEncode(data));
}
