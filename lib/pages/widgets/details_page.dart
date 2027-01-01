import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/delete_controller.dart';
import 'package:getx_b_dental/pages/widgets/page_body.dart';
import 'package:getx_b_dental/pages/widgets/status_view.dart';

/// Frame shared by the patient, visit and payment pages:
/// back, home, edit and delete, plus loading and failed states.
class DetailsPage extends StatelessWidget {
  const DetailsPage({
    super.key,
    required this.type,
    required this.id,
    required this.loaded,
    required this.error,
    required this.onRetry,
    required this.onEdit,
    required this.builder,
  });

  /// "patient", "visit" or "payment".
  final String type;
  final int id;
  final bool loaded;
  final String? error;
  final VoidCallback onRetry;
  final VoidCallback onEdit;

  /// Called only once the record is loaded.
  final List<Widget> Function(BuildContext context) builder;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete this $type?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      Get.find<DeleteController>().deleteItem(id, type);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (loaded) {
      body = PageBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: builder(context),
        ),
      );
    } else if (error != null) {
      body =
          StatusView(icon: Icons.cloud_off, message: error!, onRetry: onRetry);
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(type.capitalizeFirst!),
        actions: [
          IconButton(
            tooltip: 'Home',
            onPressed: () => Get.offNamedUntil(
                '/home', (route) => route.settings.name == '/'),
            icon: const Icon(Icons.home_outlined),
          ),
          if (loaded) ...[
            IconButton(
              tooltip: 'Edit',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete',
              color: Theme.of(context).colorScheme.error,
              onPressed: () => _confirmDelete(context),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(child: body),
    );
  }
}
