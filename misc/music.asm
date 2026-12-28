NOTE_REST = $00
NOTE_END  = $FF

NOTE_GS4  = $51
NOTE_B4   = $6D
NOTE_CS5  = $7D
NOTE_DS5  = $8B
NOTE_FS5  = $9E
NOTE_GS5  = $A9
NOTE_B5   = $B6
NOTE_CS6  = $BE
NOTE_DS6  = $C6
NOTE_E6   = $C9
NOTE_FS6  = $CF
NOTE_GS6  = $D4

Music_Start:
    clr1    p1, 7           ; Keep P1.7 latch low so Timer 1 controls the pin [5.3.2]
    set1    p1ddr, 7        ; 1 = Output mode on P1.7 (enables speaker output!) [5.3.2]
    set1    p1fcr, 7        ; 1 = Route Timer 1 PWM pulse to P1.7 [5.3.2]
    mov     #<Song_Data, song_ptr_lo
    mov     #>Song_Data, song_ptr_hi
    mov     #1, note_timer
    mov     #1, song_active
    ret

Music_Tick:
    ld      song_active
    bz      .done
    dec     note_timer
    ld      note_timer
    bz      .next_note

    ; Silence the last tick of each note so repeated notes sound separate
    sub     #1
    bz      .silence
.done:
    ret

.next_note:
    ; Fetch pitch byte
    ld      song_ptr_lo
    st      trl
    ld      song_ptr_hi
    st      trh
    mov     #0, acc
    ldc
    st      b

    ; Check for End-of-Song ($FF) -> Loop back to start!
    sub     #NOTE_END
    bz      .loop

    ; Fetch duration byte
    mov     #1, acc
    ldc
    st      note_timer

    ; Advance the 16-bit song pointer to the next note
    ld      song_ptr_lo
    add     #2
    st      song_ptr_lo
    ld      song_ptr_hi
    addc    #0
    st      song_ptr_hi

    ; Check for Rest ($00)
    ld      b
    bz      .silence

    ; Stop timer briefly so new T1LR/T1LC values latch cleanly
    mov     #$10, t1cnt
    ld      b
    st      t1lr

    ; Calculate 50% duty cycle: T1LC = T1LR + ((256 - T1LR) / 2)
    mov     #0, acc
    sub     b
    clr1    psw, 7          ; Clear borrow left by sub
    rorc
    add     b
    st      t1lc

    mov     #$50, t1cnt     ; Start PWM output
    ret

.silence:
    mov     #0, t1cnt
    clr1    p1, 7
    ret

.loop:
    mov     #<Song_Data, song_ptr_lo   ; Back to the beginning of Song_Data
    mov     #>Song_Data, song_ptr_hi
    br      .next_note                 ; Load first note immediately

; Each entry is: pitch, length in ticks (9 ticks = eighth note, 18 = quarter note)
Song_Data:
    ; Bar 1
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    ; Bar 2
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    ; Bar 3
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_GS4, 9
    ; Bar 4
    .byte NOTE_CS5, 9, NOTE_DS5, 9, NOTE_FS5, 9, NOTE_FS5, 9
    .byte NOTE_DS5, 9, NOTE_CS5, 9, NOTE_GS4, 18
    ; Bar 5
    .byte NOTE_REST, 9, NOTE_GS4, 9, NOTE_DS5, 9, NOTE_DS5, 9
    .byte NOTE_DS5, 9, NOTE_DS5, 9, NOTE_CS5, 9, NOTE_B4, 9
    ; Bar 6
    .byte NOTE_CS5, 9, NOTE_B4, 18, NOTE_GS4, 18, NOTE_GS4, 9
    .byte NOTE_B4, 9, NOTE_GS4, 9
    ; Bar 7
    .byte NOTE_CS5, 18, NOTE_CS5, 9, NOTE_B4, 9, NOTE_CS5, 18
    .byte NOTE_CS5, 9, NOTE_DS5, 9
    ; Bar 8
    .byte NOTE_CS5, 9, NOTE_B4, 18, NOTE_GS4, 36, NOTE_REST, 18
    ; Bar 9
    .byte NOTE_GS4, 9, NOTE_DS5, 9, NOTE_DS5, 9, NOTE_DS5, 9
    .byte NOTE_DS5, 9, NOTE_CS5, 9, NOTE_B4, 9
    ; Bar 10
    .byte NOTE_CS5, 9, NOTE_FS5, 18, NOTE_DS5, 18, NOTE_DS5, 9
    .byte NOTE_CS5, 9, NOTE_B4, 9
    ; Bar 11
    .byte NOTE_CS5, 18, NOTE_CS5, 9, NOTE_B4, 9, NOTE_CS5, 18
    .byte NOTE_CS5, 9, NOTE_DS5, 9
    ; Bar 12
    .byte NOTE_CS5, 9, NOTE_B4, 18, NOTE_GS4, 36, NOTE_REST, 9
    ; Bar 13
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    ; Bar 14
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    ; Bar 15
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    .byte NOTE_DS5, 18, NOTE_REST, 9, NOTE_DS5, 9
    ; Bar 16
    .byte NOTE_FS5, 9, NOTE_DS5, 9, NOTE_CS5, 18, NOTE_DS5, 27
    .byte NOTE_REST, 9
    ; Bar 17
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    ; Bar 18
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    ; Bar 19
    .byte NOTE_DS5, 9, NOTE_REST, 9, NOTE_DS5, 9, NOTE_REST, 9
    .byte NOTE_DS5, 18, NOTE_REST, 9, NOTE_CS5, 9
    ; Bar 20
    .byte NOTE_DS5, 9, NOTE_CS5, 9, NOTE_B4, 18, NOTE_GS4, 27
    .byte NOTE_REST, 27
    ; Bar 21
    .byte NOTE_FS5, 18, NOTE_FS5, 18, NOTE_DS5, 9, NOTE_DS5, 9
    ; Bar 22
    .byte NOTE_FS5, 9, NOTE_DS5, 9, NOTE_FS5, 9, NOTE_DS5, 9
    .byte NOTE_FS5, 9, NOTE_GS5, 9, NOTE_DS5, 18
    ; Bar 23
    .byte NOTE_CS5, 27, NOTE_DS5, 27, NOTE_B4, 18
    ; Bar 24
    .byte NOTE_CS5, 27, NOTE_DS5, 27, NOTE_FS5, 18
    ; Bar 25
    .byte NOTE_DS5, 18, NOTE_FS5, 18, NOTE_FS5, 18, NOTE_DS5, 9
    .byte NOTE_DS5, 9
    ; Bar 26
    .byte NOTE_FS5, 9, NOTE_DS5, 9, NOTE_FS5, 9, NOTE_GS5, 9
    .byte NOTE_B5, 18, NOTE_CS6, 18
    ; Bar 27
    .byte NOTE_E6, 9, NOTE_DS6, 9, NOTE_REST, 18, NOTE_E6, 9
    .byte NOTE_DS6, 9, NOTE_REST, 9, NOTE_E6, 18
    ; Bar 28
    .byte NOTE_E6, 9, NOTE_E6, 9, NOTE_DS6, 9, NOTE_REST, 27
    .byte NOTE_GS5, 9
    ; Bar 29
    .byte NOTE_CS6, 9, NOTE_DS6, 9, NOTE_REST, 9, NOTE_GS5, 9
    .byte NOTE_CS6, 9, NOTE_DS6, 9, NOTE_GS5, 18
    ; Bar 30
    .byte NOTE_CS6, 18, NOTE_B5, 18, NOTE_GS5, 18, NOTE_B5, 9
    .byte NOTE_GS5, 9
    ; Bar 31
    .byte NOTE_REST, 9, NOTE_GS5, 18, NOTE_GS5, 9, NOTE_B5, 18
    .byte NOTE_GS5, 9, NOTE_B5, 9
    ; Bar 32
    .byte NOTE_CS6, 9, NOTE_DS6, 9, NOTE_CS6, 9, NOTE_B5, 9
    .byte NOTE_DS6, 9, NOTE_E6, 9, NOTE_DS6, 9, NOTE_GS5, 9
    ; Bar 33
    .byte NOTE_CS6, 9, NOTE_DS6, 9, NOTE_REST, 9, NOTE_GS5, 9
    .byte NOTE_CS6, 9, NOTE_DS6, 9, NOTE_GS5, 18
    ; Bar 34
    .byte NOTE_CS6, 18, NOTE_B5, 18, NOTE_GS5, 18, NOTE_B5, 9
    .byte NOTE_GS5, 9
    ; Bar 35
    .byte NOTE_REST, 9, NOTE_GS5, 18, NOTE_GS5, 9, NOTE_B5, 18
    .byte NOTE_GS5, 9, NOTE_B5, 9
    ; Bar 36
    .byte NOTE_DS6, 18, NOTE_CS6, 18, NOTE_DS6, 18, NOTE_CS6, 9
    .byte NOTE_GS5, 9
    ; Bar 37
    .byte NOTE_CS6, 9, NOTE_DS6, 9, NOTE_REST, 9, NOTE_GS5, 9
    .byte NOTE_CS6, 9, NOTE_DS6, 9, NOTE_GS5, 18
    ; Bar 38
    .byte NOTE_CS6, 18, NOTE_B5, 18, NOTE_GS5, 18, NOTE_B5, 9
    .byte NOTE_GS5, 9
    ; Bar 39
    .byte NOTE_REST, 9, NOTE_GS5, 18, NOTE_GS5, 9, NOTE_B5, 18
    .byte NOTE_GS5, 9, NOTE_B5, 9
    ; Bar 40
    .byte NOTE_CS6, 9, NOTE_DS6, 9, NOTE_CS6, 9, NOTE_B5, 9
    .byte NOTE_DS6, 9, NOTE_E6, 9, NOTE_DS6, 9, NOTE_GS5, 9
    ; Bar 41
    .byte NOTE_CS6, 9, NOTE_DS6, 9, NOTE_REST, 9, NOTE_GS5, 9
    .byte NOTE_CS6, 9, NOTE_DS6, 9, NOTE_GS5, 18
    ; Bar 42
    .byte NOTE_CS6, 18, NOTE_B5, 18, NOTE_GS5, 18, NOTE_B5, 9
    .byte NOTE_GS5, 9
    ; Bar 43
    .byte NOTE_REST, 9, NOTE_GS5, 18, NOTE_GS5, 9, NOTE_B5, 18
    .byte NOTE_GS5, 9, NOTE_B5, 9
    ; Bar 44
    .byte NOTE_CS6, 9, NOTE_DS6, 9, NOTE_CS6, 9, NOTE_B5, 9
    .byte NOTE_DS6, 9, NOTE_FS6, 18, NOTE_GS6, 45
    ; Bar 45
    .byte NOTE_REST, 36
    .byte NOTE_END, 0
