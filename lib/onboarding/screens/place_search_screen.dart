import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../l10n.dart';
import '../location.dart';
import '../place_search.dart';
import '../widgets/onboarding_ui.dart';

/// Bolt-style place search: type a place, pick a suggestion, or use the
/// phone's location. Returns a [PlaceResult].
class PlaceSearchScreen extends StatefulWidget {
  const PlaceSearchScreen({super.key, this.near, this.hint});

  /// Results are biased towards this point (the user's area).
  final LatLng? near;
  final String? hint;

  static Future<PlaceResult?> open(
    BuildContext context, {
    LatLng? near,
    String? hint,
  }) =>
      Navigator.of(context).push<PlaceResult>(
        MaterialPageRoute(
          builder: (_) => PlaceSearchScreen(near: near, hint: hint),
        ),
      );

  @override
  State<PlaceSearchScreen> createState() => _PlaceSearchScreenState();
}

class _PlaceSearchScreenState extends State<PlaceSearchScreen> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<PlaceResult> _results = [];
  bool _searching = false;
  bool _locating = false;
  int _requestId = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(value));
    setState(() {});
  }

  Future<void> _search(String value) async {
    final id = ++_requestId;
    if (value.trim().length < 2) {
      setState(() {
        _results = [];
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    final results = await PlaceSearchService.instance.search(
      value,
      near: widget.near ?? const LatLng(-6.79, 39.21),
    );
    // Ignore answers to older keystrokes.
    if (!mounted || id != _requestId) return;
    setState(() {
      _results = results;
      _searching = false;
    });
  }

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    final here = await currentPosition();
    if (!mounted) return;
    if (here == null) {
      setState(() => _locating = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr(
          context,
          "Couldn't get your location. Turn location on, or search instead.",
          'Imeshindikana kupata mahali ulipo. Washa location, au tafuta.',
        )),
      ));
      return;
    }
    final place = await PlaceSearchService.instance.reverse(here);
    if (!mounted) return;
    Navigator.of(context).pop(
      place ??
          PlaceResult(
            name: tr(context, 'My location', 'Mahali nilipo'),
            point: here,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final typed = _query.text.trim().length >= 2;
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        foregroundColor: c.text,
        elevation: 0,
        titleSpacing: 0,
        title: TextField(
          controller: _query,
          autofocus: true,
          onChanged: _onChanged,
          textInputAction: TextInputAction.search,
          style: TextStyle(color: c.text, fontSize: 17),
          decoration: InputDecoration(
            hintText: widget.hint ??
                tr(context, 'Search a place or street',
                    'Tafuta mahali au mtaa'),
            hintStyle: TextStyle(color: c.muted),
            border: InputBorder.none,
            suffixIcon: _query.text.isEmpty
                ? null
                : IconButton(
                    tooltip: tr(context, 'Clear', 'Futa'),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _query.clear();
                      _onChanged('');
                    },
                  ),
          ),
        ),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: _locating
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Icon(Icons.my_location_rounded, color: c.primary),
            title: Text(
              tr(context, 'Use my current location',
                  'Tumia mahali nilipo sasa'),
              style: TextStyle(color: c.text, fontWeight: FontWeight.w700),
            ),
            onTap: _locating ? null : _useMyLocation,
          ),
          Divider(color: c.line, height: 1),
          if (_searching) const LinearProgressIndicator(minHeight: 2),
          for (final place in _results)
            ListTile(
              leading: Icon(Icons.place_outlined, color: c.muted),
              title: Text(
                place.name,
                style: TextStyle(color: c.text, fontWeight: FontWeight.w600),
              ),
              subtitle: place.subtitle.isEmpty
                  ? null
                  : Text(place.subtitle, style: TextStyle(color: c.muted)),
              onTap: () => Navigator.of(context).pop(place),
            ),
          if (typed && !_searching && _results.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                tr(
                  context,
                  'No places found. Try a nearby landmark, street or area.',
                  'Hakuna mahali palipopatikana. Jaribu alama, mtaa au eneo '
                      'la karibu.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(color: c.muted),
              ),
            ),
        ],
      ),
    );
  }
}
