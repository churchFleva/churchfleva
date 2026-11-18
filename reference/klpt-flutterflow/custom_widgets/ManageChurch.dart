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
import 'dart:io';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path/path.dart' as path;
import 'package:mime/mime.dart';
import 'package:intl/intl.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:ui' as ui;

// Design Constants
const double _kSectionGap = 24.0;
const double _kFieldGap = 16.0;
const double _kItemGap = 12.0;
const double _kBorderRadius = 16.0;
const double _kCardBorderRadius = 16.0;
const double _kButtonBorderRadius = 12.0;
const double _kSmallCardRadius = 12.0;

// String extension for title case
extension StringExtensions on String {
  String toTitleCase() {
    if (isEmpty) return this;
    return split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
}

// Modern Search Bar
class _ModernSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final Function(String) onChanged;
  final Color backgroundColor;
  final Color textColor;
  final Color borderColor;

  const _ModernSearchBar({
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.backgroundColor,
    required this.textColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(_kBorderRadius),
        border: Border.all(color: borderColor),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: textColor.withOpacity(0.6)),
          prefixIcon: Icon(Icons.search, color: textColor.withOpacity(0.6)),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, size: 18, color: textColor),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

// Modern Card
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
      child: padding != null ? Padding(padding: padding, child: child) : child,
    ),
  );
}

// Modern Button
class _ModernButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color textColor;
  final bool isFullWidth;
  final IconData? icon;
  final bool isLoading;

  const _ModernButton({
    required this.text,
    required this.onPressed,
    required this.backgroundColor,
    required this.textColor,
    this.isFullWidth = false,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_kButtonBorderRadius),
        ),
        elevation: 2,
      ),
      child: isLoading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: textColor,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16),
                  const SizedBox(width: 8),
                ],
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
    );

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }

    return button;
  }
}

// Chip Button
class _ChipButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Color color;
  final Color backgroundColor;

  const _ChipButton({
    required this.text,
    required this.onTap,
    required this.color,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// Stat Card
class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback? onTap;

  const _StatCard({
    required this.value,
    required this.label,
    required this.color,
    required this.backgroundColor,
    required this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: _buildModernCard(
        backgroundColor: backgroundColor,
        borderColor: borderColor,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: color.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Map Picker Bottom Sheet
class MapPickerBottomSheet extends StatefulWidget {
  final double initialLat;
  final double initialLng;
  final Color primaryColor;
  final Color secondaryBackground;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderColor;
  final bool isSwahili;

  const MapPickerBottomSheet({
    super.key,
    required this.initialLat,
    required this.initialLng,
    required this.primaryColor,
    required this.secondaryBackground,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderColor,
    required this.isSwahili,
  });

  @override
  State<MapPickerBottomSheet> createState() => _MapPickerBottomSheetState();
}

class _MapPickerBottomSheetState extends State<MapPickerBottomSheet> {
  late maps.GoogleMapController _mapController;
  final Set<maps.Marker> _markers = {};
  double? _selectedLat;
  double? _selectedLng;
  String _selectedAddress = '';
  bool _isLoading = true;
  bool _isGettingAddress = false;
  maps.CameraPosition? _initialCameraPosition;

  @override
  void initState() {
    super.initState();
    final lat = widget.initialLat;
    final lng = widget.initialLng;

    _selectedLat = lat;
    _selectedLng = lng;

    _initialCameraPosition = maps.CameraPosition(
      target: maps.LatLng(lat, lng),
      zoom: 15.0,
    );

    _markers.add(
      maps.Marker(
        markerId: const maps.MarkerId('selected_location'),
        position: maps.LatLng(lat, lng),
        draggable: true,
        onDragEnd: _onMarkerMoved,
      ),
    );

    _getAddress(lat, lng);
  }

  Future<void> _getAddress(double lat, double lng) async {
    if (!mounted) return;

    setState(() => _isGettingAddress = true);

    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);

      if (!mounted) return;

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        String address = '';

        if (place.street?.isNotEmpty == true) {
          address += place.street!;
        }
        if (place.locality?.isNotEmpty == true) {
          if (address.isNotEmpty) address += ', ';
          address += place.locality!;
        }
        if (place.administrativeArea?.isNotEmpty == true) {
          if (address.isNotEmpty) address += ', ';
          address += place.administrativeArea!;
        }
        if (place.country?.isNotEmpty == true) {
          if (address.isNotEmpty) address += ', ';
          address += place.country!;
        }

        setState(() => _selectedAddress = address);
      }
    } catch (e) {
      if (!mounted) return;

      debugPrint('Reverse geocoding error: $e');

      setState(() {
        _selectedAddress = _t('Address not available', 'Anwani haipatikani');
      });
    } finally {
      if (!mounted) return;

      setState(() => _isGettingAddress = false);
    }
  }

  void _onMapCreated(maps.GoogleMapController controller) {
    _mapController = controller;
    setState(() => _isLoading = false);
  }

  void _onMarkerMoved(maps.LatLng position) {
    setState(() {
      _selectedLat = position.latitude;
      _selectedLng = position.longitude;
      _markers.clear();
      _markers.add(
        maps.Marker(
          markerId: const maps.MarkerId('selected_location'),
          position: position,
          draggable: true,
          onDragEnd: _onMarkerMoved,
        ),
      );
    });

    _getAddress(position.latitude, position.longitude);
  }

  Future<void> _centerOnCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_t('Please enable location services',
                'Tafadhali wezesha huduma za eneo')),
          ),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      final newPosition = maps.LatLng(position.latitude, position.longitude);

      _mapController.animateCamera(
        maps.CameraUpdate.newLatLng(newPosition),
      );

      setState(() {
        _selectedLat = position.latitude;
        _selectedLng = position.longitude;
        _markers.clear();
        _markers.add(
          maps.Marker(
            markerId: const maps.MarkerId('selected_location'),
            position: newPosition,
            draggable: true,
            onDragEnd: _onMarkerMoved,
          ),
        );
      });

      await _getAddress(position.latitude, position.longitude);
    } catch (e) {
      print('Error getting current location: $e');
    }
  }

  String _t(String english, String swahili) =>
      widget.isSwahili ? swahili : english;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: widget.secondaryBackground,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: widget.primaryColor.withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _t('Select Church Location', 'Chagua Eneo la Kanisa'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: widget.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: widget.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Instructions
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _t('Drag the map to position the marker at the exact church location',
                  'Buruta ramani ili kuweka alama kwenye eneo halisi la kanisa'),
              style: TextStyle(
                fontSize: 14,
                color: widget.textSecondary,
              ),
            ),
          ),

          // Map Container
          Expanded(
            child: Stack(
              children: [
                if (_initialCameraPosition != null)
                  maps.GoogleMap(
                    onMapCreated: _onMapCreated,
                    initialCameraPosition: _initialCameraPosition!,
                    markers: _markers,
                    onTap: (maps.LatLng position) {
                      _onMarkerMoved(position);
                    },
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                  ),

                if (_isLoading)
                  Center(
                    child:
                        CircularProgressIndicator(color: widget.primaryColor),
                  ),

                // Current Location Button
                Positioned(
                  bottom: 100,
                  right: 16,
                  child: FloatingActionButton(
                    onPressed: _centerOnCurrentLocation,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.my_location, color: widget.primaryColor),
                    mini: true,
                  ),
                ),

                // Center Marker (Fixed)
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.4 - 48,
                  left: MediaQuery.of(context).size.width * 0.5 - 24,
                  child: Icon(
                    Icons.location_pin,
                    size: 48,
                    color: widget.primaryColor,
                  ),
                ),
              ],
            ),
          ),

          // Selected Location Info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: widget.secondaryBackground,
              border: Border(top: BorderSide(color: widget.borderColor)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('Selected Location', 'Eneo Lililochaguliwa'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: widget.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),

                if (_isGettingAddress)
                  Row(
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: widget.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _t('Getting address...', 'Inapata anwani...'),
                        style: TextStyle(color: widget.textSecondary),
                      ),
                    ],
                  )
                else if (_selectedAddress.isNotEmpty)
                  Text(
                    _selectedAddress,
                    style: TextStyle(
                      fontSize: 13,
                      color: widget.textPrimary,
                    ),
                  ),

                if (_selectedLat != null && _selectedLng != null)
                  Text(
                    '${_t('Coordinates', 'Vigezo')}: ${_selectedLat!.toStringAsFixed(6)}, ${_selectedLng!.toStringAsFixed(6)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: widget.textSecondary,
                    ),
                  ),

                const SizedBox(height: 16),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.secondaryBackground,
                          foregroundColor: widget.primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: widget.primaryColor),
                          ),
                        ),
                        child: Text(_t('Cancel', 'Ghairi')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context, {
                            'lat': _selectedLat ?? widget.initialLat,
                            'lng': _selectedLng ?? widget.initialLng,
                            'address': _selectedAddress,
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(_t('Select Location', 'Chagua Eneo')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ========== MAIN MANAGE CHURCH WIDGET ==========
class ManageChurch extends StatefulWidget {
  const ManageChurch({
    super.key,
    this.width,
    this.height,
    required this.churchId,
    required this.userId,
    required this.supabaseUrl,
    required this.supabasePublicKey,
    required this.bucketName,
    required this.filePath,
    this.primaryColor,
    this.secondaryColor,
    this.primaryBackgroundColor,
    this.secondaryBackgroundColor,
    required this.marriedId,
    this.onclickUser,
    this.onclickStatesExplore,
    this.onclickNational,
    this.verifiedBadge,
    this.seniorPastorBadge,
    this.userPermissions,
    this.onManageRolesAndPermissions,
  });

  final double? width;
  final double? height;
  final int churchId;
  final String userId;
  final String supabaseUrl;
  final String supabasePublicKey;
  final String bucketName;
  final String filePath;
  final Color? primaryColor;
  final Color? secondaryColor;
  final Color? primaryBackgroundColor;
  final Color? secondaryBackgroundColor;
  final int marriedId;
  final Future Function(String? userId)? onclickUser;
  final Future Function(int? userStateId)? onclickStatesExplore;
  final Future Function()? onclickNational;
  final Widget? verifiedBadge;
  final Widget? seniorPastorBadge;
  final UserPermissionsStruct? userPermissions;
  final Future Function()? onManageRolesAndPermissions;

  @override
  State<ManageChurch> createState() => _ManageChurchState();
}

class _ManageChurchState extends State<ManageChurch>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final supabase = Supabase.instance.client;
  final ImagePicker _picker = ImagePicker();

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

  // Data
  bool _isLoading = true;
  Map<String, dynamic>? _churchData;
  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _cells = [];
  List<Map<String, dynamic>> _groups = [];
  List<Map<String, dynamic>> _departments = [];
  List<Map<String, dynamic>> _families = [];
  List<Map<String, dynamic>> _visitors = [];
  List<Map<String, dynamic>> _leadershipAssignments = [];
  List<Map<String, dynamic>> _states = [];
  List<Map<String, dynamic>> _allChurches = [];
  List<Map<String, dynamic>> _ageGroups = [];
  List<Map<String, dynamic>> _familyRelationships = [];
  List<Map<String, dynamic>> _leadershipCategories = [];
  List<Map<String, dynamic>> _maritalStatuses = [];
  List<Map<String, dynamic>> _genders = [];
  List<Map<String, dynamic>> _leadershipRoles = [];
  List<Map<String, dynamic>> _beliefStatuses = [];

  // Entity leaders
  Map<int, List<Map<String, dynamic>>> _cellLeaders = {};
  Map<int, List<Map<String, dynamic>>> _groupLeaders = {};
  Map<int, List<Map<String, dynamic>>> _departmentLeaders = {};
  Map<int, List<Map<String, dynamic>>> _familyLeaders = {};

  // Stats
  Map<String, dynamic> _stats = {
    'totalMembers': 0,
    'totalLeaders': 0,
    'totalCells': 0,
    'totalGroups': 0,
    'totalDepartments': 0,
    'totalFamilies': 0,
  };

  // Search controllers
  final TextEditingController _memberSearchController = TextEditingController();
  final TextEditingController _cellSearchController = TextEditingController();
  final TextEditingController _groupSearchController = TextEditingController();
  final TextEditingController _departmentSearchController =
      TextEditingController();
  final TextEditingController _familySearchController = TextEditingController();
  final TextEditingController _visitorSearchController =
      TextEditingController();

  String _memberSearchQuery = '';
  String _cellSearchQuery = '';
  String _groupSearchQuery = '';
  String _departmentSearchQuery = '';
  String _familySearchQuery = '';
  String _visitorSearchQuery = '';

  // ========== PERMISSION HELPERS ==========
  bool hasPermission(int permissionId) {
    // If permissions don't exist, user can't do anything
    if (widget.userPermissions?.permissionIds == null) {
      return false;
    }

    // Check if permission exists
    return widget.userPermissions!.permissionIds!.contains(permissionId);
  }

  bool hasAnyPermission(List<int> ids) {
    return ids.any((id) => hasPermission(id));
  }

  // ========== PERMISSION GETTERS ==========
  // ð¥ PEOPLE / MEMBERS
  bool get canCreateMember => hasPermission(1);
  bool get canEditMember => hasPermission(2);
  bool get canDeleteMember => hasPermission(3);
  bool get canVerifyMember => hasPermission(56);
  bool get canRemoveFromDepartment => hasPermission(58);
  bool get canRemoveFromCell => hasPermission(59);
  bool get canRemoveFromFamily => hasPermission(60);
  bool get canRemoveFromGroup => hasPermission(71);

  // ð¨âð©âð§ FAMILY
  bool get canCreateFamily => hasPermission(4);
  bool get canEditFamily => hasPermission(5);
  bool get canDeleteFamily => hasPermission(6);

  // ð¢ DEPARTMENTS
  bool get canCreateDepartment => hasPermission(7);
  bool get canEditDepartment => hasPermission(8);
  bool get canDeleteDepartment => hasPermission(9);
  bool get canManageDepartmentLeadership => hasAnyPermission([61, 62, 63]);

  // ð§© CELLS
  bool get canCreateCell => hasPermission(10);
  bool get canEditCell => hasPermission(11);
  bool get canDeleteCell => hasPermission(12);
  bool get canManageCellLeadership => hasAnyPermission([61, 62, 63]);

  // ð¥ GROUPS
  bool get canCreateGroup => hasPermission(68);
  bool get canEditGroup => hasPermission(69);
  bool get canDeleteGroup => hasPermission(70);
  bool get canManageGroupLeadership => hasAnyPermission([61, 62, 63]);

  // ð§âð¼ LEADERSHIP (GLOBAL)
  bool get canAssignLeader => hasPermission(61);
  bool get canEditLeader => hasPermission(62);
  bool get canRemoveLeader => hasPermission(63);

  // ð¤ VISITORS
  bool get canCreateVisitor => hasPermission(13);
  bool get canEditVisitor => hasPermission(14);
  bool get canDeleteVisitor => hasPermission(15);

  // ð ROLES & PERMISSIONS
  bool get canViewRolesAndPermissions => hasPermission(64);
  bool get canCreateRole => hasPermission(65);
  bool get canEditRole => hasPermission(66);
  bool get canDeleteRole => hasPermission(67);

  // ========== EDIT CHURCH INFO PERMISSION ==========
  bool get canEditChurchInfo {
    // Check if user is church owner (from user view data)
    if (_members.isNotEmpty) {
      final currentUser = _members.firstWhere(
        (member) => member['id'] == widget.userId,
        orElse: () => {},
      );
      // Check if user is senior pastor or has special role
      if (currentUser['is_senior_pastor'] == true) {
        return true;
      }
    }
    return hasPermission(72); // Use permission ID 72 for edit church info
  }

  @override
  void initState() {
    super.initState();
    // 8 tabs: Overview, Leadership, Members, Families, Cells, Groups, Department, Visitors
    _tabController = TabController(length: 8, vsync: this);
    _initializeColors();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllData();
      _setupRealtimeSubscriptions();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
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
  }

  // Localization helper
  bool get _isSwahili {
    try {
      return FFLocalizations.of(context).languageCode == 'sw';
    } catch (e) {
      return false;
    }
  }

  String _t(String english, String swahili) => _isSwahili ? swahili : english;

  void _setupRealtimeSubscriptions() {
    final channels = [
      'churches',
      'users',
      'cells',
      'groups',
      'departments',
      'families',
      'church_visitors',
      'leadership_assignments',
      'church_memberships',
      'cell_members',
      'group_members',
      'department_members',
      'family_members',
    ];

    for (final channel in channels) {
      supabase
          .channel(channel)
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: channel,
            callback: (payload) {
              _refreshDataBasedOnChange(channel);
            },
          )
          .subscribe();
    }
  }

  void _refreshDataBasedOnChange(String table) {
    switch (table) {
      case 'churches':
        _loadChurchData();
        break;
      case 'users':
      case 'church_memberships':
        _loadMembers();
        break;
      case 'cells':
      case 'cell_members':
        _loadCells();
        break;
      case 'groups':
      case 'group_members':
        _loadGroups();
        break;
      case 'departments':
      case 'department_members':
        _loadDepartments();
        break;
      case 'families':
      case 'family_members':
        _loadFamilies();
        break;
      case 'church_visitors':
        _loadVisitors();
        break;
      case 'leadership_assignments':
        _loadLeadershipAssignments();
        break;
    }
    _calculateStats();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait([
        _loadChurchData(),
        _loadMembers(),
        _loadCells(),
        _loadGroups(),
        _loadDepartments(),
        _loadFamilies(),
        _loadVisitors(),
        _loadLeadershipAssignments(),
        _loadStates(),
        _loadAllChurches(),
        _loadAgeGroups(),
        _loadFamilyRelationships(),
        _loadLeadershipCategories(),
        _loadMaritalStatuses(),
        _loadGenders(),
        _loadLeadershipRoles(),
        _loadBeliefStatuses(),
      ]);
      await Future.wait([
        _loadEntityLeaders('cell'),
        _loadEntityLeaders('group'),
        _loadEntityLeaders('department'),
        _loadEntityLeaders('family'),
      ]);
      _calculateStats();
    } catch (e) {
      print('Error loading data: $e');
      _showSnackbar(_t('Failed to load data', 'Imeshindwa kupakua data'),
          isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadChurchData() async {
    try {
      final response = await supabase
          .from('church_view')
          .select('*')
          .eq('id', widget.churchId)
          .maybeSingle();
      setState(() => _churchData = response);
    } catch (e) {
      print('Error loading church data: $e');
    }
  }

  Future<void> _loadMembers() async {
    try {
      final response = await supabase
          .from('user_full_view')
          .select('*')
          .eq('current_church_id', widget.churchId);
      setState(
          () => _members = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading members: $e');
    }
  }

  Future<void> _loadCells() async {
    try {
      final response = await supabase.from('cells').select('''
        *, 
        cell_members(count),
        churches!inner(name)
      ''').eq('church_id', widget.churchId);
      setState(() => _cells = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading cells: $e');
    }
  }

  Future<void> _loadGroups() async {
    try {
      final response = await supabase.from('groups').select('''
        *, 
        group_members(count),
        churches!inner(name)
      ''').eq('church_id', widget.churchId);
      setState(() => _groups = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading groups: $e');
    }
  }

  Future<void> _loadDepartments() async {
    try {
      final response = await supabase.from('departments').select('''
        *, 
        department_members(count),
        churches!inner(name)
      ''').eq('church_id', widget.churchId);
      setState(
          () => _departments = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading departments: $e');
    }
  }

  Future<void> _loadFamilies() async {
    try {
      final response = await supabase.from('families').select('''
        *, 
        family_members(count),
        churches!inner(name)
      ''').eq('church_id', widget.churchId);
      setState(
          () => _families = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading families: $e');
    }
  }

  Future<void> _loadVisitors() async {
    try {
      final response = await supabase.from('church_visitors').select('''
        *,
        users!inner(
          id,
          first_name,
          last_name,
          email,
          phone_number,
          profile_image,
          is_verified,
          is_senior_pastor
        ),
        belief_status!inner(name)
      ''').eq('church_id', widget.churchId);
      setState(
          () => _visitors = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading visitors: $e');
    }
  }

  Future<void> _loadLeadershipAssignments() async {
    try {
      final response = await supabase
          .from('leadership_full_view')
          .select('*')
          .eq('church_id', widget.churchId);
      setState(() => _leadershipAssignments =
          (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading leadership: $e');
    }
  }

  Future<void> _loadEntityLeaders(String entityType) async {
    try {
      final response = await supabase.from('leadership_full_view').select('''
        *,
        users!inner(id, first_name, last_name, profile_image)
      ''').eq('leadership_level_code', entityType);

      final leaders = (response as List).cast<Map<String, dynamic>>();
      final leadersByEntity = <int, List<Map<String, dynamic>>>{};

      for (final leader in leaders) {
        final entityId = leader['entity_id'];
        if (entityId != null) {
          if (!leadersByEntity.containsKey(entityId)) {
            leadersByEntity[entityId] = [];
          }
          leadersByEntity[entityId]!.add(leader);
        }
      }

      setState(() {
        switch (entityType) {
          case 'cell':
            _cellLeaders = leadersByEntity;
            break;
          case 'group':
            _groupLeaders = leadersByEntity;
            break;
          case 'department':
            _departmentLeaders = leadersByEntity;
            break;
          case 'family':
            _familyLeaders = leadersByEntity;
            break;
        }
      });
    } catch (e) {
      print('Error loading $entityType leaders: $e');
    }
  }

  Future<void> _loadStates() async {
    try {
      final response = await supabase.from('states').select('*');
      setState(() => _states = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading states: $e');
    }
  }

  Future<void> _loadAllChurches() async {
    try {
      final response = await supabase
          .from('churches')
          .select('id, name, state_id, address')
          .neq('id', widget.churchId);
      setState(
          () => _allChurches = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading churches: $e');
    }
  }

  Future<void> _loadAgeGroups() async {
    try {
      final response = await supabase.from('age_groups').select('*');
      setState(
          () => _ageGroups = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading age groups: $e');
    }
  }

  Future<void> _loadFamilyRelationships() async {
    try {
      final response = await supabase.from('family_relationship').select('*');
      setState(() => _familyRelationships =
          (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading family relationships: $e');
    }
  }

  Future<void> _loadLeadershipCategories() async {
    try {
      final response =
          await supabase.from('leadership_role_categories').select('''
        *,
        leadership_roles(*)
      ''');
      setState(() => _leadershipCategories =
          (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading leadership categories: $e');
    }
  }

  Future<void> _loadMaritalStatuses() async {
    try {
      final response = await supabase.from('marital_status').select('*');
      setState(() =>
          _maritalStatuses = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading marital statuses: $e');
    }
  }

  Future<void> _loadGenders() async {
    try {
      final response = await supabase.from('gender').select('*');
      setState(
          () => _genders = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading genders: $e');
    }
  }

  Future<void> _loadLeadershipRoles() async {
    try {
      final response = await supabase.from('leadership_roles').select('*');
      setState(() =>
          _leadershipRoles = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading leadership roles: $e');
    }
  }

  Future<void> _loadBeliefStatuses() async {
    try {
      final response = await supabase.from('belief_status').select('*');
      setState(() =>
          _beliefStatuses = (response as List).cast<Map<String, dynamic>>());
    } catch (e) {
      print('Error loading belief statuses: $e');
    }
  }

  void _calculateStats() {
    setState(() {
      _stats = {
        'totalMembers': _members.length,
        'totalLeaders': _leadershipAssignments.length,
        'totalCells': _cells.length,
        'totalGroups': _groups.length,
        'totalDepartments': _departments.length,
        'totalFamilies': _families.length,
      };
    });
  }

  // Image handling
  Map<String, dynamic>? _parseImageData(dynamic imageData) {
    if (imageData == null) return null;
    try {
      if (imageData is String) {
        return jsonDecode(imageData);
      } else if (imageData is Map) {
        return imageData as Map<String, dynamic>;
      }
    } catch (e) {
      print('Error parsing image data: $e');
    }
    return {'image_url': imageData.toString()};
  }

  String? _getImageUrl(dynamic imageData) {
    final parsed = _parseImageData(imageData);
    return parsed?['image_url'];
  }

  Future<String?> _uploadImage(File imageFile,
      {String bucket = 'church-images',
      String? entityType,
      String? entityId}) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final fileSize = bytes.length;

      if (fileSize > 5 * 1024 * 1024) {
        _showSnackbar(
            _t('Image size must be less than 5MB',
                'Ukubwa wa picha usizidi 5MB'),
            isError: true);
        return null;
      }

      final extension = path.extension(imageFile.path).toLowerCase();
      final allowedExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp'];

      if (!allowedExtensions.contains(extension)) {
        _showSnackbar(
            _t('Only JPG, PNG, GIF, and WebP images are allowed',
                'Picha za JPG, PNG, GIF, na WebP tu zinaruhusiwa'),
            isError: true);
        return null;
      }

      final targetBucket = bucket;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      String folder;

      if (entityType != null && entityId != null) {
        folder = '${entityType}_$entityId';
      } else {
        folder = targetBucket == 'church-images'
            ? 'church_${widget.churchId}'
            : 'user_${widget.userId}';
      }

      final fileName = '$timestamp$extension';
      final targetFilePath = '$folder/$fileName';

      await supabase.storage.from(targetBucket).uploadBinary(
            targetFilePath,
            bytes,
            fileOptions: FileOptions(
              contentType: lookupMimeType(imageFile.path),
            ),
          );

      final publicUrl =
          supabase.storage.from(targetBucket).getPublicUrl(targetFilePath);

      final imageData = jsonEncode({
        'image_url': publicUrl,
        'file_name': path.basename(targetFilePath),
        'uploaded_at': DateTime.now().toIso8601String(),
        'size': fileSize,
        'bucket': targetBucket,
        'file_path': targetFilePath,
      });

      return imageData;
    } catch (e) {
      print('Error uploading image: $e');
      _showSnackbar(_t('Failed to upload image', 'Imeshindwa kupakia picha'),
          isError: true);
      return null;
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

  // ========== OVERVIEW TAB ==========
  Widget _buildOverviewTab() {
    return RefreshIndicator(
      onRefresh: _loadAllData,
      color: _primaryColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Church Info Hero Card
            if (_churchData != null) _buildChurchInfoCard(),

            const SizedBox(height: _kSectionGap),

            // Statistics Grid
            _buildStatsGrid(),

            const SizedBox(height: _kSectionGap),

            // Explore Buttons
            _buildAdditionalButtons(),

            const SizedBox(height: _kSectionGap),

            // Quick Actions
            _buildQuickActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageFallback() {
    return Container(
      color: _primaryColor.withOpacity(0.1),
      child: Center(
        child: Icon(
          Icons.church,
          size: 80,
          color: _primaryColor.withOpacity(0.4),
        ),
      ),
    );
  }

  Widget _buildChurchInfoCard() {
    final church = _churchData!;
    final imageUrl = _getImageUrl(church['image']);
    final hasImage = imageUrl != null;

    return Column(
      children: [
        Container(
          height: 200,
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_kCardBorderRadius),
            boxShadow: hasImage
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              // Background
              ClipRRect(
                borderRadius: BorderRadius.circular(_kCardBorderRadius),
                child: hasImage
                    ? Image.network(
                        imageUrl!,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildImageFallback();
                        },
                      )
                    : _buildImageFallback(),
              ),

              // Gradient
              if (hasImage)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(_kCardBorderRadius),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.center,
                        colors: [
                          Colors.black.withOpacity(0.7),
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.7],
                      ),
                    ),
                  ),
                ),

              // Content - Only the Info Button
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info Button
                    _ChipButton(
                      text: _t('View Church Info', 'Angalia Taarifa za Kanisa'),
                      onTap: _showChurchInfoBottomSheet,
                      color: hasImage ? Colors.white : _primaryColor,
                      backgroundColor: hasImage
                          ? Colors.black.withOpacity(0.6)
                          : Colors.white.withOpacity(0.9),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showChurchInfoBottomSheet() {
    final church = _churchData!;
    final churchName = church['name'] ?? _t('Church Name', 'Jina la Kanisa');
    final stateName = church['state_name'];
    final phone = church['contact_phone'];
    final address = church['address'];
    final about = church['about_church'];
    final cityName = church['city_name'];
    final countryName = church['country_name'];
    final hasLocation = church['map_lat'] != null && church['map_lng'] != null;
    final imageUrl = _getImageUrl(church['image']);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Church Information', 'Taarifa za Kanisa'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Church Photo
                      if (imageUrl != null)
                        Container(
                          height: 150,
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(_kCardBorderRadius),
                            image: DecorationImage(
                              image: NetworkImage(imageUrl),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                      // Church Summary
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _primaryColor.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                          border: Border.all(
                            color: _primaryColor.withOpacity(0.1),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              churchName,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: _textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (stateName != null)
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_city,
                                    size: 14,
                                    color: _textSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    stateName,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: _textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ========== CONTACT INFORMATION SECTION ==========
                      if (phone != null && phone.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _t('Contact Information', 'Mawasiliano'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: _textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Phone Number
                            _buildContactDetailRow(
                              title: _t('Phone Number', 'Nambari ya Simu'),
                              value: phone,
                              icon: Icons.phone,
                              onTap: () {
                                final url = 'tel:$phone';
                                launchUrl(Uri.parse(url));
                              },
                            ),

                            const SizedBox(height: 20),
                          ],
                        ),

                      // ========== LOCATION DETAILS SECTION ==========
                      if (address != null && address.isNotEmpty ||
                          stateName != null && stateName.isNotEmpty ||
                          cityName != null && cityName.isNotEmpty ||
                          countryName != null && countryName.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _t('Location Details', 'Maelezo ya Eneo'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: _textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Address
                            if (address != null && address.isNotEmpty)
                              _buildLocationDetailRow(
                                title: _t('Address', 'Anwani'),
                                value: address,
                                icon: Icons.location_on,
                              ),

                            // Province/State
                            if (stateName != null && stateName.isNotEmpty)
                              _buildLocationDetailRow(
                                title: _t('Province', 'Jimbo'),
                                value: stateName,
                                icon: Icons.apartment,
                              ),

                            // City
                            if (cityName != null && cityName.isNotEmpty)
                              _buildLocationDetailRow(
                                title: _t('City', 'Mji'),
                                value: cityName,
                                icon: Icons.location_city,
                              ),

                            // Country
                            if (countryName != null && countryName.isNotEmpty)
                              _buildLocationDetailRow(
                                title: _t('Country', 'Nchi'),
                                value: countryName,
                                icon: Icons.public,
                              ),

                            // Map View Button
                            if (hasLocation)
                              Container(
                                margin: const EdgeInsets.only(top: 20),
                                child: _ModernButton(
                                  text: _t('View on Map', 'Angalia Ramani'),
                                  onPressed: _showChurchLocationMap,
                                  backgroundColor: _primaryColor,
                                  textColor: Colors.white,
                                  icon: Icons.map,
                                  isFullWidth: true,
                                ),
                              ),

                            const SizedBox(height: 20),
                          ],
                        ),

                      // ========== ABOUT CHURCH SECTION ==========
                      if (about != null && about.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.description,
                                  size: 18,
                                  color: _textPrimary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _t('About Church', 'Kuhusu Kanisa'),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: _textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: _primaryBackground,
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                              ),
                              child: Text(
                                about,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _textPrimary,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Helper method for contact detail rows
  Widget _buildContactDetailRow({
    required String title,
    required String value,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: _textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: _textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      color: onTap != null ? _primaryColor : _textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method for location detail rows
  Widget _buildLocationDetailRow({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: _textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: _textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: _textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showChurchLocationMap() async {
    final church = _churchData!;
    final lat = church['map_lat'];
    final lng = church['map_lng'];
    final churchName = church['name'] ?? _t('Church', 'Kanisa');
    final address = church['address'];

    if (lat == null || lng == null) {
      _showSnackbar(
        _t('No location data available', 'Hakuna data ya eneo inayopatikana'),
        isError: true,
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Church Location', 'Eneo la Kanisa'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Map will go here - for now show placeholder
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.map,
                        size: 64,
                        color: _primaryColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Map View Placeholder',
                        style: TextStyle(
                          color: _textPrimary,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Lat: $lat, Lng: $lng',
                        style: TextStyle(
                          color: _textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _ModernButton(
                        text: _t(
                            'Open in Google Maps', 'Fungua kwenye Google Maps'),
                        onPressed: () {
                          final url =
                              'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
                          launchUrl(Uri.parse(url));
                        },
                        backgroundColor: _primaryColor,
                        textColor: Colors.white,
                        isFullWidth: false,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: _textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: _textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: valueColor ?? _textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEditChurchBottomSheet() {
    if (!canEditChurchInfo) {
      return; // Just don't show the option
    }

    final church = _churchData!;
    final nameController = TextEditingController(text: church['name']);
    final addressController = TextEditingController(text: church['address']);
    final phoneController =
        TextEditingController(text: church['contact_phone']);
    final emailController =
        TextEditingController(text: church['contact_email']);
    final aboutController = TextEditingController(text: church['about_church']);
    String? selectedStateId = church['state_id']?.toString();
    File? _selectedImage;
    bool _isUploading = false;

    // Location variables - initialize with existing data
    double? _selectedLat = church['map_lat'] != null
        ? double.tryParse(church['map_lat'].toString())
        : null;
    double? _selectedLng = church['map_lng'] != null
        ? double.tryParse(church['map_lng'].toString())
        : null;
    String? _selectedAddress = church['address'];
    bool _isGettingLocation = false;
    bool _isReverseGeocoding = false;

    final existingImageUrl = _getImageUrl(church['image']);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            // Function to get current location
            Future<void> _getCurrentLocation() async {
              setState(() => _isGettingLocation = true);

              try {
                // Check if location services are enabled
                bool serviceEnabled =
                    await Geolocator.isLocationServiceEnabled();
                if (!serviceEnabled) {
                  _showSnackbar(
                    _t('Please enable location services',
                        'Tafadhali wezesha huduma za eneo'),
                    isError: true,
                  );
                  setState(() => _isGettingLocation = false);
                  return;
                }

                // Check and request location permissions
                LocationPermission permission =
                    await Geolocator.checkPermission();
                if (permission == LocationPermission.denied) {
                  permission = await Geolocator.requestPermission();
                  if (permission == LocationPermission.denied) {
                    _showSnackbar(
                      _t('Location permissions are required',
                          'Ruhusa za eneo zinahitajika'),
                      isError: true,
                    );
                    setState(() => _isGettingLocation = false);
                    return;
                  }
                }

                if (permission == LocationPermission.deniedForever) {
                  _showSnackbar(
                    _t('Location permissions are permanently denied. Please enable them in settings.',
                        'Ruhusa za eneo zimekataliwa kabisa. Tafadhali ziwezeshe katika mipangilio.'),
                    isError: true,
                  );
                  setState(() => _isGettingLocation = false);
                  return;
                }

                // Get current position
                Position position = await Geolocator.getCurrentPosition(
                  desiredAccuracy: LocationAccuracy.best,
                );

                setState(() {
                  _selectedLat = position.latitude;
                  _selectedLng = position.longitude;
                });

                // Get address from coordinates
                setState(() => _isReverseGeocoding = true);
                try {
                  List<Placemark> placemarks = await placemarkFromCoordinates(
                    position.latitude,
                    position.longitude,
                  );

                  if (placemarks.isNotEmpty) {
                    Placemark place = placemarks.first;
                    String address = '';

                    if (place.street != null && place.street!.isNotEmpty) {
                      address += place.street!;
                    }
                    if (place.locality != null && place.locality!.isNotEmpty) {
                      if (address.isNotEmpty) address += ', ';
                      address += place.locality!;
                    }
                    if (place.administrativeArea != null &&
                        place.administrativeArea!.isNotEmpty) {
                      if (address.isNotEmpty) address += ', ';
                      address += place.administrativeArea!;
                    }
                    if (place.country != null && place.country!.isNotEmpty) {
                      if (address.isNotEmpty) address += ', ';
                      address += place.country!;
                    }

                    setState(() => _selectedAddress = address);
                    addressController.text = address;
                  }
                } catch (e) {
                  print('Reverse geocoding error: $e');
                  // Continue without address
                } finally {
                  setState(() => _isReverseGeocoding = false);
                }

                _showSnackbar(
                  _t('Location fetched successfully',
                      'Eneo limepatikana kikamilifu'),
                  isError: false,
                );
              } catch (e) {
                print('Location error: $e');
                _showSnackbar(
                  _t('Failed to get location: ${e.toString()}',
                      'Imeshindwa kupata eneo: ${e.toString()}'),
                  isError: true,
                );
              } finally {
                setState(() => _isGettingLocation = false);
              }
            }

            // Function to open map picker
            Future<void> _showMapPicker() async {
              final initialLat =
                  _selectedLat ?? -6.7924; // Default: Dar es Salaam
              final initialLng = _selectedLng ?? 39.2083;

              final result = await showModalBottomSheet<Map<String, dynamic>>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) {
                  return MapPickerBottomSheet(
                    initialLat: initialLat,
                    initialLng: initialLng,
                    primaryColor: _primaryColor,
                    secondaryBackground: _secondaryBackground,
                    textPrimary: _textPrimary,
                    textSecondary: _textSecondary,
                    borderColor: _borderColor,
                    isSwahili: _isSwahili,
                  );
                },
              );

              if (result != null) {
                setState(() {
                  _selectedLat = result['lat'];
                  _selectedLng = result['lng'];
                  _selectedAddress = result['address'];
                });

                if (_selectedAddress != null && _selectedAddress!.isNotEmpty) {
                  addressController.text = _selectedAddress!;
                }
              }
            }

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.95,
              ),
              decoration: BoxDecoration(
                color: _secondaryBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _primaryBackground,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _t('Edit Church Info', 'Hariri Taarifa za Kanisa'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: _textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Church Image
                          Center(
                            child: GestureDetector(
                              onTap: () async {
                                final pickedFile = await _picker.pickImage(
                                  source: ImageSource.gallery,
                                  imageQuality: 85,
                                );
                                if (pickedFile != null) {
                                  setState(() =>
                                      _selectedImage = File(pickedFile.path));
                                }
                              },
                              child: Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: _primaryColor.withOpacity(0.1),
                                  border: Border.all(color: _borderColor),
                                  image: _selectedImage != null
                                      ? DecorationImage(
                                          image: FileImage(_selectedImage!),
                                          fit: BoxFit.cover,
                                        )
                                      : existingImageUrl != null
                                          ? DecorationImage(
                                              image: NetworkImage(
                                                  existingImageUrl!),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                ),
                                child: _selectedImage == null &&
                                        existingImageUrl == null
                                    ? Icon(Icons.add_a_photo,
                                        size: 40, color: _primaryColor)
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Church Name
                          TextFormField(
                            controller: nameController,
                            decoration: InputDecoration(
                              labelText:
                                  '${_t('Church Name', 'Jina la Kanisa')} *',
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // State/Province Dropdown
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _t('Province', 'Jimbo'),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _showStateDropdown(
                                    context, selectedStateId, (value) {
                                  setState(() => selectedStateId = value);
                                }),
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: _secondaryBackground,
                                    borderRadius:
                                        BorderRadius.circular(_kBorderRadius),
                                    border: Border.all(color: _borderColor),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          selectedStateId != null
                                              ? _states.firstWhere(
                                                  (s) =>
                                                      s['id'].toString() ==
                                                      selectedStateId,
                                                  orElse: () => {'name': ''},
                                                )['name']
                                              : _t('Tap to select',
                                                  'Bonyeza kuchagua'),
                                          style: TextStyle(
                                            color: selectedStateId != null
                                                ? _textPrimary
                                                : _textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: _textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Phone
                          TextFormField(
                            controller: phoneController,
                            decoration: InputDecoration(
                              labelText: _t('Phone', 'Simu'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 12),

                          // Email
                          TextFormField(
                            controller: emailController,
                            decoration: InputDecoration(
                              labelText: _t('Email', 'Barua Pepe'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 12),

                          // About Church
                          TextFormField(
                            controller: aboutController,
                            decoration: InputDecoration(
                              labelText: _t('About Church', 'Kuhusu Kanisa'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 20),

                          // ========== LOCATION SECTION ==========
                          Text(
                            _t('Location', 'Eneo'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _t('Set the exact location of the church for maps and navigation',
                                'Weka eneo halisi la kanisa kwa ajili ya ramani na uelekezaji'),
                            style: TextStyle(
                              fontSize: 13,
                              color: _textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Location Actions
                          Row(
                            children: [
                              Expanded(
                                child: _ModernButton(
                                  text: _t('Use Current Location',
                                      'Tumia Eneo la Sasa'),
                                  onPressed: _isGettingLocation
                                      ? null
                                      : _getCurrentLocation,
                                  backgroundColor: _secondaryBackground,
                                  textColor: _primaryColor,
                                  icon: Icons.my_location,
                                  isLoading: _isGettingLocation,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _ModernButton(
                                  text:
                                      _t('Pick on Map', 'Chagua kwenye Ramani'),
                                  onPressed: _showMapPicker,
                                  backgroundColor:
                                      _primaryColor.withOpacity(0.1),
                                  textColor: _primaryColor,
                                  icon: Icons.map,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Address Field (can be manually edited)
                          TextFormField(
                            controller: addressController,
                            decoration: InputDecoration(
                              labelText: _t('Address', 'Anwani'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                              suffixIcon: _isReverseGeocoding
                                  ? Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: _primaryColor,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                            maxLines: 2,
                            onChanged: (value) {
                              setState(() => _selectedAddress = value);
                            },
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _t('You can also type the address manually',
                                'Unaweza pia kuandika anwani mwenyewe'),
                            style: TextStyle(
                              fontSize: 12,
                              color: _textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Show selected location if any
                          if (_selectedLat != null && _selectedLng != null)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: _successColor.withOpacity(0.05),
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                border: Border.all(
                                    color: _successColor.withOpacity(0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.check_circle,
                                              size: 18, color: _successColor),
                                          const SizedBox(width: 8),
                                          Text(
                                            _t('Location Set',
                                                'Eneo Limewekwa'),
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: _successColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: Icon(Icons.map,
                                                size: 18, color: _infoColor),
                                            onPressed: () {
                                              final url =
                                                  'https://www.google.com/maps/search/?api=1&query=$_selectedLat,$_selectedLng';
                                              launchUrl(Uri.parse(url));
                                            },
                                            tooltip: _t('Open in Google Maps',
                                                'Fungua kwenye Google Maps'),
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.clear,
                                                size: 18, color: _dangerColor),
                                            onPressed: () {
                                              setState(() {
                                                _selectedLat = null;
                                                _selectedLng = null;
                                                _selectedAddress = null;
                                                addressController.clear();
                                              });
                                            },
                                            tooltip: _t(
                                                'Clear location', 'Futa eneo'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  if (_selectedAddress != null &&
                                      _selectedAddress!.isNotEmpty)
                                    Text(
                                      _selectedAddress!,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: _textPrimary,
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_t('Coordinates', 'Vigezo')}: ${_selectedLat!.toStringAsFixed(6)}, ${_selectedLng!.toStringAsFixed(6)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          if (_selectedLat == null || _selectedLng == null)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: _warningColor.withOpacity(0.05),
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                border: Border.all(
                                    color: _warningColor.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.warning,
                                      size: 18, color: _warningColor),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _t('No location set. Adding a location helps members find your church.',
                                          'Hakuna eneo lililowekwa. Kuongeza eneo kunasaidia wanachama kukupata kanisa lako.'),
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: _warningColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 24),

                          // Save Button
                          _ModernButton(
                            text: _t('Save Changes', 'Hifadhi Mabadiliko'),
                            onPressed: _isUploading
                                ? null
                                : () async {
                                    if (nameController.text.isEmpty) {
                                      _showSnackbar(
                                        _t('Church name is required',
                                            'Jina la kanisa linahitajika'),
                                        isError: true,
                                      );
                                      return;
                                    }

                                    setState(() => _isUploading = true);

                                    try {
                                      String? imageData;
                                      if (_selectedImage != null) {
                                        imageData = await _uploadImage(
                                          _selectedImage!,
                                          bucket: 'church-images',
                                          entityType: 'church',
                                          entityId: widget.churchId.toString(),
                                        );
                                      } else if (existingImageUrl != null &&
                                          church['image'] != null) {
                                        imageData = church['image'];
                                      }

                                      final updateData = {
                                        'name': nameController.text,
                                        'state_id': selectedStateId != null
                                            ? int.parse(selectedStateId!)
                                            : null,
                                        'address':
                                            addressController.text.isEmpty
                                                ? null
                                                : addressController.text,
                                        'contact_phone':
                                            phoneController.text.isEmpty
                                                ? null
                                                : phoneController.text,
                                        'contact_email':
                                            emailController.text.isEmpty
                                                ? null
                                                : emailController.text,
                                        'about_church':
                                            aboutController.text.isEmpty
                                                ? null
                                                : aboutController.text,
                                        'map_lat': _selectedLat,
                                        'map_lng': _selectedLng,
                                        if (imageData != null)
                                          'image': imageData,
                                        'updated_at':
                                            DateTime.now().toIso8601String(),
                                      };

                                      await supabase
                                          .from('churches')
                                          .update(updateData)
                                          .eq('id', widget.churchId);

                                      await _loadChurchData();
                                      _showSnackbar(
                                        _t('Church information updated successfully',
                                            'Taarifa za kanisa zimesasishwa kikamilifu'),
                                      );
                                      Navigator.pop(context);
                                    } catch (e) {
                                      _showSnackbar(
                                        '${_t('Failed to update', 'Imeshindwa kusasisha')}: $e',
                                        isError: true,
                                      );
                                    } finally {
                                      setState(() => _isUploading = false);
                                    }
                                  },
                            backgroundColor: _primaryColor,
                            textColor: Colors.white,
                            isFullWidth: true,
                            isLoading: _isUploading,
                          ),
                        ],
                      ),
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

  void _showStateDropdown(BuildContext context, String? selectedStateId,
      Function(String?) onChanged) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Select Province', 'Chagua Jimbo'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Items List
              Expanded(
                child: ListView.builder(
                  itemCount: _states.length,
                  itemBuilder: (context, index) {
                    final state = _states[index];
                    final isSelected =
                        state['id'].toString() == selectedStateId;

                    return ListTile(
                      title: Text(
                        state['name'],
                        style: TextStyle(
                          color: isSelected ? _primaryColor : _textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      leading: Radio<String>(
                        value: state['id'].toString(),
                        groupValue: selectedStateId,
                        onChanged: (value) {
                          onChanged(value);
                          Navigator.pop(context);
                        },
                        activeColor: _primaryColor,
                      ),
                      onTap: () {
                        onChanged(state['id'].toString());
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickActions() {
    final quickActions = <Widget>[
      // Edit Church Info
      if (canEditChurchInfo)
        _ChipButton(
          text: _t('Edit Church Info', 'Hariri Taarifa za Kanisa'),
          onTap: _showEditChurchBottomSheet,
          color: _primaryColor,
          backgroundColor: _primaryColor.withOpacity(0.1),
        ),

      // App Access (Roles & Permissions)
      if (canViewRolesAndPermissions &&
          widget.onManageRolesAndPermissions != null)
        _ChipButton(
          text: _t('App Access', 'Ufikiaji wa Programu'),
          onTap: widget.onManageRolesAndPermissions!,
          color: const Color(0xFF673AB7),
          backgroundColor: const Color(0xFF673AB7).withOpacity(0.1),
        ),

      // Create Family
      if (canCreateFamily)
        _ChipButton(
          text: _t('Create Family', 'Unda Familia'),
          onTap: () => _showCreateEntityBottomSheet('family'),
          color: const Color(0xFF9C27B0),
          backgroundColor: const Color(0xFF9C27B0).withOpacity(0.1),
        ),

      // Add Member
      if (canCreateMember)
        _ChipButton(
          text: _t('Add Member', 'Ongeza Mshirika'),
          onTap: _showAddMemberBottomSheet,
          color: _successColor,
          backgroundColor: _successColor.withOpacity(0.1),
        ),

      // Add Visitor
      if (canCreateVisitor)
        _ChipButton(
          text: _t('Add Visitor', 'Ongeza Mgeni'),
          onTap: _showAddVisitorBottomSheet,
          color: _infoColor,
          backgroundColor: _infoColor.withOpacity(0.1),
        ),

      // Create Cell
      if (canCreateCell)
        _ChipButton(
          text: _t('Create Seli', 'Unda Seli'),
          onTap: () => _showCreateEntityBottomSheet('cell'),
          color: _infoColor,
          backgroundColor: _infoColor.withOpacity(0.1),
        ),

      // Create Group
      if (canCreateGroup)
        _ChipButton(
          text: _t('Create Group', 'Unda Kikundi'),
          onTap: () => _showCreateEntityBottomSheet('group'),
          color: _warningColor,
          backgroundColor: _warningColor.withOpacity(0.1),
        ),

      // Create Department
      if (canCreateDepartment)
        _ChipButton(
          text: _t('Create Department', 'Unda Idara'),
          onTap: () => _showCreateEntityBottomSheet('department'),
          color: _successColor,
          backgroundColor: _successColor.withOpacity(0.1),
        ),

      // Assign Leader
      if (canAssignLeader)
        _ChipButton(
          text: _t('Assign Leader', 'Toa Kiongozi'),
          onTap: _showLeadershipSelectionBottomSheet,
          color: _primaryColor,
          backgroundColor: _primaryColor.withOpacity(0.1),
        ),
    ];

    if (quickActions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t('Quick Actions', 'Vitendo Vya Haraka'),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: quickActions,
        ),
      ],
    );
  }

  Widget _buildAdditionalButtons() {
    final buttons = <Widget>[
      if (widget.onclickStatesExplore != null)
        _ChipButton(
          text: _t('Explore Provinces', 'Vinjari Majimbo'),
          onTap: () async {
            await widget.onclickStatesExplore!(_churchData?['state_id']);
          },
          color: _infoColor,
          backgroundColor: _infoColor.withOpacity(0.1),
        ),
      if (widget.onclickNational != null)
        _ChipButton(
          text: _t('Explore Nation', 'Vinjari Taifa'),
          onTap: () async {
            await widget.onclickNational!();
          },
          color: _primaryColor,
          backgroundColor: _primaryColor.withOpacity(0.1),
        ),
    ];

    if (buttons.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t('Explore', 'Chunguza'),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: buttons,
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t('Statistics', 'Takwimu'),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.2,
          ),
          itemCount: 6,
          itemBuilder: (context, index) {
            switch (index) {
              case 0:
                return _StatCard(
                  value: _stats['totalMembers'].toString(),
                  label: _t('Members', 'Washirika'),
                  color: _primaryColor,
                  backgroundColor: _secondaryBackground,
                  borderColor: _borderColor,
                  onTap: () =>
                      _tabController.animateTo(2), // Members tab (index 2)
                );
              case 1:
                return _StatCard(
                  value: _stats['totalLeaders'].toString(),
                  label: _t('Leaders', 'Viongozi'),
                  color: _successColor,
                  backgroundColor: _secondaryBackground,
                  borderColor: _borderColor,
                  onTap: () =>
                      _tabController.animateTo(1), // Leadership tab (index 1)
                );
              case 2:
                return _StatCard(
                  value: _stats['totalCells'].toString(),
                  label: _t('Seli', 'Seli'),
                  color: _infoColor,
                  backgroundColor: _secondaryBackground,
                  borderColor: _borderColor,
                  onTap: () =>
                      _tabController.animateTo(4), // Cells tab (index 4)
                );
              case 3:
                return _StatCard(
                  value: _stats['totalGroups'].toString(),
                  label: _t('Groups', 'Makundi'),
                  color: _warningColor,
                  backgroundColor: _secondaryBackground,
                  borderColor: _borderColor,
                  onTap: () =>
                      _tabController.animateTo(5), // Groups tab (index 5)
                );
              case 4:
                return _StatCard(
                  value: _stats['totalDepartments'].toString(),
                  label: _t('Departments', 'Idara'),
                  color: _successColor,
                  backgroundColor: _secondaryBackground,
                  borderColor: _borderColor,
                  onTap: () =>
                      _tabController.animateTo(6), // Departments tab (index 6)
                );
              case 5:
                return _StatCard(
                  value: _stats['totalFamilies'].toString(),
                  label: _t('Families', 'Familia'),
                  color: _primaryColor,
                  backgroundColor: _secondaryBackground,
                  borderColor: _borderColor,
                  onTap: () =>
                      _tabController.animateTo(3), // Families tab (index 3)
                );
              default:
                return const SizedBox();
            }
          },
        ),
      ],
    );
  }

// ========== LEADERSHIP TAB ==========
  Widget _buildLeadershipTab() {
    // Define only the categories we want to show
    final Map<String, String> churchCategories = {
      '1': _t('Pastors', 'Wachungaji'),
      '2': _t('Elders', 'Wazee'),
      '3': _t('Deacons', 'Mashemasi'),
      '5': _t('Departments', 'Idara'),
      '6': _t('Groups', 'Makundi'),
      '7': _t('Cells', 'Seli'),
      'family': _t('Families', 'Familia'),
    };

    // Default to Pastors category
    String selectedCategory = '1';

    // Create a ScrollController for the category chips
    final ScrollController _categoryScrollController = ScrollController();

    return StatefulBuilder(
      builder: (context, setState) {
        // Helper method to get level rank for sorting
        int _getLevelRank(String levelCode) {
          switch (levelCode) {
            case 'church':
              return 4;
            case 'department':
              return 3;
            case 'group':
              return 2;
            case 'cell':
              return 1;
            case 'family':
              return 0;
            default:
              return 0;
          }
        }

        // Method to load family heads from family_members table
        Future<List<Map<String, dynamic>>> _loadFamilyHeads() async {
          try {
            final response = await supabase.from('family_members').select('''
            *,
            users!inner(
              id,
              first_name,
              last_name,
              email,
              phone_number,
              profile_image,
              is_verified
            ),
            families!inner(
              id,
              name,
              church_id
            )
          ''').eq('is_head', true).eq('families.church_id', widget.churchId);

            final familyHeads = (response as List).cast<Map<String, dynamic>>();

            return familyHeads.map((head) {
              final user = head['users'] as Map<String, dynamic>;
              final family = head['families'] as Map<String, dynamic>;

              return {
                'leadership_level_code': 'family',
                'entity_id': family['id'],
                'user_id': user['id'],
                'first_name': user['first_name'],
                'last_name': user['last_name'],
                'email': user['email'],
                'phone_number': user['phone_number'],
                'profile_image': user['profile_image'],
                'is_verified': user['is_verified'],
                'title': _t('Family Head', 'Kiongozi wa Familia'),
                'family_name': family['name'],
                'is_family_head': true,
                'rank': 0,
              };
            }).toList();
          } catch (e) {
            print('Error loading family heads: $e');
            return [];
          }
        }

        // Get all roles for a specific category
        List<Map<String, dynamic>> getRolesForCategory(String categoryId) {
          return _leadershipRoles
              .where((role) => role['category_id'].toString() == categoryId)
              .toList();
        }

        // Filter leaders based on selected category
        Future<List<Map<String, dynamic>>> getFilteredLeaders() async {
          // For family (special category)
          if (selectedCategory == 'family') {
            final familyHeads = await _loadFamilyHeads();
            final leadershipFamilyHeads =
                _leadershipAssignments.where((leader) {
              return leader['leadership_level_code'] == 'family';
            }).toList();
            return [...familyHeads, ...leadershipFamilyHeads];
          }

          // For all other categories (1, 2, 3, 5, 6, 7)
          // Get all roles in this category
          final categoryRoles = getRolesForCategory(selectedCategory);

          if (categoryRoles.isEmpty) {
            return [];
          }

          // Get leaders assigned to these roles
          final leaders = _leadershipAssignments.where((leader) {
            final roleId = leader['leadership_role_id']?.toString();
            if (roleId == null) return false;

            // Check if this role belongs to the selected category
            return categoryRoles.any((role) => role['id'].toString() == roleId);
          }).toList();

          return leaders;
        }

        // Get category display name
        String getCategoryDisplayName(String categoryId) {
          return churchCategories[categoryId] ?? categoryId;
        }

        // Get section title based on selected category
        String getSectionTitle() {
          switch (selectedCategory) {
            case '1':
              return _t('Pastoral Leaders', 'Wachungaji');
            case '2':
              return _t('Church Elders', 'Wazee');
            case '3':
              return _t('Deacons', 'Mashemasi');
            case '5':
              return _t('Department Leaders', 'Viongozi wa Idara');
            case '6':
              return _t('Group Leaders', 'Viongozi wa Makundi');
            case '7':
              return _t('Cell Leaders', 'Viongozi wa Seli');
            case 'family':
              return _t('Family Heads', 'Wakuu wa Familia');
            default:
              return _t('Leaders', 'Viongozi');
          }
        }

        // State for loading
        List<Map<String, dynamic>> filteredLeaders = [];
        bool isLoading = false;

        // Load leaders
        Future<void> loadLeaders() async {
          setState(() => isLoading = true);
          try {
            final leaders = await getFilteredLeaders();

            leaders.sort((a, b) {
              final rankA = a['rank'] ?? 0;
              final rankB = b['rank'] ?? 0;
              if (rankB != rankA) return rankB.compareTo(rankA);
              final levelA = a['leadership_level_code'] ?? '';
              final levelB = b['leadership_level_code'] ?? '';
              return _getLevelRank(levelB).compareTo(_getLevelRank(levelA));
            });

            setState(() {
              filteredLeaders = leaders;
              isLoading = false;
            });
          } catch (e) {
            print('Error loading leaders: $e');
            setState(() {
              filteredLeaders = [];
              isLoading = false;
            });
          }
        }

        // Initialize
        WidgetsBinding.instance.addPostFrameCallback((_) {
          loadLeaders();
        });

        // Function to scroll to selected chip
        void scrollToSelectedChip(int index) {
          final screenWidth = MediaQuery.of(context).size.width;
          final chipWidth = 80.0;
          final scrollPosition =
              (chipWidth * index) - (screenWidth / 2) + (chipWidth / 2);

          _categoryScrollController.animateTo(
            scrollPosition.clamp(
                0.0, _categoryScrollController.position.maxScrollExtent),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }

        // Group leaders by entity for department/group/cell categories
        Map<String, List<Map<String, dynamic>>> groupLeadersByEntity(
            List<Map<String, dynamic>> leaders) {
          final Map<String, List<Map<String, dynamic>>> grouped = {};

          for (final leader in leaders) {
            final entityId = leader['entity_id']?.toString();
            final entityName = leader[selectedCategory == '5'
                ? 'department_name'
                : selectedCategory == '6'
                    ? 'group_name'
                    : 'cell_name'];

            if (entityId != null && entityName != null) {
              final key = '$entityId|$entityName';
              if (!grouped.containsKey(key)) {
                grouped[key] = [];
              }
              grouped[key]!.add(leader);
            }
          }

          return grouped;
        }

        return RefreshIndicator(
          onRefresh: () async {
            await _loadLeadershipAssignments();
            await loadLeaders();
          },
          color: _primaryColor,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (canAssignLeader)
                  Align(
                    alignment: Alignment.centerRight,
                    child: _ModernButton(
                      text: _t('Assign Leader', 'Toa Kiongozi'),
                      onPressed: _showLeadershipSelectionBottomSheet,
                      backgroundColor: _primaryColor,
                      textColor: Colors.white,
                      icon: Icons.add,
                    ),
                  ),
                const SizedBox(height: 16),

                // Category Chips - Smaller and scrollable
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _t('Leadership Categories', 'Aina za Uongozi'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 36,
                      child: ListView.builder(
                        controller: _categoryScrollController,
                        scrollDirection: Axis.horizontal,
                        itemCount: churchCategories.length,
                        itemBuilder: (context, index) {
                          final entry =
                              churchCategories.entries.toList()[index];
                          final isSelected = selectedCategory == entry.key;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedCategory = entry.key;
                                scrollToSelectedChip(index);
                                loadLeaders();
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? _primaryColor
                                    : _primaryColor.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? _primaryColor
                                      : _primaryColor.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                entry.value,
                                style: TextStyle(
                                  color:
                                      isSelected ? Colors.white : _primaryColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),

                // Loading state
                if (isLoading)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: CircularProgressIndicator(color: _primaryColor),
                    ),
                  ),

                // Display leaders for selected category
                if (!isLoading && filteredLeaders.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Section Title
                      Text(
                        getSectionTitle(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Different layouts based on category
                      if (['1', '2', '3'].contains(selectedCategory))
                        // Pastors, Elders, Deacons - Detailed cards
                        ...filteredLeaders
                            .map((leader) => _buildChurchLeaderCard(leader)),

                      if (['5', '6', '7'].contains(selectedCategory))
                        // Departments, Groups, Cells - Entity grouped cards
                        ..._buildEntityGroupedCards(filteredLeaders),

                      if (selectedCategory == 'family')
                        // Families - Grid layout
                        _buildFamilyGrid(filteredLeaders),
                    ],
                  ),

                // Empty State
                if (!isLoading && filteredLeaders.isEmpty)
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.workspace_premium_outlined,
                            size: 64, color: _textSecondary),
                        const SizedBox(height: 16),
                        Text(
                          '${_t('No', 'Hakuna')} ${getCategoryDisplayName(selectedCategory).toLowerCase()} ${_t('leaders', 'viongozi')}',
                          style: TextStyle(color: _textSecondary),
                        ),
                        if (canAssignLeader)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: _ModernButton(
                              text:
                                  '${_t('Assign', 'Toa')} ${getCategoryDisplayName(selectedCategory)}',
                              onPressed: () {
                                if (selectedCategory == '7') {
                                  _showEntityListForLeadership('cell');
                                } else if (selectedCategory == '6') {
                                  _showEntityListForLeadership('group');
                                } else if (selectedCategory == '5') {
                                  _showEntityListForLeadership('department');
                                } else if (selectedCategory == 'family') {
                                  _showEntityListForLeadership('family');
                                } else if (['1', '2', '3']
                                    .contains(selectedCategory)) {
                                  _showChurchRoleSelection();
                                }
                              },
                              backgroundColor: _primaryColor,
                              textColor: Colors.white,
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
  }

// ========== DIFFERENT LAYOUTS FOR DIFFERENT CATEGORIES ==========

// 1. Detailed card for Pastors, Elders, Deacons
  Widget _buildChurchLeaderCard(Map<String, dynamic> leader) {
    final fullName = '${leader['first_name']} ${leader['last_name']}';
    final roleName = leader['leadership_role_name'] ??
        leader['title'] ??
        _t('Leader', 'Kiongozi');
    final isVerified = leader['is_verified'] == true;
    final isSeniorPastor = leader['leadership_role_code'] == 'senior_pastor';
    final imageUrl = _getImageUrl(leader['profile_image']);

    return _buildModernCard(
      backgroundColor: _secondaryBackground,
      borderColor: _borderColor,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Profile Image
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _primaryColor.withOpacity(0.1),
              image: imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: imageUrl == null
                ? Icon(Icons.person, size: 30, color: _primaryColor)
                : null,
          ),
          const SizedBox(width: 16),

          // Leader Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        fullName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Badges
                    Row(
                      children: [
                        if (isVerified && widget.verifiedBadge != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: widget.verifiedBadge!,
                          ),
                        if (isSeniorPastor && widget.seniorPastorBadge != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: widget.seniorPastorBadge!,
                          ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                // Role
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    roleName,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _primaryColor,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Contact info if available
                if (leader['email'] != null)
                  Row(
                    children: [
                      Icon(Icons.email, size: 12, color: _textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          leader['email'],
                          style: TextStyle(
                            fontSize: 12,
                            color: _textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                if (leader['phone_number'] != null)
                  Row(
                    children: [
                      Icon(Icons.phone, size: 12, color: _textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          leader['phone_number'],
                          style: TextStyle(
                            fontSize: 12,
                            color: _textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

// 2. Entity grouped cards for Departments, Groups, Cells
  List<Widget> _buildEntityGroupedCards(List<Map<String, dynamic>> leaders) {
    // Group leaders by entity
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (final leader in leaders) {
      String entityName;
      String entityKey;

      if (leader['leadership_level_code'] == 'department') {
        entityName = leader['department_name'] ?? _t('Department', 'Idara');
        entityKey = 'department_${leader['entity_id']}';
      } else if (leader['leadership_level_code'] == 'group') {
        entityName = leader['group_name'] ?? _t('Group', 'Kikundi');
        entityKey = 'group_${leader['entity_id']}';
      } else {
        entityName = leader['cell_name'] ?? _t('Cell', 'Seli');
        entityKey = 'cell_${leader['entity_id']}';
      }

      if (!grouped.containsKey(entityKey)) {
        grouped[entityKey] = [];
      }
      grouped[entityKey]!.add(leader);
    }

    // Create cards for each entity
    return grouped.entries.map((entry) {
      final entityKey = entry.key;
      final entityLeaders = entry.value;
      final firstLeader = entityLeaders.first;
      final entityName = firstLeader['leadership_level_code'] == 'department'
          ? firstLeader['department_name'] ?? _t('Department', 'Idara')
          : firstLeader['leadership_level_code'] == 'group'
              ? firstLeader['group_name'] ?? _t('Group', 'Kikundi')
              : firstLeader['cell_name'] ?? _t('Cell', 'Seli');

      return _buildModernCard(
        backgroundColor: _secondaryBackground,
        borderColor: _borderColor,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Entity Name
            Text(
              entityName,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // Leaders in a row
            if (entityLeaders.isEmpty)
              Text(
                _t('No leaders assigned', 'Hakuna viongozi waliotajwa'),
                style: TextStyle(
                  fontSize: 14,
                  color: _textSecondary,
                ),
              )
            else
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: entityLeaders.map((leader) {
                    final fullName =
                        '${leader['first_name']} ${leader['last_name']}';
                    final imageUrl = _getImageUrl(leader['profile_image']);
                    final isVerified = leader['is_verified'] == true;

                    return Container(
                      margin: const EdgeInsets.only(right: 12),
                      child: Column(
                        children: [
                          // Small profile image
                          Stack(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _primaryColor.withOpacity(0.1),
                                  image: imageUrl != null
                                      ? DecorationImage(
                                          image: NetworkImage(imageUrl),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: imageUrl == null
                                    ? Icon(Icons.person,
                                        size: 20, color: _primaryColor)
                                    : null,
                              ),
                              if (isVerified && widget.verifiedBadge != null)
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: widget.verifiedBadge!,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),

                          // Name (truncated)
                          SizedBox(
                            width: 60,
                            child: Text(
                              fullName.split(' ').first,
                              style: TextStyle(
                                fontSize: 10,
                                color: _textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      );
    }).toList();
  }

// 3. Grid layout for Families
  Widget _buildFamilyGrid(List<Map<String, dynamic>> familyHeads) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: familyHeads.length,
      itemBuilder: (context, index) {
        final head = familyHeads[index];
        final fullName = '${head['first_name']} ${head['last_name']}';
        final familyName = head['family_name'] ?? _t('Family', 'Familia');
        final imageUrl = _getImageUrl(head['profile_image']);

        return _buildModernCard(
          backgroundColor: _secondaryBackground,
          borderColor: _borderColor,
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Family Icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _primaryColor.withOpacity(0.1),
                ),
                child:
                    Icon(Icons.family_restroom, size: 24, color: _primaryColor),
              ),
              const SizedBox(height: 8),

              // Family Name
              Text(
                familyName,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Head of Family
              Text(
                fullName,
                style: TextStyle(
                  fontSize: 12,
                  color: _textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLeaderCard(Map<String, dynamic> leader,
      {int? entityId, String? entityType}) {
    final fullName = '${leader['first_name']} ${leader['last_name']}';
    final role = leader['leadership_role_name'] ?? leader['title'] ?? 'Leader';
    final startDate = leader['start_date'] != null
        ? DateFormat('yyyy-MM-dd').format(DateTime.parse(leader['start_date']))
        : null;
    final rank = leader['rank'] ?? 0;

    String? entityName;

    if (entityId != null && entityType != null) {
      switch (entityType) {
        case 'cell':
          entityName = _cells.firstWhere(
            (c) => c['id'] == entityId,
            orElse: () => {'name': ''},
          )['name'];
          break;
        case 'group':
          entityName = _groups.firstWhere(
            (g) => g['id'] == entityId,
            orElse: () => {'name': ''},
          )['name'];
          break;
        case 'department':
          entityName = _departments.firstWhere(
            (d) => d['id'] == entityId,
            orElse: () => {'name': ''},
          )['name'];
          break;
        case 'family':
          entityName = _families.firstWhere(
            (f) => f['id'] == entityId,
            orElse: () => {'name': ''},
          )['name'];
          break;
      }
    }

    // Get rank display text
    String rankText = '';
    if (rank >= 80) {
      rankText = _t('Senior', 'Mwandamizi');
    } else if (rank >= 60) {
      rankText = _t('Pastoral', 'Uchungaji');
    } else if (rank >= 50) {
      rankText = _t('Elder', 'Mzee');
    } else if (rank >= 40) {
      rankText = _t('Deacon', 'Shemshi');
    } else if (rank >= 30) {
      rankText = _t('Department', 'Idara');
    } else if (rank >= 20) {
      rankText = _t('Group', 'Kikundi');
    } else {
      rankText = _t('Cell', 'Seli');
    }

    return _buildModernCard(
      backgroundColor: _secondaryBackground,
      borderColor: _borderColor,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar with rank indicator
              Stack(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _primaryColor.withOpacity(0.1),
                    ),
                    child: Icon(Icons.workspace_premium,
                        size: 24, color: _primaryColor),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _getRankColor(rank),
                        border:
                            Border.all(color: _secondaryBackground, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          rank.toString(),
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),

              // Leader Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            fullName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (rankText.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getRankColor(rank).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              rankText,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: _getRankColor(rank),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      role,
                      style: TextStyle(
                        fontSize: 13,
                        color: _textSecondary,
                      ),
                    ),
                    if (entityName != null && entityName.isNotEmpty)
                      Text(
                        entityName,
                        style: TextStyle(
                          fontSize: 12,
                          color: _infoColor,
                        ),
                      ),
                    if (startDate != null)
                      Text(
                        '${_t('Since', 'Tangu')} $startDate',
                        style: TextStyle(
                          fontSize: 12,
                          color: _textSecondary,
                        ),
                      ),
                  ],
                ),
              ),

              // Actions Menu
              if (canRemoveLeader || canEditLeader)
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: _textSecondary),
                  itemBuilder: (context) => _buildLeaderPopupMenuItems(leader),
                  onSelected: (value) => _handleLeaderMenuAction(value, leader),
                ),
            ],
          ),
        ],
      ),
    );
  }

// Helper method to get color based on rank
  Color _getRankColor(int rank) {
    if (rank >= 80) return Colors.red; // Senior roles
    if (rank >= 60) return Colors.orange; // Pastoral roles
    if (rank >= 50) return Colors.green; // Elder roles
    if (rank >= 40) return Colors.blue; // Deacon roles
    if (rank >= 30) return Colors.purple; // Department roles
    if (rank >= 20) return Colors.teal; // Group roles
    return Colors.grey; // Cell roles
  }

  List<PopupMenuEntry<String>> _buildLeaderPopupMenuItems(
      Map<String, dynamic> leader) {
    final items = <PopupMenuEntry<String>>[];

    if (canEditLeader) {
      items.add(
        PopupMenuItem(
          value: 'update_end_date',
          child: Row(
            children: [
              Icon(Icons.calendar_today, size: 20, color: _primaryColor),
              const SizedBox(width: 8),
              Text(_t('Update End Date', 'Sasisha Tarehe ya Mwisho')),
            ],
          ),
        ),
      );
    }

    if (canRemoveLeader) {
      items.add(
        PopupMenuItem(
          value: 'remove',
          child: Row(
            children: [
              Icon(Icons.delete, size: 20, color: _dangerColor),
              const SizedBox(width: 8),
              Text(_t('Remove', 'Ondoa'),
                  style: TextStyle(color: _dangerColor)),
            ],
          ),
        ),
      );
    }

    return items;
  }

  void _handleLeaderMenuAction(String action, Map<String, dynamic> leader) {
    switch (action) {
      case 'update_end_date':
        _updateLeaderEndDate(leader);
        break;
      case 'remove':
        _removeLeadership(leader);
        break;
    }
  }

  // ========== MEMBERS TAB ==========
  Widget _buildMembersTab() {
    final filteredMembers = _memberSearchQuery.isEmpty
        ? _members
        : _members.where((member) {
            final name =
                '${member['first_name']} ${member['last_name']}'.toLowerCase();
            final email = member['email']?.toLowerCase() ?? '';
            final phone = member['phone_number']?.toLowerCase() ?? '';
            return name.contains(_memberSearchQuery.toLowerCase()) ||
                email.contains(_memberSearchQuery.toLowerCase()) ||
                phone.contains(_memberSearchQuery.toLowerCase());
          }).toList();

    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(20),
          child: _ModernSearchBar(
            controller: _memberSearchController,
            hintText: _t('Search members...', 'Tafuta washirika...'),
            onChanged: (value) => setState(() => _memberSearchQuery = value),
            backgroundColor: _secondaryBackground,
            textColor: _textPrimary,
            borderColor: _borderColor,
          ),
        ),

        // Header with Count and Add Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${filteredMembers.length} ${_t('members', 'washirika')}',
                style: TextStyle(color: _textSecondary),
              ),
              if (canCreateMember)
                _ModernButton(
                  text: _t('Add Member', 'Ongeza Mshirika'),
                  onPressed: _showAddMemberBottomSheet,
                  backgroundColor: _primaryColor,
                  textColor: Colors.white,
                  icon: Icons.person_add,
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Members List
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadMembers,
            color: _primaryColor,
            child: filteredMembers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline,
                            size: 64, color: _textSecondary),
                        const SizedBox(height: 16),
                        Text(
                          _memberSearchQuery.isEmpty
                              ? _t('No members found',
                                  'Hakuna washirika waliopatikana')
                              : _t('No matching members',
                                  'Hakuna washirika wanaolingana'),
                          style: TextStyle(color: _textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filteredMembers.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          if (widget.onclickUser != null) {
                            widget.onclickUser!(filteredMembers[index]['id']);
                          }
                        },
                        child: _buildMemberListItem(filteredMembers[index]),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildMemberListItem(Map<String, dynamic> member) {
    final fullName = '${member['first_name']} ${member['last_name']}';
    final isVerified = member['is_verified'] == true;
    final isSeniorPastor = member['is_senior_pastor'] == true;
    final imageUrl = _getImageUrl(member['profile_image']);

    return _buildModernCard(
      backgroundColor: _secondaryBackground,
      borderColor: _borderColor,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _primaryColor.withOpacity(0.1),
              image: imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: imageUrl == null
                ? Icon(Icons.person, size: 30, color: _primaryColor)
                : null,
          ),
          const SizedBox(width: 16),

          // Member Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      fullName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (isVerified && widget.verifiedBadge != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: widget.verifiedBadge!,
                      ),
                    if (isSeniorPastor && widget.seniorPastorBadge != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: widget.seniorPastorBadge!,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                if (member['email'] != null)
                  Text(
                    member['email'],
                    style: TextStyle(
                      fontSize: 13,
                      color: _textSecondary,
                    ),
                  ),
                if (member['phone_number'] != null)
                  Text(
                    member['phone_number'],
                    style: TextStyle(
                      fontSize: 13,
                      color: _textSecondary,
                    ),
                  ),
                if (member['age_group_id'] != null)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _primaryBackground,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _ageGroups.firstWhere(
                          (ag) => ag['id'] == member['age_group_id'],
                          orElse: () => {'group_name': ''})['group_name'],
                      style: TextStyle(
                        fontSize: 11,
                        color: _textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Actions Menu
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: _textSecondary),
            itemBuilder: (context) => _buildMemberPopupMenuItems(member),
            onSelected: (value) => _handleMemberMenuAction(value, member),
          ),
        ],
      ),
    );
  }

  List<PopupMenuEntry<String>> _buildMemberPopupMenuItems(
      Map<String, dynamic> member) {
    final items = <PopupMenuEntry<String>>[];
    final isVerified = member['is_verified'] == true;
    final isCurrentUser = member['id'] == widget.userId;

    // View/Edit
    if (widget.onclickUser != null) {
      items.add(
        PopupMenuItem(
          value: 'view',
          child: Row(
            children: [
              Icon(Icons.visibility, size: 20, color: _primaryColor),
              const SizedBox(width: 8),
              Text(_t('View', 'Angalia')),
            ],
          ),
        ),
      );
    }

    if (canEditMember) {
      items.add(
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, size: 20, color: _primaryColor),
              const SizedBox(width: 8),
              Text(_t('Edit', 'Hariri')),
            ],
          ),
        ),
      );
    }

    // Verification
    if (canVerifyMember) {
      items.add(
        PopupMenuItem(
          value: 'verify',
          child: Row(
            children: [
              Icon(
                isVerified ? Icons.verified_outlined : Icons.verified,
                size: 20,
                color: _primaryColor,
              ),
              const SizedBox(width: 8),
              Text(isVerified
                  ? _t('Unverify', 'Batilisha Uthibitisho')
                  : _t('Verify', 'Thibitisha')),
            ],
          ),
        ),
      );
    }

    // Divider
    if (items.isNotEmpty) {
      items.add(const PopupMenuDivider());
    }

    // Attach to Entities
    items.addAll([
      PopupMenuItem(
        value: 'attach_cell',
        child: Row(
          children: [
            Icon(Icons.groups, size: 20, color: _primaryColor),
            const SizedBox(width: 8),
            Text(_t('Attach to Seli', 'Unganisha kwenye Seli')),
          ],
        ),
      ),
      PopupMenuItem(
        value: 'attach_department',
        child: Row(
          children: [
            Icon(Icons.business, size: 20, color: _primaryColor),
            const SizedBox(width: 8),
            Text(_t('Attach to Department', 'Unganisha kwenye Idara')),
          ],
        ),
      ),
      PopupMenuItem(
        value: 'attach_group',
        child: Row(
          children: [
            Icon(Icons.work, size: 20, color: _primaryColor),
            const SizedBox(width: 8),
            Text(_t('Attach to Group', 'Unganisha kwenye Kikundi')),
          ],
        ),
      ),
      PopupMenuItem(
        value: 'attach_family',
        child: Row(
          children: [
            Icon(Icons.family_restroom, size: 20, color: _primaryColor),
            const SizedBox(width: 8),
            Text(_t('Attach to Family', 'Unganisha kwenye Familia')),
          ],
        ),
      ),
    ]);

    // NB5: If current user, allow leaving entities
    if (isCurrentUser) {
      items.add(const PopupMenuDivider());
      items.add(
        PopupMenuItem(
          value: 'leave_entities',
          child: Row(
            children: [
              Icon(Icons.exit_to_app, size: 20, color: _warningColor),
              const SizedBox(width: 8),
              Text(_t('Leave Entities', 'Jitoe Katika Vikundi'),
                  style: TextStyle(color: _warningColor)),
            ],
          ),
        ),
      );
    }

    // Delete
    if (canDeleteMember) {
      items.add(const PopupMenuDivider());
      items.add(
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, size: 20, color: _dangerColor),
              const SizedBox(width: 8),
              Text(_t('Delete', 'Futa'), style: TextStyle(color: _dangerColor)),
            ],
          ),
        ),
      );
    }

    return items;
  }

  void _handleMemberMenuAction(String action, Map<String, dynamic> member) {
    switch (action) {
      case 'view':
        if (widget.onclickUser != null) {
          widget.onclickUser!(member['id']);
        }
        break;
      case 'edit':
        _showEditMemberBottomSheet(member);
        break;
      case 'verify':
        _verifyMember(member);
        break;
      case 'attach_cell':
        _attachMemberToEntity('cell', member);
        break;
      case 'attach_department':
        _attachMemberToEntity('department', member);
        break;
      case 'attach_group':
        _attachMemberToEntity('group', member);
        break;
      case 'attach_family':
        _attachMemberToEntity('family', member);
        break;
      case 'leave_entities':
        _showLeaveEntitiesDialog(member);
        break;
      case 'delete':
        _deleteMember(member);
        break;
    }
  }

  // ========== FAMILIES TAB ==========
  Widget _buildFamiliesTab() {
    return _buildEntitiesTab('family');
  }

  // ========== CELLS TAB ==========
  Widget _buildCellsTab() {
    return _buildEntitiesTab('cell');
  }

  // ========== GROUPS TAB ==========
  Widget _buildGroupsTab() {
    return _buildEntitiesTab('group');
  }

  // ========== DEPARTMENTS TAB ==========
  Widget _buildDepartmentsTab() {
    return _buildEntitiesTab('department');
  }

  // ========== ENTITY TABS ==========
  Widget _buildEntitiesTab(String entityType) {
    List<Map<String, dynamic>> entities;
    TextEditingController searchController;
    String searchQuery;
    String title;
    bool canCreate = false;
    String emptyMessage;

    switch (entityType) {
      case 'cell':
        entities = _cells;
        searchController = _cellSearchController;
        searchQuery = _cellSearchQuery;
        title = _t('Seli', 'Seli');
        canCreate = canCreateCell;
        emptyMessage = _t('No seli found', 'Hakuna seli zilizopatikana');
        break;
      case 'group':
        entities = _groups;
        searchController = _groupSearchController;
        searchQuery = _groupSearchQuery;
        title = _t('Groups', 'Makundi');
        canCreate = canCreateGroup;
        emptyMessage = _t('No groups found', 'Hakuna makundi yaliyopatikana');
        break;
      case 'department':
        entities = _departments;
        searchController = _departmentSearchController;
        searchQuery = _departmentSearchQuery;
        title = _t('Departments', 'Idara');
        canCreate = canCreateDepartment;
        emptyMessage =
            _t('No departments found', 'Hakuna idara zilizopatikana');
        break;
      case 'family':
        entities = _families;
        searchController = _familySearchController;
        searchQuery = _familySearchQuery;
        title = _t('Families', 'Familia');
        canCreate = canCreateFamily;
        emptyMessage = _t('No families found', 'Hakuna familia zilizopatikana');
        break;
      default:
        entities = [];
        searchController = TextEditingController();
        searchQuery = '';
        title = '';
        emptyMessage = '';
    }

    final filteredEntities = searchQuery.isEmpty
        ? entities
        : entities.where((entity) {
            final name = entity['name']?.toLowerCase() ?? '';
            return name.contains(searchQuery.toLowerCase());
          }).toList();

    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(20),
          child: _ModernSearchBar(
            controller: searchController,
            hintText: _t('Search $title...', 'Tafuta $title...'),
            onChanged: (value) => setState(() {
              switch (entityType) {
                case 'cell':
                  _cellSearchQuery = value;
                  break;
                case 'group':
                  _groupSearchQuery = value;
                  break;
                case 'department':
                  _departmentSearchQuery = value;
                  break;
                case 'family':
                  _familySearchQuery = value;
                  break;
              }
            }),
            backgroundColor: _secondaryBackground,
            textColor: _textPrimary,
            borderColor: _borderColor,
          ),
        ),

        // Header with Count and Create Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${filteredEntities.length} $title',
                style: TextStyle(color: _textSecondary),
              ),
              if (canCreate)
                _ModernButton(
                  text: _t('Create New', 'Unda Mpya'),
                  onPressed: () => _showCreateEntityBottomSheet(entityType),
                  backgroundColor: _primaryColor,
                  textColor: Colors.white,
                  icon: Icons.add,
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Entities List
        Expanded(
          child: RefreshIndicator(
            onRefresh: () {
              switch (entityType) {
                case 'cell':
                  return _loadCells();
                case 'group':
                  return _loadGroups();
                case 'department':
                  return _loadDepartments();
                case 'family':
                  return _loadFamilies();
                default:
                  return Future.value();
              }
            },
            color: _primaryColor,
            child: filteredEntities.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_getEntityIcon(entityType),
                            size: 64, color: _textSecondary),
                        const SizedBox(height: 16),
                        Text(
                          emptyMessage,
                          style: TextStyle(color: _textSecondary),
                        ),
                        if (canCreate)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: _ModernButton(
                              text: _t('Create New', 'Unda Mpya'),
                              onPressed: () =>
                                  _showCreateEntityBottomSheet(entityType),
                              backgroundColor: _primaryColor,
                              textColor: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filteredEntities.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => _showEntityViewBottomSheet(
                            entityType, filteredEntities[index]),
                        child: _buildEntityListItem(
                            entityType, filteredEntities[index]),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildEntityListItem(String entityType, Map<String, dynamic> entity) {
    final imageUrl = _getImageUrl(entity['image']);
    final memberCount = entity['${entityType}_members']?[0]?['count'] ?? 0;
    final leaders = _getEntityLeaders(entityType, entity['id']);

    return _buildModernCard(
      backgroundColor: _secondaryBackground,
      borderColor: _borderColor,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Entity Image/Avatar
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: _primaryColor.withOpacity(0.1),
              image: imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: imageUrl == null
                ? Icon(_getEntityIcon(entityType),
                    size: 30, color: _primaryColor)
                : null,
          ),
          const SizedBox(width: 16),

          // Entity Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entity['name'],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '$memberCount ${_t('members', 'wanachama')}',
                      style: TextStyle(
                        fontSize: 13,
                        color: _textSecondary,
                      ),
                    ),
                    if (leaders.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      Text(
                        '${leaders.length} ${_t('leaders', 'viongozi')}',
                        style: TextStyle(
                          fontSize: 13,
                          color: _successColor,
                        ),
                      ),
                    ],
                  ],
                ),
                if (entity['description'] != null)
                  Text(
                    entity['description'],
                    style: TextStyle(
                      fontSize: 13,
                      color: _textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),

          // Actions Menu
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: _textSecondary),
            itemBuilder: (context) =>
                _buildEntityPopupMenuItems(entityType, entity),
            onSelected: (value) =>
                _handleEntityMenuAction(value, entityType, entity),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getEntityLeaders(
      String entityType, int entityId) {
    switch (entityType) {
      case 'cell':
        return _cellLeaders[entityId] ?? [];
      case 'group':
        return _groupLeaders[entityId] ?? [];
      case 'department':
        return _departmentLeaders[entityId] ?? [];
      case 'family':
        return _familyLeaders[entityId] ?? [];
      default:
        return [];
    }
  }

  IconData _getEntityIcon(String entityType) {
    switch (entityType) {
      case 'cell':
        return Icons.groups;
      case 'group':
        return Icons.work;
      case 'department':
        return Icons.business;
      case 'family':
        return Icons.family_restroom;
      default:
        return Icons.help_outline;
    }
  }

  List<PopupMenuEntry<String>> _buildEntityPopupMenuItems(
      String entityType, Map<String, dynamic> entity) {
    final items = <PopupMenuEntry<String>>[];
    final canEdit = _canEditEntity(entityType);
    final canDelete = _canDeleteEntity(entityType);
    final canManageLeadership = _canManageLeadership(entityType);
    final isCurrentUserMember =
        _isCurrentUserInEntity(entityType, entity['id']);

    // Edit
    if (canEdit) {
      items.add(
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, size: 20, color: _primaryColor),
              const SizedBox(width: 8),
              Text(_t('Edit', 'Hariri')),
            ],
          ),
        ),
      );
    }

    // Leadership
    if (canManageLeadership) {
      items.add(
        PopupMenuItem(
          value: 'assign_leader',
          child: Row(
            children: [
              Icon(Icons.workspace_premium, size: 20, color: _primaryColor),
              const SizedBox(width: 8),
              Text(_t('Assign Leader', 'Toa Kiongozi')),
            ],
          ),
        ),
      );
    }

    // Add/Remove Members
    items.addAll([
      PopupMenuItem(
        value: 'add_members',
        child: Row(
          children: [
            Icon(Icons.person_add, size: 20, color: _primaryColor),
            const SizedBox(width: 8),
            Text(_t('Add Members', 'Ongeza Wanachama')),
          ],
        ),
      ),
      PopupMenuItem(
        value: 'remove_members',
        child: Row(
          children: [
            Icon(Icons.person_remove, size: 20, color: _primaryColor),
            const SizedBox(width: 8),
            Text(_t('Remove Members', 'Ondoa Wanachama')),
          ],
        ),
      ),
    ]);

    // NB5: If current user is member, allow leaving
    if (isCurrentUserMember) {
      items.add(
        PopupMenuItem(
          value: 'leave',
          child: Row(
            children: [
              Icon(Icons.exit_to_app, size: 20, color: _warningColor),
              const SizedBox(width: 8),
              Text(_t('Leave', 'Jitoe'),
                  style: TextStyle(color: _warningColor)),
            ],
          ),
        ),
      );
    }

    // Delete
    if (canDelete) {
      items.add(const PopupMenuDivider());
      items.add(
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, size: 20, color: _dangerColor),
              const SizedBox(width: 8),
              Text(_t('Delete', 'Futa'), style: TextStyle(color: _dangerColor)),
            ],
          ),
        ),
      );
    }

    return items;
  }

  void _handleEntityMenuAction(
      String action, String entityType, Map<String, dynamic> entity) {
    switch (action) {
      case 'edit':
        _showEditEntityBottomSheet(entityType, entity);
        break;
      case 'assign_leader':
        _assignLeaderToEntity(entityType, entity);
        break;
      case 'add_members':
        _addMembersToEntity(entityType, entity);
        break;
      case 'remove_members':
        _removeMembersFromEntity(entityType, entity);
        break;
      case 'leave':
        _leaveEntity(entityType, entity);
        break;
      case 'delete':
        _deleteEntity(entityType, entity);
        break;
    }
  }

  void _showEntityViewBottomSheet(
      String entityType, Map<String, dynamic> entity) {
    final imageUrl = _getImageUrl(entity['image']);
    final memberCount = entity['${entityType}_members']?[0]?['count'] ?? 0;
    final leaders = _getEntityLeaders(entityType, entity['id']);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entity['name'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Entity Image
                      Center(
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: _primaryColor.withOpacity(0.1),
                            image: imageUrl != null
                                ? DecorationImage(
                                    image: NetworkImage(imageUrl),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: imageUrl == null
                              ? Icon(_getEntityIcon(entityType),
                                  size: 60, color: _primaryColor)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Entity Details
                      _buildDetailRow(
                        icon: Icons.people,
                        label: _t('Members', 'Wanachama'),
                        value: '$memberCount ${_t('members', 'wanachama')}',
                      ),

                      if (leaders.isNotEmpty)
                        _buildDetailRow(
                          icon: Icons.workspace_premium,
                          label: _t('Leaders', 'Viongozi'),
                          value: leaders
                              .map((l) =>
                                  '${l['first_name']} ${l['last_name']} (${l['title'] ?? l['leadership_role_name']})')
                              .join(', '),
                        ),

                      if (entity['description'] != null)
                        _buildDetailRow(
                          icon: Icons.description,
                          label: _t('Description', 'Maelezo'),
                          value: entity['description'],
                        ),

                      if (entity['created_at'] != null)
                        _buildDetailRow(
                          icon: Icons.calendar_today,
                          label: _t('Created', 'Imeundwa'),
                          value: DateFormat('yyyy-MM-dd')
                              .format(DateTime.parse(entity['created_at'])),
                        ),

                      const SizedBox(height: 20),

                      // Action Buttons
                      if (_canEditEntity(entityType))
                        _ModernButton(
                          text: _t('Edit', 'Hariri'),
                          onPressed: () {
                            Navigator.pop(context);
                            _showEditEntityBottomSheet(entityType, entity);
                          },
                          backgroundColor: _primaryColor,
                          textColor: Colors.white,
                          isFullWidth: true,
                          icon: Icons.edit,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ========== VISITORS TAB ==========
  Widget _buildVisitorsTab() {
    final filteredVisitors = _visitorSearchQuery.isEmpty
        ? _visitors
        : _visitors.where((visitor) {
            final user = visitor['users'] as Map<String, dynamic>?;
            if (user == null) return false;
            final name =
                '${user['first_name']} ${user['last_name']}'.toLowerCase();
            final email = user['email']?.toLowerCase() ?? '';
            final phone = user['phone_number']?.toLowerCase() ?? '';
            return name.contains(_visitorSearchQuery.toLowerCase()) ||
                email.contains(_visitorSearchQuery.toLowerCase()) ||
                phone.contains(_visitorSearchQuery.toLowerCase());
          }).toList();

    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(20),
          child: _ModernSearchBar(
            controller: _visitorSearchController,
            hintText: _t('Search visitors...', 'Tafuta wageni...'),
            onChanged: (value) => setState(() => _visitorSearchQuery = value),
            backgroundColor: _secondaryBackground,
            textColor: _textPrimary,
            borderColor: _borderColor,
          ),
        ),

        // Header with Count and Add Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${filteredVisitors.length} ${_t('visitors', 'wageni')}',
                style: TextStyle(color: _textSecondary),
              ),
              if (canCreateVisitor)
                _ModernButton(
                  text: _t('Add Visitor', 'Ongeza Mgeni'),
                  onPressed: _showAddVisitorBottomSheet,
                  backgroundColor: _primaryColor,
                  textColor: Colors.white,
                  icon: Icons.person_add,
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Visitors List
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadVisitors,
            color: _primaryColor,
            child: filteredVisitors.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_alt_outlined,
                            size: 64, color: _textSecondary),
                        const SizedBox(height: 16),
                        Text(
                          _visitorSearchQuery.isEmpty
                              ? _t('No visitors found',
                                  'Hakuna wageni waliopatikana')
                              : _t('No matching visitors',
                                  'Hakuna wageni wanaolingana'),
                          style: TextStyle(color: _textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filteredVisitors.length,
                    itemBuilder: (context, index) {
                      return _buildVisitorListItem(filteredVisitors[index]);
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildVisitorListItem(Map<String, dynamic> visitor) {
    final user = visitor['users'] as Map<String, dynamic>?;
    if (user == null) return const SizedBox();

    final fullName = '${user['first_name']} ${user['last_name']}';
    final isVerified = user['is_verified'] == true;
    final isSeniorPastor = user['is_senior_pastor'] == true;
    final imageUrl = _getImageUrl(user['profile_image']);
    final beliefStatus = visitor['belief_status']?['name'] ?? 'Unknown';
    final firstVisit = visitor['first_visit_date'] != null
        ? DateFormat('yyyy-MM-dd')
            .format(DateTime.parse(visitor['first_visit_date']))
        : '';
    final lastVisit = visitor['last_visit_date'] != null
        ? DateFormat('yyyy-MM-dd')
            .format(DateTime.parse(visitor['last_visit_date']))
        : '';

    return _buildModernCard(
      backgroundColor: _secondaryBackground,
      borderColor: _borderColor,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _primaryColor.withOpacity(0.1),
                  image: imageUrl != null
                      ? DecorationImage(
                          image: NetworkImage(imageUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: imageUrl == null
                    ? Icon(Icons.person, size: 30, color: _primaryColor)
                    : null,
              ),
              const SizedBox(width: 16),

              // Visitor Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          fullName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (isVerified && widget.verifiedBadge != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: widget.verifiedBadge!,
                          ),
                        if (isSeniorPastor && widget.seniorPastorBadge != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: widget.seniorPastorBadge!,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (user['email'] != null)
                      Text(
                        user['email'],
                        style: TextStyle(
                          fontSize: 13,
                          color: _textSecondary,
                        ),
                      ),
                    if (user['phone_number'] != null)
                      Text(
                        user['phone_number'],
                        style: TextStyle(
                          fontSize: 13,
                          color: _textSecondary,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            beliefStatus,
                            style: TextStyle(
                              fontSize: 11,
                              color: _primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (firstVisit.isNotEmpty)
                          Text(
                            '${_t('First', 'Ya kwanza')}: $firstVisit',
                            style: TextStyle(
                              fontSize: 11,
                              color: _textSecondary,
                            ),
                          ),
                      ],
                    ),
                    if (lastVisit.isNotEmpty)
                      Text(
                        '${_t('Last', 'Ya mwisho')}: $lastVisit',
                        style: TextStyle(
                          fontSize: 11,
                          color: _textSecondary,
                        ),
                      ),
                  ],
                ),
              ),

              // Actions Menu
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: _textSecondary),
                itemBuilder: (context) => _buildVisitorPopupMenuItems(visitor),
                onSelected: (value) => _handleVisitorMenuAction(value, visitor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<PopupMenuEntry<String>> _buildVisitorPopupMenuItems(
      Map<String, dynamic> visitor) {
    final items = <PopupMenuEntry<String>>[];
    final user = visitor['users'] as Map<String, dynamic>?;
    if (user == null) return items;

    // View
    if (widget.onclickUser != null) {
      items.add(
        PopupMenuItem(
          value: 'view',
          child: Row(
            children: [
              Icon(Icons.visibility, size: 20, color: _primaryColor),
              const SizedBox(width: 8),
              Text(_t('View', 'Angalia')),
            ],
          ),
        ),
      );
    }

    // Edit
    if (canEditVisitor) {
      items.add(
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, size: 20, color: _primaryColor),
              const SizedBox(width: 8),
              Text(_t('Edit', 'Hariri')),
            ],
          ),
        ),
      );
    }

    // Convert to Member
    items.add(
      PopupMenuItem(
        value: 'convert_to_member',
        child: Row(
          children: [
            Icon(Icons.person_add_alt_1, size: 20, color: _successColor),
            const SizedBox(width: 8),
            Text(_t('Convert to Member', 'Badili kuwa Mshirika'),
                style: TextStyle(color: _successColor)),
          ],
        ),
      ),
    );

    // Delete
    if (canDeleteVisitor) {
      items.add(const PopupMenuDivider());
      items.add(
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, size: 20, color: _dangerColor),
              const SizedBox(width: 8),
              Text(_t('Delete', 'Futa'), style: TextStyle(color: _dangerColor)),
            ],
          ),
        ),
      );
    }

    return items;
  }

  void _handleVisitorMenuAction(String action, Map<String, dynamic> visitor) {
    switch (action) {
      case 'view':
        final user = visitor['users'] as Map<String, dynamic>?;
        if (user != null && widget.onclickUser != null) {
          widget.onclickUser!(user['id']);
        }
        break;
      case 'edit':
        _showEditVisitorBottomSheet(visitor);
        break;
      case 'convert_to_member':
        _convertVisitorToMember(visitor);
        break;
      case 'delete':
        _deleteVisitor(visitor);
        break;
    }
  }

  // ========== BOTTOM SHEET METHODS ==========
  void _showAddMemberBottomSheet() {
    final firstNameController = TextEditingController();
    final middleNameController = TextEditingController();
    final lastNameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final dobController = TextEditingController();
    final anniversaryController = TextEditingController();
    String? _selectedGender;
    String? _selectedMaritalStatus;
    String? _selectedAgeGroup;
    DateTime? _selectedDate;
    DateTime? _selectedAnniversary;
    File? _selectedImage;
    bool _isUploading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              decoration: BoxDecoration(
                color: _secondaryBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _primaryBackground,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _t('Add Member', 'Ongeza Mshirika'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: _textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Profile Image
                          Center(
                            child: GestureDetector(
                              onTap: () async {
                                final pickedFile = await _picker.pickImage(
                                  source: ImageSource.gallery,
                                  imageQuality: 85,
                                );
                                if (pickedFile != null) {
                                  setState(() =>
                                      _selectedImage = File(pickedFile.path));
                                }
                              },
                              child: Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _primaryColor.withOpacity(0.1),
                                  border: Border.all(color: _borderColor),
                                  image: _selectedImage != null
                                      ? DecorationImage(
                                          image: FileImage(_selectedImage!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: _selectedImage == null
                                    ? Icon(Icons.add_a_photo,
                                        size: 40, color: _primaryColor)
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // First Name
                          TextFormField(
                            controller: firstNameController,
                            decoration: InputDecoration(
                              labelText:
                                  '${_t('First Name', 'Jina la Kwanza')} *',
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Last Name
                          TextFormField(
                            controller: lastNameController,
                            decoration: InputDecoration(
                              labelText:
                                  '${_t('Last Name', 'Jina la Mwisho')} *',
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Gender (Mandatory)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_t('Gender', 'Jinsia')} *',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _showGenderDropdown(
                                    context, _selectedGender, (value) {
                                  setState(() => _selectedGender = value);
                                }),
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: _secondaryBackground,
                                    borderRadius:
                                        BorderRadius.circular(_kBorderRadius),
                                    border: Border.all(color: _borderColor),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _selectedGender != null
                                              ? _genders.firstWhere(
                                                  (g) =>
                                                      g['id'].toString() ==
                                                      _selectedGender,
                                                  orElse: () => {'name': ''},
                                                )['name']
                                              : _t('Tap to select',
                                                  'Bonyeza kuchagua'),
                                          style: TextStyle(
                                            color: _selectedGender != null
                                                ? _textPrimary
                                                : _textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: _textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Age Group (Mandatory)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_t('Age Group', 'Kikundi cha Umri')} *',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _showAgeGroupDropdown(
                                    context, _selectedAgeGroup, (value) {
                                  setState(() => _selectedAgeGroup = value);
                                }),
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: _secondaryBackground,
                                    borderRadius:
                                        BorderRadius.circular(_kBorderRadius),
                                    border: Border.all(color: _borderColor),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _selectedAgeGroup != null
                                              ? _ageGroups.firstWhere(
                                                  (ag) =>
                                                      ag['id'].toString() ==
                                                      _selectedAgeGroup,
                                                  orElse: () =>
                                                      {'group_name': ''},
                                                )['group_name']
                                              : _t('Tap to select',
                                                  'Bonyeza kuchagua'),
                                          style: TextStyle(
                                            color: _selectedAgeGroup != null
                                                ? _textPrimary
                                                : _textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: _textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Marital Status (Mandatory)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_t('Marital Status', 'Hali ya Ndoa')} *',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _showMaritalStatusDropdown(
                                    context, _selectedMaritalStatus, (value) {
                                  setState(
                                      () => _selectedMaritalStatus = value);
                                }),
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: _secondaryBackground,
                                    borderRadius:
                                        BorderRadius.circular(_kBorderRadius),
                                    border: Border.all(color: _borderColor),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _selectedMaritalStatus != null
                                              ? _maritalStatuses.firstWhere(
                                                  (ms) =>
                                                      ms['id'].toString() ==
                                                      _selectedMaritalStatus,
                                                  orElse: () =>
                                                      {'status_name': ''},
                                                )['status_name']
                                              : _t('Tap to select',
                                                  'Bonyeza kuchagua'),
                                          style: TextStyle(
                                            color:
                                                _selectedMaritalStatus != null
                                                    ? _textPrimary
                                                    : _textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: _textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Date of Birth
                          TextFormField(
                            controller: dobController,
                            decoration: InputDecoration(
                              labelText:
                                  _t('Date of Birth', 'Tarehe ya Kuzaliwa'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                              suffixIcon: IconButton(
                                icon: Icon(Icons.calendar_today,
                                    color: _textSecondary),
                                onPressed: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(1900),
                                    lastDate: DateTime.now(),
                                  );
                                  if (date != null) {
                                    setState(() => _selectedDate = date);
                                    dobController.text =
                                        DateFormat('yyyy-MM-dd').format(date);
                                  }
                                },
                              ),
                            ),
                            readOnly: true,
                          ),
                          const SizedBox(height: 12),

                          // Anniversary Date (if married)
                          if (_selectedMaritalStatus != null &&
                              int.parse(_selectedMaritalStatus!) ==
                                  widget.marriedId)
                            TextFormField(
                              controller: anniversaryController,
                              decoration: InputDecoration(
                                labelText: _t(
                                    'Marriage Anniversary', 'Tarehe ya Harusi'),
                                labelStyle: TextStyle(color: _textSecondary),
                                floatingLabelStyle:
                                    TextStyle(color: _primaryColor),
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(_kBorderRadius),
                                  borderSide: BorderSide(color: _borderColor),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(_kBorderRadius),
                                  borderSide: BorderSide(color: _borderColor),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(_kBorderRadius),
                                  borderSide: BorderSide(
                                      color: _primaryColor, width: 2),
                                ),
                                filled: true,
                                fillColor: _secondaryBackground,
                                suffixIcon: IconButton(
                                  icon: Icon(Icons.calendar_today,
                                      color: _textSecondary),
                                  onPressed: () async {
                                    final date = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime(1900),
                                      lastDate: DateTime.now(),
                                    );
                                    if (date != null) {
                                      setState(
                                          () => _selectedAnniversary = date);
                                      anniversaryController.text =
                                          DateFormat('yyyy-MM-dd').format(date);
                                    }
                                  },
                                ),
                              ),
                              readOnly: true,
                            ),
                          if (_selectedMaritalStatus != null &&
                              int.parse(_selectedMaritalStatus!) ==
                                  widget.marriedId)
                            const SizedBox(height: 12),

                          // Email
                          TextFormField(
                            controller: emailController,
                            decoration: InputDecoration(
                              labelText: _t('Email', 'Barua Pepe'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 12),

                          // Phone
                          TextFormField(
                            controller: phoneController,
                            decoration: InputDecoration(
                              labelText: _t('Phone', 'Simu'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 20),

                          // Save Button
                          _ModernButton(
                            text: _t('Add Member', 'Ongeza Mshirika'),
                            onPressed: _isUploading
                                ? null
                                : () async {
                                    if (firstNameController.text.isEmpty ||
                                        lastNameController.text.isEmpty ||
                                        _selectedGender == null ||
                                        _selectedAgeGroup == null ||
                                        _selectedMaritalStatus == null) {
                                      _showSnackbar(
                                          _t('Please fill all required fields',
                                              'Tafadhali jaza sehemu zote zinazohitajika'),
                                          isError: true);
                                      return;
                                    }

                                    setState(() => _isUploading = true);

                                    try {
                                      // Create user
                                      final userResponse = await supabase
                                          .from('users')
                                          .insert({
                                            'first_name':
                                                firstNameController.text,
                                            'middle_name': middleNameController
                                                    .text.isEmpty
                                                ? null
                                                : middleNameController.text,
                                            'last_name':
                                                lastNameController.text,
                                            'gender_id':
                                                int.parse(_selectedGender!),
                                            'age_group_id':
                                                int.parse(_selectedAgeGroup!),
                                            'marital_status_id': int.parse(
                                                _selectedMaritalStatus!),
                                            'date_of_birth': _selectedDate
                                                ?.toIso8601String(),
                                            'marriage_anniversary':
                                                _selectedAnniversary
                                                    ?.toIso8601String(),
                                            'email':
                                                emailController.text.isEmpty
                                                    ? null
                                                    : emailController.text,
                                            'phone_number':
                                                phoneController.text.isEmpty
                                                    ? null
                                                    : phoneController.text,
                                            'created_at': DateTime.now()
                                                .toIso8601String(),
                                          })
                                          .select('id')
                                          .single();

                                      final userId = userResponse['id'];

                                      // Upload profile image if selected
                                      if (_selectedImage != null) {
                                        final imageData = await _uploadImage(
                                          _selectedImage!,
                                          bucket: 'profile-images',
                                          entityType: 'user',
                                          entityId: userId,
                                        );
                                        if (imageData != null) {
                                          await supabase.from('users').update({
                                            'profile_image': imageData
                                          }).eq('id', userId);
                                        }
                                      }

                                      // Add to church membership
                                      await supabase
                                          .from('church_memberships')
                                          .insert({
                                        'user_id': userId,
                                        'church_id': widget.churchId,
                                        'status': 'active',
                                        'join_date':
                                            DateTime.now().toIso8601String(),
                                      });

                                      _showSnackbar(_t(
                                          'Member added successfully',
                                          'Mshirika ameongezwa kikamilifu'));
                                      await _loadMembers();
                                      Navigator.pop(context);
                                    } catch (e) {
                                      _showSnackbar(
                                          '${_t('Failed to add', 'Imeshindwa kuongeza')}: $e',
                                          isError: true);
                                    } finally {
                                      setState(() => _isUploading = false);
                                    }
                                  },
                            backgroundColor: _primaryColor,
                            textColor: Colors.white,
                            isFullWidth: true,
                            isLoading: _isUploading,
                          ),
                        ],
                      ),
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

  void _showGenderDropdown(BuildContext context, String? selectedGender,
      Function(String?) onChanged) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Select Gender', 'Chagua Jinsia'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Items List
              Expanded(
                child: ListView.builder(
                  itemCount: _genders.length,
                  itemBuilder: (context, index) {
                    final gender = _genders[index];
                    final isSelected =
                        gender['id'].toString() == selectedGender;

                    return ListTile(
                      title: Text(
                        gender['name'],
                        style: TextStyle(
                          color: isSelected ? _primaryColor : _textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      leading: Radio<String>(
                        value: gender['id'].toString(),
                        groupValue: selectedGender,
                        onChanged: (value) {
                          onChanged(value);
                          Navigator.pop(context);
                        },
                        activeColor: _primaryColor,
                      ),
                      onTap: () {
                        onChanged(gender['id'].toString());
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAgeGroupDropdown(BuildContext context, String? selectedAgeGroup,
      Function(String?) onChanged) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Select Age Group', 'Chagua Kikundi cha Umri'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Items List
              Expanded(
                child: ListView.builder(
                  itemCount: _ageGroups.length,
                  itemBuilder: (context, index) {
                    final ageGroup = _ageGroups[index];
                    final isSelected =
                        ageGroup['id'].toString() == selectedAgeGroup;

                    return ListTile(
                      title: Text(
                        ageGroup['group_name'],
                        style: TextStyle(
                          color: isSelected ? _primaryColor : _textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      leading: Radio<String>(
                        value: ageGroup['id'].toString(),
                        groupValue: selectedAgeGroup,
                        onChanged: (value) {
                          onChanged(value);
                          Navigator.pop(context);
                        },
                        activeColor: _primaryColor,
                      ),
                      onTap: () {
                        onChanged(ageGroup['id'].toString());
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMaritalStatusDropdown(BuildContext context,
      String? selectedMaritalStatus, Function(String?) onChanged) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Select Marital Status', 'Chagua Hali ya Ndoa'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Items List
              Expanded(
                child: ListView.builder(
                  itemCount: _maritalStatuses.length,
                  itemBuilder: (context, index) {
                    final status = _maritalStatuses[index];
                    final isSelected =
                        status['id'].toString() == selectedMaritalStatus;

                    return ListTile(
                      title: Text(
                        status['status_name'],
                        style: TextStyle(
                          color: isSelected ? _primaryColor : _textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      leading: Radio<String>(
                        value: status['id'].toString(),
                        groupValue: selectedMaritalStatus,
                        onChanged: (value) {
                          onChanged(value);
                          Navigator.pop(context);
                        },
                        activeColor: _primaryColor,
                      ),
                      onTap: () {
                        onChanged(status['id'].toString());
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditMemberBottomSheet(Map<String, dynamic> member) {
    final firstNameController =
        TextEditingController(text: member['first_name']);
    final middleNameController =
        TextEditingController(text: member['middle_name']);
    final lastNameController = TextEditingController(text: member['last_name']);
    final emailController = TextEditingController(text: member['email']);
    final phoneController = TextEditingController(text: member['phone_number']);
    final dobController = TextEditingController(
        text: member['date_of_birth']?.substring(0, 10) ?? '');
    final anniversaryController = TextEditingController(
        text: member['marriage_anniversary']?.substring(0, 10) ?? '');
    File? _selectedImage;
    bool _isUploading = false;
    DateTime? _selectedDate;
    DateTime? _selectedAnniversary;
    String? _selectedGender = member['gender_id']?.toString();
    String? _selectedMaritalStatus = member['marital_status_id']?.toString();
    String? _selectedAgeGroup = member['age_group_id']?.toString();

    final existingImageUrl = _getImageUrl(member['profile_image']);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              decoration: BoxDecoration(
                color: _secondaryBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _primaryBackground,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _t('Edit Member', 'Hariri Mshirika'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: _textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Profile Image
                          Center(
                            child: GestureDetector(
                              onTap: () async {
                                final pickedFile = await _picker.pickImage(
                                  source: ImageSource.gallery,
                                  imageQuality: 85,
                                );
                                if (pickedFile != null) {
                                  setState(() =>
                                      _selectedImage = File(pickedFile.path));
                                }
                              },
                              child: Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _primaryColor.withOpacity(0.1),
                                  border: Border.all(color: _borderColor),
                                  image: _selectedImage != null
                                      ? DecorationImage(
                                          image: FileImage(_selectedImage!),
                                          fit: BoxFit.cover,
                                        )
                                      : existingImageUrl != null
                                          ? DecorationImage(
                                              image: NetworkImage(
                                                  existingImageUrl!),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                ),
                                child: _selectedImage == null &&
                                        existingImageUrl == null
                                    ? Icon(Icons.add_a_photo,
                                        size: 40, color: _primaryColor)
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // First Name
                          TextFormField(
                            controller: firstNameController,
                            decoration: InputDecoration(
                              labelText:
                                  '${_t('First Name', 'Jina la Kwanza')} *',
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Middle Name
                          TextFormField(
                            controller: middleNameController,
                            decoration: InputDecoration(
                              labelText: _t('Middle Name', 'Jina la Kati'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Last Name
                          TextFormField(
                            controller: lastNameController,
                            decoration: InputDecoration(
                              labelText:
                                  '${_t('Last Name', 'Jina la Mwisho')} *',
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Gender
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_t('Gender', 'Jinsia')} *',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _showGenderDropdown(
                                    context, _selectedGender, (value) {
                                  setState(() => _selectedGender = value);
                                }),
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: _secondaryBackground,
                                    borderRadius:
                                        BorderRadius.circular(_kBorderRadius),
                                    border: Border.all(color: _borderColor),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _selectedGender != null
                                              ? _genders.firstWhere(
                                                  (g) =>
                                                      g['id'].toString() ==
                                                      _selectedGender,
                                                  orElse: () => {'name': ''},
                                                )['name']
                                              : _t('Tap to select',
                                                  'Bonyeza kuchagua'),
                                          style: TextStyle(
                                            color: _selectedGender != null
                                                ? _textPrimary
                                                : _textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: _textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Age Group
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_t('Age Group', 'Kikundi cha Umri')} *',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _showAgeGroupDropdown(
                                    context, _selectedAgeGroup, (value) {
                                  setState(() => _selectedAgeGroup = value);
                                }),
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: _secondaryBackground,
                                    borderRadius:
                                        BorderRadius.circular(_kBorderRadius),
                                    border: Border.all(color: _borderColor),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _selectedAgeGroup != null
                                              ? _ageGroups.firstWhere(
                                                  (ag) =>
                                                      ag['id'].toString() ==
                                                      _selectedAgeGroup,
                                                  orElse: () =>
                                                      {'group_name': ''},
                                                )['group_name']
                                              : _t('Tap to select',
                                                  'Bonyeza kuchagua'),
                                          style: TextStyle(
                                            color: _selectedAgeGroup != null
                                                ? _textPrimary
                                                : _textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: _textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Marital Status
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_t('Marital Status', 'Hali ya Ndoa')} *',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _showMaritalStatusDropdown(
                                    context, _selectedMaritalStatus, (value) {
                                  setState(
                                      () => _selectedMaritalStatus = value);
                                }),
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: _secondaryBackground,
                                    borderRadius:
                                        BorderRadius.circular(_kBorderRadius),
                                    border: Border.all(color: _borderColor),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _selectedMaritalStatus != null
                                              ? _maritalStatuses.firstWhere(
                                                  (ms) =>
                                                      ms['id'].toString() ==
                                                      _selectedMaritalStatus,
                                                  orElse: () =>
                                                      {'status_name': ''},
                                                )['status_name']
                                              : _t('Tap to select',
                                                  'Bonyeza kuchagua'),
                                          style: TextStyle(
                                            color:
                                                _selectedMaritalStatus != null
                                                    ? _textPrimary
                                                    : _textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: _textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Date of Birth
                          TextFormField(
                            controller: dobController,
                            decoration: InputDecoration(
                              labelText:
                                  _t('Date of Birth', 'Tarehe ya Kuzaliwa'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                              suffixIcon: IconButton(
                                icon: Icon(Icons.calendar_today,
                                    color: _textSecondary),
                                onPressed: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(1900),
                                    lastDate: DateTime.now(),
                                  );
                                  if (date != null) {
                                    setState(() => _selectedDate = date);
                                    dobController.text =
                                        DateFormat('yyyy-MM-dd').format(date);
                                  }
                                },
                              ),
                            ),
                            readOnly: true,
                          ),
                          const SizedBox(height: 12),

                          // Anniversary Date (if married)
                          if (_selectedMaritalStatus != null &&
                              int.parse(_selectedMaritalStatus!) ==
                                  widget.marriedId)
                            TextFormField(
                              controller: anniversaryController,
                              decoration: InputDecoration(
                                labelText: _t(
                                    'Marriage Anniversary', 'Tarehe ya Harusi'),
                                labelStyle: TextStyle(color: _textSecondary),
                                floatingLabelStyle:
                                    TextStyle(color: _primaryColor),
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(_kBorderRadius),
                                  borderSide: BorderSide(color: _borderColor),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(_kBorderRadius),
                                  borderSide: BorderSide(color: _borderColor),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(_kBorderRadius),
                                  borderSide: BorderSide(
                                      color: _primaryColor, width: 2),
                                ),
                                filled: true,
                                fillColor: _secondaryBackground,
                                suffixIcon: IconButton(
                                  icon: Icon(Icons.calendar_today,
                                      color: _textSecondary),
                                  onPressed: () async {
                                    final date = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime(1900),
                                      lastDate: DateTime.now(),
                                    );
                                    if (date != null) {
                                      setState(
                                          () => _selectedAnniversary = date);
                                      anniversaryController.text =
                                          DateFormat('yyyy-MM-dd').format(date);
                                    }
                                  },
                                ),
                              ),
                              readOnly: true,
                            ),
                          if (_selectedMaritalStatus != null &&
                              int.parse(_selectedMaritalStatus!) ==
                                  widget.marriedId)
                            const SizedBox(height: 12),

                          // Email
                          TextFormField(
                            controller: emailController,
                            decoration: InputDecoration(
                              labelText: _t('Email', 'Barua Pepe'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 12),

                          // Phone
                          TextFormField(
                            controller: phoneController,
                            decoration: InputDecoration(
                              labelText: _t('Phone', 'Simu'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 20),

                          // Save Button
                          _ModernButton(
                            text: _t('Save', 'Hifadhi'),
                            onPressed: _isUploading
                                ? null
                                : () async {
                                    if (firstNameController.text.isEmpty ||
                                        lastNameController.text.isEmpty ||
                                        _selectedGender == null ||
                                        _selectedAgeGroup == null ||
                                        _selectedMaritalStatus == null) {
                                      _showSnackbar(
                                          _t('Please fill all required fields',
                                              'Tafadhali jaza sehemu zote zinazohitajika'),
                                          isError: true);
                                      return;
                                    }

                                    setState(() => _isUploading = true);

                                    try {
                                      String? imageData;
                                      if (_selectedImage != null) {
                                        imageData = await _uploadImage(
                                          _selectedImage!,
                                          bucket: 'profile-images',
                                          entityType: 'user',
                                          entityId: member['id'],
                                        );
                                      }

                                      final updateData = {
                                        'first_name': firstNameController.text,
                                        'middle_name':
                                            middleNameController.text.isEmpty
                                                ? null
                                                : middleNameController.text,
                                        'last_name': lastNameController.text,
                                        'gender_id':
                                            int.parse(_selectedGender!),
                                        'age_group_id':
                                            int.parse(_selectedAgeGroup!),
                                        'marital_status_id':
                                            int.parse(_selectedMaritalStatus!),
                                        'date_of_birth':
                                            _selectedDate?.toIso8601String(),
                                        'marriage_anniversary':
                                            _selectedAnniversary
                                                ?.toIso8601String(),
                                        'email': emailController.text.isEmpty
                                            ? null
                                            : emailController.text,
                                        'phone_number':
                                            phoneController.text.isEmpty
                                                ? null
                                                : phoneController.text,
                                        if (imageData != null)
                                          'profile_image': imageData,
                                      };

                                      await supabase
                                          .from('users')
                                          .update(updateData)
                                          .eq('id', member['id']);

                                      _showSnackbar(_t(
                                          'Member updated successfully',
                                          'Mshirika amesasishwa kikamilifu'));
                                      await _loadMembers();
                                      Navigator.pop(context);
                                    } catch (e) {
                                      _showSnackbar(
                                          '${_t('Failed to update', 'Imeshindwa kusasisha')}: $e',
                                          isError: true);
                                    } finally {
                                      setState(() => _isUploading = false);
                                    }
                                  },
                            backgroundColor: _primaryColor,
                            textColor: Colors.white,
                            isFullWidth: true,
                            isLoading: _isUploading,
                          ),
                        ],
                      ),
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

  void _showCreateEntityBottomSheet(String entityType) {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    File? _selectedImage;
    bool _isUploading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              decoration: BoxDecoration(
                color: _secondaryBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _primaryBackground,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _t('Create ${_getEntityDisplayName(entityType)}',
                                'Unda ${_getEntityDisplayName(entityType, swahili: true)}'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: _textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Entity Image
                          Center(
                            child: GestureDetector(
                              onTap: () async {
                                final pickedFile = await _picker.pickImage(
                                  source: ImageSource.gallery,
                                  imageQuality: 85,
                                );
                                if (pickedFile != null) {
                                  setState(() =>
                                      _selectedImage = File(pickedFile.path));
                                }
                              },
                              child: Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: _primaryColor.withOpacity(0.1),
                                  border: Border.all(color: _borderColor),
                                  image: _selectedImage != null
                                      ? DecorationImage(
                                          image: FileImage(_selectedImage!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: _selectedImage == null
                                    ? Icon(
                                        _getEntityIcon(entityType),
                                        size: 48,
                                        color: _primaryColor,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Name
                          TextFormField(
                            controller: nameController,
                            decoration: InputDecoration(
                              labelText: '${_t('Name', 'Jina')} *',
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Description
                          TextFormField(
                            controller: descriptionController,
                            decoration: InputDecoration(
                              labelText: _t('Description', 'Maelezo'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 20),

                          // Create Button
                          _ModernButton(
                            text: _t('Create', 'Unda'),
                            onPressed: _isUploading
                                ? null
                                : () async {
                                    if (nameController.text.isEmpty) {
                                      _showSnackbar(
                                          _t('Name is required',
                                              'Jina linahitajika'),
                                          isError: true);
                                      return;
                                    }

                                    setState(() => _isUploading = true);

                                    try {
                                      String? imageData;
                                      if (_selectedImage != null) {
                                        imageData = await _uploadImage(
                                          _selectedImage!,
                                          bucket: '${entityType}-images',
                                          entityType: entityType,
                                        );
                                      }

                                      final tableName = entityType == 'family'
                                          ? 'families'
                                          : '${entityType}s';

                                      final data = {
                                        'name': nameController.text,
                                        'description':
                                            descriptionController.text.isEmpty
                                                ? null
                                                : descriptionController.text,
                                        'church_id': widget.churchId,
                                        if (imageData != null)
                                          'image': imageData,
                                        'created_at':
                                            DateTime.now().toIso8601String(),
                                      };

                                      await supabase
                                          .from(tableName)
                                          .insert(data);

                                      _showSnackbar(
                                          _t('${_getEntityDisplayName(entityType)} created successfully',
                                              '${_getEntityDisplayName(entityType, swahili: true)} imeundwa kikamilifu'),
                                          isError: false);

                                      switch (entityType) {
                                        case 'cell':
                                          await _loadCells();
                                          break;
                                        case 'group':
                                          await _loadGroups();
                                          break;
                                        case 'department':
                                          await _loadDepartments();
                                          break;
                                        case 'family':
                                          await _loadFamilies();
                                          break;
                                      }

                                      Navigator.pop(context);
                                    } catch (e) {
                                      _showSnackbar(
                                          '${_t('Failed to create', 'Imeshindwa kuunda')}: $e',
                                          isError: true);
                                    } finally {
                                      setState(() => _isUploading = false);
                                    }
                                  },
                            backgroundColor: _primaryColor,
                            textColor: Colors.white,
                            isFullWidth: true,
                            isLoading: _isUploading,
                          ),
                        ],
                      ),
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

  String _getEntityDisplayName(String entityType, {bool swahili = false}) {
    if (swahili) {
      switch (entityType) {
        case 'cell':
          return 'Seli';
        case 'group':
          return 'Kikundi';
        case 'department':
          return 'Idara';
        case 'family':
          return 'Familia';
        default:
          return entityType;
      }
    } else {
      switch (entityType) {
        case 'cell':
          return 'Seli';
        case 'group':
          return 'Group';
        case 'department':
          return 'Department';
        case 'family':
          return 'Family';
        default:
          return entityType;
      }
    }
  }

  void _showEditEntityBottomSheet(
      String entityType, Map<String, dynamic> entity) {
    final nameController = TextEditingController(text: entity['name']);
    final descriptionController =
        TextEditingController(text: entity['description']);
    File? _selectedImage;
    bool _isUploading = false;
    final existingImage = entity['image'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              decoration: BoxDecoration(
                color: _secondaryBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _primaryBackground,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _t('Edit ${_getEntityDisplayName(entityType)}',
                                'Hariri ${_getEntityDisplayName(entityType, swahili: true)}'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: _textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Entity Image
                          Center(
                            child: GestureDetector(
                              onTap: () async {
                                final pickedFile = await _picker.pickImage(
                                  source: ImageSource.gallery,
                                  imageQuality: 85,
                                );
                                if (pickedFile != null) {
                                  setState(() =>
                                      _selectedImage = File(pickedFile.path));
                                }
                              },
                              child: Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: _primaryColor.withOpacity(0.1),
                                  border: Border.all(color: _borderColor),
                                  image: _selectedImage != null
                                      ? DecorationImage(
                                          image: FileImage(_selectedImage!),
                                          fit: BoxFit.cover,
                                        )
                                      : existingImage != null
                                          ? DecorationImage(
                                              image: NetworkImage(
                                                  _getImageUrl(existingImage) ??
                                                      ''),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                ),
                                child: _selectedImage == null &&
                                        existingImage == null
                                    ? Icon(_getEntityIcon(entityType),
                                        size: 48, color: _primaryColor)
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Name
                          TextFormField(
                            controller: nameController,
                            decoration: InputDecoration(
                              labelText: '${_t('Name', 'Jina')} *',
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Description
                          TextFormField(
                            controller: descriptionController,
                            decoration: InputDecoration(
                              labelText: _t('Description', 'Maelezo'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 20),

                          // Update Button
                          _ModernButton(
                            text: _t('Update', 'Sasisha'),
                            onPressed: _isUploading
                                ? null
                                : () async {
                                    if (nameController.text.isEmpty) {
                                      _showSnackbar(
                                          _t('Name is required',
                                              'Jina linahitajika'),
                                          isError: true);
                                      return;
                                    }

                                    setState(() => _isUploading = true);

                                    try {
                                      String? imageData;
                                      if (_selectedImage != null) {
                                        imageData = await _uploadImage(
                                          _selectedImage!,
                                          bucket: '${entityType}-images',
                                          entityType: entityType,
                                          entityId: entity['id'].toString(),
                                        );
                                      }

                                      final tableName = entityType == 'family'
                                          ? 'families'
                                          : '${entityType}s';

                                      final data = {
                                        'name': nameController.text,
                                        'description':
                                            descriptionController.text.isEmpty
                                                ? null
                                                : descriptionController.text,
                                        if (imageData != null)
                                          'image': imageData,
                                        'updated_at':
                                            DateTime.now().toIso8601String(),
                                      };

                                      await supabase
                                          .from(tableName)
                                          .update(data)
                                          .eq('id', entity['id']);

                                      _showSnackbar(
                                          _t('${_getEntityDisplayName(entityType)} updated successfully',
                                              '${_getEntityDisplayName(entityType, swahili: true)} imesasishwa kikamilifu'),
                                          isError: false);

                                      switch (entityType) {
                                        case 'cell':
                                          await _loadCells();
                                          break;
                                        case 'group':
                                          await _loadGroups();
                                          break;
                                        case 'department':
                                          await _loadDepartments();
                                          break;
                                        case 'family':
                                          await _loadFamilies();
                                          break;
                                      }

                                      Navigator.pop(context);
                                    } catch (e) {
                                      _showSnackbar(
                                          '${_t('Failed to update', 'Imeshindwa kusasisha')}: $e',
                                          isError: true);
                                    } finally {
                                      setState(() => _isUploading = false);
                                    }
                                  },
                            backgroundColor: _primaryColor,
                            textColor: Colors.white,
                            isFullWidth: true,
                            isLoading: _isUploading,
                          ),
                        ],
                      ),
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

  void _showLeadershipSelectionBottomSheet() {
    if (!canAssignLeader) {
      return; // Just don't show the option
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Assign Leader', 'Toa Kiongozi'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.church, color: _primaryColor),
                        title: Text(_t('Church Leader', 'Kiongozi wa Kanisa')),
                        subtitle: Text(_t('Assign pastor, elder, deacon',
                            'Toa mchungaji, mzee, shemasi')),
                        onTap: () {
                          Navigator.pop(context);
                          _showChurchRoleSelection();
                        },
                        trailing: const Icon(Icons.chevron_right),
                      ),
                      const Divider(),
                      ListTile(
                        leading: Icon(Icons.groups, color: _primaryColor),
                        title: Text(_t('Seli Leader', 'Kiongozi wa Seli')),
                        subtitle: Text(_t('Assign leader to a seli',
                            'Toa kiongozi kwenye seli')),
                        onTap: () {
                          Navigator.pop(context);
                          _showEntityListForLeadership('cell');
                        },
                        trailing: const Icon(Icons.chevron_right),
                      ),
                      const Divider(),
                      ListTile(
                        leading: Icon(Icons.work, color: _primaryColor),
                        title: Text(_t('Group Leader', 'Kiongozi wa Kikundi')),
                        subtitle: Text(_t('Assign leader to a group',
                            'Toa kiongozi kwenye kikundi')),
                        onTap: () {
                          Navigator.pop(context);
                          _showEntityListForLeadership('group');
                        },
                        trailing: const Icon(Icons.chevron_right),
                      ),
                      const Divider(),
                      ListTile(
                        leading: Icon(Icons.business, color: _primaryColor),
                        title:
                            Text(_t('Department Leader', 'Kiongozi wa Idara')),
                        subtitle: Text(_t('Assign leader to a department',
                            'Toa kiongozi kwenye idara')),
                        onTap: () {
                          Navigator.pop(context);
                          _showEntityListForLeadership('department');
                        },
                        trailing: const Icon(Icons.chevron_right),
                      ),
                      const Divider(),
                      ListTile(
                        leading:
                            Icon(Icons.family_restroom, color: _primaryColor),
                        title: Text(_t('Family Leader', 'Kiongozi wa Familia')),
                        subtitle: Text(_t('Assign leader to a family',
                            'Toa kiongozi kwenye familia')),
                        onTap: () {
                          Navigator.pop(context);
                          _showEntityListForLeadership('family');
                        },
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEntityListForLeadership(String entityType) {
    List<Map<String, dynamic>> entities;
    String title;

    switch (entityType) {
      case 'cell':
        entities = _cells;
        title = _t('Select Seli', 'Chagua Seli');
        break;
      case 'group':
        entities = _groups;
        title = _t('Select Group', 'Chagua Kikundi');
        break;
      case 'department':
        entities = _departments;
        title = _t('Select Department', 'Chagua Idara');
        break;
      case 'family':
        entities = _families;
        title = _t('Select Family', 'Chagua Familia');
        break;
      default:
        entities = [];
        title = '';
    }

    if (entities.isEmpty) {
      _showSnackbar(
          _t('No ${_getEntityDisplayName(entityType)}s found',
              'Hakuna ${_getEntityDisplayName(entityType, swahili: true)} zilizopatikana'),
          isError: true);
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: ListView.builder(
                  itemCount: entities.length,
                  itemBuilder: (context, index) {
                    final entity = entities[index];
                    return ListTile(
                      leading: Icon(_getEntityIcon(entityType),
                          color: _primaryColor),
                      title: Text(entity['name']),
                      subtitle: Text(
                          '${entity['${entityType}_members']?[0]?['count'] ?? 0} ${_t('members', 'wanachama')}'),
                      onTap: () {
                        Navigator.pop(context);
                        _assignLeaderToEntity(entityType, entity);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showChurchRoleSelection() {
    // Filter and sort church roles by rank
    final churchRoles = _leadershipRoles
        .where((role) => [1, 2, 3, 4].contains(role['category_id']))
        .toList();

    // Sort by rank in descending order
    churchRoles.sort((a, b) => (b['rank'] ?? 0).compareTo(a['rank'] ?? 0));

    String? selectedRoleId;
    String? selectedUserId;
    final titleController = TextEditingController();
    bool _isSaving = false;

    // Group members who are not already leaders at church level
    final availableMembers = _members.where((member) {
      // Check if member is already assigned as church leader
      final isAlreadyLeader = _leadershipAssignments.any((leader) =>
          leader['user_id'] == member['id'] &&
          leader['leadership_level_code'] == 'church');
      return !isAlreadyLeader;
    }).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              decoration: BoxDecoration(
                color: _secondaryBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _primaryBackground,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _t('Assign Church Leader',
                                'Toa Kiongozi wa Kanisa'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: _textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Select Role
                          Text(
                            _t('Select Role', 'Chagua Wadhifa'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Role selection with categories
                          for (final category in _leadershipCategories
                              .where((cat) => [1, 2, 3, 4].contains(cat['id']))
                              .toList())
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category['name'],
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _textPrimary.withOpacity(0.8),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...churchRoles
                                    .where((role) =>
                                        role['category_id'] == category['id'])
                                    .map((role) {
                                  final isSelected =
                                      selectedRoleId == role['id'].toString();
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    color: isSelected
                                        ? _primaryColor.withOpacity(0.1)
                                        : _secondaryBackground,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                        color: isSelected
                                            ? _primaryColor
                                            : _borderColor,
                                        width: isSelected ? 2 : 1,
                                      ),
                                    ),
                                    child: ListTile(
                                      title: Text(
                                        role['name'],
                                        style: TextStyle(
                                          color: _textPrimary,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                        ),
                                      ),
                                      subtitle: role['description'] != null
                                          ? Text(
                                              role['description'],
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: _textSecondary,
                                              ),
                                            )
                                          : null,
                                      leading: Radio<String>(
                                        value: role['id'].toString(),
                                        groupValue: selectedRoleId,
                                        onChanged: (value) {
                                          setState(
                                              () => selectedRoleId = value);
                                        },
                                        activeColor: _primaryColor,
                                      ),
                                      onTap: () {
                                        setState(() => selectedRoleId =
                                            role['id'].toString());
                                      },
                                    ),
                                  );
                                }),
                                const SizedBox(height: 16),
                              ],
                            ),

                          const SizedBox(height: 20),

                          // Select Member
                          if (selectedRoleId != null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _t('Select Member', 'Chagua Mshirika'),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: _textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                if (availableMembers.isEmpty)
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: _warningColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: _warningColor.withOpacity(0.3),
                                      ),
                                    ),
                                    child: Text(
                                      _t('All members already have church leadership roles',
                                          'Washirika wote tayari wana majukumu ya uongozi wa kanisa'),
                                      style: TextStyle(
                                        color: _warningColor,
                                      ),
                                    ),
                                  ),
                                if (availableMembers.isNotEmpty)
                                  ...availableMembers.map((member) {
                                    final isSelected =
                                        selectedUserId == member['id'];
                                    final fullName =
                                        '${member['first_name']} ${member['last_name']}';
                                    final imageUrl =
                                        _getImageUrl(member['profile_image']);

                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      color: isSelected
                                          ? _primaryColor.withOpacity(0.1)
                                          : _secondaryBackground,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        side: BorderSide(
                                          color: isSelected
                                              ? _primaryColor
                                              : _borderColor,
                                          width: isSelected ? 2 : 1,
                                        ),
                                      ),
                                      child: ListTile(
                                        leading: Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color:
                                                _primaryColor.withOpacity(0.1),
                                            image: imageUrl != null
                                                ? DecorationImage(
                                                    image:
                                                        NetworkImage(imageUrl),
                                                    fit: BoxFit.cover,
                                                  )
                                                : null,
                                          ),
                                          child: imageUrl == null
                                              ? Icon(Icons.person,
                                                  size: 20,
                                                  color: _primaryColor)
                                              : null,
                                        ),
                                        title: Text(
                                          fullName,
                                          style: TextStyle(
                                            color: _textPrimary,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.normal,
                                          ),
                                        ),
                                        subtitle: member['email'] != null
                                            ? Text(
                                                member['email'],
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: _textSecondary,
                                                ),
                                              )
                                            : null,
                                        trailing: Radio<String>(
                                          value: member['id'],
                                          groupValue: selectedUserId,
                                          onChanged: (value) {
                                            setState(
                                                () => selectedUserId = value);
                                          },
                                          activeColor: _primaryColor,
                                        ),
                                        onTap: () {
                                          setState(() =>
                                              selectedUserId = member['id']);
                                        },
                                      ),
                                    );
                                  }),
                              ],
                            ),

                          if (selectedRoleId != null && selectedUserId != null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 20),

                                // Custom Title (Optional)
                                Text(
                                  _t('Custom Title (Optional)',
                                      'Kichwa cha Kiarifa (Hiari)'),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: titleController,
                                  decoration: InputDecoration(
                                    hintText: _t(
                                        'E.g., Youth Pastor, Head Deacon',
                                        'Mfano, Mchungaji wa Vijana, Shemasi Mkuu'),
                                    hintStyle: TextStyle(color: _textSecondary),
                                    border: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(_kBorderRadius),
                                      borderSide:
                                          BorderSide(color: _borderColor),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(_kBorderRadius),
                                      borderSide:
                                          BorderSide(color: _borderColor),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(_kBorderRadius),
                                      borderSide: BorderSide(
                                          color: _primaryColor, width: 2),
                                    ),
                                    filled: true,
                                    fillColor: _secondaryBackground,
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Save Button
                                _ModernButton(
                                  text: _t('Assign Leader', 'Toa Kiongozi'),
                                  onPressed: _isSaving
                                      ? null
                                      : () async {
                                          if (selectedRoleId == null ||
                                              selectedUserId == null) {
                                            _showSnackbar(
                                              _t('Please select a role and member',
                                                  'Tafadhali chagua wadhifa na mshirika'),
                                              isError: true,
                                            );
                                            return;
                                          }

                                          setState(() => _isSaving = true);

                                          try {
                                            final selectedRole =
                                                churchRoles.firstWhere((role) =>
                                                    role['id'].toString() ==
                                                    selectedRoleId);

                                            // Create leadership assignment
                                            final assignmentData = {
                                              'user_id': selectedUserId,
                                              'leadership_role_id':
                                                  int.parse(selectedRoleId!),
                                              'leadership_level_id':
                                                  4, // church level
                                              'entity_id': widget.churchId,
                                              'status': 'active',
                                              'start_date': DateTime.now()
                                                  .toIso8601String(),
                                              'title': titleController
                                                      .text.isNotEmpty
                                                  ? titleController.text
                                                  : selectedRole['name'],
                                              'created_at': DateTime.now()
                                                  .toIso8601String(),
                                            };

                                            await supabase
                                                .from('leadership_assignments')
                                                .insert(assignmentData);

                                            _showSnackbar(
                                              _t('Leader assigned successfully',
                                                  'Kiongozi ametolewa kikamilifu'),
                                            );

                                            await _loadLeadershipAssignments();
                                            Navigator.pop(context);
                                          } catch (e) {
                                            _showSnackbar(
                                              '${_t('Failed to assign leader', 'Imeshindwa kutoa kiongozi')}: $e',
                                              isError: true,
                                            );
                                          } finally {
                                            setState(() => _isSaving = false);
                                          }
                                        },
                                  backgroundColor: _primaryColor,
                                  textColor: Colors.white,
                                  isFullWidth: true,
                                  isLoading: _isSaving,
                                ),
                              ],
                            ),
                        ],
                      ),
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

  void _showCategoryDropdown(BuildContext context, String? selectedCategory,
      Function(String?) onChanged) {
    final categories = [
      {'code': 'pastor', 'name': _t('Pastoral', 'Uchungaji')},
      {'code': 'elder', 'name': _t('Elder', 'Wazee')},
      {'code': 'deacon', 'name': _t('Deacon', 'Mashemasi')},
      {'code': 'admin', 'name': _t('Administration', 'Utawala')},
      {'code': 'other', 'name': _t('Other', 'Nyingine')},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Select Category', 'Chagua Kategoria'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Items List
              Expanded(
                child: ListView.builder(
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected = category['code'] == selectedCategory;

                    return ListTile(
                      title: Text(
                        category['name']!,
                        style: TextStyle(
                          color: isSelected ? _primaryColor : _textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      leading: Radio<String>(
                        value: category['code']!,
                        groupValue: selectedCategory,
                        onChanged: (value) {
                          onChanged(value);
                          Navigator.pop(context);
                        },
                        activeColor: _primaryColor,
                      ),
                      onTap: () {
                        onChanged(category['code']!);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getCategoryDisplayName(String categoryCode) {
    switch (categoryCode) {
      case 'pastor':
        return _t('Pastoral', 'Uchungaji');
      case 'elder':
        return _t('Elder', 'Wazee');
      case 'deacon':
        return _t('Deacon', 'Mashemasi');
      case 'admin':
        return _t('Administration', 'Utawala');
      case 'other':
        return _t('Other', 'Nyingine');
      default:
        return categoryCode;
    }
  }

  void _showRoleDropdown(BuildContext context, String category,
      String? selectedRole, Function(String?) onChanged) {
    // Filter roles by category
    final categoryData = _leadershipCategories.firstWhere(
      (cat) => cat['code'] == category,
      orElse: () => {'leadership_roles': []},
    );

    final roles = categoryData['leadership_roles'] as List<dynamic>? ?? [];

    if (roles.isEmpty) {
      _showSnackbar(
          _t('No roles found for this category',
              'Hakuna majukumu yaliyopatikana kwa kategoria hii'),
          isError: true);
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Select Role', 'Chagua Jukumu'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Items List
              Expanded(
                child: ListView.builder(
                  itemCount: roles.length,
                  itemBuilder: (context, index) {
                    final role = roles[index] as Map<String, dynamic>;
                    final roleCode = role['code'];
                    final roleName = role['name'];
                    final isSelected = roleCode == selectedRole;

                    return ListTile(
                      title: Text(
                        roleName,
                        style: TextStyle(
                          color: isSelected ? _primaryColor : _textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      leading: Radio<String>(
                        value: roleCode,
                        groupValue: selectedRole,
                        onChanged: (value) {
                          onChanged(value);
                          Navigator.pop(context);
                        },
                        activeColor: _primaryColor,
                      ),
                      onTap: () {
                        onChanged(roleCode);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getRoleDisplayName(String roleCode) {
    for (final category in _leadershipCategories) {
      final roles = category['leadership_roles'] as List<dynamic>? ?? [];
      for (final role in roles) {
        final roleMap = role as Map<String, dynamic>;
        if (roleMap['code'] == roleCode) {
          return roleMap['name'];
        }
      }
    }
    return roleCode;
  }

  void _showMemberDropdown(BuildContext context, String? selectedUserId,
      Function(String?) onChanged) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Select Member', 'Chagua Mshirika'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: _ModernSearchBar(
                  controller: TextEditingController(),
                  hintText: _t('Search members...', 'Tafuta washirika...'),
                  onChanged: (value) {
                    // Implement search filtering if needed
                  },
                  backgroundColor: _secondaryBackground,
                  textColor: _textPrimary,
                  borderColor: _borderColor,
                ),
              ),

              // Members List
              Expanded(
                child: ListView.builder(
                  itemCount: _members.length,
                  itemBuilder: (context, index) {
                    final member = _members[index];
                    final isSelected = member['id'] == selectedUserId;

                    return ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _primaryColor.withOpacity(0.1),
                          image: _getImageUrl(member['profile_image']) != null
                              ? DecorationImage(
                                  image: NetworkImage(
                                      _getImageUrl(member['profile_image'])!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: _getImageUrl(member['profile_image']) == null
                            ? Icon(Icons.person, size: 20, color: _primaryColor)
                            : null,
                      ),
                      title: Text(
                        '${member['first_name']} ${member['last_name']}',
                        style: TextStyle(
                          color: isSelected ? _primaryColor : _textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(
                        member['email'] ?? member['phone_number'] ?? '',
                        style: TextStyle(
                          color: _textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(Icons.check, color: _primaryColor)
                          : null,
                      onTap: () {
                        onChanged(member['id']);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _assignLeaderToEntity(String entityType, Map<String, dynamic> entity) {
    if (!canAssignLeader) {
      return; // Just don't show the option
    }

    String? selectedRole;
    String? selectedUserId;
    final titleController = TextEditingController();

    // Get roles for this entity type
    final entityRoles = _leadershipRoles.where((role) {
      final category = role['leadership_role_category'];
      return category != null && category['code'] == entityType;
    }).toList();

    if (entityRoles.isEmpty) {
      _showSnackbar(
          _t('No roles available for this entity type',
              'Hakuna majukumu yanayopatikana kwa aina hii ya kitu'),
          isError: true);
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              decoration: BoxDecoration(
                color: _secondaryBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _primaryBackground,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _t('Assign ${_getEntityDisplayName(entityType)} Leader',
                                'Toa Kiongozi wa ${_getEntityDisplayName(entityType, swahili: true)}'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: _textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Entity Info
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _primaryColor.withOpacity(0.05),
                              borderRadius:
                                  BorderRadius.circular(_kBorderRadius),
                              border: Border.all(
                                  color: _primaryColor.withOpacity(0.1)),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _getEntityIcon(entityType),
                                  color: _primaryColor,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    entity['name'],
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: _textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Role Selection
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_t('Leadership Role', 'Jukumu la Uongozi')} *',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _showEntityRoleDropdown(
                                    context, entityRoles, selectedRole,
                                    (value) {
                                  setState(() => selectedRole = value);
                                }),
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: _secondaryBackground,
                                    borderRadius:
                                        BorderRadius.circular(_kBorderRadius),
                                    border: Border.all(color: _borderColor),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          selectedRole != null
                                              ? entityRoles.firstWhere(
                                                  (r) =>
                                                      r['id'].toString() ==
                                                      selectedRole,
                                                  orElse: () => {'name': ''},
                                                )['name']
                                              : _t('Tap to select',
                                                  'Bonyeza kuchagua'),
                                          style: TextStyle(
                                            color: selectedRole != null
                                                ? _textPrimary
                                                : _textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: _textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Member Selection
                          if (selectedRole != null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_t('Select Member', 'Chagua Mshirika')} *',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                InkWell(
                                  onTap: () => _showMemberDropdown(
                                      context, selectedUserId, (value) {
                                    setState(() => selectedUserId = value);
                                  }),
                                  borderRadius:
                                      BorderRadius.circular(_kBorderRadius),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: _secondaryBackground,
                                      borderRadius:
                                          BorderRadius.circular(_kBorderRadius),
                                      border: Border.all(color: _borderColor),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            selectedUserId != null
                                                ? _members.firstWhere(
                                                      (m) =>
                                                          m['id'] ==
                                                          selectedUserId,
                                                      orElse: () => {
                                                        'first_name': '',
                                                        'last_name': ''
                                                      },
                                                    )['first_name'] +
                                                    ' ' +
                                                    _members.firstWhere(
                                                      (m) =>
                                                          m['id'] ==
                                                          selectedUserId,
                                                      orElse: () => {
                                                        'first_name': '',
                                                        'last_name': ''
                                                      },
                                                    )['last_name']
                                                : _t('Tap to select',
                                                    'Bonyeza kuchagua'),
                                            style: TextStyle(
                                              color: selectedUserId != null
                                                  ? _textPrimary
                                                  : _textSecondary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_drop_down,
                                          color: _textSecondary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                          if (selectedUserId != null)
                            const SizedBox(height: 12),

                          // Title
                          if (selectedUserId != null)
                            TextFormField(
                              controller: titleController,
                              decoration: InputDecoration(
                                labelText: _t(
                                    'Leadership Title', 'Kichwa cha Uongozi'),
                                labelStyle: TextStyle(color: _textSecondary),
                                floatingLabelStyle:
                                    TextStyle(color: _primaryColor),
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(_kBorderRadius),
                                  borderSide: BorderSide(color: _borderColor),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(_kBorderRadius),
                                  borderSide: BorderSide(color: _borderColor),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(_kBorderRadius),
                                  borderSide: BorderSide(
                                      color: _primaryColor, width: 2),
                                ),
                                filled: true,
                                fillColor: _secondaryBackground,
                              ),
                            ),

                          if (selectedUserId != null)
                            const SizedBox(height: 20),

                          // Assign Button
                          if (selectedUserId != null && selectedRole != null)
                            _ModernButton(
                              text: _t('Assign Leader', 'Toa Kiongozi'),
                              onPressed: () async {
                                try {
                                  // Get leadership level ID for this entity type
                                  final levelResponse = await supabase
                                      .from('leadership_levels')
                                      .select('id')
                                      .eq('code', entityType)
                                      .single();

                                  await supabase
                                      .from('leadership_assignments')
                                      .insert({
                                    'user_id': selectedUserId,
                                    'leadership_role_id':
                                        int.parse(selectedRole!),
                                    'leadership_level_id': levelResponse['id'],
                                    'entity_id': entity['id'],
                                    'status': 'active',
                                    'start_date':
                                        DateTime.now().toIso8601String(),
                                    'title': titleController.text.isEmpty
                                        ? entityRoles.firstWhere(
                                            (r) =>
                                                r['id'].toString() ==
                                                selectedRole,
                                            orElse: () => {'name': ''},
                                          )['name']
                                        : titleController.text,
                                    'created_at':
                                        DateTime.now().toIso8601String(),
                                  });

                                  await _loadEntityLeaders(entityType);
                                  await _loadLeadershipAssignments();
                                  _showSnackbar(_t(
                                      'Leader assigned successfully',
                                      'Kiongozi ametolewa kikamilifu'));
                                  Navigator.pop(context);
                                } catch (e) {
                                  _showSnackbar(
                                      '${_t('Failed to assign', 'Imeshindwa kutoa')}: $e',
                                      isError: true);
                                }
                              },
                              backgroundColor: _primaryColor,
                              textColor: Colors.white,
                              isFullWidth: true,
                            ),
                        ],
                      ),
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

  void _showEntityRoleDropdown(
      BuildContext context,
      List<Map<String, dynamic>> roles,
      String? selectedRole,
      Function(String?) onChanged) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Select Role', 'Chagua Jukumu'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Items List
              Expanded(
                child: ListView.builder(
                  itemCount: roles.length,
                  itemBuilder: (context, index) {
                    final role = roles[index];
                    final isSelected = role['id'].toString() == selectedRole;

                    return ListTile(
                      title: Text(
                        role['name'],
                        style: TextStyle(
                          color: isSelected ? _primaryColor : _textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      leading: Radio<String>(
                        value: role['id'].toString(),
                        groupValue: selectedRole,
                        onChanged: (value) {
                          onChanged(value);
                          Navigator.pop(context);
                        },
                        activeColor: _primaryColor,
                      ),
                      onTap: () {
                        onChanged(role['id'].toString());
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ========== PERMISSION CHECKERS ==========
  bool _canEditEntity(String entityType) {
    switch (entityType) {
      case 'cell':
        return canEditCell;
      case 'group':
        return canEditGroup;
      case 'department':
        return canEditDepartment;
      case 'family':
        return canEditFamily;
      default:
        return false;
    }
  }

  bool _canDeleteEntity(String entityType) {
    switch (entityType) {
      case 'cell':
        return canDeleteCell;
      case 'group':
        return canDeleteGroup;
      case 'department':
        return canDeleteDepartment;
      case 'family':
        return canDeleteFamily;
      default:
        return false;
    }
  }

  bool _canManageLeadership(String entityType) {
    switch (entityType) {
      case 'cell':
        return canManageCellLeadership;
      case 'group':
        return canManageGroupLeadership;
      case 'department':
        return canManageDepartmentLeadership;
      case 'family':
        return canAssignLeader; // Family uses general leadership permission
      default:
        return false;
    }
  }

  bool _isCurrentUserInEntity(String entityType, int entityId) {
    // Check if current user is a member of this entity
    // This would need to be implemented based on your data structure
    // For now, return false as a placeholder
    return false;
  }

  // ========== ACTION METHODS ==========
  Future<void> _verifyMember(Map<String, dynamic> member) async {
    if (!canVerifyMember) {
      return;
    }

    try {
      final isVerified = member['is_verified'] == true;
      await supabase.from('users').update({
        'is_verified': !isVerified,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', member['id']);

      await _loadMembers();
      _showSnackbar(
        isVerified
            ? _t('Member unverified', 'Mshirika ametolewa uthibitisho')
            : _t('Member verified', 'Mshirika amethibitishwa'),
        isError: false,
      );
    } catch (e) {
      _showSnackbar('${_t('Failed to verify', 'Imeshindwa kuthibitisha')}: $e',
          isError: true);
    }
  }

  Future<void> _attachMemberToEntity(
      String entityType, Map<String, dynamic> member) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Attach to ${_getEntityDisplayName(entityType)}',
                            'Unganisha kwenye ${_getEntityDisplayName(entityType, swahili: true)}'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Member Info
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _primaryColor.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _primaryColor.withOpacity(0.1),
                                image: _getImageUrl(member['profile_image']) !=
                                        null
                                    ? DecorationImage(
                                        image: NetworkImage(_getImageUrl(
                                            member['profile_image'])!),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child:
                                  _getImageUrl(member['profile_image']) == null
                                      ? Icon(Icons.person,
                                          size: 24, color: _primaryColor)
                                      : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${member['first_name']} ${member['last_name']}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Available Entities
                      Text(
                        _t('Available ${_getEntityDisplayName(entityType)}s',
                            '${_getEntityDisplayName(entityType, swahili: true)} zilizopo'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Entities List
                      ..._getAvailableEntities(entityType, member['id'])
                          .map((entity) {
                        return ListTile(
                          leading: Icon(_getEntityIcon(entityType),
                              color: _primaryColor),
                          title: Text(entity['name']),
                          subtitle: Text(
                            '${entity['${entityType}_members']?[0]?['count'] ?? 0} ${_t('members', 'wanachama')}',
                          ),
                          trailing: IconButton(
                            icon: Icon(Icons.add, color: _primaryColor),
                            onPressed: () async {
                              await _addMemberToEntity(
                                  entityType, entity['id'], member['id']);
                              Navigator.pop(context);
                            },
                          ),
                        );
                      }).toList(),

                      if (_getAvailableEntities(entityType, member['id'])
                          .isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            _t('No available ${_getEntityDisplayName(entityType)}s',
                                'Hakuna ${_getEntityDisplayName(entityType, swahili: true)} zilizopo'),
                            style: TextStyle(color: _textSecondary),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Map<String, dynamic>> _getAvailableEntities(
      String entityType, String memberId) {
    List<Map<String, dynamic>> entities;
    switch (entityType) {
      case 'cell':
        entities = _cells;
        break;
      case 'group':
        entities = _groups;
        break;
      case 'department':
        entities = _departments;
        break;
      case 'family':
        entities = _families;
        break;
      default:
        entities = [];
    }

    // Filter out entities where member is already a member
    // This would need actual database queries to check membership
    return entities;
  }

  Future<void> _addMemberToEntity(
      String entityType, int entityId, String memberId) async {
    try {
      final tableName = '${entityType}_members';
      await supabase.from(tableName).insert({
        'user_id': memberId,
        '${entityType}_id': entityId,
        'joined_at': DateTime.now().toIso8601String(),
      });

      _showSnackbar(
          _t('Member added to ${_getEntityDisplayName(entityType)}',
              'Mshirika ameongezwa kwenye ${_getEntityDisplayName(entityType, swahili: true)}'),
          isError: false);

      // Refresh the appropriate data
      switch (entityType) {
        case 'cell':
          await _loadCells();
          break;
        case 'group':
          await _loadGroups();
          break;
        case 'department':
          await _loadDepartments();
          break;
        case 'family':
          await _loadFamilies();
          break;
      }
    } catch (e) {
      _showSnackbar(
          '${_t('Failed to add member', 'Imeshindwa kuongeza mshirika')}: $e',
          isError: true);
    }
  }

  void _showLeaveEntitiesDialog(Map<String, dynamic> member) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_t('Leave Entities', 'Jitoe Katika Vikundi')),
          content: Text(_t(
              'Are you sure you want to leave all entities you are currently a member of?',
              'Una uhakika unataka kujiondoa katika vikundi vyote ulivyo sasa mshirika?')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_t('Cancel', 'Ghairi')),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await _leaveAllEntities(member);
              },
              child: Text(
                _t('Leave', 'Jitoe'),
                style: TextStyle(color: _dangerColor),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _leaveAllEntities(Map<String, dynamic> member) async {
    try {
      // Leave all entities for current user
      await Future.wait([
        supabase.from('cell_members').delete().eq('user_id', widget.userId),
        supabase.from('group_members').delete().eq('user_id', widget.userId),
        supabase
            .from('department_members')
            .delete()
            .eq('user_id', widget.userId),
        supabase.from('family_members').delete().eq('user_id', widget.userId),
      ]);

      _showSnackbar(
          _t('Successfully left all entities',
              'Umejitolea kikamilifu katika vikundi vyote'),
          isError: false);

      // Refresh all data
      await Future.wait([
        _loadCells(),
        _loadGroups(),
        _loadDepartments(),
        _loadFamilies(),
      ]);
    } catch (e) {
      _showSnackbar(
          '${_t('Failed to leave entities', 'Imeshindwa kujitolea')}: $e',
          isError: true);
    }
  }

  Future<void> _deleteMember(Map<String, dynamic> member) async {
    if (!canDeleteMember) {
      return;
    }

    final confirmed = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_t('Delete Member', 'Futa Mshirika')),
          content: Text(_t(
              'Are you sure you want to delete ${member['first_name']} ${member['last_name']}? This action cannot be undone.',
              'Una uhakika unataka kumfuta ${member['first_name']} ${member['last_name']}? Kitendo hakiwezi kubatilishwa.')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(_t('Cancel', 'Ghairi')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                _t('Delete', 'Futa'),
                style: TextStyle(color: _dangerColor),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await supabase.from('users').delete().eq('id', member['id']);

      await _loadMembers();
      _showSnackbar(
          _t('Member deleted successfully', 'Mshirika amefutwa kikamilifu'));
    } catch (e) {
      _showSnackbar(
          '${_t('Failed to delete member', 'Imeshindwa kumfuta mshirika')}: $e',
          isError: true);
    }
  }

  Future<void> _updateLeaderEndDate(Map<String, dynamic> leader) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (date == null) return;

    try {
      await supabase.from('leadership_assignments').update({
        'end_date': date.toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', leader['assignment_id']);

      await _loadLeadershipAssignments();
      _showSnackbar(_t('End date updated', 'Tarehe ya mwisho imesasishwa'));
    } catch (e) {
      _showSnackbar(
          '${_t('Failed to update end date', 'Imeshindwa kusasisha tarehe ya mwisho')}: $e',
          isError: true);
    }
  }

  Future<void> _removeLeadership(Map<String, dynamic> leader) async {
    if (!canRemoveLeader) {
      return;
    }

    final confirmed = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_t('Remove Leader', 'Ondoa Kiongozi')),
          content: Text(_t(
              'Are you sure you want to remove ${leader['first_name']} ${leader['last_name']} from leadership?',
              'Una uhakika unataka kumwondoa ${leader['first_name']} ${leader['last_name']} katika uongozi?')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(_t('Cancel', 'Ghairi')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                _t('Remove', 'Ondoa'),
                style: TextStyle(color: _dangerColor),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await supabase.from('leadership_assignments').update({
        'status': 'inactive',
        'end_date': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', leader['assignment_id']);

      await _loadLeadershipAssignments();

      // Refresh entity leaders
      final entityType = leader['leadership_level_code'];
      if (entityType != null) {
        await _loadEntityLeaders(entityType);
      }

      _showSnackbar(
          _t('Leader removed successfully', 'Kiongozi ameondolewa kikamilifu'));
    } catch (e) {
      _showSnackbar(
          '${_t('Failed to remove leader', 'Imeshindwa kumwondoa kiongozi')}: $e',
          isError: true);
    }
  }

  Future<void> _addMembersToEntity(
      String entityType, Map<String, dynamic> entity) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Add Members to ${entity['name']}',
                            'Ongeza Wanachama kwenye ${entity['name']}'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Entity Info
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _primaryColor.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(_kBorderRadius),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: _primaryColor.withOpacity(0.1),
                                image: _getImageUrl(entity['image']) != null
                                    ? DecorationImage(
                                        image: NetworkImage(
                                            _getImageUrl(entity['image'])!),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: _getImageUrl(entity['image']) == null
                                  ? Icon(_getEntityIcon(entityType),
                                      size: 30, color: _primaryColor)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entity['name'],
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: _textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${entity['${entityType}_members']?[0]?['count'] ?? 0} ${_t('members', 'wanachama')}',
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
                      ),
                      const SizedBox(height: 20),

                      // Available Members
                      Text(
                        _t('Available Members', 'Washirika Waliopo'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Members List with checkboxes
                      ..._getAvailableMembersForEntity(entityType, entity['id'])
                          .map((member) {
                        return CheckboxListTile(
                          title: Text(
                            '${member['first_name']} ${member['last_name']}',
                            style: TextStyle(
                              fontSize: 14,
                              color: _textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            member['email'] ?? member['phone_number'] ?? '',
                            style: TextStyle(
                              fontSize: 12,
                              color: _textSecondary,
                            ),
                          ),
                          value: false,
                          onChanged: (selected) {
                            // Handle selection
                          },
                        );
                      }).toList(),

                      if (_getAvailableMembersForEntity(
                              entityType, entity['id'])
                          .isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            _t('All members are already in this ${_getEntityDisplayName(entityType)}',
                                'Washirika wote tayari wamo katika ${_getEntityDisplayName(entityType, swahili: true)} hii'),
                            style: TextStyle(color: _textSecondary),
                            textAlign: TextAlign.center,
                          ),
                        ),

                      const SizedBox(height: 20),

                      // Add Selected Button
                      _ModernButton(
                        text: _t('Add Selected Members',
                            'Ongeza Washirika Waliochaguliwa'),
                        onPressed: () async {
                          // Implement adding selected members
                          Navigator.pop(context);
                        },
                        backgroundColor: _primaryColor,
                        textColor: Colors.white,
                        isFullWidth: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Map<String, dynamic>> _getAvailableMembersForEntity(
      String entityType, int entityId) {
    // Return members not currently in this entity
    // This would need actual database queries to check membership
    return _members;
  }

  Future<void> _removeMembersFromEntity(
      String entityType, Map<String, dynamic> entity) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Remove Members from ${entity['name']}',
                            'Ondoa Wanachama kwenye ${entity['name']}'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Current Members
                      Text(
                        _t('Current Members', 'Wanachama wa Sasa'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Members List with checkboxes
                      // This would need to fetch actual members from the entity
                      ..._members.map((member) {
                        return CheckboxListTile(
                          title: Text(
                            '${member['first_name']} ${member['last_name']}',
                            style: TextStyle(
                              fontSize: 14,
                              color: _textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            member['email'] ?? member['phone_number'] ?? '',
                            style: TextStyle(
                              fontSize: 12,
                              color: _textSecondary,
                            ),
                          ),
                          value: false,
                          onChanged: (selected) {
                            // Handle selection
                          },
                        );
                      }).toList(),

                      const SizedBox(height: 20),

                      // Remove Selected Button
                      _ModernButton(
                        text: _t('Remove Selected Members',
                            'Ondoa Washirika Waliochaguliwa'),
                        onPressed: () async {
                          // Implement removing selected members
                          Navigator.pop(context);
                        },
                        backgroundColor: _dangerColor,
                        textColor: Colors.white,
                        isFullWidth: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _leaveEntity(
      String entityType, Map<String, dynamic> entity) async {
    final confirmed = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_t('Leave ${entity['name']}', 'Jitoe ${entity['name']}')),
          content: Text(_t('Are you sure you want to leave ${entity['name']}?',
              'Una uhakika unataka kujiondoa katika ${entity['name']}?')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(_t('Cancel', 'Ghairi')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                _t('Leave', 'Jitoe'),
                style: TextStyle(color: _warningColor),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      final tableName = '${entityType}_members';
      await supabase.from(tableName).delete().match({
        'user_id': widget.userId,
        '${entityType}_id': entity['id'],
      });

      _showSnackbar(
          _t('Successfully left ${entity['name']}',
              'Umejitolea kikamilifu katika ${entity['name']}'),
          isError: false);

      // Refresh the appropriate data
      switch (entityType) {
        case 'cell':
          await _loadCells();
          break;
        case 'group':
          await _loadGroups();
          break;
        case 'department':
          await _loadDepartments();
          break;
        case 'family':
          await _loadFamilies();
          break;
      }
    } catch (e) {
      _showSnackbar('${_t('Failed to leave', 'Imeshindwa kujitolea')}: $e',
          isError: true);
    }
  }

  Future<void> _deleteEntity(
      String entityType, Map<String, dynamic> entity) async {
    if (!_canDeleteEntity(entityType)) {
      return;
    }

    final confirmed = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_t('Delete ${entity['name']}', 'Futa ${entity['name']}')),
          content: Text(_t(
              'Are you sure you want to delete ${entity['name']}? This action cannot be undone and will remove all members from this ${_getEntityDisplayName(entityType)}.',
              'Una uhakika unataka kufuta ${entity['name']}? Kitendo hakiwezi kubatilishwa na kitaondoa wanachama wote kutoka katika ${_getEntityDisplayName(entityType, swahili: true)} hii.')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(_t('Cancel', 'Ghairi')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                _t('Delete', 'Futa'),
                style: TextStyle(color: _dangerColor),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      final tableName = entityType == 'family' ? 'families' : '${entityType}s';
      await supabase.from(tableName).delete().eq('id', entity['id']);

      _showSnackbar(
          _t('${_getEntityDisplayName(entityType)} deleted successfully',
              '${_getEntityDisplayName(entityType, swahili: true)} imefutwa kikamilifu'),
          isError: false);

      // Refresh the appropriate data
      switch (entityType) {
        case 'cell':
          await _loadCells();
          break;
        case 'group':
          await _loadGroups();
          break;
        case 'department':
          await _loadDepartments();
          break;
        case 'family':
          await _loadFamilies();
          break;
      }
    } catch (e) {
      _showSnackbar('${_t('Failed to delete', 'Imeshindwa kufuta')}: $e',
          isError: true);
    }
  }

  void _showAddVisitorBottomSheet() {
    if (!canCreateVisitor) {
      return;
    }

    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final notesController = TextEditingController();
    String? _selectedBeliefStatus;
    bool _isCreating = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              decoration: BoxDecoration(
                color: _secondaryBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _primaryBackground,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _t('Add Visitor', 'Ongeza Mgeni'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: _textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // First Name
                          TextFormField(
                            controller: firstNameController,
                            decoration: InputDecoration(
                              labelText:
                                  '${_t('First Name', 'Jina la Kwanza')} *',
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Last Name
                          TextFormField(
                            controller: lastNameController,
                            decoration: InputDecoration(
                              labelText:
                                  '${_t('Last Name', 'Jina la Mwisho')} *',
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Belief Status
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_t('Belief Status', 'Hali ya Imani')} *',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _showBeliefStatusDropdown(
                                    context, _selectedBeliefStatus, (value) {
                                  setState(() => _selectedBeliefStatus = value);
                                }),
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: _secondaryBackground,
                                    borderRadius:
                                        BorderRadius.circular(_kBorderRadius),
                                    border: Border.all(color: _borderColor),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _selectedBeliefStatus != null
                                              ? _beliefStatuses.firstWhere(
                                                  (bs) =>
                                                      bs['id'].toString() ==
                                                      _selectedBeliefStatus,
                                                  orElse: () => {'name': ''},
                                                )['name']
                                              : _t('Tap to select',
                                                  'Bonyeza kuchagua'),
                                          style: TextStyle(
                                            color: _selectedBeliefStatus != null
                                                ? _textPrimary
                                                : _textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: _textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Phone
                          TextFormField(
                            controller: phoneController,
                            decoration: InputDecoration(
                              labelText: _t('Phone', 'Simu'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 12),

                          // Email
                          TextFormField(
                            controller: emailController,
                            decoration: InputDecoration(
                              labelText: _t('Email', 'Barua Pepe'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 12),

                          // Notes
                          TextFormField(
                            controller: notesController,
                            decoration: InputDecoration(
                              labelText: _t('Notes', 'Maelezo'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 20),

                          // Add Button
                          _ModernButton(
                            text: _t('Add Visitor', 'Ongeza Mgeni'),
                            onPressed: _isCreating
                                ? null
                                : () async {
                                    if (firstNameController.text.isEmpty ||
                                        lastNameController.text.isEmpty ||
                                        _selectedBeliefStatus == null) {
                                      _showSnackbar(
                                          _t('Please fill required fields',
                                              'Tafadhali jaza sehemu muhimu'),
                                          isError: true);
                                      return;
                                    }

                                    setState(() => _isCreating = true);

                                    try {
                                      // Create user first
                                      final userResponse = await supabase
                                          .from('users')
                                          .insert({
                                            'first_name':
                                                firstNameController.text,
                                            'last_name':
                                                lastNameController.text,
                                            'phone_number':
                                                phoneController.text.isEmpty
                                                    ? null
                                                    : phoneController.text,
                                            'email':
                                                emailController.text.isEmpty
                                                    ? null
                                                    : emailController.text,
                                            'created_at': DateTime.now()
                                                .toIso8601String(),
                                          })
                                          .select('id')
                                          .single();

                                      final userId = userResponse['id'];

                                      // Add as visitor
                                      await supabase
                                          .from('church_visitors')
                                          .insert({
                                        'user_id': userId,
                                        'church_id': widget.churchId,
                                        'belief_status_id':
                                            int.parse(_selectedBeliefStatus!),
                                        'first_visit_date':
                                            DateTime.now().toIso8601String(),
                                        'last_visit_date':
                                            DateTime.now().toIso8601String(),
                                        'notes': notesController.text.isEmpty
                                            ? null
                                            : notesController.text,
                                        'created_at':
                                            DateTime.now().toIso8601String(),
                                      });

                                      _showSnackbar(_t(
                                          'Visitor added successfully',
                                          'Mgeni ameongezwa kikamilifu'));
                                      await _loadVisitors();
                                      Navigator.pop(context);
                                    } catch (e) {
                                      _showSnackbar(
                                          '${_t('Failed to add visitor', 'Imeshindwa kuongeza mgeni')}: $e',
                                          isError: true);
                                    } finally {
                                      setState(() => _isCreating = false);
                                    }
                                  },
                            backgroundColor: _primaryColor,
                            textColor: Colors.white,
                            isFullWidth: true,
                            isLoading: _isCreating,
                          ),
                        ],
                      ),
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

  void _showBeliefStatusDropdown(BuildContext context,
      String? selectedBeliefStatus, Function(String?) onChanged) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: BoxDecoration(
            color: _secondaryBackground,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _t('Select Belief Status', 'Chagua Hali ya Imani'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: _textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Items List
              Expanded(
                child: ListView.builder(
                  itemCount: _beliefStatuses.length,
                  itemBuilder: (context, index) {
                    final status = _beliefStatuses[index];
                    final isSelected =
                        status['id'].toString() == selectedBeliefStatus;

                    return ListTile(
                      title: Text(
                        status['name'],
                        style: TextStyle(
                          color: isSelected ? _primaryColor : _textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      leading: Radio<String>(
                        value: status['id'].toString(),
                        groupValue: selectedBeliefStatus,
                        onChanged: (value) {
                          onChanged(value);
                          Navigator.pop(context);
                        },
                        activeColor: _primaryColor,
                      ),
                      onTap: () {
                        onChanged(status['id'].toString());
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditVisitorBottomSheet(Map<String, dynamic> visitor) {
    if (!canEditVisitor) {
      return;
    }

    final user = visitor['users'] as Map<String, dynamic>?;
    if (user == null) return;

    final firstNameController = TextEditingController(text: user['first_name']);
    final lastNameController = TextEditingController(text: user['last_name']);
    final phoneController = TextEditingController(text: user['phone_number']);
    final emailController = TextEditingController(text: user['email']);
    final notesController = TextEditingController(text: visitor['notes']);
    String? _selectedBeliefStatus = visitor['belief_status_id']?.toString();
    bool _isUpdating = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              decoration: BoxDecoration(
                color: _secondaryBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _primaryBackground,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _t('Edit Visitor', 'Hariri Mgeni'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: _textSecondary),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // First Name
                          TextFormField(
                            controller: firstNameController,
                            decoration: InputDecoration(
                              labelText:
                                  '${_t('First Name', 'Jina la Kwanza')} *',
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Last Name
                          TextFormField(
                            controller: lastNameController,
                            decoration: InputDecoration(
                              labelText:
                                  '${_t('Last Name', 'Jina la Mwisho')} *',
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Belief Status
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_t('Belief Status', 'Hali ya Imani')} *',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () => _showBeliefStatusDropdown(
                                    context, _selectedBeliefStatus, (value) {
                                  setState(() => _selectedBeliefStatus = value);
                                }),
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: _secondaryBackground,
                                    borderRadius:
                                        BorderRadius.circular(_kBorderRadius),
                                    border: Border.all(color: _borderColor),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _selectedBeliefStatus != null
                                              ? _beliefStatuses.firstWhere(
                                                  (bs) =>
                                                      bs['id'].toString() ==
                                                      _selectedBeliefStatus,
                                                  orElse: () => {'name': ''},
                                                )['name']
                                              : _t('Tap to select',
                                                  'Bonyeza kuchagua'),
                                          style: TextStyle(
                                            color: _selectedBeliefStatus != null
                                                ? _textPrimary
                                                : _textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: _textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Phone
                          TextFormField(
                            controller: phoneController,
                            decoration: InputDecoration(
                              labelText: _t('Phone', 'Simu'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 12),

                          // Email
                          TextFormField(
                            controller: emailController,
                            decoration: InputDecoration(
                              labelText: _t('Email', 'Barua Pepe'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 12),

                          // Notes
                          TextFormField(
                            controller: notesController,
                            decoration: InputDecoration(
                              labelText: _t('Notes', 'Maelezo'),
                              labelStyle: TextStyle(color: _textSecondary),
                              floatingLabelStyle:
                                  TextStyle(color: _primaryColor),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide: BorderSide(color: _borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(_kBorderRadius),
                                borderSide:
                                    BorderSide(color: _primaryColor, width: 2),
                              ),
                              filled: true,
                              fillColor: _secondaryBackground,
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 20),

                          // Update Button
                          _ModernButton(
                            text: _t('Update Visitor', 'Sasisha Mgeni'),
                            onPressed: _isUpdating
                                ? null
                                : () async {
                                    if (firstNameController.text.isEmpty ||
                                        lastNameController.text.isEmpty ||
                                        _selectedBeliefStatus == null) {
                                      _showSnackbar(
                                          _t('Please fill required fields',
                                              'Tafadhali jaza sehemu muhimu'),
                                          isError: true);
                                      return;
                                    }

                                    setState(() => _isUpdating = true);

                                    try {
                                      // Update user
                                      await supabase.from('users').update({
                                        'first_name': firstNameController.text,
                                        'last_name': lastNameController.text,
                                        'phone_number':
                                            phoneController.text.isEmpty
                                                ? null
                                                : phoneController.text,
                                        'email': emailController.text.isEmpty
                                            ? null
                                            : emailController.text,
                                        'updated_at':
                                            DateTime.now().toIso8601String(),
                                      }).eq('id', user['id']);

                                      // Update visitor record
                                      await supabase
                                          .from('church_visitors')
                                          .update({
                                        'belief_status_id':
                                            int.parse(_selectedBeliefStatus!),
                                        'notes': notesController.text.isEmpty
                                            ? null
                                            : notesController.text,
                                        'updated_at':
                                            DateTime.now().toIso8601String(),
                                      }).eq('id', visitor['id']);

                                      _showSnackbar(_t(
                                          'Visitor updated successfully',
                                          'Mgeni amesasishwa kikamilifu'));
                                      await _loadVisitors();
                                      Navigator.pop(context);
                                    } catch (e) {
                                      _showSnackbar(
                                          '${_t('Failed to update visitor', 'Imeshindwa kusasisha mgeni')}: $e',
                                          isError: true);
                                    } finally {
                                      setState(() => _isUpdating = false);
                                    }
                                  },
                            backgroundColor: _primaryColor,
                            textColor: Colors.white,
                            isFullWidth: true,
                            isLoading: _isUpdating,
                          ),
                        ],
                      ),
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

  Future<void> _convertVisitorToMember(Map<String, dynamic> visitor) async {
    final user = visitor['users'] as Map<String, dynamic>?;
    if (user == null) return;

    final confirmed = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_t('Convert to Member', 'Badili kuwa Mshirika')),
          content: Text(_t(
              'Are you sure you want to convert ${user['first_name']} ${user['last_name']} from visitor to member?',
              'Una uhakika unataka kumbadilisha ${user['first_name']} ${user['last_name']} kutoka mgeni kuwa mshirika?')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(_t('Cancel', 'Ghairi')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                _t('Convert', 'Badili'),
                style: TextStyle(color: _successColor),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      // Add to church membership
      await supabase.from('church_memberships').insert({
        'user_id': user['id'],
        'church_id': widget.churchId,
        'status': 'active',
        'join_date': DateTime.now().toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
      });

      // Delete visitor record
      await supabase.from('church_visitors').delete().eq('id', visitor['id']);

      _showSnackbar(
          _t('Visitor converted to member successfully',
              'Mgeni amebadilishwa kuwa mshirika kikamilifu'),
          isError: false);

      await _loadVisitors();
      await _loadMembers();
    } catch (e) {
      _showSnackbar(
          '${_t('Failed to convert visitor', 'Imeshindwa kumbadilisha mgeni')}: $e',
          isError: true);
    }
  }

  Future<void> _deleteVisitor(Map<String, dynamic> visitor) async {
    if (!canDeleteVisitor) {
      return;
    }

    final user = visitor['users'] as Map<String, dynamic>?;
    if (user == null) return;

    final confirmed = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_t('Delete Visitor', 'Futa Mgeni')),
          content: Text(_t(
              'Are you sure you want to delete ${user['first_name']} ${user['last_name']}? This will also delete their visitor record.',
              'Una uhakika unataka kumfuta ${user['first_name']} ${user['last_name']}? Hii pia itafuta rekodi yake ya mgeni.')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(_t('Cancel', 'Ghairi')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                _t('Delete', 'Futa'),
                style: TextStyle(color: _dangerColor),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      // Delete visitor record first
      await supabase.from('church_visitors').delete().eq('id', visitor['id']);

      // Check if user is also a member
      final membership = await supabase
          .from('church_memberships')
          .select()
          .eq('user_id', user['id'])
          .eq('church_id', widget.churchId)
          .maybeSingle();

      // Only delete user if they're not a member
      if (membership == null) {
        await supabase.from('users').delete().eq('id', user['id']);
      }

      _showSnackbar(
          _t('Visitor deleted successfully', 'Mgeni amefutwa kikamilifu'));
      await _loadVisitors();
    } catch (e) {
      _showSnackbar(
          '${_t('Failed to delete visitor', 'Imeshindwa kumfuta mgeni')}: $e',
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: _primaryColor),
            const SizedBox(height: 16),
            Text(
              _t('Loading church data...', 'Inapakia data za kanisa...'),
              style: TextStyle(color: _textSecondary),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: _primaryBackground,
      body: Column(
        children: [
          // Header with Church Name
          if (_churchData != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: _secondaryBackground,
                border: Border(bottom: BorderSide(color: _borderColor)),
              ),
              child: Row(
                children: [
                  Icon(Icons.church, color: _primaryColor, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _churchData!['name'] ?? _t('Church', 'Kanisa'),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

          // Tab Bar
          Container(
            decoration: BoxDecoration(
              color: _secondaryBackground,
              border: Border(bottom: BorderSide(color: _borderColor)),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: _primaryColor,
              unselectedLabelColor: _textSecondary,
              indicatorColor: _primaryColor,
              indicatorSize: TabBarIndicatorSize.tab,
              isScrollable: true,
              tabs: [
                Tab(text: _t('Overview', 'Maelezo')),
                Tab(text: _t('Leadership', 'Uongozi')),
                Tab(text: _t('Members', 'Washirika')),
                Tab(text: _t('Families', 'Familia')),
                Tab(text: _t('Cells', 'Seli')),
                Tab(text: _t('Groups', 'Makundi')),
                Tab(text: _t('Departments', 'Idara')),
                Tab(text: _t('Visitors', 'Wageni')),
              ],
            ),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildLeadershipTab(),
                _buildMembersTab(),
                _buildFamiliesTab(),
                _buildCellsTab(),
                _buildGroupsTab(),
                _buildDepartmentsTab(),
                _buildVisitorsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}