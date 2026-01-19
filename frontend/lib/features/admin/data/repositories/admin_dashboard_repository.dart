class AdminDashboardStats {
  final int totalUsers;
  final int totalPredictions;
  final int liveMatches;
  final double revenue;
  final double growthRate;

  AdminDashboardStats({
    required this.totalUsers,
    required this.totalPredictions,
    required this.liveMatches,
    required this.revenue,
    required this.growthRate,
  });
}

class AdminDashboardRepository {
  Future<AdminDashboardStats> getDashboardStats() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Return "API" data (Contract defined, even if simulated for now)
    return AdminDashboardStats(
      totalUsers: 12540,
      totalPredictions: 842,
      liveMatches: 12,
      revenue: 45200.0,
      growthRate: 12.0,
    );
  }
}
