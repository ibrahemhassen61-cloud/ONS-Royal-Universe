from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path
import math
S=512
im=Image.new('RGBA',(S,S),(13,7,27,255))
d=ImageDraw.Draw(im)
for y in range(S):
    t=y/S
    d.line((0,y,S,y),fill=(int(23+18*(1-t)),int(9+8*(1-t)),int(42+32*(1-t)),255))
for radius in range(230,150,-12):
    d.ellipse((256-radius,265-radius,256+radius,265+radius),outline=(85,36,128,75),width=3)
d.rounded_rectangle((9,9,503,503),radius=102,outline='#F7C86A',width=12)
d.rounded_rectangle((22,22,490,490),radius=92,outline='#7D4BBD',width=5)
# wings
d.polygon([(134,257),(44,176),(62,327),(151,337)],fill='#8739BE')
d.polygon([(378,257),(468,176),(450,327),(361,337)],fill='#8739BE')
d.line([(134,257),(44,176),(62,327)],fill='#E9A5ED',width=8,joint='curve')
d.line([(378,257),(468,176),(450,327)],fill='#E9A5ED',width=8,joint='curve')
# golden horns
d.polygon([(160,169),(137,69),(220,137)],fill='#E8A83F')
d.polygon([(352,169),(375,69),(292,137)],fill='#E8A83F')
# body
d.ellipse((137,295,375,476),fill='#8036C5',outline='#D68DF1',width=6)
d.ellipse((201,321,311,465),fill='#DCA2ED')
# head
d.ellipse((93,115,419,384),fill='#A84CE2',outline='#E4A4FA',width=9)
d.ellipse((123,236,389,388),fill='#C879E8')
# eyes
for x in [178,330]:
    d.ellipse((x-53,204,x+53,315),fill='#FFF7FF')
    d.ellipse((x-35,211,x+34,307),fill='#3B176F')
    d.ellipse((x-26,218,x+23,301),fill='#110A30')
    d.ellipse((x-15,229,x+1,248),fill='white')
    d.ellipse((x+13,264,x+22,275),fill='#E4B6FF')
# nostrils and smile
d.ellipse((236,310,244,319),fill='#6B2A99')
d.ellipse((269,310,277,319),fill='#6B2A99')
d.arc((214,302,298,372),start=12,end=168,fill='#59216D',width=7)
# crown
d.polygon([(162,150),(153,68),(211,108),(256,46),(303,108),(359,68),(350,150)],fill='#F3B84D',outline='#FFF1A0')
d.polygon([(176,135),(170,96),(216,124),(256,74),(296,124),(342,96),(336,135)],fill='#E2A033')
d.ellipse((243,101,269,130),fill='#AB4DE9',outline='#FFE7AA',width=4)
for x,y in [(153,68),(256,46),(359,68)]:
    d.ellipse((x-9,y-9,x+9,y+9),fill='#FFE89B')
# chest gem
d.ellipse((223,392,289,454),fill='#F7C665')
d.ellipse((235,403,277,443),fill='#9D42E2')
# stars
for x,y in [(68,116),(443,130),(91,414),(429,397)]:
    d.line((x-10,y,x+10,y),fill='#FFE7A1',width=4)
    d.line((x,y-10,x,y+10),fill='#FFE7A1',width=4)
# android launcher mipmap sizes
for folder,size in [('mipmap-mdpi',48),('mipmap-hdpi',72),('mipmap-xhdpi',96),('mipmap-xxhdpi',144),('mipmap-xxxhdpi',192)]:
    p=Path('android/app/src/main/res')/folder
    p.mkdir(parents=True,exist_ok=True)
    im.resize((size,size),Image.Resampling.LANCZOS).convert('RGB').save(p/'ic_launcher.png')
print('Generated ONS crowned cute dragon launcher icon')
