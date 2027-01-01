import 'package:flutter/material.dart';
import 'package:getx_b_dental/pages/widgets/page_body.dart';
import 'package:getx_b_dental/pages/widgets/status_view.dart';

/// A full-page list with loading, failed and empty states.
/// Pull down to reload.
class RecordList extends StatelessWidget {
  const RecordList({
    super.key,
    required this.loaded,
    required this.error,
    required this.onRefresh,
    required this.emptyIcon,
    required this.emptyMessage,
    required this.itemCount,
    required this.itemBuilder,
  });

  final bool loaded;
  final String? error;
  final Future<void> Function() onRefresh;
  final IconData emptyIcon;
  final String emptyMessage;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (!loaded) {
      return error == null
          ? const Center(child: CircularProgressIndicator())
          : StatusView(
              icon: Icons.cloud_off, message: error!, onRetry: onRefresh);
    }
    if (itemCount == 0) {
      return StatusView(icon: emptyIcon, message: emptyMessage);
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: PageBody(
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          // Leaves room for the add button under the last row.
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          itemCount: itemCount,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: itemBuilder,
        ),
      ),
    );
  }
}
