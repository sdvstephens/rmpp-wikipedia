# Architecture

## System Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    reMarkable Paper Pro                      │
│  ┌─────────────┐     ┌──────────────┐     ┌──────────────┐  │
│  │   xochitl   │────▶│ qt-resource  │────▶│  Wikipedia   │  │
│  │  (native)   │     │  -rebuilder  │     │     UI       │  │
│  └─────────────┘     └──────────────┘     └──────┬───────┘  │
│                                                   │          │
│                                            HTTP localhost    │
│                                                   │          │
│                      ┌──────────────┐     ┌──────▼───────┐  │
│                      │  .zim file   │────▶│  zimserver   │  │
│                      │  (USB/SD)    │     │  (aarch64)   │  │
│                      └──────────────┘     └──────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## Components

### 1. zimserver (Backend)

Serves Wikipedia content from compressed .zim files over HTTP.

- **Source:** Kiwix kiwix-tools
- **Build target:** aarch64-linux-gnu
- **Dependencies:** libzim, liblzma, libicu

**Endpoints:**
- `GET /` - Search interface
- `GET /A/<article>` - Article content
- `GET /search?q=<query>` - Search suggestions (JSON)

**Port:** 8080 (localhost only)

### 2. Wikipedia UI (Frontend)

QML-based interface injected via qt-resource-rebuilder.

**Components:**
- `WikipediaMain.qml` - Main container, handles navigation
- `SearchBar.qml` - Article search with autocomplete
- `ArticleView.qml` - Article display (WebView or custom renderer)
- `HistoryPanel.qml` - Reading history sidebar

**Design Considerations:**
- E Ink optimized (minimal animations, high contrast)
- Touch-friendly targets (min 48px)
- Hardware button support (page turn)
- Grayscale-first, color as enhancement

### 3. xovi Integration

The app launches via xovi's extension system.

**Files:**
- `zz_wikipedia.qmd` - QML module definition
- `wikipedia/` - QML source directory

**Launch mechanism:** Either as overlay panel or full-screen takeover

## Data Flow

1. User types search query
2. UI sends request to `http://localhost:8080/search?q=...`
3. zimserver searches .zim index, returns suggestions
4. User selects article
5. UI requests `http://localhost:8080/A/Article_Name`
6. zimserver decompresses and returns HTML
7. UI renders content (stripping/adapting for E Ink)

## Storage

**Internal storage:** Not recommended (limited space)

**External storage options:**
- USB OTG + microSD adapter (tested)
- USB OTG + flash drive

**Mount point:** `/mnt/wikipedia` or `/home/root/wikipedia`

**.zim files:**
- `wikipedia_en_all_nopic_2024-01.zim` (~35GB, text only)
- `wikipedia_en_all_maxi_2024-01.zim` (~90GB, with images)

Source: https://download.kiwix.org/zim/wikipedia/
