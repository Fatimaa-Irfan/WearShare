import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../services/api_service.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';

/* ============================================================
   EDIT PROFILE / CHANGE LOCATION
============================================================ */

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController cityController;

  double? latitude;
  double? longitude;
  bool detecting = false;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.user['name']?.toString() ?? '');
    phoneController = TextEditingController(text: widget.user['phone']?.toString() ?? '');
    cityController = TextEditingController(text: widget.user['city']?.toString() ?? '');

    // Keep the existing saved location, if any
    final loc = widget.user['location'];
    if (loc is Map && loc['coordinates'] is List) {
      final c = loc['coordinates'] as List;
      if (c.length == 2) {
        longitude = (c[0] as num).toDouble();
        latitude = (c[1] as num).toDouble();
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    cityController.dispose();
    super.dispose();
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Reads the GPS position and fills the city with the area name
  Future<void> detectLocation() async {
    setState(() => detecting = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        showMessage('Please turn on GPS.');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        showMessage('Location permission is required.');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      String name = '';
      try {
        name = await _placeName(position.latitude, position.longitude);
      } catch (_) {}

      if (!mounted) return;
      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
        if (name.isNotEmpty) cityController.text = name;
      });
    } catch (_) {
      showMessage('Could not detect your location. Please try again.');
    } finally {
      if (mounted) setState(() => detecting = false);
    }
  }

  // Reverse geocoding with OpenStreetMap Nominatim (free, no API key)
  Future<String> _placeName(double lat, double lng) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'json',
      'lat': lat.toString(),
      'lon': lng.toString(),
      'zoom': '14',
      'addressdetails': '1',
    });

    final res = await http.get(
      uri,
      headers: {
        'User-Agent': 'WearShare/1.0 (wearshare-app)',
        'Accept-Language': 'en',
      },
    ).timeout(const Duration(seconds: 10));

    if (res.statusCode != 200) return '';

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final address = (data['address'] as Map?) ?? {};

    String? pick(List<String> keys) {
      for (final key in keys) {
        final value = address[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
      return null;
    }

    final area = pick(['suburb', 'neighbourhood', 'quarter', 'village']);
    final city = pick(
      ['city', 'town', 'municipality', 'county', 'state_district', 'state'],
    );

    return [area, city].whereType<String>().join(', ');
  }

  Future<void> save() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final city = cityController.text.trim();

    if (name.isEmpty) {
      showMessage('Name cannot be empty.');
      return;
    }

    setState(() => saving = true);
    try {
      await ApiService.updateProfile(
        name: name,
        phone: phone.isEmpty ? null : phone,
        city: city.isEmpty ? null : city,
        latitude: latitude,
        longitude: longitude,
      );

      if (!mounted) return;
      showMessage('Profile updated.');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showMessage(ApiService.errorText(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasLocation = latitude != null && longitude != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Profile',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              controller: nameController,
              label: 'Full Name',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: phoneController,
              label: 'Phone Number',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: cityController,
              label: 'City / Neighborhood',
              icon: Icons.location_city_outlined,
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: detecting ? null : detectLocation,
              icon: detecting
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.my_location),
              label: Text(
                hasLocation ? 'Update location (GPS)' : 'Use current location',
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 30),
            AppButton(
              text: saving ? 'Saving...' : 'Save',
              onPressed: saving ? null : save,
            ),
          ],
        ),
      ),
    );
  }
}