"""Dessine le logo « Pour toi » : un cadeau ouvert d'où sort un sablier.

Aux couleurs de l'application (vert forêt, terracotta, sable, crème).

    pip install cairocffi
    python3 tool/draw_logo.py
    dart run flutter_launcher_icons

Produit dans assets/icon/ :
  logo.png        le dessin seul, fond transparent (écran de connexion)
  icon.png        icône classique : dessin sur fond dégradé vert
  background.png  fond de l'icône adaptative
  foreground.png  premier plan de l'icône adaptative (dessin réduit, zone sûre)
"""

import math
import os

import cairocffi as cairo

SIZE = 1024
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "icon")


def hex_rgb(h, a=1.0):
    h = h.lstrip("#")
    return tuple(int(h[i : i + 2], 16) / 255 for i in (0, 2, 4)) + (a,)


# Palette de l'application
FOREST = "#22504B"
PINE = "#3C7D62"
MINT_PALE = "#E1F0DF"
CREAM = "#FFF8EC"
TERRACOTTA = "#CE874E"
TERRA_LIGHT = "#DB9660"
TERRA_DARK = "#B8703F"
RUST = "#8E4F2A"
GOLD = "#F2C46B"
GOLD_DARK = "#D9A44E"
SAND = "#E9B97F"
GLASS = "#183F3A"


def rounded_rect(ctx, x, y, w, h, r):
    ctx.new_sub_path()
    ctx.arc(x + w - r, y + r, r, -math.pi / 2, 0)
    ctx.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    ctx.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
    ctx.arc(x + r, y + r, r, math.pi, 3 * math.pi / 2)
    ctx.close_path()


def fill(ctx, color, a=1.0):
    ctx.set_source_rgba(*hex_rgb(color, a))
    ctx.fill()


def background(ctx):
    grad = cairo.LinearGradient(0, 0, SIZE, SIZE)
    grad.add_color_stop_rgba(0, *hex_rgb(FOREST))
    grad.add_color_stop_rgba(1, *hex_rgb(PINE))
    ctx.rectangle(0, 0, SIZE, SIZE)
    ctx.set_source(grad)
    ctx.fill()
    # Halo doux derrière le dessin.
    glow = cairo.RadialGradient(512, 470, 40, 512, 470, 470)
    glow.add_color_stop_rgba(0, *hex_rgb(MINT_PALE, 0.18))
    glow.add_color_stop_rgba(1, *hex_rgb(MINT_PALE, 0.0))
    ctx.rectangle(0, 0, SIZE, SIZE)
    ctx.set_source(glow)
    ctx.fill()


def sparkle(ctx, cx, cy, r, color):
    k = r * 0.18
    ctx.move_to(cx, cy - r)
    ctx.curve_to(cx + k, cy - k, cx + k, cy - k, cx + r, cy)
    ctx.curve_to(cx + k, cy + k, cx + k, cy + k, cx, cy + r)
    ctx.curve_to(cx - k, cy + k, cx - k, cy + k, cx - r, cy)
    ctx.curve_to(cx - k, cy - k, cx - k, cy - k, cx, cy - r)
    ctx.close_path()
    fill(ctx, color)


def glass_path(ctx):
    """Contour du verre du sablier (la partie basse est cachée par la boîte)."""
    ctx.move_to(428, 368)
    ctx.line_to(596, 368)
    ctx.curve_to(596, 450, 524, 478, 520, 520)
    ctx.curve_to(524, 560, 590, 580, 596, 610)
    ctx.line_to(428, 610)
    ctx.curve_to(434, 580, 500, 560, 504, 520)
    ctx.curve_to(500, 478, 428, 450, 428, 368)
    ctx.close_path()


def hourglass(ctx):
    # Montants
    for x in (404, 606):
        rounded_rect(ctx, x, 350, 16, 260, 6)
        fill(ctx, CREAM)
    # Verre
    glass_path(ctx)
    fill(ctx, GLASS, 0.85)
    # Sable : dans le haut du verre, sous la ligne y = 440
    ctx.save()
    glass_path(ctx)
    ctx.clip()
    ctx.rectangle(0, 440, SIZE, 80)
    sand = cairo.LinearGradient(0, 440, 0, 520)
    sand.add_color_stop_rgba(0, *hex_rgb(GOLD))
    sand.add_color_stop_rgba(1, *hex_rgb(SAND))
    ctx.set_source(sand)
    ctx.fill()
    ctx.restore()
    # Filet de sable qui coule
    rounded_rect(ctx, 507, 510, 10, 100, 5)
    fill(ctx, GOLD)
    # Contour du verre
    glass_path(ctx)
    ctx.set_line_width(11)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    ctx.set_source_rgba(*hex_rgb(MINT_PALE))
    ctx.stroke()
    # Barre du haut
    rounded_rect(ctx, 390, 330, 244, 34, 14)
    fill(ctx, CREAM)


def box_back(ctx):
    """Intérieur de la boîte, derrière le sablier."""
    ctx.move_to(322, 556)
    ctx.line_to(702, 556)
    ctx.line_to(732, 598)
    ctx.line_to(292, 598)
    ctx.close_path()
    fill(ctx, RUST)


def box_front(ctx):
    rounded_rect(ctx, 292, 592, 440, 256, 22)
    fill(ctx, TERRACOTTA)
    ctx.save()
    rounded_rect(ctx, 292, 592, 440, 256, 22)
    ctx.clip()
    ctx.rectangle(476, 592, 72, 256)  # ruban vertical
    fill(ctx, GOLD)
    ctx.rectangle(292, 700, 440, 60)  # ruban horizontal
    fill(ctx, GOLD)
    ctx.restore()
    # Rebord
    rounded_rect(ctx, 292, 590, 440, 34, 14)
    fill(ctx, TERRA_DARK)
    ctx.rectangle(476, 590, 72, 34)
    fill(ctx, GOLD_DARK)


def lid(ctx):
    ctx.save()
    ctx.translate(512, 252)
    ctx.rotate(math.radians(-10))
    rounded_rect(ctx, -242, -38, 484, 76, 20)
    fill(ctx, TERRA_LIGHT)
    ctx.save()
    rounded_rect(ctx, -242, -38, 484, 76, 20)
    ctx.clip()
    ctx.rectangle(-38, -40, 76, 80)
    fill(ctx, GOLD)
    ctx.restore()
    ctx.restore()


def ellipse(ctx, cx, cy, rx, ry, angle_deg, color):
    ctx.save()
    ctx.translate(cx, cy)
    ctx.rotate(math.radians(angle_deg))
    ctx.scale(rx, ry)
    ctx.arc(0, 0, 1, 0, 2 * math.pi)
    ctx.restore()
    fill(ctx, color)


def bow(ctx):
    ellipse(ctx, 446, 194, 58, 32, 18, GOLD)
    ellipse(ctx, 452, 196, 30, 13, 18, GOLD_DARK)
    ellipse(ctx, 558, 172, 56, 34, -38, GOLD)
    ellipse(ctx, 552, 178, 28, 13, -38, GOLD_DARK)
    ctx.arc(505, 208, 25, 0, 2 * math.pi)
    fill(ctx, "#E8B455")


def artwork(ctx):
    sparkle(ctx, 224, 460, 32, GOLD)
    sparkle(ctx, 808, 492, 27, GOLD)
    sparkle(ctx, 772, 352, 17, MINT_PALE)
    sparkle(ctx, 264, 584, 13, MINT_PALE)
    box_back(ctx)
    hourglass(ctx)
    box_front(ctx)
    lid(ctx)
    bow(ctx)


def render(name, *, with_background, scale):
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, SIZE, SIZE)
    ctx = cairo.Context(surface)
    ctx.set_antialias(cairo.ANTIALIAS_BEST)
    if with_background:
        background(ctx)
    if scale > 0:
        # Recentre le dessin (son centre est vers (514, 492)) puis le met à l'échelle.
        ctx.translate(SIZE / 2, SIZE / 2)
        ctx.scale(scale, scale)
        ctx.translate(-514, -492)
        artwork(ctx)
    surface.write_to_png(os.path.join(OUT, name))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    render("logo.png", with_background=False, scale=1.18)
    render("icon.png", with_background=True, scale=0.98)
    render("background.png", with_background=True, scale=0)
    # flutter_launcher_icons ajoute une marge de 16 % : le dessin reste dans le cercle visible.
    render("foreground.png", with_background=False, scale=1.0)
    print("ok")
