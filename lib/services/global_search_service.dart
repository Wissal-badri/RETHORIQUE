import '../models/lecon.dart';
import '../models/niveau.dart';
import 'correction_engine.dart';

class SearchMatch {
  final Niveau niveau;
  final Lecon lecon;
  final int blockIndex; // -1 si trouvé dans le titre
  final String snippet;
  final String matchSource; // Titre, Cours, Tableau, Exemple, À retenir, Piège, Schéma

  const SearchMatch({
    required this.niveau,
    required this.lecon,
    required this.blockIndex,
    required this.snippet,
    required this.matchSource,
  });
}

class GlobalSearchService {
  static const Map<String, String> _schemaNames = {
    'frise_temps': 'Frise chronologique des temps de l’indicatif',
    'arbre_participe_passe': 'Arbre de décision : Accord du participe passé',
    'carte_classes_mots': 'Les 10 classes grammaticales',
    'schema_phrase_complexe': 'Structure de la phrase complexe',
    'roue_circonstancielles': 'Roue des subordonnées circonstancielles',
    'schema_fonctions': 'Analyse syntaxique des fonctions',
    'cartes_figures_style': 'Cartes des figures de style',
    'discours_direct_indirect': 'Transposition discours direct / indirect',
    'schema_narratif': 'Courbe du schéma narratif (5 étapes)',
    'schema_actanciel': 'Diagramme du schéma actanciel (6 pôles)',
    'schema_une_journal': 'Maquette de la Une d’un journal',
    'schema_theatre': 'Architecture dramatique du théâtre',
    'schema_voix_passive': 'Mécanisme Voix active / Voix passive',
    'schema_argumentation': 'Architecture du texte argumentatif et dissertation',
  };

  /// Recherche sans accents et sans casse dans tous les niveaux (titres, cours, tableaux, schémas).
  static Map<Niveau, List<SearchMatch>> searchAll(
    List<Niveau> niveaux,
    String query,
  ) {
    final qNorm = CorrectionEngine.normaliserSansAccents(query.trim());
    if (qNorm.length < 2) return {};

    final Map<Niveau, List<SearchMatch>> grouped = {};

    for (final niveau in niveaux) {
      final matches = <SearchMatch>[];

      for (final lecon in niveau.lecons) {
        final titreNorm = CorrectionEngine.normaliserSansAccents(lecon.titre);
        final tagsNorm = CorrectionEngine.normaliserSansAccents(lecon.tags.join(' '));
        if (titreNorm.contains(qNorm) || tagsNorm.contains(qNorm)) {
          matches.add(
            SearchMatch(
              niveau: niveau,
              lecon: lecon,
              blockIndex: -1,
              snippet: lecon.titre,
              matchSource: 'Titre',
            ),
          );
          continue;
        }

        // Recherche dans les blocs de contenu
        for (int i = 0; i < lecon.contenu.length; i++) {
          final bloc = lecon.contenu[i];
          String? textToSearch;
          String source = 'Cours';

          if (bloc is BlocParagraphe) {
            textToSearch = bloc.texte;
            source = 'Cours';
          } else if (bloc is BlocSousTitre) {
            textToSearch = bloc.texte;
            source = 'Section';
          } else if (bloc is BlocExemple) {
            textToSearch = bloc.texte;
            source = 'Exemple';
          } else if (bloc is BlocRetenir) {
            textToSearch = bloc.texte;
            source = 'À retenir';
          } else if (bloc is BlocPiege) {
            textToSearch = bloc.texte;
            source = 'Pièges';
          } else if (bloc is BlocTableau) {
            textToSearch = [
              bloc.entetes.join(' — '),
              ...bloc.lignes.map((r) => r.join(' : ')),
            ].join('\n');
            source = 'Tableau';
          } else if (bloc is BlocSchema) {
            textToSearch = _schemaNames[bloc.id] ?? bloc.id;
            source = 'Schéma';
          }

          if (textToSearch != null) {
            final cleanText = textToSearch.replaceAll('**', '').replaceAll('*', '');
            final normText = CorrectionEngine.normaliserSansAccents(cleanText);
            final pos = normText.indexOf(qNorm);
            if (pos != -1) {
              matches.add(
                SearchMatch(
                  niveau: niveau,
                  lecon: lecon,
                  blockIndex: i,
                  snippet: _extractSnippet(cleanText, pos, qNorm.length),
                  matchSource: source,
                ),
              );
              break; // 1 meilleur extrait par leçon
            }
          }
        }
      }

      if (matches.isNotEmpty) {
        grouped[niveau] = matches;
      }
    }

    return grouped;
  }

  static String _extractSnippet(String text, int matchStart, int matchLen) {
    final flat = text.replaceAll('\n', ' ').replaceAll(RegExp(r'\s+'), ' ');
    final start = (matchStart - 45).clamp(0, flat.length);
    final end = (matchStart + matchLen + 75).clamp(0, flat.length);
    final prefix = start > 0 ? '…' : '';
    final suffix = end < flat.length ? '…' : '';
    return '$prefix${flat.substring(start, end).trim()}$suffix';
  }
}
