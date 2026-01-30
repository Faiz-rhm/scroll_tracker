import '../../domain/entities/list_item.dart';
import '../../domain/repositories/list_repository.dart';
import '../datasources/list_data_source.dart';

/// Implementation of the ListRepository interface.
/// 
/// This class bridges the domain layer with the data layer,
/// fetching data from the data source and returning domain entities.
class ListRepositoryImpl implements ListRepository {
  ListRepositoryImpl({ListDataSource? dataSource})
      : _dataSource = dataSource ?? ListDataSource();

  final ListDataSource _dataSource;

  @override
  List<ListItem> getListItems() => _dataSource.getAllItems();

  @override
  int getItemCount() => _dataSource.itemCount;

  @override
  ListItem? getItemByIndex(int index) => _dataSource.getItemAt(index);
}
