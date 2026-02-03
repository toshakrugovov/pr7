import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'interceptors/logging_interceptors.dart';
import 'services/cars_service.dart';
import 'widgets/cars_list.dart';

final getIt = GetIt.instance;

void main() {
  setupDependencies();
  runApp(const MyApp());
}

void setupDependencies() {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.api-ninjas.com/v1',
      headers: {'X-Api-Key': 'C8X07Q27ZzK4InlRnpKBRg7KcFXZ8gVqO7MV3XL0'},
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  dio.interceptors.addAll([
    LoggingInterceptors(),
    PrettyDioLogger(requestHeader: true, requestBody: true, responseBody: true),
  ]);

  if (!getIt.isRegistered<Dio>()) {
    getIt.registerSingleton<Dio>(dio);
  }
  if (!getIt.isRegistered<CarsService>()) {
    getIt.registerLazySingleton<CarsService>(
      () => CarsService(dio: getIt<Dio>()),
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final CarsService _carsService = getIt<CarsService>();
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _makeController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();

  String _selectedFuelType = 'Любой';
  late Future<List<Map<String, dynamic>>> _carsFuture;

  final List<Map<String, dynamic>> _favorites = [];
  final Set<String> _favoriteKeys = {};

  static const List<_FuelTypeOption> _fuelTypeOptions = [
    _FuelTypeOption(value: 'Любой', label: 'Любой'),
    _FuelTypeOption(value: 'gas', label: 'Бензин'),
    _FuelTypeOption(value: 'diesel', label: 'Дизель'),
    _FuelTypeOption(value: 'hybrid', label: 'Гибрид'),
    _FuelTypeOption(value: 'electric', label: 'Электро'),
  ];

  @override
  void initState() {
    super.initState();
    _carsFuture = Future.value(<Map<String, dynamic>>[]);
  }

  @override
  void dispose() {
    _modelController.dispose();
    _makeController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  String v(Map<String, dynamic> car, String key) {
    final value = car[key];
    if (value == null) {
      return '-';
    }
    final text = value.toString().trim();
    return text.isEmpty ? '-' : text;
  }

  String getCarKey(Map<String, dynamic> car) {
    final make = v(car, 'make');
    final model = v(car, 'model');
    final year = v(car, 'year');
    return '$make|$model|$year';
  }

  void _loadCars() {
    final model = _modelController.text.trim();
    final make = _makeController.text.trim();
    final year = _yearController.text.trim();

    if (model.isEmpty) {
      _messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text('Введите модель')),
      );
      return;
    }

    final fuelType = _selectedFuelType == 'Любой' ? null : _selectedFuelType;

    setState(() {
      _carsFuture = _carsService.fetchCars(
        model: model,
        make: make.isEmpty ? null : make,
        year: year.isEmpty ? null : year,
        fuelType: fuelType,
      );
    });
  }

  bool _isFavorite(Map<String, dynamic> car) {
    return _favoriteKeys.contains(getCarKey(car));
  }

  void _toggleFavorite(Map<String, dynamic> car) {
    final key = getCarKey(car);
    setState(() {
      if (_favoriteKeys.contains(key)) {
        _favoriteKeys.remove(key);
        _favorites.removeWhere((item) => getCarKey(item) == key);
      } else {
        _favoriteKeys.add(key);
        _favorites.add(Map<String, dynamic>.from(car));
      }
    });
  }

  void _removeFavoriteByKey(String key) {
    setState(() {
      _favoriteKeys.remove(key);
      _favorites.removeWhere((item) => getCarKey(item) == key);
    });
  }

  Widget _buildFilters() {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _modelController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Модель',
                hintText: 'Модель (например, camry)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _makeController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Марка',
                hintText: 'Марка (например, toyota)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _yearController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Год',
                hintText: 'Год (например, 1993)',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedFuelType,
              decoration: const InputDecoration(
                labelText: 'Тип топлива',
              ),
              items: _fuelTypeOptions
                  .map(
                    (option) => DropdownMenuItem<String>(
                      value: option.value,
                      child: Text(option.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  _selectedFuelType = value;
                });
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loadCars,
                child: const Text('Найти машины'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoritesPanel() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Избранное',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_favorites.isEmpty)
            const Text('Пока пусто')
          else
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _favorites.map((car) {
                final label =
                    '${v(car, 'make')} ${v(car, 'model')} (${v(car, 'year')})';
                final key = getCarKey(car);
                return InputChip(
                  label: Text(label),
                  onDeleted: () => _removeFavoriteByKey(key),
                  deleteButtonTooltipMessage: 'Удалить из избранного',
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Поиск машин',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Поиск машин'),
        ),
        body: SafeArea(
          child: Column(
            children: [
              _buildFilters(),
              Expanded(
                child: CarsList(
                  carsFuture: _carsFuture,
                  isFavorite: _isFavorite,
                  onToggleFavorite: _toggleFavorite,
                ),
              ),
              _buildFavoritesPanel(),
            ],
          ),
        ),
      ),
    );
  }
}

class _FuelTypeOption {
  const _FuelTypeOption({required this.value, required this.label});

  final String value;
  final String label;
}
