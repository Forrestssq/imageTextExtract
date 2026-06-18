# imageExtractText

Extract text from images using macOS Vision API.

使用 macOS Vision 框架批量提取图片中的文字，拼合为单个文本文件。

---

## Requirements / 环境要求

- macOS 13 or later / macOS 13 及以上
- No additional dependencies / 无需额外依赖

---

## Build / 编译

```bash
bash build.sh
```

This produces an `extract` binary in the same directory.

编译后生成 `extract` 可执行文件。

---

## Usage / 使用方法

```bash
# Output saved to <folder>/extracted_text.txt
# 结果保存到图片文件夹内的 extracted_text.txt
./extract <图片文件夹>

# Specify output file / 指定输出文件
./extract <图片文件夹> <输出文件路径>
```

**Examples / 示例**

```bash
./extract ~/Pictures/screenshots
./extract ~/Documents/book_pages ~/Desktop/book.txt
```

---

## Supported Formats / 支持格式

`jpg` · `jpeg` · `png` · `heic` · `heif` · `tiff` · `tif` · `bmp` · `gif` · `webp`

---

## Output Format / 输出格式

Images are processed in filename order. Each image's text is prefixed with its filename.

按文件名顺序处理，每张图片的文字前附文件名标题。

```
=== image1.png ===
第一张图片识别出的文字内容

=== image2.jpg ===
第二张图片识别出的文字内容
```

---

## Notes / 说明

- Recognizes Simplified Chinese, Traditional Chinese, and English simultaneously.
  同时识别简体中文、繁体中文和英文。
- The warning `Unable to find a valid E5` on first run is harmless — it comes from the system framework and does not affect recognition accuracy.
  首次运行时出现的 `Unable to find a valid E5` 警告来自系统框架，不影响识别结果。
