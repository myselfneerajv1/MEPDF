# 📊 PDF PRO Editor – Workflow & Architecture Diagrams

---

## 1. High-Level Application Architecture

```mermaid
graph TD
    subgraph Presentation["🎨 Presentation Layer"]
        UI["Screens & Widgets"]
        SM["State Management<br/>Riverpod"]
    end

    subgraph Application["⚙️ Application Layer"]
        UC["Use Cases"]
        SVC["Services"]
    end

    subgraph Domain["🏛️ Domain Layer"]
        ENT["Entities<br/>PDFDocument, Folder,<br/>Annotation, Bookmark"]
        VO["Value Objects<br/>PageRange, Color,<br/>FileSize, Permissions"]
        REPO_I["Repository Interfaces"]
    end

    subgraph Data["💾 Data Layer"]
        REPO["Repository Implementations"]
        DS_LOCAL["Local Data Source<br/>Hive + SQLite"]
        DS_FILE["File System Source<br/>path_provider"]
        DS_PDF["PDF Engine<br/>Syncfusion"]
    end

    subgraph Infrastructure["🔧 Infrastructure"]
        FS["File System"]
        CAM["Camera"]
        BIO["Biometric Auth"]
        TTS_E["TTS Engine"]
        PRINT["Print Service"]
    end

    UI --> SM
    SM --> UC
    UC --> SVC
    UC --> REPO_I
    REPO_I --> REPO
    REPO --> DS_LOCAL
    REPO --> DS_FILE
    REPO --> DS_PDF
    DS_FILE --> FS
    DS_PDF --> FS

    style Presentation fill:#E3F2FD,stroke:#1565C0
    style Application fill:#F3E5F5,stroke:#7B1FA2
    style Domain fill:#E8F5E9,stroke:#2E7D32
    style Data fill:#FFF3E0,stroke:#E65100
    style Infrastructure fill:#ECEFF1,stroke:#455A64
```

---

## 2. Complete User Flow – Graph TD

```mermaid
graph TD
    START["🚀 App Launch"] --> SPLASH["Splash Screen<br/>2s max"]
    SPLASH --> ONBOARD_CHECK{"First Launch?"}

    ONBOARD_CHECK -->|Yes| OB1["Onboarding Slide 1<br/>Welcome"]
    OB1 --> OB2["Onboarding Slide 2<br/>Features Overview"]
    OB2 --> OB3["Onboarding Slide 3<br/>Privacy Promise"]
    OB3 --> PERM["Permission Request<br/>Storage + Camera"]
    PERM --> HOME

    ONBOARD_CHECK -->|No| LOCK_CHECK{"App Lock<br/>Enabled?"}
    LOCK_CHECK -->|Yes| AUTH["PIN / Biometric"]
    AUTH -->|Success| HOME["🏠 Home Screen"]
    AUTH -->|Fail x5| LOCKOUT["30s Lockout"]
    LOCKOUT --> AUTH
    LOCK_CHECK -->|No| HOME

    HOME --> TAB_FILES["📁 Files Tab"]
    HOME --> TAB_TOOLS["🛠️ Tools Tab"]
    HOME --> TAB_SETTINGS["⚙️ Settings Tab"]
    HOME --> RECENT["Recent Files<br/>Quick Access"]
    HOME --> FAV["⭐ Favorites"]

    %% File Management Flow
    TAB_FILES --> BROWSE["File Browser<br/>List/Grid View"]
    BROWSE --> SORT["Sort<br/>Name/Date/Size"]
    BROWSE --> SEARCH["🔍 Search Files"]
    BROWSE --> FOLDER["📂 Create Folder"]
    BROWSE --> SELECT["Multi-Select<br/>Batch Operations"]
    BROWSE --> OPEN_PDF["Open PDF"]
    SELECT --> BATCH_DELETE["Batch Delete"]
    SELECT --> BATCH_MOVE["Batch Move/Copy"]
    SELECT --> BATCH_SHARE["Batch Share"]
    BATCH_DELETE --> RECYCLE["♻️ Recycle Bin"]

    %% PDF Reader Flow
    OPEN_PDF --> PWD_CHECK{"Password<br/>Protected?"}
    PWD_CHECK -->|Yes| PWD_INPUT["Enter Password<br/>5 attempts"]
    PWD_INPUT -->|Correct| VIEWER
    PWD_INPUT -->|Wrong x5| PWD_FAIL["Access Denied"]
    PWD_CHECK -->|No| VIEWER["📖 PDF Viewer"]

    VIEWER --> NAV["Page Navigation<br/>Swipe/Jump/Indicator"]
    VIEWER --> ZOOM["Zoom Controls<br/>Pinch/Double-tap"]
    VIEWER --> THUMB["Thumbnail Grid"]
    VIEWER --> SEARCH_TEXT["🔍 Text Search"]
    VIEWER --> TOC["Table of Contents"]
    VIEWER --> BOOK["📌 Bookmarks"]
    VIEWER --> MODES["Reading Modes<br/>Day/Night/Sepia"]
    VIEWER --> TTS_READ["🔊 Read Aloud"]
    VIEWER --> COPY["Copy Text"]
    VIEWER --> SHARE_PDF["Share"]
    VIEWER --> PRINT_PDF["Print"]
    VIEWER --> EDIT_MODE["✏️ Edit Mode"]
    VIEWER --> INFO["ℹ️ File Info"]

    %% PDF Editor Flow
    EDIT_MODE --> HIGHLIGHT["Highlight"]
    EDIT_MODE --> UNDERLINE["Underline"]
    EDIT_MODE --> STRIKE["Strikethrough"]
    EDIT_MODE --> DRAW["✏️ Freehand Draw"]
    EDIT_MODE --> TEXT_BOX["📝 Add Text"]
    EDIT_MODE --> SIGN["✍️ Signature"]
    EDIT_MODE --> IMG_INSERT["🖼️ Insert Image"]
    EDIT_MODE --> SHAPES["⬜ Shapes"]
    EDIT_MODE --> ERASER["Eraser"]
    EDIT_MODE --> UNDO["↩️ Undo/Redo"]

    DRAW --> COLOR["🎨 Color Picker"]
    DRAW --> THICK["Line Thickness"]
    TEXT_BOX --> FONT["Font Settings<br/>Family/Size/Color"]
    SIGN --> SIGN_DRAW["Draw Signature"]
    SIGN --> SIGN_TYPE["Type Signature"]
    SIGN --> SIGN_UPLOAD["Upload Signature"]

    EDIT_MODE --> SAVE["💾 Save"]
    SAVE --> SAVE_OVER["Overwrite"]
    SAVE --> SAVE_AS["Save As New"]

    %% Tools Flow
    TAB_TOOLS --> MERGE["🔗 Merge PDF"]
    TAB_TOOLS --> SPLIT["✂️ Split PDF"]
    TAB_TOOLS --> COMPRESS["📦 Compress"]
    TAB_TOOLS --> IMG2PDF["🖼️→📄 Image to PDF"]
    TAB_TOOLS --> PDF2IMG["📄→🖼️ PDF to Image"]
    TAB_TOOLS --> ADD_PWD["🔒 Add Password"]
    TAB_TOOLS --> REM_PWD["🔓 Remove Password"]
    TAB_TOOLS --> SCAN["📷 Scanner"]
    TAB_TOOLS --> OCR_TOOL["🔤 OCR"]
    TAB_TOOLS --> ROTATE["🔄 Rotate Pages"]
    TAB_TOOLS --> EXTRACT["Extract Pages"]
    TAB_TOOLS --> DELETE_PAGE["Delete Pages"]
    TAB_TOOLS --> REORDER["Reorder Pages"]
    TAB_TOOLS --> PDF2TXT["PDF to Text"]

    %% Scanner Flow
    SCAN --> CAM_PREVIEW["Camera Preview<br/>Edge Detection"]
    CAM_PREVIEW --> CAPTURE["Capture"]
    CAM_PREVIEW --> AUTO_CAP["Auto-Capture<br/>1.5s stable"]
    CAPTURE --> CROP_EDIT["✂️ Crop & Adjust"]
    CROP_EDIT --> FILTER["Filters<br/>B&W/Color/Magic"]
    FILTER --> BATCH_ADD{"Add More?"}
    BATCH_ADD -->|Yes| CAM_PREVIEW
    BATCH_ADD -->|No| SCAN_REORDER["Reorder Scanned Pages"]
    SCAN_REORDER --> SCAN_SAVE["Save as PDF/Images"]

    %% Merge Flow
    MERGE --> PICK_FILES["Select 2-10 Files"]
    PICK_FILES --> REORDER_MERGE["Drag to Reorder"]
    REORDER_MERGE --> MERGE_EXEC["⏳ Processing"]
    MERGE_EXEC --> MERGE_DONE["✅ Merged PDF"]

    %% Compress Flow
    COMPRESS --> PICK_QUALITY["Quality Level<br/>Low/Med/High/Max"]
    PICK_QUALITY --> SIZE_PREVIEW["Size Preview<br/>Before/After"]
    SIZE_PREVIEW --> COMPRESS_EXEC["⏳ Compressing"]
    COMPRESS_EXEC --> COMPRESS_DONE["✅ Compressed"]

    %% Settings Flow
    TAB_SETTINGS --> THEME["Theme<br/>Light/Dark/System"]
    TAB_SETTINGS --> LANG["Language<br/>12+ languages"]
    TAB_SETTINGS --> READER_SETTINGS["Reader Defaults"]
    TAB_SETTINGS --> APP_LOCK_SET["App Lock Setup"]
    TAB_SETTINGS --> ABOUT["About & Licenses"]
    TAB_SETTINGS --> PRIVACY["Privacy Policy"]
    TAB_SETTINGS --> STORAGE_INFO["Storage Info"]

    style HOME fill:#4CAF50,color:#fff
    style VIEWER fill:#2196F3,color:#fff
    style EDIT_MODE fill:#FF9800,color:#fff
    style TAB_TOOLS fill:#9C27B0,color:#fff
    style SCAN fill:#00BCD4,color:#fff
```

---

## 3. Feature Dependency Graph

```mermaid
graph TD
    subgraph Foundation["Phase 1: Foundation"]
        F1["Flutter Project Setup"]
        F2["Design System & Theme"]
        F3["Database Setup<br/>Hive + SQLite"]
        F4["Riverpod DI"]
        F5["Navigation & Routing"]
        F6["Core Widgets Library"]
        F7["Permission Handler"]
        F8["File System Service"]
    end

    subgraph FilesMgmt["Phase 2: File Management"]
        FM1["File Browser"]
        FM2["Import/Organize"]
        FM3["Search & Sort"]
        FM4["Recycle Bin"]
        FM5["Favorites"]
    end

    subgraph Reader["Phase 3: PDF Reader"]
        R1["PDF Viewer<br/>Syncfusion"]
        R2["Page Navigation"]
        R3["Zoom Controls"]
        R4["Thumbnails"]
        R5["Bookmarks"]
        R6["Text Search"]
        R7["Reading Modes"]
        R8["Copy/Share/Print"]
    end

    subgraph Editor["Phase 4: PDF Editor"]
        E1["Annotation Engine"]
        E2["Highlight/Underline"]
        E3["Freehand Drawing"]
        E4["Text Boxes"]
        E5["Signature"]
        E6["Undo/Redo"]
        E7["Save System"]
    end

    subgraph Tools["Phase 5: Core Tools"]
        T1["Merge PDF"]
        T2["Split PDF"]
        T3["Compress PDF"]
        T4["Image to PDF"]
        T5["PDF to Image"]
        T6["Password Protect"]
    end

    subgraph Scanner["Phase 6: Scanner"]
        S1["Camera Integration"]
        S2["Edge Detection"]
        S3["Crop & Enhance"]
        S4["Batch Scan"]
        S5["Save as PDF"]
    end

    %% Dependencies
    F1 --> F2 & F3 & F4
    F2 --> F6
    F3 --> F4
    F4 --> F5
    F5 --> F6
    F6 --> F7
    F7 --> F8

    F8 --> FM1
    F6 --> FM1
    FM1 --> FM2 & FM3
    FM2 --> FM4 & FM5

    F8 --> R1
    FM1 --> R1
    R1 --> R2 & R3
    R2 --> R4
    R1 --> R5 & R6 & R7 & R8

    R1 --> E1
    E1 --> E2 & E3 & E4 & E5
    E1 --> E6
    E6 --> E7

    F8 --> T1 & T2 & T3 & T4 & T5 & T6
    R1 --> T2

    F7 --> S1
    S1 --> S2
    S2 --> S3
    S3 --> S4
    S4 --> S5
    T4 --> S5

    style Foundation fill:#E8EAF6,stroke:#283593
    style FilesMgmt fill:#E0F2F1,stroke:#004D40
    style Reader fill:#E3F2FD,stroke:#0D47A1
    style Editor fill:#FFF3E0,stroke:#E65100
    style Tools fill:#F3E5F5,stroke:#4A148C
    style Scanner fill:#E0F7FA,stroke:#006064
```

---

## 4. Data Flow Diagram

```mermaid
graph LR
    subgraph Input["📥 Input Sources"]
        FS_IN["File System<br/>PDF/Image Files"]
        CAM_IN["Camera<br/>Scanned Documents"]
        IMPORT["File Picker<br/>External Files"]
    end

    subgraph Processing["⚙️ Processing Engine"]
        PARSE["PDF Parser<br/>Syncfusion"]
        RENDER["Page Renderer"]
        ANNOT_ENG["Annotation Engine"]
        MERGE_ENG["Merge Engine<br/>Isolate"]
        SPLIT_ENG["Split Engine<br/>Isolate"]
        COMP_ENG["Compress Engine<br/>Isolate"]
        CONV_ENG["Conversion Engine<br/>Isolate"]
        OCR_ENG["OCR Engine<br/>ML Kit"]
        SCAN_ENG["Scan Processor<br/>Edge Detection"]
    end

    subgraph Storage["💾 Storage"]
        DB["Database<br/>Hive + SQLite"]
        CACHE["Thumbnail Cache<br/>LRU 15-50MB"]
        TEMP["Temp Directory<br/>Auto-cleanup"]
        APP_DIR["App Documents<br/>Organized Folders"]
    end

    subgraph Output["📤 Output"]
        DISPLAY["Screen Display"]
        SHARE_OUT["Share Intent"]
        PRINT_OUT["Print Service"]
        EXPORT["Exported Files"]
    end

    FS_IN --> PARSE
    CAM_IN --> SCAN_ENG
    IMPORT --> APP_DIR

    PARSE --> RENDER --> DISPLAY
    PARSE --> ANNOT_ENG --> DB
    PARSE --> MERGE_ENG --> APP_DIR
    PARSE --> SPLIT_ENG --> APP_DIR
    PARSE --> COMP_ENG --> APP_DIR
    PARSE --> CONV_ENG --> APP_DIR
    SCAN_ENG --> CONV_ENG
    PARSE --> OCR_ENG

    RENDER --> CACHE
    APP_DIR --> SHARE_OUT
    APP_DIR --> PRINT_OUT
    APP_DIR --> EXPORT

    style Input fill:#C8E6C9,stroke:#2E7D32
    style Processing fill:#BBDEFB,stroke:#1565C0
    style Storage fill:#FFE0B2,stroke:#E65100
    style Output fill:#E1BEE7,stroke:#6A1B9A
```

---

## 5. Monetization Flow

```mermaid
graph TD
    USER["User Action"] --> FREE_CHECK{"Within Free<br/>Limit?"}
    FREE_CHECK -->|Yes| EXECUTE["Execute Feature"]
    FREE_CHECK -->|No| PAYWALL["Show Paywall"]

    PAYWALL --> OPTION_AD["Watch Ad<br/>+1 Operation"]
    PAYWALL --> OPTION_BUY["Upgrade Premium"]
    PAYWALL --> OPTION_CLOSE["Close<br/>Feature Blocked"]

    OPTION_AD --> REWARDED["Rewarded Ad<br/>Max 5/day"]
    REWARDED --> EXECUTE

    OPTION_BUY --> PLANS["Show Plans"]
    PLANS --> WEEKLY["Weekly $0.99"]
    PLANS --> MONTHLY["Monthly $2.99"]
    PLANS --> YEARLY["Yearly $14.99<br/>Save 58%"]
    PLANS --> LIFETIME["Lifetime $29.99<br/>Limited Offer"]

    WEEKLY & MONTHLY & YEARLY & LIFETIME --> PURCHASE["Google Play<br/>Purchase"]
    PURCHASE -->|Success| PREMIUM_USER["Premium User<br/>All Features Unlocked<br/>No Ads"]
    PURCHASE -->|Fail| PLANS

    EXECUTE --> INTERSTITIAL_CHECK{"Every 7th<br/>Operation?"}
    INTERSTITIAL_CHECK -->|Yes + Free User| INTERSTITIAL["Interstitial Ad<br/>Max 3/day"]
    INTERSTITIAL_CHECK -->|No or Premium| DONE["Complete"]
    INTERSTITIAL --> DONE

    style PAYWALL fill:#FF5722,color:#fff
    style PREMIUM_USER fill:#4CAF50,color:#fff
    style EXECUTE fill:#2196F3,color:#fff
```

---

## 6. Development Phase Timeline

```mermaid
gantt
    title PDF Pro Editor - Realistic 120-Day MVP Roadmap
    dateFormat  YYYY-MM-DD
    axisFormat  %b %d

    section Phase 1 - Foundation
    Project Setup & Config       :f1, 2026-03-10, 5d
    Design System & Theming      :f2, after f1, 5d
    Database & State Mgmt        :f3, after f2, 5d
    Navigation & Core Widgets    :f4, after f3, 5d

    section Phase 2 - File Management
    File Browser UI              :fm1, after f4, 5d
    Import, Organize, Search     :fm2, after fm1, 5d
    Favorites & Recycle Bin      :fm3, after fm2, 5d

    section Phase 3 - PDF Reader
    PDF Viewer Integration       :r1, after fm3, 5d
    Navigation & Zoom            :r2, after r1, 5d
    Thumbnails & Bookmarks       :r3, after r2, 5d
    Search & Reading Modes       :r4, after r3, 5d

    section Phase 4 - PDF Editor
    Annotation Engine            :e1, after r4, 5d
    Drawing & Text Tools         :e2, after e1, 5d
    Signature & Save             :e3, after e2, 5d
    Undo/Redo & Polish           :e4, after e3, 5d

    section Phase 5 - Core Tools
    Merge & Split                :t1, after e4, 5d
    Compress & Convert           :t2, after t1, 5d
    Password Protection          :t3, after t2, 5d

    section Phase 6 - Scanner
    Camera & Edge Detection      :s1, after t3, 5d
    Crop, Enhance, Batch         :s2, after s1, 5d

    section Phase 7 - Polish & Launch
    Bug Fixes & Performance      :p1, after s2, 5d
    Ads, Monetization            :p2, after p1, 5d
    Play Store Prep & Beta       :p3, after p2, 5d

    section Milestones
    MVP Complete                 :milestone, after p3, 0d
```
