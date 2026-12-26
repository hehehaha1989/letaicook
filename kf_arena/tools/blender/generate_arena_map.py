"""Headless Blender 4.4.3 generator for ALL 3 Expanded Aether Foundry Arenas + Interactive Props.

Maps generated (all deterministically aligned between GLB geometry & JSON colliders):
  1. foundry_atrium    (84m x 84m) — Expanded Thermal Foundry with Dual Catwalks + Cross-Bridge
     -> arena_shell.glb, arena_cover_props.glb, arena_layout_foundry_atrium.json (+ arena_layout.json alias)
  2. cryo_vault        (92m x 92m) — Sub-Zero Cryo Containment Hub with 4 Corner Mezzanines
     -> map_cryo_vault_shell.glb, map_cryo_vault_props.glb, arena_layout_cryo_vault.json
  3. skybridge_transit (108m x 68m) — Sunset Maglev Rail Terminal with Parked Train Cars & Concourse
     -> map_skybridge_transit_shell.glb, map_skybridge_transit_props.glb, arena_layout_skybridge_transit.json

Shared props generated:
  - arena_trader_pod.glb, arena_spawn_gate.glb, pickup_ammo.glb, pickup_medkit.glb, hangar_pedestal.glb
  - jump_pad.glb (interactive kinetic launch pad)
  - turret_sentry_base.glb & turret_sentry_head.glb (Engineer animated 3D deployable sentry turret!)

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
    add_cone,
    add_cyl,
    add_sphere,
    add_torus,
    blender_to_godot_pos,
    blender_to_godot_size,
    export_selected,
    make_material,
    parse_output_dir,
    reset_scene,
)


def make_arena_materials() -> dict:
    return {
        "floor": make_material("FoundryFloor", (0.20, 0.22, 0.26), metallic=0.14, roughness=0.78),
        "floor_trim": make_material("FloorTrim", (0.14, 0.16, 0.20), metallic=0.25, roughness=0.65),
        "wall": make_material("FoundryWall", (0.24, 0.27, 0.32), metallic=0.18, roughness=0.72),
        "wall_dark": make_material("WallDark", (0.13, 0.15, 0.19), metallic=0.45, roughness=0.55),
        "steel": make_material("IndustrialSteel", (0.36, 0.41, 0.48), metallic=0.74, roughness=0.36),
        "catwalk": make_material("CatwalkDeck", (0.26, 0.31, 0.38), metallic=0.65, roughness=0.45),
        "hazard": make_material("HazardAmber", (0.95, 0.62, 0.10), metallic=0.12, roughness=0.42),
        "cargo_blue": make_material("CargoBlue", (0.18, 0.36, 0.56), metallic=0.28, roughness=0.52),
        "cargo_rust": make_material("CargoRust", (0.58, 0.28, 0.18), metallic=0.25, roughness=0.58),
        "crate": make_material("SupplyCrate", (0.42, 0.35, 0.26), metallic=0.10, roughness=0.70),
        "cyan_glow": make_material(
            "CyanGlow", (0.12, 0.78, 0.96), metallic=0.1, roughness=0.25, emission=(0.10, 0.76, 0.95), emission_strength=1.55
        ),
        "amber_glow": make_material(
            "AmberGlow", (0.98, 0.44, 0.08), metallic=0.1, roughness=0.28, emission=(0.95, 0.38, 0.06), emission_strength=1.65
        ),
        "red_glow": make_material(
            "RedGlow", (0.96, 0.16, 0.14), metallic=0.1, roughness=0.25, emission=(0.96, 0.14, 0.12), emission_strength=1.85
        ),
        "mint_glow": make_material(
            "MintGlow", (0.16, 0.90, 0.58), metallic=0.1, roughness=0.25, emission=(0.14, 0.88, 0.54), emission_strength=1.50
        ),
        "violet_glow": make_material(
            "VioletGlow", (0.68, 0.32, 1.0), metallic=0.1, roughness=0.22, emission=(0.64, 0.28, 1.0), emission_strength=1.75
        ),
        "ice_floor": make_material("IceFloor", (0.66, 0.78, 0.88), metallic=0.18, roughness=0.30),
        "ice_wall": make_material("IceWall", (0.22, 0.32, 0.44), metallic=0.35, roughness=0.45),
        "ice_trim": make_material("IceTrim", (0.82, 0.90, 0.96), metallic=0.40, roughness=0.28),
        "sky_floor": make_material("SkyFloor", (0.24, 0.23, 0.27), metallic=0.20, roughness=0.68),
        "sky_deck": make_material("SkyDeck", (0.34, 0.28, 0.32), metallic=0.55, roughness=0.42),
        "train_hull": make_material("TrainHull", (0.84, 0.86, 0.90), metallic=0.62, roughness=0.26),
        "train_stripe": make_material("TrainStripe", (0.92, 0.42, 0.12), metallic=0.35, roughness=0.36),
        "ammo_olive": make_material("AmmoOlive", (0.28, 0.38, 0.24), metallic=0.35, roughness=0.52),
        "med_white": make_material("MedWhite", (0.90, 0.94, 0.96), metallic=0.15, roughness=0.35),
        "brass": make_material("TurretBrass", (0.86, 0.66, 0.22), metallic=0.84, roughness=0.28),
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


def _add_ramp_y(
    objs: list,
    ramps: list,
    name: str,
    bx: float,
    y_low: float,
    y_high: float,
    deck_top: float,
    ramp_w: float,
    deck_mat,
    edge_mat,
) -> None:
    """Create a smooth walkable ramp running along Blender Y from (y_low, 0) to (y_high, deck_top)."""
    run_len = abs(y_high - y_low)
    ramp_thick = 0.42
    slope_rad = math.atan2(deck_top, run_len)
    ramp_len = math.hypot(run_len, deck_top)
    n_z_off = (ramp_thick * 0.5) * math.cos(slope_rad)
    # If y_high > y_low, rising toward +Y -> +slope_rad around X; if y_high < y_low, rising toward -Y -> -slope_rad
    sign_rot = 1.0 if y_high > y_low else -1.0
    rot_x = sign_rot * slope_rad
    cy = (y_low + y_high) * 0.5
    cz = deck_top * 0.5 - n_z_off
    objs.append(add_box(name, (bx, cy, cz), (ramp_w, ramp_len, ramp_thick), deck_mat, rot=(rot_x, 0.0, 0.0), bevel=0.02))
    objs.append(add_box(f"{name}_EdgeL", (bx - ramp_w * 0.5 + 0.14, cy, cz + 0.17), (0.24, ramp_len, 0.14), edge_mat, rot=(rot_x, 0.0, 0.0), bevel=0.0))
    objs.append(add_box(f"{name}_EdgeR", (bx + ramp_w * 0.5 - 0.14, cy, cz + 0.17), (0.24, ramp_len, 0.14), edge_mat, rot=(rot_x, 0.0, 0.0), bevel=0.0))
    ramps.append(
        {
            "name": name,
            "center": blender_to_godot_pos(bx, cy, cz),
            "size": blender_to_godot_size(ramp_w, ramp_len, ramp_thick),
            "rot_deg": [round(math.degrees(rot_x), 3), 0.0, 0.0],
            "top_pos": blender_to_godot_pos(bx, y_high, deck_top),
            "bottom_pos": blender_to_godot_pos(bx, y_low, 0.0),
        }
    )


def _add_ramp_x(
    objs: list,
    ramps: list,
    name: str,
    x_low: float,
    x_high: float,
    by: float,
    deck_top: float,
    ramp_w: float,
    deck_mat,
    edge_mat,
) -> None:
    """Create a smooth walkable ramp running along Blender X from (x_low, 0) to (x_high, deck_top)."""
    run_len = abs(x_high - x_low)
    ramp_thick = 0.42
    slope_rad = math.atan2(deck_top, run_len)
    ramp_len = math.hypot(run_len, deck_top)
    n_z_off = (ramp_thick * 0.5) * math.cos(slope_rad)
    # In Blender, rotating around Y by -slope tilts +X upward; +slope tilts -X upward.
    # In Godot, Blender +Y maps to Godot -Z, so Blender rot_y maps to Godot rot_z = -rot_y!
    bl_rot_y = -slope_rad if x_high > x_low else slope_rad
    gd_rot_z = -bl_rot_y
    cx = (x_low + x_high) * 0.5
    cz = deck_top * 0.5 - n_z_off
    objs.append(add_box(name, (cx, by, cz), (ramp_len, ramp_w, ramp_thick), deck_mat, rot=(0.0, bl_rot_y, 0.0), bevel=0.02))
    objs.append(add_box(f"{name}_EdgeF", (cx, by - ramp_w * 0.5 + 0.14, cz + 0.17), (ramp_len, 0.24, 0.14), edge_mat, rot=(0.0, bl_rot_y, 0.0), bevel=0.0))
    ramps.append(
        {
            "name": name,
            "center": blender_to_godot_pos(cx, by, cz),
            "size": blender_to_godot_size(ramp_len, ramp_w, ramp_thick),
            "rot_deg": [0.0, 0.0, round(math.degrees(gd_rot_z), 3)],
            "top_pos": blender_to_godot_pos(x_high, by, deck_top),
            "bottom_pos": blender_to_godot_pos(x_low, by, 0.0),
        }
    )


def _write_json(path: str, data: dict) -> None:
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2)


# ======================================================================================
# MAP 1: FOUNDRY ATRIUM EXPANSION (84m x 84m — 2.25x area!)
# ======================================================================================
def build_map_foundry_atrium(out_dir: str) -> None:
    reset_scene()
    m = make_arena_materials()
    objs = []
    colliders = []
    ramps = []

    half = 42.0
    wall_h = 7.4
    wall_t = 1.8

    # Main floor slab (86m x 86m)
    objs.append(add_box("FloorSlab", (0.0, 0.0, -0.4), (half * 2.0 + 2.0, half * 2.0 + 2.0, 0.8), m["floor"], bevel=0.0))
    objs.append(add_box("LaneNS", (0.0, 0.0, 0.015), (5.8, 78.0, 0.03), m["floor_trim"], bevel=0.0))
    objs.append(add_box("LaneEW", (0.0, 0.0, 0.015), (78.0, 5.8, 0.03), m["floor_trim"], bevel=0.0))
    objs.append(add_box("HazardRingN", (0.0, 27.5, 0.025), (18.0, 0.45, 0.03), m["hazard"], bevel=0.0))
    objs.append(add_box("HazardRingS", (0.0, -16.5, 0.025), (16.0, 0.42, 0.03), m["hazard"], bevel=0.0))
    for idx, gy in enumerate([10.0, 15.5, 21.0, 26.0]):
        objs.append(add_box(f"TraderGuideL_{idx}", (-0.65, gy, 0.03), (1.5, 0.25, 0.02), m["cyan_glow"], rot=(0, 0, math.radians(-35)), bevel=0.0))
        objs.append(add_box(f"TraderGuideR_{idx}", (0.65, gy, 0.03), (1.5, 0.25, 0.02), m["cyan_glow"], rot=(0, 0, math.radians(35)), bevel=0.0))

    # Perimeter walls + ribbed pilasters
    wall_defs = [
        ("WallNorth", 0.0, half, wall_h * 0.5, half * 2.0 + wall_t, wall_t, wall_h),
        ("WallSouth", 0.0, -half, wall_h * 0.5, half * 2.0 + wall_t, wall_t, wall_h),
        ("WallEast", half, 0.0, wall_h * 0.5, wall_t, half * 2.0 + wall_t, wall_h),
        ("WallWest", -half, 0.0, wall_h * 0.5, wall_t, half * 2.0 + wall_t, wall_h),
    ]
    for name, bx, by, bz, sx, sy, sz in wall_defs:
        objs.append(add_box(name, (bx, by, bz), (sx, sy, sz), m["wall"], bevel=0.04))
        _record_box(colliders, name, bx, by, bz, sx, sy, sz, "wall", True)
        objs.append(add_box(name + "_Band", (bx, by, wall_h - 0.45), (sx + 0.16, sy + 0.16, 0.55), m["wall_dark"], bevel=0.0))
        objs.append(add_box(name + "_Base", (bx, by, 0.40), (sx + 0.22, sy + 0.22, 0.80), m["wall_dark"], bevel=0.0))
    for p_off in (-28.0, -14.0, 0.0, 14.0, 28.0):
        objs.append(add_box(f"PilN_{p_off}", (p_off, half - 1.0, wall_h * 0.5), (1.3, 0.6, wall_h), m["steel"], bevel=0.03))
        objs.append(add_box(f"PilS_{p_off}", (p_off, -half + 1.0, wall_h * 0.5), (1.3, 0.6, wall_h), m["steel"], bevel=0.03))
        objs.append(add_box(f"PilE_{p_off}", (half - 1.0, p_off, wall_h * 0.5), (0.6, 1.3, wall_h), m["steel"], bevel=0.03))
        objs.append(add_box(f"PilW_{p_off}", (-half + 1.0, p_off, wall_h * 0.5), (0.6, 1.3, wall_h), m["steel"], bevel=0.03))

    # Corner watch towers
    for idx, (cx, cy) in enumerate([(-39.0, 39.0), (39.0, 39.0), (-39.0, -39.0), (39.0, -39.0)]):
        objs.append(add_box(f"CornerTower_{idx}", (cx, cy, 4.4), (3.8, 3.8, 8.8), m["wall_dark"], bevel=0.06))
        objs.append(add_box(f"CornerLight_{idx}", (cx, cy, 7.6), (3.95, 3.95, 0.34), m["amber_glow"], bevel=0.0))
        _record_box(colliders, f"CornerTower_{idx}", cx, cy, 4.4, 3.8, 3.8, 8.8, "pillar", True)

    # Overhead industrial roof trusses & giant crane bridge
    for idx, ty in enumerate([-26.0, -8.5, 8.5, 26.0]):
        objs.append(add_box(f"RoofBeam_{idx}", (0.0, ty, 13.5), (84.0, 1.2, 1.1), m["wall_dark"], bevel=0.03))
        objs.append(add_box(f"RoofStrip_{idx}", (0.0, ty, 12.85), (56.0, 0.28, 0.18), m["cyan_glow"], bevel=0.0))
    objs.append(add_box("GantryBridge", (0.0, 6.0, 11.4), (76.0, 2.6, 1.2), m["hazard"], bevel=0.03))
    objs.append(add_box("GantryPod", (-8.0, 6.0, 10.2), (3.8, 2.8, 1.4), m["wall_dark"], bevel=0.04))

    # DUAL ELEVATED DECKS: East Sniper Catwalk & West Overlook Gallery (top at bz = 3.4)
    deck_top = 3.4
    deck_t = 0.50
    deck_cz = deck_top - deck_t * 0.5
    # East Catwalk: X in [26, 40], Y in [-18, 18]
    objs.append(add_box("EastCatwalkDeck", (33.0, 0.0, deck_cz), (14.0, 36.0, deck_t), m["catwalk"], bevel=0.03))
    objs.append(add_box("EastCatwalkTrim", (26.2, 0.0, deck_top - 0.12), (0.40, 36.0, 0.30), m["hazard"], bevel=0.01))
    _record_box(colliders, "EastCatwalkDeck", 33.0, 0.0, deck_cz, 14.0, 36.0, deck_t, "platform", True)

    # West Furnace Overlook: X in [-40, -26], Y in [-18, 18]
    objs.append(add_box("WestOverlookDeck", (-33.0, 0.0, deck_cz), (14.0, 36.0, deck_t), m["catwalk"], bevel=0.03))
    objs.append(add_box("WestOverlookTrim", (-26.2, 0.0, deck_top - 0.12), (0.40, 36.0, 0.30), m["amber_glow"], bevel=0.01))
    _record_box(colliders, "WestOverlookDeck", -33.0, 0.0, deck_cz, 14.0, 36.0, deck_t, "platform", True)

    # North Elevated Cross-Bridge connecting West & East decks at Y = 15.0 (width 6m)
    objs.append(add_box("NorthCrossBridge", (0.0, 15.0, deck_cz), (52.0, 6.0, deck_t), m["catwalk"], bevel=0.03))
    objs.append(add_box("CrossBridgeEdgeN", (0.0, 17.85, deck_top + 0.45), (44.0, 0.32, 0.90), m["steel"], bevel=0.02))
    objs.append(add_box("CrossBridgeEdgeS", (0.0, 12.15, deck_top + 0.45), (44.0, 0.32, 0.90), m["steel"], bevel=0.02))
    _record_box(colliders, "NorthCrossBridge", 0.0, 15.0, deck_cz, 52.0, 6.0, deck_t, "platform", True)

    # Support columns under both decks + bridge
    for idx, (px, py) in enumerate([
        (27.0, -15.0), (27.0, 0.0), (27.0, 15.0),
        (-27.0, -15.0), (-27.0, 0.0), (-27.0, 15.0),
        (-11.0, 15.0), (11.0, 15.0),
    ]):
        h = deck_top - deck_t
        objs.append(add_box(f"DeckCol_{idx}", (px, py, h * 0.5), (1.1, 1.1, h), m["steel"], bevel=0.03))
        _record_box(colliders, f"DeckCol_{idx}", px, py, h * 0.5, 1.1, 1.1, h, "pillar", False)

    # 4 Smooth Walkable Ramps (NE, SE, NW, SW)
    _add_ramp_y(objs, ramps, "RampNE", 29.5, 27.0, 18.0, deck_top, 5.2, m["catwalk"], m["hazard"])
    _add_ramp_y(objs, ramps, "RampSE", 29.5, -27.0, -18.0, deck_top, 5.2, m["catwalk"], m["hazard"])
    _add_ramp_y(objs, ramps, "RampNW", -29.5, 27.0, 18.0, deck_top, 5.2, m["catwalk"], m["amber_glow"])
    _add_ramp_y(objs, ramps, "RampSW", -29.5, -27.0, -18.0, deck_top, 5.2, m["catwalk"], m["amber_glow"])

    # Upper deck waist cover walls
    for idx, (cx, cy, sx, sy) in enumerate([
        (26.5, 0.0, 0.6, 7.2), (26.5, -10.5, 0.6, 4.4),
        (-26.5, 0.0, 0.6, 7.2), (-26.5, -10.5, 0.6, 4.4),
    ]):
        objs.append(add_box(f"DeckCover_{idx}", (cx, cy, deck_top + 0.58), (sx, sy, 1.16), m["steel"], bevel=0.03))
        _record_box(colliders, f"DeckCover_{idx}", cx, cy, deck_top + 0.58, sx, sy, 1.16, "cover", False)

    # West Furnace glowing smelter vents
    for idx, vy in enumerate([-26.0, -10.0, 10.0, 26.0]):
        objs.append(add_box(f"FurnaceFrame_{idx}", (-40.6, vy, 2.8), (1.0, 4.8, 4.6), m["wall_dark"], bevel=0.04))
        objs.append(add_box(f"FurnaceGlow_{idx}", (-40.0, vy, 2.7), (0.22, 3.6, 3.2), m["amber_glow"], bevel=0.0))

    export_selected(out_dir, "arena_shell.glb", objs)

    # Props pass
    reset_scene()
    m = make_arena_materials()
    pobjs = []
    # Grand Central Fusion Reactor
    pobjs.append(add_cyl("ReactorBase", (0.0, -2.0, 0.65), 4.2, 1.3, m["wall_dark"], 8, bevel=0.05))
    pobjs.append(add_cyl("ReactorCore", (0.0, -2.0, 3.8), 1.65, 5.2, m["cyan_glow"], 14))
    for rz in (2.1, 3.8, 5.5):
        pobjs.append(add_cyl(f"ReactorBand_{rz}", (0.0, -2.0, rz), 2.15, 0.30, m["wall_dark"], 8, bevel=0.02))
    for ridx in range(4):
        ang = ridx * math.pi * 0.5 + math.pi * 0.25
        pobjs.append(add_box(f"ReactorRib_{ridx}", (math.cos(ang) * 2.05, -2.0 + math.sin(ang) * 2.05, 3.8), (0.36, 0.36, 5.4), m["steel"], rot=(0, 0, ang), bevel=0.02))
    pobjs.append(add_cyl("ReactorCap", (0.0, -2.0, 6.6), 3.4, 0.9, m["steel"], 8, bevel=0.04))
    pobjs.append(add_cyl("ReactorRing", (0.0, -2.0, 1.38), 4.35, 0.20, m["hazard"], 8))
    _record_box(colliders, "ReactorCore", 0.0, -2.0, 3.2, 7.2, 7.2, 6.4, "pillar", True)

    # 4 Tactical mid-ring bunkers around reactor
    for name, bx, by, sx, sy, sz in [
        ("CoverN", 0.0, 7.2, 6.8, 0.85, 1.25),
        ("CoverS", 0.0, -11.5, 6.8, 0.85, 1.25),
        ("CoverE", 10.5, -2.0, 0.85, 6.8, 1.25),
        ("CoverW", -10.5, -2.0, 0.85, 6.8, 1.25),
    ]:
        pobjs.append(add_box(name, (bx, by, sz * 0.5), (sx, sy, sz), m["steel"], bevel=0.04))
        pobjs.append(add_box(name + "_Trim", (bx, by, sz - 0.12), (sx + 0.06, sy + 0.06, 0.16), m["hazard"], bevel=0.01))
        _record_box(colliders, name, bx, by, sz * 0.5, sx, sy, sz, "cover", True)

    # Midfield industrial pillars
    for idx, (px, py) in enumerate([(-18.5, 6.5), (-18.5, -13.5), (18.5, 6.5), (18.5, -13.5)]):
        pobjs.append(add_box(f"MidPillar_{idx}", (px, py, 2.8), (2.4, 2.4, 5.6), m["wall_dark"], bevel=0.05))
        pobjs.append(add_box(f"MidPillarGlow_{idx}", (px, py, 2.0), (2.54, 2.54, 0.24), m["amber_glow"], bevel=0.0))
        _record_box(colliders, f"MidPillar_{idx}", px, py, 2.8, 2.4, 2.4, 5.6, "pillar", True)

    # South Freight Container Yard
    for name, bx, by, sx, sy, sz, mat in [
        ("CargoBlueW", -11.5, -26.5, 8.2, 3.0, 2.9, m["cargo_blue"]),
        ("CargoRustE", 11.5, -26.5, 8.2, 3.0, 2.9, m["cargo_rust"]),
        ("CargoMid", 0.0, -32.5, 7.6, 2.8, 2.8, m["cargo_blue"]),
        ("CrateNW", -16.0, 26.0, 3.2, 2.4, 1.5, m["crate"]),
        ("CrateNE", 16.0, 26.0, 3.2, 2.4, 1.5, m["crate"]),
    ]:
        pobjs.append(add_box(name, (bx, by, sz * 0.5), (sx, sy, sz), mat, bevel=0.04))
        _record_box(colliders, name, bx, by, sz * 0.5, sx, sy, sz, "cover", True)

    export_selected(out_dir, "arena_cover_props.glb", pobjs)

    raw_gates = [
        ("gate_north_w", -18.0, 40.5, 0.0, 0.0),
        ("gate_north_e", 18.0, 40.5, 0.0, 0.0),
        ("gate_south_w", -18.0, -40.5, 0.0, round(math.pi, 4)),
        ("gate_south_e", 18.0, -40.5, 0.0, round(math.pi, 4)),
        ("gate_west_low", -40.5, -26.0, 0.0, round(math.pi * 0.5, 4)),
        ("gate_west_deck", -40.5, 0.0, deck_top, round(math.pi * 0.5, 4)),
        ("gate_east_low", 40.5, -26.0, 0.0, round(-math.pi * 0.5, 4)),
        ("gate_east_deck", 40.5, 0.0, deck_top, round(-math.pi * 0.5, 4)),
    ]
    raw_pickups = [
        ("ammo_mid_w", -8.0, 4.0, 0.0, "ammo"),
        ("ammo_east_deck", 35.0, 6.0, deck_top, "ammo"),
        ("ammo_west_deck", -35.0, 6.0, deck_top, "ammo"),
        ("ammo_south_yard", 0.0, -25.0, 0.0, "ammo"),
        ("med_mid_e", 8.0, -6.0, 0.0, "medkit"),
        ("med_bridge", 0.0, 15.0, deck_top, "medkit"),
        ("med_east_deck", 35.0, -8.0, deck_top, "medkit"),
        ("med_west_deck", -35.0, -8.0, deck_top, "medkit"),
    ]
    jump_pads = [
        {"id": "jpad_east", "pos": blender_to_godot_pos(22.5, -2.0, 0.0), "vel": [4.5, 11.8, 0.0]},
        {"id": "jpad_west", "pos": blender_to_godot_pos(-22.5, -2.0, 0.0), "vel": [-4.5, 11.8, 0.0]},
    ]
    layout = {
        "map_id": "foundry_atrium",
        "bounds": {"min_x": -42.0, "max_x": 42.0, "min_z": -42.0, "max_z": 42.0},
        "player_spawn": blender_to_godot_pos(0.0, -17.0, 1.0),
        "trader_pod": {"pos": blender_to_godot_pos(0.0, 34.5, 0.0), "interact_radius": 4.8},
        "lighting": {
            "bg": [0.08, 0.10, 0.15], "ambient": [0.52, 0.58, 0.70], "ambient_energy": 0.82,
            "fog": [0.09, 0.12, 0.17], "fog_density": 0.0045,
            "sun_color": [1.0, 0.90, 0.76], "sun_energy": 1.18, "sun_rot": [-52.0, 32.0, 0.0],
            "lights": [
                {"pos": [0.0, 5.2, 2.0], "color": [0.22, 0.88, 1.0], "energy": 3.6, "range": 26.0},
                {"pos": [0.0, 4.5, -32.0], "color": [0.22, 0.95, 0.88], "energy": 3.0, "range": 18.0},
                {"pos": [-33.0, 6.2, 0.0], "color": [1.0, 0.45, 0.14], "energy": 3.8, "range": 28.0},
                {"pos": [33.0, 6.2, 0.0], "color": [0.88, 0.92, 1.0], "energy": 3.0, "range": 28.0},
                {"pos": [0.0, 5.5, 28.0], "color": [1.0, 0.65, 0.28], "energy": 2.6, "range": 24.0},
            ],
        },
        "sectors": [
            {"id": "north", "label": "北侧补给湾", "gates": ["gate_north_w", "gate_north_e"], "dir": [0.0, 0.0, -1.0]},
            {"id": "west", "label": "西侧熔炉高台", "gates": ["gate_west_low", "gate_west_deck"], "dir": [-1.0, 0.0, 0.0]},
            {"id": "south", "label": "南侧货运装卸场", "gates": ["gate_south_w", "gate_south_e"], "dir": [0.0, 0.0, 1.0]},
            {"id": "east", "label": "东侧高架天桥", "gates": ["gate_east_low", "gate_east_deck"], "dir": [1.0, 0.0, 0.0]},
        ],
        "quadrants": [
            {"label": "NORTH CROSS-BRIDGE · 2F", "min_y": 2.4, "min_z": -19.0, "max_z": -11.0},
            {"label": "EAST SNIPER CATWALK · 2F", "min_y": 2.4, "min_x": 22.0},
            {"label": "WEST FURNACE OVERLOOK · 2F", "min_y": 2.4, "max_x": -22.0},
            {"label": "NORTH TRADER HANGAR", "max_z": -22.0},
            {"label": "SOUTH FREIGHT YARD", "min_z": 20.0},
            {"label": "CENTRAL FUSION COURTYARD"},
        ],
        "box_colliders": colliders,
        "ramps": ramps,
        "spawn_gates": [{"id": gid, "pos": blender_to_godot_pos(bx, by, bz), "facing_yaw": yaw} for gid, bx, by, bz, yaw in raw_gates],
        "pickup_pads": [{"id": pid, "pos": blender_to_godot_pos(bx, by, bz), "type": ptype} for pid, bx, by, bz, ptype in raw_pickups],
        "jump_pads": jump_pads,
    }
    _write_json(os.path.join(out_dir, "arena_layout_foundry_atrium.json"), layout)
    _write_json(os.path.join(out_dir, "arena_layout.json"), layout)
    print(f"BUILT MAP foundry_atrium (84x84m): {len(colliders)} colliders, {len(ramps)} ramps, {len(raw_gates)} gates")


# ======================================================================================
# MAP 2: CRYO-CORE VAULT (92m x 92m — Sub-Zero Research Hub!)
# ======================================================================================
def build_map_cryo_vault(out_dir: str) -> None:
    reset_scene()
    m = make_arena_materials()
    objs = []
    colliders = []
    ramps = []

    half = 46.0
    wall_h = 8.2
    wall_t = 1.8
    deck_top = 3.2
    deck_t = 0.48
    deck_cz = deck_top - deck_t * 0.5

    # Frosted floor + cyan grid inlays
    objs.append(add_box("CryoFloor", (0.0, 0.0, -0.4), (half * 2.0 + 2.0, half * 2.0 + 2.0, 0.8), m["ice_floor"], bevel=0.0))
    objs.append(add_box("CryoCrossNS", (0.0, 0.0, 0.016), (6.4, 86.0, 0.03), m["ice_wall"], bevel=0.0))
    objs.append(add_box("CryoCrossEW", (0.0, 0.0, 0.016), (86.0, 6.4, 0.03), m["ice_wall"], bevel=0.0))
    objs.append(add_cyl("CryoCenterRing", (0.0, 0.0, 0.020), 16.5, 0.04, m["cyan_glow"], 24))
    objs.append(add_cyl("CryoCenterInner", (0.0, 0.0, 0.026), 15.6, 0.04, m["ice_floor"], 24))

    # Perimeter walls
    for name, bx, by, bz, sx, sy, sz in [
        ("WallNorth", 0.0, half, wall_h * 0.5, half * 2.0 + wall_t, wall_t, wall_h),
        ("WallSouth", 0.0, -half, wall_h * 0.5, half * 2.0 + wall_t, wall_t, wall_h),
        ("WallEast", half, 0.0, wall_h * 0.5, wall_t, half * 2.0 + wall_t, wall_h),
        ("WallWest", -half, 0.0, wall_h * 0.5, wall_t, half * 2.0 + wall_t, wall_h),
    ]:
        objs.append(add_box(name, (bx, by, bz), (sx, sy, sz), m["ice_wall"], bevel=0.04))
        _record_box(colliders, name, bx, by, bz, sx, sy, sz, "wall", True)
        objs.append(add_box(name + "_Glow", (bx, by, 5.2), (sx + 0.18, sy + 0.18, 0.30), m["cyan_glow"], bevel=0.0))

    # 4 Symmetrical Corner Mezzanine Decks (NE, NW, SE, SW) at Y = 3.2m
    mezz_coords = [
        ("MezzNE", 29.0, 25.0),
        ("MezzNW", -29.0, 25.0),
        ("MezzSE", 29.0, -25.0),
        ("MezzSW", -29.0, -25.0),
    ]
    for name, mx, my in mezz_coords:
        objs.append(add_box(name, (mx, my, deck_cz), (20.0, 20.0, deck_t), m["ice_trim"], bevel=0.04))
        objs.append(add_box(name + "_Glow", (mx, my, deck_top - 0.14), (20.2, 20.2, 0.18), m["cyan_glow"], bevel=0.0))
        _record_box(colliders, name, mx, my, deck_cz, 20.0, 20.0, deck_t, "platform", True)
        # Support column at inner corner
        cx = mx - (7.5 if mx > 0 else -7.5)
        cy = my - (7.5 if my > 0 else -7.5)
        objs.append(add_cyl(name + "_Col", (cx, cy, (deck_top - deck_t) * 0.5), 0.75, deck_top - deck_t, m["steel"], 12))
        _record_box(colliders, name + "_Col", cx, cy, (deck_top - deck_t) * 0.5, 1.5, 1.5, deck_top - deck_t, "pillar", False)

    # 2 Elevated Perimeter Bridges linking NE<->SE and NW<->SW
    for name, bx in [("EastCryoBridge", 34.0), ("WestCryoBridge", -34.0)]:
        objs.append(add_box(name, (bx, 0.0, deck_cz), (8.0, 30.0, deck_t), m["ice_trim"], bevel=0.03))
        _record_box(colliders, name, bx, 0.0, deck_cz, 8.0, 30.0, deck_t, "platform", True)

    # 4 Smooth Radial Ramps leading up into each Corner Mezzanine
    _add_ramp_x(objs, ramps, "CryoRampNE", 10.5, 19.0, 23.0, deck_top, 5.0, m["catwalk"], m["cyan_glow"])
    _add_ramp_x(objs, ramps, "CryoRampNW", -10.5, -19.0, 23.0, deck_top, 5.0, m["catwalk"], m["cyan_glow"])
    _add_ramp_x(objs, ramps, "CryoRampSE", 10.5, 19.0, -23.0, deck_top, 5.0, m["catwalk"], m["cyan_glow"])
    _add_ramp_x(objs, ramps, "CryoRampSW", -10.5, -19.0, -23.0, deck_top, 5.0, m["catwalk"], m["cyan_glow"])

    # Overhead Cryo Arches
    for idx, ang_deg in enumerate([0, 45, 90, 135]):
        ang = math.radians(ang_deg)
        objs.append(add_box(f"CryoRoofRib_{idx}", (0.0, 0.0, 14.5), (90.0, 1.2, 1.0), m["ice_wall"], rot=(0, 0, ang), bevel=0.03))

    export_selected(out_dir, "map_cryo_vault_shell.glb", objs)

    # Props pass
    reset_scene()
    m = make_arena_materials()
    pobjs = []
    # Giant Central Cryo Containment Silo
    pobjs.append(add_cyl("CryoSiloBase", (0.0, 0.0, 0.75), 4.6, 1.5, m["ice_wall"], 12, bevel=0.05))
    pobjs.append(add_cyl("CryoSiloGlass", (0.0, 0.0, 4.4), 2.4, 6.2, m["cyan_glow"], 16))
    for rz in (2.2, 4.4, 6.6):
        pobjs.append(add_torus(f"CryoSiloRing_{rz}", (0.0, 0.0, rz), 2.95, 0.24, m["ice_trim"]))
    pobjs.append(add_cyl("CryoSiloCap", (0.0, 0.0, 7.9), 3.8, 1.0, m["steel"], 12, bevel=0.04))
    _record_box(colliders, "CryoSilo", 0.0, 0.0, 3.8, 7.6, 7.6, 7.6, "pillar", True)

    # 8 Angled Cryo Shield Barriers around the Silo & Lanes
    for idx, (bx, by, sx, sy) in enumerate([
        (0.0, 11.5, 7.2, 0.9), (0.0, -11.5, 7.2, 0.9),
        (11.5, 0.0, 0.9, 7.2), (-11.5, 0.0, 0.9, 7.2),
        (20.0, 9.5, 3.2, 3.2), (-20.0, 9.5, 3.2, 3.2),
        (20.0, -9.5, 3.2, 3.2), (-20.0, -9.5, 3.2, 3.2),
    ]):
        h = 1.3 if idx < 4 else 3.8
        mat = m["ice_trim"] if idx < 4 else m["ice_wall"]
        pobjs.append(add_box(f"CryoProp_{idx}", (bx, by, h * 0.5), (sx, sy, h), mat, bevel=0.04))
        pobjs.append(add_box(f"CryoPropGlow_{idx}", (bx, by, h - 0.14), (sx + 0.08, sy + 0.08, 0.16), m["cyan_glow"], bevel=0.0))
        _record_box(colliders, f"CryoProp_{idx}", bx, by, h * 0.5, sx, sy, h, "cover" if idx < 4 else "pillar", True)

    # Cryo Tank Pods on Mezzanines
    for idx, (mx, my) in enumerate([(31.0, 27.0), (-31.0, 27.0), (31.0, -27.0), (-31.0, -27.0)]):
        pobjs.append(add_cyl(f"CryoTank_{idx}", (mx, my, deck_top + 1.4), 1.5, 2.8, m["ice_trim"], 14))
        pobjs.append(add_cyl(f"CryoTankCore_{idx}", (mx, my, deck_top + 1.4), 1.56, 0.45, m["cyan_glow"], 14))
        _record_box(colliders, f"CryoTank_{idx}", mx, my, deck_top + 1.4, 3.0, 3.0, 2.8, "cover", False)

    export_selected(out_dir, "map_cryo_vault_props.glb", pobjs)

    raw_gates = [
        ("cryo_n_w", -13.0, 44.4, 0.0, 0.0),
        ("cryo_n_e", 13.0, 44.4, 0.0, 0.0),
        ("cryo_s_w", -13.0, -44.4, 0.0, round(math.pi, 4)),
        ("cryo_s_e", 13.0, -44.4, 0.0, round(math.pi, 4)),
        ("cryo_w_n", -44.4, 10.0, 0.0, round(math.pi * 0.5, 4)),
        ("cryo_w_s", -44.4, -10.0, 0.0, round(math.pi * 0.5, 4)),
        ("cryo_e_n", 44.4, 10.0, 0.0, round(-math.pi * 0.5, 4)),
        ("cryo_e_s", 44.4, -10.0, 0.0, round(-math.pi * 0.5, 4)),
    ]
    raw_pickups = [
        ("ammo_cryo_ne", 26.0, 22.0, deck_top, "ammo"),
        ("ammo_cryo_sw", -26.0, -22.0, deck_top, "ammo"),
        ("ammo_cryo_s", 0.0, -22.0, 0.0, "ammo"),
        ("ammo_cryo_w", -24.0, 0.0, 0.0, "ammo"),
        ("med_cryo_nw", -26.0, 22.0, deck_top, "medkit"),
        ("med_cryo_se", 26.0, -22.0, deck_top, "medkit"),
        ("med_cryo_e", 24.0, 0.0, 0.0, "medkit"),
        ("med_cryo_n", 0.0, 20.0, 0.0, "medkit"),
    ]
    jump_pads = [
        {"id": "cjpad_ne", "pos": blender_to_godot_pos(16.0, 15.0, 0.0), "vel": [5.5, 11.4, -5.5]},
        {"id": "cjpad_nw", "pos": blender_to_godot_pos(-16.0, 15.0, 0.0), "vel": [-5.5, 11.4, -5.5]},
        {"id": "cjpad_se", "pos": blender_to_godot_pos(16.0, -15.0, 0.0), "vel": [5.5, 11.4, 5.5]},
        {"id": "cjpad_sw", "pos": blender_to_godot_pos(-16.0, -15.0, 0.0), "vel": [-5.5, 11.4, 5.5]},
    ]
    layout = {
        "map_id": "cryo_vault",
        "bounds": {"min_x": -46.0, "max_x": 46.0, "min_z": -46.0, "max_z": 46.0},
        "player_spawn": blender_to_godot_pos(0.0, -18.5, 1.0),
        "trader_pod": {"pos": blender_to_godot_pos(0.0, 38.0, 0.0), "interact_radius": 4.8},
        "lighting": {
            "bg": [0.07, 0.14, 0.22], "ambient": [0.62, 0.80, 0.96], "ambient_energy": 0.92,
            "fog": [0.10, 0.20, 0.30], "fog_density": 0.0042,
            "sun_color": [0.80, 0.94, 1.0], "sun_energy": 1.25, "sun_rot": [-48.0, -35.0, 0.0],
            "lights": [
                {"pos": [0.0, 6.2, 0.0], "color": [0.22, 0.92, 1.0], "energy": 4.5, "range": 32.0},
                {"pos": [29.0, 6.5, -25.0], "color": [0.45, 0.95, 1.0], "energy": 3.0, "range": 26.0},
                {"pos": [-29.0, 6.5, -25.0], "color": [0.45, 0.95, 1.0], "energy": 3.0, "range": 26.0},
                {"pos": [29.0, 6.5, 25.0], "color": [0.35, 0.82, 1.0], "energy": 3.0, "range": 26.0},
                {"pos": [-29.0, 6.5, 25.0], "color": [0.35, 0.82, 1.0], "energy": 3.0, "range": 26.0},
            ],
        },
        "sectors": [
            {"id": "north", "label": "北极冻库入口", "gates": ["cryo_n_w", "cryo_n_e"], "dir": [0.0, 0.0, -1.0]},
            {"id": "west", "label": "西翼液氮回路", "gates": ["cryo_w_n", "cryo_w_s"], "dir": [-1.0, 0.0, 0.0]},
            {"id": "south", "label": "南侧冷链装卸湾", "gates": ["cryo_s_w", "cryo_s_e"], "dir": [0.0, 0.0, 1.0]},
            {"id": "east", "label": "东翼寒霜高台", "gates": ["cryo_e_n", "cryo_e_s"], "dir": [1.0, 0.0, 0.0]},
        ],
        "quadrants": [
            {"label": "CRYO MEZZANINE · 2F", "min_y": 2.3},
            {"label": "NORTH CRYO TRADER BAY", "max_z": -24.0},
            {"label": "SOUTH SUB-ZERO DOCK", "min_z": 24.0},
            {"label": "WEST COOLANT MANIFOLD", "max_x": -18.0},
            {"label": "EAST FROST CHAMBER", "min_x": 18.0},
            {"label": "CENTRAL CRYO SILO"},
        ],
        "box_colliders": colliders,
        "ramps": ramps,
        "spawn_gates": [{"id": gid, "pos": blender_to_godot_pos(bx, by, bz), "facing_yaw": yaw} for gid, bx, by, bz, yaw in raw_gates],
        "pickup_pads": [{"id": pid, "pos": blender_to_godot_pos(bx, by, bz), "type": ptype} for pid, bx, by, bz, ptype in raw_pickups],
        "jump_pads": jump_pads,
    }
    _write_json(os.path.join(out_dir, "arena_layout_cryo_vault.json"), layout)
    print(f"BUILT MAP cryo_vault (92x92m): {len(colliders)} colliders, {len(ramps)} ramps, {len(raw_gates)} gates")


# ======================================================================================
# MAP 3: SKYBRIDGE TRANSIT TERMINAL (108m x 68m — Sunset Maglev Station!)
# ======================================================================================
def build_map_skybridge_transit(out_dir: str) -> None:
    reset_scene()
    m = make_arena_materials()
    objs = []
    colliders = []
    ramps = []

    half_x = 54.0
    half_y = 34.0
    wall_h = 6.2
    wall_t = 1.8
    deck_top = 3.2
    deck_t = 0.48
    deck_cz = deck_top - deck_t * 0.5

    # Floor slab + dual glowing maglev rail tracks running East-West!
    objs.append(add_box("SkyFloor", (0.0, 0.0, -0.4), (half_x * 2.0 + 2.0, half_y * 2.0 + 2.0, 0.8), m["sky_floor"], bevel=0.0))
    for ty in (-18.5, 18.5):
        objs.append(add_box(f"RailBed_{ty}", (0.0, ty, 0.02), (104.0, 6.2, 0.04), m["wall_dark"], bevel=0.0))
        objs.append(add_box(f"RailGlowA_{ty}", (0.0, ty - 1.8, 0.045), (102.0, 0.24, 0.03), m["amber_glow"], bevel=0.0))
        objs.append(add_box(f"RailGlowB_{ty}", (0.0, ty + 1.8, 0.045), (102.0, 0.24, 0.03), m["amber_glow"], bevel=0.0))

    # Perimeter walls (open-sky transit deck aesthetic with lower glazed balustrades on N/S)
    for name, bx, by, bz, sx, sy, sz in [
        ("WallNorth", 0.0, half_y, wall_h * 0.5, half_x * 2.0 + wall_t, wall_t, wall_h),
        ("WallSouth", 0.0, -half_y, wall_h * 0.5, half_x * 2.0 + wall_t, wall_t, wall_h),
        ("WallEast", half_x, 0.0, wall_h * 0.5, wall_t, half_y * 2.0 + wall_t, wall_h),
        ("WallWest", -half_x, 0.0, wall_h * 0.5, wall_t, half_y * 2.0 + wall_t, wall_h),
    ]:
        objs.append(add_box(name, (bx, by, bz), (sx, sy, sz), m["sky_deck"], bevel=0.04))
        _record_box(colliders, name, bx, by, bz, sx, sy, sz, "wall", True)
        objs.append(add_box(name + "_Trim", (bx, by, wall_h - 0.3), (sx + 0.14, sy + 0.14, 0.32), m["amber_glow"], bevel=0.0))

    # Iconic Overhead Skybridge Suspension Arches spanning across the 108m concourse!
    for idx, ax in enumerate([-36.0, -12.0, 12.0, 36.0]):
        objs.append(add_box(f"ArchPillarN_{idx}", (ax, half_y - 1.2, 7.5), (1.8, 1.8, 15.0), m["steel"], bevel=0.04))
        objs.append(add_box(f"ArchPillarS_{idx}", (ax, -half_y + 1.2, 7.5), (1.8, 1.8, 15.0), m["steel"], bevel=0.04))
        objs.append(add_box(f"ArchSpan_{idx}", (ax, 0.0, 14.8), (1.8, 66.0, 1.4), m["steel"], bevel=0.04))
        objs.append(add_box(f"ArchGlow_{idx}", (ax, 0.0, 13.95), (0.35, 58.0, 0.24), m["violet_glow"], bevel=0.0))

    # Central Elevated Transit Concourse Platform: X in [-30, 30], Y in [-8, 8], top = 3.2m
    objs.append(add_box("CentralConcourse", (0.0, 0.0, deck_cz), (60.0, 16.0, deck_t), m["sky_deck"], bevel=0.04))
    objs.append(add_box("ConcourseEdgeN", (0.0, 7.85, deck_top - 0.12), (60.0, 0.35, 0.28), m["amber_glow"], bevel=0.0))
    objs.append(add_box("ConcourseEdgeS", (0.0, -7.85, deck_top - 0.12), (60.0, 0.35, 0.28), m["amber_glow"], bevel=0.0))
    _record_box(colliders, "CentralConcourse", 0.0, 0.0, deck_cz, 60.0, 16.0, deck_t, "platform", True)

    for idx, (px, py) in enumerate([(-24.0, -6.0), (-24.0, 6.0), (0.0, -6.0), (0.0, 6.0), (24.0, -6.0), (24.0, 6.0)]):
        h = deck_top - deck_t
        objs.append(add_box(f"ConcourseCol_{idx}", (px, py, h * 0.5), (1.1, 1.1, h), m["steel"], bevel=0.03))
        _record_box(colliders, f"ConcourseCol_{idx}", px, py, h * 0.5, 1.1, 1.1, h, "pillar", False)

    # 4 Smooth Ramps (2 East-West ends + 2 North-South side stairs!)
    _add_ramp_x(objs, ramps, "SkyRampE", 39.0, 30.0, 0.0, deck_top, 6.2, m["catwalk"], m["amber_glow"])
    _add_ramp_x(objs, ramps, "SkyRampW", -39.0, -30.0, 0.0, deck_top, 6.2, m["catwalk"], m["amber_glow"])
    _add_ramp_y(objs, ramps, "SkyRampN", 0.0, 16.5, 8.0, deck_top, 5.4, m["catwalk"], m["cyan_glow"])
    _add_ramp_y(objs, ramps, "SkyRampS", 0.0, -16.5, -8.0, deck_top, 5.4, m["catwalk"], m["cyan_glow"])

    export_selected(out_dir, "map_skybridge_transit_shell.glb", objs)

    # Props pass: 4 Sleek Futuristic Parked Maglev Train Cars + Concourse Cover Kiosks
    reset_scene()
    m = make_arena_materials()
    pobjs = []
    trains = [
        ("TrainNW", -26.0, 18.5, 22.0),
        ("TrainNE", 26.0, 18.5, 22.0),
        ("TrainSW", -24.0, -18.5, 20.0),
        ("TrainSE", 24.0, -18.5, 20.0),
    ]
    for name, tx, ty, tlen in trains:
        pobjs.append(add_box(name + "_Hull", (tx, ty, 1.95), (tlen, 3.6, 3.1), m["train_hull"], bevel=0.12))
        pobjs.append(add_box(name + "_Skirt", (tx, ty, 0.35), (tlen - 0.6, 3.2, 0.7), m["wall_dark"], bevel=0.04))
        pobjs.append(add_box(name + "_Stripe", (tx, ty, 1.55), (tlen + 0.06, 3.68, 0.38), m["train_stripe"], bevel=0.0))
        pobjs.append(add_box(name + "_Windows", (tx, ty, 2.35), (tlen - 2.4, 3.68, 0.65), m["cyan_glow"], bevel=0.0))
        _record_box(colliders, name, tx, ty, 1.8, tlen, 3.6, 3.5, "cover", True)

    # Concourse upper tactical kiosks / cover walls
    for idx, (kx, ky, sx, sy) in enumerate([
        (-14.0, 0.0, 1.2, 5.6), (14.0, 0.0, 1.2, 5.6),
        (-22.0, 5.8, 4.4, 0.8), (22.0, 5.8, 4.4, 0.8),
        (-22.0, -5.8, 4.4, 0.8), (22.0, -5.8, 4.4, 0.8),
    ]):
        pobjs.append(add_box(f"ConcourseCover_{idx}", (kx, ky, deck_top + 0.65), (sx, sy, 1.3), m["steel"], bevel=0.03))
        pobjs.append(add_box(f"ConcourseTrim_{idx}", (kx, ky, deck_top + 1.22), (sx + 0.05, sy + 0.05, 0.14), m["amber_glow"], bevel=0.0))
        _record_box(colliders, f"ConcourseCover_{idx}", kx, ky, deck_top + 0.65, sx, sy, 1.3, "cover", False)

    # Ground luggage/cargo stacks at East/West ends
    for idx, (cx, cy) in enumerate([(-44.0, 9.0), (-44.0, -9.0), (44.0, 9.0), (44.0, -9.0)]):
        pobjs.append(add_box(f"SkyCargo_{idx}", (cx, cy, 1.25), (3.8, 2.8, 2.5), m["cargo_blue"] if idx % 2 == 0 else m["cargo_rust"], bevel=0.05))
        _record_box(colliders, f"SkyCargo_{idx}", cx, cy, 1.25, 3.8, 2.8, 2.5, "cover", True)

    export_selected(out_dir, "map_skybridge_transit_props.glb", pobjs)

    raw_gates = [
        ("sky_w_n", -52.4, 18.5, 0.0, round(math.pi * 0.5, 4)),
        ("sky_w_s", -52.4, -18.5, 0.0, round(math.pi * 0.5, 4)),
        ("sky_e_n", 52.4, 18.5, 0.0, round(-math.pi * 0.5, 4)),
        ("sky_e_s", 52.4, -18.5, 0.0, round(-math.pi * 0.5, 4)),
        ("sky_n_w", -14.0, 32.4, 0.0, 0.0),
        ("sky_n_e", 14.0, 32.4, 0.0, 0.0),
        ("sky_s_w", -14.0, -32.4, 0.0, round(math.pi, 4)),
        ("sky_s_e", 14.0, -32.4, 0.0, round(math.pi, 4)),
    ]
    raw_pickups = [
        ("ammo_sky_con_w", -18.0, 0.0, deck_top, "ammo"),
        ("ammo_sky_con_e", 18.0, 0.0, deck_top, "ammo"),
        ("ammo_sky_w_apron", -44.0, 0.0, 0.0, "ammo"),
        ("ammo_sky_e_apron", 44.0, 0.0, 0.0, "ammo"),
        ("med_sky_con_c", 0.0, 0.0, deck_top, "medkit"),
        ("med_sky_n_gap", 0.0, 23.0, 0.0, "medkit"),
        ("med_sky_s_gap", 0.0, -24.5, 0.0, "medkit"),
        ("med_sky_e_side", 38.0, -10.5, 0.0, "medkit"),
    ]
    jump_pads = [
        {"id": "sjpad_w", "pos": blender_to_godot_pos(-16.0, -11.5, 0.0), "vel": [0.0, 11.4, -4.5]},
        {"id": "sjpad_e", "pos": blender_to_godot_pos(16.0, -11.5, 0.0), "vel": [0.0, 11.4, -4.5]},
        {"id": "sjpad_n", "pos": blender_to_godot_pos(16.0, 11.5, 0.0), "vel": [0.0, 11.4, 4.5]},
    ]
    layout = {
        "map_id": "skybridge_transit",
        "bounds": {"min_x": -54.0, "max_x": 54.0, "min_z": -34.0, "max_z": 34.0},
        "player_spawn": blender_to_godot_pos(0.0, 0.0, deck_top + 1.0),
        "trader_pod": {"pos": blender_to_godot_pos(0.0, 27.5, 0.0), "interact_radius": 4.8},
        "lighting": {
            "bg": [0.18, 0.12, 0.22], "ambient": [0.78, 0.56, 0.62], "ambient_energy": 0.88,
            "fog": [0.22, 0.14, 0.20], "fog_density": 0.0036,
            "sun_color": [1.0, 0.68, 0.40], "sun_energy": 1.38, "sun_rot": [-24.0, 58.0, 0.0],
            "lights": [
                {"pos": [0.0, 6.2, 0.0], "color": [1.0, 0.62, 0.22], "energy": 3.8, "range": 34.0},
                {"pos": [-30.0, 5.5, 0.0], "color": [0.76, 0.38, 1.0], "energy": 3.2, "range": 28.0},
                {"pos": [30.0, 5.5, 0.0], "color": [0.76, 0.38, 1.0], "energy": 3.2, "range": 28.0},
                {"pos": [0.0, 4.8, -26.0], "color": [0.22, 0.95, 0.90], "energy": 3.2, "range": 20.0},
            ],
        },
        "sectors": [
            {"id": "west", "label": "西端磁轨进站口", "gates": ["sky_w_n", "sky_w_s"], "dir": [-1.0, 0.0, 0.0]},
            {"id": "north", "label": "北线特快站台", "gates": ["sky_n_w", "sky_n_e"], "dir": [0.0, 0.0, -1.0]},
            {"id": "east", "label": "东端磁轨发车口", "gates": ["sky_e_n", "sky_e_s"], "dir": [1.0, 0.0, 0.0]},
            {"id": "south", "label": "南线货运月台", "gates": ["sky_s_w", "sky_s_e"], "dir": [0.0, 0.0, 1.0]},
        ],
        "quadrants": [
            {"label": "CENTRAL SKYBRIDGE CONCOURSE · 2F", "min_y": 2.3},
            {"label": "NORTH EXPRESS TRACK", "max_z": -12.0},
            {"label": "SOUTH CARGO APRON", "min_z": 12.0},
            {"label": "WEST MAGLEV TERMINAL", "max_x": -30.0},
            {"label": "EAST MAGLEV TERMINAL", "min_x": 30.0},
            {"label": "SKYBRIDGE UNDERPASS"},
        ],
        "box_colliders": colliders,
        "ramps": ramps,
        "spawn_gates": [{"id": gid, "pos": blender_to_godot_pos(bx, by, bz), "facing_yaw": yaw} for gid, bx, by, bz, yaw in raw_gates],
        "pickup_pads": [{"id": pid, "pos": blender_to_godot_pos(bx, by, bz), "type": ptype} for pid, bx, by, bz, ptype in raw_pickups],
        "jump_pads": jump_pads,
    }
    _write_json(os.path.join(out_dir, "arena_layout_skybridge_transit.json"), layout)
    print(f"BUILT MAP skybridge_transit (108x68m): {len(colliders)} colliders, {len(ramps)} ramps, {len(raw_gates)} gates")


# ======================================================================================
# SHARED PROPS + NEW V5 JUMP PAD & DEPLOYABLE SENTRY TURRET (BASE + ROTATING HEAD!)
# ======================================================================================
def build_shared_props(out_dir: str) -> None:
    # 1. Trader Pod
    reset_scene(); m = make_arena_materials()
    objs = [
        add_box("PodBase", (0.0, 0.0, 0.16), (4.6, 2.8, 0.32), m["wall_dark"], bevel=0.03),
        add_box("PodBody", (0.0, 0.65, 1.55), (3.8, 1.2, 2.6), m["steel"], bevel=0.05),
        add_box("PodScreen", (0.0, 0.02, 1.75), (2.6, 0.12, 1.2), m["cyan_glow"], bevel=0.02),
        add_box("PodArchL", (-2.0, 0.0, 1.8), (0.45, 0.65, 3.6), m["wall_dark"], bevel=0.03),
        add_box("PodArchR", (2.0, 0.0, 1.8), (0.45, 0.65, 3.6), m["wall_dark"], bevel=0.03),
        add_box("PodArchTop", (0.0, 0.0, 3.7), (4.6, 0.78, 0.45), m["hazard"], bevel=0.03),
        add_box("PodBeacon", (0.0, 0.0, 4.05), (3.2, 0.25, 0.24), m["cyan_glow"], bevel=0.0),
        add_box("PodCounter", (0.0, -0.35, 0.75), (3.0, 0.85, 0.9), m["wall_dark"], bevel=0.03),
    ]
    export_selected(out_dir, "arena_trader_pod.glb", objs)

    # 2. Spawn Gate
    reset_scene(); m = make_arena_materials()
    objs = [
        add_box("GatePillarL", (-1.9, 0.0, 1.9), (0.55, 0.9, 3.8), m["wall_dark"], bevel=0.03),
        add_box("GatePillarR", (1.9, 0.0, 1.9), (0.55, 0.9, 3.8), m["wall_dark"], bevel=0.03),
        add_box("GateHeader", (0.0, 0.0, 3.85), (4.5, 1.0, 0.58), m["hazard"], bevel=0.03),
        add_box("GateEnergy", (0.0, 0.12, 1.82), (3.2, 0.14, 3.35), m["red_glow"], bevel=0.0),
    ]
    export_selected(out_dir, "arena_spawn_gate.glb", objs)

    # 3. Pickup Ammo
    reset_scene(); m = make_arena_materials()
    objs = [
        add_box("AmmoBody", (0.0, 0.0, 0.28), (0.76, 0.48, 0.42), m["ammo_olive"], bevel=0.03),
        add_box("AmmoLid", (0.0, 0.0, 0.52), (0.80, 0.52, 0.10), m["steel"], bevel=0.02),
        add_box("AmmoStripe", (0.0, 0.0, 0.34), (0.79, 0.51, 0.08), m["amber_glow"], bevel=0.0),
        add_box("AmmoHandle", (0.0, 0.0, 0.62), (0.28, 0.08, 0.12), m["hazard"], bevel=0.01),
    ]
    export_selected(out_dir, "pickup_ammo.glb", objs)

    # 4. Pickup Medkit
    reset_scene(); m = make_arena_materials()
    objs = [
        add_box("MedBody", (0.0, 0.0, 0.26), (0.68, 0.48, 0.34), m["med_white"], bevel=0.04),
        add_box("MedCrossH", (0.0, 0.0, 0.45), (0.34, 0.11, 0.06), m["mint_glow"], bevel=0.0),
        add_box("MedCrossV", (0.0, 0.0, 0.45), (0.11, 0.34, 0.06), m["mint_glow"], bevel=0.0),
        add_box("MedBand", (0.0, 0.0, 0.26), (0.71, 0.51, 0.06), m["mint_glow"], bevel=0.0),
    ]
    export_selected(out_dir, "pickup_medkit.glb", objs)

    # 5. Hangar Pedestal
    reset_scene(); m = make_arena_materials()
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

    # 6. NEW V5: Kinetic Jump Pad
    reset_scene(); m = make_arena_materials()
    objs = [
        add_cyl("PadBase", (0.0, 0.0, 0.08), 1.35, 0.16, m["wall_dark"], 8, bevel=0.02),
        add_torus("PadGlowRing", (0.0, 0.0, 0.18), 1.05, 0.09, m["violet_glow"]),
        add_cyl("PadCore", (0.0, 0.0, 0.16), 0.72, 0.06, m["cyan_glow"], 16),
    ]
    for idx in range(4):
        ang = idx * math.pi * 0.5 + math.pi * 0.25
        objs.append(add_box(f"PadClamp_{idx}", (math.cos(ang) * 1.18, math.sin(ang) * 1.18, 0.18), (0.32, 0.22, 0.20), m["hazard"], rot=(0, 0, ang), bevel=0.02))
    export_selected(out_dir, "jump_pad.glb", objs)

    # 7. NEW V5: Deployable Sentry Turret Tripod Base (origin at floor center, swivel pivot at Z=0.78m)
    reset_scene(); m = make_arena_materials()
    objs = [
        add_cyl("TurretHub", (0.0, 0.0, 0.52), 0.26, 0.28, m["wall_dark"], 12, bevel=0.02),
        add_cyl("TurretCollar", (0.0, 0.0, 0.72), 0.20, 0.18, m["hazard"], 16),
        add_cyl("TurretSwivelRing", (0.0, 0.0, 0.81), 0.22, 0.06, m["cyan_glow"], 18),
    ]
    for idx in range(3):
        ang = idx * (2.0 * math.pi / 3.0)
        lx, ly = math.cos(ang) * 0.42, math.sin(ang) * 0.42
        objs.append(add_box(f"LegStrut_{idx}", (lx * 0.65, ly * 0.65, 0.28), (0.58, 0.11, 0.12), m["steel"], rot=(0.0, math.radians(42), ang), bevel=0.015))
        objs.append(add_box(f"LegFoot_{idx}", (lx * 1.18, ly * 1.18, 0.05), (0.24, 0.20, 0.10), m["wall_dark"], rot=(0.0, 0.0, ang), bevel=0.015))
        objs.append(add_box(f"LegPad_{idx}", (lx * 1.18, ly * 1.18, 0.10), (0.14, 0.14, 0.03), m["hazard"], rot=(0.0, 0.0, ang), bevel=0.0))
    export_selected(out_dir, "turret_sentry_base.glb", objs)

    # 8. NEW V5: Deployable Sentry Turret Rotating Head (barrels point along Blender +Y -> Godot -Z!)
    reset_scene(); m = make_arena_materials()
    objs = [
        add_box("HeadChassis", (0.0, 0.0, 0.06), (0.48, 0.64, 0.34), m["steel"], bevel=0.03),
        add_box("HeadArmorTop", (0.0, -0.02, 0.24), (0.42, 0.56, 0.09), m["hazard"], bevel=0.02),
        add_box("AmmoDrumL", (-0.31, -0.06, 0.06), (0.18, 0.34, 0.28), m["ammo_olive"], bevel=0.02),
        add_box("RocketPodR", (0.31, -0.02, 0.08), (0.18, 0.38, 0.26), m["wall_dark"], bevel=0.02),
        add_sphere("RocketTip1", (0.31, 0.18, 0.14), 0.045, m["red_glow"], 2),
        add_sphere("RocketTip2", (0.31, 0.18, 0.02), 0.045, m["red_glow"], 2),
        add_box("OpticHousing", (0.0, 0.22, 0.31), (0.18, 0.20, 0.12), m["wall_dark"], bevel=0.015),
        add_sphere("OpticEye", (0.0, 0.32, 0.31), 0.055, m["cyan_glow"], 2),
        add_cyl("BarrelL", (-0.11, 0.56, 0.05), 0.042, 0.62, m["wall_dark"], 16, (math.radians(90), 0, 0)),
        add_cyl("BarrelR", (0.11, 0.56, 0.05), 0.042, 0.62, m["wall_dark"], 16, (math.radians(90), 0, 0)),
        add_cyl("MuzzleL", (-0.11, 0.87, 0.05), 0.055, 0.08, m["brass"], 16, (math.radians(90), 0, 0)),
        add_cyl("MuzzleR", (0.11, 0.87, 0.05), 0.055, 0.08, m["brass"], 16, (math.radians(90), 0, 0)),
        add_box("BarrelClamp", (0.0, 0.68, 0.05), (0.30, 0.07, 0.12), m["hazard"], bevel=0.01),
    ]
    export_selected(out_dir, "turret_sentry_head.glb", objs)


def main() -> None:
    out_dir = parse_output_dir(os.path.join("kf_arena", "assets", "generated", "map"))
    os.makedirs(out_dir, exist_ok=True)
    build_map_foundry_atrium(out_dir)
    build_map_cryo_vault(out_dir)
    build_map_skybridge_transit(out_dir)
    build_shared_props(out_dir)
    print("ALL_V5_MAPS_AND_PROPS_EXPORTED")


if __name__ == "__main__":
    main()
