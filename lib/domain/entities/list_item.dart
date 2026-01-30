/// Base entity representing an item in the list.
/// 
/// This is the domain layer entity - it contains only business logic
/// and is independent of any framework or external dependency.
sealed class ListItem {
  const ListItem({
    required this.id,
    required this.title,
  });

  final int id;
  final String title;
}

/// A text-based card item with description content.
final class TextListItem extends ListItem {
  const TextListItem({
    required super.id,
    required super.title,
    required this.description,
    required this.category,
  });

  final String description;
  final String category;
}

/// An image-based card item with visual content.
final class ImageListItem extends ListItem {
  const ImageListItem({
    required super.id,
    required super.title,
    required this.subtitle,
    required this.imageColor,
    required this.aspectRatio,
  });

  final String subtitle;
  final int imageColor;
  final double aspectRatio;
}

/// A statistics card item displaying numerical data.
final class StatListItem extends ListItem {
  const StatListItem({
    required super.id,
    required super.title,
    required this.value,
    required this.unit,
    required this.trend,
    required this.iconCodePoint,
  });

  final double value;
  final String unit;
  final double trend; // Percentage change (positive or negative)
  final int iconCodePoint;
}

/// A profile card item displaying user information.
final class ProfileListItem extends ListItem {
  const ProfileListItem({
    required super.id,
    required super.title,
    required this.subtitle,
    required this.avatarColor,
    required this.isOnline,
  });

  final String subtitle;
  final int avatarColor;
  final bool isOnline;
}
