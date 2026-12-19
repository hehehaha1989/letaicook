"""High-detail Blender 4.4.3 generator for 6 PS3-spec rogue-automaton combat mechs.

Orientation:
  Feet at Blender Z=0 (Godot Y=0), facing Blender +Y (Godot -Z).
  Every enemy features articulated limbs, hydraulic linkages, beveled multi-plate armor,
  dorsal power packs, and a crisp glowing head optic weakspot.
"""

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
    export_selected,
    make_material,
    parse_output_dir,
    reset_scene,
)


def mats() -> dict:
    return {
        "dark": make_material("ChassisDark", (0.14, 0.16, 0.21), metallic=0.72, roughness=0.36),
        "steel": make_material("ArmorSteel", (0.42, 0.47, 0.54), metallic=0.84, roughness=0.28),
        "chrome": make_material("PistonChrome", (0.76, 0.80, 0.86), metallic=0.94, roughness=0.18),
        "rust": make_material("IndustrialRust", (0.54, 0.25, 0.17), metallic=0.48, roughness=0.46),
        "slate": make_material("StealthSlate", (0.20, 0.18, 0.30), metallic=0.62, roughness=0.28),
        "hazard": make_material("HazardAmber", (0.94, 0.62, 0.12), metallic=0.22, roughness=0.38),
        "red_eye": make_material("RedEye", (0.98, 0.14, 0.14), metallic=0.1, roughness=0.18, emission=(0.98, 0.12, 0.12), emission_strength=2.0),
        "orange_core": make_material("OrangeCore", (0.98, 0.40, 0.08), metallic=0.1, roughness=0.22, emission=(0.95, 0.36, 0.06), emission_strength=1.7),
        "cyan_core": make_material("CyanCore", (0.14, 0.84, 0.98), metallic=0.1, roughness=0.22, emission=(0.12, 0.82, 0.98), emission_strength=1.8),
        "purple_eye": make_material("PurpleEye", (0.76, 0.22, 0.98), metallic=0.1, roughness=0.20, emission=(0.74, 0.18, 0.98), emission_strength=2.0),
        "gold_crown": make_material("GoldCrown", (0.96, 0.76, 0.20), metallic=0.82, roughness=0.24),
    }


def build_drone_swarmer(out_dir: str) -> None:
    """6-legged articulated arachnid scout drone with carapace plates & tri-lens sensor head."""
    reset_scene(); m = mats()
    objs = [
        add_sphere("ChassisCore", (0, -0.04, 0.50), 0.34, m["dark"], 3, (1.05, 1.28, 0.72)),
        add_box("CarapaceTop", (0, -0.06, 0.70), (0.50, 0.62, 0.14), m["rust"], bevel=0.04),
        add_box("CarapaceSpine", (0, -0.08, 0.78), (0.16, 0.48, 0.09), m["hazard"], bevel=0.02),
        add_cyl("PowerCell", (0, -0.36, 0.56), 0.11, 0.26, m["orange_core"], 14, (0, math.radians(90), 0)),
        # Head pod + lens bezel + tri-lens + mandibles
        add_box("HeadPod", (0, 0.36, 0.60), (0.34, 0.28, 0.25), m["steel"], bevel=0.04),
        add_torus("LensBezel", (0, 0.50, 0.61), 0.105, 0.022, m["dark"], (math.radians(90), 0, 0)),
        add_sphere("MainEye", (0, 0.50, 0.61), 0.095, m["red_eye"], 2),
        add_sphere("SubEyeL", (-0.11, 0.48, 0.66), 0.036, m["red_eye"], 1),
        add_sphere("SubEyeR", (0.11, 0.48, 0.66), 0.036, m["red_eye"], 1),
        add_cone("MandibleL", (-0.13, 0.54, 0.49), 0.045, 0.008, 0.20, m["chrome"], 10, (math.radians(-78), 0, math.radians(-16))),
        add_cone("MandibleR", (0.13, 0.54, 0.49), 0.045, 0.008, 0.20, m["chrome"], 10, (math.radians(-78), 0, math.radians(16))),
    ]
    # 6 articulated multi-segment arachnid legs with knee servos
    for side in (-1.0, 1.0):
        for idx, (hy, fy) in enumerate([(-0.28, -0.44), (0.0, 0.02), (0.24, 0.38)]):
            hip = (side * 0.28, hy, 0.48)
            knee = (side * 0.58, (hy + fy) * 0.5, 0.62)
            foot = (side * 0.68, fy, 0.04)
            objs.append(add_sphere(f"Knee_{side}_{idx}", knee, 0.055, m["hazard"], 1))
            objs.extend(add_piston(f"Femur_{side}_{idx}", hip, knee, 0.042, m["steel"], m["chrome"]))
            objs.extend(add_piston(f"Tibia_{side}_{idx}", knee, foot, 0.036, m["dark"], m["steel"]))
    export_selected(out_dir, "enemy_drone_swarmer.glb", objs)


def build_riot_walker(out_dir: str) -> None:
    """Articulated industrial security mech with hydraulic legs, composite chest, shield & stun baton."""
    reset_scene(); m = mats()
    objs = [
        add_box("FootL", (-0.22, 0.07, 0.08), (0.23, 0.38, 0.16), m["dark"], bevel=0.025),
        add_box("FootR", (0.22, 0.07, 0.08), (0.23, 0.38, 0.16), m["dark"], bevel=0.025),
        add_box("ShinArmorL", (-0.22, 0.06, 0.34), (0.20, 0.22, 0.38), m["steel"], bevel=0.03),
        add_box("ShinArmorR", (0.22, 0.06, 0.34), (0.20, 0.22, 0.38), m["steel"], bevel=0.03),
        add_sphere("KneeL", (-0.22, 0.07, 0.56), 0.11, m["hazard"], 2),
        add_sphere("KneeR", (0.22, 0.07, 0.56), 0.11, m["hazard"], 2),
        add_box("ThighL", (-0.22, 0.0, 0.74), (0.22, 0.26, 0.34), m["dark"], bevel=0.03),
        add_box("ThighR", (0.22, 0.0, 0.74), (0.22, 0.26, 0.34), m["dark"], bevel=0.03),
        add_box("Pelvis", (0.0, 0.0, 0.90), (0.60, 0.36, 0.20), m["dark"], bevel=0.04),
        add_box("WaistPiston", (0.0, 0.0, 1.03), (0.34, 0.28, 0.14), m["chrome"], bevel=0.02),
        add_box("Torso", (0, 0, 1.28), (0.66, 0.44, 0.56), m["steel"], bevel=0.06),
        add_box("ChestPlate", (0, 0.23, 1.32), (0.52, 0.14, 0.38), m["hazard"], rot=(math.radians(-10), 0, 0), bevel=0.03),
        add_box("ChestVent", (0, 0.30, 1.28), (0.30, 0.05, 0.12), m["dark"], bevel=0.01),
        add_box("Backpack", (0, -0.27, 1.32), (0.46, 0.20, 0.48), m["dark"], bevel=0.04),
        add_cyl("BattCellL", (-0.12, -0.36, 1.34), 0.055, 0.32, m["orange_core"], 14),
        add_cyl("BattCellR", (0.12, -0.36, 1.34), 0.055, 0.32, m["orange_core"], 14),
        add_box("PauldronL", (-0.47, 0.0, 1.46), (0.28, 0.38, 0.26), m["rust"], rot=(0, math.radians(-20), 0), bevel=0.04),
        add_box("PauldronR", (0.47, 0.0, 1.46), (0.28, 0.38, 0.26), m["rust"], rot=(0, math.radians(20), 0), bevel=0.04),
        add_sphere("ElbowL", (-0.49, 0.06, 1.12), 0.09, m["steel"], 2),
        add_sphere("ElbowR", (0.49, 0.10, 1.12), 0.09, m["steel"], 2),
        add_box("RiotShieldL", (-0.56, 0.28, 1.08), (0.10, 0.46, 0.68), m["steel"], bevel=0.025),
        add_box("ShieldSlit", (-0.56, 0.34, 1.26), (0.12, 0.30, 0.09), m["cyan_core"], bevel=0.01),
        add_cyl("BatonHandle", (0.49, 0.28, 0.96), 0.045, 0.22, m["dark"], 14, (math.radians(90), 0, 0)),
        add_cyl("BatonRod", (0.49, 0.54, 0.96), 0.036, 0.42, m["orange_core"], 14, (math.radians(90), 0, 0)),
        # Angular Tactical Helmet
        add_cyl("Neck", (0, 0.0, 1.58), 0.11, 0.14, m["chrome"], 14),
        add_box("Head", (0, 0.02, 1.75), (0.35, 0.38, 0.32), m["dark"], bevel=0.06),
        add_box("HelmCrest", (0, 0.0, 1.93), (0.12, 0.34, 0.08), m["hazard"], bevel=0.02),
        add_box("VisorRecess", (0, 0.21, 1.76), (0.30, 0.05, 0.11), m["red_eye"], bevel=0.01),
    ] + add_piston("LegHydL", (-0.22, -0.10, 0.20), (-0.22, -0.08, 0.56), 0.045, m["dark"], m["chrome"]) + add_piston("LegHydR", (0.22, -0.10, 0.20), (0.22, -0.08, 0.56), 0.045, m["dark"], m["chrome"]) + add_piston("ArmL", (-0.48, 0.0, 1.40), (-0.49, 0.14, 1.00), 0.065, m["dark"], m["chrome"]) + add_piston("ArmR", (0.48, 0.0, 1.40), (0.49, 0.18, 0.98), 0.065, m["dark"], m["chrome"])
    export_selected(out_dir, "enemy_riot_walker.glb", objs)


def build_plasma_spitter(out_dir: str) -> None:
    """Reverse-joint artillery walker with dorsal capacitor coils & heavy finned plasma cannon."""
    reset_scene(); m = mats()
    objs = [
        add_box("FootL", (-0.20, 0.08, 0.06), (0.18, 0.34, 0.12), m["dark"], bevel=0.02),
        add_box("FootR", (0.20, 0.08, 0.06), (0.18, 0.34, 0.12), m["dark"], bevel=0.02),
        add_sphere("KneeL", (-0.20, -0.12, 0.52), 0.085, m["cyan_core"], 2),
        add_sphere("KneeR", (0.20, -0.12, 0.52), 0.085, m["cyan_core"], 2),
        add_box("Pelvis", (0, 0, 0.92), (0.46, 0.34, 0.18), m["dark"], bevel=0.03),
        add_box("Torso", (0, 0, 1.28), (0.52, 0.40, 0.62), m["steel"], bevel=0.06),
        add_box("ChestShield", (0, 0.22, 1.30), (0.38, 0.10, 0.42), m["dark"], bevel=0.03),
        add_cyl("CoilBack1", (-0.14, -0.26, 1.38), 0.085, 0.44, m["cyan_core"], 16),
        add_cyl("CoilBack2", (0.14, -0.26, 1.38), 0.085, 0.44, m["cyan_core"], 16),
        add_box("CoilRack", (0, -0.24, 1.38), (0.44, 0.14, 0.16), m["dark"], bevel=0.02),
        # Articulated heavy plasma rail cannon right arm
        add_box("CannonMount", (0.36, 0.08, 1.32), (0.22, 0.32, 0.24), m["dark"], bevel=0.03),
        add_cyl("CannonCore", (0.38, 0.42, 1.32), 0.095, 0.72, m["steel"], 18, (math.radians(90), 0, 0)),
        add_sphere("PlasmaMuzzle", (0.38, 0.79, 1.32), 0.092, m["cyan_core"], 2),
        # Sensor dome head
        add_sphere("HeadDome", (0, 0.02, 1.76), 0.23, m["dark"], 3),
        add_torus("OpticBezel", (0, 0.22, 1.77), 0.11, 0.022, m["steel"], (math.radians(90), 0, 0)),
        add_sphere("OpticLens", (0, 0.23, 1.77), 0.095, m["cyan_core"], 2),
        add_cyl("Antenna", (-0.18, -0.06, 1.98), 0.018, 0.34, m["chrome"], 10),
    ] + add_piston("DigShinL", (-0.20, 0.06, 0.08), (-0.20, -0.12, 0.52), 0.052, m["steel"], m["chrome"]) + add_piston("DigShinR", (0.20, 0.06, 0.08), (0.20, -0.12, 0.52), 0.052, m["steel"], m["chrome"]) + add_piston("DigThighL", (-0.20, -0.12, 0.52), (-0.18, 0.0, 0.92), 0.058, m["dark"], m["chrome"]) + add_piston("DigThighR", (0.20, -0.12, 0.52), (0.18, 0.0, 0.92), 0.058, m["dark"], m["chrome"]) + add_cooling_rings("SpitFin", 0.38, 0.26, 0.68, 1.32, 0.125, 6, m["dark"])
    export_selected(out_dir, "enemy_plasma_spitter.glb", objs)


def build_cloak_stalker(out_dir: str) -> None:
    """Razor-sleek stealth cyber-assassin with faceted armor, dorsal wings & twin plasma blades."""
    reset_scene(); m = mats()
    objs = [
        add_cone("LegL", (-0.15, 0, 0.44), 0.11, 0.05, 0.88, m["slate"], 12),
        add_cone("LegR", (0.15, 0, 0.44), 0.11, 0.05, 0.88, m["slate"], 12),
        add_sphere("KneeL", (-0.15, 0.05, 0.48), 0.07, m["purple_eye"], 2),
        add_sphere("KneeR", (0.15, 0.05, 0.48), 0.07, m["purple_eye"], 2),
        add_cone("Torso", (0, 0, 1.24), 0.16, 0.34, 0.72, m["slate"], 10),
        add_box("ChestV", (0, 0.22, 1.32), (0.34, 0.10, 0.34), m["dark"], rot=(math.radians(-12), 0, 0), bevel=0.03),
        # Dorsal stealth fins
        add_box("WingL", (-0.26, -0.22, 1.48), (0.06, 0.26, 0.56), m["slate"], rot=(math.radians(-22), math.radians(-24), 0), bevel=0.015),
        add_box("WingR", (0.26, -0.22, 1.48), (0.06, 0.26, 0.56), m["slate"], rot=(math.radians(-22), math.radians(24), 0), bevel=0.015),
        add_box("PauldronL", (-0.36, 0.0, 1.48), (0.20, 0.28, 0.16), m["slate"], rot=(0, math.radians(-28), 0), bevel=0.03),
        add_box("PauldronR", (0.36, 0.0, 1.48), (0.20, 0.28, 0.16), m["slate"], rot=(0, math.radians(28), 0), bevel=0.03),
        # Twin glowing plasma forearm blades
        add_box("BladeL", (-0.38, 0.30, 1.06), (0.045, 0.68, 0.11), m["purple_eye"], rot=(math.radians(-16), 0, 0), bevel=0.01),
        add_box("BladeR", (0.38, 0.30, 1.06), (0.045, 0.68, 0.11), m["purple_eye"], rot=(math.radians(-16), 0, 0), bevel=0.01),
        # Predatory angular stealth helm
        add_cone("Head", (0, 0.04, 1.76), 0.20, 0.06, 0.40, m["slate"], 10),
        add_box("VisorL", (-0.08, 0.20, 1.73), (0.11, 0.05, 0.06), m["purple_eye"], rot=(0, math.radians(15), 0), bevel=0.01),
        add_box("VisorR", (0.08, 0.20, 1.73), (0.11, 0.05, 0.06), m["purple_eye"], rot=(0, math.radians(-15), 0), bevel=0.01),
    ] + add_piston("StArmL", (-0.36, 0.0, 1.42), (-0.38, 0.12, 1.06), 0.045, m["dark"], m["chrome"]) + add_piston("StArmR", (0.36, 0.0, 1.42), (0.38, 0.12, 1.06), 0.045, m["dark"], m["chrome"])
    export_selected(out_dir, "enemy_cloak_stalker.glb", objs)


def build_furnace_charger(out_dir: str) -> None:
    """Hulking smelter-juggernaut with caged molten ribcage, twin smokestacks & circular grinder saws."""
    reset_scene(); m = mats()
    objs = [
        add_box("FootL", (-0.33, 0.09, 0.10), (0.36, 0.50, 0.20), m["dark"], bevel=0.03),
        add_box("FootR", (0.33, 0.09, 0.10), (0.36, 0.50, 0.20), m["dark"], bevel=0.03),
        add_box("LegL", (-0.33, 0, 0.56), (0.28, 0.34, 0.74), m["steel"], bevel=0.04),
        add_box("LegR", (0.33, 0, 0.56), (0.28, 0.34, 0.74), m["steel"], bevel=0.04),
        add_box("KneeGuardL", (-0.33, 0.20, 0.62), (0.28, 0.12, 0.24), m["hazard"], bevel=0.03),
        add_box("KneeGuardR", (0.33, 0.20, 0.62), (0.28, 0.12, 0.24), m["hazard"], bevel=0.03),
        add_box("Pelvis", (0, 0, 0.98), (0.88, 0.58, 0.24), m["dark"], bevel=0.04),
        add_box("Hull", (0, 0, 1.50), (1.06, 0.74, 0.94), m["rust"], bevel=0.07),
        add_box("FurnaceCore", (0, 0.37, 1.48), (0.50, 0.08, 0.50), m["orange_core"], bevel=0.01),
        add_box("GrateBar1", (0, 0.42, 1.60), (0.58, 0.05, 0.06), m["dark"], bevel=0.01),
        add_box("GrateBar2", (0, 0.42, 1.48), (0.58, 0.05, 0.06), m["dark"], bevel=0.01),
        add_box("GrateBar3", (0, 0.42, 1.36), (0.58, 0.05, 0.06), m["dark"], bevel=0.01),
        add_cyl("ExhaustL", (-0.36, -0.38, 2.02), 0.11, 0.64, m["dark"], 16),
        add_cyl("ExhaustR", (0.36, -0.38, 2.02), 0.11, 0.64, m["dark"], 16),
        add_torus("ExRimL", (-0.36, -0.38, 2.34), 0.11, 0.024, m["orange_core"]),
        add_torus("ExRimR", (0.36, -0.38, 2.34), 0.11, 0.024, m["orange_core"]),
        add_box("ShoulderL", (-0.70, 0, 1.80), (0.40, 0.52, 0.44), m["hazard"], rot=(0, math.radians(-18), 0), bevel=0.05),
        add_box("ShoulderR", (0.70, 0, 1.80), (0.40, 0.52, 0.44), m["hazard"], rot=(0, math.radians(18), 0), bevel=0.05),
        add_box("SawArmL", (-0.72, 0.32, 1.24), (0.24, 0.66, 0.26), m["dark"], bevel=0.03),
        add_box("SawArmR", (0.72, 0.32, 1.24), (0.24, 0.66, 0.26), m["dark"], bevel=0.03),
        add_cyl("SawDiscL", (-0.72, 0.68, 1.24), 0.27, 0.045, m["chrome"], 20, (0, math.radians(90), 0)),
        add_cyl("SawDiscR", (0.72, 0.68, 1.24), 0.27, 0.045, m["chrome"], 20, (0, math.radians(90), 0)),
        add_cyl("SawHubL", (-0.72, 0.68, 1.24), 0.09, 0.09, m["hazard"], 14, (0, math.radians(90), 0)),
        add_cyl("SawHubR", (0.72, 0.68, 1.24), 0.09, 0.09, m["hazard"], 14, (0, math.radians(90), 0)),
        add_box("Head", (0, 0.10, 2.10), (0.48, 0.46, 0.40), m["dark"], bevel=0.05),
        add_box("Visor", (0, 0.34, 2.12), (0.36, 0.06, 0.10), m["orange_core"], bevel=0.01),
    ] + add_piston("ChgHydL", (-0.64, -0.05, 1.72), (-0.72, 0.14, 1.28), 0.075, m["steel"], m["chrome"]) + add_piston("ChgHydR", (0.64, -0.05, 1.72), (0.72, 0.14, 1.28), 0.075, m["steel"], m["chrome"])
    export_selected(out_dir, "enemy_furnace_charger.glb", objs)


def build_colossus_boss(out_dir: str) -> None:
    """Towering 3.0m Dreadnought Boss with twin missile pods, quad rotary cannon, crusher claw & golden crown."""
    reset_scene(); m = mats()
    objs = [
        add_box("FootL", (-0.46, 0.12, 0.12), (0.48, 0.66, 0.24), m["dark"], bevel=0.04),
        add_box("FootR", (0.46, 0.12, 0.12), (0.48, 0.66, 0.24), m["dark"], bevel=0.04),
        add_box("ShinL", (-0.46, 0.0, 0.56), (0.36, 0.44, 0.72), m["steel"], bevel=0.04),
        add_box("ShinR", (0.46, 0.0, 0.56), (0.36, 0.44, 0.72), m["steel"], bevel=0.04),
        add_box("KneePlateL", (-0.46, 0.26, 0.88), (0.40, 0.14, 0.30), m["gold_crown"], bevel=0.03),
        add_box("KneePlateR", (0.46, 0.26, 0.88), (0.40, 0.14, 0.30), m["gold_crown"], bevel=0.03),
        add_box("ThighL", (-0.44, 0.0, 1.08), (0.40, 0.46, 0.42), m["dark"], bevel=0.04),
        add_box("ThighR", (0.44, 0.0, 1.08), (0.40, 0.46, 0.42), m["dark"], bevel=0.04),
        add_box("Pelvis", (0.0, 0.0, 1.28), (1.14, 0.74, 0.26), m["dark"], bevel=0.04),
        add_box("Hull", (0, 0, 1.94), (1.46, 0.96, 1.20), m["dark"], bevel=0.07),
        add_box("ArmorChest", (0, 0.49, 1.96), (1.08, 0.20, 0.88), m["steel"], bevel=0.05),
        add_torus("CoreHousing", (0, 0.60, 1.96), 0.30, 0.06, m["gold_crown"], (math.radians(90), 0, 0)),
        add_sphere("BossCore", (0, 0.58, 1.96), 0.26, m["red_eye"], 3),
        # Twin 4-tube shoulder missile salvo pods
        add_box("PodL", (-1.00, 0.08, 2.54), (0.54, 0.78, 0.52), m["rust"], bevel=0.04),
        add_box("PodR", (1.00, 0.08, 2.54), (0.54, 0.78, 0.52), m["rust"], bevel=0.04),
        add_box("PodTrimL", (-1.00, 0.08, 2.84), (0.56, 0.80, 0.08), m["gold_crown"], bevel=0.02),
        add_box("PodTrimR", (1.00, 0.08, 2.84), (0.56, 0.80, 0.08), m["gold_crown"], bevel=0.02),
        # Left Hydraulic Crusher Claw + Right Quad-Barrel Rotary Autocannon
        add_box("ArmL", (-0.96, 0.22, 1.54), (0.36, 0.86, 0.38), m["steel"], bevel=0.04),
        add_box("ClawL1", (-0.96, 0.78, 1.66), (0.28, 0.34, 0.09), m["gold_crown"], bevel=0.02),
        add_box("ClawL2", (-0.96, 0.78, 1.42), (0.28, 0.34, 0.09), m["gold_crown"], bevel=0.02),
        add_box("CannonHousing", (0.96, 0.12, 1.54), (0.42, 0.52, 0.44), m["dark"], bevel=0.04),
        # Crowned Command Head (distinct gold headshot weakspot!)
        add_box("Head", (0, 0.08, 2.74), (0.66, 0.60, 0.54), m["gold_crown"], bevel=0.05),
        add_box("CrownSpikeL", (-0.25, 0.08, 3.12), (0.12, 0.18, 0.26), m["gold_crown"], bevel=0.02),
        add_box("CrownSpikeC", (0.0, 0.12, 3.18), (0.14, 0.22, 0.34), m["gold_crown"], bevel=0.02),
        add_box("CrownSpikeR", (0.25, 0.08, 3.12), (0.12, 0.18, 0.26), m["gold_crown"], bevel=0.02),
        add_box("HeadVisor", (0, 0.40, 2.74), (0.50, 0.06, 0.18), m["red_eye"], bevel=0.01),
    ]
    # 4 missile warheads per shoulder pod
    for side in (-1.0, 1.0):
        for ox in (-0.13, 0.13):
            for oz in (-0.11, 0.11):
                objs.append(add_cone(f"Missile_{side}_{ox}_{oz}", (side * 1.00 + ox, 0.50, 2.54 + oz), 0.072, 0.015, 0.16, m["orange_core"], 12, (math.radians(-90), 0, 0)))
    # Quad rotary autocannon barrels + clamp ring
    for bi in range(4):
        ang = bi * math.pi * 0.5 + math.pi * 0.25
        objs.append(add_cyl(f"RotaryB_{bi}", (0.96 + math.cos(ang) * 0.11, 0.68, 1.54 + math.sin(ang) * 0.11), 0.052, 1.15, m["chrome"], 14, (math.radians(90), 0, 0)))
    objs.append(add_cyl("RotaryClamp", (0.96, 1.02, 1.54), 0.185, 0.09, m["gold_crown"], 18, (math.radians(90), 0, 0)))
    export_selected(out_dir, "enemy_colossus_boss.glb", objs)


def main() -> None:
    out_dir = parse_output_dir(os.path.join("kf_arena", "assets", "generated", "enemies"))
    os.makedirs(out_dir, exist_ok=True)
    build_drone_swarmer(out_dir)
    build_riot_walker(out_dir)
    build_plasma_spitter(out_dir)
    build_cloak_stalker(out_dir)
    build_furnace_charger(out_dir)
    build_colossus_boss(out_dir)
    print(f"ALL_ENEMIES_EXPORTED: {out_dir}")


if __name__ == "__main__":
    main()
