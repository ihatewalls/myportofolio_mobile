import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// "About Me" page. Colors come from the app theme (indigo / amber, light and
/// dark), so it matches the rest of the app automatically.
class AboutMePage extends StatelessWidget {
  const AboutMePage({super.key});

  static const String _eyebrow = 'COMPUTER SCIENCE · UNIVERSITAS INDONESIA';
  static const String _name = 'Ridho';
  static const String _bio =
      'CS Student at Fasilkom UI. Love CTFs but not that good.';
  static const String _npm = '2506606212';
  static const String _program = 'S1 Ilmu Komputer';

  static const List<({String label, String value})> _links = [
    (label: 'GitHub', value: 'https://github.com/ihatewalls'),
    (label: 'LinkedIn', value: 'https://www.linkedin.com/in/musthofa-ridho/'),
    (label: 'Email', value: 'musthofa.ridho@ui.ac.id'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'About Me',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: scheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Eyebrow
            Text(
              _eyebrow,
              style: textTheme.labelLarge?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),

            // Name
            Text(
              _name,
              style: textTheme.displayLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
                height: 1.05,
              ),
            ),
            const SizedBox(height: 32),

            // Bio
            Text(
              _bio,
              style: textTheme.titleMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),

            // NPM / Program
            Wrap(
              spacing: 40,
              runSpacing: 16,
              children: const [
                _InfoItem(label: 'NPM', value: _npm),
                _InfoItem(label: 'Program', value: _program),
              ],
            ),
            const SizedBox(height: 28),

            // Links
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final link in _links)
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: link.value));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              '${link.label} copied: ${link.value}',
                            ),
                          ),
                        );
                    },
                    child: Text(link.label),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
      ],
    );
  }
}
