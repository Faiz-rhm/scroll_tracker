import 'package:flutter/widgets.dart';

/// Information about currently visible items in the list.
class VisibilityInfo {
  const VisibilityInfo({
    required this.firstVisibleIndex,
    required this.lastVisibleIndex,
    required this.visibleItemCount,
    required this.scrollOffset,
    required this.maxScrollExtent,
    required this.viewportHeight,
  });

  /// Creates an empty visibility info when no items are visible.
  const VisibilityInfo.empty()
      : firstVisibleIndex = -1,
        lastVisibleIndex = -1,
        visibleItemCount = 0,
        scrollOffset = 0.0,
        maxScrollExtent = 0.0,
        viewportHeight = 0.0;

  final int firstVisibleIndex;
  final int lastVisibleIndex;
  final int visibleItemCount;
  final double scrollOffset;
  final double maxScrollExtent;
  final double viewportHeight;

  /// Returns true if any items are visible.
  bool get hasVisibleItems => firstVisibleIndex >= 0;

  /// Returns the scroll progress as a value between 0.0 and 1.0.
  double get scrollProgress {
    if (maxScrollExtent <= 0) return 0.0;
    return (scrollOffset / maxScrollExtent).clamp(0.0, 1.0);
  }

  @override
  String toString() {
    return 'VisibilityInfo(first: $firstVisibleIndex, last: $lastVisibleIndex, count: $visibleItemCount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VisibilityInfo &&
        other.firstVisibleIndex == firstVisibleIndex &&
        other.lastVisibleIndex == lastVisibleIndex &&
        other.visibleItemCount == visibleItemCount;
  }

  @override
  int get hashCode => Object.hash(firstVisibleIndex, lastVisibleIndex, visibleItemCount);
}

/// Utility class for detecting visible items in a ListView.
/// 
/// Uses Flutter's built-in scroll and rendering APIs to accurately
/// determine which items are currently visible in the viewport.
class VisibilityDetector {
  VisibilityDetector._();

  /// Calculates visibility information for items in a ListView.
  /// 
  /// This method examines the render objects of list items to determine
  /// which ones are currently visible within the viewport.
  /// 
  /// [scrollController] - The ScrollController attached to the ListView.
  /// [itemKeys] - A map of item indices to their GlobalKeys.
  /// [itemCount] - Total number of items in the list.
  static VisibilityInfo calculateVisibility({
    required ScrollController scrollController,
    required Map<int, GlobalKey> itemKeys,
    required int itemCount,
  }) {
    if (!scrollController.hasClients || itemCount == 0) {
      return const VisibilityInfo.empty();
    }

    final position = scrollController.position;
    final scrollOffset = position.pixels;
    final viewportHeight = position.viewportDimension;
    final maxScrollExtent = position.maxScrollExtent;

    // Get the viewport's render object
    final viewportTop = scrollOffset;
    final viewportBottom = scrollOffset + viewportHeight;

    int? firstVisible;
    int? lastVisible;

    // Iterate through items to find visible ones
    for (int index = 0; index < itemCount; index++) {
      final key = itemKeys[index];
      if (key == null || key.currentContext == null) continue;

      final renderObject = key.currentContext!.findRenderObject();
      if (renderObject == null || renderObject is! RenderBox) continue;

      // Get the item's position relative to the viewport
      final itemTop = _getItemOffset(renderObject, scrollController);
      if (itemTop == null) continue;

      final itemBottom = itemTop + renderObject.size.height;

      // Check if item is visible (any part within viewport)
      final isVisible = itemBottom > viewportTop && itemTop < viewportBottom;

      if (isVisible) {
        firstVisible ??= index;
        lastVisible = index;
      } else if (firstVisible != null) {
        // Once we find a non-visible item after visible ones, we can stop
        // (assuming items are in order)
        break;
      }
    }

    if (firstVisible == null || lastVisible == null) {
      return VisibilityInfo(
        firstVisibleIndex: -1,
        lastVisibleIndex: -1,
        visibleItemCount: 0,
        scrollOffset: scrollOffset,
        maxScrollExtent: maxScrollExtent,
        viewportHeight: viewportHeight,
      );
    }

    return VisibilityInfo(
      firstVisibleIndex: firstVisible,
      lastVisibleIndex: lastVisible,
      visibleItemCount: lastVisible - firstVisible + 1,
      scrollOffset: scrollOffset,
      maxScrollExtent: maxScrollExtent,
      viewportHeight: viewportHeight,
    );
  }

  /// Gets the offset of an item relative to the scroll position.
  static double? _getItemOffset(RenderBox renderBox, ScrollController controller) {
    try {
      // Find the scrollable's render object
      final scrollableContext = controller.position.context.storageContext;
      final scrollableRenderObject = scrollableContext.findRenderObject();
      
      if (scrollableRenderObject == null) {
        return null;
      }

      // Get the item's position relative to the scrollable
      final transform = renderBox.getTransformTo(scrollableRenderObject);
      final offset = MatrixUtils.transformPoint(transform, Offset.zero);
      
      return offset.dy + controller.position.pixels;
    } catch (e) {
      return null;
    }
  }
}

/// A mixin that provides visibility tracking capabilities for StatefulWidgets.
/// 
/// This mixin manages item GlobalKeys and provides methods for calculating
/// visibility and scrolling to specific items.
mixin ListVisibilityMixin<T extends StatefulWidget> on State<T> {
  late final ScrollController scrollController;
  final Map<int, GlobalKey> _itemKeys = {};
  VisibilityInfo _visibilityInfo = const VisibilityInfo.empty();

  VisibilityInfo get visibilityInfo => _visibilityInfo;
  Map<int, GlobalKey> get itemKeys => _itemKeys;

  /// Initialize the scroll controller and listener.
  @protected
  void initVisibilityTracking() {
    scrollController = ScrollController();
    scrollController.addListener(_onScroll);
  }

  /// Dispose of the scroll controller.
  @protected
  void disposeVisibilityTracking() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
  }

  /// Gets or creates a GlobalKey for the item at the given index.
  GlobalKey getKeyForIndex(int index) {
    return _itemKeys.putIfAbsent(index, () => GlobalKey());
  }

  /// Called when scroll position changes.
  void _onScroll() {
    _updateVisibility();
  }

  /// Updates visibility information and notifies listeners.
  void _updateVisibility() {
    final newInfo = VisibilityDetector.calculateVisibility(
      scrollController: scrollController,
      itemKeys: _itemKeys,
      itemCount: getItemCount(),
    );

    if (newInfo != _visibilityInfo) {
      setState(() {
        _visibilityInfo = newInfo;
      });
      onVisibilityChanged(newInfo);
    }
  }

  /// Override this to provide the total item count.
  int getItemCount();

  /// Override this to handle visibility changes.
  void onVisibilityChanged(VisibilityInfo info) {}

  /// Scrolls to the specified item index.
  /// 
  /// [index] - The target item index.
  /// [duration] - Animation duration.
  /// [curve] - Animation curve.
  Future<void> scrollToIndex(
    int index, {
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
  }) async {
    final key = _itemKeys[index];
    if (key?.currentContext == null) {
      // If the item isn't rendered yet, estimate position and scroll there
      await _scrollToEstimatedPosition(index, duration, curve);
      return;
    }

    final renderObject = key!.currentContext!.findRenderObject();
    if (renderObject == null) return;

    await Scrollable.ensureVisible(
      key.currentContext!,
      duration: duration,
      curve: curve,
      alignment: 0.0, // Align to top of viewport
    );

    // Update visibility after scroll completes
    _updateVisibility();
  }

  /// Estimates item position based on average item height.
  Future<void> _scrollToEstimatedPosition(
    int targetIndex,
    Duration duration,
    Curve curve,
  ) async {
    if (_itemKeys.isEmpty) return;

    // Calculate average item height from rendered items
    double totalHeight = 0;
    int measuredCount = 0;

    for (final entry in _itemKeys.entries) {
      final context = entry.value.currentContext;
      if (context == null) continue;
      
      final renderBox = context.findRenderObject() as RenderBox?;
      if (renderBox == null) continue;
      
      totalHeight += renderBox.size.height;
      measuredCount++;
    }

    if (measuredCount == 0) return;

    final avgHeight = totalHeight / measuredCount;
    final estimatedOffset = targetIndex * avgHeight;

    await scrollController.animateTo(
      estimatedOffset.clamp(0.0, scrollController.position.maxScrollExtent),
      duration: duration,
      curve: curve,
    );

    // Wait for build, then try to scroll to exact position
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = _itemKeys[targetIndex];
      if (key?.currentContext != null) {
        Scrollable.ensureVisible(
          key!.currentContext!,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
        );
      }
      _updateVisibility();
    });
  }

  /// Triggers a visibility update (useful after initial build).
  void refreshVisibility() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateVisibility();
    });
  }
}
