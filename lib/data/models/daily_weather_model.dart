class DailyWeatherModel {
  final String date;
  final double tempDay;
  final double tempNight;
  final String description;
  final String icon;

  DailyWeatherModel({
    required this.date,
    required this.tempDay,
    required this.tempNight,
    required this.description,
    required this.icon,
  });
}