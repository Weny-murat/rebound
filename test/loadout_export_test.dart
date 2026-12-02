import 'package:flutter_test/flutter_test.dart';
import 'package:rebound/model.dart';

void main() {
  test('Set export includes spec, mode name and selected talent spell IDs', () {
    final p = Profile('Warlock · Destruction')..suggest();
    final talent = p.talentRows.first.first;
    p.selectTalent(0, talent.id);
    p.setPveMode('dungeon');
    final text = p.exportLoadout();
    expect(text, startsWith('REBOUND_SET:4:70305\nLAYOUT:FIXED\nSPEC:267\nNAME:4D2B\n'));
    expect(text, contains('TALENT:1:${talent.id}\nBINDINGS\n'));
    expect(text.split('\nBINDINGS\n').last, p.export());
    expect(Profile.fromJson(p.toJson()).exportLoadout(), text);
  });
}
