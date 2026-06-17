import 'package:flutter/material.dart';

import '../models/weather_data.dart';
import 'pollutant_card.dart';

class PollutantGrid extends StatelessWidget {
  final WeatherData data;

  const PollutantGrid({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        padding: EdgeInsets.all(0),
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.1,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: data.pollutants
            .asMap()
            .entries
            .map((e) => PollutantCard(data: e.value, index: e.key))
            .toList(),
      ),
    );
  }
}
