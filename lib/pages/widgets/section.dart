import 'package:flutter/material.dart';

/// A titled group of rows, with an optional button beside the title.
class Section extends StatelessWidget {
  const Section({
    super.key,
    required this.title,
    required this.emptyMessage,
    required this.children,
    this.action,
  });

  final String title;
  final String emptyMessage;
  final List<Widget> children;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
              if (action != null) action!,
            ],
          ),
        ),
        const SizedBox(height: 4),
        if (children.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(emptyMessage,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
        for (final child in children)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: child),
      ],
    );
  }
}

/// A label above its value.
class LabeledValue extends StatelessWidget {
  const LabeledValue(this.label, this.value, {super.key, this.large = false});

  final String label;
  final String value;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: theme.textTheme.labelLarge
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text(value,
            style: large
                ? theme.textTheme.headlineSmall
                : theme.textTheme.bodyLarge),
      ],
    );
  }
}

/// A card holding a record's main facts.
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0) const SizedBox(height: 16),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
