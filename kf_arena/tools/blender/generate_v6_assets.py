"""Headless Blender 4.4.3 generator for ALL V6 Aegis TD & Tactical WMD 3D Assets.

Generates:
  1. Dedicated 116x72m Tower Defense Arena: Aegis Conduit
     -> map/map_aegis_conduit_shell.glb
     -> map/map_aegis_conduit_props.glb
     -> map/arena_layout_aegis_conduit.json (bounds, colliders, ramps, 14 build pads, 2 lanes, core, jump pads)
     -> map/aegis_core.glb
     -> map/tower_pad_base.glb
  2. 6 Distinct Dual-Part 3D Defense Towers (base + rotating/animated head) in assets/generated/towers/:
     -> tower_pulse_{base,head}.glb
     -> tower_cryo_{base,head}.glb
     -> tower_arc_{base,head}.glb
     -> tower_beacon_{base,head}.glb
     -> tower_vortex_{base,head}.glb
     -> tower_mortar_{base,head}.glb
  3. 3D WMD Killstreak Vehicles & First-Person Call-In Gear in assets/generated/support/ & weapons/:
     -> support/support_chopper_{body,rotor,tailrotor}.glb
     -> support/support_striker_jet.glb
     -> weapons/wpn_valkyrie_rpg.glb
     -> weapons/wpn_laser_designator.glb
  4. 4 New Tower Defense Horde Enemies in assets/generated/enemies/:
     -> enemy_micro_swarmer.glb
     -> enemy_splitter_carrier.glb
     -> enemy_hover_skimmer.glb
     -> enemy_phase_runner.glb

Usage:
  blender --background --python kf_arena/tools/blender/generate_v6_assets.py -- kf_arena/assets/generated
"""

import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from blender_common import (
    add_box,
    add_cone,
    add_cooling_rings,
    add_cyl,
    add_piston,
    add_sphere,
    add_torus,
    blender_to_godot_pos,
    blender_to_godot_size,
    export_selected,
    make_material,
    parse_output_dir,
    reset_scene,
)


def make_v6_mats() -> dict:
    return {
        "floor": make_material("TDFloor", (0.17, 0.20, 0.25), metallic=0.18, roughness=0.72),
        "floor_lane": make_material("TDLaneSurface", (0.11, 0.13, 0.18), metallic=0.25, roughness=0.60),
        "wall": make_material("TDWall", (0.22, 0.26, 0.33), metallic=0.26, roughness=0.64),
        "dark": make_material("TDDark", (0.11, 0.13, 0.18), metallic=0.58, roughness=0.44),
        "steel": make_material("TDSteel", (0.40, 0.46, 0.54), metallic=0.80, roughness=0.30),
        "chrome": make_material("TDChrome", (0.78, 0.83, 0.88), metallic=0.92, roughness=0.18),
        "catwalk": make_material("TDCatwalk", (0.24, 0.30, 0.38), metallic=0.66, roughness=0.42),
        "hazard": make_material("TDHazard", (0.96, 0.64, 0.10), metallic=0.18, roughness=0.38),
        "rust": make_material("TDRust", (0.64, 0.28, 0.14), metallic=0.45, roughness=0.46),
        "copper": make_material("TDCopper", (0.86, 0.48, 0.20), metallic=0.88, roughness=0.24),
        "gold": make_material("TDGold", (0.96, 0.78, 0.22), metallic=0.86, roughness=0.22),
        "olive": make_material("TDOlive", (0.24, 0.32, 0.22), metallic=0.44, roughness=0.48),
        "gunship": make_material("GunshipHull", (0.18, 0.22, 0.26), metallic=0.72, roughness=0.34),
        "glass": make_material("CanopyGlass", (0.16, 0.72, 0.92), metallic=0.85, roughness=0.12, emission=(0.08, 0.42, 0.56), emission_strength=0.9),
        "cyan_glow": make_material("TDCyanGlow", (0.14, 0.86, 1.0), metallic=0.1, roughness=0.22, emission=(0.12, 0.86, 1.0), emission_strength=1.9),
        "amber_glow": make_material("TDAmberGlow", (1.0, 0.52, 0.10), metallic=0.1, roughness=0.22, emission=(1.0, 0.48, 0.08), emission_strength=1.9),
        "red_glow": make_material("TDRedGlow", (1.0, 0.16, 0.18), metallic=0.1, roughness=0.20, emission=(1.0, 0.14, 0.16), emission_strength=2.1),
        "mint_glow": make_material("TDMintGlow", (0.16, 0.96, 0.62), metallic=0.1, roughness=0.22, emission=(0.14, 0.96, 0.58), emission_strength=1.9),
        "violet_glow": make_material("TDVioletGlow", (0.72, 0.26, 1.0), metallic=0.1, roughness=0.20, emission=(0.72, 0.24, 1.0), emission_strength=2.1),
        "pink_glow": make_material("TDPinkGlow", (1.0, 0.22, 0.68), metallic=0.1, roughness=0.20, emission=(1.0, 0.20, 0.66), emission_strength=2.0),
        "ice_body": make_material("TDIceBody", (0.62, 0.88, 0.98), metallic=0.30, roughness=0.18, emission=(0.16, 0.55, 0.75), emission_strength=0.65),
        "blackhole": make_material("TDBlackHole", (0.04, 0.01, 0.08), metallic=0.95, roughness=0.05),
    }


def _record_box(colliders: list, name: str, bx: float, by: float, bz: float, sx: float, sy: float, sz: float, kind: str, minimap: bool = True) -> None:
    colliders.append({
        "name": name,
        "center": blender_to_godot_pos(bx, by, bz),
        "size": blender_to_godot_size(sx, sy, sz),
        "kind": kind,
        "minimap": minimap,
    })


def _add_ramp_y(objs: list, ramps: list, name: str, bx: float, y_low: float, y_high: float, deck_top: float, ramp_w: float, deck_mat, edge_mat) -> None:
    run_len = abs(y_high - y_low)
    ramp_thick = 0.42
    slope_rad = math.atan2(deck_top, run_len)
    ramp_len = math.hypot(run_len, deck_top)
    n_z_off = (ramp_thick * 0.5) * math.cos(slope_rad)
    sign_rot = 1.0 if y_high > y_low else -1.0
    rot_x = sign_rot * slope_rad
    cy = (y_low + y_high) * 0.5
    cz = deck_top * 0.5 - n_z_off
    objs.append(add_box(name, (bx, cy, cz), (ramp_w, ramp_len, ramp_thick), deck_mat, rot=(rot_x, 0.0, 0.0), bevel=0.02))
    objs.append(add_box(f"{name}_EL", (bx - ramp_w * 0.5 + 0.14, cy, cz + 0.17), (0.24, ramp_len, 0.14), edge_mat, rot=(rot_x, 0.0, 0.0)))
    objs.append(add_box(f"{name}_ER", (bx + ramp_w * 0.5 - 0.14, cy, cz + 0.17), (0.24, ramp_len, 0.14), edge_mat, rot=(rot_x, 0.0, 0.0)))
    ramps.append({
        "name": name,
        "center": blender_to_godot_pos(bx, cy, cz),
        "size": blender_to_godot_size(ramp_w, ramp_len, ramp_thick),
        "rot_deg": [round(math.degrees(rot_x), 3), 0.0, 0.0],
        "top_pos": blender_to_godot_pos(bx, y_high, deck_top),
        "bottom_pos": blender_to_godot_pos(bx, y_low, 0.0),
    })


def _add_lane_strip(objs: list, prefix: str, waypoints_godot: list, road_mat, rail_mat) -> None:
    """Build glowing recessed lane road + twin guide rails directly from Godot (x, y, z) waypoints."""
    for i in range(len(waypoints_godot) - 1):
        p0 = waypoints_godot[i]
        p1 = waypoints_godot[i + 1]
        # Convert Godot (x, z) back to Blender (x, y = -z)
        x0, y0 = p0[0], -p0[2]
        x1, y1 = p1[0], -p1[2]
        dx, dy = x1 - x0, y1 - y0
        seg_len = math.hypot(dx, dy)
        if seg_len < 0.2:
            continue
        cx, cy = (x0 + x1) * 0.5, (y0 + y1) * 0.5
        ang = math.atan2(dy, dx)
        objs.append(add_box(f"{prefix}_Road_{i}", (cx, cy, 0.025), (seg_len + 3.4, 4.6, 0.05), road_mat, rot=(0.0, 0.0, ang)))
        # Side guide rails
        nx, ny = -math.sin(ang) * 2.25, math.cos(ang) * 2.25
        objs.append(add_box(f"{prefix}_RailL_{i}", (cx + nx, cy + ny, 0.06), (seg_len + 0.6, 0.22, 0.06), rail_mat, rot=(0.0, 0.0, ang)))
        objs.append(add_box(f"{prefix}_RailR_{i}", (cx - nx, cy - ny, 0.06), (seg_len + 0.6, 0.22, 0.06), rail_mat, rot=(0.0, 0.0, ang)))
        # Directional chevrons every ~7m along lane
        steps = max(1, int(seg_len // 7.5))
        for s in range(steps):
            t = (s + 0.5) / steps
            px = x0 + dx * t
            py = y0 + dy * t
            objs.append(add_box(f"{prefix}_ChevL_{i}_{s}", (px - math.cos(ang) * 0.35 + nx * 0.22, py - math.sin(ang) * 0.35 + ny * 0.22, 0.065), (1.3, 0.24, 0.04), rail_mat, rot=(0.0, 0.0, ang - 0.52)))
            objs.append(add_box(f"{prefix}_ChevR_{i}_{s}", (px - math.cos(ang) * 0.35 - nx * 0.22, py - math.sin(ang) * 0.35 - ny * 0.22, 0.065), (1.3, 0.24, 0.04), rail_mat, rot=(0.0, 0.0, ang + 0.52)))


def build_aegis_conduit_map(map_dir: str) -> None:
    """Build 116x72m Dual-Lane First-Person Tower Defense Arena: Aegis Conduit."""
    half_x, half_y = 58.0, 36.0
    deck_top = 4.2
    colliders: list = []
    ramps: list = []

    # Exact Godot-space Dual-Lane Waypoints (North -> S-curves -> Central Chokepoint -> South Aegis Core!)
    lane_alpha = [
        [-42.0, 0.1, -28.0],
        [-42.0, 0.1, -10.0],
        [-20.0, 0.1, -10.0],
        [-20.0, 0.1, 8.0],
        [-6.0, 0.1, 8.0],
        [-6.0, 0.1, 24.0],
        [0.0, 0.1, 28.0],
    ]
    lane_beta = [
        [42.0, 0.1, -28.0],
        [42.0, 0.1, -10.0],
        [20.0, 0.1, -10.0],
        [20.0, 0.1, 8.0],
        [6.0, 0.1, 8.0],
        [6.0, 0.1, 24.0],
        [0.0, 0.1, 28.0],
    ]

    # 14 Fixed Strategic Tower Build Pads (Kingdom Rush style!)
    tower_pads = [
        {"id": "P01", "label": "北西闸口弯", "pos": [-33.0, 0.0, -21.0]},
        {"id": "P02", "label": "西外翼通道", "pos": [-50.0, 0.0, -14.0]},
        {"id": "P03", "label": "A线内弯台", "pos": [-29.0, 0.0, -17.0]},
        {"id": "P04", "label": "北中枢纽西", "pos": [-12.0, 0.0, -15.0]},
        {"id": "P05", "label": "北中枢纽东", "pos": [12.0, 0.0, -15.0]},
        {"id": "P06", "label": "B线内弯台", "pos": [29.0, 0.0, -17.0]},
        {"id": "P07", "label": "东外翼通道", "pos": [50.0, 0.0, -14.0]},
        {"id": "P08", "label": "北东闸口弯", "pos": [33.0, 0.0, -21.0]},
        {"id": "P09", "label": "A线中段翼", "pos": [-29.0, 0.0, 2.0]},
        {"id": "P10", "label": "中央咽喉西", "pos": [-13.0, 0.0, 1.5]},
        {"id": "P11", "label": "中央咽喉东", "pos": [13.0, 0.0, 1.5]},
        {"id": "P12", "label": "B线中段翼", "pos": [29.0, 0.0, 2.0]},
        {"id": "P13", "label": "圣盾西卫台", "pos": [-14.0, 0.0, 17.5]},
        {"id": "P14", "label": "圣盾东卫台", "pos": [14.0, 0.0, 17.5]},
    ]

    # --- SHELL ---
    reset_scene(); m = make_v6_mats()
    shell_objs = [
        add_box("FloorSlab", (0.0, 0.0, -0.30), (118.0, 74.0, 0.60), m["floor"]),
    ]

    # Perimeter walls (height 8.5m)
    wall_h = 8.5
    for name, bx, by, sx, sy in [
        ("WallNorth", 0.0, half_y, 118.0, 1.6),
        ("WallSouth", 0.0, -half_y, 118.0, 1.6),
        ("WallWest", -half_x, 0.0, 1.6, 74.0),
        ("WallEast", half_x, 0.0, 1.6, 74.0),
    ]:
        shell_objs.append(add_box(name, (bx, by, wall_h * 0.5), (sx, sy, wall_h), m["wall"], bevel=0.05))
        _record_box(colliders, name, bx, by, wall_h * 0.5, sx, sy, wall_h, "wall", minimap=False)

    # Architectural buttresses & glowing horizon trim strips
    for bx in (-48, -32, -16, 0, 16, 32, 48):
        shell_objs.append(add_box(f"ButtN_{bx}", (bx, half_y - 0.9, 4.2), (1.4, 1.2, 8.4), m["dark"], bevel=0.04))
        shell_objs.append(add_box(f"ButtS_{bx}", (bx, -half_y + 0.9, 4.2), (1.4, 1.2, 8.4), m["dark"], bevel=0.04))
    shell_objs.append(add_box("TrimNorth", (0.0, half_y - 0.88, 6.2), (112.0, 0.16, 0.28), m["red_glow"]))
    shell_objs.append(add_box("TrimSouth", (0.0, -half_y + 0.88, 6.2), (112.0, 0.16, 0.28), m["cyan_glow"]))

    # Recessed glowing dual-lane tracks directly baked into shell!
    _add_lane_strip(shell_objs, "LaneA", lane_alpha, m["floor_lane"], m["amber_glow"])
    _add_lane_strip(shell_objs, "LaneB", lane_beta, m["floor_lane"], m["cyan_glow"])

    # Elevated FPS Sniper Overpass Bridge (Blender Y = +2.0 -> Godot Z = -2.0, spans X = -34 to +34, 4.2m high!)
    shell_objs.append(add_box("OverpassDeck", (0.0, 2.0, deck_top - 0.25), (68.0, 4.6, 0.50), m["catwalk"], bevel=0.04))
    shell_objs.append(add_box("OverpassTrimN", (0.0, 4.28, deck_top + 0.08), (68.0, 0.14, 0.18), m["cyan_glow"]))
    shell_objs.append(add_box("OverpassTrimS", (0.0, -0.28, deck_top + 0.08), (68.0, 0.14, 0.18), m["amber_glow"]))
    _record_box(colliders, "OverpassDeck", 0.0, 2.0, deck_top - 0.25, 68.0, 4.6, 0.50, "platform", True)

    # Support arches for Overpass placed cleanly OUTSIDE the enemy lanes (X = -32, 0, +32)
    for ox in (-32.0, 0.0, 32.0):
        shell_objs.append(add_box(f"BridgePillar_{int(ox)}", (ox, 2.0, (deck_top - 0.5) * 0.5), (1.8, 2.2, deck_top - 0.5), m["steel"], bevel=0.05))
        _record_box(colliders, f"BridgePillar_{int(ox)}", ox, 2.0, (deck_top - 0.5) * 0.5, 1.8, 2.2, deck_top - 0.5, "pillar", True)

    # West & East Elevated Defender Platforms (X = -36 & +36, Blender Y = -6 to +4 -> Godot Z = -4 to +6)
    # Ramps are strictly placed on the CLEAR South flank (Blender Y -17.5..-8.5 -> Godot Z +8.5..+17.5)
    # and Far-Outer North-East/West walls (X = ±50.0, Blender Y -6..+4 -> Godot Z -4..+6) so ZERO ramp ever touches any enemy lane!
    for side, sname in [(-1.0, "West"), (1.0, "East")]:
        px = side * 36.0
        shell_objs.append(add_box(f"FlankDeck_{sname}", (px, -2.5, deck_top - 0.25), (7.6, 12.0, 0.50), m["catwalk"], bevel=0.04))
        _record_box(colliders, f"FlankDeck_{sname}", px, -2.5, deck_top - 0.25, 7.6, 12.0, 0.50, "platform", True)
        shell_objs.append(add_box(f"FlankLeg_{sname}", (px, -6.5, (deck_top - 0.5) * 0.5), (2.2, 2.2, deck_top - 0.5), m["dark"], bevel=0.04))
        _record_box(colliders, f"FlankLeg_{sname}", px, -6.5, (deck_top - 0.5) * 0.5, 2.2, 2.2, deck_top - 0.5, "pillar", True)
        # Walkable South Ramp down toward Core Sanctuary (X = ±36, Godot Z +8.5..+17.5 — completely off all lanes!)
        _add_ramp_y(shell_objs, ramps, f"Ramp_{sname}S", px, -17.5, -8.5, deck_top, 4.4, m["catwalk"], m["hazard"])
        # Side Catwalk Spur connecting FlankDeck outward to Outer Wall Ramp at X = ±50.5 (height 4.2m — clear above ground!)
        shell_objs.append(add_box(f"OuterSpur_{sname}", (side * 44.5, -2.5, deck_top - 0.25), (12.0, 4.4, 0.50), m["catwalk"], bevel=0.03))
        _record_box(colliders, f"OuterSpur_{sname}", side * 44.5, -2.5, deck_top - 0.25, 12.0, 4.4, 0.50, "platform", True)
        # Outer Wall Ramp (X = ±50.5, Blender Y -14..-4.5 -> Godot Z +4.5..+14.0 — completely clear of ALL lanes!)
        _add_ramp_y(shell_objs, ramps, f"Ramp_{sname}Outer", side * 50.5, -14.0, -4.5, deck_top, 4.2, m["catwalk"], m["cyan_glow"])

    # Southern Defender Sanctuary Platform border glow around Aegis Core (Godot Z=+28 -> Blender Y=-28)
    shell_objs.append(add_torus("CoreRingFloor", (0.0, -28.0, 0.08), 5.4, 0.18, m["cyan_glow"]))
    shell_objs.append(add_torus("CoreRingOuter", (0.0, -28.0, 0.06), 7.2, 0.10, m["gold"]))

    # Overhead Industrial Sky Girders (frames the sky for Chopper & Striker Jet flyovers!)
    for gx in (-40.0, -14.0, 14.0, 40.0):
        shell_objs.append(add_box(f"SkyGantry_{int(gx)}", (gx, 0.0, 13.5), (1.4, 72.0, 1.1), m["dark"], bevel=0.04))

    export_selected(map_dir, "map_aegis_conduit_shell.glb", shell_objs)

    # --- PROPS (non-lane tactical cover & industrial landmarks) ---
    reset_scene(); m = make_v6_mats()
    prop_objs = []
    # Low defender cover barriers placed strictly OUTSIDE all enemy lane corridors!
    cover_defs = [
        ("CoverS_W", -20.0, -23.0, 3.4, 1.2, 1.3),
        ("CoverS_E", 20.0, -23.0, 3.4, 1.2, 1.3),
        ("CoverMid_C", 0.0, 18.0, 5.4, 1.8, 2.0),
        ("CoverMid_S", 0.0, -14.0, 3.6, 1.4, 1.35),
        ("CrateNW", -51.0, 24.0, 3.2, 3.2, 2.6),
        ("CrateNE", 51.0, 24.0, 3.2, 3.2, 2.6),
        ("CrateSW", -48.0, -25.0, 4.2, 2.6, 2.2),
        ("CrateSE", 48.0, -25.0, 4.2, 2.6, 2.2),
    ]
    for cname, bx, by, sx, sy, sz in cover_defs:
        prop_objs.append(add_box(cname, (bx, by, sz * 0.5), (sx, sy, sz), m["steel"], bevel=0.05))
        prop_objs.append(add_box(f"{cname}_Stripe", (bx, by, sz - 0.14), (sx + 0.06, sy + 0.06, 0.18), m["hazard"]))
        _record_box(colliders, cname, bx, by, sz * 0.5, sx, sy, sz, "cover", True)

    export_selected(map_dir, "map_aegis_conduit_props.glb", prop_objs)

    # Mathematical Lane-Clearance Verifier: guarantees ZERO ground obstacles/ramps ever block enemy lanes!
    def _pt_seg_dist(px: float, pz: float, ax: float, az: float, bx_: float, bz_: float) -> float:
        vx, vz = bx_ - ax, bz_ - az
        l2 = vx * vx + vz * vz
        t = 0.0 if l2 < 1e-6 else max(0.0, min(1.0, ((px - ax) * vx + (pz - az) * vz) / l2))
        return math.hypot(px - (ax + vx * t), pz - (az + vz * t))

    def _check_footprint_clear(label: str, cx: float, cz: float, hx: float, hz: float) -> None:
        # Sample corners + center against every lane segment (excluding last 3m into Core)
        samples = [(cx, cz), (cx - hx, cz - hz), (cx + hx, cz - hz), (cx - hx, cz + hz), (cx + hx, cz + hz)]
        for lname, wps in [("alpha", lane_alpha), ("beta", lane_beta)]:
            for wi in range(len(wps) - 1):
                ax, az = wps[wi][0], wps[wi][2]
                bx_, bz_ = wps[wi + 1][0], wps[wi + 1][2]
                for sx_, sz_ in samples:
                    d = _pt_seg_dist(sx_, sz_, ax, az, bx_, bz_)
                    if d < 2.65:
                        raise RuntimeError(f"LANE_OBSTRUCTION: '{label}' sample ({sx_:.1f},{sz_:.1f}) is only {d:.2f}m from {lname} seg {wi}!")

    for bx_col in colliders:
        if bx_col["kind"] == "wall":
            continue
        cy = bx_col["center"][1]
        sy = bx_col["size"][1]
        min_y = cy - sy * 0.5
        if min_y < 3.4:  # ground-level obstacle that enemies could collide with
            _check_footprint_clear(bx_col["name"], bx_col["center"][0], bx_col["center"][2], bx_col["size"][0] * 0.5, bx_col["size"][2] * 0.5)
    for rmp in ramps:
        _check_footprint_clear(rmp["name"], rmp["center"][0], rmp["center"][2], rmp["size"][0] * 0.5, rmp["size"][2] * 0.5)
    print("LANE_CLEARANCE_VERIFIED: 0 obstructions on Alpha & Beta lanes!")

    # --- LAYOUT JSON ---
    layout = {
        "map_id": "aegis_conduit",
        "map_name": "圣盾核心走廊 · 塔防防线",
        "is_td_map": True,
        "bounds": {"min_x": -58.0, "max_x": 58.0, "min_z": -36.0, "max_z": 36.0},
        "player_spawn": [0.0, 1.0, 19.5],
        "trader_pod": {"pos": [-19.0, 0.0, 29.0], "interact_radius": 5.2},
        "core_pos": [0.0, 0.0, 28.0],
        "lanes": [
            {"id": "alpha", "label": "Alpha 西翼兵线", "color": [1.0, 0.55, 0.14], "waypoints": lane_alpha},
            {"id": "beta", "label": "Beta 东翼兵线", "color": [0.18, 0.88, 1.0], "waypoints": lane_beta},
        ],
        "tower_pads": tower_pads,
        "spawn_gates": [
            {"id": "td_gate_alpha", "pos": [-42.0, 0.0, -33.8], "facing_yaw": 0.0, "lane": "alpha"},
            {"id": "td_gate_beta", "pos": [42.0, 0.0, -33.8], "facing_yaw": 0.0, "lane": "beta"},
            {"id": "td_gate_alpha_w", "pos": [-55.5, 0.0, -24.0], "facing_yaw": 1.57, "lane": "alpha"},
            {"id": "td_gate_beta_e", "pos": [55.5, 0.0, -24.0], "facing_yaw": -1.57, "lane": "beta"},
            {"id": "td_gate_north_w", "pos": [-24.0, 0.0, -33.8], "facing_yaw": 0.0, "lane": "alpha"},
            {"id": "td_gate_north_e", "pos": [24.0, 0.0, -33.8], "facing_yaw": 0.0, "lane": "beta"},
            {"id": "td_gate_flank_w", "pos": [-55.5, 0.0, 14.0], "facing_yaw": 1.57, "lane": "alpha"},
            {"id": "td_gate_flank_e", "pos": [55.5, 0.0, 14.0], "facing_yaw": -1.57, "lane": "beta"},
        ],
        "sectors": [
            {"id": "alpha", "label": "Alpha 西翼裂隙", "gates": ["td_gate_alpha", "td_gate_alpha_w"], "dir": [-0.7, 0.0, -0.7]},
            {"id": "beta", "label": "Beta 东翼裂隙", "gates": ["td_gate_beta", "td_gate_beta_e"], "dir": [0.7, 0.0, -0.7]},
            {"id": "dual", "label": "双翼全面突破", "gates": ["td_gate_alpha", "td_gate_beta"], "dir": [0.0, 0.0, -1.0]},
        ],
        "pickup_pads": [
            {"id": "td_ammo_1", "type": "ammo", "pos": [-10.0, 0.0, 24.0]},
            {"id": "td_ammo_2", "type": "ammo", "pos": [10.0, 0.0, 24.0]},
            {"id": "td_ammo_3", "type": "ammo", "pos": [-20.0, 4.2, -2.0]},
            {"id": "td_ammo_4", "type": "ammo", "pos": [20.0, 4.2, -2.0]},
            {"id": "td_med_1", "type": "medkit", "pos": [0.0, 4.2, -2.0]},
            {"id": "td_med_2", "type": "medkit", "pos": [-36.0, 4.2, 2.5]},
            {"id": "td_med_3", "type": "medkit", "pos": [36.0, 4.2, 2.5]},
            {"id": "td_med_4", "type": "medkit", "pos": [0.0, 0.0, -15.0]},
        ],
        "jump_pads": [
            {"id": "td_jp_sw", "pos": [-22.0, 0.0, 21.0], "vel": [-8.0, 14.8, -14.0]},
            {"id": "td_jp_se", "pos": [22.0, 0.0, 21.0], "vel": [8.0, 14.8, -14.0]},
            {"id": "td_jp_nw", "pos": [-14.0, 0.0, -8.5], "vel": [0.0, 14.2, 5.5]},
            {"id": "td_jp_ne", "pos": [14.0, 0.0, -8.5], "vel": [0.0, 14.2, 5.5]},
        ],
        "quadrants": [
            {"label": "OVERPASS SNIPER BRIDGE 2F", "min_y": 3.2},
            {"label": "AEGIS CORE SANCTUARY", "min_z": 16.0},
            {"label": "CENTRAL CHOKEPOINT", "min_x": -22.0, "max_x": 22.0, "min_z": -12.0, "max_z": 16.0},
            {"label": "ALPHA LANE · WEST", "max_x": 0.0},
            {"label": "BETA LANE · EAST", "min_x": 0.0},
        ],
        "lighting": {
            "bg": [0.06, 0.09, 0.14],
            "ambient": [0.54, 0.62, 0.76],
            "ambient_energy": 0.88,
            "fog": [0.07, 0.11, 0.17],
            "fog_density": 0.0028,
            "sun_rot": [-50.0, 28.0, 0.0],
            "sun_color": [0.96, 0.94, 1.0],
            "sun_energy": 1.24,
            "lights": [
                {"pos": [0.0, 6.5, 28.0], "color": [0.16, 0.90, 1.0], "energy": 6.0, "range": 34.0},
                {"pos": [-42.0, 6.0, -28.0], "color": [1.0, 0.44, 0.12], "energy": 4.8, "range": 28.0},
                {"pos": [42.0, 6.0, -28.0], "color": [0.24, 0.84, 1.0], "energy": 4.8, "range": 28.0},
                {"pos": [0.0, 7.5, -2.0], "color": [0.95, 0.76, 0.28], "energy": 4.2, "range": 30.0},
            ],
        },
        "box_colliders": colliders,
        "ramps": ramps,
    }
    json_path = os.path.join(map_dir, "arena_layout_aegis_conduit.json")
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(layout, f, indent=2, ensure_ascii=False)
    print(f"Exported layout JSON: {json_path}")

    # --- AEGIS CORE CITADEL GLB ---
    reset_scene(); m = make_v6_mats()
    core_objs = [
        add_cyl("CoreBase", (0, 0, 0.35), 3.4, 0.70, m["dark"], 8, bevel=0.06),
        add_cyl("CorePlinth", (0, 0, 0.95), 2.5, 0.55, m["steel"], 8, bevel=0.04),
        add_cyl("CorePillarCore", (0, 0, 2.65), 0.92, 3.2, m["cyan_glow"], 24),
        add_sphere("CoreEnergyOrb", (0, 0, 3.15), 1.25, m["cyan_glow"], 3),
        add_torus("CoreGyro1", (0, 0, 3.15), 1.95, 0.14, m["gold"], (math.radians(32), 0, 0)),
        add_torus("CoreGyro2", (0, 0, 3.15), 2.35, 0.11, m["cyan_glow"], (math.radians(-38), math.radians(24), 0)),
        add_cyl("CoreCrown", (0, 0, 5.15), 1.65, 0.36, m["gold"], 8, bevel=0.04),
    ]
    for i in range(4):
        ang = i * math.pi * 0.5 + math.pi * 0.25
        px, py = math.cos(ang) * 2.15, math.sin(ang) * 2.15
        core_objs.append(add_box(f"CoreButtress_{i}", (px, py, 2.45), (0.48, 0.72, 4.1), m["steel"], rot=(0, 0, ang), bevel=0.04))
        core_objs.append(add_box(f"CoreGlowStrip_{i}", (px * 1.12, py * 1.12, 2.45), (0.14, 0.14, 3.5), m["gold"], rot=(0, 0, ang)))
    export_selected(map_dir, "aegis_core.glb", core_objs)

    # --- FIXED BUILD PAD BASE GLB ---
    reset_scene(); m = make_v6_mats()
    pad_objs = [
        add_cyl("PadOctBase", (0, 0, 0.12), 1.85, 0.24, m["dark"], 8, bevel=0.03),
        add_cyl("PadDeck", (0, 0, 0.26), 1.52, 0.08, m["steel"], 8, bevel=0.02),
        add_torus("PadHalo", (0, 0, 0.32), 1.48, 0.075, m["cyan_glow"]),
        add_cyl("PadSocket", (0, 0, 0.31), 0.62, 0.06, m["hazard"], 8),
    ]
    for i in range(4):
        ang = i * math.pi * 0.5
        pad_objs.append(add_box(f"PadCorner_{i}", (math.cos(ang) * 1.68, math.sin(ang) * 1.68, 0.24), (0.44, 0.24, 0.22), m["hazard"], rot=(0, 0, ang), bevel=0.02))
    export_selected(map_dir, "tower_pad_base.glb", pad_objs)


def build_all_6_towers(tower_dir: str) -> None:
    """Build 6 visually distinct dual-part 3D Defense Towers (base + rotating head along Blender +Y -> Godot -Z)."""
    os.makedirs(tower_dir, exist_ok=True)

    # 1. PULSE PYLON (Amber twin-rotary interceptor)
    reset_scene(); m = make_v6_mats()
    export_selected(tower_dir, "tower_pulse_base.glb", [
        add_cyl("BaseSlab", (0, 0, 0.24), 1.15, 0.48, m["dark"], 8, bevel=0.03),
        add_cyl("Pillar", (0, 0, 0.86), 0.58, 0.92, m["steel"], 12, bevel=0.03),
        add_cyl("Collar", (0, 0, 1.38), 0.68, 0.22, m["hazard"], 16),
        add_torus("RingGlow", (0, 0, 1.50), 0.58, 0.05, m["amber_glow"]),
    ])
    reset_scene(); m = make_v6_mats()
    export_selected(tower_dir, "tower_pulse_head.glb", [
        add_box("Chassis", (0, -0.05, 0.14), (0.86, 1.05, 0.56), m["steel"], bevel=0.04),
        add_box("TopCap", (0, -0.08, 0.46), (0.72, 0.86, 0.14), m["hazard"], bevel=0.02),
        add_box("AmmoBoxL", (-0.58, -0.10, 0.14), (0.28, 0.62, 0.42), m["olive"], bevel=0.02),
        add_box("AmmoBoxR", (0.58, -0.10, 0.14), (0.28, 0.62, 0.42), m["olive"], bevel=0.02),
        add_cyl("BarrelL", (-0.22, 0.82, 0.12), 0.085, 1.12, m["dark"], 16, (math.radians(90), 0, 0)),
        add_cyl("BarrelR", (0.22, 0.82, 0.12), 0.085, 1.12, m["dark"], 16, (math.radians(90), 0, 0)),
        add_cyl("MuzzleL", (-0.22, 1.40, 0.12), 0.11, 0.16, m["amber_glow"], 16, (math.radians(90), 0, 0)),
        add_cyl("MuzzleR", (0.22, 1.40, 0.12), 0.11, 0.16, m["amber_glow"], 16, (math.radians(90), 0, 0)),
        add_sphere("RadarEye", (0, 0.25, 0.58), 0.14, m["cyan_glow"], 2),
    ])

    # 2. CRYO STASIS SPIRE (Ice-cyan crystalline cooling spire)
    reset_scene(); m = make_v6_mats()
    cryo_base = [
        add_cyl("CryoFoot", (0, 0, 0.25), 1.18, 0.50, m["dark"], 6, bevel=0.03),
        add_cyl("CryoCore", (0, 0, 1.05), 0.48, 1.30, m["ice_body"], 12),
        add_torus("CryoCoil1", (0, 0, 0.72), 0.76, 0.08, m["cyan_glow"]),
        add_torus("CryoCoil2", (0, 0, 1.24), 0.68, 0.07, m["cyan_glow"]),
    ]
    for i in range(3):
        ang = i * (2 * math.pi / 3.0)
        cryo_base.append(add_box(f"Fin_{i}", (math.cos(ang) * 0.78, math.sin(ang) * 0.78, 0.92), (0.22, 0.46, 1.22), m["steel"], rot=(0, 0, ang), bevel=0.02))
    export_selected(tower_dir, "tower_cryo_base.glb", cryo_base)
    reset_scene(); m = make_v6_mats()
    export_selected(tower_dir, "tower_cryo_head.glb", [
        add_cone("CrystalTop", (0, 0, 0.78), 0.42, 0.03, 1.15, m["ice_body"], 6),
        add_cone("CrystalBot", (0, 0, -0.05), 0.08, 0.42, 0.52, m["cyan_glow"], 6),
        add_torus("CryoHalo1", (0, 0, 0.35), 0.82, 0.065, m["cyan_glow"], (math.radians(22), 0, 0)),
        add_torus("CryoHalo2", (0, 0, 0.58), 0.64, 0.055, m["ice_body"], (math.radians(-26), math.radians(18), 0)),
        add_sphere("CryoHeart", (0, 0, 0.38), 0.28, m["cyan_glow"], 3),
    ])

    # 3. ARC DISRUPTOR COIL (Copper/Violet Tesla Coil)
    reset_scene(); m = make_v6_mats()
    export_selected(tower_dir, "tower_arc_base.glb", [
        add_cyl("ArcFoot", (0, 0, 0.26), 1.18, 0.52, m["dark"], 8, bevel=0.03),
        add_cyl("ArcColumn", (0, 0, 1.10), 0.36, 1.48, m["steel"], 16),
        add_torus("CopperRing1", (0, 0, 0.65), 0.68, 0.10, m["copper"]),
        add_torus("CopperRing2", (0, 0, 1.02), 0.62, 0.10, m["copper"]),
        add_torus("CopperRing3", (0, 0, 1.38), 0.56, 0.09, m["copper"]),
    ])
    reset_scene(); m = make_v6_mats()
    arc_head = [
        add_torus("DischargeCrown", (0, 0, 0.48), 0.72, 0.11, m["copper"]),
        add_sphere("TeslaOrb", (0, 0, 0.62), 0.38, m["violet_glow"], 3),
        add_torus("PlasmaArcRing", (0, 0, 0.62), 0.56, 0.045, m["cyan_glow"], (math.radians(55), 0, 0)),
    ]
    for i in range(4):
        ang = i * math.pi * 0.5
        arc_head.append(add_cone(f"ArcProng_{i}", (math.cos(ang) * 0.55, math.sin(ang) * 0.55, 0.25), 0.08, 0.02, 0.58, m["chrome"], 10, (0, math.radians(-26), ang)))
    export_selected(tower_dir, "tower_arc_head.glb", arc_head)

    # 4. AEGIS SUPPORT BEACON (Emerald-Gold Player Buff & Economy Pylon)
    reset_scene(); m = make_v6_mats()
    b_base = [
        add_cyl("BeaconFoot", (0, 0, 0.24), 1.24, 0.48, m["dark"], 6, bevel=0.03),
        add_cyl("BeaconRing", (0, 0, 0.55), 0.92, 0.16, m["gold"], 6),
        add_cyl("BeaconCore", (0, 0, 1.05), 0.42, 1.05, m["mint_glow"], 16),
    ]
    for i in range(3):
        ang = i * (2 * math.pi / 3.0)
        b_base.append(add_box(f"PylonArm_{i}", (math.cos(ang) * 0.74, math.sin(ang) * 0.74, 0.98), (0.24, 0.36, 1.35), m["steel"], rot=(0, 0, ang), bevel=0.02))
    export_selected(tower_dir, "tower_beacon_base.glb", b_base)
    reset_scene(); m = make_v6_mats()
    export_selected(tower_dir, "tower_beacon_head.glb", [
        add_box("HoloCube", (0, 0, 0.48), (0.62, 0.62, 0.62), m["mint_glow"], rot=(math.radians(35), math.radians(45), 0), bevel=0.04),
        add_torus("BeaconRing1", (0, 0, 0.48), 0.86, 0.06, m["gold"]),
        add_torus("BeaconRing2", (0, 0, 0.48), 0.68, 0.05, m["mint_glow"], (math.radians(90), 0, 0)),
    ])

    # 5. VORTEX SINGULARITY NODE (Magenta-Violet Black Hole Puller)
    reset_scene(); m = make_v6_mats()
    v_base = [
        add_cyl("VortexFoot", (0, 0, 0.25), 1.22, 0.50, m["dark"], 8, bevel=0.03),
        add_cyl("VortexDish", (0, 0, 0.70), 0.88, 0.42, m["steel"], 12, bevel=0.03),
        add_torus("VortexGlow", (0, 0, 0.95), 0.78, 0.075, m["pink_glow"]),
    ]
    for i in range(4):
        ang = i * math.pi * 0.5 + math.pi * 0.25
        v_base.append(add_box(f"ClawArm_{i}", (math.cos(ang) * 0.78, math.sin(ang) * 0.78, 1.18), (0.20, 0.28, 1.05), m["dark"], rot=(0, math.radians(-18), ang), bevel=0.02))
    export_selected(tower_dir, "tower_vortex_base.glb", v_base)
    reset_scene(); m = make_v6_mats()
    export_selected(tower_dir, "tower_vortex_head.glb", [
        add_sphere("BlackHoleCore", (0, 0, 0.55), 0.40, m["blackhole"], 3),
        add_torus("AccretionDisk1", (0, 0, 0.55), 0.78, 0.085, m["pink_glow"], (math.radians(24), 0, 0)),
        add_torus("AccretionDisk2", (0, 0, 0.55), 0.98, 0.055, m["violet_glow"], (math.radians(-30), math.radians(20), 0)),
    ])

    # 6. SIEGE MORTAR BATTERY (Heavy Rust-Orange Quad Artillery & AA Pod)
    reset_scene(); m = make_v6_mats()
    export_selected(tower_dir, "tower_mortar_base.glb", [
        add_box("MortarBase", (0, 0, 0.30), (2.10, 2.10, 0.60), m["dark"], bevel=0.05),
        add_box("ArmorSkirt", (0, 0, 0.65), (1.76, 1.76, 0.38), m["rust"], bevel=0.04),
        add_cyl("TurretRing", (0, 0, 1.00), 0.88, 0.34, m["steel"], 16),
        add_torus("MortarTrim", (0, 0, 1.18), 0.84, 0.06, m["hazard"]),
    ])
    reset_scene(); m = make_v6_mats()
    m_head = [
        add_box("PodHousing", (0, -0.05, 0.42), (1.34, 1.24, 0.78), m["rust"], rot=(math.radians(32), 0, 0), bevel=0.05),
        add_box("PodTop", (0, -0.10, 0.82), (1.28, 1.10, 0.14), m["hazard"], rot=(math.radians(32), 0, 0), bevel=0.02),
        add_box("RadarDish", (-0.72, -0.25, 0.72), (0.16, 0.54, 0.48), m["steel"], rot=(0, math.radians(-18), 0), bevel=0.02),
    ]
    for ox in (-0.34, 0.34):
        for oz in (0.28, 0.62):
            m_head.append(add_cyl(f"Tube_{ox}_{oz}", (ox, 0.56, oz + 0.18), 0.16, 0.95, m["dark"], 14, (math.radians(58), 0, 0)))
            m_head.append(add_cone(f"Warhead_{ox}_{oz}", (ox, 0.96, oz + 0.44), 0.13, 0.02, 0.24, m["amber_glow"], 12, (math.radians(-58), 0, 0)))
    export_selected(tower_dir, "tower_mortar_head.glb", m_head)
    print(f"ALL_6_TOWERS_EXPORTED: {tower_dir}")


def build_support_vehicles_and_gear(support_dir: str, weapon_dir: str) -> None:
    """Build 3D Attack Chopper Gunship, Precision Airstrike Jet, Valkyrie RPG, and Laser Designator."""
    os.makedirs(support_dir, exist_ok=True)
    os.makedirs(weapon_dir, exist_ok=True)

    # 1. ATTACK CHOPPER GUNSHIP (nose points along Blender +Y -> Godot -Z!)
    reset_scene(); m = make_v6_mats()
    chopper = [
        add_box("FuselageMain", (0, 0.0, 0.0), (1.55, 5.4, 1.38), m["gunship"], bevel=0.14),
        add_cone("NoseCone", (0, 3.25, -0.12), 0.76, 0.26, 1.45, m["dark"], 8, (math.radians(-90), 0, 0)),
        add_box("CockpitCanopy", (0, 1.95, 0.58), (1.16, 2.25, 0.72), m["glass"], rot=(math.radians(-14), 0, 0), bevel=0.08),
        add_box("TailBoom", (0, -4.4, 0.18), (0.62, 4.4, 0.68), m["gunship"], bevel=0.06),
        add_box("TailFin", (0, -6.4, 0.88), (0.20, 1.25, 1.75), m["hazard"], rot=(math.radians(22), 0, 0), bevel=0.03),
        add_box("TailStab", (0, -6.1, 0.22), (2.2, 0.62, 0.14), m["steel"], bevel=0.02),
        # Twin Stub Wings + Hydra Rocket Pods + Missile Racks
        add_box("WingL", (-2.1, 0.2, 0.05), (2.8, 1.15, 0.22), m["steel"], rot=(0, math.radians(8), 0), bevel=0.03),
        add_box("WingR", (2.1, 0.2, 0.05), (2.8, 1.15, 0.22), m["steel"], rot=(0, math.radians(-8), 0), bevel=0.03),
        add_cyl("RocketPodL", (-2.5, 0.35, -0.32), 0.34, 1.55, m["olive"], 14, (math.radians(90), 0, 0)),
        add_cyl("RocketPodR", (2.5, 0.35, -0.32), 0.34, 1.55, m["olive"], 14, (math.radians(90), 0, 0)),
        add_sphere("PodGlowL", (-2.5, 1.15, -0.32), 0.24, m["amber_glow"], 2),
        add_sphere("PodGlowR", (2.5, 1.15, -0.32), 0.24, m["amber_glow"], 2),
        # Twin Jet Turbines + Rotor Mast
        add_cyl("EngineL", (-0.98, -0.45, 0.56), 0.42, 2.2, m["dark"], 14, (math.radians(90), 0, 0)),
        add_cyl("EngineR", (0.98, -0.45, 0.56), 0.42, 2.2, m["dark"], 14, (math.radians(90), 0, 0)),
        add_cyl("RotorMast", (0, 0.1, 1.15), 0.26, 0.95, m["chrome"], 14),
        # Chin 30mm Autocannon + Searchlight
        add_sphere("ChinTurret", (0, 2.55, -0.78), 0.34, m["dark"], 2),
        add_cyl("ChinBarrel", (0, 3.35, -0.82), 0.09, 1.45, m["chrome"], 12, (math.radians(90), 0, 0)),
        add_sphere("SearchLight", (0, 3.05, -0.46), 0.18, m["cyan_glow"], 2),
        # Landing Skids
        add_cyl("SkidL", (-1.05, 0.4, -1.25), 0.08, 3.6, m["dark"], 10, (math.radians(90), 0, 0)),
        add_cyl("SkidR", (1.05, 0.4, -1.25), 0.08, 3.6, m["dark"], 10, (math.radians(90), 0, 0)),
    ]
    export_selected(support_dir, "support_chopper_body.glb", chopper)

    # Main Rotor (4-blade spinning assembly centered at origin)
    reset_scene(); m = make_v6_mats()
    rot_objs = [add_cyl("RotorHub", (0, 0, 0), 0.42, 0.28, m["hazard"], 12)]
    for i in range(4):
        ang = i * math.pi * 0.5
        rot_objs.append(add_box(f"Blade_{i}", (math.cos(ang) * 2.55, math.sin(ang) * 2.55, 0.0), (4.8, 0.32, 0.06), m["dark"], rot=(0, 0, ang), bevel=0.01))
        rot_objs.append(add_box(f"BladeTip_{i}", (math.cos(ang) * 4.85, math.sin(ang) * 4.85, 0.0), (0.35, 0.33, 0.07), m["amber_glow"], rot=(0, 0, ang)))
    export_selected(support_dir, "support_chopper_rotor.glb", rot_objs)

    # Tail Rotor
    reset_scene(); m = make_v6_mats()
    trot = [add_cyl("TailHub", (0, 0, 0), 0.14, 0.14, m["hazard"], 10, (0, math.radians(90), 0))]
    for i in range(2):
        ang = i * math.pi * 0.5
        trot.append(add_box(f"TBlade_{i}", (0, 0, 0), (0.05, 1.55, 0.16), m["dark"], rot=(ang, 0, 0)))
    export_selected(support_dir, "support_chopper_tailrotor.glb", trot)

    # 2. PRECISION AIRSTRIKE STEALTH JET (nose along Blender +Y -> Godot -Z!)
    reset_scene(); m = make_v6_mats()
    jet = [
        add_box("JetSpine", (0, 0.0, 0.0), (1.35, 7.6, 0.78), m["gunship"], bevel=0.10),
        add_cone("JetNose", (0, 4.9, -0.02), 0.68, 0.06, 2.6, m["dark"], 6, (math.radians(-90), 0, 0)),
        add_box("JetCanopy", (0, 2.2, 0.42), (0.82, 2.1, 0.46), m["glass"], bevel=0.06),
        # Swept Delta Wings
        add_box("DeltaWingL", (-3.1, -0.6, -0.04), (5.4, 2.8, 0.16), m["steel"], rot=(0, 0, math.radians(24)), bevel=0.03),
        add_box("DeltaWingR", (3.1, -0.6, -0.04), (5.4, 2.8, 0.16), m["steel"], rot=(0, 0, math.radians(-24)), bevel=0.03),
        add_box("WingTrimL", (-5.4, -1.6, -0.02), (0.55, 1.6, 0.18), m["red_glow"], rot=(0, 0, math.radians(24))),
        add_box("WingTrimR", (5.4, -1.6, -0.02), (0.55, 1.6, 0.18), m["red_glow"], rot=(0, 0, math.radians(-24))),
        # Twin Canted Tail Fins + Glowing Afterburners
        add_box("VTailL", (-1.15, -3.1, 0.85), (0.16, 1.65, 1.45), m["dark"], rot=(0, math.radians(-26), 0), bevel=0.02),
        add_box("VTailR", (1.15, -3.1, 0.85), (0.16, 1.65, 1.45), m["dark"], rot=(0, math.radians(26), 0), bevel=0.02),
        add_cyl("ThrusterL", (-0.55, -3.9, -0.02), 0.34, 0.72, m["dark"], 14, (math.radians(90), 0, 0)),
        add_cyl("ThrusterR", (0.55, -3.9, -0.02), 0.34, 0.72, m["dark"], 14, (math.radians(90), 0, 0)),
        add_sphere("AfterburnL", (-0.55, -4.35, -0.02), 0.30, m["amber_glow"], 2),
        add_sphere("AfterburnR", (0.55, -4.35, -0.02), 0.30, m["amber_glow"], 2),
    ]
    export_selected(support_dir, "support_striker_jet.glb", jet)

    # 3. VALKYRIE TACTICAL RPG (First-person heavy single-use shoulder warhead launcher, barrel +Y -> Godot -Z!)
    reset_scene(); m = make_v6_mats()
    rpg = [
        add_cyl("MainTube", (0.0, 0.10, 0.04), 0.088, 1.02, m["olive"], 18, (math.radians(90), 0, 0)),
        add_cyl("RearVent", (0.0, -0.44, 0.04), 0.112, 0.14, m["dark"], 18, (math.radians(90), 0, 0)),
        add_cyl("FrontFlare", (0.0, 0.62, 0.04), 0.118, 0.12, m["hazard"], 18, (math.radians(90), 0, 0)),
        add_cone("WarheadTip", (0.0, 0.78, 0.04), 0.086, 0.015, 0.24, m["red_glow"], 16, (math.radians(-90), 0, 0)),
        add_box("OpticPod", (-0.12, 0.22, 0.11), (0.11, 0.28, 0.13), m["dark"], bevel=0.015),
        add_sphere("OpticLens", (-0.12, 0.36, 0.11), 0.042, m["cyan_glow"], 2),
        add_box("GripMain", (0.0, 0.06, -0.09), (0.055, 0.08, 0.16), m["dark"], rot=(math.radians(-16), 0, 0), bevel=0.01),
        add_box("ForeGrip", (0.0, 0.34, -0.08), (0.06, 0.10, 0.13), m["steel"], bevel=0.01),
        add_box("HazardStripe", (0.0, 0.36, 0.13), (0.08, 0.26, 0.02), m["amber_glow"]),
    ] + add_cooling_rings("TubeRing", 0.0, -0.18, 0.42, 0.04, 0.098, 4, m["steel"])
    export_selected(weapon_dir, "wpn_valkyrie_rpg.glb", rpg)

    # 4. TACTICAL LASER DESIGNATOR / STRIKE RADIO (First-person handheld call-in device!)
    reset_scene(); m = make_v6_mats()
    desig = [
        add_box("Body", (0.0, 0.08, 0.0), (0.16, 0.26, 0.11), m["dark"], bevel=0.018),
        add_box("BumperL", (-0.09, 0.08, 0.0), (0.03, 0.24, 0.12), m["hazard"], bevel=0.008),
        add_box("BumperR", (0.09, 0.08, 0.0), (0.03, 0.24, 0.12), m["hazard"], bevel=0.008),
        add_box("TacScreen", (0.0, 0.03, 0.062), (0.12, 0.14, 0.015), m["cyan_glow"], rot=(math.radians(-20), 0, 0)),
        add_cyl("LaserBarrel", (0.04, 0.25, 0.01), 0.032, 0.12, m["steel"], 14, (math.radians(90), 0, 0)),
        add_sphere("LaserLens", (0.04, 0.31, 0.01), 0.026, m["red_glow"], 2),
        add_cyl("RadioAntenna", (-0.06, 0.16, 0.16), 0.010, 0.26, m["chrome"], 10),
        add_sphere("AntennaTip", (-0.06, 0.16, 0.29), 0.020, m["red_glow"], 2),
        add_box("Handle", (0.0, 0.02, -0.10), (0.055, 0.075, 0.14), m["dark"], rot=(math.radians(-14), 0, 0), bevel=0.01),
    ]
    export_selected(weapon_dir, "wpn_laser_designator.glb", desig)
    print(f"ALL_SUPPORT_ASSETS_EXPORTED: {support_dir}")


def build_new_td_enemies(enemy_dir: str) -> None:
    """Build 4 new Bloons-style high-density horde enemies (facing Blender +Y -> Godot -Z)."""
    os.makedirs(enemy_dir, exist_ok=True)

    # 1. MICRO SWARMER (Compact fast orb-skitterer — pops cleanly in huge swarms!)
    reset_scene(); m = make_v6_mats()
    micro = [
        add_sphere("CoreShell", (0, 0.0, 0.42), 0.28, m["rust"], 2, (1.0, 1.15, 0.82)),
        add_box("TopPlate", (0, -0.02, 0.62), (0.34, 0.38, 0.09), m["hazard"], bevel=0.02),
        add_sphere("CyclopsEye", (0, 0.28, 0.44), 0.11, m["red_glow"], 2),
        add_cone("SpikeL", (-0.18, 0.32, 0.36), 0.04, 0.008, 0.18, m["chrome"], 8, (math.radians(-80), 0, math.radians(-18))),
        add_cone("SpikeR", (0.18, 0.32, 0.36), 0.04, 0.008, 0.18, m["chrome"], 8, (math.radians(-80), 0, math.radians(18))),
    ]
    for side in (-1.0, 1.0):
        for ly in (-0.18, 0.16):
            micro.append(add_box(f"Leg_{side}_{ly}", (side * 0.34, ly, 0.20), (0.28, 0.07, 0.07), m["dark"], rot=(0, math.radians(side * 42), 0)))
    export_selected(enemy_dir, "enemy_micro_swarmer.glb", micro)

    # 2. SPLITTER CARRIER (Armored hive carrier with 4 visible glowing swarm pods on back!)
    reset_scene(); m = make_v6_mats()
    carrier = [
        add_box("FootL", (-0.34, 0.08, 0.10), (0.34, 0.46, 0.20), m["dark"], bevel=0.03),
        add_box("FootR", (0.34, 0.08, 0.10), (0.34, 0.46, 0.20), m["dark"], bevel=0.03),
        add_box("LegL", (-0.34, 0, 0.52), (0.26, 0.30, 0.68), m["steel"], bevel=0.03),
        add_box("LegR", (0.34, 0, 0.52), (0.26, 0.30, 0.68), m["steel"], bevel=0.03),
        add_box("HiveHull", (0, -0.04, 1.32), (1.12, 0.92, 0.96), m["gold"], bevel=0.07),
        add_box("FrontArmor", (0, 0.44, 1.32), (0.86, 0.18, 0.72), m["dark"], bevel=0.04),
        add_box("Head", (0, 0.18, 1.98), (0.48, 0.44, 0.38), m["steel"], bevel=0.04),
        add_box("Visor", (0, 0.42, 1.98), (0.38, 0.06, 0.12), m["amber_glow"]),
    ]
    # 4 glowing detachable Swarm Pods mounted on dorsal rack!
    for ox in (-0.34, 0.34):
        for oy in (-0.42, -0.10):
            carrier.append(add_sphere(f"Pod_{ox}_{oy}", (ox, oy, 1.88), 0.22, m["amber_glow"], 2))
            carrier.append(add_torus(f"PodRing_{ox}_{oy}", (ox, oy, 1.88), 0.23, 0.035, m["dark"]))
    export_selected(enemy_dir, "enemy_splitter_carrier.glb", carrier)

    # 3. HOVER SKIMMER (Airborne twin-rotor plasma drone — flies 3.8m above ground!)
    reset_scene(); m = make_v6_mats()
    skimmer = [
        add_box("AirHull", (0, 0.0, 0.50), (0.72, 1.25, 0.38), m["steel"], bevel=0.06),
        add_cone("AirNose", (0, 0.82, 0.50), 0.32, 0.05, 0.55, m["dark"], 8, (math.radians(-90), 0, 0)),
        add_sphere("AirSensor", (0, 0.66, 0.62), 0.16, m["cyan_glow"], 2),
        add_box("WingBar", (0, -0.05, 0.54), (2.05, 0.34, 0.12), m["dark"], bevel=0.02),
        add_torus("ThrusterRingL", (-0.98, -0.05, 0.52), 0.34, 0.065, m["cyan_glow"]),
        add_torus("ThrusterRingR", (0.98, -0.05, 0.52), 0.34, 0.065, m["cyan_glow"]),
        add_cyl("ThrusterCoreL", (-0.98, -0.05, 0.52), 0.24, 0.16, m["dark"], 14),
        add_cyl("ThrusterCoreR", (0.98, -0.05, 0.52), 0.24, 0.16, m["dark"], 14),
        add_cyl("UnderGun", (0, 0.45, 0.22), 0.07, 0.55, m["chrome"], 12, (math.radians(90), 0, 0)),
    ]
    export_selected(enemy_dir, "enemy_hover_skimmer.glb", skimmer)

    # 4. PHASE RUNNER (Ultra-fast neon-magenta sprinter assassin)
    reset_scene(); m = make_v6_mats()
    runner = [
        add_cone("LegL", (-0.16, 0.05, 0.46), 0.10, 0.04, 0.92, m["dark"], 10),
        add_cone("LegR", (0.16, -0.05, 0.46), 0.10, 0.04, 0.92, m["dark"], 10),
        add_box("Torso", (0, 0.06, 1.24), (0.44, 0.34, 0.62), m["dark"], rot=(math.radians(18), 0, 0), bevel=0.04),
        add_box("EnergySpine", (0, -0.14, 1.32), (0.14, 0.18, 0.52), m["pink_glow"], rot=(math.radians(18), 0, 0)),
        add_box("AeroFinL", (-0.32, -0.16, 1.48), (0.06, 0.42, 0.62), m["pink_glow"], rot=(math.radians(-30), math.radians(-22), 0)),
        add_box("AeroFinR", (0.32, -0.16, 1.48), (0.06, 0.42, 0.62), m["pink_glow"], rot=(math.radians(-30), math.radians(22), 0)),
        add_cone("Head", (0, 0.24, 1.72), 0.19, 0.04, 0.44, m["steel"], 8, (math.radians(-70), 0, 0)),
        add_sphere("HeadGlow", (0, 0.36, 1.72), 0.11, m["pink_glow"], 2),
    ]
    export_selected(enemy_dir, "enemy_phase_runner.glb", runner)
    print(f"ALL_4_TD_ENEMIES_EXPORTED: {enemy_dir}")


def main() -> None:
    gen_root = parse_output_dir(os.path.join("kf_arena", "assets", "generated"))
    map_dir = os.path.join(gen_root, "map")
    tower_dir = os.path.join(gen_root, "towers")
    support_dir = os.path.join(gen_root, "support")
    weapon_dir = os.path.join(gen_root, "weapons")
    enemy_dir = os.path.join(gen_root, "enemies")
    os.makedirs(map_dir, exist_ok=True)
    build_aegis_conduit_map(map_dir)
    build_all_6_towers(tower_dir)
    build_support_vehicles_and_gear(support_dir, weapon_dir)
    build_new_td_enemies(enemy_dir)
    print("ALL_V6_ASSETS_EXPORTED")


if __name__ == "__main__":
    main()
