; === OldBF v1.0 - Ultra-compact Brainfuck Interpreter (~130 bytes) ===

v2_run_brainfuck:
    ; Limpa a fita de 256 celulas (bf_tape) e o buffer de saida (bf_out)
    mov edi, bf_tape
    xor eax, eax
    mov ecx, 64
    rep stosd

    mov edi, bf_out
    mov ecx, 16
    rep stosd

    mov esi, v2_nbuf        ; Ponteiro do codigo Brainfuck
    mov ebx, bf_tape        ; Ponteiro da fita de dados
    mov edi, bf_out         ; Ponteiro da saida de texto
    xor edx, edx            ; Contador de caracteres impressos (max 60)

.bf_loop:
    mov al, [esi]
    test al, al
    jz .bf_show_result

    cmp al, '>'
    jne .chk_lt
    inc ebx
    cmp ebx, bf_tape + 255
    jbe .bf_next
    mov ebx, bf_tape
    jmp .bf_next

.chk_lt:
    cmp al, '<'
    jne .chk_plus
    dec ebx
    cmp ebx, bf_tape
    jae .bf_next
    mov ebx, bf_tape + 255
    jmp .bf_next

.chk_plus:
    cmp al, '+'
    jne .chk_minus
    inc byte [ebx]
    jmp .bf_next

.chk_minus:
    cmp al, '-'
    jne .chk_dot
    dec byte [ebx]
    jmp .bf_next

.chk_dot:
    cmp al, '.'
    jne .chk_lbrack
    cmp edx, 60
    jge .bf_next
    mov al, [ebx]
    mov [edi + edx], al
    inc edx
    mov byte [edi + edx], 0
    jmp .bf_next

.chk_lbrack:
    cmp al, '['
    jne .chk_rbrack
    cmp byte [ebx], 0
    jne .bf_next
    ; Pula para o ']' correspondente
    mov ecx, 1
.find_r:
    inc esi
    mov al, [esi]
    test al, al
    jz .bf_show_result
    cmp al, '['
    jne .fr_chk
    inc ecx
.fr_chk:
    cmp al, ']'
    jne .find_r
    dec ecx
    jnz .find_r
    jmp .bf_next

.chk_rbrack:
    cmp al, ']'
    jne .bf_next
    cmp byte [ebx], 0
    je .bf_next
    ; Volta para o '[' correspondente
    mov ecx, 1
.find_l:
    dec esi
    cmp esi, v2_nbuf
    jb .bf_show_result
    mov al, [esi]
    cmp al, ']'
    jne .fl_chk
    inc ecx
.fl_chk:
    cmp al, '['
    jne .find_l
    dec ecx
    jnz .find_l

.bf_next:
    inc esi
    jmp .bf_loop

.bf_show_result:
    ; Desenha banner escuro com a saida do Brainfuck na janela do OldNote!
    mov dword [r_x], 185
    mov dword [r_y], 330
    mov dword [r_w], 430
    mov dword [r_h], 95
    mov dword [r_rgb], 0x000F172A
    call k_fill_rect

    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x0038BDF8
    mov dword [t_px], 200
    mov dword [t_py], 344
    mov esi, bf_hdr_lbl
    call k_print_xy

    mov dword [t_fg_rgb], 0x004ADE80
    mov dword [t_px], 200
    mov dword [t_py], 376
    mov esi, bf_out
    cmp byte [esi], 0
    jne .bf_pr_out
    mov esi, bf_empty_msg
.bf_pr_out:
    call k_print_xy
    call k_flip_screen

    mov ax, 1046
    mov edx, 70
    call k_tone_ms
    ret

bf_hdr_lbl   db 'Brainfuck Output:', 0
bf_empty_msg db '(Done - no output printed)', 0
bf_tape      times 256 db 0
bf_out       times 64 db 0