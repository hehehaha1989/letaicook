"""Deterministic generator for high-craft PS3-tier tactical SVG assets for Aether Foundry.

Generates 47 crisp ThorVG-compatible SVGs (zero <text> tags, matching gradient IDs):
  - 6 Class Crest Emblems:      kf_arena/assets/ui/perks/perk_<id>.svg
  - 18 Weapon Blueprint Icons:  kf_arena/assets/ui/weapons/wpn_icon_<id>.svg
  - 6 Enemy Threat Icons:       kf_arena/assets/ui/enemies/enemy_icon_<id>.svg
  - 16 Tactical UI & Mod Icons: kf_arena/assets/ui/icons/ico_<id>.svg
  - Sniper Scope Overlay:       kf_arena/assets/ui/scope_rail.svg
"""

import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
UI_DIR = os.path.join(ROOT, "assets", "ui")


def write_svg(rel_path: str, content: str) -> None:
    full = os.path.join(UI_DIR, rel_path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, "w", encoding="utf-8") as f:
        f.write(content.strip() + "\n")


def _crest_shell(accent: str, dark: str, inner_svg: str, uid: str) -> str:
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <linearGradient id="bg_{uid}" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="{dark}"/>
      <stop offset="100%" stop-color="#0a0f18"/>
    </linearGradient>
  </defs>
  <polygon points="64,6 116,32 116,92 64,122 12,92 12,32" fill="url(#bg_{uid})" stroke="{accent}" stroke-width="4.5"/>
  <polygon points="64,15 107,37 107,87 64,112 21,87 21,37" fill="none" stroke="{accent}" stroke-opacity="0.38" stroke-width="2"/>
  <path d="M22,36 L44,24 M106,36 L84,24 M22,88 L44,100 M106,88 L84,100" stroke="{accent}" stroke-width="3" stroke-linecap="round"/>
  {inner_svg}
</svg>"""


def generate_perk_crests() -> None:
    write_svg(
        "perks/perk_medic.svg",
        _crest_shell(
            "#2ef2a4", "#0f2d27",
            """
  <circle cx="64" cy="64" r="30" fill="none" stroke="#2ef2a4" stroke-width="2.5" stroke-dasharray="10 6"/>
  <rect x="54" y="34" width="20" height="60" rx="3" fill="#2ef2a4"/>
  <rect x="34" y="54" width="60" height="20" rx="3" fill="#2ef2a4"/>
  <rect x="59" y="42" width="10" height="44" rx="2" fill="#0b1f1c"/>
  <rect x="42" y="59" width="44" height="10" rx="2" fill="#0b1f1c"/>
  <circle cx="64" cy="64" r="6" fill="#d8fff0"/>
""", "med",
        ),
    )
    write_svg(
        "perks/perk_pyro.svg",
        _crest_shell(
            "#ff6e24", "#31180e",
            """
  <path d="M64,24 C78,44 92,54 88,76 C85,91 75,100 64,100 C53,100 41,90 40,74 C39,58 50,48 53,38 C56,46 60,44 64,24 Z" fill="#ff6e24"/>
  <path d="M64,46 C73,58 78,66 76,78 C74,88 69,92 64,92 C59,92 52,86 52,76 C52,66 58,58 64,46 Z" fill="#ffd147"/>
  <path d="M64,66 C69,73 70,80 64,86 C58,80 59,73 64,66 Z" fill="#fff6d6"/>
""", "pyro",
        ),
    )
    write_svg(
        "perks/perk_breacher.svg",
        _crest_shell(
            "#f5b82e", "#2d2310",
            """
  <path d="M36,36 L92,36 L88,78 L64,98 L40,78 Z" fill="#2b2f38" stroke="#f5b82e" stroke-width="3.5"/>
  <rect x="47" y="44" width="13" height="36" rx="2" fill="#e64539"/>
  <rect x="47" y="70" width="13" height="10" fill="#f5b82e"/>
  <rect x="68" y="44" width="13" height="36" rx="2" fill="#e64539"/>
  <rect x="68" y="70" width="13" height="10" fill="#f5b82e"/>
  <line x1="40" y1="60" x2="88" y2="60" stroke="#fff0b8" stroke-width="2.5" stroke-dasharray="6 4"/>
""", "br",
        ),
    )
    write_svg(
        "perks/perk_phantom.svg",
        _crest_shell(
            "#38d8ff", "#0f2436",
            """
  <path d="M30,86 L86,30 L96,34 L42,92 Z" fill="#38d8ff"/>
  <path d="M98,86 L42,30 L32,34 L86,92 Z" fill="#a8f0ff"/>
  <polygon points="64,26 76,64 64,102 52,64" fill="#0d1a26" stroke="#38d8ff" stroke-width="3"/>
  <circle cx="64" cy="64" r="8" fill="#ffffff"/>
""", "ph",
        ),
    )
    write_svg(
        "perks/perk_demo.svg",
        _crest_shell(
            "#ff8c2b", "#301c0f",
            """
  <polygon points="64,22 73,44 96,34 84,56 104,68 82,76 92,98 69,88 64,106 59,88 36,98 46,76 24,68 44,56 32,34 55,44" fill="#ff8c2b" fill-opacity="0.35" stroke="#ff8c2b" stroke-width="2.5"/>
  <rect x="48" y="48" width="32" height="40" rx="6" fill="#232a34" stroke="#ffd26e" stroke-width="3"/>
  <rect x="57" y="38" width="14" height="10" rx="2" fill="#ffd26e"/>
  <path d="M52,70 Q64,62 76,70 L76,84 Q64,86 52,84 Z" fill="#ff8c2b"/>
""", "dm",
        ),
    )
    write_svg(
        "perks/perk_marksman.svg",
        _crest_shell(
            "#f5dc48", "#292510",
            """
  <circle cx="64" cy="64" r="28" fill="none" stroke="#f5dc48" stroke-width="3.5"/>
  <circle cx="64" cy="64" r="14" fill="none" stroke="#ffffff" stroke-width="2" stroke-opacity="0.8"/>
  <line x1="22" y1="64" x2="48" y2="64" stroke="#f5dc48" stroke-width="4" stroke-linecap="round"/>
  <line x1="80" y1="64" x2="106" y2="64" stroke="#f5dc48" stroke-width="4" stroke-linecap="round"/>
  <line x1="64" y1="22" x2="64" y2="48" stroke="#f5dc48" stroke-width="4" stroke-linecap="round"/>
  <line x1="64" y1="80" x2="64" y2="106" stroke="#f5dc48" stroke-width="4" stroke-linecap="round"/>
  <circle cx="64" cy="64" r="4.5" fill="#ff4747"/>
""", "mk",
        ),
    )
    # 7. Berserker: Crossed Katana & Sawtooth Blade
    write_svg(
        "perks/perk_berserker.svg",
        _crest_shell(
            "#ff3b5c", "#330f1a",
            """
  <path d="M26,96 L94,24 L102,30 L38,100 Z" fill="#dce9f5"/>
  <path d="M32,96 L94,30" stroke="#38d8ff" stroke-width="3.5" stroke-linecap="round"/>
  <path d="M100,96 L34,26 L26,32 L88,100 Z" fill="#ff3b5c"/>
  <circle cx="64" cy="64" r="14" fill="#1b0c12" stroke="#ffd447" stroke-width="3.5"/>
  <polygon points="64,54 71,64 64,74 57,64" fill="#ff3b5c"/>
""", "bz",
        ),
    )
    # 8. Freelancer: Multi-Star Compass / Jack-of-All-Trades Emblem
    write_svg(
        "perks/perk_freelancer.svg",
        _crest_shell(
            "#a478ff", "#1f1538",
            """
  <polygon points="64,22 76,52 106,64 76,76 64,106 52,76 22,64 52,52" fill="#a478ff" fill-opacity="0.28" stroke="#a478ff" stroke-width="3.5"/>
  <polygon points="64,34 72,56 94,64 72,72 64,94 56,72 34,64 56,56" fill="#e0d0ff"/>
  <circle cx="64" cy="64" r="10" fill="#171029" stroke="#ffd447" stroke-width="3"/>
""", "fl",
        ),
    )
    # 9. Engineer: Armored Twin-Barrel Sentry Turret + Gear Ring
    write_svg(
        "perks/perk_engineer.svg",
        _crest_shell(
            "#ffb020", "#2f220c",
            """
  <circle cx="64" cy="64" r="32" fill="none" stroke="#ffb020" stroke-width="4" stroke-dasharray="10 7"/>
  <rect x="42" y="48" width="44" height="24" rx="5" fill="#2a323e" stroke="#ffb020" stroke-width="3"/>
  <rect x="78" y="51" width="24" height="6" rx="2" fill="#dce9f5"/>
  <rect x="78" y="61" width="24" height="6" rx="2" fill="#dce9f5"/>
  <circle cx="58" cy="60" r="6" fill="#38d8ff"/>
  <path d="M50,72 L38,94 M78,72 L90,94 M64,72 L64,96" stroke="#ffb020" stroke-width="4.5" stroke-linecap="round"/>
""", "eng",
        ),
    )
    # 10. Strider (Out-of-Lore): Neon Running Sneaker + Pedometer Speed Bolts!
    write_svg(
        "perks/perk_strider.svg",
        _crest_shell(
            "#ff38aa", "#320c28",
            """
  <path d="M24,42 L48,42 M18,56 L42,56 M24,70 L46,70" stroke="#48ff6a" stroke-width="4" stroke-linecap="round"/>
  <path d="M40,76 C44,56 54,44 64,46 C72,48 76,58 92,62 C102,65 104,76 98,82 L40,82 Z" fill="#ff38aa" stroke="#ffffff" stroke-width="3"/>
  <rect x="38" y="80" width="64" height="9" rx="4" fill="#48ff6a"/>
  <path d="M62,56 L76,56 M66,64 L80,64" stroke="#ffffff" stroke-width="3" stroke-linecap="round"/>
  <polygon points="84,22 72,40 82,40 76,54 96,34 85,34" fill="#ffd447"/>
""", "str",
        ),
    )


def _wpn_svg(body_svg: str, accent: str) -> str:
    # Unified gradient IDs: #m_metal (bright gunmetal steel) and #d_poly (dark polymer)
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 220 96" width="220" height="96">
  <defs>
    <linearGradient id="m_metal" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#c4d6eb"/>
      <stop offset="48%" stop-color="#6f849c"/>
      <stop offset="100%" stop-color="#364456"/>
    </linearGradient>
    <linearGradient id="d_poly" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#516278"/>
      <stop offset="100%" stop-color="#222b38"/>
    </linearGradient>
  </defs>
  <rect x="2" y="2" width="216" height="92" rx="7" fill="#0d1520" fill-opacity="0.72" stroke="{accent}" stroke-opacity="0.32" stroke-width="1.5"/>
  <line x1="12" y1="48" x2="208" y2="48" stroke="{accent}" stroke-opacity="0.09" stroke-width="1"/>
  <line x1="110" y1="8" x2="110" y2="88" stroke="{accent}" stroke-opacity="0.09" stroke-width="1"/>
  <g stroke="#dce9f7" stroke-opacity="0.35" stroke-width="1.0">
    {body_svg}
  </g>
</svg>"""


def generate_weapon_icons() -> None:
    specs = {
        "med_dart_pistol": ("#2ef2a4", """
  <path d="M52,38 L156,38 L160,53 L88,53 L75,83 L52,80 L63,53 L48,48 Z" fill="url(#m_metal)"/>
  <path d="M62,53 L82,53 L74,78 L56,76 Z" fill="url(#d_poly)"/>
  <rect x="156" y="42" width="26" height="7" rx="2" fill="#e0edf8"/>
  <rect x="84" y="29" width="48" height="8" rx="3" fill="#2ef2a4"/>
  <rect x="94" y="53" width="44" height="5" rx="2" fill="#2ef2a4"/>
"""),
        "hand_flamer": ("#ff6e24", """
  <path d="M40,36 L128,36 L128,58 L76,58 L64,84 L46,81 L55,58 L40,56 Z" fill="url(#d_poly)"/>
  <rect x="46" y="34" width="76" height="9" rx="2" fill="url(#m_metal)"/>
  <rect x="128" y="42" width="52" height="11" fill="url(#m_metal)"/>
  <polygon points="180,38 202,32 202,62 180,56" fill="#d9a13b"/>
  <rect x="78" y="58" width="52" height="20" rx="8" fill="#c9481a"/>
  <rect x="88" y="65" width="32" height="6" rx="2" fill="#ff9e38"/>
  <circle cx="194" cy="28" r="5" fill="#ffd24c"/>
"""),
        "pocket_shotgun": ("#f5b82e", """
  <path d="M36,58 L74,40 L94,40 L94,58 L64,62 L44,81 L32,74 Z" fill="#9a5c36"/>
  <rect x="86" y="36" width="46" height="20" rx="2" fill="url(#d_poly)"/>
  <rect x="132" y="36" width="58" height="9" rx="2" fill="url(#m_metal)"/>
  <rect x="132" y="46" width="58" height="9" rx="2" fill="url(#m_metal)"/>
  <rect x="126" y="55" width="36" height="9" rx="2" fill="#9a5c36"/>
  <rect x="182" y="31" width="7" height="5" fill="#ff4747"/>
"""),
        "twin_tactical_pistols": ("#38d8ff", """
  <g transform="translate(-14,-8)">
    <path d="M52,36 L144,36 L148,50 L84,50 L74,77 L55,75 L64,50 L49,46 Z" fill="url(#d_poly)"/>
    <rect x="144" y="38" width="18" height="9" rx="2" fill="#d9a13b"/>
    <rect x="72" y="33" width="56" height="3.5" fill="#38d8ff"/>
  </g>
  <g transform="translate(22,12)">
    <path d="M52,36 L144,36 L148,50 L84,50 L74,77 L55,75 L64,50 L49,46 Z" fill="url(#m_metal)"/>
    <rect x="144" y="38" width="18" height="9" rx="2" fill="#d9a13b"/>
    <rect x="72" y="33" width="56" height="3.5" fill="#38d8ff"/>
  </g>
"""),
        "micro_grenade_pistol": ("#ff8c2b", """
  <path d="M44,44 L112,44 L112,62 L74,62 L63,84 L46,81 L55,62 Z" fill="#647a50"/>
  <rect x="102" y="32" width="78" height="24" rx="4" fill="url(#m_metal)"/>
  <rect x="172" y="30" width="14" height="28" rx="2" fill="#d9a13b"/>
  <rect x="76" y="24" width="11" height="18" fill="#ff8c2b"/>
"""),
        "heavy_revolver": ("#f5dc48", """
  <path d="M40,58 L74,38 L124,38 L124,56 L78,56 L61,84 L42,80 Z" fill="url(#m_metal)"/>
  <rect x="82" y="35" width="30" height="24" rx="5" fill="#d9a13b"/>
  <rect x="124" y="36" width="70" height="11" rx="2" fill="url(#m_metal)"/>
  <rect x="124" y="47" width="48" height="8" fill="url(#d_poly)"/>
  <rect x="92" y="30" width="60" height="4.5" fill="#f5dc48"/>
"""),
        "desert_cannon": ("#ff6e54", """
  <path d="M46,35 L168,35 L176,53 L88,53 L74,84 L50,81 L63,53 Z" fill="url(#m_metal)"/>
  <polygon points="154,35 188,35 183,53 154,53" fill="#d9a13b"/>
  <rect x="72" y="24" width="28" height="11" rx="2" fill="url(#d_poly)"/>
  <circle cx="94" cy="29.5" r="3" fill="#ff4747"/>
"""),
        "auto_machine_pistol": ("#38d8ff", """
  <path d="M42,36 L130,36 L132,52 L82,52 L72,74 L54,72 L63,52 Z" fill="url(#d_poly)"/>
  <rect x="52" y="36" width="76" height="8" fill="url(#m_metal)"/>
  <rect x="65" y="64" width="12" height="24" rx="2" transform="rotate(14 65 64)" fill="#8aa1ba"/>
  <rect x="130" y="38" width="60" height="13" rx="4" fill="#323f52"/>
  <rect x="108" y="52" width="24" height="6" rx="2" fill="#38d8ff"/>
"""),
        "vector_smg": ("#38d8ff", """
  <rect x="16" y="36" width="42" height="13" rx="3" fill="url(#d_poly)"/>
  <path d="M54,33 L168,33 L168,53 L126,53 L118,69 L94,69 L98,53 L72,53 L64,77 L48,75 Z" fill="url(#m_metal)"/>
  <rect x="116" y="56" width="13" height="33" rx="2" transform="rotate(16 116 56)" fill="#9ab2cc"/>
  <rect x="168" y="37" width="30" height="8" fill="url(#m_metal)"/>
  <rect x="90" y="22" width="34" height="11" rx="2" fill="url(#d_poly)"/>
  <rect x="76" y="39" width="70" height="4.5" fill="#38d8ff"/>
"""),
        "med_smg": ("#2ef2a4", """
  <rect x="18" y="38" width="42" height="13" rx="3" fill="url(#d_poly)"/>
  <path d="M56,33 L168,33 L168,54 L76,54 L66,77 L50,75 Z" fill="#dce9f5"/>
  <rect x="114" y="54" width="13" height="29" rx="2" transform="rotate(12 114 54)" fill="#2ef2a4"/>
  <rect x="102" y="24" width="58" height="8" rx="3" fill="#2ef2a4"/>
  <rect x="168" y="39" width="30" height="8" fill="url(#m_metal)"/>
"""),
        "tactical_ar": ("#6cb4ff", """
  <path d="M12,37 L58,35 L58,54 L12,61 Z" fill="url(#d_poly)"/>
  <rect x="58" y="33" width="110" height="19" rx="2" fill="url(#m_metal)"/>
  <rect x="168" y="38" width="42" height="7" fill="url(#m_metal)"/>
  <path d="M108,52 L123,52 L129,81 L114,83 Z" fill="#647a50"/>
  <path d="M68,52 L83,52 L74,77 L59,75 Z" fill="url(#d_poly)"/>
  <rect x="80" y="22" width="30" height="11" rx="2" fill="url(#d_poly)"/>
  <rect x="100" y="24" width="6" height="7" fill="#38d8ff"/>
"""),
        "incendiary_carbine": ("#ff6e24", """
  <path d="M12,37 L58,35 L58,54 L12,61 Z" fill="url(#d_poly)"/>
  <rect x="58" y="33" width="66" height="19" rx="2" fill="url(#m_metal)"/>
  <rect x="124" y="33" width="46" height="19" rx="3" fill="#d9531e"/>
  <rect x="170" y="38" width="38" height="8" fill="url(#m_metal)"/>
  <rect x="118" y="54" width="42" height="15" rx="6" fill="#ff9e36"/>
  <path d="M68,52 L83,52 L74,77 L59,75 Z" fill="url(#d_poly)"/>
"""),
        "pump_shotgun": ("#f5b82e", """
  <path d="M12,48 L66,37 L78,37 L78,54 L54,57 L16,69 Z" fill="#9a5c36"/>
  <rect x="76" y="35" width="54" height="17" rx="2" fill="url(#d_poly)"/>
  <rect x="130" y="35" width="78" height="8" fill="url(#m_metal)"/>
  <rect x="130" y="45" width="66" height="6" fill="url(#d_poly)"/>
  <rect x="138" y="46" width="36" height="12" rx="3" fill="#9a5c36"/>
"""),
        "auto_shotgun": ("#f5dc48", """
  <path d="M14,35 L60,35 L60,59 L14,63 Z" fill="url(#d_poly)"/>
  <rect x="60" y="31" width="110" height="23" rx="3" fill="url(#m_metal)"/>
  <rect x="170" y="36" width="38" height="10" fill="url(#m_metal)"/>
  <circle cx="112" cy="69" r="19" fill="#d9a13b" stroke="#1e2530" stroke-width="3"/>
  <circle cx="112" cy="69" r="7" fill="#1e2530"/>
  <rect x="84" y="26" width="68" height="4.5" fill="#f5dc48"/>
"""),
        "rail_sniper": ("#38d8ff", """
  <path d="M10,39 L52,37 L52,56 L10,61 Z" fill="url(#d_poly)"/>
  <rect x="52" y="35" width="84" height="17" rx="2" fill="url(#m_metal)"/>
  <rect x="136" y="35" width="74" height="5.5" fill="#b4cae2"/>
  <rect x="136" y="46.5" width="74" height="5.5" fill="#b4cae2"/>
  <rect x="130" y="41.5" width="76" height="4" fill="#38d8ff"/>
  <rect x="66" y="20" width="62" height="11" rx="4" fill="url(#d_poly)"/>
  <rect x="124" y="21" width="6" height="9" fill="#38d8ff"/>
  <path d="M64,52 L77,52 L70,75 L57,73 Z" fill="url(#d_poly)"/>
"""),
        "dmr_marksman": ("#8cc464", """
  <path d="M10,39 L56,35 L56,54 L10,61 Z" fill="#647a50"/>
  <rect x="56" y="34" width="90" height="18" rx="2" fill="#647a50"/>
  <rect x="146" y="38" width="64" height="7" fill="url(#m_metal)"/>
  <rect x="102" y="52" width="16" height="23" rx="2" fill="url(#d_poly)"/>
  <rect x="74" y="22" width="48" height="10" rx="3" fill="url(#d_poly)"/>
  <path d="M64,52 L77,52 L70,75 L57,73 Z" fill="url(#d_poly)"/>
"""),
        "rpg_launcher": ("#ff4d42", """
  <rect x="16" y="37" width="144" height="21" rx="5" fill="#647a50"/>
  <rect x="12" y="33" width="18" height="29" rx="3" fill="url(#d_poly)"/>
  <rect x="146" y="33" width="14" height="29" rx="3" fill="#d9a13b"/>
  <polygon points="160,35 210,47.5 160,60" fill="#ff4d42"/>
  <path d="M84,58 L98,58 L92,81 L78,79 Z" fill="url(#d_poly)"/>
  <rect x="106" y="25" width="24" height="12" rx="2" fill="url(#d_poly)"/>
"""),
        "plasma_cryo_cannon": ("#38d8ff", """
  <path d="M16,39 L60,37 L60,60 L16,63 Z" fill="url(#d_poly)"/>
  <rect x="58" y="29" width="108" height="31" rx="6" fill="#dce9f5"/>
  <rect x="84" y="35" width="64" height="19" rx="8" fill="#38d8ff"/>
  <rect x="166" y="35" width="32" height="19" rx="4" fill="url(#m_metal)"/>
  <circle cx="198" cy="44.5" r="8" fill="#8cf0ff"/>
  <path d="M66,60 L82,60 L74,81 L60,79 Z" fill="url(#d_poly)"/>
"""),
        "katana_blade": ("#38d8ff", """
  <rect x="14" y="47" width="46" height="10" rx="2" fill="url(#d_poly)"/>
  <rect x="58" y="34" width="9" height="36" rx="3" fill="#d9a13b"/>
  <path d="M67,44 L196,38 L210,46 L194,55 L67,56 Z" fill="url(#m_metal)"/>
  <line x1="68" y1="54" x2="196" y2="51" stroke="#38d8ff" stroke-width="3.5"/>
"""),
        "fire_axe": ("#ff3b5c", """
  <rect x="14" y="45" width="150" height="11" rx="3" fill="#9a5c36"/>
  <rect x="14" y="44" width="48" height="13" rx="2" fill="url(#d_poly)"/>
  <path d="M144,34 L176,34 L196,68 C178,80 154,78 142,66 Z" fill="#d93829"/>
  <path d="M148,66 C162,74 180,74 192,65" fill="none" stroke="#dce9f5" stroke-width="4"/>
  <polygon points="154,34 166,16 172,34" fill="url(#m_metal)"/>
"""),
        "industrial_chainsaw": ("#ff6e24", """
  <rect x="20" y="30" width="68" height="38" rx="6" fill="#d93829"/>
  <path d="M36,30 C36,16 74,16 74,30" fill="none" stroke="#9ab2cc" stroke-width="5"/>
  <rect x="88" y="38" width="112" height="22" rx="10" fill="url(#m_metal)"/>
  <rect x="102" y="45" width="76" height="8" rx="2" fill="#ff9e36"/>
  <circle cx="192" cy="49" r="9" fill="#d9a13b"/>
"""),
        "tactical_carbine_pistol": ("#a478ff", """
  <path d="M46,36 L158,36 L162,52 L88,52 L75,82 L52,80 L64,52 L44,48 Z" fill="url(#m_metal)"/>
  <rect x="158" y="40" width="26" height="8" rx="2" fill="#d9a13b"/>
  <rect x="92" y="52" width="44" height="8" rx="2" fill="url(#d_poly)"/>
  <rect x="76" y="25" width="32" height="10" rx="2" fill="url(#d_poly)"/>
  <rect x="82" y="33" width="58" height="3.5" fill="#ffd447"/>
"""),
        "rotary_minigun": ("#f5b82e", """
  <rect x="20" y="32" width="64" height="34" rx="6" fill="url(#d_poly)"/>
  <path d="M32,32 C32,16 70,16 70,32" fill="none" stroke="#9ab2cc" stroke-width="5"/>
  <rect x="44" y="64" width="38" height="20" rx="4" fill="#647a50"/>
  <rect x="84" y="36" width="120" height="6" fill="url(#m_metal)"/>
  <rect x="84" y="46" width="120" height="6" fill="url(#m_metal)"/>
  <rect x="84" y="56" width="120" height="6" fill="url(#m_metal)"/>
  <rect x="136" y="32" width="10" height="34" fill="#d9a13b"/>
  <rect x="184" y="32" width="10" height="34" fill="url(#d_poly)"/>
"""),
        "arc_tesla_rifle": ("#38d8ff", """
  <path d="M12,38 L56,36 L56,56 L12,62 Z" fill="url(#d_poly)"/>
  <rect x="56" y="32" width="84" height="24" rx="4" fill="#dce9f5"/>
  <rect x="116" y="37" width="46" height="14" rx="4" fill="#38d8ff"/>
  <rect x="156" y="34" width="46" height="6" fill="#d9a13b"/>
  <rect x="156" y="48" width="46" height="6" fill="#d9a13b"/>
  <circle cx="202" cy="44" r="7" fill="#38d8ff"/>
  <rect x="92" y="56" width="20" height="22" rx="3" fill="#38d8ff"/>
"""),
        "rivet_wrench_gun": ("#ffb020", """
  <path d="M44,34 L144,34 L144,58 L84,58 L72,84 L50,81 L62,58 L44,54 Z" fill="#e69e18"/>
  <rect x="54" y="28" width="80" height="9" rx="2" fill="url(#d_poly)"/>
  <rect x="144" y="38" width="46" height="11" rx="2" fill="url(#m_metal)"/>
  <rect x="152" y="36" width="20" height="15" rx="2" fill="#38d8ff"/>
  <path d="M148,54 L196,52 L202,64 L184,68 L178,61 L148,62 Z" fill="#c4d6eb"/>
  <rect x="92" y="58" width="24" height="22" rx="2" transform="rotate(-14 92 58)" fill="#d9a13b"/>
"""),
        "smart_pulse_lmg": ("#ffb020", """
  <path d="M12,37 L56,35 L56,56 L12,62 Z" fill="url(#d_poly)"/>
  <rect x="56" y="30" width="86" height="26" rx="3" fill="url(#m_metal)"/>
  <rect x="142" y="32" width="46" height="22" rx="3" fill="#e69e18"/>
  <rect x="188" y="39" width="24" height="8" fill="url(#m_metal)"/>
  <rect x="94" y="56" width="38" height="28" rx="4" fill="#5e764e"/>
  <rect x="86" y="20" width="38" height="11" rx="2" fill="url(#d_poly)"/>
  <rect x="74" y="40" width="60" height="4.5" fill="#38d8ff"/>
"""),
        "selfie_power_stick": ("#ff38aa", """
  <rect x="14" y="45" width="44" height="10" rx="4" fill="#ff38aa"/>
  <rect x="58" y="47" width="112" height="6" rx="2" fill="url(#m_metal)"/>
  <circle cx="184" cy="48" r="24" fill="none" stroke="#ff38aa" stroke-width="6"/>
  <circle cx="184" cy="48" r="27" fill="none" stroke="#ffffff" stroke-width="1.5"/>
  <rect x="172" y="35" width="24" height="26" rx="3" fill="#161e2b" stroke="#dce9f5" stroke-width="1.5"/>
  <rect x="175" y="38" width="18" height="20" rx="2" fill="#48ff6a"/>
"""),
        "boombox_woofer": ("#ff38aa", """
  <path d="M56,28 C56,14 164,14 164,28" fill="none" stroke="#ffd447" stroke-width="6" stroke-linecap="round"/>
  <rect x="30" y="28" width="160" height="54" rx="7" fill="url(#d_poly)" stroke="#c4d6eb" stroke-width="2"/>
  <circle cx="64" cy="55" r="20" fill="#18202c" stroke="#ff38aa" stroke-width="4"/>
  <circle cx="64" cy="55" r="7" fill="#38475c"/>
  <circle cx="156" cy="55" r="20" fill="#18202c" stroke="#38d8ff" stroke-width="4"/>
  <circle cx="156" cy="55" r="7" fill="#38475c"/>
  <rect x="94" y="36" width="32" height="10" rx="2" fill="#48ff6a"/>
  <rect x="94" y="52" width="32" height="22" rx="3" fill="#0f1520" stroke="#9ab2cc" stroke-width="1.5"/>
"""),
    }
    for wid, (accent, svg_body) in specs.items():
        write_svg(f"weapons/wpn_icon_{wid}.svg", _wpn_svg(svg_body, accent))


def generate_enemy_icons() -> None:
    enemies = {
        "drone_swarmer": ("#ff4a42", """
  <ellipse cx="32" cy="34" rx="14" ry="10" fill="#2c3544" stroke="#ff4a42" stroke-width="2.5"/>
  <circle cx="32" cy="34" r="5" fill="#ff4a42"/>
  <path d="M18,32 L8,46 M22,38 L14,54 M46,32 L56,46 M42,38 L50,54" stroke="#9ab0c8" stroke-width="3" stroke-linecap="round"/>
"""),
        "riot_walker": ("#f5a028", """
  <rect x="20" y="14" width="24" height="18" rx="4" fill="#2e3848" stroke="#f5a028" stroke-width="2.5"/>
  <rect x="24" y="20" width="16" height="5" fill="#ff4242"/>
  <rect x="14" y="34" width="36" height="22" rx="4" fill="#465568"/>
  <rect x="20" y="38" width="24" height="12" fill="#f5a028"/>
"""),
        "plasma_spitter": ("#38d8ff", """
  <circle cx="32" cy="22" r="10" fill="#283444" stroke="#38d8ff" stroke-width="2.5"/>
  <rect x="26" y="20" width="12" height="4" fill="#38d8ff"/>
  <polygon points="18,34 46,34 40,56 24,56" fill="#44566c"/>
  <circle cx="50" cy="40" r="6" fill="#38d8ff"/>
"""),
        "cloak_stalker": ("#c64aff", """
  <polygon points="32,10 44,30 32,36 20,30" fill="#312442" stroke="#c64aff" stroke-width="2.5"/>
  <line x1="24" y1="24" x2="40" y2="24" stroke="#c64aff" stroke-width="3"/>
  <path d="M12,52 L28,36 L36,36 L52,52" fill="none" stroke="#c64aff" stroke-width="3.5" stroke-linecap="round"/>
"""),
        "furnace_charger": ("#ff6e24", """
  <rect x="10" y="20" width="44" height="34" rx="6" fill="#4a2a20" stroke="#ff6e24" stroke-width="3"/>
  <rect x="20" y="30" width="24" height="16" rx="3" fill="#ff6e24"/>
  <rect x="22" y="10" width="20" height="12" rx="3" fill="#252c36" stroke="#ffd24c" stroke-width="2"/>
"""),
        "colossus_boss": ("#ffd447", """
  <polygon points="16,22 24,10 32,18 40,10 48,22 46,34 18,34" fill="#ffd447"/>
  <rect x="22" y="24" width="20" height="6" fill="#ff3333"/>
  <rect x="10" y="36" width="44" height="22" rx="5" fill="#262f3e" stroke="#ff4d42" stroke-width="3"/>
  <circle cx="32" cy="47" r="7" fill="#ff3333"/>
"""),
    }
    for eid, (accent, inner) in enemies.items():
        write_svg(
            f"enemies/enemy_icon_{eid}.svg",
            f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">
  <rect x="2" y="2" width="60" height="60" rx="10" fill="#0d131d" stroke="{accent}" stroke-width="2"/>
  {inner}
</svg>""",
        )


def generate_ui_icons() -> None:
    icons = {
        "hp": '<rect x="26" y="12" width="12" height="40" rx="2" fill="#2ef2a4"/><rect x="12" y="26" width="40" height="12" rx="2" fill="#2ef2a4"/>',
        "armor": '<path d="M32,10 L52,18 L48,40 L32,54 L16,40 L12,18 Z" fill="#38d8ff" fill-opacity="0.25" stroke="#38d8ff" stroke-width="4"/>',
        "ammo": '<rect x="16" y="22" width="8" height="28" rx="2" fill="#f5b82e"/><polygon points="16,22 20,12 24,22" fill="#ffe18c"/><rect x="28" y="22" width="8" height="28" rx="2" fill="#f5b82e"/><polygon points="28,22 32,12 36,22" fill="#ffe18c"/><rect x="40" y="22" width="8" height="28" rx="2" fill="#f5b82e"/><polygon points="40,22 44,12 48,22" fill="#ffe18c"/>',
        # Pure vector $ path (no <text> tag so ThorVG renders it crisply!)
        "cash": '<circle cx="32" cy="32" r="23" fill="#2ef2a4" fill-opacity="0.16" stroke="#2ef2a4" stroke-width="3.5"/><line x1="32" y1="13" x2="32" y2="51" stroke="#2ef2a4" stroke-width="3.8" stroke-linecap="round"/><path d="M41,22 C41,17 23,17 23,24 C23,31 41,30 41,39 C41,46 23,46 23,40" fill="none" stroke="#2ef2a4" stroke-width="4" stroke-linecap="round"/>',
        "core": '<polygon points="32,8 54,32 32,56 10,32" fill="#ffd447" fill-opacity="0.25" stroke="#ffd447" stroke-width="4"/><polygon points="32,18 44,32 32,46 20,32" fill="#ffd447"/>',
        "reload": '<path d="M48,32 A16,16 0 1,1 42,19" fill="none" stroke="#38d8ff" stroke-width="4.5" stroke-linecap="round"/><polygon points="48,12 48,26 35,23" fill="#38d8ff"/>',
        "speed": '<polygon points="36,10 16,35 30,35 26,54 48,28 34,28" fill="#38d8ff"/>',
        "discount": '<polygon points="14,32 34,12 52,12 52,30 32,50" fill="none" stroke="#f5b82e" stroke-width="4"/><circle cx="43" cy="21" r="3.5" fill="#f5b82e"/>',
        "exchange": '<path d="M12,24 L46,24 M38,16 L48,24 L38,32 M52,40 L18,40 M26,32 L16,40 L26,48" fill="none" stroke="#ffd447" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>',
        "syringe": '<line x1="14" y1="50" x2="26" y2="38" stroke="#d0f5e8" stroke-width="3.5"/><rect x="24" y="16" width="16" height="28" rx="3" transform="rotate(45 32 30)" fill="#2ef2a4"/>',
        "flask": '<rect x="18" y="20" width="28" height="32" rx="6" fill="#ff8c2b" fill-opacity="0.3" stroke="#ff8c2b" stroke-width="3.5"/><rect x="26" y="11" width="12" height="9" rx="2" fill="#ffd447"/>',
        "headshot": '<circle cx="32" cy="32" r="18" fill="none" stroke="#ffd447" stroke-width="3.5"/><line x1="8" y1="32" x2="22" y2="32" stroke="#ffd447" stroke-width="3.5"/><line x1="42" y1="32" x2="56" y2="32" stroke="#ffd447" stroke-width="3.5"/><line x1="32" y1="8" x2="32" y2="22" stroke="#ffd447" stroke-width="3.5"/><line x1="32" y1="42" x2="32" y2="56" stroke="#ffd447" stroke-width="3.5"/><circle cx="32" cy="32" r="4.5" fill="#ff4747"/>',
        "mod_barrel": '<rect x="10" y="24" width="44" height="16" rx="3" fill="#ff8c2b" fill-opacity="0.3" stroke="#ff8c2b" stroke-width="3.5"/><line x1="16" y1="32" x2="48" y2="32" stroke="#ffffff" stroke-width="3"/>',
        "mod_magazine": '<path d="M22,12 L42,12 L46,50 L26,52 Z" fill="#f5b82e" fill-opacity="0.3" stroke="#f5b82e" stroke-width="3.5"/><line x1="27" y1="24" x2="41" y2="24" stroke="#f5b82e" stroke-width="3"/><line x1="28" y1="36" x2="42" y2="36" stroke="#f5b82e" stroke-width="3"/>',
        "mod_optic": '<rect x="12" y="20" width="40" height="24" rx="6" fill="#38d8ff" fill-opacity="0.2" stroke="#38d8ff" stroke-width="3.5"/><circle cx="32" cy="32" r="6" fill="none" stroke="#38d8ff" stroke-width="2.5"/><circle cx="32" cy="32" r="2" fill="#ff4747"/>',
        "mod_core": '<polygon points="32,10 52,22 52,42 32,54 12,42 12,22" fill="#c64aff" fill-opacity="0.25" stroke="#c64aff" stroke-width="3.5"/><circle cx="32" cy="32" r="8" fill="#ffffff"/>',
        "grenade": '<rect x="20" y="20" width="24" height="32" rx="7" fill="#ff8c2b" fill-opacity="0.28" stroke="#ff8c2b" stroke-width="3.5"/><line x1="20" y1="32" x2="44" y2="32" stroke="#ffd447" stroke-width="3"/><line x1="20" y1="42" x2="44" y2="42" stroke="#ffd447" stroke-width="3"/><rect x="26" y="11" width="12" height="9" rx="2" fill="#9cb2cc"/><circle cx="17" cy="15" r="5" fill="none" stroke="#dce9f7" stroke-width="2.5"/>',
        "turret": '<rect x="14" y="16" width="28" height="18" rx="4" fill="#ffb020" fill-opacity="0.3" stroke="#ffb020" stroke-width="3.5"/><rect x="42" y="20" width="14" height="4" fill="#dce9f5"/><rect x="42" y="26" width="14" height="4" fill="#dce9f5"/><circle cx="26" cy="25" r="4" fill="#38d8ff"/><path d="M22,34 L12,54 M34,34 L44,54 M28,34 L28,54" stroke="#ffb020" stroke-width="3.5" stroke-linecap="round"/>',
        "steps": '<path d="M12,42 C16,24 24,18 32,20 C40,22 44,30 54,34 L54,46 L12,46 Z" fill="#ff38aa" fill-opacity="0.35" stroke="#ff38aa" stroke-width="3.5"/><rect x="10" y="45" width="46" height="7" rx="3" fill="#48ff6a"/>',
    }
    for name, inner in icons.items():
        write_svg(
            f"icons/ico_{name}.svg",
            f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">
  {inner}
</svg>""",
        )

    write_svg(
        "scope_rail.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 900" width="1600" height="900">
  <defs>
    <radialGradient id="sc_vig" cx="50%" cy="50%" r="48%">
      <stop offset="68%" stop-color="#000000" stop-opacity="0"/>
      <stop offset="76%" stop-color="#05080f" stop-opacity="0.92"/>
      <stop offset="100%" stop-color="#020408" stop-opacity="0.99"/>
    </radialGradient>
  </defs>
  <rect width="1600" height="900" fill="url(#sc_vig)"/>
  <circle cx="800" cy="450" r="325" fill="none" stroke="#38d8ff" stroke-width="3" stroke-opacity="0.75"/>
  <circle cx="800" cy="450" r="180" fill="none" stroke="#38d8ff" stroke-width="1.5" stroke-opacity="0.35" stroke-dasharray="14 10"/>
  <line x1="475" y1="450" x2="770" y2="450" stroke="#38d8ff" stroke-width="2"/>
  <line x1="830" y1="450" x2="1125" y2="450" stroke="#38d8ff" stroke-width="2"/>
  <line x1="800" y1="125" x2="800" y2="420" stroke="#38d8ff" stroke-width="2"/>
  <line x1="800" y1="480" x2="800" y2="775" stroke="#38d8ff" stroke-width="2"/>
  <circle cx="800" cy="450" r="3.5" fill="#ff3b3b"/>
</svg>""",
    )


def generate_map_blueprints() -> None:
    # 1. Foundry Atrium Expansion (84x84m): Dual Catwalks + North Cross-Bridge + Central Reactor
    write_svg(
        "maps/map_foundry_atrium.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 220 120" width="220" height="120">
  <rect x="2" y="2" width="216" height="116" rx="7" fill="#0d141e" stroke="#ff9428" stroke-width="2"/>
  <rect x="48" y="10" width="124" height="100" rx="3" fill="#151f2d" stroke="#536882" stroke-width="2"/>
  <rect x="52" y="28" width="22" height="58" rx="2" fill="#2c3d52" stroke="#ff6e24" stroke-width="1.5"/>
  <rect x="146" y="28" width="22" height="58" rx="2" fill="#2c3d52" stroke="#f5b82e" stroke-width="1.5"/>
  <rect x="74" y="30" width="72" height="11" rx="2" fill="#2c3d52" stroke="#38d8ff" stroke-width="1.5"/>
  <circle cx="110" cy="64" r="11" fill="#102938" stroke="#38d8ff" stroke-width="2.5"/>
  <circle cx="110" cy="64" r="5" fill="#38d8ff"/>
  <polygon points="110,14 115,19 110,24 105,19" fill="#2ef2a4"/>
  <circle cx="78" cy="64" r="3.5" fill="#a478ff"/>
  <circle cx="142" cy="64" r="3.5" fill="#a478ff"/>
</svg>""",
    )
    # 2. Cryo-Core Vault (92x92m): 4 Corner Mezzanines + Central Cryo Silo + 4 Jump Pads
    write_svg(
        "maps/map_cryo_vault.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 220 120" width="220" height="120">
  <rect x="2" y="2" width="216" height="116" rx="7" fill="#0a1826" stroke="#38d8ff" stroke-width="2"/>
  <rect x="46" y="10" width="128" height="100" rx="3" fill="#132c42" stroke="#64b8e6" stroke-width="2"/>
  <rect x="50" y="14" width="28" height="28" rx="3" fill="#245072" stroke="#38d8ff" stroke-width="1.5"/>
  <rect x="142" y="14" width="28" height="28" rx="3" fill="#245072" stroke="#38d8ff" stroke-width="1.5"/>
  <rect x="50" y="78" width="28" height="28" rx="3" fill="#245072" stroke="#38d8ff" stroke-width="1.5"/>
  <rect x="142" y="78" width="28" height="28" rx="3" fill="#245072" stroke="#38d8ff" stroke-width="1.5"/>
  <rect x="54" y="42" width="10" height="36" fill="#1d4260"/>
  <rect x="156" y="42" width="10" height="36" fill="#1d4260"/>
  <circle cx="110" cy="60" r="15" fill="none" stroke="#38d8ff" stroke-width="1.5" stroke-dasharray="5 3"/>
  <circle cx="110" cy="60" r="9" fill="#38d8ff"/>
  <circle cx="88" cy="42" r="3" fill="#a478ff"/>
  <circle cx="132" cy="42" r="3" fill="#a478ff"/>
  <circle cx="88" cy="78" r="3" fill="#a478ff"/>
  <circle cx="132" cy="78" r="3" fill="#a478ff"/>
</svg>""",
    )
    # 3. Skybridge Transit Terminal (108x68m): Long Maglev Tracks + 4 Parked Trains + Central Concourse
    write_svg(
        "maps/map_skybridge_transit.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 220 120" width="220" height="120">
  <rect x="2" y="2" width="216" height="116" rx="7" fill="#1c1124" stroke="#b66eff" stroke-width="2"/>
  <rect x="14" y="16" width="192" height="88" rx="4" fill="#261b30" stroke="#ff9428" stroke-width="2"/>
  <line x1="18" y1="34" x2="202" y2="34" stroke="#ff8424" stroke-width="2" stroke-dasharray="8 4"/>
  <line x1="18" y1="86" x2="202" y2="86" stroke="#ff8424" stroke-width="2" stroke-dasharray="8 4"/>
  <rect x="44" y="28" width="44" height="12" rx="3" fill="#d2dce8" stroke="#38d8ff" stroke-width="1.5"/>
  <rect x="132" y="28" width="44" height="12" rx="3" fill="#d2dce8" stroke="#38d8ff" stroke-width="1.5"/>
  <rect x="46" y="80" width="42" height="12" rx="3" fill="#d2dce8" stroke="#38d8ff" stroke-width="1.5"/>
  <rect x="132" y="80" width="42" height="12" rx="3" fill="#d2dce8" stroke="#38d8ff" stroke-width="1.5"/>
  <rect x="54" y="48" width="112" height="24" rx="3" fill="#443052" stroke="#ffd447" stroke-width="2"/>
  <polygon points="110,19 115,24 110,29 105,24" fill="#2ef2a4"/>
</svg>""",
    )
    # 4. V6 Aegis Conduit (116x72m Dual-Lane Tower Defense Blueprint!)
    write_svg(
        "maps/map_aegis_conduit.svg",
        """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 220 120" width="220" height="120">
  <rect x="2" y="2" width="216" height="116" rx="7" fill="#09131e" stroke="#38d8ff" stroke-width="2"/>
  <rect x="12" y="10" width="196" height="100" rx="4" fill="#101c2a" stroke="#486480" stroke-width="1.5"/>
  <polyline points="38,18 38,44 74,44 74,72 98,72 98,94 110,98" fill="none" stroke="#ff8c2b" stroke-width="4" stroke-linejoin="round"/>
  <polyline points="182,18 182,44 146,44 146,72 122,72 122,94 110,98" fill="none" stroke="#38d8ff" stroke-width="4" stroke-linejoin="round"/>
  <rect x="52" y="54" width="116" height="8" rx="2" fill="#2c4158" stroke="#ffd447" stroke-width="1.2"/>
  <circle cx="110" cy="96" r="10" fill="#0d2a3a" stroke="#38d8ff" stroke-width="2.5"/>
  <circle cx="110" cy="96" r="4.5" fill="#ffd447"/>
  <circle cx="56" cy="30" r="3" fill="#2ef2a4"/><circle cx="164" cy="30" r="3" fill="#2ef2a4"/>
  <circle cx="88" cy="60" r="3.5" fill="#ffd447"/><circle cx="132" cy="60" r="3.5" fill="#ffd447"/>
  <circle cx="86" cy="84" r="3" fill="#2ef2a4"/><circle cx="134" cy="84" r="3" fill="#2ef2a4"/>
</svg>""",
    )


def generate_v6_td_and_wmd_svgs() -> None:
    """V6 Tower Badges, 6 WMD Killstreak Icons, and 4 New TD Horde Enemy Icons."""
    # 6 Tower Icons (towers/tower_<id>.svg)
    tower_specs = [
        ("pulse", "#ff9428", "#2d1d0c", '<rect x="38" y="66" width="52" height="36" rx="5" fill="#2b3340" stroke="#ff9428" stroke-width="3"/><rect x="48" y="26" width="10" height="44" rx="2" fill="#ffd447"/><rect x="70" y="26" width="10" height="44" rx="2" fill="#ffd447"/><circle cx="64" cy="84" r="8" fill="#ff9428"/>'),
        ("cryo", "#38d8ff", "#0c2436", '<polygon points="64,20 84,56 64,104 44,56" fill="#38d8ff" fill-opacity="0.35" stroke="#38d8ff" stroke-width="3.5"/><circle cx="64" cy="60" r="18" fill="none" stroke="#c8f6ff" stroke-width="2.5" stroke-dasharray="7 4"/><circle cx="64" cy="60" r="7" fill="#ffffff"/>'),
        ("arc", "#b66eff", "#211036", '<circle cx="64" cy="36" r="14" fill="#b66eff"/><rect x="46" y="54" width="36" height="8" rx="3" fill="#f5a623"/><rect x="42" y="68" width="44" height="8" rx="3" fill="#f5a623"/><rect x="38" y="82" width="52" height="10" rx="3" fill="#38d8ff"/><polyline points="30,34 48,46 42,60" fill="none" stroke="#38d8ff" stroke-width="3.5"/><polyline points="98,34 80,46 86,60" fill="none" stroke="#38d8ff" stroke-width="3.5"/>'),
        ("beacon", "#2ef2a4", "#0c2d22", '<polygon points="64,22 96,42 96,86 64,106 32,86 32,42" fill="#2ef2a4" fill-opacity="0.22" stroke="#2ef2a4" stroke-width="3.5"/><rect x="57" y="42" width="14" height="44" rx="3" fill="#2ef2a4"/><rect x="42" y="57" width="44" height="14" rx="3" fill="#2ef2a4"/><circle cx="64" cy="64" r="6" fill="#ffd447"/>'),
        ("vortex", "#ff3db4", "#2e0d28", '<circle cx="64" cy="64" r="34" fill="none" stroke="#b66eff" stroke-width="3" stroke-dasharray="14 6"/><circle cx="64" cy="64" r="22" fill="none" stroke="#ff3db4" stroke-width="3.5"/><circle cx="64" cy="64" r="12" fill="#090412" stroke="#ff3db4" stroke-width="2.5"/>'),
        ("mortar", "#ff6224", "#2e150c", '<rect x="32" y="62" width="64" height="36" rx="5" fill="#2d2624" stroke="#ff6224" stroke-width="3"/><rect x="38" y="28" width="16" height="38" rx="3" fill="#ff9428"/><rect x="56" y="22" width="16" height="44" rx="3" fill="#ffd447"/><rect x="74" y="28" width="16" height="38" rx="3" fill="#ff9428"/>'),
    ]
    for tid, acc, dark, inner in tower_specs:
        write_svg(f"towers/tower_{tid}.svg", _crest_shell(acc, dark, inner, f"tw_{tid}"))

    # 6 WMD Killstreak Icons (support/wmd_<id>.svg)
    wmd_specs = [
        ("valkyrie_rpg", "#ff5238", "#30120e", '<line x1="26" y1="90" x2="96" y2="34" stroke="#5c6c54" stroke-width="14" stroke-linecap="round"/><polygon points="104,26 84,32 96,46" fill="#ff3b3b"/><circle cx="52" cy="68" r="7" fill="#ffd447"/>'),
        ("precision_airstrike", "#ff9428", "#2d1b0c", '<polygon points="64,20 76,56 106,74 74,74 70,96 64,88 58,96 54,74 22,74 52,56" fill="#ff9428" stroke="#ffd447" stroke-width="2.5"/><circle cx="64" cy="106" r="6" fill="#ff3b3b"/>'),
        ("attack_chopper", "#38d8ff", "#0e2230", '<line x1="22" y1="36" x2="106" y2="36" stroke="#ffd447" stroke-width="5" stroke-linecap="round"/><line x1="64" y1="36" x2="64" y2="52" stroke="#d0e0f0" stroke-width="5"/><rect x="36" y="52" width="56" height="24" rx="10" fill="#2b3e50" stroke="#38d8ff" stroke-width="3"/><rect x="18" y="60" width="22" height="8" rx="3" fill="#38d8ff"/><line x1="40" y1="86" x2="88" y2="86" stroke="#90a8c0" stroke-width="4" stroke-linecap="round"/>'),
        ("orbital_emp", "#b66eff", "#1f1036", '<circle cx="64" cy="64" r="34" fill="#b66eff" fill-opacity="0.20" stroke="#38d8ff" stroke-width="3"/><polygon points="68,24 44,68 62,68 56,104 86,58 68,58" fill="#38d8ff" stroke="#ffffff" stroke-width="2"/>'),
        ("orbital_ion", "#2ef2ff", "#0a2538", '<rect x="52" y="14" width="24" height="84" fill="#2ef2ff" fill-opacity="0.45"/><rect x="58" y="14" width="12" height="84" fill="#ffffff"/><ellipse cx="64" cy="98" rx="34" ry="10" fill="none" stroke="#2ef2ff" stroke-width="3.5"/>'),
        ("micro_nuke", "#ffd447", "#362008", '<circle cx="64" cy="64" r="36" fill="#ffd447" fill-opacity="0.18" stroke="#ffd447" stroke-width="3.5"/><path d="M64,64 L44,32 A34,34 0 0,1 84,32 Z" fill="#ffd447"/><path d="M64,64 L96,76 A34,34 0 0,1 74,98 Z" fill="#ffd447"/><path d="M64,64 L54,98 A34,34 0 0,1 32,76 Z" fill="#ffd447"/><circle cx="64" cy="64" r="9" fill="#0d1118" stroke="#ffd447" stroke-width="3"/>'),
    ]
    for wid, acc, dark, inner in wmd_specs:
        write_svg(f"support/wmd_{wid}.svg", _crest_shell(acc, dark, inner, f"wmd_{wid}"))

    # 4 New TD Horde Enemy Icons (enemies/enemy_icon_<id>.svg)
    enemy_specs = [
        ("micro_swarmer", "#ff5238", '<circle cx="48" cy="48" r="24" fill="#4a261c" stroke="#ff5238" stroke-width="3"/><circle cx="48" cy="46" r="10" fill="#ff2e2e"/><circle cx="48" cy="46" r="4" fill="#ffffff"/>'),
        ("splitter_carrier", "#ffd447", '<rect x="22" y="24" width="52" height="48" rx="8" fill="#3a2f16" stroke="#ffd447" stroke-width="3"/><circle cx="38" cy="40" r="7" fill="#ff8c2b"/><circle cx="58" cy="40" r="7" fill="#ff8c2b"/><circle cx="38" cy="58" r="7" fill="#ff8c2b"/><circle cx="58" cy="58" r="7" fill="#ff8c2b"/>'),
        ("hover_skimmer", "#38d8ff", '<polygon points="48,18 74,56 48,74 22,56" fill="#183448" stroke="#38d8ff" stroke-width="3"/><circle cx="22" cy="50" r="8" fill="none" stroke="#38d8ff" stroke-width="3"/><circle cx="74" cy="50" r="8" fill="none" stroke="#38d8ff" stroke-width="3"/><circle cx="48" cy="46" r="6" fill="#ffffff"/>'),
        ("phase_runner", "#ff3db4", '<polygon points="48,16 68,48 56,80 40,80 28,48" fill="#2e1028" stroke="#ff3db4" stroke-width="3"/><polygon points="48,26 58,48 48,68 38,48" fill="#ff3db4"/>'),
    ]
    for eid, col, inner in enemy_specs:
        write_svg(
            f"enemies/enemy_icon_{eid}.svg",
            f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96" width="96" height="96">
  <rect x="4" y="4" width="88" height="88" rx="12" fill="#0c121b" stroke="{col}" stroke-width="3"/>
  {inner}
</svg>""",
        )


def main() -> None:
    generate_perk_crests()
    generate_weapon_icons()
    generate_enemy_icons()
    generate_ui_icons()
    generate_map_blueprints()
    generate_v6_td_and_wmd_svgs()
    count = 0
    for _root, _dirs, files in os.walk(UI_DIR):
        count += sum(1 for fn in files if fn.endswith(".svg"))
    print(f"GENERATED_UI_SVGS={count}")


if __name__ == "__main__":
    main()
