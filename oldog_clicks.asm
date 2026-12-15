v2_handle_click:
    mov byte [mclk], 0
    call mt_handle_taskbar_click
    jc v2_render_frame

    cmp dword [my], 569
    jl .chk_qs_panel
    cmp dword [my], 595
    jg .chk_qs_panel
    cmp dword [mx], 545
    jl .chk_qs_panel
    cmp dword [mx], 631
    jg .chk_qs_panel
    xor byte [qs_open], 1
    mov byte [v2_menu], 0
    jmp v2_render_frame

.chk_qs_panel:
    cmp byte [qs_open], 1
    jne .after_qs
    cmp dword [mx], 520
    jl .close_qs
    cmp dword [mx], 788
    jg .close_qs
    cmp dword [my], 310
    jl .close_qs
    cmp dword [my], 558
    jg .close_qs

    cmp dword [my], 350
    jl v2_render_frame
    cmp dword [my], 378
    jle .cycle_bright
    cmp dword [my], 386
    jl v2_render_frame
    cmp dword [my], 414
    jle .cycle_vol
    cmp dword [my], 422
    jl v2_render_frame
    cmp dword [my], 450
    jle .cycle_wall
    cmp dword [my], 458
    jl v2_render_frame
    cmp dword [my], 486
    jle .cycle_kb
    cmp dword [my], 502
    jl v2_render_frame
    cmp dword [my], 534
    jle .qs_sleep
    jmp v2_render_frame

.cycle_bright:
    inc byte [gfx_bright_lvl]
    and byte [gfx_bright_lvl], 3
    jmp v2_render_frame
.cycle_vol:
    inc byte [snd_vol_lvl]
    and byte [snd_vol_lvl], 3
    mov ax, 1200
    mov edx, 80
    call k_tone_ms
    jmp v2_render_frame
.cycle_wall:
    inc byte [gfx_wall_theme]
    cmp byte [gfx_wall_theme], 4
    jb v2_render_frame
    mov byte [gfx_wall_theme], 0
    jmp v2_render_frame
.cycle_kb:
    xor byte [key_layout_pt], 1
    jmp v2_render_frame
.qs_sleep:
    cmp dword [mx], 654
    jge v2_do_screensaver
    mov byte [qs_open], 0
    call k_system_suspend
    jmp v2_render_frame
.close_qs:
    mov byte [qs_open], 0
.after_qs:

    cmp byte [v2_app], 3
    je .chk_exit_dlg

    cmp dword [mx], 84
    ja .chk_open_menu
    cmp dword [my], 564
    jb .chk_open_menu
    xor byte [v2_menu], 1
    mov byte [qs_open], 0
    jmp v2_render_frame

.chk_open_menu:
    cmp byte [v2_menu], 1
    jne .chk_close_win

    mov byte [v2_menu], 0
    cmp dword [mx], 8
    jb .chk_close_win
    cmp dword [mx], 188
    ja .chk_close_win
    cmp dword [my], 344
    jb .chk_close_win
    cmp dword [my], 560
    ja .chk_close_win

    cmp dword [my], 382
    jb .open_note
    cmp dword [my], 416
    jb .open_calc
    cmp dword [my], 450
    jb .open_web
    cmp dword [my], 484
    jb .open_store
    cmp dword [my], 518
    jb .menu_sleep
    mov byte [v2_app], 3
    jmp v2_render_frame

.menu_sleep:
    call k_system_suspend
    jmp v2_render_frame

.chk_close_win:
    cmp byte [v2_app], 0
    je .chk_desktop_icons

    cmp dword [mx], 616
    jb .chk_note_btns
    cmp dword [mx], 644
    ja .chk_note_btns
    cmp dword [my], 96
    jb .chk_note_btns
    cmp dword [my], 120
    ja .chk_note_btns
    call mt_close_active
    jmp v2_render_frame

.chk_note_btns:
    cmp byte [v2_app], 1
    jne .chk_calc_clicks
    cmp dword [my], 134
    jb .chk_desktop_icons
    cmp dword [my], 160
    ja .chk_desktop_icons
    cmp dword [mx], 170
    jb .chk_desktop_icons
    cmp dword [mx], 270
    jbe .do_note_save
    cmp dword [mx], 280
    jb .chk_desktop_icons
    cmp dword [mx], 380
    jbe .do_note_load
    cmp dword [mx], 390
    jb .chk_desktop_icons
    cmp dword [mx], 490
    jbe .do_note_del
    cmp dword [mx], 500
    jb .chk_desktop_icons
    cmp dword [mx], 630
    jbe .do_note_lua
    jmp .chk_desktop_icons
.do_note_lua:
    call v2_run_lua_script
    jmp v2_loop

.do_note_save:
    call oldfs_save_note
    cmp byte [oldfs_status], 0
    jne .note_fs_err
    mov byte [note_fs_msg], 1
    jmp v2_render_frame
.do_note_load:
    call oldfs_load_note
    cmp byte [oldfs_status], 0
    jne .note_fs_err
    mov byte [note_fs_msg], 2
    jmp v2_render_frame
.do_note_del:
    call oldfs_delete_note
    cmp byte [oldfs_status], 0
    jne .note_fs_err
    mov byte [note_fs_msg], 4
    jmp v2_render_frame
.note_fs_err:
    mov byte [note_fs_msg], 3
    jmp v2_render_frame

.chk_calc_clicks:
    cmp byte [v2_app], 2
    jne .chk_inside_window

    cmp dword [mx], 190
    jb .chk_desktop_icons
    cmp dword [mx], 610
    ja .chk_desktop_icons
    cmp dword [my], 198
    jb .chk_desktop_icons
    cmp dword [my], 452
    ja .chk_desktop_icons

    xor ecx, ecx
    cmp dword [mx], 286
    jbe .cc_col_ok
    inc ecx
    cmp dword [mx], 394
    jbe .cc_col_ok
    inc ecx
    cmp dword [mx], 502
    jbe .cc_col_ok
    inc ecx
.cc_col_ok:
    xor edx, edx
    cmp dword [my], 254
    jbe .cc_row_ok
    inc edx
    cmp dword [my], 320
    jbe .cc_row_ok
    inc edx
    cmp dword [my], 386
    jbe .cc_row_ok
    inc edx
.cc_row_ok:
    shl edx, 2
    add edx, ecx
    mov al, [calc_grid_map + edx]
    cmp al, 'C'
    je .cc_clear
    cmp al, '='
    je .cc_equal
    cmp al, '+'
    je .cc_set_op
    cmp al, '-'
    je .cc_set_op
    cmp al, '*'
    je .cc_set_op
    cmp al, '/'
    je .cc_set_op

    sub al, '0'
    movzx ebx, al
    cmp byte [calc_new], 1
    jne .cc_append
    mov dword [v2_cval], 0
    mov byte [calc_new], 0
.cc_append:
    mov eax, [v2_cval]
    imul eax, 10
    add eax, ebx
    mov [v2_cval], eax
    jmp v2_render_frame

.cc_clear:
    mov dword [v2_cval], 0
    mov dword [calc_acc], 0
    mov byte [calc_op], 0
    mov byte [calc_new], 1
    jmp v2_render_frame

.cc_set_op:
    mov [calc_op], al
    mov eax, [v2_cval]
    mov [calc_acc], eax
    mov byte [calc_new], 1
    jmp v2_render_frame

.cc_equal:
    mov bl, [calc_op]
    or bl, bl
    jz v2_render_frame
    mov eax, [calc_acc]
    mov ecx, [v2_cval]
    cmp bl, '+'
    je .op_add
    cmp bl, '-'
    je .op_sub
    cmp bl, '*'
    je .op_mul
    or ecx, ecx
    jnz .do_div
    xor eax, eax
    jmp .op_done
.do_div:
    xor edx, edx
    div ecx
    jmp .op_done
.op_add:
    add eax, ecx
    jmp .op_done
.op_sub:
    sub eax, ecx
    jmp .op_done
.op_mul:
    imul eax, ecx
.op_done:
    mov [v2_cval], eax
    mov byte [calc_op], 0
    mov byte [calc_new], 1
    jmp v2_render_frame

.chk_inside_window:
    cmp byte [v2_app], 4
    jne .chk_store_clicks

    cmp dword [my], 124
    jb .chk_desktop_icons
    cmp dword [my], 162
    ja .chk_web_page_link

    cmp dword [mx], 150
    jb .chk_desktop_icons
    cmp dword [mx], 280
    jb .set_wp0
    cmp dword [mx], 440
    jb .set_wp1
    cmp dword [mx], 650
    ja .chk_desktop_icons
    mov byte [web_page], 2
    jmp v2_render_frame
.set_wp0:
    mov byte [web_page], 0
    jmp v2_render_frame
.set_wp1:
    mov byte [web_page], 1
    jmp v2_render_frame

.chk_web_page_link:
    cmp byte [web_page], 0
    jne .chk_wp2_link
    cmp dword [mx], 310
    jb .chk_desktop_icons
    cmp dword [mx], 490
    ja .chk_desktop_icons
    cmp dword [my], 350
    jb .chk_desktop_icons
    cmp dword [my], 384
    ja .chk_desktop_icons
    jmp v2_run_oldpac

.chk_wp2_link:
    cmp dword [mx], 165
    jb .chk_desktop_icons
    cmp dword [mx], 600
    ja .chk_desktop_icons
    cmp dword [my], 310
    jb .chk_desktop_icons
    cmp dword [my], 345
    ja .chk_desktop_icons
    mov al, 5
    call mt_open_app
    jmp v2_render_frame

.chk_store_clicks:
    cmp byte [v2_app], 5
    jne .chk_smusic_clicks

    cmp dword [mx], 465
    jb .chk_desktop_icons
    cmp dword [mx], 605
    ja .chk_desktop_icons

    cmp dword [my], 212
    jb .chk_desktop_icons
    cmp dword [my], 250
    jbe .st_card1_click

    cmp dword [my], 355
    jb .chk_desktop_icons
    cmp dword [my], 390
    ja .chk_desktop_icons

    cmp byte [snake_installed], 1
    je v2_run_snake
    mov byte [snake_installed], 1
    mov ax, 1046
    mov edx, 120
    call k_tone_ms
    jmp v2_render_frame

.st_card1_click:
    cmp byte [smusic_installed], 1
    je .open_smusic
    mov byte [smusic_installed], 1
    mov ax, 1000
    mov edx, 120
    call k_tone_ms
    jmp v2_render_frame

.chk_smusic_clicks:
    cmp byte [v2_app], 6
    jne .chk_updater_clicks

    cmp dword [mx], 180
    jb .chk_desktop_icons
    cmp dword [mx], 560
    ja .chk_desktop_icons

    cmp dword [my], 175
    jb .chk_desktop_icons
    cmp dword [my], 207
    jbe v2_play_s1
    cmp dword [my], 215
    jb .chk_desktop_icons
    cmp dword [my], 247
    jbe v2_play_s2
    cmp dword [my], 255
    jb .chk_desktop_icons
    cmp dword [my], 287
    jbe v2_play_s3
    cmp dword [my], 295
    jb .chk_desktop_icons
    cmp dword [my], 327
    jbe v2_play_s4
    cmp dword [my], 335
    jb .chk_desktop_icons
    cmp dword [my], 367
    jbe v2_play_s5
    jmp .chk_desktop_icons

.chk_updater_clicks:
    cmp byte [v2_app], 7
    jne .chk_paint_clicks

    cmp dword [mx], 235
    jb .chk_desktop_icons
    cmp dword [mx], 565
    ja .chk_desktop_icons
    cmp dword [my], 265
    jb .chk_desktop_icons
    cmp dword [my], 320
    ja .chk_desktop_icons
.upd_btn_hit:
    cmp byte [upd_state], 2
    je .upd_do_rb
    mov byte [upd_state], 1
    mov dword [upd_prog], 0
    jmp v2_render_frame
.upd_do_rb:
    mov byte [upd_state], 3
    mov byte [upd_cnt], 5
    jmp v2_render_frame
.chk_paint_clicks:
    cmp byte [v2_app], 8
    jne .chk_fe_clicks

    cmp dword [my], 134
    jb .chk_paint_canvas
    cmp dword [my], 160
    ja .chk_paint_canvas

    cmp dword [mx], 166
    jb .chk_desktop_icons
    cmp dword [mx], 183
    jbe .pt_c0
    cmp dword [mx], 201
    jbe .pt_c1
    cmp dword [mx], 219
    jbe .pt_c2
    cmp dword [mx], 237
    jbe .pt_c3
    cmp dword [mx], 255
    jbe .pt_c4
    cmp dword [mx], 273
    jbe .pt_c5
    cmp dword [mx], 291
    jbe .pt_c6
    cmp dword [mx], 309
    jbe .pt_c7

    cmp dword [mx], 314
    jb .chk_desktop_icons
    cmp dword [mx], 352
    jbe .pt_sz_cycle

    cmp dword [mx], 358
    jb .chk_desktop_icons
    cmp dword [mx], 414
    jbe .pt_save
    cmp dword [mx], 420
    jb .chk_desktop_icons
    cmp dword [mx], 476
    jbe .pt_load
    cmp dword [mx], 482
    jb .chk_desktop_icons
    cmp dword [mx], 534
    jbe .pt_del
    cmp dword [mx], 540
    jb .chk_desktop_icons
    cmp dword [mx], 616
    ja .chk_desktop_icons
    call v2_init_paint
    jmp v2_render_frame

.pt_sz_cycle:
    cmp byte [paint_size], 4
    je .set_m
    cmp byte [paint_size], 8
    je .set_l
    mov byte [paint_size], 4
    jmp v2_render_frame
.set_m:
    mov byte [paint_size], 8
    jmp v2_render_frame
.set_l:
    mov byte [paint_size], 14
    jmp v2_render_frame

.pt_save:
    call oldfs_save_art
    cmp byte [oldfs_status], 0
    jne .pt_err
    mov byte [art_fs_msg], 1
    jmp v2_render_frame
.pt_load:
    call oldfs_load_art
    cmp byte [oldfs_status], 0
    jne .pt_err
    mov byte [art_fs_msg], 2
    jmp v2_render_frame
.pt_del:
    call oldfs_delete_art
    cmp byte [oldfs_status], 0
    jne .pt_err
    mov byte [art_fs_msg], 3
    jmp v2_render_frame
.pt_err:
    mov byte [art_fs_msg], 4
    jmp v2_render_frame

.pt_c0: mov word [paint_col], 0x0000
        jmp v2_render_frame
.pt_c1: mov word [paint_col], 0x001F
        jmp v2_render_frame
.pt_c2: mov word [paint_col], 0xF800
        jmp v2_render_frame
.pt_c3: mov word [paint_col], 0x07E0
        jmp v2_render_frame
.pt_c4: mov word [paint_col], 0xFFE0
        jmp v2_render_frame
.pt_c5: mov word [paint_col], 0x901C
        jmp v2_render_frame
.pt_c6: mov word [paint_col], 0xEAC0
        jmp v2_render_frame
.pt_c7: mov word [paint_col], 0xFFFF
        jmp v2_render_frame

.chk_paint_canvas:
    call v2_paint_brush
    jmp v2_render_frame

.chk_fe_clicks:
    cmp byte [v2_app], 10
    je .do_fe_clk
    cmp byte [v2_app], 11
    je .do_clk_win
    cmp byte [v2_app], 12
    je .do_ph_win
    cmp byte [v2_app], 13
    je .do_ide_win
    cmp byte [v2_app], 12
    jne .chk_desktop_icons
    call tsk_handle_click
    jmp v2_render_frame
.do_clk_win:
    call clk_handle_click
    jmp v2_render_frame
.do_ph_win:
    call ph_handle_click
    jmp v2_render_frame
.do_ide_win:
    call ide_handle_click
    jmp v2_render_frame
.do_fe_clk:

    cmp dword [my], 156
    jb .chk_fe_ref
    cmp dword [my], 178
    ja .chk_fe_rows
    cmp dword [mx], 170
    jb .chk_fe_rows
    cmp dword [mx], 340
    jbe .fe_next_nslot
    cmp dword [mx], 355
    jb .chk_fe_rows
    cmp dword [mx], 525
    jbe .fe_next_aslot
    jmp .chk_fe_rows

.fe_next_nslot:
    inc byte [oldfs_note_slot]
    and byte [oldfs_note_slot], 3
    call v2_scan_oldfs_files
    jmp v2_render_frame

.fe_next_aslot:
    inc byte [oldfs_art_slot]
    cmp byte [oldfs_art_slot], 3
    jb .fe_as_ok
    mov byte [oldfs_art_slot], 0
.fe_as_ok:
    call v2_scan_oldfs_files
    jmp v2_render_frame

.chk_fe_ref:
    cmp dword [my], 128
    jb .chk_desktop_icons
    cmp dword [my], 152
    ja .chk_fe_rows
    cmp dword [mx], 545
    jb .chk_desktop_icons
    cmp dword [mx], 635
    ja .chk_desktop_icons
    call v2_scan_oldfs_files
    jmp v2_render_frame

.chk_fe_rows:
    cmp byte [fe_has_note], 1
    jne .chk_fe_r2
    cmp dword [my], 188
    jb .chk_fe_r2
    cmp dword [my], 216
    ja .chk_fe_r2
    cmp dword [mx], 460
    jb .chk_fe_r2
    cmp dword [mx], 535
    jbe .fe_open_note
    cmp dword [mx], 545
    jb .chk_fe_r2
    cmp dword [mx], 615
    jbe .fe_del_note

.chk_fe_r2:
    cmp byte [fe_has_paint], 1
    jne .chk_desktop_icons
    cmp dword [my], 248
    jb .chk_desktop_icons
    cmp dword [my], 276
    ja .chk_desktop_icons
    cmp dword [mx], 460
    jb .chk_desktop_icons
    cmp dword [mx], 535
    jbe .fe_open_paint
    cmp dword [mx], 545
    jb .chk_desktop_icons
    cmp dword [mx], 615
    jbe .fe_del_paint
    jmp .chk_desktop_icons

.fe_open_note:
    call oldfs_load_note
    mov byte [note_fs_msg], 2
    mov al, 1
    call mt_open_app
    jmp v2_render_frame
.fe_del_note:
    call oldfs_delete_note
    call v2_scan_oldfs_files
    jmp v2_render_frame
.fe_open_paint:
    call oldfs_load_art
    mov byte [art_fs_msg], 2
    mov al, 8
    call mt_open_app
    jmp v2_render_frame
.fe_del_paint:
    call oldfs_delete_art
    call v2_scan_oldfs_files
    jmp v2_render_frame

.chk_desktop_icons:
    cmp dword [mx], 96
    jb .col1_icons
    cmp dword [mx], 152
    ja v2_render_frame
    cmp dword [my], 24
    jb v2_render_frame
    cmp dword [my], 94
    jb .open_upd
    cmp dword [my], 104
    jb v2_render_frame
    cmp dword [my], 174
    jb .open_paint
    cmp dword [my], 184
    jb v2_render_frame
    cmp dword [my], 254
    jb .open_pong
    cmp dword [my], 264
    jb v2_render_frame
    cmp dword [my], 334
    jbe .open_fe_app
    cmp dword [my], 344
    jb v2_render_frame
    cmp dword [my], 414
    ja v2_render_frame
    mov al, 11
    call mt_open_app
    jmp v2_render_frame
.open_fe_app:
    call v2_scan_oldfs_files
    mov al, 10
    call mt_open_app
    jmp v2_render_frame

.open_upd:
    mov byte [upd_state], 0
    mov al, 7
    call mt_open_app
    jmp v2_render_frame
.open_paint:
    mov al, 8
    call mt_open_app
    jmp v2_render_frame
.open_pong:
    call v2_init_pong
    mov al, 9
    call mt_open_app
    jmp v2_render_frame

.col1_icons:
    cmp dword [mx], 20
    jb v2_render_frame
    cmp dword [mx], 80
    ja v2_render_frame
    cmp dword [my], 24
    jb v2_render_frame
    cmp dword [my], 94
    jb .open_note
    cmp dword [my], 104
    jb v2_render_frame
    cmp dword [my], 174
    jb .open_calc
    cmp dword [my], 184
    jb v2_render_frame
    cmp dword [my], 254
    jb .open_web
    cmp dword [my], 264
    jb v2_render_frame
    cmp dword [my], 334
    jb .open_store
    cmp dword [my], 344
    jb v2_render_frame
    cmp dword [my], 414
    jbe .chk_sm_inst
    cmp dword [my], 424
    jb v2_render_frame
    cmp dword [my], 486
    jbe .open_ph_mt
    cmp dword [my], 496
    jb v2_render_frame
    cmp dword [my], 558
    jbe .open_ide_mt
    jmp v2_render_frame
.open_ph_mt:
    mov al, 12
    call mt_open_app
    jmp v2_render_frame
.open_ide_mt:
    mov al, 13
    call mt_open_app
    jmp v2_render_frame
    jmp v2_render_frame
.chk_sm_inst:
    cmp byte [smusic_installed], 1
    jne v2_render_frame
.open_smusic:
    mov al, 6
    call mt_open_app
    jmp v2_render_frame

.open_note:
    mov al, 1
    call mt_open_app
    jmp v2_render_frame
.open_calc:
    mov al, 2
    call mt_open_app
    jmp v2_render_frame
.open_web:
    mov al, 4
    call mt_open_app
    jmp v2_render_frame
.open_store:
    mov al, 5
    call mt_open_app
    jmp v2_render_frame

.chk_exit_dlg:
    cmp dword [mx], 528
    jb .chk_exit_btns
    cmp dword [mx], 552
    ja .chk_exit_btns
    cmp dword [my], 185
    jb .chk_exit_btns
    cmp dword [my], 207
    ja .chk_exit_btns
    call mt_close_active
    jmp v2_render_frame

.chk_exit_btns:
    cmp dword [mx], 280
    jb v2_render_frame
    cmp dword [mx], 520
    ja v2_render_frame

    cmp dword [my], 236
    jb v2_render_frame
    cmp dword [my], 264
    jbe k_real_poweroff

    cmp dword [my], 274
    jb v2_render_frame
    cmp dword [my], 302
    jbe cmd_reboot

    cmp dword [my], 312
    jb v2_render_frame
    cmp dword [my], 340
    jbe start_shell32
    jmp v2_render_frame

calc_grid_map db '7','8','9','/','4','5','6','*','1','2','3','-','C','0','=','+'
