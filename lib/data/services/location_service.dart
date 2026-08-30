import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/constants/app_constants.dart';

/// A resolved street address from device coordinates.
class ResolvedAddress {
  final String line;
  final String? landmark;
  final String pincode;
  final double lat;
  final double lng;

  const ResolvedAddress({
    required this.line,
    this.landmark,
    required this.pincode,
    required this.lat,
    required this.lng,
  });
}

class LocationException implements Exception {
  final String message;
  LocationException(this.message);
  @override
  String toString() => message;
}

/// Location permission + current-position + reverse-geocoding.
///
/// Permission is requested lazily (only when the user taps "Use current
/// location"), never on app start.
class LocationService {
  Future<bool> _ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationException('Location services are turned off.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw LocationException('Location permission was denied.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationException(
          'Location permission is permanently denied. Enable it from Settings.');
    }
    return true;
  }

  Future<ResolvedAddress> getCurrentAddress() async {
    if (AppConstants.useMockBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      return const ResolvedAddress(
        line: 'Plot 24, Zone II, MP Nagar',
        landmark: 'Near DB City Mall',
        pincode: '462011',
        lat: 23.2333,
        lng: 77.4342,
      );
    }

    await _ensurePermission();
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    final placemarks =
        await Geocoding().placemarkFromCoordinates(pos.latitude, pos.longitude);
    if (placemarks.isEmpty) {
      throw LocationException('Couldn’t determine your address.');
    }
    final p = placemarks.first;
    final line = [
      p.name,
      p.subLocality,
      p.locality,
    ].where((s) => (s ?? '').trim().isNotEmpty).join(', ');

    return ResolvedAddress(
      line: line.isEmpty ? 'Current location' : line,
      landmark: p.subLocality,
      pincode: p.postalCode ?? '',
      lat: pos.latitude,
      lng: pos.longitude,
    );
  }
}
