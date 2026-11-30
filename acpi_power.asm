k_system_suspend:
    pushad
    mov ax, 1600
    mov edx, 90
    call k_tone_ms
    mov ax, 2400
    mov edx, 120
    call k_tone_ms

    mov dword [r_x], 0
    mov dword [r_y], 0
    mov dword [r_w], 800
    mov dword [r_h], 600
    mov dword [r_rgb], 0x00000000
    call k_fill_rect
    call k_flip_screen

    mov dx, 0x3C4
    mov al, 0x01
    out dx, al
    inc dx
    in al, dx
    or al, 0x20
    out dx, al

    mov dx, 0x3C6
    xor al, al
    out dx, al

    mov eax, 400
    call k_sleep_ms

.flush_hw:
    in al, 0x64
    test al, 0x01
    jz .sleep_wait
    in al, 0x60
    jmp .flush_hw

.sleep_wait:
    mov ecx, 200000
.cool_idle:
    pause
    loop .cool_idle

    in al, 0x64
    test al, 0x01
    jz .sleep_wait
    test al, 0x20
    jnz .chk_mouse_wake
    in al, 0x60
    test al, 0x80
    jnz .sleep_wait
    jmp .wake_up

.chk_mouse_wake:
    in al, 0x60
    test al, 0x03
    jz .sleep_wait

.wake_up:
    mov dx, 0x3C4
    mov al, 0x01
    out dx, al
    inc dx
    in al, dx
    and al, 0xDF
    out dx, al

    mov dx, 0x3C6
    mov al, 0xFF
    out dx, al

    mov eax, 200
    call k_sleep_ms
.flush_end:
    in al, 0x64
    test al, 0x01
    jz .wake_beep
    in al, 0x60
    jmp .flush_end

.wake_beep:
    mov ax, 2400
    mov edx, 90
    call k_tone_ms
    mov ax, 1600
    mov edx, 120
    call k_tone_ms
    popad
    ret

k_real_poweroff:
    cli
    mov dword [r_x], 0
    mov dword [r_y], 0
    mov dword [r_w], 800
    mov dword [r_h], 600
    mov dword [r_rgb], 0x00090D16
    call k_fill_rect

    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 318
    mov dword [t_py], 195
    mov esi, sd_title_msg
    call k_print_xy

    mov dword [t_fg_rgb], 0x0094A3B8
    mov dword [t_px], 272
    mov dword [t_py], 222
    mov esi, sd_sub_msg
    call k_print_xy

    mov dword [sd_tri_step], 0
    mov esi, sd_win_melody

.sd_anim_loop:
    lodsw
    or ax, ax
    jz .sd_finish_anim
    mov dx, ax
    lodsw
    movzx eax, ax
    push esi
    push eax

    call k_draw_sd_triangle
    call k_flip_screen

    mov ax, dx
    pop edx
    call k_tone_ms

    inc dword [sd_tri_step]
    pop esi
    jmp .sd_anim_loop

.sd_finish_anim:
    mov ecx, 6
.sd_tail:
    push ecx
    call k_draw_sd_triangle
    call k_flip_screen
    mov eax, 450
    call k_sleep_ms
    inc dword [sd_tri_step]
    pop ecx
    loop .sd_tail

    mov dword [r_x], 0
    mov dword [r_y], 0
    mov dword [r_w], 800
    mov dword [r_h], 600
    mov dword [r_rgb], 0x00000000
    call k_fill_rect
    call k_flip_screen

    call k_acpi_shutdown_all
    call k_apm_shutdown_cce

    mov dword [r_x], 0
    mov dword [r_y], 0
    mov dword [r_w], 800
    mov dword [r_h], 600
    mov dword [r_rgb], 0x00090D16
    call k_fill_rect
    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x00FACC15
    mov dword [t_px], 240
    mov dword [t_py], 286
    mov esi, sd_safe_msg
    call k_print_xy
    call k_flip_screen
.halt_forever:
    hlt
    jmp .halt_forever

k_draw_sd_triangle:
    pushad
    mov dword [r_x], 350
    mov dword [r_y], 280
    mov dword [r_w], 100
    mov dword [r_h], 90
    mov dword [r_rgb], 0x00090D16
    call k_fill_rect

    mov eax, [sd_tri_step]
    and eax, 3
    mov dword [sd_tri_col], 0x0038BDF8
    cmp eax, 1
    jne .c2
    mov dword [sd_tri_col], 0x0060A5FA
.c2: cmp eax, 2
    jne .c3
    mov dword [sd_tri_col], 0x00818CF8
.c3: cmp eax, 3
    jne .draw_t
    mov dword [sd_tri_col], 0x004ADE80

.draw_t:
    xor ecx, ecx
.tri_y:
    cmp ecx, 64
    jge .tri_done
    mov eax, 400
    sub eax, ecx
    mov [r_x], eax
    mov eax, 290
    add eax, ecx
    mov [r_y], eax
    mov eax, ecx
    shl eax, 1
    inc eax
    mov [r_w], eax
    mov dword [r_h], 1
    mov eax, [sd_tri_col]
    mov [r_rgb], eax
    call k_fill_rect
    inc ecx
    jmp .tri_y
.tri_done:
    popad
    ret

k_acpi_shutdown_all:
    ; 1. Busca RSDP na EBDA (0x00080000..0x0009FFFF) e BIOS ROM (0x000E0000..0x000FFFFF)
    mov esi, 0x00080000
.find_ebda:
    cmp dword [esi], 'RSD '
    jne .nxt_ebda
    cmp dword [esi + 4], 'PTR '
    je .found_rsdp
.nxt_ebda:
    add esi, 16
    cmp esi, 0x000A0000
    jb .find_ebda

    mov esi, 0x000E0000
.find_rsdp:
    cmp dword [esi], 'RSD '
    jne .next_rsdp
    cmp dword [esi + 4], 'PTR '
    je .found_rsdp
.next_rsdp:
    add esi, 16
    cmp esi, 0x00100000
    jb .find_rsdp
    jmp .qemu_ports

.found_rsdp:
    mov edi, [esi + 16]
    or edi, edi
    jz .qemu_ports
    cmp dword [edi], 'RSDT'
    jne .qemu_ports

    mov ecx, [edi + 4]
    sub ecx, 36
    shr ecx, 2
    add edi, 36
.scan_rsdt:
    or ecx, ecx
    jz .qemu_ports
    mov ebx, [edi]
    cmp dword [ebx], 'FACP'
    je .found_fadt
    add edi, 4
    dec ecx
    jmp .scan_rsdt

.found_fadt:
    mov eax, [ebx + 64]
    mov [acpi_pm1a], eax
    mov eax, [ebx + 68]
    mov [acpi_pm1b], eax

    ; Habilita ACPI se SMI_CMD != 0 e ACPI_ENABLE != 0
    mov edx, [ebx + 48]
    mov al, [ebx + 52]
    or edx, edx
    jz .parse_dsdt
    or al, al
    jz .parse_dsdt
    out dx, al
    mov eax, 100
    call k_sleep_ms

.parse_dsdt:
    mov esi, [ebx + 40]
    or esi, esi
    jz .send_s5_all
    cmp dword [esi], 'DSDT'
    jne .send_s5_all
    mov ecx, [esi + 4]
    add ecx, esi
.scan_s5:
    cmp esi, ecx
    jae .send_s5_all
    cmp dword [esi], '_S5_'
    je .found_s5
    inc esi
    jmp .scan_s5

.found_s5:
    add esi, 4
    ; Pula PackageOp (0x12), PkgLength e NumElements
    cmp byte [esi], 0x12
    jne .send_s5_all
    inc esi
    mov al, [esi]
    shr al, 6
    inc al
    movzx eax, al
    add esi, eax
    inc esi
    ; Le SLP_TYPa (BytePrefix 0x0A ou constante direta)
    cmp byte [esi], 0x0A
    jne .direct_byte
    inc esi
.direct_byte:
    mov al, [esi]
    and ax, 0x07
    shl ax, 10
    or ax, 0x2000
    mov edx, [acpi_pm1a]
    or edx, edx
    jz .send_s5_all
    out dx, ax
    mov edx, [acpi_pm1b]
    or edx, edx
    jz .send_s5_all
    out dx, ax

.send_s5_all:
    mov edx, [acpi_pm1a]
    or edx, edx
    jz .qemu_ports
    xor cx, cx
.loop_s5:
    mov ax, cx
    shl ax, 10
    or ax, 0x2000
    out dx, ax
    mov eax, [acpi_pm1b]
    or eax, eax
    jz .nxt_s5
    push edx
    mov edx, eax
    out dx, ax
    pop edx
.nxt_s5:
    inc cx
    cmp cx, 8
    jb .loop_s5

.qemu_ports:
    mov dx, 0x604
    mov ax, 0x2000
    out dx, ax
    mov dx, 0xB004
    mov ax, 0x2000
    out dx, ax
    ret

k_apm_shutdown_cce:
    mov esi, apm_gdt
    mov edi, 0x00007280
    mov ecx, 40
    rep movsb
    mov word [0x000072B0], 39
    mov dword [0x000072B2], 0x00007280

    mov esi, .apm_tramp
    mov edi, 0x00007380
    mov ecx, 24
    rep movsb

    mov esi, .apm_stub
    mov edi, 0x00007300
    mov ecx, .apm_stub_end - .apm_stub
    rep movsb

    lgdt [0x000072B0]
    db 0xEA
    dd 0x00007380
    dw 0x0018

.apm_tramp:
    db 0xB8, 0x20, 0x00, 0x8E, 0xD8, 0x8E, 0xC0, 0x8E, 0xD0
    db 0x0F, 0x20, 0xC0, 0x66, 0x83, 0xE0, 0xFE, 0x0F, 0x22, 0xC0
    db 0xEA, 0x00, 0x73, 0x00, 0x00

.apm_stub:
    db 0x31, 0xC0, 0x8E, 0xD8, 0x8E, 0xC0, 0x8E, 0xD0
    db 0xBC, 0x00, 0x6F, 0xFB
    db 0xB8, 0x01, 0x53, 0x31, 0xDB, 0xCD, 0x15
    db 0xB8, 0x0E, 0x53, 0x31, 0xDB, 0xB9, 0x02, 0x01, 0xCD, 0x15
    db 0xB8, 0x07, 0x53, 0xBB, 0x01, 0x00, 0xB9, 0x03, 0x00, 0xCD, 0x15
    db 0xFA, 0xF4, 0xEB, 0xFD
.apm_stub_end:

align 8
apm_gdt:
    dq 0x0000000000000000
    dq 0x00CF9A000000FFFF
    dq 0x00CF92000000FFFF
    dq 0x00009A000000FFFF
    dq 0x000092000000FFFF
apm_gdt_desc:
    dw $ - apm_gdt - 1
    dd apm_gdt

acpi_pm1a      dd 0
acpi_pm1b      dd 0
sd_tri_step    dd 0
sd_tri_col     dd 0x0038BDF8
sd_title_msg   db 'Shutting down OldOS...', 0
sd_sub_msg     db 'Saving OldFS & powering off hardware', 0
sd_safe_msg    db 'It is now safe to turn off your computer.', 0

sd_win_melody:
    dw 1809, 320, 2415, 320, 3619, 420, 2711, 650
    dw 2415, 320, 1809, 320, 2711, 420, 3619, 650
    dw 1809, 380, 2415, 380, 2711, 480, 3619, 950
    dw 0, 0
