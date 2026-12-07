import random, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
random.seed(1); np.random.seed(1)
F="/usr/share/fonts/truetype/liberation/"
def sheet(lines, w=1240, h=900, bg=(246,244,238)):
    im=Image.new("RGB",(w,h),bg); d=ImageDraw.Draw(im); y=50
    for text,size,bold in lines:
        f=ImageFont.truetype(F+("LiberationSans-Bold.ttf" if bold else "LiberationSans-Regular.ttf"),size)
        d.text((60,y),text,fill=(25,25,30),font=f); y+=int(size*1.55)
    return im
def photo(im, out):
    w,h=im.size; W,H=1600,1200
    # perspective: map sheet onto a slightly skewed quad on a darker desk
    desk=Image.new("RGB",(W,H),(92,84,74))
    quad=[(180,140),(1430,95),(1490,1080),(120,1120)]
    import numpy.linalg as la
    src=[(0,0),(w,0),(w,h),(0,h)]
    A=[];B=[]
    for (x,y),(u,v) in zip(quad,src):
        A.append([x,y,1,0,0,0,-u*x,-u*y]);B.append(u)
        A.append([0,0,0,x,y,1,-v*x,-v*y]);B.append(v)
    c=la.solve(np.array(A,float),np.array(B,float))
    warped=im.transform((W,H),Image.PERSPECTIVE,tuple(c),Image.BICUBIC,fillcolor=None)
    mask=Image.new("L",(w,h),255).transform((W,H),Image.PERSPECTIVE,tuple(c),Image.BICUBIC)
    desk.paste(warped,(0,0),mask)
    a=np.asarray(desk).astype(float)
    yy,xx=np.mgrid[0:H,0:W]; light=0.78+0.32*np.exp(-(((xx-500)/900)**2+((yy-350)/700)**2))
    a=a*light[...,None]+np.random.normal(0,7,a.shape)
    img=Image.fromarray(np.clip(a,0,255).astype("uint8")).filter(ImageFilter.GaussianBlur(1.1))
    img.save(out,quality=82)
photo(sheet([("DELIVERY NOTE",54,True),("Delivery no. 80012345    Date: 2026-12-07",30,False),
 ("Customer: Northwind Traders Ltd., 12 Harbour Road, Leeds",30,False),("",20,False),
 ("Item  Material     Description                 Qty",30,True),
 ("10    MAT-4711     Hexagon bolt M12 x 60 zinc   250 PC",30,False),
 ("20    MAT-0815     Washer DIN 125 A13           500 PC",30,False),
 ("30    MAT-2201     Bearing housing cast iron      4 PC",30,False),
 ("",20,False),("Gross weight: 48.6 kg     Packages: 3",30,False),
 ("Received in good condition: ______________",30,False)]),"img/delivery_en.jpg")
photo(sheet([("LIEFERSCHEIN",54,True),("Lieferschein-Nr. 80012346   Datum: 07.12.2026",30,False),
 ("Kunde: Müller & Söhne GmbH, Hauptstraße 12, 80331 München",30,False),("",20,False),
 ("Pos.  Material     Bezeichnung                   Menge",30,True),
 ("10    MAT-4711     Sechskantschraube M12 x 60    250 ST",30,False),
 ("20    MAT-0815     Unterlegscheibe DIN 125       500 ST",30,False),
 ("30    MAT-2201     Lagergehäuse Grauguss           4 ST",30,False),
 ("",20,False),("Bruttogewicht: 48,6 kg     Packstücke: 3",30,False),
 ("Ware in einwandfreiem Zustand erhalten: ________",30,False)]),"img/delivery_de.jpg")
photo(sheet([("ACME DRIVES",60,True),("Type: ASM 132 M-4   No. 2026-118842",34,False),
 ("3~ Motor   400 V   50 Hz   7.5 kW",34,False),("15.2 A   1455 rpm   cos phi 0.83",34,False),
 ("IP55   Isol.Kl. F   S1   IEC 60034",34,False)],w=1100,h=520,bg=(205,208,212)),"img/typeplate_en.jpg")
