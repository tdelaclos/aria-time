/// Éléments graphiques réutilisés par tous les écrans.
library;

import 'package:material_ui/material_ui.dart';

import '../palette.dart';
import 'format.dart';

/// Fond dégradé vert, au bord inférieur en vague douce, avec deux halos décoratifs.
class HeroBackground extends StatelessWidget {
  const HeroBackground({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _SoftWaveClipper(),
      child: Container(
        height: height,
        decoration: const BoxDecoration(gradient: Palette.heroGradient),
        child: Stack(
          children: [
            Positioned(right: -70, top: -50, child: _halo(220, 0.10)),
            Positioned(left: -60, bottom: 30, child: _halo(160, 0.07)),
          ],
        ),
      ),
    );
  }

  static Widget _halo(double size, double opacity) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: opacity),
    ),
  );
}

class _SoftWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const dip = 56.0;
    return Path()
      ..lineTo(0, size.height - dip)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + dip * 0.6,
        size.width,
        size.height - dip,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// L'élément central : le solde de crédits dans une grande carte très arrondie,
/// avec un badge chaud qui donne l'équivalent en jours.
class CreditBlob extends StatelessWidget {
  const CreditBlob({
    super.key,
    required this.label,
    required this.balance,
    this.footer,
  });

  final String label;
  final int balance;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(48),
            boxShadow: Palette.softShadow(0.18),
          ),
          child: Column(
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  fontSize: 13,
                  color: Palette.muted,
                ),
              ),
              const SizedBox(height: 6),
              Text('$balance', style: display(104, weight: FontWeight.w700)),
              Text(
                balance > 1 ? 'demi-journées' : 'demi-journée',
                style: display(
                  22,
                  color: Palette.pine,
                  weight: FontWeight.w500,
                ),
              ),
              if (footer != null) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Palette.mintPale,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Text(
                    footer!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Palette.forest,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (balance > 1)
          Positioned(
            top: -26,
            right: -6,
            child: Transform.rotate(
              angle: 0.12,
              child: Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  gradient: Palette.warmGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Palette.terracotta.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.wb_sunny_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                    Text(
                      formatDays(balance),
                      style: display(18, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Une entrée du menu du bas.
class NavItem {
  const NavItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

/// Menu du bas flottant, en pilule, avec un bouton d'action rond à droite.
class PillNavBar extends StatelessWidget {
  const PillNavBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.onAction,
    this.actionIcon = Icons.add_rounded,
  });

  final List<NavItem> items;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onAction;
  final IconData actionIcon;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 68,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(34),
                boxShadow: Palette.softShadow(),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _NavButton(
                        item: items[i],
                        selected: i == selected,
                        onTap: () => onSelect(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onAction,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                gradient: Palette.warmGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Palette.terracotta.withValues(alpha: 0.45),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(actionIcon, color: Colors.white, size: 34),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Palette.forest : Palette.muted;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected ? Palette.mintPale : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton principal en dégradé chaud, en pleine largeur.
class WarmButton extends StatelessWidget {
  const WarmButton({
    super.key,
    required this.label,
    required this.icon,
    this.onPressed,
    this.busy = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: Palette.warmGradient,
          borderRadius: BorderRadius.circular(40),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: Palette.terracotta.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: enabled ? onPressed : null,
            child: SizedBox(
              height: 58,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  else
                    Icon(icon, color: Colors.white),
                  const SizedBox(width: 10),
                  Text(label, style: display(19, color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pastille arrondie avec une icône, en tête des cartes.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.warm = false,
    this.size = 48,
  });

  final IconData icon;
  final bool warm;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: warm ? Palette.sandPale : Palette.mintPale,
        borderRadius: BorderRadius.circular(size * 0.36),
      ),
      child: Icon(
        icon,
        color: warm ? Palette.terracotta : Palette.forest,
        size: size * 0.52,
      ),
    );
  }
}

/// Carte blanche d'un formulaire, avec un titre.
class FormSection extends StatelessWidget {
  const FormSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: Palette.softShadow(0.06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: display(18)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// Titre de section sur fond crème.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Row(
        children: [
          Expanded(child: Text(text, style: display(22))),
          if (trailing != null)
            Text(
              trailing!,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Palette.muted,
              ),
            ),
        ],
      ),
    );
  }
}
