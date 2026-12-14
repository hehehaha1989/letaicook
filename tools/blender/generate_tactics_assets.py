"""Headless Blender 4.4 generator for stylized low-poly urban tactical assets.

Generates 7 GLB files in the target output directory:
  - tile_floor.glb
  - tile_cover.glb
  - tile_wall.glb
  - unit_vanguard.glb
  - unit_striker.glb
  - unit_sniper.glb
  - unit_enemy.glb

Usage:
    blender --background --python tools/blender/generate_tactics_assets.py -- <output_dir>
"""

import os
import sys
import math
import bpy


def parse_output_dir() -> str:
    """Return output directory passed after `--`, defaulting to game/assets/generated."""
    if "--" in sys.argv:
        idx = sys.argv.index("--")
        if idx + 1 < len(sys.argv):
            return sys.argv[idx + 1]
    return os.path.join("game", "assets", "generated")


def reset_scene() -> None:
    """Clear the scene completely."""
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_material(name: str, color: tuple, metallic: float = 0.15, roughness: float = 0.65, emission: tuple | None = None) -> bpy.types.Material:
    """Create a simple Principled BSDF material."""
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf is not None:
        bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
        if emission is not None and "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = (emission[0], emission[1], emission[2], 1.0)
            bsdf.inputs["Emission Strength"].default_value = 1.6
    return mat


def add_bevel(obj: bpy.types.Object, width: float = 0.03, segments: int = 2) -> None:
    """Add a subtle bevel modifier for crisp low-poly highlights."""
    mod = obj.modifiers.new(name="Bevel", type="BEVEL")
    mod.width = width
    mod.segments = segments


def assign_mat(obj: bpy.types.Object, mat: bpy.types.Material) -> None:
    obj.data.materials.append(mat)


def export_selected(out_dir: str, filename: str, objs: list) -> None:
    """Select only `objs` and export them as a single GLB."""
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objs:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    out_path = os.path.join(out_dir, filename)
    bpy.ops.export_scene.gltf(
        filepath=out_path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
    )
    print(f"EXPORTED: {out_path}")


def build_tile_floor(out_dir: str) -> None:
    reset_scene()
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, 0.0, -0.07))
    slab = bpy.context.active_object
    slab.scale = (0.94, 0.94, 0.14)
    add_bevel(slab, width=0.02, segments=1)
    assign_mat(slab, make_material("ConcreteFloor", (0.20, 0.23, 0.27), metallic=0.05, roughness=0.82))
    export_selected(out_dir, "tile_floor.glb", [slab])


def build_tile_cover(out_dir: str) -> None:
    reset_scene()
    objs = []

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, 0.0, -0.07))
    slab = bpy.context.active_object
    slab.scale = (0.94, 0.94, 0.14)
    add_bevel(slab, width=0.02, segments=1)
    assign_mat(slab, make_material("ConcreteFloor", (0.20, 0.23, 0.27), metallic=0.05, roughness=0.82))
    objs.append(slab)

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, 0.0, 0.24))
    barrier = bpy.context.active_object
    barrier.scale = (0.76, 0.34, 0.48)
    add_bevel(barrier, width=0.03, segments=2)
    assign_mat(barrier, make_material("CoverSlate", (0.28, 0.34, 0.40), metallic=0.25, roughness=0.55))
    objs.append(barrier)

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, 0.0, 0.41))
    stripe = bpy.context.active_object
    stripe.scale = (0.78, 0.36, 0.07)
    assign_mat(stripe, make_material("AmberHazard", (0.92, 0.62, 0.14), metallic=0.1, roughness=0.4))
    objs.append(stripe)

    export_selected(out_dir, "tile_cover.glb", objs)


def build_tile_wall(out_dir: str) -> None:
    reset_scene()
    objs = []

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, 0.0, -0.07))
    slab = bpy.context.active_object
    slab.scale = (0.96, 0.96, 0.14)
    assign_mat(slab, make_material("ConcreteBase", (0.14, 0.16, 0.19), metallic=0.05, roughness=0.85))
    objs.append(slab)

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, 0.0, 0.68))
    pillar = bpy.context.active_object
    pillar.scale = (0.84, 0.84, 1.36)
    add_bevel(pillar, width=0.04, segments=2)
    assign_mat(pillar, make_material("WallCharcoal", (0.12, 0.13, 0.16), metallic=0.15, roughness=0.75))
    objs.append(pillar)

    export_selected(out_dir, "tile_wall.glb", objs)


def _add_figurine_base(accent_color: tuple, body_color: tuple) -> list:
    objs = []
    mat_base = make_material("FigurineBase", (0.10, 0.11, 0.14), metallic=0.5, roughness=0.35)
    mat_body = make_material("FigurineBody", body_color, metallic=0.25, roughness=0.45)
    mat_accent = make_material("FigurineAccent", accent_color, metallic=0.2, roughness=0.3, emission=accent_color)

    bpy.ops.mesh.primitive_cylinder_add(vertices=20, radius=0.32, depth=0.08, location=(0.0, 0.0, 0.04))
    pedestal = bpy.context.active_object
    assign_mat(pedestal, mat_base)
    objs.append(pedestal)

    bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=0.18, depth=0.52, location=(0.0, 0.0, 0.34))
    torso = bpy.context.active_object
    add_bevel(torso, width=0.02, segments=1)
    assign_mat(torso, mat_body)
    objs.append(torso)

    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=0.14, location=(0.0, 0.0, 0.72))
    head = bpy.context.active_object
    assign_mat(head, mat_body)
    objs.append(head)

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, -0.11, 0.72))
    visor = bpy.context.active_object
    visor.scale = (0.18, 0.08, 0.06)
    assign_mat(visor, mat_accent)
    objs.append(visor)

    return objs


def build_unit_vanguard(out_dir: str) -> None:
    reset_scene()
    objs = _add_figurine_base((0.22, 0.62, 1.0), (0.18, 0.30, 0.48))
    mat_shield = make_material("RiotShield", (0.20, 0.42, 0.72), metallic=0.55, roughness=0.32)

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.14, -0.22, 0.40))
    shield = bpy.context.active_object
    shield.scale = (0.38, 0.07, 0.56)
    add_bevel(shield, width=0.02, segments=1)
    assign_mat(shield, mat_shield)
    objs.append(shield)

    export_selected(out_dir, "unit_vanguard.glb", objs)


def build_unit_striker(out_dir: str) -> None:
    reset_scene()
    objs = _add_figurine_base((0.15, 0.92, 0.85), (0.16, 0.36, 0.40))
    mat_blade = make_material("EnergyBlade", (0.20, 0.95, 0.90), metallic=0.4, roughness=0.2, emission=(0.15, 0.90, 0.85))

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.24, -0.12, 0.48))
    blade = bpy.context.active_object
    blade.scale = (0.05, 0.52, 0.08)
    blade.rotation_euler = (math.radians(-22), 0.0, math.radians(-12))
    assign_mat(blade, mat_blade)
    objs.append(blade)

    export_selected(out_dir, "unit_striker.glb", objs)


def build_unit_sniper(out_dir: str) -> None:
    reset_scene()
    objs = _add_figurine_base((0.95, 0.78, 0.22), (0.20, 0.36, 0.28))
    mat_rifle = make_material("SniperRifle", (0.14, 0.16, 0.18), metallic=0.75, roughness=0.28)

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.18, -0.28, 0.48))
    rifle = bpy.context.active_object
    rifle.scale = (0.06, 0.72, 0.09)
    assign_mat(rifle, mat_rifle)
    objs.append(rifle)

    export_selected(out_dir, "unit_sniper.glb", objs)


def build_unit_enemy(out_dir: str) -> None:
    reset_scene()
    objs = _add_figurine_base((1.0, 0.24, 0.22), (0.36, 0.16, 0.18))
    mat_weapon = make_material("SyndicateWeapon", (0.18, 0.12, 0.14), metallic=0.65, roughness=0.35)

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.20, -0.20, 0.44))
    weapon = bpy.context.active_object
    weapon.scale = (0.08, 0.44, 0.11)
    assign_mat(weapon, mat_weapon)
    objs.append(weapon)

    export_selected(out_dir, "unit_enemy.glb", objs)


def main() -> None:
    out_dir = parse_output_dir()
    os.makedirs(out_dir, exist_ok=True)

    build_tile_floor(out_dir)
    build_tile_cover(out_dir)
    build_tile_wall(out_dir)
    build_unit_vanguard(out_dir)
    build_unit_striker(out_dir)
    build_unit_sniper(out_dir)
    build_unit_enemy(out_dir)
    print(f"ALL_ASSETS_EXPORTED: {out_dir}")


if __name__ == "__main__":
    main()
