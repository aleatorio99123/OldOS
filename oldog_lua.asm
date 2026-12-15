; === OldLua v1.0 - Aurora-style Lua Script Engine for OldOS ===

v2_run_lua_script:
    mov esi, v2_nbuf
    mov al, [esi]
    cmp al, '+'
    je v2_run_brainfuck
    cmp al, '-'
    je v2_run_brainfuck
    cmp al, '>'
    je v2_run_brainfuck
    cmp al, '<'
    je v2_run_brainfuck
    cmp al, '['
    je v2_run_brainfuck
    cmp byte [esi], 0
    jne .lua_next_line
    mov esi, default_main_lua

.lua_next_line:
    ; Pula espacos, tabs e quebras de linha
.skip_ws:
    mov al, [esi]
    test al, al
    jz .lua_done
    cmp al, ' '
    je .adv_ws
    cmp al, 10
    je .adv_ws
    cmp al, 13
    je .adv_ws
    cmp al, 9
    je .adv_ws
    jmp .chk_comment
.adv_ws:
    inc esi
    jmp .skip_ws

.chk_comment:
    ; Ignora comentarios Lua (-- ...)
    cmp word [esi], '--'
    jne .parse_cmd
.skip_to_eol:
    mov al, [esi]
    test al, al
    jz .lua_done
    inc esi
    cmp al, 10
    je .lua_next_line
    cmp al, ')'
    je .lua_next_line
    cmp al, ';'
    je .lua_next_line
    jmp .skip_to_eol

.parse_cmd:
    mov edi, lua_kw_theme
    call lua_match_kw
    jc .cmd_set_theme

    mov edi, lua_kw_bright
    call lua_match_kw
    jc .cmd_set_bright

    mov edi, lua_kw_beep
    call lua_match_kw
    jc .cmd_beep

    mov edi, lua_kw_sleep
    call lua_match_kw
    jc .cmd_sleep

    mov edi, lua_kw_box
    call lua_match_kw
    jc .cmd_box

    mov edi, lua_kw_ss
    call lua_match_kw
    jc .cmd_ss

    mov edi, lua_kw_int
    call lua_match_kw
    jc .cmd_intercom

    mov edi, lua_kw_reboot
    call lua_match_kw
    jc cmd_reboot

    mov edi, lua_kw_shut
    call lua_match_kw
    jc k_real_poweroff

    jmp .skip_to_eol

.cmd_set_theme:
    call lua_parse_int
    and al, 3
    cmp al, 3
    jb .st_ok
    xor al, al
.st_ok:
    mov [gfx_wall_theme], al
    jmp .skip_to_eol

.cmd_set_bright:
    call lua_parse_int
    and al, 3
    mov [gfx_bright_lvl], al
    jmp .skip_to_eol

.cmd_beep:
    call lua_parse_int
    mov [lua_a1], eax
    call lua_parse_int
    mov edx, eax
    mov ax, [lua_a1]
    push esi
    call k_tone_ms
    pop esi
    jmp .skip_to_eol

.cmd_sleep:
    call lua_parse_int
    push esi
    call k_sleep_ms
    pop esi
    jmp .skip_to_eol

.cmd_ss:
    jmp v2_do_screensaver

.cmd_intercom:
    push esi
    mov ax, 659
    mov edx, 220
    call k_tone_ms
    mov ax, 523
    mov edx, 350
    call k_tone_ms
    pop esi
    jmp .skip_to_eol

.cmd_box:
    call lua_parse_int
    mov [r_x], eax
    call lua_parse_int
    mov [r_y], eax
    call lua_parse_int
    mov [r_w], eax
    call lua_parse_int
    mov [r_h], eax
    call lua_parse_int
    and eax, 7
    mov eax, [lua_pal + eax * 4]
    mov [r_rgb], eax
    push esi
    call k_fill_rect
    call k_flip_screen
    pop esi
    jmp .skip_to_eol

.lua_done:
    ret
lua_match_kw:
    push esi
.lm_loop:
    mov al, [edi]
    test al, al
    jz .lm_yes
    cmp al, [esi]
    jne .lm_no
    inc esi
    inc edi
    jmp .lm_loop
.lm_yes:
    add esp, 4
    stc
    ret
.lm_no:
    pop esi
    clc
    ret

lua_parse_int:
    xor eax, eax
.lp_seek:
    mov bl, [esi]
    test bl, bl
    jz .lp_ret
    cmp bl, 10
    je .lp_ret
    cmp bl, ')'
    je .lp_ret
    cmp bl, '0'
    jb .lp_next
    cmp bl, '9'
    jbe .lp_digits
.lp_next:
    inc esi
    jmp .lp_seek
.lp_digits:
    mov bl, [esi]
    cmp bl, '0'
    jb .lp_ret
    cmp bl, '9'
    ja .lp_ret
    sub bl, '0'
    movzx ebx, bl
    imul eax, 10
    add eax, ebx
    inc esi
    jmp .lp_digits
.lp_ret:
    ret

lua_a1          dd 0
lua_pal         dd 0x000F172A, 0x002563EB, 0x0016A34A, 0x0006B6D4, 0x00DC2626, 0x007C3AED, 0x00FACC15, 0x00FFFFFF
lua_kw_theme    db 'set_theme(', 0
lua_kw_bright   db 'set_bright(', 0
lua_kw_beep     db 'beep(', 0
lua_kw_sleep    db 'sleep(', 0
lua_kw_box      db 'box(', 0
lua_kw_ss       db 'screensaver(', 0
lua_kw_reboot   db 'reboot(', 0
lua_kw_shut     db 'shutdown(', 0
lua_kw_int      db 'intercom(', 0
v2_btn_lua      db 'Run Code', 0
default_main_lua db '-- main.lua', 10, 'set_theme(1)', 10, 'beep(880,120)', 10, 'beep(1174,180)', 10, 'box(260,220,280,90,5)', 10, 0