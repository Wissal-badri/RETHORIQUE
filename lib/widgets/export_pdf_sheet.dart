import 'package:flutter/material.dart';
import '../models/lecon.dart';
import '../models/niveau.dart';
import '../services/pdf_export_service.dart';
import '../theme/app_theme.dart';

class ExportPdfSheet {
  /// Feuille d'options PDF pour une leçon individuelle.
  static Future<void> showForLecon(
    BuildContext context, {
    required Lecon lecon,
    required String personalNote,
  }) async {
    final rc = context.rc;
    String mode = 'complet'; // 'cours', 'complet', 'vierge'
    bool includeNotes = personalNote.trim().isNotEmpty;
    bool exporting = false;

    await showModalBottomSheet(
      context: context,
      backgroundColor: rc.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Exporter en PDF (style Parchemin)',
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: rc.primaryText,
                  ),
                ),
                const SizedBox(height: 10),
                _modeTile(
                  rc: rc,
                  selected: mode == 'complet',
                  title: 'Cours + Exercices + Corrigé en fin',
                  subtitle: 'Idéal pour réviser hors-ligne avec les explications.',
                  onTap: () => setModalState(() => mode = 'complet'),
                ),
                _modeTile(
                  rc: rc,
                  selected: mode == 'cours',
                  title: 'Cours seul (sans exercices)',
                  subtitle: 'Fiche de cours épurée à relire ou imprimer.',
                  onTap: () => setModalState(() => mode = 'cours'),
                ),
                _modeTile(
                  rc: rc,
                  selected: mode == 'vierge',
                  title: 'Fiche d’exercices vierge (pour la classe)',
                  subtitle: 'Énoncés seuls sans corrigé, prêts à imprimer.',
                  onTap: () => setModalState(() => mode = 'vierge'),
                ),
                if (personalNote.trim().isNotEmpty && mode != 'vierge')
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: rc.gold,
                    value: includeNotes,
                    onChanged: (v) => setModalState(() => includeNotes = v ?? false),
                    title: Text(
                      'Inclure mes notes personnelles',
                      style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14, color: rc.ink),
                    ),
                  ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: exporting
                      ? null
                      : () async {
                          setModalState(() => exporting = true);
                          try {
                            if (mode == 'cours') {
                              await PdfExportService.exportLeconToPdf(
                                lecon,
                                notesPersonnelles: includeNotes ? personalNote : null,
                              );
                            } else if (mode == 'vierge') {
                              await PdfExportService.exportFicheExercicesViergeToPdf(lecon);
                            } else {
                              await PdfExportService.exportLeconCompleteToPdf(
                                lecon,
                                notesPersonnelles: includeNotes ? personalNote : null,
                                includeExercices: true,
                                includeCorrige: true,
                              );
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                          } catch (e) {
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text('Erreur PDF : $e')),
                              );
                            }
                          } finally {
                            if (ctx.mounted) setModalState(() => exporting = false);
                          }
                        },
                  icon: exporting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Icon(Icons.picture_as_pdf_outlined, color: rc.goldLight),
                  label: Text(exporting ? 'Génération du PDF…' : 'GÉNÉRER LE PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: rc.navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Feuille d'export du Cahier complet d'un niveau avec sélection des leçons et barre de progression.
  static Future<void> showForNiveau(BuildContext context, {required Niveau niveau}) async {
    final rc = context.rc;
    final selectedIds = niveau.lecons.map((l) => l.id).toSet();
    bool includeExercices = true;
    bool includeCorrige = true;
    bool exporting = false;
    double progress = 0.0;
    String status = '';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: rc.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.78,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Cahier complet PDF — ${niveau.nom}',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 18.5,
                      fontWeight: FontWeight.bold,
                      color: rc.primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      TextButton(
                        onPressed: exporting
                            ? null
                            : () => setModalState(() {
                                  selectedIds.addAll(niveau.lecons.map((l) => l.id));
                                }),
                        child: Text('Tout cocher (${niveau.lecons.length})', style: TextStyle(color: rc.gold)),
                      ),
                      TextButton(
                        onPressed: exporting
                            ? null
                            : () => setModalState(() => selectedIds.clear()),
                        child: Text('Tout décocher', style: TextStyle(color: rc.ink)),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: rc.gold,
                    value: includeExercices,
                    onChanged: exporting ? null : (v) => setModalState(() => includeExercices = v),
                    title: Text('Inclure les exercices', style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink)),
                  ),
                  if (includeExercices)
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: rc.gold,
                      value: includeCorrige,
                      onChanged: exporting ? null : (v) => setModalState(() => includeCorrige = v),
                      title: Text('Inclure les corrigés', style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink)),
                    ),
                  const Divider(),
                  Expanded(
                    child: ListView.builder(
                      itemCount: niveau.lecons.length,
                      itemBuilder: (c, i) {
                        final l = niveau.lecons[i];
                        final checked = selectedIds.contains(l.id);
                        return CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          activeColor: rc.gold,
                          value: checked,
                          onChanged: exporting
                              ? null
                              : (v) => setModalState(() {
                                    if (v == true) {
                                      selectedIds.add(l.id);
                                    } else {
                                      selectedIds.remove(l.id);
                                    }
                                  }),
                          title: Text(
                            l.titre,
                            style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13.5, color: rc.ink),
                          ),
                        );
                      },
                    ),
                  ),
                  if (exporting) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: progress, color: rc.gold, backgroundColor: rc.border),
                    const SizedBox(height: 4),
                    Text(
                      status,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 12, color: rc.primaryText),
                    ),
                  ],
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: exporting || selectedIds.isEmpty
                        ? null
                        : () async {
                            final chosen = niveau.lecons.where((l) => selectedIds.contains(l.id)).toList();
                            setModalState(() {
                              exporting = true;
                              progress = 0.05;
                              status = 'Préparation du cahier…';
                            });
                            try {
                              await PdfExportService.exportCahierNiveauToPdf(
                                niveau: niveau,
                                selectedLecons: chosen,
                                includeExercices: includeExercices,
                                includeCorrige: includeCorrige,
                                onProgress: (p, s) {
                                  if (ctx.mounted) {
                                    setModalState(() {
                                      progress = p;
                                      status = s;
                                    });
                                  }
                                },
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                            } catch (e) {
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(content: Text('Erreur lors de la génération : $e')),
                                );
                              }
                            } finally {
                              if (ctx.mounted) setModalState(() => exporting = false);
                            }
                          },
                    icon: Icon(Icons.menu_book_outlined, color: rc.goldLight),
                    label: Text('GÉNÉRER LE CAHIER (${selectedIds.length} leçons)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: rc.navy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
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

  static Widget _modeTile({
    required RhetoriqueColors rc,
    required bool selected,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? rc.card : rc.surfaceElevated,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? rc.gold : rc.border, width: selected ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: selected ? rc.gold : rc.border),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.primaryText)),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: rc.ink.withValues(alpha: 0.72))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
