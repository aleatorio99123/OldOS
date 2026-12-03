; === Oldog v5.0 Animated Bouncing Screensaver ===

v2_do_screensaver:
    mov byte [qs_open], 0
    mov byte [v2_menu], 0
    mov dword [ss_x], 310
    mov dword [ss_y], 240
    mov dword [ss_vx], 4
    mov dword [ss_vy], 3
    mov byte [ss_cidx], 0
    mov word [ss_warmup], 25    ; Ignora os primeiros ~450ms (soltar o clique do botao)

.ss_frame:
    ; 1. Fundo preto puro (800x600)
    mov dword [r_x], 0
    mov dword [r_y], 0
    mov dword [r_w], 800
    mov dword [r_h], 600
    mov dword [r_rgb], 0x00030712
    call k_fill_rect

    ; 2. Escolhe a cor atual do logo quicante
    movzx ebx, byte [ss_cidx]
    mov eax, [ss_colors + ebx * 4]
    mov [r_rgb], eax

    ; 3. Desenha o bloco principal do logo (176x54)
    mov eax, [ss_x]
    mov [r_x], eax
    mov eax, [ss_y]
    mov [r_y], eax
    mov dword [r_w], 176
    mov dword [r_h], 54
    call k_fill_rect

    ; Faixa interna escura para contraste do texto
    mov eax, [ss_x]
    add eax, 4
    mov [r_x], eax
    mov eax, [ss_y]
    add eax, 4
    mov [r_y], eax
    mov dword [r_w], 168
    mov dword [r_h], 46
    mov dword [r_rgb], 0x000F172A
    call k_fill_rect

    ; Texto "OldOS v5.0" e "Oldog v5.0" dentro do bloco
    mov byte [t_transp], 1
    movzx ebx, byte [ss_cidx]
    mov eax, [ss_colors + ebx * 4]
    mov [t_fg_rgb], eax
    mov eax, [ss_x]
    add eax, 48
    mov [t_px], eax
    mov eax, [ss_y]
    add eax, 10
    mov [t_py], eax
    mov esi, ss_txt1
    call k_print_xy

    mov dword [t_fg_rgb], 0x00E2E8F0
    mov eax, [ss_x]
    add eax, 48
    mov [t_px], eax
    mov eax, [ss_y]
    add eax, 28
    mov [t_py], eax
    mov esi, ss_txt2
    call k_print_xy

    ; Dica discreta no rodape
    mov dword [t_fg_rgb], 0x00475569
    mov dword [t_px], 248
    mov dword [t_py], 574
    mov esi, ss_hint
    call k_print_xy

    call k_flip_screen

    ; 4. Atualiza posicao X e Y e rebate nas bordas mudando de cor!
    mov eax, [ss_x]
    add eax, [ss_vx]
    mov [ss_x], eax
    cmp dword [ss_x], 4
    jg .chk_rx
    mov dword [ss_x], 4
    neg dword [ss_vx]
    call .next_color
.chk_rx:
    cmp dword [ss_x], 620
    jl .move_y
    mov dword [ss_x], 620
    neg dword [ss_vx]
    call .next_color

.move_y:
    mov eax, [ss_y]
    add eax, [ss_vy]
    mov [ss_y], eax
    cmp dword [ss_y], 4
    jg .chk_by
    mov dword [ss_y], 4
    neg dword [ss_vy]
    call .next_color
.chk_by:
    cmp dword [ss_y], 542
    jl .wait_and_poll
    mov dword [ss_y], 542
    neg dword [ss_vy]
    call .next_color

.wait_and_poll:
    mov eax, 18
    call k_sleep_ms

    ; Durante os primeiros ~450ms, apenas drena o pacote de "soltar o clique"
    cmp word [ss_warmup], 0
    je .chk_wake
    dec word [ss_warmup]
.drain_init:
    in al, 0x64
    test al, 0x01
    jz .ss_frame
    in al, 0x60
    jmp .drain_init

.chk_wake:
    in al, 0x64
    test al, 0x01
    jz .ss_frame

    in al, 0x60
    mov byte [mclk], 0
    mov byte [midx], 0
    mov byte [m_down], 0
    jmp v2_render_frame

.next_color:
    inc byte [ss_cidx]
    cmp byte [ss_cidx], 6
    jb .nc_ok
    mov byte [ss_cidx], 0
.nc_ok:
    ret

ss_x      dd 310
ss_y      dd 240
ss_vx     dd 4
ss_vy     dd 3
ss_cidx   db 0
ss_warmup dw 25
ss_colors dd 0x0038BDF8, 0x004ADE80, 0x00FACC15, 0x00F43F5E, 0x00C084FC, 0x00FB923C
ss_txt1   db 'OldOS v5.0', 0
ss_txt2   db 'Oldog v5.0', 0
ss_hint   db 'Move mouse or press any key to wake up', 0
