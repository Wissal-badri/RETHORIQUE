import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ornament_divider.dart';

class OnboardingLevelScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const OnboardingLevelScreen({super.key, required this.onFinished});

  @override
  State<OnboardingLevelScreen> createState() => _OnboardingLevelScreenState();
}

class _OnboardingLevelScreenState extends State<OnboardingLevelScreen> {
  String? _selected;
  final TextEditingController _nomCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final storage = Provider.of<StorageService>(context, listen: false);
    _nomCtrl.text = storage.userName ?? '';
    _selected = storage.preferredLevelCode;
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    super.dispose();
  }

  bool get _nomValide => _nomCtrl.text.trim().length >= 2;

  static const _niveaux = [
    ('1ac', '1ère Année Collège', 'Récit, conte, bases de grammaire et conjugaison'),
    ('2ac', '2ème Année Collège', 'Presse, théâtre, voix passive et discours rapporté'),
    ('3ac', '3ème Année Collège', 'Préparation complète à l’Examen Régional 3AC'),
    ('tc', 'Tronc Commun', 'Nouvelle réaliste & fantastique, Molière, poésie'),
    ('1bac', '1ère Année Baccalauréat', 'Les 3 œuvres intégrales & Examen Régional 1ère Bac'),
    ('2bac', '2ème Année Baccalauréat', 'Candide, Le Père Goriot, Il était une fois un vieux couple heureux & Examen National'),
  ];

  Future<void> _valider(String? code) async {
    final storage = Provider.of<StorageService>(context, listen: false);
    await storage.setUserName(_nomCtrl.text);
    await storage.setPreferredLevel(code, markOnboardingDone: true);
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;

    return Scaffold(
      backgroundColor: rc.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Rhétorique',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTheme.fontPinyon,
                      fontSize: 58,
                      fontWeight: FontWeight.bold,
                      color: rc.primaryText,
                    ),
                  ),
                  Text(
                    '« L’art de Molière »',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 17,
                      fontStyle: FontStyle.italic,
                      color: rc.gold,
                    ),
                  ),
                  const OrnamentDivider(symbol: '❦', width: 180),
                  Text(
                    'Bienvenue ! Comment vous appelez-vous ?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: rc.primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Votre nom apparaîtra sur vos exercices, examens blancs et bilans exportés en PDF.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 14,
                      color: rc.ink.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('champ_nom_eleve'),
                    controller: _nomCtrl,
                    onChanged: (_) => setState(() {}),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 17, color: rc.ink),
                    decoration: InputDecoration(
                      hintText: 'Prénom et nom',
                      hintStyle: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink.withValues(alpha: 0.5)),
                      prefixIcon: Icon(Icons.person_outline_rounded, color: rc.gold),
                      filled: true,
                      fillColor: rc.surfaceElevated,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: rc.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: rc.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: rc.gold, width: 1.6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Quelle est votre classe ?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: rc.primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Votre niveau sera mis en avant sur l’accueil. Tous les autres niveaux resteront librement accessibles.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 14,
                      color: rc.ink.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ..._niveaux.map((n) {
                    final sel = _selected == n.$1;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: sel ? rc.card : rc.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => setState(() => _selected = n.$1),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: sel ? rc.gold : rc.border,
                                width: sel ? 1.8 : 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  sel ? Icons.check_circle : Icons.radio_button_unchecked,
                                  color: sel ? rc.gold : rc.border,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        n.$2,
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontTinos,
                                          fontSize: 16.5,
                                          fontWeight: FontWeight.bold,
                                          color: rc.primaryText,
                                        ),
                                      ),
                                      Text(
                                        n.$3,
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontTinos,
                                          fontSize: 12.5,
                                          color: rc.ink.withValues(alpha: 0.75),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: _selected != null && _nomValide ? () => _valider(_selected) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: rc.navy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text(
                      'COMMENCER AVEC CE NIVEAU',
                      style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _nomValide ? () => _valider(null) : null,
                    child: Text(
                      'Passer et voir tous les niveaux',
                      style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.gold, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
