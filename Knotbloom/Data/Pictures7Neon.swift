// World 7 · Neon Rain · neon.

extension PictureSource {
    static let neon = """
@ boba | Bubble Tea | 珍珠奶茶 | bob | Sweet, slow sips on a rainy night. | 雨夜里，慢慢地啜一口甜。
p tl 22 34
p tr 78 34
p ml 25 56
p mr 75 56
p pl 28 78
p pr 72 78
p bl 31 96
p br 69 96
p ld1 26 24
p ldt 50 16
p ld2 74 24
f FF6EC7 tl ld1 ldt ld2 tr
f FFE3F1 tl tr mr
f FFD6EA tl mr ml
f D69C6B ml mr pr
f C98B5E ml pr pl
f 4A3550 pl pr br
f 3B2A3F pl br bl
g 7CF5FF 53 18 59 18 64 0 58 0
c 38 88 2.6 1E1428
c 50 90 2.6 1E1428
c 62 88 2.6 1E1428
c 44 84 2.2 1E1428
c 56 84 2.2 1E1428
c 42 66 1.5 3B2A3F
c 58 66 1.5 3B2A3F
q 47 70 50 72 53 70 1 3B2A3F

@ icecream | Ice Cream | 冰淇淋 | bob | Two scoops of happy, melting into a smile. | 两球快乐，融化成一个笑。
p tl 26 58
p cm 50 58
p tr 74 58
p ct 50 98
p a 16 46
p b 30 32
p c 70 32
p d 84 46
p e 32 16
p f 50 8
p g 68 16
f E8B26A tl cm ct
f D9A055 cm tr ct
f FF8FC8 tl a b cm
f FF6EB4 b c cm
f FF8FC8 cm c d tr
f 7CF5D8 b e f
f 5EE6C4 b f c
f 7CF5D8 f g c
c 50 5 3.5 FF3B6B
l 50 2 53 0 0.8 2E7D32
l 36 64 58 86 0.8 B07A3A
l 64 64 42 86 0.8 B07A3A
l 40 22 43 24 1 FFE66E
l 58 22 56 25 1 6FF3FF
l 26 46 29 44 1 FFE66E
l 66 44 69 46 1 FFFFFF
c 44 44 1.5 3B2A3F
c 56 44 1.5 3B2A3F
q 47 48 50 50 53 48 1 3B2A3F

@ coffee | Coffee | 咖啡 | breathe | Warm hands, a quiet window, nowhere to be. | 暖暖的手，安静的窗，哪儿也不用去。
p tl 18 30
p tm1 46 24
p tr 74 30
p tm2 46 36
p ml 21 56
p mr 71 56
p bl 26 84
p br 66 84
p sl 4 84
p sr 92 84
p sb1 16 94
p sb2 80 94
f 8B5A3C tl tm1 tr tm2
f 7CF5FF tl tm2 tr mr ml
f 5EDCF0 ml mr br bl
f FF8FD3 sl bl sb1
f FF6EC7 bl br sb2 sb1
f FF8FD3 br sr sb2
O 80 52 11 4.5 7CF5FF
g FFE3C2 42 29 44 27 46 29 48 27 50 29 46 33
q 34 20 30 12 36 4 1.2 FFFFFF99
q 48 18 44 10 50 2 1.2 FFFFFF99
q 62 20 58 12 64 4 1.2 FFFFFF99

@ cactus | Cactus | 仙人掌 | sway | It asks for very little and still finds a way to bloom. | 它要得很少，却仍然开出花来。
p pl 28 72
p bl 42 72
p br 58 72
p pr 72 72
p pbr 64 98
p pbl 36 98
p l2 42 54
p r2 58 46
p l1 42 38
p r1 58 30
p tt 50 10
p la 20 22
p ra 82 16
f FF7A59 pl bl pbl
f FF9466 bl br pbr pbl
f FF7A59 br pr pbr
f 3DDC97 bl l2 r2 br
f 2BC584 l2 l1 r1 r2
f 52E6A6 l1 tt r1
f 2BC584 l2 la l1
f 2BC584 r2 r1 ra
c 50 9 3.4 FF6EC7
c 46 8 2.2 FF8FD3
c 54 8 2.2 FF8FD3
c 46 62 1.5 0F3D2A
c 54 62 1.5 0F3D2A
q 47 66 50 68 53 66 1 0F3D2A
l 42 30 39 29 0.7 E8FFF4
l 58 40 61 39 0.7 E8FFF4
l 30 28 28 26 0.7 E8FFF4
l 72 22 74 20 0.7 E8FFF4

@ headphones | Headphones | 耳机 | breathe | Your favorite song, and the rain keeping time. | 最喜欢的歌，和雨声一起打着拍子。
p b1 14 34
p b2 30 12
p b3 50 6
p b4 70 12
p b5 86 34
p lt 20 50
p lo 4 62
p lb 16 94
p li 32 80
p rt 80 50
p ro 96 62
p rb 84 94
p ri 68 80
f FF6EC7 lt lo lb
f E055B0 lt lb li
f FF6EC7 rt rb ro
f E055B0 rt ri rb
e lt b1
e b1 b2
e b2 b3
e b3 b4
e b4 b5
e b5 rt
L 20 50 14 34 4 B57CFF
L 14 34 30 12 4 B57CFF
L 30 12 50 6 4 B57CFF
L 50 6 70 12 4 B57CFF
L 70 12 86 34 4 B57CFF
L 86 34 80 50 4 B57CFF
c 50 44 3 FFE66E
l 53 44 53 30 1 FFE66E
l 53 30 58 32 1 FFE66E
c 40 58 2.4 FFE66E
l 42.4 58 42.4 46 1 FFE66E

@ ramen | Ramen | 拉面 | breathe | A big warm bowl to end a long day. | 一大碗热乎乎的，结束漫长的一天。
p rl 4 50
p bt 30 40
p nb1 62 50
p nb2 80 50
p rr 96 50
p mr 88 70
p br 70 90
p bl 30 90
p ml 12 70
p nt1 66 22
p nt2 84 26
p fl 36 98
p fr 64 98
f F2C46D rl bt nb1
f FF5A6E rl nb1 ml
f FF7385 nb1 nb2 mr ml
f FF5A6E nb2 rr mr
f FF4A60 ml mr br bl
f E83A52 bl br fr fl
f 2B4A3A nb1 nt1 nt2 nb2
c 30 44 5 FFF6E0
c 30 44 2.6 FFB020
c 46 46 3.4 FFFFFF
q 44 46 46 44 48 46 0.8 FF6EC7
l 40 34 96 6 1.6 E8B26A
l 46 36 98 14 1.6 E8B26A
q 14 30 10 22 16 14 1.2 FFFFFF99
q 26 30 22 22 28 14 1.2 FFFFFF99

@ nightcat | Night Cat | 夜猫 | breathe | It watches the rain from the sill, purring along. | 它在窗台上看雨，跟着轻轻打呼噜。
p e1 58 4
p e2 78 6
p ht 68 18
p hl 52 24
p n 86 28
p c 76 38
p nk 54 40
p ch 74 58
p fp 72 96
p bb 30 96
p r 20 72
p b 36 48
p tt 4 58
p tm 8 88
f 8A6CF0 hl e1 ht
f 8A6CF0 ht e2 n
f A78BFF hl ht n c nk
f 9D7CFF nk c ch b
f 7B5CE6 b ch fp bb r
f B39BFF r bb tm tt
c 74 26 2.2 7CF5FF
c 74 26 1 FFFFFF
l 80 32 96 30 0.6 FFFFFF88
l 80 34 96 36 0.6 FFFFFF88
l 56 42 76 40 1.8 FF6EC7
c 66 43 1.8 FFE66E

@ cassette | Cassette | 磁带 | still | Rewind to the part where everything felt easy. | 倒带回到，一切都很轻松的那一段。
p o1 4 20
p o2 96 20
p o3 96 84
p o4 4 84
p w1 24 36
p wm1 50 36
p w2 76 36
p w3 76 58
p wm2 50 58
p w4 24 58
p q1 30 70
p q2 70 70
p t1 22 84
p t2 78 84
f FF6EC7 o1 o2 w2 wm1 w1
f 6E5AE6 o1 w1 w4 q1 t1 o4
f 6E5AE6 o2 o3 t2 q2 w3 w2
f 1C1830 w1 wm1 wm2 w4
f 1C1830 wm1 w2 w3 wm2
f 8A7CF0 w4 wm2 w3 q2 q1
f 5A4AD0 q1 q2 t2 t1
o 37 47 6 1.6 7CF5FF
o 63 47 6 1.6 7CF5FF
l 37 41 37 53 0.8 7CF5FF
l 31 47 43 47 0.8 7CF5FF
l 63 41 63 53 0.8 7CF5FF
l 57 47 69 47 0.8 7CF5FF
l 12 27 88 27 1.2 FFFFFF88
c 8 24 1 FFFFFF
c 92 24 1 FFFFFF
c 8 80 1 FFFFFF
c 92 80 1 FFFFFF
"""
}
