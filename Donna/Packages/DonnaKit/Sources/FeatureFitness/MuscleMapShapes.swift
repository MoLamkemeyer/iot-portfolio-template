import SwiftUI
import DonnaCore

/// Selbst gezeichnete Koerperkarte (keine Fremdlizenz). Koordinaten fuer die
/// linke Koerperhaelfte im Raster 200 x 430, die rechte wird gespiegelt.
/// Dieselben Pfade nutzt die Browser-Vorschau (Donna/preview/index.html).
enum MuscleMapGeometry {
    static let canvas = CGSize(width: 200, height: 430)

    static let silhouette = "M92,50 L92,62 Q74,64 66,72 L68,120 L68,200 Q62,214 64,232 L67,320 L68,402 Q64,414 70,418 L90,418 Q92,410 88,402 L91,320 L97,244 L100,240 L100,50Z"
    static let arm = "M66,72 Q50,72 47,92 L44,150 L42,214 Q40,232 46,244 Q54,248 56,236 L58,214 L64,152 L68,110Z"

    private static let sideDelt = "M64,70 Q50,72 47,88 Q47,100 52,108 Q54,94 58,84 Q60,76 64,70Z"
    private static let forearm = "M50,152 Q44,182 46,212 Q52,216 56,212 Q62,184 62,152Z"

    /// Reihenfolge = Zeichenreihenfolge (spaetere liegen oben).
    struct Spec: Identifiable {
        let muscle: MuscleGroup
        let d: String
        var id: MuscleGroup { muscle }
    }

    static func muscles(for side: BodySide) -> [Spec] {
        pairs(for: side).map { Spec(muscle: $0.0, d: $0.1) }
    }

    private static func pairs(for side: BodySide) -> [(MuscleGroup, String)] {
        switch side {
        case .front:
            return [
                (.sideDelts, sideDelt),
                (.frontDelts, "M66,72 Q58,78 56,90 Q58,102 64,108 Q68,94 74,84 Q72,76 66,72Z"),
                (.chest, "M100,80 L100,122 Q86,128 74,120 Q66,106 70,90 Q80,80 100,80Z"),
                (.biceps, "M56,112 Q48,128 50,146 Q56,150 62,146 Q66,128 64,112Z"),
                (.forearms, forearm),
                (.obliques, "M87,128 Q76,126 72,140 Q71,170 80,198 L90,198 Q85,160 87,128Z"),
                (.abs, "M89,128 L100,128 L100,198 L91,198 Q87,160 89,128Z"),
                (.quads, "M70,224 Q64,262 72,312 Q82,318 90,312 Q96,272 92,228Z"),
                (.adductors, "M93,228 Q99,236 99,252 Q98,280 92,302 Q95,262 93,228Z"),
                (.calves, "M71,330 Q67,360 73,396 Q79,400 83,396 Q88,362 86,330Z"),
            ]
        case .back:
            return [
                (.lats, "M72,96 Q66,120 72,160 Q82,178 98,182 L98,124 Q86,116 72,96Z"),
                (.traps, "M100,56 L100,124 Q90,108 82,90 Q74,80 68,74 Q86,70 92,58Z"),
                (.sideDelts, sideDelt),
                (.rearDelts, "M66,72 Q54,76 51,92 Q57,100 63,104 Q66,90 72,82Z"),
                (.triceps, "M52,108 Q46,128 50,148 Q56,152 62,146 Q64,126 60,108Z"),
                (.forearms, forearm),
                (.lowerBack, "M86,180 Q92,186 99,186 L99,206 Q90,206 84,200Z"),
                (.glutes, "M68,206 Q62,226 70,246 Q86,254 99,246 L99,210 Q84,204 68,206Z"),
                (.hamstrings, "M70,254 Q66,284 72,314 Q82,318 90,314 Q96,284 94,256Z"),
                (.calves, "M70,326 Q63,350 71,382 Q79,386 86,380 Q91,352 86,326Z"),
            ]
        }
    }
}

/// Minimaler Parser fuer die hier verwendeten Pfadbefehle (M, L, Q, Z, absolut).
enum SVGPath {
    static func parse(_ string: String) -> Path {
        var path = Path()
        var numbers: [CGFloat] = []
        var command: Character?

        func flush() {
            guard let command else { return }
            switch command {
            case "M" where numbers.count >= 2:
                path.move(to: CGPoint(x: numbers[0], y: numbers[1]))
            case "L" where numbers.count >= 2:
                path.addLine(to: CGPoint(x: numbers[0], y: numbers[1]))
            case "Q" where numbers.count >= 4:
                path.addQuadCurve(to: CGPoint(x: numbers[2], y: numbers[3]),
                                  control: CGPoint(x: numbers[0], y: numbers[1]))
            case "Z":
                path.closeSubpath()
            default:
                break
            }
            numbers.removeAll()
        }

        var token = ""
        func endToken() {
            if let value = Double(token) { numbers.append(CGFloat(value)) }
            token = ""
        }

        for char in string {
            if "MLQZ".contains(char) {
                endToken()
                flush()
                command = char
            } else if char == "," || char == " " {
                endToken()
            } else {
                token.append(char)
            }
        }
        endToken()
        flush()
        return path
    }
}

/// Pfad im 200 x 430-Raster, skaliert auf den verfuegbaren Platz, optional gespiegelt.
struct CanvasShape: Shape {
    let source: Path
    var mirrored = false

    func path(in rect: CGRect) -> Path {
        let size = MuscleMapGeometry.canvas
        let scale = min(rect.width / size.width, rect.height / size.height)
        let offsetX = rect.midX - size.width * scale / 2
        let offsetY = rect.midY - size.height * scale / 2
        var transform = CGAffineTransform(translationX: offsetX, y: offsetY).scaledBy(x: scale, y: scale)
        if mirrored {
            transform = transform.translatedBy(x: size.width, y: 0).scaledBy(x: -1, y: 1)
        }
        return source.applying(transform)
    }
}
