import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/backup_service.dart';
import '../services/error_notebook_service.dart';
import '../services/exam_generator_service.dart';
import '../services/flashcard_service.dart';
import '../services/gamification_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ornament_divider.dart';
import '../widgets/theme_picker_sheet.dart';
import 'guide_screen.dart';

class AProposScreen extends StatelessWidget {
  const AProposScreen({super.key});

  void _exporterSauvegarde(BuildContext context) {
    final rc = context.rc;
    final storage = Provider.of<StorageService>(context, listen: false);
    final jsonStr = BackupService.exportBackupJson(storage);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: rc.background,
        title: Text(
          'Exporter ma progression',
          style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.primaryText),
        ),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Copiez cette sauvegarde JSON et conservez-la (dans vos notes ou un fichier) pour la restaurer sur un autre appareil.',
                style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13.5, color: rc.ink),
              ),
              const SizedBox(height: 10),
              Container(
                height: 140,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: rc.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: rc.border),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    jsonStr,
                    style: TextStyle(fontSize: 11, fontFamily: 'monospace', color: rc.ink),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Fermer', style: TextStyle(color: rc.primaryText)),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: jsonStr));
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Sauvegarde copiée dans le presse-papiers !'),
                    backgroundColor: rc.navy,
                  ),
                );
              }
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Copier le JSON'),
            style: ElevatedButton.styleFrom(backgroundColor: rc.navy, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  void _importerSauvegarde(BuildContext context) {
    final rc = context.rc;
    final ctrl = TextEditingController();
    BackupPreview? preview;
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          backgroundColor: rc.background,
          title: Text(
            'Restaurer une sauvegarde',
            style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.primaryText),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Collez votre sauvegarde JSON Rhétorique pour afficher un aperçu avant restauration :',
                  style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13.5, color: rc.ink),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: ctrl,
                  maxLines: 5,
                  style: TextStyle(fontSize: 11.5, fontFamily: 'monospace', color: rc.ink),
                  decoration: InputDecoration(
                    hintText: '{ "app": "Rhétorique", ... }',
                    filled: true,
                    fillColor: rc.surfaceElevated,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onChanged: (v) {
                    final parsed = BackupService.parseAndPreview(v);
                    setDlgState(() {
                      preview = parsed;
                      errorMsg = v.trim().isEmpty
                          ? null
                          : (parsed == null ? 'Format de sauvegarde Rhétorique invalide.' : null);
                    });
                  },
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 6),
                  Text(errorMsg!, style: TextStyle(fontSize: 12, color: rc.error, fontWeight: FontWeight.bold)),
                ],
                if (preview != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: rc.card,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: rc.gold),
                    ),
                    child: Text(
                      'Aperçu valide (v${preview!.version}) :\n'
                      '• ${preview!.nbScores} scores d’exercices\n'
                      '• ${preview!.nbFavoris} favoris • ${preview!.nbNotes} notes\n'
                      '• ${preview!.nbErreurs} erreurs • ${preview!.nbExamens} examens blancs\n\n'
                      'Attention : la restauration remplacera les données actuelles.',
                      style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 12.5, color: rc.ink),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Annuler', style: TextStyle(color: rc.primaryText)),
            ),
            ElevatedButton(
              onPressed: preview == null
                  ? null
                  : () async {
                      final storage = Provider.of<StorageService>(context, listen: false);
                      await BackupService.applyRestore(storage, preview!);
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Progression restaurée avec succès !'),
                            backgroundColor: rc.navy,
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(backgroundColor: rc.navy, foregroundColor: Colors.white),
              child: const Text('Confirmer la restauration'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmerReinitialisation(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: AppColors.navy.withValues(alpha: 0.55),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Bandeau supérieur bordeaux subtil
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 22, bottom: 16, left: 20, right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.card.withValues(alpha: 0.75),
                      border: Border(
                        bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.8), width: 1),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.10),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.35),
                              width: 1.4,
                            ),
                          ),
                          child: const Icon(
                            Icons.restart_alt_rounded,
                            color: AppColors.error,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Réinitialiser la progression ?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.navy,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Corps du message
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Vous êtes sur le point d’effacer l’ensemble de vos scores, bilans et leçons validées. Cette action est définitive et ne pourra pas être annulée.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 15,
                            color: AppColors.ink,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(ctx),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.navy,
                                  side: const BorderSide(color: AppColors.border, width: 1.4),
                                  backgroundColor: AppColors.surfaceElevated,
                                  padding: const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Annuler',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontTinos,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  final storage = Provider.of<StorageService>(context, listen: false);
                                  final notebook = Provider.of<ErrorNotebookService>(context, listen: false);
                                  final exams = Provider.of<ExamGeneratorService>(context, listen: false);
                                  final flashcards = Provider.of<FlashcardService>(context, listen: false);
                                  final gamif = Provider.of<GamificationService>(context, listen: false);
                                  await storage.resetAllProgress();
                                  await notebook.clearAll();
                                  await exams.clearHistory();
                                  await flashcards.clearAll();
                                  await gamif.clearAll();
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Progression réinitialisée avec succès.'),
                                        backgroundColor: AppColors.navy,
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(
                                      color: AppColors.error.withValues(alpha: 0.9),
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: const Text(
                                  'Réinitialiser',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontTinos,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  void _ouvrirConnexionProfesseur(BuildContext context) {
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      barrierColor: AppColors.navy.withValues(alpha: 0.55),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.gold, width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 22, bottom: 16, left: 20, right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      border: Border(
                        bottom: BorderSide(color: AppColors.gold.withValues(alpha: 0.7), width: 1.5),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.goldLight, width: 1.3),
                          ),
                          child: const Icon(Icons.school_outlined, color: AppColors.goldLight, size: 26),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Mode Professeur',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Accès réservé à l’enseignant. Ce module sera raccordé lors de l’étape back-end (Supabase Auth & IA).',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 15,
                            color: AppColors.ink,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.navy,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(color: AppColors.gold, width: 1),
                              ),
                            ),
                            child: const Text(
                              'Compris',
                              style: TextStyle(
                                fontFamily: AppTheme.fontTinos,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final storage = Provider.of<StorageService>(context);

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('À propos'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Appui long secret sur le titre calligraphique pour le mode professeur
            GestureDetector(
              onLongPress: () => _ouvrirConnexionProfesseur(context),
              child: Column(
                children: [
                  Text(
                    'Rhétorique',
                    style: TextStyle(
                      fontFamily: AppTheme.fontPinyon,
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: rc.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '« L’art de Molière »',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 18,
                      fontStyle: FontStyle.italic,
                      color: rc.gold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Version 2.0 — Édition Classique',
                    style: TextStyle(fontSize: 12, color: rc.ink, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            const OrnamentDivider(symbol: '❦', width: 200),

            // Nom de l'élève (affiché dans les PDF)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: rc.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: rc.border),
              ),
              child: ListTile(
                leading: Icon(Icons.person_outline_rounded, color: rc.gold),
                title: Text(
                  'Mon nom',
                  style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 15, fontWeight: FontWeight.bold, color: rc.primaryText),
                ),
                subtitle: Text(
                  storage.userName ?? 'Non renseigné',
                  style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 12.5, color: rc.ink.withValues(alpha: 0.78)),
                ),
                trailing: Icon(Icons.edit_outlined, color: rc.gold, size: 20),
                onTap: () async {
                  final ctrl = TextEditingController(text: storage.userName ?? '');
                  final nouveau = await showDialog<String>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Mon nom'),
                      content: TextField(
                        controller: ctrl,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(hintText: 'Prénom et nom'),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
                        TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('Enregistrer')),
                      ],
                    ),
                  );
                  if (nouveau != null && nouveau.trim().isNotEmpty) {
                    await storage.setUserName(nouveau);
                  }
                },
              ),
            ),

            // Sélecteur de niveau principal (Phase 5)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: rc.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: rc.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.school_outlined, color: rc.gold, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mon niveau principal',
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: rc.primaryText,
                          ),
                        ),
                        Text(
                          storage.preferredLevelCode == null
                              ? 'Tous les niveaux'
                              : storage.preferredLevelCode!.toUpperCase(),
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 12.5,
                            color: rc.ink.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                  DropdownButton<String?>(
                    value: storage.preferredLevelCode,
                    dropdownColor: rc.surfaceElevated,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Tous')),
                      DropdownMenuItem(value: '1ac', child: Text('1AC')),
                      DropdownMenuItem(value: '2ac', child: Text('2AC')),
                      DropdownMenuItem(value: '3ac', child: Text('3AC')),
                      DropdownMenuItem(value: 'tc', child: Text('Tronc Commun')),
                      DropdownMenuItem(value: '1bac', child: Text('1ère Bac')),
                      DropdownMenuItem(value: '2bac', child: Text('2ème Bac')),
                    ],
                    onChanged: (val) => storage.setPreferredLevel(val),
                  ),
                ],
              ),
            ),

            // Sélecteur de thème de lecture
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: rc.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: rc.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.palette_outlined, color: rc.gold, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Thème de lecture',
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: rc.primaryText,
                          ),
                        ),
                        Text(
                          'Actuel : ${storage.readingTheme.label}',
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 12.5,
                            color: rc.ink.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => ThemePickerSheet.show(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: rc.primaryText,
                      side: BorderSide(color: rc.gold),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                    child: const Text('Changer'),
                  ),
                ],
              ),
            ),

            // Origine du mot
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: rc.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: rc.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'L’ORIGINE DU MOT',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: rc.gold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Le nom vient du grec rhêtorikê : l’art de bien parler, bien écrire et convaincre avec élégance et rigueur.\n\n'
                    'Autrefois, la « classe de rhétorique » couronnait le parcours des humanités classiques. Elle était la dernière et la plus prestigieuse année d’études, celle où l’élève devenait véritablement maître de la langue et de l’éloquence.\n\n'
                    'Cette application s’inscrit dans cette haute tradition d’excellence.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 14.5,
                      color: rc.ink,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Auteur
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: rc.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: rc.gold, width: 1.2),
              ),
              child: Column(
                children: [
                  Icon(Icons.menu_book, color: rc.gold, size: 28),
                  const SizedBox(height: 8),
                  Text(
                    'BADRI Chakib',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: rc.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Professeur de français',
                    style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: rc.gold, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Bouton vers le Guide du Lecteur
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GuideScreen()),
                );
              },
              icon: Icon(Icons.auto_stories_outlined, color: rc.goldLight, size: 20),
              label: const Text('Ouvrir le Guide d’utilisation'),
              style: ElevatedButton.styleFrom(
                backgroundColor: rc.navy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),

            const SizedBox(height: 12),

            // Boutons Sauvegarde & Restauration (Phase 4.3)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _exporterSauvegarde(context),
                    icon: Icon(Icons.upload_file_outlined, color: rc.gold, size: 19),
                    label: Text(
                      'Sauvegarder',
                      style: TextStyle(color: rc.primaryText, fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: rc.gold),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _importerSauvegarde(context),
                    icon: Icon(Icons.download_outlined, color: rc.gold, size: 19),
                    label: Text(
                      'Restaurer',
                      style: TextStyle(color: rc.primaryText, fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: rc.gold),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Bouton de réinitialisation de la progression
            OutlinedButton.icon(
              onPressed: () => _confirmerReinitialisation(context),
              icon: Icon(Icons.delete_sweep_outlined, color: rc.error, size: 20),
              label: Text(
                'Réinitialiser ma progression',
                style: TextStyle(color: rc.error, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: rc.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),

            const SizedBox(height: 32),

            // Pied de page
            Text(
              '© BADRI Chakib — Professeur de français',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 12,
                color: rc.ink,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
