import 'package:flutter/material.dart';

class CarsList extends StatelessWidget {
  const CarsList({
    super.key,
    required this.carsFuture,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final Future<List<Map<String, dynamic>>> carsFuture;
  final bool Function(Map<String, dynamic>) isFavorite;
  final void Function(Map<String, dynamic>) onToggleFavorite;

  String _v(Map<String, dynamic> car, String key) {
    final value = car[key];
    if (value == null) {
      return '-';
    }
    final text = value.toString().trim();
    return text.isEmpty ? '-' : text;
  }

  void _showDetailsDialog(BuildContext context, Map<String, dynamic> car) {
    final make = _v(car, 'make');
    final model = _v(car, 'model');
    final year = _v(car, 'year');
    final carClass = _v(car, 'class');
    final fuelType = _v(car, 'fuel_type');
    final drive = _v(car, 'drive');
    final transmission = _v(car, 'transmission');
    final cylinders = _v(car, 'cylinders');
    final displacement = _v(car, 'displacement');
    final cityMpg = _v(car, 'city_mpg');
    final highwayMpg = _v(car, 'highway_mpg');
    final combinationMpg = _v(car, 'combination_mpg');

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Детали: $make $model'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailRow('Год', year),
                _detailRow('Класс', carClass),
                _detailRow('Тип топлива', fuelType),
                _detailRow('Привод', drive),
                _detailRow('Трансмиссия', transmission),
                _detailRow('Цилиндры', cylinders),
                _detailRow('Объём двигателя', displacement),
                _detailRow('MPG город', cityMpg),
                _detailRow('MPG трасса', highwayMpg),
                _detailRow('MPG смешанный', combinationMpg),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Закрыть'),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: carsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Ошибка загрузки'));
        }

        final cars = snapshot.data ?? [];
        if (cars.isEmpty) {
          return const Center(child: Text('Ничего не найдено'));
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
          itemCount: cars.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final car = cars[index];
            final make = _v(car, 'make');
            final model = _v(car, 'model');
            final year = _v(car, 'year');
            final carClass = _v(car, 'class');
            final fuelType = _v(car, 'fuel_type');
            final drive = _v(car, 'drive');
            final transmission = _v(car, 'transmission');
            final cylinders = _v(car, 'cylinders');
            final displacement = _v(car, 'displacement');
            final cityMpg = _v(car, 'city_mpg');
            final highwayMpg = _v(car, 'highway_mpg');
            final combinationMpg = _v(car, 'combination_mpg');
            final favorite = isFavorite(car);

            return Card(
              child: ListTile(
                onTap: () => _showDetailsDialog(context, car),
                title: Text('$make $model ($year)'),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Класс: $carClass'),
                      Text('Тип топлива: $fuelType'),
                      Text('Привод: $drive'),
                      Text('Трансмиссия: $transmission'),
                      Text('Цилиндры: $cylinders'),
                      Text('Объём двигателя: $displacement'),
                      Text('MPG город: $cityMpg'),
                      Text('MPG трасса: $highwayMpg'),
                      Text('MPG смешанный: $combinationMpg'),
                    ],
                  ),
                ),
                trailing: IconButton(
                  icon: Icon(
                    favorite ? Icons.favorite : Icons.favorite_border,
                    color: favorite ? Colors.red : null,
                  ),
                  tooltip:
                      favorite ? 'Убрать из избранного' : 'Добавить в избранное',
                  onPressed: () => onToggleFavorite(car),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
