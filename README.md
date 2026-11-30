\# OldOS v4.1 \& Oldog v3.0 Desktop Environment



Um sistema operacional amador x86 de 32 bits em Modo Protegido escrito em Assembly NASM puro, com ambiente gráfico VESA HighColor 800x600 (\*\*Oldog v3.0\*\*), sistema de arquivos híbrido persistente (\*\*OldFS v2.0\*\*), gerenciamento de energia ACPI/APM, áudio via PC Speaker e shell de linha de comando integrada (\*\*VelocityAnOldShell / veloldsh\*\*).



\## Principais Recursos



\- \*\*Kernel em Modo Protegido de 32-bit (0x100000):\*\* Bootloader MBR customizado (\*\*boot.asm\*\*) que detecta memória real do sistema (\*\*int 0x12 + E801\*\*), preserva buffers BIOS/VESA, inicializa VESA VBE em \*\*800x600x16\*\* (Linear Framebuffer RGB565) e realoca o kernel de 32 KB para \*\*1 MB\*\*.

\- \*\*Armazenamento Híbrido Persistente (OldFS v2.0):\*\* Detecção automática de \*\*HDD/SSD (ATA PIO LBA28)\*\* ou \*\*Pendrive USB\*\*, com suporte a \*\*Salvar, Carregar e Excluir\*\* arquivos (`note.txt` e `drawing.art`).

\- \*\*OldFE - Gerenciador de Arquivos \& Oldog Desktop v3.0:\*\* Inclui o gerenciador visual OldFE, além de aplicativos como \*\*OldPaint\*\*, \*\*OldPong\*\*, \*\*Notepad\*\*, \*\*Calculator\*\*, reprodutor de áudio \*\*Smusic Dog Old\*\* e navegador/atualizador offline.

\- \*\*Gerenciamento de Energia e Shell (VelocityAnOldShell):\*\* Desligamento real via \*\*ACPI FADT/DSDT (\_S5)\*\* e \*\*APM 1.2 BIOS\*\*, além de comandos para iniciar a GUI (`oldog / gui`), gerenciar notas, tocar trilhas no PC Speaker e inspecionar hardware (`sysinfo`, `mem`, `cpu`, `time`).



\## Compilação e Execução



\### Requisitos



\- \*\*nasm\*\* (Netwide Assembler)

\- Ambiente bash (Linux, WSL ou MSYS2 no Windows)



\### Gerar a Imagem Inicializável



```bash

chmod +x build.sh

./build.sh

```



Compila \*\*boot.asm\*\* e \*\*kernel.asm\*\* em uma imagem de disquete/USB de 1,44 MB (\*\*oldos.img\*\*) compatível com Rufus, hardware real x86, \*\*v86\*\* ou \*\*QEMU\*\*.



\### Teste Rápido



\- \*\*QEMU:\*\* `qemu-system-i386 -hda oldos.img -audiodev pa,id=snd0 -machine pcspk-audiodev=snd0`

\- \*\*v86:\*\* Acesse https://copy.sh, carregue \*\*oldos.img\*\* no campo de imagem de disco rígido e clique em \*\*Start Emulation\*\*.

