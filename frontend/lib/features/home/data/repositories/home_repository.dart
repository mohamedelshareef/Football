import '../models/home_feed_item.dart';

class HomeRepository {
  Future<List<HomeFeedItem>> getLiveFeed() async {
    // Mock implementation for now, replacing hardcoded strings in UI
    // In future, this will connect to API
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      HomeFeedItem(
        title: 'Trending Prediction',
        description: '78% of users predicted England to win by 2 goals.',
        iconName: 'trending_up',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      HomeFeedItem(
        title: 'New Badge Unlocked!',
        description: "You've reached 'Expert Predictor' status.",
        iconName: 'military_tech',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ];
  }
}
