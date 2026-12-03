# OldOS v5.0 & Oldog v5.0

**OldOS** is a 32-bit x86 hobby operating system written **100% from scratch in pure NASM Assembly** — no Linux kernel, no C runtime, and no third-party OS frameworks. It boots directly on real hardware (tested on a **CCE Win JP5L** laptop via USB flash drive), QEMU, and right in your browser via WebAssembly (**v86**).

### Live Browser Demo (No Installation Required)
> **Try OldOS v5.0 directly in your browser:** `https://aleatorio99123.github.io/OldOS`

---

## Key Features (v5.0 & Oldog v5.0)

* **32-bit Protected Mode Kernel & VESA HighColor Graphics:**
  * Boots via custom 16-bit MBR bootloader (`INT 13h` LBA) into **800x600 16-bit RGB565 Linear Framebuffer**.
  * Double-buffered rendering engine with pure RGB565 color-mask brightness control.
* **Oldog v5.0 Desktop Environment:**
  * Full PS/2 mouse & keyboard drivers with **EN-US** and **PT-BR ABNT2** (`AltGr+Q` = `/`, `AltGr+W` = `?`, `ç`, `\`, `|`) layout switching on the fly.
  * Real-time **CMOS RTC** date & clock on the taskbar.
  * **Quick Control Center (`Control`):** Adjust Brightness (`100% / 75% / 50% / 25%`), PC Speaker Sound Modes (`Normal / Crisp / Deep Bass / Muted`), Wallpaper Themes (`Classic Blue / Dark Cyber / Sunset Glow`), Keyboard Layout, System Suspend, and **Animated DVD-style Screensaver**.
  * **Hardware Power Management:** Animated shutdown sequence with PC Speaker melody followed by **ACPI (`_S5_` DSDT)** and **APM 1.2 BIOS** real hardware power-off.
* **Built-in Applications & Games:**
  * **OldWeb & Oldooe Doodle OldPac:** Multi-tab offline browser featuring the **Oldooe** search portal and a playable **OldPac** maze arcade Doodle (`WASD` controls + ghost AI).
  * **OldStore Market:** Installable app catalog featuring **Smusic Dog Old** (5-track PC Speaker chiptune player) and **OldSnake Arcade v1.0** (classic grid snake game).
  * **OldNote & OldFE File Explorer:** Text editor and graphical file manager backed by **OldFS v3.0 Multi-Slot** (4 note slots + 3 artwork slots persisted via ATA PIO or USB BIOS `INT 13h`).
  * **OldCalc v2.0:** Full 4x4 grid calculator (`+`, `-`, `*`, `/`, `=`, `C`) with zero-division protection.
  * **OldPaint Studio v3.0:** 8-color palette, white eraser, 3 brush sizes (`S / M / L`), and persistent canvas storage.
  * **OldPong Arcade & OldOS System Updater:** Real-time paddle & ball arcade game and system package verifier.
  * **veloldsh (VelocityAnOldShell):** Built-in 32-bit text CLI shell (`help`, `oldog`, `sysinfo`, `mem`, `cpu`, `time`, `save`, `cat`, `play`, `reboot`, `shutdown`).

---

## Building & Running Locally

### Build from Source (NASM)
```bash
nasm -f bin boot.asm -o boot.bin
nasm -f bin kernel.asm -o kernel.bin
cat boot.bin kernel.bin > oldos.img
truncate -s 1474560 oldos.img
```

### Run in QEMU
```bash
qemu-system-i386 -drive format=raw,file=oldos.img -m 64M -audiodev dsound,id=snd0 -machine pcspk-audiodev=snd0
```

### Run in Browser (Local Web Server)
```bash
python -m http.server 8080
# Open http://localhost:8080
```