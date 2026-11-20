import 'package:flutter/foundation.dart';

import '/onboarding/models.dart';

/// Someone waiting to join the church, with the dependants they added
/// (decided together, `decide_membership`).
@immutable
class JoinRequest {
  const JoinRequest({
    required this.membershipId,
    required this.personId,
    required this.name,
    required this.contact,
    this.dependants = const [],
  });

  final String membershipId;
  final String personId;
  final String name;
  final String contact;
  final List<String> dependants;

  factory JoinRequest.fromJson(Map<String, dynamic> j) => JoinRequest(
        membershipId: j['membership_id'] as String,
        personId: j['person_id'] as String,
        name: j['name'] as String? ?? '',
        contact: j['contact'] as String? ?? '',
        dependants: [for (final d in (j['dependants'] as List?) ?? const []) '$d'],
      );
}

/// The check a claimant passed, from `check_used`.
ClaimCheck claimCheckFromCode(String? code) => switch (code) {
      'date_of_birth' => ClaimCheck.dateOfBirth,
      'phone_last4' => ClaimCheck.phoneLast4,
      _ => ClaimCheck.none,
    };

/// Someone signed in says a record the church keeps is them (`decide_link`).
@immutable
class RecordClaim {
  const RecordClaim({
    required this.id,
    required this.recordName,
    required this.claimantName,
    required this.claimantContact,
    required this.check,
    this.genderMatches,
    this.verifiedPhone = false,
  });

  final String id;
  final String recordName;

  /// The name they typed when signing up.
  final String claimantName;
  final String claimantContact;

  /// What they proved; [ClaimCheck.none]: nothing could be checked, so call
  /// them first.
  final ClaimCheck check;

  /// Null when unknown.
  final bool? genderMatches;

  /// They signed in with a verified phone that matches the record's.
  final bool verifiedPhone;

  factory RecordClaim.fromJson(Map<String, dynamic> j) => RecordClaim(
        id: j['id'] as String,
        recordName: j['record_name'] as String? ?? '',
        claimantName: j['claimant_name'] as String? ?? '',
        claimantContact: j['claimant_contact'] as String? ?? '',
        check: claimCheckFromCode(j['check_used'] as String?),
        genderMatches: j['gender_matches'] as bool?,
        verifiedPhone: j['verified_phone'] == true,
      );
}

/// A verified member of the church.
@immutable
class ChurchMember {
  const ChurchMember({
    required this.personId,
    required this.name,
    required this.contact,
    this.isAdmin = false,
    this.isMe = false,
    this.hasLogin = true,
  });

  final String personId;
  final String name;
  final String contact;
  final bool isAdmin;
  final bool isMe;

  /// A record the church keeps that nobody signs in with yet. It can't be
  /// made an admin.
  final bool hasLogin;

  ChurchMember copyWith({bool? isAdmin}) => ChurchMember(
        personId: personId,
        name: name,
        contact: contact,
        isAdmin: isAdmin ?? this.isAdmin,
        isMe: isMe,
        hasLogin: hasLogin,
      );

  factory ChurchMember.fromJson(Map<String, dynamic> j) => ChurchMember(
        personId: j['person_id'] as String,
        name: j['name'] as String? ?? '',
        contact: j['contact'] as String? ?? '',
        isAdmin: j['is_admin'] == true,
        isMe: j['is_me'] == true,
        hasLogin: j['has_login'] != false,
      );
}

/// Everything the People screen shows (`church_people`).
@immutable
class ChurchPeople {
  const ChurchPeople({
    this.joining = const [],
    this.claims = const [],
    this.members = const [],
    this.canRemoveLast = false,
  });

  final List<JoinRequest> joining;
  final List<RecordClaim> claims;

  /// Admins first.
  final List<ChurchMember> members;

  /// An organisation admin may remove the church's last admin.
  final bool canRemoveLast;

  /// Requests waiting for a decision.
  int get waiting => joining.length + claims.length;

  factory ChurchPeople.fromJson(Map<String, dynamic> j) {
    List<Map<String, dynamic>> list(String key) => [
          for (final x in (j[key] as List?) ?? const [])
            (x as Map).cast<String, dynamic>()
        ];
    return ChurchPeople(
      joining: [for (final x in list('joining')) JoinRequest.fromJson(x)],
      claims: [for (final x in list('claims')) RecordClaim.fromJson(x)],
      members: [for (final x in list('members')) ChurchMember.fromJson(x)],
      canRemoveLast: j['can_remove_last'] == true,
    );
  }
}
