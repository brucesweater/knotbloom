// World 8 · Snow Cabin · frost.

extension PictureSource {
    static let snow = """
@ mitten | Mitten | 手套 | bob | Knitted with patience, warm as a held hand. | 一针一线织成，暖得像被牵着的手。
p cl 24 98
p cr 70 98
p ctl 24 80
p ctr 70 80
p hl1 18 50
p hl2 22 20
p ht 44 6
p hr1 66 14
p hr2 72 40
p tt 94 38
p tb 76 64
p c 46 46
f F2EEE8 ctl ctr cr cl
f D9454B ctl hl1 c
f E85A5F hl1 hl2 c
f D9454B hl2 ht c
f E85A5F ht hr1 c
f D9454B hr1 hr2 c
f C93C42 hr2 tt tb
f E85A5F hr2 tb c
f D9454B tb ctr c
f E85A5F ctr ctl c
o 46 46 6 1.2 FFFFFF
l 46 36 46 56 1 FFFFFF
l 37 41 55 51 1 FFFFFF
l 37 51 55 41 1 FFFFFF
l 30 84 30 96 1 D8D2C8
l 38 84 38 96 1 D8D2C8
l 46 84 46 96 1 D8D2C8
l 54 84 54 96 1 D8D2C8
l 62 84 62 96 1 D8D2C8

@ pinetree | Pine Tree | 松树 | sway | Evergreen — it remembers summer for all of us. | 四季常青——它替我们记住了夏天。
p t 50 6
p l1 30 32
p r1 70 32
p s1 50 32
p l2 18 58
p r2 82 58
p s2 50 58
p l3 6 86
p r3 94 86
p tl 44 86
p tr 56 86
p tbl 44 98
p tbr 56 98
f 2E7D5B t l1 s1
f 3A9A6E t s1 r1
f 2E7D5B l1 s1 s2 l2
f 3A9A6E s1 r1 r2 s2
f 2E7D5B l2 s2 tl l3
f 348C64 s2 tr tl
f 3A9A6E s2 r2 r3 tr
f 6D4C3D tl tr tbr tbl
g FFFFFFDD 30 32 40 28 50 30 60 28 70 32 60 34 50 33 40 34
g FFFFFFDD 18 58 32 54 50 56 68 54 82 58 66 60 50 59 34 60
g FFE066 50 0 52 4 56 5 52 7 53 11 50 9 47 11 48 7 44 5 48 4
c 36 44 2 E85A5F
c 62 50 2 FFD36B
c 30 72 2 FFD36B
c 66 76 2 E85A5F
c 50 68 2 7CC6FF

@ snowflake | Snowflake | 雪花 | spin | No two alike — just like you. | 没有两片一样——就像你。
p c 50 50
p t0 50 4
p t1 89.8 27
p t2 89.8 73
p t3 50 96
p t4 10.2 73
p t5 10.2 27
p i0 58 36.1
p i1 66 50
p i2 58 63.9
p i3 42 63.9
p i4 34 50
p i5 42 36.1
f D6F0FF i5 t0 i0 c
f B8E2FF i0 t1 i1 c
f D6F0FF i1 t2 i2 c
f B8E2FF i2 t3 i3 c
f D6F0FF i3 t4 i4 c
f B8E2FF i4 t5 i5 c
l 50 20 56.9 14.2 1.2 FFFFFF
l 50 20 43.1 14.2 1.2 FFFFFF
l 76 35 84.5 38.1 1.2 FFFFFF
l 76 35 77.6 26.1 1.2 FFFFFF
l 76 65 77.6 73.9 1.2 FFFFFF
l 76 65 84.5 61.9 1.2 FFFFFF
l 50 80 43.1 85.8 1.2 FFFFFF
l 50 80 56.9 85.8 1.2 FFFFFF
l 24 65 15.5 61.9 1.2 FFFFFF
l 24 65 22.4 73.9 1.2 FFFFFF
l 24 35 22.4 26.1 1.2 FFFFFF
l 24 35 15.5 38.1 1.2 FFFFFF
c 50 50 3.5 FFFFFF

@ penguin | Penguin | 企鹅 | waddle | Waddling bravely through the snow, one small step at a time. | 一小步一小步，勇敢地摇摇摆摆穿过雪地。
p ht 50 6
p hl 28 20
p hr 72 20
p wl 40 34
p wr 60 34
p sl 20 48
p sr 80 48
p fl 4 72
p fr 96 72
p bl 26 92
p br 74 92
p wbl 36 92
p wbr 64 92
f 2B3A55 hl ht hr wr wl
f F4F8FF wl wr wbr wbl
f 34466A hl wl wbl bl sl
f 34466A hr sr br wbr wr
f 26344D sl fl bl
f 26344D sr br fr
c 44 42 1.8 1E2638
c 56 42 1.8 1E2638
c 43.4 41.4 0.6 FFFFFF
c 55.4 41.4 0.6 FFFFFF
g FFB347 46 46 54 46 50 51
c 40 48 2.2 FFB3C1
c 60 48 2.2 FFB3C1
g E85A5F 36 56 64 56 63 61 37 61
g E85A5F 56 58 62 58 64 72 58 72
g FFB347 34 92 44 92 40 97
g FFB347 56 92 66 92 60 97

@ snowman | Snowman | 雪人 | bob | Built from mittens and laughter, it waves until spring. | 用手套和笑声堆成，它会一直挥手到春天。
p hA 38 20
p hB 50 12
p hC 62 20
p hD 62 36
p hE 38 36
p hc 50 26
p bR1 74 48
p bR2 80 68
p bR3 68 92
p bL3 32 92
p bL2 20 68
p bL1 26 48
p bc 50 64
f F7FBFF hA hB hc
f E8F2FC hB hC hc
f F7FBFF hC hD hc
f E8F2FC hD hE hc
f F7FBFF hE hA hc
f E8F2FC hD bR1 bc
f F7FBFF bR1 bR2 bc
f E8F2FC bR2 bR3 bc
f F7FBFF bR3 bL3 bc
f E8F2FC bL3 bL2 bc
f F7FBFF bL2 bL1 bc
f E8F2FC bL1 hE bc
f F7FBFF hE hD bc
L 26 50 8 36 1.6 6D4C3D
L 74 50 92 34 1.6 6D4C3D
L 12 40 8 32 1.2 6D4C3D
L 88 38 94 30 1.2 6D4C3D
g 2B3A55 34 16 66 16 66 19 34 19
g 2B3A55 40 16 60 16 58 2 42 2
g E85A5F 41 12 59 12 59 15 41 15
c 45 23 1.6 1E2638
c 55 23 1.6 1E2638
g FF8C3A 50 27 62 29 50 31
c 50 52 1.8 1E2638
c 50 64 1.8 1E2638
c 50 76 1.8 1E2638
g E85A5F 36 37 64 37 64 42 36 42
g E85A5F 56 40 62 40 64 54 58 54

@ polarbear | Polar Bear | 北极熊 | bob | Big, soft, and very good at hugs. | 大大的，软软的，特别会拥抱。
p n 97 50
p e 82 28
p hb 74 34
p c 86 62
p sh 60 26
p bk 34 26
p r 8 40
p bb 28 64
p bm 46 66
p bf 62 66
p bl 12 92
p bl2 26 92
p fl 64 94
p fl2 78 94
f F4F8FC n e hb c
f E6EEF6 hb sh bf c
f EEF4FA sh bk bm bf
f E2EAF2 bk r bb bm
f E6EEF6 r bl bl2 bb
f DDE6F0 bf c fl2 fl
G DCE8F5 0 92 100 92 100 99 0 99
c 86 40 1.6 1E2638
c 96 50 2.2 1E2638
g F7C6D9 80 30 83 26 85 31

@ cabin | Snow Cabin | 雪中小屋 | still | A warm window in the snow means someone is waiting for you. | 雪地里亮着的窗，是有人在等你。
p rl 4 44
p rt 50 10
p ch1 68 23.3
p ch2 78 30.7
p rr 96 44
p wl 12 44
p wr 88 44
p ct1 68 8
p ct2 78 8
p bl 12 94
p dl 56 94
p dtl 56 66
p dtr 74 66
p dr 74 94
p br 88 94
f F4F8FF rl rt wl
f E3EEF8 rt wr wl
f EAF2FB rt ch1 ch2 rr wr
f A0522D ch1 ct1 ct2 ch2
f 8B5A3C wl dtl dl bl
f 9C6644 wl wr dtr dtl
f 8B5A3C wr br dr dtr
f 5D3A24 dl dtl dtr dr
G EEF4FB 0 94 100 94 100 99 0 99
g FFD36B 20 56 40 56 40 74 20 74
l 30 56 30 74 1.2 8B5A3C
l 20 65 40 65 1.2 8B5A3C
o 65 76 3.4 1.4 3A9A6E
c 65 72.6 1 E85A5F
q 73 6 70 0 76 -4 1.2 FFFFFF99

@ reindeer | Reindeer | 驯鹿 | breathe | It knows the way home through the longest night. | 它认得回家的路，哪怕是最长的夜。
p fl 36 36
p ht 50 28
p fr 64 36
p c 50 56
p cl 32 62
p cr 68 62
p mm 50 74
p mb 50 94
p el 10 44
p er 90 44
p la1 28 16
p la2 18 2
p la3 8 20
p ra1 72 16
p ra2 82 2
p ra3 92 20
f B87A45 fl ht fr c
f A0693A fl c cl
f A0693A fr cr c
f C48A55 cl c mm
f C48A55 c cr mm
f E0BC94 cl mm mb
f E0BC94 mm cr mb
f 8B5A2B fl el cl
f 8B5A2B fr cr er
e fl la1
e la1 la2
e la1 la3
e fr ra1
e ra1 ra2
e ra1 ra3
L 36 36 28 16 2.6 E8D5B0
L 28 16 18 2 2.2 E8D5B0
L 28 16 8 20 2.2 E8D5B0
L 64 36 72 16 2.6 E8D5B0
L 72 16 82 2 2.2 E8D5B0
L 72 16 92 20 2.2 E8D5B0
g F2D9C0 14 44 30 52 30 58
g F2D9C0 86 44 70 52 70 58
c 41 52 2 2B1D10
c 59 52 2 2B1D10
c 40.4 51.4 0.6 FFFFFF
c 58.4 51.4 0.6 FFFFFF
c 50 88 4.6 3E2723
c 49 86.5 1.2 FFFFFF88
"""
}
