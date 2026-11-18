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

class ConnectToChurch extends StatefulWidget {
  const ConnectToChurch({
    super.key,
    this.width,
    this.height,
    required this.states,
    required this.churches,
    required this.userId,
    this.onComplete,
    this.primaryColor,
    this.secondaryColor,
    this.primaryBackgroundColor,
    this.secondaryBackgroundColor,
    this.boarderColor,
    this.verificationBadge,
  });

  final double? width;
  final double? height;
  final List<StatesStruct> states;
  final List<ChurchesStruct> churches;
  final String userId;
  final Future Function(bool isChurchCreated, bool isUserSeniorPastor,
      int? selectedChurchId, ChurchesStruct? createdChurch)? onComplete;
  final Color? primaryColor;
  final Color? secondaryColor;
  final Color? primaryBackgroundColor;
  final Color? secondaryBackgroundColor;
  final Color? boarderColor;
  final Widget? verificationBadge;

  @override
  State<ConnectToChurch> createState() => _ConnectToChurchState();
}

class _ConnectToChurchState extends State<ConnectToChurch> {
  // State management
  ChurchFlowStep _currentStep = ChurchFlowStep.selectChurch;
  bool _isSwahili = false;

  // Selection data
  StatesStruct? _selectedState;
  ChurchesStruct? _selectedChurch;
  final TextEditingController _searchController = TextEditingController();
  List<ChurchesStruct> _searchResults = [];

  // Form data (for new church creation)
  bool _isSeniorPastor = true;
  TextEditingController _churchNameController = TextEditingController();
  TextEditingController _seniorPastorNameController = TextEditingController();
  TextEditingController _seniorPastorPhoneController = TextEditingController();
  TextEditingController _positionController = TextEditingController();

  // State search controller
  final TextEditingController _stateSearchController = TextEditingController();

  // Colors
  Color get _primaryColor =>
      widget.primaryColor ?? Theme.of(context).primaryColor;
  Color get _secondaryColor =>
      widget.secondaryColor ?? Theme.of(context).colorScheme.secondary;
  Color get _primaryBackgroundColor =>
      widget.primaryBackgroundColor ?? Theme.of(context).colorScheme.background;
  Color get _secondaryBackgroundColor =>
      widget.secondaryBackgroundColor ?? Theme.of(context).colorScheme.surface;
  Color get _borderColor =>
      widget.boarderColor ?? Theme.of(context).dividerColor;

  Color get _cardColor => _secondaryBackgroundColor;
  Color get _textColor => Theme.of(context).brightness == Brightness.dark
      ? Colors.white
      : const Color(0xFF1A202C);
  Color get _secondaryTextColor =>
      Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[400]!
          : Colors.grey[600]!;
  Color get _successColor => const Color(0xFF66BB6A);
  Color get _warningColor => const Color(0xFFFFA726);

  // Modal background color
  Color get _modalBackgroundColor => _secondaryBackgroundColor;

  @override
  void initState() {
    super.initState();
    _isSwahili = FFLocalizations.of(context).languageCode == 'sw';
    _searchResults = List<ChurchesStruct>.from(widget.churches);
    _sortChurches();
  }

  void _sortChurches() {
    _searchResults.sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _stateSearchController.dispose();
    _churchNameController.dispose();
    _seniorPastorNameController.dispose();
    _seniorPastorPhoneController.dispose();
    _positionController.dispose();
    super.dispose();
  }

  // Text translation
  String _t(String english, String swahili) {
    return _isSwahili ? swahili : english;
  }

  // Search and filter churches
  void _filterChurches() {
    final searchQuery = _searchController.text.toLowerCase().trim();

    setState(() {
      if (searchQuery.isEmpty && _selectedState == null) {
        _searchResults = List<ChurchesStruct>.from(widget.churches);
        _sortChurches();
        return;
      }

      // Apply filters
      _searchResults = widget.churches.where((church) {
        // State filter
        final matchesState =
            _selectedState == null || church.stateId == _selectedState!.id;

        if (!matchesState) return false;

        // Search filter
        if (searchQuery.isEmpty) return true;

        // Search in multiple fields
        final churchName = (church.name ?? '').toLowerCase();
        final cityName = (church.cityName ?? '').toLowerCase();
        final stateName = (church.stateName ?? '').toLowerCase();
        final address = (church.address ?? '').toLowerCase();

        return churchName.contains(searchQuery) ||
            cityName.contains(searchQuery) ||
            stateName.contains(searchQuery) ||
            address.contains(searchQuery);
      }).toList();

      _sortChurches();
    });
  }

  // Clear all filters
  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedState = null;
      _searchResults = List<ChurchesStruct>.from(widget.churches);
      _sortChurches();
    });
  }

  // Extract image URL from string format
  (String?, String?) _extractImageData(String? imageString) {
    if (imageString == null || imageString.isEmpty) {
      return (null, null);
    }

    try {
      final parts = imageString.split(',');
      if (parts.length >= 2) {
        return (parts[0], parts[1]);
      } else if (parts.length == 1) {
        return (parts[0], null);
      }
    } catch (e) {
      print('Error parsing image string: $e');
    }

    return (imageString, null);
  }

  // Build verification details JSON
  String _buildVerificationDetails() {
    final Map<String, dynamic> data = {
      "request_type":
          _isSeniorPastor ? "senior_pastor" : "authorized_representative",
      "submitted_by_user_id": widget.userId,
      "submitted_at": DateTime.now().toUtc().toIso8601String(),
      "authorization": {
        "is_authorized": true,
        "authorized_by": _isSeniorPastor ? "self" : "senior_pastor"
      }
    };

    if (!_isSeniorPastor) {
      data["senior_pastor"] = {
        "full_name": _seniorPastorNameController.text,
        "phone_number": _seniorPastorPhoneController.text
      };
      data["authorized_person"] = {"position": _positionController.text};
    }

    return jsonEncode(data);
  }

  // Validation
  bool _validateForm() {
    switch (_currentStep) {
      case ChurchFlowStep.seniorPastorForm:
        return _churchNameController.text.isNotEmpty && _selectedState != null;
      case ChurchFlowStep.authorizedPersonForm:
        return _churchNameController.text.isNotEmpty &&
            _selectedState != null &&
            _seniorPastorNameController.text.isNotEmpty &&
            _seniorPastorPhoneController.text.isNotEmpty &&
            _positionController.text.isNotEmpty;
      default:
        return false;
    }
  }

  // Submit church creation
  void _submitChurchCreation() {
    if (!_validateForm()) return;

    // Create church struct
    final createdChurch = ChurchesStruct(
      id: 0,
      name: _churchNameController.text,
      stateId: _selectedState!.id,
      stateName: _selectedState!.name,
      cityId: _selectedState!.cityId,
      cityName: _selectedState!.cityName,
      countryId: _selectedState!.countryId,
      countryName: _selectedState!.countryName,
      churchCode: '',
      dataUpdated: false,
      aboutChurch: '',
      mapLocation: '',
      mapLat: 0.0,
      mapLng: 0.0,
      address: '',
      image: '',
      contactPhone: '',
      churchStatusId: 1,
      churchStatusName: 'Active',
      isVerified: false,
      verificationStatus: 'pending',
      rejectionReason: '',
      verificationDetails: _buildVerificationDetails(),
      createdBy: widget.userId,
      createdAt: DateTime.now().toIso8601String(),
    );

    // Call onComplete callback
    if (widget.onComplete != null) {
      widget.onComplete!(true, _isSeniorPastor, null, createdChurch);
    }
  }

  // Show confirmation dialog for church selection
  void _showChurchConfirmationDialog(ChurchesStruct church) {
    final (imageUrl, blurHash) = _extractImageData(church.image);
    final isVerified = church.isVerified ?? false;

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: _modalBackgroundColor,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
            constraints: const BoxConstraints(maxWidth: 500),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with title and close button
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _cardColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      border: Border(
                        bottom: BorderSide(color: _borderColor),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _t('Connect to Church', 'Jiunganishe na Kanisa'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _textColor,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                            setState(() {
                              _selectedChurch = null;
                            });
                          },
                          icon: Icon(Icons.close, color: _secondaryTextColor),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          iconSize: 20,
                        ),
                      ],
                    ),
                  ),

                  // Church Image
                  if (imageUrl != null)
                    Container(
                      width: double.infinity,
                      height: 180,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                        image: DecorationImage(
                          image: NetworkImage(imageUrl),
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      height: 140,
                      decoration: BoxDecoration(
                        color: _primaryColor.withOpacity(0.1),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: Icon(
                        Icons.church,
                        color: _primaryColor,
                        size: 60,
                      ),
                    ),

                  // Church Details
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Church Name with Verification Badge
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                church.name ?? '',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: _textColor,
                                ),
                              ),
                            ),
                            if (isVerified)
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                child: _buildVerificationBadge(),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Church Details
                        _buildDialogDetailItem(
                          Icons.place_outlined,
                          _t('Province', 'Jimbo'),
                          church.stateName ?? '',
                        ),
                        _buildDialogDetailItem(
                          Icons.location_city_outlined,
                          _t('City', 'Mji'),
                          church.cityName ?? '',
                        ),
                        if (church.address?.isNotEmpty ?? false)
                          _buildDialogDetailItem(
                            Icons.home_outlined,
                            _t('Address', 'Anwani'),
                            church.address!,
                          ),
                        if (church.contactPhone?.isNotEmpty ?? false)
                          _buildDialogDetailItem(
                            Icons.phone_outlined,
                            _t('Phone', 'Simu'),
                            church.contactPhone!,
                          ),
                      ],
                    ),
                  ),

                  // Action Buttons
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _cardColor,
                      border: Border(
                        top: BorderSide(color: _borderColor),
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              setState(() {
                                _selectedChurch = null;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: _borderColor),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              _t('Cancel', 'Ghairi'),
                              style: TextStyle(color: _textColor),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              if (widget.onComplete != null) {
                                widget.onComplete!(
                                    false, false, church.id, null);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              _t('Yes, Connect', 'Ndio, Jiunganishe'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVerificationBadge() {
    // Use custom badge if provided, otherwise use default with secondary color
    if (widget.verificationBadge != null) {
      return widget.verificationBadge!;
    }

    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: _secondaryColor,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.check,
        size: 14,
        color: Colors.white,
      ),
    );
  }

  Widget _buildDialogDetailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: _secondaryTextColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: _secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    color: _textColor,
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

  // Navigate back (smart navigation)
  void _navigateBack() {
    if (_currentStep == ChurchFlowStep.selectChurch) {
      // If on main screen, close widget
      Navigator.of(context).pop();
    } else {
      // If in any other section, go back to previous step
      _goBack();
    }
  }

  // Show state dropdown with search
  void _showStateDropdown() {
    List<StatesStruct> filteredStates = List<StatesStruct>.from(widget.states);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _modalBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void filterStates(String query) {
              setModalState(() {
                if (query.isEmpty) {
                  filteredStates = List<StatesStruct>.from(widget.states);
                } else {
                  filteredStates = widget.states
                      .where((state) =>
                          (state.name ?? '')
                              .toLowerCase()
                              .contains(query.toLowerCase()) ||
                          (state.cityName ?? '')
                              .toLowerCase()
                              .contains(query.toLowerCase()))
                      .toList();
                }
                filteredStates
                    .sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));
              });
            }

            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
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
                      children: [
                        Text(
                          _t('Filter by Province', 'Chuja kwa Jimbo'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _textColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _stateSearchController,
                          decoration: InputDecoration(
                            hintText:
                                _t('Search provinces...', 'Tafuta majimbo...'),
                            hintStyle: TextStyle(color: _secondaryTextColor),
                            prefixIcon:
                                Icon(Icons.search, color: _primaryColor),
                            suffixIcon: _stateSearchController.text.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.clear,
                                        size: 18, color: _secondaryTextColor),
                                    onPressed: () {
                                      _stateSearchController.clear();
                                      filterStates('');
                                    },
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: _primaryBackgroundColor,
                          ),
                          onChanged: filterStates,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount:
                          filteredStates.length + 1, // +1 for "All States"
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          // "All Provinces" option
                          return ListTile(
                            tileColor: _modalBackgroundColor,
                            leading: _selectedState == null
                                ? Icon(Icons.check_circle, color: _primaryColor)
                                : Icon(Icons.circle_outlined,
                                    color: _secondaryTextColor),
                            title: Text(
                              _t('All Provinces', 'Majimbo Yote'),
                              style: TextStyle(color: _textColor),
                            ),
                            trailing: Text(
                              '${widget.churches.length}',
                              style: TextStyle(color: _secondaryTextColor),
                            ),
                            onTap: () {
                              setState(() {
                                _selectedState = null;
                              });
                              _filterChurches();
                              Navigator.pop(context);
                              _stateSearchController.clear();
                            },
                          );
                        }

                        final state = filteredStates[index - 1];
                        final isSelected = _selectedState?.id == state.id;
                        final churchCount = widget.churches
                            .where((church) => church.stateId == state.id)
                            .length;

                        return ListTile(
                          tileColor: _modalBackgroundColor,
                          leading: isSelected
                              ? Icon(Icons.check_circle, color: _primaryColor)
                              : Icon(Icons.circle_outlined,
                                  color: _secondaryTextColor),
                          title: Text(
                            state.name ?? '',
                            style: TextStyle(color: _textColor),
                          ),
                          subtitle: Text(
                            '${state.cityName ?? ''}, ${state.countryName ?? ''}',
                            style: TextStyle(color: _secondaryTextColor),
                          ),
                          trailing: Text(
                            '$churchCount',
                            style: TextStyle(color: _secondaryTextColor),
                          ),
                          onTap: () {
                            setState(() {
                              _selectedState = state;
                            });
                            _filterChurches();
                            Navigator.pop(context);
                            _stateSearchController.clear();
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
      },
    ).then((_) {
      // Clear search when modal closes
      _stateSearchController.clear();
    });
  }

  // UI Components

  Widget _buildHeader() {
    String title;
    switch (_currentStep) {
      case ChurchFlowStep.selectChurch:
        title = _t('Connect to Your Church', 'Jiunganishe na Kanisa');
        break;
      case ChurchFlowStep.explanation:
        title = _t('Church Not Listed?', 'Kanisa Halijaorodheshwa?');
        break;
      case ChurchFlowStep.seniorPastorForm:
        title = _t('Create Church Account', 'Fungua Akaunti ya Kanisa');
        break;
      case ChurchFlowStep.authorizedPersonForm:
        title = _t('Authorized Creation', 'Fungua Kwa Idhini');
        break;
      case ChurchFlowStep.reviewAndSubmit:
        title = _t('Review & Submit', 'Hakiki na Wasilisha');
        break;
      default:
        title = _t('Connect to Your Church', 'Jiunganishe na Kanisa');
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        border: Border(
          bottom: BorderSide(color: _borderColor),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _navigateBack,
            icon: Icon(Icons.arrow_back, color: _textColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _cardColor,
        border: Border(
          bottom: BorderSide(color: _borderColor),
        ),
      ),
      child: Column(
        children: [
          // Search Field
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: _t('Search by name, province or address...',
                  'Tafuta kwa jina, jimbo au anwani...'),
              hintStyle: TextStyle(color: _secondaryTextColor),
              prefixIcon: Icon(Icons.search, color: _secondaryTextColor),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear,
                          size: 18, color: _secondaryTextColor),
                      onPressed: () {
                        _searchController.clear();
                        _filterChurches();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: _borderColor),
              ),
              filled: true,
              fillColor: _primaryBackgroundColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
            onChanged: (value) => _filterChurches(),
          ),
          const SizedBox(height: 8),

          // Filter by Province (clickable text)
          GestureDetector(
            onTap: _showStateDropdown,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.filter_list,
                    size: 16,
                    color: _primaryColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _t('Filter by Province', 'Chuja kwa Jimbo'),
                    style: TextStyle(
                      fontSize: 14,
                      color: _primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveFilterIndicator() {
    if (_selectedState == null && _searchController.text.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _primaryColor.withOpacity(0.1),
        border: Border(
          bottom: BorderSide(color: _borderColor),
        ),
      ),
      child: Row(
        children: [
          if (_selectedState != null)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _primaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Text(
                    _selectedState!.name ?? '',
                    style: TextStyle(
                      fontSize: 12,
                      color: _primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedState = null;
                      });
                      _filterChurches();
                    },
                    child: Icon(
                      Icons.close,
                      size: 14,
                      color: _primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          if (_searchController.text.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _secondaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Text(
                    '${_t('Search', 'Tafuta')}: ${_searchController.text}',
                    style: TextStyle(
                      fontSize: 12,
                      color: _secondaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      _filterChurches();
                    },
                    child: Icon(
                      Icons.close,
                      size: 14,
                      color: _secondaryColor,
                    ),
                  ),
                ],
              ),
            ),
          const Spacer(),
          TextButton(
            onPressed: _clearFilters,
            child: Text(
              _t('Clear all', 'Futa yote'),
              style: TextStyle(
                fontSize: 12,
                color: _primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChurchCard(ChurchesStruct church) {
    final (imageUrl, blurHash) = _extractImageData(church.image);
    final isVerified = church.isVerified ?? false;

    return GestureDetector(
      onTap: () {
        _showChurchConfirmationDialog(church);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Church Image
            if (imageUrl != null)
              Container(
                width: 60,
                height: 60,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: NetworkImage(imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              )
            else
              Container(
                width: 60,
                height: 60,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: _primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.church,
                  color: _primaryColor,
                  size: 30,
                ),
              ),

            // Church Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Church Name with Verification Badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          church.name ?? '',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isVerified)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          child: _buildVerificationBadge(),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Province (State)
                  if (church.stateName?.isNotEmpty ?? false)
                    Row(
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 12,
                          color: _secondaryTextColor,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            church.stateName!,
                            style: TextStyle(
                              fontSize: 13,
                              color: _secondaryTextColor,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                  // Address
                  if (church.address?.isNotEmpty ?? false)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.home_outlined,
                            size: 12,
                            color: _secondaryTextColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              church.address!,
                              style: TextStyle(
                                fontSize: 12,
                                color: _secondaryTextColor,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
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

  Widget _buildChurchList() {
    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 60,
              color: _secondaryTextColor.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              _t('No churches found', 'Hakuna makanisa yaliyopatikana'),
              style: TextStyle(
                fontSize: 16,
                color: _secondaryTextColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (_selectedState != null || _searchController.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ElevatedButton(
                  onPressed: _clearFilters,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    _t('Clear filters', 'Futa vichujio'),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        return _buildChurchCard(_searchResults[index]);
      },
    );
  }

  Widget _buildExplanationScreen() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.info_outline, size: 30, color: _primaryColor),
          ),
          const SizedBox(height: 16),
          Text(
            _t('Church Not Found?', 'Kanisa Halijapatikana?'),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _t('You can create a new church account if you are the Senior Pastor or authorized by the church leadership.',
                'Unaweza kufungua akaunti mpya ya kanisa ikiwa wewe ni Mchungaji Kiongozi au umeidhinishwa na uongozi wa kanisa.'),
            style: TextStyle(
              fontSize: 14,
              color: _secondaryTextColor,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          // Senior Pastor Option
          GestureDetector(
            onTap: () {
              setState(() {
                _isSeniorPastor = true;
                _goToStep(ChurchFlowStep.seniorPastorForm);
              });
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _primaryBackgroundColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _primaryColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.person_outlined, color: _primaryColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('I am the Senior Pastor',
                              'Mimi ni Mchungaji Kiongozi'),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _t('Create church account directly',
                              'Fungua akaunti ya kanisa moja kwa moja'),
                          style: TextStyle(
                            fontSize: 14,
                            color: _secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: _primaryColor),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Authorized Person Option
          GestureDetector(
            onTap: () {
              setState(() {
                _isSeniorPastor = false;
                _goToStep(ChurchFlowStep.authorizedPersonForm);
              });
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _primaryBackgroundColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _secondaryColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _secondaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.group_outlined, color: _secondaryColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('I am authorized by Senior Pastor',
                              'Nimeidhinishwa na Mchungaji Kiongozi'),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _t('Create on behalf of Senior Pastor',
                              'Fungua kwa niaba ya Mchungaji Kiongozi'),
                          style: TextStyle(
                            fontSize: 14,
                            color: _secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: _secondaryColor),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeniorPastorForm() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('Church Details', 'Taarifa za Kanisa'),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _t('Fill in your church information',
                'Jaza taarifa za kanisa lako'),
            style: TextStyle(
              fontSize: 14,
              color: _secondaryTextColor,
            ),
          ),
          const SizedBox(height: 24),
          // Church Name
          TextField(
            controller: _churchNameController,
            decoration: InputDecoration(
              labelText: _t('Official Church Name', 'Jina Rasmi la Kanisa'),
              hintText: _t('Enter registered church name',
                  'Ingiza jina lililosajiliwa la kanisa'),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _primaryColor, width: 2),
              ),
              prefixIcon: Icon(Icons.church_outlined, color: _primaryColor),
            ),
          ),
          const SizedBox(height: 16),
          // Province Selection (searchable dropdown)
          Text(
            _t('Select Province', 'Chagua Jimbo'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              // Show state selection modal
              _showStateSelectionModal(
                onStateSelected: (state) {
                  setState(() {
                    _selectedState = state;
                  });
                },
                selectedState: _selectedState,
                title: _t('Select Province', 'Chagua Jimbo'),
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _borderColor,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(12),
                color: _primaryBackgroundColor,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.map_outlined,
                    color: _primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _selectedState?.name ??
                          _t('Choose your province', 'Chagua jimbo lako'),
                      style: TextStyle(
                        color: _selectedState != null
                            ? _textColor
                            : _secondaryTextColor,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: _secondaryTextColor,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_selectedState != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _secondaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _secondaryColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _t('Location Details', 'Maelezo ya Eneo'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.location_city_outlined,
                          size: 16, color: _secondaryTextColor),
                      const SizedBox(width: 8),
                      Text(
                        _selectedState!.cityName ?? '',
                        style: TextStyle(color: _textColor),
                      ),
                      const Spacer(),
                      Icon(Icons.flag_outlined,
                          size: 16, color: _secondaryTextColor),
                      const SizedBox(width: 8),
                      Text(
                        _selectedState!.countryName ?? '',
                        style: TextStyle(color: _textColor),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 32),
          // Note for Senior Pastor
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _successColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _successColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_outlined, color: _successColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _t('As Senior Pastor, your identity will be verified during the approval process.',
                        'Kama Mchungaji Kiongozi, utambulisho wako utathibitishwa wakati wa mchakato wa idhini.'),
                    style: TextStyle(
                      fontSize: 14,
                      color: _textColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthorizedPersonForm() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('Authorization Details', 'Taarifa za Idhini'),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _t('Fill in Senior Pastor information',
                'Jaza taarifa za Mchungaji Kiongozi'),
            style: TextStyle(
              fontSize: 14,
              color: _secondaryTextColor,
            ),
          ),
          const SizedBox(height: 24),
          // Senior Pastor Name
          TextField(
            controller: _seniorPastorNameController,
            decoration: InputDecoration(
              labelText: _t('Senior Pastor Full Name',
                  'Jina Kamili la Mchungaji Kiongozi'),
              hintText: _t('Enter Senior Pastor name',
                  'Ingiza jina la Mchungaji Kiongozi'),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _primaryColor, width: 2),
              ),
              prefixIcon: Icon(Icons.person_outline, color: _primaryColor),
            ),
          ),
          const SizedBox(height: 16),
          // Senior Pastor Phone
          TextField(
            controller: _seniorPastorPhoneController,
            decoration: InputDecoration(
              labelText: _t('Senior Pastor Phone Number',
                  'Nambari ya Simu ya Mchungaji Kiongozi'),
              hintText: _t('Enter phone number', 'Ingiza nambari ya simu'),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _primaryColor, width: 2),
              ),
              prefixIcon: Icon(Icons.phone_outlined, color: _primaryColor),
            ),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          // User Position
          TextField(
            controller: _positionController,
            decoration: InputDecoration(
              labelText: _t('Your Position in Church', 'Jukumu Lako Kanisani'),
              hintText: _t('e.g., Secretary, Elder, Administrator',
                  'Mf., Katibu, Mzee, Msimamizi'),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _primaryColor, width: 2),
              ),
              prefixIcon: Icon(Icons.work_outline, color: _primaryColor),
            ),
          ),
          const SizedBox(height: 16),
          // Church Details
          Text(
            _t('Church Details', 'Taarifa za Kanisa'),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _churchNameController,
            decoration: InputDecoration(
              labelText: _t('Official Church Name', 'Jina Rasmi la Kanisa'),
              hintText: _t('Enter registered church name',
                  'Ingiza jina lililosajiliwa la kanisa'),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _secondaryColor, width: 2),
              ),
              prefixIcon: Icon(Icons.church_outlined, color: _secondaryColor),
            ),
          ),
          const SizedBox(height: 16),
          // Province Selection for new church form
          Text(
            _t('Select Province', 'Chagua Jimbo'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              // Show state selection modal
              _showStateSelectionModal(
                onStateSelected: (state) {
                  setState(() {
                    _selectedState = state;
                  });
                },
                selectedState: _selectedState,
                title: _t('Select Province', 'Chagua Jimbo'),
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _borderColor,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(12),
                color: _primaryBackgroundColor,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.map_outlined,
                    color: _secondaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _selectedState?.name ??
                          _t('Choose your province', 'Chagua jimbo lako'),
                      style: TextStyle(
                        color: _selectedState != null
                            ? _textColor
                            : _secondaryTextColor,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: _secondaryTextColor,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Note for Authorization
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _warningColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _warningColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: _warningColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _t('We may contact the Senior Pastor to verify this request.',
                        'Tunaweza kuwasiliana na Mchungaji Kiongozi kuthibitisha ombi hili.'),
                    style: TextStyle(
                      fontSize: 14,
                      color: _textColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to show state selection modal for forms
  void _showStateSelectionModal({
    required Function(StatesStruct?) onStateSelected,
    required StatesStruct? selectedState,
    required String title,
  }) {
    List<StatesStruct> filteredStates = List<StatesStruct>.from(widget.states);
    final searchController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _modalBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void filterStates(String query) {
              setModalState(() {
                if (query.isEmpty) {
                  filteredStates = List<StatesStruct>.from(widget.states);
                } else {
                  filteredStates = widget.states
                      .where((state) =>
                          (state.name ?? '')
                              .toLowerCase()
                              .contains(query.toLowerCase()) ||
                          (state.cityName ?? '')
                              .toLowerCase()
                              .contains(query.toLowerCase()))
                      .toList();
                }
                filteredStates
                    .sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));
              });
            }

            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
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
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _textColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: searchController,
                          decoration: InputDecoration(
                            hintText:
                                _t('Search provinces...', 'Tafuta majimbo...'),
                            hintStyle: TextStyle(color: _secondaryTextColor),
                            prefixIcon:
                                Icon(Icons.search, color: _primaryColor),
                            suffixIcon: searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.clear,
                                        size: 18, color: _secondaryTextColor),
                                    onPressed: () {
                                      searchController.clear();
                                      filterStates('');
                                    },
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: _primaryBackgroundColor,
                          ),
                          onChanged: filterStates,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredStates.length,
                      itemBuilder: (context, index) {
                        final state = filteredStates[index];
                        final isSelected = selectedState?.id == state.id;

                        return ListTile(
                          tileColor: _modalBackgroundColor,
                          leading: isSelected
                              ? Icon(Icons.check_circle, color: _primaryColor)
                              : Icon(Icons.circle_outlined,
                                  color: _secondaryTextColor),
                          title: Text(
                            state.name ?? '',
                            style: TextStyle(color: _textColor),
                          ),
                          subtitle: Text(
                            '${state.cityName ?? ''}, ${state.countryName ?? ''}',
                            style: TextStyle(color: _secondaryTextColor),
                          ),
                          onTap: () {
                            onStateSelected(state);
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
      },
    );
  }

  Widget _buildReviewScreen() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child:
                Icon(Icons.checklist_outlined, size: 30, color: _primaryColor),
          ),
          const SizedBox(height: 16),
          Text(
            _t('Review Your Information', 'Hakiki Taarifa Zako'),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 24),
          // Church Details Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('Church Information', 'Taarifa za Kanisa'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _textColor,
                  ),
                ),
                const SizedBox(height: 12),
                _buildReviewItem(
                  _t('Church Name', 'Jina la Kanisa'),
                  _churchNameController.text,
                ),
                _buildReviewItem(
                  _t('Province', 'Jimbo'),
                  _selectedState?.name ?? '',
                ),
                _buildReviewItem(
                  _t('City', 'Mji'),
                  _selectedState?.cityName ?? '',
                ),
                _buildReviewItem(
                  _t('Country', 'Nchi'),
                  _selectedState?.countryName ?? '',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Role Information Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('Role Information', 'Taarifa za Jukumu'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _textColor,
                  ),
                ),
                const SizedBox(height: 12),
                if (_isSeniorPastor)
                  _buildReviewItem(
                    _t('Role', 'Jukumu'),
                    _t('Senior Pastor (Mchungaji Kiongozi)',
                        'Mchungaji Kiongozi'),
                  )
                else
                  Column(
                    children: [
                      _buildReviewItem(
                        _t('Senior Pastor Name', 'Jina la Mchungaji Kiongozi'),
                        _seniorPastorNameController.text,
                      ),
                      _buildReviewItem(
                        _t('Senior Pastor Phone', 'Simu ya Mchungaji Kiongozi'),
                        _seniorPastorPhoneController.text,
                      ),
                      _buildReviewItem(
                        _t('Your Position', 'Jukumu Lako'),
                        _positionController.text,
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Verification Note
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _warningColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _warningColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time_outlined, color: _warningColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _t('Your church will be submitted for verification. This may take 24-48 hours.',
                        'Kanisa lako litawasilishwa kwa uhakiki. Hii inaweza kuchukua masaa 24-48.'),
                    style: TextStyle(
                      fontSize: 14,
                      color: _textColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: _secondaryTextColor,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _textColor,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    if (_currentStep == ChurchFlowStep.selectChurch) {
      // FILLED "I DON'T SEE MY CHURCH" button
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardColor,
          border: Border(
            top: BorderSide(color: _borderColor),
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              _goToStep(ChurchFlowStep.explanation);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor, // Filled with primary color
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              _t('I DON\'T SEE MY CHURCH', 'SIONI KANISA LANGU'),
            ),
          ),
        ),
      );
    } else if (_currentStep == ChurchFlowStep.explanation) {
      // Back button only for explanation screen
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardColor,
          border: Border(
            top: BorderSide(color: _borderColor),
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              _goToStep(ChurchFlowStep.selectChurch);
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: _borderColor),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              _t('Back to Search', 'Rudi Kwenye Tafuta'),
              style: TextStyle(color: _textColor),
            ),
          ),
        ),
      );
    } else {
      // Form screens with Back/Continue buttons
      bool isContinueDisabled = false;

      if (_currentStep == ChurchFlowStep.seniorPastorForm ||
          _currentStep == ChurchFlowStep.authorizedPersonForm) {
        isContinueDisabled = !_validateForm();
      }

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardColor,
          border: Border(
            top: BorderSide(color: _borderColor),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _goBack,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: _borderColor),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _t('Back', 'Rudi'),
                  style: TextStyle(color: _textColor),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: isContinueDisabled
                    ? null
                    : () {
                        switch (_currentStep) {
                          case ChurchFlowStep.seniorPastorForm:
                          case ChurchFlowStep.authorizedPersonForm:
                            if (_validateForm()) {
                              _goToStep(ChurchFlowStep.reviewAndSubmit);
                            }
                            break;
                          case ChurchFlowStep.reviewAndSubmit:
                            _submitChurchCreation();
                            break;
                          default:
                            break;
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isContinueDisabled ? Colors.grey : _primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _currentStep == ChurchFlowStep.reviewAndSubmit
                      ? _t('Submit for Verification', 'Wasilisha kwa Uhakiki')
                      : _t('Continue', 'Endelea'),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case ChurchFlowStep.selectChurch:
        return Column(
          children: [
            _buildSearchAndFilter(),
            _buildActiveFilterIndicator(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _t('${_searchResults.length} churches found',
                        'Makanisa ${_searchResults.length} yamepatikana'),
                    style: TextStyle(
                      fontSize: 14,
                      color: _secondaryTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _buildChurchList(),
            ),
          ],
        );
      case ChurchFlowStep.explanation:
        return SingleChildScrollView(
          child: _buildExplanationScreen(),
        );
      case ChurchFlowStep.seniorPastorForm:
        return SingleChildScrollView(
          child: _buildSeniorPastorForm(),
        );
      case ChurchFlowStep.authorizedPersonForm:
        return SingleChildScrollView(
          child: _buildAuthorizedPersonForm(),
        );
      case ChurchFlowStep.reviewAndSubmit:
        return SingleChildScrollView(
          child: _buildReviewScreen(),
        );
      default:
        return Container();
    }
  }

  // Step management (simplified)
  void _goToStep(ChurchFlowStep step) {
    setState(() {
      _currentStep = step;
    });
  }

  void _goBack() {
    switch (_currentStep) {
      case ChurchFlowStep.explanation:
        _goToStep(ChurchFlowStep.selectChurch);
        break;
      case ChurchFlowStep.seniorPastorForm:
      case ChurchFlowStep.authorizedPersonForm:
        _goToStep(ChurchFlowStep.explanation);
        break;
      case ChurchFlowStep.reviewAndSubmit:
        if (_isSeniorPastor) {
          _goToStep(ChurchFlowStep.seniorPastorForm);
        } else {
          _goToStep(ChurchFlowStep.authorizedPersonForm);
        }
        break;
      default:
        _goToStep(ChurchFlowStep.selectChurch);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? double.infinity,
      color: _primaryBackgroundColor,
      child: Column(
        children: [
          // Header with smart back button
          _buildHeader(),

          // Main Content
          Expanded(
            child: _buildCurrentStep(),
          ),

          // Action Buttons
          _buildActionButtons(),
        ],
      ),
    );
  }
}

enum ChurchFlowStep {
  selectChurch,
  explanation,
  seniorPastorForm,
  authorizedPersonForm,
  reviewAndSubmit,
}