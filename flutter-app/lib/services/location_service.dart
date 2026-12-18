import 'package:geolocator/geolocator.dart';

class WheelchairLocation {
  const WheelchairLocation({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.updatedAt,
  });

  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final DateTime updatedAt;

  String get coordinatesText =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  String get googleMapsUrl =>
      'https://maps.google.com/?q=${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}';
}

enum LocationFailure {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unknown,
}

class LocationFetchResult {
  const LocationFetchResult({this.location, this.failure});

  final WheelchairLocation? location;
  final LocationFailure? failure;
}

/// Real on-device GPS location service using `geolocator`.
class LocationService {
  Future<LocationFetchResult> fetchCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationFetchResult(
          failure: LocationFailure.serviceDisabled,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationFetchResult(
            failure: LocationFailure.permissionDenied,
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationFetchResult(
          failure: LocationFailure.permissionDeniedForever,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      return LocationFetchResult(
        location: WheelchairLocation(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracyMeters: position.accuracy,
          updatedAt: DateTime.now(),
        ),
      );
    } catch (_) {
      return const LocationFetchResult(failure: LocationFailure.unknown);
    }
  }
}
