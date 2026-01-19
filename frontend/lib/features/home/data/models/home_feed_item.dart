class HomeFeedItem {
  final String title;
  final String description;
  final String iconName; // Maps to an IconData in UI
  final DateTime timestamp;

  HomeFeedItem({
    required this.title,
    required this.description,
    required this.iconName,
    required this.timestamp,
  });
}
