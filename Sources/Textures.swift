import UIKit
import SceneKit

struct TexGen {
    static func building(base: UIColor) -> UIImage {
        return UIGraphicsImageRenderer(size: CGSize(width: 256, height: 256)).image { ctx in
            base.setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
            UIColor.black.withAlphaComponent(0.15).setFill()
            for y in stride(from: 0, to: 256, by: 32) { ctx.fill(CGRect(x: 0, y: y, width: 256, height: 2)) }
            for r in 0..<6 {
                for c in 0..<4 {
                    (Int.random(in: 0...4) == 0 ? UIColor(red: 1, green: 0.9, blue: 0.5, alpha: 1) : UIColor(red: 0.12, green: 0.2, blue: 0.3, alpha: 1)).setFill()
                    ctx.fill(CGRect(x: 18 + c * 60, y: 16 + r * 40, width: 34, height: 24))
                }
            }
        }
    }
    static func asphalt() -> UIImage {
        return UIGraphicsImageRenderer(size: CGSize(width: 256, height: 256)).image { ctx in
            UIColor(white: 0.16, alpha: 1).setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 256, height: 256))
            for _ in 0..<900 {
                UIColor(white: CGFloat.random(in: 0.1...0.26), alpha: 1).setFill()
                ctx.fill(CGRect(x: CGFloat.random(in: 0...256), y: CGFloat.random(in: 0...256), width: 2, height: 2))
            }
            UIColor.white.withAlphaComponent(0.75).setFill()
            ctx.fill(CGRect(x: 124, y: 10, width: 8, height: 90)); ctx.fill(CGRect(x: 124, y: 140, width: 8, height: 90))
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

