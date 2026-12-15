; === OldPhone v2.0 - Multitasking Window (ID 12) + COM1 (0x3F8) & USSD ===

ph_init_uart:
    cmp byte [ph_uart_ok], 1
    je .pu_ret
    mov byte [ph_uart_ok], 1
    mov dx, 0x3F9
    xor al, al
    out dx, al
    mov dx, 0x3FB
    mov al, 0x80
    out dx, al
    mov dx, 0x3F8
    mov al, 12
    out dx, al
    mov dx, 0x3F9
    xor al, al
    out dx, al
    mov dx, 0x3FB
    mov al, 0x03
    out dx, al
.pu_ret:
    ret

v2_draw_phone_win:
    call ph_init_uart
    mov dword [r_x], 230
    mov dword [r_y], 75
    mov dword [r_w], 340
    mov dword [r_h], 450
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect

    mov dword [r_x], 232
    mov dword [r_y], 77
    mov dword [r_w], 336
    mov dword [r_h], 28
    mov dword [r_rgb], 0x0016A34A
    call k_fill_rect

    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 244
    mov dword [t_py], 83
    mov esi, ph_title
    call k_print_xy

    mov dword [r_x], 538
    mov dword [r_y], 80
    mov dword [r_w], 26
    mov dword [r_h], 22
    mov dword [r_rgb], 0x00DC2626
    call k_fill_rect
    mov dword [t_px], 547
    mov dword [t_py], 83
    mov esi, v2_btn_x
    call k_print_xy

    mov dword [r_x], 250
    mov dword [r_y], 116
    mov dword [r_w], 300
    mov dword [r_h], 66
    mov dword [r_rgb], 0x00090D16
    call k_fill_rect

    mov dword [t_fg_rgb], 0x004ADE80
    mov dword [t_px], 262
    mov dword [t_py], 126
    mov esi, ph_buf
    call k_print_xy

    mov dword [t_fg_rgb], 0x0038BDF8
    mov dword [t_px], 262
    mov dword [t_py], 154
    mov esi, [ph_info_ptr]
    call k_print_xy

    xor ecx, ecx
.draw_keys:
    cmp ecx, 12
    jge .draw_actions
    mov eax, ecx
    xor edx, edx
    mov ebx, 3
    div ebx
    mov edi, edx
    imul edi, 102
    add edi, 250
    mov [r_x], edi
    mov esi, eax
    imul esi, 54
    add esi, 196
    mov [r_y], esi
    mov dword [r_w], 96
    mov dword [r_h], 46
    mov dword [r_rgb], 0x00334155
    push ecx
    push edi
    push esi
    call k_fill_rect
    pop esi
    pop edi
    pop ecx
    add edi, 44
    add esi, 15
    mov [t_px], edi
    mov [t_py], esi
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov al, [ph_keymap + ecx]
    mov [ph_char_tmp], al
    push ecx
    mov esi, ph_char_tmp
    call k_print_xy
    pop ecx
    inc ecx
    jmp .draw_keys

.draw_actions:
    mov dword [r_x], 250
    mov dword [r_y], 420
    mov dword [r_w], 96
    mov dword [r_h], 44
    mov dword [r_rgb], 0x0016A34A
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 274
    mov dword [t_py], 434
    mov esi, ph_b_call
    cmp byte [ph_state], 2
    jne .lbl_c_ok
    mov esi, ph_b_ans
.lbl_c_ok:
    call k_print_xy

    mov dword [r_x], 352
    mov dword [r_y], 420
    mov dword [r_w], 96
    mov dword [r_h], 44
    mov dword [r_rgb], 0x00DC2626
    call k_fill_rect
    mov dword [t_px], 376
    mov dword [t_py], 434
    mov esi, ph_b_clr
    cmp byte [ph_state], 0
    je .lbl_h_ok
    mov esi, ph_b_end
.lbl_h_ok:
    call k_print_xy

    mov dword [r_x], 454
    mov dword [r_y], 420
    mov dword [r_w], 96
    mov dword [r_h], 44
    mov dword [r_rgb], 0x007C3AED
    call k_fill_rect
    mov dword [t_px], 466
    mov dword [t_py], 434
    mov esi, ph_b_ring
    call k_print_xy

    mov dword [t_fg_rgb], 0x0094A3B8
    mov dword [t_px], 250
    mov dword [t_py], 484
    mov esi, ph_footer
    call k_print_xy
    ret

ph_poll_serial_bg:
    call ph_init_uart
    mov dx, 0x3FD
    in al, dx
    test al, 0x01
    jz .ps_none
    mov dx, 0x3F8
    in al, dx
    cmp al, 'R'
    jne .ps_chk_a
    mov byte [ph_state], 2
    mov dword [ph_info_ptr], ph_inc_msg
    mov al, 12
    call mt_open_app
    call ph_play_classic_ring
    stc
    ret
.ps_chk_a:
    cmp al, 'A'
    jne .ps_chk_h
    mov byte [ph_state], 1
    mov dword [ph_info_ptr], ph_conn_msg
    stc
    ret
.ps_chk_h:
    cmp al, 'H'
    jne .ps_none
    mov byte [ph_state], 0
    mov dword [ph_info_ptr], ph_end_msg
    stc
    ret
.ps_none:
    clc
    ret

ph_handle_click:
    cmp dword [mx], 538
    jl .chk_ph_btns
    cmp dword [mx], 564
    jg .chk_ph_btns
    cmp dword [my], 80
    jl .chk_ph_btns
    cmp dword [my], 102
    jg .chk_ph_btns
    call mt_close_active
    ret

.chk_ph_btns:
    cmp dword [my], 420
    jl .chk_dialpad
    cmp dword [my], 464
    jg .ph_ck_done
    cmp dword [mx], 250
    jl .ph_ck_done
    cmp dword [mx], 346
    jle .do_call_or_ans
    cmp dword [mx], 352
    jl .ph_ck_done
    cmp dword [mx], 448
    jle .do_clear_or_end
    cmp dword [mx], 454
    jl .ph_ck_done
    cmp dword [mx], 550
    jle .trigger_incoming
    ret

.chk_dialpad:
    cmp dword [mx], 250
    jl .ph_ck_done
    cmp dword [mx], 550
    jg .ph_ck_done
    cmp dword [my], 196
    jl .ph_ck_done
    cmp dword [my], 406
    jg .ph_ck_done

    mov eax, [mx]
    sub eax, 250
    xor edx, edx
    mov ebx, 102
    div ebx
    cmp eax, 2
    jg .ph_ck_done
    mov ecx, eax

    mov eax, [my]
    sub eax, 196
    xor edx, edx
    mov ebx, 54
    div ebx
    cmp eax, 3
    jg .ph_ck_done
    imul eax, 3
    add eax, ecx

    movzx ebx, byte [ph_len]
    cmp ebx, 16
    jge .ph_ck_done
    mov dl, [ph_keymap + eax]
    mov [ph_buf + ebx], dl
    inc ebx
    mov [ph_len], bl
    mov byte [ph_buf + ebx], 0

    mov ax, [ph_tones + eax * 2]
    mov edx, 55
    call k_tone_ms
    ret

.do_call_or_ans:
    cmp byte [ph_state], 2
    jne .start_call
    mov dx, 0x3F8
    mov al, 'A'
    out dx, al
    mov byte [ph_state], 1
    mov dword [ph_info_ptr], ph_conn_msg
    mov ax, 880
    mov edx, 80
    call k_tone_ms
    ret

.start_call:
    mov esi, ph_buf
    mov edi, ph_code_imei
    call k_strcmp
    je .sec_imei
    mov esi, ph_buf
    mov edi, ph_code_ver
    call k_strcmp
    je .sec_ver
    mov esi, ph_buf
    mov edi, ph_code_eng
    call k_strcmp
    je .sec_eng
    mov esi, ph_buf
    mov edi, ph_code_int
    call k_strcmp
    je .sec_int

    mov dx, 0x3F8
    mov al, 'R'
    out dx, al
    mov byte [ph_state], 1
    mov dword [ph_info_ptr], ph_ring_out
    call ph_play_classic_ring
    mov dword [ph_info_ptr], ph_conn_msg
    ret

.sec_imei:
    mov byte [ph_state], 3
    mov dword [ph_info_ptr], ph_res_imei
    ret
.sec_ver:
    mov byte [ph_state], 3
    mov dword [ph_info_ptr], ph_res_ver
    ret
.sec_eng:
    mov byte [ph_state], 3
    mov dword [ph_info_ptr], ph_res_eng
    mov ax, 523
    mov edx, 80
    call k_tone_ms
    mov ax, 659
    mov edx, 80
    call k_tone_ms
    mov ax, 784
    mov edx, 120
    call k_tone_ms
    ret
.sec_int:
    mov byte [ph_state], 3
    mov dword [ph_info_ptr], ph_res_int
    mov ax, 659
    mov edx, 220
    call k_tone_ms
    mov ax, 523
    mov edx, 350
    call k_tone_ms
    ret

.do_clear_or_end:
    cmp byte [ph_state], 0
    je .just_clear
    mov dx, 0x3F8
    mov al, 'H'
    out dx, al
    mov byte [ph_state], 0
    mov dword [ph_info_ptr], ph_end_msg
    mov ax, 300
    mov edx, 90
    call k_tone_ms
    ret
.just_clear:
    mov byte [ph_len], 0
    mov byte [ph_buf], 0
    mov dword [ph_info_ptr], ph_idle_msg
    ret

.trigger_incoming:
    mov byte [ph_state], 2
    mov dword [ph_info_ptr], ph_inc_msg
    call ph_play_classic_ring
.ph_ck_done:
    ret

ph_play_classic_ring:
    mov ax, 100
    mov edx, 450
    call k_tone_ms
    mov eax, 120
    call k_sleep_ms
    mov ax, 100
    mov edx, 450
    call k_tone_ms
    ret

ph_uart_ok   db 0
ph_state     db 0
ph_len       db 0
ph_char_tmp  db 0, 0
ph_buf       times 20 db 0
ph_info_ptr  dd ph_idle_msg
ph_keymap    db '1','2','3','4','5','6','7','8','9','*','0','#'
ph_tones     dw 697, 770, 852, 740, 810, 890, 780, 850, 941, 900, 941, 1020
ph_title     db 'OldPhone v2.0 (COM1 & USSD)', 0
ph_b_call    db 'Call', 0
ph_b_ans     db 'Answer', 0
ph_b_clr     db 'Clear', 0
ph_b_end     db 'End', 0
ph_b_ring    db 'Test Ring', 0
ph_idle_msg  db 'Ready - Dial or COM1 0x3F8', 0
ph_ring_out  db 'Calling via COM1 (0x3F8)...', 0
ph_conn_msg  db 'CONNECTED! Line Active', 0
ph_end_msg   db 'Call Ended.', 0
ph_inc_msg   db 'INCOMING CALL! Press Answer', 0
ph_footer    db 'Codes: *#06# *#0000# *#99# *#07#', 0
ph_code_imei db '*#06#', 0
ph_code_ver  db '*#0000#', 0
ph_code_eng  db '*#99#', 0
ph_code_int  db '*#07#', 0
ph_res_imei  db 'IMEI: 35-890120-440912-0', 0
ph_res_ver   db 'OldOS v6.0 / Oldog / OldLua', 0
ph_res_eng   db 'TEST OK: PIT + Speaker + VGA', 0
ph_res_int   db 'INTERCOM: Ding-Dong Ring!', 0
v2_i_phone   db 'OldPhone', 0