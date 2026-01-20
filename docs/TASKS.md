# Task List

## Milestone 1: Foundation ✅

- [x] Project structure created
- [x] Documentation drafted
- [ ] Git repository initialized

## Milestone 2: zimserver for aarch64 ✅

- [x] ~~Set up cross-compilation environment~~ (not needed)
- [x] Pre-built kiwix-serve aarch64 binary found
- [x] Binary tested on Paper Pro
- [x] .zim file reading verified (275,873 articles)

## Milestone 3: Storage Setup ✅

- [x] Simple English Wikipedia .zim fits in internal storage
- [x] kiwix-serve running at localhost:8080
- [ ] USB OTG + SD card for full Wikipedia (future)

## Milestone 4: Basic UI 🚧 IN PROGRESS

- [x] Study xovi qt-resource-rebuilder examples
- [x] Create QML module structure (manifest.json, entry.qml)
- [x] Build search bar component
- [x] Add HTTP client to fetch from zimserver
- [x] Display article list from search results
- [x] Basic article view (Text.RichText)
- [ ] **NEXT: Test QML on device**

## Milestone 5: Article Rendering 🚧 IN PROGRESS

- [x] Strip unnecessary HTML/CSS for E Ink
- [x] Implement clean text rendering (Text.RichText)
- [ ] Handle images (currently showing [image] placeholder)
- [x] Internal link navigation
- [x] Back/forward history navigation

## Milestone 6: Polish

- [x] Reading history (in-session)
- [ ] Bookmarks (persistent)
- [ ] Settings (font size, images on/off)
- [ ] Launch integration (icon in sidebar or gesture)
- [ ] Error handling (no .zim found, server not running)
- [ ] systemd service for auto-start kiwix-serve

## Milestone 7: Release

- [ ] Write installation guide
- [ ] Package for distribution
- [ ] Test on fresh device
- [ ] Publish to GitHub

---

## Current Focus

**Next step:** Deploy QML to Paper Pro and test the UI

### To test on device:

1. Copy QML files to Paper Pro:
```bash
scp -r src/qml/* root@10.11.99.1:/home/root/xovi/exthome/qt-resource-rebuilder/
```

2. Ensure kiwix-serve is running:
```bash
ssh root@10.11.99.1 "pgrep kiwix-serve || /home/root/kiwix-serve --port=8080 /path/to/wikipedia.zim &"
```

3. Restart xochitl or run xovi debug:
```bash
ssh root@10.11.99.1 "systemctl restart xochitl"
```

## Notes

- Using Text.RichText instead of WebView (lighter weight)
- Paper Pro has 2GB RAM - should handle article rendering fine
- Color display available but grayscale-first design for readability
