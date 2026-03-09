# 🎨 PDF PRO Editor – UI/UX Workflow Diagrams

---

## 1. Corrected MVP Navigation Flow (31 Screens)

```mermaid
graph TD
    subgraph Entry["🚀 Entry"]
        SPLASH["UI-01<br/>Splash"]
        INTENT["External<br/>Intent"]
    end

    subgraph FirstRun["👋 First Run Only"]
        OB1["UI-02<br/>Welcome"]
        OB2["UI-03<br/>Features"]
        OB3["UI-04<br/>Permissions"]
    end

    subgraph Main["🏠 Main Shell (Bottom Nav)"]
        HOME["UI-06<br/>Home Dashboard"]
        FILES["UI-10<br/>File Browser"]
        TOOLS["UI-21<br/>Tools Hub"]
        SETTINGS["UI-68<br/>Settings"]
    end

    subgraph Viewer["📖 PDF Module"]
        PDF_VIEW["UI-20<br/>PDF Viewer"]
        THUMBS["UI-22<br/>Thumbnails"]
        SEARCH_PDF["UI-23<br/>Search PDF"]
        BOOKMARKS["Bookmarks<br/>Dialog"]
    end

    subgraph Editor["✏️ Editor Module"]
        EDIT["UI-25<br/>Editor Main"]
        COLOR["UI-33<br/>Color Picker"]
        SIGNATURE["Signature<br/>Pad"]
        SAVE_DLG["Save<br/>Dialog"]
    end

    subgraph ToolScreens["🛠️ Tool Screens"]
        MERGE["Merge PDF"]
        SPLIT["Split PDF"]
        COMPRESS["Compress"]
        IMG2PDF["Image → PDF"]
        PDF2IMG["PDF → Image"]
        PDF2TXT["PDF → Text"]
        ADD_PWD["Add Password"]
        REM_PWD["Remove Password"]
        ROTATE["Rotate Pages"]
        EXTRACT["Extract Pages"]
    end

    subgraph Scanner["📷 Scanner Module"]
        CAM["Scan Camera"]
        CROP["Crop Editor"]
        BATCH["Batch Manager"]
    end

    subgraph FileMgmt["📁 File Management"]
        RECYCLE["Recycle Bin"]
        FAVORITES["Favorites"]
        DETAILS["File Details"]
    end

    %% Entry flows
    SPLASH -->|First launch| OB1
    SPLASH -->|Returning user| HOME
    OB1 --> OB2 --> OB3 --> HOME
    INTENT --> PDF_VIEW

    %% Main navigation
    HOME -->|Tap file| PDF_VIEW
    HOME -->|Tap tool| ToolScreens
    HOME -->|FAB| CAM
    FILES -->|Tap file| PDF_VIEW
    FILES --> RECYCLE & FAVORITES & DETAILS
    TOOLS --> ToolScreens

    %% PDF flow
    PDF_VIEW --> THUMBS & SEARCH_PDF & BOOKMARKS
    PDF_VIEW -->|Edit button| EDIT
    EDIT --> COLOR & SIGNATURE
    EDIT --> SAVE_DLG

    %% Scanner flow
    CAM --> CROP --> BATCH
    BATCH -->|Save as PDF| IMG2PDF

    %% Styling
    style Entry fill:#E1F5FE,stroke:#0277BD
    style Main fill:#E8F5E9,stroke:#2E7D32
    style Viewer fill:#E3F2FD,stroke:#1565C0
    style Editor fill:#FFF3E0,stroke:#E65100
    style ToolScreens fill:#F3E5F5,stroke:#6A1B9A
    style Scanner fill:#E0F7FA,stroke:#006064
    style FileMgmt fill:#FFF8E1,stroke:#F57F17
```

---

## 2. Screen State Machine (PDF Viewer)

```mermaid
stateDiagram-v2
    [*] --> Loading: Open PDF

    Loading --> Loaded: Success
    Loading --> PasswordRequired: Encrypted PDF
    Loading --> Error: File corrupted/missing

    PasswordRequired --> Loading: Correct Password
    PasswordRequired --> Locked: 5 Wrong Attempts
    Locked --> PasswordRequired: Wait 30s

    Error --> [*]: Go Back

    Loaded --> Reading: Controls hidden
    Loaded --> Controls: Tap screen

    Reading --> Controls: Tap screen
    Controls --> Reading: Auto-hide 3s

    Controls --> Thumbnails: Tap thumbnail btn
    Controls --> Search: Tap search btn
    Controls --> Bookmarks: Tap bookmark btn
    Controls --> Editing: Tap edit btn
    Controls --> MoreMenu: Tap more btn

    Thumbnails --> Reading: Select page
    Search --> Reading: Select result
    Bookmarks --> Reading: Select bookmark

    Editing --> EditorActive: Editor opens
    EditorActive --> UnsavedPrompt: Tap close
    UnsavedPrompt --> Editing: Cancel
    UnsavedPrompt --> Reading: Discard
    UnsavedPrompt --> Reading: Save + Close

    MoreMenu --> ReadingMode: Select mode
    MoreMenu --> Share: Share action
    MoreMenu --> Print: Print action
    ReadingMode --> Reading: Mode applied
```

---

## 3. Editor Tool State Machine

```mermaid
stateDiagram-v2
    [*] --> Idle: Editor opens

    Idle --> HighlightMode: Select Highlight
    Idle --> DrawMode: Select Draw
    Idle --> TextMode: Select Text
    Idle --> ImageMode: Select Image
    Idle --> SignMode: Select Signature

    state HighlightMode {
        [*] --> SelectText
        SelectText --> ColorChoice: Text selected
        ColorChoice --> Applied: Color chosen
        Applied --> SelectText: Ready for next
    }

    state DrawMode {
        [*] --> ConfigureTool
        ConfigureTool --> Drawing: Touch start
        Drawing --> StrokeComplete: Touch end
        StrokeComplete --> ConfigureTool: Ready
        ConfigureTool --> Erasing: Select eraser
        Erasing --> ConfigureTool: Done
    }

    state TextMode {
        [*] --> PlaceTextBox
        PlaceTextBox --> Typing: Tap on page
        Typing --> Formatting: Select format
        Formatting --> Typing: Apply format
        Typing --> TextPlaced: Tap outside
    }

    state SignMode {
        [*] --> DrawSign: Draw tab
        [*] --> TypeSign: Type tab
        [*] --> UploadSign: Upload tab
        DrawSign --> PlaceSign: Confirm
        TypeSign --> PlaceSign: Confirm
        UploadSign --> PlaceSign: Select file
        PlaceSign --> SignPlaced: Place on page
    }

    HighlightMode --> Idle: Deselect tool
    DrawMode --> Idle: Deselect tool
    TextMode --> Idle: Deselect tool
    ImageMode --> Idle: Deselect tool
    SignMode --> Idle: Deselect tool

    Idle --> Saving: Tap save
    Saving --> Idle: Save complete
```

---

## 4. Component Hierarchy (Design System)

```mermaid
graph TD
    subgraph DesignTokens["🎨 Design Tokens"]
        COLORS["Colors<br/>primary, surface,<br/>semantic, text"]
        TYPO["Typography<br/>7 text styles"]
        SPACE["Spacing<br/>xs to xxl"]
        RADIUS["Radius<br/>s, m, l, xl, full"]
        ELEV["Elevation<br/>flat, raised, floating"]
        MOTION["Motion<br/>duration + curves"]
    end

    subgraph Atoms["⚛️ Atoms (Primitive)"]
        ICON["Icon"]
        TEXT_W["Text"]
        DIVIDER["Divider"]
        BADGE["Badge"]
        AVATAR["Avatar"]
    end

    subgraph Molecules["🧪 Molecules (Simple Components)"]
        BTN["PrimaryButton<br/>SecondaryButton<br/>TextButton"]
        ICON_BTN["IconButton"]
        CHIP["Chip"]
        TOGGLE["Toggle/Switch"]
        SLIDER["Slider"]
        INPUT["TextField"]
        CHECKBOX["Checkbox"]
        DRAG["DragHandle"]
        PREMIUM["PremiumBadge"]
    end

    subgraph Organisms["🧬 Organisms (Complex Components)"]
        CARD["SurfaceCard<br/>FileCard<br/>ToolCard"]
        TILE["FileTile<br/>FolderTile<br/>BookmarkTile"]
        TOOLBAR["AnnotationToolbar<br/>EditorToolbar"]
        SHEET["ActionSheet<br/>ColorPickerSheet<br/>FontSheet"]
        DIALOG["ConfirmDialog<br/>InputDialog<br/>ProcessingDialog"]
        INDICATOR["PageIndicator<br/>LoadingIndicator<br/>ProgressBar"]
        SNACK["SnackBar"]
        EMPTY_S["EmptyState"]
        ERROR_S["ErrorState"]
        THUMB["Thumbnail"]
    end

    subgraph Templates["📐 Templates (Screen Layouts)"]
        LIST_TMPL["ListScreenTemplate<br/>app bar + list + FAB"]
        GRID_TMPL["GridScreenTemplate<br/>app bar + grid"]
        VIEWER_TMPL["ViewerTemplate<br/>auto-hide bars + content"]
        EDITOR_TMPL["EditorTemplate<br/>top bar + canvas + toolbar"]
        TOOL_TMPL["ToolTemplate<br/>input + preview + action"]
    end

    DesignTokens --> Atoms
    Atoms --> Molecules
    Molecules --> Organisms
    Organisms --> Templates

    style DesignTokens fill:#E8EAF6,stroke:#283593
    style Atoms fill:#E0F2F1,stroke:#004D40
    style Molecules fill:#FFF3E0,stroke:#E65100
    style Organisms fill:#FCE4EC,stroke:#880E4F
    style Templates fill:#E8F5E9,stroke:#1B5E20
```

---

## 5. Responsive Layout Decision Tree

```mermaid
graph TD
    WIDTH["Screen Width"] --> PHONE{"< 600dp?"}

    PHONE -->|Yes| PHONE_NAV["Bottom Navigation<br/>4 tabs"]
    PHONE -->|No| TABLET{"< 840dp?"}

    TABLET -->|Yes| TAB_NAV["Navigation Rail<br/>+ Content Area"]
    TABLET -->|No| LARGE_NAV["Navigation Rail<br/>+ Side Panel<br/>+ Content Area"]

    PHONE_NAV --> PHONE_GRID["File Grid: 2 cols<br/>Tool Grid: 4 cols"]
    TAB_NAV --> TAB_GRID["File Grid: 3 cols<br/>Tool Grid: 4 cols"]
    LARGE_NAV --> LARGE_GRID["File Grid: 4 cols<br/>Tool Grid: 6 cols"]

    PHONE_NAV --> PHONE_PDF["PDF: Single page<br/>Editor: Bottom toolbar"]
    TAB_NAV --> TAB_PDF["PDF: Single/Dual option<br/>Editor: Side toolbar"]
    LARGE_NAV --> LARGE_PDF["PDF: Dual page default<br/>Editor: Side toolbar<br/>+ Properties panel"]

    PHONE_NAV --> ORIENT{"Landscape?"}
    ORIENT -->|Yes| PHONE_LAND["File Grid: 3 cols<br/>PDF: Hide nav bar<br/>Editor: Side toolbar"]
    ORIENT -->|No| PHONE_PORT["Default phone layout"]

    style PHONE_NAV fill:#E3F2FD,stroke:#1565C0
    style TAB_NAV fill:#E8F5E9,stroke:#2E7D32
    style LARGE_NAV fill:#FFF3E0,stroke:#E65100
```

---

## 6. Dark Mode System Flow

```mermaid
graph TD
    APP_START["App Launch"] --> READ_PREF["Read stored<br/>theme preference"]
    READ_PREF --> CHECK{"Preference?"}

    CHECK -->|"system"| SYS["Follow system<br/>MediaQuery.platformBrightness"]
    CHECK -->|"light"| LIGHT["Apply Light Theme"]
    CHECK -->|"dark"| DARK["Apply Dark Theme"]
    CHECK -->|"amoled"| AMOLED["Apply AMOLED Theme<br/>Background: #000000"]

    SYS -->|System is light| LIGHT
    SYS -->|System is dark| DARK

    LIGHT --> RENDER["Render App<br/>with ThemeData"]
    DARK --> RENDER
    AMOLED --> RENDER

    USER_CHANGE["User changes<br/>in Settings"] --> SAVE["Save to Hive"]
    SAVE --> ANIMATE["ThemeMode change<br/>Flutter auto-animates<br/>color transitions"]
    ANIMATE --> RENDER

    subgraph DarkAdaptations["Dark Mode Adaptations"]
        DA1["Shadows → Borders"]
        DA2["White surfaces → #2C2C2C"]
        DA3["Thumbnails → subtle border"]
        DA4["Glass opacity: 0.08 → 0.06"]
        DA5["Elevation tinting applied"]
    end

    DARK --> DarkAdaptations
    AMOLED --> DarkAdaptations

    style LIGHT fill:#FFF9C4,stroke:#F57F17
    style DARK fill:#37474F,color:#fff,stroke:#263238
    style AMOLED fill:#000000,color:#fff,stroke:#333
```

---

## 7. Glassmorphism Performance Decision

```mermaid
graph TD
    NEED_GLASS["Widget needs<br/>glass effect?"] --> WHERE{"Where is it?"}

    WHERE -->|"In scroll list"| NO["❌ Use SurfaceCard<br/>Solid background"]
    WHERE -->|"Fixed position<br/>(app bar, nav, overlay)"| COUNT{"How many<br/>glass widgets<br/>on screen?"}

    COUNT -->|"≤ 3"| DEVICE{"Device tier?"}
    COUNT -->|"> 3"| REDUCE["Reduce to 3 max<br/>Others → solid"]

    DEVICE -->|"High (≥8GB RAM)"| GLASS_FULL["✅ Full glass<br/>blur: 16px<br/>opacity: 0.08"]
    DEVICE -->|"Medium (4-6GB)"| GLASS_MED["✅ Reduced glass<br/>blur: 8px<br/>opacity: 0.12"]
    DEVICE -->|"Low (≤3GB)"| GLASS_NONE["❌ Solid fallback<br/>surface.withOpacity(0.95)<br/>No BackdropFilter"]

    style NO fill:#FFCDD2,stroke:#B71C1C
    style GLASS_FULL fill:#C8E6C9,stroke:#2E7D32
    style GLASS_MED fill:#FFF9C4,stroke:#F57F17
    style GLASS_NONE fill:#FFCDD2,stroke:#B71C1C
```
