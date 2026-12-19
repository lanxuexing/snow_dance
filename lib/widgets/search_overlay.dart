import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:snow_dance/core/article_provider.dart';
import 'package:snow_dance/core/theme/app_theme.dart';
import 'package:snow_dance/models/article.dart';

class SearchOverlay extends StatefulWidget {
  const SearchOverlay({super.key});

  @override
  State<SearchOverlay> createState() => _SearchOverlayState();
}

class _SearchOverlayState extends State<SearchOverlay> {
  final TextEditingController _controller = TextEditingController();
  List<Article> _results = [];
  int _focusedIndex = 0;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<ArticleProvider>(context, listen: false);
    unawaited(provider.ensureAllArticlesLoaded().then((_) {
      if (mounted && _controller.text.isNotEmpty) {
        _onSearch(_controller.text);
      }
    }));
  }

  void _onSearch(String query) {
    final provider = Provider.of<ArticleProvider>(context, listen: false);
    final articles = provider.articles;

    setState(() {
      if (query.isEmpty) {
        _results = [];
        _focusedIndex = 0;
      } else {
        _results = articles
            .where((a) =>
                a.title.toLowerCase().contains(query.toLowerCase()) ||
                a.excerpt.toLowerCase().contains(query.toLowerCase()) ||
                a.content.toLowerCase().contains(query.toLowerCase()))
            .toList();
        _focusedIndex = 0;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: true,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Focus(
            autofocus: true,
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent) {
                switch (event.logicalKey) {
                  case LogicalKeyboardKey.arrowDown:
                    if (_results.isNotEmpty) {
                      setState(() {
                        _focusedIndex = (_focusedIndex + 1) % _results.length;
                      });
                    }
                    return KeyEventResult.handled;
                  case LogicalKeyboardKey.arrowUp:
                    if (_results.isNotEmpty) {
                      setState(() {
                        _focusedIndex = (_focusedIndex - 1 + _results.length) % _results.length;
                      });
                    }
                    return KeyEventResult.handled;
                  case LogicalKeyboardKey.enter:
                  case LogicalKeyboardKey.numpadEnter:
                    if (_results.isNotEmpty && _focusedIndex >= 0 && _focusedIndex < _results.length) {
                      final article = _results[_focusedIndex];
                      context.go('/${article.categoryPath}/${article.id}');
                      Navigator.pop(context);
                      return KeyEventResult.handled;
                    }
                    break;
                  case LogicalKeyboardKey.escape:
                    Navigator.pop(context);
                    return KeyEventResult.handled;
                }
              }
              return KeyEventResult.ignored;
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: 600,
                    maxHeight: MediaQuery.sizeOf(context).height * 0.8,
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface.withValues(alpha: isDark ? 0.85 : 0.9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark 
                          ? Colors.white.withValues(alpha: 0.1) 
                          : Colors.black.withValues(alpha: 0.08),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.2),
                        blurRadius: 32,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                // Top Search Bar
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    onChanged: _onSearch,
                    decoration: InputDecoration(
                      hintText: 'Search articles...',
                      prefixIcon: const Icon(Icons.search),
                      border: InputBorder.none,
                      suffixIcon: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('ESC', style: TextStyle(fontSize: 10)),
                      ),
                    ),
                    onSubmitted: (value) {
                      if (_results.isNotEmpty && _focusedIndex >= 0 && _focusedIndex < _results.length) {
                        final article = _results[_focusedIndex];
                        context.go('/${article.categoryPath}/${article.id}');
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
                if (Provider.of<ArticleProvider>(context).isLoading)
                  const LinearProgressIndicator(minHeight: 2),
                
                // Results List
                if (_results.isNotEmpty) ...[
                  const Divider(height: 1),
                  Flexible(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final article = _results[index];
                        return _SearchResultItem(
                          article: article,
                          isFocused: index == _focusedIndex,
                          onHover: () {
                            setState(() {
                              _focusedIndex = index;
                            });
                          },
                          onTap: () {
                            context.go('/${article.categoryPath}/${article.id}');
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ] else if (_controller.text.isNotEmpty && !Provider.of<ArticleProvider>(context).isLoading) ...[
                  const Divider(height: 1),
                  const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text('No results found.', style: TextStyle(color: Colors.grey)),
                  ),
                ],
                
                // Keyboard Shortcuts Footer (Matching Algolia design!)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.02) : Colors.black.withValues(alpha: 0.02),
                    border: Border(
                      top: BorderSide(
                        color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
                      ),
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MediaQuery.sizeOf(context).width >= 600 
                        ? MainAxisAlignment.start 
                        : MainAxisAlignment.center,
                    children: [
                      if (MediaQuery.sizeOf(context).width >= 600) ...[
                        _buildKeyHint(context, 'Enter', 'to select', icon: Icons.keyboard_return_rounded),
                        const SizedBox(width: 16),
                        _buildKeyHint(context, '↓↑', 'to navigate'),
                        const SizedBox(width: 16),
                        _buildKeyHint(context, 'esc', 'to close'),
                        const Spacer(),
                      ],
                      Text(
                        'Search by SnowDance',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.withValues(alpha: 0.6),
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
  ),
),
);
}

  Widget _buildKeyHint(BuildContext context, String key, String label, {IconData? icon}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1),
            ),
          ),
          child: icon != null
              ? Icon(icon, size: 12, color: isDark ? Colors.white70 : Colors.black87)
              : Text(
                  key,
                  style: const TextStyle(
                    fontSize: 10,
                    fontFamily: 'monospace',
                    fontFamilyFallback: AppTheme.fontFallbacks,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ],
    );
  }
}

class _SearchResultItem extends StatefulWidget {
  final Article article;
  final bool isFocused;
  final VoidCallback onTap;
  final VoidCallback onHover;

  const _SearchResultItem({
    required this.article,
    required this.isFocused,
    required this.onTap,
    required this.onHover,
  });

  @override
  State<_SearchResultItem> createState() => _SearchResultItemState();
}

class _SearchResultItemState extends State<_SearchResultItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    final bool showHighlight = widget.isFocused || _isHovered;

    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        widget.onHover();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
      },
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: showHighlight
                ? (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.04))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: showHighlight
                  ? primaryColor.withValues(alpha: 0.3)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: showHighlight 
                      ? primaryColor.withValues(alpha: 0.15) 
                      : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.article_outlined,
                  size: 20,
                  color: showHighlight ? primaryColor : Colors.grey,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.article.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: showHighlight 
                            ? primaryColor 
                            : (isDark ? Colors.white.withValues(alpha: 0.9) : Colors.black.withValues(alpha: 0.8)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.article.excerpt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white.withValues(alpha: 0.5) : Colors.black.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  widget.article.category,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showSearchOverlay(BuildContext context) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Search',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, anim1, anim2) => const SearchOverlay(),
    transitionBuilder: (context, anim1, anim2, child) {
      final curve = CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curve,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.95, end: 1.0).animate(curve),
          child: child,
        ),
      );
    },
  );
}
