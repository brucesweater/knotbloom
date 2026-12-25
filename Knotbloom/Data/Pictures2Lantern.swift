// World 2 · Lantern Town · paper-cut.

extension PictureSource {
    static let lantern = """
@ lantern | Lantern | 灯笼 | pendulum | A little fire that keeps the dark company. | 一盏小小的火，陪着黑夜。
p tl 34 20
p tr 66 20
p r 86 52
p br 66 84
p bl 34 84
p l 14 52
f D93636 l tl bl
f EE4D3F tl tr br bl
f D93636 tr r br
g E8B04B 30 13 70 13 66 20 34 20
g E8B04B 34 84 66 84 70 91 30 91
L 50 0 50 13 1.2 7A4A2A
l 50 91 50 99 1.8 E8B04B
l 46 91 44 98 1 E8B04B
l 54 91 56 98 1 E8B04B
c 50 52 8 FFD58A55

@ fan | Folding Fan | 折扇 | sway | Open it, and a cool breeze unfolds. | 轻轻展开，凉风也展开了。
p p 50 92
p a1 4 48
p a2 20 20
p a3 50 8
p a4 80 20
p a5 96 48
f C0392B p a1 a2
f F6E7CB p a2 a3
f C0392B p a3 a4
f F6E7CB p a4 a5
q 30 40 40 30 54 22 1.2 4E342E
c 38 32 2.4 F8BBD0
c 52 23 2.2 F8BBD0
c 44 28 1.6 FFFFFF
c 66 36 2 F8BBD0
L 50 92 50 99 2.6 6D4C41
c 50 92 2 E8B04B

@ umbrella | Paper Umbrella | 油纸伞 | sway | Rain taps a soft song on oiled paper. | 雨点在油纸上，敲一首轻轻的歌。
p t 50 8
p a 4 50
p b 22 44
p c 40 41
p d 60 41
p e 78 44
p f 96 50
f C94B4B t a b
f F2D7A7 t b c
f C94B4B t c d
f F2D7A7 t d e
f C94B4B t e f
L 50 41 50 90 2 6D4C41
L 50 90 50 97 2 6D4C41
q 50 96 49 99 44 97 2 6D4C41
l 50 8 50 2 1.6 6D4C41
c 22 44 1.4 7A2E2E
c 40 41 1.4 7A2E2E
c 60 41 1.4 7A2E2E
c 78 44 1.4 7A2E2E

@ bao | Bao | 包子 | breathe | Warm, round, and full of good news. | 热乎乎、圆滚滚，装满了好消息。
p l 8 76
p q1 14 48
p q2 30 30
p t 50 24
p q3 70 30
p q4 86 48
p r 92 76
p c 50 46
f FFF4E0 l q1 c
f FBEACB q1 q2 c
f FFF4E0 q2 t c
f FBEACB t q3 c
f FFF4E0 q3 q4 c
f FBEACB q4 r c
f FFF8EC r l c
G E9D8B8 0 78 100 78 92 86 8 86
c 40 62 2.2 3E2723
c 60 62 2.2 3E2723
q 46 66 50 70 54 66 1.2 3E2723
c 33 67 3 FFB3A7
c 67 67 3 FFB3A7
q 38 16 34 10 40 4 1.4 FFFFFF
q 62 16 58 10 64 4 1.4 FFFFFF

@ cat | Sleepy Cat | 打盹的猫 | breathe | Sun on the windowsill, a purr on repeat. | 窗台上的阳光，和一遍又一遍的呼噜。
p el 14 6
p il 38 26
p ir 62 26
p er 86 6
p cr 92 58
p b 50 90
p cl 8 58
p n 50 58
f F2A65A il ir n
f F7F3EE el il n cl
f EFE8E0 ir er cr n
f FBF8F4 cl n b
f F3EEE8 n cr b
g F7B5B5 18 14 32 28 22 38
g F7B5B5 82 14 68 28 78 38
q 30 50 36 54 42 50 1.6 3E2723
q 58 50 64 54 70 50 1.6 3E2723
g F48FB1 47 61 53 61 50 64
q 50 64 46 69 42 67 1.2 3E2723
q 50 64 54 69 58 67 1.2 3E2723
l 30 64 12 62 0.8 8D6E63
l 30 68 12 71 0.8 8D6E63
l 70 64 88 62 0.8 8D6E63
l 70 68 88 71 0.8 8D6E63
q 32 84 50 95 68 84 2.2 D93636
c 50 92 3 E8B04B

@ koi | Koi | 锦鲤 | swim | A flash of red beneath the lily pads — luck swims by. | 睡莲下一抹红——好运游过来了。
p h 94 50
p t1 72 32
p t2 44 30
p j 22 48
p b2 44 66
p b1 72 68
p tt 4 26
p tb 6 74
f E8573F h t1 b1
f F8F4EE t1 t2 b2 b1
f F05A3C t2 j b2
f FFAD8A j tt tb
G F05A3C 50 31 60 20 66 32
G FFC2A6 60 67 54 82 68 70
c 82 46 2 2B2B2B
q 92 54 96 60 92 64 0.8 C9573F
c 56 44 5 F05A3C
c 64 56 3.5 F05A3C

@ teapot | Teapot | 茶壶 | bob | Pour slowly. The afternoon can wait. | 慢慢倒，下午可以等一等。
p kn 50 16
p lt 36 30
p rt 64 30
p l 16 54
p r 82 52
p sp 98 30
p sb 84 68
p br 72 86
p bl 28 86
f 7FB7A4 kn lt rt
f 9ED0BE l lt bl
f B5DFCF lt rt br bl
f 9ED0BE rt r sb br
f 8CC5B1 r sp sb
Q 20 44 2 58 24 78 3 7FB7A4
c 50 13 3 7FB7A4
o 50 60 9 1.2 FFFFFF
c 50 60 2 FFFFFF
q 98 26 94 18 99 10 1.2 FFFFFF

@ pavilion | Pavilion | 小亭 | still | Come in from the rain; the tea is still warm. | 进来躲躲雨吧，茶还热着。
p a 36 12
p b 64 12
p el 2 36
p er 98 36
p cl 24 46
p cr 76 46
p bl 24 92
p br 76 92
p d 50 64
f 34536E a b cr cl
f 2B465D el a cl
f 2B465D b er cr
f B83227 cl cr d
f C93D30 cl d bl
f C93D30 d cr br
f D14A3A bl d br
g 7A1F18 43 72 57 72 57 92 43 92
c 50 9 2.4 E8B04B
l 30 46 30 53 0.8 E8B04B
c 30 56 3 FF6F4F
l 70 46 70 53 0.8 E8B04B
c 70 56 3 FF6F4F
G 8E8478 16 92 84 92 90 99 10 99
"""
}
