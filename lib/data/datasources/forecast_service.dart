import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/daily_weather_model.dart';

class ForecastService {
  final String apiKey = '6f3a6506976afd5c033b6a8068aca08b';

  Future<List<DailyWeatherModel>> fetch5DayForecast(String cityName) async {
    final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?q=$cityName&appid=$apiKey&units=metric&lang=ru');

    final response = await http.get(url);

    if (response.statusCode != 200) {
      print('Forecast API error: ${response.statusCode} ${response.body}');
      throw Exception(
          'Ошибка загрузки прогноза: ${response.statusCode} ${response.body}');
    }

    final data = json.decode(response.body);
    final List list = data['list'];

    Map<String, List<dynamic>> dailyMap = {};
    for (var item in list) {
      String date = item['dt_txt'].split(' ')[0];
      if (!dailyMap.containsKey(date)) dailyMap[date] = [];
      dailyMap[date]!.add(item);
    }

    List<DailyWeatherModel> forecast = [];
    dailyMap.forEach((date, items) {
      double tempDay = 0;
      double tempNight = 0;
      String description = items[0]['weather'][0]['description'];
      String icon = items[0]['weather'][0]['icon'];

      List<double> dayTemps = [];
      List<double> nightTemps = [];

      for (var i in items) {
        int hour = DateTime.parse(i['dt_txt']).hour;
        double temp = i['main']['temp'].toDouble();
        if (hour >= 6 && hour <= 18) {
          dayTemps.add(temp);
        } else {
          nightTemps.add(temp);
        }
      }

      tempDay = dayTemps.isNotEmpty
          ? dayTemps.reduce((a, b) => a + b) / dayTemps.length
          : items[0]['main']['temp'].toDouble();
      tempNight = nightTemps.isNotEmpty
          ? nightTemps.reduce((a, b) => a + b) / nightTemps.length
          : items[0]['main']['temp'].toDouble();

      forecast.add(DailyWeatherModel(
        date: date,
        tempDay: tempDay,
        tempNight: tempNight,
        description: description,
        icon: icon,
      ));
    });

    return forecast;
  }
}