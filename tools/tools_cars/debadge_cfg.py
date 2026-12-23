"""What to take off and put on, per car. Boxes are in kit coordinates (studs; nose -Z, driver's left = -X)."""
import cv2, numpy as np
from debadge import fill, plate_image


def cab(a):
    # taxi livery (the picture is stored upside down): an invented cab company, fleet number 427
    yel = (4, 190, 252); blk = (8, 10, 12)
    def flipped(x0, y0, x1, y1, draw):
        s = 4; t = cv2.resize(cv2.flip(a[y0:y1, x0:x1], 0), None, fx=s, fy=s, interpolation=cv2.INTER_CUBIC); draw(t, s)
        a[y0:y1, x0:x1] = cv2.flip(cv2.resize(t, (x1 - x0, y1 - y0), interpolation=cv2.INTER_AREA), 0)
    def text(t, s, w, cx, cy, size, col, font=cv2.FONT_HERSHEY_COMPLEX, th=5):
        (tw, tt), _ = cv2.getTextSize(w, font, size, th); cv2.putText(t, w, (int(cx - tw / 2), int(cy + tt / 2)), font, size, col, th, cv2.LINE_AA)
    for cx, cy in ((543, 222), (578, 338)):
        def d(t, s):
            h, w = t.shape[:2]; cv2.ellipse(t, (w // 2, h // 2), (int(w * .46), int(h * .43)), 0, 0, 360, blk, -1, cv2.LINE_AA)
            text(t, s, 'LIBERTY', w / 2, h * .36, 1.25, yel); text(t, s, 'CAB', w / 2, h * .66, 1.5, yel, th=6)
        flipped(cx - 36, cy - 27, cx + 36, cy + 27, d)
    for x0, y0, x1, y1 in ((852, 222, 882, 242), (242, 336, 274, 356)):
        def d(t, s):
            t[:] = np.median(t.reshape(-1, 3)[np.argsort(-t.reshape(-1, 3).sum(1))[:len(t.reshape(-1, 3)) // 2]], 0)
            text(t, s, '427', t.shape[1] / 2, t.shape[0] / 2, 1.7, (20, 24, 30), th=7)
        flipped(x0, y0, x1, y1, d)
    a[756:790, 155:174] = (14, 15, 16)      # a tiny copy of the old cab sign on the boot
    return a


def disc(a):
    h, w = a.shape[:2]; a[:] = (200, 202, 204); cv2.circle(a, (w // 2, h // 2), int(w * .5), (205, 207, 210), -1, cv2.LINE_AA); cv2.ellipse(a, (w // 2, h // 2), (int(w * .27), int(h * .42)), 0, 0, 360, (26, 24, 22), -1, cv2.LINE_AA)
    return a


def vanplate(a):
    # the picture of the van's plates lies on its side and mirrored in the trim sheet
    u = cv2.imdecode(np.frombuffer(plate_image('EV 3307', 4.6), np.uint8), 1)
    a[16:378, 933:1012, :3] = cv2.flip(cv2.rotate(cv2.resize(u, (362, 79), interpolation=cv2.INTER_AREA), cv2.ROTATE_90_COUNTERCLOCKWISE), 0)
    return a


def neutral(a):
    # the van's own yellow becomes a neutral light grey, so trim cut from the body picture fits any paint
    h = cv2.cvtColor(a[..., :3], cv2.COLOR_BGR2HSV).astype(np.float32); k = np.clip((h[..., 1] - 50) / 50, 0, 1) * np.clip(1 - np.abs(h[..., 0] - 21) / 9, 0, 1) ** .3
    g = np.clip(h[..., 2] * 1.02, 0, 255); out = a.astype(np.float32)
    for c in range(3): out[..., c] = out[..., c] * (1 - k) + g * k * (.97 + .01 * c)
    return np.clip(out, 0, 255).astype(np.uint8)


CAL = (10, 12, 178)
SPEC = {
 'civic': dict(boxes=[(-.2, .2, 2.2, 2.45, -7.4, -7.1), (-.2, .2, 3.2, 3.5, 6.6, 6.95), (1.3, 2.06, 2.36, 2.6, 6.65, 6.9), (3.0, 3.12, 1.45, 1.7, 2.5, 3.35, 'islandm'),
                      (-.78, .8, 1.28, 1.65, -7.84, -7.78, 'island', 'Body_MAT'), (-.78, .8, 2.56, 2.94, 6.65, 6.82, 'island', 'Body_MAT')],
               text=[(1, 'VOLARYN', 0, 3.24, .14), (1, 'COAST', 1.62, 2.42, .11)], plate=[(-1, (.015, 1.33, 1.6, .7)), (1, (.015, 2.61, 2.89, .7))], num='VL 1601'),
 'bmw_e46gtr': dict(drop=[r'\| .*brembo', r'^Material\.012 '],
               images={0: fill((795, 280, 1024, 340, (4, 4, 4)), (232, 530, 318, 552, (24, 24, 24)), (232, 552, 318, 566, (170, 170, 170)), (880, 558, 908, 588, (60, 60, 60)), (92, 632, 262, 676, CAL)),
                       2: fill((733, 16, 825, 42, (178, 176, 174)), (760, 198, 802, 220, (46, 42, 40)), (666, 120, 712, 154, (10, 10, 10)))},
               text=[(1, 'TARVELL', 0, 2.8, .13, dict(lift=.045))], plate=[(1, (0, 2.2, 2.6, .5))], num='CR 0400'),
 'porsche911': dict(boxes=[(-.12, .12, 2.18, 2.38, -7.25, -6.9)],
               images={16: fill((48, 888, 150, 1020, (250, 250, 250))), 26: fill((405, 50, 520, 155, (8, 14, 8))), 41: fill((0, 0, 48, 48, (14, 14, 14))), 44: fill((0, 0, 48, 48, (14, 14, 14))),
                       35: fill((60, 110, 760, 360, (12, 6, 4)))},
               patch=[(-1, [(-.13, 2.37), (.13, 2.37), (.13, 2.27), (0, 2.16), (-.13, 2.27)], .012)],
               text=[(1, 'AUREVIK', 0, 2.42, .15, dict(dark=True)), (-1, 'A', 0, 2.24, .1, dict(dark=True, lift=.012, thick=.9))], plate=[(1, (0, 1.56, 1.92, .82))], num='AV 3000'),
 'rr_wraith': dict(boxes=[(-.14, .11, 3.38, 3.9, -8.2, -7.85), (-.1, .1, 3.08, 3.37, -8.45, -8.1)],
               text=[(1, 'ALDERMONT', 0, 3.56, .1, dict(flat=True)), (-1, 'A', 0, 3.17, .16)], plate=[(1, (0, 2.86, 3.2, .8))], num='SHADE 12'),
 'demon': dict(drop=[r'^badge\.004', r'^stickers\.004', r'^demon\.004', r'^\.054 ', r'^Demon_Badge', r'^Demon_Front'],
               images={4: fill((0, 40, 235, 170, (44, 44, 44)), (240, 0, 440, 215, (30, 30, 30))), 14: fill((345, 355, 500, 510, (58, 58, 58))), 15: fill((345, 355, 500, 510, (58, 58, 58))),
                       16: fill((345, 355, 500, 510, (58, 58, 58))), 17: fill((345, 355, 500, 510, (58, 58, 58))), 22: fill((680, 385, 820, 432, (6, 6, 30))),
                       2: fill((416, 446, 494, 474, (0, 0, 0, 0))), 21: fill((0, 70, 92, 195, (0, 0, 0, 0))), 25: fill((0, 84, 392, 236, (70, 74, 78)))},
               boxes=[(-1.65, -.94, 2.38, 2.53, -8.0, -7.82, 'island', 'grey_env|CarbonSpoiler'), (-.62, .62, 3.05, 3.17, 8.7, 8.82, 'island', 'grey_env'), (1.85, 2.45, 3.68, 3.84, 8.62, 8.82, 'island', 'grey_env')],
               text=[(1, 'DUSKETT', 0, 3.05, .11, dict(gap=3.4)), (-1, 'FURY', -1.25, 2.42, .1, dict(slant=.2, flat=True))], plate=[(1, (0, 1.76, 2.13, .75))], num='FURY 62'),
 'gclass_c': dict(recolor={'^bodypaint': (.09, .09, .1)}, drop=[r'amg_texture5', r'AMG_wheels\.?\d* .*AMG_silver', r'AMG_logo', r'gt_35', r'doorpanel_rocket', r'G-class_fender_[RL] ', r'setlogo01x', r'AMG_seat_logo', r'symbols_emboss'],
               boxes=[(-.32, .32, 2.9, 3.48, -7.7, -7.5, 'island', 'AMG_grill_AMG_silver'), (-.2, .24, 3.55, 3.97, -6.86, -6.68, 'island', 'AMG_hood_G-class_black'), (-1.4, -1.05, 2.98, 3.02, -7.6, -7.45), (-.9, -.45, 3.75, 4.2, 8.5, 8.62, 'island', 'AMG_silver'),
                      (-1.6, -1.3, 4.25, 4.52, -1.0, -.88, 'island', 'black2'), (2.9, 3.6, 3.0, 3.75, -3.7, -2.5, 'islandm', 'G-class_body_AMG_AMG_silver'),
                      (3.1, 3.17, .8, 2.0, -6.5, 6.8, 'islandm', '_wheel_.*G-class_black')],
               rename={'^AMG_hood_logo': 'NYD_X_hoodtag'}, images={16: disc, 2: fill((236, 0, 392, 44, (0, 0, 0, 0))), 12: fill((352, 104, 506, 202, (92, 44, 14))), 19: fill((132, 72, 286, 114, (4, 4, 4)))},
               text=[(-1, 'VK', 0, 3.0, .24, dict(flat=True, gap=1.6)), (1, 'VALKERN', -2.42, 3.5, .1), (1, 'G63', 2.28, 3.5, .1)], plate=[(-1, (0, 1.98, 2.4, .95)), (1, (0, 1.9, 2.33, .95))], num='VK 6300'),
 'corolla': dict(boxes=[(-.36, .36, 2.05, 2.6, -7.9, -7.65, 'island', 'main_paint |plastic1'), (-.22, .22, 3.25, 3.53, 7.35, 7.62), (-2.2, -1.5, 3.36, 3.52, 7.0, 7.4)],
               text=[(1, 'MERIDIAN', 0, 3.3, .1)], plate=[(-1, (0, 1.4, 1.79, .92)), (1, (0, 2.55, 2.93, .92))], num='7MC 482'),
 'crownvic_taxi': dict(boxes=[(-.22, .22, 2.3, 2.6, -8.1, -7.9), (-.23, .23, 3.08, 3.36, 8.95, 9.2)], images={0: cab},
               plate=[(-1, (0, 1.24, 1.7, .52)), (1, (0, 2.42, 2.88, .52))], num='4T27 NY'),
 'crownvic_police': dict(boxes=[(-.22, .22, 2.25, 2.55, -8.1, -7.7), (-.23, .23, 3.03, 3.31, 8.8, 9.05)], images={16: fill((980, 220, 1012, 368, (30, 30, 30)))},
               plate=[(-1, (0, 1.22, 1.67, .51)), (1, (0, 2.38, 2.84, .51))], num='PD 169'),
 'sprinter': dict(boxes=[(-.1, .1, 3.3, 3.46, -8.3, -8.1, 'island', 'Autre'), (-.26, .26, 2.58, 3.06, -8.5, -8.3, 'island', 'Autre'), (-.2, .2, 4.1, 4.47, 9.2, 9.28, 'island', 'Autre')],
               text=[(-1, 'CV', 0, 2.7, .22, dict(flat=True, gap=1.6)), (1, 'CV', 0, 4.17, .14, dict(flat=True, gap=1.6))],
               plate=[(-1, (0, 1.2, 1.55, .78)), (1, (-1.1, 2.0, 2.36, .72))], num='CV 9021'),
 'eurovan': dict(images={3: neutral, 0: vanplate}, num='EV 3307'),
 'gourami': dict(drop=[r'NumberPlate'], plate=[(-1, (0, .93, 1.33, .84)), (1, (0, 1.5, 1.88, .82))], num='GRM 012'),
}
NP = r'Numberplate|NP_Stock'
SPEC.update(
    fairheaven80=dict(rear_plate_only=True, drop=[NP, r'Carbadges'], plate_from=NP, num='FH 1980'), wagon80=dict(rear_plate_only=True, drop=[NP, r'Carbadges'], plate_from=NP, num='WDY 84'),
    urban10=dict(drop=[NP, r'Carbadges'], plate_from=NP, num='URB 010'), lightbody85=dict(drop=[NP, r'Carbadges'], plate_from=NP, num='LB 85 4X4'),
    conquer89=dict(drop=[NP, r'Carbadges'], plate_from=NP, num='CNQ 089'),
    sportcoupe=dict(text=[(1, 'MIRAVO', 0, 2.6, .13)], plate=[(1, (0, 1.74, 2.06, .68))], num='MR 3800'),
    ironvale69=dict(text=[(1, 'IRONVALE', 0, 2.68, .1, dict(gap=2.6))], plate=[(1, (0, 2.04, 2.54, .55))], num='IV 1969'))

# R52
for _n,_num in dict(alamo78='ALM 078',carter98='CRT 098',illinois90='ILN 090',murphy92='MRP 092',kiri94='KIR 094',sialia68='SIA 068',trinity03='TRN 003',saba95='SBA V12',phoenix71='PHX 455',asti89='AST 089',
   tozzo98='TZ 0098',kiri94r='KR 0094',rod33='ROD 033',canyon75='CNY 075',negot80='NGT 080',chapman73='CHP 073',ace11='ACE 011',shvantrav='SHV 092',illtaxi90='7T90 NY',murphy97='PD 0197',shvanamb='EMS 092',lct95='LCT 3000').items():
    SPEC[_n]=dict(drop=[NP,r'Carbadges'],plate_from=NP,num=_num)
SPEC['zhiga07']=dict(num='ZHG 07 RU')
SPEC['negot80']['rear_plate_only']=True

# R53: premium cars
YEL = (30, 212, 255)
SPEC.update(
    rrs23=dict(boxes=[(-1.6, 1.6, 3.6, 3.8, -7.85, -7.45, 'island', 'BlackChrome1'), (-1.6, 1.6, 3.88, 4.08, 8.68, 8.92, 'island', 'BlackChrome1'), (-1.42, -1.0, 3.18, 3.4, -7.98, -7.6, 'island', 'BlackChrome1|Badges'),
                      (1.9, 2.42, 3.58, 3.84, 8.3, 8.75, 'island', 'ChromeTrims1_2|Black|Badges')], drop=[r'Sport_Badges'],
               text=[(-1, 'VANTOR', 0, 3.66, .1, dict(gap=7, dark=True)), (1, 'VANTOR', 0, 3.93, .11, dict(gap=7))], plate=[(1, (0, 2.28, 2.7, .84))], num='VTR 5000'),
    kaveria=dict(drop=[r'LicensePlate', r'KaveriaLabel'], text=[(1, 'KAVERIA', 0, 2.2, .12, dict(gap=4))], plate=[(1, (0, 1.6, 2.0, .78))], num='KAV 0440'),
    ghostk=dict(boxes=[(-.22, .22, 2.98, 3.2, -8.5, -8.0, 'island', 'chrome'), (3.2, 3.42, 1.78, 2.46, -3.45, -3.0, 'islandm', 'chrome'), (-.22, .22, 2.92, 3.42, 9.4, 9.8, 'island', 'chrome')],
                recolor={'ext_chrome': (.8, .82, .84)}, untex={'^rim_shad': (.45, .46, .48, 1), '^wheel_rubber': (.012, .012, .013, 1), '^brake_shad': (.2, .2, .21, 1), '^ext_gloss': (.01, .01, .011, 1)}, text=[(1, 'ALDERMONT', 0, 3.46, .11, dict(gap=3.4))], plate=[(-1, (0, 1.27, 1.71, .7)), (1, (0, 2.42, 2.86, .86))], num='REGENT 1'),
    spectra=dict(boxes=[(-.17, .17, 2.6, 2.96, -8.95, -8.55, 'island', 'Chrome|Black_Gloss'), (-.4, .4, 2.78, 3.12, 9.28, 9.55, 'island', 'Chrome')],
                 text=[(1, 'ARIVELLE', 0, 2.88, .12, dict(gap=4))], plate=[(1, (0, 1.76, 2.18, .84))], num='ARV 0012'),
    aervelto=dict(text=[(1, 'AERVELTO', 0, 2.6, .1, dict(gap=6, dark=True))], plate=[(1, (0, 1.72, 2.12, .8))], num='AER 0008'),
    six6c=dict(boxes=[(-.78, .78, .42, 1.95, -8.35, -7.2, 'cut', '^metal ')], text=[(1, 'SERAFINA', 0, 2.62, .09, dict(gap=3))], plate=[(1, (0, 1.9, 2.42, .58))], num='SRF 6C'),
    valore=dict(plate=[(1, (0, 1.86, 2.33, .5))], num='VLR 451'),
    urusk=dict(untex={'^glass$': (.7, .76, .8, .4)}, boxes=[(-.13, .13, 2.74, 3.02, -8.75, -8.38, 'island'), (-.46, .46, 3.66, 3.92, 8.0, 8.3, 'island', 'silver')],
               images={0: fill((440, 560, 635, 790, YEL), (540, 790, 645, 1024, (112, 112, 112))), 4: fill((790, 690, 1010, 945, (16, 16, 16)))},
               text=[(1, 'TORVANE', 0, 3.71, .11, dict(gap=5))], plate=[(1, (0, 2.62, 3.04, .82))], num='TRV 0650'),
)
