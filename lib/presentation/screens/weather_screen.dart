import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import '../viewmodels/weather_viewmodel.dart'; 
import 'profile_screen.dart';
import 'forecast_screen.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({Key? key}) : super(key: key);

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherViewModel _viewModel = WeatherViewModel();
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onViewModelChange);
    _initWeather();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChange);
    _viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChange() {
    if (mounted) setState(() {});
  }

  Future<void> _initWeather() async {
    String lastCity = await _viewModel.getLastCity();
    _controller.text = lastCity;
    _viewModel.loadWeather(lastCity);
  }

  void _openForecast() {
    if (_viewModel.weather != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ForecastScreen(cityName: _viewModel.weather!.cityName),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Погода 🌤'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TypeAheadField<String>(
              controller: _controller,
              builder: (context, controller, focusNode) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    labelText: 'Введите город',
                    border: OutlineInputBorder(),
                  ),
                );
              },
              suggestionsCallback: (pattern) async {
                if (pattern.isEmpty) return [];
                return await _viewModel.loadCities(pattern); 
              },
              itemBuilder: (context, String suggestion) {
                return ListTile(title: Text(suggestion));
              },
              onSelected: (String suggestion) {
                _controller.text = suggestion;
                _viewModel.loadWeather(suggestion);
              },
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: _viewModel.isLoading
                    ? const CircularProgressIndicator()
                    : _viewModel.errorMessage != null
                        ? Text(_viewModel.errorMessage!, 
                            style: const TextStyle(color: Colors.red, fontSize: 18))
                        : _viewModel.weather != null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(_viewModel.weather!.cityName, 
                                      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // 🔥 PATAISYTA NUORODA: Pridėta /img/wn/ ir $ ženklas
                                      Image.network(
                                        'https://openweathermap.org{_viewModel.weather!.icon}@2x.png',
                                        width: 80, 
                                        height: 80,
                                        errorBuilder: (ctx, err, stack) => const Icon(Icons.cloud, size: 80, color: Colors.blueGrey),
                                      ),
                                      const SizedBox(width: 10),
                                      Text('${_viewModel.weather!.temperature.toStringAsFixed(1)}°C', 
                                          style: const TextStyle(fontSize: 40)),
                                    ],
                                  ),
                                  Text(_viewModel.weather!.description, style: const TextStyle(fontSize: 20)),
                                  const SizedBox(height: 20),
                                  ElevatedButton(
                                    onPressed: _openForecast, 
                                    child: const Text('Прогноз на 5 дней')
                                  ),
                                ],
                              )
                            : const Text('Выберите город'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
