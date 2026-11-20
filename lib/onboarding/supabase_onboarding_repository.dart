import 'dart:async';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';
import 'onboarding_repository.dart';

/// The onboarding backend on Supabase. Every call is a database function
/// (supabase/migrations/20261119090000_onboarding_backend.sql) that checks
/// who is calling, so the screens never write tables directly.
class SupabaseOnboardingRepository implements OnboardingRepository {
  SupabaseOnboardingRepository({SupabaseClient? client}) : _client = client;

  final SupabaseClient? _client;
  SupabaseClient get _db => _client ?? Supabase.instance.client;

  static const _photoBucket = 'profiles';
  static const _timeout = Duration(seconds: 20);

  @override
  bool get isSample => false;

  /// Calls a database function, turning failures into
  /// [OnboardingException] codes. Shared with other backends (modules).
  Future<T> rpc<T>(String fn, [Map<String, dynamic>? params]) =>
      _rpc<T>(fn, params);

  Future<T> _rpc<T>(String fn, [Map<String, dynamic>? params]) async {
    try {
      final result = await _db.rpc(fn, params: params).timeout(_timeout);
      return result as T;
    } on PostgrestException catch (e) {
      throw OnboardingException(_codeOf(e), e);
    } on TimeoutException catch (e) {
      throw OnboardingException('network', e);
    } on AuthException catch (e) {
      throw OnboardingException('not_signed_in', e);
    } catch (e) {
      if (e is OnboardingException) rethrow;
      final text = e.toString().toLowerCase();
      throw OnboardingException(
        text.contains('socket') ||
                text.contains('network') ||
                text.contains('failed host lookup') ||
                text.contains('clientexception')
            ? 'network'
            : 'unknown',
        e,
      );
    }
  }

  /// The functions raise short codes (e.g. `rate_limited`) as the message.
  static String _codeOf(PostgrestException e) {
    final m = e.message.trim();
    return RegExp(r'^[a-z_]+$').hasMatch(m) ? m : 'server';
  }

  // ── Reading ────────────────────────────────────────────────────────────

  @override
  Future<List<Domain>> domains({bool guestOnly = false}) async {
    final rows =
        await _rpc<List<dynamic>>('list_domains', {'p_guest_only': guestOnly});
    return [for (final r in rows) _domain(r as Map<String, dynamic>)];
  }

  @override
  Future<List<OrgUnit>> filterUnits(String domainId) async {
    final rows =
        await _rpc<List<dynamic>>('list_filter_units', {'p_domain': domainId});
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        OrgUnit(
          id: r['id'] as String,
          domainId: r['domain_id'] as String,
          name: r['name'] as String,
        ),
    ];
  }

  @override
  Future<List<Church>> searchChurches({
    String? domainId,
    String query = '',
    String? unitId,
    double? nearLatitude,
    double? nearLongitude,
    double? radiusKm,
    bool guestOnly = false,
  }) async {
    final rows = await _rpc<List<dynamic>>('search_churches', {
      'p_domain': domainId,
      'p_query': query.trim(),
      'p_unit': unitId,
      'p_lat': nearLatitude,
      'p_lng': nearLongitude,
      'p_radius_km': radiusKm,
      'p_guest_only': guestOnly,
    });
    return [for (final r in rows) churchFromJson(r as Map<String, dynamic>)];
  }

  @override
  Future<Church?> churchById(String id) async {
    final row =
        await _rpc<Map<String, dynamic>?>('get_church', {'p_church': id});
    return row == null ? null : churchFromJson(row);
  }

  @override
  Future<Church?> churchByCode(String code) async {
    if (code.trim().isEmpty) return null;
    final row = await _rpc<Map<String, dynamic>?>(
        'get_church', {'p_code': code.trim()});
    return row == null ? null : churchFromJson(row);
  }

  @override
  Future<ChurchSetupSuggestions> setupSuggestions(String? domainId) async {
    if (domainId == null) return const ChurchSetupSuggestions();
    final r = await _rpc<Map<String, dynamic>>(
        'setup_suggestions', {'p_domain': domainId});
    return ChurchSetupSuggestions(
      departments: _strings(r['departments']),
      groups: _strings(r['groups']),
    );
  }

  @override
  Future<List<ChurchOption>> churchFamilies(String churchId) async {
    final rows =
        await _rpc<List<dynamic>>('church_families', {'p_church': churchId});
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        ChurchOption(r['id'] as String, r['name'] as String),
    ];
  }

  @override
  Future<OnboardingState?> myState() async {
    if (_db.auth.currentSession == null) return null;
    final s = await _rpc<Map<String, dynamic>?>('my_onboarding_state');
    if (s == null) return null;
    final person = s['person'] as Map<String, dynamic>?;
    final membership = s['membership'] as Map<String, dynamic>?;
    final link = s['link'] as Map<String, dynamic>?;
    final request = s['church_request'] as Map<String, dynamic>?;
    final memberChurch = membership?['church'] as Map<String, dynamic>?;
    final requestChurch = request?['church'] as Map<String, dynamic>?;

    return OnboardingState(
      personId: person?['id'] as String?,
      profile: person == null ? null : _profileFromJson(person),
      profileComplete: person?['profile_complete'] == true,
      avatarUrl: person?['avatar_url'] as String?,
      church: memberChurch == null ? null : churchFromJson(memberChurch),
      membershipStatus: switch (membership?['status']) {
        'verified' => RequestStatus.approved,
        'declined' => RequestStatus.declined,
        null => null,
        _ => RequestStatus.pending,
      },
      isChurchAdmin: membership?['is_admin'] == true,
      isStaff: s['staff'] == true,
      declineReason: membership?['decline_reason'] as String?,
      claim: link == null
          ? null
          : RecordCandidate(
              recordId: link['record_id'] as String,
              maskedName: (link['masked_name'] as String?)?.trim() ?? '',
              churchId: link['church_id'] as String? ?? '',
              churchName: link['church_name'] as String? ?? '',
              addedBy: '',
              check: ClaimCheck.none,
            ),
      linkStatus: switch (link?['status']) {
        'approved' => RequestStatus.approved,
        'rejected' => RequestStatus.declined,
        null => null,
        _ => RequestStatus.pending,
      },
      linkReason: link?['reason'] as String?,
      claimantProfile: link?['claimant_profile'] is Map<String, dynamic> &&
              (link!['claimant_profile'] as Map).isNotEmpty
          ? _profileFromJson(link['claimant_profile'] as Map<String, dynamic>)
          : null,
      submittedChurch:
          requestChurch == null ? null : churchFromJson(requestChurch),
      churchStatus: switch (request?['status']) {
        'approved' => RequestStatus.approved,
        'rejected' => RequestStatus.declined,
        null => null,
        _ => RequestStatus.pending,
      },
      churchReason: request?['reason'] as String?,
    );
  }

  // ── Record check and linking ───────────────────────────────────────────

  @override
  Future<List<RecordCandidate>> findRecordCandidates(
      BasicProfile profile) async {
    final rows = await _rpc<List<dynamic>>('find_record_candidates', {
      'p_first': profile.firstName,
      'p_middle': profile.middleName,
      'p_surname': profile.surname,
    });
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        RecordCandidate(
          recordId: r['record_id'] as String,
          maskedName: r['masked_name'] as String,
          churchId: r['church_id'] as String? ?? '',
          churchName: r['church_name'] as String? ?? '',
          addedBy: switch (r['added_by']) {
            'guardian' => 'Added by a parent',
            _ => 'Registered by the church',
          },
          check: switch (r['check']) {
            'date_of_birth' => ClaimCheck.dateOfBirth,
            'phone_last4' => ClaimCheck.phoneLast4,
            _ => ClaimCheck.none,
          },
          isChildRecord: r['is_child'] == true,
        ),
    ];
  }

  @override
  Future<ClaimOutcome> claimRecord(
    RecordCandidate candidate, {
    required BasicProfile profile,
    DateTime? dateOfBirth,
    String? phoneLast4,
  }) async {
    final outcome = await _rpc<String>('claim_record', {
      'p_record': candidate.recordId,
      'p_date_of_birth': dateOfBirth == null ? null : _date(dateOfBirth),
      'p_phone_last4': phoneLast4,
      'p_profile': await _profileJson(profile),
    });
    return switch (outcome) {
      'partial_link' => ClaimOutcome.partialLink,
      'too_many_attempts' => ClaimOutcome.tooManyAttempts,
      _ => ClaimOutcome.wrongAnswer,
    };
  }

  @override
  Future<void> createMyProfile(BasicProfile profile) async {
    await _rpc<dynamic>(
        'create_my_profile', {'p': await _profileJson(profile, upload: true)});
  }

  // ── Church ─────────────────────────────────────────────────────────────

  @override
  Future<void> requestToJoin(Church church) =>
      _rpc<dynamic>('request_to_join', {'p_church': church.id});

  @override
  Future<String> submitChurch(ChurchDraft draft) async {
    final id = await _rpc<String>('submit_church', {
      'p': {
        'is_senior_pastor': draft.isSeniorPastor,
        'name': draft.name.trim(),
        'domain_id': draft.newOrganisation == null ? draft.domainId : null,
        'unit_id': draft.newOrganisation == null ? draft.unitId : null,
        if (draft.newOrganisation != null)
          'organisation': {
            'kind': draft.newOrganisation!.code,
            'has_branches': draft.hasBranches,
          },
        'is_branch': draft.isBranch,
        'parent_name': draft.isBranch ? draft.parentName.trim() : null,
        'address': draft.address.trim(),
        'area': draft.area.trim(),
        'city': draft.city.trim(),
        'region': draft.region.trim(),
        'country_code': draft.countryCode,
        'latitude': draft.latitude,
        'longitude': draft.longitude,
        'phone': draft.phone.trim(),
        'email': draft.email.trim(),
        'service_times': draft.serviceTimes,
        'pastor_first_name': draft.pastorFirstName.trim(),
        'pastor_middle_name': draft.pastorMiddleName.trim(),
        'pastor_surname': draft.pastorSurname.trim(),
        'pastor_phone': draft.pastorPhone.trim(),
        'applicant_position': draft.applicantPosition.trim(),
      },
    });
    draft.churchId = id;
    return id;
  }

  @override
  Future<void> saveChurchSetup(ChurchDraft draft) async {
    final id = draft.churchId;
    if (id == null) throw const OnboardingException('church_not_found');
    await _rpc<dynamic>('save_church_setup', {
      'p_church': id,
      'p': {
        'address': draft.address.trim(),
        'area': draft.area.trim(),
        'city': draft.city.trim(),
        'region': draft.region.trim(),
        'country_code': draft.countryCode,
        'latitude': draft.latitude,
        'longitude': draft.longitude,
        'phone': draft.phone.trim(),
        'email': draft.email.trim(),
        'about': draft.about.trim(),
        'service_times': draft.serviceTimes,
        'cells': draft.cells,
        'departments': draft.departments,
        'groups': draft.groups,
      },
    });
  }

  // ── Mapping ────────────────────────────────────────────────────────────

  static Domain _domain(Map<String, dynamic> r) => Domain(
        id: r['id'] as String,
        slug: r['slug'] as String?,
        kind: OrganisationKind.fromCode(r['kind'] as String?),
        hasFilterLevel: r['has_filter_level'] != false,
        terms: (r['terms'] as Map?)?.cast<String, dynamic>(),
        name: r['name'] as String,
        shortName: r['short_name'] as String,
        description: r['description'] as String? ?? '',
        filterLevelLabel: r['filter_level_label'] as String,
        filterLevelLabelSw: r['filter_level_label_sw'] as String,
        churchLevelLabel: r['church_level_label'] as String,
        churchLevelLabelSw: r['church_level_label_sw'] as String,
        allowGuest: r['allow_guest'] == true,
        usesParentChurch: r['uses_parent_church'] == true,
        parentChurchLabel: r['parent_church_label'] as String,
        parentChurchLabelSw: r['parent_church_label_sw'] as String,
        branchLabel: r['branch_label'] as String,
        branchLabelSw: r['branch_label_sw'] as String,
      );

  static Church churchFromJson(Map<String, dynamic> r) {
    final lat = (r['latitude'] as num?)?.toDouble();
    final lng = (r['longitude'] as num?)?.toDouble();
    List<ChurchOption> options(Object? raw) => [
          for (final o in (raw as List?) ?? const [])
            ChurchOption((o as Map)['id'] as String, o['name'] as String),
        ];
    return Church(
      id: r['id'] as String,
      domainId: r['domain_id'] as String,
      unitId: r['unit_id'] as String? ?? '',
      unitName: r['unit_name'] as String? ?? '',
      name: r['name'] as String,
      code: r['code'] as String? ?? '',
      city: r['city'] as String? ?? '',
      address: r['address'] as String? ?? '',
      latitude: lat ?? 0,
      longitude: lng ?? 0,
      hasLocation: lat != null && lng != null,
      countryCode: r['country_code'] as String? ?? 'TZ',
      seniorPastor: r['senior_pastor'] as String? ?? '',
      memberCount: (r['member_count'] as num?)?.toInt() ?? 0,
      serviceTimes: _strings(r['service_times']),
      parentName: r['parent_name'] as String?,
      phone: r['phone'] as String?,
      photoUrl: r['photo_url'] as String?,
      organisationKind: OrganisationKind.fromCode(r['domain_kind'] as String?),
      organisationShortName: r['domain_short_name'] as String? ?? '',
      terms: (r['terms'] as Map?)?.cast<String, dynamic>(),
      modules: (r['modules'] as Map?)
          ?.map((k, v) => MapEntry(k as String, v == true)),
      isVerified: r['is_verified'] == true,
      allowGuest: r['allow_guest'] == true,
      cells: options(r['cells']),
      groups: options(r['groups']),
      departments: options(r['departments']),
    );
  }

  static BasicProfile _profileFromJson(Map<String, dynamic> p) {
    final dob = DateTime.tryParse(p['date_of_birth'] as String? ?? '');
    return BasicProfile(
      firstName: p['first_name'] as String? ?? '',
      middleName: p['middle_name'] as String? ?? '',
      surname: p['surname'] as String? ?? '',
      gender: p['gender'] == 'female' ? Gender.female : Gender.male,
      dateOfBirth: dob,
      dateOfBirthPrivacy:
          PrivacyLevel.fromCode(p['date_of_birth_privacy'] as String?),
      ageGroup:
          AgeGroup.values.where((a) => a.name == p['age_group']).firstOrNull,
    );
  }

  /// The basic profile as the functions take it. With [upload], the photo
  /// is stored first and its URL sent.
  Future<Map<String, dynamic>> _profileJson(BasicProfile p,
      {bool upload = false}) async {
    String? avatarUrl;
    if (upload && p.photoBytes != null && p.photoBytes!.isNotEmpty) {
      avatarUrl = await _uploadPhoto(Uint8List.fromList(p.photoBytes!));
    }
    return {
      'first_name': p.firstName.trim(),
      'middle_name': p.middleName.trim(),
      'surname': p.surname.trim(),
      'gender': p.gender.name,
      'date_of_birth': p.dateOfBirth == null ? null : _date(p.dateOfBirth!),
      'date_of_birth_privacy': p.dateOfBirthPrivacy.code,
      'age_group': p.ageGroup?.name,
      'avatar_url': avatarUrl,
    };
  }

  /// Uploads to `profiles/<login id>/...`; a failed upload is not fatal
  /// (the photo can be added again in Complete profile).
  Future<String?> _uploadPhoto(Uint8List bytes) async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) return null;
    try {
      final path = '$uid/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _db.storage.from(_photoBucket).uploadBinary(
            path,
            bytes,
            fileOptions:
                const FileOptions(upsert: true, contentType: 'image/jpeg'),
          );
      return _db.storage.from(_photoBucket).getPublicUrl(path);
    } catch (_) {
      return null;
    }
  }

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static List<String> _strings(Object? raw) =>
      [for (final s in (raw as List?) ?? const []) s.toString()];
}
