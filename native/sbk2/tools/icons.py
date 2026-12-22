#!/usr/bin/env python3
"""icons.py: every system's icon, made from icon/art.jpg. Run it after changing the art or
the crop; what it writes is committed, so a build needs neither it nor its programs.

    icon/icon.png        iPhone and iPad: 1024 points, square, no transparency
    icon/icon_mac.png    the Mac: a rounded square with the margin Mac icons have
                         (package_app.sh makes the .icns of it)
    icon/windows/N.png   Windows: 16 to 256 points, built into the exe (tools/ico.py)
    icon/icon_linux.png  Linux: a rounded square of 512 points
    platform/host/android/res/drawable-nodpi/icon_front.png   Android: 108 units wide, of which a launcher
                         shows the middle 72 in a shape of its own

Needs ffmpeg."""
import os
import subprocess

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(HERE, "icon", "art.jpg")
ART_W, ART_H = 2000, 1500
X, Y, SIDE = 220, 260, 1240             # the square of the art that is the icon


def ffmpeg(*args, data=None):
    return subprocess.run(["ffmpeg", "-v", "error", "-y", *args], input=data,
                          stdout=subprocess.PIPE, check=True).stdout


def square(size, around=0.0):
    """The icon's square as RGB, with `around` of its side more on each side; what is
    beyond the art's edge is the art mirrored."""
    more = round(SIDE * around)
    left, top, side = X - more, Y - more, SIDE + 2 * more
    l, t = max(0, -left), max(0, -top)
    r, b = max(0, left + side - ART_W), max(0, top + side - ART_H)
    w, h = side - l - r, side - t - b
    return ffmpeg("-i", ART, "-vf",
                  f"format=gbrp,crop={w}:{h}:{max(0, left)}:{max(0, top)},pad={side}:{side}:{l}:{t},"
                  f"fillborders={l}:{r}:{t}:{b}:mirror,scale={size}:{size}:flags=lanczos",
                  "-f", "rawvideo", "-pix_fmt", "rgb24", "-")


def rounded(size, side):
    """RGBA: the icon `side` wide in the middle of `size`, its corners round. The colours go
    on under what is transparent, so that a smaller copy has no dark rim."""
    rgb = square(size, (size - side) / 2 / side)
    half, radius, out = side / 2, side * 0.225, bytearray(size * size * 4)
    out[0::4], out[1::4], out[2::4] = rgb[0::3], rgb[1::3], rgb[2::3]
    for y in range(size):
        dy = max(abs(y + 0.5 - size / 2) - (half - radius), 0)
        for x in range(size):
            dx = max(abs(x + 0.5 - size / 2) - (half - radius), 0)
            cover = radius - (dx * dx + dy * dy) ** 0.5 + 0.5
            out[(y * size + x) * 4 + 3] = round(255 * min(max(cover, 0), 1))
    return bytes(out)


def scaled(rgba, size, to, *form):
    return ffmpeg("-f", "rawvideo", "-pix_fmt", "rgba", "-s", f"{size}x{size}", "-i", "-",
                  "-vf", f"scale={to}:{to}:flags=lanczos", "-frames:v", "1", *form, data=rgba)


def write_png(path, rgb, size):
    ffmpeg("-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{size}x{size}", "-i", "-", "-frames:v", "1", path, data=rgb)


def main():
    icon = os.path.join(HERE, "icon")
    write_png(os.path.join(icon, "icon.png"), square(1024), 1024)
    write_png(os.path.join(HERE, "platform/host/android/res/drawable-nodpi/icon_front.png"), square(432, 0.25), 432)
    whole = rounded(1024, 1024)
    scaled(whole, 1024, 512, os.path.join(icon, "icon_linux.png"))
    for n in (16, 20, 24, 32, 40, 48, 64, 128, 256):
        scaled(whole, 1024, n, os.path.join(icon, "windows", f"{n}.png"))
    scaled(rounded(1024, 824), 1024, 1024, os.path.join(icon, "icon_mac.png"))


main()
