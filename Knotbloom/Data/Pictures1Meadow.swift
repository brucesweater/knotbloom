// World 1 · Dawn Meadow · watercolor. Format: see PictureParser.

enum PictureSource {}

extension PictureSource {
    static let meadow = """
@ leaf | Leaf | 新叶 | sway | The first green word of the morning. | 清晨说出的第一个绿色的字。
p t 52 6
p l 18 50
p r 82 44
p b 46 90
f 7CC47F t l b
f A3DA9C t b r
L 46 90 42 99 2.4 5E9B5A
q 48 62 38 54 28 52 1 D8F0D2
q 50 44 40 36 30 32 1 D8F0D2
q 49 58 60 50 70 46 1 E6F7E1
q 51 38 60 30 68 26 1 E6F7E1
c 64 30 2.2 FFFFFFCC

@ kite | Kite | 风筝 | bob | Held by one thread, it learns the whole wind. | 被一根线牵着，它学会了整片风。
p t 50 4
p l 16 34
p r 84 34
p b 50 76
p c 50 34
f FF8A7A t l c
f FFD27F t c r
f FFD27F l b c
f FF8A7A c b r
q 50 76 36 86 52 99 1.2 8D6E63
g FF8A7A 40 84 44 87 40 90
g FF8A7A 47 84 44 87 47 90
g 7FC8F8 44 91 47 94 44 97
g 7FC8F8 50 91 47 94 50 97

@ strawberry | Strawberry | 草莓 | bob | A whole summer, folded into one small heart. | 把整个夏天，折进一颗小小的心。
p t 50 24
p l 12 34
p r 88 34
p b 50 95
p c 50 54
f F25C5C t l c
f FF7070 t c r
f E84848 l b c
f F86262 c b r
g 5DBB63 26 30 34 18 44 26 50 12 56 26 66 18 74 30 60 34 50 30 40 34
l 50 16 53 6 2.4 4E8F4E
c 30 44 1.3 FFE9A8
c 44 40 1.3 FFE9A8
c 58 41 1.3 FFE9A8
c 70 45 1.3 FFE9A8
c 38 56 1.3 FFE9A8
c 52 60 1.3 FFE9A8
c 64 57 1.3 FFE9A8
c 44 72 1.3 FFE9A8
c 56 75 1.3 FFE9A8
c 50 86 1.3 FFE9A8

@ carrot | Carrot | 胡萝卜 | sway | Sweetness grows in the dark, too. | 甜，也可以在黑暗里长大。
p a 30 32
p m 50 28
p b 70 33
p tip 54 97
p la 24 4
p lb 64 3
f FF9F43 a m tip
f FFB566 m b tip
f 6BC46D a la m
f 89D987 m lb b
l 36 46 45 47 1.4 E07B1F
l 57 56 64 56 1.4 E07B1F
l 44 66 51 67 1.4 E07B1F
l 53 80 58 80 1.4 E07B1F
q 50 28 46 14 40 8 1.6 5DAA5F

@ snail | Snail | 蜗牛 | breathe | No hurry. Home comes along. | 不着急，家一直跟着。
p p1 18 66
p p2 16 36
p p3 40 14
p p4 68 22
p p5 72 56
p s 46 44
f D7A86E s p1 p2
f E8BD85 s p2 p3
f CF9B5E s p3 p4
f E2B37A s p4 p5
f C98F52 s p5 p1
G BFD39A 2 84 14 72 70 70 80 60 90 58 98 70 94 82 60 86
l 84 60 80 44 1.4 9DB574
l 90 59 94 44 1.4 9DB574
c 80 43 2 9DB574
c 94 43 2 9DB574
c 89 66 1.6 3A3A3A
q 92 72 94 74 96 72 1 3A3A3A
q 46 44 56 36 58 48 1.3 F6E3C6
q 58 48 50 60 38 52 1.3 F6E3C6

@ tulip | Tulip | 郁金香 | sway | It opens slowly, the way good days do. | 它慢慢打开，就像美好的日子那样。
p l 24 14
p m 50 4
p r 76 14
p br 70 50
p b 50 62
p bl 30 50
p c 50 32
f D9467A l m c
f E56A95 m r c
f F27FA6 l c b bl
f F795B5 c r br b
L 50 62 50 99 3 5FA35F
G 6DB86D 50 94 30 76 28 64 42 76
G 7BC77B 50 88 70 72 74 62 58 76

@ mushroom | Mushroom | 小蘑菇 | breathe | After the rain, it wore its best red hat. | 下过雨，它戴上了最漂亮的红帽子。
p l 6 56
p ql 20 22
p qr 80 22
p r 94 56
p sr 62 56
p sl 38 56
p br 64 94
p bl 36 94
f E74C3C l ql sl
f F0604D ql qr sr sl
f E74C3C qr r sr
f F5E6D3 sl sr br bl
c 24 42 4 FFF6E8
c 50 34 5 FFF6E8
c 74 42 3.5 FFF6E8
c 38 26 2.5 FFF6E8
c 44 72 1.6 4A3426
c 56 72 1.6 4A3426
q 47 77 50 80 53 77 1 4A3426
c 40 78 2.2 F8B4B4
c 60 78 2.2 F8B4B4

@ butterfly | Butterfly | 蝴蝶 | flap | Two small sails, and the whole sky for a sea. | 两片小小的帆，整片天空都是海。
p h 50 28
p c 50 74
p tl 8 10
p ml 30 50
p bl 16 88
p tr 92 10
p mr 70 50
p br 84 88
f FFB74D h tl ml
f FFD54F ml bl c
f FF9800 h ml c
f FFB74D h mr tr
f FFD54F mr c br
f FF9800 h c mr
g 5D4037 47 26 53 26 54 76 50 84 46 76
c 50 22 4 5D4037
q 49 19 42 8 36 5 1.2 5D4037
q 51 19 58 8 64 5 1.2 5D4037
c 24 24 4 FFF3E0
c 76 24 4 FFF3E0
c 28 72 3 FFF3E0
c 72 72 3 FFF3E0
"""
}
