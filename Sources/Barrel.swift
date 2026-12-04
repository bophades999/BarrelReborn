import SwiftUI

@main struct BarrelReborn: App {
    var body: some Scene { WindowGroup { Home() } }
}
struct Home: View {
    @State private var page = 0
    @State private var drag: CGFloat = 0
    @State private var effect = "Cube"
    @State private var speed = 0.35
    @State private var intensity = 1.0
    @State private var randomEffect = "Cube"
    let effects = ["Cube", "Inside Cube", "Roll", "Cylinder", "Carousel", "Vortex", "Scatter", "Flip", "Shrink", "Wave"]
    let icons = ["camera.fill", "photo.fill", "music.note", "calendar", "clock.fill", "map.fill", "cloud.sun.fill", "envelope.fill", "book.fill", "gamecontroller.fill", "gearshape.fill", "star.fill"]
    let colors: [Color] = [.blue,.purple,.pink,.orange,.green,.teal]
    var body: some View {
        VStack(spacing: 16) {
            Text("Barrel Reborn").font(.largeTitle.bold())
            Text("Home Screen animation preview").font(.caption)
            GeometryReader { geo in
                let w = max(geo.size.width, 1)
                ZStack {
                    ForEach(0..<3) { p in
                        let x = CGFloat(p-page) + drag/w
                        if abs(x) < 1.6 {
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 24) {
                                ForEach(0..<12) { i in
                                    VStack(spacing: 5) {
                                        Image(systemName: icons[(i+p*3)%12]).font(.system(size: 26)).frame(width: 56,height: 56).background(colors[(i+p)%6], in: RoundedRectangle(cornerRadius: 14))
                                        Text("App \(p*12+i+1)").font(.caption2)
                                    }.foregroundStyle(.white)
                                    .rotationEffect(.degrees(active == "Scatter" ? Double(x)*Double(i%4-2)*25*intensity : 0))
                                    .offset(y: active == "Wave" ? sin(Double(i)*0.7+Double(x)*3)*Double(x)*35*intensity : 0)
                                }
                            }.padding(12)
                            .rotation3DEffect(.degrees(angle(x)), axis: (x: 0,y: 1,z: 0), perspective: 0.5)
                            .rotationEffect(.degrees(active == "Roll" || active == "Vortex" ? Double(x)*120*intensity : 0))
                            .scaleEffect(active == "Shrink" || active == "Vortex" || active == "Carousel" ? max(0.35,1-abs(x)*0.5*intensity) : 1)
                            .offset(x: x*w)
                            .opacity(max(0,1-abs(x)*0.65))
                        }
                    }
                }.frame(maxWidth: .infinity,maxHeight: .infinity)
                .background(LinearGradient(colors: [.indigo,.black], startPoint: .topLeading,endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .contentShape(Rectangle())
                .gesture(DragGesture().onChanged { v in
                    if drag == 0 && effect == "Random" { randomEffect = effects.randomElement() ?? "Cube" }
                    drag = v.translation.width
                }.onEnded { v in
                    withAnimation(.easeOut(duration: speed)) {
                        if v.translation.width < -w*0.18 { page = min(2,page+1) }
                        if v.translation.width > w*0.18 { page = max(0,page-1) }
                        drag = 0
                    }
                })
            }
            HStack { ForEach(0..<3) { p in Circle().fill(p == page ? Color.primary : Color.secondary.opacity(0.3)).frame(width: 8,height: 8) } }
            Picker("Effect", selection: $effect) { ForEach(effects + ["Random"], id: \.self) { Text($0) } }.pickerStyle(.menu)
            HStack { Text("Duration"); Slider(value: $speed,in: 0.15...0.8) }
            HStack { Text("Intensity"); Slider(value: $intensity,in: 0.2...1.5) }
            Text("Swipe the preview • No system Home Screen changes").font(.caption2).foregroundStyle(.secondary)
        }.padding()
    }
    var active: String { effect == "Random" ? randomEffect : effect }
    func angle(_ x: CGFloat) -> Double {
        let factor: Double
        switch active { case "Cube": factor = 85; case "Inside Cube": factor = -85; case "Cylinder": factor = 55; case "Carousel": factor = -45; case "Flip": factor = 160; default: factor = 0 }
        return Double(x)*factor*intensity
    }
}
