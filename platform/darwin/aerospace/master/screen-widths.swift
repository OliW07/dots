import AppKit
import Foundation
let widths = NSScreen.screens.map { Double($0.visibleFrame.width) }
let data = try JSONSerialization.data(withJSONObject: widths)
print(String(data: data, encoding: .utf8)!)
