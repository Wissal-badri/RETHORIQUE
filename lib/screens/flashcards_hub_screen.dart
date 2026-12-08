import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lecon.dart';
import '../models/niveau.dart';
import '../services/data_service.dart';
import '../services/flashcard_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ornament_divider.dart';
import 'flashcards_session_screen.dart';

class FlashcardsHubScreen extends StatefulWidget {
  final String? initialNiveauCode;

  const FlashcardsHubScreen({super.key, this.initialNiveauCode});

  @override
  State<FlashcardsHubScreen> createState() => _FlashcardsHubScreenState();
}

class _FlashcardsHubScreenState extends State<FlashcardsHubScreen> {
  List<Niveau> _niveaux = [];
  bool _loading = true;
  late String _selectedNiveau;
  String _selectedCompetence = 'all';

  @override
  void initState() {
    super.initState();
    _selectedNiveau = widget.initialNiveauCode ?? 'all';
    _load();
  }

  Future<void> _load() async {
    final data = Provider.of<DataService>(context, listen: false);
    final fc = Provider.of<FlashcardService>(context, listen: false);
    final list = await data.getTousNiveaux();
    fc.buildDeck(list);
    if (mounted) {
      setState(() {
        _niveaux = list;
        _loading = false;
      });
    }
  }

  void _startSession(FlashcardService fc) {
    final due = fc.getDueCards(
      niveauCode: _selectedNiveau,
      competence: _selectedCompetence,
    );
    if (due.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucune carte à revoir aujourd’hui pour ce filtre !')),
      );
      return;
    }

    // Limiter chaque session à 15 cartes pour rester fluide et agréable
    final batch = due.take(15).toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FlashcardsSessionScreen(cards: batch),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final fc = Provider.of<FlashcardService>(context);

    final dueCount = fc.countDue(
      niveauCode: _selectedNiveau,
      competence: _selectedCompetence,
    );
    final boxes = fc.boxDistribution(niveauCode: _selectedNiveau);
    final totalInFilter = boxes.values.fold<int>(0, (a, b) => a + b);

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Cartes mémoire (Leitner)'),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: rc.gold))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Carte principale "À revoir aujourd'hui"
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: rc.navy,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: rc.gold, width: 1.4),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '$dueCount',
                              style: TextStyle(
                                fontFamily: AppTheme.fontTinos,
                                fontSize: 44,
                                fontWeight: FontWeight.bold,
                                color: rc.goldLight,
                              ),
                            ),
                            Text(
                              'carte${dueCount > 1 ? 's' : ''} à revoir aujourd’hui',
                              style: const TextStyle(
                                fontFamily: AppTheme.fontTinos,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Méthode de répétition espacée à 5 boîtes (1j · 2j · 4j · 8j · 16j)',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTheme.fontTinos,
                                fontSize: 12.5,
                                fontStyle: FontStyle.italic,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: dueCount > 0 ? () => _startSession(fc) : null,
                                icon: const Icon(Icons.style_outlined),
                                label: Text(
                                  dueCount > 0
                                      ? 'LANCER UNE SESSION (${dueCount > 15 ? 15 : dueCount} cartes)'
                                      : 'TOUT EST À JOUR AUJOURD’HUI',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: rc.gold,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Filtre par niveau
                      Text(
                        'FILTRER PAR NIVEAU',
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: rc.gold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildChip(rc, 'all', 'Tous les niveaux', _selectedNiveau == 'all', (k) => setState(() => _selectedNiveau = k)),
                            ..._niveaux.map((n) {
                              final c = fc.countDue(niveauCode: n.code, competence: _selectedCompetence);
                              return _buildChip(
                                rc,
                                n.code,
                                '${n.code.toUpperCase()} ($c)',
                                _selectedNiveau == n.code,
                                (k) => setState(() => _selectedNiveau = k),
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Filtre par compétence
                      Text(
                        'FILTRER PAR COMPÉTENCE',
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: rc.gold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildChip(rc, 'all', 'Toutes', _selectedCompetence == 'all', (k) => setState(() => _selectedCompetence = k)),
                            ...Competences.all.map((comp) {
                              return _buildChip(
                                rc,
                                comp,
                                Competences.libelle(comp),
                                _selectedCompetence == comp,
                                (k) => setState(() => _selectedCompetence = k),
                              );
                            }),
                          ],
                        ),
                      ),

                      const OrnamentDivider(symbol: '✦', width: 160),

                      // Répartition dans les 5 boîtes de Leitner
                      Text(
                        'MES 5 BOÎTES DE LEITNER ($totalInFilter cartes)',
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: rc.gold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: List.generate(5, (i) {
                          final boxNum = i + 1;
                          final count = boxes[boxNum] ?? 0;
                          final days = FlashcardService.leitnerIntervalsDays[i];
                          return Expanded(
                            child: Container(
                              margin: EdgeInsets.only(right: i < 4 ? 6 : 0),
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                              decoration: BoxDecoration(
                                color: rc.card,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: boxNum == 5 ? rc.gold : rc.border),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Boîte $boxNum',
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontTinos,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: rc.primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$count',
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontTinos,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: rc.gold,
                                    ),
                                  ),
                                  Text(
                                    'J+$days',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: rc.ink.withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildChip(
    RhetoriqueColors rc,
    String key,
    String label,
    bool selected,
    ValueChanged<String> onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(key),
        selectedColor: rc.navy,
        backgroundColor: rc.card,
        labelStyle: TextStyle(
          fontFamily: AppTheme.fontTinos,
          fontSize: 13,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          color: selected ? Colors.white : rc.primaryText,
        ),
        side: BorderSide(color: selected ? rc.gold : rc.border),
      ),
    );
  }
}
