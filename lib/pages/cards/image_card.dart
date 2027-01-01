import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ImageCard extends StatelessWidget {
  final String imageUrl;
  final int id;
  final String date;
  final String type;

  const ImageCard({
    super.key,
    required this.id,
    required this.imageUrl,
    required this.date,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SizedBox(
      width: 260,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.network(
              imageUrl,
              height: 160,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 160,
                color: scheme.surfaceContainerHighest,
                child: Icon(Icons.broken_image_outlined,
                    size: 40, color: scheme.onSurfaceVariant),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(type, style: theme.textTheme.titleSmall),
                  Text(
                    DateFormat('yyyy-MM-dd, hh:mm a')
                        .format(DateTime.parse(date)),
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
