import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../l10n.dart';
import '../location.dart';
import '../place_search.dart';
import '../widgets/church_map.dart';
import '../widgets/onboarding_ui.dart';
import 'place_search_screen.dart';

/// Pin a church's exact position, Bolt-style: search a place, then move the
/// map until the fixed pin sits on the building. The address under the pin
/// is shown as the map moves. Returns a [PlaceResult] at the pin.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({
    super.key,
    required this.start,
    this.startZoom = 15,
    this.title,
  });

  final LatLng start;
  final double startZoom;
  final String? title;

  static Future<PlaceResult?> pick(
    BuildContext context, {
    required LatLng start,
    double startZoom = 15,
    String? title,
  }) =>
      Navigator.of(context).push<PlaceResult>(
        MaterialPageRoute(
          builder: (_) => LocationPickerScreen(
            start: start,
            startZoom: startZoom,
            title: title,
          ),
        ),
      );

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _map = MapController();
  late LatLng _center = widget.start;
  PlaceResult? _address;
  bool _resolving = false;
  bool _locating = false;
  Timer? _debounce;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _lookUpAddress();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onMoved(LatLng center) {
    setState(() {
      _center = center;
      _resolving = true;
      // Don't show (or return) the previous spot's address.
      _address = null;
    });
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 700), _lookUpAddress);
  }

  Future<void> _lookUpAddress() async {
    final id = ++_requestId;
    setState(() => _resolving = true);
    final place = await PlaceSearchService.instance.reverse(_center);
    if (!mounted || id != _requestId) return;
    setState(() {
      _address = place;
      _resolving = false;
    });
  }

  void _moveTo(LatLng point, double zoom) {
    _map.move(point, zoom);
    _onMoved(point);
  }

  Future<void> _search() async {
    final place = await PlaceSearchScreen.open(
      context,
      near: _center,
      hint: tr(context, 'Search the area or street', 'Tafuta eneo au mtaa'),
    );
    if (place != null && mounted) _moveTo(place.point, 17);
  }

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    final here = await currentPosition();
    if (!mounted) return;
    setState(() => _locating = false);
    if (here == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr(
          context,
          "Couldn't get your location. Check that location is on, or move "
              'the map yourself.',
          'Imeshindikana kupata mahali ulipo. Hakikisha location imewashwa, '
              'au sogeza ramani mwenyewe.',
        )),
      ));
      return;
    }
    _moveTo(here, 18);
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final address = _address;
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        foregroundColor: c.text,
        elevation: 0,
        title: Text(
          widget.title ?? tr(context, 'Church location', 'Mahali pa kanisa'),
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: widget.start,
              initialZoom: widget.startZoom,
              onPositionChanged: (camera, hasGesture) {
                if (hasGesture) _onMoved(camera.center);
              },
            ),
            children: [...baseMapLayers(), mapAttribution()],
          ),
          // The pin stays in the middle; the map moves under it.
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 44),
                child: Icon(Icons.location_on, size: 48, color: c.danger),
              ),
            ),
          ),
          // Search bar.
          Positioned(
            left: 16,
            right: 16,
            top: 12,
            child: Material(
              color: c.surface,
              elevation: 4,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: _search,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: c.muted),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          tr(context, 'Search the area or street',
                              'Tafuta eneo au mtaa'),
                          style: TextStyle(color: c.muted, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 196,
            child: FloatingActionButton.small(
              heroTag: 'my-location',
              tooltip: tr(context, 'Use my location', 'Tumia mahali nilipo'),
              onPressed: _locating ? null : _useMyLocation,
              child: _locating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded),
            ),
          ),
          // Address under the pin and the confirm button.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(22)),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 12),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, color: c.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _resolving && address == null
                              ? Text(
                                  tr(context, 'Finding the address…',
                                      'Inatafuta anwani…'),
                                  style: TextStyle(color: c.muted),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      address?.addressLine ??
                                          tr(context, 'Pinned location',
                                              'Mahali palipowekwa alama'),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: c.text,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      address?.subtitle.isNotEmpty == true
                                          ? address!.subtitle
                                          : '${_center.latitude.toStringAsFixed(5)}, '
                                              '${_center.longitude.toStringAsFixed(5)}',
                                      style: TextStyle(
                                          color: c.muted, fontSize: 13),
                                    ),
                                  ],
                                ),
                        ),
                        if (_resolving && address != null)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(
                      icon: Icons.check_rounded,
                      label:
                          tr(context, 'Use this location', 'Tumia mahali hapa'),
                      onPressed: () => Navigator.of(context).pop(
                        PlaceResult(
                          name: address?.name ??
                              tr(context, 'Pinned location',
                                  'Mahali palipowekwa alama'),
                          point: _center,
                          street: address?.street,
                          area: address?.area,
                          city: address?.city,
                          region: address?.region,
                          countryCode: address?.countryCode,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
