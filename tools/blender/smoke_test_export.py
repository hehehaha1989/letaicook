"""Headless Blender smoke test: builds a stylized tactical cover crate and exports GLB.

Usage:
    blender --background --python tools/blender/smoke_test_export.py -- <output.glb>
"""

import os
import sys
import bpy


def parse_output_path() -> str:
    """Return the output .glb path passed after `--` in sys.argv."""
    if "--" not in sys.argv:
        raise ValueError("Missing '-- <output.glb>' argument.")
    idx = sys.argv.index("--")
    if idx + 1 >= len(sys.argv):
        raise ValueError("No output path provided after '--'.")
    return sys.argv[idx + 1]


def clear_scene() -> None:
    """Reset the scene to an empty state."""
    bpy.ops.wm.read_factory_settings(use_empty=True)


def create_tactical_crate() -> None:
    """Create a beveled tactical cover crate with a simple Principled BSDF material."""
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, 0.0, 0.5))
    crate = bpy.context.active_object
    crate.name = "TacticalCrate"

    bevel = crate.modifiers.new(name="Bevel", type="BEVEL")
    bevel.width = 0.06
    bevel.segments = 2

    mat = bpy.data.materials.new(name="TacticalSlate")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf is not None:
        bsdf.inputs["Base Color"].default_value = (0.16, 0.22, 0.28, 1.0)
        bsdf.inputs["Metallic"].default_value = 0.35
        bsdf.inputs["Roughness"].default_value = 0.45

    crate.data.materials.append(mat)


def main() -> None:
    out_path = parse_output_path()
    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)

    clear_scene()
    create_tactical_crate()

    bpy.ops.export_scene.gltf(
        filepath=out_path,
        export_format="GLB",
        use_selection=False,
        export_apply=True,
    )
    print(f"EXPORT_OK: {out_path}")


if __name__ == "__main__":
    main()
