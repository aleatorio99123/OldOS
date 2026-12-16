# OldOS v6.0
## Whats new?
### Apps
I added more apps: OldCode, OldPhone, etc.
### Mecanics
I added new mecanics: interpreter of Brainfuck and OldLua, more commands in veloldsh (VelocityAnOldShell), new Quick Control Center, etc.
## How to run the oldos.img?
### QEMU
QEMU is a emulator of OSes, to run oldos.img in QEMU on Windows, run the below command in cmd ou powershell: 
```
"C:\Program Files\qemu\qemu-system-i386.exe" -drive format=raw,file=oldos.img -audiodev dsound,id=snd0 -machine pcspk-audiodev=snd0 -rtc base=localtime -m 8M
```
(note: this command only run in Windows)
### v86
v86 is a emulator in a webpage, to run oldos.img in v86, run the below actions:
the webpage: ``` https://copy.sh/v86/ ```
in webpage, scroll the screen, in setup options, click in Hard disk image and select your oldos.img file, scroll more, click in Start Emulation.

# End!
