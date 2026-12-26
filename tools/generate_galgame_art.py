#!/usr/bin/env python3
"""
Deterministic Galgame / Visual Novel Art Asset Generator for Project Vigil.
Style reference: Modern sunlit Japanese/Chinese slice-of-life visual novels
(Gaokao.Love.100Days / Amakano) — warm daylight, pastel watercolor-cel palette,
crisp warm-charcoal lineart, zero dark cyberpunk neon.

Outputs native Godot 4.8 SVG illustrations into game/assets/art/ and
game/assets/art/jobs/, plus processes generated portrait/badge assets.
"""

import os
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ART_DIR = ROOT / "game" / "assets" / "art"
JOBS_DIR = ART_DIR / "jobs"
ART_DIR.mkdir(parents=True, exist_ok=True)
JOBS_DIR.mkdir(parents=True, exist_ok=True)


def write_svg(path: Path, body: str, width: int = 1280, height: int = 720) -> None:
    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" width="{width}" height="{height}">
{body}
</svg>
'''
    path.write_text(svg, encoding="utf-8")
    print(f"Wrote {path.relative_to(ROOT)}")


def gen_city_map() -> None:
    # Sunlit illustrated Japanese/Chinese coastal downtown map (Gaokao Love 100 Days / Amakano aesthetic)
    # Warm morning/spring daylight, gentle river, cherry blossom parks, shopping arcade, dojo, library, harbor, towers
    trees = []
    sakura_spots = [
        (165, 290, 26), (205, 310, 22), (140, 335, 24), (275, 220, 20),
        (580, 170, 25), (620, 155, 22), (650, 185, 20), (495, 520, 24),
        (535, 545, 20), (660, 520, 22), (370, 395, 20), (830, 165, 22),
    ]
    for cx, cy, r in sakura_spots:
        trees.append(
            f'<circle cx="{cx+3}" cy="{cy+5}" r="{r}" fill="#8BA8B8" opacity="0.22"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="#F9C5D5" stroke="#D98CA3" stroke-width="1.5"/>'
            f'<circle cx="{cx-r*0.28:.1f}" cy="{cy-r*0.24:.1f}" r="{r*0.58:.1f}" fill="#FFE4EE" opacity="0.78"/>'
        )
    green_spots = [
        (110, 210, 24), (150, 195, 20), (245, 455, 26), (290, 480, 22),
        (335, 445, 20), (410, 185, 22), (710, 260, 22), (755, 290, 19),
        (905, 265, 24), (1055, 195, 22), (1120, 240, 20), (885, 585, 23),
        (210, 585, 26), (145, 560, 22),
    ]
    for cx, cy, r in green_spots:
        trees.append(
            f'<circle cx="{cx+3}" cy="{cy+5}" r="{r}" fill="#7A9A8C" opacity="0.22"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="#9ED6A8" stroke="#68A476" stroke-width="1.5"/>'
            f'<circle cx="{cx-r*0.26:.1f}" cy="{cy-r*0.26:.1f}" r="{r*0.55:.1f}" fill="#C9EED0" opacity="0.75"/>'
        )

    # Charming isometric-ish pastel buildings
    def bldg(x: int, y: int, w: int, h: int, wall: str, roof: str, side: str, win_rows: int = 2, win_cols: int = 3) -> str:
        parts = [
            f'<rect x="{x+6}" y="{y+8}" width="{w}" height="{h}" rx="4" fill="#6D849E" opacity="0.18"/>',
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="4" fill="{wall}" stroke="#6B6462" stroke-width="1.6"/>',
            f'<rect x="{x+w-14}" y="{y}" width="14" height="{h}" rx="2" fill="{side}" opacity="0.45"/>',
            f'<path d="M {x-5} {y+6} L {x+w*0.5:.1f} {y-16} L {x+w+5} {y+6} Z" fill="{roof}" stroke="#6B6462" stroke-width="1.6" stroke-linejoin="round"/>',
        ]
        pad_x = 10
        step_x = max(14, (w - pad_x * 2) // max(1, win_cols))
        step_y = max(14, (h - 18) // max(1, win_rows))
        for r in range(win_rows):
            for c in range(win_cols):
                wx = x + pad_x + c * step_x
                wy = y + 12 + r * step_y
                if wx + 10 < x + w - 8 and wy + 10 < y + h - 4:
                    parts.append(f'<rect x="{wx}" y="{wy}" width="10" height="11" rx="2" fill="#BCE3FA" stroke="#7BA8C7" stroke-width="1"/>')
        return "\n".join(parts)

    def tower(x: int, y: int, w: int, h: int, tint: str = "#DCEEFB") -> str:
        parts = [
            f'<rect x="{x+7}" y="{y+7}" width="{w}" height="{h}" rx="4" fill="#5D7796" opacity="0.20"/>',
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="4" fill="{tint}" stroke="#5F7896" stroke-width="1.8"/>',
            f'<rect x="{x+4}" y="{y+4}" width="{w-8}" height="8" rx="2" fill="#8CC4ED" opacity="0.65"/>',
        ]
        for row in range(18, h - 10, 15):
            parts.append(f'<line x1="{x+7}" y1="{y+row}" x2="{x+w-7}" y2="{y+row}" stroke="#8AB7DA" stroke-width="5" stroke-dasharray="10 5"/>')
        return "\n".join(parts)

    buildings = "\n".join([
        # Clubroom / Agency (Upper Left)
        bldg(165, 195, 92, 62, "#FFF7EC", "#E88B7D", "#E5CEB8", 2, 4),
        bldg(272, 232, 68, 50, "#FBF2E6", "#F0A875", "#DFC6AD", 2, 3),
        # Wooden Kendo Dojo (Middle Left)
        f'<rect x="148" y="388" width="128" height="72" rx="5" fill="#708078" opacity="0.18"/>',
        f'<rect x="142" y="382" width="128" height="72" rx="4" fill="#F8EFE0" stroke="#6E5B4B" stroke-width="1.8"/>',
        f'<path d="M 130 390 L 206 348 L 282 390 Z" fill="#5C7A99" stroke="#475D75" stroke-width="2" stroke-linejoin="round"/>',
        f'<line x1="168" y1="410" x2="244" y2="410" stroke="#B69878" stroke-width="2"/>',
        f'<rect x="190" y="416" width="32" height="38" rx="2" fill="#D4B08C" stroke="#7A5E46" stroke-width="1.5"/>',
        # City Library / Career Salon (Upper Center)
        f'<rect x="466" y="170" width="136" height="78" rx="8" fill="#6D849E" opacity="0.18"/>',
        f'<rect x="460" y="164" width="136" height="78" rx="8" fill="#FFFDF8" stroke="#6E7E94" stroke-width="1.8"/>',
        f'<path d="M 452 170 Q 528 118 604 170 Z" fill="#82B8E6" stroke="#5788B3" stroke-width="1.8"/>',
        f'<rect x="484" y="182" width="22" height="44" rx="11" fill="#CBE8FB" stroke="#7BA8C7" stroke-width="1.4"/>',
        f'<rect x="517" y="182" width="22" height="44" rx="11" fill="#CBE8FB" stroke="#7BA8C7" stroke-width="1.4"/>',
        f'<rect x="550" y="182" width="22" height="44" rx="11" fill="#CBE8FB" stroke="#7BA8C7" stroke-width="1.4"/>',
        # Shopping Street & Boutique (Center)
        bldg(485, 318, 96, 56, "#FFF4F6", "#F08DA5", "#E8C5CE", 2, 4),
        bldg(592, 332, 74, 48, "#FFF8E8", "#F2B96B", "#E6CFA6", 2, 3),
        # Central Plaza Fountain (Lower Center)
        f'<circle cx="565" cy="495" r="56" fill="#FBF2DE" stroke="#D9C39E" stroke-width="2.5"/>',
        f'<circle cx="565" cy="495" r="42" fill="#F2E4C8" stroke="#D9C39E" stroke-width="1.5" stroke-dasharray="6 4"/>',
        f'<circle cx="565" cy="495" r="22" fill="#9EDBF7" stroke="#5EA9D6" stroke-width="2"/>',
        f'<circle cx="565" cy="495" r="10" fill="#E3F7FF"/>',
        # Subway Shopping Arcade (Upper Right)
        bldg(875, 175, 118, 58, "#F2F7FB", "#6CA7D9", "#C5D9EB", 2, 5),
        # Harbor Warehouses (Mid Right)
        bldg(930, 325, 108, 56, "#F7F0E6", "#D98A6C", "#DEC7B4", 1, 4),
        bldg(1048, 345, 86, 50, "#F5EFE6", "#78A89A", "#C4D6CE", 1, 3),
        # Downtown Highrise Towers (Lower Right)
        tower(868, 465, 58, 128, "#E3F2FD"),
        tower(936, 442, 68, 152, "#F2ECFC"),
        tower(1014, 482, 56, 112, "#E8F6F0"),
    ])

    body = f'''
  <defs>
    <linearGradient id="landGrad" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#EEF6EC"/>
      <stop offset="50%" stop-color="#F7F5EA"/>
      <stop offset="100%" stop-color="#EBF3F8"/>
    </linearGradient>
    <linearGradient id="waterGrad" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#8FD3F4"/>
      <stop offset="55%" stop-color="#A5DEF7"/>
      <stop offset="100%" stop-color="#76C1EC"/>
    </linearGradient>
    <radialGradient id="sunGlow" cx="0.18" cy="0.12" r="0.55">
      <stop offset="0%" stop-color="#FFFBE6" stop-opacity="0.72"/>
      <stop offset="50%" stop-color="#FFF6D6" stop-opacity="0.22"/>
      <stop offset="100%" stop-color="#FFF6D6" stop-opacity="0.0"/>
    </radialGradient>
  </defs>

  <!-- Base sunlit town ground -->
  <rect width="1280" height="720" fill="url(#landGrad)"/>

  <!-- Soft park lawns -->
  <ellipse cx="215" cy="340" rx="155" ry="110" fill="#D9F0D4" opacity="0.75"/>
  <ellipse cx="595" cy="185" rx="140" ry="75" fill="#DFF2DA" opacity="0.72"/>
  <ellipse cx="570" cy="505" rx="130" ry="95" fill="#F5ECD8" opacity="0.80"/>

  <!-- Coastal Bay & Sparkling River -->
  <path d="M 0 115 Q 240 165 375 95 T 730 120 Q 980 155 1280 90 L 1280 0 L 0 0 Z" fill="url(#waterGrad)" opacity="0.85"/>
  <path d="M 1110 185 Q 1185 350 1135 520 Q 1105 630 1150 720 L 1280 720 L 1280 160 Z" fill="url(#waterGrad)"/>
  <path d="M 0 285 Q 140 245 310 270 T 720 265 Q 920 260 1155 290" fill="none" stroke="#8AD0F2" stroke-width="34" stroke-linecap="round" opacity="0.88"/>
  <path d="M 0 285 Q 140 245 310 270 T 720 265 Q 920 260 1155 290" fill="none" stroke="#CBEFFF" stroke-width="4" stroke-dasharray="18 22" opacity="0.8"/>

  <!-- Clean Japanese Town Roads & Crosswalks -->
  <g fill="none" stroke-linecap="round" stroke-linejoin="round">
    <path d="M 80 650 L 380 480 L 565 495 L 820 430 L 1110 420" stroke="#E5DDD2" stroke-width="28"/>
    <path d="M 80 650 L 380 480 L 565 495 L 820 430 L 1110 420" stroke="#FFFFFF" stroke-width="2" stroke-dasharray="12 12"/>
    <path d="M 380 110 L 380 640" stroke="#E5DDD2" stroke-width="24"/>
    <path d="M 380 110 L 380 640" stroke="#FFFFFF" stroke-width="2" stroke-dasharray="10 10"/>
    <path d="M 790 120 L 820 650" stroke="#E5DDD2" stroke-width="24"/>
    <path d="M 790 120 L 820 650" stroke="#FFFFFF" stroke-width="2" stroke-dasharray="10 10"/>
    <path d="M 120 350 L 1060 350" stroke="#EAE2D6" stroke-width="20"/>
  </g>

  <!-- Charming Light Rail Line -->
  <path d="M 810 105 Q 885 265 955 410 T 1065 710" fill="none" stroke="#9DB5CC" stroke-width="10"/>
  <path d="M 810 105 Q 885 265 955 410 T 1065 710" fill="none" stroke="#FFFFFF" stroke-width="2" stroke-dasharray="6 8"/>

  <!-- Cute Harbor Pier & Sailboats -->
  <rect x="1120" y="385" width="76" height="16" rx="3" fill="#D9B794" stroke="#9E7C5C" stroke-width="1.5"/>
  <rect x="1135" y="445" width="64" height="14" rx="3" fill="#D9B794" stroke="#9E7C5C" stroke-width="1.5"/>
  <polygon points="1210,340 1210,305 1232,334" fill="#FFFDF9" stroke="#7A94AE" stroke-width="1.2"/>
  <path d="M 1200 342 L 1236 342 L 1228 351 L 1206 351 Z" fill="#F28D9E"/>

  <!-- Buildings & Landmarks -->
  {buildings}

  <!-- Sakura & Lush Trees -->
  {"".join(trees)}

  <!-- Soft Fluffy Clouds in Sky Corner -->
  <g fill="#FFFFFF" opacity="0.72">
    <ellipse cx="145" cy="52" rx="68" ry="22"/>
    <ellipse cx="185" cy="44" rx="46" ry="20"/>
    <ellipse cx="965" cy="48" rx="82" ry="24"/>
    <ellipse cx="1020" cy="40" rx="52" ry="20"/>
  </g>

  <!-- Warm Morning Sunbeam Wash -->
  <rect width="1280" height="720" fill="url(#sunGlow)"/>
'''
    write_svg(ART_DIR / "city_map.svg", body)


def gen_bg_roster() -> None:
    # Sunlit Galgame clubroom / studio interior (Gaokao Love 100 Days / Amakano room)
    body = '''
  <defs>
    <linearGradient id="skyWin" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#7EC4F8"/>
      <stop offset="55%" stop-color="#BEE6FF"/>
      <stop offset="100%" stop-color="#FFF5E4"/>
    </linearGradient>
    <linearGradient id="wallCream" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#FFFBF2"/>
      <stop offset="100%" stop-color="#F5EAD8"/>
    </linearGradient>
    <linearGradient id="woodFloor" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#E7CBA8"/>
      <stop offset="100%" stop-color="#D4AE83"/>
    </linearGradient>
    <linearGradient id="sunBeam" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#FFFCE0" stop-opacity="0.48"/>
      <stop offset="100%" stop-color="#FFFCE0" stop-opacity="0.0"/>
    </linearGradient>
  </defs>

  <rect width="1280" height="720" fill="url(#wallCream)"/>
  <!-- Lower wooden wainscoting -->
  <rect x="0" y="455" width="1280" height="125" fill="#EBD5BA"/>
  <line x1="0" y1="455" x2="1280" y2="455" stroke="#C9A882" stroke-width="5"/>
  <!-- Sunlit floor -->
  <rect x="0" y="580" width="1280" height="140" fill="url(#woodFloor)"/>
  <line x1="0" y1="580" x2="1280" y2="580" stroke="#B68F64" stroke-width="4"/>

  <!-- Tall Sunlit Windows -->
  <g>
    <rect x="120" y="65" width="460" height="365" rx="6" fill="url(#skyWin)" stroke="#C9B39B" stroke-width="10"/>
    <rect x="640" y="65" width="460" height="365" rx="6" fill="url(#skyWin)" stroke="#C9B39B" stroke-width="10"/>
    <!-- Fluffy Clouds outside -->
    <g fill="#FFFFFF" opacity="0.88">
      <ellipse cx="250" cy="185" rx="85" ry="28"/><ellipse cx="305" cy="170" rx="58" ry="26"/>
      <ellipse cx="830" cy="160" rx="95" ry="30"/><ellipse cx="895" cy="146" rx="60" ry="24"/>
    </g>
    <!-- Distant pastel sakura & trees outside window -->
    <circle cx="195" cy="390" r="64" fill="#9FD6A7"/><circle cx="290" cy="405" r="55" fill="#F8C6D6"/>
    <circle cx="740" cy="398" r="68" fill="#A6D9AE"/><circle cx="960" cy="392" r="62" fill="#FAD0DD"/>
    <!-- Window mullions -->
    <line x1="350" y1="65" x2="350" y2="430" stroke="#D9C7B2" stroke-width="8"/>
    <line x1="120" y1="255" x2="580" y2="255" stroke="#D9C7B2" stroke-width="6"/>
    <line x1="870" y1="65" x2="870" y2="430" stroke="#D9C7B2" stroke-width="8"/>
    <line x1="640" y1="255" x2="1100" y2="255" stroke="#D9C7B2" stroke-width="6"/>
  </g>

  <!-- Gently Billowing Sheer White Curtains -->
  <path d="M 105 55 Q 175 230 148 455 L 95 455 L 95 55 Z" fill="#FFFFFF" opacity="0.82"/>
  <path d="M 595 55 Q 535 230 562 455 L 615 455 L 615 55 Z" fill="#FFFFFF" opacity="0.78"/>
  <path d="M 1115 55 Q 1055 240 1085 455 L 1145 455 L 1145 55 Z" fill="#FFFFFF" opacity="0.82"/>

  <!-- Diagonal Warm Afternoon Sunbeams -->
  <polygon points="150,70 460,70 760,720 340,720" fill="url(#sunBeam)"/>
  <polygon points="670,70 980,70 1280,720 880,720" fill="url(#sunBeam)"/>

  <!-- Cozy Potted Plant Silhouette -->
  <rect x="1152" y="515" width="66" height="72" rx="8" fill="#D99878" stroke="#A86E52" stroke-width="2"/>
  <circle cx="1185" cy="465" r="52" fill="#89C997" opacity="0.85"/>
  <circle cx="1162" cy="442" r="34" fill="#B2E2BC" opacity="0.85"/>

  <!-- Soft Floating Light Motes -->
  <g fill="#FFFDF0" opacity="0.75">
    <circle cx="380" cy="240" r="5"/><circle cx="445" cy="340" r="3.5"/>
    <circle cx="790" cy="215" r="4.5"/><circle cx="910" cy="310" r="6"/>
    <circle cx="620" cy="410" r="4"/><circle cx="510" cy="520" r="5"/>
  </g>
'''
    write_svg(ART_DIR / "bg_roster.svg", body)


def gen_bg_class_hall() -> None:
    # Bright sunlit modern city library & career salon atrium
    books = []
    colors = ["#F4A5B5", "#8EC5F0", "#A6DAB0", "#F7CE8B", "#C5B2EA", "#F3B69E"]
    for shelf_x in [48, 1085]:
        for row_y in [165, 255, 345, 435]:
            bx = shelf_x + 12
            i = 0
            while bx < shelf_x + 132:
                bw = 14 + (i % 3) * 4
                bh = 52 + ((i * 7) % 14)
                col = colors[(i + row_y) % len(colors)]
                books.append(f'<rect x="{bx}" y="{row_y + (72 - bh)}" width="{bw}" height="{bh}" rx="2" fill="{col}" stroke="#8C7E74" stroke-width="1"/>')
                bx += bw + 3
                i += 1

    body = f'''
  <defs>
    <linearGradient id="hallSky" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#87CAFA"/>
      <stop offset="60%" stop-color="#CBEBFF"/>
      <stop offset="100%" stop-color="#FFF7E8"/>
    </linearGradient>
    <linearGradient id="marbleFloor" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#F7F1E5"/>
      <stop offset="100%" stop-color="#E6DCCD"/>
    </linearGradient>
    <radialGradient id="atriumGlow" cx="0.5" cy="0.32" r="0.55">
      <stop offset="0%" stop-color="#FFFCE6" stop-opacity="0.65"/>
      <stop offset="100%" stop-color="#FFFCE6" stop-opacity="0.0"/>
    </radialGradient>
  </defs>

  <rect width="1280" height="720" fill="#FCF8F0"/>
  <rect x="0" y="550" width="1280" height="170" fill="url(#marbleFloor)"/>

  <!-- Three Tall Arched Morning Windows -->
  <g>
    <path d="M 270 530 L 270 210 A 100 100 0 0 1 470 210 L 470 530 Z" fill="url(#hallSky)" stroke="#D9C7B0" stroke-width="10"/>
    <path d="M 540 530 L 540 190 A 100 100 0 0 1 740 190 L 740 530 Z" fill="url(#hallSky)" stroke="#D9C7B0" stroke-width="10"/>
    <path d="M 810 530 L 810 210 A 100 100 0 0 1 1010 210 L 1010 530 Z" fill="url(#hallSky)" stroke="#D9C7B0" stroke-width="10"/>
    <ellipse cx="365" cy="240" rx="68" ry="22" fill="#FFFFFF" opacity="0.85"/>
    <ellipse cx="645" cy="210" rx="78" ry="25" fill="#FFFFFF" opacity="0.88"/>
    <ellipse cx="910" cy="250" rx="66" ry="21" fill="#FFFFFF" opacity="0.84"/>
  </g>

  <!-- Warm Oak Side Bookshelves -->
  <rect x="40" y="135" width="152" height="425" rx="6" fill="#E6C9A2" stroke="#B6936B" stroke-width="3"/>
  <rect x="1080" y="135" width="152" height="425" rx="6" fill="#E6C9A2" stroke="#B6936B" stroke-width="3"/>
  {"".join(books)}

  <!-- Atrium Sunlight Wash -->
  <rect width="1280" height="720" fill="url(#atriumGlow)"/>
'''
    write_svg(ART_DIR / "bg_class_hall.svg", body)


def gen_bg_dojo() -> None:
    # Sunlit Japanese wooden dojo hall
    planks = []
    for i in range(-6, 14):
        x_top = 640 + i * 75
        x_bot = 640 + i * 165
        planks.append(f'<line x1="{x_top}" y1="440" x2="{x_bot}" y2="720" stroke="#C59867" stroke-width="2" opacity="0.55"/>')
    body = f'''
  <defs>
    <linearGradient id="dojoFloor" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#EED1A7"/>
      <stop offset="100%" stop-color="#D9AC76"/>
    </linearGradient>
    <linearGradient id="shojiSky" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#FFFDF4"/>
      <stop offset="100%" stop-color="#FFEEC8"/>
    </linearGradient>
  </defs>
  <rect width="1280" height="440" fill="#FBF5E8"/>
  <rect x="0" y="440" width="1280" height="280" fill="url(#dojoFloor)"/>
  {"".join(planks)}
  <line x1="0" y1="440" x2="1280" y2="440" stroke="#9C724A" stroke-width="6"/>
  <!-- Shoji & Sunlit Windows -->
  <rect x="110" y="75" width="380" height="310" fill="url(#shojiSky)" stroke="#9E7650" stroke-width="8"/>
  <rect x="790" y="75" width="380" height="310" fill="url(#shojiSky)" stroke="#9E7650" stroke-width="8"/>
  <g stroke="#C6A27C" stroke-width="3">
    <line x1="236" y1="75" x2="236" y2="385"/><line x1="363" y1="75" x2="363" y2="385"/>
    <line x1="110" y1="178" x2="490" y2="178"/><line x1="110" y1="281" x2="490" y2="281"/>
    <line x1="916" y1="75" x2="916" y2="385"/><line x1="1043" y1="75" x2="1043" y2="385"/>
    <line x1="790" y1="178" x2="1170" y2="178"/><line x1="790" y1="281" x2="1170" y2="281"/>
  </g>
  <!-- Center Wooden Pillar & Framed Plaque -->
  <rect x="550" y="100" width="180" height="250" rx="4" fill="#FFFDF8" stroke="#9E7650" stroke-width="6"/>
  <rect x="572" y="122" width="136" height="206" fill="#F7EFE0" stroke="#D4BC9C" stroke-width="2"/>
  <circle cx="640" cy="225" r="46" fill="none" stroke="#E2846A" stroke-width="5" opacity="0.65"/>
  <!-- Sunbeams on timber floor -->
  <polygon points="120,385 480,385 590,720 40,720" fill="#FFFCE0" opacity="0.34"/>
  <polygon points="800,385 1160,385 1260,720 710,720" fill="#FFFCE0" opacity="0.34"/>
'''
    write_svg(ART_DIR / "bg_dojo.svg", body)


def gen_bg_armory() -> None:
    # Sunlit cozy downtown lifestyle shop & pharmacy street counter
    stripes = []
    for i in range(0, 1280, 80):
        col = "#F79CAE" if (i // 80) % 2 == 0 else "#FFFDF9"
        stripes.append(f'<rect x="{i}" y="0" width="80" height="72" fill="{col}"/>')
        stripes.append(f'<circle cx="{i+40}" cy="72" r="40" fill="{col}"/>')
    body = f'''
  <defs>
    <linearGradient id="shopBg" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#FFFDF8"/>
      <stop offset="100%" stop-color="#F7EFE4"/>
    </linearGradient>
  </defs>
  <rect width="1280" height="720" fill="url(#shopBg)"/>
  <!-- Sunlit Window Center -->
  <rect x="340" y="95" width="600" height="340" rx="10" fill="#CBEAFF" stroke="#D9BFA0" stroke-width="10"/>
  <ellipse cx="520" cy="185" rx="95" ry="30" fill="#FFFFFF" opacity="0.86"/>
  <ellipse cx="780" cy="215" rx="85" ry="26" fill="#FFFFFF" opacity="0.82"/>
  <circle cx="430" cy="400" r="62" fill="#A5DBA9"/><circle cx="845" cy="405" r="68" fill="#F8C8D7"/>
  <!-- Cozy Wooden Shelves Left & Right -->
  <rect x="42" y="135" width="250" height="390" rx="8" fill="#EBD3B4" stroke="#BFA07A" stroke-width="3"/>
  <rect x="988" y="135" width="250" height="390" rx="8" fill="#EBD3B4" stroke="#BFA07A" stroke-width="3"/>
  <g fill="#FFFDF8" opacity="0.92">
    <rect x="65" y="175" width="62" height="58" rx="6" fill="#B5E0FA"/><rect x="142" y="175" width="52" height="58" rx="6" fill="#F9C6D4"/>
    <rect x="208" y="185" width="60" height="48" rx="6" fill="#BFE8C2"/>
    <rect x="1015" y="175" width="58" height="58" rx="6" fill="#FCE0A6"/><rect x="1088" y="175" width="64" height="58" rx="6" fill="#D8C6F7"/>
  </g>
  <!-- Warm Counter -->
  <rect x="0" y="510" width="1280" height="210" fill="#E5C59D"/>
  <rect x="0" y="496" width="1280" height="20" fill="#F5DFC0" stroke="#BFA07A" stroke-width="2"/>
  <!-- Cute Striped Awning Top -->
  {"".join(stripes)}
'''
    write_svg(ART_DIR / "bg_armory.svg", body)


def badge_wrap(ring_col: str, bg_tint: str, inner_svg: str, promoted: bool = False) -> str:
    # Matches the exact charm of our Nano Banana Galgame Netrunner badge!
    crown = ""
    if promoted:
        crown = f'''
  <circle cx="128" cy="128" r="108" fill="none" stroke="#F4C04E" stroke-width="5" stroke-dasharray="12 6"/>
  <path d="M 102 36 L 114 18 L 128 30 L 142 18 L 154 36 Z" fill="#FAD26B" stroke="#8C5B1A" stroke-width="3" stroke-linejoin="round"/>
  <circle cx="114" cy="18" r="3.5" fill="#FFF7D6"/><circle cx="142" cy="18" r="3.5" fill="#FFF7D6"/>
'''
    return f'''
  <defs>
    <radialGradient id="bg" cx="0.5" cy="0.4" r="0.55">
      <stop offset="0%" stop-color="#FFFDF9"/>
      <stop offset="100%" stop-color="{bg_tint}"/>
    </radialGradient>
  </defs>
  <rect width="256" height="256" rx="36" fill="#FFFDF9"/>
  <circle cx="128" cy="128" r="114" fill="url(#bg)" stroke="{ring_col}" stroke-width="9"/>
  <circle cx="128" cy="128" r="101" fill="none" stroke="#E8D8BE" stroke-width="3"/>
  {crown}
  {inner_svg}
'''


def gen_job_icons() -> None:
    ink = "#4D4442"
    # 1. riot_guard -> 社区安保队长 (Sky-blue shield & golden badge emblem)
    write_svg(JOBS_DIR / "job_riot_guard.svg", badge_wrap("#7BB6E8", "#EAF4FC", f'''
  <path d="M 128 52 L 182 74 L 182 126 Q 182 174 128 198 Q 74 174 74 126 L 74 74 Z" fill="#9BD0F8" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>
  <path d="M 128 68 L 168 85 L 168 124 Q 168 162 128 180 Q 88 162 88 124 L 88 85 Z" fill="#EBF7FF" stroke="#64A3DB" stroke-width="3"/>
  <polygon points="128,88 137,112 162,112 142,127 149,151 128,137 107,151 114,127 94,112 119,112" fill="#F8CA62" stroke="{ink}" stroke-width="3.5" stroke-linejoin="round"/>
  <circle cx="72" cy="68" r="5" fill="#F8CA62"/><circle cx="188" cy="176" r="4" fill="#7BB6E8"/>
'''), 256, 256)

    # 2. street_blade -> 剑道社主将 (Crossed bamboo shinai & flowing sky ribbon)
    write_svg(JOBS_DIR / "job_street_blade.svg", badge_wrap("#68C2E8", "#E8F7FC", f'''
  <path d="M 76 176 Q 128 158 184 172" fill="none" stroke="#7AD3F6" stroke-width="10" stroke-linecap="round" opacity="0.65"/>
  <g stroke="{ink}" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round">
    <line x1="74" y1="182" x2="184" y2="72" stroke="#EBC896" stroke-width="13"/>
    <line x1="74" y1="182" x2="184" y2="72" stroke="{ink}" stroke-width="4"/>
    <line x1="88" y1="146" x2="114" y2="172" stroke="#5EA9DC" stroke-width="8"/>
    <line x1="182" y1="182" x2="72" y2="72" stroke="#F4D7A8" stroke-width="13"/>
    <line x1="182" y1="182" x2="72" y2="72" stroke="{ink}" stroke-width="4"/>
    <line x1="168" y1="146" x2="142" y2="172" stroke="#F0889C" stroke-width="8"/>
  </g>
  <polygon points="128,54 133,66 145,71 133,76 128,88 123,76 111,71 123,66" fill="#F8CA62"/>
'''), 256, 256)

    # 3. tactical_sniper -> 射箭馆教练 (Archery target + recurve arrow)
    write_svg(JOBS_DIR / "job_tactical_sniper.svg", badge_wrap("#6EC9A4", "#E9F8F1", f'''
  <circle cx="128" cy="128" r="66" fill="#FFFFFF" stroke="{ink}" stroke-width="4.5"/>
  <circle cx="128" cy="128" r="46" fill="#9BD7F7" stroke="#5EA4CC" stroke-width="3"/>
  <circle cx="128" cy="128" r="28" fill="#F596A8" stroke="#D46C80" stroke-width="3"/>
  <circle cx="128" cy="128" r="12" fill="#FAD26B" stroke="{ink}" stroke-width="2.5"/>
  <line x1="182" y1="74" x2="132" y2="124" stroke="{ink}" stroke-width="5.5" stroke-linecap="round"/>
  <polygon points="176,66 196,60 190,80" fill="#6EC9A4" stroke="{ink}" stroke-width="3"/>
  <polygon points="164,78 184,72 178,92" fill="#98DFC1" stroke="{ink}" stroke-width="3"/>
'''), 256, 256)

    # 4. paramedic -> 急诊护士 (Cute pastel nurse cap + coral cross + stethoscope heart)
    write_svg(JOBS_DIR / "job_paramedic.svg", badge_wrap("#F296AE", "#FFF0F4", f'''
  <path d="M 66 146 L 82 90 Q 128 74 174 90 L 190 146 Q 128 162 66 146 Z" fill="#FFFFFF" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>
  <rect x="118" y="96" width="20" height="44" rx="4" fill="#F27994"/>
  <rect x="106" y="108" width="44" height="20" rx="4" fill="#F27994"/>
  <path d="M 96 172 Q 128 202 160 172" fill="none" stroke="#6EC9A4" stroke-width="6" stroke-linecap="round"/>
  <circle cx="96" cy="172" r="7" fill="#6EC9A4" stroke="{ink}" stroke-width="3"/>
  <circle cx="160" cy="172" r="7" fill="#6EC9A4" stroke="{ink}" stroke-width="3"/>
  <circle cx="76" cy="76" r="5" fill="#F8CA62"/><circle cx="182" cy="76" r="4" fill="#F296AE"/>
'''), 256, 256)

    # 5. demolitionist -> 舞台特效师 (Festive stage sparkler / party confetti & spotlight starburst)
    write_svg(JOBS_DIR / "job_demolitionist.svg", badge_wrap("#F2AD5E", "#FFF5E8", f'''
  <polygon points="128,48 142,92 188,82 156,116 196,144 150,146 154,192 124,158 84,184 102,140 60,126 104,108 88,64 122,94" fill="#FCD678" stroke="{ink}" stroke-width="4.5" stroke-linejoin="round"/>
  <polygon points="128,78 138,108 168,106 144,126 156,154 128,138 100,154 112,126 88,106 118,108" fill="#FFF4C8"/>
  <circle cx="66" cy="82" r="7" fill="#F4899E"/><circle cx="192" cy="96" r="6" fill="#7CC2F2"/>
  <circle cx="76" cy="178" r="6" fill="#82D1A6"/><circle cx="186" cy="174" r="7" fill="#C69FF2"/>
'''), 256, 256)

    # 6. street_brawler -> 拳击健身教练 (Classic coral-red boxing glove with energy sparkles)
    write_svg(JOBS_DIR / "job_street_brawler.svg", badge_wrap("#EE7E8A", "#FFF0F1", f'''
  <path d="M 88 158 L 88 106 Q 88 68 134 68 Q 178 68 178 110 Q 178 146 154 158 Z" fill="#F26B7A" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>
  <path d="M 76 122 Q 66 102 86 98 L 106 112 L 102 140 Q 80 140 76 122 Z" fill="#FF8C98" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>
  <rect x="92" y="156" width="66" height="32" rx="8" fill="#FFF8EE" stroke="{ink}" stroke-width="5"/>
  <line x1="108" y1="172" x2="142" y2="172" stroke="#F26B7A" stroke-width="5" stroke-linecap="round"/>
  <path d="M 118 86 Q 146 84 158 102" fill="none" stroke="#FFE1E5" stroke-width="6" stroke-linecap="round"/>
  <polygon points="186,66 190,76 200,80 190,84 186,94 182,84 172,80 182,76" fill="#F8CA62"/>
'''), 256, 256)

    # 7. fixer -> 咖啡馆主理人 (Warm latte art coffee cup with heart steam)
    write_svg(JOBS_DIR / "job_fixer.svg", badge_wrap("#E6B55C", "#FFF8EA", f'''
  <ellipse cx="122" cy="176" rx="68" ry="14" fill="#F2DEC0" stroke="{ink}" stroke-width="4.5"/>
  <path d="M 76 112 L 168 112 L 158 168 Q 122 182 86 168 Z" fill="#FFFDF8" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>
  <path d="M 166 122 Q 194 122 192 144 Q 190 162 161 158" fill="none" stroke="{ink}" stroke-width="5" stroke-linecap="round"/>
  <ellipse cx="122" cy="112" rx="46" ry="12" fill="#B88055" stroke="{ink}" stroke-width="4"/>
  <path d="M 114 111 Q 122 104 130 111 Q 122 120 114 111 Z" fill="#FFF8EE"/>
  <path d="M 102 88 Q 96 74 106 64" fill="none" stroke="#D9A875" stroke-width="4.5" stroke-linecap="round"/>
  <path d="M 124 84 Q 118 68 128 56" fill="none" stroke="#D9A875" stroke-width="4.5" stroke-linecap="round"/>
  <path d="M 146 88 Q 140 74 150 64" fill="none" stroke="#D9A875" stroke-width="4.5" stroke-linecap="round"/>
'''), 256, 256)

    # 8. drone_pilot -> 无人机摄影师 (Quadcopter camera drone with sky lens)
    write_svg(JOBS_DIR / "job_drone_pilot.svg", badge_wrap("#5AA8E6", "#EBF6FF", f'''
  <line x1="76" y1="84" x2="180" y2="172" stroke="{ink}" stroke-width="6" stroke-linecap="round"/>
  <line x1="180" y1="84" x2="76" y2="172" stroke="{ink}" stroke-width="6" stroke-linecap="round"/>
  <ellipse cx="76" cy="84" rx="26" ry="9" fill="#B5E0FA" stroke="{ink}" stroke-width="3.5"/>
  <ellipse cx="180" cy="84" rx="26" ry="9" fill="#B5E0FA" stroke="{ink}" stroke-width="3.5"/>
  <ellipse cx="76" cy="172" rx="26" ry="9" fill="#B5E0FA" stroke="{ink}" stroke-width="3.5"/>
  <ellipse cx="180" cy="172" rx="26" ry="9" fill="#B5E0FA" stroke="{ink}" stroke-width="3.5"/>
  <rect x="96" y="102" width="64" height="52" rx="14" fill="#FFFFFF" stroke="{ink}" stroke-width="5"/>
  <circle cx="128" cy="128" r="16" fill="#5AA8E6" stroke="{ink}" stroke-width="4"/>
  <circle cx="123" cy="123" r="5" fill="#FFFDF8"/>
'''), 256, 256)

    # 9. parkour_coach -> 街头跑酷教练 (Winged urban sneaker & motion streaks)
    write_svg(JOBS_DIR / "job_parkour_coach.svg", badge_wrap("#56C49C", "#E8FBF4", f'''
  <path d="M 58 104 Q 90 96 116 112" fill="none" stroke="#8DE2C0" stroke-width="7" stroke-linecap="round"/>
  <path d="M 52 126 Q 84 120 108 132" fill="none" stroke="#8DE2C0" stroke-width="6" stroke-linecap="round"/>
  <path d="M 78 162 L 106 108 L 136 118 L 160 138 L 194 146 Q 204 156 192 170 L 84 170 Q 74 168 78 162 Z" fill="#56C49C" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>
  <rect x="78" y="164" width="118" height="14" rx="6" fill="#FFFDF9" stroke="{ink}" stroke-width="4"/>
  <path d="M 102 108 Q 82 72 122 86 Q 112 66 144 92" fill="#FFF8E2" stroke="{ink}" stroke-width="3.5" stroke-linejoin="round"/>
'''), 256, 256)

    # =========================================================================
    # Tier 2 Promoted Subclasses (20 Crowned Badges!)
    # =========================================================================
    # riot_guard -> riot_bulwark & riot_commander
    write_svg(JOBS_DIR / "job_riot_bulwark.svg", badge_wrap("#356EB8", "#E6F0FC", f'''
  <path d="M 128 54 L 188 76 L 182 146 Q 168 188 128 202 Q 88 188 74 146 L 68 76 Z" fill="#5C94D8" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>
  <path d="M 128 72 L 168 88 L 164 138 Q 154 168 128 180 Q 102 168 92 138 L 88 88 Z" fill="#EAF4FF" stroke="#356EB8" stroke-width="4"/>
  <rect x="118" y="92" width="20" height="62" rx="4" fill="#F4C04E" stroke="{ink}" stroke-width="3"/>
  <rect x="98" y="112" width="60" height="20" rx="4" fill="#F4C04E" stroke="{ink}" stroke-width="3"/>
''', True), 256, 256)

    write_svg(JOBS_DIR / "job_riot_commander.svg", badge_wrap("#4B86D4", "#EAF4FF", f'''
  <path d="M 74 178 L 74 74" stroke="{ink}" stroke-width="7" stroke-linecap="round"/>
  <path d="M 78 78 Q 132 62 188 86 L 170 116 L 188 144 Q 132 124 78 140 Z" fill="#6BB0F2" stroke="{ink}" stroke-width="4.5" stroke-linejoin="round"/>
  <polygon points="128,90 134,104 148,104 137,112 141,126 128,118 115,126 119,112 108,104 122,104" fill="#FAD26B" stroke="{ink}" stroke-width="2.5"/>
  <circle cx="74" cy="68" r="8" fill="#FAD26B" stroke="{ink}" stroke-width="3.5"/>
''', True), 256, 256)

    # street_blade -> blade_iaido & blade_tempest_duelist
    write_svg(JOBS_DIR / "job_blade_iaido.svg", badge_wrap("#2E86C1", "#E6F5FC", f'''
  <path d="M 56 178 Q 132 132 198 68" fill="none" stroke="#85D2F8" stroke-width="18" stroke-linecap="round" opacity="0.55"/>
  <path d="M 64 176 L 194 70 L 182 96 L 76 184 Z" fill="#FFFDF9" stroke="{ink}" stroke-width="4.5" stroke-linejoin="round"/>
  <rect x="64" y="168" width="26" height="12" rx="4" transform="rotate(-38 77 174)" fill="#F4C04E" stroke="{ink}" stroke-width="3.5"/>
  <polygon points="164,66 170,80 184,86 170,92 164,106 158,92 144,86 158,80" fill="#FAD26B"/>
''', True), 256, 256)

    write_svg(JOBS_DIR / "job_blade_tempest_duelist.svg", badge_wrap("#28A6C8", "#E6FAF9", f'''
  <path d="M 68 128 A 60 60 0 1 1 168 172" fill="none" stroke="#62D2E8" stroke-width="12" stroke-linecap="round"/>
  <path d="M 188 128 A 60 60 0 1 1 88 84" fill="none" stroke="#F496AC" stroke-width="9" stroke-linecap="round" opacity="0.85"/>
  <line x1="80" y1="176" x2="176" y2="80" stroke="{ink}" stroke-width="6" stroke-linecap="round"/>
  <line x1="80" y1="80" x2="176" y2="176" stroke="{ink}" stroke-width="6" stroke-linecap="round"/>
  <circle cx="128" cy="128" r="14" fill="#FAD26B" stroke="{ink}" stroke-width="3.5"/>
''', True), 256, 256)

    # tactical_sniper -> sniper_olympian & sniper_spotter
    write_svg(JOBS_DIR / "job_sniper_olympian.svg", badge_wrap("#26986E", "#E7F9F1", f'''
  <path d="M 96 66 Q 58 128 96 190" fill="none" stroke="#D99B4E" stroke-width="8" stroke-linecap="round"/>
  <line x1="96" y1="66" x2="96" y2="190" stroke="{ink}" stroke-width="3"/>
  <line x1="84" y1="128" x2="190" y2="128" stroke="{ink}" stroke-width="5.5" stroke-linecap="round"/>
  <polygon points="196,128 174,116 174,140" fill="#FAD26B" stroke="{ink}" stroke-width="3.5"/>
  <circle cx="154" cy="128" r="26" fill="none" stroke="#36B284" stroke-width="4" stroke-dasharray="6 4"/>
''', True), 256, 256)

    write_svg(JOBS_DIR / "job_sniper_spotter.svg", badge_wrap("#3CA68C", "#EAF9F5", f'''
  <circle cx="128" cy="128" r="56" fill="#FFFFFF" stroke="{ink}" stroke-width="4.5"/>
  <circle cx="128" cy="128" r="34" fill="#B5E8DC" stroke="#3CA68C" stroke-width="3.5"/>
  <line x1="128" y1="58" x2="128" y2="198" stroke="{ink}" stroke-width="3.5"/>
  <line x1="58" y1="128" x2="198" y2="128" stroke="{ink}" stroke-width="3.5"/>
  <circle cx="128" cy="128" r="10" fill="#F26B7A" stroke="{ink}" stroke-width="3"/>
''', True), 256, 256)

    # paramedic -> medic_icu & medic_rehab
    write_svg(JOBS_DIR / "job_medic_icu.svg", badge_wrap("#E05A7A", "#FFF0F4", f'''
  <path d="M 128 188 C 72 150 66 96 98 80 C 114 72 126 86 128 96 C 130 86 142 72 158 80 C 190 96 184 150 128 188 Z" fill="#F58CA4" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>
  <polyline points="82,130 106,130 116,106 130,152 142,122 152,130 174,130" fill="none" stroke="#FFFDF9" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>
''', True), 256, 256)

    write_svg(JOBS_DIR / "job_medic_rehab.svg", badge_wrap("#E87496", "#FFF2F7", f'''
  <circle cx="128" cy="128" r="58" fill="#FFF7FA" stroke="#E87496" stroke-width="4"/>
  <rect x="116" y="78" width="24" height="100" rx="6" fill="#6EC9A4" stroke="{ink}" stroke-width="4"/>
  <rect x="78" y="116" width="100" height="24" rx="6" fill="#6EC9A4" stroke="{ink}" stroke-width="4"/>
  <polygon points="168,74 176,92 192,94 178,106 182,124 166,114 150,124 154,106 142,94 158,92" fill="#FAD26B" stroke="{ink}" stroke-width="2.5"/>
''', True), 256, 256)

    # netrunner -> net_whitehat & net_ai_ops
    write_svg(JOBS_DIR / "job_net_whitehat.svg", badge_wrap("#6E54C8", "#F1EEFC", f'''
  <path d="M 128 60 L 180 82 L 176 140 Q 164 176 128 192 Q 92 176 80 140 L 76 82 Z" fill="#9E8AE8" stroke="{ink}" stroke-width="5"/>
  <rect x="104" y="118" width="48" height="38" rx="8" fill="#FFFDF9" stroke="{ink}" stroke-width="4"/>
  <path d="M 112 118 L 112 102 A 16 16 0 0 1 144 102 L 144 118" fill="none" stroke="{ink}" stroke-width="5"/>
  <circle cx="128" cy="136" r="6" fill="#6E54C8"/>
''', True), 256, 256)

    write_svg(JOBS_DIR / "job_net_ai_ops.svg", badge_wrap("#8062D6", "#F4F0FF", f'''
  <rect x="86" y="86" width="84" height="84" rx="14" fill="#B9A6F2" stroke="{ink}" stroke-width="5"/>
  <rect x="104" y="104" width="48" height="48" rx="8" fill="#FFFDF9" stroke="#8062D6" stroke-width="3.5"/>
  <circle cx="128" cy="128" r="14" fill="#FAD26B" stroke="{ink}" stroke-width="3.5"/>
  <g stroke="{ink}" stroke-width="5" stroke-linecap="round">
    <line x1="108" y1="68" x2="108" y2="86"/><line x1="148" y1="68" x2="148" y2="86"/>
    <line x1="108" y1="170" x2="108" y2="188"/><line x1="148" y1="170" x2="148" y2="188"/>
    <line x1="68" y1="108" x2="86" y2="108"/><line x1="68" y1="148" x2="86" y2="148"/>
    <line x1="170" y1="108" x2="188" y2="108"/><line x1="170" y1="148" x2="188" y2="148"/>
  </g>
''', True), 256, 256)

    # demolitionist -> demo_pyro & demo_strobe
    write_svg(JOBS_DIR / "job_demo_pyro.svg", badge_wrap("#E67A28", "#FFF3E8", f'''
  <path d="M 128 54 C 164 96 184 128 164 168 C 148 194 108 194 92 168 C 72 128 96 98 128 54 Z" fill="#F69448" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>
  <path d="M 128 96 C 148 122 156 144 144 166 C 136 180 120 180 112 166 C 100 144 110 122 128 96 Z" fill="#FCE07A"/>
  <circle cx="80" cy="84" r="6" fill="#F26B7A"/><circle cx="178" cy="88" r="6" fill="#6BB0F2"/>
''', True), 256, 256)

    write_svg(JOBS_DIR / "job_demo_strobe.svg", badge_wrap("#D98C26", "#FFF7E6", f'''
  <polygon points="128,60 186,166 70,166" fill="#FCE48C" opacity="0.72"/>
  <rect x="98" y="64" width="60" height="36" rx="10" fill="#70A8DE" stroke="{ink}" stroke-width="4.5"/>
  <circle cx="128" cy="144" r="24" fill="#FFFDF9" stroke="#F0A638" stroke-width="5"/>
  <polygon points="128,122 134,138 150,144 134,150 128,166 122,150 106,144 122,138" fill="#F0A638"/>
''', True), 256, 256)

    # street_brawler -> brawler_champion & brawler_mma
    write_svg(JOBS_DIR / "job_brawler_champion.svg", badge_wrap("#D83B4A", "#FFF0F2", f'''
  <path d="M 78 134 Q 128 112 178 134 L 188 168 Q 128 188 68 168 Z" fill="#F4C04E" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>
  <circle cx="128" cy="150" r="22" fill="#F26B7A" stroke="{ink}" stroke-width="4"/>
  <polygon points="128,136 133,146 144,146 135,152 138,162 128,156 118,162 121,152 112,146 123,146" fill="#FFF7D6"/>
  <path d="M 96 108 L 106 72 L 128 92 L 150 72 L 160 108 Z" fill="#F6909C" stroke="{ink}" stroke-width="4.5" stroke-linejoin="round"/>
''', True), 256, 256)

    write_svg(JOBS_DIR / "job_brawler_mma.svg", badge_wrap("#C84658", "#FFF1F3", f'''
  <circle cx="128" cy="128" r="60" fill="none" stroke="#E87484" stroke-width="8" stroke-dasharray="18 8"/>
  <path d="M 90 156 L 90 108 Q 90 80 128 80 Q 166 80 166 108 L 166 156 Z" fill="#E86676" stroke="{ink}" stroke-width="5"/>
  <line x1="94" y1="128" x2="162" y2="128" stroke="#FFFDF9" stroke-width="6"/>
  <rect x="96" y="156" width="64" height="24" rx="6" fill="#FFFDF9" stroke="{ink}" stroke-width="4.5"/>
''', True), 256, 256)

    # fixer -> fixer_roaster & fixer_negotiator
    write_svg(JOBS_DIR / "job_fixer_roaster.svg", badge_wrap("#C88424", "#FFF8EC", f'''
  <ellipse cx="128" cy="132" rx="46" ry="58" transform="rotate(-18 128 132)" fill="#9E6238" stroke="{ink}" stroke-width="5"/>
  <path d="M 110 80 Q 134 128 144 184" fill="none" stroke="#FFF4E0" stroke-width="6" stroke-linecap="round"/>
  <polygon points="174,78 180,92 194,96 180,102 174,116 168,102 154,96 168,92" fill="#FAD26B"/>
''', True), 256, 256)

    write_svg(JOBS_DIR / "job_fixer_negotiator.svg", badge_wrap("#B88830", "#FFF9EB", f'''
  <rect x="68" y="92" width="120" height="84" rx="12" fill="#EBB864" stroke="{ink}" stroke-width="5"/>
  <path d="M 104 92 L 104 76 Q 104 68 114 68 L 142 68 Q 152 68 152 76 L 152 92" fill="none" stroke="{ink}" stroke-width="5"/>
  <line x1="68" y1="128" x2="188" y2="128" stroke="{ink}" stroke-width="4"/>
  <rect x="116" y="118" width="24" height="20" rx="4" fill="#FFFDF9" stroke="{ink}" stroke-width="3.5"/>
''', True), 256, 256)

    # drone_pilot -> drone_racer & drone_surveyor
    write_svg(JOBS_DIR / "job_drone_racer.svg", badge_wrap("#2A88D6", "#E8F5FF", f'''
  <polygon points="128,58 188,164 128,140 68,164" fill="#6BB6F5" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>
  <polygon points="128,84 156,144 128,132 100,144" fill="#FFFDF9"/>
  <path d="M 70 184 L 186 184" stroke="#FAD26B" stroke-width="7" stroke-linecap="round"/>
''', True), 256, 256)

    write_svg(JOBS_DIR / "job_drone_surveyor.svg", badge_wrap("#3896B8", "#EAF8FC", f'''
  <circle cx="128" cy="128" r="60" fill="#E2F4FA" stroke="#3896B8" stroke-width="4"/>
  <circle cx="128" cy="128" r="38" fill="none" stroke="#3896B8" stroke-width="3" stroke-dasharray="6 4"/>
  <path d="M 128 128 L 176 92 A 60 60 0 0 1 184 148 Z" fill="#66C2DE" opacity="0.6"/>
  <circle cx="128" cy="128" r="10" fill="#FAD26B" stroke="{ink}" stroke-width="3.5"/>
  <circle cx="158" cy="112" r="6" fill="#F26B7A"/>
''', True), 256, 256)

    # parkour_coach -> parkour_stunt & parkour_courier
    write_svg(JOBS_DIR / "job_parkour_stunt.svg", badge_wrap("#28A67C", "#E6FAF2", f'''
  <polygon points="128,54 146,106 198,106 156,138 172,190 128,158 84,190 100,138 58,106 110,106" fill="#64D2A8" stroke="{ink}" stroke-width="4.5" stroke-linejoin="round"/>
  <circle cx="128" cy="128" r="18" fill="#FFFDF9" stroke="{ink}" stroke-width="3.5"/>
''', True), 256, 256)

    write_svg(JOBS_DIR / "job_parkour_courier.svg", badge_wrap("#3CB488", "#E9FBF4", f'''
  <path d="M 64 150 Q 112 72 194 86 Q 160 116 178 142 Q 130 144 96 184 Z" fill="#74DCA8" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>
  <path d="M 88 144 Q 124 106 168 104" fill="none" stroke="#FFFDF9" stroke-width="6" stroke-linecap="round"/>
  <circle cx="170" cy="170" r="14" fill="#FAD26B" stroke="{ink}" stroke-width="3.5"/>
''', True), 256, 256)


if __name__ == "__main__":
    gen_city_map()
    gen_bg_roster()
    gen_bg_class_hall()
    gen_bg_dojo()
    gen_bg_armory()
    gen_job_icons()
    print("ALL_GALGAME_SVGS_GENERATED")
