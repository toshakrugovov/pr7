import 'package:dio/dio.dart';

class CarsService {
  CarsService({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<List<Map<String, dynamic>>> fetchCars({
    required String model,
    String? make,
    String? year,
    String? fuelType,
  }) async {
    final safeModel = model.trim();
    if (safeModel.isEmpty) {
      return [];
    }

    final queryParameters = <String, dynamic>{
      'model': safeModel,
    };

    if (make != null && make.trim().isNotEmpty) {
      queryParameters['make'] = make.trim();
    }
    if (year != null && year.trim().isNotEmpty) {
      queryParameters['year'] = year.trim();
    }
    if (fuelType != null && fuelType.trim().isNotEmpty) {
      queryParameters['fuel_type'] = fuelType.trim();
    }

    try {
      final response = await _dio.get('/cars', queryParameters: queryParameters);
      final data = response.data;
      if (data is List) {
        final cars = <Map<String, dynamic>>[];
        for (final item in data) {
          if (item is Map) {
            cars.add(Map<String, dynamic>.from(item));
          }
        }
        return cars;
      }
      return [];
    } on DioException catch (error) {
      print('Dio error: ${error.message}');
      print('Status code: ${error.response?.statusCode}');
      print('Response data: ${error.response?.data}');
      return [];
    }
  }
}
