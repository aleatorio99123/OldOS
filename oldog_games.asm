; === Oldog v5.0 Games: OldSnake & OldPac (Fixed & Enhanced) ===
v2_run_snake:
    mov byte [v2_menu], 0
    mov byte [qs_open], 0
    mov dword [snk_score], 0
    mov dword [snk_len], 4
    mov byte [snk_dir], 3
    mov byte [snk_over], 0
    mov dword [snk_fx], 15
    mov dword [snk_fy], 10
    mov dword [snk_bx], 10
    mov dword [snk_by], 10
    mov dword [snk_bx + 4], 9
    mov dword [snk_by + 4], 10
    mov dword [snk_bx + 8], 8
    mov dword [snk_by + 8], 10
    mov dword [snk_bx + 12], 7
    mov dword [snk_by + 12], 10

.snk_loop:
    mov dword [r_x], 160
    mov dword [r_y], 100
    mov dword [r_w], 480
    mov dword [r_h], 370
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect

    mov dword [r_x], 162
    mov dword [r_y], 102
    mov dword [r_w], 476
    mov dword [r_h], 28
    mov dword [r_rgb], 0x0015803D
    call k_fill_rect

    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 174
    mov dword [t_py], 108
    mov esi, snk_title
    call k_print_xy

    mov dword [r_x], 190
    mov dword [r_y], 145
    mov dword [r_w], 420
    mov dword [r_h], 280
    mov dword [r_rgb], 0x00090D16
    call k_fill_rect

    mov eax, [snk_fx]
    imul eax, 14
    add eax, 191
    mov [r_x], eax
    mov eax, [snk_fy]
    imul eax, 14
    add eax, 146
    mov [r_y], eax
    mov dword [r_w], 12
    mov dword [r_h], 12
    mov dword [r_rgb], 0x00EF4444
    call k_fill_rect

    xor ecx, ecx
.draw_seg:
    cmp ecx, [snk_len]
    jge .draw_hud
    mov eax, [snk_bx + ecx * 4]
    imul eax, 14
    add eax, 191
    mov [r_x], eax
    mov eax, [snk_by + ecx * 4]
    imul eax, 14
    add eax, 146
    mov [r_y], eax
    mov dword [r_w], 12
    mov dword [r_h], 12
    mov dword [r_rgb], 0x004ADE80
    test ecx, ecx
    jnz .seg_col
    mov dword [r_rgb], 0x00BBF7D0
.seg_col:
    push ecx
    call k_fill_rect
    pop ecx
    inc ecx
    jmp .draw_seg

.draw_hud:
    mov dword [t_fg_rgb], 0x00FACC15
    mov dword [t_px], 190
    mov dword [t_py], 438
    mov esi, snk_scr_lbl
    call k_print_xy

    mov eax, [snk_score]
    call game_u32_to_str
    mov dword [t_px], 246
    mov dword [t_py], 438
    mov esi, snk_num_buf
    call k_print_xy

    mov dword [t_fg_rgb], 0x0038BDF8
    mov dword [t_px], 295
    mov dword [t_py], 438
    mov esi, snk_bst_lbl
    call k_print_xy

    mov eax, [snk_best]
    call game_u32_to_str
    mov dword [t_px], 343
    mov dword [t_py], 438
    mov esi, snk_num_buf
    call k_print_xy

    mov dword [t_fg_rgb], 0x0094A3B8
    mov dword [t_px], 392
    mov dword [t_py], 438
    mov esi, snk_hint
    call k_print_xy

    cmp byte [snk_over], 1
    jne .snk_flip
    mov dword [r_x], 245
    mov dword [r_y], 262
    mov dword [r_w], 310
    mov dword [r_h], 40
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00F87171
    mov dword [t_px], 268
    mov dword [t_py], 274
    mov esi, snk_over_msg
    call k_print_xy

.snk_flip:
    call k_flip_screen
    mov eax, 105
    call k_sleep_ms

.snk_poll:
    in al, 0x64
    test al, 0x01
    jz .snk_step
    in al, 0x60
    cmp al, 0x01
    je .snk_exit
    cmp al, 0x13
    je v2_run_snake
    cmp al, 0x11
    jne .k_s
    cmp byte [snk_dir], 1
    je .snk_poll
    mov byte [snk_dir], 0
    jmp .snk_poll
.k_s:
    cmp al, 0x1F
    jne .k_a
    cmp byte [snk_dir], 0
    je .snk_poll
    mov byte [snk_dir], 1
    jmp .snk_poll
.k_a:
    cmp al, 0x1E
    jne .k_d
    cmp byte [snk_dir], 3
    je .snk_poll
    mov byte [snk_dir], 2
    jmp .snk_poll
.k_d:
    cmp al, 0x20
    jne .snk_poll
    cmp byte [snk_dir], 2
    je .snk_poll
    mov byte [snk_dir], 3
    jmp .snk_poll

.snk_step:
    cmp byte [snk_over], 1
    je .snk_loop
    mov ecx, [snk_len]
    dec ecx
.shift_body:
    cmp ecx, 0
    jle .move_head
    mov eax, [snk_bx + ecx * 4 - 4]
    mov [snk_bx + ecx * 4], eax
    mov eax, [snk_by + ecx * 4 - 4]
    mov [snk_by + ecx * 4], eax
    dec ecx
    jmp .shift_body
.move_head:
    mov al, [snk_dir]
    cmp al, 0
    jne .mh1
    dec dword [snk_by]
    jmp .chk_wall
.mh1:
    cmp al, 1
    jne .mh2
    inc dword [snk_by]
    jmp .chk_wall
.mh2:
    cmp al, 2
    jne .mh3
    dec dword [snk_bx]
    jmp .chk_wall
.mh3:
    inc dword [snk_bx]
.chk_wall:
    cmp dword [snk_bx], 0
    jl .set_over
    cmp dword [snk_bx], 29
    jg .set_over
    cmp dword [snk_by], 0
    jl .set_over
    cmp dword [snk_by], 19
    jg .set_over
    mov ecx, 1
.chk_self:
    cmp ecx, [snk_len]
    jge .chk_apple
    mov eax, [snk_bx]
    cmp eax, [snk_bx + ecx * 4]
    jne .next_self
    mov eax, [snk_by]
    cmp eax, [snk_by + ecx * 4]
    je .set_over
.next_self:
    inc ecx
    jmp .chk_self
.chk_apple:
    mov eax, [snk_bx]
    cmp eax, [snk_fx]
    jne .snk_loop
    mov eax, [snk_by]
    cmp eax, [snk_fy]
    jne .snk_loop
    add dword [snk_score], 10
    mov eax, [snk_score]
    cmp eax, [snk_best]
    jle .no_new_best
    mov [snk_best], eax
.no_new_best:
    cmp dword [snk_len], 60
    jge .new_apple
    inc dword [snk_len]
.new_apple:
    mov eax, [snk_fx]
    add eax, 7
    xor edx, edx
    mov ebx, 28
    div ebx
    inc edx
    mov [snk_fx], edx
    mov eax, [snk_fy]
    add eax, 5
    xor edx, edx
    mov ebx, 18
    div ebx
    inc edx
    mov [snk_fy], edx
    mov ax, 880
    mov edx, 35
    call k_tone_ms
    jmp .snk_loop
.set_over:
    mov byte [snk_over], 1
    mov ax, 220
    mov edx, 120
    call k_tone_ms
    jmp .snk_loop
.snk_exit:
    mov byte [mclk], 0
    mov byte [midx], 0
    jmp v2_render_frame

; Conversor proprio EAX -> snk_num_buf garantido com terminador 0!
game_u32_to_str:
    mov edi, snk_num_buf
    mov ebx, 10
    xor ecx, ecx
    test eax, eax
    jnz .g_div
    mov byte [edi], '0'
    mov byte [edi + 1], 0
    ret
.g_div:
    xor edx, edx
    div ebx
    add dl, '0'
    push edx
    inc ecx
    test eax, eax
    jnz .g_div
.g_pop:
    pop eax
    mov [edi], al
    inc edi
    loop .g_pop
    mov byte [edi], 0
    ret
v2_run_oldpac:
    mov dword [pac_x], 196
    mov dword [pac_y], 196
    mov dword [pac_vx], 4
    mov dword [pac_vy], 0
    mov dword [gst_x], 560
    mov dword [gst_y], 390
    mov dword [pac_score], 0
    mov byte [pac_over], 0
    mov byte [pac_win], 0
    mov ecx, 0
    mov eax, 215
.init_dots:
    mov [dot_x + ecx * 4], eax
    mov dword [dot_y + ecx * 4], 235
    test ecx, 1
    jz .d_row
    mov dword [dot_y + ecx * 4], 355
.d_row:
    mov byte [dot_alive + ecx], 1
    add eax, 24
    inc ecx
    cmp ecx, 16
    jl .init_dots

.pac_loop:
    mov dword [r_x], 170
    mov dword [r_y], 168
    mov dword [r_w], 460
    mov dword [r_h], 285
    mov dword [r_rgb], 0x00090D16
    call k_fill_rect
    mov dword [r_x], 182
    mov dword [r_y], 180
    mov dword [r_w], 436
    mov dword [r_h], 4
    mov dword [r_rgb], 0x002563EB
    call k_fill_rect
    mov dword [r_y], 418
    call k_fill_rect
    mov dword [r_x], 260
    mov dword [r_y], 275
    mov dword [r_w], 100
    mov dword [r_h], 24
    call k_fill_rect
    mov dword [r_x], 440
    call k_fill_rect

    xor ecx, ecx
.draw_dots:
    cmp ecx, 16
    jge .draw_actors
    cmp byte [dot_alive + ecx], 1
    jne .next_dot
    mov eax, [dot_x + ecx * 4]
    mov [r_x], eax
    mov eax, [dot_y + ecx * 4]
    mov [r_y], eax
    mov dword [r_w], 6
    mov dword [r_h], 6
    mov dword [r_rgb], 0x00FDE047
    push ecx
    call k_fill_rect
    pop ecx
.next_dot:
    inc ecx
    jmp .draw_dots

.draw_actors:
    mov eax, [pac_x]
    mov [r_x], eax
    mov eax, [pac_y]
    mov [r_y], eax
    mov dword [r_w], 18
    mov dword [r_h], 18
    mov dword [r_rgb], 0x00FACC15
    call k_fill_rect
    mov eax, [gst_x]
    mov [r_x], eax
    mov eax, [gst_y]
    mov [r_y], eax
    mov dword [r_rgb], 0x00F43F5E
    call k_fill_rect

    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x00FACC15
    mov dword [t_px], 186
    mov dword [t_py], 428
    mov esi, pac_hud
    call k_print_xy
    mov eax, [pac_score]
    call game_u32_to_str
    mov dword [t_px], 242
    mov dword [t_py], 428
    mov esi, snk_num_buf
    call k_print_xy

    cmp byte [pac_over], 1
    jne .chk_win_banner
    mov dword [r_x], 245
    mov dword [r_y], 272
    mov dword [r_w], 310
    mov dword [r_h], 42
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00F87171
    mov dword [t_px], 274
    mov dword [t_py], 285
    mov esi, pac_over_txt
    call k_print_xy
    jmp .pac_flip

.chk_win_banner:
    cmp byte [pac_win], 1
    jne .pac_flip
    mov dword [r_x], 245
    mov dword [r_y], 272
    mov dword [r_w], 310
    mov dword [r_h], 42
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect
    mov dword [t_fg_rgb], 0x004ADE80
    mov dword [t_px], 274
    mov dword [t_py], 285
    mov esi, pac_win_txt
    call k_print_xy

.pac_flip:
    call k_flip_screen
    mov eax, 25
    call k_sleep_ms

.pac_poll:
    in al, 0x64
    test al, 0x01
    jz .pac_step
    in al, 0x60
    cmp al, 0x01
    je .pac_exit
    cmp al, 0x13
    je v2_run_oldpac
    cmp al, 0x11
    jne .pk_s
    mov dword [pac_vx], 0
    mov dword [pac_vy], -4
    jmp .pac_poll
.pk_s:
    cmp al, 0x1F
    jne .pk_a
    mov dword [pac_vx], 0
    mov dword [pac_vy], 4
    jmp .pac_poll
.pk_a:
    cmp al, 0x1E
    jne .pk_d
    mov dword [pac_vx], -4
    mov dword [pac_vy], 0
    jmp .pac_poll
.pk_d:
    cmp al, 0x20
    jne .pac_poll
    mov dword [pac_vx], 4
    mov dword [pac_vy], 0
    jmp .pac_poll

.pac_step:
    cmp byte [pac_over], 1
    je .pac_loop
    cmp byte [pac_win], 1
    je .pac_loop
    mov eax, [pac_x]
    add eax, [pac_vx]
    cmp eax, 186
    jl .py_move
    cmp eax, 598
    jg .py_move
    mov [pac_x], eax
.py_move:
    mov eax, [pac_y]
    add eax, [pac_vy]
    cmp eax, 188
    jl .ghost_ai
    cmp eax, 396
    jg .ghost_ai
    mov [pac_y], eax
.ghost_ai:
    mov eax, [pac_x]
    cmp [gst_x], eax
    je .gy_ai
    jl .gx_inc
    sub dword [gst_x], 1
    jmp .gy_ai
.gx_inc:
    add dword [gst_x], 1
.gy_ai:
    mov eax, [pac_y]
    cmp [gst_y], eax
    je .chk_dots
    jl .gy_inc
    sub dword [gst_y], 1
    jmp .chk_dots
.gy_inc:
    add dword [gst_y], 1
.chk_dots:
    xor ecx, ecx
.cd_loop:
    cmp ecx, 16
    jge .chk_ghost_hit
    cmp byte [dot_alive + ecx], 1
    jne .cd_next
    mov eax, [pac_x]
    sub eax, [dot_x + ecx * 4]
    cmp eax, -14
    jl .cd_next
    cmp eax, 14
    jg .cd_next
    mov eax, [pac_y]
    sub eax, [dot_y + ecx * 4]
    cmp eax, -14
    jl .cd_next
    cmp eax, 14
    jg .cd_next
    mov byte [dot_alive + ecx], 0
    add dword [pac_score], 10
    push ecx
    mov ax, 1046
    mov edx, 20
    call k_tone_ms
    pop ecx
    cmp dword [pac_score], 160
    jl .cd_next
    mov byte [pac_win], 1
    mov ax, 1318
    mov edx, 120
    call k_tone_ms
    jmp .pac_loop
.cd_next:
    inc ecx
    jmp .cd_loop
.chk_ghost_hit:
    mov eax, [pac_x]
    sub eax, [gst_x]
    cmp eax, -14
    jl .pac_loop
    cmp eax, 14
    jg .pac_loop
    mov eax, [pac_y]
    sub eax, [gst_y]
    cmp eax, -14
    jl .pac_loop
    cmp eax, 14
    jg .pac_loop
    mov byte [pac_over], 1
    mov ax, 196
    mov edx, 120
    call k_tone_ms
    jmp .pac_loop
.pac_exit:
    mov byte [mclk], 0
    mov byte [midx], 0
    jmp v2_render_frame

snake_installed db 0
snk_score       dd 0
snk_best        dd 0
snk_len         dd 4
snk_dir         db 3
snk_over        db 0
snk_fx          dd 15
snk_fy          dd 10
snk_bx          times 64 dd 0
snk_by          times 64 dd 0
snk_num_buf     times 16 db 0
snk_title       db 'OldSnake Arcade v1.0', 0
snk_scr_lbl     db 'Score:', 0
snk_bst_lbl     db 'Best:', 0
snk_hint        db 'WASD: Move | R: Retry | ESC: Exit', 0
snk_over_msg    db 'GAME OVER! Press R or ESC', 0
pac_x           dd 196
pac_y           dd 196
pac_vx          dd 4
pac_vy          dd 0
gst_x           dd 560
gst_y           dd 390
pac_score       dd 0
pac_over        db 0
pac_win         db 0
dot_x           times 16 dd 0
dot_y           times 16 dd 0
dot_alive       times 16 db 1
pac_hud         db 'Score:      | WASD: Move | R: Retry | ESC: Oldooe', 0
pac_over_txt    db 'CAUGHT BY GHOST! Press R', 0
pac_win_txt     db 'YOU WIN! All dots eaten! (R)', 0