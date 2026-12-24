"""Draws the app icon: a label printer printing a dithered picture."""
import sys
from PIL import Image, ImageDraw, ImageFilter

S = 1024


def picture(w, h, dot):
    """A small landscape, dithered to 1 bit with visible dots."""
    sw, sh = w // dot, h // dot
    img = Image.new("L", (sw, sh))
    px = img.load()
    for y in range(sh):
        for x in range(sw):
            px[x, y] = 150 + 105 * y // sh  # sky
    d = ImageDraw.Draw(img)
    d.ellipse([sw * .64, sh * .12, sw * .84, sh * .12 + sw * .20], fill=255)
    d.polygon([(0, sh * .72), (sw * .34, sh * .28), (sw * .72, sh), (0, sh)], fill=95)
    d.polygon([(sw * .30, sh), (sw * .70, sh * .48), (sw, sh * .80), (sw, sh)], fill=45)
    return img.convert("1").convert("L").resize((sw * dot, sh * dot), Image.NEAREST)


icon = Image.new("RGBA", (S, S), (0, 0, 0, 0))
grad = Image.new("RGBA", (S, S))
gd = ImageDraw.Draw(grad)
for y in range(S):
    t = y / S
    gd.line([(0, y), (S, y)], fill=(int(255 - 25 * t), int(170 - 80 * t), int(70 - 25 * t), 255))
mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(mask).rounded_rectangle([100, 100, 924, 924], 185, fill=255)
icon.paste(grad, (0, 0), mask)

shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
ImageDraw.Draw(shadow).rounded_rectangle([290, 190, 734, 700], 22, fill=(60, 20, 0, 120))
ImageDraw.Draw(shadow).rounded_rectangle([200, 605, 824, 835], 55, fill=(60, 20, 0, 120))
icon.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(18)))

d = ImageDraw.Draw(icon)
d.rounded_rectangle([290, 175, 734, 700], 22, fill="white")
icon.paste(picture(384, 400, 8), (320, 205))
d.rounded_rectangle([200, 590, 824, 820], 55, fill=(48, 52, 60))
d.rounded_rectangle([250, 590, 774, 622], 16, fill=(22, 24, 29))
d.ellipse([735, 735, 771, 771], fill=(90, 220, 130))
icon.save(sys.argv[1])
