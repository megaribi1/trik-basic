; TRIK BASIC: small, optional extensions for Commodore 64 BASIC
; Copyright (c) 2026 Samir Ribic, Sarajevo
; SPDX-License-Identifier: MIT

.export __LOADADDR__ = $0801
.listbytes      unlimited       ; List all bytes
;*******************************************************************************
;NEW COMMANDS AND FUNCTIONS
; Video setup commands and function
; VM n       Selects video mode
; TINT l,p   Changes logical color
; BOR n      Border color
; SCLR       Clear screen
; RINT r,m   Split screen: rows above r (1-24) use mode set by VM, from row r down mode m
; RINT 0     Remove the split. Use it before any tape operation
; FONT c     Select uppercase/lowercase letters
; CDEF c,n1,n2,n3,n4,n5,n6,n7,n8   define character

; Text mode commands and function
; AT x,y  Sets text position for PRINT command in text modes, column x, row y
; CGET (x,y)  reads screen code of the character at given position 
; SASC (n)    Converts ASCII to screen code
; VASC(n)     Converts screen code to ASCII code
; WINPUT x1,y1,x2,y2,m,a  Gets or puts rectangular area in textual video memory
; MTO x1,y1,x2,y2,d       Scrolls rectangular area with its colors by one character
;                         d: 0=up 1=down 2=left 3=right, +4 = what goes out returns at the other side

; Graphic mode commands and functions
; LINT x1,y1,x2,y2,c / LINT x1,y1,x2,y2,c,t   Draws line with texture
; OVAL x,y,r,e,c          Draws circle or ellipse
; PINT x,y,c              Paints the area around given point, which has the same color as that point
;                         Uses free BASIC memory temporarily, OUT OF MEMORY if there is not enough
; PON x,y,c               Displays pixel at given coordinate
; PGET (x,y)              Reads logical color of the pixel at given coordinates
; QSQR x,y,w,h,p          Draws shaded rectangular area
; GPRINT x,y,a$           Prints text at given position in graphic mode

; Arithmetic functions
; ACOS(x)                 Arcus cosine
; ASIN(x)                 Arcus sine
; HEXP (x$)               Converts hexadecimal to decimal number
; XOR (a,b)               Bitwise exclusive OR

; Input devices commands and functions
; JPOS (n)                Read joystick posiition
; LINPUT v$               INPUT string that may contain commas
; KIF (n)                 Check if key with specific code is pressed

; Disk and tape related commands
; BLOAD x$,d,a                      Loads file to specific location
; BSAVE x$,d / BSAVE x$,d,a,e        Saves memory from a to e-1, or program together with TRIK BASIC
; BVERIFY x$,d,a                    Verifies saving to specific location
; DLIST                              Shows th directory of disk device 8
; SEND x$                            Sends command to floppy drive

; Sprite commands and functions
; SDEF s,a,c,w             Defines sprite
; SPOS s,x,y,z             Changes sprite position
; SCLOSE (m,n)             Checks for colision
; XPOS (n)                 Gets X coordinate of sprite
; YPOS (n)                 Gets Y coordinate of sprite

; Error handling commands and functions
; RGOTO n                  Jumps to specified line in case of error
; RGET (n)                 Reads error line or code
; UNEW                     restores program accidentaly deleted using NEW

; Timer commands and function
; TRUN t,n                 Activates timer
; TWAIT n                  Waits for specified time
; TEXP (t)                 Checks if timer expired
; FINT n                   Enable/disable flash interrupt routine
; MINT a                   Set address or disable music interrupt routine
; TGOSUB n                 Calls subroutine after timer 1 expires
; TRETURN                  Continues execution interrupted by TGOSUB

; Memory handling
; DPOKE a,b                POKE a 16 bit value
; DPEEK (a)                PEEK the 16 bit value
; LPOS (l)                 Gets address of a BASIC line
; MPOKE d,s,m,c            Copies memory block to other location or fills memory with same value
; TCLR a                   Set top of memory to address and clear variables
; VPOS (v) / VPOS(v$)      Gets address of a BASIC variable
; UCMD?                    User command
; ANEW s,a                 Allocates memory for user content and sets UCMD address
; ZLET n,x                 Assign value in shadow array
; ZVAL (n)                 Shadow array value

; Program flow commands
; NGOTO n                  Calculated GOTO
; NGOSUB n                 Calculated GOSUB
; NRESTORE n               Calculated RESTORE
; ECONT                    Statement part executed if IIF is not correct
; IIF e                    IF with ELSE
; KCMD n,x$                Execute BASIC command within string, then continue from line n
;                          (program is needed for that; if x$ is empty just jumps to line n)
; DO                       Start of loop with check on the end
; DEND e                   Go back to last DO statement if condition is not true
; LDEF v                   Assign the current line number to variable (label)
; LABS                     assign line numbers to all variables mentioned in LDEF commands

; Sound commands
; WFORM c,a,d,s,r,p,w      Define waveform and envelope
; WFREQ c,f                Activate sound of a specified frequency
; WVAL n                   Sets sound volume
; WCLR                     Clears sound chip
; WSTOP c                  Stops playong of the channel, goes to release phase

; String commands and functions
; APOS (c$,x$)             Find string within string
; MSTR$ (m$,n)             Create new string by repeating the character
; SLET x$,p,y$             Change substring

; Toolkit commands
; DLET a / DLET a,b         Deletes line a or all lines from a to b, clears variables and stops
; OLIST n,s                Renumbers program from starting line with step

; Expansion commands and functions

; Reserved names: variables can not begin with AT, DO or VM. Expression X OR Y needs a space
; after the variable X, because XOR is a function. FOR I=M TO N needs a space after M (MTO).
;*******************************************************************************

STATEMENTS=1
FUNCTIONS=2
INITFONT=4
CLEARATTRIBUTES=8
INITVOL=16
IRQ=32
AUTOSTART=64

.macro defcom letter,second,statf,runtime,initvariant
.ifndef withcommands
  .if ((initvariant) & STATEMENTS)<>0
     withcommands=1
  .endif
.endif


.ifndef withfunctions
  .if ((initvariant) & FUNCTIONS)<>0
     withfunctions=1
  .endif
.endif

.ifndef withinitfont
  .if ((initvariant) & INITFONT)<>0
     withinitfont=1
  .endif
.endif

.ifndef withclearattributes
  .if ((initvariant) & CLEARATTRIBUTES)<>0
     withclearattributes=1
  .endif
.endif


.ifndef withinitvol
  .if ((initvariant) & INITVOL)<>0
     withinitvol=1
  .endif
.endif


.ifndef withirq
  .if ((initvariant) & IRQ)<>0
     withirq=1
  .endif
.endif


.ifndef withafterautostart
  .if ((initvariant) & AUTOSTART)<>0
     withafterautostart=1
  .endif
.endif


   .if mcount=1
       .byte second
   .endif
   .if mcount=2 
       .byte <runtime
   .endif
   .if mcount=3
       .if statf='F'
       .byte >runtime+$80
       .else
       .byte >runtime
       .endif
   .endif
   .if mcount=0
       .if letter <>lastletter
         .byte counter
         lastletter .set letter
       .endif
         counter .set counter+1
   .endif
.endmacro

.macro firstletter letter
   .if mcount=0
       .if letter <>lastletter
         .byte counter
         lastletter .set letter
       .endif
   .endif
.endmacro
.macro begintable
  lastletter .set 0
  counter .set 0
  .repeat 4,mc
  mcount .set mc
  .if mcount=0
   FIRSTS:
  .endif
  .if mcount=1
   SECOND:
  .endif
  .if mcount=2
   EXECLOW:
  .endif
  .if mcount=3
   EXECHI:
  .endif

.endmacro

.define endtable .endrep
; Here we include parts of the main initialization and interpreter entry points


; Here we define the address bytes needed by C64 so it knows where it should load it
.segment "LOADADDR"
.byte .LOBYTE( __LOADADDR__ ), .HIBYTE( __LOADADDR__ )
.segment "CODE"
IGONE    = $0308
IEVAL    = $030a
CHRGET   = $73
VALTYP   = $0d
ZPJMP    = $54

basic:                                ;
    .word $80A, 0                     ; pointer, line number
    .byte $9e                         ; SYS instruction    
    .byte "2061"                      ; 2061 is start address of the initialization program
    .word 0                           ; basic line end
    .byte 0                           ;
    jmp Init
; The following table contains included statements/functions
; Parameters are: first letter, second letter, 'S' or 'F' for statement or function, runtime label
; Statements/functions starting with same letter should be together, after corresponding firstletter macro
; BUILD
; 0 - BARE
; 1 - ESSENTIAL
; 2 - USEFUL
; 3 - TRIK
; 4 - MATH
; 5 - GAMER
; 6 - DATABASE
; 7 - LOADER
; 8 - MULTITASK
;
;14 - FULL
;15 - BLOAT
.ifndef MODEL

begintable

firstletter 'a'
defcom 'a','t','S',doat,STATEMENTS    ; 1
defcom 'a',$BF,'F',doasin,FUNCTIONS
defcom 'a',$BE,'F',doacos,FUNCTIONS
defcom 'a',$B9,'F',doapos,FUNCTIONS
defcom 'a',$A2,'S',doanew,STATEMENTS
defcom 'a',$94,'S',doasave,STATEMENTS+AUTOSTART

firstletter 'b'
defcom 'b',$95,'S',dobverify,STATEMENTS
defcom 'b',$93,'S',dobload,STATEMENTS
defcom 'b',$94,'S',dobsave,STATEMENTS
defcom 'b',$B0,'S',dobor,STATEMENTS

firstletter 'c'
defcom 'c',$A1,'F',docget,FUNCTIONS
defcom 'c',$96,'S',docdef,STATEMENTS+INITFONT

firstletter 'd'
defcom 'd',$97,'S',dodpoke,STATEMENTS
defcom 'd',$C2,'F',dodpeek,FUNCTIONS
defcom 'd',$9B,'S',dodlist,STATEMENTS
defcom 'd','o','S',dodo,STATEMENTS
defcom 'd',$80,'S',dodend,STATEMENTS
defcom 'd',$88,'S',dodlet,STATEMENTS

firstletter 'e'
defcom 'e',$9A,'S',doecont,STATEMENTS

firstletter 'f'
defcom 'f',$91,'S',dofont,STATEMENTS
defcom 'f',$b5,'S',dofint,STATEMENTS+IRQ

firstletter 'g'
defcom 'g',$99,'S',dogprint,STATEMENTS

firstletter 'h'
defcom 'h',$BD,'F',dohexp,FUNCTIONS

firstletter 'i'
defcom 'i',$8B,'S',doiif,STATEMENTS

firstletter 'j'
defcom 'j',$B9,'F',dojpos,FUNCTIONS

firstletter 'k'
defcom 'k',$9D,'S',dokcmd,STATEMENTS
defcom 'k',$8B,'F',dokif,FUNCTIONS

firstletter 'l'
defcom 'l',$B5,'S',dolint,STATEMENTS
defcom 'l',$85,'S',dolinput,STATEMENTS
defcom 'l',$B9,'F',dolpos,FUNCTIONS
defcom 'l',$B6,'S',dolabs,STATEMENTS
defcom 'l',$96,'S',doldef,STATEMENTS


firstletter 'm'
defcom 'm',$97,'S',dompoke,STATEMENTS
defcom 'm',$A4,'S',domto,STATEMENTS
defcom 'm',$c4,'F',domstrs,FUNCTIONS
defcom 'm',$b5,'S',domint,STATEMENTS+INITVOL+IRQ

firstletter 'n'
defcom 'n',$89,'S',dongoto,STATEMENTS
defcom 'n',$8D,'S',dongosub,STATEMENTS
defcom 'n',$8C,'S',donrestore,STATEMENTS

firstletter 'o'
defcom 'o',$C5,'S',dooval,STATEMENTS
defcom 'o',$9B,'S',doolist,STATEMENTS

firstletter 'p'
defcom 'p',$91,'S',dopon,STATEMENTS
defcom 'p',$B5,'S',dopint,STATEMENTS
defcom 'p',$A1,'F',dopget,FUNCTIONS

firstletter 'q'
defcom 'q',$BA,'S',doqsqr,STATEMENTS

firstletter 'r'
defcom 'r',$89,'S',dorgoto,STATEMENTS
defcom 'r',$A1,'F',dorget,FUNCTIONS
defcom 'r',$B5,'S',dorint,STATEMENTS+IRQ+INITFONT

firstletter 's'
defcom 's',$9C,'S',dosclr,STATEMENTS
defcom 's',$80,'S',dosend,STATEMENTS
defcom 's',$96,'S',dosdef,STATEMENTS
defcom 's',$B9,'S',dospos,STATEMENTS
defcom 's',$88,'S',doslet,STATEMENTS
defcom 's',$C6,'F',dosasc,FUNCTIONS
defcom 's',$A0,'F',dosclose,FUNCTIONS

firstletter 't'
defcom 't',$B5,'S',dotint,STATEMENTS
defcom 't',$92,'S',dotwait,STATEMENTS
defcom 't',$8A,'S',dotrun,STATEMENTS
defcom 't',$BD,'F',dotexp,FUNCTIONS
defcom 't',$9C,'S',dotclr,STATEMENTS
defcom 't',$8D,'S',dotgosub,STATEMENTS+IRQ
defcom 't',$8E,'S',dotreturn,STATEMENTS+IRQ

firstletter 'u'
defcom 'u',$9D,'S',doucmd,STATEMENTS
defcom 'u',$A2,'S',dounew,STATEMENTS

firstletter 'v'
defcom 'v',$B9,'F',dovpos,FUNCTIONS
defcom 'v',$C6,'F',dovasc,FUNCTIONS
defcom 'v',$4D,'S',dovm,STATEMENTS+CLEARATTRIBUTES+INITFONT

firstletter 'w'
defcom 'w',$81,'S',dowfor,STATEMENTS
defcom 'w',$B8,'S',dowfre,STATEMENTS+INITVOL
defcom 'w',$C5,'S',dowval,STATEMENTS+INITVOL
defcom 'w',$90,'S',dowstop,STATEMENTS+INITVOL
defcom 'w',$9C,'S',dowclr,STATEMENTS+INITVOL
defcom 'w',$85,'S',dowinput,STATEMENTS+INITVOL

firstletter 'x'
defcom 'x',$B9,'F',doxpos,FUNCTIONS
defcom 'x',$B0,'F',doxor,FUNCTIONS

firstletter 'y'
defcom 'y',$B9,'F',doypos,FUNCTIONS

firstletter 'z'
defcom 'z',$88,'S',dozlet,STATEMENTS
defcom 'z',$C5,'F',dozval,FUNCTIONS

firstletter ' '
endtable
.else
.include .sprintf("model%d.inc",MODEL)
.endif

Init:                                 ;
.ifdef withafterautostart
    LDA #$CA                          ; Set Execution address of CHROUT, general purpose data output routine.
    STA $0326                         ; To F1CA
    LDA #$F1                          ; 
    STA $0327                         ; 
.endif
.ifdef withinitfont
    jsr initfont                      ; Copy ROM font
.endif
.ifdef withclearattributes
    jsr clearattributes               ; Clear graphic video memory and mode 1
.endif
.ifdef withinitvol
    lda #15                           ; Prepare volume to maximum
    jsr initvol                       ; Sound initialization
.endif
.ifdef withcommands
    ldx #<ExecuteCommand              ; Get new BASIC exec routine
    ldy #>ExecuteCommand              ;
    stx IGONE                         ; Execution address of BASIC instruction executor routine.
    sty IGONE+1                       ;
.endif
.ifdef withfunctions
    ldx #<ExecuteFunction             ; Get new expression item fetch routine
    ldy #>ExecuteFunction             ;
    stx IEVAL                         ;
    sty IEVAL + $01                   ; Execution address of routine reading next item of BASIC expression.
.endif
.ifdef withirq
    sei                               ;
    lda #<newirq                      ;
    sta $0314                         ;
    lda #>newirq                      ;
    sta $0315                         ;
    cli                               ;
.endif
    lda #1                            ; Change beginning of BASIC program low byte
    sta 43                            ;
at44:
    lda #(((filler-basic)/$100+1)+8)  ; High byte will be calculated
    sta 44                            ; Change beginning of BASIC program high byte
    jsr $A659                         ; reset execute pointer and do CLR
    jsr $A533                         ; rebuild BASIC line chaining
    jmp $a7b1                         ; Interpreter loop

.ifdef withcommands
ExecuteCommand:
    JSR CHRGET                        ; increment and scan memory
ExecuteCurrent:                       ; Entry point after THEN
    beq aftercommand                  ; If no command skip
    jsr LookCommand                   ; Check if new command
    bcc NewCommand                    ; c=0, found new command
    cmp #$8B                          ; IF from ROM does not recognize new commands after THEN
    beq ExecuteIf
    sec                               ; ROM expects carry=1
StandardCommand:                      ; Handle oridinary BASIC commands
    JSR $A7EF                         ; go interpret BASIC code from BASIC execute pointer
aftercommand:
    JMP $A7AE                         ; Main BASIC interpreter loop
NewCommand:
    bmi SynErr                        ; Syntax error if function (highest bit=1)
    JSR ZPJMP                         ; Call  jump in zero page
    JMP $A7AE                         ; loop
ExecuteIf:
    jsr CHRGET                        ; skip IF token
    jsr $AD9E                         ; Evaluate expression
    jsr $0079                         ; reread current character
    cmp #$89                          ; IF ... GOTO is allowed
    beq ifcond
    lda #$A7                          ; otherwise THEN is expected
    jsr $AEFF
ifcond:
    lda $61                           ; Exponent 0 means value 0
    bne iftrue
    jsr $A93B                         ; Not true: skip the rest of line (REM)
    jmp $A7AE                         ; loop
iftrue:
    jsr $0079                         ; reread current character
    bcs ExecuteCurrent                ; Not a digit: statement, standard or new
    jsr $A8A0                         ; Line number: GOTO
    jmp $A7AE                         ; loop
.endif
.ifdef withfunctions
ExecuteFunction:                      ; 
    lda #0                            ; clear byte
    sta VALTYP                        ; clear data type flag, $FF = string, $00 = numeric
    jsr CHRGET                        ; increment and scan memory
    bcs nonnumber                     ; if 0-9 search for new command
    JMP $BCF3                         ; Get the number
nonnumber:                            ; 
    jsr LookCommand                   ; search if command
    bcc NewFunction                   ; If found go to new function
stdfun:                               ; 
    jmp $AE92                         ; and call the BASIC function and expression term handler at $AE8D.
NewFunction:
    bpl SynErr                        ; Syntax error if command
    jsr $aefa                         ; expect '('
    jsr ZPJMP                         ; Execute function
    jmp $aef7                         ; expect ')' scan for ")", else do syntax error then warm 
.endif
.if .referenced(SynErr)
SynErr:
    JMP $AF08                         ; Syntax error
.endif
LookCommand:                          ; Checks two bytes of instruction CY=0 found
    cmp #91                           ; Letter 'Z'+1
    bcs notfound1                     ; Command can not begin with higher
    cmp #65                           ; Letter 'A'
    bcc notfound                      ; Command can not begin with lower
    pha                               ; Remember first letter
    tax                               ; X-65 points to instruction table
    lda FIRSTS-65+1,X                 ; Get relative position of second letter end
    sta COMMANDLIM+1                  ; Modify CPX instruction
    lda FIRSTS-65,X                   ; position of second letter
    tax                               ; Set x to start searching second letter
    dex
    ldy #1                            ; Set relative pointer from current BASIC token
    lda ($7A),Y                       ; Get second byte in BASIC program
                                      ; bpl notfound2 might be tiny speedup but AT has to be renamed
findsec:                              ; Search for second byte
    inx                               ; Continue 
COMMANDLIM:
    cpx #0                            ; end of letter zone, self modifiable
    bcs notfound2
    cmp SECOND,X                      ; Compare with second byte of name in table
    bne findsec                       ; if less return to search second byte
found:                                ; Found command
    pla                               ; A is here dummy but takes stack
    jsr $0073                         ; chrget again
    lda ($7A),Y                       ; Get second byte in BASIC program, y=1
    sta third                         ; Store third letter
    jsr $0073                         ; chrget again
    lda EXECHI,x                      ; Now take high jump pointer of the instruction 
    php                               ; Save flags to remember the highest bit of the routine
    and #$7F                          ; This basic is designed to run in low RAM
    sta ZPJMP+2                       ; Store it to Zero page jump instruction high byte 
    lda EXECLOW,x                     ; Now take jump pointer of the recognized instruction
    sta ZPJMP+1                       ; Store it to Zero page jump instruction low byte
    plp                               ; Now restore flag that indicates function or statement
    clc                               ; Carry is zero: found                             
    rts                               ; Return to ExecuteCommand

notfound2:                            ; No second byte matching
    pla                               ; return first letter
notfound:                             ; Command not in the table
    sec                               ; Carry flag means ignore
notfound1:                            ; Entry point for carry is already equal to 1
    rts                               ; Return from subroutine

checkthird:                           ; For 3 byte commands
    cmp third                         ; compare with already stored third byte
    bne SynErr                        ; syntax error
    jmp $0073                         ; get this byte
third:
    .byte 0
.ifdef withirq
newirq:
.if .referenced(dorint)
    lda $D019                         ; Is it raster interrupt? Bit 0 of the request register
    and $D01A                         ; and it must be enabled
    lsr
    bcs rasterirq
    lda #$01                          ; Raster interrupt must not wait for the slow routines below, so
    sta $DC0D                         ; disable only the timer interrupt
    lda $DC0D                         ; acknowledge it
    cli                               ; and allow the raster one
.endif
irqhooks:
    jsr emptyhook
    jsr emptyhook
    jsr emptyhook
.if .referenced(dorint)
    lda #>irqback                     ; Simulate an interrupt, so the KERNAL routine
    pha                               ; returns to irqback instead to the interrupted program
    lda #<irqback
    pha
    php
    pha                               ; A, X and Y, values are not important
    pha
    pha
    jmp $ea31
irqback:
    sei
    lda #$81                          ; Enable the timer interrupt again
    sta $DC0D
    jmp $ea81                         ; Restore registers and return from interrupt
.else
    jmp $ea31
.endif
uninstirq:
    lda #<emptyhook
    ldy #>emptyhook
instirq:                              ; Can be called within interrupt too (TGOSUB), so
    php                               ; interrupt flag must be restored, not just cleared
    sei
    sta irqhooks,x
    tya
    sta irqhooks+1,x
    plp
emptyhook:
    rts

.if .referenced(dorint)
RINTBOTTOM=251                        ; First raster line below the text area
rasterirq:                            ; Twice in a frame: at the split and below the text area
    lda #1
    sta $D019                         ; Acknowledge
    eor rintphase                     ; 0=switch to the upper mode, 1=to the lower mode
    sta rintphase
    beq rintupper
    ldx rintmode                      ; Mode of the lower part
    ldy #RINTBOTTOM                   ; Next interrupt is below the text area
    sty $D012
    lda rintline                      ; Interrupt comes 7 lines before the split, because it can be
                                      ; delayed. Wait for the last line above the split
    adc #4                            ; +5, as carry is still 1 from the check in newirq
    tay
rintwait:
    cpy $D012
    bcs rintwait
    bcc rintswitch                    ; Always
rintupper:
    ldx videomode                     ; Mode of the upper part, always the current one
    lda rintline                      ; Next interrupt is at the split
    sta $D012
rintswitch:                           ; Number of cycles is important from here: writing to VIC should start
    pha                               ; when the right border is reached (cycle 55) and finish before
    pla                               ; cycle 12 of the next line, when VIC stops the processor
    nop
    lda tabd016,x
    sta rintd016+1
    ldy tabd011,x
    lda tabd018,x
    ora rintfont                      ; FONT is common for both parts
    sta rintd018+1
    lda $DD00                         ; Preserve serial bus bits
    and #$FC
    ora tabdd00,x
rintd018:
    ldx #0                            ; self modified
    sty $D011                         ; The most important registers are first, as sprite 0 crossing
    stx $D018                         ; the split takes some cycles too. More sprites take too much
    sta $DD00
rintd016:
    lda #0                            ; self modified
    sta $D016
    jmp $ea81                         ; Restore registers and return from interrupt
rintphase:  .byte 0                   ; Part which is currently displayed: 0=upper 1=lower
rintmode:   .byte 0                   ; Video mode of the lower part
rintline:   .byte 0                   ; Raster line of the interrupt before the split
rintfont:   .byte 0                   ; Bit 1 as in $D018, set by FONT
.endif
.endif



                                      ; All graphic commands
VBASE = $E000                         ; 
X1 = $FB                              ; 
Y1 = $02                              ; 
POINT = $FD                           ; 
BITMASK = $2A                         ; 
TEMP = $52                            ; 

; --------- at -----------  
.if .referenced(doat)
doat:                                 ; 
    jsr textcoords                    ; Second parameter already in X, first in Y
    clc                               ; clear carry if setting cursor.
    jmp $FFF0                         ; read/set X,Y cursor position
.endif
; -------- acos ----------
.if .referenced(doacos)
doacos: 
    jsr doasin
    LDA #$E0                         ; set pi/2 pointer low byte
    LDY #$E2                         ; set pi/2 pointer high byte
    jmp $B850                        ; Subtracts FAC from one stored in RAM (A=Addr.LB, Y=Addr.HB)
.endif

;------asin-------------
.if .referenced(doasin)
TMPX=$02A7                           ; Unused location
doasin: 
    jsr getfloat                     ; Get argument (FP)
    ldx #(<TMPX)                     ; low byte destination address
    ldy #(>TMPX)                     ; high byte destination address
    jsr $BBD4                        ; store FAC1 to RAM value at address YX (FAC4)
    lda #(<TMPX)                     ; Address of argument x
    ldy #(>TMPX)
    jsr $ba28                        ; multiply FAC1 with  RAM value at address YA (x)
    lda #$bc                         ; Points to constant 1 in FP
    ldy #$B9
    jsr $b850                        ; subtract FAC1 from  RAM value at address YA (1)
    jsr $bf71                        ; Call SQR (FAC=sqr(1-x*x))
    lda $61                          ; Avoid division with zero if argument is +-1
    beq pihalf                       ; In this case just return +- pi/2
    lda #(<TMPX)                     ; Again argument x
    ldy #(>TMPX)
    jsr $BB0F                        ; Divides a number stored in RAM (x) by the number in FAC 
    jmp $E30E                        ; perform ATN and exit

pihalf:
    LDA #$E0                         ; set pi/2 pointer low byte
    LDY #$E2                         ; set pi/2 pointer high byte
    jsr $bba2                        ; Fetch a number from a RAM location YA to FAC1
    lda #(<TMPX)                     ; It is possible only if argument= +1 or -1
    ldy #(>TMPX)
    jmp $ba28                        ; multiply pi half with +1 or -1 and exit
.endif

;------apos---------------
HAYLEN=$61
HAYADDR=$22
NEEDLELEN=$62
NEEDLEADDR=$63

.if .referenced(doapos)
doapos:  
    jsr getstringpar                   ; Get needle string. If it is temporary string, wrong rez
    pha                                ; Save length to stack
    txa                                ; get low byte string address
    pha                                ; Save to stack
    tya                                ; Get high byte string address
    pha                                ; Save to stack
    jsr commagetstring                 ; Get haystock string
    sta HAYLEN                         ; store haystack string length
    pla                                ; restore high byte of needle string address
    sta NEEDLEADDR+1                   ; put it
    pla                                ; restore low byte of needle string address
    sta NEEDLEADDR                     ; put it
    pla                                ; restore needle string length
    sta NEEDLELEN                     ; put it
    beq notinhay                      ; Empty needle is never found
    lda HAYLEN                        ; Last possible start position is
    sec                               ; haystack length - needle length
    sbc NEEDLELEN
    bcc notinhay                      ; Needle is longer than haystack
    sta HAYLEN                        ; from now on it keeps the last start position
    ldx #0                            ; x indicates how far we are into haystack

startneedle:
    ldy #0                             ; y points to compared characters
docompare:
    lda (NEEDLEADDR),y                 ; Get needle char
    cmp (HAYADDR),y                    ; compare with hazstock char
    bne nomatch                        ; if they differ skip
    iny                                ; They match, see the next char
    cpy NEEDLELEN                      ; We reached needle length?
    bne docompare                      ; if no, take next char
    inx                                ; yes, position found, BASIC counts from 1
    txa                                ; put position to A
retapos:
    jmp reta                           ; Return the position
nomatch:
    inc HAYADDR                        ; characters in needle and haystack do not match. increment
    bne advancechar                    ; if not 8 bit overflow
    inc HAYADDR+1                      ; increment hazstack address upper byte
advancechar:
    cpx HAYLEN                        ; was it the last possible start position?
    inx                               ; advance position likewise, carry is not changed
    bcc startneedle                   ; If not, reset needle to zero
notinhay:
    lda #0                            ; if yes, result: 0, not found
    beq retapos                        ; zero flag is 1 here goto retapos
.endif

.if .referenced(doasave) .or .referenced(dobsave)
savesetup:                            ; Common for ASAVE and BSAVE
    jsr getstringpar                  ; Get program name string
    JSR $FFBD                         ; call SETNAM, A= name length, YX= pointer to name
    ldx #32                           ; Get next parameter, device number in X
    jsr commagetbytechk               ; get device number
    LDA #$00                          ; Logical file 0
    tay                               ; $00 means: load to new address
    JMP $FFBA                         ; Set logical, 1st and 2nd address X=device number, Y= secondary addr, A=logical file
.endif
.if .referenced(doasave)
; --------- asave -----------
 doasave:                             ;
    jsr savesetup                     ; Get name and device number
    lda #0
    sta $009D                         ; Supress error messages
    LDA #(<Init)                      ; Set Execution address of CHROUT, general purpose data output routine.
    STA $0326                         ; To init
    LDA #(>Init)                      ; So READY will start the program
    STA $0327                         ; 

    lda #$03                          ; From address $0326
    sta $C2                           ; High byte start address
    lda #$26                          ; Prepare 1ow byte of start address
    sta $C1                           ; Store it
    ldx $2D                           ; set XY to begining of the variable area
    ldy $2E
    LDA #$C1                          ; start address located in $C1/$C2, YX end address
    JSR $FFD8                         ; call KERNAL Save RAM to device
    lda #$C0
    sta $009D                         ; Enable error messages

    jmp Init
.endif

.if .referenced(dobverify) .or .referenced(dobload)
; --------- bverify -----------
dobverify:                            ; BVerify is same as bload just  different A
    lda #1                            ; A=1
    bne loadver                       ; and continue as bload
; --------- bload -----------
dobload:                             ;
     lda #0                           ; A=0 LOAD 
loadver:                              ;
    sta $0A                           ; Flag at address 0A if zero LOAD otherwise verify
    jsr getstringpar                  ; Get file name
    JSR $FFBD                         ; call SETNAM
    ldx #31                           ; Device number between 0 and 30, but 1 and 8 are common
    jsr commagetbytechk               ; Get device number in X
    LDA #$01                          ; Logical file = 1
    LDY #$00                          ; $00 means: load to new address
    JSR $FFBA                         ; A= logical file, X= device number, Y=secondary address
    jsr commagetint                   ; Get memory load address
    LDX $14                           ; Low byte of address
    LDY $15                           ; High byte of address
    LDA $0A                           ; Select load or verify
    JSR $FFD5                         ; call LOAD, YX contains load address, A load/verify flag
    BCS loaderror                     ; if carry set, a load error has happened
.if .referenced(dobverify)
    lda $0A                           ; Was it verify?
    beq loadok                        ; No, LOAD has finished
    lda $90                           ; ST variable
    and #$10                          ; bit 4 indicates mismatch
    beq loadok                        ; Memory and file are same
    ldx #$1C                          ; VERIFY error
    jmp $A437                         ; ERROR
loadok:
.endif
    RTS                               ; end bload/bverify
.endif
.if .referenced(dobsave)
; --------- bsave -----------
 dobsave:                             ;
    jsr savesetup                     ; Get name and device number
    JSR $0079                         ; reread input character
    beq sebas                         ; If no third parameter, set it to SAVE program and extension
    jsr commagetint                   ; Get start address of SAVE block in AY
    STY $C1                           ; C1 and C2 contain Start address during SAVE , LOAD and VERIFY 
    STA $C2                           ; 
    jsr commagetint                   ; Get end address in AY, and $14-$15
    tay                               ; Convert address to YX
    ldx $14                           ;
setstadd:
    LDA #$C1                          ; start address located in $C1/$C2, YX end address
    JSR $FFD8                         ; call KERNAL Save RAM to device
    BCS loaderror                     ; if carry set, a load error has happened
    RTS                               ;
sebas:                                ; Save extended basic
    lda #$08                          ; From address $0801
    sta $C2                           ; High byte start address
    lda #$01                          ; Prepare 1ow byte of start address
    sta $C1                           ; Store it
    ldx $2D                           ; set XY to begining of the variable area
    ldy $2E
    bne setstadd                      ; Continue SAVE
.endif
.if .referenced(loaderror)
loaderror:                            ;
    jmp $E1D1                         ;
.endif

; --------- bor -----------   
.if .referenced(dobor)
 dobor:                            ; 
    ldx #16                           ; Border color 0-15
    jsr getbytechk                    ; Get color
    stx $D020                         ; Store it to border VIC register
    rts                               ; end
.endif

; --------- cget -----------

.if .referenced(docget)
 docget:                               ;
    jsr textcoords                     ; First parameter in Y, second in X
    LDA $ECF0,X                        ; get the start of line low byte from the ROM table
    STA $14                            ; set the current screen line pointer low byte
    LDA $D9,X                          ; get the start of line high byte from the RAM table
    AND #$03                           ; mask 0000 00xx, line memory page
    ORA $0288                          ; OR with the screen memory page
    STA $15                            ; save the current screen line pointer high byte
    LDA ($14),Y                        ; then read
    JMP reta                           ; return A register
.endif
; --------- cdef -----------  
CHARPOINT = $A3                       ; 
.if .referenced(docdef)
docdef:                               ; Defines character. 9 parameters
    jsr getbytepar                    ; Get screen code
    jsr SetCharPoint                  ; set memory pointer to char definition
    ldy #0                            ; Loop: from 0
 take8:                               ; Repeats 8 times
    tya                               ; remember the pointer
    pha                               ; 
    jsr commagetbyte                  ; get the byte of char definition
    pla                               ; restore the pointer to char row
    tay                               ; 
    sei                               ; Disable interrupt. We need to switch off u/i MAP
    lda $01                           ; 6510 register 1 defines selected memory.
    pha                               ; Remember previous memory configuration
    and #$F8                          ; Put all RAMS in address space
    sta $01                           ; Write to 6510 register 1 to redefine memory
    txa                               ; x still contains the parameter
    sta (CHARPOINT),y                 ; now redefine the character row
    pla                               ; restore memory configuration
    sta $01                           ; Write to 6510 register 1 to redefine memory
    cli                               ; enable interrupt
    iny                               ; next character row
    cpy #8                            ; if not 8
    bne take8                         ; continue getting the next one
    rts                               ; 
.endif
; --------- dpoke -----------
DPOKEADDR=$FB                         ;
.if .referenced(dodpoke)
 dodpoke:                             ;
    jsr getintpar                     ; Get address
    sty DPOKEADDR                     ; Store it to zero page Low byte
    sta DPOKEADDR+1                   ; High bye
    jsr commagetint                   ; Get value 16 bit
    ldy #1                            ; Prepare relative address to store high byte
    sta (DPOKEADDR),Y                 ; Store the high byte
    dey                               ; Prepare relative address to store low byte
    lda $14                           ; Get the low byte
    sta (DPOKEADDR),Y                 ; Store the low byte
    rts                               ; End the command
.endif
; --------- dpeek -----------
.if .referenced(dodpeek)
 dodpeek:                             ;
    jsr getintpar                     ; Get the address in current memory configuration at $14,$15
    ldy #$01                          ; First high byte
    lda ($14), y                      ; Put it to A
    tax                               ; Keep in A
    dey                               ; Then decrement y
    lda ($14), y                      ; To find the low byte
    tay                               ; Put it to Y
    txa                               ; High byte to A
    JMP retay                         ; Return the value at AY
.endif
; --------- dlet -----------
; DLET a or DLET a,b : lines do not need to exist. As any program change it does CLR and returns to
; READY, but KCMD n,"DLET a,b" can be used within a program, it will continue from the line n
DLETTO=$22                            ; Destination of copying, at the end new end of program
DLETFROM=$5F                          ; Line address returned by ROM routine
.if .referenced(dodlet)
dodlet:                               ;
    jsr getintpar                     ; Get first line number to $14,$15
    jsr $A613                         ; Find address of the line or the next existing one
    lda DLETFROM                      ; Remember it as the start of deleted block
    pha                               ;
    lda DLETFROM+1                    ;
    pha                               ;
    jsr $0079                         ; Second parameter is optional
    beq dletlast                      ; If omitted, $14,$15 still keeps the first one
    jsr commagetint                   ; Get last line number
dletlast:                             ;
    jsr $A613                         ; Find address of the last line
    bcc dletstart                     ; Not found: it is already address of the first line to keep
    ldy #0                            ; Found: take the link to the line after it
    lda (DLETFROM),y                  ;
    tax                               ;
    iny                               ;
    lda (DLETFROM),y                  ;
    sta DLETFROM+1                    ;
    stx DLETFROM                      ;
dletstart:                            ;
    pla                               ; Start of deleted block
    sta DLETTO+1                      ;
    pla                               ;
    sta DLETTO                        ;
    cmp DLETFROM                      ; Is there anything to delete?
    lda DLETTO+1                      ;
    sbc DLETFROM+1                    ;
    bcs dletend                       ; No, leave the program and variables
    ldy #0                            ;
dletcopy:                             ; Move the rest of program down
    lda (DLETFROM),y                  ;
    sta (DLETTO),y                    ;
    inc DLETTO                        ;
    bne dletfrominc                   ;
    inc DLETTO+1                      ;
dletfrominc:                          ;
    inc DLETFROM                      ;
    bne dletcheck                     ;
    inc DLETFROM+1                    ;
dletcheck:                            ;
    lda DLETFROM                      ; Until start of variables
    cmp $2D                           ;
    lda DLETFROM+1                    ;
    sbc $2E                           ;
    bcc dletcopy                      ;
    lda DLETTO                        ; New start of variables
    sta $2D                           ;
    lda DLETTO+1                      ;
    sta $2E                           ;
    jsr $A659                         ; reset execute pointer and do CLR
    jsr $A533                         ; rebuild BASIC line chaining
dletend:                              ;
    jmp $A474                         ; READY
.endif
; --------- dlist -----------
.if .referenced(dodlist)
 dodlist:                               ;
    LDA #$01                          ; filename length
    TAX                               ;
    LDY #$E8                          ; there is a "$" at $E801 in ROM
    JSR $FFBD                         ; set filename, A=namelen, XY=address of name
    LDA #$08                          ; Device 8, last used device may be a tape
    STA $BA
    LDA #$60                          ; 
    STA $B9                           ; set secondary address
    JSR $F3D5                         ; send secondary address and filename
    JSR $F219                         ; set default input device
    LDY #$04                          ; skip 4 bytes (load address and link pointer)
FISIZE:                               ;
    JSR $EE13                         ; input a byte from the serial bus
    DEY                               ;
    BNE FISIZE                        ; loop
    LDA $90                           ; STATUS variable
    BNE ENDDIR                        ; check end of file
    JSR $EE13                         ; read byte from the serial bus (block count low)
    TAX                               ; keep it
    JSR $EE13                         ; read byte (block count high)
    JSR $BDCD                         ; print XA as unsigned 16 bit integer
    LDA #$20                          ; Space character
    JSR $FFD2                         ; print character to stdout
FINAME:                               ;
    JSR $EE13                         ; read character
    JSR $FFD2                         ; print character to stdout
    BNE FINAME                        ; loop until zero
    JSR $AAD7                         ; print carriage return character
    LDY #$02                          ;
    BNE FISIZE                        ; skip 2 bytes next time (link pointer)
ENDDIR:
    JSR $F642                         ; CLOSE
    jmp $F6F3                         ; reset default input device 
.endif

; --------- do -----------
; --------- ngosub -----------
.if .referenced(dodo) .or .referenced(dongosub)
dodo:                                 ; 
    lda #$91                          ; on token marks DO frame
    .byte $2c                         ; BIT to skip
dongosub:                             ; 
    lda #$8d                          ; gosub token
    sta $02                           ; Remember the token
    lda #3                            ; We will put 2x3 bytes on stack
    jsr $a3fb                         ; Check stack
    lda $7b                           ; Address of chrgetptr routine
    pha                               ; high byte
    lda $7a                           ; 
    pha                               ; low byte
    lda $3a                           ; push current line number
    pha                               ; high byte
    lda $39                           ; 
    pha                               ; low byte
    lda $02                           ; push the token
    pha                               ; 
.if .referenced(dongosub)
    cmp #$91                          ; DO just continues
    beq framedone
    jsr dongoto                       ; NGOSUB continues as calculated GOTO
framedone:
.endif
    jmp $a7ae                         ; parsing loop
.endif
; --------- dend -----------
.if .referenced(dodend)
dodend:                               ;
    jsr $AD9E                         ; Evaluate expression
    tsx
    lda $0103,x
    cmp #$91
    bne badnest

    lda $61
    bne dendfin
    lda $0107,x                       ; Get value for remembered CHRGET pointer
    sta $7b                           ; High byte
    lda $0106,x                       ; Also on the stack 
    sta $7a                           ; Low byte of remembered CHRGET pointer
    lda $0105,x                       ; High byte of remembered line number
    sta $3a                           ; restore line number
    lda $0104,x                       ; Low byte of remembered line number
    sta $39                           ; restore line number
    rts
dendfin:
    txa                               ; We need to discard 7 bytes on stack
    CLC                               ; So do it by incrementing
    ADC #7                            ; by 7 accumulator
    TAX                               ; then X
    txs                               ; Finally SP. Stupid instruction set!
    jmp $A8F8                         ; Exit through end of RETURN BASIC command
badnest:
    jmp $A8E3                         ; undefined statement error
.endif

; -------- econt ------------
.if .referenced(doecont)
doecont:                              ;
    jmp $A93B                         ; REM
.endif
;---------font--------------
TWFONT = $02                          ; 
.if .referenced(dofont)
dofont:                              ; 
    lda #'t'                          ; third letter must be t
    jsr checkthird                    ; get it
    ldx #2                            ; Paramter is just 0 (capitals/graphics of 1 lowercase/uppercase)
    jsr getbytechk                    ; Get parameter
    asl                               ; shift to position 1
    sta TWFONT                        ; temporary location
.if .referenced(dorint)
    sta rintfont                      ; Raster interrupt will need it
.endif
    lda $D018                         ; get Memory setup register
    and #$FD                          ; Reset bit 1
    ora TWFONT                        ; Now set it or leave unchanged
    sta $D018                         ; This changes address of character set by 2048
    rts                               ; 
.endif

; ------fint-------------
VMPOINTER=$FB
CMPOINTER=$FD

.if .referenced(dofint)
dofint:
    ldx #2
    jsr getbytechk
    ldx #1
    tay
    beq stopflash
    lda #<flashtimer
    ldy #>flashtimer
    jmp instirq
stopflash:
    jmp uninstirq
flashtimer:                           ;
.if .referenced(domto)
    lda mtobusy                       ; Characters are moved before their colors, so
    bne endflash                      ; skip one flash during MTO
.endif
    lda $A2
    and #$1F
    bne endflash
    lda VMPOINTER
    pha
    lda VMPOINTER+1
    pha
    lda CMPOINTER
    pha
    lda CMPOINTER+1
    pha
    lda #0
    sta CMPOINTER
    sta VMPOINTER
    lda $0288
    sta VMPOINTER+1
    lda #$D8
    sta CMPOINTER+1
    ldx #4
lp1:
    ldy #0
lp2:
    lda (CMPOINTER),y
    and #$0F
    cmp #8
    bcc blinked
    lda (VMPOINTER),y
    eor #$80
    sta (VMPOINTER),y
blinked:
    iny
    beq flashpage                     ; End of page
    cpx #1                            ; Last page is not complete
    bne lp2
    cpy #$E8                          ; Do not touch sprite pointers
    bne lp2
flashpage:
    inc CMPOINTER+1
    inc VMPOINTER+1
    dex
    bne lp2
    pla
    sta CMPOINTER+1
    pla
    sta CMPOINTER
    pla
    sta VMPOINTER+1
    pla
    sta VMPOINTER
endflash:
    rts
.endif
.if .referenced(domint)
domint:
    jsr getintpar
    ldx #4
    cmp #0
    bne setsndtimer
    cpy #0
    bne setsndtimer
    jmp uninstirq

setsndtimer:
    sei                               ; The old tune may be still playing
    sty SNDTABLE
    sta SNDTABLE+1
    jsr RESTART                       ; Start fetching from the beginning of the new tune
    cli

    lda #<soundirq
    ldy #>soundirq
    jmp instirq

soundirq:
    BIT ISSOUND
    BPL soundret
    DEC FRCOUNTER
    BNE soundret
    JSR FETCH
    CMP #0
    BEQ STOPPLAY
    CMP #255
    BEQ RESTART                       ; 255 = play again
    STA FRCOUNTER
PLAY1:
    JSR FETCH
    TAX
    JSR FETCH
    STA $D400,X
    DEC FRCOUNTER
    BNE PLAY1
    JSR FETCH
    STA FRCOUNTER
    rts
STOPPLAY: 
    STA ISSOUND                       ; A is 0 here
    rts
FETCH:
    LDA $FFFF
    INC FETCH+1
    BNE soundret
    INC FETCH+2
soundret:
    RTS

RESTART:
    lda #$FF
    STA ISSOUND
    LDA #1
    STA FRCOUNTER
    LDA SNDTABLE
    STA FETCH+1
    LDA SNDTABLE+1
    STA FETCH+2
    RTS
    
SNDTABLE:
   .WORD 0
FRCOUNTER:
   .BYTE 0
ISSOUND:
   .byte 0
.endif
;------ Demo song
_C=$4540
_CIS=$495E
_D=$4DBB
_DIS=$525A
_E=$573F
_F=$5C6F
_FIS=$61EF
_G=$67C2
_GIS=$6DED
_A=$7476
_AIS=$7B63
_B=$82B9
WAV1=$40
WAV2=$40
WAV3=$40

.macro note leng,pitch1,octave1,lig1,pitch2,octave2,lig2,pitch3,octave3,lig3
.local totreg,totstop,new1,new2,new3,stop1,stop2,stop3
.ifblank pitch1
new1=0
.else
new1=1
.endif

.ifblank pitch2
new2=0
.else
new2=1
.endif

.ifblank pitch3
new3=0
.else
new3=1
.endif

.ifblank lig1
  stop1=0
.elseif lig1 = 1
  stop1=0
.elseif lig1 = 2
  stop1=1
.elseif new1 = 1
  stop1=1
.else 
  stop1=0
.endif

.ifblank lig2
  stop2=0
.elseif lig2 = 1
  stop2=0
.elseif lig2 = 2
  stop2=1
.elseif new2 = 1
  stop2=1
.else 
  stop2=0
.endif

.ifblank lig3
  stop3=0
.elseif lig3 = 1
  stop3=0
.elseif lig3 = 2
  stop3=1
.elseif new3 = 1
  stop3=1
.else 
  stop3=0
.endif

totreg=3*new1+3*new2+3*new3
totstop=stop1+stop2+stop3

  .byte totreg
.if new1=1
  .byte 0
  .byte <(pitch1 .shr (6-octave1))
  .byte 1
  .byte >(pitch1 .shr (6-octave1))
  .byte 4,WAV1+1
.endif

.if new2=1
  .byte 7
  .byte <(pitch2 .shr (6-octave2))
  .byte 8
  .byte >(pitch2 .shr (6-octave2))
  .byte 11,WAV2+1
.endif

.if new3=1
  .byte 14
  .byte <(pitch3 .shr (6-octave3))
  .byte 15
  .byte >(pitch3 .shr (6-octave3))
  .byte 18,WAV3+1
.endif
  .byte (leng*7)/8

.if totstop<>0
  .byte totstop
  .if stop1=1
    .byte 4,WAV1
  .endif
  .if stop2=1
    .byte 11,WAV2
  .endif
  .if stop3=1
    .byte 18,WAV3
  .endif
  .byte leng/8
.endif

.endmacro

.macro pausec1 leng
  .byte 1
  .byte 4,$40
  .byte leng
.endmacro

; --------- gprint -----------
STRLEN = $04                          ; 
POSINSTR=$03                          ; 

.if .referenced(dogprint)
 dogprint: 
    jsr getx1y1                       ; take 2 parametars X1,Y1
    jsr commagetstring                ; Get the text, A = len, $22= pointer
    sta STRLEN                        ; Remember lenghth
    tax                               ; Set zero flag
    beq endtext                       ; Nothing to print
    lda #0                            ; 
    sta POSINSTR                      ; Initialize position in string
    sta CHARPOINT+1                   ; and upper byte of CHARPOINT
stringloop:                           ;
    ldy #$0                           ; logical color of bacground
    jsr setpixel                      ; Calculate address and also change background color
    bcs endtext                       ; Exit if out of screen
    ldy POSINSTR                      ; now get position inside string
    lda ($22),y                       ; and the char

asctoscr:                             ; PETSCII to screen code  
    tax                               ; Remember the ASCII code in X
    rol                               ; get three highest bits to
    rol                               ; become three lowest
    rol
    rol
    AND #$07                          ; mask lowest 3 bits
    tay                               ; Use it as index in table
    txa                               ; restore ASCII code
    clc                               ; 
    ADC SASCTABLE,Y                   ; ADD tableelement to ASCII code
    tax                               ; Now X contains screen code
    jsr SetCharPoint                  ; Calculate address of screen code bitmap
    sei                               ; Disable interrupt. We need to switch off u/i MAP
    lda $01                           ; 6510 register 1 defines selected memory.
    pha                               ; Remember previous memory configuration
.ifdef withinitfont
    and #$F8                          ; Put all RAMS in address space 
.else
    and #$FB                          ; In this configuration put character ROM and #$FB  )
.endif
    sta $01                           ; Write to 6510 register 1 to redefine memory
    ldy #7                            ; From position 7 to 0
charlp:                               ;
    lda (CHARPOINT),Y                 ; Get row of character definition
    and fontmask                      ; Fontmask is used in mode 5  to avoid very ugly text
    sta (POINT),Y                     ; Store into bitmap memory
    dey                               ; decrement counter
    bpl charlp                        ; and repeat including 0
    pla                               ; Reenable I/O, take memory gate
    sta $01                           ; Write to 6510 register 1 to redefine memory
    cli                               ; enable interrupt
    clc                               ; Incement X1 by 8
    lda X1                            ; Low byte
    adc #8                            ; +8
    sta X1                            ; Store
    bcc nextgpchar                    ; Skip increment high X1
    inc X1+1                          ; High byte
nextgpchar:
    inc POSINSTR                      ; Increment position in string
    dec STRLEN                        ; Decrement length
    bne stringloop                    ; Continue until 0
endtext:                              ;
    rts                               ;
.endif


;------hexp-------------
HEXVAL=$5C                            ;

.if .referenced(dohexp)
dohexp:
    jsr getstringpar                 ; Get string, A contains length
    ldy #0                           ; Initialize pointer to current char
    sty HEXVAL                       ; Reset value to zero
    sty HEXVAL+1                     ; Upper 8 bits
    sta $61                          ; Store string length
    cmp #0                           ; If it is zero?
    beq endhex                       ; Then skip calculation
hexlp: 
    ldx #4                           ; Four times shifting is 
lp:                                  ; Loop to multiply by 16 
    asl HEXVAL                       ; Lower byte shift
    rol HEXVAL+1                     ; High byte shift
    dex                              ; Dec loop counter
    bne lp                           ; And repeat
    lda ($22),Y                      ; Get the character
    cmp #65                          ; is it lower than 'A'
    bcc subdigit                     ; If yes decrement by 48
    sbc #8                           ; Else decrement by 55
subdigit:
    sbc #47                          ; C=0, so sbc needs 47
    cmp #$10                         ; Ignore results greater than 16
    bcs nxhexdig                     ; Greater or ewual, skip
    ora HEXVAL                       ; Add digit using or, lower nibble is 0
    sta HEXVAL                       ; store the digit
nxhexdig:
    iny                              ; Incremetn y to next character
    cpy $61                          ; Is it at end
    bne hexlp                        ; rturn to the loop
endhex:
    lda HEXVAL+1                     ; Convert number to A high Y low
    ldy HEXVAL                       ;
    jmp retay                        ; And exit the function
.endif
;------- iif --------
.if .referenced(doiif)
doiif:                                ;
    JSR $AD9E                         ; Evaluate expression
    LDA $61                           ; Exponent 0 means value 0
    bne execbehind                    ; If it is not, just continue execution
    JSR $0079                         ; Reread current character, it may be already end of line
scanelse:                             ; Now search for CONT token
    tax                               ; Keep the character, set zero flag
    beq execbehind                    ; If end of line then exit
    cpx #34                           ; Quote?
    bne scannext
scanquote:                            ; Skip everything until the closing quote
    JSR $0073
    tax
    beq execbehind                    ; Line may end without closing quote
    cpx #34
    bne scanquote
scannext:
    JSR $0073                         ; scan memory
    cpx #$9A                          ; compare previous one with CONT token
    bne scanelse                      ; Continue loop until found, or end of line
execbehind:                           ;
    rts                               ;
.endif
; --------- jpos -----------
.if .referenced(dojpos)
dojpos:                               ; Get joystick position
    ldx #2                            ; 0 - port 2, 1 - port 1
    jsr getbytechk                    ; get parameter
    lda 56320,x                       ; Bits #0=up , #1=down, #2=left, #3=right, #4=fire
    and #$1F                          ; Ignore upper 3 bits
    eor #$1F                          ; Due to inverted logic of port, we will reverse it
    JMP reta                          ; return A
.endif

; --------- kcmd -----------
; KCMD n,x$ : n = line where execution continues after the command in x$ finishes
;             (also if the command reports an error), x$ = command, up to 80 characters
.if .referenced(dokcmd)
 dokcmd:                              ;
    jsr getintpar
    sta kcmdcnthi
    sty kcmdcntlow
    jsr commagetstring                ; x low, y hi, $22=addr  a len
    tax                               ; x= length
    beq kcmdgoto                      ; If zero, there is nothing to execute, just continue from line n
    lda #(<afteridle)
    sta $0302
    lda #(>afteridle)
    sta $0303
oksize:
    ldy #0                            ; Set relative pointer in input buffer to 0
keycmdlp:                             ;
    lda ($22),Y                       ; Read character form input string
    sta $0200,Y                       ; Store it to input buffer
    iny                               ; Increment relative pointer of string and input buffer
    cpy #81                           ; If too big 
    beq endbuf                        ; ignore the rest
    dex                               ; Decrement length
    bne keycmdlp                      ; and repeat until length is 0
endbuf:
    lda #0                            ; Put zero terminator at end
    sta $0200,Y                       ; of input buffer
    LDX #$FF                          ; Prepare low byte of BASIC execute pointer
    LDY #$01                          ; Prepare high byte of BASIC execute pointer
    jmp $a486                         ; Exec BASIC line from input buffer
afteridle:                               ; Now the error handler
    lda #$83
    sta $0302
    lda #$A4
    sta $0303
    ldx #$FA                          ; Clear stack by setting it to $01FA
    txs                               ; To stack
    lda #$A7                          ; Just after JSR $A7ED  go interpret BASIC code from BASIC execute pointer
    pha                               ; Push high byte of return address
    lda #$E9                          ; So we will return to A7EA
    pha                               ; where is JMP $A7AE (loop)
kcmdgoto:                             ; Continue from the line n
    lda kcmdcntlow                    ; GET goto value (stored line number lo)
    sta $14                           ; Area for GOTO command
    lda kcmdcnthi                     ; GET goto value (stored line number hi)
    sta $15                           ; Area for GOTO command
    jmp $A8A3 
kcmdcntlow: .byte 0
kcmdcnthi: .byte 0
    
.endif
;---kif-------------------
; https://www.c64-wiki.com/wiki/Keyboard_code
.if .referenced(dokif)
dokif:  
    LDX #%11111111                    ; Set up ports DCO2 and DC03
    STX $DC02                         ; Data A direction read and write
    INX                               ; NOw 0
    STX $DC03                         ; Data B direction read only
    jsr getbytepar                    ; Read key code (6 bits)
    pha                               ; rember it
    lsr                               ; shift left three times
    lsr                               ; to get upper keyboar coordinate
    lsr
    and #7                            ; mask it, 
    TAX                               ; put to X
    lda SPRBITTAB,x                   ; Sprite bit table 0-7 values have single bit choosen
    eor #$FF                          ; Flip bits
    sta $DC00                         ; Select matrix column 
    pla                               ; return key code
    and #7                            ; low 3 bits
    TAX                               ; to X
    lda SPRBITTAB,x                   ; Use table to select bit
    ldx #$FF                          ; -1
    and $DC01                         ; Key is reset if the corresponding bit is zero
    beq pressed                       ; so keep -1 (true)
    inx                               ; now 0
pressed:
    txa                               ; A returns value
    ldx #$ff                          ; restore default value 
    stx $dc00                         ; column
    ldx #$7f                          ; default value
    stx $dc01                         ; key
    JMP $BC3C                         ; save A as integer byte and return
.endif
; --------- lint -----------  232 bytes
X2 = $A3                              ; 
Y2 = $04                              ; 
LINECOLOR = $03                       ; 
er = $14                              ; 
e2 = $A5                              ; 
sx = $A7                              ; 
sy = $A9                              ; 
dx = $AA                              ; 
dy = $05                              ; 
LINTMASK = $92

.if .referenced(dolint)
 dolint:                              ; 
    jsr getx1y1                       ; take 2 parametars X1,Y1
    jsr commagethiresXchk             ; Take X2, limited to 319
    sty X2                            ; Store it
    sta X2+1                          ; 
    ldx #200                          ; Take Y2, limited to 199
    jsr commagetbytechk               ; 
    stx Y2                            ; Store it
    ldx #4                            ; 
    jsr commagetbytechk               ; Take color, limited to 3
    sta LINECOLOR                     ; Storeit
    jsr $0079                         ; The last parameter is optional one
    beq deftexture                    ; Skip it if fail
    jsr commagetbyte                  ; Texture
    .byte $2c                         ; BIT to skip
deftexture:
    lda #$FF
    sta LINTMASK
setdx:                                ; DX = X2 - X1 : SX = 1 : IF DX<0 THEN SX = -1 : DX = -DX
    ldx #$01                          ; SX=1             
    stx sx                            ; SX low
    dex                               ; 
    stx sx+1                          ; SX high
    lda X2                            ; X2 low
    sec                               ; 
    sbc X1                            ; X2-X1 low
    sta dx                            ; DX low 
    lda X2+1                          ; X2 hi
    sbc X1+1                          ; X2-X1 ni
    sta dx+1                          ; DX high
    bpl setdy                         ; If Dx is not negative skip the following part
    dex                               ; SX=-1            
    stx sx                            ; SX low
    stx sx+1                          ; SX high
    inx                               ; X=0
    txa                               ; Now 0
    sec                               ; Negate dx
    sbc dx                            ; DX
    sta dx                            ; 0-dx low
    txa                               ; 0-
    sbc dx+1                          ; DX
    sta dx+1                          ; 0-dX hi

setdy:                                ; DY = Y2 - Y1 : SY = 1 : IF DY<0 THEN SY = -1 : DY = -DY
    lda Y2                            ; Y2
    sec                               ; 
    sbc Y1                            ; Y2-Y1 lo
    sta dy                            ; DY low
    txa                               ; x=0 here
    sbc #0                            ; After carry subtracted it will be 0 of FF
    sta dy+1                          ; DY hi
    inx                               ; x=1, to SY
    stx sy                            ; SY low
    dex                               ; X=0       
    rol                               ; Check DY sign
    bcc seter                         ; Skip if positive
    txa                               ; X=0 here so put 0 to A
    sec                               ; Negate dy
    sbc dy                            ; DY
    sta dy                            ; 0-dy low
    txa                               ; X=0 here so put 0 to A
    sbc dy+1                          ; DY
    sta dy+1                          ; 0-dy hi
    dex                               ; Now SY=-1            
    stx sy                            ; SY low
    inx                               ; X=0 a

seter:                                ; ER = -DY : IF DY-DX <0 THEN ER = DX
    sec                               ; Find 2KK of dy
    txa                               ; X=0 here so put 0 to A
    sbc dy                            ; DY
    sta er                            ; 0-dy low
    txa                               ; X=0 here so put 0 to A
    sbc dy+1                          ; DY
    sta er+1                          ; 0-dy hi
    sec
    lda dy                            ; DY low byte
    sbc dx                            ; DX low byte
    lda dy+1                          ; DY high byte
    sbc dx+1                          ; DX high byte
    bpl halfer                        ; Check DY-DX sign
    lda dx                            ; low dx
    sta er                            ; to low er           
    lda dx+1                          ; high dx
    sta er+1                          ; to high er
halfer:                               ; ER = INT(ER / 2)
    lda er+1                          ; copy high byte of ER into A
    asl                               ; copy sign bit of A into carry (shorter than CMP)
    ror er+1                          ; 
    ror er                            ; 

plotinline:                           ; PLOT X1,Y1,COLOR
    LDY LINECOLOR                     ; Get plot color

    asl LINTMASK                      ; We will rotate the mask
    bcc exitcrit                      ; If the highest bit zero skip plotting
    inc LINTMASK                      ; It is one, so restore the bottommost bit
    JSR setpixel1                     ; Plot the pixel
exitcrit:                             ; IF X1 = X2 AND Y1 = Y2 THEN RETURN
    lda X1                            ; Low bytes of X
    cmp X2                            ; 
    bne sete2                         ; If not equal continue
    lda X1+1                          ; High bytes of X
    cmp X2+1                          ; 
    bne sete2                         ; If not equal continue
    lda Y1                            ; Y coordinates
    cmp Y2                            ; 
    bne sete2                         ; If not equal continue
    rts                               ; Exit the command
sete2:                                ; E2 = ER
    lda er                            ; low er
    pha                               ; save e2 low byte
    ldx er+1                          ; high er
    stx e2+1                          ; to high e2
                                      ; IF -(E2+DX) < 0 THEN ER = ER - DY : X1 = X1 + SX
    clc                               ; A still has low byte of E2
    adc dx                            ; DX low byte
    txa                               ; E2 high byte
    adc dx+1                          ; DX high byte
    bmi isdy                          ; Check DY-DX sign
    lda er                            ; ER low
    sec                               ; 
    sbc dy                            ; ER-DY low
    sta er                            ; ER low 
    lda er+1                          ; ER high
    sbc dy+1                          ; ER-DY high
    sta er+1                          ; ER high

    lda X1                            ; X1 low
    clc                               ; 
    adc sx                            ; X1+SX low
    sta X1                            ; X1 low 
    lda X1+1                          ; X1 high
    adc sx+1                          ; X1+SX high
    sta X1+1                          ; X1 high
isdy:                                 ; IF E2-DY < 0 THEN ER = ER + DX : Y1 = Y1 + SY
    sec                               ; 
    pla                               ; restore E2 low byte
    sbc dy                            ; DY low byte
    txa                               ; E2 high byte
    sbc dy+1                          ; DY high byte
    bpl plotinline                    ; Check E2-DYsign
    lda er                            ; ER low
    clc                               ; 
    adc dx                            ; ER+Dx low
    sta er                            ; ER low 
    lda er+1                          ; ER high
    adc dx+1                          ; ER+Dx high
    sta er+1                          ; ER high 
    lda Y1                            ; Y1 
    clc                               ; 
    adc sy                            ; Y1+SY low
    sta Y1                            ; Y1 
    jmp plotinline
.endif
; ---------labs-------------
.if .referenced(dolabs)
dolabs:                             ; 
    lda $7a                         ; Get BASIC execution char pointer
    pha                             ; Low byte to stack
    lda $7b                         ; High byte
    pha                             ; High byte to stack

    lda 43                          ; Get program start
    sta $FB                         ; To traverse pointer
    lda 44                          ; High byte of program start
    sta $FC                         ; High byte of traverse pointer
labslp:
    ldy #0                          ; Get pointer to next line (relative 0
    lda ($FB),y                     ; from traverse pointer)
    bne labslp1                     ; Check if its low byte is zero
    iny                             ; If yes, get high byte of next line pointer
    lda ($FB),y                     ; (rel 1 form traverse pointer)
    beq endlabs                     ; If both are zero, end of program
labslp1:
    ldy #4                          ; Check if fourth byte 
    lda ($FB),y                     ; relative trom traverse pointer
    cmp #'l'                        ; is 'L'
    bne labslp2                     ; If not prepare to examine next line
    iny                             ; Now check fifth byte
    lda ($FB),y                     ; relative trom traverse pointer
    cmp #$96                        ; Is it DEF
    beq labelfound                  ; If yes, we are at label
labslp2:
    ldy #0                          ; Now get pointer to the next line
    lda ($FB),y                     ; Low byte
    pha                             ; keep the low byte on the stack
    iny                             ; Switch to high byte
    lda ($FB),y                     ; Get high byte
    sta $FC                         ; Store to high byte of traverse pointer
    pla                             ; restore the low byte of the next line
    sta $FB                         ; Store to low byte of traverse pointer
    jmp labslp                      ; Process next line
endlabs:                            ; Restore BASIC execution char pointer
    pla                             ; Get high byte form stack
    sta $7B                         ; Store it
    pla                             ; Get low byte from stack
    sta $7A                         ; Store it to BASIC execution char pointer
    rts                             ; Continue interpreting
labelfound:                         ; REM followed by SPACE, candidate for label
    lda $FB                         ; Get traverse pointer low
    clc                             ; Prepare to skip
    adc #06                         ; Skip 6 bytes
    sta $7A                         ; BASIC execution pointer low
    lda $FC                         ; Put traverse pointer high byte
    adc #0                          ; Add carry if 1
    sta $7B                         ; Basic execution pointet high
    jsr $b08b                       ; Get variable address
    sta $49                         ; Pointer to value of current variable during LET.
    sty $4a                         ; HHigh byte
    ldy #2                          ; Position 2 is line number
    lda ($FB),y                     ; Low byte
    sta $63                         ; to mantissa byte #2
    iny                             ; HIgh byte
    lda ($FB),y                     ; Get highy byte of line number
    jsr linetovar                     ; Store it into variable
    jmp labslp2                     ; Continue to next line

.endif

; ---------ldef-------------
.if .referenced(doldef)
doldef: 
    jsr $b08b                       ; Get variable address
    sta $49                         ; Pointer to value of current variable during LET.
    sty $4a                         ; High byte
    lda $39                         ; Low byte of line number
    sta $63                         ; to mantissa byte #2
    lda $3A                         ; High byte of line number
.endif
.if .referenced(doldef) .or .referenced(linetovar)
linetovar:                            ; Line number: A=high byte, $63=low byte
    sta $62                           ; here 64 uses BIG Endian?
    ldx #$90                          ; Exponent
    sec                               ; Unsigned: line number can be greater than 32767
    jsr $bc49                         ; Fill remaining FAC1 bytes
    jmp $bbd0                         ; Put FAC1 into variable pointed by $49 $4A
.endif
; ---------linput -----------  87 bytes
.if .referenced(dolinput)
dolinput:                             ; 
    jsr $B3A6                         ; Check for prg mode
    jsr $A560                         ; get input
    jsr $b08b                         ; find / create variable
    jsr $ad8f                         ; Check string type
    sta $49                           ; store pointer to descriptor
    sty $4a                           ; 
    ldy #2                            ; High byte buffer address $200
    lda #0                            ; Low byte buffer address
    tax                               ; Terminator character=0
    jsr $b489                         ; check string len
    jmp $a9da                         ; copy str to var
.endif
; -------lpos---------
.if .referenced(dolpos)
dolpos:
    jsr $A533                          ; Rebuild BASIC line chaining
    jsr getintpar                      ; Get BASIC line number
    jsr $A613                          ; Find the Line
    bcc noline                         ; If not found, exit
    ldy $5F                            ; Here is the address of the line, low byte
    lda $60                            ; High byte
    jmp retay                          ; Return 16 bit number
noline:
    jmp $A8E3                          ; Undefd statement error
.endif
; --------- mpoke ----------- 
.if .referenced(dompoke)
dompoke:                              ;
    jsr getintpar                     ; Get destination address for memory copy
    sty $fB                           ; Store the dest address into fb-FC
    sta $fC                           ; in zero page
    jsr commagetint                   ; Get source address for memory copy
    sty $fd                           ; Store the source address into fd-Fe 
    sta $fe                           ; high byte
    jsr commagetbyte                  ; Get new Memory gate byte 0 block inc, 1 block dec, 2 value inc, 3 value dec 
                                      ; Bits: xxRRRUVD     D=1 dec D=0 inc      V=0 from address V=1 value
                                      ;RRR $A000-$BFFF, $D000-$DFFF, $E000-$FFFF  if U=1
                                      ;000     RAM         RAM           RAM
                                      ;001     RAM         Character ROM RAM
                                      ;010     RAM         Character ROM KERNAL ROM
                                      ;011 BASIC ROM       Character ROM KERNAL ROM
                                      ;100     RAM         RAM           RAM
                                      ;101     RAM         I/O           RAM
                                      ;110     RAM         I/O           KERNAL ROM
                                      ;111 BASIC ROM       I/O           KERNAL ROM

    lsr                               ; Move two bottommost bits to
    ror                               ; becomet topmost bits
    ror                               ; This makes easy check using BIT command
    php                               ; Carry contains U bit(do we need to change memory config at $01
    and #$C7                          ; Now 2 topmost bits are DEC and value, 3 bottommost are mem config
    sta $2                            ; Stoire the config byte 
    jsr commagetint                   ; Get length for memory copy
    lda $1                            ; RFead the current memory configuration
    plp                               ; Restore carry flag
    pha                               ; Save memory configuration
    bcc nowcopy                       ; If Carry is = 0 we use default memory
    and #$F8                          ; Clear 3 bottom bits of mem config
    ora $2                            ; Sfuff them from config parameter
    sei                               ; Disable interrupt
    sta $1                            ; Change memory configuration
nowcopy:
    ldy #0                            ; Y will be zero during whole copy
copyloop:                             ;
    lda $14                           ; Low byte of counter
    bne declcount                     ; If not zero do not change high byte
    lda $15                           ; Check hight byte
    beq copied                        ; branch when NUM = $0000 (NUM is not decremented in that case)
    dec $15                           ; Low byte is 0 so decrement high byte
declcount:
    dec $14                           ; Decrement low byte
    bit $2                            ; BIT command copies two top bits to N and V flags
    bmi singleval                     ; If bit #7 is 1, store single value
    lda ($fd),Y                       ; get source byte
    sta ($fb),Y                       ; store to destination byte
    bvs decsrc                        ; If bit #6=1 do decrementing
incsrc:
    inc $FD                           ; Increment low source byte
    bne incdest                       ; if it is overflowed
    inc $FE                           ; then Increment high source byte
incdest:
    inc $FB                           ; Increment low destination byte
    bne endinc                        ; if it is overflowed
    inc $FC                           ; then Increment high destination byte
endinc:
    bne copyloop                      ; Copy loop, should not wrap to zero

decsrc:
    lda $fd                           ; check low source byte
    bne declosrc                      ; skip decrementing of high byte if it is zero
    dec $fe                           ; decrement high source byte
declosrc:
    dec $Fd                           ; decrement low source byte
decdest:
    lda $fB                           ; check low destination byte
    bne declodest                     ; skip decrementing of high byte if it is zero
    dec $fc                           ; decrement high destination byte
declodest:
    dec $FB                           ; decrement low destination byte
    jmp copyloop                      ; Copy loop
singleval:
    lda $fd                           ; get source byte
    sta ($fb),Y                       ; store to destination byte
    bvs decdest                       ; Overflow bit still here shows should we decrement or
    bvc incdest                       ; increment the destination address
copied:
    pla                               ; Restore memory config from the stack
    sta $1                            ; Put it to memory control register
    cli                               ; Enable interrupt
    rts                               ; return
.endif
;------mstr$---------------
.if .referenced(domstrs)
domstrs:                              ; Create static string by repeating one character
   jsr getchar                        ; Get first character from string
   pha                                ; Remember it
   jsr commagetbyte                   ; Now take number of characaters
   pha                                ; Keep it
   jsr $B47D                          ; make string space A bytes long
   jsr $b4ca                          ; Create string descriptor, also stores $FF to $0D
   pla                                ; return length
   tay                                ; Store it to Y
   pla                                ; get ASCII code from stack
fstrwithchar:
   dey                                ; Decrease pointer
   cpy #$ff                           ; If reached before 0
   beq fmstrs                         ; exit
   sta ($62),Y                        ; Store to pointer of new string
   bne fstrwithchar                   ; reloop
fmstrs: 
   rts                                ; end
.endif


; --------- mto -----------
; MTO x1,y1,x2,y2,d : works in text modes, needs no additional memory. Lines are swapped one by one, so
; the line that goes out travels to the other side. If it should not return, it is cleared there
MTODIR   = $02                        ; bit 0=reverse (down, right), bit 1=horizontal, bit 2=do not clear
MTOROWS  = $04                        ; Rows to do
MTOPTR   = $FB                        ; Current row
MTONEXT  = $FD                        ; Same row shifted for one position in scroll direction
MTOSTART = $A3                        ; First column
MTOEND   = $A4                        ; Column after the last one
MTOFILL  = $A5                        ; Value for clearing
.if .referenced(domto)
domto:
    jsr getwindow                     ; Address of top left corner, width and height
    ldx #8                            ; Direction 0-7
    jsr commagetbytechk
    sta MTODIR
.if .referenced(dofint)
    inc mtobusy
.endif
    ldy $3                            ; Width
    lsr                               ; carry=reverse
    and #1                            ; 1 if horizontal: there is one swap less than columns
    tax
    bcs mtoreverse
    beq mtoforward                    ; Forward: from column 0 to width or width-1
    dey
mtoforward:
    sty MTOEND
    lda #0
    sta MTOSTART
    ldy #$C8                          ; INY instruction
    bne mtosetstep                    ; always
mtoreverse:                           ; Reverse: from the last column to 0 or 1
    dex
    stx MTOEND                        ; $FF or 0
    dey
    sty MTOSTART
    ldx MTOROWS                       ; and from the bottom row
mtobottom:
    dex
    beq mtoisbottom
    clc
    lda MTOPTR
    adc #40
    sta MTOPTR
    bcc mtobottom
    inc MTOPTR+1
    bne mtobottom                     ; always
mtoisbottom:
    ldy #$88                          ; DEY instruction
mtosetstep:
    sty mtostep1
    sty mtostep2
mtorow:
    lda #32                           ; Clear with spaces
    jsr mtoline                       ; Characters
    lda MTOPTR+1
    pha
    and #$03                          ; Same position in color RAM
    ora #$D8
    sta MTOPTR+1
    lda $0286                         ; Clear with the current text color
    jsr mtoline                       ; Colors
    pla
    sta MTOPTR+1
    lda MTODIR
    and #$01                          ; Next row is below or above
    jsr mtoadd
    sty MTOPTR
    sta MTOPTR+1
    dec MTOROWS
    bne mtorow
.if .referenced(dofint)
    lda MTOROWS                       ; Always 0 here. DEC would leave the flag set forever
    sta mtobusy                       ; if previous MTO was stopped by RESTORE
.endif
    rts

mtoline:                              ; One row of characters or colors, A=value for clearing
    sta MTOFILL
    lda MTODIR
    and #$03
    jsr mtoadd
    sty MTONEXT
    sta MTONEXT+1
    ldy MTOSTART
    lda MTODIR
    and #$02
    bne mtohoriz
    ldx MTOROWS
    dex
    bne mtocell                       ; Vertical: swap with the next row
mtolast:                              ; Last row now contains the line that went out
    jsr mtoclear
mtostep1:
    iny                               ; Self modified: INY or DEY
    cpy MTOEND
    bne mtolast
mtoret:
    rts
mtohoriz:
    cpy MTOEND                        ; Horizontal: window may have only one column
    beq mtoclear
mtocell:
    lda (MTOPTR),y
    tax
    lda (MTONEXT),y
    sta (MTOPTR),y
    txa
    sta (MTONEXT),y
mtostep2:
    iny                               ; Self modified: INY or DEY
    cpy MTOEND
    bne mtocell
    lda MTODIR
    and #$02
    beq mtoret                        ; Horizontal: Y points to the character that went out
mtoclear:
    lda MTODIR
    and #$04
    bne mtoret                        ; It should stay there
    lda MTOFILL
    sta (MTOPTR),y
    rts

mtoadd:                               ; AY = MTOPTR + distance number A
    tax
    clc
    lda MTOPTR
    adc mtolow,x
    tay
    lda MTOPTR+1
    adc mtohigh,x
    rts
mtolow:     .byte 40,<(-40),1,<(-1)   ; Up, down, left, right
mtohigh:    .byte 0,$FF,0,$FF
.if .referenced(dofint)
mtobusy:    .byte 0                   ; Not zero during MTO
.endif
.endif
; --------- nrestore -----------
.if .referenced(donrestore)
 donrestore:                          ;
    jsr getintpar                     ; get line number
    JSR $A613                         ; search BASIC for temporary integer line number
    BCS dorestore                     ; If Found dskip to next
    LDX #$11                          ; Undefined statement
    JMP $A437                         ; ERROR
dorestore:                            ;
    LDA $5F                           ; Read number from temporary register
    SBC #$01                          ; Decrement it, Carry is already = 1
    STA $41                           ; DATA pointer low
    LDA $60                           ; Read number from temporary register
    SBC #$00                          ; Decrement higher byte
    STA $42                           ; DATA pointer hi
    rts                               ;
.endif
; --------- ngoto -----------
.if .referenced(dongoto)
dongoto:                              ;
    jsr getintpar                     ; Get the parameter
    jmp $A8A3                         ; Perform GOTO
.endif
; --------- olist ----------------
.if .referenced(doolist)
LINENUM=$A5
LINESTART=$A7
LINELINK=$A9
doolist:
        jsr getintpar        ; Get start renumber line
        sta LINENUM+1        ; Store it A= high
        sty LINENUM          ; Y=low
        jsr commagetint      ; Get line increment to $14 and $15
        lda $2b              ; Start of BASIC program
        sta LINESTART        ; pointer to start of line
        lda $2c              ; High byte of start of BASIC program
        sta LINESTART+1      ; pointer to start of line+1
renumlp:                     ; Renumber loop
        ldy #0               ; Relative position of line start 0
	lda (LINESTART),y    ; Link to next line
	sta LINELINK         ; Store it
	iny                  ; Positon 1 from line start
	lda (LINESTART),y    ; high byte of link to next line
	sta LINELINK+1       ; store high byte
	ora LINELINK         ; Check if zero
	beq endrenum         ; Exit if yes, end of program
    ldy #2
    lda (LINESTART),y
    tax
    iny
    lda (LINESTART),y
    JSR $BDCD
    lda #45              ; -
    jsr $ffd2
	ldy #3               ; Position 3, high byte of line num
	lda LINENUM+1	     ; get high byte of next line num
	cmp #$fa             ; If greater then 63999
	bcs endrenum	     ; yes, just leave
    PHA
	sta (LINESTART),y    ; no, now write new line nums to basic
	dey                  ; Position 2, low byte of line num
	lda LINENUM          ; get low byte of line number
	sta (LINESTART),y    ; Store it
    tax
    PLA
    JSR $BDCD
    ldy #4
lookrentokens:
    lda (LINESTART),y
    beq renblank
    cmp #$89            ; GOTO
    beq markrenjump
    cmp #$8D            ; GOSUB
    beq markrenjump
    cmp #$A7            ; THEN
    beq markrenjump
    cmp #$CB            ; GO
    beq markrenjump

    iny
    bne lookrentokens
markrenjump:
    lda #42              ; Print star
    jsr $ffd2

renblank:
    lda #32
    jsr $ffd2

        lda LINELINK         ; Get LINELINK
        sta LINESTART        ; Update low byte of LINESTART
        lda LINELINK+1       ; Get LINELINK high
        sta LINESTART+1      ; Update high byte of LINESTART
        clc                  ; Prepare carry
	lda LINENUM  	     ; Prepare to increment line number
	adc $14              ; add Low byte of step
	sta LINENUM	     ; store new line number
	lda LINENUM+1        ; High byte of line number
	adc $15              ; Add high byte of step
	sta LINENUM+1        ; Store high byte of line number
	bcc renumlp          ; cont. 
endrenum:
	jmp $a474	     ; sys out: ready. RENUMBER finished

.endif

; --------- oval -----------  175 bytes
CircleColor = $03                     ; 
X0 = $A3                              ; 
Y0 = $A5                              ; 
Xc = $A7                              ; 
Yc = $A9                              ; 
d = 5                                 ; 
Radius=$04                            ; 
OVDY=$69
OVDX=$6A
NVDY=$6B
NVDX=$6C
EXCE=$FF
OVOFF=$6D
OVN=$6E


.if .referenced(dooval)
dooval:                               ; 
    jsr gethiresXchk                  ; Get number between 0 and 319 in AY
    sty Xc                            ; Store it into Xc
    sta Xc+1                          ; High byte of the circle center
    ldx #200                          ; Y coordinate (0 to 199)
    jsr commagetbytechk               ; get it
    stx Yc                            ; Store it in Yc
    ldx #100                          ; Radius of the circle or elipses bigger semiaxis
    jsr commagetbytechk               ; get it
    stx Radius                        ; Store it
    ldx #3                            ; Shape: 0 circle, 1 wide ellipse, 2 narrow ellipse
    jsr commagetbytechk               ; get it
    sta EXCE                          ; EXCE keeps he shape
    ldx #4                            ; Logical color of the circle/ellipse 0-3
    jsr commagetbytechk               ; get it
    stx CircleColor                   ; Store the circle color
DrawCircle:                           ; 
                                      ; Initialize d= r/16 y = 0, x = radius
    LDA Radius                        ; Get radius
    BEQ EndCircle                     ; If zero, exit
    STA X0                            ; store the radius into X0
    lsr                               ; divide by 2
    lsr                               ; /4
    lsr                               ; /8
    lsr                               ; /16
    STA d                             ; d=r/16
    LDA #0                            ; 
    STA Y0                            ; y=0
CircleLoop:                           ; Bresenhem circle algorithm
                                      ; Plot 8 symmetric points
PlotCirclePoints:                     ; 8 symetrical points, but for ellipses we need to divide some coordinates 

    lda Y0                            ; get y into a
    ldx X0                            ; x ito x
    sta OVDY                          ; This value is same as y or halved
    stx OVDX                          ; This value is same as x or halved
    sta NVDY                          ; This value is same as y or halved
    stx NVDX                          ; This value is same as x or halved
    lda EXCE
    cmp #1                            ; Check the shape parameter
    beq WIDE                          ; Shape=1, wide elipse
    bcc PLOTPOINTS                    ; Shape is 0, circle

NARROW:                               ; Shape=2, narrrow ellipse
    lsr NVDY                          ; divide Y by 2
    lsr NVDX                          ; divide X by 2
    jmp PLOTPOINTS                    ; And continue in circle algorithm

WIDE:                                 ; Shape=2, wide ellipse
    lsr OVDY                          ; divide Y by 2
    lsr OVDX                          ; divide X by 2

PLOTPOINTS:                           ; 
    lda OVDY                          ; Plot (Xc +- x, Yc +- y)
    ldx NVDX
    jsr plot4
    lda OVDX                          ; Plot (Xc +- y, Yc +- x)
    ldx NVDY
    jsr plot4
    inc Y0                            ; Y=Y+1 
    LDA d                             ; Update decision variable d=d+Y
    clc
    adc Y0                            ;  d+Y0
    sta d                             ; d=d+y0
    sec                               ; T2=d-x
    sbc X0
    bmi cirlpchk                      ; if t2>=0 d=t2, X=x-1
    sta d                             ; store t2 to 2
    dec X0                            ; decrement x
cirlpchk:                             ; Circle loop check
    LDA Y0                            ; 
    CMP X0                            ; Check if y >= x (end condition)
    BCC CircleLoop                    ; If not yet contiue plotting
    BEQ CircleLoop                    ; Points at 45 degrees
EndCircle:                            ;
    RTS                               ;


plot4:                                ; Four points: A=vertical, X=horizontal distance from the center
    sta OVOFF
    stx OVN
    clc
    adc Yc                            ; Yc+distance
    bcc ovalbelow                     ; Below 256, setpixel will check it
    lda #$FF                          ; Out of screen
ovalbelow:
    jsr plot2
    lda Yc
    sec
    sbc OVOFF                         ; Yc-distance
    bcs plot2                         ; Not negative
    lda #$FF                          ; Out of screen
plot2:                                ; Two points in the row A
    sta Y1
    lda OVN
    jsr XcplusN                       ; Add it to Xc , give to X1 and plot the pixel
    lda OVN                           ; Subtract it from Xc, give to X1 and plot the pixel
    jmp XcminusN
XcplusN:                              ; A at entry contains number added to Xc
    CLC                               ;
    ADC Xc                            ; A=A+Xc
    STA X1                            ; Low byte
    LDA Xc+1                          ; Prepare high byte
    ADC #0                            ; Add carry
    JMP gocirpix                      ; Store upper byte of X1 and plot

XcminusN:
    EOR #$FF                          ; We need to negate, so 1 complement
    SEC                               ; Carry is 1 to give us 2ndcomplement
    ADC Xc                            ; Add
    STA X1                            ; low byte of X1
    LDA Xc+1                          ; Get high byte of Xc
    ADC #$FF                          ; upper byte of 2nd complement
gocirpix:                             ;
    STA X1+1                          ; Store upper byte of X1
    LDY CircleColor                   ; Set Y register to color
    jmp setpixel                      ; Plot pixel and return from soubroutine
.endif

; --------- pint -----------
; PINT x,y,c : works with 8 pixels (one byte) at once, both in mode 4 and 5. Places to be continued are kept
; in free memory between arrays and strings, 3 bytes each: mask, X with its highest bit in bit 0, Y
PINTSTACK  = $14                      ; First free place
PINTOLD    = $A3                      ; Color to be replaced, repeated in all pixels
PINTSEED   = $A4                      ; Pixels from which painting starts
PINTSEEDX  = $A5                      ; and their X coordinate
PINTENTER  = $03                      ; Pixels of the current byte from which painting continues
PINTFREE   = $04                      ; Pixels of the current byte that have the old color
PINTTEMP   = $05
PINTNEAR   = $A7                      ; Paintable pixels above (+0) and below (+2) the previous byte
.if .referenced(dopint)
dopint:
    jsr getx1y1
    ldx #4                            ; Logical color 0-3
    jsr commagetbytechk
    tay
    lda BMASKS,y
    sta BITMASK                       ; New color for pokevideo
    jsr CALC
    jsr readbitmap
    sta PINTTEMP
    ldy #4                            ; Find the color of the starting pixel
pintcolor:
    dey
    lda BMASKS,y
    eor PINTTEMP
    and BITTAB,x
    bne pintcolor                     ; One of them must be equal
    lda BMASKS,y
    sta PINTOLD
    cmp BITMASK
    beq pintdone                      ; Nothing to do if it already has the new color
    lda $31                           ; End of arrays
    sta PINTSTACK
    lda $32
    sta PINTSTACK+1
    lda X1                            ; From now on X1 is the first pixel of a byte
    and #$F8
    sta X1
    lda BITTAB,x
    bne pintseg                       ; Always
pintdone:
    rts
pintpop:                              ; Take the next place
    lda PINTSTACK
    cmp $31
    bne pintnext
    lda PINTSTACK+1
    cmp $32
    beq pintdone                      ; No more of them
pintnext:
    lda PINTSTACK
    sec
    sbc #3
    sta PINTSTACK
    bcs pintnodec
    dec PINTSTACK+1
pintnodec:
    ldy #2
    lda (PINTSTACK),y
    sta Y1
    dey
    lda (PINTSTACK),y
    tax
    and #$F8
    sta X1
    txa
    and #$01
    sta X1+1
    dey
    lda (PINTSTACK),y
pintseg:                              ; Paint one horizontal segment. First find its right end
    sta PINTSEED
    sta PINTENTER
    lda X1
    ora X1+1
    sta PINTSEEDX
    jsr pintmatch
pintright:
    lda PINTENTER
    jsr pintexpand
    lsr                               ; Does it reach the right edge of the byte?
    bcc pintrightend
    lda X1+1
    lsr
    lda X1
    bcc pintgoright
    cmp #$38                          ; Last byte in the row
    beq pintrightend
pintgoright:
    clc
    adc #8
    sta X1
    bcc pintnocarry
    inc X1+1
pintnocarry:
    lda POINT                         ; Next byte in the row, this is much faster than CALC
    clc
    adc #8
    sta POINT
    bcc pintsamepage
    inc POINT+1
pintsamepage:
    jsr pintread
    bpl pintback                      ; First pixel has other color
    lda #$80
    sta PINTENTER
    bne pintright                     ; Always
pintback:
    jsr pintgoleft
pintrightend:                         ; Now paint from right to left
    lda #0
    sta PINTNEAR
    sta PINTNEAR+2
pintleft:
    jsr pintmatch
    lda X1
    ora X1+1
    cmp PINTSEEDX
    bne pintnotseed
    lda PINTENTER                     ; Seed may contain several separate parts
    ora PINTSEED
    sta PINTENTER
pintnotseed:
    lda PINTENTER
    jsr pintexpand
    beq pintstop                      ; Nothing here, left end was at the edge of the byte
    ldx #<(pintmask-BITTAB)           ; Use pintmask instead of one of the masks from the table
    jsr pokevideo
    lda Y1
    beq pintbelow
    dec Y1
    ldx #0
    jsr pintcheck                     ; Row above
    inc Y1
pintbelow:
    lda Y1
    cmp #199
    beq pintrowdone
    inc Y1
    ldx #2
    jsr pintcheck                     ; Row below
    dec Y1
pintrowdone:
    lda pintmask
    bpl pintstop                      ; It does not reach the left edge of the byte
    lda X1
    ora X1+1
    beq pintstop                      ; First byte in the row
    jsr pintgoleft
    lda #1
    sta PINTENTER
    bne pintleft                      ; Always
pintstop:
    jmp pintpop

pintgoleft:
    lda X1
    sec
    sbc #8
    sta X1
    bcs pintret
    dec X1+1
pintret:
    rts

pintmatch:                            ; Finds which pixels of the byte have the old color. Keeps Y
    jsr CALC
pintread:                             ; Entry point if the address is already known
    jsr readbitmap
    eor PINTOLD                       ; Same pixels are 0 now
    ldx lowestx1
    beq pintmono
    sta PINTTEMP                      ; Multicolor: both bits must be 0
    lsr
    ora PINTTEMP
    and #$55
    sta PINTTEMP
    asl
    ora PINTTEMP
pintmono:
    eor #$FF
    sta PINTFREE                      ; N flag is the first pixel
    rts

pintexpand:                           ; Spreads pixels from A left and right as far as possible. Keeps Y
    and PINTFREE
    beq pintexpanded
    ldx PINTFREE
    inx
    bne pintspread
    lda #$FF                          ; Whole byte is free
pintspread:
    sta pintmask
    lsr
    ora pintmask
    sta PINTTEMP
    asl
    ora PINTTEMP
    and PINTFREE
    cmp pintmask
    bne pintspread
pintexpanded:
    sta pintmask
    ora #0                            ; Z flag=nothing
    rts

pintcheck:                            ; Remember pixels of the neighbour row. X=0 above, X=2 below
    txa
    pha
    lda Y1                            ; POINT is still good if the row is in the same 8x8 block, and the
    and #7                            ; previous call did not change it. It is always true for rows 2-6
    tay
    cmp #7
    beq pintcalc
    cmp #2
    bcc pintcalc
    jsr pintread
    jmp pintchecked
pintcalc:
    jsr pintmatch
pintchecked:
    pla
    tax
    lda PINTFREE
    and pintmask
    sta PINTTEMP
    ldy PINTNEAR,x
    sta PINTNEAR,x
    cpy #$80                          ; If they continue in the previous byte, they are already
    bcc pintpush                      ; remembered there, so clear ones from the right
    adc #0                            ; +1, carry is 1
    and PINTTEMP
pintpush:
    tay                               ; Y=mask
    beq pintpushed
    lda PINTSTACK                     ; Is there enough memory?
    clc
    adc #3
    tax
    lda PINTSTACK+1
    adc #0
    cpx $33                           ; Start of strings
    sbc $34
    bcs pintnomem
    tya
    ldy #0
    sta (PINTSTACK),y
    iny
    lda X1
    ora X1+1
    sta (PINTSTACK),y
    iny
    lda Y1
    sta (PINTSTACK),y
    stx PINTSTACK
    cpx #3
    bcs pintpushed
    inc PINTSTACK+1
pintpushed:
    rts
pintnomem:
    jmp $A435                         ; Out of memory error
.endif
; --------- pon -----------  
.if .referenced(dopon)
 dopon:                               ; 
    jsr getx1y1                       ; Get coordinates
    ldx #4                            ; Logical color 0-3. In mode 2, colors 1,2,3 behave as 1.
    jsr commagetbytechk               ; Get the last parameter
    tay                               ; To forward the logical color
    jmp setpixel1                     ; 
.endif
; --------- pget -----------
.if .referenced(dopget)
 dopget:                              ; read the color of pixel
    lda X1                            ; save X1, Y1 because it may be called from PON, LINT, OVAL and QSQR
    pha
    lda X1+1                          ; high byte of X1
    pha
    lda Y1                            ; Y1
    pha
    jsr getx1y1                       ; Get parameters in X1, Y1, used in CALC
    jsr CALC                          ; calculate memory address
    pla                               ; Restore values we no longer need
    sta Y1                            ; first Y1
    pla
    sta X1+1                          ; then X1 high
    pla
    sta X1                            ;  finally X1 low
    jsr readbitmap                    ; Now we have bitmap. X points to pixel from the left for mode 5 it is odd
pointm2:                              ;
    and BITTAB,X                      ; Mask bits that are not relevant
shiftpoint:                           ;
    cpx #7                            ; if we are already at the seventh position
    beq pointret                      ; bit 0 or bits 0,1 contain logical color
    lsr                               ; otherwise shift to right
    INX                               ; increment counter
    bne shiftpoint                    ; branch always to shift point
pointret:                             ;
    jmp reta                          ; Now a contains logical color, and returnit. Zero flag is 1 here.
.endif
; --------- qsqr -----------
PATTERN=$A3                           ; 
PMASK=$A4                             ; 
PROWS=$A5                             ;
WID=$03                               ; 

.if .referenced(doqsqr)
doqsqr:
    jsr getx1y1                       ; take 2 parametars X1,Y1
    jsr commagetbyte                  ; Width in pixels, but will be rounded to divisible by 8
    lsr                               ; Divide it by 8
    lsr                               ; 
    lsr                               ; 
    sta WID                           ; Store stripe width
    jsr commagetbyte                  ; Get the stripe height in pixels
    stx Y2                            ; Store the stripe height
    jsr commagetint                   ; Get the pattern in low byte and EOR mask in high
    sty PATTERN                       ; Store the pattern
    sta PMASK                         ; Store the mask
    lda #200                          ; Clip the height: at most 200-Y1 rows
    sec
    sbc Y1
    cmp Y2
    bcs qsqrrows                      ; Fits on the screen
    sta Y2
qsqrrows:
    lda X1+1                          ; Clip the width: at most 40-X1/8 stripes
    lsr                               ; Bit 8 of X1 to carry
    lda X1
    ror
    lsr
    lsr                               ; A=X1/8
    eor #$FF                          ; Negate
    sec
    adc #40                           ; 40-X1/8
    cmp WID
    bcs qsqrcols                      ; Fits on the screen
    sta WID
qsqrcols:
    lda WID                           ; Nothing to paint if narrower than 8 pixels
    beq endpaint
    lda Y2                            ; or if height is zero
    beq endpaint
    lda #1                            ; Initialize row counter to 1
    sta PROWS                         ; Store it
    JSR CALC                          ; Take address of top left corner
ploop:                                ; Start a new line
    lda PATTERN                       ; Get the pattern
    eor PMASK                         ; XOR it with mask
    sta PATTERN                       ; Store the pattern
    tya                               ; Store y (row in 8x8 block)
    pha                               ; on the stack
    ldx WID                           ; Get the stripe width in bytes
horiz:                                ; Horizontal loop
    lda PATTERN                       ; Get the pattern for the current row
    sta (POINT),Y                     ; Store it
    tya                               ; 
    clc                               ; to get a new pixel column
    adc #8                            ; Increment y by 8
    tay                               ;
    dex                               ; Counter of vertical stripes
    bne horiz                         ; go to loop if not zero
    pla                               ; restore y from the stack
    tay                               ; 
    dec Y2                            ; decrement the row counter
    beq finp                          ; It was the last row
    iny                               ; Increment it
    cpy #8                            ; If it is 8, we need to change horizontal stripe 320x8
    bne ploop                         ; Next line if not
    inc PROWS                         ; This will be used later, for attribute coloring
    ldy #0                            ; Reset y
    clc                               ; Carry for ad
    lda POINT                         ; Add 320 to POINT, next 8x8 block
    adc #64                           ; 320=1x256+64
    STA POINT                         ; store the low byte
    lda POINT+1                       ; get the high byte
    adc #1                            ; 320=1x256+64
    STA POINT+1                       ; store the high byte
    bne ploop                         ; Always, high byte is not zero
finp:                                 ;
    lda updattrib+1                   ; We still have attribute address of the left corner
    sta POINT                         ; Copy it to POINT
    lda updattrib+2                   ;
    STA POINT+1                       ;
ATTRPAINT:                            ; Outer loop for filling the attributes
    ldy #0                            ; Inner loop counter is Y
ATTRROW:                              ;
    lda attrib                        ; Get color attribute
    sta (POINT),Y                     ; Store it 
    iny                               ; Increment y
    cpy WID                           ; Reached width
    bcc ATTRROW                       ; If not, repeat
    lda POINT                         ; Increment attribute pointer by 40
    adc #39                           ; That is width (carry is here sure =1)
    sta POINT                         ; Store low
    bcc ATTRROWC
    inc POINT+1                       ; Increment high byte
ATTRROWC: 
    dec PROWS                         ; Attribute row counter
    bne ATTRPAINT                     ; End of attribute row
endpaint:
    rts                               ;
.endif
; --------- rint -----------
; RINT r,m : r = first text row (1-24) of the lower part, m = its video mode (0-5). RINT 0 = no split
; Two or more sprites crossing the split line will disturb the first row below it. Sprite pointers of
; the lower part are in its own screen memory (2040-2047 for mode 0), SDEF sets them for the upper part
; Modes 1-3 share memory at $CC00 with colors of modes 4 and 5, so combine graphics with text mode 0
.if .referenced(dorint)
dorint:                               ;
    ldx #25                           ; Row 0-24
    jsr getbytechk                    ;
    beq rintoff                       ; 0 = remove the split
    asl                               ; Row has 8 raster lines
    asl                               ;
    asl                               ; carry=0
    adc #44                           ; Row 0 starts at 51, interrupt is 7 lines earlier
    pha                               ;
    ldx #6                            ; Mode 0-5
    jsr commagetbytechk               ;
    sei                               ;
    stx rintmode                      ;
    pla                               ;
    sta rintline                      ;
    lda $D011                         ; Raster line bit 8 = 0
    and #$7F                          ;
    sta $D011                         ;
    lda #RINTBOTTOM                   ; First interrupt is below the text area
    sta $D012                         ;
    lda #1                            ;
    sta rintphase                     ; and it will switch to the upper part
    sta $D019                         ; Forget old request
    sta $D01A                         ; Enable raster interrupt
    cli                               ;
    rts                               ;
rintoff:                              ;
    sta $D01A                         ; Disable raster interrupt
    ldx videomode                     ; Whole screen is in the current mode
    jmp setvideo                      ;
.endif
; --------- rgoto -----------
.if .referenced(dorgoto)
 dorgoto:                             ; On error handler
    jsr getintpar                     ; Get program line to be executed on trap
    sty errllow                       ; Store low byte of program line number
    sta errlhi                        ; And high byte
    lda #<Traphandler                 ; Now get the handler address
    sta $0300                         ; Store lower byte to ERR vec
    lda #>Traphandler                 ; High byte of handler address
    sta $0301                         ; Store higher byte to ERR vec 
    rts                               ;
Traphandler:                          ; x contains error code
    lda #$8B                          ; Normal Error vector will be restored at $E38B
    sta $300                          ; Store low byte to ERR vec
    lda #$E3                          ; Now high byte
    sta $301                          ; Store high byte to ERR vec
    txa                              
    bpl doonerror                     ; Highest bit indicates, no error
    jmp $E38B                         ; Just print ready READY
doonerror:                            ; Now the error handler
.if .referenced(dokcmd)
    lda #$83                          ; If the error happened inside KCMD, its handler must not stay active
    sta $0302
    lda #$A4
    sta $0303
.endif
    stx errcode                       ; X contains Error code  $39-$3A line number
    lda errllow                       ; GET goto value (stored line number lo)
    sta $14                           ; Area for GOTO command
    lda errlhi                        ; GET goto value (stored line number hi)
    sta $15                           ; Area for GOTO command
    lda $39                           ; After triggered store the line number that caused error
    sta errllow                       ; line lo new value, 
    lda $3A                           ; high byte
    sta errlhi                        ; line hi new value, now holds line number that caused error (for RGET)

    ldx #$FA                          ; Clear stack by setting it to $01FA
    txs                               ; To stack
    lda #$A7                          ; Just after JSR $A7ED  go interpret BASIC code from BASIC execute pointer
    pha                               ; Push high byte of return address
    lda #$E9                          ; So we will return to A7EA
    pha                               ; where is JMP $A7AE (loop)
    jmp $A8A3                         ; Execute GOTO 
.endif
; ----------rget--------------
.if .referenced(dorget)
dorget:
    ldx #2                             ; Parameter can be just 0 (error line) or 1 (error code)
    jsr getbytechk                     ; Get it
    ldy errllow,x                      ; And it is index to table that explains
    lda errlhi,x                       ; low byte
    JMP retay                          ; return integer value
.endif
;----- SCLR ------------------------------------------
CHROUT   = $FFD2
.if .referenced(dosclr)
dosclr:                               ; sclr has no parameters, but relies on video mode
    lda videomode                     ; get video mode
    cmp #4                            ; For modes below 4 and 5 
    bcc textcls                       ; just do simple screen clear from kernal 
    beq clearattributes               ; For mode 4, clear video memory and color bytes  
    lda thirdcolor                    ; For mode 5 also Fill $D800-$DBFF with logical color 3
    ldy #$D8                          ; Page D8
    ldx #4                            ; 4 pages
    jsr fillblock                     ; fill it
.endif
.if .referenced(clearattributes)
clearattributes:                      ; This is called for both modes 4 and 5
    lda attrib                        ; Get attribute byte and put it between $CC00 and $CFE7
    ldy #$CC                          ; page CC
    ldx #3                            ; 3 pages
    jsr fillblock                     ; fill it
    ldx #$E8                          ; and first 232 bytes of the last page, because
clrlastattr:                          ; last 8 bytes are sprite pointers
    sta $CEFF,x
    dex
    bne clrlastattr
    lda #0                            ; Fill bitmap with zeros between E000 and FFFF
    ldy #$E0                          ; Page E0
    ldx #32                           ; 32 pages
    jmp fillblock                     ; fill it and return
.endif
.if .referenced(textcls)
textcls:                              ; 
    lda #$93                          ; PRINT CHR$(147) to clear screen
    jmp CHROUT                        ; Show the characer and return
.endif

; --------- send -----------
.if .referenced(dosend)
 dosend:                                ;
    jsr getstringpar                  ; Get the string to be sent
    sta $b7                           ; Length of file name or disk command;
    stx $bb                           ; Pointer to current file name or disk command
    sty $bc                           ;
    lda #0                            ; Put zero to ST variable
    sta $90                           ; ST variable
    lda #15                           ; 15 is secondary address for communication with disk
    sta $b9                           ; secondary address
    lda #8                            ; Device 8 is first disk
    sta $ba                           ; Device number of current file.
    jsr $ffb1                         ; command a device on the serial bus to receive data. A=device number
    jsr $ffae                         ; Now call UNLISTEN
    lda $90                           ; Read ST
    bne bad                           ; If not zero, something is wrong
    jmp $f3d5                         ; Send secondary address and string
bad:                                  ;
    jmp $F707                         ; Device not present error
.endif

; --------- sdef -----------
SPRNUM=$02                            ; 
SPRITEPOINTER=$FB                     ; 
SPHELP=$FD                            ; 
SPNUM2=$FE                            ; 

.if .referenced(dosdef)
dosdef:                               ;
    lda #$F8                          ; Last 8 bytes of screen memory are sprite pointer
    sta SPRITEPOINTER                 ; So lower byte of screen memory address is F8
    lda $DD00                         ; Bits 15-14 of screen memory are inverted two lowest bits of VIC base
    ldy $D018                         ; Read VIC Memory Control Register
.if .referenced(dorint)
    pha
    lda $D01A                         ; If the screen is split, registers are changing all the time
    lsr
    pla
    bcc sdefregs
    ldx videomode                     ; so use values for the upper part
    lda tabdd00,x
    ldy tabd018,x
sdefregs:
.endif
    and #$03                          ; Ignore other bits of DD00
    eor #$03                          ; Invert them
    sta SPRITEPOINTER+1               ; Temporary store
    tya
    and #$F0                          ; In the higher nibble we have bits 13-10 of the Screen address
    lsr SPRITEPOINTER+1               ; Push topmost bits into accumulator
    ror                               ; now bit #14 is ready
    lsr SPRITEPOINTER+1               ; Again
    ror                               ; We have now bit #15
    ora #3                            ; bits #8 and #9 are 1
    sta SPRITEPOINTER+1               ; FC-FD now keeps address of sprite pointer

    ldx #8                            ; Sprite number 0-7
    jsr getbytechk                    ; Get the sprite num
    stx SPRNUM                        ; Store it
    jsr commagetint                   ; Get memory address
    sty SPHELP                        ; Addres of sprite relative from VIC as (ADDR MOD 16384)/64
    asl SPHELP                        ; The same effect is shifting address to left twice
    rol                               ; 
    asl SPHELP                        ;
    rol                               ; A contains sprite pointer
    ldy SPRNUM                        ; Get sprite number
    sta (SPRITEPOINTER),y             ; And do it
    ldx #16                           ; color is 0-15
    jsr commagetbytechk               ; get color to a and x
    ldx SPRNUM                        ; again sprite number
    sta $D027,x                       ; store sprine color for specific num
    ldx #8                            ; Style 0-7
    jsr commagetbytechk               ; Style: bit 0 - double width, bit 1 double height, bit 2 multicolor
    stx SPHELP                        ; Prepare to read style bit by bit
    ldx SPRNUM                        ; again sprite number
    ldy #$1D                          ; Double width is at DD1D
    jsr setresbit                     ; Shift SPHELP and store
    ldy #$17                          ; Double height at DD17
    jsr setresbit                     ; Shift SPHELP and store
    ldy #$1C                          ; multicolor at DD1C
    jmp setresbit                     ; jmp setresbit fallout here
.endif
; --------- spos -----------
.if .referenced(dospos)
 dospos:                              ; Set sprite position
    ldx #8                            ; Sprite number 0-7
    jsr getbytechk                    ; get sprite number in A and X
    sta SPRNUM                        ; store it
    asl                               ; multiply by 2
    sta SPNUM2                        ; Sprite number is doubled and stored in SPNUM2
    jsr commagetint                   ; Get X coordinate
    sta SPHELP                        ; Store upper byte
    cmp #2                            ; It must be maximally 1
    bcs sprxbig                       ; Otherwise illegal quantity error
    tya                               ; Get lower byte of x coordinate
    ldy SPNUM2                        ; Form D000 are x,y coordinates of sprites
    sta $D000,y                       ; store low byte of x coordinate
    ldx SPRNUM                        ; x points to single bit table
    ldy #$10                          ; 8 th bit X coordinate at $D010
    jsr setresbit                     ; Set it or reset
    jsr commagetbyte                  ; y coordinate must be between 0 and 255
    ldy SPNUM2                        ; again get doubled sprite number
    sta $D001,y                       ; as y coordinates are every second byte
    ldx #4                            ; z coordinate 0-3 bit #0 visibility, bit #1 priority 0 front, 1 back
    jsr commagetbytechk               ; read the value
    stx SPHELP                        ; put it to SPHELP
    ldx SPRNUM                        ; Put sprite number to X
    ldy #$15                          ; Sprite enable is at D015
    jsr setresbit                     ; Shift SPHELP and store
    ldy #$1B                          ; Sprite priority is at DO1B
    jmp setresbit                     ; Shift SPHELP and store and return
sprxbig:                              ;
    jmp $b248                         ; Illegal quantity error
.endif
.if .referenced(setresbit)
setresbit:                            ;
    lda SPRBITTAB,x                   ; Get single bit table
    lsr SPHELP                        ; Shift the control byte
    bcs setsprbit                     ; If last bit was = 1 go to set bit
    eor #$FF                          ; Resetting: invert
    and $D000,Y                       ; Perform jump
    bcc storesprbit                   ; Carry is still = 1, skip the rest
setsprbit:
    ora $D000,Y                       ; Setting: perform OR
storesprbit:
    sta $D000,Y                       ; Now store
    rts                               ;
.endif

; -------- slet -------------
SLETFROM=$22
.if .referenced(doslet)
doslet:                              
    jsr $b08b                         ; Find destination variable, descriptor in AY
    jsr $ad8f                         ; Check string type
    sta $49                           ; Descriptor address
    sty $4a
    sta $64
    sty $65
    ldy #2
    lda $2e                           ; Text below BASIC variables is a constant inside of the program
    cmp ($49),y
    bcc sletvar
    jsr $AA52                         ; so make a copy, not to change the program itself
sletvar:
    lda $49                           ; Remember the descriptor address
    pha
    lda $4a
    pha
    jsr commagetbyte                  ; destination start position
    pha                               ; remember it
    jsr commagetstring                ; Get source string, A=lengthm $22=address
    sta $3                            ; source length
    pla                               ; return the start position
    tax                               ; to X
    dex                               ; BASIC uses string index 1, so decrement
    pla                               ; Restore the descriptor address
    sta $4a
    pla
    sta $49
    ldy #2                            ; Read descriptor now, as garbage collection could move the string
    lda ($49),y
    sta SLETTO+2                      ; To address - self modified code
    dey
    lda ($49),y
    sta SLETTO+1
    dey                               ; y=0 is also pointer to string start
    lda ($49),y
    sta $2                            ; to length
cstr:
    cpy $3                            ; Did we reach the source end?
    bcs endstr                        ; if yes exit, also for empty source
    cpx $2                            ; X >=dest length
    bcs toolong                       ; If yes, string too long

    lda (SLETFROM),y                  ; Read the source
SLETTO:                               ; self modifiable
    sta $1234,x                       ; stor the destination
    inx                               ; increment dest pointer register
    iny                               ; increment source pointer register
    bne cstr                          ; Always, source is not longer than 255
endstr:
    rts                               ; String is copied
toolong:
    jmp $A571   ; String too long
.endif
; -------- vasc --------- SCREEN CODE TO ASCII
.if .referenced(dovasc) .or .referenced(dosasc)
dovasc:
    lda #8                            ; Point to second conversion table
; -------- sasc --------- ASCII TO SCREEN CODE
    .byte $2C                         ; drop in BIT instruction to skip this entry point
dosasc:
    lda #0                            ; Point to first conversion table
    pha                               ; Remember the table
    jsr getbytepar                    ; get PETSCII or screen code
    rol                               ; Now bring three topmost bits to bottommost
    rol                               ; Four rols are required, because rol rotates through carry
    rol
    rol
    AND #$07                          ; Mask three bits
    CLC                               ; Clear carry
    sta $61
    pla                               ; give back the table pointer

    adc $61                           ; Add the position in the table
    tay                               ; Put it to Y
    txa                               ; Now get the screen/PETSCII
    ADC SASCTABLE,Y                   ; Add the bias from the right table
    jmp reta                          ; Return 8 bit value in A
.endif

; --------- sclose sprite(8 background), sprite-----------
.if .referenced(dosclose)
dosclose:                             ;
    ldx $D01E                         ; reset sprite sprite colision register for new coordinates
    ldx $D01F                         ; reset sprite bkgnd colision register for new coordinates
    ldx #4                            ; Four time pass raster line
w1: cpx $d012                         ; we will check 4, 259, 2, 257 or 260 , 3, 258, 1
    bne w1                            ; Anyway this ensures 2 frames, so colision is now registered
    dex                               ; Dec counter
    bne w1                            ; And loop again
    ldx #9                            ; First sprite is 0-8 where 8 is background
    jsr getbytechk                    ; Get sprite number
    cpx #8                            ; If background, 
    beq backspr                       ; go to special handling for background
    lda SPRBITTAB,X                   ; Convert number to bit at specific position
    pha                               ; Remember it
    ldx #8                            ; Second sprite is 0-7
    jsr commagetbytechk               ; Get the number of the second sprite
    pla                               ; Restore bit of the first sprite
    ora SPRBITTAB,X                   ; Combine them
    sta $5c                           ; Remember
    and $D01E                         ; If these two bits are set
    cmp $5c                           ; It should be unchanged
fincld:                               ;
    BEQ cssyes                        ; branch if both colide
    LDA #$00                          ; else set result false
    .byte $2C                         ; Skip trick with BIT instruction
cssyes:
    LDA #$FF                          ; else set result true
    JMP $BC3C                         ; save A as integer byte and return
backspr:                              ; Collision with background
    ldx #8                            ; Sprite 0-7
    jsr commagetbytechk               ; Get the number of the second sprite
    lda $D01F                         ; Get Sprite/background register
    and SPRBITTAB,X                   ; AND operation
    eor SPRBITTAB,X                   ; Zero flag is 1 if they colide, like for two sprites
    jmp fincld                        ; Jump to return routine
.endif


; --------- tint ----------- 77 bytes
ATTRLOWNIB=$FB                        ; 
ATTRHINIB=$FC                         ; 

.if .referenced(dotint)
 dotint:                              ; Change the logical color
    ldx #12                           ; First parameter is logical color 0-3 or special color
    jsr getbytechk                    ; Get it
    cmp #4                            ; Check if palette or special color
    bcs speccolor                     ; Colors 4-11 are related to dedicated registers
    pha                               ; Remember logical color on stack
    ldx #16                           ; Color code 0-16
    jsr commagetbytechk               ; Get it
    asl                               ; Shift four times into upper nibble
    asl                               ; 
    asl                               ; 
    asl                               ; 
    stx ATTRLOWNIB                    ; Modes 4 and 5 need the attribute change, prepare low nibble version
    sta ATTRHINIB                     ; and high nibble
    ldy videomode                     ; Get video mode in y
    cpy #4                            ; check if 4 or less
    bcc colortext                     ; if less than 4, textual
    beq colormode4                    ; if exactly 4, one bit per pixel mode
colormode5:                           ; 
    pla                               ; Restore logical color from the stack
    beq tpal0                         ; color 0 in multicolor is same as in text modes
    cmp #2                            ; testing with 2 is easy to recognizs cases 1,2,and 3
    beq m4back                        ; color 2 in multicolor mode is same as paper in hires
    bcc m4fore                        ; color 1 in multicolor mode is same as ink in hires
    stx thirdcolor                    ; color 3 in multicolor mode is in separate variable
    rts                               ; 
colormode4:                           ; 
    pla                               ; Restore logical color from the stack
    beq m4back                        ; If 0, set background
m4fore:                               ; Foreground color, color 1 in hires and multicolor
    lda attrib                        ; get current attribute byte
    and #$0F                          ; clear upper nibble
    ora ATTRHINIB                     ; stuff the physical color in it
    sta attrib                        ; save the attribute byte
    rts                               ; 
m4back:                               ; 
    lda attrib                        ; get current attribute byte
    and #$F0                          ; clear the lower nibble
    ora ATTRLOWNIB                    ; stuff the physical color in it
    sta attrib                        ; save the attribute byte
    rts                               ; 
colortext:                            ; 
    pla                               ; Restore logical color from the stack
    beq tpal0                         ; if 0, go to palette 0 (background)
    stx $0286                         ; Store text color
    rts                               ; 
tpal0:                                ; 
    stx $D021                         ; Background color
    rts                               ; 
speccolor:
                                      ; Color 4 at $D020  Border color (only bits #0-#3).
                                      ; Color 5 at $D021  Background color (only bits #0-#3).
                                      ; Color 6 at $D022  Extra background color #1 (only bits #0-#3).
                                      ; Color 7 at $D023  Extra background color #2 (only bits #0-#3).
                                      ; Color 8 at $D024  Extra background color #3 (only bits #0-#3).
                                      ; Color 9 at $D025  Sprite extra color #1 (only bits #0-#3).
                                      ; Color 10 at $D026  Sprite extra color #2 (only bits #0-#3).
                                      ; Color 11 at $D027  Sprite 0 color (only bits #0-#3).
    sta $02                           ; Remember logical color 
    ldx #16                           ; Get physical color
    jsr commagetbytechk               ; value
    ldx $02                           ; Restore the logical color
    sta $d01c,x                       ; set special color registers (+5 to +11)
    rts
.endif
    
; --------- trun -------
.if .referenced(dotrun) .or .referenced(dotwait)
dotrun:
    ldx #4                            ; timers 0-3
    jsr getbytechk                    ; get the timer
    sta $02                           ; remember it
    jsr commagetfloat                 ; seconds
setxtimer:
    ldy #>secondtojiffy               ; Point ay to the constant
    lda #<secondtojiffy               ; 60 jiffy/s unit
    jsr $BA28                         ; multiply
    jsr $B7F7                         ; convert to int
    ldx $02                           ; Restore timer number
    sei                               ; Disable interrupt to avoid race condition
    CLC                               ; Add the current Time of day+delay first C=0
    lda $14                           ; Low jiffy byte
    adc $a2                           ; + low TOD
    sta timerslo,x                    ; set low byte of timer
    lda $15                           ; High jiffy byte
    adc $a1                           ; + middle tod
    sta timersmid,x                   ; set middle timer
    lda #0                            ; jiffy is only 16 bit, so the last byte is 0
    adc $a0                           ; high jiffy byte
    sta timershi,x                    ; set high byte
    cli                               ; Enable interrupt
    rts                               ; return to twait or BASIC interpreter

;--------- twait --------------
dotwait:                              ; Wait for timer
    ldx #0                            ; Use timer 0
    stx $02                           ; Remember it in zero page
    jsr getfloat                      ; Get value in float
    jsr setxtimer                     ; Convert TOD+delay to timer value
twaitlp:                              ; Now in the loop
    jsr timexpr                       ; Check if timer expired
    beq twaitlp                       ; If yes, reloop
    rts  
.endif
;----------- TGOSUB ---------------
.if .referenced(dotgosub) .or .referenced(dotreturn)
dotgosub:
    jsr $B3A6                        ; Check for prg mode
    jsr getintpar                    ; Get GOSUB location
    sty tgotolow                     ; Store target TGOSUB
    sta tgotohi
    ldx #7                           ; Third IRQ slot
    lda #<tgosubirq                  ; Set up interrupt routine
    ldy #>tgosubirq
    jmp instirq
tgosubirq:

    ldx #1
    clc                               ; Equal means expired too
    jsr timecmp                       ; Compare timer 1 with the clock
    bcs endtgosubirq                  ; Carry=0 if expired

    ldx #7
    jsr uninstirq                     ; Deactivate IRQ
    ldx #<altigone                    ; Get new BASIC exec routine
    ldy #>altigone                    ;
    stx IGONE                         ; Address of BASIC instruction executor routine.
    sty IGONE+1                       ;

endtgosubirq:
    rts                               ; return
altigone:                            ; Store 7A, 7B and program line
    lda $7A
    sta store7a
    lda $7B
    sta store7b
    lda $39
    sta store39
    lda $3A
    sta store3a

                                     ; Set up standard IGONE
    ldx #<ExecuteCommand              ; Get new BASIC exec routine
    ldy #>ExecuteCommand              ;
    stx IGONE                         ; Execution address of BASIC instruction executor routine.
    sty IGONE+1                       ;
    lda tgotolow
    sta $14                          ; get TARGET TGOSUB to $14
    lda tgotohi                      ; get TARGET TGOSUB to $14
    sta $15
  jsr $0073
    jsr $A8A3                        ; Perform GOTO A8A3
    jmp $A7AE                        ; To interpreter loop
                  

store7a:    .byte 0
store7b:    .byte 0
store39:    .byte 0
store3a:    .byte 0
tgotolow:   .byte 0
tgotohi:    .byte 0

;------------TRETURN ---------------

dotreturn:                           
    lda store7b                      ; If stored 7B=0 RETURN WITHOUT gosub
    bne restore7a
    jmp $A8E0
restore7a:
    pla
    pla
    lda store7a                     ; restore program line and 7A
    sta $7A
    lda store7b
    sta $7B
    lda store39
    sta $39
    lda store3a
    sta $3A
    lda #0                          ; Put 0 to place of stored 7B
    sta store7b
    jmp $A7E1                       ; Execution loop


.endif


;--------- texp --------------
.if .referenced(dotexp)
dotexp:                               ; Timer expired?
    ldx #4                            ; Timers 0-3
    jsr getbytechk                    ; Get timer number
    jsr timexpr                       ; It is in subroutine, because used in twair
    JMP $BC3C                         ; save A as integer byte and return
.endif
.if .referenced(timexpr)
timexpr:                              ; Check if timer expired, A and Zero flag indicates, x timer number
    sei                               ; Disable interrupt to avoid race condition
    sec                               ; Carry to 1 for sbc
    jsr timecmp
    cli                               ; Enable interrupt
    lda #$FF                          ; Carry=0 if expired
    adc #00                           ; So if not expired, A=0, if expired A=-1
    rts                               ; Return A or Zero flag indicates expirin
.endif
.if .referenced(timecmp)
timecmp:                              ; Compares timer x with the clock, carry=0 if expired. Carry is input too
    lda timerslo,x                    ; Compares timers with a0-a2 a0-a2 is in BIG endian!!!
    sbc $a2                           ; Lowest time of day byte (60 times per second updated)
    lda timersmid,x                   ; Middle byte of timer
    sbc $a1                           ; Middle byte of TOD
    lda timershi,x                    ; High byte of timer
    sbc $a0                           ; High byte of TOD
    rts
.endif
; ---------- TCLR -------------------
.if .referenced(dotclr)
dotclr:
    jsr getintpar                     ; Get top address
    cmp $2E                           ; Low POINT , can not below start ofvariables
    bcc OutOfMemorytclr
    cmp #$A0                          ; high POINT, can not above BASIC ROM
    bcc tclrok
    bne OutOfMemorytclr
    cpy #0                            ; but exactly $A000 is the default value
    bne OutOfMemorytclr
tclrok:
    sty $37                           ; Set end memory low byte
    sta $38                           ; Set end memory high byte
    jmp $A660                         ; perform CLR
OutOfMemorytclr:
   jmp $A435

.endif

; --------- UCMDx -------------------

.if .referenced(doucmd) .or .referenced(doanew)
doucmd:
   lda third                          ; Get third letter
   pha                                ; remember it on stack
   jsr checkthird                     ; Check it to advance interpreting
   pla                                ; Restore third letter
userjump:
   jmp $AB47                          ; Default routine just prints third letter



; --------- ANEW basicstart,UCMDparser -------------------
doanew:
   jsr getintpar                      ; Address of first byte available to BASIC program
   cpy #0
   bne OutOfMemory                    ; Only addresses divisible by 256 are allowed
   cmp $2c                            ; Low POINT , can not be shrunk
   bcc OutOfMemory
   cmp #$9F                           ; high POINT
   bcs OutOfMemory
   sta at44+1                         ; Change recover value
   sta 44
   lda #0                             ; First BASIC byte must be 0
   sta ($14),y
   jsr commagetint                    ; Address of UCMD routine
   sty userjump+1                     ; Patch jmp
   sta userjump+2                     ; patch jmp
   jmp $A644                          ; preform NEW
OutOfMemory:
   jmp $A435
.endif

;------UNEW ---------------------------
.if .referenced(dounew)
dounew:
    lda #1
    tay
    sta ($2b),y
    jsr $a533                         ; rechain lines             
    txa
    adc #02
    sta $2d                           ; set start of basic variables
    lda $23
    jsr $a655                         ; sys: CLR
    jmp $a474                         ; sys: Ready.
.endif
; --------- vpos -----------
.if .referenced(dovpos)
dovpos:
    jsr $b08b                         ; Find variable
    ldy $47                           ; VARNAM low of current variable if integer; to descriptor if string
    lda $48                           ; VARNAM hi of current variable if integer; to descriptor if string
    jmp retay                         ;
.endif
; --------- vm -----------   
MASKTABLEN=14
.if .referenced(dovm) .or .referenced(dorint)
dovm:                               ; Change video mode
    ldx #6                            ; modes 0 to 5
    jsr getbytechk                    ; get the mode
    stx videomode                     ; store it to common variable
.if .referenced(dorint)
    lda #0                            ; VM always selects the first font
    sta rintfont
.endif
setvideo:                             ; Entry point for RINT 0, mode is in X
    lda #$3F                          ; Prepare directions for DD00, bits 0-4 bidirectional, 5-7 read only
    sta $dd02                         ; It is necessary to select VIC bank
    lda tabdd00,x                     ; Get the port dd00 byte for the selected mode
    sta $dd00                         ; This changes VIC bank
    lda tabd011,x                     ; Get the port d011 byte for the selected mode (screen control reg 1)
    sta $d011                         ; This selects text/bitmap mode and extended background
    lda tabd016,x                     ; Get the port d016 byte for the selected mode (screen control reg 2)
    sta $d016                         ; This changes multicolor
    lda tabd018,x                     ; Get the port d018 byte for the selected mode (memory setup register=
.if .referenced(dorint)
    ora rintfont
.endif
    sta $d018                         ; This changes  address of the video memory
    lda tab288,x                      ; Get address of text video memory, high byte
    sta $288                          ; This will inform KERNAL for print command and editor
    lda $D2                           ; Current cursor line should be moved
    and #$03                          ; to the new screen too
    ora $288
    sta $D2
    cpx #5                            ; Check if bitmap multicolor mode
    bne notmode5                      ; If no, x will be 0
    ldx #(2*MASKTABLEN)               ; if yes, it will point to masks table for mode 5
    .byte $2c                         ; bit instruction to skip next two bytes
notmode5:  ;
    ldx #MASKTABLEN                   ; X points to table for mode 4
    ldy #MASKTABLEN                   ; X points to actually used masks table
copygraphmasks:
    lda m4lowestx1-1,x                ; Get byte from selected mask
    sta lowestx1-1,y                  ; store to actual mask
    dex                               ; advance selected 
    dey
    bne copygraphmasks
    rts
.endif
; --------- wval -----------

.if .referenced(dowval) .or .defined(withinitvol)
dowval:                               ;
    ldx #16                           ; Volume is 0-15
    jsr getbytechk                    ; get it
initvol:                              ;
    sta $D418                         ; Put to volume register
    asl                               ; Four times shift
    asl                               ; because sustain value is in top nibble
    asl                               ;
    asl                               ; 
    sta $D406                         ; Sustain/release, channel 1
    sta $D40D                         ; Sustain/release, channel 2
    sta $D414                         ; Sustain/release, channel 3
    rts                               ;
.endif
; --------- wclr -----------
.if .referenced(dowclr)
dowclr:                               ;
    lda #$10                          ; Set default wave to triangular
    sta gate1                         ; It will not direcly change SID registers
    sta gate2                         ; but after WFREQ command
    sta gate3                         ;
    lda #$0                           ; Clear all SID chip registers
    ldx #24                           ; There are 24 registers
mclr:                                 ;
    sta $D400,x                       ; put zero to each
    dex                               ; Decrement counter
    bpl mclr                          ; Return to loop
    rts                               ;
.endif
; --------- wfreq -----------
SNDBASE=$FB                           ; 
SOUNDCHN=$FD                          ; 

.if .referenced(dowfre)
dowfre:                               ;
    lda #'q'                          ; Third letter
    jsr checkthird
    jsr getchannel                    ; Select channel 0-3
    jsr commagetfloat                 ; freq
    ldy #>hertztosid                  ; Point ay to the constant
    lda #<hertztosid                  ; 17,0278 Hz/SID unit
    jsr $BA28                         ; multiply
    jsr $B7F7                         ; convert to int
sidfreq:                              ;
    ldy #1                            ; High byte of frequency is in A, so set Y to 1
    sta (SNDBASE),y                   ; this puts high byte
    dey                               ; now change y to 0
    lda $14                           ; get low byte of SID frequency
    sta (SNDBASE),y                   ; put it
    ldx SOUNDCHN                      ; read the channel
    lda gate1,X                       ; take gate byte for the concerning channel
    ora #$01                          ; Enable output
    ldy #$04                          ; relative register four for the concerning is 4
    sta (SNDBASE),y                   ; now put it
    rts
.endif
; --------- wform -----------
ATTDEC   = $FE
.if .referenced(dowfor)
 dowfor:                              ;
    lda #'m'                          ; Third letter 
    jsr checkthird
    jsr getchannel                    ; Get channel number
    jsr twonibbles                    ; get attack and decay lengths
    ldy #$05                          ; Put them into SID register  channel+5
    sta (SNDBASE),y                   ;
    jsr twonibbles                    ; get sustain level and release length
    ldy #$06                          ; Put them into SID register  channel+6
    sta (SNDBASE),y                   ;
    jsr commagetint                   ; Get rectangular pulse value
    ldy #$03                          ; Register SID channel+3 for high byte
    sta (SNDBASE),y                   ;
    dey                               ; Y=2
    lda $14                           ; get low byte of pulse width
    sta (SNDBASE),y                   ; Register SID channel+3 for high byte
    ldx #5                            ; Get waveform 0-4
    jsr commagetbytechk               ; waveform 0=triangle, 1=saw, 2=pulse, 3=noise, 4= ring
    lda WAVES,X                       ; Get waveform value
    ldx SOUNDCHN                      ; Get channel
    sta gate1,X                       ; Store in RAM gate value, it will be sent to device in WFREQ
    rts                               ;
twonibbles:
    ldx #16                           ; Value 0-15
    jsr commagetbytechk               ; attack or sustain
    asl                               ; shift four times
    asl                               ;
    asl                               ;
    asl                               ;
    sta ATTDEC                        ; Store higher nibble
    ldx #16                           ; Get the lower nibble (0-15)
    jsr commagetbytechk               ; decay or release
    ora ATTDEC                        ; Stuff it by OR (lower bits are zeroes)
    rts
.endif
; --------- wstop -----------
.if .referenced(dowstop)
dowstop:                              ; Stop playing
    jsr getchannel                    ; Get channel number to X and SOUNDCHN and init SNDBASE
    lda gate1,X                       ; Read gate value set by WFORM
    and #$FE                          ; Set bit 0 to 0
    ldy #$04                          ; and select Register SID channel+4
    sta (SNDBASE),y                   ; this will initiate release phase of the sound
    rts
.endif

;-----winput---------
.if .referenced(dowinput) .or .referenced(domto)
getwindow:                             ; Window x1,y1,x2,y2: address to $FB, width to $3, height to $4
    jsr textcoords                     ; First parameter in Y, second in X
    sty $3
    stx $4
    LDA $ECF0,X                        ; get the start of line low byte from the ROM table
    STA $FB                            ; set the current screen line pointer low byte
    LDA $D9,X                          ; get the start of line high byte from the RAM table
    AND #$03                           ; mask 0000 00xx, line memory page
    ORA $0288                          ; OR with the screen memory page
    STA $FC                            ; save the current screen line pointer high byte
    tya                                ; Now we need to add column coordinate to the address
    clc                                ; Prepare carry to add low byte
    adc $fb                            ; Add low byte of address
    sta $fb                            ; Store it
    bcc addrready                      ; If not carry skip incrementing of high byte
    inc $fC                            ; Increment high byte
addrready:
    jsr $AEFD                          ; Comma
    jsr textcoords                     ; Get Right bottom corner third parameter in Y, fourth in X
    tya                                ; However, height and width are more useful
    sec                                ; prepare to subtract columns
    sbc $3                             ; Subtract them
    bmi badwin                         ; If less than zero, error 
    sta $3                             ; Store difference
    inc $3                             ; Increment to get width (can not iny before tya, due to bmi check)
    txa                                ; Get bottom corner row
    sec                                ; Prepare to subtract rows
    sbc $4                             ; subtract rows
    bmi badwin                         ; If less than zero error
    sta $4                             ; Store difference
    inc $4                             ; Increment to get height
    rts
badwin:
    jmp $b248                         ; Illegal quantity error
.endif
.if .referenced(dowinput)
dowinput:
    jsr getwindow
    ldx #8                             ; Action bits: #0 0 grab,  1 = restore , #1 0 text 1 color, #2 0 address 1 fixed value
    jsr commagetbytechk                ; Get fifth parameter
    ror
    ror                                ; TOpmost bit: grab/restore Carry text/color
    sta $2                             ; bit #7 1 grab 0 restore
    bcc getmemadd                      ; If carry = 0, skip change color
colorscr:
    lda $FC                            ; Get upper address byte
    and #$03                           ; replace its 5 bits
    ora #$D8                           ; to point color RAM
    sta $FC                            ; Store adjusted addr
getmemadd:
    jsr commagetint                    ; memory address in $14,$15
    sei                                ; Disable interrupt
    lda     $01                        ; Byte $1 is 6510 memory control register
    pha                                ; Remember the configuration
    lda     #$35                       ; RAM under Kernal and BASIC, I/O and Color RAM in data space
    sta     $01                        ; Change the memory configuration

    ldx #0                             ; X will be 0 all the time of copying
outerloop:                             ; Copy loop
    ldy #0                             ; Reset column pointer
innerloop:                             ; Loop for copy single row
    lda #1
    bit $2                             ; Check topmost and bottommost bits of mode
    bne fillwin
    bmi rest                           ; If = 1, go to restore
grab:
    lda ($FB),y                        ; Get character from screen or color RAM
    sta ($14,x)                        ; Store it to buffer
    jmp nextchar                       ; Switch to next char
fillwin:
    lda $14
    sta ($FB),y                        ; Store it to screen or color RAM
    jmp stored
rest:
    lda ($14,x)                        ; Get character byte from buffer
    sta ($FB),y                        ; Store it to screen or color RAM
nextchar:
    inc $14                            ; Increment low byte of the address
    bne stored                         ; Skip high if not wrap
    inc $15                            ; High byte of the address
stored:
    iny                                ; Increment character pointer
    cpy $3                             ; width reached
    bne innerloop                      ; if no, go to next character
    clc                                ; Next row, clear carry
    lda $fb                            ; We need to update video/color RAM address
    adc #40                            ; Increment by 40
    sta $fb                            ; Store low byte of the address
    bcc rowdec                         ; skip next instruction if not carry
    inc $fc                            ; update high byte of the video address
rowdec:
    dec $4                             ; Decrement height
    bne outerloop                      ; If not zero, start next row
    pla                                ; restore memory configuration
    sta $01                            ; Put it to special 6510 register
    cli                                ; turn on interrupt
    rts                                ; End of routine
.endif

;----xor--------------
.if .referenced(doxor)
doxor:
    jsr getintpar                     ; Get first 16 bit number
    pha                               ; Store high byte to stack
    tya                               ; Transfer and store
    pha                               ; low byte to stack
    jsr commagetint                   ; Get second 16 bit number
    pla                               ; restore low byte from the stack
    eor $14                           ; do XOR with second low byte
    tay                               ; put it to y (low byte)
    pla                               ; restore high byte from the stack
    eor $15                           ; do XOR with second high byte
    jmp retay                         ; Exit the function
.endif
;---xpos-------------------
.if .referenced(doxpos)
doxpos:                               ;
    ldx #8                            ; sprite number 0-7
    jsr getbytechk                    ; get it
    tay                               ; Sprite number to y
    asl                               ; multiply by 2, registers at D000 are in form x,y,x,y ....
    tax                               ; Sprite num x 2 to yx
    lda $D010                         ; Get topmost bit of X position
    and SPRBITTAB,y                   ; Convert it from bit table
    beq low8xbits                     ; If zero, skip
    lda #1                            ; It is one
low8xbits:
    ldy $D000,X                       ; Get the low 8 bits to y
    JMP retay                         ; return AY
.endif
;---ypos-------------------
.if .referenced(doypos)
doypos:                               ;
    ldx #8                            ; sprite number 0-7
    jsr getbytechk                    ; get it
    asl                               ; multiply by 2, registers at D000 are in form x,y,x,y ....
    tax                               ; Sprite num x 2 to yx
    lda $D001,X                       ; Get y coordinate to A
    JMP reta                          ; return A
.endif
; --------- zlet -----------
.if .referenced(dozlet)
dozlet:                                 ;
    jsr getintpar                     ; Get aray element
    jsr eladdr                        ; Multiply it by 5 and add $A00 to get address
    stx $FD                           ; Store the address into zero page
    sty $FE                           ; High byte of the address
    jsr commagetfloat                 ; Get the value in float format
    ldx $FD                           ; Address of the element
    ldy $FE                           ; ROM routine packs the sign into mantissa
    jmp $BBD4                         ; Store FAC1 to address YX, write goes to RAM under ROM
.endif

; --------- zval -----------
.if .referenced(dozval)
 dozval:                              ; Value of hidden array element
    jsr getintpar                     ; Get index
    jsr eladdr                        ; Convert it to address
    stx $14                           ; Store address to zero page, this address is allowed in funcitons
    sty $15                           ; High byte
    sei                               ; Disable interrupt
    lda $01                           ; 6510 register 1 defines selected memory.
    pha                               ; Remember previous memory configuration
    and #$F8                          ; Put all RAMS in address space
    sta $01                           ; Write to 6510 register 1 to redefine memory
    ldy #4                            ; Loop will store from relative addresses 4 to 0
copyvalfr:                            ; Value scoping loop
    lda ($14),Y                       ; Read the byte from array
    sta $57,Y                         ; Store it to temporary FP register
    dey                               ; Decrement counter
    bpl copyvalfr                     ; Repeat if -1
    pla                               ; Restore memory configuration
    sta $01                           ; Restore 6510 memory register
    cli                               ; Enable interrupt
    lda #$57                          ; Unpack the value and its sign
    ldy #$00
    jmp $BBA2                         ; from address AY to FAC1
.endif
;-----------------------------------------------------

.if .referenced(setpixel) 
                                      ;  Setpixel inputs: X1, Y1 : coords, register Y color
setpixel:                             ; This entry checks coordinates
    lda Y1                            ; If Y is 
    cmp #200                          ; 200 or greater
    bcs outscr                        ; it is out of screen
testx:                                ; 
    lda X1+1                          ; Check X range
    cmp #1                            ; higher bit
    bcc dolbmask                      ; X<256 is OK
    bne outscr                        ; X>=512 is out of screen
    lda X1                            ; for 256<=X<320 check is lower byte
    cmp #64                           ; is below 64
    bcc dolbmask                      ; it is OK
outscr:                               ; Out of screen, carry=1
    rts
.endif
.if .referenced(setpixel) .or .referenced(setpixel1) .or .referenced(CALC) .or .referenced(updattrib) .or .referenced(updthird)

setpixel1:                            ; Entry point for unchecked coordinates
dolbmask:                             ; 
    lda BMASKS,y                      ; Get bitmask table for current video mode
    sta BITMASK                       ; Logical color results in a suitable BITMASK
    jsr CALC                          ; Calculate coordinates
pokevideo:                            ; We have (POINT), Y and X
    sei                               ; Disable interrupt
    lda     $01                       ; Byte $1 is 6510 memory control register
    pha                               ; Remember the configuration
    lda     #$34                      ; RAM visible in all three areas, datasette motor and buttons off
    sta     $01                       ; Change the memory configuration
    lda     (POINT),Y                 ; Read the pixel byte
    eor     BITMASK                   ; XOR with bitmask, eventually will invert for resetting
usebittab:                            ; This label is for self modify
    and     BITTAB,X                  ; Init the pixel, one or two bits
contplot:                             ; 
    eor     (POINT),Y                 ; XOR with current byte
    sta     (POINT),Y                 ; Store the finale result
    pla                               ; restore memory configuration
    sta     $01                       ; Put it to special 6510 register
    cli                               ; turn on interrupt
    lda attrib                        ; Read attribute
updattrib:                            ; 
    sta $FFFF                         ; This address is modified in jsr CALC and stores attribute
    lda videomode                     ; In video mode 5 we need to update color RAM
    cmp #5                            ; But if it is not mode 5
    bne PlotEnd                       ; then skip the following part
    lda thirdcolor                    ; Get a logical color 3
updthird:                             ; 
    sta $FFFF                         ; This address is modified in jsr CALC and stores third color
PlotEnd:                              ; 
    clc                               ; Regular plot, carry=0
    rts                               ; The pixel and attribute bytes are changed
.endif

.if .referenced(readbitmap)
readbitmap:                           ; Reads byte from the bitmap after CALC. Keeps X and Y
    sei                               ; Disable interrupt for Kernal ROM
    lda $01                           ; Get current memory configuration
    pha                               ; Remember it, because we will change
    lda #$34                          ; Put video memory RAM to be readeble
    sta $01                           ; Set up the memory configuration
    lda (POINT),y                     ; Get 8 or 4 pixels form video memory
    sta TEMP
    pla                               ; return memory configuration
    sta $01                           ; Restore kernal ROM
    cli                               ; Re-enable interrupt
    lda TEMP
    rts
.endif

.if .referenced(CALC)
CALC:                                 ; 
    lda     Y1                        ; Get Y coordinate
    and     #7                        ; Put lowest 3 bits in 
    tay                               ; y= lowest 3 bits
    lda     #00                       ; Set low byte of POINT  to zero
    sta     POINT                     ; 
    lda Y1                            ; Again get Y
    lsr                               ; Divide it by 8
    lsr
    lsr
    sta TEMP                          ; Y/8 is also in TEMP
    lsr                               ; Assuming that Y/8 is in higher byte of point, 
    ror     POINT                     ; Now divide POINT by 4
    lsr                               ; This will result in POINT=(Y/8)*64
    ror     POINT                     ; Carry will be 0
    adc     TEMP                      ; Now this performs (Y/8)*64+(Y/8)*256=(Y/8)*320
    sta     POINT+1                   ; Now POINT contains relative address of 320x8 pixel stripe
    lda     X1                        ; Get X coordinate
    ora     lowestx1                  ; For MODE 3 change its lowest bit
    tax                               ; Store to X
    and     #$F8                      ; Ignore lowest 3 bits
    clc                               ; clear carry
    adc     POINT                     ; Add (X AND #$F8) to POINT
    sta     POINT                     ; Low POINT byte
    lda     X1+1                      ; Get highest bit of X
    adc     POINT+1                   ; And Add it to POINT
    clc                               ; We need now to add bitmab base
    sta     TEMP                      ; Keep high byte of address without bitmap base
    adc     #>VBASE                   ; + Bitmap base
    sta     POINT+1                   ; Now POINT points to 8x8 pixel block 
    txa                               ; Reduce X register which keeps
    and     #7                        ; x coordinato to just three bits, relative pixel pos
    tax                               ; and store
    LDA POINT                         ; 
    lsr TEMP                          ; Now divide POINT relative address by 2
    ror                               ; to get attribute address
    lsr TEMP                          ; By 4
    ror                               ;
    lsr TEMP                          ; By 8
    ror                               ;
    sta updattrib+1                   ; Store final low byte to set attribute
    sta updthird+1                    ; Store final low byte to set third color
    LDA TEMP                          ; Load result high byte, Carry should be 0 here (POINT is divisible by 8)
    ADC #$CC                          ; Add $CC00 high byte
    STA updattrib+2                   ; Store final high byte Carry is 0
    ADC #$0C                          ; Add $0C00 high byte to get D800 (color RAM)
    STA updthird+2                    ; Store final high byte to set third color
    RTS                               ; Return
.endif


.if .referenced(eladdr)
eladdr:                               ; Element address of the hidden array
    cpy #<1638                        ; 1638 elements x 5 bytes = 8190
    sbc #>1638
    bcs outofarray                    ; exec error if greater
    lda $15                           ; Restore high byte
    asl $14                           ; Multiply by 2
    rol $15                           ;
    asl $14                           ; Multiply by 4
    rol $15                           ;
    pha                               ; AY still keeps the value, save high byte to stack
    tya                               ; Get low byte
    clc                               ; 
    adc $14                           ; Add low byte of Nx4
    tax                               ; store it to X
    pla                               ; Get high byte
    adc $15                           ; Add high byte of Nx4
    clc                               ; Now we have Nx5
    adc #$A0                          ; $A000+Nx5
    tay                               ; high byte to Y
    rts                               ; now we have the element address
outofarray:
    jmp $B245                         ; error $12, bad subscript error
.endif

.if .referenced(initfont)
initfont:                             ; 
    sei                               ; Disable interrupt. We need to switch off u/i MAP
    lda $01                           ; 6510 register 1 defines selected memory.
    pha                               ; Remember previous memory configuration
    and #$FB                          ; Put character ROM in address space
    sta $01                           ; Write to 6510 register 1 to redefine memory
    sec                               ; Carry=1 for self copy
    ldy #$D0                          ; Page $D0 (font)
    ldx #16                           ; 16 pages=4 kilobytes
    jsr fillorselfcopy                ; Copies ROM to RAM at the same address
    pla                               ; restore memory configuration
    sta $01                           ; Write to 6510 register 1 to redefine memory
    cli                               ; Enable interrupt
    rts                               ; 
.endif
.if .referenced(SetCharPoint)
SetCharPoint:                         ; Finds address of char definition: x contains screen code
    lda $D018                         ; Bits #1-#3: In text mode, pointer to character memory
    and #$02                          ; odd blocks of 2048 bytes
    clc                               ; Flag will be tested later 
    php                               ; Push it on stack
    stx CHARPOINT                     ; Lets multiply screen code by 8
    lda #0                            ; A will hold the upper byte
    asl CHARPOINT                     ; x 2
    rol
    asl CHARPOINT                     ; x 4
    rol
    asl CHARPOINT                     ; x 8
    rol
    plp                               ; return flags from stack
    beq addfontstart                  ; If bit 1 at $D017 was =0 font is an $D000
    adc #$08                          ; But if it was =1, font is at $D800
addfontstart:
    adc #$D0                          ; Font can be also at $D400 and $DC00 as inverse
    sta CHARPOINT+1                   ; store the high byte
    rts                               ; 
.endif

.if .referenced(fillblock) .or .referenced(fillorselfcopy)
fillblock:                            ; Fills memory block at page boundary 
                                      ; (page number in Y, with value in A, X pages)
    clc                               ; 
fillorselfcopy:                       ; If C=1, this entry copies memory to the same address (ROM to RAM)
    sty $15                           ; Store page number
    ldy #0                            ; Low byte of address is 0
    sty $14                           ; So $14 points to memory block
loopfill:                             ; 
    bcc nocopy                        ; Get A from entry if carry=0
    lda ($14),Y                       ; Otherwise take from the same address where destination is
nocopy:                               ;
    sta ($14),Y                       ; Store to destination address
    iny                               ; increment relative pointer in Y
    bne loopfill                      ; If it is not overflow goto loop
    inc $15                           ; Increment high byte
    dex                               ; Decrement page counter
    bne loopfill                      ; If not zero goto loop
    rts                               ; return from clear/selfcopy
.endif

.if .referenced(reta) .or .referenced(retay)
reta:                                 ; Common point for single byte return
    tay                               ; copy A to low byte
    lda #0                            ; set high byte to zero
retay:                                ; Exit from function, returns integer value
    ldx #0                            ; Set up data type to numeric
    stx $0d                           ; $0d keeps the data type
    sty $63                           ; FAC can keep integer but
    sta $62                           ; in big endian format
    ldx #$90                          ; X is exponent
    sec                               ; Carry is sign
    jmp $bc49                         ; Adjust remaining FAC bytes and do ABS
.endif


.if .referenced(commagetchar) .or .referenced(getchar)
commagetchar:                         ; 
    jsr $AEFD                         ; get comma
getchar:
    jsr getstringpar                  ; get string parameter
    ldy #0                            ; position 0
    lda ($22),y                       ; return first char
    rts
.endif
.if .referenced(commagetstring) .or .referenced(getstringpar)
commagetstring:                       ; 
    jsr $AEFD                         ; Get comma
getstringpar:                         ; A = length, X = pointer low byte, Y = pointer high byte
    jsr $ad9e                         ; read expression
    jmp $B6A3                         ; evaluate string
.endif

.if .referenced(getchannel) 
getchannel:                           ; Gets sound channel in X and sets up memory pointer
    lda #$D4                          ; All soud register ports are at D4xx
    sta SNDBASE+1                     ; store it
    jsr getbytepar                    ; get channel. Unlike other restricted parameters it is 1-3
onetothree:                           ; Restricts parameter returned to value 1-3 and decrements
    dex                               ; decrement the parameter
    cpx #3                            ; Check the value
    bcs toobig                        ; Error if >= 3
    stx SOUNDCHN                      ; Store the channel into SOUNDCHN 
    lda SOUNDTAB,X                    ; Get the low byte of SNDBASE
    sta SNDBASE                       ; store it
    rts
.endif
.if .referenced(getbytepar) .or .referenced(commagetbyte)
commagetbyte:                         ; Get next argument as 8 bit integer with preceeding comma
    jsr $AEFD                         ; comma
getbytepar:                           ; returns with X = A = value
    jsr $B79E                         ; Rom routine to get value between 0 and 255
    txa                               ; Also to A
    rts                               ;
.endif
.if .referenced(getfloat) .or .referenced(commagetfloat)
commagetfloat:                        ; Get next argument as float in FAC1 with preceeding comma
    JSR $AEFD                         ; comma
getfloat:                             ; 
    jmp $ad9e                         ; read expression
.endif

.if .referenced(getx1y1)
getx1y1:                              ; Common parsing argument routine for x,y pair
    jsr gethiresXchk                  ; Get X1 and check it
    sta X1+1                          ; Store it to zero page
    sty X1                            ; 
    ldx #200                          ; Limit Y to 200
    jsr commagetbytechk               ; Get Y1 and check it
    stx Y1                            ; Store to Y1
    rts                               ;
.endif

.if .referenced(commagethiresXchk) .or .referenced(gethiresXchk)
commagethiresXchk:                    ; Gets X coordinate with eventual comma before
    JSR $AEFD                         ; comma
gethiresXchk:                         ; Gets X coordinate
    jsr getintpar                     ; integer in AY
    cmp #1                            ; if higher byte comparable with 1
    bcc accx                          ; if less, coordinate is OK
    bne toobig                        ; if greater, coordinate is too big
    cpy #64                           ; if higher byte is just =1, lower byte needs to be less than 64 (256+64=320)
    bcs toobig                        ; jump to illegal quantity
accx:                                 ; 
    rts                               ; 
.endif

.if .referenced(getintpar) .or .referenced(commagetint)
commagetint:                          ; Get next argument as 16 bit integer with preceeding comma
    JSR $AEFD                         ; comma
getintpar:                            ; returns with Y = low byte, A = high byte
    jsr $ad9e                         ; read expression
    jmp $B7F7                         ; convert FAC_1 to integer in temporary integer
.endif

.if .referenced(textcoords)
textcoords:                           ; Gets x and y text coordinates
    ldx #40                           ; x=0 to 39
    jsr getbytechk                    ; get it
    pha                               ; remember x coordinate
    ldx #25                           ; y=0 to 24
    jsr commagetbytechk               ; get it
    pla                               ; Restore x to a
    tay                               ; then to y register
    rts                               ; return
.endif



.if .referenced(getbytechk) .or .referenced(commagetbytechk)
commagetbytechk:                      ; Get a parameter between 0 and X with comma before
    jsr $AEFD                         ; comma, X is preserved
getbytechk:                           ; Get a parameter between 0 and X
    txa                               ; Expression may call a function that also uses this
    pha                               ; routine, so keep the limit on stack
    jsr $B79E                         ; Rom routine to get value between 0 and 255
    pla                               ; Restore the limit
    sta testXval1+1                   ; Modify the CPX instruction
testXval1:                            ; 
    cpx #0                            ; Compare with a value stuffed into the second byte 
    bcs toobig                        ; If greater of equal it is error
    txa                               ; Also to A
    rts                               ; Correct. Exit
.endif
.if .referenced(toobig)
toobig:                               ; 
    jmp $b248                         ; Illegal quantity error
.endif

.if .referenced(videomode)
videomode:  .byte 0                   ; keeps the current video mode 0-5 
.endif
.if .referenced(attrib)
attrib:     .byte $70                 ; Current color attribute 8x8 square in modes 4 and 5
.endif
.if .referenced(thirdcolor)
thirdcolor: .byte $03                 ; Current logical color 3 used in mode 5
.endif
.if .referenced(SPRBITTAB)
SPRBITTAB:  .byte $01,$02,$04,$08     ; Binary mask used for setting nth bit
            .byte $10,$20,$40,$80
.endif
.if .referenced(SASCTABLE)
SASCTABLE:                            ; Table to convert ASCII code to screen code
    .byte $80,$00,$c0,$E0,$40,$C0,$80,$80
VASCTABLE:                            ; Table to convert screen code to ASCII code
    .byte $40,$00,$20,$40,$80,$80,$C0,$C0
.endif
.if .referenced(timershi) .or .referenced(timersmid) .or .referenced(timerslo)
timershi:   .byte 0,0,0,0             ; Four timers highest byte
timersmid:  .byte 0,0,0,0             ; Four timers medium byte
timerslo:   .byte 0,0,0,0             ; Four timers low byte
.endif
.if .referenced(secondtojiffy)
secondtojiffy:
            .byte 134,112,0,0,0       ; 60 JIFF/s
.endif

.if .referenced(errcode) .or .referenced(errllow)
errllow:    .byte 0                   ; Line number low for GO TO in TRAP instruction
errcode:    .byte 0                   ; Error code low
errlhi:     .byte 0                   ; Line number hi for GO TO in TRAP instruction
errcodehi:  .byte 0                   ; Error codehi (always 0)
.endif

                                      ; Tables for graphic modes
                                      ; Values for modes 0,1,2,3,4,5
.if .referenced(tabdd00)
tabdd00:                              ;Port A, serial bus access. lowest 2 bits VIC base
    .byte $C7,$C4,$C4,$C4,$C4,$C4     ; VIC base M0=$0000, M1-M5=$C000, serial bus high
.endif
.if .referenced(tabd011)
tabd011:                              ; Screen control register #1, bit 5 denotes bitmap
    .byte $1B,$1B,$1B,$5B,$3B,$3B     ; M0-M2 text, M3 text extra backg, M4-M5 bitmap, vscroll at 3, raster #8=0, 25 rows
.endif
.if .referenced(tabd016)
tabd016:                              ; Screen control register #2. bit 4 enables multicolor
    .byte $C8,$C8,$D8,$C8,$C8,$D8     ; M0-M1 2 color, M2 4 color ,M3-M4 2 color,M5 -4 color ; hscroll 0 , 40 columns
.endif
.if .referenced(tabd018)
tabd018:                              ; Memory setup register. bits 1-3 font or bitmap addr, bits 4-7 screen addr
    .byte $15,$35,$35,$35,$39,$39     ; M0: Scr $0400 font $1800, M1-M3 Scr $0C00 font $1800, M4-M5 Scr $0C00 Bmap $2000 
.endif
.if .referenced(tab288)
tab288:                               ; Inform kernal about text video memory
    .byte $04,$CC,$CC,$CC,$04,$04     ; M0 $0400, M1-M3 $CC00, M4-M5 $0400
.endif


.if .referenced(m4lowestx1) .or .referenced(m4fontmask)  .or .referenced(M4BITTAB) .or .referenced(M4BMASKS) 
m4lowestx1: .byte 0                   ; In mode 4 used to fix the lowest bit of the X coordinate
m4fontmask: .byte $FF                 ; Value AND-ed with character line when showing char in graphic modes
M4BITTAB:   .byte $80,$40,$20,$10
            .byte $08,$04,$02,$01     ; Binary mask used to select bit in mode 4 for setpixel
M4BMASKS:   .byte $00,$FF,$FF,$FF     ; Binary mask used for logical color set mode 4
.endif

.if .referenced(m4lowestx1) .or .referenced(m4fontmask)  .or .referenced(M4BITTAB) .or .referenced(M4BMASKS) 
m5lowestx1:  .byte 1                  ; In mode 5 used to fix the lowest bit of the X coordinate
m5fontmask:  .byte $55                ; Value AND-ed with character line when showing char in graphic modes
M5BITTAB:   .byte $C0,$C0,$30,$30     ; Binary mask used to select bit in mode 5 for setpixel
            .byte $0C,$0C,$03,$03
M5BMASKS:   .byte $00,$55,$AA,$FF     ; Binary mask used for logical color set mode 5 
.endif

.if .referenced(lowestx1) .or .referenced(fontmask)  .or .referenced(BITTAB) .or .referenced(BMASKS) 
lowestx1:   .byte 0                   ; In mode 5 used to fix the lowest bit of the X coordinate
fontmask:   .byte $FF                 ; Value AND-ed with character line when showing char in graphic modes
BITTAB:     .byte $80,$40,$20,$10     ; By default mode 4
            .byte $08,$04,$02,$01     ; Binary mask used to select bit in mode 4 for setpixel
BMASKS:     .byte $00,$FF,$FF,$FF     ; Binary mask used for logical color set mode 4
endmasktab:
.endif
.if .referenced(pintmask)
pintmask:   .byte 0                   ; Pixels to be painted by PINT, must be near BITTAB
.endif
.if .referenced(SOUNDTAB)
SOUNDTAB:   .byte 0,7,14              ; Register distances (simple multiply by 7)
.endif
.if .referenced(WAVES)
WAVES:      .byte $10,$20,$40,$80,$14 ; 0=triangle, 1=saw, 2=pulse, 3=noise, 4=ring modulated
.endif
.if .referenced(hertztosid)
hertztosid: 
            .byte 133,8,58,41,200     ; 17,0284 SID/Hz
.endif
.if .referenced(gate1)
gate1:      .byte 16                  ; Control register for channel 1
.endif
.if .referenced(gate2)
gate2:      .byte 16                  ; Control register for channel 2
.endif
.if .referenced(gate3)
gate3:      .byte 16                  ; Control register for channel 3
.endif
filler:                               ;
dist=((filler-basic)/$100+1)*$100-(filler-basic) ;
    .repeat dist                      ;
    .byte 0                           ;
    .endrep                           ;
hello: 
    .word $801+helloend-hello, 0                    ; pointer, line number
    .byte $97,"53280,0:",$97,"53281,0:",$97,"646,7:"
    .byte $99,34,147,"trikbasic 64k ram",34,$AA,$C4,"("
    .byte "40960",$AB,"(",$C2,"(43)",$AA,"256",$AC,$C2,"(44))"
    .byte ")",$AA,34 ," basic bytes free",34,':'    ; PRINT 
    .byte $A2                         ; NEW
helloend:
    .word 0                           ; basic line end
    .byte 0                           ;




