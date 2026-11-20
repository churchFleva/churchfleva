import 'package:flutter/material.dart';

import '/app/edition.dart';
import '/onboarding/l10n.dart';

/// Optional modules (docs/modules.md). Core parts of the app (sign-in, the
/// profile, membership, church info) are not modules and never switch off.
///
/// Which modules are on comes from the server for the member's church
/// (`fn_church_features`): the organisation's default and policy, then the
/// church's own choice. Screens ask [Modules.isOn] before showing one.
abstract final class Modules {
  static const wordOfDay = 'word_of_day';
  static const sermons = 'sermons';
  static const announcements = 'announcements';
  static const news = 'news';
  static const events = 'events';
  static const schedules = 'schedules';
  static const attendance = 'attendance';
  static const directory = 'directory';
  static const birthdays = 'birthdays';
  static const prayerRequests = 'prayer_requests';
  static const evangelism = 'evangelism';
  static const socialFeed = 'social_feed';
  static const chat = 'chat';
  static const forum = 'forum';
  static const library = 'library';
  static const quiz = 'quiz';
  static const giving = 'giving';

  /// On/off for the member's church. Empty until known (guests, before
  /// joining): then everything shows, as before this existed.
  static Map<String, bool> current = const {};

  /// Unknown modules count as on, so a new module never hides by accident.
  static bool isOn(String key) => current[key] ?? true;

  /// The keys switched off for the member's church.
  static Set<String> get hidden => {
        for (final e in current.entries)
          if (!e.value) e.key
      };
}

/// Who decides whether a module is on for a church.
enum ModuleControl {
  /// The church switches it itself.
  church,

  /// Its organisation set it for every church (always on, or off for all).
  organisation,

  /// A special module the church has no access to: ChurchFleva grants it.
  platform;

  static ModuleControl fromCode(String? code) => switch (code) {
        'organisation' => organisation,
        'platform' => platform,
        _ => church,
      };
}

/// The organisation's rule for one module.
enum ModulePolicy {
  churchDecides('church_decides'),
  alwaysOn('always_on'),
  alwaysOff('always_off');

  const ModulePolicy(this.code);

  final String code;

  static ModulePolicy fromCode(String? code) =>
      values.where((p) => p.code == code).firstOrNull ?? churchDecides;
}

/// One module as a church sees it.
@immutable
class ModuleState {
  const ModuleState({
    required this.key,
    required this.nameEn,
    required this.nameSw,
    required this.descriptionEn,
    required this.descriptionSw,
    required this.icon,
    required this.special,
    required this.editions,
    required this.available,
    required this.enabled,
    required this.control,
    required this.policy,
    this.requested = false,
  });

  final String key;
  final String nameEn;
  final String nameSw;
  final String descriptionEn;
  final String descriptionSw;
  final String icon;

  /// Made for one organisation or church, rather than for everyone.
  final bool special;
  final List<String> editions;
  final bool available;
  final bool enabled;
  final ModuleControl control;
  final ModulePolicy policy;

  /// The church has a request waiting for this module.
  final bool requested;

  String name(BuildContext context) => tr(context, nameEn, nameSw);
  String description(BuildContext context) =>
      tr(context, descriptionEn, descriptionSw);

  /// Offered in this build (shared or dedicated).
  bool get inThisEdition => editions
      .contains(AppEdition.current.isDedicated ? 'dedicated' : 'shared');

  factory ModuleState.fromJson(Map<String, dynamic> j) => ModuleState(
        key: j['key'] as String,
        nameEn: j['name_en'] as String,
        nameSw: j['name_sw'] as String? ?? j['name_en'] as String,
        descriptionEn: j['description_en'] as String? ?? '',
        descriptionSw: j['description_sw'] as String? ?? '',
        icon: j['icon'] as String? ?? 'extension',
        special: j['category'] == 'special',
        editions: [
          for (final e in (j['editions'] as List?) ?? const []) e as String
        ],
        available: j['available'] == true,
        enabled: j['enabled'] == true,
        control: ModuleControl.fromCode(j['controlled_by'] as String?),
        policy: ModulePolicy.fromCode(j['policy'] as String?),
        requested: j['requested'] == true,
      );
}

enum FeatureRequestKind { unlock, access, newModule }

enum FeatureRequestStatus { pending, approved, declined }

/// A church asking for a module: to unlock one its organisation locked,
/// for access to a special one, or for something new.
@immutable
class FeatureRequest {
  const FeatureRequest({
    required this.id,
    required this.kind,
    required this.status,
    required this.atOrganisation,
    this.featureKey,
    this.title,
    this.details,
    this.reason,
    this.churchName,
    this.organisation,
  });

  final String id;
  final String? featureKey;
  final FeatureRequestKind kind;
  final FeatureRequestStatus status;

  /// Waiting for the organisation (true) or for ChurchFleva (false).
  final bool atOrganisation;
  final String? title;
  final String? details;
  final String? reason;
  final String? churchName;

  /// The asking organisation's short name (ChurchFleva's inbox).
  final String? organisation;

  factory FeatureRequest.fromJson(Map<String, dynamic> j) => FeatureRequest(
        id: j['id'] as String,
        featureKey: j['feature_key'] as String?,
        kind: switch (j['kind']) {
          'unlock' => FeatureRequestKind.unlock,
          'access' => FeatureRequestKind.access,
          _ => FeatureRequestKind.newModule,
        },
        status: switch (j['status']) {
          'approved' => FeatureRequestStatus.approved,
          'declined' => FeatureRequestStatus.declined,
          _ => FeatureRequestStatus.pending,
        },
        atOrganisation: j['stage'] == 'domain',
        title: j['title'] as String?,
        details: j['details'] as String?,
        reason: j['reason'] as String?,
        churchName: j['church_name'] as String?,
        organisation: j['domain'] as String?,
      );
}

/// A church's modules and its requests (`church_features`).
@immutable
class ChurchModules {
  const ChurchModules({
    required this.canManage,
    required this.modules,
    required this.requests,
  });

  final bool canManage;
  final List<ModuleState> modules;
  final List<FeatureRequest> requests;

  factory ChurchModules.fromJson(Map<String, dynamic> j) => ChurchModules(
        canManage: j['can_manage'] == true,
        modules: [
          for (final m in (j['features'] as List?) ?? const [])
            ModuleState.fromJson((m as Map).cast<String, dynamic>()),
        ],
        requests: [
          for (final r in (j['requests'] as List?) ?? const [])
            FeatureRequest.fromJson((r as Map).cast<String, dynamic>()),
        ],
      );
}

/// What an organisation's churches may change for themselves.
@immutable
class ChurchFreedoms {
  const ChurchFreedoms({
    this.ownWords = true,
    this.guestAccess = true,
    this.branding = true,
  });

  final bool ownWords;
  final bool guestAccess;
  final bool branding;

  factory ChurchFreedoms.fromJson(Map<String, dynamic>? j) => ChurchFreedoms(
        ownWords: j?['own_words'] != false,
        guestAccess: j?['guest_access'] != false,
        branding: j?['branding'] != false,
      );
}

/// An organisation's defaults and rules, and requests waiting for it
/// (`domain_features`).
@immutable
class OrganisationModules {
  const OrganisationModules({
    required this.freedoms,
    required this.modules,
    required this.requests,
  });

  final ChurchFreedoms freedoms;

  /// [ModuleState.enabled] is the default for churches; [ModuleState.policy]
  /// says who decides.
  final List<ModuleState> modules;
  final List<FeatureRequest> requests;

  factory OrganisationModules.fromJson(Map<String, dynamic> j) =>
      OrganisationModules(
        freedoms: ChurchFreedoms.fromJson(
            (j['freedoms'] as Map?)?.cast<String, dynamic>()),
        modules: [
          for (final m in (j['features'] as List?) ?? const [])
            ModuleState.fromJson({
              ...(m as Map).cast<String, dynamic>(),
              'controlled_by': 'organisation',
            }),
        ],
        requests: [
          for (final r in (j['requests'] as List?) ?? const [])
            FeatureRequest.fromJson((r as Map).cast<String, dynamic>()),
        ],
      );
}

/// Icons for the catalogue's icon names.
IconData moduleIcon(String name) => switch (name) {
      'auto_stories' => Icons.auto_stories_outlined,
      'menu_book' => Icons.menu_book_outlined,
      'campaign' => Icons.campaign_outlined,
      'article' => Icons.article_outlined,
      'event_available' => Icons.event_available_outlined,
      'calendar_month' => Icons.calendar_month_outlined,
      'how_to_reg' => Icons.how_to_reg_outlined,
      'account_tree' => Icons.account_tree_outlined,
      'celebration' => Icons.cake_outlined,
      'self_improvement' => Icons.self_improvement_outlined,
      'volunteer_activism' => Icons.volunteer_activism_outlined,
      'groups' => Icons.groups_outlined,
      'chat' => Icons.chat_bubble_outline_rounded,
      'forum' => Icons.forum_outlined,
      'library_books' => Icons.library_books_outlined,
      'quiz' => Icons.quiz_outlined,
      'payments' => Icons.payments_outlined,
      'music_note' => Icons.music_note_outlined,
      _ => Icons.extension_outlined,
    };
