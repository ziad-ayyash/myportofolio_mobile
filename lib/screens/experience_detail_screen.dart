import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  Widget _buildThumbnail(BuildContext context) {
    final url = experience.thumbnail;
    final colors = Theme.of(context).colorScheme;

    Widget placeholder(IconData icon) => Container(
      color: colors.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(icon, size: 64, color: colors.onSurfaceVariant),
    );

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: (url.isEmpty)
          ? placeholder(Icons.folder_open)
          : Image.network(
              url,
              fit: BoxFit.cover,
              width: double.infinity,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const Center(child: CircularProgressIndicator()),
              errorBuilder: (_, _, _) => placeholder(Icons.broken_image),
            ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildThumbnail(context),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    experience.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    experience.category,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Status chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (experience.endedAt != null)
                        Chip(
                          avatar: const Icon(Icons.done_rounded, size: 18),
                          label: Text('Selesai'),
                        )
                      else
                        Chip(
                          avatar: const Icon(
                            Icons.currency_exchange_outlined,
                            size: 18,
                          ),
                          label: Text('Ongoing'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Description
                  _sectionLabel(context, 'Description'),
                  Text(
                    experience.description,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),

                  // ID
                  if (experience.id != null) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Experience ID: ${experience.id}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
