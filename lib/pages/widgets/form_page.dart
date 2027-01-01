import 'package:flutter/material.dart';
import 'package:getx_b_dental/pages/widgets/page_body.dart';

/// Frame shared by the create and update pages.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.isLoading,
    required this.onSave,
    required this.children,
  });

  final String title;
  final bool isLoading;
  final VoidCallback onSave;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: isLoading
              ? const LinearProgressIndicator()
              : const SizedBox(height: 4),
        ),
      ),
      body: SafeArea(
        child: PageBody(
          maxWidth: 560,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final child in children)
                Padding(
                    padding: const EdgeInsets.only(bottom: 16), child: child),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: isLoading ? null : onSave,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A field that opens the date picker when tapped.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.date,
    required this.onPicked,
  });

  final String label;
  final DateTime? date;
  final ValueChanged<DateTime> onPicked;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? now,
      firstDate: DateTime(1900),
      // A saved date can be in the future; the picker must still accept it.
      lastDate: date != null && date!.isAfter(now) ? date! : now,
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _pick(context),
      child: InputDecorator(
        isEmpty: date == null,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: date == null ? null : Text(date.toString().split(' ')[0]),
      ),
    );
  }
}
