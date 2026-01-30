import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/visibility_detector.dart';
import '../../data/repositories/list_repository_impl.dart';
import '../../domain/entities/list_item.dart';
import '../../domain/repositories/list_repository.dart';
import '../widgets/cards/image_card.dart';
import '../widgets/cards/profile_card.dart';
import '../widgets/cards/stat_card.dart';
import '../widgets/cards/text_card.dart';
import '../widgets/scroll_to_dialog.dart';
import '../widgets/visibility_info_panel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with ListVisibilityMixin {
  late final ListRepository _repository;
  late final List<ListItem> _items;
  int? _targetIndex;

  @override
  void initState() {
    super.initState();
    _repository = ListRepositoryImpl();
    _items = _repository.getListItems();
    initVisibilityTracking();
    refreshVisibility();
  }

  @override
  void dispose() {
    disposeVisibilityTracking();
    super.dispose();
  }

  @override
  int getItemCount() => _items.length;

  @override
  void onVisibilityChanged(VisibilityInfo info) {
    if (_targetIndex != null) {
      final isTargetVisible = info.hasVisibleItems &&
          _targetIndex! >= info.firstVisibleIndex &&
          _targetIndex! <= info.lastVisibleIndex;
      if (!isTargetVisible) setState(() => _targetIndex = null);
    }
  }

  Future<void> _showScrollDialog() async {
    final result = await showDialog<int>(
      context: context,
      builder: (context) => ScrollToDialog(
        maxIndex: _items.length,
        currentFirstVisible:
            visibilityInfo.hasVisibleItems ? visibilityInfo.firstVisibleIndex : 0,
      ),
    );
    if (result != null) {
      setState(() => _targetIndex = result);
      await scrollToIndex(result);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _targetIndex = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: Stack(
                children: [
                  _buildList(),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: VisibilityInfoPanel(
                      info: visibilityInfo,
                      totalItems: _items.length,
                      onGoToIndex: _showScrollDialog,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scroll Tracker',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  '${_items.length} items',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.only(top: 4, bottom: 240),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        final isHighlighted = _targetIndex == index;
        return KeyedSubtree(
          key: getKeyForIndex(index),
          child: _buildCard(item, index, isHighlighted),
        );
      },
    );
  }

  Widget _buildCard(ListItem item, int index, bool isHighlighted) {
    return switch (item) {
      TextListItem() => TextCard(item: item, index: index, isHighlighted: isHighlighted),
      ImageListItem() => ImageCard(item: item, index: index, isHighlighted: isHighlighted),
      StatListItem() => StatCard(item: item, index: index, isHighlighted: isHighlighted),
      ProfileListItem() => ProfileCard(item: item, index: index, isHighlighted: isHighlighted),
    };
  }
}
