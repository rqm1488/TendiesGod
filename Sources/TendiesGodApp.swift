import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

@main
struct TendiesGodApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - Cyberpunk Theme Colors
extension Color {
    static let cyberBg = Color(red: 0.04, green: 0.04, blue: 0.07)
    static let cyberCard = Color(red: 0.08, green: 0.09, blue: 0.14)
    static let neonCyan = Color(red: 0.0, green: 0.95, blue: 1.0)
    static let neonPink = Color(red: 1.0, green: 0.12, blue: 0.55)
    static let neonPurple = Color(red: 0.65, green: 0.2, blue: 1.0)
}

// MARK: - Main Navigation
struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            Color.cyberBg.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("TENDIESGOD")
                            .font(.system(size: 26, weight: .black, design: .monospaced))
                            .foregroundStyle(
                                LinearGradient(colors: [.neonCyan, .neonPink], startPoint: .leading, endPoint: .trailing)
                            )
                        Text("POSTERBOARD & PASSCODE FORGE v1.0")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Image(systemName: "cpu.fill")
                        .font(.title2)
                        .foregroundColor(.neonCyan)
                        .shadow(color: .neonCyan.opacity(0.7), radius: 8)
                }
                .padding(.horizontal)
                .padding(.top, 12)
                .padding(.bottom, 10)
                
                // Tab Switcher
                HStack(spacing: 12) {
                    CyberTabButton(title: ".TENDIES ОБОИ", icon: "sparkles.rectangle.stack", isSelected: selectedTab == 0) {
                        selectedTab = 0
                    }
                    CyberTabButton(title: ".PASSTHM ПАРОЛЬ", icon: "circle.grid.3x3.fill", isSelected: selectedTab == 1) {
                        selectedTab = 1
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 12)
                
                // Content
                if selectedTab == 0 {
                    TendiesCreatorView()
                } else {
                    PasscodeCreatorView()
                }
            }
        }
    }
}

struct CyberTabButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .bold))
                Text(title)
                    .font(.system(size: 12, weight: .heavy, design: .monospaced))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? Color.neonCyan.opacity(0.15) : Color.cyberCard)
            .foregroundColor(isSelected ? .neonCyan : .gray)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.neonCyan : Color.white.opacity(0.1), lineWidth: 1.5)
            )
            .cornerRadius(10)
            .shadow(color: isSelected ? .neonCyan.opacity(0.3) : .clear, radius: 6)
        }
    }
}

// MARK: - 1. .tendies Wallpaper Builder
struct TendiesCreatorView: View {
    @State private var wallpaperName = "CyberNeon_Wall"
    @State private var authorName = "TendiesGod"
    @State private var bgItem: PhotosPickerItem?
    @State private var fgItem: PhotosPickerItem?
    @State private var bgImage: UIImage?
    @State private var fgImage: UIImage?
    @State private var enableDepthEffect = true
    @State private var exportedURL: URL?
    @State private var showShare = false
    @State private var statusText = ""
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Metadata Card
                VStack(alignment: .leading, spacing: 12) {
                    Text("// ПАРАМЕТРЫ ПОСТЕРА")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(.neonCyan)
                    
                    CyberTextField(placeholder: "Название обоев", text: $wallpaperName)
                    CyberTextField(placeholder: "Автор", text: $authorName)
                    
                    Toggle(isOn: $enableDepthEffect) {
                        Text("Эффект глубины (Foreground слой)")
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    .tint(.neonPink)
                }
                .padding()
                .background(Color.cyberCard)
                .cornerRadius(14)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.08), lineWidth: 1))
                
                // Image Pickers
                HStack(spacing: 12) {
                    PhotosPicker(selection: $bgItem, matching: .images) {
                        ImageSlotBox(title: "ФОН (BG)", image: bgImage, accent: .neonCyan)
                    }
                    .onChange(of: bgItem) { newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self),
                               let uiImage = UIImage(data: data) {
                                bgImage = uiImage
                            }
                        }
                    }
                    
                    if enableDepthEffect {
                        PhotosPicker(selection: $fgItem, matching: .images) {
                            ImageSlotBox(title: "ПЕРЕДНИЙ (FG)", image: fgImage, accent: .neonPink)
                        }
                        .onChange(of: fgItem) { newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self),
                                   let uiImage = UIImage(data: data) {
                                    fgImage = uiImage
                                }
                            }
                        }
                    }
                }
                
                if !statusText.isEmpty {
                    Text(statusText)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(.neonCyan)
                }
                
                // Build Button
                Button(action: generateTendiesFile) {
                    HStack {
                        Image(systemName: "bolt.fill")
                        Text("СГЕНЕРИРОВАТЬ .TENDIES")
                            .font(.system(size: 14, weight: .black, design: .monospaced))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(colors: [.neonCyan, .neonPurple], startPoint: .leading, endPoint: .trailing)
                    )
                    .foregroundColor(.black)
                    .cornerRadius(12)
                    .shadow(color: .neonCyan.opacity(0.5), radius: 10)
                }
                .disabled(bgImage == nil)
                .opacity(bgImage == nil ? 0.5 : 1.0)
            }
            .padding(.horizontal)
            .padding(.bottom, 30)
        }
        .sheet(isPresented: $showShare) {
            if let url = exportedURL {
                ShareSheet(items: [url])
            }
        }
    }
    
    private func generateTendiesFile() {
        guard let bg = bgImage, let bgData = bg.pngData() else { return }
        let uuid = UUID().uuidString.uppercased()
        var entries: [SimpleZipBuilder.Entry] = []
        
        // PosterBoard Descriptor Structure
        entries.append(.init(path: "descriptors/\(uuid)/version/1/bg/assets/background.png", data: bgData))
        
        var fileTargets = ["descriptors/\(uuid)/version/1/bg/assets/background.png"]
        
        if enableDepthEffect, let fg = fgImage, let fgData = fg.pngData() {
            entries.append(.init(path: "descriptors/\(uuid)/version/1/fg/assets/foreground.png", data: fgData))
            fileTargets.append("descriptors/\(uuid)/version/1/fg/assets/foreground.png")
        }
        
        // Nugget / PocketPoster compatible config.json
        let configDict: [String: Any] = [
            "title": wallpaperName.isEmpty ? "TendiesGod_Wall" : wallpaperName,
            "description": "Generated by TendiesGod iOS",
            "author": authorName.isEmpty ? "TendiesGod" : authorName,
            "format_version": "2",
            "domain": "AppDomain-com.apple.PosterBoard",
            "options": [
                [
                    "type": "replace",
                    "label": "Custom Wallpaper",
                    "files": fileTargets
                ]
            ]
        ]
        
        if let jsonData = try? JSONSerialization.data(withJSONObject: configDict, options: .prettyPrinted) {
            entries.append(.init(path: "config.json", data: jsonData))
        }
        
        let zipData = SimpleZipBuilder.buildZip(entries: entries)
        let safeName = wallpaperName.replacingOccurrences(of: " ", with: "_")
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(safeName).tendies")
        
        do {try zipData.write(to: tempURL)
exportedURL = tempURL
statusText = "Файл (safeName).tendies готов!"
showShare = true
} catch {
statusText = "Ошибка записи: (error.localizedDescription)"
}
}
}
// MARK: - 2. Passcode (.passthm) Builder
struct PasscodeCreatorView: View {
@State private var themeName = "CyberKeys"
@State private var keyImages: [Int: UIImage] = [:]
@State private var activeKeyForPicker: Int?
@State private var pickerItem: PhotosPickerItem?
@State private var exportedURL: URL?
@State private var showShare = false
let keypadLayout = [
[1, 2, 3],
[4, 5, 6],
[7, 8, 9],
[-1, 0, -2]
]
var body: some View {
ScrollView {
VStack(spacing: 16) {
VStack(alignment: .leading, spacing: 10) {
Text("// КЛАВИШИ ПАРОЛЯ (.PASSTHM)")
.font(.system(size: 11, weight: .bold, design: .monospaced))
.foregroundColor(.neonPink)
CyberTextField(placeholder: "Название пака кнопок", text: $themeName)
Text("Нажми на любую цифру ниже, чтобы загрузить свою картинку:")
.font(.system(size: 11, design: .monospaced))
.foregroundColor(.gray)
}
.padding()
.background(Color.cyberCard)
.cornerRadius(14)
// Keypad Grid
VStack(spacing: 14) {
ForEach(keypadLayout, id: .self) { row in
HStack(spacing: 20) {
ForEach(row, id: .self) { digit in
if digit >= 0 {
Button {
activeKeyForPicker = digit
} label: {
ZStack {
Circle()
.fill(Color.cyberCard)
.frame(width: 76, height: 76)
.overlay(
Circle().stroke(
keyImages[digit] != nil ? Color.neonPink : Color.neonCyan.opacity(0.4),
lineWidth: 2
)
)
if let img = keyImages[digit] {
Image(uiImage: img)
.resizable()
.scaledToFill()
.frame(width: 70, height: 70)
.clipShape(Circle())
} else {
VStack(spacing: 2) {
Text("(digit)")
.font(.system(size: 26, weight: .bold, design: .monospaced))
.foregroundColor(.white)
Image(systemName: "plus")
.font(.system(size: 10))
.foregroundColor(.neonCyan)
}
}
}
}
} else {
Circle()
.fill(Color.clear)
.frame(width: 76, height: 76)
}
}
}
}
}
.padding(.vertical, 8)
// Export .passthm
Button(action: exportPasscodeTheme) {
HStack {
Image(systemName: "square.and.arrow.up.fill")
Text("ЭКСПОРТ .PASSTHM ПАКА")
.font(.system(size: 14, weight: .black, design: .monospaced))
}
.frame(maxWidth: .infinity)
.padding(.vertical, 16)
.background(
LinearGradient(colors: [.neonPink, .neonPurple], startPoint: .leading, endPoint: .trailing)
)
.foregroundColor(.white)
.cornerRadius(12)
.shadow(color: .neonPink.opacity(0.5), radius: 10)
}
.disabled(keyImages.isEmpty)
.opacity(keyImages.isEmpty ? 0.5 : 1.0)
}
.padding(.horizontal)
.padding(.bottom, 30)
}
.photosPicker(isPresented: Binding(
get: { activeKeyForPicker != nil },
set: { if !$0 { activeKeyForPicker = nil } }
), selection: $pickerItem, matching: .images)
.onChange(of: pickerItem) { newItem in
guard let digit = activeKeyForPicker else { return }
Task {
if let data = try? await newItem?.loadTransferable(type: Data.self),
let uiImage = UIImage(data: data) {
keyImages[digit] = resizeImage(image: uiImage, targetSize: CGSize(width: 150, height: 150))
}
activeKeyForPicker = nil
pickerItem = nil
}
}
.sheet(isPresented: $showShare) {
if let url = exportedURL {
ShareSheet(items: [url])
}
}
}
private func resizeImage(image: UIImage, targetSize: CGSize) -> UIImage {
let renderer = UIGraphicsImageRenderer(size: targetSize)
return renderer.image { _ in
image.draw(in: CGRect(origin: .zero, size: targetSize))
}
}
private func exportPasscodeTheme() {
var entries: [SimpleZipBuilder.Entry] = []
for (digit, image) in keyImages {
if let pngData = image.pngData() {
entries.append(.init(path: "(digit).png", data: pngData))
}
}
let zipData = SimpleZipBuilder.buildZip(entries: entries)
let safeName = themeName.isEmpty ? "TendiesGod_Keys" : themeName.replacingOccurrences(of: " ", with: "_")
let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("(safeName).passthm")
do {
try zipData.write(to: tempURL)
exportedURL = tempURL
showShare = true
} catch {
print("Export error: (error)")
}
}
}
// MARK: - UI Helpers
struct CyberTextField: View {
let placeholder: String
@Binding var text: String
var body: some View {
TextField(placeholder, text: $text)
.font(.system(size: 14, design: .monospaced))
.padding(12)
.background(Color.cyberBg)
.foregroundColor(.white)
.cornerRadius(8)
.overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.neonCyan.opacity(0.3), lineWidth: 1))
}
}
struct ImageSlotBox: View {
let title: String
let image: UIImage?
let accent: Color
var body: some View {
VStack(spacing: 8) {
ZStack {
RoundedRectangle(cornerRadius: 12)
.fill(Color.cyberCard)
.frame(height: 190)
.overlay(
RoundedRectangle(cornerRadius: 12)
.stroke(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
.foregroundColor(accent)
)
if let img = image {
Image(uiImage: img)
.resizable()
.scaledToFill()
.frame(height: 186)
.clipShape(RoundedRectangle(cornerRadius: 11))
} else {
VStack(spacing: 8) {
Image(systemName: "photo.badge.plus")
.font(.title)
.foregroundColor(accent)
Text("ВЫБРАТЬ ФОТО")
.font(.system(size: 10, weight: .bold, design: .monospaced))
.foregroundColor(.gray)
}
}
}
Text(title)
.font(.system(size: 11, weight: .bold, design: .monospaced))
.foregroundColor(accent)
}
.frame(maxWidth: .infinity)
}
}
struct ShareSheet: UIViewControllerRepresentable {
let items: [Any]
func makeUIViewController(context: Context) -> UIActivityViewController {
UIActivityViewController(activityItems: items, applicationActivities: nil)
}
func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
// MARK: - Zero-Dependency Native ZIP Builder (.tendies & .passthm)
struct SimpleZipBuilder {
struct Entry {
let path: String
let data: Data
}
static func buildZip(entries: [Entry]) -> Data {
var zipData = Data()
var centralDirectory = Data()
for entry in entries {
let nameData = Data(entry.path.utf8)
let crc = crc32(entry.data)
let size = UInt32(entry.data.count)
let localHeaderOffset = UInt32(zipData.count)
// Local File Header
zipData.appendUInt32(0x04034b50)
zipData.appendUInt16(20)
zipData.appendUInt16(0)
zipData.appendUInt16(0) // Store (uncompressed)
zipData.appendUInt16(0)
zipData.appendUInt16(0)
zipData.appendUInt32(crc)
zipData.appendUInt32(size)
zipData.appendUInt32(size)
zipData.appendUInt16(UInt16(nameData.count))
zipData.appendUInt16(0)
zipData.append(nameData)
zipData.append(entry.data)
// Central Directory Header
centralDirectory.appendUInt32(0x02014b50)
centralDirectory.appendUInt16(20)
centralDirectory.appendUInt16(20)
centralDirectory.appendUInt16(0)
centralDirectory.appendUInt16(0)
centralDirectory.appendUInt16(0)
centralDirectory.appendUInt16(0)
centralDirectory.appendUInt32(crc)
centralDirectory.appendUInt32(size)
centralDirectory.appendUInt32(size)
centralDirectory.appendUInt16(UInt16(nameData.count))
centralDirectory.appendUInt16(0)
centralDirectory.appendUInt16(0)
centralDirectory.appendUInt16(0)
centralDirectory.appendUInt16(0)
centralDirectory.appendUInt32(0)
centralDirectory.appendUInt32(localHeaderOffset)
centralDirectory.append(nameData)
}
let cdOffset = UInt32(zipData.count)
let cdSize = UInt32(centralDirectory.count)
zipData.append(centralDirectory)
// End of Central Directory Record
zipData.appendUInt32(0x06054b50)
zipData.appendUInt16(0)
zipData.appendUInt16(0)
zipData.appendUInt16(UInt16(entries.count))
zipData.appendUInt16(UInt16(entries.count))
zipData.appendUInt32(cdSize)
zipData.appendUInt32(cdOffset)
zipData.appendUInt16(0)
return zipData
}
private static func crc32(_ data: Data) -> UInt32 {
var crc: UInt32 = 0xffffffff
for byte in data {
var temp = (crc ^ UInt32(byte)) & 0xff
for _ in 0..<8 {
temp = (temp & 1) != 0 ? (0xedb88320 ^ (temp >> 1)) : (temp >> 1)
}
crc = (crc >> 8) ^ temp
}
return crc ^ 0xffffffff
}
}
extension Data {
mutating func appendUInt16(_ value: UInt16) {
var v = value.littleEndian
append(Data(bytes: &v, count: 2))
}
mutating func appendUInt32(_ value: UInt32) {
var v = value.littleEndian
append(Data(bytes: &v, count: 4))
}
}
