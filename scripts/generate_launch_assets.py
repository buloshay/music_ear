#!/usr/bin/env python3
"""
Generate LaunchLogo image assets (1x, 2x, 3x) for AuralVocal Studio Launch & Splash screen.
"""

import os
import math
import json
from PIL import Image, ImageDraw, ImageFilter

def create_launch_logo(base_size=128, scale=1):
    px = base_size * scale
    SS = 4
    W = px * SS
    H = px * SS
    
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    cx, cy = W / 2.0, H / 2.0

    # 1. Subtle dark hardware disc base (translucent circular chassis)
    disc_r = W * 0.44
    draw.ellipse(
        [cx - disc_r, cy - disc_r, cx + disc_r, cy + disc_r],
        fill=(19, 23, 34, 210), # #131722
        outline=(42, 49, 66, 180), # #2A3142
        width=int(2.5 * SS * scale)
    )

    # 2. Concentric radar reticles
    reticle_radii = [W * 0.22, W * 0.34]
    for r in reticle_radii:
        draw.ellipse(
            [cx - r, cy - r, cx + r, cy + r],
            outline=(58, 67, 89, 90),
            width=int(1.5 * SS * scale)
        )

    # Crosshairs
    draw.line([cx - W * 0.38, cy, cx + W * 0.38, cy], fill=(58, 67, 89, 70), width=int(1.5 * SS * scale))
    draw.line([cx, cy - H * 0.38, cx, cy + H * 0.38], fill=(58, 67, 89, 70), width=int(1.5 * SS * scale))

    # 3. Dynamic Waveforms
    steps = 500
    cyan_points = []
    coral_points = []

    for i in range(steps + 1):
        t = i / steps
        x = W * (0.24 + 0.52 * t)
        base_y = cy - (math.sin(t * math.pi * 2.0 - 0.2) * (H * 0.24)) * math.exp(-2.2 * ((t - 0.5) ** 2))
        mod_y = math.sin(t * math.pi * 6.0) * (H * 0.035) * (1.0 - abs(t - 0.5) * 1.5)
        cyan_points.append((x, base_y + mod_y))

        base_y_coral = cy + (math.sin(t * math.pi * 2.0 - 0.2) * (H * 0.24)) * math.exp(-2.2 * ((t - 0.5) ** 2))
        mod_y_coral = -math.sin(t * math.pi * 6.0) * (H * 0.035) * (1.0 - abs(t - 0.5) * 1.5)
        coral_points.append((x, base_y_coral + mod_y_coral))

    # Glow layer
    glow_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow_layer)
    glow_draw.line(cyan_points, fill=(0, 242, 254, 110), width=int(18 * SS * scale), joint="curve")
    glow_draw.line(coral_points, fill=(255, 94, 98, 110), width=int(18 * SS * scale), joint="curve")
    glow_layer = glow_layer.filter(ImageFilter.GaussianBlur(radius=6 * SS * scale))
    img.paste(glow_layer, (0, 0), glow_layer)

    # Core lines
    core_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    core_draw = ImageDraw.Draw(core_layer)
    core_draw.line(cyan_points, fill=(0, 242, 254, 255), width=int(6 * SS * scale), joint="curve")
    core_draw.line(cyan_points, fill=(210, 255, 255, 220), width=int(2 * SS * scale), joint="curve")

    core_draw.line(coral_points, fill=(255, 94, 98, 255), width=int(6 * SS * scale), joint="curve")
    core_draw.line(coral_points, fill=(255, 230, 230, 220), width=int(2 * SS * scale), joint="curve")

    # Center Emerald Lock Node
    node_r = 18 * SS * scale
    node_glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ng_draw = ImageDraw.Draw(node_glow)
    ng_draw.ellipse(
        [cx - node_r * 2.2, cy - node_r * 2.2, cx + node_r * 2.2, cy + node_r * 2.2],
        fill=(0, 230, 118, 160)
    )
    node_glow = node_glow.filter(ImageFilter.GaussianBlur(radius=5 * SS * scale))
    img.paste(node_glow, (0, 0), node_glow)

    core_draw.ellipse(
        [cx - node_r, cy - node_r, cx + node_r, cy + node_r],
        fill=(0, 230, 118, 255),
        outline=(255, 255, 255, 240),
        width=int(2.5 * SS * scale)
    )
    core_draw.ellipse(
        [cx - node_r * 0.35, cy - node_r * 0.35, cx + node_r * 0.35, cy + node_r * 0.35],
        fill=(255, 255, 255, 255)
    )

    img.paste(core_layer, (0, 0), core_layer)

    # Downsample
    final_img = img.resize((px, px), Image.Resampling.LANCZOS)
    return final_img

def main():
    launch_dir = os.path.abspath("AuralVocalStudio/Resources/Assets.xcassets/LaunchLogo.imageset")
    os.makedirs(launch_dir, exist_ok=True)

    scales = [(1, "LaunchLogo.png"), (2, "LaunchLogo@2x.png"), (3, "LaunchLogo@3x.png")]
    for scale, fname in scales:
        img = create_launch_logo(base_size=128, scale=scale)
        out_path = os.path.join(launch_dir, fname)
        img.save(out_path, format="PNG", optimize=True)
        print(f"Generated LaunchLogo: {fname} ({128 * scale}x{128 * scale})")

    contents_data = {
        "images": [
            {
                "idiom": "universal",
                "filename": "LaunchLogo.png",
                "scale": "1x"
            },
            {
                "idiom": "universal",
                "filename": "LaunchLogo@2x.png",
                "scale": "2x"
            },
            {
                "idiom": "universal",
                "filename": "LaunchLogo@3x.png",
                "scale": "3x"
            }
        ],
        "info": {
            "author": "xcode",
            "version": 1
        }
    }

    contents_path = os.path.join(launch_dir, "Contents.json")
    with open(contents_path, "w", encoding="utf-8") as f:
        json.dump(contents_data, f, indent=2)
    print(f"Updated {contents_path}")

if __name__ == "__main__":
    main()
