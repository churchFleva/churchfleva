import '/onboarding/onboarding_repository.dart';
import '/onboarding/supabase_onboarding_repository.dart';
import 'modules.dart';

/// Reading and changing modules (docs/modules.md). Real sign-ins use the
/// database functions in
/// supabase/migrations/20261122090000_modules_and_church_freedom.sql; the
/// design preview and test accounts use [SampleModulesRepository].
abstract class ModulesRepository {
  /// Follows the onboarding repository: sample data there means sample
  /// data here.
  static ModulesRepository get instance =>
      OnboardingRepository.instance.isSample
          ? SampleModulesRepository.shared
          : SupabaseModulesRepository();

  Future<ChurchModules> church(String churchId);

  Future<ChurchModules> setChurchModule(
      String churchId, String key, bool enabled);

  /// Asks for a module: [key] to unlock or get access to one, or a
  /// [title] (and [details]) for something new.
  Future<void> request(String churchId,
      {String? key, String? title, String? details});

  /// Null when the caller is not an admin of the organisation.
  Future<OrganisationModules?> organisation(String domainId);

  Future<OrganisationModules> setOrganisationModule(
      String domainId, String key, bool enabled, ModulePolicy policy);

  Future<OrganisationModules> setFreedoms(
      String domainId, ChurchFreedoms freedoms);

  Future<void> decide(String requestId, bool approve, {String? reason});
}

class SupabaseModulesRepository implements ModulesRepository {
  final _db = SupabaseOnboardingRepository();

  Map<String, dynamic> _map(Object? r) => (r as Map).cast<String, dynamic>();

  @override
  Future<ChurchModules> church(String churchId) async => ChurchModules.fromJson(
      _map(await _db.rpc('church_features', {'p_church': churchId})));

  @override
  Future<ChurchModules> setChurchModule(
          String churchId, String key, bool enabled) async =>
      ChurchModules.fromJson(_map(await _db.rpc('set_church_feature', {
        'p_church': churchId,
        'p_feature': key,
        'p_enabled': enabled,
      })));

  @override
  Future<void> request(String churchId,
          {String? key, String? title, String? details}) =>
      _db.rpc<dynamic>('request_feature', {
        'p_church': churchId,
        'p_feature': key,
        'p_title': title,
        'p_details': details,
      });

  @override
  Future<OrganisationModules?> organisation(String domainId) async {
    try {
      return OrganisationModules.fromJson(
          _map(await _db.rpc('domain_features', {'p_domain': domainId})));
    } on OnboardingException catch (e) {
      if (e.code == 'not_allowed') return null;
      rethrow;
    }
  }

  @override
  Future<OrganisationModules> setOrganisationModule(String domainId, String key,
          bool enabled, ModulePolicy policy) async =>
      OrganisationModules.fromJson(_map(await _db.rpc('set_domain_feature', {
        'p_domain': domainId,
        'p_feature': key,
        'p_enabled': enabled,
        'p_policy': policy.code,
      })));

  @override
  Future<OrganisationModules> setFreedoms(
          String domainId, ChurchFreedoms f) async =>
      OrganisationModules.fromJson(_map(await _db.rpc('set_church_freedoms', {
        'p_domain': domainId,
        'p': {
          'own_words': f.ownWords,
          'guest_access': f.guestAccess,
          'branding': f.branding,
        },
      })));

  @override
  Future<void> decide(String requestId, bool approve, {String? reason}) =>
      _db.rpc<dynamic>('decide_feature_request', {
        'p_request': requestId,
        'p_approve': approve,
        'p_reason': reason,
      });
}

/// In-memory modules for the design preview: KLPT has locked the Forum, and
/// the test account is both the church's admin and its organisation's.
class SampleModulesRepository implements ModulesRepository {
  SampleModulesRepository._();

  static final shared = SampleModulesRepository._();

  static const _catalogue = [
    ('word_of_day', 'Word of the Day', 'Neno la Siku', 'auto_stories', true),
    ('sermons', 'Sermons', 'Mahubiri', 'menu_book', true),
    ('announcements', 'Announcements', 'Matangazo', 'campaign', true),
    ('events', 'Events', 'Matukio', 'event_available', true),
    ('birthdays', 'Celebrations', 'Sherehe', 'celebration', true),
    ('prayer_requests', 'Prayer requests', 'Maombi', 'self_improvement', true),
    ('social_feed', 'Community feed', 'Jumuiya', 'groups', true),
    ('forum', 'Forum', 'Jukwaa', 'forum', true),
    ('quiz', 'Bible quiz', 'Maswali ya Biblia', 'quiz', true),
    ('giving', 'Giving', 'Sadaka', 'payments', false),
  ];

  final Map<String, bool> _orgEnabled = {
    for (final m in _catalogue) m.$1: m.$5,
  };
  final Map<String, ModulePolicy> _policy = {'forum': ModulePolicy.alwaysOff};
  final Map<String, bool> _church = {};
  final Set<String> _unlocked = {};
  final List<FeatureRequest> _requests = [];
  ChurchFreedoms _freedoms = const ChurchFreedoms();
  int _next = 0;

  /// Back to the starting sample (tests, or a fresh preview).
  void reset() {
    _orgEnabled
      ..clear()
      ..addAll({for (final m in _catalogue) m.$1: m.$5});
    _policy
      ..clear()
      ..['forum'] = ModulePolicy.alwaysOff;
    _church.clear();
    _unlocked.clear();
    _requests.clear();
    _freedoms = const ChurchFreedoms();
  }

  static const _delay = Duration(milliseconds: 250);

  ModuleState _state((String, String, String, String, bool) m, bool forChurch) {
    final policy = _policy[m.$1] ?? ModulePolicy.churchDecides;
    final locked =
        policy != ModulePolicy.churchDecides && !_unlocked.contains(m.$1);
    final enabled = !forChurch
        ? _orgEnabled[m.$1]!
        : locked
            ? policy == ModulePolicy.alwaysOn
            : _church[m.$1] ?? _orgEnabled[m.$1]!;
    return ModuleState(
      key: m.$1,
      nameEn: m.$2,
      nameSw: m.$3,
      descriptionEn: '',
      descriptionSw: '',
      icon: m.$4,
      special: false,
      editions: const ['shared', 'dedicated'],
      available: true,
      enabled: enabled,
      control: !forChurch || locked
          ? ModuleControl.organisation
          : ModuleControl.church,
      policy: policy,
      requested: _requests.any((r) =>
          r.featureKey == m.$1 && r.status == FeatureRequestStatus.pending),
    );
  }

  ChurchModules _churchView() => ChurchModules(
        canManage: true,
        modules: [for (final m in _catalogue) _state(m, true)],
        requests: List.of(_requests.reversed),
      );

  OrganisationModules _orgView() => OrganisationModules(
        freedoms: _freedoms,
        modules: [for (final m in _catalogue) _state(m, false)],
        requests: List.of(_requests.reversed),
      );

  @override
  Future<ChurchModules> church(String churchId) async {
    await Future<void>.delayed(_delay);
    return _churchView();
  }

  @override
  Future<ChurchModules> setChurchModule(
      String churchId, String key, bool enabled) async {
    await Future<void>.delayed(_delay);
    _church[key] = enabled;
    return _churchView();
  }

  @override
  Future<void> request(String churchId,
      {String? key, String? title, String? details}) async {
    await Future<void>.delayed(_delay);
    if (_requests.any((r) =>
        r.status == FeatureRequestStatus.pending &&
        r.featureKey == key &&
        r.title == title)) {
      throw const OnboardingException('already_requested');
    }
    _requests.add(FeatureRequest(
      id: 'r${_next++}',
      featureKey: key,
      kind: key == null
          ? FeatureRequestKind.newModule
          : FeatureRequestKind.unlock,
      status: FeatureRequestStatus.pending,
      atOrganisation: true,
      title: title,
      details: details,
      churchName: 'KLPT Bethelehemu Boko',
    ));
  }

  @override
  Future<OrganisationModules?> organisation(String domainId) async {
    await Future<void>.delayed(_delay);
    return _orgView();
  }

  @override
  Future<OrganisationModules> setOrganisationModule(
      String domainId, String key, bool enabled, ModulePolicy policy) async {
    await Future<void>.delayed(_delay);
    _policy[key] = policy;
    _orgEnabled[key] = switch (policy) {
      ModulePolicy.alwaysOn => true,
      ModulePolicy.alwaysOff => false,
      ModulePolicy.churchDecides => enabled,
    };
    return _orgView();
  }

  @override
  Future<OrganisationModules> setFreedoms(
      String domainId, ChurchFreedoms freedoms) async {
    await Future<void>.delayed(_delay);
    _freedoms = freedoms;
    return _orgView();
  }

  @override
  Future<void> decide(String requestId, bool approve, {String? reason}) async {
    await Future<void>.delayed(_delay);
    final i = _requests.indexWhere((r) => r.id == requestId);
    if (i < 0) return;
    final r = _requests[i];
    if (approve &&
        r.kind == FeatureRequestKind.unlock &&
        r.featureKey != null) {
      _unlocked.add(r.featureKey!);
      _church[r.featureKey!] = true;
    }
    _requests[i] = FeatureRequest(
      id: r.id,
      featureKey: r.featureKey,
      kind: r.kind,
      // Something new is passed on to ChurchFleva, still pending.
      status: approve && r.kind == FeatureRequestKind.newModule
          ? FeatureRequestStatus.pending
          : approve
              ? FeatureRequestStatus.approved
              : FeatureRequestStatus.declined,
      atOrganisation: !(approve && r.kind == FeatureRequestKind.newModule),
      title: r.title,
      details: r.details,
      reason: reason,
      churchName: r.churchName,
    );
  }
}
