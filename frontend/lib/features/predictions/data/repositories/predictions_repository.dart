import '../../../../core/network/api_client.dart';
import '../models/prediction.dart';

class PredictionsRepository {
  final ApiClient _apiClient;

  PredictionsRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<List<Prediction>> getMyPredictions() async {
    final response = await _apiClient.get('/predictions/me');
    if (response is! List) return [];
    return response.map((e) => Prediction.fromJson(e)).toList();
  }
}
