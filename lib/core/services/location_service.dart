import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationResult {
  final double latitud;
  final double longitud;
  final String direccion;

  const LocationResult({
    required this.latitud,
    required this.longitud,
    required this.direccion,
  });
}

/// Cliente de geolocalización para Kucho Flutter.
/// Paridad con LocationClient.kt: obtiene ubicación actual (una sola lectura)
/// y realiza geocodificación inversa con fallback a coordenadas.
class LocationService {
  static Future<LocationResult> obtenerUbicacionActual() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Activa el GPS / Ubicación del dispositivo para continuar.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Permiso de ubicación denegado.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Permiso de ubicación denegado permanentemente. Habilítalo en Ajustes.');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 12),
      ),
    );

    final direccion = await geocodificarInversa(position.latitude, position.longitude);
    return LocationResult(
      latitud: position.latitude,
      longitud: position.longitude,
      direccion: direccion,
    );
  }

  static Future<String> geocodificarInversa(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = <String>[
          if ((p.street ?? '').trim().isNotEmpty) p.street!.trim(),
          if ((p.subLocality ?? '').trim().isNotEmpty) p.subLocality!.trim(),
          if ((p.locality ?? '').trim().isNotEmpty) p.locality!.trim(),
        ];
        if (parts.isNotEmpty) return parts.join(', ');
      }
    } catch (_) {
      // Sin internet o geocoder no disponible: fallback a coordenadas
    }
    return 'Lat: ${lat.toStringAsFixed(5)}, Lng: ${lng.toStringAsFixed(5)}';
  }
}
