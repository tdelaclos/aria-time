/// Éléments graphiques réutilisés par tous les écrans.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../palette.dart';
import 'format.dart';
import 'motion.dart';

/// Fond dégradé de l'en-tête, au bord inférieur en vague douce, avec deux halos décoratifs.
/// Sa hauteur et son dégradé changent en douceur.
class HeroBackground extends StatelessWidget {
  const HeroBackground({super.key, required this.height, this.gradient});

  final double height;

  /// Par défaut, le dégradé d'en-tête de la palette.
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipPath(
      clipper: _SoftWaveClipper(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        height: height,
        decoration: BoxDecoration(gradient: gradient ?? p.heroGradient),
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
/// avec un badge qui donne l'équivalent en jours. Le chiffre défile jusqu'à sa valeur.
class CreditBlob extends StatelessWidget {
  const CreditBlob({
    super.key,
    required this.label,
    required this.balance,
    this.footer,
  });

  final String label;
  final int balance;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 26),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(48),
            boxShadow: p.softShadow(0.18),
          ),
          child: Column(
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  fontSize: 13,
                  color: p.muted,
                ),
              ),
              const SizedBox(height: 6),
              AnimatedCount(
                value: balance,
                style: display(104, color: p.forest, weight: FontWeight.w700),
              ),
              Text(
                balance > 1 ? 'demi-journées' : 'demi-journée',
                style: display(22, color: p.pine, weight: FontWeight.w500),
              ),
              if (footer != null) ...[const SizedBox(height: 18), footer!],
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
                  gradient: p.warmGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: p.actionShadow.withValues(alpha: 0.4),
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

/// Pastille arrondie sous le solde (stats, compte à rebours…).
class BlobChip extends StatelessWidget {
  const BlobChip({super.key, required this.child, this.warm = false});

  final Widget child;
  final bool warm;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: warm ? p.sandPale : p.mintPale,
        borderRadius: BorderRadius.circular(40),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: warm ? p.warmText : p.forest,
        ),
        child: child,
      ),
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
    final p = context.palette;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 68,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(34),
                boxShadow: p.softShadow(),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _NavButton(
                        item: items[i],
                        selected: i == selected,
                        onTap: () {
                          if (i != selected) HapticFeedback.selectionClick();
                          onSelect(i);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Pressable(
            onTap: onAction,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                gradient: p.warmGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: p.actionShadow.withValues(alpha: 0.45),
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
    final p = context.palette;
    final color = selected ? p.forest : p.muted;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? p.mintPale : p.card.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.12 : 1,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              child: Icon(item.icon, color: color, size: 24),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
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

/// Bouton principal en dégradé (couleur d'action de l'univers), en pleine largeur.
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
    final p = context.palette;
    final enabled = onPressed != null && !busy;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled ? 1 : 0.45,
      child: Pressable(
        onTap: enabled ? onPressed : null,
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            gradient: p.warmGradient,
            borderRadius: BorderRadius.circular(40),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: p.actionShadow.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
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
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: warm ? p.sandPale : p.mintPale,
        borderRadius: BorderRadius.circular(size * 0.36),
      ),
      child: Icon(
        icon,
        color: warm ? p.terracotta : p.forest,
        size: size * 0.52,
      ),
    );
  }
}

/// Carte d'un formulaire, avec un titre.
class FormSection extends StatelessWidget {
  const FormSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(28),
        boxShadow: p.softShadow(0.06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: display(18, color: p.forest)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// Titre de section sur le fond de l'écran.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: display(22, color: p.forest)),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: TextStyle(fontWeight: FontWeight.w800, color: p.muted),
            ),
        ],
      ),
    );
  }
}
