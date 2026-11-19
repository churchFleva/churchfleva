import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
// Only LatLng: latlong2 also has a `Path` that hides Flutter's drawing Path.
import 'package:latlong2/latlong.dart' show LatLng;

import '/app/config.dart';
import '../l10n.dart';
import '../models.dart';
import 'onboarding_ui.dart';

/// Map tiles plus the attribution OpenStreetMap data requires.
List<Widget> baseMapLayers() => [
      TileLayer(
        urlTemplate: AppConfig.mapTileUrl,
        userAgentPackageName: AppConfig.mapUserAgent,
      ),
    ];

Widget mapAttribution() => const RichAttributionWidget(
      alignment: AttributionAlignment.bottomLeft,
      attributions: [TextSourceAttribution('OpenStreetMap contributors')],
    );

/// Churches as pins on a map. Tapping a pin calls [onTap].
class ChurchMap extends StatelessWidget {
  const ChurchMap({
    super.key,
    required this.churches,
    required this.onTap,
    this.me,
    this.fallbackCenter = const LatLng(-6.79, 39.21),
  });

  final List<Church> churches;
  final ValueChanged<Church> onTap;

  /// The user's position, when known.
  final LatLng? me;
  final LatLng fallbackCenter;

  @override
  Widget build(BuildContext context) {
    final c = OnbColors.of(context);
    final points = [
      for (final church in churches)
        if (church.hasLocation) LatLng(church.latitude, church.longitude),
      if (me != null) me!,
    ];
    final fit = points.length >= 2
        ? CameraFit.coordinates(
            coordinates: points,
            padding: const EdgeInsets.all(48),
            maxZoom: 15,
          )
        : null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: FlutterMap(
        // Rebuild the camera when the set of churches changes.
        key: ValueKey(churches.map((c) => c.id).join(',')),
        options: MapOptions(
          initialCenter: points.isNotEmpty ? points.first : fallbackCenter,
          initialZoom: points.isNotEmpty ? 13 : 6,
          initialCameraFit: fit,
        ),
        children: [
          ...baseMapLayers(),
          MarkerLayer(
            markers: [
              if (me != null)
                Marker(
                  point: me!,
                  width: 22,
                  height: 22,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                  ),
                ),
              for (final church in churches.where((c) => c.hasLocation))
                Marker(
                  point: LatLng(church.latitude, church.longitude),
                  width: 44,
                  height: 52,
                  alignment: Alignment.topCenter,
                  child: Semantics(
                    button: true,
                    label: church.name,
                    child: GestureDetector(
                      onTap: () => onTap(church),
                      child: Column(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: church.isVerified ? c.primary : c.warn,
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white, width: 2.5),
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 6),
                              ],
                            ),
                            child: const Icon(
                              Icons.church_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                          CustomPaint(
                            size: const Size(12, 10),
                            painter: _PinTail(
                              church.isVerified ? c.primary : c.warn,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          mapAttribution(),
          if (churches.isEmpty)
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tr(context, 'No churches here', 'Hakuna makanisa hapa'),
                  style: TextStyle(color: c.text),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PinTail extends CustomPainter {
  _PinTail(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PinTail old) => old.color != color;
}
