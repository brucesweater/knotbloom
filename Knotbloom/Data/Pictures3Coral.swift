// World 3 · Coral Deep · bioluminescence.

extension PictureSource {
    static let coral = """
@ scallop | Scallop | 扇贝 | breathe | The sea hums inside it, if you listen. | 仔细听，大海在里面轻轻哼唱。
p h 50 86
p a 6 50
p b 16 22
p c 38 8
p d 62 8
p e 84 22
p f 94 50
f F7A07C h a b
f FFC3A0 h b c
f F7A07C h c d
f FFC3A0 h d e
f F7A07C h e f
g F28B66 36 82 50 86 64 82 62 94 38 94
c 50 58 5 F5F0FF
c 48 56 1.5 FFFFFF

@ angelfish | Angelfish | 神仙鱼 | swim | Painted by sunlight that sank to the reef. | 被沉入珊瑚礁的阳光画上了颜色。
p n 6 50
p top 46 6
p bot 46 94
p tj 74 50
p tt 98 28
p tb 98 72
p mid 40 50
f FFD54F n top mid
f FFCA28 n mid bot
f 4FC3F7 top tj mid
f 29B6F6 mid tj bot
f FFB300 tj tt tb
q 32 22 28 50 32 78 2 FFFFFF
q 56 22 52 50 56 78 2 FFFFFF
c 18 46 2.4 1A1A2E
c 17.4 45.4 0.8 FFFFFF

@ jellyfish | Jellyfish | 水母 | pulse | It drifts like a thought you don't need to hold. | 像一个不必抓住的念头，轻轻漂着。
p l 12 52
p ql 18 24
p t 50 8
p qr 82 24
p r 88 52
p br 68 58
p bm 50 54
p bl 32 58
f E1A6F0 l ql bl
f F2C1F7 ql t bm bl
f E9B3F4 t qr br bm
f DA9BEA qr r br
Q 32 58 26 74 34 90 1.6 E9B3F4
Q 42 56 46 76 38 96 1.2 F6D3FA
Q 50 54 54 72 50 98 1.6 E1A6F0
Q 58 56 54 76 62 94 1.2 F6D3FA
Q 68 58 74 74 66 92 1.6 E9B3F4
c 50 30 9 FFFFFF44
c 42 40 1.8 5A2D6B
c 58 40 1.8 5A2D6B
q 47 45 50 47 53 45 1 5A2D6B

@ manta | Manta Ray | 蝠鲼 | flap | It flies — underwater, and never in a hurry. | 它在水里飞翔，从不着急。
p hl 40 28
p hr 60 28
p wl 4 50
p wr 96 50
p bl 30 64
p br 70 64
p b 50 76
p c 50 48
f 5B7DB1 hl hr c
f 4A6FA5 wl hl c bl
f 4A6FA5 hr wr br c
f 2E4A6B c br b bl
Q 50 76 52 88 46 99 1.4 2E4A6B
g 3D5A80 40 28 35 16 45 24
g 3D5A80 60 28 65 16 55 24
c 43 33 1.5 E8F1FF
c 57 33 1.5 E8F1FF
c 26 52 1.6 9FB8DC
c 74 52 1.6 9FB8DC
c 34 56 1.2 9FB8DC
c 66 56 1.2 9FB8DC

@ turtle | Sea Turtle | 海龟 | swim | Old as the tides, and just as patient. | 和潮汐一样古老，也一样有耐心。
p a 14 58
p b 26 32
p c 52 22
p d 76 34
p e 86 56
p m 50 44
p h 99 46
p n 90 66
p ff 74 88
f 6D8B3A a b m
f 7FA046 b c m
f 8DB050 c d m
f 7FA046 d e m
f C9B26B e a m
f 9CC46A e h n
f 8CB85C e n ff
G 8CB85C 22 56 6 76 30 62
o 50 44 7 1 B8D07A
c 93 50 1.6 1A1A1A
q 94 56 96 58 98 56 0.8 1A1A1A

@ seahorse | Seahorse | 海马 | bob | It holds on to the seagrass, and to the moment. | 它牵着海草，也牵着此刻。
p a 40 4
p hf 54 16
p s 86 25
p j 56 25
p c 64 50
p b 56 72
p t1 44 92
p t2 30 84
p k 30 42
p m 46 46
f FFB74D a hf j m k
f FFCC80 hf s j
f FFCC80 j c m
f FFB74D m c b
f FF9800 k m b t2
f FFA726 b t1 t2
q 30 84 16 78 22 64 2.4 FFA726
q 22 64 26 58 32 64 2 FFA726
g FFE0B2 30 42 18 50 30 60
g FF9800 40 4 36 -2 44 2
c 48 16 2.2 3E2723
c 47.4 15.4 0.7 FFFFFF
l 62 56 66 54 1 FFE0B2
l 60 64 64 63 1 FFE0B2

@ whale | Whale | 鲸 | swim | The ocean's slow heartbeat, singing far below. | 大海缓慢的心跳，在深处轻轻歌唱。
p h 6 54
p t1 18 32
p t2 46 24
p t3 70 34
p tb 84 48
p fa 90 22
p fb 99 40
p b2 64 68
p b1 30 74
p m 40 50
f 4A90C2 h t1 m b1
f 5BA3D6 t1 t2 m
f 3E7FB0 t2 t3 b2 m
f AFD6EC m b2 b1
f 3E7FB0 t3 tb b2
f 4A90C2 tb fa fb
c 20 50 2.2 0D2B45
c 19.3 49.3 0.7 FFFFFF
q 8 60 14 65 20 62 1.2 0D2B45
c 25 58 2.6 F7A8B8
Q 22 30 20 18 14 10 1.4 BFE7FF
Q 22 30 24 18 30 10 1.4 BFE7FF
l 38 66 56 62 0.8 FFFFFF88

@ crab | Crab | 小螃蟹 | scuttle | Sideways is still a way forward. | 横着走，也是在往前走。
p bl 22 66
p tl 28 44
p t 50 40
p tr 72 44
p br 78 66
p b 50 76
p c1 6 26
p c2 22 12
p c3 78 12
p c4 94 26
f E8573F tl t b bl
f F06A4F t tr br b
f D9452F tl c1 c2
f D9452F tr c3 c4
L 42 41 40 28 1.4 E8573F
L 58 41 60 28 1.4 E8573F
c 40 27 3 FFFFFF
c 40 27 1.5 1A1A1A
c 60 27 3 FFFFFF
c 60 27 1.5 1A1A1A
Q 22 62 10 66 6 78 1.8 D9452F
Q 24 70 14 78 12 88 1.8 D9452F
Q 76 62 90 66 94 78 1.8 D9452F
Q 76 70 86 78 88 88 1.8 D9452F
q 44 58 50 62 56 58 1.2 7A1F14
l 12 18 16 24 1.2 FFFFFF99
l 88 18 84 24 1.2 FFFFFF99
"""
}
