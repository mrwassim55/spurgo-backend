import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart' as get_x;

class LocationHelper {
  static final Dio _dio = Dio();

  /// Gets the current position of the device.
  /// Throws specific string keys matching translations on failure.
  static Future<Position> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'gps_disabled';
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'permission_denied';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'permission_permanently_denied';
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );
  }

  /// Reverse-geocodes latitude/longitude.
  /// Tries three backends sequentially:
  /// 1. Native geocoder (placemarkFromCoordinates) - fast local fallback (Timeout: 3s)
  /// 2. OpenStreetMap Nominatim API - platform agnostic (Timeout: 4s)
  /// 3. BigDataCloud API - fast backup API (Timeout: 4s)
  static Future<Map<String, String>> reverseGeocode(
      double latitude, double longitude) async {
    
    // Method 1: Native Geocoder (placemarkFromCoordinates)
    try {
      print('GEOLOCATION_INFO: Trying native geocoding...');
      final placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      ).timeout(const Duration(seconds: 3));

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;

        // 1. Resolve City
        String city = place.locality ??
            place.subLocality ??
            place.administrativeArea ??
            '';

        if (city.isEmpty) {
          city = place.administrativeArea ?? place.country ?? '';
        }

        // 2. Resolve Region
        String region = place.administrativeArea ??
            place.subAdministrativeArea ??
            place.country ??
            '';

        // 3. Resolve Street Address
        String road = place.street ?? '';
        String neighbourhood = place.subLocality ?? place.subThoroughfare ?? '';

        String address = '';
        if (road.isNotEmpty) {
          address = road;
          if (neighbourhood.isNotEmpty && !road.contains(neighbourhood)) {
            address += ', $neighbourhood';
          }
          if (city.isNotEmpty) {
            address += ', $city';
          }
        } else if (city.isNotEmpty && region.isNotEmpty) {
          address = '$city, $region';
        } else {
          address = place.country ?? '';
        }

        print('GEOLOCATION_INFO: Native geocoding succeeded: city=$city, region=$region, address=$address');
        return {
          'city': city,
          'region': region,
          'address': address,
        };
      }
    } catch (e) {
      print('GEOLOCATION_INFO: Native geocoding failed/timed out: $e');
    }

    // Method 2: OpenStreetMap Nominatim API
    try {
      print('GEOLOCATION_INFO: Trying Nominatim API reverse geocoding...');
      final lang = get_x.Get.locale?.languageCode ?? 'en';
      final response = await _dio.get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'format': 'json',
          'lat': latitude,
          'lon': longitude,
          'accept-language': lang,
        },
        options: Options(
          headers: {
            'User-Agent': 'SpurgoApp/1.0 (contact@spurgo.example.com)',
          },
          sendTimeout: const Duration(seconds: 4),
          receiveTimeout: const Duration(seconds: 4),
        ),
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        final addressObj = data['address'] as Map<String, dynamic>? ?? {};

        // 1. Resolve City
        String city = addressObj['city'] ??
            addressObj['town'] ??
            addressObj['village'] ??
            addressObj['suburb'] ??
            addressObj['municipality'] ??
            '';

        if (city.isEmpty) {
          city = addressObj['county'] ?? addressObj['state'] ?? 'Tripoli';
        }

        // 2. Resolve Region
        String region = addressObj['state'] ??
            addressObj['province'] ??
            addressObj['county'] ??
            addressObj['region'] ??
            'Tripoli District';

        // 3. Resolve Street Address
        String road = addressObj['road'] ?? '';
        String neighbourhood = addressObj['neighbourhood'] ?? addressObj['suburb'] ?? '';

        String address = '';
        if (road.isNotEmpty) {
          address = road;
          if (neighbourhood.isNotEmpty) {
            address += ', $neighbourhood';
          }
          address += ', $city';
        } else {
          final displayName = data['display_name'] as String? ?? '';
          if (displayName.isNotEmpty) {
            final parts = displayName.split(',');
            if (parts.length > 2) {
              address = '${parts[0].trim()}, ${parts[1].trim()}';
            } else {
              address = displayName;
            }
          } else {
            address = '$city, $region';
          }
        }

        print('GEOLOCATION_INFO: Nominatim geocoding succeeded: city=$city, region=$region, address=$address');
        return {
          'city': city,
          'region': region,
          'address': address,
        };
      }
    } catch (e) {
      print('GEOLOCATION_INFO: Nominatim geocoding failed/timed out: $e');
    }

    // Method 3: BigDataCloud API
    try {
      print('GEOLOCATION_INFO: Trying BigDataCloud API reverse geocoding...');
      final lang = get_x.Get.locale?.languageCode ?? 'en';
      final response = await _dio.get(
        'https://api.bigdatacloud.net/data/reverse-geocode-client',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'localityLanguage': lang,
        },
        options: Options(
          sendTimeout: const Duration(seconds: 4),
          receiveTimeout: const Duration(seconds: 4),
        ),
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        String city = data['city'] ?? data['locality'] ?? data['principalSubdivision'] ?? 'Tripoli';
        String region = data['principalSubdivision'] ?? data['countryName'] ?? 'Tripoli District';
        
        String locality = data['locality'] ?? '';
        String address = '';
        if (locality.isNotEmpty) {
          address = locality;
          if (city.isNotEmpty && city != locality) {
            address += ', $city';
          }
        } else {
          address = city.isNotEmpty ? city : region;
        }

        print('GEOLOCATION_INFO: BigDataCloud geocoding succeeded: city=$city, region=$region, address=$address');
        return {
          'city': city,
          'region': region,
          'address': address,
        };
      }
    } catch (e) {
      print('GEOLOCATION_INFO: BigDataCloud geocoding failed/timed out: $e');
    }

    // If everything failed, throw error
    throw 'reverse_geocode_failed';
  }
}
