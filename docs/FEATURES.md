# PrivacyToolKit — Features

> Source document for website content. Written to be fed to an AI assistant in the website dev environment. All facts below are taken from the app's source code (v1.1.2, build 22). Platforms: Android (min SDK 21) and iOS.

## Product summary

- **Name:** PrivacyToolKit (short name: PTK)
- **What it is:** A privacy-first, all-in-one file toolkit for mobile. It bundles 47 tools across 7 modules for PDFs, images, audio, video, archives, signatures and QR/barcodes.
- **Core promise:** Every tool runs entirely on the user's device. No file is uploaded, no account is needed, and no analytics or tracking is collected.
- **Developer:** Arockia Arulnathan (arockia.arulnathan@gmail.com)

### Suggested taglines (pick or adapt)

- "Your files never leave your phone."
- "47 offline tools. Zero uploads. Zero trace."
- "The all-in-one toolkit that works without the internet."

## Privacy & trust (key selling points)

| Pillar | What it means (use this wording or close to it) |
|---|---|
| 100% offline processing | Document conversion, compression, merging, image editing and background removal all run locally. Files are never sent to an external server. |
| Zero file retention | Files are processed in memory and sandboxed temporary directories. No permanent copy is kept; everything is cleared after use. |
| No logs or history | No behavior tracking, no diagnostics telemetry, no tracking logs. File names, sizes and operations are never recorded. |
| True redaction | Redacted PDF content is permanently burned out, not just visually hidden. |
| Strong encryption | PDF protection uses AES-256 password encryption. |
| Minimal permissions | Storage/media access is requested only to open files the user explicitly selects. Microphone access is used only by the Voice Recorder. |
| On-device storage | Output files are saved directly to the device and can be shared via the system share sheet. |

## App experience

- **Module hub home screen:** Seven module cards with a time-aware greeting; tap a module to open its tool grid.
- **Favourite tools:** Star any tool to pin it to a "Favourite Tools" section on the home screen for one-tap access.
- **Themes:** System, light and dark theme options, with a theme-aware gradient home screen and glass-style cards.
- **Recent files:** The PDF module shows recent PDFs for quick re-use.
- **Result sheet:** After each operation, a result sheet lets the user open or share the output.
- **Onboarding:** A short first-run intro covering offline use, privacy, on-device storage and true redaction.
- **About & Zero-Trace Policy:** An in-app screen explaining the privacy architecture and developer info.

## Modules and tools

### 1. PDF Tools (15 tools)

Merge, split, redact, compress, rotate, protect and convert PDFs on-device.

| Tool | What it does |
|---|---|
| Merge PDFs | Combine multiple PDF files into one |
| Split PDF | Divide a PDF into individual pages or page ranges |
| Redact | Permanently remove sensitive content |
| Compress | Reduce file size without losing quality |
| Reorder Pages | Drag, delete or rotate individual pages |
| Rotate Pages | Rotate selected pages by 90, 180 or 270 degrees |
| Protect PDF | Encrypt with AES-256 password protection |
| Unlock PDF | Remove the password from a protected PDF |
| Add Page Numbers | Stamp page numbers in any position |
| Add Watermark | Overlay a diagonal text watermark on all pages |
| PDF to Image | Export each page as JPG or PNG |
| Images to PDF | Combine images into a single PDF document |
| PDF to Word | Extract text into an editable .docx file |
| PDF to Markdown | Convert content to structured .md text |
| Edit PDF | Edit text in place, draw, and add text notes |

### 2. Image Tools (9 tools)

Convert, resize, compress, crop, rotate, flip and filter images offline.

| Tool | What it does |
|---|---|
| Convert Format | Change between JPEG, PNG, WebP and BMP |
| Resize Image | Change dimensions with aspect-ratio lock |
| Compress | Reduce file size by adjusting JPEG quality |
| Crop Image | Cut and frame images with grid guidelines |
| Rotate Image | Rotate by 90, 180 or 270 degrees |
| Flip Image | Mirror horizontally or vertically |
| Filters & Effects | Grayscale, sepia, brightness and contrast |
| Add Watermark | Overlay a custom text watermark |
| Remove Background | Erase solid-colour or green-screen backgrounds |

### 3. Signatures (1 tool)

Create, manage and apply signatures to documents offline.

- Draw a signature with finger or stylus, or import one from an image.
- Store multiple signatures securely on the device.
- Apply a saved signature to a **PDF, JPEG, PNG or WebP** file: pick the page, place it, then save the signed document.
- Signed files can be shared straight from the app.

### 4. Audio Tools (8 tools)

Trim, merge, convert and process audio entirely on-device.

| Tool | What it does |
|---|---|
| Trim Audio | Cut audio to a specific time range |
| Merge Audio | Join multiple audio clips into one |
| Convert Format | Convert between MP3, WAV, AAC, FLAC and more |
| Change Volume | Increase or decrease loudness |
| Change Speed | Play faster or slower (0.5x – 2.0x) |
| Reverse Audio | Play audio backwards |
| Extract from Video | Save the audio track from a video file |
| Voice Recorder | Record audio directly from the microphone |

### 5. Video Tools (10 tools)

Trim, merge, compress, rotate and overlay text on videos offline.

| Tool | What it does |
|---|---|
| Trim Video | Cut video to a specific time range |
| Merge Videos | Concatenate multiple clips into one |
| Rotate Video | Rotate 90°, 180° or 270° |
| Crop Video | Remove borders or trim frame edges |
| Resize Video | Change video resolution |
| Compress Video | Reduce file size using H.264 encoding |
| Convert Format | Convert between MP4, MKV, AVI, MOV and more |
| Change Speed | Play faster or slower (0.5x – 2.0x) |
| Adjust Volume | Increase, decrease or mute the audio track |
| Add Text Overlay | Burn text onto the video frames |

### 6. Archive Tools (2 tools)

Create ZIP archives and extract common archive formats on-device.

| Tool | What it does |
|---|---|
| Create ZIP | Compress multiple files into a single .zip archive |
| Extract Archive | Decompress ZIP, TAR, GZ and BZ2 archives |

### 7. QR & Barcode (2 tools)

| Tool | What it does |
|---|---|
| QR Code Generator | Generate customizable QR codes offline |
| Barcode Generator | Generate customizable barcodes offline |

## Tool count summary

| Module | Tools |
|---|---|
| PDF Tools | 15 |
| Image Tools | 9 |
| Signatures | 1 |
| Audio Tools | 8 |
| Video Tools | 10 |
| Archive Tools | 2 |
| QR & Barcode | 2 |
| **Total** | **47** |

## Writing guidance for the website

- Lead with privacy and offline use; they are the differentiator versus online converters that require uploads.
- Group the feature section by module, in the order above (PDF first, it is the flagship).
- Suggested FAQ topics: "Does it need internet?" (No), "Are my files uploaded?" (No), "Does it need an account?" (No), "What permissions does it use?" (storage/media access to open selected files; microphone for Voice Recorder only), "Which platforms?" (Android and iOS).
- Do not claim features that are not listed here (e.g. cloud sync, OCR, accounts, web version).
- Tool names and counts can change as the app grows; the source of truth is `lib/core/modules/module_registry.dart`.
