; === Oldog v6.0 Cooperative Multitasking & Dynamic Taskbar Manager ===
; App IDs: 1=Note, 2=Calc, 4=Web, 5=Store, 6=Smusic, 7=Upd, 8=Paint, 9=Pong, 10=FE, 11=Clock, 12=Task

mt_open_app:
    ; Entrada: AL = App ID (1..12)
    push eax
    call k_malloc_app
    pop eax
    mov [v2_app], al
    movzx ecx, al
    mov edx, 1
    shl edx, cl
    or [mt_mask], edx
    ret

mt_close_active:
    movzx ecx, byte [v2_app]
    test ecx, ecx
    jz .mt_ca_done
    mov edx, 1
    shl edx, cl
    not edx
    and [mt_mask], edx
    mov al, [v2_app]
    call k_free_app
    mov byte [v2_app], 0

    ; Procura o proximo app aberto para trazer para frente
    mov ecx, 13
.mt_find_next:
    cmp ecx, 1
    jl .mt_ca_done
    cmp ecx, 3
    je .mt_fn_dec
    mov edx, 1
    shl edx, cl
    test [mt_mask], edx
    jz .mt_fn_dec
    mov [v2_app], cl
    jmp .mt_ca_done
.mt_fn_dec:
    dec ecx
    jmp .mt_find_next
.mt_ca_done:
    ret

mt_draw_taskbar_apps:
    ; Desenha botoes dos apps abertos entre X=92 e X=536 na barra de tarefas (Y=569..595)
    mov dword [mt_cur_x], 92
    mov ecx, 1
.mt_tb_loop:
    cmp ecx, 13
    jg .mt_tb_done
    cmp ecx, 3              ; ID 3 e o dialogo de Exit
    je .mt_tb_next
    mov edx, 1
    shl edx, cl
    test [mt_mask], edx
    jz .mt_tb_next

    mov eax, [mt_cur_x]
    cmp eax, 480
    jg .mt_tb_done

    mov [r_x], eax
    mov dword [r_y], 569
    mov dword [r_w], 58
    mov dword [r_h], 26
    mov dword [r_rgb], 0x00334155
    cmp cl, [v2_app]
    jne .mt_tb_bg
    mov dword [r_rgb], 0x000284C7
.mt_tb_bg:
    push ecx
    call k_fill_rect
    pop ecx

    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov eax, [mt_cur_x]
    add eax, 6
    mov [t_px], eax
    mov dword [t_py], 574
    mov esi, [mt_names + ecx * 4]
    push ecx
    call k_print_xy
    pop ecx

    add dword [mt_cur_x], 62
.mt_tb_next:
    inc ecx
    jmp .mt_tb_loop
.mt_tb_done:
    ret

mt_handle_taskbar_click:
    ; Verifica se clicou em algum botao da barra de tarefas (Y=569..595, X=92..536)
    cmp dword [my], 569
    jl .mt_no_hit
    cmp dword [my], 595
    jg .mt_no_hit
    cmp dword [mx], 92
    jl .mt_no_hit
    cmp dword [mx], 536
    jg .mt_no_hit

    mov dword [mt_cur_x], 92
    mov ecx, 1
.mt_ck_loop:
    cmp ecx, 13
    jg .mt_no_hit
    cmp ecx, 3
    je .mt_ck_next
    mov edx, 1
    shl edx, cl
    test [mt_mask], edx
    jz .mt_ck_next

    mov eax, [mt_cur_x]
    cmp dword [mx], eax
    jl .mt_ck_adv
    add eax, 58
    cmp dword [mx], eax
    jg .mt_ck_adv

    ; Clicou no app ECX! Traz para foco (ou minimiza se ja estiver em foco)
    cmp cl, [v2_app]
    jne .mt_focus
    mov byte [v2_app], 0
    jmp .mt_hit_ok
.mt_focus:
    mov [v2_app], cl
.mt_hit_ok:
    mov byte [v2_menu], 0
    mov byte [qs_open], 0
    stc
    ret

.mt_ck_adv:
    add dword [mt_cur_x], 62
.mt_ck_next:
    inc ecx
    jmp .mt_ck_loop
.mt_no_hit:
    clc
    ret

mt_mask     dd 0
mt_cur_x    dd 92
mt_names    dd 0, mt_n1, mt_n2, 0, mt_n4, mt_n5, mt_n6, mt_n7, mt_n8, mt_n9, mt_n10, mt_n11, mt_n12, mt_n13
mt_n1       db 'Note', 0
mt_n2       db 'Calc', 0
mt_n4       db 'Web', 0
mt_n5       db 'Store', 0
mt_n6       db 'Music', 0
mt_n7       db 'Upd', 0
mt_n8       db 'Paint', 0
mt_n9       db 'Pong', 0
mt_n10      db 'Files', 0
mt_n11      db 'Clock', 0
mt_n12      db 'Phone', 0
mt_n13      db 'Code', 0
mt_ram_kb   dd 0, 12, 8, 0, 64, 32, 48, 24, 248, 16, 28, 16, 20