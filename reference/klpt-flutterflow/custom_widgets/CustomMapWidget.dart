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

import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'dart:async';
import 'package:flutter_google_places/flutter_google_places.dart';
import 'package:google_maps_webservice/places.dart';

class CustomMapWidget extends StatefulWidget {
  const CustomMapWidget({
    Key? key,
    this.width,
    this.height,
    this.callBack, // Nullable callback
  }) : super(key: key);

  final double? width;
  final double? height;
  final Future<void> Function(double latitude, double longitude)?
      callBack; // Nullable callback

  @override
  _CustomMapWidgetState createState() => _CustomMapWidgetState();
}

class _CustomMapWidgetState extends State<CustomMapWidget> {
  Completer<gmaps.GoogleMapController> _controller = Completer();
  gmaps.LatLng _initialPosition =
      gmaps.LatLng(-6.369028, 34.888822); // Default to Tanzania
  gmaps.LatLng? _selectedLatLng;

  void _onMapCreated(gmaps.GoogleMapController controller) {
    _controller.complete(controller);
  }

  void _onCameraMove(gmaps.CameraPosition position) {
    // Optionally update camera position logic
  }

  Future<void> _goToPosition(gmaps.LatLng position) async {
    final gmaps.GoogleMapController controller = await _controller.future;
    controller.animateCamera(gmaps.CameraUpdate.newCameraPosition(
      gmaps.CameraPosition(target: position, zoom: 17),
    ));
  }

  void _handleTap(gmaps.LatLng tappedPoint) {
    setState(() {
      _selectedLatLng = tappedPoint;
    });

    // Call the callback function with the latitude and longitude if it's provided
    if (widget.callBack != null) {
      widget.callBack!(tappedPoint.latitude, tappedPoint.longitude);
    }
  }

  Future<void> _searchPlace() async {
    Prediction? p = await PlacesAutocomplete.show(
      context: context,
      apiKey:
          '<AIzaSyBHjbS5GdPIMKAfPxp4rxFQLukjz3iKsTE>', // Replace with your Google Maps API key
      mode: Mode.overlay,
      language: "en",
      components: [Component(Component.country, "us")],
    );

    if (p != null) {
      final places = GoogleMapsPlaces(
          apiKey:
              '<AIzaSyBHjbS5GdPIMKAfPxp4rxFQLukjz3iKsTE>'); // Replace with your Google Maps API key
      final detail = await places.getDetailsByPlaceId(p.placeId!);
      final lat = detail.result.geometry!.location.lat;
      final lng = detail.result.geometry!.location.lng;

      _goToPosition(gmaps.LatLng(lat, lng));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      child: Stack(
        children: [
          gmaps.GoogleMap(
            mapType: gmaps.MapType.hybrid,
            initialCameraPosition: gmaps.CameraPosition(
              target: _initialPosition,
              zoom: 14.4746,
            ),
            onMapCreated: _onMapCreated,
            onCameraMove: _onCameraMove,
            onTap: _handleTap, // Handles tap events
            markers: _selectedLatLng != null
                ? {
                    gmaps.Marker(
                      markerId: gmaps.MarkerId('selected-location'),
                      position: _selectedLatLng!,
                    ),
                  }
                : {},
          ),
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: FloatingActionButton.extended(
              onPressed: _searchPlace,
              label: Text('Search Place'),
              icon: Icon(Icons.search),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}