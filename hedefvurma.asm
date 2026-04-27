.MODEL SMALL
.STACK 100h

.DATA
score       DW 0
start_sec   DB 0
time_rem    DB 30

t_x         DW 0
t_y         DW 0
t_type      DW 0
t_color     DB 0

t_dx        DW 2
t_dy        DW 2
t_speed     DW 20       ; gercek hiz = t_speed/10, baslangic=2.0

last_tick   DB 0

msg_score   DB 'SCORE: $'
msg_time    DB '   TIME: $'
msg_over    DB 13,10,'GAME OVER! SCORE: $'

.CODE

START:

MOV AX,@DATA
MOV DS,AX

MOV AX,0013h
INT 10h

MOV AX,0
INT 33h
MOV AX,1
INT 33h

MOV AH,2Ch
INT 21h
MOV start_sec,DH

CALL DRAW_UI

NEW_TARGET:

MOV AH,00
INT 1Ah
MOV AX,DX
XOR DX,DX
MOV BX,3
DIV BX
MOV t_type,DX

MOV AL,4
CMP t_type,1
JE green
CMP t_type,2
JE blue
JMP set_color

green:
MOV AL,2
JMP set_color

blue:
MOV AL,1

set_color:
MOV t_color,AL

MOV AH,00
INT 1Ah
MOV AX,DX
XOR DX,DX
MOV BX,280
DIV BX
ADD DX,10
MOV t_x,DX

MOV AH,2Ch
INT 21h
MOV AL,DL
XOR AH,AH
MOV BX,140
XOR DX,DX
DIV BX
ADD DX,30
MOV t_y,DX

; t_dx yonu rastgele, buyukluğu t_speed/10
MOV AH,00
INT 1Ah
AND DL,1
JZ dx_pos

MOV AX,t_speed
MOV BX,10
XOR DX,DX
DIV BX
NEG AX
MOV t_dx,AX
JMP dy_dir

dx_pos:
MOV AX,t_speed
MOV BX,10
XOR DX,DX
DIV BX
MOV t_dx,AX

dy_dir:
MOV AH,2Ch
INT 21h
AND DL,1
JZ dy_pos

MOV AX,t_speed
MOV BX,10
XOR DX,DX
DIV BX
NEG AX
MOV t_dy,AX
JMP draw_target

dy_pos:
MOV AX,t_speed
MOV BX,10
XOR DX,DX
DIV BX
MOV t_dy,AX

draw_target:
MOV AX,2
INT 33h
MOV AL,t_color
CALL DRAW_SQUARE
MOV AX,1
INT 33h

GAME_LOOP:

MOV AH,2Ch
INT 21h

CMP DL,last_tick
JE NO_MOVE

MOV last_tick,DL

MOV AX,2
INT 33h

MOV AL,0
CALL DRAW_SQUARE

; X hareketi
MOV AX,t_x
ADD AX,t_dx
CMP AX,0
JGE check_right
NEG t_dx
MOV AX,0
JMP set_x
check_right:
CMP AX,304
JLE set_x
NEG t_dx
MOV AX,304
set_x:
MOV t_x,AX

; Y hareketi
MOV AX,t_y
ADD AX,t_dy
CMP AX,20
JGE check_bottom
NEG t_dy
MOV AX,20
JMP set_y
check_bottom:
CMP AX,184
JLE set_y
NEG t_dy
MOV AX,184
set_y:
MOV t_y,AX

MOV AL,t_color
CALL DRAW_SQUARE

MOV AX,1
INT 33h

NO_MOVE:

MOV AH,2Ch
INT 21h

MOV AL,DH
SUB AL,start_sec
JGE TIME_OK
ADD AL,60

TIME_OK:

CMP AL,30
JL NO_GAMEOVER
JMP GAME_OVER
NO_GAMEOVER:

MOV BL,30
SUB BL,AL

MOV AH,02
MOV BH,0
MOV DX,0018h
INT 10h

XOR AX,AX
MOV AL,BL
CALL PRINT_NUM

MOV AX,3
INT 33h
SHR CX,1

CMP BX,1
JE check_col
JMP SKIP_HIT
check_col:

MOV AX,t_x
CMP CX,AX
JGE cx_right
JMP SKIP_HIT
cx_right:

ADD AX,15
CMP CX,AX
JLE cx_ok
JMP SKIP_HIT
cx_ok:

MOV AX,t_y
CMP DX,AX
JGE cy_bottom
JMP SKIP_HIT
cy_bottom:

ADD AX,15
CMP DX,AX
JLE cy_ok
JMP SKIP_HIT
cy_ok:

; --- HEDEFE BASILDI ---
MOV AX,2
INT 33h

MOV AL,0
CALL DRAW_SQUARE

MOV AX,1
INT 33h

; Skor +1
MOV AH,02
MOV BH,0
MOV DX,0007h
INT 10h

ADD score,1
MOV AX,score
CALL PRINT_NUM

; --- HIZ ARTIR %20 ---
MOV AX,t_speed
MOV BX,6
MUL BX
MOV BX,5
XOR DX,DX
DIV BX
CMP AX,120          ; max gercek hiz 12
JLE speed_ok
MOV AX,120
speed_ok:
MOV t_speed,AX

JMP NEW_TARGET

SKIP_HIT:
JMP GAME_LOOP

GAME_OVER:

MOV AX,0003h
INT 10h

MOV AH,09
LEA DX,msg_over
INT 21h

MOV AX,score
CALL PRINT_NUM

MOV AH,4Ch
INT 21h

DRAW_UI PROC

MOV AX,0A000h
MOV ES,AX
XOR DI,DI
XOR AX,AX
MOV CX,32000
REP STOSW

MOV AH,02
XOR DX,DX
XOR BH,BH
INT 10h

MOV AH,09
LEA DX,msg_score
INT 21h

MOV AH,02
MOV DX,000Dh
INT 10h

MOV AH,09
LEA DX,msg_time
INT 21h

RET
DRAW_UI ENDP

DRAW_SQUARE PROC

PUSH AX
PUSH BX
PUSH CX
PUSH DX
PUSH SI

MOV BL,AL
MOV AX,0A000h
MOV ES,AX

MOV SI,0

draw_row:
MOV AX,t_y
ADD AX,SI
MOV CX,320
MUL CX
ADD AX,t_x
MOV DI,AX

MOV CX,15
MOV AL,BL
REP STOSB

INC SI
CMP SI,15
JL draw_row

POP SI
POP DX
POP CX
POP BX
POP AX
RET

DRAW_SQUARE ENDP

PRINT_NUM PROC

PUSH AX
PUSH BX
PUSH CX
PUSH DX

MOV CX,0
MOV BX,10

pn_digit:

XOR DX,DX
DIV BX
PUSH DX
INC CX
OR AX,AX
JNZ pn_digit

pn_print:

POP DX
ADD DL,'0'
MOV AH,02
INT 21h
LOOP pn_print

MOV AH,02
MOV DL,' '
INT 21h

POP DX
POP CX
POP BX
POP AX

RET

PRINT_NUM ENDP

END START