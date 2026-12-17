import 'package:material_ui/material_ui.dart';

import '../palette.dart';
import 'decor.dart';
import 'sign_out_button.dart';

/// Un onglet de l'accueil : son entrée de menu et son contenu.
class HomeTab {
  const HomeTab({required this.item, required this.build, this.title});

  final NavItem item;

  /// Titre affiché dans l'en-tête vert. `null` : l'onglet affiche la carte des crédits à la place.
  final String? title;
  final List<Widget> Function(BuildContext context) build;
}

/// Squelette des deux accueils : fond dégradé, salutation, carte centrale, onglets et menu du bas.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.name,
    required this.subtitle,
    required this.hero,
    required this.tabs,
    required this.onAction,
  });

  final String name;
  final String subtitle;
  final Widget hero;
  final List<HomeTab> tabs;
  final VoidCallback onAction;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final tab = widget.tabs[_tab];
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          HeroBackground(height: tab.title == null ? 330 : 250),
          SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
              children: [
                _Header(name: widget.name, subtitle: widget.subtitle),
                const SizedBox(height: 28),
                if (tab.title == null)
                  widget.hero
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 28),
                    child: Text(
                      tab.title!,
                      style: display(36, color: Colors.white),
                    ),
                  ),
                ...tab.build(context),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: PillNavBar(
        items: [for (final t in widget.tabs) t.item],
        selected: _tab,
        onSelect: (i) => setState(() => _tab = i),
        onAction: widget.onAction,
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.subtitle});

  final String name;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Text(
            name.isEmpty ? '?' : name.characters.first.toUpperCase(),
            style: display(24, color: Colors.white),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bonjour $name'.trim(),
                style: display(24, color: Colors.white),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const SignOutButton(color: Colors.white),
        ),
      ],
    );
  }
}

/// Message affiché quand une liste est vide.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          IconTile(icon: icon, size: 56),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Palette.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
