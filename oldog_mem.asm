; === OldOS Dynamic Heap Memory Allocator (k_malloc / k_free at 0x00300000) ===

mem_init_heap:
    mov dword [heap_top], 0x00300000
    xor eax, eax
    mov edi, proc_bytes
    mov ecx, 16
    rep stosd
    mov edi, proc_ptr
    mov ecx, 16
    rep stosd
    ret

k_malloc_app:
    ; Entrada: AL = App ID (1..12)
    ; Se o app ja esta aberto na multitarefa, mantem o bloco atual!
    movzx ecx, al
    cmp dword [proc_bytes + ecx * 4], 0
    jne .km_done

    mov eax, [app_req_bytes + ecx * 4]
    test eax, eax
    jz .km_done

    mov edx, [heap_top]
    mov [proc_ptr + ecx * 4], edx
    mov [proc_bytes + ecx * 4], eax
    add [heap_top], eax

    ; Se for o OldPaint (ID 8), atualiza ponteiro do canvas e limpa com branco
    cmp cl, 8
    jne .km_done
    mov [paint_buf_ptr], edx
    push ecx
    mov edi, edx
    mov ecx, 124200
    mov ax, 0xFFFF
    rep stosw
    pop ecx
.km_done:
    ret

k_free_app:
    ; Entrada: AL = App ID (1..12) - devolve a RAM do processo para o sistema!
    movzx ecx, al
    mov dword [proc_bytes + ecx * 4], 0
    mov dword [proc_ptr + ecx * 4], 0
    ; Se nenhum app estiver aberto no momento, compacta o heap de volta para 0x00300000
    cmp dword [mt_mask], 0
    jne .kf_done
    mov dword [heap_top], 0x00300000
.kf_done:
    ret

heap_top       dd 0x00300000
paint_buf_ptr  dd 0x00300000
proc_bytes     times 16 dd 0
proc_ptr       times 16 dd 0
; Tamanho real em bytes requisitado por cada App ID (0..12):
; 1=Note(4KB), 2=Calc(2KB), 4=Web(32KB), 5=Store(16KB), 6=Music(24KB),
; 7=Upd(8KB), 8=Paint(248400B ~242KB), 9=Pong(8KB), 10=Files(16KB), 11=Clock(8KB), 12=Task(12KB)
app_req_bytes  dd 0, 4096, 2048, 0, 32768, 16384, 24576, 8192, 248400, 8192, 16384, 8192, 8192, 16384