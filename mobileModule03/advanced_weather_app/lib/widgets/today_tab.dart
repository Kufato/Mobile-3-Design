import '../utils/text_style.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/weather_codes_utils.dart';

class TodayTab extends StatelessWidget {
  final Map<String, dynamic>? weatherData;
  final String? city;
  final String? region;
  final String? country;
  final String? searchError;
  final bool? locationDenied;

  const TodayTab({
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
          style: const TextStyle(color: Colors.amber, fontSize: 24),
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
          "Today",
          style: outlinedTextStyle.copyWith(fontSize: 24),
        ),
      );
    }

    final hourly = weatherData!['hourly'];
    final times = List<String>.from(hourly['time']);
    final temps = hourly['temperature_2m'];
    final winds = hourly['windspeed_10m'];
    final codes = hourly['weathercode'];
    final todayDate = times.first.substring(0, 10);
    final ScrollController scrollController = ScrollController();

    final todayIndexes = <int>[];
    for (int i = 0; i < times.length; i++) {
      if (times[i].startsWith(todayDate)) {
        todayIndexes.add(i);
      }
    }

    final maxTemp = todayIndexes
      .map((i) => (temps[i] as num).toDouble())
      .reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 100, bottom: 70),
          child: Column(
            children: [
              Text(
                city ?? '',
                style: outlinedTextStyle.copyWith(fontSize: 26),
              ),
              if ((country != null && country!.isNotEmpty) || (region != null && region!.isNotEmpty))
                Text(
                  '$region, $country',
                  style: outlinedTextStyle.copyWith(fontSize: 18),
                ),
            ],
          ),
        ),

        SizedBox(
          height: 320,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 70),
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 23,
                minY: 0,
                maxY: maxTemp.ceilToDouble() + 1,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  horizontalInterval: 1,
                  verticalInterval: 1,
                  getDrawingHorizontalLine: (value) => const FlLine(
                    color: Colors.white24,
                    strokeWidth: 1,
                  ),
                  getDrawingVerticalLine: (value) => const FlLine(
                    color: Colors.white24,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: const Border(
                    left: BorderSide(color: Colors.white54, width: 1),
                    bottom: BorderSide(color: Colors.white54, width: 1),
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      // reservedSize: 35,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}°',
                          style: outlinedTextStyle.copyWith(fontSize: 11),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 3,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt().toString().padLeft(2, '0')}h',
                          style: outlinedTextStyle.copyWith(fontSize: 11),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(todayIndexes.length, (index) {
                      final i = todayIndexes[index];
                      final time = DateTime.parse(times[i]);
                      return FlSpot(time.hour.toDouble(), (temps[i] as num).toDouble());
                    }),
                    color: Colors.white,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Colors.white.withOpacity(0.15),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 30),
            child: Listener(
              onPointerSignal: (event) {
                if (event is PointerScrollEvent) {
                  scrollController.animateTo(
                    scrollController.offset + event.scrollDelta.dy,
                    duration: const Duration(milliseconds: 100),
                    curve: Curves.easeOut,
                  );
                }
              },
              child: ListView.separated(
                controller: scrollController,
                scrollDirection: Axis.horizontal,
                itemCount: todayIndexes.length,
                separatorBuilder: (context, index) => const VerticalDivider(
                  color: Colors.white30,
                  thickness: 1,
                  indent: 50,
                  endIndent: 50,
                ),
                itemBuilder: (context, index) {
                  final i = todayIndexes[index];
                  final time = DateTime.parse(times[i]);
                  final icon = weatherIcon(codes[i]);
                  return SizedBox(
                    width: 100,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${time.hour.toString().padLeft(2, '0')}:00',
                          style: outlinedTextStyle.copyWith(fontSize: 16),
                        ),
                        Icon(
                          icon,
                          color: Colors.white,
                            size: 30,
                            shadows: const [
                              Shadow(
                                color: Colors.black54,
                                blurRadius: 8,
                                offset: Offset(2, 2),
                              ),
                            ],
                        ),
                        Text(
                          '${temps[i]}°C',
                          style: outlinedTextStyle.copyWith(fontSize: 14),
                        ),
                        Text(
                          '${winds[i]} km/h',
                          style: outlinedTextStyle.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}