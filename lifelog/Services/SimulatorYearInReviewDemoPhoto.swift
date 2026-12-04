#if DEBUG && targetEnvironment(simulator)
import UIKit

/// Original geometric illustrations for the demo's photo tiles and share card.
struct SimulatorYearInReviewDemoPhoto {
    enum Scene: Int {
        case snow = 1, shore = 3, blossom = 4, lake = 5, forest = 7
        case lanterns = 8, sunrise = 10, maple = 11, winterLights = 12
    }

    let year: Int
    let scene: Scene

    var path: String { String(format: "demo-yir-%04d-m%02d.jpg", year, scene.rawValue) }

    func prepare() throws {
        try PhotoStorage.prepareSimulatorDemoPhoto(at: path) {
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            format.opaque = true
            let image = UIGraphicsImageRenderer(size: CGSize(width: 900, height: 900), format: format).image {
                let context = $0.cgContext
                context.scaleBy(x: 9, y: 9)
                drawScene(in: context)
            }
            guard let data = image.jpegData(compressionQuality: 0.86) else {
                throw DiaryPhotoFiles.StorageError.invalidImage
            }
            return data
        }
    }

    private func drawScene(in context: CGContext) {
        func gradient(_ top: UInt32, _ bottom: UInt32) {
            let colors = [color(top).cgColor, color(bottom).cgColor] as CFArray
            guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: nil) else { return }
            context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: 100), options: [])
        }

        func disc(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ tint: UInt32, opacity: CGFloat = 1) {
            context.setFillColor(color(tint, alpha: opacity).cgColor)
            context.fillEllipse(in: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
        }

        func polygon(_ points: [(CGFloat, CGFloat)], _ tint: UInt32, opacity: CGFloat = 1) {
            context.setFillColor(color(tint, alpha: opacity).cgColor)
            context.beginPath()
            for (index, point) in points.enumerated() {
                if index == 0 {
                    context.move(to: CGPoint(x: point.0, y: point.1))
                } else {
                    context.addLine(to: CGPoint(x: point.0, y: point.1))
                }
            }
            context.closePath()
            context.fillPath()
        }

        func line(_ x: CGFloat, _ y: CGFloat, _ endX: CGFloat, _ endY: CGFloat, _ width: CGFloat, _ tint: UInt32, opacity: CGFloat = 1) {
            context.setStrokeColor(color(tint, alpha: opacity).cgColor)
            context.setLineWidth(width)
            context.setLineCap(.round)
            context.beginPath()
            context.move(to: CGPoint(x: x, y: y))
            context.addLine(to: CGPoint(x: endX, y: endY))
            context.strokePath()
        }

        func ripples(from y: CGFloat, tint: UInt32) {
            for index in 0..<30 {
                let left = CGFloat(index * 37 % 99)
                let height = y + CGFloat(index * 7 % 34)
                line(left, height, left + CGFloat(2 + index % 9), height, 0.22, tint, opacity: 0.57)
            }
        }

        switch scene {
        case .snow:
            gradient(0x263C65, 0xE4DCE9)
            disc(73, 25, 8, 0xFFF4DF)
            polygon([(0, 65), (26, 30), (39, 45), (53, 33), (86, 72), (100, 62), (100, 100), (0, 100)], 0xA2B4CC)
            polygon([(15, 45), (26, 30), (39, 45), (28, 41), (24, 45), (21, 41)], 0xF2EAF0)
            polygon([(0, 79), (24, 64), (45, 73), (67, 66), (100, 73), (100, 100), (0, 100)], 0xDFE5ED)
            polygon([(0, 100), (55, 80), (77, 76), (64, 82), (43, 100)], 0x657E9B)
            for index in 0..<19 {
                let x = CGFloat(index * 29 % 100)
                let y = CGFloat(63 + index * 11 % 17)
                polygon([(x - 2, y + 4), (x, y - 5), (x + 2.5, y + 4)], 0x445F77)
            }
        case .shore:
            gradient(0x728FA9, 0xFFC6A3)
            disc(64, 42, 12, 0xFFE7B4)
            polygon([(0, 52), (100, 51), (100, 100), (0, 100)], 0x437E91)
            ripples(from: 54, tint: 0xE3D4B6)
            polygon([(0, 72), (19, 77), (44, 84), (78, 81), (100, 86), (100, 100), (0, 100)], 0xF1BE97)
            polygon([(0, 70), (19, 76), (44, 83), (78, 80), (100, 85), (100, 88), (75, 83), (43, 86), (15, 79), (0, 74)], 0xE4E3DF)
            line(27, 33, 32, 32, 0.4, 0x344757)
            line(32, 32, 37, 34, 0.4, 0x344757)
        case .blossom:
            gradient(0x8FA2B9, 0xFCE6DF)
            disc(72, 34, 17, 0xFFEDD4, opacity: 0.8)
            polygon([(0, 70), (38, 63), (65, 72), (100, 64), (100, 100), (0, 100)], 0x727E8C)
            ripples(from: 66, tint: 0xF6C2C3)
            line(0, 26, 74, 8, 1.3, 0x594655)
            line(16, 21, 42, 37, 0.9, 0x594655)
            line(42, 15, 57, 30, 0.65, 0x594655)
            for index in 0..<40 {
                let x = CGFloat(index * 17 % 100)
                let y = CGFloat(5 + index * 13 % 36)
                disc(x, y, CGFloat(2 + index % 4), index.isMultiple(of: 3) ? 0xFFF0E8 : 0xEDABB8, opacity: 0.82)
                if index.isMultiple(of: 2) { disc(100 - x, y + 38, 0.55, 0xFFF0E8, opacity: 0.85) }
            }
        case .lake:
            gradient(0x90C6C2, 0xF3E2A8)
            disc(24, 25, 11, 0xFFEAB8)
            polygon([(0, 58), (43, 28), (57, 42), (70, 51), (87, 46), (100, 58), (100, 100), (0, 100)], 0x668D83)
            polygon([(23, 42), (43, 28), (57, 42), (45, 39), (39, 41), (35, 39)], 0xE2E6CF)
            polygon([(0, 67), (100, 62), (100, 100), (0, 100)], 0x487E78)
            ripples(from: 66, tint: 0xD5E2B4)
            line(73, 76, 75, 57, 1.6, 0xB6493C)
            line(85, 76, 83, 57, 1.6, 0xB6493C)
            line(70, 57, 88, 57, 1.8, 0x803E36)
            line(72, 61, 86, 61, 0.95, 0xB6493C)
        case .forest:
            gradient(0x163E3F, 0xB7CF8C)
            disc(70, 23, 15, 0xF7D987, opacity: 0.8)
            polygon([(0, 71), (20, 49), (60, 62), (86, 48), (100, 52), (100, 100), (0, 100)], 0x4A7359)
            polygon([(22, 100), (59, 67), (67, 66), (47, 100)], 0xD5AF75)
            for index in 0..<17 {
                let x = CGFloat(index * 29 % 104)
                let y = CGFloat(56 + index * 7 % 14)
                let height = CGFloat(24 + index * 11 % 38)
                if x < 46 || x > 73 {
                    polygon([(x - 7, y), (x, y - height), (x + 7, y + 1)], index.isMultiple(of: 2) ? 0x244D47 : 0x315D50)
                    line(x, y - 4, x, y + 6, 0.5, 0x233F37)
                }
            }
        case .lanterns:
            gradient(0x102D48, 0x966D75)
            polygon([(0, 61), (24, 42), (46, 52), (66, 25), (100, 51), (100, 100), (0, 100)], 0x344661)
            polygon([(0, 76), (40, 63), (62, 100), (0, 100)], 0x4C334C)
            polygon([(57, 100), (70, 56), (100, 43), (100, 100)], 0x44304C)
            for index in 0..<9 {
                let y = CGFloat(30 + index * 7)
                let x = CGFloat(19 + index * 6 % 65)
                line(x - 14, y - 3, x + 15, y - 5, 0.4, 0x2D243D)
                disc(x, y, 6, 0xFF8050, opacity: 0.18)
                disc(x, y, 3.4, 0xEA4F39)
                disc(x - 0.7, y, 2.2, 0xFFC06E)
                line(x - 1.4, y + 3.6, x + 1.4, y + 3.6, 0.55, 0x712D45)
            }
        case .sunrise:
            gradient(0x544D75, 0xFFB174)
            disc(56, 45, 14, 0xFFE6AF)
            polygon([(0, 66), (16, 56), (44, 62), (61, 54), (100, 58), (100, 100), (0, 100)], 0x7E646B)
            polygon([(0, 81), (56, 64), (100, 68), (100, 100), (0, 100)], 0x455E61)
            ripples(from: 69, tint: 0xE3B192)
            line(0, 67, 100, 62, 1.2, 0x373D58)
            for index in 0..<7 {
                let x = CGFloat(index) * 14 + 7
                let y = 67 - x * 0.05
                line(x, y, x + 3, y + 12, 0.7, 0x373D58)
            }
            polygon([(0, 100), (29, 82), (51, 79), (43, 83), (25, 100)], 0xCC9A7F)
        case .maple:
            gradient(0x7E4F5E, 0xEDB77F)
            disc(67, 32, 13, 0xFFE4A3)
            polygon([(0, 73), (27, 57), (45, 69), (75, 54), (100, 65), (100, 100), (0, 100)], 0x746254)
            polygon([(23, 100), (58, 68), (67, 69), (49, 100)], 0xB58D68)
            line(6, 67, 14, 0, 2.2, 0x533C4B)
            line(8, 37, 55, 10, 1.8, 0x533C4B)
            line(95, 84, 82, 5, 2, 0x533C4B)
            for index in 0..<46 {
                let x = CGFloat(index * 43 % 103)
                let y = CGFloat(index * 17 % 52)
                let tint: UInt32 = [0xAB3D38, 0xDE643E, 0xF5A052][index % 3]
                polygon([(x - 4, y), (x - 2, y - 2), (x - 2, y - 5), (x, y - 3), (x + 4, y - 4),
                         (x + 3, y), (x + 5, y + 1), (x, y + 3)], tint, opacity: 0.93)
            }
        case .winterLights:
            gradient(0x17243D, 0x673E61)
            disc(22, 22, 6, 0xF9E2B7)
            for index in 0..<14 {
                let x = CGFloat(index) * 7.5
                let top = CGFloat(28 + index * 19 % 32)
                polygon([(x, top), (x + 6, top), (x + 6, 74), (x, 74)], 0x30334D)
                for row in 0..<6 {
                    let y = top + 3 + CGFloat(row) * 4.5
                    if (row + index) % 3 != 0 { line(x + 1.3, y, x + 4.4, y, 0.4, 0xD89D69) }
                }
            }
            polygon([(0, 72), (100, 72), (100, 100), (0, 100)], 0x35324C)
            ripples(from: 74, tint: 0xE6B782)
            for index in 0..<15 {
                let x = CGFloat(index) * 7.5
                let y = 49 + sin(CGFloat(index) * 0.42) * 7
                disc(x, y, 3.5, 0xF9BA70, opacity: 0.22)
                disc(x, y, 1.1, 0xFFE1A5)
            }
        }

        // Deterministic, exceptionally fine highlights give the gradients a print texture.
        context.setBlendMode(.softLight)
        for index in 0..<420 {
            let x = CGFloat((index * 587 + index * index * 3) % 997) / 10
            let y = CGFloat((index * 431 + index * index * 7) % 991) / 10
            disc(x, y, 0.12, 0xFFFFFF, opacity: 0.3)
        }
    }

    private func color(_ hex: UInt32, alpha: CGFloat = 1) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255,
                blue: CGFloat(hex & 255) / 255, alpha: alpha)
    }
}
#endif
