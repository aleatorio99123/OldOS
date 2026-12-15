; === OldTask v1.0 - Task Manager & Real-Time RAM Monitor ===

v2_draw_task_win:
    ; 1. Cartao Superior: Uso Total de RAM + Barra Visual (X=175..625, Y=136..206)
    mov dword [r_x], 175
    mov dword [r_y], 136
    mov dword [r_w], 450
    mov dword [r_h], 70
    mov dword [r_rgb], 0x000F172A
    call k_fill_rect

    ; Soma Base/BIOS + Kernel (1024 KB) + Double-Buffer Video (960 KB) + Heap Dinamico
    mov eax, 1984
    mov ecx, 1
.sum_ram_loop:
    cmp ecx, 12
    jg .sum_ram_done
    mov edx, 1
    shl edx, cl
    test [mt_mask], edx
    jz .sum_ram_next
    mov edx, [proc_bytes + ecx * 4]
    shr edx, 10
    add eax, edx
.sum_ram_next:
    inc ecx
    jmp .sum_ram_loop
.sum_ram_done:
    mov [tsk_used_kb], eax

    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x0038BDF8
    mov dword [t_px], 190
    mov dword [t_py], 144
    mov esi, tsk_ram_lbl
    call k_print_xy

    ; 1) Consumo total exato em KB
    mov eax, [tsk_used_kb]
    call game_u32_to_str
    mov dword [t_fg_rgb], 0x004ADE80
    mov dword [t_px], 282
    mov dword [t_py], 144
    mov esi, snk_num_buf
    call k_print_xy

    mov dword [t_px], 326
    mov esi, tsk_kb_par
    call k_print_xy

    ; 2) Consumo total em MB ao lado (arredondado)
    mov eax, [tsk_used_kb]
    add eax, 512
    shr eax, 10
    call game_u32_to_str
    mov dword [t_px], 358
    mov esi, snk_num_buf
    call k_print_xy

    mov dword [t_px], 386
    mov esi, tsk_mb_of
    call k_print_xy

    ; 3) Total de RAM fisica da maquina em MB
    mov eax, [0x0504]
    call game_u32_to_str
    mov dword [t_px], 446
    mov esi, snk_num_buf
    call k_print_xy

    mov dword [t_px], 482
    mov esi, tsk_mb_lbl
    call k_print_xy

    ; Barra grafica de RAM (fundo cinza + preenchimento verde proporcional)
    mov dword [r_x], 190
    mov dword [r_y], 172
    mov dword [r_w], 420
    mov dword [r_h], 18
    mov dword [r_rgb], 0x00334155
    call k_fill_rect

    mov eax, [tsk_used_kb]
    shr eax, 1              ; Escala visual (max 420 px)
    cmp eax, 420
    jle .bar_w_ok
    mov eax, 420
.bar_w_ok:
    cmp eax, 16
    jge .bar_min_ok
    mov eax, 16
.bar_min_ok:
    mov [r_w], eax
    mov dword [r_rgb], 0x0016A34A
    call k_fill_rect

    ; 2. Cabecalho da Tabela de Processos (Y=216..240)
    mov dword [r_x], 175
    mov dword [r_y], 216
    mov dword [r_w], 450
    mov dword [r_h], 24
    mov dword [r_rgb], 0x00334155
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FACC15
    mov dword [t_px], 190
    mov dword [t_py], 220
    mov esi, tsk_tbl_hdr
    call k_print_xy

    ; 3. Linha 1 fixa: oldoskrnl.sys (64 KB)
    mov dword [r_x], 175
    mov dword [r_y], 244
    mov dword [r_w], 450
    mov dword [r_h], 22
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect
    mov dword [t_fg_rgb], 0x0038BDF8
    mov dword [t_px], 190
    mov dword [t_py], 248
    mov esi, tsk_krnl_row
    call k_print_xy

    ; 4. Lista todos os apps abertos na multitarefa (Y=268 em diante)
    mov dword [tsk_cur_y], 268
    mov ecx, 1
.tsk_list_loop:
    cmp ecx, 12
    jg .tsk_draw_footer
    cmp ecx, 3
    je .tsk_list_next
    mov edx, 1
    shl edx, cl
    test [mt_mask], edx
    jz .tsk_list_next

    mov eax, [tsk_cur_y]
    cmp eax, 410
    jg .tsk_draw_footer

    mov dword [r_x], 175
    mov [r_y], eax
    mov dword [r_w], 450
    mov dword [r_h], 21
    mov dword [r_rgb], 0x000F172A
    push ecx
    call k_fill_rect
    pop ecx

    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 190
    mov eax, [tsk_cur_y]
    add eax, 3
    mov [t_py], eax
    mov esi, [mt_names + ecx * 4]
    push ecx
    call k_print_xy
    pop ecx

    mov dword [t_fg_rgb], 0x0094A3B8
    mov dword [t_px], 330
    mov esi, tsk_st_run
    push ecx
    call k_print_xy
    pop ecx

    mov eax, [proc_bytes + ecx * 4]
    shr eax, 10
    push ecx
    call game_u32_to_str
    mov dword [t_fg_rgb], 0x004ADE80
    mov dword [t_px], 480
    mov esi, snk_num_buf
    call k_print_xy
    mov dword [t_px], 516
    mov esi, tsk_kb_unit
    call k_print_xy
    pop ecx

    add dword [tsk_cur_y], 23
.tsk_list_next:
    inc ecx
    jmp .tsk_list_loop

.tsk_draw_footer:
    ; Botao End Last App (X=445..625, Y=434..464)
    mov dword [r_x], 445
    mov dword [r_y], 434
    mov dword [r_w], 180
    mov dword [r_h], 30
    mov dword [r_rgb], 0x00DC2626
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 472
    mov dword [t_py], 441
    mov esi, tsk_b_kill
    call k_print_xy
    ret

tsk_handle_click:
    cmp dword [my], 434
    jl .tsk_ck_ret
    cmp dword [my], 464
    jg .tsk_ck_ret
    cmp dword [mx], 445
    jl .tsk_ck_ret
    cmp dword [mx], 625
    jg .tsk_ck_ret

    ; Encerra o app aberto de maior ID (exceto o proprio OldTask = 12)
    mov ecx, 11
.kill_scan:
    cmp ecx, 1
    jl .tsk_ck_ret
    cmp ecx, 3
    je .kill_dec
    mov edx, 1
    shl edx, cl
    test [mt_mask], edx
    jz .kill_dec
    not edx
    and [mt_mask], edx
    mov eax, ecx
    call k_free_app
    ret
.kill_dec:
    dec ecx
    jmp .kill_scan
.tsk_ck_ret:
    ret

tsk_used_kb  dd 64
tsk_cur_y    dd 268
v2_w_task    db 'OldTask - Task & RAM Manager', 0
v2_i_task    db 'OldTask', 0
tsk_ram_lbl  db 'RAM Used:', 0
tsk_kb_par   db 'KB (', 0
tsk_mb_of    db 'MB) / ', 0
tsk_kb_of    db 'KB  / ', 0
tsk_mb_lbl   db 'MB', 0
tsk_tbl_hdr  db 'Process Name      Status          Memory', 0
tsk_krnl_row db 'oldoskrnl.sys     OS + Video      1984 KB', 0
tsk_st_run   db 'Running', 0
tsk_kb_unit  db 'KB', 0
tsk_b_kill   db 'End Background App', 0
pup_os_lbl  db 'OldOS v6.0 x86', 0
pup_ram_lbl db 'RAM:', 0
pup_mb_lbl  db 'MB', 0
pup_res_lbl db '800x600 RGB565', 0
