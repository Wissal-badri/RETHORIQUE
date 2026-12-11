import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/erreur_item.dart';
import '../models/lecon.dart';
import '../services/data_service.dart';
import '../services/error_notebook_service.dart';
import '../theme/app_theme.dart';
import 'exercice_screen.dart';
import 'lecon_screen.dart';

class CarnetErreursScreen extends StatefulWidget {
  const CarnetErreursScreen({super.key});

  @override
  State<CarnetErreursScreen> createState() => _CarnetErreursScreenState();
}

class _CarnetErreursScreenState extends State<CarnetErreursScreen> {
  String _selectedNiveau = 'all';
  String _selectedCompetence = 'all';

  static const _niveauxFilters = [
    ('all', 'Tous'),
    ('1ac', '1ère AC'),
    ('2ac', '2ème AC'),
    ('3ac', '3ème AC'),
    ('tc', 'Tronc Commun'),
    ('1bac', '1ère Bac'),
    ('2bac', '2ème Bac'),
  ];

  Future<void> _ouvrirLecon(BuildContext context, ErreurItem item) async {
    final ds = Provider.of<DataService>(context, listen: false);
    final niveaux = await ds.getTousNiveaux();
    for (final n in niveaux) {
      for (final l in n.lecons) {
        if (l.id == item.leconId) {
          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => LeconScreen(lecon: l)),
            );
          }
          return;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final notebook = Provider.of<ErrorNotebookService>(context);
    final filtered = notebook.filter(
      niveauCode: _selectedNiveau,
      competence: _selectedCompetence,
    );

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Carnet d’erreurs'),
      ),
      body: Column(
        children: [
          // Filtres niveau + compétence
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: rc.background,
              border: Border(bottom: BorderSide(color: rc.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _niveauxFilters.map((f) {
                      final sel = _selectedNiveau == f.$1;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(f.$2),
                          selected: sel,
                          onSelected: (_) => setState(() => _selectedNiveau = f.$1),
                          selectedColor: rc.buttonBg,
                          backgroundColor: rc.card,
                          labelStyle: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 12.5,
                            fontWeight: sel ? FontWeight.bold : FontWeight.w500,
                            color: sel ? Colors.white : rc.primaryText,
                          ),
                          side: BorderSide(color: sel ? rc.gold : rc.border),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ('all', 'Toutes compétences'),
                      ...Competences.all.map((c) => (c, Competences.libelle(c))),
                    ].map((f) {
                      final sel = _selectedCompetence == f.$1;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(f.$2),
                          selected: sel,
                          onSelected: (_) => setState(() => _selectedCompetence = f.$1),
                          selectedColor: rc.gold,
                          backgroundColor: rc.surfaceElevated,
                          labelStyle: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 12,
                            fontWeight: sel ? FontWeight.bold : FontWeight.w500,
                            color: sel ? Colors.white : rc.ink,
                          ),
                          side: BorderSide(color: sel ? rc.gold : rc.border),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified_outlined, size: 48, color: rc.success),
                          const SizedBox(height: 12),
                          Text(
                            notebook.count == 0
                                ? 'Votre carnet d’erreurs est vide !\nChaque question ratée y sera ajoutée automatiquement et en sortira après 2 réussites consécutives.'
                                : 'Aucune erreur pour ces filtres.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 15,
                              fontStyle: FontStyle.italic,
                              color: rc.ink.withValues(alpha: 0.75),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) => _buildErrorCard(context, filtered[idx], rc),
                  ),
          ),

          if (filtered.isNotEmpty)
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                decoration: BoxDecoration(
                  color: rc.card,
                  border: Border(top: BorderSide(color: rc.border)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final revLecon = notebook.buildRevisionLecon(filtered);
                      if (revLecon != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExerciceScreen(
                              lecon: revLecon,
                              exerciceIndex: 0,
                            ),
                          ),
                        );
                      }
                    },
                    icon: Icon(Icons.play_arrow_rounded, color: rc.goldLight),
                    label: Text('RÉVISER MES ERREURS (${filtered.length})'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context, ErreurItem item, RhetoriqueColors rc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: rc.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rc.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              _badge(item.niveauLibelle, rc.buttonBg, Colors.white),
              _badge(Competences.libelle(item.competence), rc.gold.withValues(alpha: 0.2), rc.primaryText),
              _badge(
                '${item.consecutiveSuccesses}/2 réussites',
                rc.success.withValues(alpha: 0.16),
                rc.success,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.question.enonce,
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: rc.primaryText,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ta réponse : ${item.reponseEleve}',
            style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13.5, color: rc.error),
          ),
          const SizedBox(height: 3),
          Text(
            'Bonne réponse : ${item.bonneReponse}',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: rc.success,
            ),
          ),
          if (item.explication.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.explication,
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: rc.ink.withValues(alpha: 0.85),
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _ouvrirLecon(context, item),
              icon: Icon(Icons.menu_book_outlined, size: 16, color: rc.gold),
              label: Text(
                'Revoir la leçon',
                style: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: rc.gold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 11, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }
}
