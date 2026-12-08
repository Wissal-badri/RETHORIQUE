import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class SchemaUneJournalWidget extends StatefulWidget {
  const SchemaUneJournalWidget({super.key});

  @override
  State<SchemaUneJournalWidget> createState() => _SchemaUneJournalWidgetState();
}

class _SchemaUneJournalWidgetState extends State<SchemaUneJournalWidget> {
  int _selected = 0;

  static const _zones = [
    (
      'Bandeau',
      'Situé tout en haut de la Une, il met en avant un événement exceptionnel ou un supplément spécial.',
    ),
    (
      'Manchette (Titre du journal)',
      'Nom du journal, logo, date, numéro, prix et devise — véritable carte d’identité du quotidien.',
    ),
    (
      'Éditorial',
      'Article d’opinion signé par le rédacteur en chef qui exprime la position engagée du journal sur un sujet d’actualité.',
    ),
    (
      'Tribune / Gros titre (À la Une)',
      'L’information principale du jour : titre accrocheur (souvent en phrase nominale), chapeau et grande photographie.',
    ),
    (
      'Ventre & Filets',
      'Articles secondaires, brèves et renvois vers les pages intérieures qui structurent le corps de la Une.',
    ),
    (
      'Rez-de-chaussée',
      'Partie inférieure de la page, souvent réservée à la culture, au sport, à la météo ou à un encart publicitaire.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final active = _zones[_selected];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.newspaper_outlined, color: AppColors.gold, size: 20),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Maquette interactive : La Une d’un Journal (touchez une zone)',
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontWeight: FontWeight.bold,
                    fontSize: 15.5,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Maquette visuelle de la Une
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.navy.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _zoneBox(0, 'BANDEAU — Événement spécial', height: 28),
                const SizedBox(height: 5),
                _zoneBox(1, 'MANCHETTE — LE JOURNAL DU JOUR', height: 38, boldLarge: true),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(flex: 3, child: _zoneBox(2, 'ÉDITORIAL\n(Opinion)', height: 74)),
                    const SizedBox(width: 5),
                    Expanded(flex: 6, child: _zoneBox(3, 'TRIBUNE / GROS TITRE\nPhoto & chapeau de la Une', height: 74)),
                  ],
                ),
                const SizedBox(height: 5),
                _zoneBox(4, 'VENTRE — Articles secondaires & brèves (5 W)', height: 36),
                const SizedBox(height: 5),
                _zoneBox(5, 'REZ-DE-CHAUSSÉE — Culture / Sport / Publicité', height: 30),
              ],
            ),
          ),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.card.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(8),
              border: const Border(left: BorderSide(color: AppColors.gold, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  active.$1.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  active.$2,
                  style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13.5, color: AppColors.ink, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _zoneBox(int idx, String label, {required double height, bool boldLarge = false}) {
    final bool sel = _selected == idx;
    return InkWell(
      onTap: () => setState(() => _selected = idx),
      borderRadius: BorderRadius.circular(5),
      child: Container(
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: sel ? AppColors.navy : AppColors.card.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: sel ? AppColors.gold : AppColors.border,
            width: sel ? 1.5 : 0.9,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: boldLarge ? 12.5 : 11,
            fontWeight: FontWeight.bold,
            color: sel ? Colors.white : AppColors.navy,
          ),
        ),
      ),
    );
  }
}
