# rmpp-wikipedia

Offline Wikipedia reader for the reMarkable Paper Pro tablet.

## Overview

This project brings the entire Wikipedia archive to the reMarkable Paper Pro, accessible offline via a native-feeling interface. Articles are served from compressed .zim files and rendered through a Qt/QML UI integrated with the tablet's native software.

## Status

🚧 **In Development** — Backend working, UI written, launcher integration pending.

### What Works
- ✅ kiwix-serve running on Paper Pro (aarch64 binary)
- ✅ Simple English Wikipedia loaded (275,873 articles)
- ✅ QML UI with search, article rendering, navigation
- ⏳ Launcher integration (need .qmd hack or gesture trigger)

## Requirements

- reMarkable Paper Pro with Developer Mode enabled
- Firmware 3.22.x (tested on 3.22.4.2)
- [xovi](https://github.com/asivery/xovi) + qt-resource-rebuilder installed
- [xovi-tripletap](https://github.com/rmitchellscott/xovi-tripletap) (optional, for power button trigger)
- Wikipedia .zim file from [Kiwix](https://download.kiwix.org/zim/wikipedia/)

## Installation

### 1. Download kiwix-serve (aarch64)

```bash
# On your Mac/PC, download from Kiwix releases
wget https://download.kiwix.org/release/kiwix-tools/kiwix-tools_linux-aarch64.tar.gz
tar -xzf kiwix-tools_linux-aarch64.tar.gz

# Transfer to Paper Pro
scp kiwix-tools_linux-aarch64-*/kiwix-serve root@10.11.99.1:/home/root/
```

### 2. Download a Wikipedia .zim file

```bash
# Simple English Wikipedia (~600MB) - good for testing
wget https://download.kiwix.org/zim/wikipedia/wikipedia_en_simple_all_nopic_2025-11.zim

# Transfer to Paper Pro
scp wikipedia_en_simple_all_nopic_2025-11.zim root@10.11.99.1:/home/root/
```

### 3. Deploy QML files

```bash
# Create directory on Paper Pro
ssh root@10.11.99.1 "mkdir -p /home/root/xovi/exthome/qt-resource-rebuilder/wikipedia"

# Copy QML files
scp src/qml/* root@10.11.99.1:/home/root/xovi/exthome/qt-resource-rebuilder/wikipedia/
```

### 4. Start kiwix-serve

```bash
ssh root@10.11.99.1

# Start in background (survives terminal close)
nohup /home/root/kiwix-serve --port=8080 /home/root/wikipedia_en_simple_all_nopic_2025-11.zim > /tmp/kiwix.log 2>&1 &

# Verify it's running
pgrep kiwix-serve && curl -s http://localhost:8080/ | head
```

### 5. (Optional) Auto-start kiwix-serve on boot

```bash
cat > /etc/systemd/system/kiwix-serve.service << 'EOF'
[Unit]
Description=Kiwix Wikipedia Server
After=network.target

[Service]
Type=simple
ExecStart=/home/root/kiwix-serve --port=8080 /home/root/wikipedia_en_simple_all_nopic_2025-11.zim
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable kiwix-serve
systemctl start kiwix-serve
```

## TODO

- [ ] Create launcher integration (gesture or menu entry)
- [ ] Test full English Wikipedia with external storage
- [ ] Add bookmarks persistence
- [ ] Improve HTML processing for better rendering
- [ ] Add font size settings

## Project Structure

```
rmpp-wikipedia/
├── README.md
├── docs/
│   ├── ARCHITECTURE.md    # Technical design
│   ├── TASKS.md           # Development milestones  
│   └── TOOLCHAIN.md       # Build environment (if needed)
├── src/
│   ├── qml/               # UI components
│   │   ├── entry.qml      # Main Wikipedia UI
│   │   └── manifest.json  # xovi module definition
│   ├── scripts/           # Helper scripts
│   └── zimserver/         # (binary not tracked)
└── assets/
    └── icons/             # App icons
```

## Credits

- [xovi framework](https://github.com/asivery/xovi) by @asivery
- [Kiwix](https://kiwix.org/) for kiwix-serve and zim tools
- [xovi-tripletap](https://github.com/rmitchellscott/xovi-tripletap) by @rmitchellscott

## License

MIT
