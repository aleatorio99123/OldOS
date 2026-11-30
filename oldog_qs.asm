v2_draw_qs_panel:
    mov dword [r_x], 524
    mov dword [r_y], 314
    mov dword [r_w], 268
    mov dword [r_h], 248
    mov dword [r_rgb], 0x00020617
    call k_fill_rect

    mov dword [r_x], 520
    mov dword [r_y], 310
    mov dword [r_w], 268
    mov dword [r_h], 248
    mov dword [r_rgb], 0x000F172A
    call k_fill_rect

    mov dword [r_x], 520
    mov dword [r_y], 310
    mov dword [r_w], 268
    mov dword [r_h], 4
    mov dword [r_rgb], 0x0038BDF8
    call k_fill_rect

    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 536
    mov dword [t_py], 322
    mov esi, qs_title
    call k_print_xy

    mov dword [r_x], 534
    mov dword [r_y], 350
    mov dword [r_w], 240
    mov dword [r_h], 28
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FACC15
    mov dword [t_px], 544
    mov dword [t_py], 356
    mov esi, qs_br_0
    cmp byte [gfx_bright_lvl], 1
    jne .b2
    mov esi, qs_br_1
.b2: cmp byte [gfx_bright_lvl], 2
    jne .b3
    mov esi, qs_br_2
.b3: cmp byte [gfx_bright_lvl], 3
    jne .b_pr
    mov esi, qs_br_3
.b_pr:
    call k_print_xy

    mov dword [r_x], 534
    mov dword [r_y], 386
    mov dword [r_w], 240
    mov dword [r_h], 28
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect
    mov dword [t_fg_rgb], 0x004ADE80
    mov dword [t_px], 544
    mov dword [t_py], 392
    mov esi, qs_vl_0
    cmp byte [snd_vol_lvl], 1
    jne .v2
    mov esi, qs_vl_1
.v2: cmp byte [snd_vol_lvl], 2
    jne .v3
    mov esi, qs_vl_2
.v3: cmp byte [snd_vol_lvl], 3
    jne .v_pr
    mov esi, qs_vl_3
.v_pr:
    call k_print_xy

    mov dword [r_x], 534
    mov dword [r_y], 422
    mov dword [r_w], 240
    mov dword [r_h], 28
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect
    mov dword [t_fg_rgb], 0x0038BDF8
    mov dword [t_px], 544
    mov dword [t_py], 428
    mov esi, qs_wl_0
    cmp byte [gfx_wall_theme], 1
    jne .w2
    mov esi, qs_wl_1
.w2: cmp byte [gfx_wall_theme], 2
    jne .w_pr
    mov esi, qs_wl_2
.w_pr:
    call k_print_xy

    mov dword [r_x], 534
    mov dword [r_y], 458
    mov dword [r_w], 240
    mov dword [r_h], 28
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00F472B6
    mov dword [t_px], 544
    mov dword [t_py], 464
    mov esi, qs_kb_en
    cmp byte [key_layout_pt], 1
    jne .kb_pr
    mov esi, qs_kb_pt
.kb_pr:
    call k_print_xy

    mov dword [r_x], 534
    mov dword [r_y], 502
    mov dword [r_w], 240
    mov dword [r_h], 32
    mov dword [r_rgb], 0x002563EB
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 584
    mov dword [t_py], 510
    mov esi, qs_slp_lbl
    call k_print_xy
    ret

v2_do_suspend:
    mov byte [qs_open], 0
    mov byte [v2_menu], 0
    call k_system_suspend
    jmp v2_render_frame

qs_open    db 0
qs_btn_lbl db 'Control / Quick Settings', 0
qs_title   db 'Quick Control Center', 0
qs_br_0    db 'Brightness: 100%', 0
qs_br_1    db 'Brightness: 75%', 0
qs_br_2    db 'Brightness: 50%', 0
qs_br_3    db 'Brightness: 25%', 0
qs_vl_0    db 'Sound: Normal (100%)', 0
qs_vl_1    db 'Sound: Crisp (Short)', 0
qs_vl_2    db 'Sound: Deep (Bass)', 0
qs_vl_3    db 'Sound: Muted', 0
qs_wl_0    db 'Theme: Classic Blue', 0
qs_wl_1    db 'Theme: Dark Cyber', 0
qs_wl_2    db 'Theme: Sunset Glow', 0
qs_kb_en   db 'Keyboard: EN-US (Default)', 0
qs_kb_pt   db 'Keyboard: PT-BR ABNT2', 0
qs_slp_lbl db 'Suspend / Sleep', 0
