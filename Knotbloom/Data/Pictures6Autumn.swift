// World 6 · Autumn Wood · stained glass.

extension PictureSource {
    static let autumn = """
@ pumpkin | Pumpkin | 南瓜 | breathe | Grown slow and round, ready for soup and stories. | 慢慢长圆了，准备好煮汤，也准备好听故事。
p t 50 26
p l1 26 24
p l2 6 48
p l3 14 80
p b 50 92
p r3 86 80
p r2 94 48
p r1 74 24
p il 34 58
p ir 66 58
f E87C1E t l1 l2 il
f F28C28 il l2 l3 b
f F7A94B t il b ir
f E87C1E t ir r2 r1
f F28C28 ir b r3 r2
g 6D4C2E 46 26 54 26 56 12 52 6 47 12
g 6E9E3C 55 14 70 6 66 18
q 54 12 62 2 68 8 1 6E9E3C

@ acorn | Acorn | 橡果 | bob | A whole oak tree, curled up and dreaming. | 一整棵橡树，蜷成一团在做梦。
p cl 10 42
p ctl 22 20
p ct 50 12
p ctr 78 20
p cr 90 42
p nr 76 42
p nl 24 42
p sl 28 72
p sr 72 72
p bt 50 96
f 8B5A2B cl ctl nl
f A0693A ctl ct ctr nr nl
f 8B5A2B ctr cr nr
f D9A05B nl nr bt
f C98A46 nl bt sl
f B87A3A nr sr bt
l 50 12 53 3 2.4 6D4C2E
l 30 26 40 38 0.8 6D4524
l 44 18 50 38 0.8 6D4524
l 58 18 56 38 0.8 6D4524
l 70 24 64 38 0.8 6D4524
c 44 56 3 F2C58A

@ maple | Maple Leaf | 枫叶 | bob | It reddened slowly, then let go gently. | 它慢慢红了，然后轻轻放手。
p c 50 50
p t 50 4
p ur 92 26
p lr 82 76
p ll 18 76
p ul 8 26
p n1 36 28
p n2 64 28
p n3 72 52
p n4 50 74
p n5 28 52
f E8562A n5 ul n1 c
f F07A2E n1 t n2 c
f E8562A n2 ur n3 c
f D9381E n3 lr n4 c
f D9381E n4 ll n5 c
L 50 74 50 99 2.2 7A2E12
l 50 50 50 10 0.8 F9C18A
l 50 50 86 28 0.8 F9C18A
l 50 50 14 28 0.8 F9C18A
l 50 50 78 72 0.8 F9C18A
l 50 50 22 72 0.8 F9C18A

@ owl | Owl | 猫头鹰 | breathe | It stays up late so you can sleep. | 它熬夜守着，好让你安心睡。
p el 14 6
p ht 50 18
p er 86 6
p l 8 46
p r 92 46
p fc 50 48
p wl 30 66
p wr 70 66
p bl 16 86
p br 84 86
p b 50 96
f 8D6E4F el ht fc l
f 9C7B5A ht er r fc
f 7A5C40 l fc wl
f 7A5C40 fc r wr
f E8D5B0 fc wr b wl
f 6B4F36 l wl b bl
f 6B4F36 r br b wr
G 5D4037 0 94 100 92 100 98 0 99
c 33 40 9 FFF3D6
c 67 40 9 FFF3D6
c 33 40 4.5 2B1D10
c 67 40 4.5 2B1D10
c 31.5 38.5 1.4 FFFFFF
c 65.5 38.5 1.4 FFFFFF
g E8A23A 46 48 54 48 50 56
q 44 68 46 71 48 68 0.9 B89A70
q 52 68 54 71 56 68 0.9 B89A70
q 48 78 50 81 52 78 0.9 B89A70
c 42 96 2 E8A23A
c 58 96 2 E8A23A

@ hedgehog | Hedgehog | 刺猬 | breathe | Prickly outside, soft as moss within. | 外面扎扎的，里面软得像青苔。
p n 96 68
p f 76 46
p c 80 82
p s1 70 20
p v1 62 34
p s2 50 8
p v2 42 28
p s3 28 14
p v3 24 38
p s4 6 34
p bb 6 72
p b 42 88
f F2D3A8 n f c
f 8C6239 f s1 v1
f 7A5230 v1 s2 v2
f 8C6239 v2 s3 v3
f 7A5230 v3 s4 bb
f A67C4A f v1 b c
f 9E7445 v1 v2 b
f 94693C v2 v3 bb b
c 82 60 1.8 2B1D10
c 96 68 2.2 2B1D10
c 80 68 2.4 F7B08A
c 40 10 5 D9381E
l 40 5 41 1 1 5D4037
c 60 90 2 6B4F36
c 74 88 2 6B4F36

@ squirrel | Squirrel | 松鼠 | breathe | Saving a little for later — the wisest kind of happy. | 存一点留到以后——最聪明的那种快乐。
p h 62 14
p n 90 30
p c 78 42
p bk 50 44
p ch 74 62
p f 78 92
p b 46 92
p to1 16 84
p to2 4 50
p to3 14 16
p tt 34 6
p ti 32 42
f E07B39 h n c bk
f D9702E bk c ch b
f FFE0B8 ch f b
f E8894A b to1 ti bk
f D9702E to1 to2 ti
f F09A5A to2 to3 tt ti
G E07B39 62 18 68 2 74 18
c 76 24 1.8 2B1D10
c 90 30 1.6 2B1D10
c 84 56 4.2 B87A3A
g 8B5A2B 79 53 89 53 84 49

@ fox | Fox | 狐狸 | breathe | Quiet paws, curious heart, a tail like a sunset. | 安静的爪子，好奇的心，尾巴像一抹晚霞。
p el 10 4
p er 90 4
p eil 34 22
p eir 66 22
p cl 4 44
p cr 96 44
p ml 22 58
p mr 78 58
p s 50 86
p ct 50 32
p zl 38 56
p zr 62 56
p nb 50 62
f E8702A el eil cl
f E8702A er cr eir
f F28C3C eil eir ct
f F07D33 eil ct zl ml cl
f F07D33 eir cr mr zr ct
f FBE9D4 ct zr nb zl
f FFF6EA ml zl nb s
f FFF6EA zr mr s nb
f F5E3CF cl ml s
f F5E3CF mr cr s
g 4A2A1A 14 10 30 22 18 32
g 4A2A1A 86 10 70 22 82 32
c 34 44 2.4 2B1D10
c 66 44 2.4 2B1D10
c 50 83 3 2B1D10

@ house | Mushroom House | 蘑菇屋 | breathe | Someone small lives here, and the kettle is on. | 这里住着一位小小的居民，水壶正烧着。
p el 2 50
p c1 14 22
p ct 50 6
p c2 86 22
p er 98 50
p sr 72 50
p sl 28 50
p cc 50 34
p bl 26 96
p dl 42 96
p dt 50 70
p dr 58 96
p br 74 96
f D93B2B el c1 cc sl
f E54C3A c1 ct cc
f D93B2B ct c2 cc
f E54C3A c2 er sr cc
f C2321F sl cc sr
f F3E2C5 sl sr dt
f EAD5B2 sl dt dl bl
f EAD5B2 sr br dr dt
f 8B5A2B dl dt dr
G 7CB342 16 99 84 99 80 95 20 95
c 22 36 3.5 FFF6E8
c 46 18 4 FFF6E8
c 76 34 3 FFF6E8
c 62 22 2.2 FFF6E8
c 36 62 4 FFD36B
o 36 62 4 1 8B5A2B
c 54 86 1 E8B04B
"""
}
