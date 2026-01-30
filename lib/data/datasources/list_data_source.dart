import '../../domain/entities/list_item.dart';

/// Data source that generates sample list items.
/// 
/// In a real application, this could fetch from an API, database,
/// or local storage. For this demo, we generate diverse sample data.
class ListDataSource {
  ListDataSource() : _items = _generateSampleItems();

  final List<ListItem> _items;

  List<ListItem> getAllItems() => List.unmodifiable(_items);

  int get itemCount => _items.length;

  ListItem? getItemAt(int index) {
    if (index < 0 || index >= _items.length) return null;
    return _items[index];
  }

  /// Generates a diverse set of sample items with different card types.
  static List<ListItem> _generateSampleItems() {
    final items = <ListItem>[];
    int id = 0;

    // Generate 50 items with varying types
    for (int i = 0; i < 50; i++) {
      final type = i % 5;

      switch (type) {
        case 0:
          items.add(TextListItem(
            id: id++,
            title: _textTitles[i % _textTitles.length],
            description: _textDescriptions[i % _textDescriptions.length],
            category: _categories[i % _categories.length],
          ));
        case 1:
          items.add(ImageListItem(
            id: id++,
            title: _imageTitles[i % _imageTitles.length],
            subtitle: _imageSubtitles[i % _imageSubtitles.length],
            imageColor: _colors[i % _colors.length],
            aspectRatio: _aspectRatios[i % _aspectRatios.length],
          ));
        case 2:
          items.add(StatListItem(
            id: id++,
            title: _statTitles[i % _statTitles.length],
            value: _statValues[i % _statValues.length],
            unit: _statUnits[i % _statUnits.length],
            trend: _trends[i % _trends.length],
            iconCodePoint: _statIcons[i % _statIcons.length],
          ));
        case 3:
          items.add(ProfileListItem(
            id: id++,
            title: _profileNames[i % _profileNames.length],
            subtitle: _profileRoles[i % _profileRoles.length],
            avatarColor: _colors[(i + 2) % _colors.length],
            isOnline: i % 3 != 0,
          ));
        case 4:
          items.add(TextListItem(
            id: id++,
            title: _textTitles[(i + 3) % _textTitles.length],
            description: _textDescriptions[(i + 2) % _textDescriptions.length],
            category: _categories[(i + 1) % _categories.length],
          ));
      }
    }

    return items;
  }

  // Sample data arrays
  static const _textTitles = [
    'Getting Started Guide',
    'Architecture Overview',
    'Performance Tips',
    'State Management',
    'Widget Lifecycle',
    'Async Programming',
    'Navigation Patterns',
    'Testing Strategies',
  ];

  static const _textDescriptions = [
    'Learn the fundamentals of building modern applications with clean architecture principles and best practices.',
    'Explore the layered architecture that separates concerns and improves maintainability of your codebase.',
    'Discover techniques to optimize rendering, reduce memory usage, and create smooth user experiences.',
    'Understand different approaches to managing state in complex applications with multiple data sources.',
    'Deep dive into the widget lifecycle and understand when to use StatelessWidget vs StatefulWidget.',
    'Master async/await patterns, Streams, and Futures for handling asynchronous operations.',
    'Learn various navigation strategies including named routes, deep linking, and navigation 2.0.',
    'Explore unit testing, widget testing, and integration testing strategies for robust applications.',
  ];

  static const _categories = [
    'Tutorial',
    'Architecture',
    'Performance',
    'Development',
    'Best Practices',
    'Advanced',
  ];

  static const _imageTitles = [
    'Mountain Sunrise',
    'Ocean Waves',
    'Forest Path',
    'City Lights',
    'Desert Dunes',
    'Northern Lights',
  ];

  static const _imageSubtitles = [
    'Captured at dawn',
    'Peaceful moments',
    'Nature\'s beauty',
    'Urban exploration',
    'Golden hour magic',
    'Arctic wonder',
  ];

  static const _colors = [
    0xFF6366F1, // Indigo
    0xFF8B5CF6, // Violet
    0xFFEC4899, // Pink
    0xFFF59E0B, // Amber
    0xFF10B981, // Emerald
    0xFF3B82F6, // Blue
    0xFFEF4444, // Red
    0xFF06B6D4, // Cyan
  ];

  static const _aspectRatios = [1.5, 1.2, 1.8, 1.0, 1.4];

  static const _statTitles = [
    'Total Users',
    'Revenue',
    'Active Sessions',
    'Conversion Rate',
    'Page Views',
    'Response Time',
  ];

  static const _statValues = [
    12847.0,
    89432.0,
    3421.0,
    4.8,
    156789.0,
    142.0,
  ];

  static const _statUnits = ['users', 'USD', 'active', '%', 'views', 'ms'];

  static const _trends = [12.5, -3.2, 8.7, 0.5, 23.1, -15.3];

  static const _statIcons = [
    0xe491, // people
    0xe227, // payments
    0xe1e0, // trending_up
    0xe8e5, // pie_chart
    0xe417, // visibility
    0xe425, // timer
  ];

  static const _profileNames = [
    'Sarah Johnson',
    'Michael Chen',
    'Emily Davis',
    'James Wilson',
    'Olivia Martinez',
    'Daniel Brown',
  ];

  static const _profileRoles = [
    'Senior Developer',
    'Product Manager',
    'UX Designer',
    'Tech Lead',
    'Data Analyst',
    'DevOps Engineer',
  ];
}
