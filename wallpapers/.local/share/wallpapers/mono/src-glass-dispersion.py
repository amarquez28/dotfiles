"""Glass ribbon with chromatic dispersion on black: the mono theme's wallpaper.

Render (Blender 5.x, Cycles):
  blender -b -P src-glass-dispersion.py -- --out glass-dispersion.png
  blender -b -P src-glass-dispersion.py -- --out preview.png --scale 0.25 --samples 128

Fedora's Blender 5.2 ships an OCIO 2.5 config its OCIO 2.4 library can't read (only
"Standard" view then, which is what this uses anyway). render-glass-wallpaper in
~/dotfiles/scripts works around it with a patched copy of the config.

How it looks the way it does: the camera sees only black. Light panels behind and above
the ribbon are invisible to camera rays but visible to light passing through the glass,
so every bright pixel is refracted or reflected light. Blender 5.2's glass has no
dispersion input, so the glass is built from one layer per slice of the spectrum, each
with its own IOR (see make_glass). The left third of the 21:9 frame stays dark.
"""
import argparse
import colorsys
import math
import sys

import bpy
from mathutils import Vector

# ---------------------------------------------------------------- arguments
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ap = argparse.ArgumentParser()
ap.add_argument("--out", default="glass-dispersion.png")
ap.add_argument("--width", type=int, default=3440)
ap.add_argument("--height", type=int, default=1440)
ap.add_argument("--scale", type=float, default=1.0, help="resolution scale for previews")
ap.add_argument("--samples", type=int, default=768)
ap.add_argument("--ior", type=float, default=1.36, help="IOR at the red end of the spectrum")
ap.add_argument("--dispersion", type=float, default=0.10,
                help="IOR spread from red to violet (real glass ~0.02; exaggerated)")
ap.add_argument("--light", type=float, default=3.5, help="strength of the lights behind the glass")
ap.add_argument("--glow", type=float, default=0.0,
                help="soft backlight, as a fraction of --light (higher = milkier glass)")
ap.add_argument("--line-width", type=float, default=0.22,
                help="width of the line lights; wider than the dispersion spread keeps white cores")
ap.add_argument("--balance", default="1.12,1.0,1.36",
                help="r,g,b gain of the glass so its highlights come out neutral white")
ap.add_argument("--lights", default="glow,lines,top,low",
                help="which light groups to use (for finding where a highlight comes from)")
ap.add_argument("--line1", default="1.0,-0.6,-35,8", help="x,z,tilt,length of the second line light")
ap.add_argument("--view", default="Standard")
ap.add_argument("--exposure", type=float, default=0.0)
ap.add_argument("--cpu", action="store_true", help="never use the GPU")
args = ap.parse_args(argv)

# ---------------------------------------------------------------- clean scene
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

# ---------------------------------------------------------------- render settings
scene.render.engine = "CYCLES"
cy = scene.cycles
cy.samples = args.samples
cy.use_adaptive_sampling = True
cy.adaptive_threshold = 0.005
cy.use_denoising = True
cy.max_bounces = 48
cy.transmission_bounces = 48
cy.glossy_bounces = 24
cy.diffuse_bounces = 2
cy.transparent_max_bounces = 16
cy.caustics_reflective = True
cy.caustics_refractive = True
cy.blur_glossy = 0.0
scene.render.resolution_x = args.width
scene.render.resolution_y = args.height
scene.render.resolution_percentage = max(1, round(args.scale * 100))
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_depth = "16"
scene.render.image_settings.compression = 90
# Standard keeps the dispersion fringes saturated; AgX washes bright colors toward white.
scene.view_settings.view_transform = args.view
scene.view_settings.exposure = args.exposure

if not args.cpu:
    prefs = bpy.context.preferences.addons["cycles"].preferences
    for kind in ("OPTIX", "CUDA", "HIP", "ONEAPI"):
        try:
            prefs.compute_device_type = kind
        except TypeError:
            continue
        prefs.get_devices()
        gpus = [d for d in prefs.devices if d.type == kind]
        if gpus:
            for d in prefs.devices:
                d.use = d.type == kind
            cy.device = "GPU"
            print(f"rendering on {kind}: {[d.name for d in gpus]}")
            break
    else:
        print("no GPU backend available, rendering on CPU")

# ---------------------------------------------------------------- world: pure black
world = bpy.data.worlds.new("black")
world.use_nodes = True
world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.0
scene.world = world

# ---------------------------------------------------------------- camera
cam_data = bpy.data.cameras.new("cam")
cam_data.lens = 50
cam_data.sensor_width = 36
cam = bpy.data.objects.new("cam", cam_data)
cam.location = (0.0, -10.0, -0.55)   # a little low, so the ribbon rises toward the middle
cam.rotation_euler = (math.radians(90), 0.0, 0.0)
scene.collection.objects.link(cam)
scene.camera = cam

# ---------------------------------------------------------------- the glass ribbon
N, M = 420, 48      # samples along / across the ribbon
BOW = 0.42          # how rounded the cross-section is (0 = flat sheet)


def centre(t: float) -> Vector:
    """Path of the ribbon; t in [0, 1]. Enters bottom-centre, sweeps up and right."""
    x = -1.6 + 7.2 * t
    z = -2.2 + 3.6 * t + 0.9 * math.sin(math.tau * (0.85 * t + 0.05))
    y = 1.2 * math.cos(math.tau * 0.7 * t) - 0.4
    return Vector((x, y, z))


def twist(t: float) -> float:
    return math.pi * (0.35 + 1.55 * t)


def half_width(t: float) -> float:
    return 0.95 * (0.55 + 0.45 * math.sin(math.pi * min(1.0, 0.15 + t)))


verts, faces = [], []
up = Vector((0.0, 0.0, 1.0))
for i in range(N):
    t = i / (N - 1)
    c = centre(t)
    tangent = (centre(min(1.0, t + 1e-3)) - centre(max(0.0, t - 1e-3))).normalized()
    side = tangent.cross(up)
    if side.length < 1e-6:
        side = tangent.cross(Vector((0.0, 1.0, 0.0)))
    side.normalize()
    normal = side.cross(tangent).normalized()
    a = twist(t)
    across = side * math.cos(a) + normal * math.sin(a)
    hw = half_width(t)
    for j in range(M):
        s = -1.0 + 2.0 * j / (M - 1)
        bow = (normal * math.cos(a) - side * math.sin(a)) * (BOW * (1 - s * s))
        verts.append(c + across * (s * hw) + bow)
for i in range(N - 1):
    for j in range(M - 1):
        k = i * M + j
        faces.append((k, k + 1, k + M + 1, k + M))

mesh = bpy.data.meshes.new("ribbon")
mesh.from_pydata([tuple(v) for v in verts], [], faces)
mesh.update()
for p in mesh.polygons:
    p.use_smooth = True
ribbon = bpy.data.objects.new("ribbon", mesh)
scene.collection.objects.link(ribbon)
solid = ribbon.modifiers.new("thickness", "SOLIDIFY")
solid.thickness = 0.32
solid.offset = 0.0
solid.use_even_offset = True
bevel = ribbon.modifiers.new("edges", "BEVEL")
bevel.width = 0.12
bevel.segments = 4
bevel.limit_method = "ANGLE"
sub = ribbon.modifiers.new("smooth", "SUBSURF")
sub.levels = 1
sub.render_levels = 2

# ---------------------------------------------------------------- dispersive glass
BANDS = 11
HUE_SPAN = 0.68     # red (0) to blue-violet; magenta would waste the blue channel
BALANCE = tuple(float(v) for v in args.balance.split(","))  # per-channel gain (r, g, b)


def spectral_bands(n: int):
    """n colors from red to violet whose sum is exactly white (per channel)."""
    cols = [colorsys.hsv_to_rgb(HUE_SPAN * i / (n - 1), 1.0, 1.0) for i in range(n)]
    sums = [sum(c[k] for c in cols) for k in range(3)]
    # BALANCE compensates what thick glass loses: violet bends most, so total internal
    # reflection traps more of it and white light comes out yellow-green otherwise.
    return [tuple(c[k] / sums[k] * BALANCE[k] for k in range(3)) for c in cols]


def make_glass():
    """One glass layer per slice of the spectrum, each passing only its color, with the
    IOR rising toward violet. Where every slice bends alike the light stays white; at
    edges it fans into a rainbow."""
    mat = bpy.data.materials.new("glass")
    mat.use_nodes = True
    nt = mat.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    acc = None
    for i, col in enumerate(spectral_bands(BANDS)):
        g = nt.nodes.new("ShaderNodeBsdfGlass")
        g.inputs["Color"].default_value = (*col, 1.0)
        g.inputs["Roughness"].default_value = 0.01
        g.inputs["IOR"].default_value = args.ior + args.dispersion * i / (BANDS - 1)
        if acc is None:
            acc = g.outputs["BSDF"]
        else:
            add = nt.nodes.new("ShaderNodeAddShader")
            nt.links.new(acc, add.inputs[0])
            nt.links.new(g.outputs["BSDF"], add.inputs[1])
            acc = add.outputs["Shader"]
    nt.links.new(acc, out.inputs["Surface"])
    return mat


ribbon.data.materials.append(make_glass())


# ---------------------------------------------------------------- hidden lights
def panel(name, location, rotation, size, strength):
    """Emissive plane that camera rays can't see; light through/off the glass can."""
    bpy.ops.mesh.primitive_plane_add(size=1.0, location=location, rotation=rotation)
    ob = bpy.context.active_object
    ob.name = name
    ob.scale = (size[0], size[1], 1.0)
    ob.visible_camera = False
    ob.visible_shadow = False
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    t = mat.node_tree
    for n in list(t.nodes):
        t.nodes.remove(n)
    o = t.nodes.new("ShaderNodeOutputMaterial")
    e = t.nodes.new("ShaderNodeEmission")
    e.inputs["Strength"].default_value = strength
    t.links.new(e.outputs["Emission"], o.inputs["Surface"])
    ob.data.materials.append(mat)
    return ob, t, e


def glow(name, location, rotation, size, strength):
    """Panel with a soft round falloff instead of a flat fill."""
    ob, t, e = panel(name, location, rotation, size, strength)
    tc = t.nodes.new("ShaderNodeTexCoord")
    mapping = t.nodes.new("ShaderNodeMapping")
    mapping.inputs["Location"].default_value = (-0.15, -0.1, 0.0)
    mapping.inputs["Scale"].default_value = (1.3, 1.6, 1.0)
    grad = t.nodes.new("ShaderNodeTexGradient")
    grad.gradient_type = "QUADRATIC_SPHERE"
    t.links.new(tc.outputs["Object"], mapping.inputs["Vector"])
    t.links.new(mapping.outputs["Vector"], grad.inputs["Vector"])
    t.links.new(grad.outputs["Color"], e.inputs["Color"])
    return ob


# behind the glass, seen only through it: a soft glow...
if "glow" in args.lights:
    glow("back_glow", (2.0, 7.0, 0.5), (math.radians(90), 0, 0), (18, 10), args.light * args.glow)
# ...and a few thin line lights: sharp edges are what the dispersion fans into spectra
LINES = [(0.5, 1.8, 35, 14), tuple(float(v) for v in args.line1.split(","))]  # x, z, tilt°, length
for i, (x, z, tilt, length) in enumerate(LINES):
    if "lines" in args.lights or f"line{i}" in args.lights:
        panel(f"line{i}", (x, 5.0, z), (math.radians(90), math.radians(tilt), 0), (length, args.line_width), args.light * 6)
# a softbox above and in front: long highlights along the top edges
if "top" in args.lights:
    panel("top_softbox", (2.0, -3.0, 6.0), (math.radians(-25), 0, 0), (12, 3), 14.0)
# a thin strip low on the right: rim light on the lower folds
if "low" in args.lights:
    panel("low_strip", (6.5, 1.0, -4.0), (math.radians(60), math.radians(-30), 0), (8, 0.6), 30.0)

# ---------------------------------------------------------------- render
scene.render.filepath = args.out
bpy.ops.render.render(write_still=True)
print(f"wrote {args.out}")
