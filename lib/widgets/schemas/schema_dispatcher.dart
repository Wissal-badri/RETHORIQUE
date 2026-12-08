import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'arbre_participe_passe_widget.dart';
import 'carte_classes_mots_widget.dart';
import 'cartes_figures_style_widget.dart';
import 'discours_direct_indirect_widget.dart';
import 'frise_temps_widget.dart';
import 'phrase_complexe_widget.dart';
import 'roue_circonstancielles_widget.dart';
import 'schema_actanciel_widget.dart';
import 'schema_argumentation_widget.dart';
import 'schema_fonctions_widget.dart';
import 'schema_narratif_widget.dart';
import 'schema_theatre_widget.dart';
import 'schema_une_journal_widget.dart';
import 'schema_voix_passive_widget.dart';

class SchemaDispatcher extends StatelessWidget {
  final String schemaId;

  const SchemaDispatcher({super.key, required this.schemaId});

  Widget _buildSchema() {
    switch (schemaId) {
      case 'frise_temps':
        return const FriseTempsWidget();
      case 'arbre_participe_passe':
        return const ArbreParticipePasseWidget();
      case 'schema_phrase_complexe':
        return const PhraseComplexeWidget();
      case 'carte_classes_mots':
        return const CarteClassesMotsWidget();
      case 'schema_fonctions':
        return const SchemaFonctionsWidget();
      case 'roue_circonstancielles':
        return const RoueCirconstanciellesWidget();
      case 'discours_direct_indirect':
        return const DiscoursDirectIndirectWidget();
      case 'cartes_figures_style':
        return const CartesFiguresStyleWidget();
      case 'schema_narratif':
        return const SchemaNarratifWidget();
      case 'schema_actanciel':
        return const SchemaActancielWidget();
      case 'schema_une_journal':
        return const SchemaUneJournalWidget();
      case 'schema_theatre':
        return const SchemaTheatreWidget();
      case 'schema_voix_passive':
        return const SchemaVoixPassiveWidget();
      case 'schema_argumentation':
        return const SchemaArgumentationWidget();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = _buildSchema();
    if (child is SizedBox) return child;
    final rc = context.rc;
    if (!rc.isDark) return child;
    // En mode Nuit, la planche de schéma reste lumineuse et parfaitement lisible
    // (avec son thème parchemin localisé et une légère atténuation douce).
    return Theme(
      data: AppTheme.lightTheme,
      child: Opacity(
        opacity: 0.94,
        child: child,
      ),
    );
  }
}
