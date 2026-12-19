import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:snow_dance/widgets/responsive_layout.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 24,
        isMobile ? 16 : 20,
        isMobile ? 16 : 24,
        (isMobile ? 16 : 20) + bottomInset,
      ),
      margin: EdgeInsets.only(top: isMobile ? 32 : 40),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _SocialIconButton(
                    icon: FontAwesomeIcons.xTwitter,
                    url: 'https://x.com',
                    tooltip: 'X',
                    isMobile: isMobile,
                  ),
                  SizedBox(width: isMobile ? 8 : 16),
                  _SocialIconButton(
                    icon: FontAwesomeIcons.github,
                    url: 'https://github.com/lanxuexing/snow_dance',
                    tooltip: 'GitHub',
                    isMobile: isMobile,
                  ),
                  SizedBox(width: isMobile ? 8 : 16),
                  _SocialIconButton(
                    icon: FontAwesomeIcons.discord,
                    url: 'https://discord.com',
                    tooltip: 'Discord',
                    isMobile: isMobile,
                  ),
                ],
              ),
              SizedBox(height: isMobile ? 8 : 12),
              Text(
                '© 2026 SnowDance Engine. Built with Flutter Web.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isMobile ? 11 : 12,
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialIconButton extends StatefulWidget {
  final FaIconData icon;
  final String url;
  final String tooltip;
  final bool isMobile;

  const _SocialIconButton({
    required this.icon,
    required this.url,
    required this.tooltip,
    required this.isMobile,
  });

  @override
  State<_SocialIconButton> createState() => _SocialIconButtonState();
}

class _SocialIconButtonState extends State<_SocialIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final baseColor = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.grey;

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: InkWell(
          onTap: () async {
            final uri = Uri.parse(widget.url);
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
          borderRadius: BorderRadius.circular(50),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: widget.isMobile ? 44 : 36,
              minHeight: widget.isMobile ? 44 : 36,
            ),
            child: Center(
              child: FaIcon(
                widget.icon,
                size: widget.isMobile ? 17 : 18,
                color: baseColor.withValues(alpha: _isHovered ? 1.0 : 0.7),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
