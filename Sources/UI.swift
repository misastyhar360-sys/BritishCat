import SwiftUI
import SceneKit

@main
struct BritishCat3DApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView().ignoresSafeArea().statusBarHidden(true)
        }
    }
}

struct ContentView: View {
    @StateObject private var game = GameController()
    @State private var showShop = false
    var body: some View {
        ZStack {
            SceneView(scene: game.scene, pointOfView: game.cameraNode, options: [.rendersContinuously], delegate: game)
                .ignoresSafeArea()
            VStack {
                HStack {
                    Text("💰 $\(game.money)")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .background(.ultraThinMaterial).cornerRadius(14)
                    Spacer()
                    Button(action: { showShop.toggle() }) {
                        Text("🎨 Скины").font(.headline)
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .background(Color.orange).foregroundColor(.white).cornerRadius(14)
                    }
                }
                .padding(.horizontal, 24).padding(.top, 16)
                Spacer()
                HStack(alignment: .bottom) {
                    JoystickView(direction: $game.moveInput).padding(.leading, 30).padding(.bottom, 20)
                    Spacer()
                    VStack(spacing: 14) {
                        if game.canEnterCar || game.isDriving {
                            Button(action: { game.toggleCar() }) {
                                Text(game.isDriving ? "🚪 Выйти" : "🏎️ Сесть в тачку").font(.headline)
                                    .padding(.horizontal, 16).padding(.vertical, 10)
                                    .background(Color.blue).foregroundColor(.white).cornerRadius(12)
                            }
                        }
                        HStack(spacing: 16) {
                            Button(action: { game.fireWeapon() }) {
                                Text("💥 Огонь").font(.headline).frame(width: 90, height: 55)
                                    .background(Color.red).foregroundColor(.white).cornerRadius(16)
                            }
                            Button(action: { game.jump() }) {
                                Text("⬆️ Прыжок").font(.headline).frame(width: 90, height: 55)
                                    .background(Color.green).foregroundColor(.white).cornerRadius(16)
                            }
                        }
                    }
                    .padding(.trailing, 30).padding(.bottom, 20)
                }
            }
            if showShop { ShopOverlay(game: game, isPresented: $showShop) }
        }
    }
}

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
    let cats: [(String, UIColor, Int)] = [("Британец", .gray, 0), ("Рыжий", .orange, 50), ("Чёрный", .black, 100), ("Золотой", .yellow, 250)]
    let cars: [(String, UIColor, Int)] = [("Красная", .red, 0), ("Синяя", .cyan, 80), ("Зелёная", .green, 150)]
    var body: some View {
        VStack(spacing: 14) {
            Text("Магазин ($\(game.money))").font(.title2.bold())
            HStack(spacing: 20) {
                VStack(alignment: .leading) {
                    Text("Кот:").font(.headline)
                    ForEach(cats, id: \.0) { s in
                        Button("\(s.0) ($\(s.2))") { if game.money >= s.2 { game.money -= s.2; game.setCatColor(s.1) } }.buttonStyle(.borderedProminent)
                    }
                }
                VStack(alignment: .leading) {
                    Text("Тачка:").font(.headline)
                    ForEach(cars, id: \.0) { s in
                        Button("\(s.0) ($\(s.2))") { if game.money >= s.2 { game.money -= s.2; game.setCarColor(s.1) } }.buttonStyle(.borderedProminent)
                    }
                }
            }
            Button("Закрыть") { isPresented = false }.buttonStyle(.bordered)
        }.padding(24).background(.regularMaterial).cornerRadius(20)
    }
}

