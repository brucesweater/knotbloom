// World 4 · Ink Mountains · ink wash. Colours are read as ink tones; strong reds stay red.

extension PictureSource {
    static let ink = """
@ peaks | Distant Peaks | 远山 | still | Mountains never rush; that is why they last. | 山从不着急，所以长久。
p a 2 84
p p1 24 40
p v1 38 58
p p2 56 12
p v2 72 50
p p3 86 32
p z 98 84
p m 56 84
f 7A7A7A a p1 v1 m
f 3A3A3A v1 p2 v2 m
f 8E8E8E v2 p3 z m
c 82 14 6 C8402F
g FFFFFFCC 50 22 56 12 62 22 58 20 56 24 53 20
L 6 74 40 74 2.4 FFFFFF88
l 60 70 96 70 2 FFFFFF77

@ bamboo | Bamboo | 竹 | sway | Hollow inside, it bends and does not break. | 虚心而有节，弯而不折。
p a0 40 98
p b0 52 98
p a1 41 68
p b1 53 68
p a2 43 38
p b2 55 38
p a3 46 8
p b3 58 8
f 4F6B3F a0 b0 b1 a1
f 5E7D4B a1 b1 b2 a2
f 4F6B3F a2 b2 b3 a3
l 39 68 55 68 2 2E3A26
l 41 38 57 38 2 2E3A26
g 3F5A32 53 66 78 52 92 50 76 60
g 3F5A32 53 64 74 44 84 36 70 50
g 3F5A32 43 36 22 24 8 22 24 32
g 3F5A32 44 34 26 16 18 8 30 24
g 3F5A32 56 36 72 26 80 24 70 32

@ boat | Little Boat | 小舟 | bob | Let the river decide; you just enjoy the view. | 让河流决定方向，你只管看风景。
p hl 4 64
p cl 34 66
p cr 66 66
p hr 96 60
p hb2 76 80
p hb1 24 80
p ct1 38 44
p ct 51 38
p ct2 64 44
f 4A4A4A hl cl hb1
f 3A3A3A cl cr hb2 hb1
f 4A4A4A cr hr hb2
f 7A7A7A cl ct1 ct ct2 cr
g 2B2B2B 72 50 80 44 88 50
g 3A3A3A 76 50 84 50 82 62 78 62
l 82 54 96 26 0.9 2B2B2B
q 96 26 99 46 93 70 0.5 2B2B2B
c 18 16 7 C8402F
L 8 88 44 88 1 99999988
L 56 92 92 92 1 99999988

@ plum | Plum Blossom | 梅花 | sway | The bravest flower opens in the cold. | 最勇敢的花，开在最冷的时候。
p c 58 40
p p1 58 8
p p2 88 30
p p3 76 66
p p4 40 66
p p5 28 30
p t1 20 82
p t2 4 98
p bd 8 64
f F7B2AE c p1 p2
f FAC7C3 c p2 p3
f F7B2AE c p3 p4
f FAC7C3 c p4 p5
f F7B2AE c p5 p1
e p4 t1
e t1 t2
e t1 bd
C 58 16 16 D9534F
C 80.8 32.6 16 D9534F
C 72.1 59.4 16 D9534F
C 43.9 59.4 16 D9534F
C 35.2 32.6 16 D9534F
L 40 66 20 82 3 2B2926
L 20 82 4 98 3.4 2B2926
L 20 82 8 64 2 2B2926
c 8 64 3.5 C8402F
c 58 40 4 F5D06B
l 58 40 54 28 0.7 F5D06B
l 58 40 68 30 0.7 F5D06B
l 58 40 66 50 0.7 F5D06B
l 58 40 48 48 0.7 F5D06B

@ panda | Panda | 熊猫 | breathe | Today's plan: bamboo, a nap, more bamboo. | 今日计划：吃竹子，睡一觉，再吃竹子。
p t 50 14
p tr 78 22
p cr 92 50
p jr 76 80
p b 50 90
p jl 24 80
p cl 8 50
p tl 22 22
p m 50 52
p n 50 66
f F7F7F2 tl t m
f EFEFEA t tr m
f F7F7F2 tr cr m
f EFEFEA cr jr n m
f F7F7F2 jr b n
f EFEFEA b jl n
f F7F7F2 jl cl m n
f EFEFEA cl tl m
C 20 18 11 1E1E1E
C 80 18 11 1E1E1E
g 1E1E1E 26 46 36 38 44 46 40 60 30 60
g 1E1E1E 74 46 64 38 56 46 60 60 70 60
c 37 48 2 FFFFFF
c 63 48 2 FFFFFF
g 1E1E1E 45 64 55 64 50 70
q 50 70 46 76 42 74 1.2 1E1E1E
q 50 70 54 76 58 74 1.2 1E1E1E
l 58 76 80 70 1.6 4A6B3A
g 4A6B3A 76 70 86 62 84 72

@ lotus | Lotus | 荷花 | breathe | Rising from the mud, untouched and calm. | 出淤泥而不染，安安静静地开着。
p b 50 84
p ol 4 60
p k1 24 54
p sl 16 28
p k2 38 38
p t 50 6
p k3 62 38
p sr 84 28
p k4 76 54
p or 96 60
f F2A7BC b ol k1
f F7BDCD b k1 sl k2
f FAD1DC b k2 t k3
f F7BDCD b k3 sr k4
f F2A7BC b k4 or
G 4A6B4A 6 86 50 78 94 86 50 96
c 50 72 3 F5D06B
L 10 97 30 97 1 88888888

@ pine | Welcoming Pine | 迎客松 | sway | It leans over the cliff, arms open to every guest. | 它探身崖边，向每一位来客张开双臂。
p bl 40 98
p br 54 98
p ml 46 64
p mr 58 62
p tp 60 36
p l1 4 52
p l2 22 38
p a1 34 22
p a2 74 12
p r1 84 40
p r2 98 54
f 4A3B30 bl br mr ml
f 52433A ml mr tp
f 2F3B2F ml l1 l2
f 3A4A3A tp a1 a2
f 2F3B2F mr r1 r2
G 6B655B 20 99 80 99 70 92 30 92
l 12 50 20 44 0.8 1E2A1E
l 22 52 30 46 0.8 1E2A1E
l 44 22 52 18 0.8 1E2A1E
l 58 22 66 16 0.8 1E2A1E
l 76 46 84 42 0.8 1E2A1E
l 84 50 92 48 0.8 1E2A1E
L 2 78 30 78 1.6 FFFFFF88
L 70 84 98 84 1.6 FFFFFF88

@ crane | Red-crowned Crane | 丹顶鹤 | breathe | Standing on one leg, perfectly at peace. | 单脚站着，心里安安稳稳。
p hd 70 8
p bk 94 16
p th 68 20
p nf 66 46
p nb 56 44
p bt 36 46
p tt 6 64
p b 46 72
p c 66 62
p wm 30 58
p tf 18 80
f 8C8C70 hd bk th
f 1E1E1E hd th nf nb
f F5F5F0 nb nf c wm
f EDEDE6 wm c b
f E5E5DE bt nb wm
f F0F0EA bt wm tt
f EDEDE6 tt wm b
f 1E1E1E tt b tf
c 67 7 3 C8402F
c 71 12 1 FFFFFF
L 50 70 52 97 1.2 2B2B2B
L 52 74 62 84 1.2 2B2B2B
L 62 84 54 88 1.2 2B2B2B
L 40 98 66 98 0.8 99999988

"""
}
