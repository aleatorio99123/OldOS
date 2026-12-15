start_oldog_v2:
    call mem_init_heap
    call k_init_ps2_mouse_v2
    call v2_init_paint
    call v2_init_pong
    mov dword [mx], 400
    mov dword [my], 300
    mov byte [midx], 0
    mov byte [mclk], 0
    mov byte [m_down], 0
    mov byte [v2_menu], 0
    mov byte [v2_app], 0
    mov byte [qs_open], 0
    mov byte [web_page], 0
    mov byte [last_sec], 0xFF
    mov byte [pg_ticks], 0

v2_render_frame:
    call k_draw_wallpaper
    call v2_draw_mascot
    call v2_draw_desktop_icons

    cmp byte [v2_app], 0
    je .no_win
    cmp byte [v2_app], 3
    je .draw_exit
    call v2_draw_app_win
    jmp .no_win
.draw_exit:
    call v2_draw_exit_win

.no_win:
    mov dword [r_x], 0
    mov dword [r_y], 564
    mov dword [r_w], 800
    mov dword [r_h], 36
    mov dword [r_rgb], 0x000F172A
    call k_fill_rect

    mov dword [r_x], 8
    mov dword [r_y], 569
    mov dword [r_w], 76
    mov dword [r_h], 26
    mov dword [r_rgb], 0x002563EB
    call k_fill_rect
    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 26
    mov dword [t_py], 574
    mov esi, v2_btn_start
    call k_print_xy

    mov dword [r_x], 545
    mov dword [r_y], 569
    mov dword [r_w], 86
    mov dword [r_h], 26
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect
    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x0038BDF8
    mov dword [t_px], 560
    mov dword [t_py], 574
    mov esi, qs_btn_lbl
    call k_print_xy

    call mt_draw_taskbar_apps
    call v2_update_clock_only

    cmp byte [qs_open], 1
    jne .skip_qs
    call v2_draw_qs_panel
.skip_qs:

    cmp byte [v2_menu], 1
    jne .skip_mnu
    call v2_draw_start_menu

.skip_mnu:
    call v2_draw_cursor_hd
    call k_flip_screen

v2_loop:
    in al, 0x64
    test al, 0x01
    jnz .has_input

    call ph_poll_serial_bg
    jc v2_render_frame
    cmp byte [v2_app], 9
    jne .chk_rtc
    mov eax, 1
    call k_sleep_ms
    inc byte [pg_ticks]
    cmp byte [pg_ticks], 6
    jb .chk_rtc
    mov byte [pg_ticks], 0
    call v2_tick_pong
    jmp v2_render_frame

.chk_rtc:
    mov al, 0x00
    out 0x70, al
    in al, 0x71
    cmp al, [last_sec]
    je v2_loop

    mov [last_sec], al
    call mt_draw_taskbar_apps
    call v2_update_clock_only
    call k_flip_screen
    jmp v2_loop

.has_input:
    test al, 0x20
    jnz .mouse_b

    in al, 0x60
    cmp al, 0xE0
    jne .not_e0
    mov byte [key_e0], 1
    jmp v2_loop

.not_e0:
    cmp byte [key_e0], 1
    jne .std_sc
    mov byte [key_e0], 0
    cmp al, 0x38
    je .altgr_on
    cmp al, 0xB8
    je .altgr_off
    test al, 0x80
    jnz v2_loop
    jmp .dispatch_key

.std_sc:
    cmp al, 0x2A
    je .sh_on
    cmp al, 0x36
    je .sh_on
    cmp al, 0xAA
    je .sh_off
    cmp al, 0xB6
    je .sh_off
    cmp al, 0x3A
    je .cap_tg
    test al, 0x80
    jnz v2_loop

.dispatch_key:
    cmp al, 0x58
    je v2_do_suspend
    cmp al, 0x01
    je .open_exit

    cmp byte [v2_app], 3
    je .exit_keys
    cmp byte [v2_app], 1
    je .note_keys
    cmp byte [v2_app], 2
    je .calc_keys
    cmp byte [v2_app], 6
    je .music_keys
    cmp byte [v2_app], 9
    je .pong_keys
    cmp byte [v2_app], 13
    je .ide_keys_hook

    cmp al, 0x11
    je .ku
    cmp al, 0x1F
    je .kd
    cmp al, 0x1E
    je .kl
    cmp al, 0x20
    je .kr
    cmp al, 0x1C
    je v2_handle_click
    jmp v2_loop

.altgr_on:
    mov byte [key_altgr], 1
    jmp v2_loop
.altgr_off:
    mov byte [key_altgr], 0
    jmp v2_loop
.sh_on:
    mov byte [key_shift], 1
    jmp v2_loop
.sh_off:
    mov byte [key_shift], 0
    jmp v2_loop
.cap_tg:
    xor byte [key_caps], 1
    jmp v2_loop

.open_exit:
    mov byte [v2_app], 3
    jmp v2_render_frame

.ide_keys_hook:
    call ide_handle_key
    jmp v2_render_frame

.exit_keys:
    cmp al, 0x02
    je k_real_poweroff
    cmp al, 0x03
    je cmd_reboot
    cmp al, 0x04
    je start_shell32
    cmp al, 0x05
    je v2_do_suspend
    jmp v2_loop

.music_keys:
    cmp al, 0x02
    je v2_play_s1
    cmp al, 0x03
    je v2_play_s2
    cmp al, 0x04
    je v2_play_s3
    cmp al, 0x05
    je v2_play_s4
    cmp al, 0x06
    je v2_play_s5
    jmp v2_loop

.pong_keys:
    cmp al, 0x1E
    je .pg_l
    cmp al, 0x20
    je .pg_r
    cmp al, 0x13
    je .pg_rst
    jmp v2_loop
.pg_l:
    cmp dword [pg_px], 185
    jle v2_loop
    sub dword [pg_px], 24
    jmp v2_render_frame
.pg_r:
    cmp dword [pg_px], 530
    jge v2_loop
    add dword [pg_px], 24
    jmp v2_render_frame
.pg_rst:
    call v2_init_pong
    jmp v2_render_frame

.ku: sub dword [my], 16
     jmp .clamp
.kd: add dword [my], 16
     jmp .clamp
.kl: sub dword [mx], 16
     jmp .clamp
.kr: add dword [mx], 16
     jmp .clamp

.mouse_b:
    in al, 0x60
    movzx ebx, byte [midx]
    or ebx, ebx
    jnz .sb
    test al, 0x08
    jz v2_loop
.sb:
    mov [mpkt + ebx], al
    inc byte [midx]
    cmp byte [midx], 3
    jb v2_loop

    mov byte [midx], 0
    mov al, [mpkt]
    test al, 0x01
    jz .btn_up
    cmp byte [m_down], 0
    jne .still_down
    mov byte [mclk], 1
.still_down:
    mov byte [m_down], 1
    jmp .move_xy
.btn_up:
    mov byte [m_down], 0

.move_xy:
    movsx ebx, byte [mpkt + 1]
    add [mx], ebx

    cmp byte [v2_app], 9
    jne .skip_pg_m
    add [pg_px], ebx
    cmp dword [pg_px], 175
    jge .pg_max
    mov dword [pg_px], 175
.pg_max:
    cmp dword [pg_px], 540
    jle .skip_pg_m
    mov dword [pg_px], 540
.skip_pg_m:

    movsx ebx, byte [mpkt + 2]
    sub [my], ebx

.clamp:
    cmp dword [mx], 4
    jge .x2
    mov dword [mx], 4
.x2: cmp dword [mx], 784
    jle .y1
    mov dword [mx], 784
.y1: cmp dword [my], 4
    jge .y2
    mov dword [my], 4
.y2: cmp dword [my], 584
    jle .done_m
    mov dword [my], 584
.done_m:
    cmp byte [v2_app], 8
    jne .chk_clk_now
    cmp byte [m_down], 1
    jne .chk_clk_now
    call v2_paint_brush

.chk_clk_now:
    cmp byte [mclk], 1
    je v2_handle_click
    jmp v2_render_frame

.note_keys:
    cmp byte [key_altgr], 1
    jne .no_altgr
    cmp al, 0x10            ; AltGr + Q = /
    je .ag_slash
    cmp al, 0x11            ; AltGr + W = ?
    je .ag_qmark
.no_altgr:
    cmp al, 0x56
    je .abnt_slash
    cmp al, 0x73
    je .abnt_qmark
    cmp al, 58
    jae v2_loop
    movzx ebx, al
    cmp byte [key_layout_pt], 1
    je .n_pt
    cmp byte [key_shift], 1
    je .n_en_sh
    mov al, [keymap_en + ebx]
    jmp .n_caps
.n_en_sh:
    mov al, [keymap_shift + ebx]
    jmp .n_caps
.n_pt:
    cmp byte [key_shift], 1
    je .n_pt_sh
    mov al, [keymap_pt + ebx]
    jmp .n_caps
.n_pt_sh:
    mov al, [keymap_pt_shift + ebx]
.n_caps:
    cmp byte [key_caps], 1
    jne .n_chk
    cmp al, 'a'
    jb .n_chk_up
    cmp al, 'z'
    ja .n_chk_up
    sub al, 32
    jmp .n_chk
.n_chk_up:
    cmp al, 'A'
    jb .n_chk
    cmp al, 'Z'
    ja .n_chk
    add al, 32
    jmp .n_chk
.ag_slash:
    mov al, '/'
    jmp .n_chk
.ag_qmark:
    mov al, '?'
    jmp .n_chk
.abnt_slash:
    mov al, '\'
    cmp byte [key_shift], 1
    jne .n_chk
    mov al, '|'
    jmp .n_chk
.abnt_qmark:
    mov al, '/'
    cmp byte [key_shift], 1
    jne .n_chk
    mov al, '?'
.n_chk:
    or al, al
    jz v2_loop
    mov ebx, [v2_nlen]
    cmp al, 8
    je .nbs
    cmp al, 32
    jb v2_loop
    cmp ebx, 50
    jae v2_loop
    mov [v2_nbuf + ebx], al
    inc dword [v2_nlen]
    mov byte [v2_nbuf + ebx + 1], 0
    mov byte [note_fs_msg], 0
    jmp v2_render_frame
.nbs:
    or ebx, ebx
    jz v2_loop
    dec dword [v2_nlen]
    mov ebx, [v2_nlen]
    mov byte [v2_nbuf + ebx], 0
    jmp v2_render_frame

.calc_keys:
    cmp al, 58
    jae v2_loop
    movzx ebx, al
    mov al, [keymap + ebx]
    cmp al, 'c'
    je .cclr
    cmp al, '-'
    je .cdec
    cmp al, '0'
    jb v2_loop
    cmp al, '9'
    ja v2_loop
    sub al, '0'
    movzx eax, al
    add [v2_cval], eax
    jmp v2_render_frame
.cclr:
    mov dword [v2_cval], 0
    jmp v2_render_frame
.cdec:
    cmp dword [v2_cval], 0
    je v2_loop
    dec dword [v2_cval]
    jmp v2_render_frame

v2_update_clock_only:
    mov dword [r_x], 635
    mov dword [r_y], 568
    mov dword [r_w], 160
    mov dword [r_h], 28
    mov dword [r_rgb], 0x000F172A
    call k_fill_rect

    call k_get_cmos_str
    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 638
    mov dword [t_py], 574
    mov esi, cmos_buf
    call k_print_xy
    ret

last_sec db 0xFF
pg_ticks db 0
m_down   db 0

%include "oldog_clicks.asm"
%include "oldog_draw.asm"
%include "oldog_apps.asm"
%include "oldog_data.asm"
%include "oldog_update.asm"
%include "oldog_paint_game.asm"
%include "oldog_fe.asm"
%include "oldog_qs.asm"
%include "oldog_extra.asm"
%include "oldog_ss.asm"

%include "oldog_games.asm"

%include "oldog_lua.asm"

%include "oldog_phone.asm"

%include "oldog_bf.asm"

%include "oldog_ide.asm"

%include "oldog_mt.asm"
%include "oldog_clock.asm"
%include "oldog_task.asm"

%include "oldog_mem.asm"