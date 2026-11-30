v2_play_s1:
    mov esi, ode_30_notes
    call k_play_melody_ptr
    jmp v2_render_frame
v2_play_s2:
    mov esi, song_imperial
    call k_play_melody_ptr
    jmp v2_render_frame
v2_play_s3:
    mov esi, song_arcade
    call k_play_melody_ptr
    jmp v2_render_frame
v2_play_s4:
    mov esi, song_elise
    call k_play_melody_ptr
    jmp v2_render_frame
v2_play_s5:
    mov esi, song_tetris
    call k_play_melody_ptr
    jmp v2_render_frame