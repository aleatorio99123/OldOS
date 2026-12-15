v2_draw_app_win:
    mov dword [r_x], 150
    mov dword [r_y], 90
    mov dword [r_w], 500
    mov dword [r_h], 390
    mov dword [r_rgb], 0x00F8FAFC
    call k_fill_rect

    mov dword [r_x], 150
    mov dword [r_y], 90
    mov dword [r_w], 500
    mov dword [r_h], 32
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect

    mov dword [r_x], 616
    mov dword [r_y], 96
    mov dword [r_w], 28
    mov dword [r_h], 24
    mov dword [r_rgb], 0x00DC2626
    call k_fill_rect
    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 626
    mov dword [t_py], 99
    mov esi, v2_btn_x
    call k_print_xy

    mov dword [t_px], 166
    mov dword [t_py], 98

    cmp byte [v2_app], 1
    je .t_note
    cmp byte [v2_app], 2
    je .t_calc
    cmp byte [v2_app], 4
    je .t_web
    cmp byte [v2_app], 5
    je .t_store
    cmp byte [v2_app], 6
    je .t_smusic
    cmp byte [v2_app], 7
    je .t_upd
    cmp byte [v2_app], 8
    je .t_paint
    cmp byte [v2_app], 9
    je .t_pong
    cmp byte [v2_app], 10
    je .t_fe
    cmp byte [v2_app], 11
    je .t_clock
    cmp byte [v2_app], 12
    je v2_draw_phone_win
    cmp byte [v2_app], 13
    je v2_draw_ide_win
    cmp byte [v2_app], 14
    je .t_task
    ret

.t_note:
    mov esi, v2_w1
    call k_print_xy
    jmp .body_note
.t_calc:
    mov esi, v2_w2
    call k_print_xy
    jmp .body_calc
.t_web:
    mov esi, v2_w3
    call k_print_xy
    jmp .body_web
.t_store:
    mov esi, v2_w4
    call k_print_xy
    jmp .body_store
.t_smusic:
    mov esi, v2_w5
    call k_print_xy
    jmp .body_smusic
.t_upd:
    mov esi, v2_w_upd
    call k_print_xy
    jmp v2_draw_updater_win
.t_paint:
    mov esi, v2_w_paint
    call k_print_xy
    jmp .body_paint
.t_pong:
    mov esi, v2_w_pong
    call k_print_xy
    jmp v2_draw_pong_win
.t_fe:
    mov esi, v2_w_fe
    call k_print_xy
    jmp v2_draw_fe_win
.t_clock:
    mov esi, v2_w_clock
    call k_print_xy
    jmp v2_draw_clock_win
.t_task:
    mov esi, v2_w_task
    call k_print_xy
    jmp v2_draw_task_win

.body_paint:
    mov dword [r_y], 134
    mov dword [r_w], 17
    mov dword [r_h], 26

    mov dword [r_x], 166
    mov dword [r_rgb], 0x000F172A
    call k_fill_rect
    mov dword [r_x], 184
    mov dword [r_rgb], 0x002563EB
    call k_fill_rect
    mov dword [r_x], 202
    mov dword [r_rgb], 0x00DC2626
    call k_fill_rect
    mov dword [r_x], 220
    mov dword [r_rgb], 0x0016A34A
    call k_fill_rect
    mov dword [r_x], 238
    mov dword [r_rgb], 0x00FACC15
    call k_fill_rect
    mov dword [r_x], 256
    mov dword [r_rgb], 0x009333EA
    call k_fill_rect
    mov dword [r_x], 274
    mov dword [r_rgb], 0x00EA580C
    call k_fill_rect
    mov dword [r_x], 292
    mov dword [r_rgb], 0x00FFFFFF
    call k_fill_rect

    mov dword [r_x], 314
    mov dword [r_w], 38
    mov dword [r_rgb], 0x00334155
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 325
    mov dword [t_py], 139
    mov esi, pt_sz_s
    cmp byte [paint_size], 8
    jne .chk_sz_l
    mov esi, pt_sz_m
.chk_sz_l:
    cmp byte [paint_size], 14
    jne .pr_sz
    mov esi, pt_sz_l
.pr_sz:
    call k_print_xy

    mov dword [r_x], 358
    mov dword [r_w], 56
    mov dword [r_rgb], 0x0016A34A
    call k_fill_rect
    mov dword [t_px], 370
    mov esi, pt_b_save
    call k_print_xy

    mov dword [r_x], 420
    mov dword [r_rgb], 0x000284C7
    call k_fill_rect
    mov dword [t_px], 432
    mov esi, pt_b_load
    call k_print_xy

    mov dword [r_x], 482
    mov dword [r_w], 52
    mov dword [r_rgb], 0x00EA580C
    call k_fill_rect
    mov dword [t_px], 496
    mov esi, pt_b_del
    call k_print_xy

    mov dword [r_x], 540
    mov dword [r_w], 76
    mov dword [r_rgb], 0x00475569
    call k_fill_rect
    mov dword [t_px], 558
    mov esi, pt_b_clr
    call k_print_xy

    cmp byte [art_fs_msg], 0
    je .draw_canvas
    mov dword [t_px], 170
    mov dword [t_py], 166
    cmp byte [art_fs_msg], 1
    je .pt_ok
    cmp byte [art_fs_msg], 2
    je .pt_ld
    cmp byte [art_fs_msg], 3
    je .pt_dl
    mov dword [t_fg_rgb], 0x00DC2626
    mov esi, oldfs_msg_err
    call k_print_xy
    jmp .draw_canvas
.pt_ok:
    mov dword [t_fg_rgb], 0x0016A34A
    mov esi, oldfs_msg_ok
    call k_print_xy
    jmp .draw_canvas
.pt_ld:
    mov dword [t_fg_rgb], 0x000284C7
    mov esi, oldfs_msg_ld
    call k_print_xy
    jmp .draw_canvas
.pt_dl:
    mov dword [t_fg_rgb], 0x00EA580C
    mov esi, oldfs_msg_del
    call k_print_xy

.draw_canvas:
    mov esi, [paint_buf_ptr]
    mov edi, 0x00200000 + (188 * 1600) + (170 * 2)
    mov ecx, 270
.pt_blt:
    push ecx
    push esi
    push edi
    mov ecx, 230
    rep movsd
    pop edi
    pop esi
    pop ecx
    add esi, 920
    add edi, 1600
    loop .pt_blt
    ret

.body_note:
    mov dword [r_x], 170
    mov dword [r_y], 134
    mov dword [r_w], 100
    mov dword [r_h], 26
    mov dword [r_rgb], 0x0016A34A
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 204
    mov dword [t_py], 139
    mov esi, v2_btn_save
    call k_print_xy

    mov dword [r_x], 280
    mov dword [r_rgb], 0x000284C7
    call k_fill_rect
    mov dword [t_px], 314
    mov esi, v2_btn_load
    call k_print_xy

    mov dword [r_x], 390
    mov dword [r_rgb], 0x00DC2626
    call k_fill_rect
    mov dword [t_px], 416
    mov esi, v2_btn_del
    call k_print_xy

    mov dword [r_x], 500
    mov dword [r_w], 130
    mov dword [r_rgb], 0x007C3AED
    call k_fill_rect
    mov dword [t_px], 536
    mov esi, v2_btn_lua
    call k_print_xy

    cmp byte [note_fs_msg], 0
    je .note_box
    mov dword [t_px], 170
    mov dword [t_py], 168
    cmp byte [note_fs_msg], 1
    je .nf_ok
    cmp byte [note_fs_msg], 2
    je .nf_ld
    cmp byte [note_fs_msg], 4
    je .nf_dl
    mov dword [t_fg_rgb], 0x00DC2626
    mov esi, oldfs_msg_err
    call k_print_xy
    jmp .note_box
.nf_ok:
    mov dword [t_fg_rgb], 0x0016A34A
    mov esi, oldfs_msg_ok
    call k_print_xy
    jmp .note_box
.nf_ld:
    mov dword [t_fg_rgb], 0x000284C7
    mov esi, oldfs_msg_ld
    call k_print_xy
    jmp .note_box
.nf_dl:
    mov dword [t_fg_rgb], 0x00EA580C
    mov esi, oldfs_msg_del
    call k_print_xy

.note_box:
    mov dword [r_x], 170
    mov dword [r_y], 192
    mov dword [r_w], 460
    mov dword [r_h], 260
    mov dword [r_rgb], 0x00FFFFFF
    call k_fill_rect

    mov dword [t_fg_rgb], 0x000F172A
    mov dword [t_px], 182
    mov dword [t_py], 204
    mov esi, v2_nbuf
    call k_print_xy
    ret

.body_calc:
    mov dword [r_x], 190
    mov dword [r_y], 136
    mov dword [r_w], 420
    mov dword [r_h], 48
    mov dword [r_rgb], 0x000F172A
    call k_fill_rect

    mov al, [calc_op]
    or al, al
    jz .no_op_sym
    mov dword [t_fg_rgb], 0x0038BDF8
    mov dword [t_px], 204
    mov dword [t_py], 152
    call k_putchar_xy
.no_op_sym:
    mov eax, [v2_cval]
    mov edi, num_tmp
    call k_int_to_str
    mov dword [t_fg_rgb], 0x004ADE80
    mov dword [t_px], 240
    mov dword [t_py], 152
    mov esi, num_tmp
    call k_print_xy

    mov dword [r_y], 198
    mov dword [r_w], 96
    mov dword [r_h], 56
    mov dword [r_rgb], 0x00334155
    mov dword [r_x], 190
    call k_fill_rect
    mov dword [r_x], 298
    call k_fill_rect
    mov dword [r_x], 406
    call k_fill_rect
    mov dword [r_rgb], 0x00EA580C
    mov dword [r_x], 514
    call k_fill_rect

    mov dword [r_y], 264
    mov dword [r_rgb], 0x00334155
    mov dword [r_x], 190
    call k_fill_rect
    mov dword [r_x], 298
    call k_fill_rect
    mov dword [r_x], 406
    call k_fill_rect
    mov dword [r_rgb], 0x00EA580C
    mov dword [r_x], 514
    call k_fill_rect

    mov dword [r_y], 330
    mov dword [r_rgb], 0x00334155
    mov dword [r_x], 190
    call k_fill_rect
    mov dword [r_x], 298
    call k_fill_rect
    mov dword [r_x], 406
    call k_fill_rect
    mov dword [r_rgb], 0x00EA580C
    mov dword [r_x], 514
    call k_fill_rect

    mov dword [r_y], 396
    mov dword [r_rgb], 0x00DC2626
    mov dword [r_x], 190
    call k_fill_rect
    mov dword [r_rgb], 0x00334155
    mov dword [r_x], 298
    call k_fill_rect
    mov dword [r_rgb], 0x0016A34A
    mov dword [r_x], 406
    call k_fill_rect
    mov dword [r_rgb], 0x00EA580C
    mov dword [r_x], 514
    call k_fill_rect

    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 232
    mov dword [t_py], 218
    mov esi, calc_r1
    call k_print_xy
    mov dword [t_px], 232
    mov dword [t_py], 284
    mov esi, calc_r2
    call k_print_xy
    mov dword [t_px], 232
    mov dword [t_py], 350
    mov esi, calc_r3
    call k_print_xy
    mov dword [t_px], 232
    mov dword [t_py], 416
    mov esi, calc_r4
    call k_print_xy
    ret

.body_web:
    mov dword [r_x], 170
    mov dword [r_y], 130
    mov dword [r_w], 125
    mov dword [r_h], 26
    mov dword [r_rgb], 0x002563EB
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 196
    mov dword [t_py], 135
    mov esi, v2_tab0
    call k_print_xy

    mov dword [r_x], 305
    mov dword [r_w], 145
    mov dword [r_rgb], 0x000284C7
    call k_fill_rect
    mov dword [t_px], 322
    mov esi, v2_tab1
    call k_print_xy

    mov dword [r_x], 460
    mov dword [r_w], 165
    mov dword [r_rgb], 0x007C3AED
    call k_fill_rect
    mov dword [t_px], 480
    mov esi, v2_tab2
    call k_print_xy

    mov dword [r_x], 170
    mov dword [r_y], 168
    mov dword [r_w], 460
    mov dword [r_h], 285
    mov dword [r_rgb], 0x00FFFFFF
    call k_fill_rect

    cmp byte [web_page], 1
    je .wp_1
    cmp byte [web_page], 2
    je .wp_2

    ; === OLDOOE SEARCH + DOODLE OLD-PAC ===
    mov dword [t_fg_rgb], 0x002563EB
    mov dword [t_px], 335
    mov dword [t_py], 188
    mov esi, oldooe_l1
    call k_print_xy
    mov dword [t_fg_rgb], 0x00DC2626
    mov dword [t_px], 343
    mov esi, oldooe_l2
    call k_print_xy
    mov dword [t_fg_rgb], 0x00EAB308
    mov dword [t_px], 351
    mov esi, oldooe_l3
    call k_print_xy
    mov dword [t_fg_rgb], 0x002563EB
    mov dword [t_px], 359
    mov esi, oldooe_l4
    call k_print_xy
    mov dword [t_fg_rgb], 0x0016A34A
    mov dword [t_px], 367
    mov esi, oldooe_l5
    call k_print_xy
    mov dword [t_fg_rgb], 0x00DC2626
    mov dword [t_px], 375
    mov esi, oldooe_l6
    call k_print_xy

    mov dword [r_x], 220
    mov dword [r_y], 216
    mov dword [r_w], 360
    mov dword [r_h], 28
    mov dword [r_rgb], 0x00E2E8F0
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00475569
    mov dword [t_px], 234
    mov dword [t_py], 223
    mov esi, oldooe_srch
    call k_print_xy

    mov dword [r_x], 220
    mov dword [r_y], 260
    mov dword [r_w], 360
    mov dword [r_h], 145
    mov dword [r_rgb], 0x000F172A
    call k_fill_rect

    mov dword [r_x], 242
    mov dword [r_y], 282
    mov dword [r_w], 22
    mov dword [r_h], 22
    mov dword [r_rgb], 0x00FACC15
    call k_fill_rect
    mov dword [r_x], 274
    mov dword [r_rgb], 0x00F43F5E
    call k_fill_rect

    mov dword [t_fg_rgb], 0x00FACC15
    mov dword [t_px], 308
    mov dword [t_py], 284
    mov esi, oldooe_dod_t
    call k_print_xy
    mov dword [t_fg_rgb], 0x00CBD5E1
    mov dword [t_px], 242
    mov dword [t_py], 316
    mov esi, oldooe_dod_d
    call k_print_xy

    mov dword [r_x], 310
    mov dword [r_y], 350
    mov dword [r_w], 180
    mov dword [r_h], 34
    mov dword [r_rgb], 0x00EAB308
    call k_fill_rect
    mov dword [t_fg_rgb], 0x000F172A
    mov dword [t_px], 348
    mov dword [t_py], 359
    mov esi, oldooe_btn
    call k_print_xy
    ret

.wp_1:
    mov dword [t_fg_rgb], 0x000284C7
    mov dword [t_px], 188
    mov dword [t_py], 188
    mov esi, v2_wp1_t
    call k_print_xy
    mov dword [t_fg_rgb], 0x00334155
    mov dword [t_px], 188
    mov dword [t_py], 224
    mov esi, v2_wp1_b
    call k_print_xy
    ret

.wp_2:
    mov dword [t_fg_rgb], 0x007C3AED
    mov dword [t_px], 188
    mov dword [t_py], 188
    mov esi, v2_wp2_t
    call k_print_xy
    mov dword [t_fg_rgb], 0x00334155
    mov dword [t_px], 188
    mov dword [t_py], 224
    mov esi, v2_wp2_b
    call k_print_xy
    mov dword [r_x], 188
    mov dword [r_y], 312
    mov dword [r_w], 230
    mov dword [r_h], 30
    mov dword [r_rgb], 0x00EA580C
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 204
    mov dword [t_py], 319
    mov esi, v2_wp2_l
    call k_print_xy
    ret

.body_store:
    mov dword [r_x], 170
    mov dword [r_y], 145
    mov dword [r_w], 460
    mov dword [r_h], 130
    mov dword [r_rgb], 0x00FFFFFF
    call k_fill_rect
    mov dword [t_fg_rgb], 0x000F172A
    mov dword [t_px], 190
    mov dword [t_py], 165
    mov esi, v2_st_t
    call k_print_xy
    mov dword [t_fg_rgb], 0x00475569
    mov dword [t_px], 190
    mov dword [t_py], 195
    mov esi, v2_st_d
    call k_print_xy

    mov dword [r_x], 470
    mov dword [r_y], 215
    mov dword [r_w], 130
    mov dword [r_h], 32
    mov dword [r_rgb], 0x0016A34A
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 505
    mov dword [t_py], 223
    cmp byte [smusic_installed], 1
    je .st_open_lbl
    mov esi, v2_st_b1
    call k_print_xy
    jmp .store_card2
.st_open_lbl:
    mov esi, v2_st_b2
    call k_print_xy

.store_card2:
    mov dword [r_x], 170
    mov dword [r_y], 288
    mov dword [r_w], 460
    mov dword [r_h], 125
    mov dword [r_rgb], 0x00FFFFFF
    call k_fill_rect
    mov dword [t_fg_rgb], 0x000F172A
    mov dword [t_px], 190
    mov dword [t_py], 306
    mov esi, v2_st2_t
    call k_print_xy
    mov dword [t_fg_rgb], 0x00475569
    mov dword [t_px], 190
    mov dword [t_py], 335
    mov esi, v2_st2_d
    call k_print_xy

    mov dword [r_x], 470
    mov dword [r_y], 355
    mov dword [r_w], 130
    mov dword [r_h], 32
    mov dword [r_rgb], 0x0016A34A
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 505
    mov dword [t_py], 363
    cmp byte [snake_installed], 1
    je .st2_open_lbl
    mov esi, v2_st_b1
    call k_print_xy
    ret
.st2_open_lbl:
    mov esi, v2_st_b2
    call k_print_xy
    ret

.body_smusic:
    mov dword [t_fg_rgb], 0x000F172A
    mov dword [t_px], 180
    mov dword [t_py], 140
    mov esi, v2_sm_h
    call k_print_xy

    mov dword [r_x], 180
    mov dword [r_w], 380
    mov dword [r_h], 32
    mov dword [r_rgb], 0x007C3AED

    mov dword [r_y], 175
    call k_fill_rect
    mov dword [r_y], 215
    call k_fill_rect
    mov dword [r_y], 255
    call k_fill_rect
    mov dword [r_y], 295
    call k_fill_rect
    mov dword [r_y], 335
    call k_fill_rect

    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 195
    mov dword [t_py], 183
    mov esi, v2_sm_1
    call k_print_xy
    mov dword [t_px], 195
    mov dword [t_py], 223
    mov esi, v2_sm_2
    call k_print_xy
    mov dword [t_px], 195
    mov dword [t_py], 263
    mov esi, v2_sm_3
    call k_print_xy
    mov dword [t_px], 195
    mov dword [t_py], 303
    mov esi, v2_sm_4
    call k_print_xy
    mov dword [t_px], 195
    mov dword [t_py], 343
    mov esi, v2_sm_5
    call k_print_xy
    ret

calc_op    db 0
calc_acc   dd 0
calc_new   db 1
calc_r1    db '7            8            9            /', 0
calc_r2    db '4            5            6            *', 0
calc_r3    db '1            2            3            -', 0
calc_r4    db 'C            0            =            +', 0
pt_sz_s    db 'S', 0
pt_sz_m    db 'M', 0
pt_sz_l    db 'B', 0
pt_b_clr   db 'Clear', 0
v2_w1      db 'OldNote Editor', 0
v2_w2      db 'OldCalc v2.0', 0
v2_w3      db 'OldWeb Browser', 0
v2_w4      db 'OldStore Market', 0
v2_w5      db 'Smusic Dog Old', 0
v2_w_upd   db 'OldOS Updater', 0
v2_w_paint db 'OldPaint Studio v3.0', 0
v2_w_pong  db 'OldPong Arcade', 0
v2_w_fe    db 'OldFE File Explorer', 0
v2_btn_del db 'Delete', 0
v2_tab0    db 'Home', 0
v2_tab1    db 'About OldOS', 0
v2_tab2    db 'Apps Store', 0
v2_web_t   db 'Welcome to OldWeb!', 0
v2_web_b   db 'Lightweight offline browser for OldOS v5.0.', 0
v2_wp1_t   db 'OldOS v5.0 Architecture', 0
v2_wp1_b   db 'Pure 32-bit x86 Assembly + VESA 800x600 RGB565.', 0
v2_wp2_t   db 'Download Apps on OldStore', 0
v2_wp2_b   db 'Get Smusic Dog Old with 5 classic melodies!', 0
v2_wp2_l   db 'Open OldStore Market', 0
v2_st_t    db 'Smusic Dog Old (v2.0)', 0
v2_st_d    db 'Classic 5-track PC Speaker music player.', 0
v2_st_b1   db 'Install', 0
v2_st_b2   db 'Open', 0
oldooe_l1    db 'O', 0
oldooe_l2    db 'l', 0
oldooe_l3    db 'd', 0
oldooe_l4    db 'o', 0
oldooe_l5    db 'o', 0
oldooe_l6    db 'e', 0
oldooe_srch  db 'Search OldOS Web or play Doodle below...', 0
oldooe_dod_t db 'Oldooe Doodle: OldPac Arcade!', 0
oldooe_dod_d db 'Eat yellow dots & dodge Blinky the Ghost!', 0
oldooe_btn   db 'Play OldPac!', 0
v2_st2_t     db 'OldSnake Arcade (v1.0)', 0
v2_st2_d     db 'Classic retro snake game for Oldog v5.0.', 0
v2_sm_h    db 'Select a track (or press keys 1 to 5):', 0
v2_sm_1    db '1. Ode to joy (Beethovem)', 0
v2_sm_2    db '2. Imperial March', 0
v2_sm_3    db '3. Arcade Theme', 0
v2_sm_4    db '4. Fur Elise (Beethovem)', 0
v2_sm_5    db '5. Tetris Korobeiniki', 0
