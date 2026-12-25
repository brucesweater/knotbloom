// World 5 · Starlight · constellations.

extension PictureSource {
    static let stars = """
@ moon | Crescent Moon | 弯月 | bob | Even half lit, it keeps watch all night. | 即使只亮了一半，也守了一整夜。
p T 58 6
p o2 30 14
p o3 14 46
p o4 28 80
p B 58 92
p i3 44 72
p i2 38 48
p i1 44 24
f F9E7A6 T o2 i1
f FCEFC2 o2 o3 i2 i1
f F9E7A6 o3 o4 i3 i2
f F4DC8A o4 B i3
q 23 44 27 48 31 44 1.2 8A6D1E
c 24 54 2.4 F7B4A0
g FFF3B0 80 22 82 28 88 30 82 32 80 38 78 32 72 30 78 28

@ swan | Swan | 天鹅 | bob | Drawn in starlight, gliding on the river of night. | 用星光描成，滑行在夜的河上。
p bk 2 24
p hd 14 12
p ch 16 26
p nb 30 50
p nf 20 58
p bt 54 40
p wt 88 18
p tt 99 50
p bb 62 82
f F2A65A bk hd ch
f F4F6FF hd nb nf ch
f E6EAFF nf nb bt bb
f D8DEFF bt wt tt bb
c 15 17 1.2 1A1A2E
L 8 88 96 88 0.8 FFFFFF55
l 60 44 84 26 0.7 FFFFFF88
l 64 52 90 34 0.7 FFFFFF88

@ star | Wishing Star | 许愿星 | twinkle | Make a wish. It's listening. | 许个愿吧，它在听。
p t0 50 6
p t1 88 33.6
p t2 73.5 78.4
p t3 26.5 78.4
p t4 12 33.6
p i0 59.4 33.1
p i1 65.2 50.9
p i2 50 62
p i3 34.8 50.9
p i4 40.6 33.1
f FFF7CF i0 i1 i2 i3 i4
f FFE88A i4 t0 i0
f FFF0A8 i0 t1 i1
f FFE88A i1 t2 i2
f FFF0A8 i2 t3 i3
f FFE88A i3 t4 i4
c 44 46 1.8 6B4E16
c 56 46 1.8 6B4E16
q 46 52 50 55 54 52 1.2 6B4E16
L 24 76 4 96 2 FFF3B080
L 18 66 2 78 1.2 FFF3B060
L 36 80 22 99 1.2 FFF3B060

@ hare | Moon Hare | 玉兔 | hop | Up on the moon, someone is making sweet rice cakes. | 月亮上，有谁在捣着甜甜的年糕。
p ea 38 0
p eb 55 0
p ht 52 26
p n 78 40
p ch 64 50
p hb 38 40
p c 62 70
p f 72 92
p bb 22 92
p bk 20 60
p tl 6 80
f F5F0FF ea eb ht
f E9E2FF ht n ch hb
f F0EBFF hb ch c bk
f E2DAFA bk c f bb
f FFFFFF bk bb tl
C 32 36 26 FFF5CCDD
g F7C6D9 43 4 50 3 49.5 21
c 64 34 1.8 2A2140
c 77 41 1.2 F7A8C0
l 70 44 86 42 0.6 FFFFFF88
l 70 46 86 48 0.6 FFFFFF88

@ dolphin | Dolphin | 海豚 | swim | It jumped so high it landed among the stars. | 它跳得太高，落进了星星里。
p sn 4 60
p fh 18 42
p ch 18 62
p b1 40 26
p bl1 38 54
p b2 66 28
p bl2 64 48
p tj 84 44
p df 52 8
p fu 98 28
p fd 96 60
f 8FB8F0 sn fh ch
f A7C9F7 fh b1 bl1 ch
f 7AA8E8 b1 b2 bl2 bl1
f 8FB8F0 b2 tj bl2
f 6E9BE0 b1 df b2
f 7AA8E8 tj fu fd
c 22 48 1.6 15233F
q 6 62 12 64 18 62 0.8 15233F
c 30 96 1.6 CFE3FF
c 40 92 1 CFE3FF
c 22 92 1.2 CFE3FF

@ bear | Star Bear | 星熊 | bob | Every night it walks the sky, guiding travelers home. | 它每晚走过天空，为旅人指引回家的路。
p s 97 46
p e 80 20
p hb 72 30
p c 86 60
p sh 56 22
p bk 30 22
p r 6 38
p bl 12 90
p bb 30 62
p bf 62 62
p fl 70 90
f CBB8F5 s e hb c
f B9A3EE hb sh bf c
f D6C6F8 sh bk bb bf
f C2AEF2 bk r bl bb
f AE97EA bf c fl
c 86 36 1.6 2A2140
c 96 46 2 2A2140
c 40 40 1 FFFFFF
c 50 34 0.8 FFFFFF
c 22 44 0.9 FFFFFF

@ lion | Little Lion | 小狮子 | breathe | Brave doesn't have to be loud. | 勇敢，不一定要很大声。
p m0 50 2
p m1 82 14
p m2 98 46
p m3 84 80
p m4 50 98
p m5 16 80
p m6 2 46
p m7 18 14
p f0 50 28
p f1 72 52
p f2 50 80
p f3 28 52
f E8A23A m7 m0 f0
f F0B44C m0 m1 f0
f D98E2B f0 m1 f1
f E8A23A m1 m2 f1
f F0B44C m2 m3 f1
f D98E2B f1 m3 f2
f E8A23A m3 m4 f2
f F0B44C m4 m5 f2
f D98E2B f2 m5 f3
f E8A23A m5 m6 f3
f F0B44C m6 m7 f3
f D98E2B f3 m7 f0
f FCE3A6 f0 f1 f2 f3
c 42 48 2 3E2A10
c 58 48 2 3E2A10
g 7A4A1E 46 58 54 58 50 63
q 50 63 46 68 42 66 1.1 3E2A10
q 50 63 54 68 58 66 1.1 3E2A10
c 38 58 2.4 F7B08A
c 62 58 2.4 F7B08A

@ starship | Star Ship | 星船 | bob | It sails the night, carrying wishes to the far shore. | 它在夜空里航行，把愿望载向远方的岸。
p mt 50 4
p mm 50 36
p m0 50 66
p sr 90 58
p jl 16 58
p jt 20 28
p hl 2 66
p hr 98 66
p hbl 18 90
p hbm 50 92
p hbr 84 90
p fl 66 10
f F5EFD8 mt sr m0 mm
f EADDB8 mm m0 jl
f F0E6C8 mt mm jt
f 9C6644 hl m0 hbm hbl
f 8B5A3C m0 hr hbr hbm
e mt fl
g E85A5F 50 4 66 10 50 14
c 34 78 2.2 FFE9A8
c 50 79 2.2 FFE9A8
c 66 78 2.2 FFE9A8
q 4 96 14 92 24 96 1.2 CFE3FF
q 76 96 86 92 96 96 1.2 CFE3FF
q 40 98 50 94 60 98 1.2 CFE3FF
"""
}
