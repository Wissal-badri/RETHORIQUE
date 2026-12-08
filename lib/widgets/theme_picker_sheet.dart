import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class ThemePickerSheet extends StatelessWidget {
  const ThemePickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const ThemePickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);
    final rc = context.rc;
    final current = storage.readingTheme;

    const options = [
      (
        AppReadingTheme.parchemin,
        'Parchemin',
        'Classique clair — blanc cassé et marine',
        Color(0xFFFAF7F0),
        Color(0xFF14284B),
      ),
      (
        AppReadingTheme.sepia,
        'Sépia',
        'Contraste doux — confort prolongé',
        Color(0xFFF2E8D5),
        Color(0xFF2B2118),
      ),
      (
        AppReadingTheme.nuit,
        'Nuit',
        'Bleu nuit profond — texte crème reposant',
        Color(0xFF0E1726),
        Color(0xFFEFE6D1),
      ),
      (
        AppReadingTheme.system,
        'Suivre le téléphone',
        'S’adapte automatiquement au mode clair/sombre',
        Color(0xFF394B68),
        Colors.white,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: rc.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: rc.gold, width: 1.5)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: rc.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Thème de lecture',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: rc.primaryText,
              ),
            ),
            const SizedBox(height: 14),
            ...options.map((opt) {
              final selected = current == opt.$1;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () {
                    storage.setReadingTheme(opt.$1);
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: selected ? rc.card : rc.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? rc.gold : rc.border,
                        width: selected ? 1.6 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: opt.$4,
                            shape: BoxShape.circle,
                            border: Border.all(color: rc.gold, width: 1.2),
                          ),
                          child: Icon(
                            opt.$1 == AppReadingTheme.system
                                ? Icons.brightness_auto_outlined
                                : (opt.$1 == AppReadingTheme.nuit
                                    ? Icons.dark_mode_outlined
                                    : Icons.menu_book_outlined),
                            size: 18,
                            color: opt.$5,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                opt.$2,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontTinos,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.bold,
                                  color: rc.primaryText,
                                ),
                              ),
                              Text(
                                opt.$3,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontTinos,
                                  fontSize: 12.5,
                                  color: rc.ink.withValues(alpha: 0.78),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (selected)
                          Icon(Icons.check_circle, color: rc.gold, size: 22),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
