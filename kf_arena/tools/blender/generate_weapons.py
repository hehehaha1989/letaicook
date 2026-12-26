"""High-detail Blender 4.4.3 generator for all 18 PS3-spec stylized FPS firearms + tactical grenade.

Features:
  - Contoured grips, trigger guards, triggers, magwells, Picatinny rails, fluted barrels,
    multi-part optics, muzzle brakes, cooling jackets, revolving cylinders, drum mags & smooth shading.
  - Barrel points along Blender +Y (maps to Godot -Z forward in glTF).

Outputs:
  wpn_<id>.glb (18 files) + tactical_grenade.glb + weapon_anchors.json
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
    add_picatinny_rail,
    add_scope_assembly,
    add_sphere,
    add_torus,
    blender_to_godot_pos,
    export_selected,
    make_material,
    parse_output_dir,
    reset_scene,
)


def mats() -> dict:
    return {
        "gunmetal": make_material("Gunmetal", (0.24, 0.27, 0.33), metallic=0.84, roughness=0.28),
        "dark_metal": make_material("DarkMetal", (0.14, 0.16, 0.20), metallic=0.78, roughness=0.36),
        "polymer": make_material("Polymer", (0.13, 0.15, 0.19), metallic=0.14, roughness=0.56),
        "steel": make_material("BarrelSteel", (0.60, 0.65, 0.72), metallic=0.90, roughness=0.22),
        "brass": make_material("BrassTrim", (0.84, 0.65, 0.24), metallic=0.86, roughness=0.28),
        "olive": make_material("OliveBody", (0.30, 0.39, 0.26), metallic=0.30, roughness=0.48),
        "fuel_red": make_material("FuelRed", (0.78, 0.22, 0.11), metallic=0.54, roughness=0.32),
        "white": make_material("MedWhite", (0.88, 0.92, 0.96), metallic=0.24, roughness=0.32),
        "wood": make_material("WoodStock", (0.44, 0.24, 0.13), metallic=0.06, roughness=0.60),
        "mint": make_material("MintGlow", (0.16, 0.92, 0.62), metallic=0.1, roughness=0.20, emission=(0.14, 0.90, 0.58), emission_strength=1.35),
        "orange": make_material("OrangeGlow", (0.98, 0.42, 0.08), metallic=0.15, roughness=0.24, emission=(0.95, 0.36, 0.06), emission_strength=1.35),
        "cyan": make_material("CyanGlow", (0.14, 0.84, 0.98), metallic=0.1, roughness=0.20, emission=(0.12, 0.82, 0.98), emission_strength=1.40),
        "red": make_material("RedGlow", (0.96, 0.18, 0.16), metallic=0.1, roughness=0.20, emission=(0.95, 0.16, 0.14), emission_strength=1.35),
        "gold": make_material("GoldGlow", (0.96, 0.78, 0.22), metallic=0.6, roughness=0.24, emission=(0.95, 0.74, 0.18), emission_strength=0.90),
        "neon_pink": make_material("NeonPink", (1.0, 0.20, 0.68), metallic=0.1, roughness=0.18, emission=(1.0, 0.18, 0.66), emission_strength=1.95),
        "neon_lime": make_material("NeonLime", (0.28, 1.0, 0.34), metallic=0.1, roughness=0.22, emission=(0.24, 0.98, 0.30), emission_strength=1.55),
        "hazard_yellow": make_material("HazardYellow", (0.96, 0.72, 0.10), metallic=0.35, roughness=0.36),
    }


def _grip_assembly(m: dict, x: float = 0.0, y: float = -0.04, z: float = -0.07) -> list:
    return [
        add_box("GripMain", (x, y, z), (0.040, 0.056, 0.142), m["polymer"], rot=(math.radians(17), 0, 0), bevel=0.007),
        add_box("GripPanelL", (x - 0.021, y, z), (0.008, 0.040, 0.105), m["dark_metal"], rot=(math.radians(17), 0, 0), bevel=0.002),
        add_box("GripPanelR", (x + 0.021, y, z), (0.008, 0.040, 0.105), m["dark_metal"], rot=(math.radians(17), 0, 0), bevel=0.002),
        add_box("MagBase", (x, y - 0.020, z - 0.072), (0.044, 0.062, 0.014), m["steel"], rot=(math.radians(17), 0, 0), bevel=0.003),
        add_box("TrigGuardB", (x, y + 0.058, z + 0.024), (0.018, 0.072, 0.010), m["dark_metal"], bevel=0.002),
        add_box("TrigGuardF", (x, y + 0.092, z + 0.045), (0.018, 0.012, 0.046), m["dark_metal"], rot=(math.radians(-16), 0, 0), bevel=0.002),
        add_box("Trigger", (x, y + 0.056, z + 0.046), (0.008, 0.014, 0.032), m["steel"], rot=(math.radians(-20), 0, 0), bevel=0.001),
    ]


def _muzzle_brake(prefix: str, x: float, y: float, z: float, r: float, m: dict) -> list:
    return [
        add_cyl(f"{prefix}_Body", (x, y, z), r * 1.32, 0.065, m["dark_metal"], 16, (math.radians(90), 0, 0)),
        add_box(f"{prefix}_Fin1", (x, y - 0.012, z), (r * 3.1, 0.014, r * 2.2), m["steel"], bevel=0.002),
        add_box(f"{prefix}_Fin2", (x, y + 0.014, z), (r * 3.1, 0.014, r * 2.2), m["steel"], bevel=0.002),
    ]


def _rifle_stock(m: dict, y_end: float = -0.24, z: float = 0.025, body_mat=None) -> list:
    bm = body_mat if body_mat is not None else m["polymer"]
    return [
        add_cyl("BufferTube", (0, y_end + 0.09, z + 0.015), 0.020, 0.19, m["dark_metal"], 16, (math.radians(90), 0, 0)),
        add_box("StockBody", (0, y_end - 0.02, z - 0.01), (0.046, 0.16, 0.115), bm, bevel=0.008),
        add_box("CheekRest", (0, y_end + 0.02, z + 0.048), (0.050, 0.11, 0.026), m["dark_metal"], bevel=0.005),
        add_box("ButtPad", (0, y_end - 0.102, z - 0.015), (0.048, 0.022, 0.125), m["polymer"], bevel=0.004),
    ]


def _export_weapon(out_dir: str, wid: str, objs: list, muzzle_blender: tuple[float, float, float], anchors: dict) -> None:
    export_selected(out_dir, f"wpn_{wid}.glb", objs)
    anchors[wid] = {"muzzle_offset": blender_to_godot_pos(*muzzle_blender)}


def build_all(out_dir: str) -> None:
    anchors = {}

    # 1. med_dart_pistol
    reset_scene(); m = mats()
    objs = _grip_assembly(m) + [
        add_box("LowerFrame", (0, 0.085, 0.004), (0.046, 0.25, 0.032), m["dark_metal"], bevel=0.005),
        add_box("Slide", (0, 0.09, 0.034), (0.052, 0.275, 0.048), m["white"], bevel=0.008),
        add_box("EjectPort", (0.024, 0.09, 0.042), (0.008, 0.068, 0.022), m["dark_metal"], bevel=0.002),
        add_cyl("Barrel", (0, 0.25, 0.032), 0.015, 0.11, m["steel"], 18, (math.radians(90), 0, 0)),
        add_cyl("DartCapsule", (0, 0.08, 0.076), 0.018, 0.135, m["mint"], 18, (math.radians(90), 0, 0)),
        add_cyl("CapFront", (0, 0.15, 0.076), 0.022, 0.022, m["steel"], 16, (math.radians(90), 0, 0)),
        add_cyl("CapRear", (0, 0.01, 0.076), 0.022, 0.022, m["steel"], 16, (math.radians(90), 0, 0)),
        add_box("UnderEmitter", (0, 0.155, -0.016), (0.034, 0.135, 0.020), m["mint"], bevel=0.003),
        add_box("FrontSight", (0, 0.21, 0.064), (0.010, 0.018, 0.016), m["mint"], bevel=0.001),
    ] + add_picatinny_rail("MedRail", 0, 0.11, 0.21, -0.012, 0.028, 4, m["dark_metal"])
    _export_weapon(out_dir, "med_dart_pistol", objs, (0.0, 0.31, 0.032), anchors)

    # 2. hand_flamer
    reset_scene(); m = mats()
    objs = _grip_assembly(m) + [
        add_box("Body", (0, 0.10, 0.022), (0.080, 0.30, 0.094), m["gunmetal"], bevel=0.009),
        add_box("SideVentL", (-0.043, 0.12, 0.026), (0.010, 0.18, 0.042), m["dark_metal"], bevel=0.002),
        add_cyl("FuelTank", (0.066, 0.06, -0.022), 0.042, 0.22, m["fuel_red"], 20, (math.radians(90), 0, 0)),
        add_sphere("TankDomeF", (0.066, 0.17, -0.022), 0.041, m["fuel_red"], 2),
        add_sphere("TankDomeR", (0.066, -0.05, -0.022), 0.041, m["fuel_red"], 2),
        add_cyl("TankStrap1", (0.066, 0.12, -0.022), 0.046, 0.020, m["brass"], 20, (math.radians(90), 0, 0)),
        add_cyl("TankStrap2", (0.066, 0.00, -0.022), 0.046, 0.020, m["brass"], 20, (math.radians(90), 0, 0)),
        add_box("GaugeStrip", (0.104, 0.06, -0.018), (0.012, 0.115, 0.015), m["orange"], bevel=0.002),
        add_cyl("FeedHose", (0.042, 0.18, 0.002), 0.012, 0.08, m["brass"], 14, (0, math.radians(65), 0)),
        add_cyl("NozzlePipe", (0, 0.31, 0.028), 0.022, 0.24, m["steel"], 18, (math.radians(90), 0, 0)),
        add_cone("NozzleBell", (0, 0.44, 0.028), 0.022, 0.042, 0.088, m["brass"], 20, (math.radians(-90), 0, 0)),
        add_cyl("IgniterArc", (0, 0.43, 0.062), 0.008, 0.07, m["steel"], 12, (math.radians(90), 0, 0)),
        add_sphere("PilotFlame", (0, 0.47, 0.062), 0.014, m["orange"], 2),
    ] + add_picatinny_rail("FlmRail", 0, -0.02, 0.22, 0.072, 0.038, 6, m["dark_metal"]) + add_cooling_rings("FlmCool", 0, 0.25, 0.37, 0.028, 0.033, 5, m["dark_metal"])
    _export_weapon(out_dir, "hand_flamer", objs, (0.0, 0.49, 0.028), anchors)

    # 3. pocket_shotgun
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.065, -0.065) + [
        add_box("WoodGripWrap", (0, -0.065, -0.065), (0.045, 0.060, 0.125), m["wood"], rot=(math.radians(24), 0, 0), bevel=0.008),
        add_box("BreechBlock", (0, 0.065, 0.026), (0.072, 0.20, 0.082), m["gunmetal"], bevel=0.009),
        add_box("BreakLever", (0, -0.02, 0.072), (0.018, 0.065, 0.014), m["brass"], rot=(0, 0, math.radians(-14)), bevel=0.003),
        add_box("HammerL", (-0.022, -0.035, 0.065), (0.012, 0.028, 0.032), m["steel"], rot=(math.radians(-24), 0, 0), bevel=0.002),
        add_box("HammerR", (0.022, -0.035, 0.065), (0.012, 0.028, 0.032), m["steel"], rot=(math.radians(-24), 0, 0), bevel=0.002),
        add_cyl("BarrelL", (-0.020, 0.25, 0.042), 0.020, 0.25, m["steel"], 18, (math.radians(90), 0, 0)),
        add_cyl("BarrelR", (0.020, 0.25, 0.042), 0.020, 0.25, m["steel"], 18, (math.radians(90), 0, 0)),
        add_box("CenterRib", (0, 0.25, 0.062), (0.016, 0.24, 0.010), m["dark_metal"], bevel=0.002),
        add_box("Forend", (0, 0.20, 0.002), (0.068, 0.155, 0.046), m["wood"], bevel=0.008),
        add_box("ForendClamp", (0, 0.28, 0.024), (0.070, 0.024, 0.056), m["brass"], bevel=0.003),
        add_sphere("BeadSight", (0, 0.365, 0.071), 0.009, m["red"], 2),
    ]
    _export_weapon(out_dir, "pocket_shotgun", objs, (0.0, 0.38, 0.042), anchors)

    # 4. twin_tactical_pistols
    reset_scene(); m = mats()
    objs = []
    for side in (-1.0, 1.0):
        ox = side * 0.155
        objs.extend(_grip_assembly(m, ox, -0.04, -0.07))
        objs.extend([
            add_box(f"Frame_{side}", (ox, 0.09, 0.005), (0.042, 0.24, 0.028), m["polymer"], bevel=0.004),
            add_box(f"Slide_{side}", (ox, 0.095, 0.032), (0.046, 0.275, 0.044), m["gunmetal"], bevel=0.007),
            add_box(f"SlideCut_{side}", (ox, 0.16, 0.054), (0.024, 0.09, 0.008), m["brass"], bevel=0.001),
            add_box(f"Comp_{side}", (ox, 0.255, 0.030), (0.044, 0.058, 0.046), m["brass"], bevel=0.005),
            add_box(f"Glow_{side}", (ox, 0.09, 0.057), (0.016, 0.14, 0.008), m["cyan"], bevel=0.0),
            add_box(f"RMR_{side}", (ox, 0.01, 0.072), (0.032, 0.046, 0.028), m["dark_metal"], bevel=0.003),
            add_sphere(f"RMRDot_{side}", (ox, 0.02, 0.074), 0.006, m["cyan"], 1),
        ])
    _export_weapon(out_dir, "twin_tactical_pistols", objs, (0.0, 0.30, 0.030), anchors)

    # 5. micro_grenade_pistol
    reset_scene(); m = mats()
    objs = _grip_assembly(m) + [
        add_box("Frame", (0, 0.07, 0.016), (0.076, 0.25, 0.076), m["olive"], bevel=0.009),
        add_cyl("WideBarrel", (0, 0.235, 0.038), 0.038, 0.255, m["gunmetal"], 22, (math.radians(90), 0, 0)),
        add_cyl("BoreLip", (0, 0.365, 0.038), 0.043, 0.034, m["brass"], 22, (math.radians(90), 0, 0)),
        add_cyl("BreechHinge", (0, 0.16, -0.012), 0.018, 0.090, m["steel"], 14, (0, math.radians(90), 0)),
        add_box("LeafSightL", (-0.018, 0.11, 0.095), (0.007, 0.016, 0.068), m["dark_metal"], bevel=0.001),
        add_box("LeafSightR", (0.018, 0.11, 0.095), (0.007, 0.016, 0.068), m["dark_metal"], bevel=0.001),
        add_box("SightRung1", (0, 0.11, 0.088), (0.038, 0.012, 0.008), m["orange"], bevel=0.001),
        add_box("SightRung2", (0, 0.11, 0.114), (0.038, 0.012, 0.008), m["orange"], bevel=0.001),
    ] + add_cooling_rings("GrCool", 0, 0.19, 0.32, 0.038, 0.043, 4, m["dark_metal"])
    _export_weapon(out_dir, "micro_grenade_pistol", objs, (0.0, 0.39, 0.038), anchors)

    # 6. heavy_revolver
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.055, -0.08) + [
        add_box("WoodGrip", (0, -0.055, -0.08), (0.045, 0.058, 0.128), m["wood"], rot=(math.radians(22), 0, 0), bevel=0.008),
        add_box("Frame", (0, 0.065, 0.025), (0.052, 0.23, 0.092), m["steel"], bevel=0.008),
        add_cyl("Cylinder", (0, 0.068, 0.030), 0.042, 0.098, m["brass"], 18, (math.radians(90), 0, 0)),
        add_box("Hammer", (0, -0.052, 0.062), (0.016, 0.036, 0.038), m["dark_metal"], rot=(math.radians(-30), 0, 0), bevel=0.003),
        add_cyl("LongBarrel", (0, 0.295, 0.046), 0.020, 0.33, m["steel"], 18, (math.radians(90), 0, 0)),
        add_box("UnderLug", (0, 0.255, 0.012), (0.032, 0.25, 0.038), m["gunmetal"], bevel=0.005),
        add_box("TopVentRib", (0, 0.24, 0.072), (0.028, 0.29, 0.018), m["dark_metal"], bevel=0.003),
        add_box("GoldTrim", (0, 0.20, 0.082), (0.016, 0.22, 0.008), m["gold"], bevel=0.0),
    ] + _muzzle_brake("RevMB", 0, 0.44, 0.046, 0.018, m)
    # 6 visible fluted cartridge rims on rear of cylinder
    for ci in range(6):
        ang = ci * math.pi / 3.0
        objs.append(add_cyl(f"Shell_{ci}", (math.cos(ang) * 0.025, 0.022, 0.030 + math.sin(ang) * 0.025), 0.009, 0.104, m["dark_metal"], 10, (math.radians(90), 0, 0)))
    _export_weapon(out_dir, "heavy_revolver", objs, (0.0, 0.48, 0.046), anchors)

    # 7. desert_cannon
    reset_scene(); m = mats()
    objs = _grip_assembly(m) + [
        add_box("Lower", (0, 0.11, 0.002), (0.058, 0.30, 0.038), m["dark_metal"], bevel=0.006),
        add_box("HeavySlide", (0, 0.125, 0.040), (0.066, 0.35, 0.064), m["steel"], bevel=0.008),
        add_box("BarrelTri", (0, 0.31, 0.036), (0.056, 0.125, 0.068), m["brass"], bevel=0.007),
        add_cyl("MuzzleBore", (0, 0.375, 0.038), 0.018, 0.03, m["dark_metal"], 16, (math.radians(90), 0, 0)),
        add_box("RedDot", (0, 0.06, 0.095), (0.042, 0.072, 0.038), m["dark_metal"], bevel=0.004),
        add_box("DotGlass", (0, 0.095, 0.095), (0.028, 0.008, 0.024), m["red"], bevel=0.0),
    ] + add_picatinny_rail("DesRail", 0, 0.12, 0.29, 0.075, 0.036, 5, m["dark_metal"])
    _export_weapon(out_dir, "desert_cannon", objs, (0.0, 0.39, 0.038), anchors)

    # 8. auto_machine_pistol
    reset_scene(); m = mats()
    objs = _grip_assembly(m) + [
        add_box("Body", (0, 0.095, 0.028), (0.058, 0.29, 0.078), m["gunmetal"], bevel=0.007),
        add_box("ExtMag", (0, -0.025, -0.165), (0.032, 0.046, 0.20), m["dark_metal"], rot=(math.radians(16), 0, 0), bevel=0.004),
        add_cyl("Suppressor", (0, 0.33, 0.034), 0.024, 0.22, m["polymer"], 18, (math.radians(90), 0, 0)),
        add_box("LaserPod", (0.042, 0.165, 0.014), (0.024, 0.095, 0.028), m["dark_metal"], bevel=0.003),
        add_sphere("LaserLens", (0.042, 0.215, 0.014), 0.009, m["cyan"], 2),
    ] + add_picatinny_rail("AmpRail", 0, 0.0, 0.21, 0.070, 0.036, 6, m["steel"]) + add_cooling_rings("AmpSup", 0, 0.25, 0.41, 0.034, 0.027, 5, m["dark_metal"])
    _export_weapon(out_dir, "auto_machine_pistol", objs, (0.0, 0.45, 0.034), anchors)

    # 9. vector_smg
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.085, -0.07) + _rifle_stock(m, -0.22, 0.035) + [
        add_box("LowerBlock", (0, 0.115, -0.015), (0.070, 0.20, 0.148), m["polymer"], bevel=0.009),
        add_box("Upper", (0, 0.145, 0.056), (0.066, 0.43, 0.070), m["gunmetal"], bevel=0.007),
        add_box("Mag", (0, 0.145, -0.13), (0.034, 0.052, 0.24), m["steel"], rot=(math.radians(-15), 0, 0), bevel=0.004),
        add_cyl("Barrel", (0, 0.40, 0.046), 0.018, 0.14, m["steel"], 18, (math.radians(90), 0, 0)),
        add_box("SideGlow", (0, 0.16, 0.064), (0.070, 0.24, 0.012), m["cyan"], bevel=0.0),
    ] + add_picatinny_rail("VecRail", 0, -0.04, 0.34, 0.094, 0.040, 9, m["dark_metal"]) + add_scope_assembly("VecOpt", 0, 0.09, 0.132, 0.13, 0.024, m["dark_metal"], m["cyan"], m["steel"]) + _muzzle_brake("VecMB", 0, 0.46, 0.046, 0.016, m)
    _export_weapon(out_dir, "vector_smg", objs, (0.0, 0.50, 0.046), anchors)

    # 10. med_smg
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.085, -0.07) + _rifle_stock(m, -0.21, 0.035) + [
        add_box("Body", (0, 0.145, 0.040), (0.068, 0.45, 0.096), m["white"], bevel=0.009),
        add_box("Mag", (0, 0.145, -0.105), (0.034, 0.050, 0.19), m["mint"], rot=(math.radians(-11), 0, 0), bevel=0.004),
        add_cyl("DartTube", (0, 0.24, 0.102), 0.020, 0.26, m["mint"], 18, (math.radians(90), 0, 0)),
        add_cyl("Barrel", (0, 0.41, 0.044), 0.016, 0.14, m["steel"], 18, (math.radians(90), 0, 0)),
    ] + add_cooling_rings("MedSmgRing", 0, 0.14, 0.34, 0.102, 0.024, 4, m["steel"]) + _muzzle_brake("MedMB", 0, 0.47, 0.044, 0.015, m)
    _export_weapon(out_dir, "med_smg", objs, (0.0, 0.51, 0.044), anchors)

    # 11. tactical_ar
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.095, -0.07) + _rifle_stock(m, -0.24, 0.032) + [
        add_box("Receiver", (0, 0.12, 0.036), (0.066, 0.43, 0.090), m["gunmetal"], bevel=0.008),
        add_box("Handguard", (0, 0.37, 0.040), (0.058, 0.29, 0.074), m["polymer"], bevel=0.007),
        add_cyl("Barrel", (0, 0.58, 0.044), 0.016, 0.25, m["steel"], 18, (math.radians(90), 0, 0)),
        add_cyl("GasTube", (0, 0.50, 0.066), 0.008, 0.14, m["dark_metal"], 12, (math.radians(90), 0, 0)),
        add_box("CurvedMag", (0, 0.155, -0.115), (0.035, 0.070, 0.21), m["olive"], rot=(math.radians(-16), 0, 0), bevel=0.005),
        add_box("ChargeHandle", (-0.044, 0.18, 0.062), (0.024, 0.016, 0.014), m["steel"], bevel=0.002),
    ] + add_picatinny_rail("ArRail", 0, -0.06, 0.50, 0.084, 0.040, 12, m["dark_metal"]) + add_scope_assembly("ArHolo", 0, 0.08, 0.128, 0.14, 0.025, m["dark_metal"], m["cyan"], m["steel"]) + _muzzle_brake("ArMB", 0, 0.70, 0.044, 0.015, m)
    _export_weapon(out_dir, "tactical_ar", objs, (0.0, 0.74, 0.044), anchors)

    # 12. incendiary_carbine
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.095, -0.07) + _rifle_stock(m, -0.24, 0.032) + [
        add_box("Receiver", (0, 0.12, 0.036), (0.074, 0.45, 0.096), m["gunmetal"], bevel=0.008),
        add_box("HeatShroud", (0, 0.38, 0.042), (0.070, 0.28, 0.084), m["fuel_red"], bevel=0.007),
        add_box("HeatSlot", (0, 0.38, 0.044), (0.074, 0.20, 0.018), m["orange"], bevel=0.002),
        add_cyl("Barrel", (0, 0.58, 0.046), 0.019, 0.23, m["steel"], 18, (math.radians(90), 0, 0)),
        add_cyl("FuelPod", (0, 0.22, -0.068), 0.036, 0.20, m["fuel_red"], 18, (math.radians(90), 0, 0)),
        add_cyl("PodBand", (0, 0.22, -0.068), 0.040, 0.024, m["brass"], 18, (math.radians(90), 0, 0)),
    ] + add_picatinny_rail("IncRail", 0, -0.05, 0.48, 0.088, 0.042, 10, m["dark_metal"]) + add_scope_assembly("IncOpt", 0, 0.09, 0.132, 0.16, 0.024, m["gunmetal"], m["orange"], m["brass"]) + _muzzle_brake("IncMB", 0, 0.69, 0.046, 0.017, m)
    _export_weapon(out_dir, "incendiary_carbine", objs, (0.0, 0.73, 0.046), anchors)

    # 13. pump_shotgun
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.10, -0.06) + [
        add_box("WoodStock", (0, -0.25, 0.005), (0.052, 0.34, 0.115), m["wood"], rot=(math.radians(-6), 0, 0), bevel=0.009),
        add_box("Receiver", (0, 0.085, 0.038), (0.074, 0.33, 0.090), m["gunmetal"], bevel=0.008),
        add_box("ShellCarrier", (0.038, 0.10, 0.045), (0.010, 0.09, 0.030), m["steel"], bevel=0.002),
        add_cyl("Barrel", (0, 0.43, 0.060), 0.022, 0.52, m["steel"], 18, (math.radians(90), 0, 0)),
        add_cyl("MagTube", (0, 0.39, 0.018), 0.018, 0.45, m["dark_metal"], 16, (math.radians(90), 0, 0)),
        add_box("Pump", (0, 0.33, 0.008), (0.070, 0.20, 0.058), m["wood"], bevel=0.008),
        add_box("BarrelClamp", (0, 0.58, 0.038), (0.046, 0.032, 0.074), m["brass"], bevel=0.004),
    ] + add_picatinny_rail("PumpRail", 0, -0.04, 0.20, 0.086, 0.042, 6, m["dark_metal"]) + add_cooling_rings("PumpRib", 0, 0.24, 0.42, 0.060, 0.027, 6, m["dark_metal"])
    _export_weapon(out_dir, "pump_shotgun", objs, (0.0, 0.70, 0.060), anchors)

    # 14. auto_shotgun
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.10, -0.07) + _rifle_stock(m, -0.23, 0.028) + [
        add_box("HeavyBody", (0, 0.165, 0.044), (0.084, 0.54, 0.116), m["gunmetal"], bevel=0.009),
        add_cyl("DrumMag", (0, 0.125, -0.095), 0.090, 0.102, m["brass"], 22, (math.radians(90), 0, 0)),
        add_cyl("DrumHub", (0, 0.125, -0.095), 0.034, 0.114, m["dark_metal"], 16, (math.radians(90), 0, 0)),
        add_cyl("Barrel", (0, 0.52, 0.054), 0.026, 0.29, m["steel"], 18, (math.radians(90), 0, 0)),
        add_box("RailGlow", (0, 0.25, 0.108), (0.044, 0.25, 0.012), m["gold"], bevel=0.0),
    ] + add_picatinny_rail("AaRail", 0, -0.04, 0.41, 0.106, 0.048, 10, m["dark_metal"]) + _muzzle_brake("AaMB", 0, 0.65, 0.054, 0.024, m)
    _export_weapon(out_dir, "auto_shotgun", objs, (0.0, 0.69, 0.054), anchors)

    # 15. rail_sniper
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.10, -0.07) + _rifle_stock(m, -0.28, 0.026) + [
        add_box("Chassis", (0, 0.165, 0.034), (0.072, 0.58, 0.102), m["gunmetal"], bevel=0.008),
        add_box("RailUpper", (0, 0.64, 0.068), (0.044, 0.52, 0.028), m["steel"], bevel=0.004),
        add_box("RailLower", (0, 0.64, 0.012), (0.044, 0.52, 0.028), m["steel"], bevel=0.004),
        add_box("CoilCore", (0, 0.60, 0.040), (0.024, 0.54, 0.022), m["cyan"], bevel=0.0),
        add_box("BipodL", (-0.048, 0.50, -0.025), (0.018, 0.18, 0.022), m["dark_metal"], rot=(0, 0, math.radians(-8)), bevel=0.002),
        add_box("BipodR", (0.048, 0.50, -0.025), (0.018, 0.18, 0.022), m["dark_metal"], rot=(0, 0, math.radians(8)), bevel=0.002),
    ] + add_picatinny_rail("SnRail", 0, -0.08, 0.42, 0.088, 0.042, 11, m["dark_metal"]) + add_scope_assembly("SnScope", 0, 0.14, 0.142, 0.36, 0.028, m["dark_metal"], m["cyan"], m["steel"]) + add_cooling_rings("RailBrk", 0, 0.46, 0.84, 0.040, 0.042, 5, m["dark_metal"])
    _export_weapon(out_dir, "rail_sniper", objs, (0.0, 0.91, 0.040), anchors)

    # 16. dmr_marksman
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.095, -0.07) + _rifle_stock(m, -0.24, 0.024, m["olive"]) + [
        add_box("Receiver", (0, 0.145, 0.038), (0.066, 0.48, 0.090), m["olive"], bevel=0.008),
        add_cyl("Barrel", (0, 0.56, 0.048), 0.017, 0.45, m["steel"], 18, (math.radians(90), 0, 0)),
        add_box("Mag", (0, 0.145, -0.095), (0.036, 0.064, 0.17), m["dark_metal"], bevel=0.004),
    ] + add_picatinny_rail("DmrRail", 0, -0.06, 0.38, 0.086, 0.040, 10, m["dark_metal"]) + add_scope_assembly("DmrOpt", 0, 0.11, 0.132, 0.25, 0.024, m["gunmetal"], m["gold"], m["dark_metal"]) + _muzzle_brake("DmrMB", 0, 0.77, 0.048, 0.016, m)
    _export_weapon(out_dir, "dmr_marksman", objs, (0.0, 0.81, 0.048), anchors)

    # 17. rpg_launcher
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, 0.05, -0.09) + [
        add_cyl("Tube", (0, 0.14, 0.062), 0.078, 0.94, m["olive"], 24, (math.radians(90), 0, 0)),
        add_cone("Venturi", (0, -0.36, 0.062), 0.105, 0.078, 0.14, m["dark_metal"], 24, (math.radians(-90), 0, 0)),
        add_cyl("BandRear", (0, -0.26, 0.062), 0.092, 0.07, m["gunmetal"], 24, (math.radians(90), 0, 0)),
        add_cyl("BandMid", (0, 0.16, 0.062), 0.088, 0.06, m["dark_metal"], 24, (math.radians(90), 0, 0)),
        add_cyl("BandFront", (0, 0.56, 0.062), 0.092, 0.06, m["brass"], 24, (math.radians(90), 0, 0)),
        add_cone("Warhead", (0, 0.70, 0.062), 0.068, 0.010, 0.24, m["fuel_red"], 20, (math.radians(-90), 0, 0)),
        add_cyl("WarheadRing", (0, 0.62, 0.062), 0.068, 0.022, m["gold"], 20, (math.radians(90), 0, 0)),
        add_box("ForeGrip", (0, 0.34, -0.058), (0.040, 0.048, 0.12), m["polymer"], bevel=0.006),
    ] + add_scope_assembly("RpgOpt", 0.11, 0.18, 0.095, 0.16, 0.024, m["dark_metal"], m["red"], m["brass"])
    _export_weapon(out_dir, "rpg_launcher", objs, (0.0, 0.83, 0.062), anchors)

    # 18. plasma_cryo_cannon
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.085, -0.08) + _rifle_stock(m, -0.22, 0.022) + [
        add_box("CoreChassis", (0, 0.16, 0.042), (0.115, 0.49, 0.132), m["white"], bevel=0.014),
        add_cyl("CryoCore", (0, 0.22, 0.048), 0.058, 0.32, m["cyan"], 22, (math.radians(90), 0, 0)),
        add_box("SideFinL", (-0.090, 0.32, 0.048), (0.032, 0.42, 0.086), m["gunmetal"], bevel=0.006),
        add_box("SideFinR", (0.090, 0.32, 0.048), (0.032, 0.42, 0.086), m["gunmetal"], bevel=0.006),
        add_cyl("Emitter", (0, 0.56, 0.048), 0.052, 0.13, m["cyan"], 22, (math.radians(90), 0, 0)),
        add_torus("EmitterRing", (0, 0.61, 0.048), 0.060, 0.012, m["steel"], (math.radians(90), 0, 0)),
    ] + add_cooling_rings("CryoRing", 0, 0.10, 0.34, 0.048, 0.066, 5, m["dark_metal"]) + add_scope_assembly("CryoOpt", 0, 0.12, 0.145, 0.16, 0.024, m["dark_metal"], m["cyan"], m["steel"])
    _export_weapon(out_dir, "plasma_cryo_cannon", objs, (0.0, 0.64, 0.048), anchors)

    # 19. katana_blade (Berserker Signature — seamless wrapped tsuka, ornate tsuba, flush glowing plasma edge & kissaki tip!)
    reset_scene(); m = mats()
    objs = [
        add_cyl("PommelCap", (0, -0.19, 0.0), 0.025, 0.028, m["brass"], 16, (math.radians(90), 0, 0)),
        add_cyl("TsukaGrip", (0, -0.06, 0.0), 0.020, 0.24, m["polymer"], 16, (math.radians(90), 0, 0)),
        add_cyl("TsubaGuard", (0, 0.065, 0.0), 0.060, 0.016, m["brass"], 20, (math.radians(90), 0, 0)),
        add_torus("TsubaRim", (0, 0.065, 0.0), 0.058, 0.008, m["dark_metal"], (math.radians(90), 0, 0)),
        add_box("Habaki", (0, 0.095, 0.0), (0.022, 0.050, 0.044), m["gold"], bevel=0.003),
        add_box("BladeSpine", (0, 0.46, 0.016), (0.011, 0.70, 0.020), m["dark_metal"], bevel=0.002),
        add_box("BladeBody", (0, 0.465, -0.002), (0.008, 0.71, 0.026), m["steel"], bevel=0.001),
        add_box("PlasmaEdge", (0, 0.47, -0.018), (0.005, 0.72, 0.010), m["red"], bevel=0.0),
        add_box("TipSpine", (0, 0.855, 0.010), (0.010, 0.10, 0.022), m["steel"], rot=(math.radians(-14), 0, 0), bevel=0.002),
        add_box("TipGlow", (0, 0.86, -0.006), (0.005, 0.10, 0.010), m["red"], rot=(math.radians(-14), 0, 0), bevel=0.0),
    ]
    # Diamond cord wrap bands along tsuka hilt
    for wi in range(5):
        wy = -0.145 + wi * 0.042
        objs.append(add_cyl(f"Wrap_{wi}", (0, wy, 0.0), 0.023, 0.016, m["fuel_red"], 12, (math.radians(90), 0, 0)))
    _export_weapon(out_dir, "katana_blade", objs, (0.0, 0.90, 0.0), anchors)

    # 20. fire_axe (Heavy Breaching Fire Axe — flush straight shaft, forged crimson axe head, rear pick & heated bevel!)
    reset_scene(); m = mats()
    objs = [
        add_cyl("AxeShaft", (0, 0.18, 0.0), 0.021, 0.82, m["wood"], 16, (math.radians(90), 0, 0)),
        add_cyl("PommelCap", (0, -0.23, 0.0), 0.026, 0.032, m["dark_metal"], 16, (math.radians(90), 0, 0)),
        add_cyl("GripWrap", (0, -0.10, 0.0), 0.025, 0.24, m["polymer"], 16, (math.radians(90), 0, 0)),
        add_cyl("CollarMetal", (0, 0.49, 0.0), 0.029, 0.10, m["dark_metal"], 16, (math.radians(90), 0, 0)),
        add_box("AxeSocket", (0, 0.56, 0.0), (0.052, 0.12, 0.080), m["fuel_red"], bevel=0.007),
        add_box("AxeBladeMain", (0, 0.57, -0.095), (0.024, 0.17, 0.16), m["fuel_red"], bevel=0.005),
        add_box("AxeEdge", (0, 0.575, -0.175), (0.010, 0.185, 0.036), m["steel"], bevel=0.002),
        add_box("HeatStrip", (0, 0.575, -0.155), (0.015, 0.16, 0.012), m["orange"], bevel=0.0),
        add_cone("RearPick", (0, 0.56, 0.115), 0.030, 0.006, 0.17, m["steel"], 8, (0, 0, 0)),
    ]
    _export_weapon(out_dir, "fire_axe", objs, (0.0, 0.66, -0.06), anchors)

    # 21. industrial_chainsaw (Furnace Heavy Ripper Chainsaw — engine housing, top handle, long bar + chain teeth!)
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.12, -0.04) + [
        add_box("EngineBlock", (0, 0.04, 0.035), (0.16, 0.28, 0.16), m["fuel_red"], bevel=0.014),
        add_box("VentCover", (0, 0.04, 0.035), (0.17, 0.18, 0.08), m["dark_metal"], bevel=0.006),
        add_cyl("ExhaustMuff", (-0.095, 0.08, 0.02), 0.032, 0.12, m["steel"], 14, (math.radians(90), 0, 0)),
        add_torus("TopHandle", (0, 0.08, 0.13), 0.095, 0.015, m["dark_metal"], (0, math.radians(90), 0)),
        add_box("SawBar", (0, 0.44, 0.028), (0.022, 0.62, 0.105), m["steel"], bevel=0.006),
        add_cyl("SawTipWheel", (0, 0.74, 0.028), 0.056, 0.024, m["brass"], 18, (0, math.radians(90), 0)),
        add_box("SawStripe", (0, 0.44, 0.028), (0.026, 0.46, 0.028), m["orange"], bevel=0.0),
    ]
    # Visible chain teeth along top & bottom of saw bar
    for ti in range(8):
        ty = 0.20 + ti * 0.072
        objs.append(add_box(f"ToothT_{ti}", (0, ty, 0.088), (0.026, 0.028, 0.024), m["dark_metal"], bevel=0.002))
        objs.append(add_box(f"ToothB_{ti}", (0, ty, -0.032), (0.026, 0.028, 0.024), m["dark_metal"], bevel=0.002))
    _export_weapon(out_dir, "industrial_chainsaw", objs, (0.0, 0.78, 0.028), anchors)

    # 22. tactical_carbine_pistol (Freelancer Signature — sleek hybrid burst pistol with underbarrel micro-rail & holo!)
    reset_scene(); m = mats()
    objs = _grip_assembly(m) + [
        add_box("Frame", (0, 0.10, 0.008), (0.048, 0.28, 0.036), m["olive"], bevel=0.006),
        add_box("Slide", (0, 0.11, 0.040), (0.052, 0.30, 0.048), m["gunmetal"], bevel=0.007),
        add_cyl("Barrel", (0, 0.29, 0.038), 0.015, 0.12, m["steel"], 16, (math.radians(90), 0, 0)),
        add_box("UnderMod", (0, 0.18, -0.018), (0.038, 0.13, 0.028), m["dark_metal"], bevel=0.004),
        add_box("GoldTrim", (0, 0.13, 0.068), (0.022, 0.18, 0.010), m["gold"], bevel=0.0),
    ] + _muzzle_brake("OmniMB", 0, 0.34, 0.038, 0.014, m) + add_scope_assembly("OmniDot", 0, 0.06, 0.095, 0.09, 0.018, m["dark_metal"], m["gold"], m["steel"])
    _export_weapon(out_dir, "tactical_carbine_pistol", objs, (0.0, 0.38, 0.038), anchors)

    # 23. rotary_minigun (6-Barrel Vulcan Rotary Minigun — massive belt drum, top chainsaw handle, 6 barrels + clamp rings!)
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.14, -0.04) + [
        add_cyl("MotorHousing", (0, 0.04, 0.035), 0.095, 0.30, m["dark_metal"], 20, (math.radians(90), 0, 0)),
        add_box("AmmoDrum", (0.11, 0.02, -0.075), (0.14, 0.22, 0.18), m["olive"], bevel=0.012),
        add_box("AmmoBelt", (0.06, 0.04, 0.00), (0.06, 0.14, 0.05), m["brass"], rot=(0, math.radians(28), 0), bevel=0.004),
        add_torus("CarryHandle", (0, 0.08, 0.155), 0.095, 0.015, m["steel"], (0, math.radians(90), 0)),
        add_cyl("ClampMid", (0, 0.44, 0.035), 0.082, 0.034, m["brass"], 20, (math.radians(90), 0, 0)),
        add_cyl("ClampTip", (0, 0.72, 0.035), 0.082, 0.036, m["dark_metal"], 20, (math.radians(90), 0, 0)),
    ]
    for bi in range(6):
        ang = bi * math.pi / 3.0
        objs.append(add_cyl(f"MiniBarrel_{bi}", (math.cos(ang) * 0.054, 0.48, 0.035 + math.sin(ang) * 0.054), 0.015, 0.62, m["steel"], 12, (math.radians(90), 0, 0)))
    _export_weapon(out_dir, "rotary_minigun", objs, (0.0, 0.80, 0.035), anchors)

    # 24. arc_tesla_rifle (Chain-Lightning Arc Rifle — glowing capacitor coils, twin copper emitter prongs!)
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.095, -0.07) + _rifle_stock(m, -0.24, 0.030) + [
        add_box("Chassis", (0, 0.14, 0.036), (0.078, 0.46, 0.098), m["white"], bevel=0.010),
        add_cyl("TeslaCore", (0, 0.34, 0.048), 0.040, 0.28, m["cyan"], 18, (math.radians(90), 0, 0)),
        add_cyl("ProngL", (-0.042, 0.56, 0.048), 0.014, 0.32, m["brass"], 14, (math.radians(90), 0, 0)),
        add_cyl("ProngR", (0.042, 0.56, 0.048), 0.014, 0.32, m["brass"], 14, (math.radians(90), 0, 0)),
        add_sphere("ArcNodeL", (-0.042, 0.72, 0.048), 0.022, m["cyan"], 2),
        add_sphere("ArcNodeR", (0.042, 0.72, 0.048), 0.022, m["cyan"], 2),
        add_box("BatteryMag", (0, 0.14, -0.095), (0.046, 0.082, 0.14), m["cyan"], bevel=0.005),
    ] + add_cooling_rings("TeslaCoil", 0, 0.24, 0.46, 0.048, 0.054, 5, m["brass"]) + add_scope_assembly("TeslaOpt", 0, 0.09, 0.132, 0.15, 0.024, m["dark_metal"], m["cyan"], m["steel"])
    _export_weapon(out_dir, "arc_tesla_rifle", objs, (0.0, 0.74, 0.048), anchors)

    # 25. rivet_wrench_gun (Fortress Engineer Signature — Industrial Yellow Pneumatic Rivet Gun + Underslung Wrench Jaw!)
    reset_scene(); m = mats()
    objs = _grip_assembly(m) + [
        add_box("RivetChassis", (0, 0.10, 0.032), (0.072, 0.30, 0.092), m["hazard_yellow"], bevel=0.010),
        add_box("UpperCap", (0, 0.08, 0.084), (0.056, 0.22, 0.026), m["dark_metal"], bevel=0.004),
        add_cyl("PneumaticCyl", (0, 0.28, 0.044), 0.024, 0.22, m["steel"], 18, (math.radians(90), 0, 0)),
        add_cyl("RepairCoil", (0, 0.28, 0.044), 0.031, 0.08, m["cyan"], 18, (math.radians(90), 0, 0)),
        add_box("WrenchJawL", (-0.028, 0.34, -0.022), (0.016, 0.13, 0.038), m["steel"], rot=(0, 0, math.radians(10)), bevel=0.003),
        add_box("WrenchJawR", (0.028, 0.34, -0.022), (0.016, 0.13, 0.038), m["steel"], rot=(0, 0, math.radians(-10)), bevel=0.003),
        add_box("NailStrip", (0, 0.12, -0.085), (0.028, 0.16, 0.095), m["brass"], rot=(math.radians(-22), 0, 0), bevel=0.004),
        add_cyl("PressureGauge", (0.044, 0.02, 0.052), 0.022, 0.018, m["white"], 16, (0, math.radians(90), 0)),
    ] + add_picatinny_rail("EngRail", 0, -0.02, 0.22, 0.098, 0.036, 6, m["dark_metal"])
    _export_weapon(out_dir, "rivet_wrench_gun", objs, (0.0, 0.41, 0.044), anchors)

    # 26. smart_pulse_lmg (Smart-Link Pulse LMG — Drum Box + Holographic Target-Link Visor + Heavy Vented Shroud!)
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.10, -0.07) + _rifle_stock(m, -0.25, 0.030) + [
        add_box("LMGReceiver", (0, 0.14, 0.044), (0.088, 0.50, 0.114), m["gunmetal"], bevel=0.010),
        add_box("LMGShroud", (0, 0.44, 0.048), (0.078, 0.32, 0.092), m["hazard_yellow"], bevel=0.008),
        add_cyl("LMGBarrel", (0, 0.66, 0.050), 0.020, 0.26, m["steel"], 18, (math.radians(90), 0, 0)),
        add_box("BoxDrum", (0, 0.15, -0.105), (0.14, 0.14, 0.17), m["olive"], bevel=0.010),
        add_box("SmartStripeL", (-0.046, 0.24, 0.062), (0.010, 0.30, 0.016), m["cyan"], bevel=0.0),
        add_box("SmartStripeR", (0.046, 0.24, 0.062), (0.010, 0.30, 0.016), m["cyan"], bevel=0.0),
        add_box("SmartVisor", (0, 0.12, 0.138), (0.072, 0.14, 0.052), m["dark_metal"], bevel=0.005),
        add_box("VisorGlass", (0, 0.19, 0.138), (0.054, 0.010, 0.034), m["cyan"], bevel=0.0),
    ] + add_cooling_rings("LmgCool", 0, 0.46, 0.62, 0.050, 0.032, 5, m["dark_metal"]) + _muzzle_brake("LmgMB", 0, 0.78, 0.050, 0.019, m)
    _export_weapon(out_dir, "smart_pulse_lmg", objs, (0.0, 0.82, 0.050), anchors)

    # 27. selfie_power_stick (Pedometer Strider Signature — Anachronistic Telescoping Selfie Stick + Neon Pink Ring Light + Smartphone!)
    reset_scene(); m = mats()
    objs = [
        add_cyl("FoamHandle", (0, -0.06, 0.0), 0.024, 0.22, m["neon_pink"], 16, (math.radians(90), 0, 0)),
        add_cyl("HandleTrim", (0, 0.05, 0.0), 0.027, 0.024, m["white"], 16, (math.radians(90), 0, 0)),
        add_cyl("TelescopeRod1", (0, 0.28, 0.0), 0.014, 0.44, m["steel"], 16, (math.radians(90), 0, 0)),
        add_cyl("TelescopeRod2", (0, 0.56, 0.0), 0.010, 0.30, m["steel"], 16, (math.radians(90), 0, 0)),
        add_box("PhoneClamp", (0, 0.71, 0.0), (0.044, 0.038, 0.060), m["polymer"], bevel=0.005),
        add_box("SmartPhone", (0, 0.72, 0.02), (0.145, 0.018, 0.082), m["dark_metal"], bevel=0.006),
        add_box("StepScreen", (0, 0.71, 0.02), (0.128, 0.010, 0.068), m["neon_lime"], bevel=0.0),
        add_torus("RingLightLED", (0, 0.735, 0.02), 0.135, 0.018, m["neon_pink"], (math.radians(90), 0, 0)),
        add_torus("RingLightFrame", (0, 0.725, 0.02), 0.140, 0.012, m["white"], (math.radians(90), 0, 0)),
    ]
    _export_weapon(out_dir, "selfie_power_stick", objs, (0.0, 0.77, 0.02), anchors)

    # 28. boombox_woofer (Anachronistic Retro 80s Plaza Dance Boombox Cannon — Twin Neon Subwoofers + Cassette Deck!)
    reset_scene(); m = mats()
    objs = _grip_assembly(m, 0, -0.06, -0.10) + [
        add_box("BoomBody", (0, 0.16, 0.04), (0.44, 0.24, 0.22), m["polymer"], bevel=0.018),
        add_box("BoomFace", (0, 0.28, 0.04), (0.42, 0.02, 0.20), m["steel"], bevel=0.006),
        # First-person rear panel details (neon EQ bars, tuning dial, retro vents & stripe!)
        add_box("RearPlate", (0, 0.038, 0.04), (0.40, 0.016, 0.18), m["dark_metal"], bevel=0.004),
        add_box("RearNeonL", (-0.11, 0.029, 0.075), (0.12, 0.010, 0.030), m["neon_pink"], bevel=0.0),
        add_box("RearNeonM", (0.0, 0.029, 0.075), (0.08, 0.010, 0.030), m["neon_lime"], bevel=0.0),
        add_box("RearNeonR", (0.11, 0.029, 0.075), (0.12, 0.010, 0.030), m["cyan"], bevel=0.0),
        add_box("RearStripe", (0, 0.029, 0.015), (0.36, 0.010, 0.022), m["gold"], bevel=0.0),
        add_cyl("RearDialL", (-0.13, 0.028, -0.025), 0.022, 0.020, m["steel"], 16, (math.radians(90), 0, 0)),
        add_cyl("RearDialR", (0.13, 0.028, -0.025), 0.022, 0.020, m["steel"], 16, (math.radians(90), 0, 0)),
        add_torus("WooferRingL", (-0.135, 0.295, 0.035), 0.072, 0.012, m["neon_pink"], (math.radians(90), 0, 0)),
        add_torus("WooferRingR", (0.135, 0.295, 0.035), 0.072, 0.012, m["cyan"], (math.radians(90), 0, 0)),
        add_cone("WooferConeL", (-0.135, 0.285, 0.035), 0.066, 0.018, 0.04, m["dark_metal"], 18, (math.radians(90), 0, 0)),
        add_cone("WooferConeR", (0.135, 0.285, 0.035), 0.066, 0.018, 0.04, m["dark_metal"], 18, (math.radians(90), 0, 0)),
        add_box("CassetteDeck", (0, 0.295, 0.015), (0.105, 0.014, 0.072), m["dark_metal"], bevel=0.004),
        add_box("EQBar", (0, 0.295, 0.095), (0.11, 0.012, 0.028), m["neon_lime"], bevel=0.0),
        add_box("HandlePostL", (-0.16, 0.16, 0.18), (0.024, 0.028, 0.08), m["steel"], bevel=0.003),
        add_box("HandlePostR", (0.16, 0.16, 0.18), (0.024, 0.028, 0.08), m["steel"], bevel=0.003),
        add_box("HandleBar", (0, 0.16, 0.22), (0.34, 0.030, 0.024), m["gold"], bevel=0.005),
        add_cyl("Antenna", (0.18, 0.09, 0.28), 0.005, 0.30, m["steel"], 10, (0, math.radians(-18), 0)),
    ]
    _export_weapon(out_dir, "boombox_woofer", objs, (0.0, 0.33, 0.04), anchors)

    # 29. High-detail Tactical Canister Grenade (for [G] throwables!)
    reset_scene(); m = mats()
    g_objs = [
        add_cyl("GrenBody", (0, 0, 0.0), 0.068, 0.18, m["dark_metal"], 20),
        add_cyl("GrenBandTop", (0, 0, 0.055), 0.074, 0.026, m["gunmetal"], 20),
        add_cyl("GrenBandBot", (0, 0, -0.055), 0.074, 0.026, m["gunmetal"], 20),
        add_cyl("GrenGlow", (0, 0, 0.0), 0.072, 0.038, m["cyan"], 20),
        add_cyl("GrenCap", (0, 0, 0.115), 0.036, 0.052, m["brass"], 16),
        add_box("GrenSpoon", (0.068, 0, 0.03), (0.018, 0.034, 0.165), m["steel"], rot=(0, math.radians(-10), 0), bevel=0.003),
        add_torus("GrenPinRing", (-0.048, 0, 0.125), 0.024, 0.005, m["steel"], (math.radians(90), 0, 0)),
    ]
    export_selected(out_dir, "tactical_grenade.glb", g_objs)

    anchors_path = os.path.join(out_dir, "weapon_anchors.json")
    with open(anchors_path, "w", encoding="utf-8") as f:
        json.dump(anchors, f, indent=2)
    print(f"WROTE_WEAPON_ANCHORS: {anchors_path} ({len(anchors)} weapons + tactical_grenade.glb)")


def main() -> None:
    out_dir = parse_output_dir(os.path.join("kf_arena", "assets", "generated", "weapons"))
    os.makedirs(out_dir, exist_ok=True)
    build_all(out_dir)


if __name__ == "__main__":
    main()
