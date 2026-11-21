import 'package:flutter/foundation.dart';

import '/onboarding/onboarding_repository.dart';
import '/onboarding/supabase_onboarding_repository.dart';

List<Map<String, dynamic>> _maps(Object? v) => [
      for (final x in (v as List?) ?? const [])
        (x as Map).cast<String, dynamic>()
    ];

/// A level of an organisation: National, Province, Church…
@immutable
class OrgLevel {
  const OrgLevel({
    required this.id,
    required this.number,
    required this.label,
    this.labelSw = '',
    this.isChurchLevel = false,
    this.units = 0,
  });

  final String id;
  final int number;
  final String label;
  final String labelSw;
  final bool isChurchLevel;
  final int units;

  factory OrgLevel.fromJson(Map<String, dynamic> j) => OrgLevel(
        id: j['id'] as String,
        number: (j['num'] as num?)?.toInt() ?? 0,
        label: j['label'] as String? ?? '',
        labelSw: j['label_sw'] as String? ?? '',
        isChurchLevel: j['is_church_level'] == true,
        units: (j['units'] as num?)?.toInt() ?? 0,
      );
}

/// A unit directly below the one being looked at.
@immutable
class OrgChild {
  const OrgChild({
    required this.id,
    required this.name,
    this.isActive = true,
    this.location = '',
    this.churchId,
    this.units = 0,
    this.churches = 0,
  });

  final String id;
  final String name;
  final bool isActive;
  final String location;

  /// Set when it is a church.
  final String? churchId;
  final int units;
  final int churches;

  bool get isChurch => churchId != null;

  factory OrgChild.fromJson(Map<String, dynamic> j) => OrgChild(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        isActive: j['is_active'] != false,
        location: j['location'] as String? ?? '',
        churchId: j['church_id'] as String?,
        units: (j['units'] as num?)?.toInt() ?? 0,
        churches: (j['churches'] as num?)?.toInt() ?? 0,
      );
}

/// The unit being looked at.
@immutable
class OrgUnitInfo {
  const OrgUnitInfo({
    required this.id,
    required this.name,
    this.nameSw = '',
    this.code = '',
    this.location = '',
    this.isActive = true,
    this.parentId,
    this.level = '',
    this.churchId,
    this.canMove = false,
  });

  final String id;
  final String name;
  final String nameSw;
  final String code;
  final String location;
  final bool isActive;
  final String? parentId;
  final String level;
  final String? churchId;
  final bool canMove;

  factory OrgUnitInfo.fromJson(Map<String, dynamic> j) => OrgUnitInfo(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        nameSw: j['name_sw'] as String? ?? '',
        code: j['code'] as String? ?? '',
        location: j['location'] as String? ?? '',
        isActive: j['is_active'] != false,
        parentId: j['parent_id'] as String?,
        level: j['level'] as String? ?? '',
        churchId: j['church_id'] as String?,
        canMove: j['can_move'] == true,
      );
}

/// One step of the tree (`org_structure`).
@immutable
class OrgStructure {
  const OrgStructure({
    required this.domainId,
    this.canRenameLevels = false,
    this.levels = const [],
    this.unit,
    this.path = const [],
    this.childLevel,
    this.children = const [],
  });

  final String domainId;
  final bool canRenameLevels;
  final List<OrgLevel> levels;

  /// None: the top of the organisation.
  final OrgUnitInfo? unit;

  /// From the top down to the unit's parent: (id, name, may open).
  final List<(String, String, bool)> path;

  /// The level of [children]; none at the bottom.
  final OrgLevel? childLevel;
  final List<OrgChild> children;

  factory OrgStructure.fromJson(Map<String, dynamic> j) {
    final u = j['unit'];
    final cl = j['child_level'];
    return OrgStructure(
      domainId: j['domain_id'] as String,
      canRenameLevels: j['can_rename_levels'] == true,
      levels: [for (final l in _maps(j['levels'])) OrgLevel.fromJson(l)],
      unit: u is Map ? OrgUnitInfo.fromJson(u.cast<String, dynamic>()) : null,
      path: [
        for (final p in _maps(j['path']))
          (p['id'] as String, p['name'] as String? ?? '', p['can_open'] == true)
      ],
      childLevel: cl is Map
          ? OrgLevel(
              id: cl['id'] as String,
              number: 0,
              label: cl['label'] as String? ?? '',
              labelSw: cl['label_sw'] as String? ?? '',
              isChurchLevel: cl['is_church_level'] == true)
          : null,
      children: [for (final c in _maps(j['children'])) OrgChild.fromJson(c)],
    );
  }
}

/// An organisation's levels and units (docs/org-structure.md).
abstract class StructureRepository {
  static StructureRepository get instance =>
      OnboardingRepository.instance.isSample
          ? SampleStructureRepository.shared
          : SupabaseStructureRepository();

  /// [unitId] none: the top (the organisation's admins).
  Future<OrgStructure> structure(String domainId, {String? unitId});

  /// Where a unit may move: (id, name, its parent's name).
  Future<List<(String, String, String)>> moveTargets(String unitId);
  Future<void> renameLevel(String levelId, String label, String labelSw);

  /// Adds a unit below [parentId] (no [unitId]) or edits one. Returns its id.
  Future<String> saveUnit(String domainId,
      {String? unitId,
      String? parentId,
      required String name,
      String location = '',
      String code = ''});
  Future<void> moveUnit(String unitId, String parentId);
  Future<void> closeUnit(String unitId);
  Future<void> reopenUnit(String unitId);
}

class SupabaseStructureRepository implements StructureRepository {
  final _db = SupabaseOnboardingRepository();

  @override
  Future<OrgStructure> structure(String domainId, {String? unitId}) async =>
      OrgStructure.fromJson(((await _db.rpc(
                  'org_structure', {'p_domain': domainId, 'p_unit': unitId}))
              as Map)
          .cast<String, dynamic>());

  @override
  Future<List<(String, String, String)>> moveTargets(String unitId) async => [
        for (final t
            in _maps(await _db.rpc('unit_move_targets', {'p_unit': unitId})))
          (
            t['id'] as String,
            t['name'] as String? ?? '',
            t['parent'] as String? ?? ''
          )
      ];

  @override
  Future<void> renameLevel(String levelId, String label, String labelSw) =>
      _db.rpc<dynamic>('rename_level',
          {'p_level': levelId, 'p_label': label, 'p_label_sw': labelSw});

  @override
  Future<String> saveUnit(String domainId,
          {String? unitId,
          String? parentId,
          required String name,
          String location = '',
          String code = ''}) async =>
      await _db.rpc<dynamic>('save_unit', {
        'p_domain': domainId,
        'p': {
          if (unitId != null) 'id': unitId,
          if (parentId != null) 'parent_id': parentId,
          'name': name,
          'location': location,
          'code': code,
        },
      }) as String;

  @override
  Future<void> moveUnit(String unitId, String parentId) =>
      _db.rpc<dynamic>('move_unit', {'p_unit': unitId, 'p_parent': parentId});

  @override
  Future<void> closeUnit(String unitId) =>
      _db.rpc<dynamic>('close_unit', {'p_unit': unitId});

  @override
  Future<void> reopenUnit(String unitId) =>
      _db.rpc<dynamic>('reopen_unit', {'p_unit': unitId});
}

/// Sample KLPT: National, five provinces, churches in Dar es Salaam, Pwani
/// and Morogoro. The viewer runs the organisation.
class SampleStructureRepository implements StructureRepository {
  SampleStructureRepository._() {
    reset();
  }

  static final shared = SampleStructureRepository._();
  static const _delay = Duration(milliseconds: 120);

  // id → (level num, name, parent, church id, active, location)
  final Map<String, (int, String, String?, String?, bool, String)> _units = {};
  final Map<int, (String, String)> _labels = {};
  int _next = 0;

  void reset() {
    _next = 0;
    _labels
      ..clear()
      ..[1] = ('National', 'Taifa')
      ..[2] = ('Province', 'Jimbo')
      ..[3] = ('Church', 'Kanisa');
    _units
      ..clear()
      ..['u-national'] = (1, 'KLPT Tanzania', null, null, true, 'Dar es Salaam')
      ..['u-dar'] = (2, 'Dar es Salaam', 'u-national', null, true, '')
      ..['u-pwani'] = (2, 'Pwani', 'u-national', null, true, '')
      ..['u-morogoro'] = (2, 'Morogoro', 'u-national', null, true, '')
      ..['u-dodoma'] = (2, 'Dodoma', 'u-national', null, true, '')
      ..['u-arusha'] = (2, 'Arusha', 'u-national', null, true, '')
      ..['u-boko'] =
          (3, 'KLPT Bethelehemu Boko', 'u-dar', 'c-boko', true, 'Boko')
      ..['u-kinondoni'] =
          (3, 'KLPT Kinondoni', 'u-dar', 'c-kinondoni', true, 'Kinondoni')
      ..['u-mbezi'] =
          (3, 'KLPT Mbezi Beach', 'u-dar', 'c-mbezi', true, 'Mbezi Beach')
      ..['u-kibaha'] = (3, 'KLPT Kibaha', 'u-pwani', 'c-kibaha', true, 'Kibaha')
      ..['u-morogoro-mjini'] = (
        3,
        'KLPT Morogoro Mjini',
        'u-morogoro',
        'c-morogoro',
        true,
        'Morogoro'
      );
  }

  String _levelId(int n) => 'l-$n';

  OrgChild _child(String id) {
    final u = _units[id]!;
    return OrgChild(
      id: id,
      name: u.$2,
      isActive: u.$5,
      location: u.$6,
      churchId: u.$4,
      units: _units.values.where((x) => x.$3 == id && x.$5).length,
      churches:
          _units.values.where((x) => x.$3 == id && x.$5 && x.$4 != null).length,
    );
  }

  @override
  Future<OrgStructure> structure(String domainId, {String? unitId}) async {
    await Future<void>.delayed(_delay);
    final level = unitId == null ? 0 : _units[unitId]!.$1;
    final below = _labels[level + 1];
    final path = <(String, String, bool)>[];
    var p = unitId == null ? null : _units[unitId]!.$3;
    while (p != null) {
      path.insert(0, (p, _units[p]!.$2, true));
      p = _units[p]!.$3;
    }
    final u = unitId == null ? null : _units[unitId]!;
    return OrgStructure(
      domainId: domainId,
      canRenameLevels: true,
      levels: [
        for (final e in _labels.entries)
          OrgLevel(
            id: _levelId(e.key),
            number: e.key,
            label: e.value.$1,
            labelSw: e.value.$2,
            isChurchLevel: e.key == 3,
            units: _units.values.where((x) => x.$1 == e.key && x.$5).length,
          ),
      ],
      unit: u == null
          ? null
          : OrgUnitInfo(
              id: unitId!,
              name: u.$2,
              location: u.$6,
              isActive: u.$5,
              parentId: u.$3,
              level: _labels[u.$1]!.$1,
              churchId: u.$4,
              canMove: u.$3 != null,
            ),
      path: path,
      childLevel: below == null
          ? null
          : OrgLevel(
              id: _levelId(level + 1),
              number: level + 1,
              label: below.$1,
              labelSw: below.$2,
              isChurchLevel: level + 1 == 3),
      children: [
        for (final e in _units.entries)
          if (e.value.$3 == unitId) _child(e.key),
      ]..sort((a, b) => a.isActive == b.isActive
          ? a.name.compareTo(b.name)
          : (a.isActive ? -1 : 1)),
    );
  }

  @override
  Future<List<(String, String, String)>> moveTargets(String unitId) async {
    await Future<void>.delayed(_delay);
    final u = _units[unitId]!;
    return [
      for (final e in _units.entries)
        if (e.value.$1 == u.$1 - 1 && e.value.$5 && e.key != u.$3)
          (e.key, e.value.$2, e.value.$3 == null ? '' : _units[e.value.$3]!.$2)
    ]..sort((a, b) => a.$2.compareTo(b.$2));
  }

  @override
  Future<void> renameLevel(String levelId, String label, String labelSw) async {
    await Future<void>.delayed(_delay);
    _labels[int.parse(levelId.substring(2))] = (label, labelSw);
  }

  @override
  Future<String> saveUnit(String domainId,
      {String? unitId,
      String? parentId,
      required String name,
      String location = '',
      String code = ''}) async {
    await Future<void>.delayed(_delay);
    if (name.trim().isEmpty) throw const OnboardingException('name_required');
    if (unitId != null) {
      final u = _units[unitId]!;
      _units[unitId] = (u.$1, name, u.$3, u.$4, u.$5, location);
      return unitId;
    }
    final level = parentId == null ? 1 : _units[parentId]!.$1 + 1;
    if (level == 3) throw const OnboardingException('church_level');
    final id = 'u-new${_next++}';
    _units[id] = (level, name, parentId, null, true, location);
    return id;
  }

  @override
  Future<void> moveUnit(String unitId, String parentId) async {
    await Future<void>.delayed(_delay);
    final u = _units[unitId]!;
    _units[unitId] = (u.$1, u.$2, parentId, u.$4, u.$5, u.$6);
  }

  @override
  Future<void> closeUnit(String unitId) async {
    await Future<void>.delayed(_delay);
    final u = _units[unitId]!;
    if (u.$4 != null) throw const OnboardingException('is_church');
    if (_units.values.any((x) => x.$3 == unitId && x.$5))
      throw const OnboardingException('has_units');
    _units[unitId] = (u.$1, u.$2, u.$3, u.$4, false, u.$6);
  }

  @override
  Future<void> reopenUnit(String unitId) async {
    await Future<void>.delayed(_delay);
    final u = _units[unitId]!;
    _units[unitId] = (u.$1, u.$2, u.$3, u.$4, true, u.$6);
  }
}
