v2_scan_oldfs_files:
    pushad
    mov byte [fe_has_note], 0
    mov byte [fe_has_paint], 0

    call oldfs_get_note_lba
    mov ecx, 1
    mov edi, 0x00018000
    call oldfs_read_sectors
    or al, al
    jnz .chk_art_scan
    cmp dword [0x00018000], 'OLDF'
    jne .chk_art_scan
    mov byte [fe_has_note], 1

.chk_art_scan:
    call oldfs_get_art_lba
    mov ecx, 1
    mov edi, 0x00018200
    call oldfs_read_sectors
    or al, al
    jnz .scan_done
    cmp dword [0x00018200], 'OLDA'
    jne .scan_done
    mov byte [fe_has_paint], 1

.scan_done:
    popad
    ret

v2_draw_fe_win:
    mov byte [t_transp], 1
    mov dword [t_fg_rgb], 0x000F172A
    mov dword [t_px], 170
    mov dword [t_py], 132
    mov esi, fe_sub_lbl
    call k_print_xy

    ; Botao Refresh (X=545..635, Y=128..152)
    mov dword [r_x], 545
    mov dword [r_y], 128
    mov dword [r_w], 90
    mov dword [r_h], 24
    mov dword [r_rgb], 0x002563EB
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 562
    mov dword [t_py], 132
    mov esi, fe_btn_ref
    call k_print_xy

    ; Seletor de Slot Note (X=170..340, Y=156..178) e Slot Art (X=355..525, Y=156..178)
    mov dword [r_x], 170
    mov dword [r_y], 156
    mov dword [r_w], 170
    mov dword [r_h], 22
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FACC15
    mov dword [t_px], 180
    mov dword [t_py], 159
    mov esi, fe_nslot_lbl
    call k_print_xy
    mov al, [oldfs_note_slot]
    add al, '1'
    mov dword [t_px], 316
    call k_putchar_xy

    mov dword [r_x], 355
    mov dword [r_y], 156
    mov dword [r_w], 170
    mov dword [r_h], 22
    mov dword [r_rgb], 0x001E293B
    call k_fill_rect
    mov dword [t_fg_rgb], 0x0038BDF8
    mov dword [t_px], 365
    mov dword [t_py], 159
    mov esi, fe_aslot_lbl
    call k_print_xy
    mov al, [oldfs_art_slot]
    add al, '1'
    mov dword [t_px], 501
    call k_putchar_xy

    ; Linha 1: Nota do Slot Atual (Y=188..216)
    mov dword [r_x], 170
    mov dword [r_y], 188
    mov dword [r_w], 455
    mov dword [r_h], 28
    mov dword [r_rgb], 0x00E2E8F0
    call k_fill_rect

    cmp byte [fe_has_note], 1
    jne .no_note_row
    mov dword [t_fg_rgb], 0x000F172A
    mov dword [t_px], 180
    mov dword [t_py], 194
    mov esi, fe_f1_name
    call k_print_xy

    mov dword [r_x], 460
    mov dword [r_y], 190
    mov dword [r_w], 75
    mov dword [r_h], 24
    mov dword [r_rgb], 0x0016A34A
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 480
    mov dword [t_py], 194
    mov esi, fe_btn_open
    call k_print_xy

    mov dword [r_x], 545
    mov dword [r_y], 190
    mov dword [r_w], 70
    mov dword [r_h], 24
    mov dword [r_rgb], 0x00DC2626
    call k_fill_rect
    mov dword [t_px], 566
    mov esi, pt_b_del
    call k_print_xy
    jmp .draw_art_row

.no_note_row:
    mov dword [t_fg_rgb], 0x0064748B
    mov dword [t_px], 180
    mov dword [t_py], 194
    mov esi, fe_empty_n
    call k_print_xy

    ; Linha 2: Desenho do Slot Atual (Y=248..276)
.draw_art_row:
    mov dword [r_x], 170
    mov dword [r_y], 248
    mov dword [r_w], 455
    mov dword [r_h], 28
    mov dword [r_rgb], 0x00E2E8F0
    call k_fill_rect

    cmp byte [fe_has_paint], 1
    jne .no_art_row
    mov dword [t_fg_rgb], 0x000F172A
    mov dword [t_px], 180
    mov dword [t_py], 254
    mov esi, fe_f2_name
    call k_print_xy

    mov dword [r_x], 460
    mov dword [r_y], 250
    mov dword [r_w], 75
    mov dword [r_h], 24
    mov dword [r_rgb], 0x0016A34A
    call k_fill_rect
    mov dword [t_fg_rgb], 0x00FFFFFF
    mov dword [t_px], 480
    mov dword [t_py], 254
    mov esi, fe_btn_open
    call k_print_xy

    mov dword [r_x], 545
    mov dword [r_y], 250
    mov dword [r_w], 70
    mov dword [r_h], 24
    mov dword [r_rgb], 0x00DC2626
    call k_fill_rect
    mov dword [t_px], 566
    mov esi, pt_b_del
    call k_print_xy
    ret

.no_art_row:
    mov dword [t_fg_rgb], 0x0064748B
    mov dword [t_px], 180
    mov dword [t_py], 254
    mov esi, fe_empty_a
    call k_print_xy
    ret

fe_has_note  db 0
fe_has_paint db 0
fe_sub_lbl   db 'OldFS v3.0 Multi-Slot Explorer', 0
fe_btn_ref   db 'Refresh', 0
fe_nslot_lbl db 'Note Slot: #', 0
fe_aslot_lbl db 'Art Slot:  #', 0
fe_f1_name   db 'note_slot.txt (512 B)', 0
fe_f2_name   db 'drawing_slot.art (179 KB)', 0
fe_btn_open  db 'Open', 0
fe_empty_n   db '[Empty Note Slot - Click to switch]', 0
fe_empty_a   db '[Empty Art Slot - Click to switch]', 0
v2_i_fe db 'OldFE', 0