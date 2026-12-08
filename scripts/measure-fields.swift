// Measures the filled rectangles (fields, segmented tracks, buttons, slider tracks, list
// selections) in a snapshot, to check that every control is one height.
//
//   swift scripts/measure-fields.swift <snapshot.png> [x y width height]   (pixels; default: all)
//
// It finds the large flat colours in the region other than the background (the most common one),
// then, for each, the vertical runs of that colour bounded by other colours in every pixel column.
// Runs that share a top and a bottom over at least `minWidth` adjacent columns are one rectangle.
// Text, glyphs and rounded corners only break some columns, so the clear columns give the height.
// Prints one line per rectangle: colour, x, y, width, height in pixels and in points (2x).
import CoreGraphics
import Foundation
import ImageIO

let args = CommandLine.arguments
guard args.count >= 2, let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: args[1]) as CFURL, nil),
    let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
else {
    FileHandle.standardError.write("usage: measure-fields.swift <png> [x y w h]\n".data(using: .utf8)!)
    exit(1)
}
let scale = 2.0
let minWidth = 12  // pixels of identical runs side by side
let minHeight = 24  // pixels: shorter runs are strokes, text and glyph counters, not fills
let colorTolerance = 3  // per channel

let width = image.width, height = image.height
var pixels = [UInt8](repeating: 0, count: width * height * 4)
let context = CGContext(
    data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))

var region = (x: 0, y: 0, w: width, h: height)
if args.count >= 6, let x = Int(args[2]), let y = Int(args[3]), let w = Int(args[4]), let h = Int(args[5]) {
    region = (x, y, min(w, width - x), min(h, height - y))
}

func rgb(_ x: Int, _ y: Int) -> (Int, Int, Int) {
    let i = (y * width + x) * 4
    return (Int(pixels[i]), Int(pixels[i + 1]), Int(pixels[i + 2]))
}
func key(_ c: (Int, Int, Int)) -> Int { (c.0 << 16) | (c.1 << 8) | c.2 }
func near(_ a: (Int, Int, Int), _ b: (Int, Int, Int)) -> Bool {
    abs(a.0 - b.0) <= colorTolerance && abs(a.1 - b.1) <= colorTolerance && abs(a.2 - b.2) <= colorTolerance
}

// The flat colours: exact colours covering a fill-sized area.
var histogram: [Int: Int] = [:]
for y in region.y..<(region.y + region.h) {
    for x in region.x..<(region.x + region.w) { histogram[key(rgb(x, y)), default: 0] += 1 }
}
let ranked = histogram.sorted { $0.value > $1.value }
let background = ranked.first!.key
let unpack: (Int) -> (Int, Int, Int) = { ($0 >> 16 & 255, $0 >> 8 & 255, $0 & 255) }
var fills: [Int] = []
for (color, count) in ranked.dropFirst() where count >= minWidth * minHeight * 4 {
    // Skip shades within the tolerance of the background or of a fill already taken.
    if near(unpack(color), unpack(background)) || fills.contains(where: { near(unpack($0), unpack(color)) }) { continue }
    fills.append(color)
    if fills.count == 8 { break }
}

struct Rect { var color: Int; var x0: Int; var x1: Int; var y0: Int; var y1: Int }
var rects: [Rect] = []
for fill in fills {
    let target = unpack(fill)
    // Runs per column, keyed by (top, bottom).
    var open: [Int: (x0: Int, x1: Int)] = [:]  // key: top << 16 | bottom
    func flush(_ keep: Set<Int>) {
        for (k, span) in open where !keep.contains(k) {
            if span.x1 - span.x0 + 1 >= minWidth {
                rects.append(Rect(color: fill, x0: span.x0, x1: span.x1, y0: k >> 16, y1: k & 0xFFFF))
            }
            open[k] = nil
        }
    }
    for x in region.x..<(region.x + region.w) {
        var seen = Set<Int>()
        var y = region.y
        while y < region.y + region.h {
            guard near(rgb(x, y), target) else { y += 1; continue }
            let top = y
            while y < region.y + region.h, near(rgb(x, y), target) { y += 1 }
            if y - top >= minHeight {
                let k = top << 16 | (y - 1)
                seen.insert(k)
                // A key still open was seen in the column before (unseen keys are flushed).
                open[k] = (open[k]?.x0 ?? x, x)
            }
        }
        flush(seen)
    }
    flush([])
}

// One control: pieces of a fill on the same top and bottom, split by text or glyphs (nothing of
// the background between them on the middle line), merge. Then drop pieces inside another
// rectangle of the same fill (the gaps between a glyph's strokes).
rects.sort { ($0.color, $0.y0, $0.y1, $0.x0) < ($1.color, $1.y0, $1.y1, $1.x0) }
var merged: [Rect] = []
for r in rects {
    if var last = merged.last, last.color == r.color, last.y0 == r.y0, last.y1 == r.y1 {
        let mid = (r.y0 + r.y1) / 2
        let between = (last.x1 + 1)..<r.x0
        if !between.contains(where: { near(rgb($0, mid), unpack(background)) }) {
            last.x1 = r.x1
            merged[merged.count - 1] = last
            continue
        }
    }
    merged.append(r)
}
rects = merged.filter { r in
    !merged.contains { o in
        o.color == r.color && (o.x0, o.y0, o.x1, o.y1) != (r.x0, r.y0, r.x1, r.y1)
            && o.x0 <= r.x0 && o.x1 >= r.x1 && o.y0 <= r.y0 && o.y1 >= r.y1
    }
}

func hex(_ c: Int) -> String { String(format: "#%06X", c) }
print("background \(hex(background)); fills: \(fills.map(hex).joined(separator: " "))")
print("colour     x     y  width  height(px)  height(pt)")
for r in rects.sorted(by: { ($0.y0, $0.x0) < ($1.y0, $1.x0) }) {
    let h = r.y1 - r.y0 + 1
    print(String(format: "%@ %5d %5d %6d %8d %10.1f", hex(r.color), r.x0, r.y0, r.x1 - r.x0 + 1, h, Double(h) / scale))
}
