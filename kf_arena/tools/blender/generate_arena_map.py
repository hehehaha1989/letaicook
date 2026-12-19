"""Headless Blender 4.4.3 generator for the Thermal Foundry Atrium arena (56m x 56m).

Exports 6 GLBs + arena_layout.json into target output directory:
  - arena_shell.glb
  - arena_cover_props.glb
  - arena_trader_pod.glb
  - arena_spawn_gate.glb
  - pickup_ammo.glb
  - pickup_medkit.glb
  - arena_layout.json

Usage:
  blender --background --python kf_arena/tools/blender/generate_arena_map.py -- kf_arena/assets/generated/map
"""

import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from blender_common import (
    add_box,
    add_cyl,
    blender_to_godot_pos,
    blender_to_godot_size,
    export_selected,
    make_material,
    parse_output_dir,
    reset_scene,
)


def make_arena_materials() -> dict:
    return {
        "floor": make_material("FoundryFloor", (0.20, 0.22, 0.26), metallic=0.12, roughness=0.80),
        "floor_trim": make_material("FloorTrim", (0.14, 0.16, 0.20), metallic=0.25, roughness=0.65),
        "wall": make_material("FoundryWall", (0.24, 0.27, 0.32), metallic=0.18, roughness=0.72),
        "wall_dark": make_material("WallDark", (0.13, 0.15, 0.19), metallic=0.45, roughness=0.55),
        "steel": make_material("IndustrialSteel", (0.34, 0.38, 0.44), metallic=0.72, roughness=0.38),
        "catwalk": make_material("CatwalkDeck", (0.26, 0.31, 0.38), metallic=0.65, roughness=0.45),
        "hazard": make_material("HazardAmber", (0.95, 0.62, 0.10), metallic=0.10, roughness=0.42),
        "cargo_blue": make_material("CargoBlue", (0.18, 0.36, 0.56), metallic=0.28, roughness=0.52),
        "cargo_rust": make_material("CargoRust", (0.58, 0.28, 0.18), metallic=0.25, roughness=0.58),
        "crate": make_material("SupplyCrate", (0.42, 0.35, 0.26), metallic=0.10, roughness=0.70),
        "cyan_glow": make_material(
            "CyanGlow", (0.12, 0.78, 0.96), metallic=0.1, roughness=0.25, emission=(0.10, 0.76, 0.95), emission_strength=1.45
        ),
        "amber_glow": make_material(
            "AmberGlow", (0.98, 0.44, 0.08), metallic=0.1, roughness=0.28, emission=(0.95, 0.38, 0.06), emission_strength=1.55
        ),
        "red_glow": make_material(
            "RedGlow", (0.96, 0.16, 0.14), metallic=0.1, roughness=0.25, emission=(0.96, 0.14, 0.12), emission_strength=1.80
        ),
        "mint_glow": make_material(
            "MintGlow", (0.16, 0.90, 0.58), metallic=0.1, roughness=0.25, emission=(0.14, 0.88, 0.54), emission_strength=1.50
        ),
        "ammo_olive": make_material("AmmoOlive", (0.28, 0.38, 0.24), metallic=0.35, roughness=0.52),
        "med_white": make_material("MedWhite", (0.90, 0.94, 0.96), metallic=0.15, roughness=0.35),
    }


def _record_box(
    colliders: list,
    name: str,
    bx: float,
    by: float,
    bz: float,
    sx: float,
    sy: float,
    sz: float,
    kind: str,
    minimap: bool = True,
) -> None:
    colliders.append(
        {
            "name": name,
            "center": blender_to_godot_pos(bx, by, bz),
            "size": blender_to_godot_size(sx, sy, sz),
            "kind": kind,
            "minimap": minimap,
        }
    )


def build_arena_shell_and_layout(out_dir: str) -> dict:
    reset_scene()
    m = make_arena_materials()
    objs = []
    colliders = []
    ramps = []

    half = 28.0
    wall_h = 5.6
    wall_t = 1.6

    # Main floor slab (top at bz = 0)
    objs.append(add_box("FloorSlab", (0.0, 0.0, -0.4), (half * 2.0 + 2.0, half * 2.0 + 2.0, 0.8), m["floor"], bevel=0.0))

    # Subtle floor lane strips & industrial floor plates for rich depth perception
    objs.append(add_box("LaneNS", (0.0, 0.0, 0.015), (4.6, 52.0, 0.03), m["floor_trim"], bevel=0.0))
    objs.append(add_box("LaneEW", (0.0, 0.0, 0.015), (52.0, 4.6, 0.03), m["floor_trim"], bevel=0.0))
    objs.append(add_box("HazardRingN", (0.0, 17.5, 0.025), (14.0, 0.38, 0.03), m["hazard"], bevel=0.0))
    objs.append(add_box("HazardRingS", (0.0, -10.5, 0.025), (10.0, 0.35, 0.03), m["hazard"], bevel=0.0))
    # Glowing cyan floor guide chevrons pointing North toward Trader Bay
    for idx, gy in enumerate([6.5, 10.5, 14.5]):
        objs.append(add_box(f"TraderGuideL_{idx}", (-0.55, gy, 0.03), (1.3, 0.22, 0.02), m["cyan_glow"], rot=(0, 0, math.radians(-35)), bevel=0.0))
        objs.append(add_box(f"TraderGuideR_{idx}", (0.55, gy, 0.03), (1.3, 0.22, 0.02), m["cyan_glow"], rot=(0, 0, math.radians(35)), bevel=0.0))
    # Industrial recessed steel floor grate pads
    for gx in (-16.0, -8.0, 8.0):
        for gy in (-12.0, 12.0):
            objs.append(add_box(f"FloorGrate_{gx}_{gy}", (gx, gy, 0.014), (4.2, 4.2, 0.028), m["wall_dark"], bevel=0.0))

    # Perimeter walls + structural ribbed pilasters
    wall_defs = [
        ("WallNorth", 0.0, half, wall_h * 0.5, half * 2.0 + wall_t, wall_t, wall_h),
        ("WallSouth", 0.0, -half, wall_h * 0.5, half * 2.0 + wall_t, wall_t, wall_h),
        ("WallEast", half, 0.0, wall_h * 0.5, wall_t, half * 2.0 + wall_t, wall_h),
        ("WallWest", -half, 0.0, wall_h * 0.5, wall_t, half * 2.0 + wall_t, wall_h),
    ]
    for name, bx, by, bz, sx, sy, sz in wall_defs:
        objs.append(add_box(name, (bx, by, bz), (sx, sy, sz), m["wall"], bevel=0.04))
        _record_box(colliders, name, bx, by, bz, sx, sy, sz, "wall", True)
        objs.append(add_box(name + "_Band", (bx, by, wall_h - 0.35), (sx + 0.15, sy + 0.15, 0.45), m["wall_dark"], bevel=0.0))
        objs.append(add_box(name + "_BaseSkirt", (bx, by, 0.35), (sx + 0.20, sy + 0.20, 0.70), m["wall_dark"], bevel=0.0))
    for p_off in (-18.0, -6.0, 6.0, 18.0):
        objs.append(add_box(f"PilasterN_{p_off}", (p_off, half - 0.9, 2.8), (1.1, 0.55, 5.6), m["steel"], bevel=0.03))
        objs.append(add_box(f"PilasterS_{p_off}", (p_off, -half + 0.9, 2.8), (1.1, 0.55, 5.6), m["steel"], bevel=0.03))
        objs.append(add_box(f"PilasterE_{p_off}", (half - 0.9, p_off, 2.8), (0.55, 1.1, 5.6), m["steel"], bevel=0.03))

    # Overhead gantry crane bridge + reactor coolant conduits linking West Furnace to Center
    objs.append(add_box("GantryRailL", (-24.0, 0.0, 8.8), (0.8, 54.0, 0.9), m["hazard"], bevel=0.02))
    objs.append(add_box("GantryRailR", (24.0, 0.0, 8.8), (0.8, 54.0, 0.9), m["hazard"], bevel=0.02))
    objs.append(add_box("GantryBridge", (0.0, 7.5, 9.2), (48.0, 2.2, 1.1), m["hazard"], bevel=0.03))
    objs.append(add_box("GantryHookPod", (-4.0, 7.5, 8.1), (3.0, 2.4, 1.2), m["wall_dark"], bevel=0.04))
    for py in (-1.4, 1.4):
        objs.append(add_cyl(f"CoolantPipeW_{py}", (-13.0, py, 5.1), 0.34, 24.0, m["steel"], 12, (0.0, math.radians(90), 0.0)))
        objs.append(add_cyl(f"CoolantGlowW_{py}", (-13.0, py, 5.1), 0.38, 1.2, m["cyan_glow"], 12, (0.0, math.radians(90), 0.0)))

    # Corner watch pillars
    for idx, (cx, cy) in enumerate([(-25.5, 25.5), (25.5, 25.5), (-25.5, -25.5), (25.5, -25.5)]):
        objs.append(add_box(f"CornerPillar_{idx}", (cx, cy, 3.6), (3.2, 3.2, 7.2), m["wall_dark"], bevel=0.06))
        objs.append(add_box(f"CornerLight_{idx}", (cx, cy, 6.2), (3.35, 3.35, 0.28), m["amber_glow"], bevel=0.0))
        _record_box(colliders, f"CornerPillar_{idx}", cx, cy, 3.6, 3.2, 3.2, 7.2, "pillar", True)

    # Overhead industrial roof trusses (visual framing, no collision)
    for idx, ty in enumerate([-16.0, 0.0, 16.0]):
        objs.append(add_box(f"RoofBeam_{idx}", (0.0, ty, 10.6), (56.0, 1.0, 0.9), m["wall_dark"], bevel=0.03))
        objs.append(add_box(f"RoofStrip_{idx}", (0.0, ty, 10.05), (34.0, 0.22, 0.16), m["cyan_glow"], bevel=0.0))

    # East elevated catwalk deck (top surface at bz = 3.2)
    deck_x, deck_y, deck_w, deck_l, deck_t = 19.0, 0.0, 14.0, 24.0, 0.48
    deck_top = 3.2
    deck_cz = deck_top - deck_t * 0.5
    objs.append(add_box("EastCatwalkDeck", (deck_x, deck_y, deck_cz), (deck_w, deck_l, deck_t), m["catwalk"], bevel=0.03))
    objs.append(add_box("EastCatwalkTrim", (deck_x - deck_w * 0.5 + 0.18, deck_y, deck_top - 0.12), (0.36, deck_l, 0.30), m["hazard"], bevel=0.01))
    _record_box(colliders, "EastCatwalkDeck", deck_x, deck_y, deck_cz, deck_w, deck_l, deck_t, "platform", True)

    # Support columns under East Catwalk
    for idx, (px, py) in enumerate([(13.0, -10.5), (13.0, 0.0), (13.0, 10.5), (24.5, -10.5), (24.5, 10.5)]):
        objs.append(add_box(f"CatwalkCol_{idx}", (px, py, (deck_top - deck_t) * 0.5), (0.9, 0.9, deck_top - deck_t), m["steel"], bevel=0.03))
        _record_box(colliders, f"CatwalkCol_{idx}", px, py, (deck_top - deck_t) * 0.5, 0.9, 0.9, deck_top - deck_t, "pillar", False)

    # Two smooth walkable ramps connecting ground (bz=0) to East Catwalk (bz=3.2)
    # Ramp run = 8.0m along Y, width = 4.6m along X, rise = 3.2m
    run_len = 8.0
    ramp_w = 4.6
    ramp_thick = 0.40
    slope_rad = math.atan2(deck_top, run_len)
    ramp_len = math.hypot(run_len, deck_top)
    # Offset slab center downward along slope normal so top face connects (bz=0) to (bz=3.2)
    n_z_off = (ramp_thick * 0.5) * math.cos(slope_rad)

    # North-East Ramp: low at North (by=+20, bz=0), high at South (by=+12, bz=3.2)
    ne_bx, ne_by, ne_bz = 16.5, 16.0, deck_top * 0.5 - n_z_off
    ne_rot = (-slope_rad, 0.0, 0.0)
    objs.append(add_box("RampNE", (ne_bx, ne_by, ne_bz), (ramp_w, ramp_len, ramp_thick), m["catwalk"], rot=ne_rot, bevel=0.02))
    objs.append(add_box("RampNE_Edge", (ne_bx - ramp_w * 0.5 + 0.14, ne_by, ne_bz + 0.16), (0.24, ramp_len, 0.14), m["hazard"], rot=ne_rot, bevel=0.0))
    ramps.append(
        {
            "name": "RampNE",
            "center": blender_to_godot_pos(ne_bx, ne_by, ne_bz),
            "size": blender_to_godot_size(ramp_w, ramp_len, ramp_thick),
            "rot_deg": [round(math.degrees(-slope_rad), 3), 0.0, 0.0],
            "top_pos": blender_to_godot_pos(ne_bx, 12.0, deck_top),
            "bottom_pos": blender_to_godot_pos(ne_bx, 20.0, 0.0),
        }
    )

    # South-East Ramp: low at South (by=-20, bz=0), high at North (by=-12, bz=3.2)
    se_bx, se_by, se_bz = 16.5, -16.0, deck_top * 0.5 - n_z_off
    se_rot = (slope_rad, 0.0, 0.0)
    objs.append(add_box("RampSE", (se_bx, se_by, se_bz), (ramp_w, ramp_len, ramp_thick), m["catwalk"], rot=se_rot, bevel=0.02))
    objs.append(add_box("RampSE_Edge", (se_bx - ramp_w * 0.5 + 0.14, se_by, se_bz + 0.16), (0.24, ramp_len, 0.14), m["hazard"], rot=se_rot, bevel=0.0))
    ramps.append(
        {
            "name": "RampSE",
            "center": blender_to_godot_pos(se_bx, se_by, se_bz),
            "size": blender_to_godot_size(ramp_w, ramp_len, ramp_thick),
            "rot_deg": [round(math.degrees(slope_rad), 3), 0.0, 0.0],
            "top_pos": blender_to_godot_pos(se_bx, -12.0, deck_top),
            "bottom_pos": blender_to_godot_pos(se_bx, -20.0, 0.0),
        }
    )

    # Catwalk upper waist cover (safe sniper/kiting spot)
    for idx, (cx, cy, sx, sy) in enumerate([
        (12.55, 0.0, 0.55, 6.2),
        (12.55, 7.6, 0.55, 3.6),
        (12.55, -7.6, 0.55, 3.6),
    ]):
        objs.append(add_box(f"CatwalkCover_{idx}", (cx, cy, deck_top + 0.55), (sx, sy, 1.1), m["steel"], bevel=0.03))
        _record_box(colliders, f"CatwalkCover_{idx}", cx, cy, deck_top + 0.55, sx, sy, 1.1, "cover", False)

    # West Furnace Smelter decorative glowing vents on west wall
    for idx, vy in enumerate([-14.0, -4.5, 4.5, 14.0]):
        objs.append(add_box(f"FurnaceFrame_{idx}", (-26.7, vy, 2.2), (0.9, 3.8, 3.6), m["wall_dark"], bevel=0.04))
        objs.append(add_box(f"FurnaceGlow_{idx}", (-26.15, vy, 2.1), (0.18, 2.8, 2.5), m["amber_glow"], bevel=0.0))

    export_selected(out_dir, "arena_shell.glb", objs)
    return {"colliders": colliders, "ramps": ramps}


def build_cover_props(out_dir: str, colliders: list) -> None:
    reset_scene()
    m = make_arena_materials()
    objs = []

    # Central Reactor Core pedestal (octagonal) + caged containment core (PS3 industrial detail!)
    objs.append(add_cyl("ReactorPedestal", (0.0, 0.0, 0.55), 3.1, 1.1, m["wall_dark"], vertices=8, bevel=0.05))
    objs.append(add_cyl("ReactorCoreGlow", (0.0, 0.0, 2.9), 1.18, 3.6, m["cyan_glow"], vertices=12))
    for rz in (1.75, 2.90, 4.05):
        objs.append(add_cyl(f"ReactorBand_{rz}", (0.0, 0.0, rz), 1.52, 0.24, m["wall_dark"], vertices=8, bevel=0.02))
    for ridx in range(4):
        ang = ridx * math.pi * 0.5 + math.pi * 0.25
        objs.append(add_box(f"ReactorRib_{ridx}", (math.cos(ang) * 1.48, math.sin(ang) * 1.48, 2.9), (0.28, 0.28, 3.8), m["steel"], rot=(0, 0, ang), bevel=0.02))
    objs.append(add_cyl("ReactorCap", (0.0, 0.0, 4.9), 2.5, 0.75, m["steel"], vertices=8, bevel=0.04))
    objs.append(add_cyl("ReactorRing", (0.0, 0.0, 1.18), 3.22, 0.16, m["hazard"], vertices=8))
    _record_box(colliders, "ReactorCore", 0.0, 0.0, 2.5, 5.4, 5.4, 5.0, "pillar", True)

    # 4 waist-high tactical cover walls framing the center courtyard
    center_covers = [
        ("CoverN", 0.0, 7.6, 5.2, 0.75, 1.2),
        ("CoverS", 0.0, -7.6, 5.2, 0.75, 1.2),
        ("CoverE", 7.4, 0.0, 0.75, 5.2, 1.2),
        ("CoverW", -7.4, 0.0, 0.75, 5.2, 1.2),
    ]
    for name, bx, by, sx, sy, sz in center_covers:
        objs.append(add_box(name, (bx, by, sz * 0.5), (sx, sy, sz), m["steel"], bevel=0.04))
        objs.append(add_box(name + "_Trim", (bx, by, sz - 0.12), (sx + 0.05, sy + 0.05, 0.16), m["hazard"], bevel=0.01))
        _record_box(colliders, name, bx, by, sz * 0.5, sx, sy, sz, "cover", True)

    # West Furnace heavy pillars (shotgun / flamer flanking lanes)
    for idx, (px, py) in enumerate([(-15.5, 9.5), (-15.5, -9.5), (-20.5, 0.0), (-12.8, 0.0)]):
        objs.append(add_box(f"WestPillar_{idx}", (px, py, 2.4), (2.2, 2.2, 4.8), m["wall_dark"], bevel=0.05))
        objs.append(add_box(f"WestPillarGlow_{idx}", (px, py, 1.7), (2.32, 2.32, 0.22), m["amber_glow"], bevel=0.0))
        _record_box(colliders, f"WestPillar_{idx}", px, py, 2.4, 2.2, 2.2, 4.8, "pillar", True)

    # South Cargo Loading Dock shipping containers & supply crates
    cargo_blocks = [
        ("CargoBlue1", -7.5, -17.0, 6.0, 2.6, 2.7, m["cargo_blue"]),
        ("CargoRust1", 6.5, -17.5, 5.8, 2.6, 2.7, m["cargo_rust"]),
        ("CrateStack1", -13.5, -18.5, 2.2, 2.2, 1.6, m["crate"]),
        ("CrateStack2", -13.5, -18.5, 1.3, 1.3, 1.0, m["crate"]),
    ]
    for name, bx, by, sx, sy, sz, mat in cargo_blocks:
        cz = 2.1 if name == "CrateStack2" else sz * 0.5
        objs.append(add_box(name, (bx, by, cz), (sx, sy, sz), mat, bevel=0.04))
        if name != "CrateStack2":
            _record_box(colliders, name, bx, by, sz * 0.5, sx, sy, sz, "cover", True)

    # Protective bollards around North Trader alcove
    for idx, bx in enumerate([-5.2, -3.4, 3.4, 5.2]):
        objs.append(add_cyl(f"TraderBollard_{idx}", (bx, 18.8, 0.55), 0.24, 1.1, m["hazard"], vertices=12))
        _record_box(colliders, f"TraderBollard_{idx}", bx, 18.8, 0.55, 0.55, 0.55, 1.1, "cover", False)

    # Low crate on side of North lane
    objs.append(add_box("NorthCrateW", (-8.8, 16.5, 0.7), (2.4, 1.8, 1.4), m["crate"], bevel=0.03))
    _record_box(colliders, "NorthCrateW", -8.8, 16.5, 0.7, 2.4, 1.8, 1.4, "cover", True)

    export_selected(out_dir, "arena_cover_props.glb", objs)


def build_trader_pod(out_dir: str) -> None:
    reset_scene()
    m = make_arena_materials()
    objs = []
    # Origin at bottom center of trader pod facing South (-Y -> Godot +Z)
    objs.append(add_box("PodBase", (0.0, 0.0, 0.16), (4.6, 2.8, 0.32), m["wall_dark"], bevel=0.03))
    objs.append(add_box("PodBody", (0.0, 0.65, 1.55), (3.8, 1.2, 2.6), m["steel"], bevel=0.05))
    objs.append(add_box("PodScreen", (0.0, 0.02, 1.75), (2.6, 0.12, 1.2), m["cyan_glow"], bevel=0.02))
    objs.append(add_box("PodArchL", (-2.0, 0.0, 1.8), (0.45, 0.65, 3.6), m["wall_dark"], bevel=0.03))
    objs.append(add_box("PodArchR", (2.0, 0.0, 1.8), (0.45, 0.65, 3.6), m["wall_dark"], bevel=0.03))
    objs.append(add_box("PodArchTop", (0.0, 0.0, 3.7), (4.6, 0.78, 0.45), m["hazard"], bevel=0.03))
    objs.append(add_box("PodBeacon", (0.0, 0.0, 4.05), (3.2, 0.25, 0.24), m["cyan_glow"], bevel=0.0))
    objs.append(add_box("PodCounter", (0.0, -0.35, 0.75), (3.0, 0.85, 0.9), m["wall_dark"], bevel=0.03))
    export_selected(out_dir, "arena_trader_pod.glb", objs)


def build_spawn_gate(out_dir: str) -> None:
    reset_scene()
    m = make_arena_materials()
    objs = []
    # Origin at bottom center, portal facing -Y (Godot +Z)
    objs.append(add_box("GatePillarL", (-1.9, 0.0, 1.9), (0.55, 0.9, 3.8), m["wall_dark"], bevel=0.03))
    objs.append(add_box("GatePillarR", (1.9, 0.0, 1.9), (0.55, 0.9, 3.8), m["wall_dark"], bevel=0.03))
    objs.append(add_box("GateHeader", (0.0, 0.0, 3.85), (4.5, 1.0, 0.58), m["hazard"], bevel=0.03))
    objs.append(add_box("GateEnergy", (0.0, 0.12, 1.82), (3.2, 0.14, 3.35), m["red_glow"], bevel=0.0))
    export_selected(out_dir, "arena_spawn_gate.glb", objs)


def build_pickup_ammo(out_dir: str) -> None:
    reset_scene()
    m = make_arena_materials()
    objs = []
    objs.append(add_box("AmmoBody", (0.0, 0.0, 0.28), (0.76, 0.48, 0.42), m["ammo_olive"], bevel=0.03))
    objs.append(add_box("AmmoLid", (0.0, 0.0, 0.52), (0.80, 0.52, 0.10), m["steel"], bevel=0.02))
    objs.append(add_box("AmmoStripe", (0.0, 0.0, 0.34), (0.79, 0.51, 0.08), m["amber_glow"], bevel=0.0))
    objs.append(add_box("AmmoHandle", (0.0, 0.0, 0.62), (0.28, 0.08, 0.12), m["hazard"], bevel=0.01))
    export_selected(out_dir, "pickup_ammo.glb", objs)


def build_pickup_medkit(out_dir: str) -> None:
    reset_scene()
    m = make_arena_materials()
    objs = []
    objs.append(add_box("MedBody", (0.0, 0.0, 0.26), (0.68, 0.48, 0.34), m["med_white"], bevel=0.04))
    objs.append(add_box("MedCrossH", (0.0, 0.0, 0.45), (0.34, 0.11, 0.06), m["mint_glow"], bevel=0.0))
    objs.append(add_box("MedCrossV", (0.0, 0.0, 0.45), (0.11, 0.34, 0.06), m["mint_glow"], bevel=0.0))
    objs.append(add_box("MedBand", (0.0, 0.0, 0.26), (0.71, 0.51, 0.06), m["mint_glow"], bevel=0.0))
    export_selected(out_dir, "pickup_medkit.glb", objs)


def build_hangar_pedestal(out_dir: str) -> None:
    reset_scene()
    m = make_arena_materials()
    objs = [
        add_cyl("StageBase", (0.0, 0.0, -0.22), 1.35, 0.24, m["wall_dark"], vertices=8, bevel=0.03),
        add_cyl("StageTop", (0.0, 0.0, -0.08), 1.12, 0.08, m["steel"], vertices=8, bevel=0.015),
        add_cyl("StageInnerCap", (0.0, 0.0, -0.035), 0.72, 0.04, m["wall_dark"], vertices=8, bevel=0.01),
        add_cyl("StageGlowRing", (0.0, 0.0, -0.045), 0.92, 0.022, m["cyan_glow"], vertices=24),
        add_cyl("StageOuterRing", (0.0, 0.0, -0.28), 1.50, 0.05, m["hazard"], vertices=8),
    ]
    for idx in range(4):
        ang = idx * math.pi * 0.5
        objs.append(add_box(f"StageSpoke_{idx}", (math.cos(ang) * 0.85, math.sin(ang) * 0.85, -0.03), (0.36, 0.10, 0.04), m["steel"], rot=(0, 0, ang), bevel=0.008))
    export_selected(out_dir, "hangar_pedestal.glb", objs)


def main() -> None:
    out_dir = parse_output_dir(os.path.join("kf_arena", "assets", "generated", "map"))
    os.makedirs(out_dir, exist_ok=True)

    shell_info = build_arena_shell_and_layout(out_dir)
    colliders = shell_info["colliders"]
    ramps = shell_info["ramps"]
    build_cover_props(out_dir, colliders)
    build_trader_pod(out_dir)
    build_spawn_gate(out_dir)
    build_pickup_ammo(out_dir)
    build_pickup_medkit(out_dir)
    build_hangar_pedestal(out_dir)

    # Spawn gates in Blender coords (x, y, z) + facing yaw in Godot radians
    # Gate faces Godot +Z when yaw=0; +X when yaw=pi/2; -X when yaw=-pi/2; -Z when yaw=pi
    raw_gates = [
        ("gate_north_w", -13.0, 26.8, 0.0, 0.0),
        ("gate_north_e", 11.5, 26.8, 0.0, 0.0),
        ("gate_south_w", -12.0, -26.8, 0.0, round(math.pi, 4)),
        ("gate_south_e", 12.0, -26.8, 0.0, round(math.pi, 4)),
        ("gate_west_mid", -26.8, 0.0, 0.0, round(math.pi * 0.5, 4)),
        ("gate_east_deck", 26.8, 0.0, 3.2, round(-math.pi * 0.5, 4)),
    ]
    spawn_gates = [
        {"id": gid, "pos": blender_to_godot_pos(bx, by, bz), "facing_yaw": yaw}
        for gid, bx, by, bz, yaw in raw_gates
    ]

    raw_pickups = [
        ("ammo_center_w", -5.2, 4.0, 0.0, "ammo"),
        ("ammo_catwalk", 21.5, 3.5, 3.2, "ammo"),
        ("ammo_south_dock", 0.0, -20.5, 0.0, "ammo"),
        ("med_center_e", 5.2, -4.0, 0.0, "medkit"),
        ("med_west_furnace", -21.5, 11.0, 0.0, "medkit"),
        ("med_catwalk_s", 21.5, -5.5, 3.2, "medkit"),
    ]
    pickup_pads = [
        {"id": pid, "pos": blender_to_godot_pos(bx, by, bz), "type": ptype}
        for pid, bx, by, bz, ptype in raw_pickups
    ]

    layout = {
        "bounds": {"min_x": -28.0, "max_x": 28.0, "min_z": -28.0, "max_z": 28.0},
        "player_spawn": blender_to_godot_pos(3.8, -11.5, 1.0),
        "trader_pod": {
            "pos": blender_to_godot_pos(0.0, 21.5, 0.0),
            "interact_radius": 4.4,
        },
        "box_colliders": colliders,
        "ramps": ramps,
        "spawn_gates": spawn_gates,
        "pickup_pads": pickup_pads,
    }
    layout_path = os.path.join(out_dir, "arena_layout.json")
    with open(layout_path, "w", encoding="utf-8") as f:
        json.dump(layout, f, indent=2)
    print(f"WROTE_LAYOUT: {layout_path} ({len(colliders)} colliders, {len(ramps)} ramps, {len(spawn_gates)} gates)")


if __name__ == "__main__":
    main()
