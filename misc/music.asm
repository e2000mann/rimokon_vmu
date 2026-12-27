NOTE_REST = $00
NOTE_END  = $FF

NOTE_G4   = $47
NOTE_A4   = $5B
NOTE_B4   = $6D
NOTE_C5   = $75
NOTE_D5   = $84
NOTE_E5   = $92
NOTE_F5   = $98
NOTE_G5   = $A3
NOTE_A5   = $AD
NOTE_B5   = $B6
NOTE_C6   = $BB

Music_Start:
    clr1    p1, 7           ; Keep P1.7 latch low so Timer 1 controls the pin [5.3.2]
    set1    p1ddr, 7        ; 1 = Output mode on P1.7 (enables speaker output!) [5.3.2]
    set1    p1fcr, 7        ; 1 = Route Timer 1 PWM pulse to P1.7 [5.3.2]
    mov     #0, note_index
    mov     #1, note_timer
    mov     #1, song_active
    ret

Music_Tick:
    ld      song_active
    bz      .done
    dec     note_timer
    ld      note_timer
    bnz     .done

    ; Fetch pitch byte
    ld      note_index
    mov     #<Song_Data, trl
    mov     #>Song_Data, trh
    ldc
    st      b

    ; Check for End-of-Song ($FF) -> Loop back to start!
    sub     #NOTE_END
    bz      .loop

    ; Fetch duration byte
    inc     note_index
    ld      note_index
    ldc
    st      note_timer
    inc     note_index

    ; Check for Rest ($00)
    ld      b
    bz      .rest

    ; Stop timer briefly so new T1LR/T1LC values latch cleanly
    mov     #$10, t1cnt
    ld      b
    st      t1lr

    ; Calculate 50% duty cycle: T1LC = T1LR + ((256 - T1LR) / 2)
    clr1    psw, 7
    mov     #0, acc
    sub     b
    clr1    psw, 7          ; Clear borrow left by sub
    rorc
    add     b
    st      t1lc

    mov     #$50, t1cnt     ; Start PWM output
    ret

.rest:
    mov     #0, t1cnt
    clr1    p1, 7
    ret

.loop:
    mov     #0, note_index     ; Reset index to beginning of Song_Data
    mov     #1, note_timer   ; Load first note immediately
    jmpf    Music_Tick       ; Process note 0 right now

.done:
    ret

Song_Data:
    .byte NOTE_C5, 16, NOTE_REST, 2
    .byte NOTE_C5, 16, NOTE_REST, 2
    .byte NOTE_G5, 16, NOTE_REST, 2
    .byte NOTE_G5, 16, NOTE_REST, 2
    .byte NOTE_A5, 16, NOTE_REST, 2
    .byte NOTE_A5, 16, NOTE_REST, 2
    .byte NOTE_G5, 32, NOTE_REST, 4
    .byte NOTE_END, 0