import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '/app/config.dart';

/// A place found by typing (like Bolt's search) or read back from a map pin.
class PlaceResult {
  const PlaceResult({
    required this.name,
    required this.point,
    this.street,
    this.area,
    this.city,
    this.region,
    this.countryCode,
  });

  /// e.g. "Mbezi Beach", "KLPT Bethelehemu Boko", "Kibela Street".
  final String name;
  final LatLng point;
  final String? street;

  /// Neighbourhood or district, e.g. "Kinondoni".
  final String? area;
  final String? city;
  final String? region;
  final String? countryCode;

  /// "Kinondoni, Dar es Salaam" (whatever is known, most local first).
  String get subtitle => [area, city, if (city == null) region]
      .whereType<String>()
      .where((s) => s.isNotEmpty && s != name)
      .toSet()
      .join(', ');

  /// A one-line address for a church, e.g. "Kibela Street, Kinondoni".
  String get addressLine => [street ?? name, area]
      .whereType<String>()
      .where((s) => s.isNotEmpty)
      .toSet()
      .join(', ');
}

/// Finds places by name and turns a map pin into an address.
///
/// Screens only use this interface. [PhotonPlaceSearch] (free, built on
/// OpenStreetMap, no key) is fine for development; production should use a
/// paid provider (Google Places, Mapbox) or a self-hosted Photon, selected
/// here without touching any screen.
abstract class PlaceSearchService {
  static PlaceSearchService instance = PhotonPlaceSearch();

  /// Places matching [query], biased towards [near] and limited to
  /// [countryCodes] when given.
  Future<List<PlaceResult>> search(
    String query, {
    LatLng? near,
    Set<String>? countryCodes,
  });

  /// The address at [point], or null when unknown or offline.
  Future<PlaceResult?> reverse(LatLng point);
}

class PhotonPlaceSearch implements PlaceSearchService {
  PhotonPlaceSearch({String? baseUrl, http.Client? client})
      : _base = baseUrl ?? AppConfig.placeSearchUrl,
        _client = client ?? http.Client();

  final String _base;
  final http.Client _client;

  @override
  Future<List<PlaceResult>> search(
    String query, {
    LatLng? near,
    Set<String>? countryCodes,
  }) async {
    final q = query.trim();
    if (q.length < 2) return const [];
    final uri = Uri.parse('$_base/api/').replace(queryParameters: {
      'q': q,
      'limit': '12',
      'lang': 'en',
      if (near != null) 'lat': '${near.latitude}',
      if (near != null) 'lon': '${near.longitude}',
    });
    final features = await _get(uri);
    // Map data often has several features with the same name in the same
    // area (a road and the area it is named after); show each once.
    final seen = <String>{};
    final results = features
        .map(_parse)
        .whereType<PlaceResult>()
        .where((r) => seen.add('${r.name}|${r.subtitle}'))
        .toList();
    return countryCodes == null
        ? results
        : results.where((r) => countryCodes.contains(r.countryCode)).toList();
  }

  @override
  Future<PlaceResult?> reverse(LatLng point) async {
    final uri = Uri.parse('$_base/reverse').replace(queryParameters: {
      'lat': '${point.latitude}',
      'lon': '${point.longitude}',
      'lang': 'en',
    });
    final features = await _get(uri);
    if (features.isEmpty) return null;
    final place = _parse(features.first);
    // Keep the pin's own position, not the matched feature's.
    return place == null
        ? null
        : PlaceResult(
            name: place.name,
            point: point,
            street: place.street,
            area: place.area,
            city: place.city,
            region: place.region,
            countryCode: place.countryCode,
          );
  }

  Future<List<dynamic>> _get(Uri uri) async {
    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return const [];
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      return (body is Map && body['features'] is List)
          ? body['features'] as List
          : const [];
    } catch (_) {
      return const [];
    }
  }

  PlaceResult? _parse(dynamic feature) {
    if (feature is! Map) return null;
    final props = feature['properties'];
    final coords = feature['geometry']?['coordinates'];
    if (props is! Map || coords is! List || coords.length < 2) return null;
    String? s(String key) {
      final v = props[key];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    final street = s('street');
    final name = s('name') ?? street ?? s('district') ?? s('city');
    if (name == null) return null;
    return PlaceResult(
      name: name,
      point: LatLng(
        (coords[1] as num).toDouble(),
        (coords[0] as num).toDouble(),
      ),
      street: street == null
          ? null
          : [s('housenumber'), street].whereType<String>().join(' '),
      area: s('district') ?? s('locality') ?? s('county'),
      city: s('city'),
      region: s('state'),
      countryCode: s('countrycode'),
    );
  }
}
