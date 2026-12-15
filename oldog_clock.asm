; === OldClock v1.0 - CMOS Clock, Background Timer & Alarm ===

v2_draw_clock_win:
    mov dword [r_x], 175
    mov dword [r_y], 136
    mov dword [r_w], 450
    mov dword [r_h], 68
    mov dword [r_rgb], 0x000F172A
    call k_fill_rect

    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x0038BDF8
    mov dword [t_px], 192
    mov dword [t_py], 146
    mov esi, clk_lbl_now
    call k_print_xy

    call k_get_cmos_str
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 192
    mov dword [t_py], 174
    mov esi, cmos_buf
    call k_print_xy

    mov dword [r_x], 175
    mov dword [r_y], 216
    mov dword [r_w], 450
    mov dword [r_h], 114
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect

    mov dword [t_fg_rgb], 0x00FACC15
    mov dword [t_px], 192
    mov dword [t_py], 226
    mov esi, clk_lbl_tmr
    call k_print_xy

    mov eax, [clk_tmr_sec]
    xor edx, edx
    mov ebx, 60
    div ebx
    call clk_fmt_2d
    mov [clk_tmr_str], al
    mov [clk_tmr_str + 1], ah
    mov eax, edx
    call clk_fmt_2d
    mov [clk_tmr_str + 3], al
    mov [clk_tmr_str + 4], ah

    mov dword [t_fg_rgb], 0x004ADE80
    mov dword [t_px], 192
    mov dword [t_py], 254
    mov esi, clk_tmr_str
    call k_print_xy

    mov dword [r_x], 192
    mov dword [r_y], 286
    mov dword [r_w], 72
    mov dword [r_h], 30
    mov dword [r_rgb], 0x00334155
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 214
    mov dword [t_py], 293
    mov esi, clk_b_1m
    call k_print_xy

    mov dword [r_x], 274
    call k_fill_rect
    mov dword [t_px], 292
    mov esi, clk_b_10s
    call k_print_xy

    mov dword [r_x], 356
    mov dword [r_w], 104
    mov dword [r_rgb], 0x0016A34A
    cmp byte [clk_tmr_run], 1
    jne .tmr_b_lbl
    mov dword [r_rgb], 0x00EA580C
.tmr_b_lbl:
    call k_fill_rect
    mov dword [t_px], 384
    mov esi, clk_b_start
    cmp byte [clk_tmr_run], 1
    jne .tmr_b_pr
    mov esi, clk_b_stop
.tmr_b_pr:
    call k_print_xy

    mov dword [r_x], 470
    mov dword [r_w], 84
    mov dword [r_rgb], 0x00DC2626
    call k_fill_rect
    mov dword [t_px], 492
    mov esi, clk_b_rst
    call k_print_xy

    mov dword [r_x], 175
    mov dword [r_y], 342
    mov dword [r_w], 450
    mov dword [r_h], 114
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect

    mov dword [t_fg_rgb], 0x00C084FC
    mov dword [t_px], 192
    mov dword [t_py], 352
    mov esi, clk_lbl_alm
    call k_print_xy

    movzx eax, byte [clk_alm_h]
    call clk_fmt_2d
    mov [clk_alm_str], al
    mov [clk_alm_str + 1], ah
    movzx eax, byte [clk_alm_m]
    call clk_fmt_2d
    mov [clk_alm_str + 3], al
    mov [clk_alm_str + 4], ah

    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 192
    mov dword [t_py], 380
    mov esi, clk_alm_str
    call k_print_xy

    mov dword [t_fg_rgb], 0x0094A3B8
    mov esi, clk_alm_off
    cmp byte [clk_alm_on], 1
    jne .alm_st_pr
    mov dword [t_fg_rgb], 0x004ADE80
    mov esi, clk_alm_on_s
.alm_st_pr:
    mov dword [t_px], 270
    mov dword [t_py], 380
    call k_print_xy

    mov dword [r_x], 192
    mov dword [r_y], 412
    mov dword [r_w], 96
    mov dword [r_h], 30
    mov dword [r_rgb], 0x00334155
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 212
    mov dword [t_py], 419
    mov esi, clk_b_hr
    call k_print_xy

    mov dword [r_x], 298
    call k_fill_rect
    mov dword [t_px], 322
    mov esi, clk_b_mn
    call k_print_xy

    mov dword [r_x], 404
    mov dword [r_w], 150
    mov dword [r_rgb], 0x007C3AED
    call k_fill_rect
    mov dword [t_px], 430
    mov esi, clk_b_tog
    call k_print_xy
    ret
clk_fmt_2d:
    xor edx, edx
    mov ebx, 10
    div ebx
    add al, '0'
    add dl, '0'
    mov ah, dl
    ret

clk_handle_click:
    cmp dword [my], 286
    jl .chk_alm_btns
    cmp dword [my], 316
    jg .chk_alm_btns
    cmp dword [mx], 192
    jl .clk_ret
    cmp dword [mx], 264
    jle .tmr_add_1m
    cmp dword [mx], 274
    jl .clk_ret
    cmp dword [mx], 346
    jle .tmr_add_10s
    cmp dword [mx], 356
    jl .clk_ret
    cmp dword [mx], 460
    jle .tmr_toggle
    cmp dword [mx], 470
    jl .clk_ret
    cmp dword [mx], 554
    jle .tmr_reset
    ret
.tmr_add_1m:
    add dword [clk_tmr_sec], 60
    ret
.tmr_add_10s:
    add dword [clk_tmr_sec], 10
    ret
.tmr_toggle:
    cmp dword [clk_tmr_sec], 0
    je .clk_ret
    xor byte [clk_tmr_run], 1
    ret
.tmr_reset:
    mov byte [clk_tmr_run], 0
    mov dword [clk_tmr_sec], 0
    ret
.chk_alm_btns:
    cmp dword [my], 412
    jl .clk_ret
    cmp dword [my], 442
    jg .clk_ret
    cmp dword [mx], 192
    jl .clk_ret
    cmp dword [mx], 288
    jle .alm_inc_h
    cmp dword [mx], 298
    jl .clk_ret
    cmp dword [mx], 394
    jle .alm_inc_m
    cmp dword [mx], 404
    jl .clk_ret
    cmp dword [mx], 554
    jle .alm_toggle
    ret
.alm_inc_h:
    inc byte [clk_alm_h]
    cmp byte [clk_alm_h], 24
    jb .clk_ret
    mov byte [clk_alm_h], 0
    ret
.alm_inc_m:
    inc byte [clk_alm_m]
    cmp byte [clk_alm_m], 60
    jb .clk_ret
    mov byte [clk_alm_m], 0
    ret
.alm_toggle:
    xor byte [clk_alm_on], 1
    ret
.clk_ret:
    ret

clk_background_second_tick:
    cmp byte [clk_tmr_run], 1
    jne .chk_alarm_bg
    cmp dword [clk_tmr_sec], 0
    je .tmr_stop_bg
    dec dword [clk_tmr_sec]
    cmp dword [clk_tmr_sec], 0
    jne .chk_alarm_bg
.tmr_stop_bg:
    mov byte [clk_tmr_run], 0
    call clk_ring_melody
.chk_alarm_bg:
    cmp byte [clk_alm_on], 1
    jne .bg_done
    mov al, 0x04
    out 0x70, al
    in al, 0x71
    call clk_bcd_to_bin
    cmp al, [clk_alm_h]
    jne .bg_done
    mov al, 0x02
    out 0x70, al
    in al, 0x71
    call clk_bcd_to_bin
    cmp al, [clk_alm_m]
    jne .bg_done
    mov byte [clk_alm_on], 0
    call clk_ring_melody
.bg_done:
    ret

clk_bcd_to_bin:
    movzx edx, al
    and al, 0x0F
    shr edx, 4
    imul edx, 10
    add al, dl
    ret

clk_ring_melody:
    mov ax, 988
    mov edx, 140
    call k_tone_ms
    mov ax, 1318
    mov edx, 220
    call k_tone_ms
    ret

clk_tmr_sec  dd 0
clk_tmr_run  db 0
clk_alm_h    db 7
clk_alm_m    db 30
clk_alm_on   db 0
clk_tmr_str  db '00:00', 0
clk_alm_str  db '07:30', 0
v2_w_clock   db 'OldClock - Alarm & Timer', 0
v2_i_clock   db 'OldClock', 0
clk_lbl_now  db 'Current System Time (CMOS RTC):', 0
clk_lbl_tmr  db 'Countdown Timer (Background):', 0
clk_lbl_alm  db 'Daily Alarm:', 0
clk_alm_off  db '[ARMED: OFF]', 0
clk_alm_on_s db '[ARMED: ON!]', 0
clk_b_1m     db '+1m', 0
clk_b_10s    db '+10s', 0
clk_b_start  db 'Start', 0
clk_b_stop   db 'Pause', 0
clk_b_rst    db 'Reset', 0
clk_b_hr     db 'Hour +', 0
clk_b_mn     db 'Min +', 0
clk_b_tog    db 'Arm / Disarm', 0