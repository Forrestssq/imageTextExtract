import Foundation
import Vision
import AppKit

func extractText(from imageURL: URL) -> String? {
    guard let image = NSImage(contentsOf: imageURL),
          let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fputs("警告: 无法加载图片 \(imageURL.lastPathComponent)\n", stderr)
        return nil
    }

    let semaphore = DispatchSemaphore(value: 0)
    var result = ""

    let request = VNRecognizeTextRequest { req, error in
        defer { semaphore.signal() }
        if let error = error {
            fputs("警告: 识别失败 \(imageURL.lastPathComponent): \(error.localizedDescription)\n", stderr)
            return
        }
        guard let observations = req.results as? [VNRecognizedTextObservation] else { return }
        result = observations
            .compactMap { $0.topCandidates(1).first?.string }
            .joined(separator: "\n")
    }

    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true
    // 支持中英文
    request.recognitionLanguages = ["zh-Hans", "zh-Hant", "en-US"]

    let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
    do {
        try handler.perform([request])
    } catch {
        fputs("警告: 请求失败 \(imageURL.lastPathComponent): \(error.localizedDescription)\n", stderr)
        semaphore.signal()
    }

    semaphore.wait()
    return result.isEmpty ? nil : result
}

func main() {
    let args = CommandLine.arguments

    guard args.count >= 2 else {
        print("用法: extract <图片文件夹路径> [输出文件路径]")
        print("示例: extract ~/Pictures/screenshots output.txt")
        exit(1)
    }

    let folderPath = (args[1] as NSString).expandingTildeInPath
    let outputPath: String
    if args.count >= 3 {
        outputPath = (args[2] as NSString).expandingTildeInPath
    } else {
        outputPath = (folderPath as NSString).appendingPathComponent("extracted_text.txt")
    }

    let folderURL = URL(fileURLWithPath: folderPath)
    var isDir: ObjCBool = false
    guard FileManager.default.fileExists(atPath: folderPath, isDirectory: &isDir), isDir.boolValue else {
        fputs("错误: 文件夹不存在: \(folderPath)\n", stderr)
        exit(1)
    }

    let imageExtensions: Set<String> = ["jpg", "jpeg", "png", "heic", "heif", "tiff", "tif", "bmp", "gif", "webp"]
    let allFiles: [URL]
    do {
        allFiles = try FileManager.default.contentsOfDirectory(
            at: folderURL,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        )
    } catch {
        fputs("错误: 无法读取文件夹: \(error.localizedDescription)\n", stderr)
        exit(1)
    }

    let imageFiles = allFiles
        .filter { imageExtensions.contains($0.pathExtension.lowercased()) }
        .sorted { $0.lastPathComponent < $1.lastPathComponent }

    guard !imageFiles.isEmpty else {
        fputs("错误: 文件夹中没有找到图片文件\n", stderr)
        exit(1)
    }

    print("找到 \(imageFiles.count) 张图片，开始提取文字...")

    var outputLines: [String] = []
    for (index, imageURL) in imageFiles.enumerated() {
        print("[\(index + 1)/\(imageFiles.count)] 处理: \(imageURL.lastPathComponent)")
        if let text = extractText(from: imageURL) {
            outputLines.append("=== \(imageURL.lastPathComponent) ===")
            outputLines.append(text)
            outputLines.append("")
        } else {
            outputLines.append("=== \(imageURL.lastPathComponent) ===")
            outputLines.append("（未识别到文字）")
            outputLines.append("")
        }
    }

    let output = outputLines.joined(separator: "\n")
    do {
        try output.write(toFile: outputPath, atomically: true, encoding: .utf8)
        print("\n完成！结果已保存到: \(outputPath)")
    } catch {
        fputs("错误: 无法写入输出文件: \(error.localizedDescription)\n", stderr)
        exit(1)
    }
}

main()
