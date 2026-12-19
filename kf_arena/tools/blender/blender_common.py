"""Shared Blender 4.4.3 hard-surface modeling utilities for Aether Foundry (kf_arena).

Coordinate convention:
  Blender (right-handed Z-up): +X East, +Y North (forward), +Z Up
  Godot glTF (right-handed Y-up): +X East, +Y Up, -Z North (forward)
  Mapping: (bx, by, bz) -> (bx, bz, -by)
"""

import math
import os
import bpy


def reset_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def blender_to_godot_pos(bx: float, by: float, bz: float) -> list[float]:
    return [round(float(bx), 4), round(float(bz), 4), round(float(-by), 4)]


def blender_to_godot_size(sx: float, sy: float, sz: float) -> list[float]:
    return [round(float(sx), 4), round(float(sz), 4), round(float(sy), 4)]


def make_material(
    name: str,
    color: tuple[float, float, float],
    metallic: float = 0.2,
    roughness: float = 0.55,
    emission: tuple[float, float, float] | None = None,
    emission_strength: float = 1.6,
) -> bpy.types.Material:
    existing = bpy.data.materials.get(name)
    if existing is not None:
        return existing
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf is not None:
        bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
        if emission is not None and "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = (
                emission[0],
                emission[1],
                emission[2],
                1.0,
            )
            bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


def _finish_obj(
    obj: bpy.types.Object,
    name: str,
    mat: bpy.types.Material,
    rot: tuple[float, float, float] = (0.0, 0.0, 0.0),
    bevel: float = 0.0,
    bevel_segments: int = 2,
    smooth: bool = False,
) -> bpy.types.Object:
    obj.name = name
    obj.rotation_euler = rot
    if bevel > 0.0:
        mod = obj.modifiers.new(name="Bevel", type="BEVEL")
        mod.width = bevel
        mod.segments = bevel_segments
        mod.limit_method = "ANGLE"
    if smooth:
        for poly in obj.data.polygons:
            poly.use_smooth = True
    obj.data.materials.append(mat)
    return obj


def add_box(
    name: str,
    loc: tuple[float, float, float],
    scale: tuple[float, float, float],
    mat: bpy.types.Material,
    rot: tuple[float, float, float] = (0.0, 0.0, 0.0),
    bevel: float = 0.012,
    bevel_segments: int = 2,
) -> bpy.types.Object:
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
    obj = bpy.context.active_object
    obj.scale = scale
    return _finish_obj(obj, name, mat, rot, bevel, bevel_segments, smooth=False)


def add_cyl(
    name: str,
    loc: tuple[float, float, float],
    radius: float,
    depth: float,
    mat: bpy.types.Material,
    vertices: int = 20,
    rot: tuple[float, float, float] = (0.0, 0.0, 0.0),
    bevel: float = 0.0,
    smooth: bool = True,
) -> bpy.types.Object:
    bpy.ops.mesh.primitive_cylinder_add(
        vertices=vertices, radius=radius, depth=depth, location=loc
    )
    obj = bpy.context.active_object
    return _finish_obj(obj, name, mat, rot, bevel, 1, smooth=smooth)


def add_cone(
    name: str,
    loc: tuple[float, float, float],
    radius1: float,
    radius2: float,
    depth: float,
    mat: bpy.types.Material,
    vertices: int = 20,
    rot: tuple[float, float, float] = (0.0, 0.0, 0.0),
    smooth: bool = True,
) -> bpy.types.Object:
    bpy.ops.mesh.primitive_cone_add(
        vertices=vertices,
        radius1=radius1,
        radius2=radius2,
        depth=depth,
        location=loc,
    )
    obj = bpy.context.active_object
    return _finish_obj(obj, name, mat, rot, 0.0, 1, smooth=smooth)


def add_sphere(
    name: str,
    loc: tuple[float, float, float],
    radius: float,
    mat: bpy.types.Material,
    subdivisions: int = 2,
    scale: tuple[float, float, float] = (1.0, 1.0, 1.0),
    smooth: bool = True,
) -> bpy.types.Object:
    bpy.ops.mesh.primitive_ico_sphere_add(
        subdivisions=subdivisions, radius=radius, location=loc
    )
    obj = bpy.context.active_object
    obj.scale = scale
    return _finish_obj(obj, name, mat, smooth=smooth)


def add_torus(
    name: str,
    loc: tuple[float, float, float],
    major_radius: float,
    minor_radius: float,
    mat: bpy.types.Material,
    rot: tuple[float, float, float] = (0.0, 0.0, 0.0),
    major_seg: int = 24,
    minor_seg: int = 10,
) -> bpy.types.Object:
    bpy.ops.mesh.primitive_torus_add(
        location=loc,
        rotation=rot,
        major_radius=major_radius,
        minor_radius=minor_radius,
        major_segments=major_seg,
        minor_segments=minor_seg,
    )
    obj = bpy.context.active_object
    return _finish_obj(obj, name, mat, rot, 0.0, 1, smooth=True)


def add_picatinny_rail(
    prefix: str,
    x: float,
    y_start: float,
    y_end: float,
    z: float,
    width: float,
    teeth: int,
    mat: bpy.types.Material,
) -> list[bpy.types.Object]:
    """Generate a machined ribbed Picatinny tactical rail with raised teeth."""
    objs = []
    length = abs(y_end - y_start)
    yc = (y_start + y_end) * 0.5
    objs.append(add_box(f"{prefix}_Base", (x, yc, z), (width, length, 0.011), mat, bevel=0.002))
    if teeth > 0 and length > 0.04:
        step = length / float(teeth)
        for i in range(teeth):
            ty = min(y_start, y_end) + step * (i + 0.5)
            objs.append(add_box(f"{prefix}_T{i}", (x, ty, z + 0.007), (width * 1.06, step * 0.55, 0.006), mat, bevel=0.001))
    return objs


def add_cooling_rings(
    prefix: str,
    x: float,
    y_start: float,
    y_end: float,
    z: float,
    radius: float,
    count: int,
    mat: bpy.types.Material,
) -> list[bpy.types.Object]:
    """Generate machined barrel cooling fins / collar rings along +Y."""
    objs = []
    step = (y_end - y_start) / float(max(1, count - 1)) if count > 1 else 0.0
    for i in range(count):
        ry = y_start + step * i
        objs.append(add_cyl(f"{prefix}_Ring{i}", (x, ry, z), radius, 0.012, mat, 18, (math.radians(90), 0, 0)))
    return objs


def add_scope_assembly(
    prefix: str,
    x: float,
    y: float,
    z: float,
    length: float,
    radius: float,
    body_mat: bpy.types.Material,
    lens_mat: bpy.types.Material,
    mount_mat: bpy.types.Material,
) -> list[bpy.types.Object]:
    """Detailed tactical optic with mount rings, objective bell, turrets & glowing lens."""
    objs = [
        add_cyl(f"{prefix}_Tube", (x, y, z), radius, length, body_mat, 20, (math.radians(90), 0, 0)),
        add_cone(f"{prefix}_BellF", (x, y + length * 0.45, z), radius * 1.38, radius, length * 0.25, body_mat, 20, (math.radians(90), 0, 0)),
        add_cyl(f"{prefix}_EyeR", (x, y - length * 0.48, z), radius * 1.18, length * 0.16, body_mat, 20, (math.radians(90), 0, 0)),
        add_cyl(f"{prefix}_LensF", (x, y + length * 0.57, z), radius * 1.18, 0.008, lens_mat, 18, (math.radians(90), 0, 0)),
        add_cyl(f"{prefix}_TurretTop", (x, y, z + radius * 1.15), radius * 0.42, radius * 0.75, mount_mat, 12),
        add_cyl(f"{prefix}_TurretSide", (x + radius * 1.15, y, z), radius * 0.36, radius * 0.65, mount_mat, 12, (0, math.radians(90), 0)),
        add_box(f"{prefix}_Mount1", (x, y - length * 0.22, z - radius * 1.15), (radius * 1.5, 0.026, radius * 1.2), mount_mat, bevel=0.003),
        add_box(f"{prefix}_Mount2", (x, y + length * 0.22, z - radius * 1.15), (radius * 1.5, 0.026, radius * 1.2), mount_mat, bevel=0.003),
    ]
    return objs


def add_piston(
    prefix: str,
    p1: tuple[float, float, float],
    p2: tuple[float, float, float],
    r_outer: float,
    outer_mat: bpy.types.Material,
    rod_mat: bpy.types.Material,
) -> list[bpy.types.Object]:
    """Hydraulic cylinder linking p1 to p2."""
    dx, dy, dz = p2[0] - p1[0], p2[1] - p1[1], p2[2] - p1[2]
    dist = math.sqrt(dx * dx + dy * dy + dz * dz)
    if dist < 0.005:
        return []
    mid = ((p1[0] + p2[0]) * 0.5, (p1[1] + p2[1]) * 0.5, (p1[2] + p2[2]) * 0.5)
    pitch = math.acos(max(-1.0, min(1.0, dz / dist)))
    yaw = math.atan2(dy, dx) + math.pi * 0.5
    rot = (pitch, 0.0, yaw)
    sleeve_c = (p1[0] + dx * 0.35, p1[1] + dy * 0.35, p1[2] + dz * 0.35)
    return [
        add_cyl(f"{prefix}_Rod", mid, r_outer * 0.55, dist, rod_mat, 12, rot),
        add_cyl(f"{prefix}_Sleeve", sleeve_c, r_outer, dist * 0.56, outer_mat, 14, rot),
    ]


def export_selected(out_dir: str, filename: str, objs: list[bpy.types.Object]) -> None:
    os.makedirs(out_dir, exist_ok=True)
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
        export_yup=True,
    )
    print(f"EXPORTED: {out_path} ({len(objs)} meshes)")


def parse_output_dir(default_dir: str) -> str:
    import sys

    if "--" in sys.argv:
        idx = sys.argv.index("--")
        if idx + 1 < len(sys.argv):
            return sys.argv[idx + 1]
    return default_dir
