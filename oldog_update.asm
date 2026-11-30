v2_draw_updater_win:
    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x000F172A
    mov dword [t_px], 170
    mov dword [t_py], 134
    mov esi, up_title
    call k_print_xy

    mov dword [t_fg_rgb], 0x000284C7
    mov dword [t_px], 170
    mov dword [t_py], 162
    mov esi, up_cur
    call k_print_xy

    cmp byte [upd_state], 0
    je .st_idle
    cmp byte [upd_state], 1
    je .st_dl
    cmp byte [upd_state], 2
    je .st_ready
    jmp .st_reboot

.st_idle:
    mov dword [t_fg_rgb], 0x0016A34A
    mov dword [t_px], 170
    mov dword [t_py], 198
    mov esi, up_avail
    call k_print_xy

    mov dword [t_fg_rgb], 0x00334155
    mov dword [t_px], 170
    mov dword [t_py], 226
    mov esi, up_desc1
    call k_print_xy
    mov dword [t_px], 170
    mov dword [t_py], 246
    mov esi, up_desc2
    call k_print_xy

    ; Botao centralizado dentro da janela (X=240..560, Y=270..316)
    mov dword [r_x], 240
    mov dword [r_y], 270
    mov dword [r_w], 320
    mov dword [r_h], 46
    mov dword [r_rgb], 0x002563EB
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 318
    mov dword [t_py], 285
    mov esi, up_btn_dl
    call k_print_xy
    ret

.st_dl:
    mov dword [t_fg_rgb], 0x00D97706
    mov dword [t_px], 170
    mov dword [t_py], 198
    mov esi, up_dl_msg
    call k_print_xy

    ; Fundo da barra de progresso (X=170..610, W=440)
    mov dword [r_x], 170
    mov dword [r_y], 232
    mov dword [r_w], 440
    mov dword [r_h], 24
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect

    mov eax, [upd_prog]
    mov [r_w], eax
    mov dword [r_x], 170
    mov dword [r_y], 232
    mov dword [r_h], 24
    mov dword [r_rgb], 0x002563EB
    call k_fill_rect

    call k_flip_screen
    mov eax, 45
    call k_sleep_ms

    add dword [upd_prog], 22
    cmp dword [upd_prog], 440
    jle .st_dl

    mov byte [upd_state], 2
    mov ax, 1521
    mov edx, 120
    call k_tone_ms
    jmp .st_ready

.st_ready:
    mov dword [t_fg_rgb], 0x0016A34A
    mov dword [t_px], 170
    mov dword [t_py], 198
    mov esi, up_rdy_msg
    call k_print_xy

    mov dword [t_fg_rgb], 0x00334155
    mov dword [t_px], 170
    mov dword [t_py], 226
    mov esi, up_desc3
    call k_print_xy

    mov dword [r_x], 240
    mov dword [r_y], 270
    mov dword [r_w], 320
    mov dword [r_h], 46
    mov dword [r_rgb], 0x0016A34A
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 348
    mov dword [t_py], 285
    mov esi, up_btn_rb
    call k_print_xy
    ret

.st_reboot:
    mov dword [t_fg_rgb], 0x00DC2626
    mov dword [t_px], 170
    mov dword [t_py], 210
    mov esi, up_rb_msg
    call k_print_xy

    ; Limpa fundo atras do numero para nao empilhar 5, 4, 3, 2, 1
    mov dword [r_x], 430
    mov dword [r_y], 206
    mov dword [r_w], 40
    mov dword [r_h], 24
    mov dword [r_rgb], 0x00F8FAFC
    call k_fill_rect

    movzx eax, byte [upd_cnt]
    mov edi, num_tmp
    call k_int_to_str
    mov dword [t_fg_rgb], 0x00D97706
    mov dword [t_px], 435
    mov dword [t_py], 210
    mov esi, num_tmp
    call k_print_xy

    call k_flip_screen
    mov eax, 900
    call k_sleep_ms
    dec byte [upd_cnt]
    jnz .st_reboot
    jmp cmd_reboot

upd_state  db 0
upd_prog   dd 0
upd_cnt    db 5
up_title   db 'OldOS System Updater', 0
up_cur     db 'Installed: OldOS v5.0 & Oldog v4.0', 0
up_avail   db 'Status: System is up to date!', 0
up_desc1   db 'Kernel 32-bit + OldFS v3.0 + Quick Control.', 0
up_desc2   db 'Click below to verify system integrity.', 0
up_desc3   db 'All system packages verified (100% OK).', 0
up_btn_dl  db 'Verify & Reinstall', 0
up_dl_msg  db 'Verifying system packages...', 0
up_rdy_msg db 'Verification complete! Ready to restart.', 0
up_btn_rb  db 'Restart Now', 0
up_rb_msg  db 'Restarting OldOS in seconds: ', 0