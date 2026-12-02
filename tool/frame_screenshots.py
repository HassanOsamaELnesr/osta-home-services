"""Frames raw golden screenshots in a phone mock-up and builds README assets.

Usage: python3 tool/frame_screenshots.py test/screenshots docs
Produces:
  docs/screenshots/<name>.png          framed phone shots (all locales/themes)
  docs/screenshots/tablet/<name>.png   tablet shots (unframed, rounded)
  docs/gallery_<locale>_<theme>.png    4-up gallery strips
  docs/flow.gif                        main booking flow animation
"""
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter

SRC = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "test/screenshots")
OUT = pathlib.Path(sys.argv[2] if len(sys.argv) > 2 else "docs")
SCALE = 0.42  # keep the repo light

BG = {"light": (245, 241, 232), "dark": (13, 20, 18)}


def rounded_mask(size, radius):
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius, fill=255)
    return mask


def frame_phone(shot: Image.Image) -> Image.Image:
    w, h = shot.size
    bezel = int(w * 0.035)
    W, H = w + bezel * 2, h + bezel * 2
    outer_r, inner_r = int(w * 0.14), int(w * 0.115)
    pad = int(w * 0.06)
    canvas = Image.new("RGBA", (W + pad * 2, H + pad * 2), (0, 0, 0, 0))
    # soft shadow
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [pad, pad + int(pad * 0.4), pad + W, pad + H + int(pad * 0.4)], outer_r, fill=(20, 33, 29, 90))
    canvas = Image.alpha_composite(canvas, shadow.filter(ImageFilter.GaussianBlur(pad * 0.45)))
    body = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(body).rounded_rectangle([0, 0, W - 1, H - 1], outer_r, fill=(22, 24, 23, 255), outline=(78, 86, 82, 255), width=max(2, w // 300))
    screen = shot.convert("RGBA")
    body.paste(screen, (bezel, bezel), rounded_mask(screen.size, inner_r))
    # dynamic island
    iw, ih = int(w * 0.3), int(w * 0.085)
    ix, iy = (W - iw) // 2, bezel + int(w * 0.03)
    ImageDraw.Draw(body).rounded_rectangle([ix, iy, ix + iw, iy + ih], ih // 2, fill=(10, 10, 10, 255))
    canvas.alpha_composite(body, (pad, pad))
    return canvas


def shrink(img, scale=SCALE):
    return img.resize((int(img.width * scale), int(img.height * scale)), Image.LANCZOS)


def main():
    phone_dir = SRC / "phone"
    out_shots = OUT / "screenshots"
    (out_shots / "tablet").mkdir(parents=True, exist_ok=True)

    for png in sorted(phone_dir.glob("*.png")):
        shrink(frame_phone(Image.open(png))).save(out_shots / png.name, optimize=True)

    for png in sorted((SRC / "tablet").glob("*.png")):
        img = Image.open(png).convert("RGBA")
        out = Image.new("RGBA", img.size, (0, 0, 0, 0))
        out.paste(img, (0, 0), rounded_mask(img.size, int(img.width * 0.05)))
        shrink(out, 0.32).save(out_shots / "tablet" / png.name, optimize=True)

    picks = ["03_home", "05_pro", "06_booking", "09_detail"]
    for locale in ["en", "ar"]:
        for theme in ["light", "dark"]:
            frames = []
            for p in picks:
                f = out_shots / f"{p}_{locale}_{theme}.png"
                if f.exists():
                    frames.append(Image.open(f).convert("RGBA"))
            if not frames:
                continue
            if locale == "ar":
                frames.reverse()
            gap = 10
            W = sum(f.width for f in frames) + gap * (len(frames) + 1)
            H = max(f.height for f in frames) + gap * 2
            strip = Image.new("RGBA", (W, H), BG[theme] + (255,))
            x = gap
            for f in frames:
                strip.alpha_composite(f, (x, gap))
                x += f.width + gap
            strip.convert("RGB").save(OUT / f"gallery_{locale}_{theme}.png", optimize=True)

    flow = sorted((SRC / "flow").glob("*.png"))
    if flow:
        frames = [shrink(frame_phone(Image.open(p)), 0.34).convert("RGBA") for p in flow]
        bg = Image.new("RGBA", frames[0].size, BG["light"] + (255,))
        rgb = [Image.alpha_composite(bg, f).convert("P", palette=Image.ADAPTIVE, colors=128) for f in frames]
        rgb[0].save(OUT / "flow.gif", save_all=True, append_images=rgb[1:],
                     duration=[1400] + [1100] * (len(rgb) - 2) + [2200], loop=0, optimize=True)
    print("Framed", len(list(phone_dir.glob('*.png'))), "phone shots")


if __name__ == "__main__":
    main()
