import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/models.dart';
import '../services/app_controller.dart';

/// Browse, search, hear and favourite every word in the current language.
class LibraryTab extends StatefulWidget {
  const LibraryTab({super.key, required this.app});
  final AppController app;

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  final _search = TextEditingController();
  String _query = '';
  String? _category;
  bool _favoritesOnly = false;
  bool _learnedOnly = false;

  AppController get app => widget.app;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([app, app.progress]),
      builder: (context, _) {
        final language = app.language!;
        final progress = app.progress;
        final learnedKeys = progress.learnedKeys;
        final needle = _query.trim().toLowerCase();

        final words = language.words.where((w) {
          if (_category != null && categoryOf(w).id != _category) return false;
          if (_favoritesOnly && !progress.isFavorite(language, w)) return false;
          if (_learnedOnly && !learnedKeys.contains(language.keyOf(w))) {
            return false;
          }
          if (needle.isEmpty) return true;
          return w.target.toLowerCase().contains(needle) ||
              w.english.toLowerCase().contains(needle) ||
              w.guide.toLowerCase().contains(needle);
        }).toList();

        OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: color),
        );

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Word library',
                          style: TextStyle(
                            color: p.ink,
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -.8,
                          ),
                        ),
                      ),
                      Pill(text: '${language.flag}  ${language.name}'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _search,
                    onChanged: (v) => setState(() => _query = v),
                    style: TextStyle(color: p.ink),
                    decoration: InputDecoration(
                      hintText: 'Search ${language.name} or English',
                      hintStyle: TextStyle(color: p.muted),
                      prefixIcon: Icon(Icons.search_rounded, color: p.muted),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              icon: Icon(Icons.close_rounded, color: p.muted),
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                            ),
                      filled: true,
                      fillColor: p.dark ? p.card : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: border(p.border),
                      enabledBorder: border(p.border),
                      focusedBorder: border(Palette.violet),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _FilterChip(
                    label: 'All',
                    selected:
                        _category == null && !_favoritesOnly && !_learnedOnly,
                    onTap: () => setState(() {
                      _category = null;
                      _favoritesOnly = false;
                      _learnedOnly = false;
                    }),
                  ),
                  _FilterChip(
                    label: '⭐ Favourites',
                    selected: _favoritesOnly,
                    onTap: () =>
                        setState(() => _favoritesOnly = !_favoritesOnly),
                  ),
                  _FilterChip(
                    label: '✅ Learned',
                    selected: _learnedOnly,
                    onTap: () => setState(() => _learnedOnly = !_learnedOnly),
                  ),
                  for (final category in wordCategories)
                    _FilterChip(
                      label: '${category.emoji} ${category.name}',
                      selected: _category == category.id,
                      onTap: () => setState(
                        () => _category = _category == category.id
                            ? null
                            : category.id,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${words.length} ${words.length == 1 ? 'word' : 'words'} · tap a row to hear it',
                  style: TextStyle(color: p.muted, fontSize: 11),
                ),
              ),
            ),
            Expanded(
              child: words.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          _favoritesOnly
                              ? 'No favourites yet — tap the ☆ on any word.'
                              : 'No words match your filters.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: p.muted),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: words.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) =>
                          WordRow(app: app, word: words[index]),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        backgroundColor: p.card,
        selectedColor: Palette.violet.withValues(alpha: .30),
        side: BorderSide(color: selected ? Palette.violet : p.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        labelStyle: TextStyle(
          color: p.ink,
          fontSize: 12,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
    );
  }
}

/// A single vocabulary row: category emoji, word, guide, favourite + audio.
class WordRow extends StatelessWidget {
  const WordRow({super.key, required this.app, required this.word});
  final AppController app;
  final Word word;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final language = app.language!;
    final progress = app.progress;
    final learned = progress.isLearned(language, word);
    final favorite = progress.isFavorite(language, word);
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      radius: 20,
      onTap: () => app.speech.speak(word, language),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accentFor(language.id).withValues(alpha: .16),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              categoryOf(word).emoji,
              style: const TextStyle(fontSize: 19),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        word.target,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (learned) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Palette.success,
                        size: 15,
                      ),
                    ],
                  ],
                ),
                Text(
                  '${word.guide}  ·  ${word.english}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: favorite ? 'Remove favourite' : 'Favourite',
            onPressed: () => progress.toggleFavorite(language, word),
            icon: Icon(
              favorite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: favorite ? Palette.amber : p.muted,
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Listen',
            onPressed: () => app.speech.speak(word, language),
            icon: const Icon(Icons.volume_up_rounded, color: Palette.violet),
          ),
        ],
      ),
    );
  }
}
