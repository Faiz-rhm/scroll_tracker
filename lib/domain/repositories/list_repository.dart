import '../entities/list_item.dart';

/// Repository interface for list operations.
/// 
/// This defines the contract for data access without specifying
/// the implementation details. The data layer will implement this.
abstract interface class ListRepository {
  /// Returns all list items.
  List<ListItem> getListItems();

  /// Returns the total count of items.
  int getItemCount();

  /// Returns an item by its index.
  ListItem? getItemByIndex(int index);
}
