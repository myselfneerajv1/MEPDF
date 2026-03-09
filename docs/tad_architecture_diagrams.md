# 🏗️ PDF PRO Editor – TAD Architecture Diagrams

---

## 1. Corrected Clean Architecture (Feature-First Hybrid)

```mermaid
graph TD
    subgraph App["📱 Application Shell"]
        MAIN["main.dart<br/>runZonedGuarded"]
        APP["app.dart<br/>ProviderScope + GoRouter"]
    end

    subgraph Features["🧩 Feature Modules"]
        subgraph Viewer["pdf_viewer/"]
            VP["presentation/<br/>screens + providers"]
            VD["domain/<br/>entities + usecases"]
            VDA["data/<br/>repository impls"]
        end
        subgraph Editor["pdf_editor/"]
            EP["presentation/"]
            ED["domain/"]
            EDA["data/"]
        end
        subgraph FileBr["file_browser/"]
            FP["presentation/"]
            FD["domain/"]
            FDA["data/"]
        end
        subgraph Tools["tools/"]
            TP["merge/ split/<br/>compress/ convert/"]
        end
        subgraph Scanner["scanner/"]
            SP["presentation/"]
            SD["domain/"]
            SDA["data/"]
        end
    end

    subgraph Services["⚙️ Shared Services"]
        PDF_ENG["IPdfEngine<br/>→ SyncfusionPdfEngine"]
        FILE_SVC["IFileService<br/>→ FileSystemService"]
        DB["IDatabase<br/>→ DriftDatabase"]
        SEC["ISecurityService<br/>→ AesSecurityService"]
        CAM["ICameraService<br/>→ CameraServiceImpl"]
        OCR["IOcrService<br/>→ MlKitOcrService"]
        ADS["IAdService<br/>→ AdMobService"]
        IAP["IIapService<br/>→ GooglePlayIapService"]
    end

    subgraph Core["🔧 Core"]
        CONST["constants/"]
        THEME["theme/"]
        ERRORS["errors/<br/>Result + AppFailure"]
        UTILS["utils/"]
        WIDGETS["widgets/<br/>shared components"]
        ROUTER["router/<br/>GoRouter config"]
    end

    MAIN --> APP
    APP --> Features
    VP --> VD
    VD --> VDA
    EP --> ED
    ED --> EDA
    FP --> FD
    FD --> FDA
    SP --> SD
    SD --> SDA

    VDA --> PDF_ENG
    VDA --> DB
    EDA --> PDF_ENG
    EDA --> DB
    FDA --> FILE_SVC
    FDA --> DB
    SDA --> CAM
    SDA --> OCR

    Features --> Core
    Services --> Core

    style App fill:#E1F5FE,stroke:#0277BD
    style Features fill:#F3E5F5,stroke:#6A1B9A
    style Services fill:#E8F5E9,stroke:#2E7D32
    style Core fill:#FFF8E1,stroke:#F57F17
```

---

## 2. Data Flow – Complete Request Lifecycle

```mermaid
sequenceDiagram
    actor User
    participant UI as Widget
    participant Provider as Riverpod Provider
    participant UseCase as Use Case
    participant Repo as Repository
    participant Service as Service
    participant DB as Drift DB
    participant FS as File System

    Note over User,FS: Happy Path: Open PDF → Annotate → Save

    User->>UI: Tap PDF file
    UI->>Provider: ref.read(pdfDocument(path))
    Provider->>UseCase: OpenPdfUseCase.call(path)
    UseCase->>Repo: PdfRepository.open(path)
    Repo->>FS: Read file bytes
    FS-->>Repo: File bytes
    Repo->>Service: PdfEngine.parse(bytes)
    Service-->>Repo: PdfDocument
    Repo->>DB: Update lastOpened, lastPageRead
    DB-->>Repo: OK
    Repo-->>UseCase: Result.success(document)
    UseCase-->>Provider: document
    Provider-->>UI: Rebuild with PdfViewerPage

    Note over User,FS: User adds highlight annotation

    User->>UI: Select text → Highlight
    UI->>Provider: ref.read(editor).addAnnotation(highlight)
    Provider->>Provider: Add to undo stack
    Provider->>UseCase: AddAnnotationUseCase.call(annotation)
    UseCase->>Repo: AnnotationRepo.save(annotation)
    Repo->>DB: Insert annotation row
    DB-->>Repo: OK
    Provider-->>UI: Rebuild annotation overlay

    Note over User,FS: User saves edited PDF

    User->>UI: Tap Save
    UI->>Provider: ref.read(saveProvider).save()
    Provider->>UseCase: SavePdfUseCase.call(doc, annotations)
    UseCase->>Repo: PdfRepo.flatten(doc, annotations)
    Repo->>Service: PdfEngine.applyAnnotations(doc, annotations)
    Note over Service: Runs in Isolate
    Service-->>Repo: Modified PDF bytes
    Repo->>FS: Write to file
    FS-->>Repo: OK
    Repo-->>UseCase: Result.success(savedPath)
    UseCase-->>Provider: success
    Provider-->>UI: Show "Saved ✓" snackbar
```

---

## 3. Error Handling Pipeline

```mermaid
graph TD
    OP["Operation Starts"] --> TRY["try/catch in Repository"]

    TRY -->|FileNotFoundException| FNF["FileNotFoundFailure"]
    TRY -->|SecurityException| PD["PermissionDeniedFailure"]
    TRY -->|IOException| IO["StorageFullFailure"]
    TRY -->|FormatException| CORRUPT["PdfCorruptedFailure"]
    TRY -->|TimeoutException| TO["OperationTimeoutFailure"]
    TRY -->|Unknown Exception| UNKNOWN["UnknownFailure<br/>+ log stack trace"]
    TRY -->|Success| SUCCESS["Result.success(data)"]

    FNF & PD & IO & CORRUPT & TO & UNKNOWN --> RESULT["Result.failure(error)"]

    RESULT --> USECASE["Use Case receives<br/>Result.failure"]
    SUCCESS --> USECASE_OK["Use Case receives<br/>Result.success"]

    USECASE --> PROVIDER["Provider emits<br/>AsyncError state"]
    USECASE_OK --> PROVIDER_OK["Provider emits<br/>AsyncData state"]

    PROVIDER --> RECOVER{"Recoverable?"}
    RECOVER -->|Yes| RETRY["Show retry button<br/>+ error message"]
    RECOVER -->|No| ALERT["Show error dialog<br/>+ guidance text"]

    PROVIDER --> LOG["Log to<br/>AnalyticsService"]

    style SUCCESS fill:#C8E6C9,stroke:#2E7D32
    style RESULT fill:#FFCDD2,stroke:#B71C1C
    style RETRY fill:#FFF9C4,stroke:#F57F17
    style ALERT fill:#FFCDD2,stroke:#B71C1C
```

---

## 4. Service Initialization Sequence

```mermaid
sequenceDiagram
    participant Main as main()
    participant DB as Database
    participant Sec as Security
    participant Settings as Settings
    participant Theme as Theme
    participant App as runApp()
    participant Ads as AdService
    participant IAP as IAPService

    Note over Main,IAP: Phase 1: Critical (Blocking)
    Main->>DB: Open Drift DB
    Main->>Sec: Load encryption key
    Note right of Main: Parallel init
    DB-->>Main: Ready
    Sec-->>Main: Ready

    Note over Main,IAP: Phase 2: UI Ready (Blocking)
    Main->>Settings: Load user preferences
    Settings-->>Main: ThemeMode, Language
    Main->>Theme: Apply theme
    Theme-->>Main: Ready

    Main->>App: runApp(ProviderScope)
    Note over App: First frame renders

    Note over Main,IAP: Phase 3: Deferred (Non-Blocking)
    App->>Ads: Initialize AdMob
    App->>IAP: Initialize IAP + restorePurchases
    Note right of App: addPostFrameCallback

    Note over Main,IAP: Phase 4: On-Demand
    Note over App: Camera, OCR, TTS init<br/>on first access only
```

---

## 5. Monetization & Premium Gate Flow

```mermaid
graph TD
    ACTION["User triggers<br/>premium feature"] --> CHECK{"Premium<br/>subscriber?"}

    CHECK -->|Yes| EXECUTE["Execute feature<br/>no limits"]

    CHECK -->|No| LIMIT_CHECK{"Within daily<br/>free limit?"}

    LIMIT_CHECK -->|Yes| EXECUTE_FREE["Execute feature"]
    EXECUTE_FREE --> INCREMENT["Increment<br/>dailyOpsCount"]
    INCREMENT --> SHOW_COUNT["Show remaining:<br/>X of 5 operations left"]

    LIMIT_CHECK -->|No| GATE["Show Premium Gate"]

    GATE --> WATCH_AD["🎬 Watch Ad<br/>+1 operation<br/>max 5/day"]
    GATE --> SUBSCRIBE["💎 Go Premium"]
    GATE --> DISMISS["✕ Close"]

    WATCH_AD --> REWARDED["Load Rewarded Ad"]
    REWARDED -->|Completed| GRANT["Grant +1 operation"]
    GRANT --> EXECUTE_FREE
    REWARDED -->|Failed to load| AD_FAIL["'Ad unavailable.<br/>Try again later'"]

    SUBSCRIBE --> PAYWALL["Paywall Screen"]
    PAYWALL --> WEEKLY["Weekly ₹79"]
    PAYWALL --> MONTHLY["Monthly ₹249"]
    PAYWALL --> YEARLY["Yearly ₹1,249<br/>BEST VALUE"]
    PAYWALL --> LIFETIME["Lifetime ₹2,499<br/>LIMITED"]

    WEEKLY & MONTHLY & YEARLY & LIFETIME --> PURCHASE["Google Play<br/>Billing"]
    PURCHASE -->|Success| ACTIVATE["Activate Premium<br/>Remove all limits<br/>Hide ads"]
    PURCHASE -->|Fail| RETRY_PAY["Show error<br/>Retry option"]

    style EXECUTE fill:#C8E6C9,stroke:#2E7D32
    style GATE fill:#FFCDD2,stroke:#B71C1C
    style ACTIVATE fill:#C8E6C9,stroke:#2E7D32
    style PAYWALL fill:#E1BEE7,stroke:#6A1B9A
```

---

## 6. Isolate Concurrency Model

```mermaid
graph TD
    subgraph MainThread["🧵 Main Thread (UI)"]
        UI["Flutter UI"]
        PROVIDER["Provider<br/>requests operation"]
    end

    subgraph IsolateMgr["🔀 IsolateManager"]
        QUEUE["Task Queue<br/>(FIFO + Priority)"]
        POOL["Worker Pool<br/>Max 2 concurrent"]
    end

    subgraph Workers["⚡ Worker Isolates"]
        W1["Worker 1<br/>Current: Merge PDF"]
        W2["Worker 2<br/>Current: Compress"]
    end

    PROVIDER -->|"submit task"| QUEUE
    QUEUE -->|"active < 2"| POOL
    POOL --> W1 & W2

    W1 -->|"progress: 45%"| POOL
    W2 -->|"progress: 80%"| POOL
    POOL -->|"progress stream"| PROVIDER
    PROVIDER -->|"update UI"| UI

    W1 -->|"result"| POOL
    POOL -->|"Result.success"| PROVIDER

    QUEUE -->|"active >= 2"| WAIT["⏳ Queued<br/>Position: 3rd"]

    style MainThread fill:#E3F2FD,stroke:#1565C0
    style IsolateMgr fill:#FFF3E0,stroke:#E65100
    style Workers fill:#E8F5E9,stroke:#2E7D32
```

---

## 7. Complete Technical Stack Decision Tree

```mermaid
graph TD
    START["Technical Decision"] --> DB_Q{"Need relational<br/>queries?"}
    DB_Q -->|Yes| DRIFT["Use Drift<br/>(SQLite)"]
    DB_Q -->|No| KV_Q{"Simple<br/>key-value?"}
    KV_Q -->|Yes| HIVE["Use Hive"]
    KV_Q -->|Sensitive| SECURE["flutter_secure_storage"]

    START --> STATE_Q{"State<br/>complexity?"}
    STATE_Q -->|"Simple (no async)"| NOTIFIER["Riverpod Notifier"]
    STATE_Q -->|"Async loading"| ASYNC_NOT["Riverpod AsyncNotifier"]
    STATE_Q -->|"Computed/derived"| PROVIDER_SIMPLE["Riverpod Provider"]

    START --> PROC_Q{"CPU-intensive<br/>operation?"}
    PROC_Q -->|"Yes (>100ms)"| ISOLATE["Run in Isolate"]
    PROC_Q -->|"No (<100ms)"| MAIN_THREAD["Run on main thread"]
    PROC_Q -->|"ML Kit"| ML_THREAD["ML Kit manages<br/>its own threads"]

    START --> NAV_Q{"Navigation<br/>pattern?"}
    NAV_Q -->|"Tabs"| SHELL["GoRouter ShellRoute"]
    NAV_Q -->|"Full screen"| GO_ROUTE["GoRouter GoRoute"]
    NAV_Q -->|"Modal/Dialog"| SHOW_DIALOG["showDialog /<br/>showModalBottomSheet"]

    style DRIFT fill:#C8E6C9,stroke:#2E7D32
    style HIVE fill:#C8E6C9,stroke:#2E7D32
    style SECURE fill:#C8E6C9,stroke:#2E7D32
    style NOTIFIER fill:#BBDEFB,stroke:#1565C0
    style ASYNC_NOT fill:#BBDEFB,stroke:#1565C0
    style ISOLATE fill:#FFE0B2,stroke:#E65100
```
