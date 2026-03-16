import '../utils/text_style.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/weather_codes_utils.dart';

class WeeklyTab extends StatelessWidget {
  final Map<String, dynamic>? weatherData;
  final String? city;
  final String? region;
  final String? country;
  final String? searchError;
  final bool? locationDenied;

  const WeeklyTab({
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
          "Weekly",
          style: outlinedTextStyle.copyWith(fontSize: 24),
        ),
      );
    }

    final daily = weatherData!['daily'];
    final dates = List<String>.from(daily['time']);
    final minTemps = daily['temperature_2m_min'];
    final maxTemps = daily['temperature_2m_max'];
    final codes = daily['weathercode'];
    final ScrollController scrollController = ScrollController();

    final maxTemp = maxTemps
      .map((t) => (t as num).toDouble())
      .reduce((a, b) => a > b ? a : b);

    final minTemp = minTemps
      .map((t) => (t as num).toDouble())
      .reduce((a, b) => a < b ? a : b);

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
                maxX: (dates.length - 1).toDouble(),
                minY: minTemp.floorToDouble() - 1,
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
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= dates.length) return const SizedBox();
                        final date = DateTime.parse(dates[index]);
                        return Text(
                          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}',
                          style: outlinedTextStyle.copyWith(fontSize: 9),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(dates.length, (index) {
                      return FlSpot(index.toDouble(), (maxTemps[index] as num).toDouble());
                    }),
                    isCurved: true,
                    color: Colors.orange,
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Colors.orange.withOpacity(0.15),
                    ),
                  ),
                  LineChartBarData(
                    spots: List.generate(dates.length, (index) {
                      return FlSpot(index.toDouble(), (minTemps[index] as num).toDouble());
                    }),
                    isCurved: true,
                    color: Colors.white,
                    barWidth: 2,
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
            child: Center (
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
                  shrinkWrap: true,
                  itemCount: dates.length,
                  separatorBuilder: (context, index) => const VerticalDivider(
                    color: Colors.white30,
                    thickness: 1,
                    indent: 50,
                    endIndent: 50,
                  ),
                  itemBuilder: (context, index) {
                    final date = DateTime.parse(dates[index]);
                    final icon = weatherIcon(codes[index]);
                    return SizedBox(
                      width: 100,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}', // 👈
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
                            'Max: ${maxTemps[index]}°C', // 👈
                            style: outlinedTextStyle.copyWith(fontSize: 12, color: Colors.orange),
                          ),
                          Text(
                            'Min: ${minTemps[index]}°C', // 👈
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
        ),
      ],
    );
  }
}