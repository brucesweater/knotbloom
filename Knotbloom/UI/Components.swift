import SwiftUI

// MARK: - Glass

struct GlassPanel: ViewModifier {
    var radius: CGFloat = 26
    var tint: Color? = nil

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(tint.map { Glass.regular.tint($0.opacity(0.25)) } ?? .regular,
                                in: RoundedRectangle(cornerRadius: radius, style: .continuous))
        } else {
            content
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(.white.opacity(0.35), lineWidth: 0.8))
        }
    }
}

extension View {
    func glassPanel(radius: CGFloat = 26, tint: Color? = nil) -> some View { modifier(GlassPanel(radius: radius, tint: tint)) }

    /// Scales a little when pressed.
    func pressable() -> some View { buttonStyle(PressStyle()) }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct RoundIconButton: View {
    let icon: String
    let label: String
    var size: CGFloat = 46
    var enabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size * 0.4, weight: .semibold))
                .frame(width: size, height: size)
                .contentShape(Circle())
        }
        .pressable()
        .foregroundStyle(.primary)
        .glassPanel(radius: size / 2)
        .opacity(enabled ? 1 : 0.4)
        .disabled(!enabled)
        .accessibilityLabel(label)
    }
}

struct PillButton: View {
    let title: String
    var icon: String? = nil
    var prominent = false
    var tint: Color = .accentColor
    /// Text colour on a prominent fill; dark for light fills so the label stays readable.
    var label: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon { Image(systemName: icon) }
                Text(title)
            }
            .font(.system(size: 17, weight: .semibold, design: .rounded))
            .padding(.horizontal, 22)
            .frame(height: 50)
            .foregroundStyle(prominent ? label : Color.primary)
            .background {
                if prominent {
                    Capsule().fill(LinearGradient(colors: [tint, tint.opacity(0.8)], startPoint: .top, endPoint: .bottom))
                        .shadow(color: tint.opacity(0.4), radius: 10, y: 4)
                }
            }
            .contentShape(Capsule())
        }
        .pressable()
        .modifier(ConditionalGlass(enabled: !prominent))
    }
}

private struct ConditionalGlass: ViewModifier {
    let enabled: Bool
    func body(content: Content) -> some View {
        if enabled { content.glassPanel(radius: 25) } else { content }
    }
}

// MARK: - Type

extension Font {
    static func display(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
    static func ui(_ size: CGFloat, _ weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

// MARK: - Pictures

/// A picture drawn to fit its frame, optionally gently moving.
struct PictureThumb: View {
    let picture: Picture
    let world: World
    var animated = true
    var fill: CGFloat = 0.84
    private static let epoch = Date()

    var body: some View {
        if animated && !AppModel.shared.reduceMotion {
            TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
                canvas(ctx.date.timeIntervalSince(Self.epoch), weight: 1)
            }
        } else {
            canvas(0, weight: 0)
        }
    }

    private func canvas(_ t: Double, weight: CGFloat) -> some View {
        Canvas { g, size in
            let b = picture.bounds
            let s = min(size.width / max(b.width, 1), size.height / max(b.height, 1)) * fill
            let tf = PicTransform(center: CGPoint(x: size.width / 2, y: size.height / 2), picCenter: b.center, scale: s)
            var o = PictureRenderer.Options()
            o.animWeight = weight
            PictureRenderer.draw(picture, style: world.style, world: world, in: g, transform: tf, time: t, options: o)
        }
    }
}

/// A small trefoil knot, slowly turning — stands in for a picture nobody has untangled yet.
struct KnotGlyph: View {
    var color: Color
    var lineWidth: CGFloat = 3
    var spinning = true
    private static let epoch = Date()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: !spinning)) { ctx in
            Canvas { g, size in
                let t = ctx.date.timeIntervalSince(Self.epoch)
                let r = min(size.width, size.height) / 6.6
                let c = CGPoint(x: size.width / 2, y: size.height / 2)
                var p = Path()
                let rot = spinning ? t * 0.4 : 0
                for k in 0...120 {
                    let u = Double(k) / 120 * 2 * .pi
                    let x = sin(u) + 2 * sin(2 * u), y = cos(u) - 2 * cos(2 * u)
                    let xr = x * cos(rot) - y * sin(rot), yr = x * sin(rot) + y * cos(rot)
                    let q = CGPoint(x: c.x + CGFloat(xr) * r, y: c.y + CGFloat(yr) * r)
                    if k == 0 { p.move(to: q) } else { p.addLine(to: q) }
                }
                g.stroke(p, with: .color(color.opacity(0.25)), style: Paint.round(lineWidth * 2.6))
                g.stroke(p, with: .color(color), style: Paint.round(lineWidth))
            }
        }
    }
}

/// Small confirmation that floats up and fades.
struct Toast: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.ui(15, .semibold))
            .padding(.horizontal, 18).padding(.vertical, 12)
            .glassPanel(radius: 20)
    }
}

// MARK: - Safe area

/// Full-screen content that still knows the safe-area insets: the outer reader respects the
/// safe area (so it can report the insets) and the inner one ignores it.
struct FullScreenReader<Content: View>: View {
    @ViewBuilder let content: (CGSize, EdgeInsets) -> Content

    var body: some View {
        GeometryReader { outer in
            let safe = outer.safeAreaInsets
            GeometryReader { inner in
                content(inner.size, safe)
            }
            .ignoresSafeArea()
        }
    }
}
