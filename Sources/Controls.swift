import SwiftUI

struct JoystickView: View {
    @Binding var direction: CGPoint
    @State private var dragOffset: CGSize = .zero
    var body: some View {
        ZStack {
            Circle().fill(Color.white.opacity(0.2)).frame(width: 110, height: 110)
            Circle().fill(Color.white.opacity(0.7)).frame(width: 45, height: 45).offset(dragOffset)
                .gesture(DragGesture().onChanged { v in
                    let r: CGFloat = 35
                    let d = hypot(v.translation.width, v.translation.height)
                    dragOffset = d > r ? CGSize(width: v.translation.width / d * r, height: v.translation.height / d * r) : v.translation
                    direction = CGPoint(x: dragOffset.width / r, y: dragOffset.height / r)
                }.onEnded { _ in dragOffset = .zero; direction = .zero })
        }
    }
}

struct ShopOverlay: View {
    @ObservedObject var game: GameController
    @Binding var isPresented: Bool
    let cats: [(String, UIColor, Int)] = [("Британец", .gray, 0), ("Рыжий кот", .orange, 50), ("Золотой кот", .yellow, 250)]
    let cars: [(String, UIColor, Int)] = [("Красная", .red, 0), ("Синяя", .cyan, 80), ("Зелёная", .green, 150)]
    let guns: [(String, Int, Int)] = [("🚀 Гранатомёт", 0, 0), ("🔥 Огнемёт", 1, 150), ("🌀 Грави-пушка", 2, 300)]
    var body: some View {
        VStack(spacing: 12) {
            Text("Персонажи и Магазин ($\(game.money))").font(.title2.bold())
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading) {
                    Text("Персонаж:").font(.headline)
                    Button("🐕 Цвергпинчер (Бесплатно)") { game.selectPet(dog: true) }.buttonStyle(.borderedProminent).tint(.brown)
                    ForEach(cats, id: \.0) { s in
                        Button("🐈 \(s.0) ($\(s.2))") { if game.money >= s.2 { game.money -= s.2; game.setCatColor(s.1) } }.buttonStyle(.borderedProminent)
                    }
                }
                VStack(alignment: .leading) {
                    Text("Тачка:").font(.headline)
                    ForEach(cars, id: \.0) { s in
                        Button("\(s.0) ($\(s.2))") { if game.money >= s.2 { game.money -= s.2; game.setCarColor(s.1) } }.buttonStyle(.borderedProminent)
                    }
                }
                VStack(alignment: .leading) {
                    Text("Оружие:").font(.headline)
                    ForEach(guns, id: \.0) { g in
                        Button("\(g.0) ($\(g.2))") { if game.money >= g.2 { game.money -= g.2; game.weaponType = g.1 } }.buttonStyle(.borderedProminent)
                    }
                }
            }
            Button("Закрыть") { isPresented = false }.buttonStyle(.bordered)
        }.padding(20).background(.regularMaterial).cornerRadius(20)
    }
}
