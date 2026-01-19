import '../../../../core/network/api_client.dart';
import '../../domain/entities/payout.dart';

class PayoutsRepository {
  final ApiClient _apiClient;

  PayoutsRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<List<Payout>> getPayouts() async {
    final response = await _apiClient.get('/admin/payouts');
    return (response as List).map((e) => Payout.fromJson(e)).toList();
  }

  Future<void> processPayout(String id, String status) async {
    await _apiClient.patch('/admin/payouts/$id/process', {'status': status});
  }
}
