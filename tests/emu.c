#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef unsigned char u8; typedef unsigned short u16;
typedef struct {u8 ram[65536],io[4096]; u8 A,X,Y,S,P; u16 PC; int pend,mask; long ic;} St;
St s; u8 bas[8192],ker[8192],chr[4096]; int cap=0,trapload=0; int sprbg=-1;
#define N 128
#define V 64
#define I 4
#define Z 2
#define C 1
static int cfg(){return s.ram[1]&7;}
u8 rd(u16 a){int c=cfg();
 if(a>=0xA000&&a<0xC000&&(c&3)==3)return bas[a-0xA000];
 if(a>=0xE000&&(c&2))return ker[a-0xE000];
 if(a>=0xD000&&a<0xE000&&(c&3)){ if(!(c&4))return chr[a-0xD000];
  if(a==0xD012)return (s.ic/20)%312&255;
  if(a==0xD011)return (s.io[0x11]&0x7f)|(((s.ic/20)%312)>>8<<7);
  if(a==0xDC01)return 255; if(a==0xDC00) return s.io[0xC00];
  if(a==0xDC0D){int p=s.pend;s.pend=0;return p?0x81:0;}
  if(a==0xD01E||a==0xD01F){return s.io[a-0xD000];}
  if(a>=0xD800&&a<0xDC00) return s.io[a-0xD000]&15;
  return s.io[a-0xD000];}
 return s.ram[a];}
void wr(u16 a,u8 v){int c=cfg(); if(a>=0xD000&&a<0xE000&&(c&3)&&(c&4)){if(a==0xDC0D){if(v&128)s.mask|=v&31;else s.mask&=~v;return;}s.io[a-0xD000]=v;return;} s.ram[a]=v;}
#define SZ(v) (s.P=(s.P&~(N|Z))|((v)&128)|((v)?0:Z))
static void push(u8 v){s.ram[0x100+s.S--]=v;} static u8 pop(){return s.ram[0x100+ ++s.S];}
static u16 r16(u16 a){return rd(a)|rd(a+1)<<8;}
static void adc(u8 v){int t=s.A+v+(s.P&C);s.P&=~(C|V);if(t>255)s.P|=C;if(~(s.A^v)&(s.A^t)&128)s.P|=V;s.A=t;SZ(s.A);}
static void cmp(u8 r,u8 v){s.P=(s.P&~C)|(r>=v?C:0);u8 t=r-v;SZ(t);}
int bad=0;
void step(){ s.ic++;
 if(s.ic%5000==0)s.pend=1;
 if(s.pend&&(s.mask&1)&&!(s.P&I)){push(s.PC>>8);push(s.PC);push((s.P&~16)|32);s.P|=I;s.PC=r16(0xFFFE);}
 if(cap&&s.PC==0xF1CA&&(cfg()&2)){int c=s.A; if(c==13)putchar('\n');else if(c>=32&&c<127)putchar(c);else printf("{%d}",c);}
 if(trapload&&s.PC==0xFFD5){printf("[LOAD trap A=%d X=%02X Y=%02X]",s.A,s.X,s.Y);s.ram[0x90]=0x10;s.P&=~C;s.PC=(pop()|pop()<<8)+1;return;}
 if(trapload&&s.PC==0xFFD8){int z=s.A,i;printf("[SAVE dev=%d name=",s.ram[0xBA]);for(i=0;i<s.ram[0xB7];i++)putchar(s.ram[(s.ram[0xBB]|s.ram[0xBC]<<8)+i]);printf(" %02X%02X-%02X%02X]",s.ram[z+1],s.ram[z],s.Y,s.X);s.P&=~C;s.PC=(pop()|pop()<<8)+1;return;}
 if(trapload&&s.PC==0xF3D5){printf("[F3D5 device=%d]\n",s.ram[0xBA]);bad=2;return;}
 u8 op=rd(s.PC++); u16 a=0; int lo=op&0x1f,cc=op&3; int im=0,acc=0;
 switch(op){
 case 0x00:{ bad=1;s.PC--;return;}
 case 0x20:{u16 t=r16(s.PC);s.PC++;push(s.PC>>8);push(s.PC);s.PC=t;return;}
 case 0x40:s.P=pop();s.PC=pop();s.PC|=pop()<<8;return;
 case 0x60:s.PC=pop();s.PC|=pop()<<8;s.PC++;return;
 case 0x4C:s.PC=r16(s.PC);return;
 case 0x6C:{u16 t=r16(s.PC);s.PC=rd(t)|rd((t&0xff00)|((t+1)&255))<<8;return;}
 case 0x08:push(s.P|48);return; case 0x28:s.P=pop();return;
 case 0x48:push(s.A);return; case 0x68:s.A=pop();SZ(s.A);return;
 case 0x18:s.P&=~C;return;case 0x38:s.P|=C;return;case 0x58:s.P&=~I;return;case 0x78:s.P|=I;return;
 case 0xB8:s.P&=~V;return;case 0xD8:s.P&=~8;return;case 0xF8:s.P|=8;return;case 0xEA:return;
 case 0x88:s.Y--;SZ(s.Y);return;case 0xC8:s.Y++;SZ(s.Y);return;case 0xCA:s.X--;SZ(s.X);return;case 0xE8:s.X++;SZ(s.X);return;
 case 0x8A:s.A=s.X;SZ(s.A);return;case 0x98:s.A=s.Y;SZ(s.A);return;case 0xAA:s.X=s.A;SZ(s.X);return;case 0xA8:s.Y=s.A;SZ(s.Y);return;
 case 0xBA:s.X=s.S;SZ(s.X);return;case 0x9A:s.S=s.X;return;}
 if(lo==0x10){signed char d=rd(s.PC++);int f[4]={N,V,C,Z};int t=!!(s.P&f[op>>6]);if(t==((op>>5)&1))s.PC+=d;return;}
 if(cc==3){bad=1;s.PC--;return;}
 int m=(op>>2)&7,g=op>>5; 
 if(cc==1){switch(m){case 0:{u8 z=rd(s.PC++)+s.X;a=rd(z)|rd((u8)(z+1))<<8;break;}case 1:a=rd(s.PC++);break;case 2:a=s.PC++;break;case 3:a=r16(s.PC);s.PC+=2;break;
  case 4:{u8 z=rd(s.PC++);a=(rd(z)|rd((u8)(z+1))<<8)+s.Y;break;}case 5:a=(u8)(rd(s.PC++)+s.X);break;case 6:a=r16(s.PC)+s.Y;s.PC+=2;break;case 7:a=r16(s.PC)+s.X;s.PC+=2;}
  if(g==4){wr(a,s.A);return;} u8 v=rd(a);
  switch(g){case 0:s.A|=v;SZ(s.A);break;case 1:s.A&=v;SZ(s.A);break;case 2:s.A^=v;SZ(s.A);break;case 3:adc(v);break;case 5:s.A=v;SZ(v);break;case 6:cmp(s.A,v);break;case 7:adc(v^255);}
  return;}
 int xy=(cc==2&&(g==4||g==5))?s.Y:s.X;
 switch(m){case 0:a=s.PC++;break;case 1:a=rd(s.PC++);break;case 2:acc=1;break;case 3:a=r16(s.PC);s.PC+=2;break;case 5:a=(u8)(rd(s.PC++)+xy);break;case 7:a=r16(s.PC)+xy;s.PC+=2;break;default:bad=1;s.PC--;return;}
 if(cc==2){ if(g==4){wr(a,s.X);return;} if(g==5){s.X=rd(a);SZ(s.X);return;}
  u8 v=acc?s.A:rd(a),c=s.P&C;
  switch(g){case 0:s.P=(s.P&~C)|v>>7;v<<=1;break;case 1:s.P=(s.P&~C)|v>>7;v=v<<1|c;break;case 2:s.P=(s.P&~C)|(v&1);v>>=1;break;case 3:s.P=(s.P&~C)|(v&1);v=v>>1|c<<7;break;case 6:v--;break;case 7:v++;}
  SZ(v); if(acc)s.A=v;else wr(a,v);return;}
 switch(g){case 1:{u8 v=rd(a);s.P=(s.P&~(N|V|Z))|(v&192)|((v&s.A)?0:Z);break;}
 case 4:wr(a,s.Y);break;case 5:s.Y=rd(a);SZ(s.Y);break;case 6:cmp(s.Y,rd(a));break;case 7:cmp(s.X,rd(a));break;default:bad=1;}
}
int idle(){return s.PC>=0xE5CD&&s.PC<=0xE5D4&&s.ram[0xC6]==0&&(cfg()&2);}
int run(long n){while(n--){step();if(bad){if(bad==1)printf("[CRASH PC=%04X]\n",s.PC);return 0;}if(idle())return 1;}printf("[TIMEOUT PC=%04X]\n",s.PC);return 0;}
int type(const char*t,long lim){while(*t){int n=0;while(*t&&n<9){s.ram[0x277+n++]=*t=='\n'?13:(u8)*t;t++;}s.ram[0xC6]=n;if(!run(lim))return 0;}return 1;}
void ld(char*f,u8*b,int n){FILE*h=fopen(f,"rb");if(!h){puts(f);exit(1);}fread(b,1,n,h);fclose(h);}
int main(int c,char**v){ld(v[1],bas,8192);ld(v[2],ker,8192);ld(v[3],chr,4096);
 static u8 p[65536];FILE*h=fopen(v[4],"rb");int n=fread(p,1,65536,h);fclose(h);
 s.P=I|32;s.ram[0]=0x2f;s.ram[1]=0x37;s.PC=r16(0xFFFC);s.S=255; 
 if(!run(20000000))return 1;
 memcpy(s.ram+0x801,p+2,n-2);int e=0x801+n-2;s.ram[0x2d]=e;s.ram[0x2e]=e>>8;
 if(!type("RUN\n",30000000))return 1;
 St base=s;char l[300];FILE*t=fopen(v[5],"r");int ok=1;
 while(fgets(l,300,t)){ if(l[0]=='\n')continue;
  if(l[0]=='#'){fflush(stdout);s=base;bad=0;ok=1;trapload=0;cap=0;printf("\n== %s",l+1);continue;}
  if(!ok)continue;
  if(l[0]=='@'){unsigned a,k; if(sscanf(l,"@r %x %u",&a,&k)==2){printf("RAM %04X:",a);while(k--)printf(" %02X",s.ram[a++]);puts("");}
   else if(sscanf(l,"@i %x %u",&a,&k)==2){printf("IO %04X:",a);while(k--)printf(" %02X",s.io[a++-0xD000]);puts("");}
   else if(sscanf(l,"@w %x %x",&a,&k)==2)s.ram[a]=k; else if(sscanf(l,"@o %x %x",&a,&k)==2)s.io[a-0xD000]=k;
   else if(l[1]=='d'){char fn[99];sscanf(l+2,"%98s",fn);int e=s.ram[0x2d]|s.ram[0x2e]<<8;FILE*o=fopen(fn,"wb");fputc(1,o);fputc(8,o);fwrite(s.ram+0x801,1,e-0x801,o);fclose(o);}
   else if(l[1]=='k'){memcpy(s.ram+0x277,"RUN\r",4);s.ram[0xC6]=4;int q=2000000;while(q--)step();}
   else if(l[1]=='p'){int q;for(q=0;q<1024;q++){s.ram[0x400+q]=q*7+q/40*3;s.io[0x800+q]=(q*5+q/40)&15;}}
   else if(l[1]=='g'){char fn[99];sscanf(l+2,"%98s",fn);ld(fn,s.ram+0xE000,8000);}
   else if(l[1]=='h'){char fn[99];sscanf(l+2,"%98s",fn);FILE*o=fopen(fn,"wb");fwrite(s.ram+0xE000,1,8000,o);fwrite(s.ram+0xCC00,1,1000,o);fwrite(s.io+0x800,1,1000,o);fclose(o);}
   else if(l[1]=='t')trapload=1; else if(l[1]=='n'){int q=atoi(l+2);while(q--)step();}
   else if(sscanf(l,"@b %x",&a)==1){/*bitmap rows with any pixel set*/int y,x;printf("rows set:");for(y=0;y<200;y++){int z=0;for(x=0;x<40;x++)z|=s.ram[0xE000+(y/8)*320+x*8+y%8];if(z)printf(" %d",y);}puts("");}
   continue;}
  /* numbered lines quiet, direct commands captured */
  cap=!(l[0]>='0'&&l[0]<='9'); if(cap)printf("> "); ok=type(l,60000000);cap=0;}
 puts("");return 0;}
