// Automatic FlutterFlow imports
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/supabase/supabase.dart';
import '/actions/actions.dart' as action_blocks;
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

// Design Constants
const double _kSectionGap = 24.0;
const double _kFieldGap = 16.0;
const double _kItemGap = 12.0;
const double _kBorderRadius = 16.0;
const double _kCardBorderRadius = 16.0;
const double _kButtonBorderRadius = 12.0;
const double _kSmallCardRadius = 12.0;

class ManageRolesAndPermissions extends StatefulWidget {
  const ManageRolesAndPermissions({
    super.key,
    this.width,
    this.height,
    required this.userId,
    this.userPermissions,
    required this.organizationLevelId,
    required this.entityScopeId,
    this.primaryColor,
    this.secondaryColor,
    this.primaryBackgroundColor,
    this.secondaryBackgroundColor,
  });

  final double? width;
  final double? height;
  final String userId;
  final UserPermissionsStruct? userPermissions;
  final int organizationLevelId;
  final int entityScopeId;
  final Color? primaryColor;
  final Color? secondaryColor;
  final Color? primaryBackgroundColor;
  final Color? secondaryBackgroundColor;

  @override
  State<ManageRolesAndPermissions> createState() =>
      _ManageRolesAndPermissionsState();
}

class _ManageRolesAndPermissionsState extends State<ManageRolesAndPermissions>
    with SingleTickerProviderStateMixin {
  final supabase = Supabase.instance.client;

  // Theme colors
  late Color _primaryColor;
  late Color _secondaryColor;
  late Color _primaryBackground;
  late Color _secondaryBackground;
  late Color _borderColor;
  late Color _textPrimary;
  late Color _textSecondary;
  late Color _successColor;
  late Color _warningColor;
  late Color _dangerColor;
  late Color _infoColor;
  late Color _checkboxColor;
  late Color _checkboxSelectedColor;

  // Data
  bool _isLoading = true;
  List<Map<String, dynamic>> _roles = [];
  List<Map<String, dynamic>> _permissions = [];
  List<Map<String, dynamic>> _users = [];
  Map<int, List<Map<String, dynamic>>> _rolePermissions = {};
  Map<String, List<Map<String, dynamic>>> _userRoles = {};
  Map<String, List<int>> _allowedPermissionsByLevel = {};

  // Search controllers
  final TextEditingController _roleSearchController = TextEditingController();
  String _roleSearchQuery = '';
  String _userSearchQuery = '';

  // Bilingual support
  bool _isSwahili = false;

  // Button state management
  bool _isProcessing = false;

  // Collapsible section state
  bool _isManagementSectionExpanded = false;

  @override
  void initState() {
    super.initState();
    _initializeColors();
    _initializeAllowedPermissions();
    _checkLanguage();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllData();
    });
  }

  void _checkLanguage() {
    // Check if context is available for locale
    if (mounted) {
      final locale = FFLocalizations.of(context);
      _isSwahili = locale?.languageCode == 'sw';
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkLanguage();
  }

  // Bilingual text helper
  String _t(String english, String swahili) {
    return _isSwahili ? swahili : english;
  }

  // Permission check helpers
  bool _hasPermission(int permissionId) {
    if (widget.userPermissions?.permissionIds == null) return false;
    return widget.userPermissions!.permissionIds!.contains(permissionId);
  }

  // Permission getters
  bool get canViewRolesAndPermissions => _hasPermission(64);
  bool get canCreateRole => _hasPermission(65);
  bool get canEditRole => _hasPermission(66);
  bool get canDeleteRole => _hasPermission(67);
  bool get canAssignLeader => _hasPermission(61);

  @override
  void dispose() {
    super.dispose();
  }

  void _initializeColors() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    _primaryColor = widget.primaryColor ?? theme.colorScheme.primary;
    _secondaryColor = widget.secondaryColor ?? _primaryColor.withOpacity(0.8);
    _primaryBackground = widget.primaryBackgroundColor ??
        (isDark ? const Color(0xFF121212) : const Color(0xFFF8FAFC));
    _secondaryBackground = widget.secondaryBackgroundColor ??
        (isDark ? const Color(0xFF1E1E1E) : Colors.white);
    _borderColor = isDark ? const Color(0xFF2D3748) : const Color(0xFFE2E8F0);
    _textPrimary = isDark ? Colors.white : const Color(0xFF1A202C);
    _textSecondary = isDark ? const Color(0xFFA0AEC0) : const Color(0xFF718096);
    _successColor = const Color(0xFF66BB6A);
    _warningColor = const Color(0xFFFFA726);
    _dangerColor = const Color(0xFFEF5350);
    _infoColor = const Color(0xFF42A5F5);
    _checkboxColor = _textSecondary.withOpacity(0.5);
    _checkboxSelectedColor = _primaryColor; // Use primary color for checkboxes
  }

  void _initializeAllowedPermissions() {
    // Define allowed permissions for each organization level
    _allowedPermissionsByLevel = {
      'church': [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
        11,
        12,
        13,
        14,
        15,
        16,
        17,
        18,
        19,
        20,
        21,
        22,
        23,
        24,
        25,
        26,
        27,
        28,
        29,
        30,
        31,
        32,
        33,
        34,
        35,
        36,
        37,
        38,
        40,
        41,
        42,
        43,
        44,
        46,
        47,
        48,
        49,
        50,
        51,
        52,
        53,
        54,
        56,
        57,
        58,
        59,
        60,
        61,
        62,
        63,
        64,
        65,
        66,
        67,
        68,
        69,
        70,
        71,
        72,
        76
      ],
      'state': [
        7,
        8,
        9,
        13,
        14,
        15,
        16,
        17,
        18,
        19,
        20,
        21,
        22,
        23,
        24,
        25,
        26,
        27,
        28,
        29,
        30,
        31,
        32,
        33,
        34,
        35,
        36,
        37,
        38,
        41,
        42,
        43,
        44,
        46,
        47,
        48,
        49,
        50,
        51,
        52,
        53,
        54,
        56,
        57,
        58,
        61,
        62,
        63,
        64,
        65,
        66,
        67,
        68,
        69,
        70,
        71,
        77
      ],
      'nation': [
        7,
        8,
        9,
        13,
        14,
        15,
        16,
        17,
        18,
        19,
        20,
        21,
        22,
        23,
        24,
        25,
        26,
        27,
        28,
        29,
        30,
        31,
        32,
        33,
        34,
        35,
        36,
        37,
        38,
        41,
        42,
        43,
        44,
        46,
        47,
        48,
        49,
        50,
        51,
        52,
        53,
        54,
        56,
        57,
        58,
        61,
        62,
        63,
        64,
        65,
        66,
        67,
        68,
        69,
        70,
        71,
        73,
        74,
        75,
        78
      ],
    };
  }

  String get _currentLevel {
    switch (widget.organizationLevelId) {
      case 1:
        return 'church';
      case 2:
        return 'state';
      case 3:
        return 'nation';
      default:
        return 'church';
    }
  }

  String get _currentLevelName {
    switch (widget.organizationLevelId) {
      case 1:
        return _t('church', 'kanisa');
      case 2:
        return _t('state', 'jimbo');
      case 3:
        return _t('nation', 'taifa');
      default:
        return _t('church', 'kanisa');
    }
  }

  List<int> get _allowedPermissions =>
      _allowedPermissionsByLevel[_currentLevel] ?? [];

  bool _isPermissionAllowed(int permissionId) {
    return _allowedPermissions.contains(permissionId);
  }

  // Get default roles to show based on organization level
  List<int> get _defaultRolesToShow {
    switch (widget.organizationLevelId) {
      case 1: // Church - show Church Admin (21) and Church Member (22)
        return [21, 22];
      case 2: // State - show State Admin (20)
        return [20];
      case 3: // Nation - show Nation Admin (19)
        return [19];
      default:
        return [];
    }
  }

  // Get the target role ID for upgrade/downgrade management
  int? get _managementTargetRoleId {
    switch (widget.organizationLevelId) {
      case 1: // Church admin managing church members
        return 22; // Church Member
      case 2: // State admin managing church admins
        return 21; // Church Admin
      case 3: // Nation admin managing state admins
        return 20; // State Admin
      default:
        return null;
    }
  }

  // Get target role name for upgrade
  String get _targetRoleName {
    final targetRole = _roles.firstWhere(
      (role) => role['id'] == _managementTargetRoleId,
      orElse: () => {'name': 'Default Role'},
    );
    return targetRole['name'] ?? 'Default Role';
  }

  // Get management section title based on level
  String get _managementSectionTitle {
    switch (widget.organizationLevelId) {
      case 1:
        return _t('Church Members Management', 'Usimamizi wa Wanakanisa');
      case 2:
        return _t(
            'Church Admins Management', 'Usimamizi wa Waongozi wa Makanisa');
      case 3:
        return _t(
            'State Admins Management', 'Usimamizi wa Waongozi wa Majimbo');
      default:
        return _t('Management', 'Usimamizi');
    }
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait([
        _loadRoles(),
        _loadPermissions(),
        _loadUsers(),
      ]);
      await _loadRolePermissions();
      await _loadUserRoles();
    } catch (e) {
      print('Error loading data: $e');
      _showSnackbar(_t('Failed to load data', 'Imeshindwa kupakua data'),
          isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadRoles() async {
    try {
      final response = await supabase.from('roles').select('''
            *,
            user_roles(count)
          ''').order('name');

      setState(() => _roles = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading roles: $e');
    }
  }

  Future<void> _loadPermissions() async {
    try {
      final response =
          await supabase.from('permission_view').select('*').order('module');

      setState(
          () => _permissions = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading permissions: $e');
    }
  }

  Future<void> _loadUsers() async {
    try {
      String viewName;
      String filterColumn;
      int filterValue;

      switch (widget.organizationLevelId) {
        case 1: // Church
          viewName = 'user_full_view';
          filterColumn = 'current_church_id';
          filterValue = widget.entityScopeId;
          break;
        case 2: // State
          // Need to get users from churches in this state
          final churchesResponse = await supabase
              .from('churches')
              .select('id')
              .eq('state_id', widget.entityScopeId);

          final churchIds = (churchesResponse as List)
              .cast<Map<String, dynamic>>()
              .map((c) => c['id'])
              .toList();

          if (churchIds.isEmpty) {
            setState(() => _users = []);
            return;
          }

          final usersResponse = await supabase
              .from('user_full_view')
              .select('*')
              .inFilter('current_church_id', churchIds);

          setState(() =>
              _users = (usersResponse as List).cast<Map<String, dynamic>>());
          return;
        case 3: // Nation
          // Get all users
          final response = await supabase.from('user_full_view').select('*');
          setState(
              () => _users = (response as List).cast<Map<String, dynamic>>());
          return;
        default:
          return;
      }

      final response = await supabase
          .from(viewName)
          .select('*')
          .eq(filterColumn, filterValue);

      setState(() => _users = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading users: $e');
    }
  }

  Future<void> _loadRolePermissions() async {
    try {
      final response = await supabase
          .from('role_permissions_detailed')
          .select('*')
          .eq('organization_level_id', widget.organizationLevelId)
          .eq('scope_entity_id', widget.entityScopeId);

      final rolePermissionsList =
          (response as List).cast<Map<String, dynamic>>();

      final Map<int, List<Map<String, dynamic>>> grouped = {};
      for (final rp in rolePermissionsList) {
        final roleId = rp['role_id'];
        if (!grouped.containsKey(roleId)) {
          grouped[roleId] = [];
        }
        grouped[roleId]!.add(rp);
      }

      setState(() => _rolePermissions = grouped);
    } catch (e) {
      print('Error loading role permissions: $e');
    }
  }

  Future<void> _loadUserRoles() async {
    try {
      final response = await supabase
          .from('user_roles')
          .select('''
            *,
            roles!inner(*)
          ''')
          .eq('organization_level_id', widget.organizationLevelId)
          .eq('scope_entity_id', widget.entityScopeId);

      final userRolesList = (response as List).cast<Map<String, dynamic>>();

      final Map<String, List<Map<String, dynamic>>> grouped = {};
      for (final ur in userRolesList) {
        final userId = ur['user_id'];
        if (!grouped.containsKey(userId)) {
          grouped[userId] = [];
        }
        grouped[userId]!.add(ur);
      }

      setState(() => _userRoles = grouped);
    } catch (e) {
      print('Error loading user roles: $e');
    }
  }

  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? _dangerColor : _successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildModernCard({
    required Widget child,
    required Color backgroundColor,
    required Color borderColor,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    bool withBorder = true,
    bool withShadow = true,
  }) {
    return Container(
      margin: margin,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(_kCardBorderRadius),
          border: withBorder ? Border.all(color: borderColor) : null,
          boxShadow: withShadow
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child:
            padding != null ? Padding(padding: padding, child: child) : child,
      ),
    );
  }

  // ========== BUILD METHOD ==========
  @override
  Widget build(BuildContext context) {
    if (!canViewRolesAndPermissions) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 64, color: _textSecondary),
            const SizedBox(height: 16),
            Text(
              _t('You do not have permission to view this page',
                  'Huna ruhusa ya kuona ukurasa huu'),
              style: TextStyle(color: _textSecondary),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_t('App Roles & Permissions', 'Majukumu na Ruhusa')),
        elevation: 0,
        backgroundColor: _secondaryBackground,
        foregroundColor: _textPrimary,
      ),
      backgroundColor: _primaryBackground,
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: _primaryColor))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Description Hint - UPDATED: Removed duplicate title
                Container(
                  padding: const EdgeInsets.all(16),
                  color: _secondaryBackground,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        _t('This is where you decide who can do what/see what in the app at ${_currentLevelName} level',
                            'Hapa ndipo unachagua nani anaweza kufanya nini/kuona nini kwenye programu katika kiwango cha ${_currentLevelName}'),
                        style: TextStyle(
                          fontSize: 14,
                          color: _textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Special Upgrade/Downgrade Section - Now Collapsible
                if (_managementTargetRoleId != null)
                  _buildCollapsibleManagementSection(),

                // Search Section
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _roleSearchController,
                    onChanged: (value) =>
                        setState(() => _roleSearchQuery = value),
                    decoration: InputDecoration(
                      hintText: _t('Search roles...', 'Tafuta majukumu...'),
                      hintStyle: TextStyle(color: _textSecondary),
                      prefixIcon: Icon(Icons.search, color: _textSecondary),
                      filled: true,
                      fillColor: _secondaryBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(_kBorderRadius),
                        borderSide: BorderSide(color: _borderColor),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),

                // Roles List Header with count - UPDATED
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _t('Available Roles', 'Majukumu Yanayopatikana'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _textSecondary,
                        ),
                      ),
                      Text(
                        '${_getFilteredRoles().length} ${_t('roles', 'majukumu')}',
                        style: TextStyle(
                          fontSize: 14,
                          color: _textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Roles List - UPDATED: Only roles list scrolls
                Expanded(
                  child: _buildRolesList(),
                ),
              ],
            ),
      floatingActionButton: canCreateRole
          ? FloatingActionButton(
              onPressed: _showCreateRoleConfirmation,
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
              child: Icon(Icons.add),
            )
          : null,
    );
  }

  // Helper method to get filtered roles
  List<Map<String, dynamic>> _getFilteredRoles() {
    // Filter roles: show only default roles for current level + custom roles
    final filteredRoles = _roles.where((role) {
      if (_defaultRolesToShow.contains(role['id'])) return true;
      if (role['is_default'] != true && role['is_upgrade'] != true) return true;
      return false;
    }).toList();

    return _roleSearchQuery.isEmpty
        ? filteredRoles
        : filteredRoles.where((role) {
            final name = role['name']?.toLowerCase() ?? '';
            return name.contains(_roleSearchQuery.toLowerCase());
          }).toList();
  }

  Widget _buildCollapsibleManagementSection() {
    // Check if upgraded role exists
    final hasUpgradedRole = _roles.any((role) =>
        role['is_upgrade'] == true &&
        _rolePermissions[role['id']]?.firstOrNull != null);

    String explanation;
    String actionText;

    switch (widget.organizationLevelId) {
      case 1:
        explanation = _t(
            'If you want church members to have more access to the app than they currently have, upgrade here. This will affect all church members in your church.',
            'Ikiwa unataka wanakanisa wawe na upatikanaji zaidi wa programu kuliko walivyo nayo sasa, boresha hapa. Hii itaathiri wanakanisa wote katika kanisa lako.');
        actionText = _t('Upgrade Church Members', 'Boresha Wanakanisa');
        break;
      case 2:
        explanation = _t(
            'If you want church admins to have more access to the app than they currently have, upgrade here. This will affect all church admins in your state.',
            'Ikiwa unataka waongozi wa makanisa wawe na upatikanaji zaidi wa programu kuliko walivyo nayo sasa, boresha hapa. Hii itaathiri waongozi wote wa makanisa katika jimbo lako.');
        actionText =
            _t('Upgrade Church Admins', 'Boresha Waongozi wa Makanisa');
        break;
      case 3:
        explanation = _t(
            'If you want state admins to have more access to the app than they currently have, upgrade here. This will affect all state admins nationwide.',
            'Ikiwa unataka waongozi wa majimbo wawe na upatikanaji zaidi wa programu kuliko walivyo nayo sasa, boresha hapa. Hii itaathiri waongozi wote wa majimbo nchini kote.');
        actionText = _t('Upgrade State Admins', 'Boresha Waongozi wa Majimbo');
        break;
      default:
        explanation = '';
        actionText = '';
    }

    return Container(
      margin: const EdgeInsets.all(16),
      child: _buildModernCard(
        backgroundColor: _secondaryBackground,
        borderColor: _borderColor,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            // Collapsible header
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              leading: Icon(
                hasUpgradedRole ? Icons.upgrade : Icons.people,
                color: hasUpgradedRole ? _successColor : _primaryColor,
              ),
              title: Text(
                _managementSectionTitle,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
              subtitle: Text(
                hasUpgradedRole
                    ? _t('Upgraded - Tap to manage',
                        'Imeboreshwa - Gusa kusimamia')
                    : _t('Tap to expand and manage',
                        'Gusa kupanua na kusimamia'),
                style: TextStyle(
                  fontSize: 12,
                  color: _textSecondary,
                ),
              ),
              trailing: Icon(
                _isManagementSectionExpanded
                    ? Icons.expand_less
                    : Icons.expand_more,
                color: _textSecondary,
              ),
              onTap: () {
                setState(() {
                  _isManagementSectionExpanded = !_isManagementSectionExpanded;
                });
              },
            ),

            // Collapsible content
            if (_isManagementSectionExpanded)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: _borderColor),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      explanation,
                      style: TextStyle(
                        fontSize: 14,
                        color: _textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (!hasUpgradedRole) ...[
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () =>
                              _showExistingPermissionsDialogForUpgrade(),
                          child: Text(
                            _t('View Current Permissions',
                                'Tazama Ruhusa za Sasa'),
                            style: TextStyle(color: _primaryColor),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: _primaryColor),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(_kButtonBorderRadius),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _showUpgradeDialog(),
                          icon: Icon(Icons.upgrade, size: 16),
                          label: Text(actionText),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(_kButtonBorderRadius),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                    if (hasUpgradedRole)
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _successColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _successColor.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle,
                                    color: _successColor, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _t('${_targetRoleName} Upgraded',
                                        '${_targetRoleName} Imeboreshwa'),
                                    style: TextStyle(
                                      color: _successColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => _showDowngradeDialog(),
                              icon: Icon(Icons.download, size: 16),
                              label: Text(_t('Downgrade ${_targetRoleName}',
                                  'Rudisha ${_targetRoleName}')),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: _dangerColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      _kButtonBorderRadius),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRolesList() {
    final searchedRoles = _getFilteredRoles();

    if (searchedRoles.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.workspace_premium_outlined,
                size: 64, color: _textSecondary),
            const SizedBox(height: 16),
            Text(
              _t('No roles found', 'Hakuna majukumu yaliyopatikana'),
              style: TextStyle(color: _textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: searchedRoles.length,
      itemBuilder: (context, index) {
        final role = searchedRoles[index];
        final rolePerms = _rolePermissions[role['id']]?.firstOrNull;
        final userCount = role['user_roles']?[0]?['count'] ?? 0;
        final permissionIds =
            (rolePerms?['permissions_id'] as List<dynamic>?)?.cast<int>() ?? [];
        final permissionCount = permissionIds.length;
        final isDefault = role['is_default'] == true;
        final isUpgrade = role['is_upgrade'] == true;
        final isChurchMember = role['id'] == 22; // Church Member role ID

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: _buildModernCard(
            backgroundColor: _secondaryBackground,
            borderColor: _borderColor,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Role Icon
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isDefault
                            ? Icons.shield
                            : isUpgrade
                                ? Icons.upgrade
                                : Icons.workspace_premium,
                        size: 20,
                        color: _primaryColor,
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Role Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                role['name'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (isDefault) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    _t('Default', 'Msingi'),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: _primaryColor,
                                    ),
                                  ),
                                ),
                              ],
                              if (isUpgrade) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _successColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    _t('Upgraded', 'Imeboreshwa'),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: _successColor,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_t('Permissions', 'Ruhusa')}: $permissionCount | ${_t('Users', 'Watumiaji')}: $userCount',
                            style: TextStyle(
                              fontSize: 13,
                              color: _textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Action Buttons
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _showRoleDetails(role, rolePerms),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: _primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(_kButtonBorderRadius),
                          ),
                        ),
                        child: Text(
                          _t('View', 'Tazama'),
                          style: TextStyle(color: _primaryColor),
                        ),
                      ),
                    ),
                    if (canEditRole && !isDefault && !isUpgrade) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _showEditRoleDialog(role, rolePerms),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(_kButtonBorderRadius),
                            ),
                          ),
                          child: Text(_t('Edit', 'Hariri')),
                        ),
                      ),
                    ],
                    // UPDATED: Show assign button for default roles except Church Member (ID 22)
                    if (canAssignLeader && !isChurchMember) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _showAssignUsersDialog(role),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: _successColor),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(_kButtonBorderRadius),
                            ),
                          ),
                          child: Text(
                            _t('Assign Users', 'Toa Watumiaji'),
                            style: TextStyle(color: _successColor),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRoleDetails(
      Map<String, dynamic> role, Map<String, dynamic>? rolePermissions) {
    final permissionIds =
        (rolePermissions?['permissions_id'] as List<dynamic>?)?.cast<int>() ??
            [];
    final usersWithRole = _users
        .where((user) {
          final userRoles = _userRoles[user['id']] ?? [];
          return userRoles.any((userRole) => userRole['role_id'] == role['id']);
        })
        .toList()
        .cast<Map<String, dynamic>>();

    int _currentTabIndex = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: _primaryColor.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                role['is_default'] == true
                                    ? Icons.shield
                                    : role['is_upgrade'] == true
                                        ? Icons.upgrade
                                        : Icons.workspace_premium,
                                size: 24,
                                color: _primaryColor,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    role['name'],
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: _textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_t('Permissions', 'Ruhusa')}: ${permissionIds.length} | ${_t('Users', 'Watumiaji')}: ${usersWithRole.length}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: _textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Tabs
                  Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: _borderColor),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () =>
                                setState(() => _currentTabIndex = 0),
                            style: TextButton.styleFrom(
                              foregroundColor: _currentTabIndex == 0
                                  ? _primaryColor
                                  : _textSecondary,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Text(
                              _t('Permissions', 'Ruhusa'),
                              style: TextStyle(
                                fontWeight: _currentTabIndex == 0
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 24,
                          color: _borderColor,
                        ),
                        Expanded(
                          child: TextButton(
                            onPressed: () =>
                                setState(() => _currentTabIndex = 1),
                            style: TextButton.styleFrom(
                              foregroundColor: _currentTabIndex == 1
                                  ? _primaryColor
                                  : _textSecondary,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Text(
                              _t('Users', 'Watumiaji'),
                              style: TextStyle(
                                fontWeight: _currentTabIndex == 1
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Tab Content
                  Expanded(
                    child: _currentTabIndex == 0
                        ? _buildPermissionsTabContent(permissionIds)
                        : _buildUsersTabContent(usersWithRole, role['id']),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPermissionsTabContent(List<int> permissionIds) {
    final filteredPermissions = _permissions.where((module) {
      final modulePermissionIds =
          (module['permission_ids'] as List<dynamic>?)?.cast<int>() ?? [];
      return modulePermissionIds
          .any((id) => permissionIds.contains(id) && _isPermissionAllowed(id));
    }).toList();

    if (filteredPermissions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 64, color: _textSecondary),
            const SizedBox(height: 16),
            Text(
              _t('No permissions assigned', 'Hakuna ruhusa zilizotolewa'),
              style: TextStyle(color: _textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: filteredPermissions.length,
      itemBuilder: (context, index) {
        final module = filteredPermissions[index];
        final modulePermissionIds =
            (module['permission_ids'] as List<dynamic>?)?.cast<int>() ?? [];
        final modulePermissionActions =
            (module['permission_actions'] as List<dynamic>?)?.cast<String>() ??
                [];

        final allowedActions = modulePermissionActions
            .asMap()
            .entries
            .where((entry) =>
                permissionIds.contains(modulePermissionIds[entry.key]) &&
                _isPermissionAllowed(modulePermissionIds[entry.key]))
            .map((entry) => entry.value)
            .toList();

        if (allowedActions.isEmpty) return const SizedBox();

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _primaryBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_getModuleIcon(module['module']),
                      size: 20, color: _primaryColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      module['module'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${allowedActions.length}',
                    style: TextStyle(
                      fontSize: 14,
                      color: _textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Column(
                children: allowedActions.map((action) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle,
                            size: 16, color: _successColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            action,
                            style: TextStyle(
                              fontSize: 14,
                              color: _textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUsersTabContent(
      List<Map<String, dynamic>> usersWithRole, int roleId) {
    if (usersWithRole.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: _textSecondary),
            const SizedBox(height: 16),
            Text(
              _t('No users assigned', 'Hakuna watumiaji waliotolewa'),
              style: TextStyle(color: _textSecondary),
            ),
            const SizedBox(height: 16),
            // UPDATED: Only show assign button if not Church Member role
            if (canAssignLeader && roleId != 22)
              SizedBox(
                width: 200,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    final role = _roles.firstWhere((r) => r['id'] == roleId);
                    _showAssignUsersDialog(role);
                  },
                  icon: Icon(Icons.person_add, size: 16),
                  label: Text(_t('Assign Users', 'Toa Watumiaji')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Add User Button - UPDATED: Only show if not Church Member role
        if (canAssignLeader && roleId != 22)
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  final role = _roles.firstWhere((r) => r['id'] == roleId);
                  _showAssignUsersDialog(role);
                },
                icon: Icon(Icons.person_add, size: 16),
                label: Text(_t('Add More Users', 'Ongeza Watumiaji Zaidi')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(_kButtonBorderRadius),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

        // Users List
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: usersWithRole.length,
            itemBuilder: (context, index) {
              final user = usersWithRole[index];
              final fullName = '${user['first_name']} ${user['last_name']}';

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _primaryColor.withOpacity(0.1),
                        image: user['profile_image'] != null
                            ? DecorationImage(
                                image: NetworkImage(user['profile_image']),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: user['profile_image'] == null
                          ? Icon(Icons.person, color: _primaryColor)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fullName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _textPrimary,
                            ),
                          ),
                          if (user['phone_number'] != null &&
                              user['phone_number'].toString().isNotEmpty)
                            Text(
                              user['phone_number'].toString(),
                              style: TextStyle(
                                fontSize: 12,
                                color: _textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    // UPDATED: Only show remove button if not Church Member role
                    if (canAssignLeader && roleId != 22)
                      IconButton(
                        icon: Icon(Icons.remove_circle, color: _dangerColor),
                        onPressed: () =>
                            _removeUserFromRole(user['id'], roleId),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ========== DIALOG METHODS ==========
  void _showCreateRoleConfirmation() {
    final nameController = TextEditingController();
    final Set<int> selectedPermissions = {};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('Create New Role', 'Unda Jukumu Jipya'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _t('Examples: Preacher, Department Leader, Media Department',
                              'Mifano: Mhubiri, Kiongozi wa Idara, Idara ya Media'),
                          style: TextStyle(
                            fontSize: 14,
                            color: _textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: _t('Role Name', 'Jina la Jukumu'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: _secondaryColor, width: 2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('Select Permissions', 'Chagua Ruhusa'),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _t('Click modules to select permissions',
                              'Bonyeza moduli kuchagua ruhusa'),
                          style: TextStyle(
                            fontSize: 12,
                            color: _textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _buildPermissionSelectionDialog(
                      selectedPermissions,
                      onPermissionToggled: (permissionId, isSelected) {
                        setState(() {
                          if (isSelected) {
                            selectedPermissions.add(permissionId);
                          } else {
                            selectedPermissions.remove(permissionId);
                          }
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: _borderColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(
                              _t('Cancel', 'Ghairi'),
                              style: TextStyle(color: _textPrimary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              if (_isProcessing) return;

                              if (nameController.text.isEmpty) {
                                _showSnackbar(
                                    _t('Role name is required',
                                        'Jina la jukumu linahitajika'),
                                    isError: true);
                                return;
                              }

                              if (selectedPermissions.isEmpty) {
                                _showSnackbar(
                                    _t('Please select at least one permission',
                                        'Tafadhali chagua angalau ruhusa moja'),
                                    isError: true);
                                return;
                              }

                              setState(() => _isProcessing = true);
                              try {
                                await _showCreateRoleConfirmationDialog(
                                    nameController.text, selectedPermissions);
                              } finally {
                                setState(() => _isProcessing = false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(_t('Continue', 'Endelea')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showCreateRoleConfirmationDialog(
      String roleName, Set<int> selectedPermissions) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: _secondaryBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(Icons.check_circle, size: 48, color: _successColor),
                      const SizedBox(height: 16),
                      Text(
                        _t('Confirm Role Creation',
                            'Thibitisha Uundaji wa Jukumu'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _t('You are about to create role "$roleName" with the following permissions:',
                            'Unakaribia kuunda jukumu "$roleName" na ruhusa zifuatazo:'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(color: _borderColor, height: 1),
                Expanded(
                  child: _buildSelectedPermissionsReview(selectedPermissions),
                ),
                Divider(color: _borderColor, height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context, false),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: _borderColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(
                            _t('Modify', 'Rekebisha'),
                            style: TextStyle(color: _textPrimary),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(_t('Create', 'Unda')),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed == true) {
      await _createRole(roleName, selectedPermissions.toList());
      Navigator.pop(context); // Close the create role dialog
    }
  }

  Widget _buildSelectedPermissionsReview(Set<int> selectedPermissions) {
    final filteredModules = _permissions.where((module) {
      final permissionIds =
          (module['permission_ids'] as List<dynamic>?)?.cast<int>() ?? [];
      return selectedPermissions.any((perm) => permissionIds.contains(perm));
    }).toList();

    if (filteredModules.isEmpty) {
      return Center(
        child: Text(
          _t('No permissions selected', 'Hakuna ruhusa zilizochaguliwa'),
          style: TextStyle(color: _textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredModules.length,
      itemBuilder: (context, index) {
        final module = filteredModules[index];
        final permissionIds =
            (module['permission_ids'] as List<dynamic>?)?.cast<int>() ?? [];
        final permissionActions =
            (module['permission_actions'] as List<dynamic>?)?.cast<String>() ??
                [];

        final selectedActions = permissionActions
            .asMap()
            .entries
            .where((entry) =>
                selectedPermissions.contains(permissionIds[entry.key]))
            .map((entry) => entry.value)
            .toList();

        if (selectedActions.isEmpty) return const SizedBox();

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _primaryBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_getModuleIcon(module['module']),
                      size: 20, color: _primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    module['module'],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${selectedActions.length}',
                    style: TextStyle(
                      color: _textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...selectedActions.map((action) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(Icons.check, size: 16, color: _successColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          action,
                          style: TextStyle(
                            fontSize: 14,
                            color: _textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPermissionSelectionDialog(Set<int> selectedPermissions,
      {required Function(int, bool) onPermissionToggled}) {
    final filteredModules = _permissions.where((module) {
      final permissionIds =
          (module['permission_ids'] as List<dynamic>?)?.cast<int>() ?? [];
      return permissionIds.any(_isPermissionAllowed);
    }).toList();

    if (filteredModules.isEmpty) {
      return Center(
        child: Text(
          _t('No permissions available', 'Hakuna ruhusa zinazopatikana'),
          style: TextStyle(color: _textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filteredModules.length,
      itemBuilder: (context, index) {
        final module = filteredModules[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          color: _secondaryBackground,
          child: ListTile(
            leading:
                Icon(_getModuleIcon(module['module']), color: _primaryColor),
            title: Text(module['module']),
            trailing: Icon(Icons.chevron_right, color: _textSecondary),
            onTap: () => _showModulePermissionsDialog(
                module, selectedPermissions, onPermissionToggled),
          ),
        );
      },
    );
  }

  void _showModulePermissionsDialog(Map<String, dynamic> module,
      Set<int> selectedPermissions, Function(int, bool) onPermissionToggled) {
    final permissionIds =
        (module['permission_ids'] as List<dynamic>?)?.cast<int>() ?? [];
    final permissionActions =
        (module['permission_actions'] as List<dynamic>?)?.cast<String>() ?? [];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              backgroundColor: _secondaryBackground,
              title: Text(module['module']),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: permissionIds.length,
                  itemBuilder: (context, index) {
                    final permissionId = permissionIds[index];
                    if (!_isPermissionAllowed(permissionId)) {
                      return const SizedBox();
                    }

                    final permissionAction = permissionActions[index];
                    final isSelected =
                        selectedPermissions.contains(permissionId);

                    return CheckboxListTile(
                      title: Text(permissionAction),
                      value: isSelected,
                      onChanged: (value) {
                        dialogSetState(() {
                          onPermissionToggled(permissionId, value ?? false);
                        });
                      },
                      activeColor: _checkboxSelectedColor,
                      checkColor: Colors.white,
                      controlAffinity: ListTileControlAffinity.leading,
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(_t('Done', 'Imekamilika')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditRoleDialog(
      Map<String, dynamic> role, Map<String, dynamic>? rolePermissions) {
    final nameController = TextEditingController(text: role['name']);
    final Set<int> selectedPermissions = {};

    // Load existing permissions
    if (rolePermissions != null) {
      final existingPermissions =
          (rolePermissions['permissions_id'] as List<dynamic>?)?.cast<int>() ??
              [];
      selectedPermissions.addAll(existingPermissions);
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('Edit Role', 'Hariri Jukumu'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: _t('Role Name', 'Jina la Jukumu'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: _secondaryColor, width: 2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('Select Permissions', 'Chagua Ruhusa'),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _t('Click modules to select permissions',
                              'Bonyeza moduli kuchagua ruhusa'),
                          style: TextStyle(
                            fontSize: 12,
                            color: _textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _buildPermissionSelectionDialog(
                      selectedPermissions,
                      onPermissionToggled: (permissionId, isSelected) {
                        setState(() {
                          if (isSelected) {
                            selectedPermissions.add(permissionId);
                          } else {
                            selectedPermissions.remove(permissionId);
                          }
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: _borderColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(
                              _t('Cancel', 'Ghairi'),
                              style: TextStyle(color: _textPrimary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              if (_isProcessing) return;

                              if (nameController.text.isEmpty) {
                                _showSnackbar(
                                    _t('Role name is required',
                                        'Jina la jukumu linahitajika'),
                                    isError: true);
                                return;
                              }

                              setState(() => _isProcessing = true);
                              try {
                                await _updateRole(
                                  role['id'],
                                  nameController.text,
                                  selectedPermissions.toList(),
                                );
                                Navigator.pop(context);
                              } finally {
                                setState(() => _isProcessing = false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(_t('Save', 'Hifadhi')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAssignUsersDialog(Map<String, dynamic> role) {
    final Set<String> selectedUserIds = {};
    final userSearchController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            // Filter users based on search query
            final filteredUsers = _userSearchQuery.isEmpty
                ? _users
                : _users.where((user) {
                    final fullName =
                        '${user['first_name']} ${user['last_name']}'
                            .toLowerCase();
                    final email = user['email']?.toLowerCase() ?? '';
                    return fullName.contains(_userSearchQuery.toLowerCase()) ||
                        email.contains(_userSearchQuery.toLowerCase());
                  }).toList();

            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('Assign ${role['name']} to Users',
                              'Toa ${role['name']} kwa Watumiaji'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: userSearchController,
                      onChanged: (value) =>
                          setState(() => _userSearchQuery = value),
                      decoration: InputDecoration(
                        hintText: _t('Search users...', 'Tafuta watumiaji...'),
                        prefixIcon: Icon(Icons.search, color: _textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: _secondaryColor, width: 2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = filteredUsers[index];
                        final fullName =
                            '${user['first_name']} ${user['last_name']}';
                        final isSelected = selectedUserIds.contains(user['id']);
                        final alreadyHasRole = (_userRoles[user['id']] ?? [])
                            .any((ur) => ur['role_id'] == role['id']);

                        return CheckboxListTile(
                          title: Text(fullName),
                          subtitle: Text(
                            user['phone_number']?.toString() ??
                                _t('No phone number', 'Hakuna nambari ya simu'),
                            style: TextStyle(fontSize: 12),
                          ),
                          value: isSelected,
                          onChanged: alreadyHasRole
                              ? null
                              : (value) {
                                  setState(() {
                                    if (value ?? false) {
                                      selectedUserIds.add(user['id']);
                                    } else {
                                      selectedUserIds.remove(user['id']);
                                    }
                                  });
                                },
                          secondary: alreadyHasRole
                              ? Icon(Icons.check_circle, color: _successColor)
                              : null,
                          activeColor: _checkboxSelectedColor,
                          checkColor: Colors.white,
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: _borderColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(
                              _t('Cancel', 'Ghairi'),
                              style: TextStyle(color: _textPrimary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: selectedUserIds.isNotEmpty &&
                                    !_isProcessing
                                ? () async {
                                    setState(() => _isProcessing = true);
                                    try {
                                      await _assignRoleToMultipleUsers(
                                          role['id'], selectedUserIds.toList());
                                      Navigator.pop(context);
                                    } finally {
                                      setState(() => _isProcessing = false);
                                    }
                                  }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(_t('Assign', 'Toa')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showExistingPermissionsDialogForUpgrade() async {
    final defaultPermissions =
        await _getDefaultPermissionsForRole(_managementTargetRoleId!);

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: _secondaryBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        _t(
                          'Current Permissions for $_targetRoleName',
                          'Ruhusa za Sasa za $_targetRoleName',
                        ),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                Divider(color: _borderColor, height: 1),
                Expanded(
                  child: _buildPermissionsReview(defaultPermissions),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(_t('Close', 'Funga')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPermissionsReview(List<int> permissionIds) {
    final filteredPermissions = _permissions.where((module) {
      final modulePermissionIds =
          (module['permission_ids'] as List<dynamic>?)?.cast<int>() ?? [];
      return modulePermissionIds
          .any((id) => permissionIds.contains(id) && _isPermissionAllowed(id));
    }).toList();

    if (filteredPermissions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 64, color: _textSecondary),
            const SizedBox(height: 16),
            Text(
              _t('No permissions assigned', 'Hakuna ruhusa zilizotolewa'),
              style: TextStyle(color: _textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredPermissions.length,
      itemBuilder: (context, index) {
        final module = filteredPermissions[index];
        final modulePermissionIds =
            (module['permission_ids'] as List<dynamic>?)?.cast<int>() ?? [];
        final modulePermissionActions =
            (module['permission_actions'] as List<dynamic>?)?.cast<String>() ??
                [];

        final allowedActions = modulePermissionActions
            .asMap()
            .entries
            .where((entry) =>
                permissionIds.contains(modulePermissionIds[entry.key]) &&
                _isPermissionAllowed(modulePermissionIds[entry.key]))
            .map((entry) => entry.value)
            .toList();

        if (allowedActions.isEmpty) return const SizedBox();

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _primaryBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_getModuleIcon(module['module']),
                      size: 20, color: _primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    module['module'],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${allowedActions.length}',
                    style: TextStyle(
                      color: _textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...allowedActions.map((action) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(Icons.check, size: 16, color: _successColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          action,
                          style: TextStyle(
                            fontSize: 14,
                            color: _textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showUpgradeDialog() async {
    // Get default permissions for target role
    final defaultPermissions =
        await _getDefaultPermissionsForRole(_managementTargetRoleId!);

    // Get permissions available at current level but NOT in default role
    final availablePermissions = _allowedPermissions
        .where((perm) => !defaultPermissions.contains(perm))
        .toList();

    if (availablePermissions.isEmpty) {
      _showSnackbar(
        _t('No additional permissions available to upgrade',
            'Hakuna ruhusa za ziada zinazopatikana kwa kiwango hiki'),
        isError: true,
      );
      return;
    }

    final Set<int> selectedPermissions = {};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('Upgrade $_targetRoleName',
                              'Boresha $_targetRoleName'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _t('Create a new upgraded role with additional permissions. All ${_targetRoleName.toLowerCase()} in your $_currentLevelName will get this new role.',
                              'Unda jukumu jipya lililoboreshwa na ruhusa za ziada. $_targetRoleName wote katika $_currentLevelName yako watapata jukumu hili jipya.'),
                          style: TextStyle(
                            fontSize: 14,
                            color: _textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Select additional permissions
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('Select additional permissions to add:',
                              'Chagua ruhusa za ziada kuongeza:'),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _t('Click modules to select permissions (default permissions are shown but cannot be modified)',
                              'Bonyeza moduli kuchagua ruhusa (ruhusa za msingi zinaonyeshwa lakini haziwezi kubadilishwa)'),
                          style: TextStyle(
                            fontSize: 12,
                            color: _textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  Expanded(
                    child: _buildUpgradePermissionSelectionDialog(
                      availablePermissions,
                      defaultPermissions,
                      selectedPermissions,
                      onPermissionToggled: (permissionId, isSelected) {
                        setState(() {
                          if (isSelected) {
                            selectedPermissions.add(permissionId);
                          } else {
                            selectedPermissions.remove(permissionId);
                          }
                        });
                      },
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: _borderColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(
                              _t('Cancel', 'Ghairi'),
                              style: TextStyle(color: _textPrimary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed:
                                selectedPermissions.isNotEmpty && !_isProcessing
                                    ? () async {
                                        setState(() => _isProcessing = true);
                                        try {
                                          await _performUpgrade(
                                            '$_targetRoleName Upgraded',
                                            selectedPermissions.toList(),
                                            defaultPermissions,
                                          );
                                          Navigator.pop(context);
                                        } finally {
                                          setState(() => _isProcessing = false);
                                        }
                                      }
                                    : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child:
                                Text(_t('Create Upgrade', 'Unda Uboreshaji')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildUpgradePermissionSelectionDialog(List<int> availablePermissions,
      List<int> defaultPermissions, Set<int> selectedPermissions,
      {required Function(int, bool) onPermissionToggled}) {
    final filteredModules = _permissions.where((module) {
      final modulePermissionIds =
          (module['permission_ids'] as List<dynamic>?)?.cast<int>() ?? [];
      return modulePermissionIds.any((perm) =>
          defaultPermissions.contains(perm) ||
          availablePermissions.contains(perm));
    }).toList();

    if (filteredModules.isEmpty) {
      return Center(
        child: Text(
          _t('No additional permissions available',
              'Hakuna ruhusa za ziada zinazopatikana'),
          style: TextStyle(color: _textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filteredModules.length,
      itemBuilder: (context, index) {
        final module = filteredModules[index];
        final modulePermissionIds =
            (module['permission_ids'] as List<dynamic>?)?.cast<int>() ?? [];

        // Count available permissions in this module
        final availableCount = modulePermissionIds
            .where((perm) =>
                availablePermissions.contains(perm) ||
                defaultPermissions.contains(perm))
            .length;

        if (availableCount == 0) {
          return const SizedBox();
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          color: _secondaryBackground,
          child: ListTile(
            leading:
                Icon(_getModuleIcon(module['module']), color: _primaryColor),
            title: Text(module['module']),
            subtitle: Text(
              '$availableCount ${_t('permissions', 'ruhusa')}',
              style: TextStyle(color: _textSecondary, fontSize: 12),
            ),
            trailing: Icon(Icons.chevron_right, color: _textSecondary),
            onTap: () => _showUpgradeModulePermissionsDialog(
                module,
                availablePermissions,
                defaultPermissions,
                selectedPermissions,
                onPermissionToggled),
          ),
        );
      },
    );
  }

  void _showUpgradeModulePermissionsDialog(
      Map<String, dynamic> module,
      List<int> availablePermissions,
      List<int> defaultPermissions,
      Set<int> selectedPermissions,
      Function(int, bool) onPermissionToggled) {
    final permissionIds =
        (module['permission_ids'] as List<dynamic>?)?.cast<int>() ?? [];
    final permissionActions =
        (module['permission_actions'] as List<dynamic>?)?.cast<String>() ?? [];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              backgroundColor: _secondaryBackground,
              title: Text(module['module']),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: permissionIds.length,
                  itemBuilder: (context, index) {
                    final permissionId = permissionIds[index];
                    final isDefault = defaultPermissions.contains(permissionId);
                    final isAvailable =
                        availablePermissions.contains(permissionId);

                    // Only show if it's default or available
                    if (!isDefault && !isAvailable) {
                      return const SizedBox();
                    }

                    final permissionAction = permissionActions[index];
                    final isSelected =
                        selectedPermissions.contains(permissionId);

                    return ListTile(
                      title: Text(permissionAction),
                      leading: isDefault
                          ? Icon(Icons.check, color: _primaryColor)
                          : Checkbox(
                              value: isSelected,
                              onChanged: (value) {
                                dialogSetState(() {
                                  onPermissionToggled(
                                      permissionId, value ?? false);
                                });
                              },
                              activeColor: _checkboxSelectedColor,
                              checkColor: Colors.white,
                            ),
                      enabled: !isDefault,
                      subtitle: isDefault
                          ? Text(
                              _t('Already enabled', 'Tayari imewezeshwa'),
                              style: TextStyle(
                                  color: _textSecondary, fontSize: 12),
                            )
                          : null,
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(_t('Done', 'Imekamilika')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDowngradeDialog() async {
    // Get all upgraded roles
    final upgradedRoles = _roles
        .where((role) =>
            role['is_upgrade'] == true &&
            _rolePermissions[role['id']]?.firstOrNull != null)
        .toList();

    if (upgradedRoles.isEmpty) {
      _showSnackbar(
        _t('No upgraded roles found', 'Hakuna majukumu yaliyoboreshwa'),
        isError: true,
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_t('Downgrade Users', 'Rudisha Watumiaji')),
        content: Text(
          _t('This will downgrade all users with upgraded roles back to their default roles. Continue?',
              'Hii itarudisha watumiaji wote wenye majukumu yaliyoboreshwa kwenye majukumu yao ya msingi. Endelea?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_t('Cancel', 'Ghairi')),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _performDowngrade();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _dangerColor,
              foregroundColor: Colors.white,
            ),
            child: Text(_t('Downgrade', 'Rudisha')),
          ),
        ],
      ),
    );
  }

  // ========== DATABASE OPERATIONS ==========
  Future<void> _createRole(String name, List<int> permissionIds) async {
    try {
      // Filter permissions to only include allowed ones
      final filteredPermissionIds =
          permissionIds.where(_isPermissionAllowed).toList();

      // Create role
      final roleResponse = await supabase
          .from('roles')
          .insert({
            'name': name,
            'is_default': false,
            'is_upgrade': false,
          })
          .select('id')
          .single();

      final roleId = roleResponse['id'];

      // Create role permissions entry
      await supabase.from('role_permissions').insert({
        'role_id': roleId,
        'permissions_id': filteredPermissionIds,
        'organization_level_id': widget.organizationLevelId,
        'scope_entity_id': widget.entityScopeId,
      });

      _showSnackbar(
          _t('Role created successfully', 'Jukumu limeundwa kikamilifu'));
      await _loadAllData();
    } catch (e) {
      _showSnackbar(
          '${_t('Failed to create role', 'Imeshindwa kuunda jukumu')}: $e',
          isError: true);
    }
  }

  Future<void> _updateRole(
      int roleId, String name, List<int> permissionIds) async {
    try {
      // Filter permissions to only include allowed ones
      final filteredPermissionIds =
          permissionIds.where(_isPermissionAllowed).toList();

      // Update role
      await supabase.from('roles').update({'name': name}).eq('id', roleId);

      // Update or create role permissions
      final existingPerms = await supabase
          .from('role_permissions')
          .select('id')
          .eq('role_id', roleId)
          .eq('organization_level_id', widget.organizationLevelId)
          .eq('scope_entity_id', widget.entityScopeId)
          .maybeSingle();

      if (existingPerms != null) {
        await supabase.from('role_permissions').update({
          'permissions_id': filteredPermissionIds,
        }).eq('id', existingPerms['id']);
      } else {
        await supabase.from('role_permissions').insert({
          'role_id': roleId,
          'permissions_id': filteredPermissionIds,
          'organization_level_id': widget.organizationLevelId,
          'scope_entity_id': widget.entityScopeId,
        });
      }

      _showSnackbar(
          _t('Role updated successfully', 'Jukumu limesasishwa kikamilifu'));
      await _loadAllData();
    } catch (e) {
      _showSnackbar(
          '${_t('Failed to update role', 'Imeshindwa kusasisha jukumu')}: $e',
          isError: true);
    }
  }

  Future<void> _assignRoleToMultipleUsers(
      int roleId, List<String> userIds) async {
    try {
      for (final userId in userIds) {
        // Check if user already has this role
        final existingRole = await supabase
            .from('user_roles')
            .select('id')
            .eq('user_id', userId)
            .eq('role_id', roleId)
            .eq('organization_level_id', widget.organizationLevelId)
            .eq('scope_entity_id', widget.entityScopeId)
            .maybeSingle();

        if (existingRole == null) {
          await supabase.from('user_roles').insert({
            'user_id': userId,
            'role_id': roleId,
            'organization_level_id': widget.organizationLevelId,
            'scope_entity_id': widget.entityScopeId,
            'assigned_by': widget.userId,
          });
        }
      }

      _showSnackbar(_t('Roles assigned successfully',
          'Majukumu yamepewa kikamilifu kwa watumiaji waliochaguliwa'));
      await _loadAllData();
    } catch (e) {
      _showSnackbar(
          '${_t('Failed to assign roles', 'Imeshindwa kutoa majukumu')}: $e',
          isError: true);
    }
  }

  Future<void> _removeUserFromRole(String userId, int roleId) async {
    try {
      await supabase
          .from('user_roles')
          .delete()
          .eq('user_id', userId)
          .eq('role_id', roleId)
          .eq('organization_level_id', widget.organizationLevelId)
          .eq('scope_entity_id', widget.entityScopeId);

      _showSnackbar(
          _t('User removed from role', 'Mtumiaji ameondolewa kwenye jukumu'));
      await _loadAllData();
    } catch (e) {
      _showSnackbar(
          '${_t('Failed to remove user', 'Imeshindwa kuondoa mtumiaji')}: $e',
          isError: true);
    }
  }

  Future<void> _deleteRole(Map<String, dynamic> role) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_t('Delete Role', 'Futa Jukumu')),
        content: Text(
          _t('Are you sure you want to delete "${role['name']}"? This action cannot be undone.',
              'Una uhakika unataka kufuta "${role['name']}"? Kitendo hakiwezi kutenduliwa.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_t('Cancel', 'Ghairi'),
                style: TextStyle(color: _textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_t('Delete', 'Futa'),
                style: TextStyle(color: _dangerColor)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      // Delete role permissions first
      await supabase
          .from('role_permissions')
          .delete()
          .eq('role_id', role['id'])
          .eq('organization_level_id', widget.organizationLevelId)
          .eq('scope_entity_id', widget.entityScopeId);

      // Delete user roles
      await supabase
          .from('user_roles')
          .delete()
          .eq('role_id', role['id'])
          .eq('organization_level_id', widget.organizationLevelId)
          .eq('scope_entity_id', widget.entityScopeId);

      // Delete role if it's not default
      if (role['is_default'] != true) {
        await supabase.from('roles').delete().eq('id', role['id']);
      }

      _showSnackbar(
          _t('Role deleted successfully', 'Jukumu limefutwa kikamilifu'));
      await _loadAllData();
    } catch (e) {
      _showSnackbar(
          '${_t('Failed to delete role', 'Imeshindwa kufuta jukumu')}: $e',
          isError: true);
    }
  }

  Future<List<int>> _getDefaultPermissionsForRole(int roleId) async {
    try {
      final response = await supabase
          .from('role_permissions_detailed')
          .select('permissions_id')
          .eq('role_id', roleId)
          .maybeSingle();

      if (response != null) {
        return (response['permissions_id'] as List<dynamic>?)?.cast<int>() ??
            [];
      }
      return [];
    } catch (e) {
      print('Error getting default permissions: $e');
      return [];
    }
  }

  Future<void> _performUpgrade(
    String upgradedRoleName,
    List<int> additionalPermissions,
    List<int> defaultPermissions,
  ) async {
    try {
      // Combine default permissions with selected additional permissions
      final allPermissions = [...defaultPermissions, ...additionalPermissions]
          .where(_isPermissionAllowed)
          .toSet()
          .toList();

      // Create new upgraded role
      final roleResponse = await supabase
          .from('roles')
          .insert({
            'name': upgradedRoleName,
            'description': 'Upgraded version with additional permissions',
            'is_default': false,
            'is_upgrade': true,
          })
          .select('id')
          .single();

      final upgradedRoleId = roleResponse['id'];

      // Create role permissions for upgraded role
      await supabase.from('role_permissions').insert({
        'role_id': upgradedRoleId,
        'permissions_id': allPermissions,
        'organization_level_id': widget.organizationLevelId,
        'scope_entity_id': widget.entityScopeId,
      });

      // Get users with the default role in current scope
      final usersWithDefaultRole = _userRoles.entries
          .where((entry) => entry.value.any(
              (userRole) => userRole['role_id'] == _managementTargetRoleId))
          .map((entry) => entry.key)
          .toList();

      // Add upgraded role to all users with default role
      for (final userId in usersWithDefaultRole) {
        await supabase.from('user_roles').insert({
          'user_id': userId,
          'role_id': upgradedRoleId,
          'organization_level_id': widget.organizationLevelId,
          'scope_entity_id': widget.entityScopeId,
          'assigned_by': widget.userId,
        });
      }

      _showSnackbar(
        _t('Upgrade created successfully. All ${_targetRoleName.toLowerCase()} now have enhanced permissions.',
            'Uboreshaji umeundwa kikamilifu. ${_targetRoleName} wote sasa wana ruhusa zilizoboreshwa.'),
      );
      await _loadAllData();
    } catch (e) {
      _showSnackbar(
        '${_t('Failed to create upgrade', 'Imeshindwa kuunda uboreshaji')}: $e',
        isError: true,
      );
    }
  }

  Future<void> _performDowngrade() async {
    try {
      // Get all upgraded roles
      final upgradedRoles = _roles
          .where((role) =>
              role['is_upgrade'] == true &&
              _rolePermissions[role['id']]?.firstOrNull != null)
          .toList();

      for (final upgradedRole in upgradedRoles) {
        // Get users with the upgraded role
        final usersWithUpgradedRole = _userRoles.entries
            .where((entry) => entry.value
                .any((userRole) => userRole['role_id'] == upgradedRole['id']))
            .map((entry) => entry.key)
            .toList();

        // Remove upgraded role from users
        for (final userId in usersWithUpgradedRole) {
          await supabase
              .from('user_roles')
              .delete()
              .eq('user_id', userId)
              .eq('role_id', upgradedRole['id'])
              .eq('organization_level_id', widget.organizationLevelId)
              .eq('scope_entity_id', widget.entityScopeId);
        }

        // Delete role permissions
        await supabase
            .from('role_permissions')
            .delete()
            .eq('role_id', upgradedRole['id'])
            .eq('organization_level_id', widget.organizationLevelId)
            .eq('scope_entity_id', widget.entityScopeId);

        // Delete the upgraded role
        await supabase.from('roles').delete().eq('id', upgradedRole['id']);
      }

      _showSnackbar(
        _t('Upgrade removed. All users reverted to default permissions.',
            'Uboreshaji umeondolewa. Watumiaji wote wamerudishwa kwenye ruhusa za msingi.'),
      );
      await _loadAllData();
    } catch (e) {
      _showSnackbar(
        '${_t('Failed to downgrade', 'Imeshindwa kurudisha nyuma')}: $e',
        isError: true,
      );
    }
  }

  IconData _getModuleIcon(String module) {
    switch (module) {
      case 'People':
        return Icons.people;
      case 'Social':
        return Icons.thumb_up;
      case 'Stream':
        return Icons.video_library;
      case 'Appointments':
        return Icons.calendar_today;
      case 'Schedules':
        return Icons.schedule;
      case 'Events':
        return Icons.event;
      case 'Billing':
        return Icons.payment;
      case 'Sermons':
        return Icons.book;
      case 'Daily Messages':
        return Icons.message;
      case 'News':
        return Icons.newspaper;
      case 'App roles and permissions':
        return Icons.admin_panel_settings;
      case 'Leadership':
        return Icons.workspace_premium;
      default:
        return Icons.lock;
    }
  }
}