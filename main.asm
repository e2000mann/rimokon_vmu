;=======================;
;  Prepare Application  ;
;=======================;
	.org	$00
	jmpf	start

	.org	$03
	reti	

	.org	$0b
	reti	
	
	.org	$13
	reti	

	.org	$1b
	jmpf	t1int
	
	.org	$23
	reti	

	.org	$2b
	reti	
	
	.org	$33
	reti	

	.org	$3b
	reti	

	.org	$43
	reti	

	.org	$4b
	clr1	p3int,0
	clr1	p3int,1
	reti

;nop_irq:
;	reti

	.org	$130	
t1int:
	push	ie
	clr1	ie,7
	not1	ext,0
	jmpf	t1int
	pop	ie
	reti

	.org	$1f0

goodbye:	
	not1	ext,0
	jmpf	goodbye

;=======================;
;VMU Application Header ;
;=======================;
.include "GameHeader.i"

;=======================;
;   Include Libraries   ;
;=======================;
.include "./lib/libperspective.asm"
.include "./lib/libkcommon.asm"
.include "./lib/sfr.i"

;=======================;
;   Define Variables:   ;
;=======================;

; LibKCommon bytes
p3_pressed              =       $4
p3_last_input           =       $5

; Music bytes
song_active				=		$60
song_ptr_lo				=		$61
note_timer				=		$62
delay_lo				=		$63
delay_hi				=		$64
song_ptr_hi				=		$65

; to generate BPM: 40400 / (speed_lo * speed_hi)
speed_lo				=		120
speed_hi				=		2

;=======================;
;     Main Program      ;
;=======================;
start:
	clr1 ie,7
	mov #$7f, sp
	mov #$a1,ocr
	mov #$09,mcr
	mov #$80,vccr
	clr1 p3int,0
	clr1 p1,7
	mov #$ff,p3
	set1 ie,7
	mov #speed_lo, delay_lo
	mov #speed_hi, delay_hi
	callf Music_Start

	; initial image load
	P_Draw_Background_Constant Len_img_1
	P_Blit_Screen
	mov #$01,ocr	; RC clock, /12 (drawing calls switch back to quartz, so set this after them)

Main_Loop:
    dec     delay_lo
    ld      delay_lo
    bnz     .Skip_Music
    mov     #speed_lo, delay_lo

    dec     delay_hi
    ld      delay_hi
    bnz     .Skip_Music
    mov     #speed_hi, delay_hi

	callf Music_Tick

.Skip_Music:
	jmpf Main_Loop

;=============================;
;    Include extra scripts    ;
;=============================;
	;images
	.include        "./img/Len_img_1.asm"

	;misc
	.include		"./misc/music.asm"

	; pad to valid VMU flash block (512-byte)
	.cnop	0,$200
