import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/lecon.dart';
import '../services/pdf_export_service.dart';
import '../services/storage_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/export_pdf_sheet.dart';
import '../widgets/lettrine_text.dart';
import '../widgets/ornament_divider.dart';
import '../widgets/rich_text_parser.dart';
import '../widgets/schemas/schema_dispatcher.dart';
import '../widgets/theme_picker_sheet.dart';
import 'exercice_screen.dart';

class LeconScreen extends StatefulWidget {
  final Lecon lecon;
  final int? initialBlockIndex;

  const LeconScreen({
    super.key,
    required this.lecon,
    this.initialBlockIndex,
  });

  @override
  State<LeconScreen> createState() => _LeconScreenState();
}

class _LeconScreenState extends State<LeconScreen> {
  final ScrollController _scrollController = ScrollController();
  late final TextEditingController _noteController;
  final Map<int, GlobalKey> _blockKeys = {};

  bool _isExportingPdf = false;
  double? _savedBookmarkOffset;
  bool _showResumeBanner = false;
  double _lastSavedOffset = 0;
  int? _readingBlockIndex;
  bool _isAudioActive = false;

  @override
  void initState() {
    super.initState();
    final storage = Provider.of<StorageService>(context, listen: false);
    _noteController = TextEditingController(text: storage.getNote(widget.lecon.id));

    for (int i = 0; i < widget.lecon.contenu.length; i++) {
      _blockKeys[i] = GlobalKey();
    }

    // Marquer comme dernière leçon consultée
    WidgetsBinding.instance.addPostFrameCallback((_) {
      storage.setLastLeconId(widget.lecon.id);
      if (widget.initialBlockIndex != null) {
        final key = _blockKeys[widget.initialBlockIndex!];
        final ctx = key?.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            alignment: 0.15,
          );
        }
      } else {
        final saved = storage.getBookmarkOffset(widget.lecon.id);
        if (saved != null && saved > 140 && mounted) {
          setState(() {
            _savedBookmarkOffset = saved;
            _showResumeBanner = true;
          });
        }
      }
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final offset = _scrollController.offset;
    if ((offset - _lastSavedOffset).abs() > 120) {
      _lastSavedOffset = offset;
      final storage = Provider.of<StorageService>(context, listen: false);
      storage.saveBookmarkOffset(widget.lecon.id, offset);
    }
  }

  @override
  void dispose() {
    if (_isAudioActive) {
      Provider.of<TtsService>(context, listen: false).stop();
    }
    if (_scrollController.hasClients) {
      final storage = Provider.of<StorageService>(context, listen: false);
      storage.saveBookmarkOffset(widget.lecon.id, _scrollController.offset);
    }
    _scrollController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String? _textForBloc(BlocContenu bloc) {
    if (bloc is BlocParagraphe) return bloc.texte;
    if (bloc is BlocSousTitre) return bloc.texte;
    if (bloc is BlocExemple) return 'Exemple : ${bloc.texte}';
    if (bloc is BlocRetenir) return 'À retenir : ${bloc.texte}';
    if (bloc is BlocPiege) return 'Piège à éviter : ${bloc.texte}';
    return null;
  }

  Future<void> _toggleAudioReading() async {
    final tts = Provider.of<TtsService>(context, listen: false);
    if (_isAudioActive) {
      await tts.stop();
      if (mounted) {
        setState(() {
          _isAudioActive = false;
          _readingBlockIndex = null;
        });
      }
      return;
    }

    await tts.init();
    if (!tts.isAvailable) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tts.statusMessage ?? 'Synthèse vocale française indisponible sur cet appareil.',
            ),
          ),
        );
      }
      return;
    }

    setState(() => _isAudioActive = true);
    _speakFromBlock(0);
  }

  Future<void> _speakFromBlock(int startIndex) async {
    if (!mounted || !_isAudioActive) return;
    final tts = Provider.of<TtsService>(context, listen: false);
    final blocs = widget.lecon.contenu;

    int idx = startIndex;
    while (idx < blocs.length && _textForBloc(blocs[idx]) == null) {
      idx++;
    }
    if (idx >= blocs.length) {
      if (mounted) {
        setState(() {
          _isAudioActive = false;
          _readingBlockIndex = null;
        });
      }
      return;
    }

    setState(() => _readingBlockIndex = idx);
    final keyCtx = _blockKeys[idx]?.currentContext;
    if (keyCtx != null) {
      Scrollable.ensureVisible(
        keyCtx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
        alignment: 0.25,
      );
    }

    final text = _textForBloc(blocs[idx])!;
    await tts.speak(
      text,
      onComplete: () {
        if (mounted && _isAudioActive) {
          _speakFromBlock(idx + 1);
        }
      },
    );
  }

  Future<void> _exportPdf() async {
    if (_isExportingPdf) return;
    final storage = Provider.of<StorageService>(context, listen: false);
    final noteText = storage.getNote(widget.lecon.id);

    bool includeNotes = false;
    if (noteText.trim().isNotEmpty) {
      final result = await _askIncludeNotes(context);
      if (result == null) return; // Annulé
      includeNotes = result;
    }

    setState(() => _isExportingPdf = true);
    try {
      await PdfExportService.exportLeconToPdf(
        widget.lecon,
        notesPersonnelles: includeNotes ? noteText : null,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Cours exporté en PDF avec succès.'),
            backgroundColor: context.rc.appBarBg,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l’export PDF : $e'),
            backgroundColor: context.rc.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExportingPdf = false);
      }
    }
  }

  Future<bool?> _askIncludeNotes(BuildContext context) {
    bool checked = true;
    final rc = context.rc;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: rc.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: rc.gold, width: 1.2),
          ),
          title: Text(
            'Exporter en PDF',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontWeight: FontWeight.bold,
              color: rc.primaryText,
            ),
          ),
          content: CheckboxListTile(
            value: checked,
            onChanged: (v) => setLocal(() => checked = v ?? true),
            activeColor: rc.gold,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Inclure mes notes personnelles',
              style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 15, color: rc.ink),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Annuler', style: TextStyle(color: rc.ink)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, checked),
              child: const Text('Exporter'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lecon = widget.lecon;
    final rc = context.rc;
    final storage = Provider.of<StorageService>(context);
    final double fontScale = storage.fontScale;
    final bool isFav = storage.isFavorite(lecon.id);
    final Set<int> highlights = storage.getHighlights(lecon.id);

    final baseTextStyle = TextStyle(
      fontFamily: AppTheme.fontTinos,
      fontSize: 16.5 * fontScale,
      color: rc.ink,
      height: 1.6,
    );

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: Text(
          lecon.categorieLibelle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: Icon(
              isFav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isFav ? rc.goldLight : Colors.white,
              size: 21,
            ),
            tooltip: isFav ? 'Retirer des favoris' : 'Épingler dans Mes révisions',
            onPressed: () {
              HapticFeedback.selectionClick();
              storage.toggleFavorite(lecon.id);
            },
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: Icon(
              _isAudioActive ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
              color: _isAudioActive ? Colors.white : rc.goldLight,
              size: 21,
            ),
            tooltip: _isAudioActive ? 'Arrêter la lecture audio' : 'Écouter la leçon',
            onPressed: _toggleAudioReading,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: Icon(Icons.palette_outlined, color: rc.goldLight, size: 21),
            tooltip: 'Thème de lecture',
            onPressed: () => ThemePickerSheet.show(context),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: Icon(Icons.picture_as_pdf_outlined, color: rc.goldLight, size: 21),
            tooltip: 'Options d’export PDF',
            onPressed: () {
              ExportPdfSheet.showForLecon(
                context,
                lecon: lecon,
                personalNote: storage.getNote(lecon.id),
              );
            },
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 34),
            icon: const Text(
              'A−',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Colors.white),
            ),
            tooltip: 'Réduire le texte',
            onPressed: () => storage.decreaseFontSize(),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 34),
            icon: const Text(
              'A+',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
            ),
            tooltip: 'Agrandir le texte',
            onPressed: () => storage.increaseFontSize(),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showResumeBanner && _savedBookmarkOffset != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: rc.card,
                border: Border(bottom: BorderSide(color: rc.gold.withValues(alpha: 0.6))),
              ),
              child: Row(
                children: [
                  Icon(Icons.bookmark_added_outlined, color: rc.gold, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Reprendre là où vous vous êtes arrêté ?',
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: rc.primaryText,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      final target = _savedBookmarkOffset!;
                      setState(() => _showResumeBanner = false);
                      if (_scrollController.hasClients) {
                        _scrollController.animateTo(
                          target.clamp(0.0, _scrollController.position.maxScrollExtent),
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutCubic,
                        );
                      }
                    },
                    child: Text('Reprendre', style: TextStyle(color: rc.gold, fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, size: 17, color: rc.ink),
                    onPressed: () => setState(() => _showResumeBanner = false),
                  ),
                ],
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 24.0),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Badges catégorie, compétence et niveau
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: rc.buttonBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              lecon.categorieLibelle.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: rc.card,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: rc.gold),
                            ),
                            child: Text(
                              lecon.niveau,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: rc.primaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Grand Titre en petites capitales espacées
                      Text(
                        lecon.titre.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 22 * fontScale,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          color: rc.primaryText,
                          height: 1.3,
                        ),
                      ),

                      const OrnamentDivider(symbol: '❦', width: 160),
                      const SizedBox(height: 12),

                      // Blocs de contenu
                      ...lecon.contenu.asMap().entries.map((entry) {
                        final int index = entry.key;
                        final BlocContenu bloc = entry.value;
                        final bool isHighlighted = highlights.contains(index) || _readingBlockIndex == index;

                        Widget child;
                        if (bloc is BlocParagraphe) {
                          final contentWidget = index == 0
                              ? LettrineText(text: bloc.texte, baseStyle: baseTextStyle)
                              : RichTextParser.buildRichText(
                                  bloc.texte,
                                  baseStyle: baseTextStyle,
                                  boldColor: rc.primaryText,
                                );

                          child = GestureDetector(
                            onLongPress: () {
                              HapticFeedback.lightImpact();
                              storage.toggleHighlight(lecon.id, index);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  duration: const Duration(seconds: 1),
                                  content: Text(
                                    isHighlighted
                                        ? 'Surlignage retiré.'
                                        : 'Paragraphe surligné en doré.',
                                  ),
                                  backgroundColor: rc.appBarBg,
                                ),
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(bottom: 16.0),
                              padding: isHighlighted
                                  ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
                                  : EdgeInsets.zero,
                              decoration: isHighlighted
                                  ? BoxDecoration(
                                      color: rc.gold.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border(left: BorderSide(color: rc.gold, width: 3)),
                                    )
                                  : null,
                              child: contentWidget,
                            ),
                          );
                        } else if (bloc is BlocSousTitre) {
                          child = _buildSousTitre(bloc.texte, fontScale, rc);
                        } else if (bloc is BlocExemple) {
                          child = _buildExempleCard(bloc.texte, fontScale, rc);
                        } else if (bloc is BlocRetenir) {
                          child = _buildRetenirCard(bloc.texte, fontScale, rc);
                        } else if (bloc is BlocPiege) {
                          child = _buildPiegeCard(bloc.texte, fontScale, rc);
                        } else if (bloc is BlocTableau) {
                          child = _buildTableau(bloc, fontScale, rc);
                        } else if (bloc is BlocSchema) {
                          child = SchemaDispatcher(schemaId: bloc.id);
                        } else {
                          child = const SizedBox.shrink();
                        }

                        return KeyedSubtree(
                          key: _blockKeys[index],
                          child: child,
                        );
                      }),

                      const SizedBox(height: 12),

                      // Zone « Mes notes personnelles »
                      _buildPersonalNotesBox(storage, rc),

                      const SizedBox(height: 20),
                      const OrnamentDivider(symbol: '✦', width: 180),
                      const SizedBox(height: 16),

                      // Grand bouton élégant « Faire les exercices »
                      if (lecon.exercices.isNotEmpty)
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ExerciceScreen(
                                  lecon: lecon,
                                  exerciceIndex: 0,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: rc.buttonBg,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: rc.gold, width: 1.5),
                            ),
                            elevation: 2,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.mode_edit_outline, color: rc.goldLight, size: 20),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  'FAIRE LES EXERCICES (${lecon.exercices.length})',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontTinos,
                                    fontSize: 16 * fontScale,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.0,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),

                      // Bouton secondaire « Exporter le cours en PDF »
                      OutlinedButton(
                        onPressed: () {
                          ExportPdfSheet.showForLecon(
                            context,
                            lecon: lecon,
                            personalNote: storage.getNote(lecon.id),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: rc.surfaceElevated,
                          side: BorderSide(color: rc.gold, width: 1.2),
                          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.picture_as_pdf_outlined, color: rc.gold, size: 20),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'EXPORTER LE COURS EN PDF',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontTinos,
                                  fontSize: 14.5 * fontScale,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.9,
                                  color: rc.primaryText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalNotesBox(StorageService storage, RhetoriqueColors rc) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: rc.card.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: rc.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.edit_note_rounded, color: rc.gold, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'MES NOTES PERSONNELLES',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                    color: rc.gold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Sauvegarde auto',
                style: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: rc.ink.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            maxLines: 4,
            minLines: 2,
            onChanged: (val) => storage.saveNote(widget.lecon.id, val),
            style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14.5, color: rc.ink, height: 1.45),
            decoration: InputDecoration(
              hintText: 'Écrivez vos remarques, exemples ou points à retenir… (Appui long sur un paragraphe pour le surligner)',
              hintStyle: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: rc.ink.withValues(alpha: 0.45),
              ),
              filled: true,
              fillColor: rc.surfaceElevated,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: rc.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: rc.gold, width: 1.3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExempleCard(String texte, double fontScale, RhetoriqueColors rc) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14.0),
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 14.0, 12.0),
      decoration: BoxDecoration(
        color: rc.card.withValues(alpha: 0.48),
        border: Border(left: BorderSide(color: rc.gold, width: 3.0)),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EXEMPLES & ILLUSTRATIONS',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: rc.gold,
            ),
          ),
          const SizedBox(height: 6),
          RichTextParser.buildRichText(
            texte,
            baseStyle: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 15.5 * fontScale,
              fontStyle: FontStyle.italic,
              color: rc.primaryText,
              height: 1.55,
            ),
            boldColor: rc.primaryText,
          ),
        ],
      ),
    );
  }

  Widget _buildSousTitre(String texte, double fontScale, RhetoriqueColors rc) {
    return Padding(
      padding: const EdgeInsets.only(top: 22.0, bottom: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            texte,
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 18.5 * fontScale,
              fontWeight: FontWeight.bold,
              color: rc.primaryText,
              letterSpacing: 0.3,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: 36,
            height: 2,
            decoration: BoxDecoration(
              color: rc.gold.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetenirCard(String texte, double fontScale, RhetoriqueColors rc) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14.0),
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 14.0, 12.0),
      decoration: BoxDecoration(
        color: rc.primaryText.withValues(alpha: rc.isDark ? 0.08 : 0.04),
        border: Border(left: BorderSide(color: rc.primaryText, width: 3.0)),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'À RETENIR',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: rc.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          RichTextParser.buildRichText(
            texte,
            baseStyle: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 15 * fontScale,
              color: rc.ink,
              height: 1.55,
            ),
            boldColor: rc.primaryText,
          ),
        ],
      ),
    );
  }

  Widget _buildPiegeCard(String texte, double fontScale, RhetoriqueColors rc) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14.0),
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 14.0, 12.0),
      decoration: BoxDecoration(
        color: rc.error.withValues(alpha: rc.isDark ? 0.12 : 0.045),
        border: Border(left: BorderSide(color: rc.error, width: 3.0)),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PIÈGES À ÉVITER',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: rc.error,
            ),
          ),
          const SizedBox(height: 6),
          RichTextParser.buildRichText(
            texte,
            baseStyle: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 15 * fontScale,
              color: rc.ink,
              height: 1.55,
            ),
            boldColor: rc.primaryText,
          ),
        ],
      ),
    );
  }

  Widget _buildTableau(BlocTableau bloc, double fontScale, RhetoriqueColors rc) {
    final int colCount = bloc.entetes.isNotEmpty
        ? bloc.entetes.length
        : (bloc.lignes.isNotEmpty ? bloc.lignes.first.length : 0);

    if (colCount == 0) return const SizedBox.shrink();

    int totalChars = 0;
    int cellCount = 0;
    for (final row in bloc.lignes) {
      for (final cell in row) {
        totalChars += cell.length;
        cellCount++;
      }
    }
    final double avgCellLen = cellCount > 0 ? totalChars / cellCount : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < 540;
        final bool useStackedCards = isNarrow && colCount >= 3 && avgCellLen > 18;

        if (useStackedCards) {
          return _buildTableauFiches(bloc, colCount, fontScale, rc);
        }

        final Map<int, TableColumnWidth> columnWidths = {};
        if (colCount == 2) {
          columnWidths[0] = const FlexColumnWidth(1.05);
          columnWidths[1] = const FlexColumnWidth(1.95);
        } else if (colCount == 3) {
          columnWidths[0] = const FlexColumnWidth(1.0);
          columnWidths[1] = const FlexColumnWidth(1.5);
          columnWidths[2] = const FlexColumnWidth(1.5);
        } else {
          for (int i = 0; i < colCount; i++) {
            columnWidths[i] = const FlexColumnWidth(1.0);
          }
        }

        final double cellPaddingH = colCount >= 5 ? 4.5 : (colCount >= 4 ? 7.0 : 10.0);
        final double cellPaddingV = colCount >= 5 ? 9.0 : 11.0;
        final double headerFontSize = (colCount >= 5 ? 11.0 : (colCount >= 4 ? 11.5 : 12.0)) * fontScale;
        final double bodyFontSize = (colCount >= 5 ? 11.5 : (colCount >= 4 ? 12.5 : 13.8)) * fontScale;

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 16.0),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: rc.primaryText.withValues(alpha: 0.3), width: 1.2),
              bottom: BorderSide(color: rc.primaryText.withValues(alpha: 0.3), width: 1.2),
            ),
          ),
          child: Table(
            columnWidths: columnWidths,
            defaultVerticalAlignment: TableCellVerticalAlignment.top,
            border: TableBorder(
              horizontalInside: BorderSide(color: rc.border.withValues(alpha: 0.5), width: 0.7),
            ),
            children: [
              if (bloc.entetes.isNotEmpty)
                TableRow(
                  decoration: BoxDecoration(
                    color: rc.card.withValues(alpha: 0.55),
                    border: Border(
                      bottom: BorderSide(color: rc.gold.withValues(alpha: 0.7), width: 1.1),
                    ),
                  ),
                  children: bloc.entetes.map((h) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: cellPaddingH, vertical: 10),
                      child: Text(
                        h.toUpperCase(),
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontWeight: FontWeight.bold,
                          color: rc.primaryText,
                          fontSize: headerFontSize,
                          letterSpacing: 0.4,
                          height: 1.25,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ...bloc.lignes.asMap().entries.map((entry) {
                final int rowIndex = entry.key;
                final List<String> row = entry.value;

                return TableRow(
                  decoration: BoxDecoration(
                    color: rowIndex.isOdd ? rc.card.withValues(alpha: 0.25) : Colors.transparent,
                  ),
                  children: List.generate(colCount, (colIdx) {
                    final String cellText = colIdx < row.length ? row[colIdx] : '';
                    final bool isFirstCol = colIdx == 0;

                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: cellPaddingH, vertical: cellPaddingV),
                      child: RichTextParser.buildRichText(
                        cellText,
                        baseStyle: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: bodyFontSize,
                          fontWeight: isFirstCol ? FontWeight.bold : FontWeight.normal,
                          color: isFirstCol ? rc.primaryText : rc.ink,
                          height: 1.42,
                        ),
                        boldColor: rc.primaryText,
                      ),
                    );
                  }),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTableauFiches(
    BlocTableau bloc,
    int colCount,
    double fontScale,
    RhetoriqueColors rc,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: bloc.lignes.map((row) {
          final String titreLigne = row.isNotEmpty ? row[0] : '';

          return Container(
            margin: const EdgeInsets.only(bottom: 10.0),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: rc.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: rc.border.withValues(alpha: 0.8), width: 0.9),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichTextParser.buildRichText(
                  titreLigne,
                  baseStyle: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 15.5 * fontScale,
                    fontWeight: FontWeight.bold,
                    color: rc.primaryText,
                    height: 1.35,
                  ),
                  boldColor: rc.primaryText,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7.0),
                  child: Divider(
                    height: 1,
                    thickness: 0.8,
                    color: rc.gold.withValues(alpha: 0.45),
                  ),
                ),
                ...List.generate(colCount - 1, (idx) {
                  final int colIdx = idx + 1;
                  final String label = colIdx < bloc.entetes.length ? bloc.entetes[colIdx] : '';
                  final String value = colIdx < row.length ? row[colIdx] : '';
                  if (value.trim().isEmpty) return const SizedBox.shrink();

                  return Padding(
                    padding: EdgeInsets.only(bottom: colIdx == colCount - 1 ? 0 : 7.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (label.isNotEmpty)
                          Text(
                            label.toUpperCase(),
                            style: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 10.5 * fontScale,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              color: rc.gold,
                            ),
                          ),
                        const SizedBox(height: 2),
                        RichTextParser.buildRichText(
                          value,
                          baseStyle: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 14.5 * fontScale,
                            color: rc.ink,
                            height: 1.45,
                          ),
                          boldColor: rc.primaryText,
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
