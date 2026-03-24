import 'package:flutter/material.dart';
import '../../data/datasources/forecast_service.dart';
import '../../data/models/daily_weather_model.dart';

class ForecastScreen extends StatefulWidget {
  final String cityName;

  const ForecastScreen({Key? key, required this.cityName}) : super(key: key);

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  final ForecastService forecastService = ForecastService();

  bool isLoading = true;
  String? errorMessage;
  List<DailyWeatherModel>? forecast;

  @override
  void initState() {
    super.initState();
    _loadForecast();
  }

  Future<void> _loadForecast() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await forecastService.fetch5DayForecast(widget.cityName);

      if (data.isEmpty) {
        errorMessage = 'Нет данных для выбранного города';
      } else {
        forecast = data;
      }
    } catch (e) {
      errorMessage = 'Ошибка загрузки прогноза';
      print('Forecast error: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  String formatDate(String date) {
    final parts = date.split('-');
    if (parts.length == 3) {
      return '${parts[2]}.${parts[1]}';
    }
    return date;
  }

  /// 🔥 ВИДЖЕТ ДЕНЬ + НОЧЬ
  Widget _buildDayNightIcons(String iconCode) {
    final dayIcon = iconCode.replaceAll('n', 'd');
    final nightIcon = iconCode.replaceAll('d', 'n');

    return Column(
      children: [
        /// ☀️ ДНЕВНАЯ
        Image.asset(
          'assets/icons/$dayIcon.png',
          width: 40,
          height: 40,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.wb_sunny, size: 40, color: Colors.orange);
          },
        ),

        const SizedBox(height: 4),

        /// 🌙 НОЧНАЯ
        Image.asset(
          'assets/icons/$nightIcon.png',
          width: 40,
          height: 40,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.nightlight_round,
                size: 40, color: Colors.indigo);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Прогноз на 5 дней – ${widget.cityName}'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 18),
                  ),
                )
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: forecast!.length,
                  padding: const EdgeInsets.all(16),
                  itemBuilder: (context, index) {
                    final day = forecast![index];

                    return Container(
                      width: 150,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.pink.shade100,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.shade200.withOpacity(0.4),
                            blurRadius: 8,
                            offset: const Offset(3, 3),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            /// 📅 ДАТА
                            Text(
                              formatDate(day.date),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 10),

                            /// 🔥 ИКОНКИ ДЕНЬ + НОЧЬ
                            _buildDayNightIcons(day.icon),

                            const SizedBox(height: 10),

                            /// 🌤 ОПИСАНИЕ
                            Text(
                              day.description,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 14),
                            ),

                            const SizedBox(height: 10),

                            /// 🌡 ТЕМПЕРАТУРА
                            Text(
                              'День: ${day.tempDay.toStringAsFixed(1)}°',
                              style: const TextStyle(fontSize: 14),
                            ),
                            Text(
                              'Ночь: ${day.tempNight.toStringAsFixed(1)}°',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}