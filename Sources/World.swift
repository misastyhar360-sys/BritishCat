import SwiftUI
import SceneKit

class GameController: NSObject, ObservableObject, SCNSceneRendererDelegate, SCNPhysicsContactDelegate {
    let scene = SCNScene()
    let cameraNode = SCNNode()
    let catNode = SCNNode()
    var catMats: [SCNMaterial] = []
    let carNode = SCNNode()
    var carMat = SCNMaterial()
    let copCarNode = SCNNode()
    @Published var money: Int = 100
    @Published var moveInput: CGPoint = .zero
    @Published var isDriving: Bool = false
    @Published var canEnterCar: Bool = false
    var lastTime: TimeInterval = 0
    var velY: Float = 0
    var grounded: Bool = true
    var loadedChunks: Set<String> = []
    var npcs: [SCNNode] = []
    var wantedLevel: Int = 0
    lazy var crateTex = TexGen.crate()

    override init() {
        super.init()
        scene.background.contents = UIColor(red: 0.35, green: 0.65, blue: 0.95, alpha: 1)
        scene.fogStartDistance = 50; scene.fogEndDistance = 135; scene.fogColor = UIColor(red: 0.72, green: 0.85, blue: 0.98, alpha: 1)
        let cam = SCNCamera(); cam.zFar = 145; cam.wantsHDR = true; cam.bloomIntensity = 0.35; cam.bloomThreshold = 0.8
        cameraNode.camera = cam; scene.rootNode.addChildNode(cameraNode)
        setupBase()
        updateChunks(center: SCNVector3Zero)
    }

    func setupBase() {
        let sun = SCNNode(); sun.light = SCNLight(); sun.light?.type = .directional; sun.light?.intensity = 1300
        sun.light?.castsShadow = true; sun.light?.shadowMode = .deferred; sun.light?.shadowSampleCount = 4
        sun.eulerAngles = SCNVector3(-Float.pi / 3, Float.pi / 4, 0); scene.rootNode.addChildNode(sun)
        let amb = SCNNode(); amb.light = SCNLight(); amb.light?.type = .ambient; amb.light?.intensity = 420; scene.rootNode.addChildNode(amb)

        let floor = SCNFloor(); floor.reflectivity = 0.06
        let fMat = SCNMaterial(); fMat.lightingModel = .physicallyBased; fMat.diffuse.contents = TexGen.asphalt()
        fMat.diffuse.wrapS = .repeat; fMat.diffuse.wrapT = .repeat; fMat.diffuse.contentsTransform = SCNMatrix4MakeScale(40, 40, 1)
        floor.materials = [fMat]; let floorNode = SCNNode(geometry: floor); floorNode.physicsBody = SCNPhysicsBody(type: .static, shape: nil); scene.rootNode.addChildNode(floorNode)

        let fur = SCNMaterial(); fur.lightingModel = .physicallyBased; fur.diffuse.contents = UIColor(white: 0.42, alpha: 1); fur.roughness.contents = 0.9; catMats.append(fur)
        let body = SCNBox(width: 0.72, height: 0.62, length: 1.15, chamferRadius: 0.28); body.materials = [fur]
        let bN = SCNNode(geometry: body); bN.position = SCNVector3(0, 0.52, 0); catNode.addChildNode(bN)
        let head = SCNSphere(radius: 0.44); head.materials = [fur]; let hN = SCNNode(geometry: head); hN.position = SCNVector3(0, 0.88, 0.56); catNode.addChildNode(hN)
        let ear = SCNCone(topRadius: 0.02, bottomRadius: 0.14, height: 0.25); ear.materials = [fur]
        let lE = SCNNode(geometry: ear); lE.position = SCNVector3(-0.22, 1.25, 0.56); catNode.addChildNode(lE)
        let rE = SCNNode(geometry: ear); rE.position = SCNVector3(0.22, 1.25, 0.56); catNode.addChildNode(rE)
        let eye = SCNSphere(radius: 0.07); eye.firstMaterial?.diffuse.contents = UIColor.systemOrange
        let lEye = SCNNode(geometry: eye); lEye.position = SCNVector3(-0.15, 0.92, 0.95); catNode.addChildNode(lEye)
        let rEye = SCNNode(geometry: eye); rEye.position = SCNVector3(0.15, 0.92, 0.95); catNode.addChildNode(rEye)
        let tail = SCNCylinder(radius: 0.09, height: 0.8); tail.materials = [fur]; let tN = SCNNode(geometry: tail); tN.position = SCNVector3(0, 0.72, -0.7); tN.eulerAngles = SCNVector3(-0.6, 0, 0); catNode.addChildNode(tN)
        scene.rootNode.addChildNode(catNode)

        carMat.lightingModel = .physicallyBased; carMat.diffuse.contents = UIColor.systemRed; carMat.metalness.contents = 0.8; carMat.roughness.contents = 0.18
        let ch = SCNBox(width: 2.2, height: 0.75, length: 4.3, chamferRadius: 0.22); ch.materials = [carMat]; let chN = SCNNode(geometry: ch); chN.position = SCNVector3(0, 0.65, 0); carNode.addChildNode(chN)
        let cab = SCNBox(width: 1.8, height: 0.65, length: 2.1, chamferRadius: 0.18); cab.firstMaterial?.diffuse.contents = UIColor.black; let cabN = SCNNode(geometry: cab); cabN.position = SCNVector3(0, 1.25, -0.2); carNode.addChildNode(cabN)
        let wG = SCNCylinder(radius: 0.42, height: 0.3); wG.firstMaterial?.diffuse.contents = UIColor(white: 0.1, alpha: 1)
        for wx: Float in [-1.1, 1.1] { for wz: Float in [-1.3, 1.3] { let w = SCNNode(geometry: wG); w.eulerAngles = SCNVector3(0, 0, Float.pi / 2); w.position = SCNVector3(wx, 0.42, wz); carNode.addChildNode(w) } }
        carNode.position = SCNVector3(6, 0, 2); scene.rootNode.addChildNode(carNode)

        let copB = SCNBox(width: 2.2, height: 0.85, length: 4.3, chamferRadius: 0.2); copB.firstMaterial?.diffuse.contents = UIColor.white; let copN = SCNNode(geometry: copB); copN.position = SCNVector3(0, 0.65, 0); copCarNode.addChildNode(copN)
        let sir = SCNBox(width: 1.1, height: 0.22, length: 0.3, chamferRadius: 0.05); sir.firstMaterial?.diffuse.contents = UIColor.blue; sir.firstMaterial?.emission.contents = UIColor.cyan; let sirN = SCNNode(geometry: sir); sirN.position = SCNVector3(0, 1.18, 0); copCarNode.addChildNode(sirN)
        copCarNode.position = SCNVector3(-45, 0, -45); scene.rootNode.addChildNode(copCarNode)

        let npcCols: [UIColor] = [.systemPink, .systemGreen, .systemPurple, .systemOrange, .systemCyan]
        for _ in 0..<25 {
            let npc = SCNNode(); let torso = SCNCylinder(radius: 0.35, height: 1.4); torso.firstMaterial?.diffuse.contents = npcCols.randomElement(); let tN = SCNNode(geometry: torso); tN.position = SCNVector3(0, 0.9, 0); npc.addChildNode(tN)
            let nH = SCNSphere(radius: 0.28); nH.firstMaterial?.diffuse.contents = UIColor(red: 1, green: 0.8, blue: 0.65, alpha: 1); let nhN = SCNNode(geometry: nH); nhN.position = SCNVector3(0, 1.85, 0); npc.addChildNode(nhN)
            npc.name = "npc"; npc.position = SCNVector3(Float.random(in: -50...50), 0.2, Float.random(in: -50...50)); npc.physicsBody = SCNPhysicsBody(type: .dynamic, shape: nil); scene.rootNode.addChildNode(npc); npcs.append(npc)
        }
    }
}

