#!/usr/bin/env python3
"""
Generate professional AppIcon assets for AuralVocal Studio iOS App.
Renders with 4x supersampling (4096x4096) and Lanczos downsampling to 1024x1024 for pristine quality.
Generates all required iOS AppIcon sizes without alpha channel (strict App Store requirement).
Zero warnings with actool.
"""

import os
import math
import json
import glob
from PIL import Image, ImageDraw, ImageFilter

def create_master_icon():
    # 4x supersampling size
    SS = 4
    W, H = 1024 * SS, 1024 * SS
    img = Image.new("RGB", (W, H), (11, 13, 20)) # #0B0D14
    draw = ImageDraw.Draw(img)

    cx, cy = W / 2.0, H / 2.0

    # 1. Subtle radial lighting gradient from center-top
    bg_gradient = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bg_draw = ImageDraw.Draw(bg_gradient)
    max_r = int(math.hypot(W, H) * 0.7)
    for r in range(max_r, 0, -24):
        t = 1.0 - (r / max_r)
        r_val = int(11 + t * 14)
        g_val = int(13 + t * 18)
        b_val = int(20 + t * 32)
        alpha = int(t * 120)
        bg_draw.ellipse(
            [cx - r, cy - r * 0.9, cx + r, cy + r * 0.9],
            fill=(r_val, g_val, b_val, alpha)
        )
    img.paste(bg_gradient, (0, 0), bg_gradient)

    # 2. Concentric oscilloscope radar circles
    reticle_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    reticle_draw = ImageDraw.Draw(reticle_layer)
    radii = [W * 0.18, W * 0.28, W * 0.38]
    for r in radii:
        reticle_draw.ellipse(
            [cx - r, cy - r, cx + r, cy + r],
            outline=(42, 53, 76, 80),
            width=int(2 * SS)
        )
    # Subtle cross reticle ticks
    reticle_draw.line([cx - W * 0.42, cy, cx + W * 0.42, cy], fill=(42, 53, 76, 50), width=int(1.5 * SS))
    reticle_draw.line([cx, cy - H * 0.42, cx, cy + H * 0.42], fill=(42, 53, 76, 50), width=int(1.5 * SS))

    img.paste(reticle_layer, (0, 0), reticle_layer)

    # 3. Outer Studio Hardware Chassis Bezel
    chassis_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    chassis_draw = ImageDraw.Draw(chassis_layer)
    margin = 48 * SS
    rect_r = 180 * SS
    
    chassis_draw.rounded_rectangle(
        [margin, margin, W - margin, H - margin],
        radius=rect_r,
        outline=(58, 67, 89, 140), # #3A4359
        width=int(3 * SS)
    )
    inner_m = margin + 12 * SS
    chassis_draw.rounded_rectangle(
        [inner_m, inner_m, W - inner_m, H - inner_m],
        radius=rect_r - 8 * SS,
        outline=(28, 34, 48, 160),
        width=int(2 * SS)
    )
    img.paste(chassis_layer, (0, 0), chassis_layer)

    # 4. Sound Waveforms: Aural & Vocal dual curves
    steps = 1000
    cyan_points = []
    coral_points = []

    for i in range(steps + 1):
        t = i / steps
        x = W * (0.20 + 0.60 * t)
        base_y = cy - (math.sin(t * math.pi * 2.0 - 0.2) * (H * 0.28)) * math.exp(-2.2 * ((t - 0.5) ** 2))
        mod_y = math.sin(t * math.pi * 6.0) * (H * 0.04) * (1.0 - abs(t - 0.5) * 1.5)
        cyan_points.append((x, base_y + mod_y))

        base_y_c = cy + (math.sin(t * math.pi * 2.0 - 0.2) * (H * 0.28)) * math.exp(-2.2 * ((t - 0.5) ** 2))
        mod_y_c = -math.sin(t * math.pi * 6.0) * (H * 0.04) * (1.0 - abs(t - 0.5) * 1.5)
        coral_points.append((x, base_y_c + mod_y_c))

    # Spectrum bars in background
    eq_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    eq_draw = ImageDraw.Draw(eq_layer)
    num_bars = 23
    bar_spacing = (W * 0.56) / num_bars
    start_x = W * 0.22
    for b in range(num_bars):
        bx = start_x + b * bar_spacing
        dist = abs((bx - cx) / (W * 0.28))
        if dist < 1.0:
            h_bar = (math.cos(dist * math.pi * 0.5) ** 2) * (H * 0.22) * (0.5 + 0.5 * math.sin(b * 1.7))
            bar_color = (
                int(0 + (bx / W) * 255),
                int(242 - (bx / W) * 148),
                int(254 - (bx / W) * 156),
                35
            )
            eq_draw.line(
                [bx, cy - h_bar, bx, cy + h_bar],
                fill=bar_color,
                width=int(4 * SS)
            )
    img.paste(eq_layer, (0, 0), eq_layer)

    # Glow layer
    glow_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow_layer)
    glow_draw.line(cyan_points, fill=(0, 242, 254, 90), width=int(28 * SS), joint="curve")
    glow_draw.line(cyan_points, fill=(0, 242, 254, 160), width=int(14 * SS), joint="curve")
    glow_draw.line(coral_points, fill=(255, 94, 98, 90), width=int(28 * SS), joint="curve")
    glow_draw.line(coral_points, fill=(255, 94, 98, 160), width=int(14 * SS), joint="curve")
    glow_layer = glow_layer.filter(ImageFilter.GaussianBlur(radius=8 * SS))
    img.paste(glow_layer, (0, 0), glow_layer)

    # Sharp curves
    curve_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    curve_draw = ImageDraw.Draw(curve_layer)
    curve_draw.line(cyan_points, fill=(0, 242, 254, 255), width=int(7 * SS), joint="curve")
    curve_draw.line(cyan_points, fill=(210, 255, 255, 220), width=int(2.5 * SS), joint="curve")
    curve_draw.line(coral_points, fill=(255, 94, 98, 255), width=int(7 * SS), joint="curve")
    curve_draw.line(coral_points, fill=(255, 230, 230, 220), width=int(2.5 * SS), joint="curve")

    # 5. Emerald Center Node
    node_r = 22 * SS
    node_glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    node_glow_draw = ImageDraw.Draw(node_glow)
    node_glow_draw.ellipse(
        [cx - node_r * 2.2, cy - node_r * 2.2, cx + node_r * 2.2, cy + node_r * 2.2],
        fill=(0, 230, 118, 180)
    )
    node_glow = node_glow.filter(ImageFilter.GaussianBlur(radius=6 * SS))
    img.paste(node_glow, (0, 0), node_glow)

    curve_draw.ellipse(
        [cx - node_r, cy - node_r, cx + node_r, cy + node_r],
        fill=(0, 230, 118, 255),
        outline=(255, 255, 255, 240),
        width=int(3 * SS)
    )
    glint_r = node_r * 0.35
    curve_draw.ellipse(
        [cx - glint_r, cy - glint_r, cx + glint_r, cy + glint_r],
        fill=(255, 255, 255, 255)
    )

    # 6. LED Indicators
    led_inset = margin + 30 * SS
    led_radius = 6 * SS
    curve_draw.ellipse([led_inset - led_radius, led_inset - led_radius, led_inset + led_radius, led_inset + led_radius], fill=(0, 242, 254, 230))
    curve_draw.ellipse([W - led_inset - led_radius, led_inset - led_radius, W - led_inset + led_radius, led_inset + led_radius], fill=(255, 94, 98, 230))
    curve_draw.ellipse([led_inset - led_radius, H - led_inset - led_radius, led_inset + led_radius, H - led_inset + led_radius], fill=(0, 230, 118, 230))
    curve_draw.ellipse([W - led_inset - led_radius, H - led_inset - led_radius, W - led_inset + led_radius, H - led_inset + led_radius], fill=(255, 179, 0, 230))

    img.paste(curve_layer, (0, 0), curve_layer)

    master = img.resize((1024, 1024), Image.Resampling.LANCZOS)
    return master

def main():
    print("Generating 1024x1024 Master App Icon...")
    master = create_master_icon()
    
    appicon_dir = os.path.abspath("AuralVocalStudio/Resources/Assets.xcassets/AppIcon.appiconset")
    os.makedirs(appicon_dir, exist_ok=True)
    
    # Clean old files
    for old_file in glob.glob(os.path.join(appicon_dir, "*.png")):
        os.remove(old_file)

    # Master universal 1024x1024
    master_path = os.path.join(appicon_dir, "AppIcon-1024.png")
    master.convert("RGB").save(master_path, format="PNG", optimize=True)
    print(f"Saved: {master_path}")

    # Standard iPhone AppIcon sizes
    icon_specs = [
        # (idiom, size_str, scale_str, pixel_dimension, filename)
        ("iphone", "20x20", "2x", 40, "AppIcon-20@2x.png"),
        ("iphone", "20x20", "3x", 60, "AppIcon-20@3x.png"),
        ("iphone", "29x29", "2x", 58, "AppIcon-29@2x.png"),
        ("iphone", "29x29", "3x", 87, "AppIcon-29@3x.png"),
        ("iphone", "40x40", "2x", 80, "AppIcon-40@2x.png"),
        ("iphone", "40x40", "3x", 120, "AppIcon-40@3x.png"),
        ("iphone", "60x60", "2x", 120, "AppIcon-60@2x.png"),
        ("iphone", "60x60", "3x", 180, "AppIcon-60@3x.png"),
    ]

    images_entry = [
        {
            "idiom": "universal",
            "platform": "ios",
            "size": "1024x1024",
            "filename": "AppIcon-1024.png"
        }
    ]

    for idiom, size_str, scale_str, px, filename in icon_specs:
        resized = master.resize((px, px), Image.Resampling.LANCZOS)
        out_path = os.path.join(appicon_dir, filename)
        resized.convert("RGB").save(out_path, format="PNG", optimize=True)
        images_entry.append({
            "idiom": idiom,
            "size": size_str,
            "scale": scale_str,
            "filename": filename
        })
        print(f"Generated: {filename} ({px}x{px})")

    contents_data = {
        "images": images_entry,
        "info": {
            "author": "xcode",
            "version": 1
        }
    }

    contents_path = os.path.join(appicon_dir, "Contents.json")
    with open(contents_path, "w", encoding="utf-8") as f:
        json.dump(contents_data, f, indent=2)
    print(f"Updated {contents_path}")

if __name__ == "__main__":
    main()
