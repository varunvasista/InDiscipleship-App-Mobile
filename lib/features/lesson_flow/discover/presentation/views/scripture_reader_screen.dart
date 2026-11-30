import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/models/lesson_model.dart';

// Removed unused _dummyScripture and VerseData

class ScriptureReaderScreen extends StatefulWidget {
  const ScriptureReaderScreen({super.key, this.lesson});

  final LessonModel? lesson;
  

  @override
  State<ScriptureReaderScreen> createState() => _ScriptureReaderScreenState();
}

class _ScriptureReaderScreenState extends State<ScriptureReaderScreen> {
  // Local state for font size control
  double _baseFontSize = 18.0;
double _pinchStartFontSize = 18.0;

  void _increaseFontSize() {
    setState(() {
      if (_baseFontSize < 32.0) _baseFontSize += 2.0;
    });
  }

  void _decreaseFontSize() {
    setState(() {
      if (_baseFontSize > 12.0) _baseFontSize -= 2.0;
    });
  }
void _toggleFontSize() {
    setState(() {
      if (_baseFontSize <= 18.0) {
        _baseFontSize = (_baseFontSize + 2.0).clamp(12.0, 32.0);
      } else {
        _baseFontSize = (_baseFontSize - 2.0).clamp(12.0, 32.0);
      }
    });
  }
  void _onScaleStart(ScaleStartDetails details) {
    _pinchStartFontSize = _baseFontSize;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      _baseFontSize = (_pinchStartFontSize * details.scale).clamp(12.0, 32.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = theme.scaffoldBackgroundColor;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        title: Text(
          localization.discover,
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => context.pop(),
        ),
        actions: [
          Container(
            height: 36,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.shadow.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: _decreaseFontSize,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'A-',
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 16,
                  color: theme.colorScheme.shadow.withValues(alpha: 0.1),
                ),
                InkWell(
                  onTap: _increaseFontSize,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'A+',
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 24.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Scripture Header
                    GestureDetector(
                        onDoubleTap: _toggleFontSize,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryGold.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              localization.holyScripture,
                              style: GoogleFonts.manrope(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.7,
                                ),
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.lesson?.bibleVerse.isNotEmpty == true
                                ? widget.lesson!.bibleVerse
                                : localization.scriptureTitle,
                            style: GoogleFonts.merriweather(
                              fontSize: 28,
                              fontWeight: FontWeight.w400,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            width: 40,
                            height: 2,
                            color: AppColors.primaryGold,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),

                   
                    // Scripture Content
                    GestureDetector(
                    behavior: HitTestBehavior.opaque,
                      onDoubleTap: _toggleFontSize,

                      // Two-finger pinch to zoom
                      onScaleStart: _onScaleStart,
                      onScaleUpdate: _onScaleUpdate,
                      child: SizedBox(
                        width: double.infinity,
                        child: widget.lesson?.keyBibleReferences.isNotEmpty ==
                                true
                            ? RichText(
                                text: TextSpan(
                                  style: GoogleFonts.merriweather(
                                    fontSize: _baseFontSize,
                                    fontWeight: FontWeight.w400,
                                    color: theme.colorScheme.onSurface,
                                    height: 1.8,
                                  ),
                                  children: widget.lesson!.keyBibleReferences
                                      .map(
                                        (reference) => TextSpan(
                                          text: '$reference\n\n',
                                        ),
                                      )
                                      .toList(),
                                ),
                              )
                            : widget.lesson == null
                                ? RichText(
                                    text: TextSpan(
                                      style: GoogleFonts.merriweather(
                                        fontSize: _baseFontSize,
                                        fontWeight: FontWeight.w400,
                                        color: theme.colorScheme.onSurface,
                                        height: 1.8,
                                      ),
                                      children: _buildVerses(localization),
                                    ),
                                  )
                                : Text(
                                    widget.lesson!.bibleVerse,
                                    style: GoogleFonts.merriweather(
                                      fontSize: _baseFontSize,
                                      fontWeight: FontWeight.w400,
                                      color: theme.colorScheme.onSurface,
                                      height: 1.8,
                                    ),
                                  ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Done Button
            _buildBottomAction(context, localization, isDark, backgroundColor),
          ],
        ),
      ),
    );
  }

  List<InlineSpan> _buildVerses(AppLocalizations localization) {
    return [
      TextSpan(
        text:
            'As Jesus was walking beside the Sea of Galilee, he saw two brothers, Simon called Peter and his brother Andrew.\n\n',
        style: GoogleFonts.merriweather(fontStyle: FontStyle.italic),
      ),
      _verseNumber('18'),
      const TextSpan(
        text:
            ' They were casting a net into the lake, for they were fishermen. ',
      ),
      _verseNumber('19'),
      const TextSpan(
        text:
            ' “Come, follow me,” Jesus said, “and I will send you out to fish for people.”\n\n',
      ),
      _verseNumber('20'),
      const TextSpan(
        text: ' At once they left their nets and followed him.\n\n',
      ),
      _verseNumber('21'),
      const TextSpan(
        text:
            ' Going on from there, he saw two other brothers, James son of Zebedee and his brother John. They were in a boat with their father Zebedee, preparing their nets.\n\n',
      ),
      _verseNumber('22'),
      const TextSpan(
        text:
            ' Jesus called them, and immediately they left the boat and their father and followed him.',
      ),
    ];
  }

  TextSpan _verseNumber(String number) {
    return TextSpan(
      text: '$number ',
      style: GoogleFonts.manrope(
        fontSize: _baseFontSize * 0.6,
        fontWeight: FontWeight.w800,
        color: AppColors.primaryGold,
      ),
    );
  }

  Widget _buildBottomAction(
    BuildContext context,
    AppLocalizations localization,
    bool isDark,
    Color backgroundColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(color: backgroundColor),
      child: ElevatedButton(
        onPressed: () => context.pop(),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGold,
          foregroundColor: AppColors.darkText,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28), // Pill shape
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check, size: 20),
            const SizedBox(width: 8),
            Text(
              localization.done.toUpperCase(),
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
