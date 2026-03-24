import 'dart:convert';
import 'package:http/http.dart' as http;

class CityService {
  final String apiKey = '6f3a6506976afd5c033b6a8068aca08b';

  Future<List<String>> fetchCities(String query) async {
    final url = Uri.parse(
        'http://api.openweathermap.org/geo/1.0/direct?q=$query&limit=5&appid=$apiKey');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      // возвращаем только название города
      return data.map<String>((item) => item['name'] as String).toList();
    } else {
      throw Exception('Ошибка поиска городов');
    }
  }
}