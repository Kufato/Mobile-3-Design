import '../utils/text_style.dart';
import 'package:flutter/material.dart';
import '../utils/weather_codes_utils.dart';

class CurrentTab extends StatelessWidget {
  final Map<String, dynamic>? weatherData;
  final String? city;
  final String? region;
  final String? country;
  final String? searchError;
  final bool? locationDenied;

  const CurrentTab({
    super.key,
    required this.weatherData,
    required this.city,
    required this.region,
    required this.country,
    required this.searchError,
    required this.locationDenied,
  });

  @override
  Widget build(BuildContext context) {
    if (searchError != null) {
      return Center(
        child: Text(
          searchError!,
          style: const TextStyle(
            color: Colors.amber,
            fontSize: 24,
          ),
        ),
      );
    }

    if (locationDenied == true) {
      return const Center(
        child: Text(
          'The geolocation service is denied',
          style: TextStyle(
            color: Colors.amber,
            fontSize: 24,
          ),
        ),
      );
    }

    if (weatherData == null) {
      return Center(
        child: Text(
          "Currently",
          style: outlinedTextStyle.copyWith(fontSize: 24),
        ),
      );
    }

    final current = weatherData!['current_weather'];
    final desc = weatherDescription(current['weathercode']);
    final icon = weatherIcon(current['weathercode']);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 20),
            child: Column(
              children: [
                Text(
                  city ?? '',
                  style: outlinedTextStyle.copyWith(fontSize: 36),
                ),
                if ((country != null && country!.isNotEmpty) || (region != null && region!.isNotEmpty))
                  Text(
                    '$region, $country',
                    style: outlinedTextStyle.copyWith(fontSize: 18),
                  ),
                Text (
                  '${current['temperature']}°C',
                  style: outlinedTextStyle.copyWith(fontSize: 46),
                ),
                Text(
                  desc,
                  textAlign: TextAlign.center,
                  style: outlinedTextStyle.copyWith(fontSize: 18),
                ),
                Icon(
                  icon,
                  color: Colors.white,
                    size: 80,
                    shadows: const [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 8,
                        offset: Offset(2, 2),
                      ),
                    ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.air,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${current['windspeed']} km/h',
                      style: outlinedTextStyle.copyWith(fontSize: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}