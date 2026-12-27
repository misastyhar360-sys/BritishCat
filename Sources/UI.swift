import SwiftUI
import SceneKit

class GameController: NSObject, ObservableObject, SCNSceneRendererDelegate, SCNPhysicsContactDelegate {
    let scene = SCNScene()
    let cameraNode = SCNNode()
    let catNode = SCNNode()
    var catMats: [SCNMaterial] = []
    let carNode = SCNNode()
    var carMat = SCNMaterial()
    @Published var money: Int = 100
    @Published var moveInput: CGPoint = .zero
    @Published var isDriving: Bool = false
    @Published var canEnterCar: Bool = false
    private var lastTime: TimeInterval = 0
    private var velY: Float = 0
    private var grounded: Bool = true
    
    override init() {
        super.init()
        scene.background.contents = UIColor(red: 0.45, green: 0.75, blue: 0.98, alpha: 1)
        scene.fogStartDistance = 40; scene.fogEndDistance = 120; scene.fogColor = .white
        cameraNode.camera = SCNCamera(); cameraNode.camera?.zFar = 150
        scene.rootNode.addChildNode(cameraNode)
        setupWorld()
    }
    
    private func setupWorld() {
        let sun = SCNNode(); sun.light = SCNLight(); sun.light?.type = .directional; sun.light?.intensity = 1200
        sun.eulerAngles = SCNVector3(-Float.pi / 3, Float.pi / 4, 0); scene.rootNode.addChildNode(sun)
        let amb = SCNNode(); amb.light = SCNLight(); amb.light?.type = .ambient; amb.light?.intensity = 450; scene.rootNode.addChildNode(amb)
        
        let floor = SCNFloor(); floor.firstMaterial?.diffuse.contents = UIColor(white: 0.22, alpha: 1)
        let floorNode = SCNNode(geometry: floor); floorNode.physicsBody = SCNPhysicsBody(type: .static, shape: nil)
        scene.rootNode.addChildNode(floorNode)
        
        let colors: [UIColor] = [.systemTeal, .systemIndigo, .darkGray, .brown, .systemBlue]
        for x in stride(from: -60, through: 60, by: 25) {
            for z in stride(from: -60, through: 60, by: 25) {
                if abs(x) < 15 && abs(z) < 15 { continue }
                let h = CGFloat.random(in: 8...24)
                let box = SCNBox(width: 10, height: h, length: 10, chamferRadius: 0.3)
                box.firstMaterial?.diffuse.contents = colors.randomElement()
                let n = SCNNode(geometry: box); n.position = SCNVector3(Float(x), Float(h / 2), Float(z))
                n.physicsBody = SCNPhysicsBody(type: .static, shape: nil); scene.rootNode.addChildNode(n)
            }
        }
        
        let ramp = SCNBox(width: 6, height: 0.4, length: 10, chamferRadius: 0.1); ramp.firstMaterial?.diffuse.contents = UIColor.yellow
        let rampN = SCNNode(geometry: ramp); rampN.position = SCNVector3(0, 1.2, -18); rampN.eulerAngles = SCNVector3(-0.28, 0, 0)
        rampN.physicsBody = SCNPhysicsBody(type: .static, shape: nil); scene.rootNode.addChildNode(rampN)
        
        let fur = SCNMaterial(); fur.diffuse.contents = UIColor.gray; catMats.append(fur)
        let body = SCNBox(width: 0.7, height: 0.6, length: 1.1, chamferRadius: 0.25); body.materials = [fur]
        let bN = SCNNode(geometry: body); bN.position = SCNVector3(0, 0.5, 0); catNode.addChildNode(bN)
        let head = SCNSphere(radius: 0.42); head.materials = [fur]
        let hN = SCNNode(geometry: head); hN.position = SCNVector3(0, 0.85, 0.55); catNode.addChildNode(hN)
        let ear = SCNCone(topRadius: 0.02, bottomRadius: 0.14, height: 0.25); ear.materials = [fur]
        let lE = SCNNode(geometry: ear); lE.position = SCNVector3(-0.22, 1.22, 0.55); catNode.addChildNode(lE)
        let rE = SCNNode(geometry: ear); rE.position = SCNVector3(0.22, 1.22, 0.55); catNode.addChildNode(rE)
        scene.rootNode.addChildNode(catNode)
        
        carMat.diffuse.contents = UIColor.red
        let ch = SCNBox(width: 2.2, height: 0.8, length: 4.2, chamferRadius: 0.2); ch.materials = [carMat]
        let chN = SCNNode(geometry: ch); chN.position = SCNVector3(0, 0.6, 0); carNode.addChildNode(chN)
        carNode.position = SCNVector3(6, 0, 2); scene.rootNode.addChildNode(carNode)
        
        for _ in 0..<45 {
            let box = SCNBox(width: 1.1, height: 1.1, length: 1.1, chamferRadius: 0.05)
            box.firstMaterial?.diffuse.contents = UIColor.brown
            let p = SCNNode(geometry: box); p.name = "destructible"
            p.position = SCNVector3(Float.random(in: -35...35), 1.5, Float.random(in: -35...35))
            p.physicsBody = SCNPhysicsBody(type: .dynamic, shape: nil); scene.rootNode.addChildNode(p)
        }
    }
    
    func setCatColor(_ c: UIColor) { catMats.forEach { $0.diffuse.contents = c } }
    func setCarColor(_ c: UIColor) { carMat.diffuse.contents = c }
    func jump() { if !isDriving && grounded { velY = 9.5; grounded = false } }
    func toggleCar() { isDriving.toggle(); catNode.isHidden = isDriving; if !isDriving { catNode.position = SCNVector3(carNode.position.x + 2.2, 0, carNode.position.z) } }
    
    func fireWeapon() {
        let act = isDriving ? carNode : catNode
        let b = SCNSphere(radius: 0.3); b.firstMaterial?.diffuse.contents = UIColor.yellow
        let bN = SCNNode(geometry: b); let f = act.worldFront
        bN.position = SCNVector3(act.position.x + f.x * 2, act.position.y + 1.2, act.position.z + f.z * 2)
        let body = SCNPhysicsBody(type: .dynamic, shape: nil); body.velocity = SCNVector3(f.x * 35, 2, f.z * 35); bN.physicsBody = body
        scene.rootNode.addChildNode(bN)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            for n in self.scene.rootNode.childNodes where n.name == "destructible" {
                let dx = n.presentation.position.x - bN.position.x; let dz = n.presentation.position.z - bN.position.z
                if hypot(dx, dz) < 7 { n.physicsBody?.applyForce(SCNVector3(dx * 6, 12, dz * 6), asImpulse: true); DispatchQueue.main.async { self.money += 15 } }
            }
            bN.removeFromParentNode()
        }
    }
    
    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        let dt = lastTime == 0 ? 0.016 : Float(min(time - lastTime, 0.05)); lastTime = time
        let t = isDriving ? carNode : catNode; let spd: Float = isDriving ? 22 : 9
        if abs(moveInput.x) > 0.05 || abs(moveInput.y) > 0.05 {
            t.position.x += Float(moveInput.x) * spd * dt; t.position.z += Float(moveInput.y) * spd * dt
            t.eulerAngles.y = atan2(Float(moveInput.x), Float(moveInput.y))
        }
        if !isDriving {
            catNode.position.y += velY * dt
            if catNode.position.y > 0 { velY -= 24 * dt } else { catNode.position.y = 0; velY = 0; grounded = true }
            let near = hypot(catNode.position.x - carNode.position.x, catNode.position.z - carNode.position.z) < 4
            if near != canEnterCar { DispatchQueue.main.async { self.canEnterCar = near } }
        }
        let off = isDriving ? SCNVector3(0, 5.5, 11) : SCNVector3(0, 3.8, 7.5)
        cameraNode.position = SCNVector3(t.position.x + off.x, t.position.y + off.y, t.position.z + off.z)
        cameraNode.look(at: SCNVector3(t.position.x, t.position.y + 1, t.position.z))
    }
}
