import SwiftUI
import SceneKit

extension GameController {
    func updateChunks(center: SCNVector3) {
        let cx = Int(floor(center.x / 40.0)); let cz = Int(floor(center.z / 40.0))
        let cols: [UIColor] = [.systemTeal, .systemIndigo, .darkGray, .brown, .systemBlue, .systemGray]
        for dx in -2...2 {
            for dz in -2...2 {
                let gx = cx + dx; let gz = cz + dz; let key = "\(gx)_\(gz)"
                if loadedChunks.contains(key) { continue }; loadedChunks.insert(key)
                let bX = Float(gx) * 40.0; let bZ = Float(gz) * 40.0
                if abs(gx) > 0 || abs(gz) > 0 {
                    let h = CGFloat.random(in: 12...30); let box = SCNBox(width: 14, height: h, length: 14, chamferRadius: 0.3)
                    let bM = SCNMaterial(); bM.lightingModel = .physicallyBased; bM.diffuse.contents = TexGen.building(base: cols.randomElement() ?? .darkGray); box.materials = [bM]
                    let b = SCNNode(geometry: box); b.position = SCNVector3(bX + 12, Float(h / 2), bZ + 12); b.physicsBody = SCNPhysicsBody(type: .static, shape: nil); scene.rootNode.addChildNode(b)
                }
                if Int.random(in: 0...2) == 0 {
                    let ramp = SCNBox(width: 6, height: 0.4, length: 9, chamferRadius: 0.1); ramp.firstMaterial?.diffuse.contents = UIColor.systemYellow
                    let rN = SCNNode(geometry: ramp); rN.position = SCNVector3(bX - 8, 1.1, bZ - 8); rN.eulerAngles = SCNVector3(-0.28, 0, 0); rN.physicsBody = SCNPhysicsBody(type: .static, shape: nil); scene.rootNode.addChildNode(rN)
                }
                for _ in 0..<5 {
                    let prop = SCNBox(width: 1.1, height: 1.1, length: 1.1, chamferRadius: 0.05); prop.firstMaterial?.diffuse.contents = crateTex
                    let p = SCNNode(geometry: prop); p.name = "destructible"; p.position = SCNVector3(bX + Float.random(in: -15...15), 1.5, bZ + Float.random(in: -15...15)); p.physicsBody = SCNPhysicsBody(type: .dynamic, shape: nil); scene.rootNode.addChildNode(p)
                }
            }
        }
    }

    func setCatColor(_ c: UIColor) { catMats.forEach { $0.diffuse.contents = c } }
    func setCarColor(_ c: UIColor) { carMat.diffuse.contents = c }
    func jump() { if !isDriving && grounded { velY = 10.0; grounded = false } }
    func toggleCar() { isDriving.toggle(); catNode.isHidden = isDriving; if !isDriving { catNode.position = SCNVector3(carNode.position.x + 2.2, 0, carNode.position.z) } }

    func fireWeapon() {
        let act = isDriving ? carNode : catNode
        let b = SCNSphere(radius: 0.35); b.firstMaterial?.diffuse.contents = UIColor.systemYellow; b.firstMaterial?.emission.contents = UIColor.orange
        let bN = SCNNode(geometry: b); let f = act.worldFront; bN.position = SCNVector3(act.position.x + f.x * 2.2, act.position.y + 1.2, act.position.z + f.z * 2.2)
        let body = SCNPhysicsBody(type: .dynamic, shape: nil); body.velocity = SCNVector3(f.x * 40, 2.5, f.z * 40); bN.physicsBody = body
        scene.rootNode.addChildNode(bN); wantedLevel = min(wantedLevel + 1, 5)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            for n in self.scene.rootNode.childNodes where n.name == "destructible" || n.name == "npc" {
                let dx = n.presentation.position.x - bN.position.x; let dz = n.presentation.position.z - bN.position.z
                if hypot(dx, dz) < 8.5 { n.physicsBody?.applyForce(SCNVector3(dx * 8, 16, dz * 8), asImpulse: true); DispatchQueue.main.async { self.money += (n.name == "npc" ? 50 : 15) } }
            }
            if hypot(self.copCarNode.position.x - bN.position.x, self.copCarNode.position.z - bN.position.z) < 9.0 { self.copCarNode.position = SCNVector3(act.position.x + 55, 0, act.position.z + 55); DispatchQueue.main.async { self.money += 150 } }
            bN.removeFromParentNode()
        }
    }

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        let dt = lastTime == 0 ? 0.016 : Float(min(time - lastTime, 0.05)); lastTime = time
        let t = isDriving ? carNode : catNode; let spd: Float = isDriving ? 26 : 10
        if abs(moveInput.x) > 0.05 || abs(moveInput.y) > 0.05 {
            t.position.x += Float(moveInput.x) * spd * dt; t.position.z += Float(moveInput.y) * spd * dt; t.eulerAngles.y = atan2(Float(moveInput.x), Float(moveInput.y)); updateChunks(center: t.position)
            if isDriving {
                for n in scene.rootNode.childNodes where n.name == "destructible" || n.name == "npc" {
                    let dx = n.presentation.position.x - carNode.position.x; let dz = n.presentation.position.z - carNode.position.z
                    if hypot(dx, dz) < 3.0 { n.physicsBody?.applyForce(SCNVector3(dx * 10, 12, dz * 10), asImpulse: true); wantedLevel = 2; DispatchQueue.main.async { self.money += (n.name == "npc" ? 50 : 10) } }
                }
            }
        }
        for npc in npcs where hypot(npc.presentation.position.x - t.position.x, npc.presentation.position.z - t.position.z) > 65 {
            npc.physicsBody?.clearAllForces(); npc.position = SCNVector3(t.position.x + Float.random(in: -35...35), 0.5, t.position.z + Float.random(in: -35...35))
        }
        if wantedLevel > 0 {
            let dx = t.position.x - copCarNode.position.x; let dz = t.position.z - copCarNode.position.z; let dist = hypot(dx, dz)
            if dist > 75 { copCarNode.position = SCNVector3(t.position.x - 45, 0, t.position.z - 45) }
            else if dist > 2.5 { copCarNode.position.x += (dx / dist) * 18.0 * dt; copCarNode.position.z += (dz / dist) * 18.0 * dt; copCarNode.eulerAngles.y = atan2(dx, dz) }
        }
        if !isDriving {
            catNode.position.y += velY * dt
            if catNode.position.y > 0 { velY -= 24 * dt } else { catNode.position.y = 0; velY = 0; grounded = true }
            let near = hypot(catNode.position.x - carNode.position.x, catNode.position.z - carNode.position.z) < 4
            if near != canEnterCar { DispatchQueue.main.async { self.canEnterCar = near } }
        }
        let off = isDriving ? SCNVector3(0, 6.0, 12) : SCNVector3(0, 4.0, 8.0)
        cameraNode.position = SCNVector3(t.position.x + off.x, t.position.y + off.y, t.position.z + off.z)
        cameraNode.look(at: SCNVector3(t.position.x, t.position.y + 1, t.position.z))
    }
}

