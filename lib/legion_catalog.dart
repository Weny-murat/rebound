import 'dart:convert';

import 'legion_catalog_data.dart';

/// Version-specific evidence and explicit action rules; loaded entirely offline.
final legionSpecs = (jsonDecode(legionCatalogJson) as Map<String, dynamic>).map(
  (key, value) => MapEntry(key, value as Map<String, dynamic>),
);

final legionActionRules = <String, Map<int, Map<String, dynamic>>>{
  for (final entry in legionSpecs.entries) entry.key: _rules(entry.value),
};

Map<int, Map<String, dynamic>> _rules(Map<String, dynamic> spec) {
  final result = <int, Map<String, dynamic>>{};
  for (final action in spec['abilities'] as List? ?? []) {
    result[action['id'] as int] = action as Map<String, dynamic>;
  }
  for (final row in spec['talents'] as List? ?? []) {
    for (final talent in row as List) {
      for (final action in talent['grants'] as List) {
        result.putIfAbsent(
          action['id'] as int,
          () => action as Map<String, dynamic>,
        );
      }
    }
  }
  return result;
}
