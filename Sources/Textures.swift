import UIKit
import SceneKit

struct TexGen {
    static func cityBlock() -> UIImage {
        return UIGraphicsImageRenderer(size: CGSize(width: 512, height: 512)).image { ctx in
            UIColor(white: 0.14, alpha: 1).setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 512, height: 512))
            for _ in 0..<2500 {
                UIColor(white: CGFloat.random(in: 0.08...0.22), alpha: 1).setFill()
                ctx.fill(CGRect(x: CGFloat.random(in: 0...512), y: CGFloat.random(in: 0...512), width: 2, height: 2))
            }
            UIColor(white: 0.42, alpha: 1).setFill(); ctx.fill(CGRect(x: 64, y: 64, width: 384, height: 384))
            UIColor(red: 0.15, green: 0.44, blue: 0.18, alpha: 1).setFill(); ctx.fill(CGRect(x: 84, y: 84, width: 344, height: 344))
            UIColor.white.withAlphaComponent(0.85).setFill()
            for i in stride(from: 20, to: 490, by: 60) {
                ctx.fill(CGRect(x: i, y: 28, width: 30, height: 6)); ctx.fill(CGRect(x: 28, y: i, width: 6, height: 30))
            }
            UIColor.systemYellow.setFill(); ctx.fill(CGRect(x: 0, y: 2, width: 512, height: 3)); ctx.fill(CGRect(x: 2, y: 0, width: 3, height: 512))
        }
    }
    
    static func furBump() -> UIImage {
        return UIGraphicsImageRenderer(size: CGSize(width: 128, height: 128)).image { ctx in
            UIColor(white: 0.5, alpha: 1).setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 128, height: 128))
            for _ in 0..<1800 {
                UIColor(white: CGFloat.random(in: 0.2...0.85), alpha: 1).setFill()
                ctx.fill(CGRect(x: CGFloat.random(in: 0...128), y: CGFloat.random(in: 0...128), width: 1.5, height: 4))
            }
        }
    }
    
    static func building(base: UIColor) -> UIImage {
        return UIGraphicsImageRenderer(size: CGSize(width: 256, height: 256)).image { ctx in
            base.setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
            UIColor.black.withAlphaComponent(0.2).setFill()
            for y in stride(from: 0, to: 256, by: 32) { ctx.fill(CGRect(x: 0, y: y, width: 256, height: 3)) }
            for r in 0..<6 {
                for c in 0..<4 {
                    (Int.random(in: 0...4) == 0 ? UIColor(red: 1, green: 0.92, blue: 0.55, alpha: 1) : UIColor(red: 0.08, green: 0.14, blue: 0.22, alpha: 1)).setFill()
                    ctx.fill(CGRect(x: 18 + c * 60, y: 16 + r * 40, width: 34, height: 24))
                }
            }
        }
    }
    
    static func crate() -> UIImage {
        return UIGraphicsImageRenderer(size: CGSize(width: 128, height: 128)).image { ctx in
            UIColor(red: 0.55, green: 0.35, blue: 0.18, alpha: 1).setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 128, height: 128))
            UIColor(red: 0.35, green: 0.2, blue: 0.08, alpha: 1).setStroke(); ctx.cgContext.setLineWidth(10)
            ctx.stroke(CGRect(x: 5, y: 5, width: 118, height: 118))
            ctx.cgContext.move(to: .zero); ctx.cgContext.addLine(to: CGPoint(x: 128, y: 128)); ctx.cgContext.strokePath()
        }
    }
}



