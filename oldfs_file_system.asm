oldfs_get_note_lba:
    movzx eax, byte [oldfs_note_slot]
    and eax, 3
    add eax, 100
    ret

oldfs_get_art_lba:
    movzx eax, byte [oldfs_art_slot]
    cmp eax, 2
    jbe .art_s_ok
    xor eax, eax
    mov [oldfs_art_slot], al
.art_s_ok:
    imul eax, 360
    add eax, 110
    ret

oldfs_probe_storage:
    pushad
    mov dx, 0x1F7
    in al, dx
    cmp al, 0xFF
    je .is_usb
    or al, al
    jz .is_usb
    mov dx, 0x1F6
    mov al, 0xA0
    out dx, al
    mov dx, 0x1F7
    mov al, 0xEC
    out dx, al
    mov ecx, 5000
.p_wt:
    in al, dx
    test al, 0x08
    jnz .has_ata
    test al, 0x01
    jnz .is_usb
    loop .p_wt
.is_usb:
    mov byte [oldfs_target], 2
    popad
    ret
.has_ata:
    mov dx, 0x1F0
    mov ecx, 256
    rep insw
    mov byte [oldfs_target], 1
    popad
    ret

oldfs_save_note:
    pushad
    mov edi, 0x00018000
    mov ecx, 512
    xor al, al
    rep stosb
    mov dword [0x00018000], 'OLDF'
    mov dword [0x00018004], 'S300'
    mov eax, [v2_nlen]
    mov [0x00018008], eax
    mov esi, v2_nbuf
    mov edi, 0x00018010
    mov ecx, 64
    rep movsb

    call oldfs_get_note_lba
    mov ecx, 1
    mov edi, 0x00018000
    call oldfs_write_sectors
    mov [oldfs_status], al
    popad
    ret

oldfs_load_note:
    pushad
    call oldfs_get_note_lba
    mov ecx, 1
    mov edi, 0x00018000
    call oldfs_read_sectors
    or al, al
    jnz .err_ln
    cmp dword [0x00018000], 'OLDF'
    jne .err_ln
    mov eax, [0x00018008]
    cmp eax, 50
    jbe .len_ok
    mov eax, 50
.len_ok:
    mov [v2_nlen], eax
    mov esi, 0x00018010
    mov edi, v2_nbuf
    mov ecx, 64
    rep movsb
    mov byte [oldfs_status], 0
    popad
    ret
.err_ln:
    mov byte [oldfs_status], 1
    popad
    ret

oldfs_delete_note:
    pushad
    mov edi, 0x00018000
    mov ecx, 512
    xor al, al
    rep stosb
    call oldfs_get_note_lba
    mov ecx, 1
    mov edi, 0x00018000
    call oldfs_write_sectors
    mov [oldfs_status], al
    popad
    ret
oldfs_del_note equ oldfs_delete_note

oldfs_save_art:
    pushad
    mov edi, 0x00018200
    mov ecx, 512
    xor al, al
    rep stosb
    mov dword [0x00018200], 'OLDA'
    mov dword [0x00018204], 'RT30'
    call oldfs_get_art_lba
    push eax
    mov ecx, 1
    mov edi, 0x00018200
    call oldfs_write_sectors
    pop eax
    or al, al
    jnz .err_sa
    inc eax
    mov ecx, 350
    mov edi, 0x00300000
    call oldfs_write_sectors
    mov [oldfs_status], al
    popad
    ret
.err_sa:
    mov byte [oldfs_status], 1
    popad
    ret
oldfs_save_paint equ oldfs_save_art

oldfs_load_art:
    pushad
    call oldfs_get_art_lba
    push eax
    mov ecx, 1
    mov edi, 0x00018200
    call oldfs_read_sectors
    pop eax
    or al, al
    jnz .err_la
    cmp dword [0x00018200], 'OLDA'
    jne .err_la
    inc eax
    mov ecx, 350
    mov edi, 0x00300000
    call oldfs_read_sectors
    mov [oldfs_status], al
    popad
    ret
.err_la:
    mov byte [oldfs_status], 1
    popad
    ret
oldfs_load_paint equ oldfs_load_art

oldfs_delete_art:
    pushad
    mov edi, 0x00018200
    mov ecx, 512
    xor al, al
    rep stosb
    call oldfs_get_art_lba
    mov ecx, 1
    mov edi, 0x00018200
    call oldfs_write_sectors
    mov [oldfs_status], al
    popad
    ret
oldfs_del_paint equ oldfs_delete_art

oldfs_write_sectors:
    pushad
    mov [fs_lba], eax
    mov [fs_cnt], ecx
    mov [fs_buf], edi
    cmp byte [oldfs_target], 2
    je .try_usb_w
    call oldfs_ata_write
    or al, al
    jz .wr_ok
.try_usb_w:
    call oldfs_bios_write
    or al, al
    jz .wr_ok
    popad
    mov al, 1
    ret
.wr_ok:
    popad
    xor al, al
    ret

oldfs_read_sectors:
    pushad
    mov [fs_lba], eax
    mov [fs_cnt], ecx
    mov [fs_buf], edi
    cmp byte [oldfs_target], 2
    je .try_usb_r
    call oldfs_ata_read
    or al, al
    jz .rd_ok
.try_usb_r:
    call oldfs_bios_read
    or al, al
    jz .rd_ok
    popad
    mov al, 1
    ret
.rd_ok:
    popad
    xor al, al
    ret

oldfs_rw_sectors:
    cmp byte [fs_is_write], 1
    je oldfs_write_sectors
    jmp oldfs_read_sectors

oldfs_ata_write:
    mov ebx, [fs_lba]
    mov ecx, [fs_cnt]
    mov esi, [fs_buf]
.aw_loop:
    push ecx
    push ebx
    mov dx, 0x1F6
    mov eax, ebx
    shr eax, 24
    or al, 0xE0
    out dx, al
    mov dx, 0x1F2
    mov al, 1
    out dx, al
    mov dx, 0x1F3
    mov al, bl
    out dx, al
    mov dx, 0x1F4
    mov al, bh
    out dx, al
    mov dx, 0x1F5
    mov eax, ebx
    shr eax, 16
    out dx, al
    mov dx, 0x1F7
    mov al, 0x30
    out dx, al
    mov ecx, 50000
.aw_wait:
    in al, dx
    test al, 0x80
    jnz .aw_nxt
    test al, 0x08
    jnz .aw_xfer
    test al, 0x01
    jnz .aw_fail
.aw_nxt:
    loop .aw_wait
    jmp .aw_fail
.aw_xfer:
    mov dx, 0x1F0
    mov ecx, 256
    rep outsw
    mov dx, 0x1F7
    mov al, 0xE7
    out dx, al
    pop ebx
    pop ecx
    inc ebx
    loop .aw_loop
    xor al, al
    ret
.aw_fail:
    pop ebx
    pop ecx
    mov al, 1
    ret

oldfs_ata_read:
    mov ebx, [fs_lba]
    mov ecx, [fs_cnt]
    mov edi, [fs_buf]
.ar_loop:
    push ecx
    push ebx
    mov dx, 0x1F6
    mov eax, ebx
    shr eax, 24
    or al, 0xE0
    out dx, al
    mov dx, 0x1F2
    mov al, 1
    out dx, al
    mov dx, 0x1F3
    mov al, bl
    out dx, al
    mov dx, 0x1F4
    mov al, bh
    out dx, al
    mov dx, 0x1F5
    mov eax, ebx
    shr eax, 16
    out dx, al
    mov dx, 0x1F7
    mov al, 0x20
    out dx, al
    mov ecx, 50000
.ar_wait:
    in al, dx
    test al, 0x80
    jnz .ar_nxt
    test al, 0x08
    jnz .ar_xfer
    test al, 0x01
    jnz .ar_fail
.ar_nxt:
    loop .ar_wait
    jmp .ar_fail
.ar_xfer:
    mov dx, 0x1F0
    mov ecx, 256
    rep insw
    pop ebx
    pop ecx
    inc ebx
    loop .ar_loop
    xor al, al
    ret
.ar_fail:
    pop ebx
    pop ecx
    mov al, 1
    ret

oldfs_bios_write:
    mov byte [bios_fn], 0x43
    jmp oldfs_bios_transfer
oldfs_bios_read:
    mov byte [bios_fn], 0x42

oldfs_bios_transfer:
    mov ebx, [fs_lba]
    mov ecx, [fs_cnt]
    mov esi, [fs_buf]
.b_sec_loop:
    push ecx
    push ebx
    push esi

    cmp byte [bios_fn], 0x43
    jne .prep_dap
    mov edi, 0x00007000
    mov ecx, 128
    rep movsd

.prep_dap:
    mov dword [0x00007200], 0x00010010
    mov dword [0x00007204], 0x00007000
    mov [0x00007208], ebx
    mov dword [0x0000720C], 0

    mov al, [bios_fn]
    mov [0x00007210], al
    mov dl, [0x0508]
    cmp dl, 0x80
    jae .dl_ok
    mov dl, 0x80
.dl_ok:
    mov [0x00007211], dl

    call oldfs_exec_int13

    cmp byte [0x00007212], 0
    jne .b_fail

    cmp byte [bios_fn], 0x42
    jne .b_next
    pop edi
    push edi
    mov esi, 0x00007000
    mov ecx, 128
    rep movsd

.b_next:
    pop esi
    pop ebx
    pop ecx
    add esi, 512
    inc ebx
    dec ecx
    jnz near .b_sec_loop
    xor al, al
    ret

.b_fail:
    pop esi
    pop ebx
    pop ecx
    mov al, 1
    ret

oldfs_exec_int13:
    cli
    sgdt [saved_gdt]
    mov [saved_esp], esp

    mov esi, .pm16_tramp
    mov edi, 0x00007380
    mov ecx, 24
    rep movsb

    mov esi, .rm_stub_start
    mov edi, 0x00007300
    mov ecx, .rm_stub_end - .rm_stub_start
    rep movsb

    mov eax, .pm32
    mov [0x00007334], eax

    lgdt [apm_gdt_desc]
    jmp 0x0018:0x00007380

.pm16_tramp:
    db 0xB8, 0x20, 0x00, 0x8E, 0xD8, 0x8E, 0xC0, 0x8E, 0xD0
    db 0x0F, 0x20, 0xC0, 0x66, 0x83, 0xE0, 0xFE, 0x0F, 0x22, 0xC0
    db 0xEA, 0x00, 0x73, 0x00, 0x00

.rm_stub_start:
    db 0x31, 0xC0, 0x8E, 0xD8, 0x8E, 0xC0, 0x8E, 0xD0
    db 0xBC, 0x00, 0x6F, 0xFB
    db 0x8A, 0x26, 0x10, 0x72
    db 0x8A, 0x16, 0x11, 0x72
    db 0xBE, 0x00, 0x72
    db 0xCD, 0x13
    db 0x72, 0x07
    db 0xC6, 0x06, 0x12, 0x72, 0x00
    db 0xEB, 0x05
    db 0xC6, 0x06, 0x12, 0x72, 0x01
    db 0xFA
    db 0x0F, 0x20, 0xC0, 0x66, 0x83, 0xC8, 0x01, 0x0F, 0x22, 0xC0
    db 0x66, 0xEA
    dd 0x00000000
    dw 0x0008
.rm_stub_end:

.pm32:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    lgdt [saved_gdt]
    mov esp, [saved_esp]
    ret

saved_gdt       dw 0, 0, 0
saved_esp       dd 0
bios_fn         db 0
oldfs_note_slot db 0
oldfs_art_slot  db 0
oldfs_target    db 2
fs_is_write     db 0
fs_lba          dd 0
fs_cnt          dd 0
fs_buf          dd 0
oldfs_status    db 0
oldfs_msg_ok    db 'OldFS: Saved!', 0
oldfs_msg_ld    db 'OldFS: Loaded!', 0
oldfs_msg_del   db 'OldFS: Deleted!', 0
oldfs_msg_err   db 'OldFS: Disk/USB Error', 0
