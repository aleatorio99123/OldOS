k_sleep_ms:
    pushad
    mov ebx, eax
.ms_l:
    or ebx, ebx
    jz .ms_d
    mov al, 0x00
    out 0x43, al
    in al, 0x40
    mov cl, al
    in al, 0x40
    mov ch, al
.wt:
    mov al, 0x00
    out 0x43, al
    in al, 0x40
    mov dl, al
    in al, 0x40
    mov dh, al
    mov ax, cx
    sub ax, dx
    cmp ax, 1193
    jb .wt
    dec ebx
    jmp .ms_l
.ms_d:
    popad
    ret

k_tone_ms:
    pushad
    cmp byte [snd_vol_lvl], 3   ; 3 = Muted
    je .muted_sleep
    or ax, ax
    jz .muted_sleep

    ; 0 = Normal, 1 = Crisp (Short), 2 = Deep (Bass -1 Oct), 3 = Muted
    mov ecx, edx
    xor ebx, ebx
    cmp byte [snd_vol_lvl], 1
    jne .chk_bass
    mov ecx, edx
    shr ecx, 1
    or ecx, ecx
    jnz .calc_rem
    mov ecx, 1
.calc_rem:
    mov ebx, edx
    sub ebx, ecx
    jmp .play_clean

.chk_bass:
    cmp byte [snd_vol_lvl], 2
    jne .play_clean
    shl ax, 1                   ; Dobra o divisor PIT = 1 oitava abaixo (som grave suave!)

.play_clean:
    mov dx, ax
    mov al, 0xB6
    out 0x43, al
    mov al, dl
    out 0x42, al
    mov al, dh
    out 0x42, al

    in al, 0x61
    or al, 0x03
    out 0x61, al

    mov eax, ecx
    call k_sleep_ms

    in al, 0x61
    and al, 0xFC
    out 0x61, al

    or ebx, ebx
    jz .tone_done
    mov eax, ebx
    call k_sleep_ms
.tone_done:
    popad
    ret

.muted_sleep:
    mov eax, edx
    call k_sleep_ms
    popad
    ret

k_play_melody_ptr:
    pushad
.ml:
    lodsw
    or ax, ax
    jz .md
    mov dx, ax
    lodsw
    movzx eax, ax
    push esi
    push eax
    mov ax, dx
    pop edx
    call k_tone_ms
    mov eax, 25
    call k_sleep_ms
    pop esi
    jmp .ml
.md:
    popad
    ret

k_poll_key_nb:
    in al, 0x64
    test al, 0x01
    jz .no_k
    test al, 0x20
    jz .read_kbd
    in al, 0x60
    jmp .no_k
.read_kbd:
    in al, 0x60
    mov [last_scancode], al

    cmp al, 0xE0
    jne .not_e0_sh
    mov byte [key_e0], 1
    xor eax, eax
    ret

.not_e0_sh:
    cmp byte [key_e0], 1
    jne .std_sh
    mov byte [key_e0], 0
    cmp al, 0x38
    je .altgr_on
    cmp al, 0xB8
    je .altgr_off
    test al, 0x80
    jnz .no_k
    jmp .normal_key

.std_sh:
    cmp al, 0x2A
    je .shift_on
    cmp al, 0x36
    je .shift_on
    cmp al, 0xAA
    je .shift_off
    cmp al, 0xB6
    je .shift_off
    cmp al, 0x3A
    je .caps_toggle

    test al, 0x80
    jnz .no_k

    cmp al, 0x3B
    jb .normal_key
    cmp al, 0x44
    jbe .f1_f10
    cmp al, 0x57
    je .f11
    cmp al, 0x58
    je .f12
    jmp .normal_key

.f1_f10:
    sub al, 0x3B
    add al, 0x81
    mov ah, [last_scancode]
    ret
.f11:
    mov al, 0x8B
    mov ah, 0x57
    ret
.f12:
    mov al, 0x8C
    mov ah, 0x58
    ret

.altgr_on:
    mov byte [key_altgr], 1
    xor eax, eax
    ret
.altgr_off:
    mov byte [key_altgr], 0
    xor eax, eax
    ret
.shift_on:
    mov byte [key_shift], 1
    xor eax, eax
    ret
.shift_off:
    mov byte [key_shift], 0
    xor eax, eax
    ret
.caps_toggle:
    xor byte [key_caps], 1
    xor eax, eax
    ret

.normal_key:
    cmp byte [key_altgr], 1
    jne .no_ag_sh
    cmp al, 0x10
    je .ag_slash
    cmp al, 0x11
    je .ag_qmark
.no_ag_sh:
    cmp al, 0x56
    je .abnt_slash
    cmp al, 0x73
    je .abnt_qmark
    cmp al, 58
    jae .no_k
    movzx ebx, al
    cmp byte [key_layout_pt], 1
    je .use_pt
    cmp byte [key_shift], 1
    je .use_shift_tbl
    mov al, [keymap_en + ebx]
    jmp .chk_caps
.use_shift_tbl:
    mov al, [keymap_shift + ebx]
    jmp .chk_caps
.use_pt:
    cmp byte [key_shift], 1
    je .use_pt_sh
    mov al, [keymap_pt + ebx]
    jmp .chk_caps
.use_pt_sh:
    mov al, [keymap_pt_shift + ebx]
.chk_caps:
    cmp byte [key_caps], 1
    jne .ret_ok
    cmp al, 'a'
    jb .chk_up
    cmp al, 'z'
    ja .chk_up
    sub al, 32
    jmp .ret_ok
.chk_up:
    cmp al, 'A'
    jb .ret_ok
    cmp al, 'Z'
    ja .ret_ok
    add al, 32
    jmp .ret_ok

.ag_slash:
    mov al, '/'
    jmp .ret_ok
.ag_qmark:
    mov al, '?'
    jmp .ret_ok
.abnt_slash:
    mov al, '\'
    cmp byte [key_shift], 1
    jne .ret_ok
    mov al, '|'
    jmp .ret_ok
.abnt_qmark:
    mov al, '/'
    cmp byte [key_shift], 1
    jne .ret_ok
    mov al, '?'

.ret_ok:
    mov ah, [last_scancode]
    ret
.no_k:
    xor eax, eax
    ret

k_read_line_tc:
    pushad
    xor ecx, ecx
.rl:
    call k_poll_key_nb
    or al, al
    jz .rl
    cmp al, 0x80
    jae .rl
    cmp al, 13
    je .done
    cmp al, 8
    je .bksp
    cmp ecx, 62
    jae .rl
    mov [edi + ecx], al
    inc ecx
    call k_putchar_xy
    add dword [t_px], 8
    call k_flip_screen
    jmp .rl
.bksp:
    or ecx, ecx
    jz .rl
    dec ecx
    sub dword [t_px], 8
    mov al, ' '
    call k_putchar_xy
    call k_flip_screen
    jmp .rl
.done:
    mov byte [edi + ecx], 0
    mov dword [t_px], 16
    add dword [t_py], 18
    call k_flip_screen
    popad
    ret

k_poll_ps2:
    in al, 0x64
    test al, 0x01
    jz .none
    test al, 0x20
    jnz .mouse_pkt

    call k_poll_key_nb
    or al, al
    jz .none
    mov [ps2_key], al
    mov dword [ps2_type], 1
    ret

.mouse_pkt:
    in al, 0x60
    movzx ecx, byte [m_idx]
    or ecx, ecx
    jnz .store_b
    test al, 0x08
    jz .none
.store_b:
    mov [m_pkt + ecx], al
    inc byte [m_idx]
    cmp byte [m_idx], 3
    jb .none
    mov byte [m_idx], 0

    mov al, [m_pkt]
    and al, 0x07
    mov [mouse_btn], al

    movsx eax, byte [m_pkt + 1]
    add [mouse_x], eax
    cmp dword [mouse_x], 0
    jge .x1
    mov dword [mouse_x], 0
.x1: cmp dword [mouse_x], 794
    jle .x2
    mov dword [mouse_x], 794
.x2:
    movsx eax, byte [m_pkt + 2]
    sub [mouse_y], eax
    cmp dword [mouse_y], 0
    jge .y1
    mov dword [mouse_y], 0
.y1: cmp dword [mouse_y], 592
    jle .y2
    mov dword [mouse_y], 592
.y2:
    mov dword [ps2_type], 2
    ret
.none:
    mov dword [ps2_type], 0
    ret

k_get_cmos_str:
    pushad
.wait_uip:
    mov al, 0x0A
    out 0x70, al
    in al, 0x71
    test al, 0x80
    jnz .wait_uip

    mov al, 0x0B
    out 0x70, al
    in al, 0x71
    mov [rtc_reg_b], al

    mov al, 0x07
    call .read_rtc
    mov [cmos_buf], ah
    mov [cmos_buf + 1], al
    mov byte [cmos_buf + 2], '/'

    mov al, 0x08
    call .read_rtc
    mov [cmos_buf + 3], ah
    mov [cmos_buf + 4], al
    mov byte [cmos_buf + 5], '/'
    mov byte [cmos_buf + 6], '2'
    mov byte [cmos_buf + 7], '0'

    mov al, 0x09
    call .read_rtc
    mov [cmos_buf + 8], ah
    mov [cmos_buf + 9], al
    mov byte [cmos_buf + 10], ' '

    mov al, 0x04
    call .read_rtc
    mov [cmos_buf + 11], ah
    mov [cmos_buf + 12], al
    mov byte [cmos_buf + 13], ':'

    mov al, 0x02
    call .read_rtc
    mov [cmos_buf + 14], ah
    mov [cmos_buf + 15], al
    mov byte [cmos_buf + 16], ':'

    mov al, 0x00
    call .read_rtc
    mov [cmos_buf + 17], ah
    mov [cmos_buf + 18], al
    mov byte [cmos_buf + 19], 0
    popad
    ret

.read_rtc:
    out 0x70, al
    in al, 0x71
    test byte [rtc_reg_b], 0x04
    jnz .is_bin
    mov ah, al
    shr ah, 4
    add ah, '0'
    and al, 0x0F
    add al, '0'
    ret
.is_bin:
    movzx eax, al
    xor edx, edx
    mov ecx, 10
    div ecx
    add al, '0'
    add dl, '0'
    mov ah, al
    mov al, dl
    ret

k_strcmp:
.l: mov al, [esi]
    mov bl, [edi]
    cmp al, bl
    jne .ne
    or al, al
    jz .eq
    inc esi
    inc edi
    jmp .l
.ne: or al, 1
    ret
.eq: xor al, al
    ret

k_strncmp:
.l: or ecx, ecx
    jz .eq
    mov al, [esi]
    mov bl, [edi]
    cmp al, bl
    jne .ne
    inc esi
    inc edi
    dec ecx
    jmp .l
.ne: or al, 1
    ret
.eq: xor al, al
    ret

k_int_to_str:
    pushad
    mov ebx, 10
    xor ecx, ecx
.d: xor edx, edx
    div ebx
    add dl, '0'
    push edx
    inc ecx
    or eax, eax
    jnz .d
.p: pop eax
    mov [edi], al
    inc edi
    loop .p
    mov byte [edi], 0
    popad
    ret

keymap_en:
    db 0, 27, '1','2','3','4','5','6','7','8','9','0','-','=', 8, 9
    db 'q','w','e','r','t','y','u','i','o','p','[',']', 13, 0
    db 'a','s','d','f','g','h','j','k','l',';', 39, '`', 0, '\'
    db 'z','x','c','v','b','n','m',',','.','/', 0, '*', 0, ' '

keymap equ keymap_en

keymap_shift:
    db 0, 27, '!','@','#','$','%','^','&','*','(',')','_','+', 8, 9
    db 'Q','W','E','R','T','Y','U','I','O','P','{','}', 13, 0
    db 'A','S','D','F','G','H','J','K','L',':', '"', '~', 0, '|'
    db 'Z','X','C','V','B','N','M','<','>','?', 0, '*', 0, ' '

keymap_pt:
    db 0, 27, '1','2','3','4','5','6','7','8','9','0','-','=', 8, 9
    db 'q','w','e','r','t','y','u','i','o','p', 39, '[', 13, 0
    db 'a','s','d','f','g','h','j','k','l', 135, '~', 39, 0, ']'
    db 'z','x','c','v','b','n','m',',','.', ';', 0, '*', 0, ' '

keymap_pt_shift:
    db 0, 27, '!','@','#','$','%','^','&','*','(',')','_','+', 8, 9
    db 'Q','W','E','R','T','Y','U','I','O','P', '`', '{', 13, 0
    db 'A','S','D','F','G','H','J','K','L', 128, '^', '"', 0, '}'
    db 'Z','X','C','V','B','N','M','<','>', ':', 0, '*', 0, ' '

song_imperial:
    dw 2711, 450, 2711, 450, 2711, 450, 3416, 330, 2280, 140
    dw 2711, 450, 3416, 330, 2280, 140, 2711, 800
    dw 1809, 450, 1809, 450, 1809, 450, 1708, 330, 2280, 140
    dw 2870, 450, 3416, 330, 2280, 140, 2711, 800, 0, 0

song_arcade:
    dw 1809, 140, 1809, 140, 0, 140, 1809, 140, 0, 140, 2280, 140, 1809, 260
    dw 1521, 350, 0, 200, 3043, 350, 0, 200
    dw 2280, 260, 3043, 260, 3619, 260, 2711, 220, 2415, 220, 2557, 140, 2711, 260, 0, 0

song_elise:
    dw 1809, 180, 1916, 180, 1809, 180, 1916, 180, 1809, 180, 2415, 180, 2031, 180, 2280, 180, 2711, 420
    dw 4560, 180, 3619, 180, 2711, 180, 2415, 420
    dw 3619, 180, 2870, 180, 2415, 180, 2280, 420, 0, 0

song_tetris:
    dw 1809, 360, 2415, 180, 2280, 180, 2031, 360, 2280, 180, 2415, 180
    dw 2711, 360, 2711, 180, 2280, 180, 1809, 360, 2031, 180, 2280, 180
    dw 2415, 500, 2280, 180, 2031, 360, 1809, 360, 2280, 360, 2711, 360, 2711, 500, 0, 0

msg_banner   db 'OldOS v5.0 Kernel & VelocityAnOldShell (veloldsh)', 10
             db 'Type help for commands, or oldog to launch GUI.', 10, 10, 0
msg_prompt   db 'veloldsh> ', 0
msg_bad      db 'Unknown command. Type help.', 10, 0
msg_help     db 'Commands: oldog, help, cls, ver, sysinfo, dog, beep,', 10
             db '          save [txt], cat, play [1-5], echo, mem, time, cpu, reboot, shutdown', 10, 0
msg_ver      db 'OldOS v5.0 (x86 32-bit VESA HighColor Kernel)', 10, 0
msg_res      db 'Display: 800x600 16-bit RGB565 Linear Framebuffer', 10, 0
msg_mem_conv db 'Base Memory: ', 0
msg_mem_ext  db 'Extended RAM: ', 0
msg_kb       db ' KB', 10, 0
msg_mb       db ' MB', 10, 0
msg_dog_art  db '  / \__', 10
             db ' (    @\___   Woof! Oldog v5.0 Ready!', 10
             db ' /         O', 10
             db '/   (_____/', 10
             db '/_____/   U', 10, 0

str_oldog    db 'oldog', 0
str_gui      db 'gui', 0
str_help     db 'help', 0
str_cls      db 'cls', 0
str_ver      db 'ver', 0
str_sysinfo  db 'sysinfo', 0
str_dog      db 'dog', 0
str_beep     db 'beep', 0
str_cat      db 'cat', 0
str_mem      db 'mem', 0
str_time     db 'time', 0
str_cpu      db 'cpu', 0
str_reboot   db 'reboot', 0
str_shutdown db 'shutdown', 0
str_echo     db 'echo ', 0
str_save     db 'save ', 0
str_play     db 'play ', 0

cmd_buf       times 64 db 0
num_tmp       times 16 db 0
cmos_buf      times 24 db 0
cpu_buf       times 16 db 0
rtc_reg_b     db 0
ps2_type      dd 0
ps2_key       db 0
last_scancode db 0
key_e0        db 0
key_altgr     db 0
key_shift     db 0
key_caps      db 0
key_layout_pt db 0
snd_vol_lvl   db 0
m_idx         db 0
m_pkt         db 0, 0, 0
mouse_x       dd 400
mouse_y       dd 300
mouse_btn     db 0

str_lua db 'lua', 0
str_bf  db 'bf ', 0
