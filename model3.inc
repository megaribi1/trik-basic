begintable

firstletter 'a'
defcom 'a','t','S',doat,STATEMENTS    ; 1
defcom 'a',$BF,'F',doasin,FUNCTIONS
defcom 'a',$BE,'F',doacos,FUNCTIONS
defcom 'a',$B9,'F',doapos,FUNCTIONS
defcom 'a',$A2,'S',doanew,STATEMENTS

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

firstletter 'e'
defcom 'e',$9A,'S',doecont,STATEMENTS

firstletter 'f'
defcom 'f',$91,'S',dofont,STATEMENTS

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


firstletter 'm'
defcom 'm',$97,'S',dompoke,STATEMENTS
defcom 'm',$c4,'F',domstrs,FUNCTIONS

firstletter 'n'
defcom 'n',$8C,'S',donrestore,STATEMENTS

firstletter 'o'
defcom 'o',$C5,'S',dooval,STATEMENTS

firstletter 'p'
defcom 'p',$91,'S',dopon,STATEMENTS
defcom 'p',$A1,'F',dopget,FUNCTIONS

firstletter 'q'

firstletter 'r'
defcom 'r',$89,'S',dorgoto,STATEMENTS
defcom 'r',$A1,'F',dorget,FUNCTIONS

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

firstletter 'u'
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