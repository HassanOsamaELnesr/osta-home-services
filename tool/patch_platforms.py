"""Applies Osta-specific settings to the generated platform folders."""
import json
import pathlib
import re

root = pathlib.Path(__file__).resolve().parent.parent


def edit(path, fn):
    p = root / path
    if p.exists():
        p.write_text(fn(p.read_text()))


# Android: label, internet permission, minSdk 23 (Firebase).
def manifest(s):
    s = re.sub(r'android:label="[^"]*"', 'android:label="Osta"', s)
    if "android.permission.INTERNET" not in s:
        s = s.replace("<application", '<uses-permission android:name="android.permission.INTERNET"/>\n    <application', 1)
    return s


edit("android/app/src/main/AndroidManifest.xml", manifest)
for gradle in ["android/app/build.gradle.kts", "android/app/build.gradle"]:
    edit(gradle, lambda s: re.sub(r"minSdk(Version)?\s*=?\s*flutter\.minSdkVersion",
                                  lambda m: ("minSdk = 23" if gradle.endswith(".kts") else "minSdkVersion 23"), s))

# iOS display name.
edit("ios/Runner/Info.plist",
     lambda s: re.sub(r"(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)", r"\1Osta\2", s))

# Web manifest.
mf = root / "web/manifest.json"
if mf.exists():
    data = json.loads(mf.read_text())
    data.update({
        "name": "Osta — Skilled hands, on time",
        "short_name": "Osta",
        "description": "Book vetted plumbers, electricians and cleaners in Egypt.",
        "background_color": "#F5F1E8",
        "theme_color": "#0E5A47",
    })
    mf.write_text(json.dumps(data, indent=2, ensure_ascii=False))
print("Platform folders patched.")
