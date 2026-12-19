import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:snow_dance/widgets/responsive_layout.dart';
import 'package:snow_dance/widgets/search_overlay.dart';
import 'package:snow_dance/widgets/snowflake_logo.dart';
import 'package:snow_dance/core/config/app_config.dart';
import 'package:snow_dance/core/theme/app_theme.dart';
import 'package:snow_dance/core/theme/theme_provider.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    final topInset = MediaQuery.paddingOf(context).top;
    String currentLocation = '/';
    try {
      currentLocation = GoRouterState.of(context).uri.path;
    } catch (_) {
      // Fallback for tests or contexts without GoRouter
    }

    return RepaintBoundary(
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: EdgeInsets.only(top: topInset),
            height: (isMobile ? 56 : 64) + topInset,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.2),
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              bottom: false,
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 8 : 24,
                  ),
                  child: Row(
                    children: [
                      if (isMobile) ...[
                        IconButton(
                          icon: const Icon(Icons.menu, size: 22),
                          tooltip: 'Menu',
                          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        ),
                        const SizedBox(width: 4),
                      ],
                      // Logo
                      RepaintBoundary(
                        child: InkWell(
                          onTap: () => context.go('/'),
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                            child: Row(
                              children: [
                                SnowflakeLogo(
                                  size: isMobile ? 22 : 26,
                                  gradientColors: Theme.of(context).brightness == Brightness.dark
                                      ? const [Color(0xFF00DC82), Color(0xFF36E4DA), Color(0xFF007A5E)]
                                      : const [Color(0xFF00BD7E), Color(0xFF36E4DA), Color(0xFF009663)],
                                ),
                                const SizedBox(width: 8),
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: Theme.of(context).brightness == Brightness.dark
                                        ? const [Color(0xFF00DC82), Color(0xFF36E4DA)]
                                        : const [Color(0xFF00BD7E), Color(0xFF36E4DA)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(bounds),
                                  child: Text(
                                    'SnowDance',
                                    style: AppTheme.outfit(
                                      fontSize: isMobile ? 18 : 22,
                                      fontWeight: FontWeight.w800,
                                      height: 1.0,
                                      letterSpacing: -0.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Nav Items (Desktop)
                      if (!isMobile) ...[
                        ...AppConfig.navItems.map((item) {
                          final bool isActive = item.route == '/'
                              ? currentLocation == '/'
                              : currentLocation.startsWith(item.route);
                          return _HeaderNavItem(
                            title: item.title,
                            route: item.route,
                            isActive: isActive,
                          );
                        }),
                      ],
                      SizedBox(width: isMobile ? 4 : 20),
                      // Search Button
                      _HeaderSearchButton(isMobile: isMobile),
                      SizedBox(width: isMobile ? 2 : 8),
                      // Theme Mode Selector
                      Consumer<ThemeProvider>(
                        builder: (context, themeProvider, child) {
                          final isDark = Theme.of(context).brightness == Brightness.dark;
                          final primaryColor = Theme.of(context).colorScheme.primary;
                          final themeIcon = switch (themeProvider.themeMode) {
                            ThemeMode.light => Icons.light_mode_outlined,
                            ThemeMode.dark => Icons.dark_mode_outlined,
                            ThemeMode.system => Icons.brightness_6_outlined,
                          };
                          PopupMenuItem<ThemeMode> buildItem(
                            ThemeMode mode,
                            IconData icon,
                            String label,
                          ) {
                            final selected = themeProvider.themeMode == mode;
                            return PopupMenuItem<ThemeMode>(
                              value: mode,
                              child: Row(
                                children: [
                                  Icon(
                                    icon,
                                    size: 18,
                                    color: selected ? primaryColor : null,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      label,
                                      style: AppTheme.outfit(
                                        fontSize: 14,
                                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                                        color: selected ? primaryColor : null,
                                      ),
                                    ),
                                  ),
                                  if (selected)
                                    Icon(Icons.check_rounded, size: 16, color: primaryColor),
                                ],
                              ),
                            );
                          }

                          return PopupMenuButton<ThemeMode>(
                            icon: Icon(themeIcon, size: 20),
                            tooltip: 'Theme',
                            constraints: const BoxConstraints(minWidth: 148),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.1)
                                    : Colors.black.withValues(alpha: 0.08),
                              ),
                            ),
                            elevation: 8,
                            onSelected: themeProvider.setThemeMode,
                            itemBuilder: (context) => [
                              buildItem(ThemeMode.system, Icons.brightness_6_outlined, 'System'),
                              buildItem(ThemeMode.dark, Icons.dark_mode_outlined, 'Dark'),
                              buildItem(ThemeMode.light, Icons.light_mode_outlined, 'Light'),
                            ],
                          );
                        },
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
}

class _HeaderSearchButton extends StatefulWidget {
  final bool isMobile;

  const _HeaderSearchButton({required this.isMobile});

  @override
  State<_HeaderSearchButton> createState() => _HeaderSearchButtonState();
}

class _HeaderSearchButtonState extends State<_HeaderSearchButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.reduceMotionOf(context);
    final platform = Theme.of(context).platform;
    final shortcutLabel =
        (platform == TargetPlatform.macOS || platform == TargetPlatform.iOS)
            ? '⌘ K'
            : 'Ctrl K';
    final dividerColor = Theme.of(context).dividerColor;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Tooltip(
      message: widget.isMobile ? 'Search' : 'Search ($shortcutLabel)',
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: () => showSearchOverlay(context),
          child: AnimatedScale(
            scale: (!reduceMotion && _isPressed) ? 0.96 : 1.0,
            duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 100),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              constraints: widget.isMobile
                  ? const BoxConstraints(minWidth: 40, minHeight: 40)
                  : null,
              padding: EdgeInsets.symmetric(
                horizontal: widget.isMobile ? 10 : 14,
                vertical: widget.isMobile ? 10 : 8,
              ),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isHovered
                      ? primaryColor.withValues(alpha: 0.4)
                      : dividerColor.withValues(alpha: 0.12),
                ),
                borderRadius: BorderRadius.circular(20),
                color: dividerColor.withValues(alpha: _isHovered ? 0.1 : 0.05),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search, size: 18),
                  if (!widget.isMobile) ...[
                    const SizedBox(width: 8),
                    Text(
                      'Search',
                      style: AppTheme.outfit(fontSize: 14),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      shortcutLabel,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderNavItem extends StatefulWidget {
  final String title;
  final String route;
  final bool isActive;

  const _HeaderNavItem({
    required this.title,
    required this.route,
    required this.isActive,
  });

  @override
  State<_HeaderNavItem> createState() => _HeaderNavItemState();
}

class _HeaderNavItemState extends State<_HeaderNavItem> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.reduceMotionOf(context);
    final primaryColor = theme.colorScheme.primary;
    final defaultTextColor = theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7);
    final hoverTextColor = theme.textTheme.bodyLarge?.color ?? Colors.white;

    final Color textColor = widget.isActive
        ? primaryColor
        : (_isHovered ? hoverTextColor : (defaultTextColor ?? Colors.white70));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: () => context.go(widget.route),
          child: AnimatedScale(
            scale: (!reduceMotion && _isPressed) ? 0.97 : 1.0,
            duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 100),
            curve: Curves.easeOut,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: AnimatedDefaultTextStyle(
                duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 140),
                style: AppTheme.outfit(
                  fontSize: 15,
                  fontWeight: widget.isActive ? FontWeight.w700 : FontWeight.w500,
                  color: textColor,
                ),
                child: Text(widget.title),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
