; === OldProgramming v2.0 - Multitasking VS Code IDE (ID 13) ===

v2_draw_ide_win:
    cmp byte [ide_inited], 1
    je .ide_paint
    mov byte [ide_inited], 1
    mov esi, ide_sample
    mov edi, ide_buf
    mov ecx, 68
    rep movsb
    mov dword [ide_len], 67

.ide_paint:
    mov dword [r_x], 130
    mov dword [r_y], 70
    mov dword [r_w], 540
    mov dword [r_h], 450
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect

    mov dword [r_x], 132
    mov dword [r_y], 72
    mov dword [r_w], 536
    mov dword [r_h], 28
    mov dword [r_rgb], 0x000F172A
    call k_fill_rect

    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x0038BDF8
    mov dword [t_px], 146
    mov dword [t_py], 78
    mov esi, ide_title
    call k_print_xy

    mov dword [r_x], 638
    mov dword [r_y], 75
    mov dword [r_w], 26
    mov dword [r_h], 22
    mov dword [r_rgb], 0x00DC2626
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 647
    mov dword [t_py], 78
    mov esi, v2_btn_x
    call k_print_xy

    mov dword [r_x], 144
    mov dword [r_y], 108
    mov dword [r_w], 108
    mov dword [r_h], 26
    mov dword [r_rgb], 0x0016A34A
    call k_fill_rect
    mov dword [t_px], 164
    mov dword [t_py], 113
    mov esi, ide_b_run
    call k_print_xy

    mov dword [r_x], 260
    mov dword [r_w], 80
    mov dword [r_rgb], 0x00475569
    call k_fill_rect
    mov dword [t_px], 280
    mov esi, ide_b_clr
    call k_print_xy

    mov dword [r_x], 348
    mov dword [r_w], 104
    mov dword [r_rgb], 0x002563EB
    call k_fill_rect
    mov dword [t_px], 366
    mov esi, ide_b_lua
    call k_print_xy

    mov dword [r_x], 460
    mov dword [r_w], 104
    mov dword [r_rgb], 0x007C3AED
    call k_fill_rect
    mov dword [t_px], 482
    mov esi, ide_b_bf
    call k_print_xy

    mov dword [r_x], 144
    mov dword [r_y], 142
    mov dword [r_w], 512
    mov dword [r_h], 220
    mov dword [r_rgb], 0x000F172A
    call k_fill_rect

    mov dword [t_fg_rgb], 0x00F8FAFC
    mov dword [t_px], 156
    mov dword [t_py], 152
    mov esi, ide_buf
.ide_draw_txt:
    mov al, [esi]
    test al, al
    jz .ide_draw_cur
    cmp al, 10
    jne .ide_pr_ch
    mov dword [t_px], 156
    add dword [t_py], 18
    inc esi
    jmp .ide_draw_txt
.ide_pr_ch:
    push esi
    call k_putchar_xy
    pop esi
    add dword [t_px], 8
    cmp dword [t_px], 640
    jl .ide_nxt_ch
    mov dword [t_px], 156
    add dword [t_py], 18
.ide_nxt_ch:
    inc esi
    jmp .ide_draw_txt

.ide_draw_cur:
    mov al, '_'
    mov dword [t_fg_rgb], 0x0038BDF8
    call k_putchar_xy

    mov dword [r_x], 144
    mov dword [r_y], 372
    mov dword [r_w], 512
    mov dword [r_h], 22
    mov dword [r_rgb], 0x00334155
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00E2E8F0
    mov dword [t_px], 154
    mov dword [t_py], 375
    mov esi, ide_term_hdr
    call k_print_xy

    mov dword [r_x], 144
    mov dword [r_y], 394
    mov dword [r_w], 512
    mov dword [r_h], 114
    mov dword [r_rgb], 0x00090D16
    call k_fill_rect

    mov dword [t_fg_rgb], 0x004ADE80
    mov dword [t_px], 156
    mov dword [t_py], 406
    mov esi, ide_out_buf
    call k_print_xy
    ret
ide_handle_key:
    cmp al, 0x1C
    jne .ik_bksp
    mov ecx, [ide_len]
    cmp ecx, 500
    jge .ik_done
    mov byte [ide_buf + ecx], 10
    inc ecx
    mov [ide_len], ecx
    mov byte [ide_buf + ecx], 0
    ret
.ik_bksp:
    cmp al, 0x0E
    jne .ik_char
    mov ecx, [ide_len]
    or ecx, ecx
    jz .ik_done
    dec ecx
    mov [ide_len], ecx
    mov byte [ide_buf + ecx], 0
    ret
.ik_char:
    cmp al, 57
    ja .ik_done
    movzx ebx, al
    mov dl, [ide_sc_lo + ebx]
    cmp byte [key_shift], 1
    jne .ik_caps
    mov dl, [ide_sc_hi + ebx]
    jmp .ik_put
.ik_caps:
    cmp byte [key_caps], 1
    jne .ik_put
    cmp dl, 'a'
    jb .ik_put
    cmp dl, 'z'
    ja .ik_put
    sub dl, 32
.ik_put:
    test dl, dl
    jz .ik_done
    mov ecx, [ide_len]
    cmp ecx, 500
    jge .ik_done
    mov [ide_buf + ecx], dl
    inc ecx
    mov [ide_len], ecx
    mov byte [ide_buf + ecx], 0
.ik_done:
    ret

ide_handle_click:
    cmp dword [mx], 638
    jl .chk_ide_bar
    cmp dword [mx], 664
    jg .chk_ide_bar
    cmp dword [my], 75
    jl .chk_ide_bar
    cmp dword [my], 97
    jg .chk_ide_bar
    call mt_close_active
    ret
.chk_ide_bar:
    cmp dword [my], 108
    jl .ide_ck_done
    cmp dword [my], 134
    jg .ide_ck_done
    cmp dword [mx], 144
    jl .ide_ck_done
    cmp dword [mx], 252
    jle .ide_exec
    cmp dword [mx], 260
    jl .ide_ck_done
    cmp dword [mx], 340
    jle .ide_clear
    cmp dword [mx], 348
    jl .ide_ck_done
    cmp dword [mx], 452
    jle .ide_load_lua
    cmp dword [mx], 460
    jl .ide_ck_done
    cmp dword [mx], 564
    jle .ide_load_bf
.ide_ck_done:
    ret
.ide_clear:
    mov dword [ide_len], 0
    mov byte [ide_buf], 0
    mov byte [ide_out_buf], 0
    ret
.ide_load_lua:
    mov esi, ide_sample
    mov edi, ide_buf
    mov ecx, 68
    rep movsb
    mov dword [ide_len], 67
    ret
.ide_load_bf:
    mov esi, ide_bf_sample
    mov edi, ide_buf
    mov ecx, 66
    rep movsb
    mov dword [ide_len], 65
    ret
.ide_exec:
    mov esi, ide_buf
    mov edi, v2_nbuf
    mov ecx, 250
    rep movsb
    mov al, [ide_buf]
    cmp al, '+'
    je .run_bf_ide
    cmp al, '-'
    je .run_bf_ide
    cmp al, '>'
    je .run_bf_ide
    cmp al, '<'
    je .run_bf_ide
    cmp al, '['
    je .run_bf_ide
    call v2_run_lua_script
    mov esi, ide_lua_done
    mov edi, ide_out_buf
    mov ecx, 42
    rep movsb
    ret
.run_bf_ide:
    call v2_run_brainfuck
    mov esi, bf_out
    mov edi, ide_out_buf
    mov ecx, 60
    rep movsb
    ret

ide_inited    db 0
ide_len       dd 0
ide_buf       times 512 db 0
ide_out_buf   db 'Ready. Write Lua or Brainfuck and click Run!', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
ide_title     db 'OldProgramming v2.0 - VS Code IDE (Lua & BF)', 0
ide_b_run     db 'Run Code', 0
ide_b_clr     db 'Clear', 0
ide_b_lua     db 'Sample Lua', 0
ide_b_bf      db 'Sample BF', 0
ide_term_hdr  db 'TERMINAL / OUTPUT (VS Code Style)', 0
ide_lua_done  db '> OldLua script executed successfully!', 0
ide_sample    db '-- Multi-line Lua script', 10, 'intercom()', 10, 'beep(880,150)', 10, 'set_theme(1)', 10, 0
ide_bf_sample db '++++++++[>+++++++++<-]>.+.---------------------------------------.', 0
v2_i_ide      db 'OldCode', 0
ide_ico_txt   db '</>', 0
ide_sc_lo     db 0,0,'1','2','3','4','5','6','7','8','9','0','-','=',0,0,'q','w','e','r','t','y','u','i','o','p','[',']',0,0,'a','s','d','f','g','h','j','k','l',';',39,'`',0,'\','z','x','c','v','b','n','m',',','.','/',0,'*',0,' '
ide_sc_hi     db 0,0,'!','@','#','$','%','^','&','*','(',')','_','+',0,0,'Q','W','E','R','T','Y','U','I','O','P','{','}',0,0,'A','S','D','F','G','H','J','K','L',':',34,'~',0,'|','Z','X','C','V','B','N','M','<','>','?',0,'*',0,' '