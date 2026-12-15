v2_init_paint:
    mov edi, [paint_buf_ptr]
    test edi, edi
    jnz .ip_ok
    mov edi, 0x00300000
    mov [paint_buf_ptr], edi
.ip_ok:
    mov ecx, 124200
    mov ax, 0xFFFF
    rep stosw
    ret

v2_paint_brush:
    mov eax, [mx]
    cmp eax, 172
    jl .ret_pb
    cmp eax, 620
    jg .ret_pb
    mov ebx, [my]
    cmp ebx, 190
    jl .ret_pb
    cmp ebx, 448
    jg .ret_pb

    sub eax, 170
    sub ebx, 188
    movzx ecx, byte [paint_size]
.py_l:
    push ecx
    push eax
    push ebx
    cmp ebx, 268
    jae .skip_row
    mov edi, ebx
    imul edi, 460
    add edi, eax
    shl edi, 1
    add edi, [paint_buf_ptr]
    mov dx, [paint_col]
    movzx ecx, byte [paint_size]
.px_l:
    mov [edi], dx
    add edi, 2
    loop .px_l
.skip_row:
    pop ebx
    pop eax
    pop ecx
    inc ebx
    loop .py_l
.ret_pb:
    ret

v2_init_pong:
    mov dword [pg_px], 360
    mov dword [pg_bx], 395
    mov dword [pg_by], 220
    mov dword [pg_vx], 6
    mov dword [pg_vy], 6
    mov dword [pg_score], 0
    mov byte [pg_over], 0
    ret

v2_tick_pong:
    cmp byte [pg_over], 1
    je .ret_pg
    mov eax, [pg_vx]
    add [pg_bx], eax
    mov eax, [pg_vy]
    add [pg_by], eax

    cmp dword [pg_bx], 175
    jg .chk_r
    mov dword [pg_bx], 175
    neg dword [pg_vx]
.chk_r:
    cmp dword [pg_bx], 615
    jl .chk_t
    mov dword [pg_bx], 615
    neg dword [pg_vx]
.chk_t:
    cmp dword [pg_by], 155
    jg .chk_pad
    mov dword [pg_by], 155
    neg dword [pg_vy]
.chk_pad:
    ; So verifica colisao se a bola estiver DESCENDO (pg_vy > 0)
    cmp dword [pg_vy], 0
    jle .ret_pg
    cmp dword [pg_by], 414
    jl .ret_pg
    cmp dword [pg_by], 434
    jg .chk_loss
    mov eax, [pg_bx]
    add eax, 12
    cmp eax, [pg_px]
    jl .chk_loss
    mov ebx, [pg_px]
    add ebx, 90
    cmp dword [pg_bx], ebx
    jg .chk_loss

    ; Rebate limpo e coloca bola acima da raquete (Y=413)
    mov dword [pg_by], 413
    neg dword [pg_vy]
    inc dword [pg_score]
    mov ax, 1521
    mov edx, 35
    call k_tone_ms
    ret
.chk_loss:
    cmp dword [pg_by], 442
    jl .ret_pg
    mov byte [pg_over], 1
    mov ax, 3619
    mov edx, 180
    call k_tone_ms
.ret_pg:
    ret

v2_draw_pong_win:
    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x000F172A
    mov dword [t_px], 170
    mov dword [t_py], 130
    mov esi, pg_title
    call k_print_xy

    mov eax, [pg_score]
    mov edi, num_tmp
    call k_int_to_str
    mov dword [t_fg_rgb], 0x002563EB
    mov dword [t_px], 385
    mov dword [t_py], 130
    mov esi, num_tmp
    call k_print_xy

    mov dword [r_x], 170
    mov dword [r_y], 152
    mov dword [r_w], 460
    mov dword [r_h], 295
    mov dword [r_rgb], 0x00020617
    call k_fill_rect

    mov eax, [pg_px]
    mov [r_x], eax
    mov dword [r_y], 426
    mov dword [r_w], 90
    mov dword [r_h], 10
    mov dword [r_rgb], 0x0038BDF8
    call k_fill_rect

    mov eax, [pg_bx]
    mov [r_x], eax
    mov eax, [pg_by]
    mov [r_y], eax
    mov dword [r_w], 12
    mov dword [r_h], 12
    mov dword [r_rgb], 0x00FFFFFF
    call k_fill_rect

    cmp byte [pg_over], 1
    jne .ret_dp
    mov dword [t_fg_rgb], 0x00F87171
    mov dword [t_px], 285
    mov dword [t_py], 280
    mov esi, pg_go_msg
    call k_print_xy
.ret_dp:
    ret

paint_col  dw 0x0000
paint_size db 4
art_fs_msg db 0

pg_px      dd 360
pg_bx      dd 395
pg_by      dd 220
pg_vx      dd 6
pg_vy      dd 6
pg_score   dd 0
pg_over    db 0
pg_title   db 'OldPong Arcade - Score:', 0
pg_go_msg  db 'GAME OVER! Press R to Restart', 0

v2_i_upd   db 'Updater', 0
pt_b_save  db 'Save', 0
pt_b_load  db 'Load', 0
pt_b_del   db 'Del', 0