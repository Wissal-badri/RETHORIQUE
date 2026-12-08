import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'rich_text_parser.dart';

class LettrineText extends StatelessWidget {
  final String text;
  final TextStyle baseStyle;

  const LettrineText({
    super.key,
    required this.text,
    required this.baseStyle,
  });

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();

    // Trouver la première vraie lettre alphabétique pour la lettrine
    int firstLetterIdx = 0;
    while (firstLetterIdx < text.length &&
        !RegExp(r'[a-zA-ZÀ-ÿ]').hasMatch(text[firstLetterIdx])) {
      firstLetterIdx++;
    }

    if (firstLetterIdx >= text.length) {
      return RichTextParser.buildRichText(text, baseStyle: baseStyle);
    }

    final prefix = text.substring(0, firstLetterIdx);
    final lettrineChar = text[firstLetterIdx].toUpperCase();
    final resteTexte = text.substring(firstLetterIdx + 1);

    // Lettrine intégrée dans le flux du texte pour éviter toute marge vide à gauche
    return Text.rich(
      TextSpan(
        children: [
          if (prefix.isNotEmpty) TextSpan(text: prefix, style: baseStyle),
          TextSpan(
            text: lettrineChar,
            style: TextStyle(
              fontFamily: AppTheme.fontPinyon,
              fontSize: (baseStyle.fontSize ?? 16.5) * 2.35,
              fontWeight: FontWeight.bold,
              color: AppColors.gold,
              height: 0.9,
            ),
          ),
          ...RichTextParser.parseToSpans(resteTexte, baseStyle),
        ],
      ),
    );
  }
}
