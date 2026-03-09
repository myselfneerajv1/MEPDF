# 📄 PDF PRO Editor – Enhanced PRD v7.1.0
## Part 2: Functional Requirements – Deep Analysis & Improvements

---

## 5. FUNCTIONAL REQUIREMENTS – CRITICAL ANALYSIS

### 🔴 Top-Level Issues Identified

| **Issue** | **Impact** | **Recommendation** |
|---|---|---|
| **120+ FRs for 1 developer** | Scope creep, burnout, quality compromise | Strict MVP of 35 FRs, defer 85+ to post-launch |
| **No dependency mapping** | Can't parallelize or sequence work | Added dependency graph below |
| **Missing acceptance criteria** | Ambiguous "done" state | Added measurable criteria per FR |
| **No data model backing** | FRs don't map to entities | Added entity-relationship model |
| **Inconsistent priority labels** | P0/P1/P2 used but no capacity mapping | P0 = MVP (35), P1 = v1.1, P2 = v2.0 |

---

### 5.1 PDF Reader Module – Enhanced (FR-101 to FR-120)

#### ✅ What's Good
- Comprehensive error handling defined for FR-101
- Performance targets specified (< 1.5s for 10MB)
- UI mapping to specific screens

#### ⚠️ Improvements Needed

| **FR** | **Issue** | **Enhancement** |
|---|---|---|
| FR-101 | "3 attempts max" for password is too restrictive | Change to **5 attempts with exponential backoff** (1s, 2s, 4s, 8s, 16s) |
| FR-103 | Zoom range 0.5x-5x | Add **"fit to width" and "fit to page"** as preset zoom levels |
| FR-105 | Text search debounce 300ms | Add **regex search option** for power users (P2) |
| FR-107 | Thumbnail LRU cache 30MB | **Too high for budget devices.** Adaptive cache: 15MB (≤3GB RAM), 30MB (4-6GB), 50MB (≥8GB) |
| FR-109 | Cap at 50 recent items | Add **"Clear All" button** and **grouping by Today/Yesterday/This Week** |
| FR-111 | TTS with flutter_tts | Add **speed control (0.5x-2x)** and **highlight-while-reading** |
| FR-119 | Reading progress stored | Add **sync progress across reinstalls** using export/import settings (stays offline) |

#### 🆕 Missing Features for Reader

| **New FR** | **Feature** | **Priority** | **Rationale** |
|---|---|---|---|
| FR-121 | **Split-screen reading** | P2 | Compare two parts of same document |
| FR-122 | **Gesture customization** | P2 | Custom swipe/tap actions for power users |
| FR-123 | **Page color inversion** | P1 | True AMOLED dark mode for battery savings |
| FR-124 | **Reading statistics** | P2 | Pages read, time spent, reading speed |

#### 📊 MVP Filter for Reader (Only these ship in v1.0)

| **MVP** | **FR-ID** | **Feature** |
|---|---|---|
| ✅ | FR-101 | Open PDF |
| ✅ | FR-102 | Page Navigation |
| ✅ | FR-103 | Zoom Controls |
| ✅ | FR-105 | Text Search |
| ✅ | FR-107 | Thumbnail View |
| ✅ | FR-108 | Bookmarks |
| ✅ | FR-109 | Recent Files |
| ✅ | FR-110 | Reading Modes (Day/Night only) |
| ✅ | FR-114 | Copy Text |
| ✅ | FR-115 | Share |
| ✅ | FR-119 | Reading Progress |
| ❌ | FR-104,106,111-113,116-118,120 | Deferred to v1.1 |

---

### 5.2 PDF Editor & Annotation Module – Enhanced (FR-201 to FR-220)

#### ⚠️ Critical Architecture Issue

> [!CAUTION]
> The PRD doesn't specify the **annotation storage format**. This is a make-or-break architectural decision:
> 
> **Option A:** Store annotations as PDF annotations (standard) → Interoperable but complex  
> **Option B:** Store as app-specific overlay (Hive/JSON) → Simpler but proprietary  
> **Recommended:** **Hybrid** – Store as app overlay during editing, flatten to PDF standard on save/export

#### Improvements

| **FR** | **Issue** | **Enhancement** |
|---|---|---|
| FR-204 | "Warn at 500 strokes" | Implement **stroke simplification** (Ramer-Douglas-Peucker) to handle unlimited strokes efficiently |
| FR-207 | Image too large → compress | Specify: **auto-resize to max 2048px** on longest edge, quality 85% JPEG |
| FR-208 | Signature draw/type/upload | Add **date stamp** option alongside signature |
| FR-212 | Undo/Redo max 50 steps | Store as **Command pattern** with serialization for crash recovery |
| FR-215 | Save edited PDF | Clarify: Does "Save" create a **new file** or **modify in-place**? Recommend: Always copy-on-write with backup |
| FR-216 | Auto-save every 60s | **Too frequent** for large files. Use **change-detection**: auto-save 30s after last edit, not on timer |

#### 📊 MVP Filter for Editor

| **MVP** | **FR-ID** | **Feature** |
|---|---|---|
| ✅ | FR-201-203 | Highlight/Underline/Strikethrough |
| ✅ | FR-204 | Freehand Drawing (pen only) |
| ✅ | FR-206 | Text Box |
| ✅ | FR-208 | Signature (draw only) |
| ✅ | FR-209 | Eraser |
| ✅ | FR-210-211 | Color Picker + Thickness |
| ✅ | FR-212 | Undo/Redo |
| ✅ | FR-215 | Save |
| ❌ | FR-205,207,213-214,216-220 | Deferred to v1.1 |

---

### 5.3 Page Management Module – Enhanced (FR-301 to FR-315)

#### Improvements

| **FR** | **Issue** | **Enhancement** |
|---|---|---|
| FR-301 | Merge 2-100 files | Add **estimated output size** preview before merge. **Memory concern:** 100 × 50MB = 5GB – implement streaming merge, not in-memory |
| FR-302 | Split by range | Add **visual range selector** with page thumbnail preview, not just text input |
| FR-304 | Extract pages | Add **"Extract as images"** option alongside "Extract as PDF" |
| FR-305 | Delete pages | ⚠️ **Destructive operation** – must create backup before deletion. Add "Move to Recycle Bin" option |
| FR-312 | Watermark | Add **watermark templates** (CONFIDENTIAL, DRAFT, APPROVED, COPY) |
| FR-313 | Bates numbering | This is a **niche legal feature**. Definitely P2/post-launch |

#### 📊 MVP Filter for Page Management

| **MVP** | **FR-ID** | **Feature** |
|---|---|---|
| ✅ | FR-301 | Merge PDF (limit: 10 files) |
| ✅ | FR-302 | Split by Range |
| ✅ | FR-304 | Extract Pages |
| ✅ | FR-305 | Delete Pages |
| ✅ | FR-306 | Reorder Pages |
| ✅ | FR-307 | Rotate Pages |
| ❌ | FR-303,308-315 | Deferred |

---

### 5.4 Conversion Module – Enhanced (FR-401 to FR-413)

> [!WARNING]
> **Offline Word/Excel/PPT conversion is extremely complex.** The `docx`, `excel`, `pptx` Dart packages have limited rendering fidelity. Conversion quality will be noticeably lower than cloud services. **Set user expectations** with "Basic conversion – complex formatting may differ" disclaimers.

| **FR** | **Issue** | **Enhancement** |
|---|---|---|
| FR-401 | Image to PDF | Add **auto-orientation detection** (portrait/landscape per image) |
| FR-402 | PDF to Image | Specify **DPI options**: 72 (screen), 150 (standard), 300 (print) |
| FR-405 | HTML to PDF | **Remove from scope.** HTML rendering offline is extremely complex |
| FR-406-408 | Office to PDF | **Significant quality limitations offline.** Add honest quality indicators |
| FR-410-412 | PDF to Office | 🔴 **Nearly impossible offline with good quality.** Move to P2 with cloud option |

#### 📊 MVP Filter for Conversion

| **MVP** | **FR-ID** | **Feature** |
|---|---|---|
| ✅ | FR-401 | Image to PDF |
| ✅ | FR-402 | PDF to Image |
| ✅ | FR-404 | PDF to Text |
| ❌ | All others | Deferred – quality risk too high for launch |

---

### 5.5 Security Module – Enhanced (FR-501 to FR-509)

| **FR** | **Enhancement** |
|---|---|
| FR-501 | Add **password strength meter** with visual indicator (weak/medium/strong). Enforce minimum 6 chars for owner password |
| FR-504 | Redaction: Add **verification step** – show redacted preview before saving. **Irreversible operation warning** with checkbox confirmation |
| FR-507 | App Lock: Add **auto-lock on screenshot** option. Add **panic button** (quick-lock gesture) |
| FR-508 | Secure Delete: Specify **3-pass overwrite** (DoD 5220.22-M standard) |

#### 📊 MVP Filter for Security

| **MVP** | **FR-ID** | **Feature** |
|---|---|---|
| ✅ | FR-501 | Add Password |
| ✅ | FR-502 | Remove Password |
| ✅ | FR-505 | Digital Signature (basic) |
| ❌ | FR-503,504,506-509 | Deferred |

---

### 5.6-5.12 Remaining Modules – Summary Improvements

#### Scan & Camera (5.6)
- **Add:** Aspect ratio presets (A4, Letter, Legal, ID Card)
- **Add:** Multi-page counter overlay during batch scan
- **Fix:** Edge detection algorithm specification missing – recommend **OpenCV via FFI** or **Google ML Kit Object Detection**
- **MVP:** FR-601 (scanner), FR-603 (batch), FR-605 (crop), FR-606 (rotate), FR-612 (save as PDF)

#### File Management (5.7)
- **Add:** Storage quota warnings at 80%/90%/95%
- **Add:** Duplicate file detection (hash-based)
- **Fix:** FR-703 Recycle Bin "30 days auto-delete" – make configurable (7/14/30/Never)
- **MVP:** FR-701-704, FR-706-709, FR-711-712

#### Advanced Tools (5.8)
- **Fix:** FR-801 compression "4 quality levels" – specify: Low (150 DPI), Medium (200 DPI), High (250 DPI), Maximum (300 DPI)
- **MVP:** FR-801 only (Compress PDF)

#### OCR (5.9)
- **Fix:** "3 pages/month" free limit is too restrictive. **Recommend 10 pages/month** for meaningful trial
- **Enhancement:** Add confidence score display per recognized text block
- **MVP:** FR-901 (basic image OCR), FR-903 (English + Hindi)

#### Send to PC (5.10)
- **Add:** mDNS discovery so PC browser auto-finds the phone
- **Fix:** Security – default to **HTTPS with self-signed cert** not plain HTTP
- **MVP:** Defer entirely to v1.1 (nice-to-have, not essential)

#### Document Viewer (5.11)
- **Critical:** This is scope creep. A PDF app shouldn't be an office suite
- **Recommendation:** MVP should only support **viewing** .docx/.xlsx/.pptx, not editing
- **MVP:** FR-1101-1103 (viewers only, basic rendering)

#### AI Features (5.12)
- **Defer entirely to v2.0+**. On-device AI requires significant device capabilities and increases APK dramatically
