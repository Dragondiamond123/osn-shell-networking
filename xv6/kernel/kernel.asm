
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0000a117          	auipc	sp,0xa
    80000004:	30813103          	ld	sp,776(sp) # 8000a308 <_GLOBAL_OFFSET_TABLE_+0x8>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	04a000ef          	jal	80000060 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	addi	s0,sp,16
#define MIE_STIE (1L << 5)  // supervisor timer
static inline uint64
r_mie()
{
  uint64 x;
  asm volatile("csrr %0, mie" : "=r" (x) );
    80000022:	304027f3          	csrr	a5,mie
  // enable supervisor-mode timer interrupts.
  w_mie(r_mie() | MIE_STIE);
    80000026:	0207e793          	ori	a5,a5,32
}

static inline void 
w_mie(uint64 x)
{
  asm volatile("csrw mie, %0" : : "r" (x));
    8000002a:	30479073          	csrw	mie,a5
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r" (x) );
    8000002e:	30a027f3          	csrr	a5,0x30a
  
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | (1L << 63)); 
    80000032:	577d                	li	a4,-1
    80000034:	177e                	slli	a4,a4,0x3f
    80000036:	8fd9                	or	a5,a5,a4

static inline void 
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r" (x));
    80000038:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r" (x) );
    8000003c:	306027f3          	csrr	a5,mcounteren
  
  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000040:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    80000044:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r" (x) );
    80000048:	c01027f3          	rdtime	a5
  
  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    8000004c:	000f4737          	lui	a4,0xf4
    80000050:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000054:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80000056:	14d79073          	csrw	stimecmp,a5
}
    8000005a:	6422                	ld	s0,8(sp)
    8000005c:	0141                	addi	sp,sp,16
    8000005e:	8082                	ret

0000000080000060 <start>:
{
    80000060:	1141                	addi	sp,sp,-16
    80000062:	e406                	sd	ra,8(sp)
    80000064:	e022                	sd	s0,0(sp)
    80000066:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000068:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    8000006c:	7779                	lui	a4,0xffffe
    8000006e:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffda37f>
    80000072:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000074:	6705                	lui	a4,0x1
    80000076:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000007a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    8000007c:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    80000080:	00001797          	auipc	a5,0x1
    80000084:	dbc78793          	addi	a5,a5,-580 # 80000e3c <main>
    80000088:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    8000008c:	4781                	li	a5,0
    8000008e:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    80000092:	67c1                	lui	a5,0x10
    80000094:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    80000096:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    8000009a:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    8000009e:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    800000a2:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r" (x));
    800000a6:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000aa:	57fd                	li	a5,-1
    800000ac:	83a9                	srli	a5,a5,0xa
    800000ae:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000b2:	47bd                	li	a5,15
    800000b4:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000b8:	f65ff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000bc:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c0:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000c2:	823e                	mv	tp,a5
  asm volatile("mret");
    800000c4:	30200073          	mret
}
    800000c8:	60a2                	ld	ra,8(sp)
    800000ca:	6402                	ld	s0,0(sp)
    800000cc:	0141                	addi	sp,sp,16
    800000ce:	8082                	ret

00000000800000d0 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d0:	7119                	addi	sp,sp,-128
    800000d2:	fc86                	sd	ra,120(sp)
    800000d4:	f8a2                	sd	s0,112(sp)
    800000d6:	f4a6                	sd	s1,104(sp)
    800000d8:	0100                	addi	s0,sp,128
  char buf[32];
  int i = 0;

  while(i < n){
    800000da:	06c05a63          	blez	a2,8000014e <consolewrite+0x7e>
    800000de:	f0ca                	sd	s2,96(sp)
    800000e0:	ecce                	sd	s3,88(sp)
    800000e2:	e8d2                	sd	s4,80(sp)
    800000e4:	e4d6                	sd	s5,72(sp)
    800000e6:	e0da                	sd	s6,64(sp)
    800000e8:	fc5e                	sd	s7,56(sp)
    800000ea:	f862                	sd	s8,48(sp)
    800000ec:	f466                	sd	s9,40(sp)
    800000ee:	8aaa                	mv	s5,a0
    800000f0:	8b2e                	mv	s6,a1
    800000f2:	8a32                	mv	s4,a2
  int i = 0;
    800000f4:	4481                	li	s1,0
    int nn = sizeof(buf);
    if(nn > n - i)
    800000f6:	02000c13          	li	s8,32
    800000fa:	02000c93          	li	s9,32
      nn = n - i;
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    800000fe:	5bfd                	li	s7,-1
    80000100:	a035                	j	8000012c <consolewrite+0x5c>
    if(nn > n - i)
    80000102:	0009099b          	sext.w	s3,s2
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    80000106:	86ce                	mv	a3,s3
    80000108:	01648633          	add	a2,s1,s6
    8000010c:	85d6                	mv	a1,s5
    8000010e:	f8040513          	addi	a0,s0,-128
    80000112:	320020ef          	jal	80002432 <either_copyin>
    80000116:	03750e63          	beq	a0,s7,80000152 <consolewrite+0x82>
      break;
    uartwrite(buf, nn);
    8000011a:	85ce                	mv	a1,s3
    8000011c:	f8040513          	addi	a0,s0,-128
    80000120:	778000ef          	jal	80000898 <uartwrite>
    i += nn;
    80000124:	009904bb          	addw	s1,s2,s1
  while(i < n){
    80000128:	0144da63          	bge	s1,s4,8000013c <consolewrite+0x6c>
    if(nn > n - i)
    8000012c:	409a093b          	subw	s2,s4,s1
    80000130:	0009079b          	sext.w	a5,s2
    80000134:	fcfc57e3          	bge	s8,a5,80000102 <consolewrite+0x32>
    80000138:	8966                	mv	s2,s9
    8000013a:	b7e1                	j	80000102 <consolewrite+0x32>
    8000013c:	7906                	ld	s2,96(sp)
    8000013e:	69e6                	ld	s3,88(sp)
    80000140:	6a46                	ld	s4,80(sp)
    80000142:	6aa6                	ld	s5,72(sp)
    80000144:	6b06                	ld	s6,64(sp)
    80000146:	7be2                	ld	s7,56(sp)
    80000148:	7c42                	ld	s8,48(sp)
    8000014a:	7ca2                	ld	s9,40(sp)
    8000014c:	a819                	j	80000162 <consolewrite+0x92>
  int i = 0;
    8000014e:	4481                	li	s1,0
    80000150:	a809                	j	80000162 <consolewrite+0x92>
    80000152:	7906                	ld	s2,96(sp)
    80000154:	69e6                	ld	s3,88(sp)
    80000156:	6a46                	ld	s4,80(sp)
    80000158:	6aa6                	ld	s5,72(sp)
    8000015a:	6b06                	ld	s6,64(sp)
    8000015c:	7be2                	ld	s7,56(sp)
    8000015e:	7c42                	ld	s8,48(sp)
    80000160:	7ca2                	ld	s9,40(sp)
  }

  return i;
}
    80000162:	8526                	mv	a0,s1
    80000164:	70e6                	ld	ra,120(sp)
    80000166:	7446                	ld	s0,112(sp)
    80000168:	74a6                	ld	s1,104(sp)
    8000016a:	6109                	addi	sp,sp,128
    8000016c:	8082                	ret

000000008000016e <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    8000016e:	711d                	addi	sp,sp,-96
    80000170:	ec86                	sd	ra,88(sp)
    80000172:	e8a2                	sd	s0,80(sp)
    80000174:	e4a6                	sd	s1,72(sp)
    80000176:	e0ca                	sd	s2,64(sp)
    80000178:	fc4e                	sd	s3,56(sp)
    8000017a:	f852                	sd	s4,48(sp)
    8000017c:	f456                	sd	s5,40(sp)
    8000017e:	f05a                	sd	s6,32(sp)
    80000180:	1080                	addi	s0,sp,96
    80000182:	8aaa                	mv	s5,a0
    80000184:	8a2e                	mv	s4,a1
    80000186:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000188:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    8000018c:	00012517          	auipc	a0,0x12
    80000190:	1d450513          	addi	a0,a0,468 # 80012360 <cons>
    80000194:	23b000ef          	jal	80000bce <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    80000198:	00012497          	auipc	s1,0x12
    8000019c:	1c848493          	addi	s1,s1,456 # 80012360 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001a0:	00012917          	auipc	s2,0x12
    800001a4:	25890913          	addi	s2,s2,600 # 800123f8 <cons+0x98>
  while(n > 0){
    800001a8:	0b305d63          	blez	s3,80000262 <consoleread+0xf4>
    while(cons.r == cons.w){
    800001ac:	0984a783          	lw	a5,152(s1)
    800001b0:	09c4a703          	lw	a4,156(s1)
    800001b4:	0af71263          	bne	a4,a5,80000258 <consoleread+0xea>
      if(killed(myproc())){
    800001b8:	71a010ef          	jal	800018d2 <myproc>
    800001bc:	108020ef          	jal	800022c4 <killed>
    800001c0:	e12d                	bnez	a0,80000222 <consoleread+0xb4>
      sleep(&cons.r, &cons.lock);
    800001c2:	85a6                	mv	a1,s1
    800001c4:	854a                	mv	a0,s2
    800001c6:	6a3010ef          	jal	80002068 <sleep>
    while(cons.r == cons.w){
    800001ca:	0984a783          	lw	a5,152(s1)
    800001ce:	09c4a703          	lw	a4,156(s1)
    800001d2:	fef703e3          	beq	a4,a5,800001b8 <consoleread+0x4a>
    800001d6:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001d8:	00012717          	auipc	a4,0x12
    800001dc:	18870713          	addi	a4,a4,392 # 80012360 <cons>
    800001e0:	0017869b          	addiw	a3,a5,1
    800001e4:	08d72c23          	sw	a3,152(a4)
    800001e8:	07f7f693          	andi	a3,a5,127
    800001ec:	9736                	add	a4,a4,a3
    800001ee:	01874703          	lbu	a4,24(a4)
    800001f2:	00070b9b          	sext.w	s7,a4

    if(c == C('D')){  // end-of-file
    800001f6:	4691                	li	a3,4
    800001f8:	04db8663          	beq	s7,a3,80000244 <consoleread+0xd6>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    800001fc:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000200:	4685                	li	a3,1
    80000202:	faf40613          	addi	a2,s0,-81
    80000206:	85d2                	mv	a1,s4
    80000208:	8556                	mv	a0,s5
    8000020a:	1de020ef          	jal	800023e8 <either_copyout>
    8000020e:	57fd                	li	a5,-1
    80000210:	04f50863          	beq	a0,a5,80000260 <consoleread+0xf2>
      break;

    dst++;
    80000214:	0a05                	addi	s4,s4,1
    --n;
    80000216:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    80000218:	47a9                	li	a5,10
    8000021a:	04fb8d63          	beq	s7,a5,80000274 <consoleread+0x106>
    8000021e:	6be2                	ld	s7,24(sp)
    80000220:	b761                	j	800001a8 <consoleread+0x3a>
        release(&cons.lock);
    80000222:	00012517          	auipc	a0,0x12
    80000226:	13e50513          	addi	a0,a0,318 # 80012360 <cons>
    8000022a:	23d000ef          	jal	80000c66 <release>
        return -1;
    8000022e:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000230:	60e6                	ld	ra,88(sp)
    80000232:	6446                	ld	s0,80(sp)
    80000234:	64a6                	ld	s1,72(sp)
    80000236:	6906                	ld	s2,64(sp)
    80000238:	79e2                	ld	s3,56(sp)
    8000023a:	7a42                	ld	s4,48(sp)
    8000023c:	7aa2                	ld	s5,40(sp)
    8000023e:	7b02                	ld	s6,32(sp)
    80000240:	6125                	addi	sp,sp,96
    80000242:	8082                	ret
      if(n < target){
    80000244:	0009871b          	sext.w	a4,s3
    80000248:	01677a63          	bgeu	a4,s6,8000025c <consoleread+0xee>
        cons.r--;
    8000024c:	00012717          	auipc	a4,0x12
    80000250:	1af72623          	sw	a5,428(a4) # 800123f8 <cons+0x98>
    80000254:	6be2                	ld	s7,24(sp)
    80000256:	a031                	j	80000262 <consoleread+0xf4>
    80000258:	ec5e                	sd	s7,24(sp)
    8000025a:	bfbd                	j	800001d8 <consoleread+0x6a>
    8000025c:	6be2                	ld	s7,24(sp)
    8000025e:	a011                	j	80000262 <consoleread+0xf4>
    80000260:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    80000262:	00012517          	auipc	a0,0x12
    80000266:	0fe50513          	addi	a0,a0,254 # 80012360 <cons>
    8000026a:	1fd000ef          	jal	80000c66 <release>
  return target - n;
    8000026e:	413b053b          	subw	a0,s6,s3
    80000272:	bf7d                	j	80000230 <consoleread+0xc2>
    80000274:	6be2                	ld	s7,24(sp)
    80000276:	b7f5                	j	80000262 <consoleread+0xf4>

0000000080000278 <consputc>:
{
    80000278:	1141                	addi	sp,sp,-16
    8000027a:	e406                	sd	ra,8(sp)
    8000027c:	e022                	sd	s0,0(sp)
    8000027e:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    80000280:	10000793          	li	a5,256
    80000284:	00f50863          	beq	a0,a5,80000294 <consputc+0x1c>
    uartputc_sync(c);
    80000288:	6a4000ef          	jal	8000092c <uartputc_sync>
}
    8000028c:	60a2                	ld	ra,8(sp)
    8000028e:	6402                	ld	s0,0(sp)
    80000290:	0141                	addi	sp,sp,16
    80000292:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    80000294:	4521                	li	a0,8
    80000296:	696000ef          	jal	8000092c <uartputc_sync>
    8000029a:	02000513          	li	a0,32
    8000029e:	68e000ef          	jal	8000092c <uartputc_sync>
    800002a2:	4521                	li	a0,8
    800002a4:	688000ef          	jal	8000092c <uartputc_sync>
    800002a8:	b7d5                	j	8000028c <consputc+0x14>

00000000800002aa <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002aa:	1101                	addi	sp,sp,-32
    800002ac:	ec06                	sd	ra,24(sp)
    800002ae:	e822                	sd	s0,16(sp)
    800002b0:	e426                	sd	s1,8(sp)
    800002b2:	1000                	addi	s0,sp,32
    800002b4:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002b6:	00012517          	auipc	a0,0x12
    800002ba:	0aa50513          	addi	a0,a0,170 # 80012360 <cons>
    800002be:	111000ef          	jal	80000bce <acquire>

  switch(c){
    800002c2:	47d5                	li	a5,21
    800002c4:	08f48f63          	beq	s1,a5,80000362 <consoleintr+0xb8>
    800002c8:	0297c563          	blt	a5,s1,800002f2 <consoleintr+0x48>
    800002cc:	47a1                	li	a5,8
    800002ce:	0ef48463          	beq	s1,a5,800003b6 <consoleintr+0x10c>
    800002d2:	47c1                	li	a5,16
    800002d4:	10f49563          	bne	s1,a5,800003de <consoleintr+0x134>
  case C('P'):  // Print process list.
    procdump();
    800002d8:	1a4020ef          	jal	8000247c <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800002dc:	00012517          	auipc	a0,0x12
    800002e0:	08450513          	addi	a0,a0,132 # 80012360 <cons>
    800002e4:	183000ef          	jal	80000c66 <release>
}
    800002e8:	60e2                	ld	ra,24(sp)
    800002ea:	6442                	ld	s0,16(sp)
    800002ec:	64a2                	ld	s1,8(sp)
    800002ee:	6105                	addi	sp,sp,32
    800002f0:	8082                	ret
  switch(c){
    800002f2:	07f00793          	li	a5,127
    800002f6:	0cf48063          	beq	s1,a5,800003b6 <consoleintr+0x10c>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800002fa:	00012717          	auipc	a4,0x12
    800002fe:	06670713          	addi	a4,a4,102 # 80012360 <cons>
    80000302:	0a072783          	lw	a5,160(a4)
    80000306:	09872703          	lw	a4,152(a4)
    8000030a:	9f99                	subw	a5,a5,a4
    8000030c:	07f00713          	li	a4,127
    80000310:	fcf766e3          	bltu	a4,a5,800002dc <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80000314:	47b5                	li	a5,13
    80000316:	0cf48763          	beq	s1,a5,800003e4 <consoleintr+0x13a>
      consputc(c);
    8000031a:	8526                	mv	a0,s1
    8000031c:	f5dff0ef          	jal	80000278 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000320:	00012797          	auipc	a5,0x12
    80000324:	04078793          	addi	a5,a5,64 # 80012360 <cons>
    80000328:	0a07a683          	lw	a3,160(a5)
    8000032c:	0016871b          	addiw	a4,a3,1
    80000330:	0007061b          	sext.w	a2,a4
    80000334:	0ae7a023          	sw	a4,160(a5)
    80000338:	07f6f693          	andi	a3,a3,127
    8000033c:	97b6                	add	a5,a5,a3
    8000033e:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    80000342:	47a9                	li	a5,10
    80000344:	0cf48563          	beq	s1,a5,8000040e <consoleintr+0x164>
    80000348:	4791                	li	a5,4
    8000034a:	0cf48263          	beq	s1,a5,8000040e <consoleintr+0x164>
    8000034e:	00012797          	auipc	a5,0x12
    80000352:	0aa7a783          	lw	a5,170(a5) # 800123f8 <cons+0x98>
    80000356:	9f1d                	subw	a4,a4,a5
    80000358:	08000793          	li	a5,128
    8000035c:	f8f710e3          	bne	a4,a5,800002dc <consoleintr+0x32>
    80000360:	a07d                	j	8000040e <consoleintr+0x164>
    80000362:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    80000364:	00012717          	auipc	a4,0x12
    80000368:	ffc70713          	addi	a4,a4,-4 # 80012360 <cons>
    8000036c:	0a072783          	lw	a5,160(a4)
    80000370:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000374:	00012497          	auipc	s1,0x12
    80000378:	fec48493          	addi	s1,s1,-20 # 80012360 <cons>
    while(cons.e != cons.w &&
    8000037c:	4929                	li	s2,10
    8000037e:	02f70863          	beq	a4,a5,800003ae <consoleintr+0x104>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000382:	37fd                	addiw	a5,a5,-1
    80000384:	07f7f713          	andi	a4,a5,127
    80000388:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    8000038a:	01874703          	lbu	a4,24(a4)
    8000038e:	03270263          	beq	a4,s2,800003b2 <consoleintr+0x108>
      cons.e--;
    80000392:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    80000396:	10000513          	li	a0,256
    8000039a:	edfff0ef          	jal	80000278 <consputc>
    while(cons.e != cons.w &&
    8000039e:	0a04a783          	lw	a5,160(s1)
    800003a2:	09c4a703          	lw	a4,156(s1)
    800003a6:	fcf71ee3          	bne	a4,a5,80000382 <consoleintr+0xd8>
    800003aa:	6902                	ld	s2,0(sp)
    800003ac:	bf05                	j	800002dc <consoleintr+0x32>
    800003ae:	6902                	ld	s2,0(sp)
    800003b0:	b735                	j	800002dc <consoleintr+0x32>
    800003b2:	6902                	ld	s2,0(sp)
    800003b4:	b725                	j	800002dc <consoleintr+0x32>
    if(cons.e != cons.w){
    800003b6:	00012717          	auipc	a4,0x12
    800003ba:	faa70713          	addi	a4,a4,-86 # 80012360 <cons>
    800003be:	0a072783          	lw	a5,160(a4)
    800003c2:	09c72703          	lw	a4,156(a4)
    800003c6:	f0f70be3          	beq	a4,a5,800002dc <consoleintr+0x32>
      cons.e--;
    800003ca:	37fd                	addiw	a5,a5,-1
    800003cc:	00012717          	auipc	a4,0x12
    800003d0:	02f72a23          	sw	a5,52(a4) # 80012400 <cons+0xa0>
      consputc(BACKSPACE);
    800003d4:	10000513          	li	a0,256
    800003d8:	ea1ff0ef          	jal	80000278 <consputc>
    800003dc:	b701                	j	800002dc <consoleintr+0x32>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800003de:	ee048fe3          	beqz	s1,800002dc <consoleintr+0x32>
    800003e2:	bf21                	j	800002fa <consoleintr+0x50>
      consputc(c);
    800003e4:	4529                	li	a0,10
    800003e6:	e93ff0ef          	jal	80000278 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003ea:	00012797          	auipc	a5,0x12
    800003ee:	f7678793          	addi	a5,a5,-138 # 80012360 <cons>
    800003f2:	0a07a703          	lw	a4,160(a5)
    800003f6:	0017069b          	addiw	a3,a4,1
    800003fa:	0006861b          	sext.w	a2,a3
    800003fe:	0ad7a023          	sw	a3,160(a5)
    80000402:	07f77713          	andi	a4,a4,127
    80000406:	97ba                	add	a5,a5,a4
    80000408:	4729                	li	a4,10
    8000040a:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000040e:	00012797          	auipc	a5,0x12
    80000412:	fec7a723          	sw	a2,-18(a5) # 800123fc <cons+0x9c>
        wakeup(&cons.r);
    80000416:	00012517          	auipc	a0,0x12
    8000041a:	fe250513          	addi	a0,a0,-30 # 800123f8 <cons+0x98>
    8000041e:	497010ef          	jal	800020b4 <wakeup>
    80000422:	bd6d                	j	800002dc <consoleintr+0x32>

0000000080000424 <consoleinit>:

void
consoleinit(void)
{
    80000424:	1141                	addi	sp,sp,-16
    80000426:	e406                	sd	ra,8(sp)
    80000428:	e022                	sd	s0,0(sp)
    8000042a:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000042c:	00007597          	auipc	a1,0x7
    80000430:	bd458593          	addi	a1,a1,-1068 # 80007000 <etext>
    80000434:	00012517          	auipc	a0,0x12
    80000438:	f2c50513          	addi	a0,a0,-212 # 80012360 <cons>
    8000043c:	712000ef          	jal	80000b4e <initlock>

  uartinit();
    80000440:	400000ef          	jal	80000840 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000444:	00023797          	auipc	a5,0x23
    80000448:	ea478793          	addi	a5,a5,-348 # 800232e8 <devsw>
    8000044c:	00000717          	auipc	a4,0x0
    80000450:	d2270713          	addi	a4,a4,-734 # 8000016e <consoleread>
    80000454:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000456:	00000717          	auipc	a4,0x0
    8000045a:	c7a70713          	addi	a4,a4,-902 # 800000d0 <consolewrite>
    8000045e:	ef98                	sd	a4,24(a5)
}
    80000460:	60a2                	ld	ra,8(sp)
    80000462:	6402                	ld	s0,0(sp)
    80000464:	0141                	addi	sp,sp,16
    80000466:	8082                	ret

0000000080000468 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000468:	7139                	addi	sp,sp,-64
    8000046a:	fc06                	sd	ra,56(sp)
    8000046c:	f822                	sd	s0,48(sp)
    8000046e:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if(sign && (sign = (xx < 0)))
    80000470:	c219                	beqz	a2,80000476 <printint+0xe>
    80000472:	08054063          	bltz	a0,800004f2 <printint+0x8a>
    x = -xx;
  else
    x = xx;
    80000476:	4881                	li	a7,0
    80000478:	fc840693          	addi	a3,s0,-56

  i = 0;
    8000047c:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
    8000047e:	00007617          	auipc	a2,0x7
    80000482:	2e260613          	addi	a2,a2,738 # 80007760 <digits>
    80000486:	883e                	mv	a6,a5
    80000488:	2785                	addiw	a5,a5,1
    8000048a:	02b57733          	remu	a4,a0,a1
    8000048e:	9732                	add	a4,a4,a2
    80000490:	00074703          	lbu	a4,0(a4)
    80000494:	00e68023          	sb	a4,0(a3)
  } while((x /= base) != 0);
    80000498:	872a                	mv	a4,a0
    8000049a:	02b55533          	divu	a0,a0,a1
    8000049e:	0685                	addi	a3,a3,1
    800004a0:	feb773e3          	bgeu	a4,a1,80000486 <printint+0x1e>

  if(sign)
    800004a4:	00088a63          	beqz	a7,800004b8 <printint+0x50>
    buf[i++] = '-';
    800004a8:	1781                	addi	a5,a5,-32
    800004aa:	97a2                	add	a5,a5,s0
    800004ac:	02d00713          	li	a4,45
    800004b0:	fee78423          	sb	a4,-24(a5)
    800004b4:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
    800004b8:	02f05963          	blez	a5,800004ea <printint+0x82>
    800004bc:	f426                	sd	s1,40(sp)
    800004be:	f04a                	sd	s2,32(sp)
    800004c0:	fc840713          	addi	a4,s0,-56
    800004c4:	00f704b3          	add	s1,a4,a5
    800004c8:	fff70913          	addi	s2,a4,-1
    800004cc:	993e                	add	s2,s2,a5
    800004ce:	37fd                	addiw	a5,a5,-1
    800004d0:	1782                	slli	a5,a5,0x20
    800004d2:	9381                	srli	a5,a5,0x20
    800004d4:	40f90933          	sub	s2,s2,a5
    consputc(buf[i]);
    800004d8:	fff4c503          	lbu	a0,-1(s1)
    800004dc:	d9dff0ef          	jal	80000278 <consputc>
  while(--i >= 0)
    800004e0:	14fd                	addi	s1,s1,-1
    800004e2:	ff249be3          	bne	s1,s2,800004d8 <printint+0x70>
    800004e6:	74a2                	ld	s1,40(sp)
    800004e8:	7902                	ld	s2,32(sp)
}
    800004ea:	70e2                	ld	ra,56(sp)
    800004ec:	7442                	ld	s0,48(sp)
    800004ee:	6121                	addi	sp,sp,64
    800004f0:	8082                	ret
    x = -xx;
    800004f2:	40a00533          	neg	a0,a0
  if(sign && (sign = (xx < 0)))
    800004f6:	4885                	li	a7,1
    x = -xx;
    800004f8:	b741                	j	80000478 <printint+0x10>

00000000800004fa <printf>:
}

// Print to the console.
int
printf(char *fmt, ...)
{
    800004fa:	7131                	addi	sp,sp,-192
    800004fc:	fc86                	sd	ra,120(sp)
    800004fe:	f8a2                	sd	s0,112(sp)
    80000500:	e8d2                	sd	s4,80(sp)
    80000502:	0100                	addi	s0,sp,128
    80000504:	8a2a                	mv	s4,a0
    80000506:	e40c                	sd	a1,8(s0)
    80000508:	e810                	sd	a2,16(s0)
    8000050a:	ec14                	sd	a3,24(s0)
    8000050c:	f018                	sd	a4,32(s0)
    8000050e:	f41c                	sd	a5,40(s0)
    80000510:	03043823          	sd	a6,48(s0)
    80000514:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if(panicking == 0)
    80000518:	0000a797          	auipc	a5,0xa
    8000051c:	e0c7a783          	lw	a5,-500(a5) # 8000a324 <panicking>
    80000520:	c3a1                	beqz	a5,80000560 <printf+0x66>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000522:	00840793          	addi	a5,s0,8
    80000526:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    8000052a:	000a4503          	lbu	a0,0(s4)
    8000052e:	28050763          	beqz	a0,800007bc <printf+0x2c2>
    80000532:	f4a6                	sd	s1,104(sp)
    80000534:	f0ca                	sd	s2,96(sp)
    80000536:	ecce                	sd	s3,88(sp)
    80000538:	e4d6                	sd	s5,72(sp)
    8000053a:	e0da                	sd	s6,64(sp)
    8000053c:	f862                	sd	s8,48(sp)
    8000053e:	f466                	sd	s9,40(sp)
    80000540:	f06a                	sd	s10,32(sp)
    80000542:	ec6e                	sd	s11,24(sp)
    80000544:	4981                	li	s3,0
    if(cx != '%'){
    80000546:	02500a93          	li	s5,37
    i++;
    c0 = fmt[i+0] & 0xff;
    c1 = c2 = 0;
    if(c0) c1 = fmt[i+1] & 0xff;
    if(c1) c2 = fmt[i+2] & 0xff;
    if(c0 == 'd'){
    8000054a:	06400b13          	li	s6,100
      printint(va_arg(ap, int), 10, 1);
    } else if(c0 == 'l' && c1 == 'd'){
    8000054e:	06c00c13          	li	s8,108
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if(c0 == 'u'){
    80000552:	07500c93          	li	s9,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if(c0 == 'x'){
    80000556:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if(c0 == 'p'){
    8000055a:	07000d93          	li	s11,112
    8000055e:	a01d                	j	80000584 <printf+0x8a>
    acquire(&pr.lock);
    80000560:	00012517          	auipc	a0,0x12
    80000564:	ea850513          	addi	a0,a0,-344 # 80012408 <pr>
    80000568:	666000ef          	jal	80000bce <acquire>
    8000056c:	bf5d                	j	80000522 <printf+0x28>
      consputc(cx);
    8000056e:	d0bff0ef          	jal	80000278 <consputc>
      continue;
    80000572:	84ce                	mv	s1,s3
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80000574:	0014899b          	addiw	s3,s1,1
    80000578:	013a07b3          	add	a5,s4,s3
    8000057c:	0007c503          	lbu	a0,0(a5)
    80000580:	20050b63          	beqz	a0,80000796 <printf+0x29c>
    if(cx != '%'){
    80000584:	ff5515e3          	bne	a0,s5,8000056e <printf+0x74>
    i++;
    80000588:	0019849b          	addiw	s1,s3,1
    c0 = fmt[i+0] & 0xff;
    8000058c:	009a07b3          	add	a5,s4,s1
    80000590:	0007c903          	lbu	s2,0(a5)
    if(c0) c1 = fmt[i+1] & 0xff;
    80000594:	20090b63          	beqz	s2,800007aa <printf+0x2b0>
    80000598:	0017c783          	lbu	a5,1(a5)
    c1 = c2 = 0;
    8000059c:	86be                	mv	a3,a5
    if(c1) c2 = fmt[i+2] & 0xff;
    8000059e:	c789                	beqz	a5,800005a8 <printf+0xae>
    800005a0:	009a0733          	add	a4,s4,s1
    800005a4:	00274683          	lbu	a3,2(a4)
    if(c0 == 'd'){
    800005a8:	03690963          	beq	s2,s6,800005da <printf+0xe0>
    } else if(c0 == 'l' && c1 == 'd'){
    800005ac:	05890363          	beq	s2,s8,800005f2 <printf+0xf8>
    } else if(c0 == 'u'){
    800005b0:	0d990663          	beq	s2,s9,8000067c <printf+0x182>
    } else if(c0 == 'x'){
    800005b4:	11a90d63          	beq	s2,s10,800006ce <printf+0x1d4>
    } else if(c0 == 'p'){
    800005b8:	15b90663          	beq	s2,s11,80000704 <printf+0x20a>
      printptr(va_arg(ap, uint64));
    } else if(c0 == 'c'){
    800005bc:	06300793          	li	a5,99
    800005c0:	18f90563          	beq	s2,a5,8000074a <printf+0x250>
      consputc(va_arg(ap, uint));
    } else if(c0 == 's'){
    800005c4:	07300793          	li	a5,115
    800005c8:	18f90b63          	beq	s2,a5,8000075e <printf+0x264>
      if((s = va_arg(ap, char*)) == 0)
        s = "(null)";
      for(; *s; s++)
        consputc(*s);
    } else if(c0 == '%'){
    800005cc:	03591b63          	bne	s2,s5,80000602 <printf+0x108>
      consputc('%');
    800005d0:	02500513          	li	a0,37
    800005d4:	ca5ff0ef          	jal	80000278 <consputc>
    800005d8:	bf71                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, int), 10, 1);
    800005da:	f8843783          	ld	a5,-120(s0)
    800005de:	00878713          	addi	a4,a5,8
    800005e2:	f8e43423          	sd	a4,-120(s0)
    800005e6:	4605                	li	a2,1
    800005e8:	45a9                	li	a1,10
    800005ea:	4388                	lw	a0,0(a5)
    800005ec:	e7dff0ef          	jal	80000468 <printint>
    800005f0:	b751                	j	80000574 <printf+0x7a>
    } else if(c0 == 'l' && c1 == 'd'){
    800005f2:	01678f63          	beq	a5,s6,80000610 <printf+0x116>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800005f6:	03878b63          	beq	a5,s8,8000062c <printf+0x132>
    } else if(c0 == 'l' && c1 == 'u'){
    800005fa:	09978e63          	beq	a5,s9,80000696 <printf+0x19c>
    } else if(c0 == 'l' && c1 == 'x'){
    800005fe:	0fa78563          	beq	a5,s10,800006e8 <printf+0x1ee>
    } else if(c0 == 0){
      break;
    } else {
      // Print unknown % sequence to draw attention.
      consputc('%');
    80000602:	8556                	mv	a0,s5
    80000604:	c75ff0ef          	jal	80000278 <consputc>
      consputc(c0);
    80000608:	854a                	mv	a0,s2
    8000060a:	c6fff0ef          	jal	80000278 <consputc>
    8000060e:	b79d                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000610:	f8843783          	ld	a5,-120(s0)
    80000614:	00878713          	addi	a4,a5,8
    80000618:	f8e43423          	sd	a4,-120(s0)
    8000061c:	4605                	li	a2,1
    8000061e:	45a9                	li	a1,10
    80000620:	6388                	ld	a0,0(a5)
    80000622:	e47ff0ef          	jal	80000468 <printint>
      i += 1;
    80000626:	0029849b          	addiw	s1,s3,2
    8000062a:	b7a9                	j	80000574 <printf+0x7a>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    8000062c:	06400793          	li	a5,100
    80000630:	02f68863          	beq	a3,a5,80000660 <printf+0x166>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    80000634:	07500793          	li	a5,117
    80000638:	06f68d63          	beq	a3,a5,800006b2 <printf+0x1b8>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    8000063c:	07800793          	li	a5,120
    80000640:	fcf691e3          	bne	a3,a5,80000602 <printf+0x108>
      printint(va_arg(ap, uint64), 16, 0);
    80000644:	f8843783          	ld	a5,-120(s0)
    80000648:	00878713          	addi	a4,a5,8
    8000064c:	f8e43423          	sd	a4,-120(s0)
    80000650:	4601                	li	a2,0
    80000652:	45c1                	li	a1,16
    80000654:	6388                	ld	a0,0(a5)
    80000656:	e13ff0ef          	jal	80000468 <printint>
      i += 2;
    8000065a:	0039849b          	addiw	s1,s3,3
    8000065e:	bf19                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    80000660:	f8843783          	ld	a5,-120(s0)
    80000664:	00878713          	addi	a4,a5,8
    80000668:	f8e43423          	sd	a4,-120(s0)
    8000066c:	4605                	li	a2,1
    8000066e:	45a9                	li	a1,10
    80000670:	6388                	ld	a0,0(a5)
    80000672:	df7ff0ef          	jal	80000468 <printint>
      i += 2;
    80000676:	0039849b          	addiw	s1,s3,3
    8000067a:	bded                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint32), 10, 0);
    8000067c:	f8843783          	ld	a5,-120(s0)
    80000680:	00878713          	addi	a4,a5,8
    80000684:	f8e43423          	sd	a4,-120(s0)
    80000688:	4601                	li	a2,0
    8000068a:	45a9                	li	a1,10
    8000068c:	0007e503          	lwu	a0,0(a5)
    80000690:	dd9ff0ef          	jal	80000468 <printint>
    80000694:	b5c5                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    80000696:	f8843783          	ld	a5,-120(s0)
    8000069a:	00878713          	addi	a4,a5,8
    8000069e:	f8e43423          	sd	a4,-120(s0)
    800006a2:	4601                	li	a2,0
    800006a4:	45a9                	li	a1,10
    800006a6:	6388                	ld	a0,0(a5)
    800006a8:	dc1ff0ef          	jal	80000468 <printint>
      i += 1;
    800006ac:	0029849b          	addiw	s1,s3,2
    800006b0:	b5d1                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    800006b2:	f8843783          	ld	a5,-120(s0)
    800006b6:	00878713          	addi	a4,a5,8
    800006ba:	f8e43423          	sd	a4,-120(s0)
    800006be:	4601                	li	a2,0
    800006c0:	45a9                	li	a1,10
    800006c2:	6388                	ld	a0,0(a5)
    800006c4:	da5ff0ef          	jal	80000468 <printint>
      i += 2;
    800006c8:	0039849b          	addiw	s1,s3,3
    800006cc:	b565                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint32), 16, 0);
    800006ce:	f8843783          	ld	a5,-120(s0)
    800006d2:	00878713          	addi	a4,a5,8
    800006d6:	f8e43423          	sd	a4,-120(s0)
    800006da:	4601                	li	a2,0
    800006dc:	45c1                	li	a1,16
    800006de:	0007e503          	lwu	a0,0(a5)
    800006e2:	d87ff0ef          	jal	80000468 <printint>
    800006e6:	b579                	j	80000574 <printf+0x7a>
      printint(va_arg(ap, uint64), 16, 0);
    800006e8:	f8843783          	ld	a5,-120(s0)
    800006ec:	00878713          	addi	a4,a5,8
    800006f0:	f8e43423          	sd	a4,-120(s0)
    800006f4:	4601                	li	a2,0
    800006f6:	45c1                	li	a1,16
    800006f8:	6388                	ld	a0,0(a5)
    800006fa:	d6fff0ef          	jal	80000468 <printint>
      i += 1;
    800006fe:	0029849b          	addiw	s1,s3,2
    80000702:	bd8d                	j	80000574 <printf+0x7a>
    80000704:	fc5e                	sd	s7,56(sp)
      printptr(va_arg(ap, uint64));
    80000706:	f8843783          	ld	a5,-120(s0)
    8000070a:	00878713          	addi	a4,a5,8
    8000070e:	f8e43423          	sd	a4,-120(s0)
    80000712:	0007b983          	ld	s3,0(a5)
  consputc('0');
    80000716:	03000513          	li	a0,48
    8000071a:	b5fff0ef          	jal	80000278 <consputc>
  consputc('x');
    8000071e:	07800513          	li	a0,120
    80000722:	b57ff0ef          	jal	80000278 <consputc>
    80000726:	4941                	li	s2,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80000728:	00007b97          	auipc	s7,0x7
    8000072c:	038b8b93          	addi	s7,s7,56 # 80007760 <digits>
    80000730:	03c9d793          	srli	a5,s3,0x3c
    80000734:	97de                	add	a5,a5,s7
    80000736:	0007c503          	lbu	a0,0(a5)
    8000073a:	b3fff0ef          	jal	80000278 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    8000073e:	0992                	slli	s3,s3,0x4
    80000740:	397d                	addiw	s2,s2,-1
    80000742:	fe0917e3          	bnez	s2,80000730 <printf+0x236>
    80000746:	7be2                	ld	s7,56(sp)
    80000748:	b535                	j	80000574 <printf+0x7a>
      consputc(va_arg(ap, uint));
    8000074a:	f8843783          	ld	a5,-120(s0)
    8000074e:	00878713          	addi	a4,a5,8
    80000752:	f8e43423          	sd	a4,-120(s0)
    80000756:	4388                	lw	a0,0(a5)
    80000758:	b21ff0ef          	jal	80000278 <consputc>
    8000075c:	bd21                	j	80000574 <printf+0x7a>
      if((s = va_arg(ap, char*)) == 0)
    8000075e:	f8843783          	ld	a5,-120(s0)
    80000762:	00878713          	addi	a4,a5,8
    80000766:	f8e43423          	sd	a4,-120(s0)
    8000076a:	0007b903          	ld	s2,0(a5)
    8000076e:	00090d63          	beqz	s2,80000788 <printf+0x28e>
      for(; *s; s++)
    80000772:	00094503          	lbu	a0,0(s2)
    80000776:	de050fe3          	beqz	a0,80000574 <printf+0x7a>
        consputc(*s);
    8000077a:	affff0ef          	jal	80000278 <consputc>
      for(; *s; s++)
    8000077e:	0905                	addi	s2,s2,1
    80000780:	00094503          	lbu	a0,0(s2)
    80000784:	f97d                	bnez	a0,8000077a <printf+0x280>
    80000786:	b3fd                	j	80000574 <printf+0x7a>
        s = "(null)";
    80000788:	00007917          	auipc	s2,0x7
    8000078c:	88090913          	addi	s2,s2,-1920 # 80007008 <etext+0x8>
      for(; *s; s++)
    80000790:	02800513          	li	a0,40
    80000794:	b7dd                	j	8000077a <printf+0x280>
    80000796:	74a6                	ld	s1,104(sp)
    80000798:	7906                	ld	s2,96(sp)
    8000079a:	69e6                	ld	s3,88(sp)
    8000079c:	6aa6                	ld	s5,72(sp)
    8000079e:	6b06                	ld	s6,64(sp)
    800007a0:	7c42                	ld	s8,48(sp)
    800007a2:	7ca2                	ld	s9,40(sp)
    800007a4:	7d02                	ld	s10,32(sp)
    800007a6:	6de2                	ld	s11,24(sp)
    800007a8:	a811                	j	800007bc <printf+0x2c2>
    800007aa:	74a6                	ld	s1,104(sp)
    800007ac:	7906                	ld	s2,96(sp)
    800007ae:	69e6                	ld	s3,88(sp)
    800007b0:	6aa6                	ld	s5,72(sp)
    800007b2:	6b06                	ld	s6,64(sp)
    800007b4:	7c42                	ld	s8,48(sp)
    800007b6:	7ca2                	ld	s9,40(sp)
    800007b8:	7d02                	ld	s10,32(sp)
    800007ba:	6de2                	ld	s11,24(sp)
    }

  }
  va_end(ap);

  if(panicking == 0)
    800007bc:	0000a797          	auipc	a5,0xa
    800007c0:	b687a783          	lw	a5,-1176(a5) # 8000a324 <panicking>
    800007c4:	c799                	beqz	a5,800007d2 <printf+0x2d8>
    release(&pr.lock);

  return 0;
}
    800007c6:	4501                	li	a0,0
    800007c8:	70e6                	ld	ra,120(sp)
    800007ca:	7446                	ld	s0,112(sp)
    800007cc:	6a46                	ld	s4,80(sp)
    800007ce:	6129                	addi	sp,sp,192
    800007d0:	8082                	ret
    release(&pr.lock);
    800007d2:	00012517          	auipc	a0,0x12
    800007d6:	c3650513          	addi	a0,a0,-970 # 80012408 <pr>
    800007da:	48c000ef          	jal	80000c66 <release>
  return 0;
    800007de:	b7e5                	j	800007c6 <printf+0x2cc>

00000000800007e0 <panic>:

void
panic(char *s)
{
    800007e0:	1101                	addi	sp,sp,-32
    800007e2:	ec06                	sd	ra,24(sp)
    800007e4:	e822                	sd	s0,16(sp)
    800007e6:	e426                	sd	s1,8(sp)
    800007e8:	e04a                	sd	s2,0(sp)
    800007ea:	1000                	addi	s0,sp,32
    800007ec:	84aa                	mv	s1,a0
  panicking = 1;
    800007ee:	4905                	li	s2,1
    800007f0:	0000a797          	auipc	a5,0xa
    800007f4:	b327aa23          	sw	s2,-1228(a5) # 8000a324 <panicking>
  printf("panic: ");
    800007f8:	00007517          	auipc	a0,0x7
    800007fc:	82050513          	addi	a0,a0,-2016 # 80007018 <etext+0x18>
    80000800:	cfbff0ef          	jal	800004fa <printf>
  printf("%s\n", s);
    80000804:	85a6                	mv	a1,s1
    80000806:	00007517          	auipc	a0,0x7
    8000080a:	81a50513          	addi	a0,a0,-2022 # 80007020 <etext+0x20>
    8000080e:	cedff0ef          	jal	800004fa <printf>
  panicked = 1; // freeze uart output from other CPUs
    80000812:	0000a797          	auipc	a5,0xa
    80000816:	b127a723          	sw	s2,-1266(a5) # 8000a320 <panicked>
  for(;;)
    8000081a:	a001                	j	8000081a <panic+0x3a>

000000008000081c <printfinit>:
    ;
}

void
printfinit(void)
{
    8000081c:	1141                	addi	sp,sp,-16
    8000081e:	e406                	sd	ra,8(sp)
    80000820:	e022                	sd	s0,0(sp)
    80000822:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    80000824:	00007597          	auipc	a1,0x7
    80000828:	80458593          	addi	a1,a1,-2044 # 80007028 <etext+0x28>
    8000082c:	00012517          	auipc	a0,0x12
    80000830:	bdc50513          	addi	a0,a0,-1060 # 80012408 <pr>
    80000834:	31a000ef          	jal	80000b4e <initlock>
}
    80000838:	60a2                	ld	ra,8(sp)
    8000083a:	6402                	ld	s0,0(sp)
    8000083c:	0141                	addi	sp,sp,16
    8000083e:	8082                	ret

0000000080000840 <uartinit>:
extern volatile int panicking; // from printf.c
extern volatile int panicked; // from printf.c

void
uartinit(void)
{
    80000840:	1141                	addi	sp,sp,-16
    80000842:	e406                	sd	ra,8(sp)
    80000844:	e022                	sd	s0,0(sp)
    80000846:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    80000848:	100007b7          	lui	a5,0x10000
    8000084c:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80000850:	10000737          	lui	a4,0x10000
    80000854:	f8000693          	li	a3,-128
    80000858:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    8000085c:	468d                	li	a3,3
    8000085e:	10000637          	lui	a2,0x10000
    80000862:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    80000866:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    8000086a:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    8000086e:	10000737          	lui	a4,0x10000
    80000872:	461d                	li	a2,7
    80000874:	00c70123          	sb	a2,2(a4) # 10000002 <_entry-0x6ffffffe>

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    80000878:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    8000087c:	00006597          	auipc	a1,0x6
    80000880:	7b458593          	addi	a1,a1,1972 # 80007030 <etext+0x30>
    80000884:	00012517          	auipc	a0,0x12
    80000888:	b9c50513          	addi	a0,a0,-1124 # 80012420 <tx_lock>
    8000088c:	2c2000ef          	jal	80000b4e <initlock>
}
    80000890:	60a2                	ld	ra,8(sp)
    80000892:	6402                	ld	s0,0(sp)
    80000894:	0141                	addi	sp,sp,16
    80000896:	8082                	ret

0000000080000898 <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    80000898:	715d                	addi	sp,sp,-80
    8000089a:	e486                	sd	ra,72(sp)
    8000089c:	e0a2                	sd	s0,64(sp)
    8000089e:	fc26                	sd	s1,56(sp)
    800008a0:	ec56                	sd	s5,24(sp)
    800008a2:	0880                	addi	s0,sp,80
    800008a4:	8aaa                	mv	s5,a0
    800008a6:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800008a8:	00012517          	auipc	a0,0x12
    800008ac:	b7850513          	addi	a0,a0,-1160 # 80012420 <tx_lock>
    800008b0:	31e000ef          	jal	80000bce <acquire>

  int i = 0;
  while(i < n){ 
    800008b4:	06905063          	blez	s1,80000914 <uartwrite+0x7c>
    800008b8:	f84a                	sd	s2,48(sp)
    800008ba:	f44e                	sd	s3,40(sp)
    800008bc:	f052                	sd	s4,32(sp)
    800008be:	e85a                	sd	s6,16(sp)
    800008c0:	e45e                	sd	s7,8(sp)
    800008c2:	8a56                	mv	s4,s5
    800008c4:	9aa6                	add	s5,s5,s1
    while(tx_busy != 0){
    800008c6:	0000a497          	auipc	s1,0xa
    800008ca:	a6648493          	addi	s1,s1,-1434 # 8000a32c <tx_busy>
      // wait for a UART transmit-complete interrupt
      // to set tx_busy to 0.
      sleep(&tx_chan, &tx_lock);
    800008ce:	00012997          	auipc	s3,0x12
    800008d2:	b5298993          	addi	s3,s3,-1198 # 80012420 <tx_lock>
    800008d6:	0000a917          	auipc	s2,0xa
    800008da:	a5290913          	addi	s2,s2,-1454 # 8000a328 <tx_chan>
    }   
      
    WriteReg(THR, buf[i]);
    800008de:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    800008e2:	4b05                	li	s6,1
    800008e4:	a005                	j	80000904 <uartwrite+0x6c>
      sleep(&tx_chan, &tx_lock);
    800008e6:	85ce                	mv	a1,s3
    800008e8:	854a                	mv	a0,s2
    800008ea:	77e010ef          	jal	80002068 <sleep>
    while(tx_busy != 0){
    800008ee:	409c                	lw	a5,0(s1)
    800008f0:	fbfd                	bnez	a5,800008e6 <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    800008f2:	000a4783          	lbu	a5,0(s4)
    800008f6:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    800008fa:	0164a023          	sw	s6,0(s1)
  while(i < n){ 
    800008fe:	0a05                	addi	s4,s4,1
    80000900:	015a0563          	beq	s4,s5,8000090a <uartwrite+0x72>
    while(tx_busy != 0){
    80000904:	409c                	lw	a5,0(s1)
    80000906:	f3e5                	bnez	a5,800008e6 <uartwrite+0x4e>
    80000908:	b7ed                	j	800008f2 <uartwrite+0x5a>
    8000090a:	7942                	ld	s2,48(sp)
    8000090c:	79a2                	ld	s3,40(sp)
    8000090e:	7a02                	ld	s4,32(sp)
    80000910:	6b42                	ld	s6,16(sp)
    80000912:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80000914:	00012517          	auipc	a0,0x12
    80000918:	b0c50513          	addi	a0,a0,-1268 # 80012420 <tx_lock>
    8000091c:	34a000ef          	jal	80000c66 <release>
}
    80000920:	60a6                	ld	ra,72(sp)
    80000922:	6406                	ld	s0,64(sp)
    80000924:	74e2                	ld	s1,56(sp)
    80000926:	6ae2                	ld	s5,24(sp)
    80000928:	6161                	addi	sp,sp,80
    8000092a:	8082                	ret

000000008000092c <uartputc_sync>:
// interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    8000092c:	1101                	addi	sp,sp,-32
    8000092e:	ec06                	sd	ra,24(sp)
    80000930:	e822                	sd	s0,16(sp)
    80000932:	e426                	sd	s1,8(sp)
    80000934:	1000                	addi	s0,sp,32
    80000936:	84aa                	mv	s1,a0
  if(panicking == 0)
    80000938:	0000a797          	auipc	a5,0xa
    8000093c:	9ec7a783          	lw	a5,-1556(a5) # 8000a324 <panicking>
    80000940:	cf95                	beqz	a5,8000097c <uartputc_sync+0x50>
    push_off();

  if(panicked){
    80000942:	0000a797          	auipc	a5,0xa
    80000946:	9de7a783          	lw	a5,-1570(a5) # 8000a320 <panicked>
    8000094a:	ef85                	bnez	a5,80000982 <uartputc_sync+0x56>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000094c:	10000737          	lui	a4,0x10000
    80000950:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000952:	00074783          	lbu	a5,0(a4)
    80000956:	0207f793          	andi	a5,a5,32
    8000095a:	dfe5                	beqz	a5,80000952 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    8000095c:	0ff4f513          	zext.b	a0,s1
    80000960:	100007b7          	lui	a5,0x10000
    80000964:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if(panicking == 0)
    80000968:	0000a797          	auipc	a5,0xa
    8000096c:	9bc7a783          	lw	a5,-1604(a5) # 8000a324 <panicking>
    80000970:	cb91                	beqz	a5,80000984 <uartputc_sync+0x58>
    pop_off();
}
    80000972:	60e2                	ld	ra,24(sp)
    80000974:	6442                	ld	s0,16(sp)
    80000976:	64a2                	ld	s1,8(sp)
    80000978:	6105                	addi	sp,sp,32
    8000097a:	8082                	ret
    push_off();
    8000097c:	212000ef          	jal	80000b8e <push_off>
    80000980:	b7c9                	j	80000942 <uartputc_sync+0x16>
    for(;;)
    80000982:	a001                	j	80000982 <uartputc_sync+0x56>
    pop_off();
    80000984:	28e000ef          	jal	80000c12 <pop_off>
}
    80000988:	b7ed                	j	80000972 <uartputc_sync+0x46>

000000008000098a <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    8000098a:	1141                	addi	sp,sp,-16
    8000098c:	e422                	sd	s0,8(sp)
    8000098e:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & LSR_RX_READY){
    80000990:	100007b7          	lui	a5,0x10000
    80000994:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    80000996:	0007c783          	lbu	a5,0(a5)
    8000099a:	8b85                	andi	a5,a5,1
    8000099c:	cb81                	beqz	a5,800009ac <uartgetc+0x22>
    // input data is ready.
    return ReadReg(RHR);
    8000099e:	100007b7          	lui	a5,0x10000
    800009a2:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009a6:	6422                	ld	s0,8(sp)
    800009a8:	0141                	addi	sp,sp,16
    800009aa:	8082                	ret
    return -1;
    800009ac:	557d                	li	a0,-1
    800009ae:	bfe5                	j	800009a6 <uartgetc+0x1c>

00000000800009b0 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009b0:	1101                	addi	sp,sp,-32
    800009b2:	ec06                	sd	ra,24(sp)
    800009b4:	e822                	sd	s0,16(sp)
    800009b6:	e426                	sd	s1,8(sp)
    800009b8:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    800009ba:	100007b7          	lui	a5,0x10000
    800009be:	0789                	addi	a5,a5,2 # 10000002 <_entry-0x6ffffffe>
    800009c0:	0007c783          	lbu	a5,0(a5)

  acquire(&tx_lock);
    800009c4:	00012517          	auipc	a0,0x12
    800009c8:	a5c50513          	addi	a0,a0,-1444 # 80012420 <tx_lock>
    800009cc:	202000ef          	jal	80000bce <acquire>
  if(ReadReg(LSR) & LSR_TX_IDLE){
    800009d0:	100007b7          	lui	a5,0x10000
    800009d4:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    800009d6:	0007c783          	lbu	a5,0(a5)
    800009da:	0207f793          	andi	a5,a5,32
    800009de:	eb89                	bnez	a5,800009f0 <uartintr+0x40>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    800009e0:	00012517          	auipc	a0,0x12
    800009e4:	a4050513          	addi	a0,a0,-1472 # 80012420 <tx_lock>
    800009e8:	27e000ef          	jal	80000c66 <release>

  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    800009ec:	54fd                	li	s1,-1
    800009ee:	a831                	j	80000a0a <uartintr+0x5a>
    tx_busy = 0;
    800009f0:	0000a797          	auipc	a5,0xa
    800009f4:	9207ae23          	sw	zero,-1732(a5) # 8000a32c <tx_busy>
    wakeup(&tx_chan);
    800009f8:	0000a517          	auipc	a0,0xa
    800009fc:	93050513          	addi	a0,a0,-1744 # 8000a328 <tx_chan>
    80000a00:	6b4010ef          	jal	800020b4 <wakeup>
    80000a04:	bff1                	j	800009e0 <uartintr+0x30>
      break;
    consoleintr(c);
    80000a06:	8a5ff0ef          	jal	800002aa <consoleintr>
    int c = uartgetc();
    80000a0a:	f81ff0ef          	jal	8000098a <uartgetc>
    if(c == -1)
    80000a0e:	fe951ce3          	bne	a0,s1,80000a06 <uartintr+0x56>
  }
}
    80000a12:	60e2                	ld	ra,24(sp)
    80000a14:	6442                	ld	s0,16(sp)
    80000a16:	64a2                	ld	s1,8(sp)
    80000a18:	6105                	addi	sp,sp,32
    80000a1a:	8082                	ret

0000000080000a1c <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a1c:	1101                	addi	sp,sp,-32
    80000a1e:	ec06                	sd	ra,24(sp)
    80000a20:	e822                	sd	s0,16(sp)
    80000a22:	e426                	sd	s1,8(sp)
    80000a24:	e04a                	sd	s2,0(sp)
    80000a26:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000a28:	03451793          	slli	a5,a0,0x34
    80000a2c:	e7a9                	bnez	a5,80000a76 <kfree+0x5a>
    80000a2e:	84aa                	mv	s1,a0
    80000a30:	00024797          	auipc	a5,0x24
    80000a34:	a5078793          	addi	a5,a5,-1456 # 80024480 <end>
    80000a38:	02f56f63          	bltu	a0,a5,80000a76 <kfree+0x5a>
    80000a3c:	47c5                	li	a5,17
    80000a3e:	07ee                	slli	a5,a5,0x1b
    80000a40:	02f57b63          	bgeu	a0,a5,80000a76 <kfree+0x5a>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a44:	6605                	lui	a2,0x1
    80000a46:	4585                	li	a1,1
    80000a48:	25a000ef          	jal	80000ca2 <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a4c:	00012917          	auipc	s2,0x12
    80000a50:	9ec90913          	addi	s2,s2,-1556 # 80012438 <kmem>
    80000a54:	854a                	mv	a0,s2
    80000a56:	178000ef          	jal	80000bce <acquire>
  r->next = kmem.freelist;
    80000a5a:	01893783          	ld	a5,24(s2)
    80000a5e:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a60:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a64:	854a                	mv	a0,s2
    80000a66:	200000ef          	jal	80000c66 <release>
}
    80000a6a:	60e2                	ld	ra,24(sp)
    80000a6c:	6442                	ld	s0,16(sp)
    80000a6e:	64a2                	ld	s1,8(sp)
    80000a70:	6902                	ld	s2,0(sp)
    80000a72:	6105                	addi	sp,sp,32
    80000a74:	8082                	ret
    panic("kfree");
    80000a76:	00006517          	auipc	a0,0x6
    80000a7a:	5c250513          	addi	a0,a0,1474 # 80007038 <etext+0x38>
    80000a7e:	d63ff0ef          	jal	800007e0 <panic>

0000000080000a82 <freerange>:
{
    80000a82:	7179                	addi	sp,sp,-48
    80000a84:	f406                	sd	ra,40(sp)
    80000a86:	f022                	sd	s0,32(sp)
    80000a88:	ec26                	sd	s1,24(sp)
    80000a8a:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000a8c:	6785                	lui	a5,0x1
    80000a8e:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000a92:	00e504b3          	add	s1,a0,a4
    80000a96:	777d                	lui	a4,0xfffff
    80000a98:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a9a:	94be                	add	s1,s1,a5
    80000a9c:	0295e263          	bltu	a1,s1,80000ac0 <freerange+0x3e>
    80000aa0:	e84a                	sd	s2,16(sp)
    80000aa2:	e44e                	sd	s3,8(sp)
    80000aa4:	e052                	sd	s4,0(sp)
    80000aa6:	892e                	mv	s2,a1
    kfree(p);
    80000aa8:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000aaa:	6985                	lui	s3,0x1
    kfree(p);
    80000aac:	01448533          	add	a0,s1,s4
    80000ab0:	f6dff0ef          	jal	80000a1c <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ab4:	94ce                	add	s1,s1,s3
    80000ab6:	fe997be3          	bgeu	s2,s1,80000aac <freerange+0x2a>
    80000aba:	6942                	ld	s2,16(sp)
    80000abc:	69a2                	ld	s3,8(sp)
    80000abe:	6a02                	ld	s4,0(sp)
}
    80000ac0:	70a2                	ld	ra,40(sp)
    80000ac2:	7402                	ld	s0,32(sp)
    80000ac4:	64e2                	ld	s1,24(sp)
    80000ac6:	6145                	addi	sp,sp,48
    80000ac8:	8082                	ret

0000000080000aca <kinit>:
{
    80000aca:	1141                	addi	sp,sp,-16
    80000acc:	e406                	sd	ra,8(sp)
    80000ace:	e022                	sd	s0,0(sp)
    80000ad0:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000ad2:	00006597          	auipc	a1,0x6
    80000ad6:	56e58593          	addi	a1,a1,1390 # 80007040 <etext+0x40>
    80000ada:	00012517          	auipc	a0,0x12
    80000ade:	95e50513          	addi	a0,a0,-1698 # 80012438 <kmem>
    80000ae2:	06c000ef          	jal	80000b4e <initlock>
  freerange(end, (void*)PHYSTOP);
    80000ae6:	45c5                	li	a1,17
    80000ae8:	05ee                	slli	a1,a1,0x1b
    80000aea:	00024517          	auipc	a0,0x24
    80000aee:	99650513          	addi	a0,a0,-1642 # 80024480 <end>
    80000af2:	f91ff0ef          	jal	80000a82 <freerange>
}
    80000af6:	60a2                	ld	ra,8(sp)
    80000af8:	6402                	ld	s0,0(sp)
    80000afa:	0141                	addi	sp,sp,16
    80000afc:	8082                	ret

0000000080000afe <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000afe:	1101                	addi	sp,sp,-32
    80000b00:	ec06                	sd	ra,24(sp)
    80000b02:	e822                	sd	s0,16(sp)
    80000b04:	e426                	sd	s1,8(sp)
    80000b06:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b08:	00012497          	auipc	s1,0x12
    80000b0c:	93048493          	addi	s1,s1,-1744 # 80012438 <kmem>
    80000b10:	8526                	mv	a0,s1
    80000b12:	0bc000ef          	jal	80000bce <acquire>
  r = kmem.freelist;
    80000b16:	6c84                	ld	s1,24(s1)
  if(r)
    80000b18:	c485                	beqz	s1,80000b40 <kalloc+0x42>
    kmem.freelist = r->next;
    80000b1a:	609c                	ld	a5,0(s1)
    80000b1c:	00012517          	auipc	a0,0x12
    80000b20:	91c50513          	addi	a0,a0,-1764 # 80012438 <kmem>
    80000b24:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000b26:	140000ef          	jal	80000c66 <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000b2a:	6605                	lui	a2,0x1
    80000b2c:	4595                	li	a1,5
    80000b2e:	8526                	mv	a0,s1
    80000b30:	172000ef          	jal	80000ca2 <memset>
  return (void*)r;
}
    80000b34:	8526                	mv	a0,s1
    80000b36:	60e2                	ld	ra,24(sp)
    80000b38:	6442                	ld	s0,16(sp)
    80000b3a:	64a2                	ld	s1,8(sp)
    80000b3c:	6105                	addi	sp,sp,32
    80000b3e:	8082                	ret
  release(&kmem.lock);
    80000b40:	00012517          	auipc	a0,0x12
    80000b44:	8f850513          	addi	a0,a0,-1800 # 80012438 <kmem>
    80000b48:	11e000ef          	jal	80000c66 <release>
  if(r)
    80000b4c:	b7e5                	j	80000b34 <kalloc+0x36>

0000000080000b4e <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000b4e:	1141                	addi	sp,sp,-16
    80000b50:	e422                	sd	s0,8(sp)
    80000b52:	0800                	addi	s0,sp,16
  lk->name = name;
    80000b54:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000b56:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000b5a:	00053823          	sd	zero,16(a0)
}
    80000b5e:	6422                	ld	s0,8(sp)
    80000b60:	0141                	addi	sp,sp,16
    80000b62:	8082                	ret

0000000080000b64 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000b64:	411c                	lw	a5,0(a0)
    80000b66:	e399                	bnez	a5,80000b6c <holding+0x8>
    80000b68:	4501                	li	a0,0
  return r;
}
    80000b6a:	8082                	ret
{
    80000b6c:	1101                	addi	sp,sp,-32
    80000b6e:	ec06                	sd	ra,24(sp)
    80000b70:	e822                	sd	s0,16(sp)
    80000b72:	e426                	sd	s1,8(sp)
    80000b74:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000b76:	6904                	ld	s1,16(a0)
    80000b78:	53f000ef          	jal	800018b6 <mycpu>
    80000b7c:	40a48533          	sub	a0,s1,a0
    80000b80:	00153513          	seqz	a0,a0
}
    80000b84:	60e2                	ld	ra,24(sp)
    80000b86:	6442                	ld	s0,16(sp)
    80000b88:	64a2                	ld	s1,8(sp)
    80000b8a:	6105                	addi	sp,sp,32
    80000b8c:	8082                	ret

0000000080000b8e <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000b8e:	1101                	addi	sp,sp,-32
    80000b90:	ec06                	sd	ra,24(sp)
    80000b92:	e822                	sd	s0,16(sp)
    80000b94:	e426                	sd	s1,8(sp)
    80000b96:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000b98:	100024f3          	csrr	s1,sstatus
    80000b9c:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000ba0:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000ba2:	10079073          	csrw	sstatus,a5

  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  intr_off();

  if(mycpu()->noff == 0)
    80000ba6:	511000ef          	jal	800018b6 <mycpu>
    80000baa:	5d3c                	lw	a5,120(a0)
    80000bac:	cb99                	beqz	a5,80000bc2 <push_off+0x34>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000bae:	509000ef          	jal	800018b6 <mycpu>
    80000bb2:	5d3c                	lw	a5,120(a0)
    80000bb4:	2785                	addiw	a5,a5,1
    80000bb6:	dd3c                	sw	a5,120(a0)
}
    80000bb8:	60e2                	ld	ra,24(sp)
    80000bba:	6442                	ld	s0,16(sp)
    80000bbc:	64a2                	ld	s1,8(sp)
    80000bbe:	6105                	addi	sp,sp,32
    80000bc0:	8082                	ret
    mycpu()->intena = old;
    80000bc2:	4f5000ef          	jal	800018b6 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000bc6:	8085                	srli	s1,s1,0x1
    80000bc8:	8885                	andi	s1,s1,1
    80000bca:	dd64                	sw	s1,124(a0)
    80000bcc:	b7cd                	j	80000bae <push_off+0x20>

0000000080000bce <acquire>:
{
    80000bce:	1101                	addi	sp,sp,-32
    80000bd0:	ec06                	sd	ra,24(sp)
    80000bd2:	e822                	sd	s0,16(sp)
    80000bd4:	e426                	sd	s1,8(sp)
    80000bd6:	1000                	addi	s0,sp,32
    80000bd8:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000bda:	fb5ff0ef          	jal	80000b8e <push_off>
  if(holding(lk))
    80000bde:	8526                	mv	a0,s1
    80000be0:	f85ff0ef          	jal	80000b64 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000be4:	4705                	li	a4,1
  if(holding(lk))
    80000be6:	e105                	bnez	a0,80000c06 <acquire+0x38>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000be8:	87ba                	mv	a5,a4
    80000bea:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000bee:	2781                	sext.w	a5,a5
    80000bf0:	ffe5                	bnez	a5,80000be8 <acquire+0x1a>
  __sync_synchronize();
    80000bf2:	0330000f          	fence	rw,rw
  lk->cpu = mycpu();
    80000bf6:	4c1000ef          	jal	800018b6 <mycpu>
    80000bfa:	e888                	sd	a0,16(s1)
}
    80000bfc:	60e2                	ld	ra,24(sp)
    80000bfe:	6442                	ld	s0,16(sp)
    80000c00:	64a2                	ld	s1,8(sp)
    80000c02:	6105                	addi	sp,sp,32
    80000c04:	8082                	ret
    panic("acquire");
    80000c06:	00006517          	auipc	a0,0x6
    80000c0a:	44250513          	addi	a0,a0,1090 # 80007048 <etext+0x48>
    80000c0e:	bd3ff0ef          	jal	800007e0 <panic>

0000000080000c12 <pop_off>:

void
pop_off(void)
{
    80000c12:	1141                	addi	sp,sp,-16
    80000c14:	e406                	sd	ra,8(sp)
    80000c16:	e022                	sd	s0,0(sp)
    80000c18:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c1a:	49d000ef          	jal	800018b6 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c1e:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c22:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000c24:	e78d                	bnez	a5,80000c4e <pop_off+0x3c>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000c26:	5d3c                	lw	a5,120(a0)
    80000c28:	02f05963          	blez	a5,80000c5a <pop_off+0x48>
    panic("pop_off");
  c->noff -= 1;
    80000c2c:	37fd                	addiw	a5,a5,-1
    80000c2e:	0007871b          	sext.w	a4,a5
    80000c32:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000c34:	eb09                	bnez	a4,80000c46 <pop_off+0x34>
    80000c36:	5d7c                	lw	a5,124(a0)
    80000c38:	c799                	beqz	a5,80000c46 <pop_off+0x34>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c3a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000c3e:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c42:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000c46:	60a2                	ld	ra,8(sp)
    80000c48:	6402                	ld	s0,0(sp)
    80000c4a:	0141                	addi	sp,sp,16
    80000c4c:	8082                	ret
    panic("pop_off - interruptible");
    80000c4e:	00006517          	auipc	a0,0x6
    80000c52:	40250513          	addi	a0,a0,1026 # 80007050 <etext+0x50>
    80000c56:	b8bff0ef          	jal	800007e0 <panic>
    panic("pop_off");
    80000c5a:	00006517          	auipc	a0,0x6
    80000c5e:	40e50513          	addi	a0,a0,1038 # 80007068 <etext+0x68>
    80000c62:	b7fff0ef          	jal	800007e0 <panic>

0000000080000c66 <release>:
{
    80000c66:	1101                	addi	sp,sp,-32
    80000c68:	ec06                	sd	ra,24(sp)
    80000c6a:	e822                	sd	s0,16(sp)
    80000c6c:	e426                	sd	s1,8(sp)
    80000c6e:	1000                	addi	s0,sp,32
    80000c70:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000c72:	ef3ff0ef          	jal	80000b64 <holding>
    80000c76:	c105                	beqz	a0,80000c96 <release+0x30>
  lk->cpu = 0;
    80000c78:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000c7c:	0330000f          	fence	rw,rw
  __sync_lock_release(&lk->locked);
    80000c80:	0310000f          	fence	rw,w
    80000c84:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000c88:	f8bff0ef          	jal	80000c12 <pop_off>
}
    80000c8c:	60e2                	ld	ra,24(sp)
    80000c8e:	6442                	ld	s0,16(sp)
    80000c90:	64a2                	ld	s1,8(sp)
    80000c92:	6105                	addi	sp,sp,32
    80000c94:	8082                	ret
    panic("release");
    80000c96:	00006517          	auipc	a0,0x6
    80000c9a:	3da50513          	addi	a0,a0,986 # 80007070 <etext+0x70>
    80000c9e:	b43ff0ef          	jal	800007e0 <panic>

0000000080000ca2 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000ca2:	1141                	addi	sp,sp,-16
    80000ca4:	e422                	sd	s0,8(sp)
    80000ca6:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000ca8:	ca19                	beqz	a2,80000cbe <memset+0x1c>
    80000caa:	87aa                	mv	a5,a0
    80000cac:	1602                	slli	a2,a2,0x20
    80000cae:	9201                	srli	a2,a2,0x20
    80000cb0:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000cb4:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000cb8:	0785                	addi	a5,a5,1
    80000cba:	fee79de3          	bne	a5,a4,80000cb4 <memset+0x12>
  }
  return dst;
}
    80000cbe:	6422                	ld	s0,8(sp)
    80000cc0:	0141                	addi	sp,sp,16
    80000cc2:	8082                	ret

0000000080000cc4 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000cc4:	1141                	addi	sp,sp,-16
    80000cc6:	e422                	sd	s0,8(sp)
    80000cc8:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000cca:	ca05                	beqz	a2,80000cfa <memcmp+0x36>
    80000ccc:	fff6069b          	addiw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000cd0:	1682                	slli	a3,a3,0x20
    80000cd2:	9281                	srli	a3,a3,0x20
    80000cd4:	0685                	addi	a3,a3,1
    80000cd6:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000cd8:	00054783          	lbu	a5,0(a0)
    80000cdc:	0005c703          	lbu	a4,0(a1)
    80000ce0:	00e79863          	bne	a5,a4,80000cf0 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000ce4:	0505                	addi	a0,a0,1
    80000ce6:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000ce8:	fed518e3          	bne	a0,a3,80000cd8 <memcmp+0x14>
  }

  return 0;
    80000cec:	4501                	li	a0,0
    80000cee:	a019                	j	80000cf4 <memcmp+0x30>
      return *s1 - *s2;
    80000cf0:	40e7853b          	subw	a0,a5,a4
}
    80000cf4:	6422                	ld	s0,8(sp)
    80000cf6:	0141                	addi	sp,sp,16
    80000cf8:	8082                	ret
  return 0;
    80000cfa:	4501                	li	a0,0
    80000cfc:	bfe5                	j	80000cf4 <memcmp+0x30>

0000000080000cfe <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000cfe:	1141                	addi	sp,sp,-16
    80000d00:	e422                	sd	s0,8(sp)
    80000d02:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000d04:	c205                	beqz	a2,80000d24 <memmove+0x26>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000d06:	02a5e263          	bltu	a1,a0,80000d2a <memmove+0x2c>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000d0a:	1602                	slli	a2,a2,0x20
    80000d0c:	9201                	srli	a2,a2,0x20
    80000d0e:	00c587b3          	add	a5,a1,a2
{
    80000d12:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d14:	0585                	addi	a1,a1,1
    80000d16:	0705                	addi	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffdab81>
    80000d18:	fff5c683          	lbu	a3,-1(a1)
    80000d1c:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000d20:	feb79ae3          	bne	a5,a1,80000d14 <memmove+0x16>

  return dst;
}
    80000d24:	6422                	ld	s0,8(sp)
    80000d26:	0141                	addi	sp,sp,16
    80000d28:	8082                	ret
  if(s < d && s + n > d){
    80000d2a:	02061693          	slli	a3,a2,0x20
    80000d2e:	9281                	srli	a3,a3,0x20
    80000d30:	00d58733          	add	a4,a1,a3
    80000d34:	fce57be3          	bgeu	a0,a4,80000d0a <memmove+0xc>
    d += n;
    80000d38:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000d3a:	fff6079b          	addiw	a5,a2,-1
    80000d3e:	1782                	slli	a5,a5,0x20
    80000d40:	9381                	srli	a5,a5,0x20
    80000d42:	fff7c793          	not	a5,a5
    80000d46:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000d48:	177d                	addi	a4,a4,-1
    80000d4a:	16fd                	addi	a3,a3,-1
    80000d4c:	00074603          	lbu	a2,0(a4)
    80000d50:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000d54:	fef71ae3          	bne	a4,a5,80000d48 <memmove+0x4a>
    80000d58:	b7f1                	j	80000d24 <memmove+0x26>

0000000080000d5a <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000d5a:	1141                	addi	sp,sp,-16
    80000d5c:	e406                	sd	ra,8(sp)
    80000d5e:	e022                	sd	s0,0(sp)
    80000d60:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000d62:	f9dff0ef          	jal	80000cfe <memmove>
}
    80000d66:	60a2                	ld	ra,8(sp)
    80000d68:	6402                	ld	s0,0(sp)
    80000d6a:	0141                	addi	sp,sp,16
    80000d6c:	8082                	ret

0000000080000d6e <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000d6e:	1141                	addi	sp,sp,-16
    80000d70:	e422                	sd	s0,8(sp)
    80000d72:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000d74:	ce11                	beqz	a2,80000d90 <strncmp+0x22>
    80000d76:	00054783          	lbu	a5,0(a0)
    80000d7a:	cf89                	beqz	a5,80000d94 <strncmp+0x26>
    80000d7c:	0005c703          	lbu	a4,0(a1)
    80000d80:	00f71a63          	bne	a4,a5,80000d94 <strncmp+0x26>
    n--, p++, q++;
    80000d84:	367d                	addiw	a2,a2,-1
    80000d86:	0505                	addi	a0,a0,1
    80000d88:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000d8a:	f675                	bnez	a2,80000d76 <strncmp+0x8>
  if(n == 0)
    return 0;
    80000d8c:	4501                	li	a0,0
    80000d8e:	a801                	j	80000d9e <strncmp+0x30>
    80000d90:	4501                	li	a0,0
    80000d92:	a031                	j	80000d9e <strncmp+0x30>
  return (uchar)*p - (uchar)*q;
    80000d94:	00054503          	lbu	a0,0(a0)
    80000d98:	0005c783          	lbu	a5,0(a1)
    80000d9c:	9d1d                	subw	a0,a0,a5
}
    80000d9e:	6422                	ld	s0,8(sp)
    80000da0:	0141                	addi	sp,sp,16
    80000da2:	8082                	ret

0000000080000da4 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000da4:	1141                	addi	sp,sp,-16
    80000da6:	e422                	sd	s0,8(sp)
    80000da8:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000daa:	87aa                	mv	a5,a0
    80000dac:	86b2                	mv	a3,a2
    80000dae:	367d                	addiw	a2,a2,-1
    80000db0:	02d05563          	blez	a3,80000dda <strncpy+0x36>
    80000db4:	0785                	addi	a5,a5,1
    80000db6:	0005c703          	lbu	a4,0(a1)
    80000dba:	fee78fa3          	sb	a4,-1(a5)
    80000dbe:	0585                	addi	a1,a1,1
    80000dc0:	f775                	bnez	a4,80000dac <strncpy+0x8>
    ;
  while(n-- > 0)
    80000dc2:	873e                	mv	a4,a5
    80000dc4:	9fb5                	addw	a5,a5,a3
    80000dc6:	37fd                	addiw	a5,a5,-1
    80000dc8:	00c05963          	blez	a2,80000dda <strncpy+0x36>
    *s++ = 0;
    80000dcc:	0705                	addi	a4,a4,1
    80000dce:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000dd2:	40e786bb          	subw	a3,a5,a4
    80000dd6:	fed04be3          	bgtz	a3,80000dcc <strncpy+0x28>
  return os;
}
    80000dda:	6422                	ld	s0,8(sp)
    80000ddc:	0141                	addi	sp,sp,16
    80000dde:	8082                	ret

0000000080000de0 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000de0:	1141                	addi	sp,sp,-16
    80000de2:	e422                	sd	s0,8(sp)
    80000de4:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000de6:	02c05363          	blez	a2,80000e0c <safestrcpy+0x2c>
    80000dea:	fff6069b          	addiw	a3,a2,-1
    80000dee:	1682                	slli	a3,a3,0x20
    80000df0:	9281                	srli	a3,a3,0x20
    80000df2:	96ae                	add	a3,a3,a1
    80000df4:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000df6:	00d58963          	beq	a1,a3,80000e08 <safestrcpy+0x28>
    80000dfa:	0585                	addi	a1,a1,1
    80000dfc:	0785                	addi	a5,a5,1
    80000dfe:	fff5c703          	lbu	a4,-1(a1)
    80000e02:	fee78fa3          	sb	a4,-1(a5)
    80000e06:	fb65                	bnez	a4,80000df6 <safestrcpy+0x16>
    ;
  *s = 0;
    80000e08:	00078023          	sb	zero,0(a5)
  return os;
}
    80000e0c:	6422                	ld	s0,8(sp)
    80000e0e:	0141                	addi	sp,sp,16
    80000e10:	8082                	ret

0000000080000e12 <strlen>:

int
strlen(const char *s)
{
    80000e12:	1141                	addi	sp,sp,-16
    80000e14:	e422                	sd	s0,8(sp)
    80000e16:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000e18:	00054783          	lbu	a5,0(a0)
    80000e1c:	cf91                	beqz	a5,80000e38 <strlen+0x26>
    80000e1e:	0505                	addi	a0,a0,1
    80000e20:	87aa                	mv	a5,a0
    80000e22:	86be                	mv	a3,a5
    80000e24:	0785                	addi	a5,a5,1
    80000e26:	fff7c703          	lbu	a4,-1(a5)
    80000e2a:	ff65                	bnez	a4,80000e22 <strlen+0x10>
    80000e2c:	40a6853b          	subw	a0,a3,a0
    80000e30:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    80000e32:	6422                	ld	s0,8(sp)
    80000e34:	0141                	addi	sp,sp,16
    80000e36:	8082                	ret
  for(n = 0; s[n]; n++)
    80000e38:	4501                	li	a0,0
    80000e3a:	bfe5                	j	80000e32 <strlen+0x20>

0000000080000e3c <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000e3c:	1141                	addi	sp,sp,-16
    80000e3e:	e406                	sd	ra,8(sp)
    80000e40:	e022                	sd	s0,0(sp)
    80000e42:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80000e44:	263000ef          	jal	800018a6 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000e48:	00009717          	auipc	a4,0x9
    80000e4c:	4e870713          	addi	a4,a4,1256 # 8000a330 <started>
  if(cpuid() == 0){
    80000e50:	c51d                	beqz	a0,80000e7e <main+0x42>
    while(started == 0)
    80000e52:	431c                	lw	a5,0(a4)
    80000e54:	2781                	sext.w	a5,a5
    80000e56:	dff5                	beqz	a5,80000e52 <main+0x16>
      ;
    __sync_synchronize();
    80000e58:	0330000f          	fence	rw,rw
    printf("hart %d starting\n", cpuid());
    80000e5c:	24b000ef          	jal	800018a6 <cpuid>
    80000e60:	85aa                	mv	a1,a0
    80000e62:	00006517          	auipc	a0,0x6
    80000e66:	23650513          	addi	a0,a0,566 # 80007098 <etext+0x98>
    80000e6a:	e90ff0ef          	jal	800004fa <printf>
    kvminithart();    // turn on paging
    80000e6e:	084000ef          	jal	80000ef2 <kvminithart>
    trapinithart();   // install kernel trap vector
    80000e72:	742010ef          	jal	800025b4 <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000e76:	033040ef          	jal	800056a8 <plicinithart>
  }

  scheduler();        
    80000e7a:	7ab000ef          	jal	80001e24 <scheduler>
    consoleinit();
    80000e7e:	da6ff0ef          	jal	80000424 <consoleinit>
    printfinit();
    80000e82:	99bff0ef          	jal	8000081c <printfinit>
    printf("\n");
    80000e86:	00006517          	auipc	a0,0x6
    80000e8a:	1f250513          	addi	a0,a0,498 # 80007078 <etext+0x78>
    80000e8e:	e6cff0ef          	jal	800004fa <printf>
    printf("xv6 kernel is booting\n");
    80000e92:	00006517          	auipc	a0,0x6
    80000e96:	1ee50513          	addi	a0,a0,494 # 80007080 <etext+0x80>
    80000e9a:	e60ff0ef          	jal	800004fa <printf>
    printf("\n");
    80000e9e:	00006517          	auipc	a0,0x6
    80000ea2:	1da50513          	addi	a0,a0,474 # 80007078 <etext+0x78>
    80000ea6:	e54ff0ef          	jal	800004fa <printf>
    kinit();         // physical page allocator
    80000eaa:	c21ff0ef          	jal	80000aca <kinit>
    kvminit();       // create kernel page table
    80000eae:	2ce000ef          	jal	8000117c <kvminit>
    kvminithart();   // turn on paging
    80000eb2:	040000ef          	jal	80000ef2 <kvminithart>
    procinit();      // process table
    80000eb6:	13b000ef          	jal	800017f0 <procinit>
    trapinit();      // trap vectors
    80000eba:	6d6010ef          	jal	80002590 <trapinit>
    trapinithart();  // install kernel trap vector
    80000ebe:	6f6010ef          	jal	800025b4 <trapinithart>
    plicinit();      // set up interrupt controller
    80000ec2:	7cc040ef          	jal	8000568e <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000ec6:	7e2040ef          	jal	800056a8 <plicinithart>
    binit();         // buffer cache
    80000eca:	6a3010ef          	jal	80002d6c <binit>
    iinit();         // inode table
    80000ece:	428020ef          	jal	800032f6 <iinit>
    fileinit();      // file table
    80000ed2:	31a030ef          	jal	800041ec <fileinit>
    readcount_init();// read count tracking
    80000ed6:	2cd010ef          	jal	800029a2 <readcount_init>
    virtio_disk_init(); // emulated hard disk
    80000eda:	0bf040ef          	jal	80005798 <virtio_disk_init>
    userinit();      // first user process
    80000ede:	5ad000ef          	jal	80001c8a <userinit>
    __sync_synchronize();
    80000ee2:	0330000f          	fence	rw,rw
    started = 1;
    80000ee6:	4785                	li	a5,1
    80000ee8:	00009717          	auipc	a4,0x9
    80000eec:	44f72423          	sw	a5,1096(a4) # 8000a330 <started>
    80000ef0:	b769                	j	80000e7a <main+0x3e>

0000000080000ef2 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000ef2:	1141                	addi	sp,sp,-16
    80000ef4:	e422                	sd	s0,8(sp)
    80000ef6:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000ef8:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000efc:	00009797          	auipc	a5,0x9
    80000f00:	43c7b783          	ld	a5,1084(a5) # 8000a338 <kernel_pagetable>
    80000f04:	83b1                	srli	a5,a5,0xc
    80000f06:	577d                	li	a4,-1
    80000f08:	177e                	slli	a4,a4,0x3f
    80000f0a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80000f0c:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80000f10:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000f14:	6422                	ld	s0,8(sp)
    80000f16:	0141                	addi	sp,sp,16
    80000f18:	8082                	ret

0000000080000f1a <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000f1a:	7139                	addi	sp,sp,-64
    80000f1c:	fc06                	sd	ra,56(sp)
    80000f1e:	f822                	sd	s0,48(sp)
    80000f20:	f426                	sd	s1,40(sp)
    80000f22:	f04a                	sd	s2,32(sp)
    80000f24:	ec4e                	sd	s3,24(sp)
    80000f26:	e852                	sd	s4,16(sp)
    80000f28:	e456                	sd	s5,8(sp)
    80000f2a:	e05a                	sd	s6,0(sp)
    80000f2c:	0080                	addi	s0,sp,64
    80000f2e:	84aa                	mv	s1,a0
    80000f30:	89ae                	mv	s3,a1
    80000f32:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    80000f34:	57fd                	li	a5,-1
    80000f36:	83e9                	srli	a5,a5,0x1a
    80000f38:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80000f3a:	4b31                	li	s6,12
  if(va >= MAXVA)
    80000f3c:	02b7fc63          	bgeu	a5,a1,80000f74 <walk+0x5a>
    panic("walk");
    80000f40:	00006517          	auipc	a0,0x6
    80000f44:	17050513          	addi	a0,a0,368 # 800070b0 <etext+0xb0>
    80000f48:	899ff0ef          	jal	800007e0 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80000f4c:	060a8263          	beqz	s5,80000fb0 <walk+0x96>
    80000f50:	bafff0ef          	jal	80000afe <kalloc>
    80000f54:	84aa                	mv	s1,a0
    80000f56:	c139                	beqz	a0,80000f9c <walk+0x82>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80000f58:	6605                	lui	a2,0x1
    80000f5a:	4581                	li	a1,0
    80000f5c:	d47ff0ef          	jal	80000ca2 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80000f60:	00c4d793          	srli	a5,s1,0xc
    80000f64:	07aa                	slli	a5,a5,0xa
    80000f66:	0017e793          	ori	a5,a5,1
    80000f6a:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    80000f6e:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffdab77>
    80000f70:	036a0063          	beq	s4,s6,80000f90 <walk+0x76>
    pte_t *pte = &pagetable[PX(level, va)];
    80000f74:	0149d933          	srl	s2,s3,s4
    80000f78:	1ff97913          	andi	s2,s2,511
    80000f7c:	090e                	slli	s2,s2,0x3
    80000f7e:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80000f80:	00093483          	ld	s1,0(s2)
    80000f84:	0014f793          	andi	a5,s1,1
    80000f88:	d3f1                	beqz	a5,80000f4c <walk+0x32>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000f8a:	80a9                	srli	s1,s1,0xa
    80000f8c:	04b2                	slli	s1,s1,0xc
    80000f8e:	b7c5                	j	80000f6e <walk+0x54>
    }
  }
  return &pagetable[PX(0, va)];
    80000f90:	00c9d513          	srli	a0,s3,0xc
    80000f94:	1ff57513          	andi	a0,a0,511
    80000f98:	050e                	slli	a0,a0,0x3
    80000f9a:	9526                	add	a0,a0,s1
}
    80000f9c:	70e2                	ld	ra,56(sp)
    80000f9e:	7442                	ld	s0,48(sp)
    80000fa0:	74a2                	ld	s1,40(sp)
    80000fa2:	7902                	ld	s2,32(sp)
    80000fa4:	69e2                	ld	s3,24(sp)
    80000fa6:	6a42                	ld	s4,16(sp)
    80000fa8:	6aa2                	ld	s5,8(sp)
    80000faa:	6b02                	ld	s6,0(sp)
    80000fac:	6121                	addi	sp,sp,64
    80000fae:	8082                	ret
        return 0;
    80000fb0:	4501                	li	a0,0
    80000fb2:	b7ed                	j	80000f9c <walk+0x82>

0000000080000fb4 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    80000fb4:	57fd                	li	a5,-1
    80000fb6:	83e9                	srli	a5,a5,0x1a
    80000fb8:	00b7f463          	bgeu	a5,a1,80000fc0 <walkaddr+0xc>
    return 0;
    80000fbc:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80000fbe:	8082                	ret
{
    80000fc0:	1141                	addi	sp,sp,-16
    80000fc2:	e406                	sd	ra,8(sp)
    80000fc4:	e022                	sd	s0,0(sp)
    80000fc6:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80000fc8:	4601                	li	a2,0
    80000fca:	f51ff0ef          	jal	80000f1a <walk>
  if(pte == 0)
    80000fce:	c105                	beqz	a0,80000fee <walkaddr+0x3a>
  if((*pte & PTE_V) == 0)
    80000fd0:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    80000fd2:	0117f693          	andi	a3,a5,17
    80000fd6:	4745                	li	a4,17
    return 0;
    80000fd8:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    80000fda:	00e68663          	beq	a3,a4,80000fe6 <walkaddr+0x32>
}
    80000fde:	60a2                	ld	ra,8(sp)
    80000fe0:	6402                	ld	s0,0(sp)
    80000fe2:	0141                	addi	sp,sp,16
    80000fe4:	8082                	ret
  pa = PTE2PA(*pte);
    80000fe6:	83a9                	srli	a5,a5,0xa
    80000fe8:	00c79513          	slli	a0,a5,0xc
  return pa;
    80000fec:	bfcd                	j	80000fde <walkaddr+0x2a>
    return 0;
    80000fee:	4501                	li	a0,0
    80000ff0:	b7fd                	j	80000fde <walkaddr+0x2a>

0000000080000ff2 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80000ff2:	715d                	addi	sp,sp,-80
    80000ff4:	e486                	sd	ra,72(sp)
    80000ff6:	e0a2                	sd	s0,64(sp)
    80000ff8:	fc26                	sd	s1,56(sp)
    80000ffa:	f84a                	sd	s2,48(sp)
    80000ffc:	f44e                	sd	s3,40(sp)
    80000ffe:	f052                	sd	s4,32(sp)
    80001000:	ec56                	sd	s5,24(sp)
    80001002:	e85a                	sd	s6,16(sp)
    80001004:	e45e                	sd	s7,8(sp)
    80001006:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80001008:	03459793          	slli	a5,a1,0x34
    8000100c:	e7a9                	bnez	a5,80001056 <mappages+0x64>
    8000100e:	8aaa                	mv	s5,a0
    80001010:	8b3a                	mv	s6,a4
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    80001012:	03461793          	slli	a5,a2,0x34
    80001016:	e7b1                	bnez	a5,80001062 <mappages+0x70>
    panic("mappages: size not aligned");

  if(size == 0)
    80001018:	ca39                	beqz	a2,8000106e <mappages+0x7c>
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
    8000101a:	77fd                	lui	a5,0xfffff
    8000101c:	963e                	add	a2,a2,a5
    8000101e:	00b609b3          	add	s3,a2,a1
  a = va;
    80001022:	892e                	mv	s2,a1
    80001024:	40b68a33          	sub	s4,a3,a1
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    80001028:	6b85                	lui	s7,0x1
    8000102a:	014904b3          	add	s1,s2,s4
    if((pte = walk(pagetable, a, 1)) == 0)
    8000102e:	4605                	li	a2,1
    80001030:	85ca                	mv	a1,s2
    80001032:	8556                	mv	a0,s5
    80001034:	ee7ff0ef          	jal	80000f1a <walk>
    80001038:	c539                	beqz	a0,80001086 <mappages+0x94>
    if(*pte & PTE_V)
    8000103a:	611c                	ld	a5,0(a0)
    8000103c:	8b85                	andi	a5,a5,1
    8000103e:	ef95                	bnez	a5,8000107a <mappages+0x88>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80001040:	80b1                	srli	s1,s1,0xc
    80001042:	04aa                	slli	s1,s1,0xa
    80001044:	0164e4b3          	or	s1,s1,s6
    80001048:	0014e493          	ori	s1,s1,1
    8000104c:	e104                	sd	s1,0(a0)
    if(a == last)
    8000104e:	05390863          	beq	s2,s3,8000109e <mappages+0xac>
    a += PGSIZE;
    80001052:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    80001054:	bfd9                	j	8000102a <mappages+0x38>
    panic("mappages: va not aligned");
    80001056:	00006517          	auipc	a0,0x6
    8000105a:	06250513          	addi	a0,a0,98 # 800070b8 <etext+0xb8>
    8000105e:	f82ff0ef          	jal	800007e0 <panic>
    panic("mappages: size not aligned");
    80001062:	00006517          	auipc	a0,0x6
    80001066:	07650513          	addi	a0,a0,118 # 800070d8 <etext+0xd8>
    8000106a:	f76ff0ef          	jal	800007e0 <panic>
    panic("mappages: size");
    8000106e:	00006517          	auipc	a0,0x6
    80001072:	08a50513          	addi	a0,a0,138 # 800070f8 <etext+0xf8>
    80001076:	f6aff0ef          	jal	800007e0 <panic>
      panic("mappages: remap");
    8000107a:	00006517          	auipc	a0,0x6
    8000107e:	08e50513          	addi	a0,a0,142 # 80007108 <etext+0x108>
    80001082:	f5eff0ef          	jal	800007e0 <panic>
      return -1;
    80001086:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001088:	60a6                	ld	ra,72(sp)
    8000108a:	6406                	ld	s0,64(sp)
    8000108c:	74e2                	ld	s1,56(sp)
    8000108e:	7942                	ld	s2,48(sp)
    80001090:	79a2                	ld	s3,40(sp)
    80001092:	7a02                	ld	s4,32(sp)
    80001094:	6ae2                	ld	s5,24(sp)
    80001096:	6b42                	ld	s6,16(sp)
    80001098:	6ba2                	ld	s7,8(sp)
    8000109a:	6161                	addi	sp,sp,80
    8000109c:	8082                	ret
  return 0;
    8000109e:	4501                	li	a0,0
    800010a0:	b7e5                	j	80001088 <mappages+0x96>

00000000800010a2 <kvmmap>:
{
    800010a2:	1141                	addi	sp,sp,-16
    800010a4:	e406                	sd	ra,8(sp)
    800010a6:	e022                	sd	s0,0(sp)
    800010a8:	0800                	addi	s0,sp,16
    800010aa:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    800010ac:	86b2                	mv	a3,a2
    800010ae:	863e                	mv	a2,a5
    800010b0:	f43ff0ef          	jal	80000ff2 <mappages>
    800010b4:	e509                	bnez	a0,800010be <kvmmap+0x1c>
}
    800010b6:	60a2                	ld	ra,8(sp)
    800010b8:	6402                	ld	s0,0(sp)
    800010ba:	0141                	addi	sp,sp,16
    800010bc:	8082                	ret
    panic("kvmmap");
    800010be:	00006517          	auipc	a0,0x6
    800010c2:	05a50513          	addi	a0,a0,90 # 80007118 <etext+0x118>
    800010c6:	f1aff0ef          	jal	800007e0 <panic>

00000000800010ca <kvmmake>:
{
    800010ca:	1101                	addi	sp,sp,-32
    800010cc:	ec06                	sd	ra,24(sp)
    800010ce:	e822                	sd	s0,16(sp)
    800010d0:	e426                	sd	s1,8(sp)
    800010d2:	e04a                	sd	s2,0(sp)
    800010d4:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    800010d6:	a29ff0ef          	jal	80000afe <kalloc>
    800010da:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800010dc:	6605                	lui	a2,0x1
    800010de:	4581                	li	a1,0
    800010e0:	bc3ff0ef          	jal	80000ca2 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800010e4:	4719                	li	a4,6
    800010e6:	6685                	lui	a3,0x1
    800010e8:	10000637          	lui	a2,0x10000
    800010ec:	100005b7          	lui	a1,0x10000
    800010f0:	8526                	mv	a0,s1
    800010f2:	fb1ff0ef          	jal	800010a2 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800010f6:	4719                	li	a4,6
    800010f8:	6685                	lui	a3,0x1
    800010fa:	10001637          	lui	a2,0x10001
    800010fe:	100015b7          	lui	a1,0x10001
    80001102:	8526                	mv	a0,s1
    80001104:	f9fff0ef          	jal	800010a2 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    80001108:	4719                	li	a4,6
    8000110a:	040006b7          	lui	a3,0x4000
    8000110e:	0c000637          	lui	a2,0xc000
    80001112:	0c0005b7          	lui	a1,0xc000
    80001116:	8526                	mv	a0,s1
    80001118:	f8bff0ef          	jal	800010a2 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    8000111c:	00006917          	auipc	s2,0x6
    80001120:	ee490913          	addi	s2,s2,-284 # 80007000 <etext>
    80001124:	4729                	li	a4,10
    80001126:	80006697          	auipc	a3,0x80006
    8000112a:	eda68693          	addi	a3,a3,-294 # 7000 <_entry-0x7fff9000>
    8000112e:	4605                	li	a2,1
    80001130:	067e                	slli	a2,a2,0x1f
    80001132:	85b2                	mv	a1,a2
    80001134:	8526                	mv	a0,s1
    80001136:	f6dff0ef          	jal	800010a2 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    8000113a:	46c5                	li	a3,17
    8000113c:	06ee                	slli	a3,a3,0x1b
    8000113e:	4719                	li	a4,6
    80001140:	412686b3          	sub	a3,a3,s2
    80001144:	864a                	mv	a2,s2
    80001146:	85ca                	mv	a1,s2
    80001148:	8526                	mv	a0,s1
    8000114a:	f59ff0ef          	jal	800010a2 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    8000114e:	4729                	li	a4,10
    80001150:	6685                	lui	a3,0x1
    80001152:	00005617          	auipc	a2,0x5
    80001156:	eae60613          	addi	a2,a2,-338 # 80006000 <_trampoline>
    8000115a:	040005b7          	lui	a1,0x4000
    8000115e:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001160:	05b2                	slli	a1,a1,0xc
    80001162:	8526                	mv	a0,s1
    80001164:	f3fff0ef          	jal	800010a2 <kvmmap>
  proc_mapstacks(kpgtbl);
    80001168:	8526                	mv	a0,s1
    8000116a:	5ee000ef          	jal	80001758 <proc_mapstacks>
}
    8000116e:	8526                	mv	a0,s1
    80001170:	60e2                	ld	ra,24(sp)
    80001172:	6442                	ld	s0,16(sp)
    80001174:	64a2                	ld	s1,8(sp)
    80001176:	6902                	ld	s2,0(sp)
    80001178:	6105                	addi	sp,sp,32
    8000117a:	8082                	ret

000000008000117c <kvminit>:
{
    8000117c:	1141                	addi	sp,sp,-16
    8000117e:	e406                	sd	ra,8(sp)
    80001180:	e022                	sd	s0,0(sp)
    80001182:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    80001184:	f47ff0ef          	jal	800010ca <kvmmake>
    80001188:	00009797          	auipc	a5,0x9
    8000118c:	1aa7b823          	sd	a0,432(a5) # 8000a338 <kernel_pagetable>
}
    80001190:	60a2                	ld	ra,8(sp)
    80001192:	6402                	ld	s0,0(sp)
    80001194:	0141                	addi	sp,sp,16
    80001196:	8082                	ret

0000000080001198 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001198:	1101                	addi	sp,sp,-32
    8000119a:	ec06                	sd	ra,24(sp)
    8000119c:	e822                	sd	s0,16(sp)
    8000119e:	e426                	sd	s1,8(sp)
    800011a0:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    800011a2:	95dff0ef          	jal	80000afe <kalloc>
    800011a6:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800011a8:	c509                	beqz	a0,800011b2 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    800011aa:	6605                	lui	a2,0x1
    800011ac:	4581                	li	a1,0
    800011ae:	af5ff0ef          	jal	80000ca2 <memset>
  return pagetable;
}
    800011b2:	8526                	mv	a0,s1
    800011b4:	60e2                	ld	ra,24(sp)
    800011b6:	6442                	ld	s0,16(sp)
    800011b8:	64a2                	ld	s1,8(sp)
    800011ba:	6105                	addi	sp,sp,32
    800011bc:	8082                	ret

00000000800011be <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800011be:	7139                	addi	sp,sp,-64
    800011c0:	fc06                	sd	ra,56(sp)
    800011c2:	f822                	sd	s0,48(sp)
    800011c4:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    800011c6:	03459793          	slli	a5,a1,0x34
    800011ca:	e38d                	bnez	a5,800011ec <uvmunmap+0x2e>
    800011cc:	f04a                	sd	s2,32(sp)
    800011ce:	ec4e                	sd	s3,24(sp)
    800011d0:	e852                	sd	s4,16(sp)
    800011d2:	e456                	sd	s5,8(sp)
    800011d4:	e05a                	sd	s6,0(sp)
    800011d6:	8a2a                	mv	s4,a0
    800011d8:	892e                	mv	s2,a1
    800011da:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800011dc:	0632                	slli	a2,a2,0xc
    800011de:	00b609b3          	add	s3,a2,a1
    800011e2:	6b05                	lui	s6,0x1
    800011e4:	0535f963          	bgeu	a1,s3,80001236 <uvmunmap+0x78>
    800011e8:	f426                	sd	s1,40(sp)
    800011ea:	a015                	j	8000120e <uvmunmap+0x50>
    800011ec:	f426                	sd	s1,40(sp)
    800011ee:	f04a                	sd	s2,32(sp)
    800011f0:	ec4e                	sd	s3,24(sp)
    800011f2:	e852                	sd	s4,16(sp)
    800011f4:	e456                	sd	s5,8(sp)
    800011f6:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    800011f8:	00006517          	auipc	a0,0x6
    800011fc:	f2850513          	addi	a0,a0,-216 # 80007120 <etext+0x120>
    80001200:	de0ff0ef          	jal	800007e0 <panic>
      continue;
    if(do_free){
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
    80001204:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001208:	995a                	add	s2,s2,s6
    8000120a:	03397563          	bgeu	s2,s3,80001234 <uvmunmap+0x76>
    if((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    8000120e:	4601                	li	a2,0
    80001210:	85ca                	mv	a1,s2
    80001212:	8552                	mv	a0,s4
    80001214:	d07ff0ef          	jal	80000f1a <walk>
    80001218:	84aa                	mv	s1,a0
    8000121a:	d57d                	beqz	a0,80001208 <uvmunmap+0x4a>
    if((*pte & PTE_V) == 0)  // has physical page been allocated?
    8000121c:	611c                	ld	a5,0(a0)
    8000121e:	0017f713          	andi	a4,a5,1
    80001222:	d37d                	beqz	a4,80001208 <uvmunmap+0x4a>
    if(do_free){
    80001224:	fe0a80e3          	beqz	s5,80001204 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    80001228:	83a9                	srli	a5,a5,0xa
      kfree((void*)pa);
    8000122a:	00c79513          	slli	a0,a5,0xc
    8000122e:	feeff0ef          	jal	80000a1c <kfree>
    80001232:	bfc9                	j	80001204 <uvmunmap+0x46>
    80001234:	74a2                	ld	s1,40(sp)
    80001236:	7902                	ld	s2,32(sp)
    80001238:	69e2                	ld	s3,24(sp)
    8000123a:	6a42                	ld	s4,16(sp)
    8000123c:	6aa2                	ld	s5,8(sp)
    8000123e:	6b02                	ld	s6,0(sp)
  }
}
    80001240:	70e2                	ld	ra,56(sp)
    80001242:	7442                	ld	s0,48(sp)
    80001244:	6121                	addi	sp,sp,64
    80001246:	8082                	ret

0000000080001248 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    80001248:	1101                	addi	sp,sp,-32
    8000124a:	ec06                	sd	ra,24(sp)
    8000124c:	e822                	sd	s0,16(sp)
    8000124e:	e426                	sd	s1,8(sp)
    80001250:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    80001252:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    80001254:	00b67d63          	bgeu	a2,a1,8000126e <uvmdealloc+0x26>
    80001258:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    8000125a:	6785                	lui	a5,0x1
    8000125c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000125e:	00f60733          	add	a4,a2,a5
    80001262:	76fd                	lui	a3,0xfffff
    80001264:	8f75                	and	a4,a4,a3
    80001266:	97ae                	add	a5,a5,a1
    80001268:	8ff5                	and	a5,a5,a3
    8000126a:	00f76863          	bltu	a4,a5,8000127a <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    8000126e:	8526                	mv	a0,s1
    80001270:	60e2                	ld	ra,24(sp)
    80001272:	6442                	ld	s0,16(sp)
    80001274:	64a2                	ld	s1,8(sp)
    80001276:	6105                	addi	sp,sp,32
    80001278:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    8000127a:	8f99                	sub	a5,a5,a4
    8000127c:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    8000127e:	4685                	li	a3,1
    80001280:	0007861b          	sext.w	a2,a5
    80001284:	85ba                	mv	a1,a4
    80001286:	f39ff0ef          	jal	800011be <uvmunmap>
    8000128a:	b7d5                	j	8000126e <uvmdealloc+0x26>

000000008000128c <uvmalloc>:
  if(newsz < oldsz)
    8000128c:	08b66f63          	bltu	a2,a1,8000132a <uvmalloc+0x9e>
{
    80001290:	7139                	addi	sp,sp,-64
    80001292:	fc06                	sd	ra,56(sp)
    80001294:	f822                	sd	s0,48(sp)
    80001296:	ec4e                	sd	s3,24(sp)
    80001298:	e852                	sd	s4,16(sp)
    8000129a:	e456                	sd	s5,8(sp)
    8000129c:	0080                	addi	s0,sp,64
    8000129e:	8aaa                	mv	s5,a0
    800012a0:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    800012a2:	6785                	lui	a5,0x1
    800012a4:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800012a6:	95be                	add	a1,a1,a5
    800012a8:	77fd                	lui	a5,0xfffff
    800012aa:	00f5f9b3          	and	s3,a1,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    800012ae:	08c9f063          	bgeu	s3,a2,8000132e <uvmalloc+0xa2>
    800012b2:	f426                	sd	s1,40(sp)
    800012b4:	f04a                	sd	s2,32(sp)
    800012b6:	e05a                	sd	s6,0(sp)
    800012b8:	894e                	mv	s2,s3
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    800012ba:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    800012be:	841ff0ef          	jal	80000afe <kalloc>
    800012c2:	84aa                	mv	s1,a0
    if(mem == 0){
    800012c4:	c515                	beqz	a0,800012f0 <uvmalloc+0x64>
    memset(mem, 0, PGSIZE);
    800012c6:	6605                	lui	a2,0x1
    800012c8:	4581                	li	a1,0
    800012ca:	9d9ff0ef          	jal	80000ca2 <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    800012ce:	875a                	mv	a4,s6
    800012d0:	86a6                	mv	a3,s1
    800012d2:	6605                	lui	a2,0x1
    800012d4:	85ca                	mv	a1,s2
    800012d6:	8556                	mv	a0,s5
    800012d8:	d1bff0ef          	jal	80000ff2 <mappages>
    800012dc:	e915                	bnez	a0,80001310 <uvmalloc+0x84>
  for(a = oldsz; a < newsz; a += PGSIZE){
    800012de:	6785                	lui	a5,0x1
    800012e0:	993e                	add	s2,s2,a5
    800012e2:	fd496ee3          	bltu	s2,s4,800012be <uvmalloc+0x32>
  return newsz;
    800012e6:	8552                	mv	a0,s4
    800012e8:	74a2                	ld	s1,40(sp)
    800012ea:	7902                	ld	s2,32(sp)
    800012ec:	6b02                	ld	s6,0(sp)
    800012ee:	a811                	j	80001302 <uvmalloc+0x76>
      uvmdealloc(pagetable, a, oldsz);
    800012f0:	864e                	mv	a2,s3
    800012f2:	85ca                	mv	a1,s2
    800012f4:	8556                	mv	a0,s5
    800012f6:	f53ff0ef          	jal	80001248 <uvmdealloc>
      return 0;
    800012fa:	4501                	li	a0,0
    800012fc:	74a2                	ld	s1,40(sp)
    800012fe:	7902                	ld	s2,32(sp)
    80001300:	6b02                	ld	s6,0(sp)
}
    80001302:	70e2                	ld	ra,56(sp)
    80001304:	7442                	ld	s0,48(sp)
    80001306:	69e2                	ld	s3,24(sp)
    80001308:	6a42                	ld	s4,16(sp)
    8000130a:	6aa2                	ld	s5,8(sp)
    8000130c:	6121                	addi	sp,sp,64
    8000130e:	8082                	ret
      kfree(mem);
    80001310:	8526                	mv	a0,s1
    80001312:	f0aff0ef          	jal	80000a1c <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001316:	864e                	mv	a2,s3
    80001318:	85ca                	mv	a1,s2
    8000131a:	8556                	mv	a0,s5
    8000131c:	f2dff0ef          	jal	80001248 <uvmdealloc>
      return 0;
    80001320:	4501                	li	a0,0
    80001322:	74a2                	ld	s1,40(sp)
    80001324:	7902                	ld	s2,32(sp)
    80001326:	6b02                	ld	s6,0(sp)
    80001328:	bfe9                	j	80001302 <uvmalloc+0x76>
    return oldsz;
    8000132a:	852e                	mv	a0,a1
}
    8000132c:	8082                	ret
  return newsz;
    8000132e:	8532                	mv	a0,a2
    80001330:	bfc9                	j	80001302 <uvmalloc+0x76>

0000000080001332 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    80001332:	7179                	addi	sp,sp,-48
    80001334:	f406                	sd	ra,40(sp)
    80001336:	f022                	sd	s0,32(sp)
    80001338:	ec26                	sd	s1,24(sp)
    8000133a:	e84a                	sd	s2,16(sp)
    8000133c:	e44e                	sd	s3,8(sp)
    8000133e:	e052                	sd	s4,0(sp)
    80001340:	1800                	addi	s0,sp,48
    80001342:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    80001344:	84aa                	mv	s1,a0
    80001346:	6905                	lui	s2,0x1
    80001348:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    8000134a:	4985                	li	s3,1
    8000134c:	a819                	j	80001362 <freewalk+0x30>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    8000134e:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    80001350:	00c79513          	slli	a0,a5,0xc
    80001354:	fdfff0ef          	jal	80001332 <freewalk>
      pagetable[i] = 0;
    80001358:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    8000135c:	04a1                	addi	s1,s1,8
    8000135e:	01248f63          	beq	s1,s2,8000137c <freewalk+0x4a>
    pte_t pte = pagetable[i];
    80001362:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80001364:	00f7f713          	andi	a4,a5,15
    80001368:	ff3703e3          	beq	a4,s3,8000134e <freewalk+0x1c>
    } else if(pte & PTE_V){
    8000136c:	8b85                	andi	a5,a5,1
    8000136e:	d7fd                	beqz	a5,8000135c <freewalk+0x2a>
      panic("freewalk: leaf");
    80001370:	00006517          	auipc	a0,0x6
    80001374:	dc850513          	addi	a0,a0,-568 # 80007138 <etext+0x138>
    80001378:	c68ff0ef          	jal	800007e0 <panic>
    }
  }
  kfree((void*)pagetable);
    8000137c:	8552                	mv	a0,s4
    8000137e:	e9eff0ef          	jal	80000a1c <kfree>
}
    80001382:	70a2                	ld	ra,40(sp)
    80001384:	7402                	ld	s0,32(sp)
    80001386:	64e2                	ld	s1,24(sp)
    80001388:	6942                	ld	s2,16(sp)
    8000138a:	69a2                	ld	s3,8(sp)
    8000138c:	6a02                	ld	s4,0(sp)
    8000138e:	6145                	addi	sp,sp,48
    80001390:	8082                	ret

0000000080001392 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    80001392:	1101                	addi	sp,sp,-32
    80001394:	ec06                	sd	ra,24(sp)
    80001396:	e822                	sd	s0,16(sp)
    80001398:	e426                	sd	s1,8(sp)
    8000139a:	1000                	addi	s0,sp,32
    8000139c:	84aa                	mv	s1,a0
  if(sz > 0)
    8000139e:	e989                	bnez	a1,800013b0 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    800013a0:	8526                	mv	a0,s1
    800013a2:	f91ff0ef          	jal	80001332 <freewalk>
}
    800013a6:	60e2                	ld	ra,24(sp)
    800013a8:	6442                	ld	s0,16(sp)
    800013aa:	64a2                	ld	s1,8(sp)
    800013ac:	6105                	addi	sp,sp,32
    800013ae:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    800013b0:	6785                	lui	a5,0x1
    800013b2:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800013b4:	95be                	add	a1,a1,a5
    800013b6:	4685                	li	a3,1
    800013b8:	00c5d613          	srli	a2,a1,0xc
    800013bc:	4581                	li	a1,0
    800013be:	e01ff0ef          	jal	800011be <uvmunmap>
    800013c2:	bff9                	j	800013a0 <uvmfree+0xe>

00000000800013c4 <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    800013c4:	ce49                	beqz	a2,8000145e <uvmcopy+0x9a>
{
    800013c6:	715d                	addi	sp,sp,-80
    800013c8:	e486                	sd	ra,72(sp)
    800013ca:	e0a2                	sd	s0,64(sp)
    800013cc:	fc26                	sd	s1,56(sp)
    800013ce:	f84a                	sd	s2,48(sp)
    800013d0:	f44e                	sd	s3,40(sp)
    800013d2:	f052                	sd	s4,32(sp)
    800013d4:	ec56                	sd	s5,24(sp)
    800013d6:	e85a                	sd	s6,16(sp)
    800013d8:	e45e                	sd	s7,8(sp)
    800013da:	0880                	addi	s0,sp,80
    800013dc:	8aaa                	mv	s5,a0
    800013de:	8b2e                	mv	s6,a1
    800013e0:	8a32                	mv	s4,a2
  for(i = 0; i < sz; i += PGSIZE){
    800013e2:	4481                	li	s1,0
    800013e4:	a029                	j	800013ee <uvmcopy+0x2a>
    800013e6:	6785                	lui	a5,0x1
    800013e8:	94be                	add	s1,s1,a5
    800013ea:	0544fe63          	bgeu	s1,s4,80001446 <uvmcopy+0x82>
    if((pte = walk(old, i, 0)) == 0)
    800013ee:	4601                	li	a2,0
    800013f0:	85a6                	mv	a1,s1
    800013f2:	8556                	mv	a0,s5
    800013f4:	b27ff0ef          	jal	80000f1a <walk>
    800013f8:	d57d                	beqz	a0,800013e6 <uvmcopy+0x22>
      continue;   // page table entry hasn't been allocated
    if((*pte & PTE_V) == 0)
    800013fa:	6118                	ld	a4,0(a0)
    800013fc:	00177793          	andi	a5,a4,1
    80001400:	d3fd                	beqz	a5,800013e6 <uvmcopy+0x22>
      continue;   // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    80001402:	00a75593          	srli	a1,a4,0xa
    80001406:	00c59b93          	slli	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    8000140a:	3ff77913          	andi	s2,a4,1023
    if((mem = kalloc()) == 0)
    8000140e:	ef0ff0ef          	jal	80000afe <kalloc>
    80001412:	89aa                	mv	s3,a0
    80001414:	c105                	beqz	a0,80001434 <uvmcopy+0x70>
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    80001416:	6605                	lui	a2,0x1
    80001418:	85de                	mv	a1,s7
    8000141a:	8e5ff0ef          	jal	80000cfe <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    8000141e:	874a                	mv	a4,s2
    80001420:	86ce                	mv	a3,s3
    80001422:	6605                	lui	a2,0x1
    80001424:	85a6                	mv	a1,s1
    80001426:	855a                	mv	a0,s6
    80001428:	bcbff0ef          	jal	80000ff2 <mappages>
    8000142c:	dd4d                	beqz	a0,800013e6 <uvmcopy+0x22>
      kfree(mem);
    8000142e:	854e                	mv	a0,s3
    80001430:	decff0ef          	jal	80000a1c <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001434:	4685                	li	a3,1
    80001436:	00c4d613          	srli	a2,s1,0xc
    8000143a:	4581                	li	a1,0
    8000143c:	855a                	mv	a0,s6
    8000143e:	d81ff0ef          	jal	800011be <uvmunmap>
  return -1;
    80001442:	557d                	li	a0,-1
    80001444:	a011                	j	80001448 <uvmcopy+0x84>
  return 0;
    80001446:	4501                	li	a0,0
}
    80001448:	60a6                	ld	ra,72(sp)
    8000144a:	6406                	ld	s0,64(sp)
    8000144c:	74e2                	ld	s1,56(sp)
    8000144e:	7942                	ld	s2,48(sp)
    80001450:	79a2                	ld	s3,40(sp)
    80001452:	7a02                	ld	s4,32(sp)
    80001454:	6ae2                	ld	s5,24(sp)
    80001456:	6b42                	ld	s6,16(sp)
    80001458:	6ba2                	ld	s7,8(sp)
    8000145a:	6161                	addi	sp,sp,80
    8000145c:	8082                	ret
  return 0;
    8000145e:	4501                	li	a0,0
}
    80001460:	8082                	ret

0000000080001462 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    80001462:	1141                	addi	sp,sp,-16
    80001464:	e406                	sd	ra,8(sp)
    80001466:	e022                	sd	s0,0(sp)
    80001468:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    8000146a:	4601                	li	a2,0
    8000146c:	aafff0ef          	jal	80000f1a <walk>
  if(pte == 0)
    80001470:	c901                	beqz	a0,80001480 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    80001472:	611c                	ld	a5,0(a0)
    80001474:	9bbd                	andi	a5,a5,-17
    80001476:	e11c                	sd	a5,0(a0)
}
    80001478:	60a2                	ld	ra,8(sp)
    8000147a:	6402                	ld	s0,0(sp)
    8000147c:	0141                	addi	sp,sp,16
    8000147e:	8082                	ret
    panic("uvmclear");
    80001480:	00006517          	auipc	a0,0x6
    80001484:	cc850513          	addi	a0,a0,-824 # 80007148 <etext+0x148>
    80001488:	b58ff0ef          	jal	800007e0 <panic>

000000008000148c <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    8000148c:	c6dd                	beqz	a3,8000153a <copyinstr+0xae>
{
    8000148e:	715d                	addi	sp,sp,-80
    80001490:	e486                	sd	ra,72(sp)
    80001492:	e0a2                	sd	s0,64(sp)
    80001494:	fc26                	sd	s1,56(sp)
    80001496:	f84a                	sd	s2,48(sp)
    80001498:	f44e                	sd	s3,40(sp)
    8000149a:	f052                	sd	s4,32(sp)
    8000149c:	ec56                	sd	s5,24(sp)
    8000149e:	e85a                	sd	s6,16(sp)
    800014a0:	e45e                	sd	s7,8(sp)
    800014a2:	0880                	addi	s0,sp,80
    800014a4:	8a2a                	mv	s4,a0
    800014a6:	8b2e                	mv	s6,a1
    800014a8:	8bb2                	mv	s7,a2
    800014aa:	8936                	mv	s2,a3
    va0 = PGROUNDDOWN(srcva);
    800014ac:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    800014ae:	6985                	lui	s3,0x1
    800014b0:	a825                	j	800014e8 <copyinstr+0x5c>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    800014b2:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    800014b6:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    800014b8:	37fd                	addiw	a5,a5,-1
    800014ba:	0007851b          	sext.w	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    800014be:	60a6                	ld	ra,72(sp)
    800014c0:	6406                	ld	s0,64(sp)
    800014c2:	74e2                	ld	s1,56(sp)
    800014c4:	7942                	ld	s2,48(sp)
    800014c6:	79a2                	ld	s3,40(sp)
    800014c8:	7a02                	ld	s4,32(sp)
    800014ca:	6ae2                	ld	s5,24(sp)
    800014cc:	6b42                	ld	s6,16(sp)
    800014ce:	6ba2                	ld	s7,8(sp)
    800014d0:	6161                	addi	sp,sp,80
    800014d2:	8082                	ret
    800014d4:	fff90713          	addi	a4,s2,-1 # fff <_entry-0x7ffff001>
    800014d8:	9742                	add	a4,a4,a6
      --max;
    800014da:	40b70933          	sub	s2,a4,a1
    srcva = va0 + PGSIZE;
    800014de:	01348bb3          	add	s7,s1,s3
  while(got_null == 0 && max > 0){
    800014e2:	04e58463          	beq	a1,a4,8000152a <copyinstr+0x9e>
{
    800014e6:	8b3e                	mv	s6,a5
    va0 = PGROUNDDOWN(srcva);
    800014e8:	015bf4b3          	and	s1,s7,s5
    pa0 = walkaddr(pagetable, va0);
    800014ec:	85a6                	mv	a1,s1
    800014ee:	8552                	mv	a0,s4
    800014f0:	ac5ff0ef          	jal	80000fb4 <walkaddr>
    if(pa0 == 0)
    800014f4:	cd0d                	beqz	a0,8000152e <copyinstr+0xa2>
    n = PGSIZE - (srcva - va0);
    800014f6:	417486b3          	sub	a3,s1,s7
    800014fa:	96ce                	add	a3,a3,s3
    if(n > max)
    800014fc:	00d97363          	bgeu	s2,a3,80001502 <copyinstr+0x76>
    80001500:	86ca                	mv	a3,s2
    char *p = (char *) (pa0 + (srcva - va0));
    80001502:	955e                	add	a0,a0,s7
    80001504:	8d05                	sub	a0,a0,s1
    while(n > 0){
    80001506:	c695                	beqz	a3,80001532 <copyinstr+0xa6>
    80001508:	87da                	mv	a5,s6
    8000150a:	885a                	mv	a6,s6
      if(*p == '\0'){
    8000150c:	41650633          	sub	a2,a0,s6
    while(n > 0){
    80001510:	96da                	add	a3,a3,s6
    80001512:	85be                	mv	a1,a5
      if(*p == '\0'){
    80001514:	00f60733          	add	a4,a2,a5
    80001518:	00074703          	lbu	a4,0(a4)
    8000151c:	db59                	beqz	a4,800014b2 <copyinstr+0x26>
        *dst = *p;
    8000151e:	00e78023          	sb	a4,0(a5)
      dst++;
    80001522:	0785                	addi	a5,a5,1
    while(n > 0){
    80001524:	fed797e3          	bne	a5,a3,80001512 <copyinstr+0x86>
    80001528:	b775                	j	800014d4 <copyinstr+0x48>
    8000152a:	4781                	li	a5,0
    8000152c:	b771                	j	800014b8 <copyinstr+0x2c>
      return -1;
    8000152e:	557d                	li	a0,-1
    80001530:	b779                	j	800014be <copyinstr+0x32>
    srcva = va0 + PGSIZE;
    80001532:	6b85                	lui	s7,0x1
    80001534:	9ba6                	add	s7,s7,s1
    80001536:	87da                	mv	a5,s6
    80001538:	b77d                	j	800014e6 <copyinstr+0x5a>
  int got_null = 0;
    8000153a:	4781                	li	a5,0
  if(got_null){
    8000153c:	37fd                	addiw	a5,a5,-1
    8000153e:	0007851b          	sext.w	a0,a5
}
    80001542:	8082                	ret

0000000080001544 <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    80001544:	1141                	addi	sp,sp,-16
    80001546:	e406                	sd	ra,8(sp)
    80001548:	e022                	sd	s0,0(sp)
    8000154a:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    8000154c:	4601                	li	a2,0
    8000154e:	9cdff0ef          	jal	80000f1a <walk>
  if (pte == 0) {
    80001552:	c519                	beqz	a0,80001560 <ismapped+0x1c>
    return 0;
  }
  if (*pte & PTE_V){
    80001554:	6108                	ld	a0,0(a0)
    80001556:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    80001558:	60a2                	ld	ra,8(sp)
    8000155a:	6402                	ld	s0,0(sp)
    8000155c:	0141                	addi	sp,sp,16
    8000155e:	8082                	ret
    return 0;
    80001560:	4501                	li	a0,0
    80001562:	bfdd                	j	80001558 <ismapped+0x14>

0000000080001564 <vmfault>:
{
    80001564:	7179                	addi	sp,sp,-48
    80001566:	f406                	sd	ra,40(sp)
    80001568:	f022                	sd	s0,32(sp)
    8000156a:	ec26                	sd	s1,24(sp)
    8000156c:	e44e                	sd	s3,8(sp)
    8000156e:	1800                	addi	s0,sp,48
    80001570:	89aa                	mv	s3,a0
    80001572:	84ae                	mv	s1,a1
  struct proc *p = myproc();
    80001574:	35e000ef          	jal	800018d2 <myproc>
  if (va >= p->sz)
    80001578:	653c                	ld	a5,72(a0)
    8000157a:	00f4ea63          	bltu	s1,a5,8000158e <vmfault+0x2a>
    return 0;
    8000157e:	4981                	li	s3,0
}
    80001580:	854e                	mv	a0,s3
    80001582:	70a2                	ld	ra,40(sp)
    80001584:	7402                	ld	s0,32(sp)
    80001586:	64e2                	ld	s1,24(sp)
    80001588:	69a2                	ld	s3,8(sp)
    8000158a:	6145                	addi	sp,sp,48
    8000158c:	8082                	ret
    8000158e:	e84a                	sd	s2,16(sp)
    80001590:	892a                	mv	s2,a0
  va = PGROUNDDOWN(va);
    80001592:	77fd                	lui	a5,0xfffff
    80001594:	8cfd                	and	s1,s1,a5
  if(ismapped(pagetable, va)) {
    80001596:	85a6                	mv	a1,s1
    80001598:	854e                	mv	a0,s3
    8000159a:	fabff0ef          	jal	80001544 <ismapped>
    return 0;
    8000159e:	4981                	li	s3,0
  if(ismapped(pagetable, va)) {
    800015a0:	c119                	beqz	a0,800015a6 <vmfault+0x42>
    800015a2:	6942                	ld	s2,16(sp)
    800015a4:	bff1                	j	80001580 <vmfault+0x1c>
    800015a6:	e052                	sd	s4,0(sp)
  mem = (uint64) kalloc();
    800015a8:	d56ff0ef          	jal	80000afe <kalloc>
    800015ac:	8a2a                	mv	s4,a0
  if(mem == 0)
    800015ae:	c90d                	beqz	a0,800015e0 <vmfault+0x7c>
  mem = (uint64) kalloc();
    800015b0:	89aa                	mv	s3,a0
  memset((void *) mem, 0, PGSIZE);
    800015b2:	6605                	lui	a2,0x1
    800015b4:	4581                	li	a1,0
    800015b6:	eecff0ef          	jal	80000ca2 <memset>
  if (mappages(p->pagetable, va, PGSIZE, mem, PTE_W|PTE_U|PTE_R) != 0) {
    800015ba:	4759                	li	a4,22
    800015bc:	86d2                	mv	a3,s4
    800015be:	6605                	lui	a2,0x1
    800015c0:	85a6                	mv	a1,s1
    800015c2:	05093503          	ld	a0,80(s2)
    800015c6:	a2dff0ef          	jal	80000ff2 <mappages>
    800015ca:	e501                	bnez	a0,800015d2 <vmfault+0x6e>
    800015cc:	6942                	ld	s2,16(sp)
    800015ce:	6a02                	ld	s4,0(sp)
    800015d0:	bf45                	j	80001580 <vmfault+0x1c>
    kfree((void *)mem);
    800015d2:	8552                	mv	a0,s4
    800015d4:	c48ff0ef          	jal	80000a1c <kfree>
    return 0;
    800015d8:	4981                	li	s3,0
    800015da:	6942                	ld	s2,16(sp)
    800015dc:	6a02                	ld	s4,0(sp)
    800015de:	b74d                	j	80001580 <vmfault+0x1c>
    800015e0:	6942                	ld	s2,16(sp)
    800015e2:	6a02                	ld	s4,0(sp)
    800015e4:	bf71                	j	80001580 <vmfault+0x1c>

00000000800015e6 <copyout>:
  while(len > 0){
    800015e6:	c2cd                	beqz	a3,80001688 <copyout+0xa2>
{
    800015e8:	711d                	addi	sp,sp,-96
    800015ea:	ec86                	sd	ra,88(sp)
    800015ec:	e8a2                	sd	s0,80(sp)
    800015ee:	e4a6                	sd	s1,72(sp)
    800015f0:	f852                	sd	s4,48(sp)
    800015f2:	f05a                	sd	s6,32(sp)
    800015f4:	ec5e                	sd	s7,24(sp)
    800015f6:	e862                	sd	s8,16(sp)
    800015f8:	1080                	addi	s0,sp,96
    800015fa:	8c2a                	mv	s8,a0
    800015fc:	8b2e                	mv	s6,a1
    800015fe:	8bb2                	mv	s7,a2
    80001600:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(dstva);
    80001602:	74fd                	lui	s1,0xfffff
    80001604:	8ced                	and	s1,s1,a1
    if(va0 >= MAXVA)
    80001606:	57fd                	li	a5,-1
    80001608:	83e9                	srli	a5,a5,0x1a
    8000160a:	0897e163          	bltu	a5,s1,8000168c <copyout+0xa6>
    8000160e:	e0ca                	sd	s2,64(sp)
    80001610:	fc4e                	sd	s3,56(sp)
    80001612:	f456                	sd	s5,40(sp)
    80001614:	e466                	sd	s9,8(sp)
    80001616:	e06a                	sd	s10,0(sp)
    80001618:	6d05                	lui	s10,0x1
    8000161a:	8cbe                	mv	s9,a5
    8000161c:	a015                	j	80001640 <copyout+0x5a>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    8000161e:	409b0533          	sub	a0,s6,s1
    80001622:	0009861b          	sext.w	a2,s3
    80001626:	85de                	mv	a1,s7
    80001628:	954a                	add	a0,a0,s2
    8000162a:	ed4ff0ef          	jal	80000cfe <memmove>
    len -= n;
    8000162e:	413a0a33          	sub	s4,s4,s3
    src += n;
    80001632:	9bce                	add	s7,s7,s3
  while(len > 0){
    80001634:	040a0363          	beqz	s4,8000167a <copyout+0x94>
    if(va0 >= MAXVA)
    80001638:	055cec63          	bltu	s9,s5,80001690 <copyout+0xaa>
    8000163c:	84d6                	mv	s1,s5
    8000163e:	8b56                	mv	s6,s5
    pa0 = walkaddr(pagetable, va0);
    80001640:	85a6                	mv	a1,s1
    80001642:	8562                	mv	a0,s8
    80001644:	971ff0ef          	jal	80000fb4 <walkaddr>
    80001648:	892a                	mv	s2,a0
    if(pa0 == 0) {
    8000164a:	e901                	bnez	a0,8000165a <copyout+0x74>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    8000164c:	4601                	li	a2,0
    8000164e:	85a6                	mv	a1,s1
    80001650:	8562                	mv	a0,s8
    80001652:	f13ff0ef          	jal	80001564 <vmfault>
    80001656:	892a                	mv	s2,a0
    80001658:	c139                	beqz	a0,8000169e <copyout+0xb8>
    pte = walk(pagetable, va0, 0);
    8000165a:	4601                	li	a2,0
    8000165c:	85a6                	mv	a1,s1
    8000165e:	8562                	mv	a0,s8
    80001660:	8bbff0ef          	jal	80000f1a <walk>
    if((*pte & PTE_W) == 0)
    80001664:	611c                	ld	a5,0(a0)
    80001666:	8b91                	andi	a5,a5,4
    80001668:	c3b1                	beqz	a5,800016ac <copyout+0xc6>
    n = PGSIZE - (dstva - va0);
    8000166a:	01a48ab3          	add	s5,s1,s10
    8000166e:	416a89b3          	sub	s3,s5,s6
    if(n > len)
    80001672:	fb3a76e3          	bgeu	s4,s3,8000161e <copyout+0x38>
    80001676:	89d2                	mv	s3,s4
    80001678:	b75d                	j	8000161e <copyout+0x38>
  return 0;
    8000167a:	4501                	li	a0,0
    8000167c:	6906                	ld	s2,64(sp)
    8000167e:	79e2                	ld	s3,56(sp)
    80001680:	7aa2                	ld	s5,40(sp)
    80001682:	6ca2                	ld	s9,8(sp)
    80001684:	6d02                	ld	s10,0(sp)
    80001686:	a80d                	j	800016b8 <copyout+0xd2>
    80001688:	4501                	li	a0,0
}
    8000168a:	8082                	ret
      return -1;
    8000168c:	557d                	li	a0,-1
    8000168e:	a02d                	j	800016b8 <copyout+0xd2>
    80001690:	557d                	li	a0,-1
    80001692:	6906                	ld	s2,64(sp)
    80001694:	79e2                	ld	s3,56(sp)
    80001696:	7aa2                	ld	s5,40(sp)
    80001698:	6ca2                	ld	s9,8(sp)
    8000169a:	6d02                	ld	s10,0(sp)
    8000169c:	a831                	j	800016b8 <copyout+0xd2>
        return -1;
    8000169e:	557d                	li	a0,-1
    800016a0:	6906                	ld	s2,64(sp)
    800016a2:	79e2                	ld	s3,56(sp)
    800016a4:	7aa2                	ld	s5,40(sp)
    800016a6:	6ca2                	ld	s9,8(sp)
    800016a8:	6d02                	ld	s10,0(sp)
    800016aa:	a039                	j	800016b8 <copyout+0xd2>
      return -1;
    800016ac:	557d                	li	a0,-1
    800016ae:	6906                	ld	s2,64(sp)
    800016b0:	79e2                	ld	s3,56(sp)
    800016b2:	7aa2                	ld	s5,40(sp)
    800016b4:	6ca2                	ld	s9,8(sp)
    800016b6:	6d02                	ld	s10,0(sp)
}
    800016b8:	60e6                	ld	ra,88(sp)
    800016ba:	6446                	ld	s0,80(sp)
    800016bc:	64a6                	ld	s1,72(sp)
    800016be:	7a42                	ld	s4,48(sp)
    800016c0:	7b02                	ld	s6,32(sp)
    800016c2:	6be2                	ld	s7,24(sp)
    800016c4:	6c42                	ld	s8,16(sp)
    800016c6:	6125                	addi	sp,sp,96
    800016c8:	8082                	ret

00000000800016ca <copyin>:
  while(len > 0){
    800016ca:	c6c9                	beqz	a3,80001754 <copyin+0x8a>
{
    800016cc:	715d                	addi	sp,sp,-80
    800016ce:	e486                	sd	ra,72(sp)
    800016d0:	e0a2                	sd	s0,64(sp)
    800016d2:	fc26                	sd	s1,56(sp)
    800016d4:	f84a                	sd	s2,48(sp)
    800016d6:	f44e                	sd	s3,40(sp)
    800016d8:	f052                	sd	s4,32(sp)
    800016da:	ec56                	sd	s5,24(sp)
    800016dc:	e85a                	sd	s6,16(sp)
    800016de:	e45e                	sd	s7,8(sp)
    800016e0:	e062                	sd	s8,0(sp)
    800016e2:	0880                	addi	s0,sp,80
    800016e4:	8baa                	mv	s7,a0
    800016e6:	8aae                	mv	s5,a1
    800016e8:	8932                	mv	s2,a2
    800016ea:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(srcva);
    800016ec:	7c7d                	lui	s8,0xfffff
    n = PGSIZE - (srcva - va0);
    800016ee:	6b05                	lui	s6,0x1
    800016f0:	a035                	j	8000171c <copyin+0x52>
    800016f2:	412984b3          	sub	s1,s3,s2
    800016f6:	94da                	add	s1,s1,s6
    if(n > len)
    800016f8:	009a7363          	bgeu	s4,s1,800016fe <copyin+0x34>
    800016fc:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    800016fe:	413905b3          	sub	a1,s2,s3
    80001702:	0004861b          	sext.w	a2,s1
    80001706:	95aa                	add	a1,a1,a0
    80001708:	8556                	mv	a0,s5
    8000170a:	df4ff0ef          	jal	80000cfe <memmove>
    len -= n;
    8000170e:	409a0a33          	sub	s4,s4,s1
    dst += n;
    80001712:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    80001714:	01698933          	add	s2,s3,s6
  while(len > 0){
    80001718:	020a0163          	beqz	s4,8000173a <copyin+0x70>
    va0 = PGROUNDDOWN(srcva);
    8000171c:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    80001720:	85ce                	mv	a1,s3
    80001722:	855e                	mv	a0,s7
    80001724:	891ff0ef          	jal	80000fb4 <walkaddr>
    if(pa0 == 0) {
    80001728:	f569                	bnez	a0,800016f2 <copyin+0x28>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    8000172a:	4601                	li	a2,0
    8000172c:	85ce                	mv	a1,s3
    8000172e:	855e                	mv	a0,s7
    80001730:	e35ff0ef          	jal	80001564 <vmfault>
    80001734:	fd5d                	bnez	a0,800016f2 <copyin+0x28>
        return -1;
    80001736:	557d                	li	a0,-1
    80001738:	a011                	j	8000173c <copyin+0x72>
  return 0;
    8000173a:	4501                	li	a0,0
}
    8000173c:	60a6                	ld	ra,72(sp)
    8000173e:	6406                	ld	s0,64(sp)
    80001740:	74e2                	ld	s1,56(sp)
    80001742:	7942                	ld	s2,48(sp)
    80001744:	79a2                	ld	s3,40(sp)
    80001746:	7a02                	ld	s4,32(sp)
    80001748:	6ae2                	ld	s5,24(sp)
    8000174a:	6b42                	ld	s6,16(sp)
    8000174c:	6ba2                	ld	s7,8(sp)
    8000174e:	6c02                	ld	s8,0(sp)
    80001750:	6161                	addi	sp,sp,80
    80001752:	8082                	ret
  return 0;
    80001754:	4501                	li	a0,0
}
    80001756:	8082                	ret

0000000080001758 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    80001758:	7139                	addi	sp,sp,-64
    8000175a:	fc06                	sd	ra,56(sp)
    8000175c:	f822                	sd	s0,48(sp)
    8000175e:	f426                	sd	s1,40(sp)
    80001760:	f04a                	sd	s2,32(sp)
    80001762:	ec4e                	sd	s3,24(sp)
    80001764:	e852                	sd	s4,16(sp)
    80001766:	e456                	sd	s5,8(sp)
    80001768:	e05a                	sd	s6,0(sp)
    8000176a:	0080                	addi	s0,sp,64
    8000176c:	8a2a                	mv	s4,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    8000176e:	00011497          	auipc	s1,0x11
    80001772:	11a48493          	addi	s1,s1,282 # 80012888 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    80001776:	8b26                	mv	s6,s1
    80001778:	04ec5937          	lui	s2,0x4ec5
    8000177c:	ec590913          	addi	s2,s2,-315 # 4ec4ec5 <_entry-0x7b13b13b>
    80001780:	0932                	slli	s2,s2,0xc
    80001782:	ec590913          	addi	s2,s2,-315
    80001786:	0932                	slli	s2,s2,0xc
    80001788:	ec590913          	addi	s2,s2,-315
    8000178c:	0932                	slli	s2,s2,0xc
    8000178e:	ec590913          	addi	s2,s2,-315
    80001792:	040009b7          	lui	s3,0x4000
    80001796:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001798:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    8000179a:	00018a97          	auipc	s5,0x18
    8000179e:	8eea8a93          	addi	s5,s5,-1810 # 80019088 <tickslock>
    char *pa = kalloc();
    800017a2:	b5cff0ef          	jal	80000afe <kalloc>
    800017a6:	862a                	mv	a2,a0
    if(pa == 0)
    800017a8:	cd15                	beqz	a0,800017e4 <proc_mapstacks+0x8c>
    uint64 va = KSTACK((int) (p - proc));
    800017aa:	416485b3          	sub	a1,s1,s6
    800017ae:	8595                	srai	a1,a1,0x5
    800017b0:	032585b3          	mul	a1,a1,s2
    800017b4:	2585                	addiw	a1,a1,1
    800017b6:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    800017ba:	4719                	li	a4,6
    800017bc:	6685                	lui	a3,0x1
    800017be:	40b985b3          	sub	a1,s3,a1
    800017c2:	8552                	mv	a0,s4
    800017c4:	8dfff0ef          	jal	800010a2 <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    800017c8:	1a048493          	addi	s1,s1,416
    800017cc:	fd549be3          	bne	s1,s5,800017a2 <proc_mapstacks+0x4a>
  }
}
    800017d0:	70e2                	ld	ra,56(sp)
    800017d2:	7442                	ld	s0,48(sp)
    800017d4:	74a2                	ld	s1,40(sp)
    800017d6:	7902                	ld	s2,32(sp)
    800017d8:	69e2                	ld	s3,24(sp)
    800017da:	6a42                	ld	s4,16(sp)
    800017dc:	6aa2                	ld	s5,8(sp)
    800017de:	6b02                	ld	s6,0(sp)
    800017e0:	6121                	addi	sp,sp,64
    800017e2:	8082                	ret
      panic("kalloc");
    800017e4:	00006517          	auipc	a0,0x6
    800017e8:	97450513          	addi	a0,a0,-1676 # 80007158 <etext+0x158>
    800017ec:	ff5fe0ef          	jal	800007e0 <panic>

00000000800017f0 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    800017f0:	7139                	addi	sp,sp,-64
    800017f2:	fc06                	sd	ra,56(sp)
    800017f4:	f822                	sd	s0,48(sp)
    800017f6:	f426                	sd	s1,40(sp)
    800017f8:	f04a                	sd	s2,32(sp)
    800017fa:	ec4e                	sd	s3,24(sp)
    800017fc:	e852                	sd	s4,16(sp)
    800017fe:	e456                	sd	s5,8(sp)
    80001800:	e05a                	sd	s6,0(sp)
    80001802:	0080                	addi	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80001804:	00006597          	auipc	a1,0x6
    80001808:	95c58593          	addi	a1,a1,-1700 # 80007160 <etext+0x160>
    8000180c:	00011517          	auipc	a0,0x11
    80001810:	c4c50513          	addi	a0,a0,-948 # 80012458 <pid_lock>
    80001814:	b3aff0ef          	jal	80000b4e <initlock>
  initlock(&wait_lock, "wait_lock");
    80001818:	00006597          	auipc	a1,0x6
    8000181c:	95058593          	addi	a1,a1,-1712 # 80007168 <etext+0x168>
    80001820:	00011517          	auipc	a0,0x11
    80001824:	c5050513          	addi	a0,a0,-944 # 80012470 <wait_lock>
    80001828:	b26ff0ef          	jal	80000b4e <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    8000182c:	00011497          	auipc	s1,0x11
    80001830:	05c48493          	addi	s1,s1,92 # 80012888 <proc>
      initlock(&p->lock, "proc");
    80001834:	00006b17          	auipc	s6,0x6
    80001838:	944b0b13          	addi	s6,s6,-1724 # 80007178 <etext+0x178>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    8000183c:	8aa6                	mv	s5,s1
    8000183e:	04ec5937          	lui	s2,0x4ec5
    80001842:	ec590913          	addi	s2,s2,-315 # 4ec4ec5 <_entry-0x7b13b13b>
    80001846:	0932                	slli	s2,s2,0xc
    80001848:	ec590913          	addi	s2,s2,-315
    8000184c:	0932                	slli	s2,s2,0xc
    8000184e:	ec590913          	addi	s2,s2,-315
    80001852:	0932                	slli	s2,s2,0xc
    80001854:	ec590913          	addi	s2,s2,-315
    80001858:	040009b7          	lui	s3,0x4000
    8000185c:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    8000185e:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001860:	00018a17          	auipc	s4,0x18
    80001864:	828a0a13          	addi	s4,s4,-2008 # 80019088 <tickslock>
      initlock(&p->lock, "proc");
    80001868:	85da                	mv	a1,s6
    8000186a:	8526                	mv	a0,s1
    8000186c:	ae2ff0ef          	jal	80000b4e <initlock>
      p->state = UNUSED;
    80001870:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    80001874:	415487b3          	sub	a5,s1,s5
    80001878:	8795                	srai	a5,a5,0x5
    8000187a:	032787b3          	mul	a5,a5,s2
    8000187e:	2785                	addiw	a5,a5,1 # fffffffffffff001 <end+0xffffffff7ffdab81>
    80001880:	00d7979b          	slliw	a5,a5,0xd
    80001884:	40f987b3          	sub	a5,s3,a5
    80001888:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    8000188a:	1a048493          	addi	s1,s1,416
    8000188e:	fd449de3          	bne	s1,s4,80001868 <procinit+0x78>
  }
}
    80001892:	70e2                	ld	ra,56(sp)
    80001894:	7442                	ld	s0,48(sp)
    80001896:	74a2                	ld	s1,40(sp)
    80001898:	7902                	ld	s2,32(sp)
    8000189a:	69e2                	ld	s3,24(sp)
    8000189c:	6a42                	ld	s4,16(sp)
    8000189e:	6aa2                	ld	s5,8(sp)
    800018a0:	6b02                	ld	s6,0(sp)
    800018a2:	6121                	addi	sp,sp,64
    800018a4:	8082                	ret

00000000800018a6 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    800018a6:	1141                	addi	sp,sp,-16
    800018a8:	e422                	sd	s0,8(sp)
    800018aa:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    800018ac:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    800018ae:	2501                	sext.w	a0,a0
    800018b0:	6422                	ld	s0,8(sp)
    800018b2:	0141                	addi	sp,sp,16
    800018b4:	8082                	ret

00000000800018b6 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    800018b6:	1141                	addi	sp,sp,-16
    800018b8:	e422                	sd	s0,8(sp)
    800018ba:	0800                	addi	s0,sp,16
    800018bc:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    800018be:	2781                	sext.w	a5,a5
    800018c0:	079e                	slli	a5,a5,0x7
  return c;
}
    800018c2:	00011517          	auipc	a0,0x11
    800018c6:	bc650513          	addi	a0,a0,-1082 # 80012488 <cpus>
    800018ca:	953e                	add	a0,a0,a5
    800018cc:	6422                	ld	s0,8(sp)
    800018ce:	0141                	addi	sp,sp,16
    800018d0:	8082                	ret

00000000800018d2 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    800018d2:	1101                	addi	sp,sp,-32
    800018d4:	ec06                	sd	ra,24(sp)
    800018d6:	e822                	sd	s0,16(sp)
    800018d8:	e426                	sd	s1,8(sp)
    800018da:	1000                	addi	s0,sp,32
  push_off();
    800018dc:	ab2ff0ef          	jal	80000b8e <push_off>
    800018e0:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    800018e2:	2781                	sext.w	a5,a5
    800018e4:	079e                	slli	a5,a5,0x7
    800018e6:	00011717          	auipc	a4,0x11
    800018ea:	b7270713          	addi	a4,a4,-1166 # 80012458 <pid_lock>
    800018ee:	97ba                	add	a5,a5,a4
    800018f0:	7b84                	ld	s1,48(a5)
  pop_off();
    800018f2:	b20ff0ef          	jal	80000c12 <pop_off>
  return p;
}
    800018f6:	8526                	mv	a0,s1
    800018f8:	60e2                	ld	ra,24(sp)
    800018fa:	6442                	ld	s0,16(sp)
    800018fc:	64a2                	ld	s1,8(sp)
    800018fe:	6105                	addi	sp,sp,32
    80001900:	8082                	ret

0000000080001902 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001902:	7179                	addi	sp,sp,-48
    80001904:	f406                	sd	ra,40(sp)
    80001906:	f022                	sd	s0,32(sp)
    80001908:	ec26                	sd	s1,24(sp)
    8000190a:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    8000190c:	fc7ff0ef          	jal	800018d2 <myproc>
    80001910:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    80001912:	b54ff0ef          	jal	80000c66 <release>

  if (first) {
    80001916:	00009797          	auipc	a5,0x9
    8000191a:	9da7a783          	lw	a5,-1574(a5) # 8000a2f0 <first.1>
    8000191e:	cf8d                	beqz	a5,80001958 <forkret+0x56>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001920:	4505                	li	a0,1
    80001922:	691010ef          	jal	800037b2 <fsinit>

    first = 0;
    80001926:	00009797          	auipc	a5,0x9
    8000192a:	9c07a523          	sw	zero,-1590(a5) # 8000a2f0 <first.1>
    // ensure other cores see first=0.
    __sync_synchronize();
    8000192e:	0330000f          	fence	rw,rw

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){ "/init", 0 });
    80001932:	00006517          	auipc	a0,0x6
    80001936:	84e50513          	addi	a0,a0,-1970 # 80007180 <etext+0x180>
    8000193a:	fca43823          	sd	a0,-48(s0)
    8000193e:	fc043c23          	sd	zero,-40(s0)
    80001942:	fd040593          	addi	a1,s0,-48
    80001946:	76d020ef          	jal	800048b2 <kexec>
    8000194a:	6cbc                	ld	a5,88(s1)
    8000194c:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    8000194e:	6cbc                	ld	a5,88(s1)
    80001950:	7bb8                	ld	a4,112(a5)
    80001952:	57fd                	li	a5,-1
    80001954:	02f70d63          	beq	a4,a5,8000198e <forkret+0x8c>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001958:	475000ef          	jal	800025cc <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    8000195c:	68a8                	ld	a0,80(s1)
    8000195e:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80001960:	04000737          	lui	a4,0x4000
    80001964:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001966:	0732                	slli	a4,a4,0xc
    80001968:	00004797          	auipc	a5,0x4
    8000196c:	73478793          	addi	a5,a5,1844 # 8000609c <userret>
    80001970:	00004697          	auipc	a3,0x4
    80001974:	69068693          	addi	a3,a3,1680 # 80006000 <_trampoline>
    80001978:	8f95                	sub	a5,a5,a3
    8000197a:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    8000197c:	577d                	li	a4,-1
    8000197e:	177e                	slli	a4,a4,0x3f
    80001980:	8d59                	or	a0,a0,a4
    80001982:	9782                	jalr	a5
}
    80001984:	70a2                	ld	ra,40(sp)
    80001986:	7402                	ld	s0,32(sp)
    80001988:	64e2                	ld	s1,24(sp)
    8000198a:	6145                	addi	sp,sp,48
    8000198c:	8082                	ret
      panic("exec");
    8000198e:	00005517          	auipc	a0,0x5
    80001992:	7fa50513          	addi	a0,a0,2042 # 80007188 <etext+0x188>
    80001996:	e4bfe0ef          	jal	800007e0 <panic>

000000008000199a <allocpid>:
{
    8000199a:	1101                	addi	sp,sp,-32
    8000199c:	ec06                	sd	ra,24(sp)
    8000199e:	e822                	sd	s0,16(sp)
    800019a0:	e426                	sd	s1,8(sp)
    800019a2:	e04a                	sd	s2,0(sp)
    800019a4:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    800019a6:	00011917          	auipc	s2,0x11
    800019aa:	ab290913          	addi	s2,s2,-1358 # 80012458 <pid_lock>
    800019ae:	854a                	mv	a0,s2
    800019b0:	a1eff0ef          	jal	80000bce <acquire>
  pid = nextpid;
    800019b4:	00009797          	auipc	a5,0x9
    800019b8:	94078793          	addi	a5,a5,-1728 # 8000a2f4 <nextpid>
    800019bc:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    800019be:	0014871b          	addiw	a4,s1,1
    800019c2:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    800019c4:	854a                	mv	a0,s2
    800019c6:	aa0ff0ef          	jal	80000c66 <release>
}
    800019ca:	8526                	mv	a0,s1
    800019cc:	60e2                	ld	ra,24(sp)
    800019ce:	6442                	ld	s0,16(sp)
    800019d0:	64a2                	ld	s1,8(sp)
    800019d2:	6902                	ld	s2,0(sp)
    800019d4:	6105                	addi	sp,sp,32
    800019d6:	8082                	ret

00000000800019d8 <calc_weight>:
{
    800019d8:	1141                	addi	sp,sp,-16
    800019da:	e422                	sd	s0,8(sp)
    800019dc:	0800                	addi	s0,sp,16
  if (nice == 0) return 1024;
    800019de:	c521                	beqz	a0,80001a26 <calc_weight+0x4e>
  if (nice == -20) return 88761;
    800019e0:	57b1                	li	a5,-20
    800019e2:	04f50563          	beq	a0,a5,80001a2c <calc_weight+0x54>
  if (nice == 19) return 15;
    800019e6:	47cd                	li	a5,19
    800019e8:	04f50663          	beq	a0,a5,80001a34 <calc_weight+0x5c>
  int abs_nice = nice < 0 ? -nice : nice;
    800019ec:	41f5579b          	sraiw	a5,a0,0x1f
    800019f0:	00f546b3          	xor	a3,a0,a5
    800019f4:	9e9d                	subw	a3,a3,a5
  for (int i = 0; i < abs_nice; i++) {
    800019f6:	4701                	li	a4,0
  uint64 weight = 1024;
    800019f8:	40000793          	li	a5,1024
      weight = (weight * 4) / 5; // divide by 1.25
    800019fc:	4595                	li	a1,5
    800019fe:	a801                	j	80001a0e <calc_weight+0x36>
      weight = (weight * 5) / 4; // multiply by 1.25
    80001a00:	00279613          	slli	a2,a5,0x2
    80001a04:	97b2                	add	a5,a5,a2
    80001a06:	8389                	srli	a5,a5,0x2
  for (int i = 0; i < abs_nice; i++) {
    80001a08:	2705                	addiw	a4,a4,1
    80001a0a:	00e68863          	beq	a3,a4,80001a1a <calc_weight+0x42>
    if (nice < 0) {
    80001a0e:	fe0549e3          	bltz	a0,80001a00 <calc_weight+0x28>
      weight = (weight * 4) / 5; // divide by 1.25
    80001a12:	078a                	slli	a5,a5,0x2
    80001a14:	02b7d7b3          	divu	a5,a5,a1
    80001a18:	bfc5                	j	80001a08 <calc_weight+0x30>
  return weight > 0 ? weight : 1;
    80001a1a:	853e                	mv	a0,a5
    80001a1c:	e391                	bnez	a5,80001a20 <calc_weight+0x48>
    80001a1e:	4505                	li	a0,1
}
    80001a20:	6422                	ld	s0,8(sp)
    80001a22:	0141                	addi	sp,sp,16
    80001a24:	8082                	ret
  if (nice == 0) return 1024;
    80001a26:	40000513          	li	a0,1024
    80001a2a:	bfdd                	j	80001a20 <calc_weight+0x48>
  if (nice == -20) return 88761;
    80001a2c:	6559                	lui	a0,0x16
    80001a2e:	ab950513          	addi	a0,a0,-1351 # 15ab9 <_entry-0x7ffea547>
    80001a32:	b7fd                	j	80001a20 <calc_weight+0x48>
  if (nice == 19) return 15;
    80001a34:	453d                	li	a0,15
    80001a36:	b7ed                	j	80001a20 <calc_weight+0x48>

0000000080001a38 <count_runnable>:
{
    80001a38:	1141                	addi	sp,sp,-16
    80001a3a:	e422                	sd	s0,8(sp)
    80001a3c:	0800                	addi	s0,sp,16
  int count = 0;
    80001a3e:	4501                	li	a0,0
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a40:	00011797          	auipc	a5,0x11
    80001a44:	e4878793          	addi	a5,a5,-440 # 80012888 <proc>
    if(p->state == RUNNABLE) {
    80001a48:	460d                	li	a2,3
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a4a:	00017697          	auipc	a3,0x17
    80001a4e:	63e68693          	addi	a3,a3,1598 # 80019088 <tickslock>
    80001a52:	a029                	j	80001a5c <count_runnable+0x24>
    80001a54:	1a078793          	addi	a5,a5,416
    80001a58:	00d78763          	beq	a5,a3,80001a66 <count_runnable+0x2e>
    if(p->state == RUNNABLE) {
    80001a5c:	4f98                	lw	a4,24(a5)
    80001a5e:	fec71be3          	bne	a4,a2,80001a54 <count_runnable+0x1c>
      count++;
    80001a62:	2505                	addiw	a0,a0,1
    80001a64:	bfc5                	j	80001a54 <count_runnable+0x1c>
}
    80001a66:	6422                	ld	s0,8(sp)
    80001a68:	0141                	addi	sp,sp,16
    80001a6a:	8082                	ret

0000000080001a6c <calc_timeslice>:
{
    80001a6c:	1141                	addi	sp,sp,-16
    80001a6e:	e422                	sd	s0,8(sp)
    80001a70:	0800                	addi	s0,sp,16
  if (runnable_count == 0) return min_timeslice;
    80001a72:	cd01                	beqz	a0,80001a8a <calc_timeslice+0x1e>
  uint64 timeslice = target_latency / runnable_count;
    80001a74:	03000793          	li	a5,48
    80001a78:	02a7d533          	divu	a0,a5,a0
  return timeslice < min_timeslice ? min_timeslice : timeslice;
    80001a7c:	478d                	li	a5,3
    80001a7e:	00f57363          	bgeu	a0,a5,80001a84 <calc_timeslice+0x18>
    80001a82:	450d                	li	a0,3
}
    80001a84:	6422                	ld	s0,8(sp)
    80001a86:	0141                	addi	sp,sp,16
    80001a88:	8082                	ret
  if (runnable_count == 0) return min_timeslice;
    80001a8a:	450d                	li	a0,3
    80001a8c:	bfe5                	j	80001a84 <calc_timeslice+0x18>

0000000080001a8e <proc_pagetable>:
{
    80001a8e:	1101                	addi	sp,sp,-32
    80001a90:	ec06                	sd	ra,24(sp)
    80001a92:	e822                	sd	s0,16(sp)
    80001a94:	e426                	sd	s1,8(sp)
    80001a96:	e04a                	sd	s2,0(sp)
    80001a98:	1000                	addi	s0,sp,32
    80001a9a:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001a9c:	efcff0ef          	jal	80001198 <uvmcreate>
    80001aa0:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001aa2:	cd05                	beqz	a0,80001ada <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001aa4:	4729                	li	a4,10
    80001aa6:	00004697          	auipc	a3,0x4
    80001aaa:	55a68693          	addi	a3,a3,1370 # 80006000 <_trampoline>
    80001aae:	6605                	lui	a2,0x1
    80001ab0:	040005b7          	lui	a1,0x4000
    80001ab4:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001ab6:	05b2                	slli	a1,a1,0xc
    80001ab8:	d3aff0ef          	jal	80000ff2 <mappages>
    80001abc:	02054663          	bltz	a0,80001ae8 <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001ac0:	4719                	li	a4,6
    80001ac2:	05893683          	ld	a3,88(s2)
    80001ac6:	6605                	lui	a2,0x1
    80001ac8:	020005b7          	lui	a1,0x2000
    80001acc:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001ace:	05b6                	slli	a1,a1,0xd
    80001ad0:	8526                	mv	a0,s1
    80001ad2:	d20ff0ef          	jal	80000ff2 <mappages>
    80001ad6:	00054f63          	bltz	a0,80001af4 <proc_pagetable+0x66>
}
    80001ada:	8526                	mv	a0,s1
    80001adc:	60e2                	ld	ra,24(sp)
    80001ade:	6442                	ld	s0,16(sp)
    80001ae0:	64a2                	ld	s1,8(sp)
    80001ae2:	6902                	ld	s2,0(sp)
    80001ae4:	6105                	addi	sp,sp,32
    80001ae6:	8082                	ret
    uvmfree(pagetable, 0);
    80001ae8:	4581                	li	a1,0
    80001aea:	8526                	mv	a0,s1
    80001aec:	8a7ff0ef          	jal	80001392 <uvmfree>
    return 0;
    80001af0:	4481                	li	s1,0
    80001af2:	b7e5                	j	80001ada <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001af4:	4681                	li	a3,0
    80001af6:	4605                	li	a2,1
    80001af8:	040005b7          	lui	a1,0x4000
    80001afc:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001afe:	05b2                	slli	a1,a1,0xc
    80001b00:	8526                	mv	a0,s1
    80001b02:	ebcff0ef          	jal	800011be <uvmunmap>
    uvmfree(pagetable, 0);
    80001b06:	4581                	li	a1,0
    80001b08:	8526                	mv	a0,s1
    80001b0a:	889ff0ef          	jal	80001392 <uvmfree>
    return 0;
    80001b0e:	4481                	li	s1,0
    80001b10:	b7e9                	j	80001ada <proc_pagetable+0x4c>

0000000080001b12 <proc_freepagetable>:
{
    80001b12:	1101                	addi	sp,sp,-32
    80001b14:	ec06                	sd	ra,24(sp)
    80001b16:	e822                	sd	s0,16(sp)
    80001b18:	e426                	sd	s1,8(sp)
    80001b1a:	e04a                	sd	s2,0(sp)
    80001b1c:	1000                	addi	s0,sp,32
    80001b1e:	84aa                	mv	s1,a0
    80001b20:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b22:	4681                	li	a3,0
    80001b24:	4605                	li	a2,1
    80001b26:	040005b7          	lui	a1,0x4000
    80001b2a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b2c:	05b2                	slli	a1,a1,0xc
    80001b2e:	e90ff0ef          	jal	800011be <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001b32:	4681                	li	a3,0
    80001b34:	4605                	li	a2,1
    80001b36:	020005b7          	lui	a1,0x2000
    80001b3a:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b3c:	05b6                	slli	a1,a1,0xd
    80001b3e:	8526                	mv	a0,s1
    80001b40:	e7eff0ef          	jal	800011be <uvmunmap>
  uvmfree(pagetable, sz);
    80001b44:	85ca                	mv	a1,s2
    80001b46:	8526                	mv	a0,s1
    80001b48:	84bff0ef          	jal	80001392 <uvmfree>
}
    80001b4c:	60e2                	ld	ra,24(sp)
    80001b4e:	6442                	ld	s0,16(sp)
    80001b50:	64a2                	ld	s1,8(sp)
    80001b52:	6902                	ld	s2,0(sp)
    80001b54:	6105                	addi	sp,sp,32
    80001b56:	8082                	ret

0000000080001b58 <freeproc>:
{
    80001b58:	1101                	addi	sp,sp,-32
    80001b5a:	ec06                	sd	ra,24(sp)
    80001b5c:	e822                	sd	s0,16(sp)
    80001b5e:	e426                	sd	s1,8(sp)
    80001b60:	1000                	addi	s0,sp,32
    80001b62:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001b64:	6d28                	ld	a0,88(a0)
    80001b66:	c119                	beqz	a0,80001b6c <freeproc+0x14>
    kfree((void*)p->trapframe);
    80001b68:	eb5fe0ef          	jal	80000a1c <kfree>
  p->trapframe = 0;
    80001b6c:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001b70:	68a8                	ld	a0,80(s1)
    80001b72:	c501                	beqz	a0,80001b7a <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001b74:	64ac                	ld	a1,72(s1)
    80001b76:	f9dff0ef          	jal	80001b12 <proc_freepagetable>
  p->pagetable = 0;
    80001b7a:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001b7e:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001b82:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80001b86:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80001b8a:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001b8e:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001b92:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001b96:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001b9a:	0004ac23          	sw	zero,24(s1)
}
    80001b9e:	60e2                	ld	ra,24(sp)
    80001ba0:	6442                	ld	s0,16(sp)
    80001ba2:	64a2                	ld	s1,8(sp)
    80001ba4:	6105                	addi	sp,sp,32
    80001ba6:	8082                	ret

0000000080001ba8 <allocproc>:
{
    80001ba8:	1101                	addi	sp,sp,-32
    80001baa:	ec06                	sd	ra,24(sp)
    80001bac:	e822                	sd	s0,16(sp)
    80001bae:	e426                	sd	s1,8(sp)
    80001bb0:	e04a                	sd	s2,0(sp)
    80001bb2:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001bb4:	00011497          	auipc	s1,0x11
    80001bb8:	cd448493          	addi	s1,s1,-812 # 80012888 <proc>
    80001bbc:	00017917          	auipc	s2,0x17
    80001bc0:	4cc90913          	addi	s2,s2,1228 # 80019088 <tickslock>
    acquire(&p->lock);
    80001bc4:	8526                	mv	a0,s1
    80001bc6:	808ff0ef          	jal	80000bce <acquire>
    if(p->state == UNUSED) {
    80001bca:	4c9c                	lw	a5,24(s1)
    80001bcc:	cb91                	beqz	a5,80001be0 <allocproc+0x38>
      release(&p->lock);
    80001bce:	8526                	mv	a0,s1
    80001bd0:	896ff0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001bd4:	1a048493          	addi	s1,s1,416
    80001bd8:	ff2496e3          	bne	s1,s2,80001bc4 <allocproc+0x1c>
  return 0;
    80001bdc:	4481                	li	s1,0
    80001bde:	a8bd                	j	80001c5c <allocproc+0xb4>
  p->pid = allocpid();
    80001be0:	dbbff0ef          	jal	8000199a <allocpid>
    80001be4:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001be6:	4785                	li	a5,1
    80001be8:	cc9c                	sw	a5,24(s1)
  acquire(&tickslock);
    80001bea:	00017517          	auipc	a0,0x17
    80001bee:	49e50513          	addi	a0,a0,1182 # 80019088 <tickslock>
    80001bf2:	fddfe0ef          	jal	80000bce <acquire>
  p->ctime = ticks;
    80001bf6:	00008797          	auipc	a5,0x8
    80001bfa:	7527e783          	lwu	a5,1874(a5) # 8000a348 <ticks>
    80001bfe:	16f4b423          	sd	a5,360(s1)
  p->rtime = 0;
    80001c02:	1604b823          	sd	zero,368(s1)
  p->etime = 0;
    80001c06:	1604bc23          	sd	zero,376(s1)
  p->nice = 0;           // Default nice value
    80001c0a:	1804a023          	sw	zero,384(s1)
  p->vruntime = 0;       // Initialize virtual runtime
    80001c0e:	1804b423          	sd	zero,392(s1)
  p->timeslice = 0;      // Will be calculated when scheduled
    80001c12:	1804b823          	sd	zero,400(s1)
  p->last_run = ticks;   // Initialize last run time
    80001c16:	18f4bc23          	sd	a5,408(s1)
  release(&tickslock);
    80001c1a:	00017517          	auipc	a0,0x17
    80001c1e:	46e50513          	addi	a0,a0,1134 # 80019088 <tickslock>
    80001c22:	844ff0ef          	jal	80000c66 <release>
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001c26:	ed9fe0ef          	jal	80000afe <kalloc>
    80001c2a:	892a                	mv	s2,a0
    80001c2c:	eca8                	sd	a0,88(s1)
    80001c2e:	cd15                	beqz	a0,80001c6a <allocproc+0xc2>
  p->pagetable = proc_pagetable(p);
    80001c30:	8526                	mv	a0,s1
    80001c32:	e5dff0ef          	jal	80001a8e <proc_pagetable>
    80001c36:	892a                	mv	s2,a0
    80001c38:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001c3a:	c121                	beqz	a0,80001c7a <allocproc+0xd2>
  memset(&p->context, 0, sizeof(p->context));
    80001c3c:	07000613          	li	a2,112
    80001c40:	4581                	li	a1,0
    80001c42:	06048513          	addi	a0,s1,96
    80001c46:	85cff0ef          	jal	80000ca2 <memset>
  p->context.ra = (uint64)forkret;
    80001c4a:	00000797          	auipc	a5,0x0
    80001c4e:	cb878793          	addi	a5,a5,-840 # 80001902 <forkret>
    80001c52:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001c54:	60bc                	ld	a5,64(s1)
    80001c56:	6705                	lui	a4,0x1
    80001c58:	97ba                	add	a5,a5,a4
    80001c5a:	f4bc                	sd	a5,104(s1)
}
    80001c5c:	8526                	mv	a0,s1
    80001c5e:	60e2                	ld	ra,24(sp)
    80001c60:	6442                	ld	s0,16(sp)
    80001c62:	64a2                	ld	s1,8(sp)
    80001c64:	6902                	ld	s2,0(sp)
    80001c66:	6105                	addi	sp,sp,32
    80001c68:	8082                	ret
    freeproc(p);
    80001c6a:	8526                	mv	a0,s1
    80001c6c:	eedff0ef          	jal	80001b58 <freeproc>
    release(&p->lock);
    80001c70:	8526                	mv	a0,s1
    80001c72:	ff5fe0ef          	jal	80000c66 <release>
    return 0;
    80001c76:	84ca                	mv	s1,s2
    80001c78:	b7d5                	j	80001c5c <allocproc+0xb4>
    freeproc(p);
    80001c7a:	8526                	mv	a0,s1
    80001c7c:	eddff0ef          	jal	80001b58 <freeproc>
    release(&p->lock);
    80001c80:	8526                	mv	a0,s1
    80001c82:	fe5fe0ef          	jal	80000c66 <release>
    return 0;
    80001c86:	84ca                	mv	s1,s2
    80001c88:	bfd1                	j	80001c5c <allocproc+0xb4>

0000000080001c8a <userinit>:
{
    80001c8a:	1101                	addi	sp,sp,-32
    80001c8c:	ec06                	sd	ra,24(sp)
    80001c8e:	e822                	sd	s0,16(sp)
    80001c90:	e426                	sd	s1,8(sp)
    80001c92:	1000                	addi	s0,sp,32
  p = allocproc();
    80001c94:	f15ff0ef          	jal	80001ba8 <allocproc>
    80001c98:	84aa                	mv	s1,a0
  initproc = p;
    80001c9a:	00008797          	auipc	a5,0x8
    80001c9e:	6aa7b323          	sd	a0,1702(a5) # 8000a340 <initproc>
  p->cwd = namei("/");
    80001ca2:	00005517          	auipc	a0,0x5
    80001ca6:	4ee50513          	addi	a0,a0,1262 # 80007190 <etext+0x190>
    80001caa:	02a020ef          	jal	80003cd4 <namei>
    80001cae:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001cb2:	478d                	li	a5,3
    80001cb4:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001cb6:	8526                	mv	a0,s1
    80001cb8:	faffe0ef          	jal	80000c66 <release>
}
    80001cbc:	60e2                	ld	ra,24(sp)
    80001cbe:	6442                	ld	s0,16(sp)
    80001cc0:	64a2                	ld	s1,8(sp)
    80001cc2:	6105                	addi	sp,sp,32
    80001cc4:	8082                	ret

0000000080001cc6 <growproc>:
{
    80001cc6:	1101                	addi	sp,sp,-32
    80001cc8:	ec06                	sd	ra,24(sp)
    80001cca:	e822                	sd	s0,16(sp)
    80001ccc:	e426                	sd	s1,8(sp)
    80001cce:	e04a                	sd	s2,0(sp)
    80001cd0:	1000                	addi	s0,sp,32
    80001cd2:	892a                	mv	s2,a0
  struct proc *p = myproc();
    80001cd4:	bffff0ef          	jal	800018d2 <myproc>
    80001cd8:	84aa                	mv	s1,a0
  sz = p->sz;
    80001cda:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001cdc:	01204c63          	bgtz	s2,80001cf4 <growproc+0x2e>
  } else if(n < 0){
    80001ce0:	02094463          	bltz	s2,80001d08 <growproc+0x42>
  p->sz = sz;
    80001ce4:	e4ac                	sd	a1,72(s1)
  return 0;
    80001ce6:	4501                	li	a0,0
}
    80001ce8:	60e2                	ld	ra,24(sp)
    80001cea:	6442                	ld	s0,16(sp)
    80001cec:	64a2                	ld	s1,8(sp)
    80001cee:	6902                	ld	s2,0(sp)
    80001cf0:	6105                	addi	sp,sp,32
    80001cf2:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001cf4:	4691                	li	a3,4
    80001cf6:	00b90633          	add	a2,s2,a1
    80001cfa:	6928                	ld	a0,80(a0)
    80001cfc:	d90ff0ef          	jal	8000128c <uvmalloc>
    80001d00:	85aa                	mv	a1,a0
    80001d02:	f16d                	bnez	a0,80001ce4 <growproc+0x1e>
      return -1;
    80001d04:	557d                	li	a0,-1
    80001d06:	b7cd                	j	80001ce8 <growproc+0x22>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001d08:	00b90633          	add	a2,s2,a1
    80001d0c:	6928                	ld	a0,80(a0)
    80001d0e:	d3aff0ef          	jal	80001248 <uvmdealloc>
    80001d12:	85aa                	mv	a1,a0
    80001d14:	bfc1                	j	80001ce4 <growproc+0x1e>

0000000080001d16 <kfork>:
{
    80001d16:	7139                	addi	sp,sp,-64
    80001d18:	fc06                	sd	ra,56(sp)
    80001d1a:	f822                	sd	s0,48(sp)
    80001d1c:	f04a                	sd	s2,32(sp)
    80001d1e:	e456                	sd	s5,8(sp)
    80001d20:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001d22:	bb1ff0ef          	jal	800018d2 <myproc>
    80001d26:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80001d28:	e81ff0ef          	jal	80001ba8 <allocproc>
    80001d2c:	0e050a63          	beqz	a0,80001e20 <kfork+0x10a>
    80001d30:	e852                	sd	s4,16(sp)
    80001d32:	8a2a                	mv	s4,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001d34:	048ab603          	ld	a2,72(s5)
    80001d38:	692c                	ld	a1,80(a0)
    80001d3a:	050ab503          	ld	a0,80(s5)
    80001d3e:	e86ff0ef          	jal	800013c4 <uvmcopy>
    80001d42:	04054a63          	bltz	a0,80001d96 <kfork+0x80>
    80001d46:	f426                	sd	s1,40(sp)
    80001d48:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001d4a:	048ab783          	ld	a5,72(s5)
    80001d4e:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001d52:	058ab683          	ld	a3,88(s5)
    80001d56:	87b6                	mv	a5,a3
    80001d58:	058a3703          	ld	a4,88(s4)
    80001d5c:	12068693          	addi	a3,a3,288
    80001d60:	0007b803          	ld	a6,0(a5)
    80001d64:	6788                	ld	a0,8(a5)
    80001d66:	6b8c                	ld	a1,16(a5)
    80001d68:	6f90                	ld	a2,24(a5)
    80001d6a:	01073023          	sd	a6,0(a4) # 1000 <_entry-0x7ffff000>
    80001d6e:	e708                	sd	a0,8(a4)
    80001d70:	eb0c                	sd	a1,16(a4)
    80001d72:	ef10                	sd	a2,24(a4)
    80001d74:	02078793          	addi	a5,a5,32
    80001d78:	02070713          	addi	a4,a4,32
    80001d7c:	fed792e3          	bne	a5,a3,80001d60 <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001d80:	058a3783          	ld	a5,88(s4)
    80001d84:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001d88:	0d0a8493          	addi	s1,s5,208
    80001d8c:	0d0a0913          	addi	s2,s4,208
    80001d90:	150a8993          	addi	s3,s5,336
    80001d94:	a831                	j	80001db0 <kfork+0x9a>
    freeproc(np);
    80001d96:	8552                	mv	a0,s4
    80001d98:	dc1ff0ef          	jal	80001b58 <freeproc>
    release(&np->lock);
    80001d9c:	8552                	mv	a0,s4
    80001d9e:	ec9fe0ef          	jal	80000c66 <release>
    return -1;
    80001da2:	597d                	li	s2,-1
    80001da4:	6a42                	ld	s4,16(sp)
    80001da6:	a0b5                	j	80001e12 <kfork+0xfc>
  for(i = 0; i < NOFILE; i++)
    80001da8:	04a1                	addi	s1,s1,8
    80001daa:	0921                	addi	s2,s2,8
    80001dac:	01348963          	beq	s1,s3,80001dbe <kfork+0xa8>
    if(p->ofile[i])
    80001db0:	6088                	ld	a0,0(s1)
    80001db2:	d97d                	beqz	a0,80001da8 <kfork+0x92>
      np->ofile[i] = filedup(p->ofile[i]);
    80001db4:	4ba020ef          	jal	8000426e <filedup>
    80001db8:	00a93023          	sd	a0,0(s2)
    80001dbc:	b7f5                	j	80001da8 <kfork+0x92>
  np->cwd = idup(p->cwd);
    80001dbe:	150ab503          	ld	a0,336(s5)
    80001dc2:	6c6010ef          	jal	80003488 <idup>
    80001dc6:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001dca:	4641                	li	a2,16
    80001dcc:	158a8593          	addi	a1,s5,344
    80001dd0:	158a0513          	addi	a0,s4,344
    80001dd4:	80cff0ef          	jal	80000de0 <safestrcpy>
  pid = np->pid;
    80001dd8:	030a2903          	lw	s2,48(s4)
  release(&np->lock);
    80001ddc:	8552                	mv	a0,s4
    80001dde:	e89fe0ef          	jal	80000c66 <release>
  acquire(&wait_lock);
    80001de2:	00010497          	auipc	s1,0x10
    80001de6:	68e48493          	addi	s1,s1,1678 # 80012470 <wait_lock>
    80001dea:	8526                	mv	a0,s1
    80001dec:	de3fe0ef          	jal	80000bce <acquire>
  np->parent = p;
    80001df0:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001df4:	8526                	mv	a0,s1
    80001df6:	e71fe0ef          	jal	80000c66 <release>
  acquire(&np->lock);
    80001dfa:	8552                	mv	a0,s4
    80001dfc:	dd3fe0ef          	jal	80000bce <acquire>
  np->state = RUNNABLE;
    80001e00:	478d                	li	a5,3
    80001e02:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001e06:	8552                	mv	a0,s4
    80001e08:	e5ffe0ef          	jal	80000c66 <release>
  return pid;
    80001e0c:	74a2                	ld	s1,40(sp)
    80001e0e:	69e2                	ld	s3,24(sp)
    80001e10:	6a42                	ld	s4,16(sp)
}
    80001e12:	854a                	mv	a0,s2
    80001e14:	70e2                	ld	ra,56(sp)
    80001e16:	7442                	ld	s0,48(sp)
    80001e18:	7902                	ld	s2,32(sp)
    80001e1a:	6aa2                	ld	s5,8(sp)
    80001e1c:	6121                	addi	sp,sp,64
    80001e1e:	8082                	ret
    return -1;
    80001e20:	597d                	li	s2,-1
    80001e22:	bfc5                	j	80001e12 <kfork+0xfc>

0000000080001e24 <scheduler>:
{
    80001e24:	7159                	addi	sp,sp,-112
    80001e26:	f486                	sd	ra,104(sp)
    80001e28:	f0a2                	sd	s0,96(sp)
    80001e2a:	eca6                	sd	s1,88(sp)
    80001e2c:	e8ca                	sd	s2,80(sp)
    80001e2e:	e4ce                	sd	s3,72(sp)
    80001e30:	e0d2                	sd	s4,64(sp)
    80001e32:	fc56                	sd	s5,56(sp)
    80001e34:	f85a                	sd	s6,48(sp)
    80001e36:	f45e                	sd	s7,40(sp)
    80001e38:	f062                	sd	s8,32(sp)
    80001e3a:	ec66                	sd	s9,24(sp)
    80001e3c:	e86a                	sd	s10,16(sp)
    80001e3e:	e46e                	sd	s11,8(sp)
    80001e40:	1880                	addi	s0,sp,112
    80001e42:	8792                	mv	a5,tp
  int id = r_tp();
    80001e44:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001e46:	00779d13          	slli	s10,a5,0x7
    80001e4a:	00010717          	auipc	a4,0x10
    80001e4e:	60e70713          	addi	a4,a4,1550 # 80012458 <pid_lock>
    80001e52:	976a                	add	a4,a4,s10
    80001e54:	02073823          	sd	zero,48(a4)
      swtch(&c->context, &selected->context);
    80001e58:	00010717          	auipc	a4,0x10
    80001e5c:	63870713          	addi	a4,a4,1592 # 80012490 <cpus+0x8>
    80001e60:	9d3a                	add	s10,s10,a4
    uint64 min_vruntime = 0;
    80001e62:	4b81                	li	s7,0
      if(p->state == RUNNABLE) {
    80001e64:	4a0d                	li	s4,3
    for(p = proc; p < &proc[NPROC]; p++) {
    80001e66:	00017997          	auipc	s3,0x17
    80001e6a:	22298993          	addi	s3,s3,546 # 80019088 <tickslock>
      selected->state = RUNNING;
    80001e6e:	4d91                	li	s11,4
      c->proc = selected;
    80001e70:	079e                	slli	a5,a5,0x7
    80001e72:	00010c17          	auipc	s8,0x10
    80001e76:	5e6c0c13          	addi	s8,s8,1510 # 80012458 <pid_lock>
    80001e7a:	9c3e                	add	s8,s8,a5
      selected->last_run = ticks;
    80001e7c:	00008c97          	auipc	s9,0x8
    80001e80:	4ccc8c93          	addi	s9,s9,1228 # 8000a348 <ticks>
    80001e84:	a0f9                	j	80001f52 <scheduler+0x12e>
          release(&p->lock);
    80001e86:	8526                	mv	a0,s1
    80001e88:	ddffe0ef          	jal	80000c66 <release>
    80001e8c:	a021                	j	80001e94 <scheduler+0x70>
        release(&p->lock);
    80001e8e:	8526                	mv	a0,s1
    80001e90:	dd7fe0ef          	jal	80000c66 <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001e94:	1a048493          	addi	s1,s1,416
    80001e98:	03348563          	beq	s1,s3,80001ec2 <scheduler+0x9e>
      acquire(&p->lock);
    80001e9c:	8526                	mv	a0,s1
    80001e9e:	d31fe0ef          	jal	80000bce <acquire>
      if(p->state == RUNNABLE) {
    80001ea2:	4c9c                	lw	a5,24(s1)
    80001ea4:	ff4795e3          	bne	a5,s4,80001e8e <scheduler+0x6a>
        if(selected == 0 || p->vruntime < min_vruntime) {
    80001ea8:	00090963          	beqz	s2,80001eba <scheduler+0x96>
    80001eac:	1884b783          	ld	a5,392(s1)
    80001eb0:	fd57fbe3          	bgeu	a5,s5,80001e86 <scheduler+0x62>
            release(&selected->lock);
    80001eb4:	854a                	mv	a0,s2
    80001eb6:	db1fe0ef          	jal	80000c66 <release>
          min_vruntime = p->vruntime;
    80001eba:	1884ba83          	ld	s5,392(s1)
          selected = p;
    80001ebe:	8926                	mv	s2,s1
          min_vruntime = p->vruntime;
    80001ec0:	bfd1                	j	80001e94 <scheduler+0x70>
    if(selected != 0) {
    80001ec2:	0a090d63          	beqz	s2,80001f7c <scheduler+0x158>
    uint64 timeslice = calc_timeslice(runnable_count);
    80001ec6:	855a                	mv	a0,s6
    80001ec8:	ba5ff0ef          	jal	80001a6c <calc_timeslice>
      selected->timeslice = timeslice;
    80001ecc:	18a93823          	sd	a0,400(s2)
      selected->state = RUNNING;
    80001ed0:	01b92c23          	sw	s11,24(s2)
      c->proc = selected;
    80001ed4:	032c3823          	sd	s2,48(s8)
      acquire(&tickslock);
    80001ed8:	00017517          	auipc	a0,0x17
    80001edc:	1b050513          	addi	a0,a0,432 # 80019088 <tickslock>
    80001ee0:	ceffe0ef          	jal	80000bce <acquire>
      selected->last_run = ticks;
    80001ee4:	000ce783          	lwu	a5,0(s9)
    80001ee8:	18f93c23          	sd	a5,408(s2)
      release(&tickslock);
    80001eec:	00017517          	auipc	a0,0x17
    80001ef0:	19c50513          	addi	a0,a0,412 # 80019088 <tickslock>
    80001ef4:	d73fe0ef          	jal	80000c66 <release>
      swtch(&c->context, &selected->context);
    80001ef8:	06090593          	addi	a1,s2,96
    80001efc:	856a                	mv	a0,s10
    80001efe:	628000ef          	jal	80002526 <swtch>
      acquire(&tickslock);
    80001f02:	00017517          	auipc	a0,0x17
    80001f06:	18650513          	addi	a0,a0,390 # 80019088 <tickslock>
    80001f0a:	cc5fe0ef          	jal	80000bce <acquire>
      uint64 runtime = ticks - selected->last_run;
    80001f0e:	000ce483          	lwu	s1,0(s9)
    80001f12:	19893783          	ld	a5,408(s2)
    80001f16:	8c9d                	sub	s1,s1,a5
      uint64 weight = calc_weight(selected->nice);
    80001f18:	18092503          	lw	a0,384(s2)
    80001f1c:	abdff0ef          	jal	800019d8 <calc_weight>
      selected->vruntime += (runtime * 1024) / weight; // Normalize by weight
    80001f20:	00a49793          	slli	a5,s1,0xa
    80001f24:	02a7d733          	divu	a4,a5,a0
    80001f28:	18893783          	ld	a5,392(s2)
    80001f2c:	97ba                	add	a5,a5,a4
    80001f2e:	18f93423          	sd	a5,392(s2)
      selected->rtime += runtime;
    80001f32:	17093783          	ld	a5,368(s2)
    80001f36:	97a6                	add	a5,a5,s1
    80001f38:	16f93823          	sd	a5,368(s2)
      release(&tickslock);
    80001f3c:	00017517          	auipc	a0,0x17
    80001f40:	14c50513          	addi	a0,a0,332 # 80019088 <tickslock>
    80001f44:	d23fe0ef          	jal	80000c66 <release>
      c->proc = 0;
    80001f48:	020c3823          	sd	zero,48(s8)
      release(&selected->lock);
    80001f4c:	854a                	mv	a0,s2
    80001f4e:	d19fe0ef          	jal	80000c66 <release>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001f52:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001f56:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001f5a:	10079073          	csrw	sstatus,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001f5e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80001f62:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001f64:	10079073          	csrw	sstatus,a5
    int runnable_count = count_runnable();
    80001f68:	ad1ff0ef          	jal	80001a38 <count_runnable>
    80001f6c:	8b2a                	mv	s6,a0
    uint64 min_vruntime = 0;
    80001f6e:	8ade                	mv	s5,s7
    struct proc *selected = 0;
    80001f70:	895e                	mv	s2,s7
    for(p = proc; p < &proc[NPROC]; p++) {
    80001f72:	00011497          	auipc	s1,0x11
    80001f76:	91648493          	addi	s1,s1,-1770 # 80012888 <proc>
    80001f7a:	b70d                	j	80001e9c <scheduler+0x78>
      asm volatile("wfi");
    80001f7c:	10500073          	wfi
    80001f80:	bfc9                	j	80001f52 <scheduler+0x12e>

0000000080001f82 <sched>:
{
    80001f82:	7179                	addi	sp,sp,-48
    80001f84:	f406                	sd	ra,40(sp)
    80001f86:	f022                	sd	s0,32(sp)
    80001f88:	ec26                	sd	s1,24(sp)
    80001f8a:	e84a                	sd	s2,16(sp)
    80001f8c:	e44e                	sd	s3,8(sp)
    80001f8e:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001f90:	943ff0ef          	jal	800018d2 <myproc>
    80001f94:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001f96:	bcffe0ef          	jal	80000b64 <holding>
    80001f9a:	c92d                	beqz	a0,8000200c <sched+0x8a>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001f9c:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80001f9e:	2781                	sext.w	a5,a5
    80001fa0:	079e                	slli	a5,a5,0x7
    80001fa2:	00010717          	auipc	a4,0x10
    80001fa6:	4b670713          	addi	a4,a4,1206 # 80012458 <pid_lock>
    80001faa:	97ba                	add	a5,a5,a4
    80001fac:	0a87a703          	lw	a4,168(a5)
    80001fb0:	4785                	li	a5,1
    80001fb2:	06f71363          	bne	a4,a5,80002018 <sched+0x96>
  if(p->state == RUNNING)
    80001fb6:	4c98                	lw	a4,24(s1)
    80001fb8:	4791                	li	a5,4
    80001fba:	06f70563          	beq	a4,a5,80002024 <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001fbe:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001fc2:	8b89                	andi	a5,a5,2
  if(intr_get())
    80001fc4:	e7b5                	bnez	a5,80002030 <sched+0xae>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001fc6:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001fc8:	00010917          	auipc	s2,0x10
    80001fcc:	49090913          	addi	s2,s2,1168 # 80012458 <pid_lock>
    80001fd0:	2781                	sext.w	a5,a5
    80001fd2:	079e                	slli	a5,a5,0x7
    80001fd4:	97ca                	add	a5,a5,s2
    80001fd6:	0ac7a983          	lw	s3,172(a5)
    80001fda:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001fdc:	2781                	sext.w	a5,a5
    80001fde:	079e                	slli	a5,a5,0x7
    80001fe0:	00010597          	auipc	a1,0x10
    80001fe4:	4b058593          	addi	a1,a1,1200 # 80012490 <cpus+0x8>
    80001fe8:	95be                	add	a1,a1,a5
    80001fea:	06048513          	addi	a0,s1,96
    80001fee:	538000ef          	jal	80002526 <swtch>
    80001ff2:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001ff4:	2781                	sext.w	a5,a5
    80001ff6:	079e                	slli	a5,a5,0x7
    80001ff8:	993e                	add	s2,s2,a5
    80001ffa:	0b392623          	sw	s3,172(s2)
}
    80001ffe:	70a2                	ld	ra,40(sp)
    80002000:	7402                	ld	s0,32(sp)
    80002002:	64e2                	ld	s1,24(sp)
    80002004:	6942                	ld	s2,16(sp)
    80002006:	69a2                	ld	s3,8(sp)
    80002008:	6145                	addi	sp,sp,48
    8000200a:	8082                	ret
    panic("sched p->lock");
    8000200c:	00005517          	auipc	a0,0x5
    80002010:	18c50513          	addi	a0,a0,396 # 80007198 <etext+0x198>
    80002014:	fccfe0ef          	jal	800007e0 <panic>
    panic("sched locks");
    80002018:	00005517          	auipc	a0,0x5
    8000201c:	19050513          	addi	a0,a0,400 # 800071a8 <etext+0x1a8>
    80002020:	fc0fe0ef          	jal	800007e0 <panic>
    panic("sched RUNNING");
    80002024:	00005517          	auipc	a0,0x5
    80002028:	19450513          	addi	a0,a0,404 # 800071b8 <etext+0x1b8>
    8000202c:	fb4fe0ef          	jal	800007e0 <panic>
    panic("sched interruptible");
    80002030:	00005517          	auipc	a0,0x5
    80002034:	19850513          	addi	a0,a0,408 # 800071c8 <etext+0x1c8>
    80002038:	fa8fe0ef          	jal	800007e0 <panic>

000000008000203c <yield>:
{
    8000203c:	1101                	addi	sp,sp,-32
    8000203e:	ec06                	sd	ra,24(sp)
    80002040:	e822                	sd	s0,16(sp)
    80002042:	e426                	sd	s1,8(sp)
    80002044:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80002046:	88dff0ef          	jal	800018d2 <myproc>
    8000204a:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000204c:	b83fe0ef          	jal	80000bce <acquire>
  p->state = RUNNABLE;
    80002050:	478d                	li	a5,3
    80002052:	cc9c                	sw	a5,24(s1)
  sched();
    80002054:	f2fff0ef          	jal	80001f82 <sched>
  release(&p->lock);
    80002058:	8526                	mv	a0,s1
    8000205a:	c0dfe0ef          	jal	80000c66 <release>
}
    8000205e:	60e2                	ld	ra,24(sp)
    80002060:	6442                	ld	s0,16(sp)
    80002062:	64a2                	ld	s1,8(sp)
    80002064:	6105                	addi	sp,sp,32
    80002066:	8082                	ret

0000000080002068 <sleep>:

// Sleep on channel chan, releasing condition lock lk.
// Re-acquires lk when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    80002068:	7179                	addi	sp,sp,-48
    8000206a:	f406                	sd	ra,40(sp)
    8000206c:	f022                	sd	s0,32(sp)
    8000206e:	ec26                	sd	s1,24(sp)
    80002070:	e84a                	sd	s2,16(sp)
    80002072:	e44e                	sd	s3,8(sp)
    80002074:	1800                	addi	s0,sp,48
    80002076:	89aa                	mv	s3,a0
    80002078:	892e                	mv	s2,a1
  struct proc *p = myproc();
    8000207a:	859ff0ef          	jal	800018d2 <myproc>
    8000207e:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    80002080:	b4ffe0ef          	jal	80000bce <acquire>
  release(lk);
    80002084:	854a                	mv	a0,s2
    80002086:	be1fe0ef          	jal	80000c66 <release>

  // Go to sleep.
  p->chan = chan;
    8000208a:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    8000208e:	4789                	li	a5,2
    80002090:	cc9c                	sw	a5,24(s1)

  sched();
    80002092:	ef1ff0ef          	jal	80001f82 <sched>

  // Tidy up.
  p->chan = 0;
    80002096:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    8000209a:	8526                	mv	a0,s1
    8000209c:	bcbfe0ef          	jal	80000c66 <release>
  acquire(lk);
    800020a0:	854a                	mv	a0,s2
    800020a2:	b2dfe0ef          	jal	80000bce <acquire>
}
    800020a6:	70a2                	ld	ra,40(sp)
    800020a8:	7402                	ld	s0,32(sp)
    800020aa:	64e2                	ld	s1,24(sp)
    800020ac:	6942                	ld	s2,16(sp)
    800020ae:	69a2                	ld	s3,8(sp)
    800020b0:	6145                	addi	sp,sp,48
    800020b2:	8082                	ret

00000000800020b4 <wakeup>:

// Wake up all processes sleeping on channel chan.
// Caller should hold the condition lock.
void
wakeup(void *chan)
{
    800020b4:	7139                	addi	sp,sp,-64
    800020b6:	fc06                	sd	ra,56(sp)
    800020b8:	f822                	sd	s0,48(sp)
    800020ba:	f426                	sd	s1,40(sp)
    800020bc:	f04a                	sd	s2,32(sp)
    800020be:	ec4e                	sd	s3,24(sp)
    800020c0:	e852                	sd	s4,16(sp)
    800020c2:	e456                	sd	s5,8(sp)
    800020c4:	0080                	addi	s0,sp,64
    800020c6:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    800020c8:	00010497          	auipc	s1,0x10
    800020cc:	7c048493          	addi	s1,s1,1984 # 80012888 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    800020d0:	4989                	li	s3,2
        p->state = RUNNABLE;
    800020d2:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    800020d4:	00017917          	auipc	s2,0x17
    800020d8:	fb490913          	addi	s2,s2,-76 # 80019088 <tickslock>
    800020dc:	a801                	j	800020ec <wakeup+0x38>
      }
      release(&p->lock);
    800020de:	8526                	mv	a0,s1
    800020e0:	b87fe0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    800020e4:	1a048493          	addi	s1,s1,416
    800020e8:	03248263          	beq	s1,s2,8000210c <wakeup+0x58>
    if(p != myproc()){
    800020ec:	fe6ff0ef          	jal	800018d2 <myproc>
    800020f0:	fea48ae3          	beq	s1,a0,800020e4 <wakeup+0x30>
      acquire(&p->lock);
    800020f4:	8526                	mv	a0,s1
    800020f6:	ad9fe0ef          	jal	80000bce <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    800020fa:	4c9c                	lw	a5,24(s1)
    800020fc:	ff3791e3          	bne	a5,s3,800020de <wakeup+0x2a>
    80002100:	709c                	ld	a5,32(s1)
    80002102:	fd479ee3          	bne	a5,s4,800020de <wakeup+0x2a>
        p->state = RUNNABLE;
    80002106:	0154ac23          	sw	s5,24(s1)
    8000210a:	bfd1                	j	800020de <wakeup+0x2a>
    }
  }
}
    8000210c:	70e2                	ld	ra,56(sp)
    8000210e:	7442                	ld	s0,48(sp)
    80002110:	74a2                	ld	s1,40(sp)
    80002112:	7902                	ld	s2,32(sp)
    80002114:	69e2                	ld	s3,24(sp)
    80002116:	6a42                	ld	s4,16(sp)
    80002118:	6aa2                	ld	s5,8(sp)
    8000211a:	6121                	addi	sp,sp,64
    8000211c:	8082                	ret

000000008000211e <reparent>:
{
    8000211e:	7179                	addi	sp,sp,-48
    80002120:	f406                	sd	ra,40(sp)
    80002122:	f022                	sd	s0,32(sp)
    80002124:	ec26                	sd	s1,24(sp)
    80002126:	e84a                	sd	s2,16(sp)
    80002128:	e44e                	sd	s3,8(sp)
    8000212a:	e052                	sd	s4,0(sp)
    8000212c:	1800                	addi	s0,sp,48
    8000212e:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80002130:	00010497          	auipc	s1,0x10
    80002134:	75848493          	addi	s1,s1,1880 # 80012888 <proc>
      pp->parent = initproc;
    80002138:	00008a17          	auipc	s4,0x8
    8000213c:	208a0a13          	addi	s4,s4,520 # 8000a340 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80002140:	00017997          	auipc	s3,0x17
    80002144:	f4898993          	addi	s3,s3,-184 # 80019088 <tickslock>
    80002148:	a029                	j	80002152 <reparent+0x34>
    8000214a:	1a048493          	addi	s1,s1,416
    8000214e:	01348b63          	beq	s1,s3,80002164 <reparent+0x46>
    if(pp->parent == p){
    80002152:	7c9c                	ld	a5,56(s1)
    80002154:	ff279be3          	bne	a5,s2,8000214a <reparent+0x2c>
      pp->parent = initproc;
    80002158:	000a3503          	ld	a0,0(s4)
    8000215c:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    8000215e:	f57ff0ef          	jal	800020b4 <wakeup>
    80002162:	b7e5                	j	8000214a <reparent+0x2c>
}
    80002164:	70a2                	ld	ra,40(sp)
    80002166:	7402                	ld	s0,32(sp)
    80002168:	64e2                	ld	s1,24(sp)
    8000216a:	6942                	ld	s2,16(sp)
    8000216c:	69a2                	ld	s3,8(sp)
    8000216e:	6a02                	ld	s4,0(sp)
    80002170:	6145                	addi	sp,sp,48
    80002172:	8082                	ret

0000000080002174 <kexit>:
{
    80002174:	7179                	addi	sp,sp,-48
    80002176:	f406                	sd	ra,40(sp)
    80002178:	f022                	sd	s0,32(sp)
    8000217a:	ec26                	sd	s1,24(sp)
    8000217c:	e84a                	sd	s2,16(sp)
    8000217e:	e44e                	sd	s3,8(sp)
    80002180:	e052                	sd	s4,0(sp)
    80002182:	1800                	addi	s0,sp,48
    80002184:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80002186:	f4cff0ef          	jal	800018d2 <myproc>
    8000218a:	89aa                	mv	s3,a0
  if(p == initproc)
    8000218c:	00008797          	auipc	a5,0x8
    80002190:	1b47b783          	ld	a5,436(a5) # 8000a340 <initproc>
    80002194:	0d050493          	addi	s1,a0,208
    80002198:	15050913          	addi	s2,a0,336
    8000219c:	00a79f63          	bne	a5,a0,800021ba <kexit+0x46>
    panic("init exiting");
    800021a0:	00005517          	auipc	a0,0x5
    800021a4:	04050513          	addi	a0,a0,64 # 800071e0 <etext+0x1e0>
    800021a8:	e38fe0ef          	jal	800007e0 <panic>
      fileclose(f);
    800021ac:	108020ef          	jal	800042b4 <fileclose>
      p->ofile[fd] = 0;
    800021b0:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    800021b4:	04a1                	addi	s1,s1,8
    800021b6:	01248563          	beq	s1,s2,800021c0 <kexit+0x4c>
    if(p->ofile[fd]){
    800021ba:	6088                	ld	a0,0(s1)
    800021bc:	f965                	bnez	a0,800021ac <kexit+0x38>
    800021be:	bfdd                	j	800021b4 <kexit+0x40>
  begin_op();
    800021c0:	4e9010ef          	jal	80003ea8 <begin_op>
  iput(p->cwd);
    800021c4:	1509b503          	ld	a0,336(s3)
    800021c8:	478010ef          	jal	80003640 <iput>
  end_op();
    800021cc:	547010ef          	jal	80003f12 <end_op>
  p->cwd = 0;
    800021d0:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    800021d4:	00010497          	auipc	s1,0x10
    800021d8:	29c48493          	addi	s1,s1,668 # 80012470 <wait_lock>
    800021dc:	8526                	mv	a0,s1
    800021de:	9f1fe0ef          	jal	80000bce <acquire>
  reparent(p);
    800021e2:	854e                	mv	a0,s3
    800021e4:	f3bff0ef          	jal	8000211e <reparent>
  wakeup(p->parent);
    800021e8:	0389b503          	ld	a0,56(s3)
    800021ec:	ec9ff0ef          	jal	800020b4 <wakeup>
  acquire(&p->lock);
    800021f0:	854e                	mv	a0,s3
    800021f2:	9ddfe0ef          	jal	80000bce <acquire>
  p->xstate = status;
    800021f6:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    800021fa:	4795                	li	a5,5
    800021fc:	00f9ac23          	sw	a5,24(s3)
  acquire(&tickslock);
    80002200:	00017517          	auipc	a0,0x17
    80002204:	e8850513          	addi	a0,a0,-376 # 80019088 <tickslock>
    80002208:	9c7fe0ef          	jal	80000bce <acquire>
  p->etime = ticks;
    8000220c:	00008797          	auipc	a5,0x8
    80002210:	13c7e783          	lwu	a5,316(a5) # 8000a348 <ticks>
    80002214:	16f9bc23          	sd	a5,376(s3)
  release(&tickslock);
    80002218:	00017517          	auipc	a0,0x17
    8000221c:	e7050513          	addi	a0,a0,-400 # 80019088 <tickslock>
    80002220:	a47fe0ef          	jal	80000c66 <release>
  release(&wait_lock);
    80002224:	8526                	mv	a0,s1
    80002226:	a41fe0ef          	jal	80000c66 <release>
  sched();
    8000222a:	d59ff0ef          	jal	80001f82 <sched>
  panic("zombie exit");
    8000222e:	00005517          	auipc	a0,0x5
    80002232:	fc250513          	addi	a0,a0,-62 # 800071f0 <etext+0x1f0>
    80002236:	daafe0ef          	jal	800007e0 <panic>

000000008000223a <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    8000223a:	7179                	addi	sp,sp,-48
    8000223c:	f406                	sd	ra,40(sp)
    8000223e:	f022                	sd	s0,32(sp)
    80002240:	ec26                	sd	s1,24(sp)
    80002242:	e84a                	sd	s2,16(sp)
    80002244:	e44e                	sd	s3,8(sp)
    80002246:	1800                	addi	s0,sp,48
    80002248:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    8000224a:	00010497          	auipc	s1,0x10
    8000224e:	63e48493          	addi	s1,s1,1598 # 80012888 <proc>
    80002252:	00017997          	auipc	s3,0x17
    80002256:	e3698993          	addi	s3,s3,-458 # 80019088 <tickslock>
    acquire(&p->lock);
    8000225a:	8526                	mv	a0,s1
    8000225c:	973fe0ef          	jal	80000bce <acquire>
    if(p->pid == pid){
    80002260:	589c                	lw	a5,48(s1)
    80002262:	01278b63          	beq	a5,s2,80002278 <kkill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002266:	8526                	mv	a0,s1
    80002268:	9fffe0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    8000226c:	1a048493          	addi	s1,s1,416
    80002270:	ff3495e3          	bne	s1,s3,8000225a <kkill+0x20>
  }
  return -1;
    80002274:	557d                	li	a0,-1
    80002276:	a819                	j	8000228c <kkill+0x52>
      p->killed = 1;
    80002278:	4785                	li	a5,1
    8000227a:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    8000227c:	4c98                	lw	a4,24(s1)
    8000227e:	4789                	li	a5,2
    80002280:	00f70d63          	beq	a4,a5,8000229a <kkill+0x60>
      release(&p->lock);
    80002284:	8526                	mv	a0,s1
    80002286:	9e1fe0ef          	jal	80000c66 <release>
      return 0;
    8000228a:	4501                	li	a0,0
}
    8000228c:	70a2                	ld	ra,40(sp)
    8000228e:	7402                	ld	s0,32(sp)
    80002290:	64e2                	ld	s1,24(sp)
    80002292:	6942                	ld	s2,16(sp)
    80002294:	69a2                	ld	s3,8(sp)
    80002296:	6145                	addi	sp,sp,48
    80002298:	8082                	ret
        p->state = RUNNABLE;
    8000229a:	478d                	li	a5,3
    8000229c:	cc9c                	sw	a5,24(s1)
    8000229e:	b7dd                	j	80002284 <kkill+0x4a>

00000000800022a0 <setkilled>:

void
setkilled(struct proc *p)
{
    800022a0:	1101                	addi	sp,sp,-32
    800022a2:	ec06                	sd	ra,24(sp)
    800022a4:	e822                	sd	s0,16(sp)
    800022a6:	e426                	sd	s1,8(sp)
    800022a8:	1000                	addi	s0,sp,32
    800022aa:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800022ac:	923fe0ef          	jal	80000bce <acquire>
  p->killed = 1;
    800022b0:	4785                	li	a5,1
    800022b2:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    800022b4:	8526                	mv	a0,s1
    800022b6:	9b1fe0ef          	jal	80000c66 <release>
}
    800022ba:	60e2                	ld	ra,24(sp)
    800022bc:	6442                	ld	s0,16(sp)
    800022be:	64a2                	ld	s1,8(sp)
    800022c0:	6105                	addi	sp,sp,32
    800022c2:	8082                	ret

00000000800022c4 <killed>:

int
killed(struct proc *p)
{
    800022c4:	1101                	addi	sp,sp,-32
    800022c6:	ec06                	sd	ra,24(sp)
    800022c8:	e822                	sd	s0,16(sp)
    800022ca:	e426                	sd	s1,8(sp)
    800022cc:	e04a                	sd	s2,0(sp)
    800022ce:	1000                	addi	s0,sp,32
    800022d0:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    800022d2:	8fdfe0ef          	jal	80000bce <acquire>
  k = p->killed;
    800022d6:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    800022da:	8526                	mv	a0,s1
    800022dc:	98bfe0ef          	jal	80000c66 <release>
  return k;
}
    800022e0:	854a                	mv	a0,s2
    800022e2:	60e2                	ld	ra,24(sp)
    800022e4:	6442                	ld	s0,16(sp)
    800022e6:	64a2                	ld	s1,8(sp)
    800022e8:	6902                	ld	s2,0(sp)
    800022ea:	6105                	addi	sp,sp,32
    800022ec:	8082                	ret

00000000800022ee <kwait>:
{
    800022ee:	715d                	addi	sp,sp,-80
    800022f0:	e486                	sd	ra,72(sp)
    800022f2:	e0a2                	sd	s0,64(sp)
    800022f4:	fc26                	sd	s1,56(sp)
    800022f6:	f84a                	sd	s2,48(sp)
    800022f8:	f44e                	sd	s3,40(sp)
    800022fa:	f052                	sd	s4,32(sp)
    800022fc:	ec56                	sd	s5,24(sp)
    800022fe:	e85a                	sd	s6,16(sp)
    80002300:	e45e                	sd	s7,8(sp)
    80002302:	e062                	sd	s8,0(sp)
    80002304:	0880                	addi	s0,sp,80
    80002306:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    80002308:	dcaff0ef          	jal	800018d2 <myproc>
    8000230c:	892a                	mv	s2,a0
  acquire(&wait_lock);
    8000230e:	00010517          	auipc	a0,0x10
    80002312:	16250513          	addi	a0,a0,354 # 80012470 <wait_lock>
    80002316:	8b9fe0ef          	jal	80000bce <acquire>
    havekids = 0;
    8000231a:	4b81                	li	s7,0
        if(pp->state == ZOMBIE){
    8000231c:	4a15                	li	s4,5
        havekids = 1;
    8000231e:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002320:	00017997          	auipc	s3,0x17
    80002324:	d6898993          	addi	s3,s3,-664 # 80019088 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80002328:	00010c17          	auipc	s8,0x10
    8000232c:	148c0c13          	addi	s8,s8,328 # 80012470 <wait_lock>
    80002330:	a871                	j	800023cc <kwait+0xde>
          pid = pp->pid;
    80002332:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    80002336:	000b0c63          	beqz	s6,8000234e <kwait+0x60>
    8000233a:	4691                	li	a3,4
    8000233c:	02c48613          	addi	a2,s1,44
    80002340:	85da                	mv	a1,s6
    80002342:	05093503          	ld	a0,80(s2)
    80002346:	aa0ff0ef          	jal	800015e6 <copyout>
    8000234a:	02054b63          	bltz	a0,80002380 <kwait+0x92>
          freeproc(pp);
    8000234e:	8526                	mv	a0,s1
    80002350:	809ff0ef          	jal	80001b58 <freeproc>
          release(&pp->lock);
    80002354:	8526                	mv	a0,s1
    80002356:	911fe0ef          	jal	80000c66 <release>
          release(&wait_lock);
    8000235a:	00010517          	auipc	a0,0x10
    8000235e:	11650513          	addi	a0,a0,278 # 80012470 <wait_lock>
    80002362:	905fe0ef          	jal	80000c66 <release>
}
    80002366:	854e                	mv	a0,s3
    80002368:	60a6                	ld	ra,72(sp)
    8000236a:	6406                	ld	s0,64(sp)
    8000236c:	74e2                	ld	s1,56(sp)
    8000236e:	7942                	ld	s2,48(sp)
    80002370:	79a2                	ld	s3,40(sp)
    80002372:	7a02                	ld	s4,32(sp)
    80002374:	6ae2                	ld	s5,24(sp)
    80002376:	6b42                	ld	s6,16(sp)
    80002378:	6ba2                	ld	s7,8(sp)
    8000237a:	6c02                	ld	s8,0(sp)
    8000237c:	6161                	addi	sp,sp,80
    8000237e:	8082                	ret
            release(&pp->lock);
    80002380:	8526                	mv	a0,s1
    80002382:	8e5fe0ef          	jal	80000c66 <release>
            release(&wait_lock);
    80002386:	00010517          	auipc	a0,0x10
    8000238a:	0ea50513          	addi	a0,a0,234 # 80012470 <wait_lock>
    8000238e:	8d9fe0ef          	jal	80000c66 <release>
            return -1;
    80002392:	59fd                	li	s3,-1
    80002394:	bfc9                	j	80002366 <kwait+0x78>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002396:	1a048493          	addi	s1,s1,416
    8000239a:	03348063          	beq	s1,s3,800023ba <kwait+0xcc>
      if(pp->parent == p){
    8000239e:	7c9c                	ld	a5,56(s1)
    800023a0:	ff279be3          	bne	a5,s2,80002396 <kwait+0xa8>
        acquire(&pp->lock);
    800023a4:	8526                	mv	a0,s1
    800023a6:	829fe0ef          	jal	80000bce <acquire>
        if(pp->state == ZOMBIE){
    800023aa:	4c9c                	lw	a5,24(s1)
    800023ac:	f94783e3          	beq	a5,s4,80002332 <kwait+0x44>
        release(&pp->lock);
    800023b0:	8526                	mv	a0,s1
    800023b2:	8b5fe0ef          	jal	80000c66 <release>
        havekids = 1;
    800023b6:	8756                	mv	a4,s5
    800023b8:	bff9                	j	80002396 <kwait+0xa8>
    if(!havekids || killed(p)){
    800023ba:	cf19                	beqz	a4,800023d8 <kwait+0xea>
    800023bc:	854a                	mv	a0,s2
    800023be:	f07ff0ef          	jal	800022c4 <killed>
    800023c2:	e919                	bnez	a0,800023d8 <kwait+0xea>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    800023c4:	85e2                	mv	a1,s8
    800023c6:	854a                	mv	a0,s2
    800023c8:	ca1ff0ef          	jal	80002068 <sleep>
    havekids = 0;
    800023cc:	875e                	mv	a4,s7
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800023ce:	00010497          	auipc	s1,0x10
    800023d2:	4ba48493          	addi	s1,s1,1210 # 80012888 <proc>
    800023d6:	b7e1                	j	8000239e <kwait+0xb0>
      release(&wait_lock);
    800023d8:	00010517          	auipc	a0,0x10
    800023dc:	09850513          	addi	a0,a0,152 # 80012470 <wait_lock>
    800023e0:	887fe0ef          	jal	80000c66 <release>
      return -1;
    800023e4:	59fd                	li	s3,-1
    800023e6:	b741                	j	80002366 <kwait+0x78>

00000000800023e8 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    800023e8:	7179                	addi	sp,sp,-48
    800023ea:	f406                	sd	ra,40(sp)
    800023ec:	f022                	sd	s0,32(sp)
    800023ee:	ec26                	sd	s1,24(sp)
    800023f0:	e84a                	sd	s2,16(sp)
    800023f2:	e44e                	sd	s3,8(sp)
    800023f4:	e052                	sd	s4,0(sp)
    800023f6:	1800                	addi	s0,sp,48
    800023f8:	84aa                	mv	s1,a0
    800023fa:	892e                	mv	s2,a1
    800023fc:	89b2                	mv	s3,a2
    800023fe:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80002400:	cd2ff0ef          	jal	800018d2 <myproc>
  if(user_dst){
    80002404:	cc99                	beqz	s1,80002422 <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    80002406:	86d2                	mv	a3,s4
    80002408:	864e                	mv	a2,s3
    8000240a:	85ca                	mv	a1,s2
    8000240c:	6928                	ld	a0,80(a0)
    8000240e:	9d8ff0ef          	jal	800015e6 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002412:	70a2                	ld	ra,40(sp)
    80002414:	7402                	ld	s0,32(sp)
    80002416:	64e2                	ld	s1,24(sp)
    80002418:	6942                	ld	s2,16(sp)
    8000241a:	69a2                	ld	s3,8(sp)
    8000241c:	6a02                	ld	s4,0(sp)
    8000241e:	6145                	addi	sp,sp,48
    80002420:	8082                	ret
    memmove((char *)dst, src, len);
    80002422:	000a061b          	sext.w	a2,s4
    80002426:	85ce                	mv	a1,s3
    80002428:	854a                	mv	a0,s2
    8000242a:	8d5fe0ef          	jal	80000cfe <memmove>
    return 0;
    8000242e:	8526                	mv	a0,s1
    80002430:	b7cd                	j	80002412 <either_copyout+0x2a>

0000000080002432 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80002432:	7179                	addi	sp,sp,-48
    80002434:	f406                	sd	ra,40(sp)
    80002436:	f022                	sd	s0,32(sp)
    80002438:	ec26                	sd	s1,24(sp)
    8000243a:	e84a                	sd	s2,16(sp)
    8000243c:	e44e                	sd	s3,8(sp)
    8000243e:	e052                	sd	s4,0(sp)
    80002440:	1800                	addi	s0,sp,48
    80002442:	892a                	mv	s2,a0
    80002444:	84ae                	mv	s1,a1
    80002446:	89b2                	mv	s3,a2
    80002448:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    8000244a:	c88ff0ef          	jal	800018d2 <myproc>
  if(user_src){
    8000244e:	cc99                	beqz	s1,8000246c <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    80002450:	86d2                	mv	a3,s4
    80002452:	864e                	mv	a2,s3
    80002454:	85ca                	mv	a1,s2
    80002456:	6928                	ld	a0,80(a0)
    80002458:	a72ff0ef          	jal	800016ca <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    8000245c:	70a2                	ld	ra,40(sp)
    8000245e:	7402                	ld	s0,32(sp)
    80002460:	64e2                	ld	s1,24(sp)
    80002462:	6942                	ld	s2,16(sp)
    80002464:	69a2                	ld	s3,8(sp)
    80002466:	6a02                	ld	s4,0(sp)
    80002468:	6145                	addi	sp,sp,48
    8000246a:	8082                	ret
    memmove(dst, (char*)src, len);
    8000246c:	000a061b          	sext.w	a2,s4
    80002470:	85ce                	mv	a1,s3
    80002472:	854a                	mv	a0,s2
    80002474:	88bfe0ef          	jal	80000cfe <memmove>
    return 0;
    80002478:	8526                	mv	a0,s1
    8000247a:	b7cd                	j	8000245c <either_copyin+0x2a>

000000008000247c <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    8000247c:	7139                	addi	sp,sp,-64
    8000247e:	fc06                	sd	ra,56(sp)
    80002480:	f822                	sd	s0,48(sp)
    80002482:	f426                	sd	s1,40(sp)
    80002484:	f04a                	sd	s2,32(sp)
    80002486:	ec4e                	sd	s3,24(sp)
    80002488:	e852                	sd	s4,16(sp)
    8000248a:	e456                	sd	s5,8(sp)
    8000248c:	e05a                	sd	s6,0(sp)
    8000248e:	0080                	addi	s0,sp,64
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80002490:	00005517          	auipc	a0,0x5
    80002494:	be850513          	addi	a0,a0,-1048 # 80007078 <etext+0x78>
    80002498:	862fe0ef          	jal	800004fa <printf>
#ifdef FCFS
  printf("PID\tSTATE\tNAME\tCTIME\tRTIME\n");
#elif defined(CFS)
  printf("PID\tSTATE\tNAME\tNICE\tVRUNTIME\tRTIME\tTIMESLICE\n");
    8000249c:	00005517          	auipc	a0,0x5
    800024a0:	d6c50513          	addi	a0,a0,-660 # 80007208 <etext+0x208>
    800024a4:	856fe0ef          	jal	800004fa <printf>
#else
  printf("PID\tSTATE\tNAME\tRTIME\n");
#endif

  for(p = proc; p < &proc[NPROC]; p++){
    800024a8:	00010497          	auipc	s1,0x10
    800024ac:	53848493          	addi	s1,s1,1336 # 800129e0 <proc+0x158>
    800024b0:	00017917          	auipc	s2,0x17
    800024b4:	d3090913          	addi	s2,s2,-720 # 800191e0 <bcache+0x128>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800024b8:	4a95                	li	s5,5
      state = states[p->state];
    else
      state = "???";
    800024ba:	00005997          	auipc	s3,0x5
    800024be:	d4698993          	addi	s3,s3,-698 # 80007200 <etext+0x200>
      
#ifdef FCFS
    printf("%d\t%s\t%s\t%lx\t%lx\n", p->pid, state, p->name, p->ctime, p->rtime);
#elif defined(CFS)
    printf("%d\t%s\t%s\t%d\t%lx\t%lx\t%lx\n", p->pid, state, p->name, p->nice, p->vruntime, p->rtime, p->timeslice);
    800024c2:	00005a17          	auipc	s4,0x5
    800024c6:	d76a0a13          	addi	s4,s4,-650 # 80007238 <etext+0x238>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800024ca:	00005b17          	auipc	s6,0x5
    800024ce:	2aeb0b13          	addi	s6,s6,686 # 80007778 <states.0>
    800024d2:	a005                	j	800024f2 <procdump+0x76>
    printf("%d\t%s\t%s\t%d\t%lx\t%lx\t%lx\n", p->pid, state, p->name, p->nice, p->vruntime, p->rtime, p->timeslice);
    800024d4:	0386b883          	ld	a7,56(a3)
    800024d8:	0186b803          	ld	a6,24(a3)
    800024dc:	7a9c                	ld	a5,48(a3)
    800024de:	5698                	lw	a4,40(a3)
    800024e0:	ed86a583          	lw	a1,-296(a3)
    800024e4:	8552                	mv	a0,s4
    800024e6:	814fe0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    800024ea:	1a048493          	addi	s1,s1,416
    800024ee:	03248263          	beq	s1,s2,80002512 <procdump+0x96>
    if(p->state == UNUSED)
    800024f2:	86a6                	mv	a3,s1
    800024f4:	ec04a783          	lw	a5,-320(s1)
    800024f8:	dbed                	beqz	a5,800024ea <procdump+0x6e>
      state = "???";
    800024fa:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800024fc:	fcfaece3          	bltu	s5,a5,800024d4 <procdump+0x58>
    80002500:	02079713          	slli	a4,a5,0x20
    80002504:	01d75793          	srli	a5,a4,0x1d
    80002508:	97da                	add	a5,a5,s6
    8000250a:	6390                	ld	a2,0(a5)
    8000250c:	f661                	bnez	a2,800024d4 <procdump+0x58>
      state = "???";
    8000250e:	864e                	mv	a2,s3
    80002510:	b7d1                	j	800024d4 <procdump+0x58>
#else
    printf("%d\t%s\t%s\t%lx\n", p->pid, state, p->name, p->rtime);
#endif
  }
}
    80002512:	70e2                	ld	ra,56(sp)
    80002514:	7442                	ld	s0,48(sp)
    80002516:	74a2                	ld	s1,40(sp)
    80002518:	7902                	ld	s2,32(sp)
    8000251a:	69e2                	ld	s3,24(sp)
    8000251c:	6a42                	ld	s4,16(sp)
    8000251e:	6aa2                	ld	s5,8(sp)
    80002520:	6b02                	ld	s6,0(sp)
    80002522:	6121                	addi	sp,sp,64
    80002524:	8082                	ret

0000000080002526 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80002526:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    8000252a:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    8000252e:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    80002530:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    80002532:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80002536:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    8000253a:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    8000253e:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    80002542:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    80002546:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    8000254a:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    8000254e:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    80002552:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    80002556:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    8000255a:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    8000255e:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    80002562:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    80002564:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    80002566:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    8000256a:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    8000256e:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    80002572:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    80002576:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    8000257a:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    8000257e:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    80002582:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    80002586:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    8000258a:	0685bd83          	ld	s11,104(a1)
        
        ret
    8000258e:	8082                	ret

0000000080002590 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80002590:	1141                	addi	sp,sp,-16
    80002592:	e406                	sd	ra,8(sp)
    80002594:	e022                	sd	s0,0(sp)
    80002596:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80002598:	00005597          	auipc	a1,0x5
    8000259c:	cf058593          	addi	a1,a1,-784 # 80007288 <etext+0x288>
    800025a0:	00017517          	auipc	a0,0x17
    800025a4:	ae850513          	addi	a0,a0,-1304 # 80019088 <tickslock>
    800025a8:	da6fe0ef          	jal	80000b4e <initlock>
}
    800025ac:	60a2                	ld	ra,8(sp)
    800025ae:	6402                	ld	s0,0(sp)
    800025b0:	0141                	addi	sp,sp,16
    800025b2:	8082                	ret

00000000800025b4 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    800025b4:	1141                	addi	sp,sp,-16
    800025b6:	e422                	sd	s0,8(sp)
    800025b8:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    800025ba:	00003797          	auipc	a5,0x3
    800025be:	07678793          	addi	a5,a5,118 # 80005630 <kernelvec>
    800025c2:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    800025c6:	6422                	ld	s0,8(sp)
    800025c8:	0141                	addi	sp,sp,16
    800025ca:	8082                	ret

00000000800025cc <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    800025cc:	1141                	addi	sp,sp,-16
    800025ce:	e406                	sd	ra,8(sp)
    800025d0:	e022                	sd	s0,0(sp)
    800025d2:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    800025d4:	afeff0ef          	jal	800018d2 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800025d8:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    800025dc:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800025de:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    800025e2:	04000737          	lui	a4,0x4000
    800025e6:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    800025e8:	0732                	slli	a4,a4,0xc
    800025ea:	00004797          	auipc	a5,0x4
    800025ee:	a1678793          	addi	a5,a5,-1514 # 80006000 <_trampoline>
    800025f2:	00004697          	auipc	a3,0x4
    800025f6:	a0e68693          	addi	a3,a3,-1522 # 80006000 <_trampoline>
    800025fa:	8f95                	sub	a5,a5,a3
    800025fc:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r" (x));
    800025fe:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002602:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    80002604:	18002773          	csrr	a4,satp
    80002608:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    8000260a:	6d38                	ld	a4,88(a0)
    8000260c:	613c                	ld	a5,64(a0)
    8000260e:	6685                	lui	a3,0x1
    80002610:	97b6                	add	a5,a5,a3
    80002612:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80002614:	6d3c                	ld	a5,88(a0)
    80002616:	00000717          	auipc	a4,0x0
    8000261a:	0f870713          	addi	a4,a4,248 # 8000270e <usertrap>
    8000261e:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    80002620:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    80002622:	8712                	mv	a4,tp
    80002624:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002626:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    8000262a:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    8000262e:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002632:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002636:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002638:	6f9c                	ld	a5,24(a5)
    8000263a:	14179073          	csrw	sepc,a5
}
    8000263e:	60a2                	ld	ra,8(sp)
    80002640:	6402                	ld	s0,0(sp)
    80002642:	0141                	addi	sp,sp,16
    80002644:	8082                	ret

0000000080002646 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002646:	1101                	addi	sp,sp,-32
    80002648:	ec06                	sd	ra,24(sp)
    8000264a:	e822                	sd	s0,16(sp)
    8000264c:	1000                	addi	s0,sp,32
  if(cpuid() == 0){
    8000264e:	a58ff0ef          	jal	800018a6 <cpuid>
    80002652:	cd11                	beqz	a0,8000266e <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    80002654:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    80002658:	000f4737          	lui	a4,0xf4
    8000265c:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80002660:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80002662:	14d79073          	csrw	stimecmp,a5
}
    80002666:	60e2                	ld	ra,24(sp)
    80002668:	6442                	ld	s0,16(sp)
    8000266a:	6105                	addi	sp,sp,32
    8000266c:	8082                	ret
    8000266e:	e426                	sd	s1,8(sp)
    acquire(&tickslock);
    80002670:	00017497          	auipc	s1,0x17
    80002674:	a1848493          	addi	s1,s1,-1512 # 80019088 <tickslock>
    80002678:	8526                	mv	a0,s1
    8000267a:	d54fe0ef          	jal	80000bce <acquire>
    ticks++;
    8000267e:	00008517          	auipc	a0,0x8
    80002682:	cca50513          	addi	a0,a0,-822 # 8000a348 <ticks>
    80002686:	411c                	lw	a5,0(a0)
    80002688:	2785                	addiw	a5,a5,1
    8000268a:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    8000268c:	a29ff0ef          	jal	800020b4 <wakeup>
    release(&tickslock);
    80002690:	8526                	mv	a0,s1
    80002692:	dd4fe0ef          	jal	80000c66 <release>
    80002696:	64a2                	ld	s1,8(sp)
    80002698:	bf75                	j	80002654 <clockintr+0xe>

000000008000269a <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    8000269a:	1101                	addi	sp,sp,-32
    8000269c:	ec06                	sd	ra,24(sp)
    8000269e:	e822                	sd	s0,16(sp)
    800026a0:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    800026a2:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    800026a6:	57fd                	li	a5,-1
    800026a8:	17fe                	slli	a5,a5,0x3f
    800026aa:	07a5                	addi	a5,a5,9
    800026ac:	00f70c63          	beq	a4,a5,800026c4 <devintr+0x2a>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    800026b0:	57fd                	li	a5,-1
    800026b2:	17fe                	slli	a5,a5,0x3f
    800026b4:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    800026b6:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    800026b8:	04f70763          	beq	a4,a5,80002706 <devintr+0x6c>
  }
}
    800026bc:	60e2                	ld	ra,24(sp)
    800026be:	6442                	ld	s0,16(sp)
    800026c0:	6105                	addi	sp,sp,32
    800026c2:	8082                	ret
    800026c4:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    800026c6:	016030ef          	jal	800056dc <plic_claim>
    800026ca:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    800026cc:	47a9                	li	a5,10
    800026ce:	00f50963          	beq	a0,a5,800026e0 <devintr+0x46>
    } else if(irq == VIRTIO0_IRQ){
    800026d2:	4785                	li	a5,1
    800026d4:	00f50963          	beq	a0,a5,800026e6 <devintr+0x4c>
    return 1;
    800026d8:	4505                	li	a0,1
    } else if(irq){
    800026da:	e889                	bnez	s1,800026ec <devintr+0x52>
    800026dc:	64a2                	ld	s1,8(sp)
    800026de:	bff9                	j	800026bc <devintr+0x22>
      uartintr();
    800026e0:	ad0fe0ef          	jal	800009b0 <uartintr>
    if(irq)
    800026e4:	a819                	j	800026fa <devintr+0x60>
      virtio_disk_intr();
    800026e6:	4bc030ef          	jal	80005ba2 <virtio_disk_intr>
    if(irq)
    800026ea:	a801                	j	800026fa <devintr+0x60>
      printf("unexpected interrupt irq=%d\n", irq);
    800026ec:	85a6                	mv	a1,s1
    800026ee:	00005517          	auipc	a0,0x5
    800026f2:	ba250513          	addi	a0,a0,-1118 # 80007290 <etext+0x290>
    800026f6:	e05fd0ef          	jal	800004fa <printf>
      plic_complete(irq);
    800026fa:	8526                	mv	a0,s1
    800026fc:	000030ef          	jal	800056fc <plic_complete>
    return 1;
    80002700:	4505                	li	a0,1
    80002702:	64a2                	ld	s1,8(sp)
    80002704:	bf65                	j	800026bc <devintr+0x22>
    clockintr();
    80002706:	f41ff0ef          	jal	80002646 <clockintr>
    return 2;
    8000270a:	4509                	li	a0,2
    8000270c:	bf45                	j	800026bc <devintr+0x22>

000000008000270e <usertrap>:
{
    8000270e:	7179                	addi	sp,sp,-48
    80002710:	f406                	sd	ra,40(sp)
    80002712:	f022                	sd	s0,32(sp)
    80002714:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002716:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    8000271a:	1007f793          	andi	a5,a5,256
    8000271e:	ebb5                	bnez	a5,80002792 <usertrap+0x84>
    80002720:	ec26                	sd	s1,24(sp)
    80002722:	e84a                	sd	s2,16(sp)
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002724:	00003797          	auipc	a5,0x3
    80002728:	f0c78793          	addi	a5,a5,-244 # 80005630 <kernelvec>
    8000272c:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002730:	9a2ff0ef          	jal	800018d2 <myproc>
    80002734:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80002736:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002738:	14102773          	csrr	a4,sepc
    8000273c:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    8000273e:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80002742:	47a1                	li	a5,8
    80002744:	06f70163          	beq	a4,a5,800027a6 <usertrap+0x98>
  } else if((which_dev = devintr()) != 0){
    80002748:	f53ff0ef          	jal	8000269a <devintr>
    8000274c:	892a                	mv	s2,a0
    8000274e:	ed45                	bnez	a0,80002806 <usertrap+0xf8>
    80002750:	14202773          	csrr	a4,scause
  } else if((r_scause() == 15 || r_scause() == 13) &&
    80002754:	47bd                	li	a5,15
    80002756:	08f70c63          	beq	a4,a5,800027ee <usertrap+0xe0>
    8000275a:	14202773          	csrr	a4,scause
    8000275e:	47b5                	li	a5,13
    80002760:	08f70763          	beq	a4,a5,800027ee <usertrap+0xe0>
    80002764:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80002768:	5890                	lw	a2,48(s1)
    8000276a:	00005517          	auipc	a0,0x5
    8000276e:	b6650513          	addi	a0,a0,-1178 # 800072d0 <etext+0x2d0>
    80002772:	d89fd0ef          	jal	800004fa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002776:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    8000277a:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    8000277e:	00005517          	auipc	a0,0x5
    80002782:	b8250513          	addi	a0,a0,-1150 # 80007300 <etext+0x300>
    80002786:	d75fd0ef          	jal	800004fa <printf>
    setkilled(p);
    8000278a:	8526                	mv	a0,s1
    8000278c:	b15ff0ef          	jal	800022a0 <setkilled>
    80002790:	a815                	j	800027c4 <usertrap+0xb6>
    80002792:	ec26                	sd	s1,24(sp)
    80002794:	e84a                	sd	s2,16(sp)
    80002796:	e44e                	sd	s3,8(sp)
    80002798:	e052                	sd	s4,0(sp)
    panic("usertrap: not from user mode");
    8000279a:	00005517          	auipc	a0,0x5
    8000279e:	b1650513          	addi	a0,a0,-1258 # 800072b0 <etext+0x2b0>
    800027a2:	83efe0ef          	jal	800007e0 <panic>
    if(killed(p))
    800027a6:	b1fff0ef          	jal	800022c4 <killed>
    800027aa:	ed15                	bnez	a0,800027e6 <usertrap+0xd8>
    p->trapframe->epc += 4;
    800027ac:	6cb8                	ld	a4,88(s1)
    800027ae:	6f1c                	ld	a5,24(a4)
    800027b0:	0791                	addi	a5,a5,4
    800027b2:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800027b4:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    800027b8:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800027bc:	10079073          	csrw	sstatus,a5
    syscall();
    800027c0:	33a000ef          	jal	80002afa <syscall>
  if(killed(p))
    800027c4:	8526                	mv	a0,s1
    800027c6:	affff0ef          	jal	800022c4 <killed>
    800027ca:	e139                	bnez	a0,80002810 <usertrap+0x102>
  prepare_return();
    800027cc:	e01ff0ef          	jal	800025cc <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    800027d0:	68a8                	ld	a0,80(s1)
    800027d2:	8131                	srli	a0,a0,0xc
    800027d4:	57fd                	li	a5,-1
    800027d6:	17fe                	slli	a5,a5,0x3f
    800027d8:	8d5d                	or	a0,a0,a5
}
    800027da:	64e2                	ld	s1,24(sp)
    800027dc:	6942                	ld	s2,16(sp)
    800027de:	70a2                	ld	ra,40(sp)
    800027e0:	7402                	ld	s0,32(sp)
    800027e2:	6145                	addi	sp,sp,48
    800027e4:	8082                	ret
      kexit(-1);
    800027e6:	557d                	li	a0,-1
    800027e8:	98dff0ef          	jal	80002174 <kexit>
    800027ec:	b7c1                	j	800027ac <usertrap+0x9e>
  asm volatile("csrr %0, stval" : "=r" (x) );
    800027ee:	143025f3          	csrr	a1,stval
  asm volatile("csrr %0, scause" : "=r" (x) );
    800027f2:	14202673          	csrr	a2,scause
            vmfault(p->pagetable, r_stval(), (r_scause() == 13)? 1 : 0) != 0) {
    800027f6:	164d                	addi	a2,a2,-13 # ff3 <_entry-0x7ffff00d>
    800027f8:	00163613          	seqz	a2,a2
    800027fc:	68a8                	ld	a0,80(s1)
    800027fe:	d67fe0ef          	jal	80001564 <vmfault>
  } else if((r_scause() == 15 || r_scause() == 13) &&
    80002802:	f169                	bnez	a0,800027c4 <usertrap+0xb6>
    80002804:	b785                	j	80002764 <usertrap+0x56>
  if(killed(p))
    80002806:	8526                	mv	a0,s1
    80002808:	abdff0ef          	jal	800022c4 <killed>
    8000280c:	c511                	beqz	a0,80002818 <usertrap+0x10a>
    8000280e:	a011                	j	80002812 <usertrap+0x104>
    80002810:	4901                	li	s2,0
    kexit(-1);
    80002812:	557d                	li	a0,-1
    80002814:	961ff0ef          	jal	80002174 <kexit>
  if(which_dev == 2) {
    80002818:	4789                	li	a5,2
    8000281a:	faf919e3          	bne	s2,a5,800027cc <usertrap+0xbe>
    struct proc *p = myproc();
    8000281e:	8b4ff0ef          	jal	800018d2 <myproc>
    80002822:	892a                	mv	s2,a0
    if(p != 0) {
    80002824:	d545                	beqz	a0,800027cc <usertrap+0xbe>
    80002826:	e44e                	sd	s3,8(sp)
    80002828:	e052                	sd	s4,0(sp)
      acquire(&tickslock);
    8000282a:	00017a17          	auipc	s4,0x17
    8000282e:	85ea0a13          	addi	s4,s4,-1954 # 80019088 <tickslock>
    80002832:	8552                	mv	a0,s4
    80002834:	b9afe0ef          	jal	80000bce <acquire>
      uint64 runtime = ticks - p->last_run;
    80002838:	00008997          	auipc	s3,0x8
    8000283c:	b109e983          	lwu	s3,-1264(s3) # 8000a348 <ticks>
    80002840:	19893783          	ld	a5,408(s2)
    80002844:	40f989b3          	sub	s3,s3,a5
      release(&tickslock);
    80002848:	8552                	mv	a0,s4
    8000284a:	c1cfe0ef          	jal	80000c66 <release>
      if(runtime >= p->timeslice) {
    8000284e:	19093783          	ld	a5,400(s2)
    80002852:	00f9f563          	bgeu	s3,a5,8000285c <usertrap+0x14e>
    80002856:	69a2                	ld	s3,8(sp)
    80002858:	6a02                	ld	s4,0(sp)
    8000285a:	bf8d                	j	800027cc <usertrap+0xbe>
        yield();
    8000285c:	fe0ff0ef          	jal	8000203c <yield>
    80002860:	69a2                	ld	s3,8(sp)
    80002862:	6a02                	ld	s4,0(sp)
    80002864:	b7a5                	j	800027cc <usertrap+0xbe>

0000000080002866 <kerneltrap>:
{
    80002866:	7139                	addi	sp,sp,-64
    80002868:	fc06                	sd	ra,56(sp)
    8000286a:	f822                	sd	s0,48(sp)
    8000286c:	f426                	sd	s1,40(sp)
    8000286e:	f04a                	sd	s2,32(sp)
    80002870:	ec4e                	sd	s3,24(sp)
    80002872:	0080                	addi	s0,sp,64
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002874:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002878:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    8000287c:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    80002880:	1004f793          	andi	a5,s1,256
    80002884:	c795                	beqz	a5,800028b0 <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002886:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    8000288a:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    8000288c:	eb95                	bnez	a5,800028c0 <kerneltrap+0x5a>
  if((which_dev = devintr()) == 0){
    8000288e:	e0dff0ef          	jal	8000269a <devintr>
    80002892:	cd1d                	beqz	a0,800028d0 <kerneltrap+0x6a>
  if(which_dev == 2 && myproc() != 0) {
    80002894:	4789                	li	a5,2
    80002896:	06f50063          	beq	a0,a5,800028f6 <kerneltrap+0x90>
  asm volatile("csrw sepc, %0" : : "r" (x));
    8000289a:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000289e:	10049073          	csrw	sstatus,s1
}
    800028a2:	70e2                	ld	ra,56(sp)
    800028a4:	7442                	ld	s0,48(sp)
    800028a6:	74a2                	ld	s1,40(sp)
    800028a8:	7902                	ld	s2,32(sp)
    800028aa:	69e2                	ld	s3,24(sp)
    800028ac:	6121                	addi	sp,sp,64
    800028ae:	8082                	ret
    800028b0:	e852                	sd	s4,16(sp)
    800028b2:	e456                	sd	s5,8(sp)
    panic("kerneltrap: not from supervisor mode");
    800028b4:	00005517          	auipc	a0,0x5
    800028b8:	a7450513          	addi	a0,a0,-1420 # 80007328 <etext+0x328>
    800028bc:	f25fd0ef          	jal	800007e0 <panic>
    800028c0:	e852                	sd	s4,16(sp)
    800028c2:	e456                	sd	s5,8(sp)
    panic("kerneltrap: interrupts enabled");
    800028c4:	00005517          	auipc	a0,0x5
    800028c8:	a8c50513          	addi	a0,a0,-1396 # 80007350 <etext+0x350>
    800028cc:	f15fd0ef          	jal	800007e0 <panic>
    800028d0:	e852                	sd	s4,16(sp)
    800028d2:	e456                	sd	s5,8(sp)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800028d4:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    800028d8:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    800028dc:	85ce                	mv	a1,s3
    800028de:	00005517          	auipc	a0,0x5
    800028e2:	a9250513          	addi	a0,a0,-1390 # 80007370 <etext+0x370>
    800028e6:	c15fd0ef          	jal	800004fa <printf>
    panic("kerneltrap");
    800028ea:	00005517          	auipc	a0,0x5
    800028ee:	aae50513          	addi	a0,a0,-1362 # 80007398 <etext+0x398>
    800028f2:	eeffd0ef          	jal	800007e0 <panic>
  if(which_dev == 2 && myproc() != 0) {
    800028f6:	fddfe0ef          	jal	800018d2 <myproc>
    800028fa:	d145                	beqz	a0,8000289a <kerneltrap+0x34>
    800028fc:	e852                	sd	s4,16(sp)
    800028fe:	e456                	sd	s5,8(sp)
    struct proc *p = myproc();
    80002900:	fd3fe0ef          	jal	800018d2 <myproc>
    80002904:	89aa                	mv	s3,a0
    acquire(&tickslock);
    80002906:	00016a97          	auipc	s5,0x16
    8000290a:	782a8a93          	addi	s5,s5,1922 # 80019088 <tickslock>
    8000290e:	8556                	mv	a0,s5
    80002910:	abefe0ef          	jal	80000bce <acquire>
    uint64 runtime = ticks - p->last_run;
    80002914:	00008a17          	auipc	s4,0x8
    80002918:	a34a6a03          	lwu	s4,-1484(s4) # 8000a348 <ticks>
    8000291c:	1989b783          	ld	a5,408(s3)
    80002920:	40fa0a33          	sub	s4,s4,a5
    release(&tickslock);
    80002924:	8556                	mv	a0,s5
    80002926:	b40fe0ef          	jal	80000c66 <release>
    if(runtime >= p->timeslice) {
    8000292a:	1909b783          	ld	a5,400(s3)
    8000292e:	00fa7563          	bgeu	s4,a5,80002938 <kerneltrap+0xd2>
    80002932:	6a42                	ld	s4,16(sp)
    80002934:	6aa2                	ld	s5,8(sp)
    80002936:	b795                	j	8000289a <kerneltrap+0x34>
      yield();
    80002938:	f04ff0ef          	jal	8000203c <yield>
    8000293c:	6a42                	ld	s4,16(sp)
    8000293e:	6aa2                	ld	s5,8(sp)
    80002940:	bfa9                	j	8000289a <kerneltrap+0x34>

0000000080002942 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002942:	1101                	addi	sp,sp,-32
    80002944:	ec06                	sd	ra,24(sp)
    80002946:	e822                	sd	s0,16(sp)
    80002948:	e426                	sd	s1,8(sp)
    8000294a:	1000                	addi	s0,sp,32
    8000294c:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    8000294e:	f85fe0ef          	jal	800018d2 <myproc>
  switch (n) {
    80002952:	4795                	li	a5,5
    80002954:	0497e163          	bltu	a5,s1,80002996 <argraw+0x54>
    80002958:	048a                	slli	s1,s1,0x2
    8000295a:	00005717          	auipc	a4,0x5
    8000295e:	e4e70713          	addi	a4,a4,-434 # 800077a8 <states.0+0x30>
    80002962:	94ba                	add	s1,s1,a4
    80002964:	409c                	lw	a5,0(s1)
    80002966:	97ba                	add	a5,a5,a4
    80002968:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    8000296a:	6d3c                	ld	a5,88(a0)
    8000296c:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    8000296e:	60e2                	ld	ra,24(sp)
    80002970:	6442                	ld	s0,16(sp)
    80002972:	64a2                	ld	s1,8(sp)
    80002974:	6105                	addi	sp,sp,32
    80002976:	8082                	ret
    return p->trapframe->a1;
    80002978:	6d3c                	ld	a5,88(a0)
    8000297a:	7fa8                	ld	a0,120(a5)
    8000297c:	bfcd                	j	8000296e <argraw+0x2c>
    return p->trapframe->a2;
    8000297e:	6d3c                	ld	a5,88(a0)
    80002980:	63c8                	ld	a0,128(a5)
    80002982:	b7f5                	j	8000296e <argraw+0x2c>
    return p->trapframe->a3;
    80002984:	6d3c                	ld	a5,88(a0)
    80002986:	67c8                	ld	a0,136(a5)
    80002988:	b7dd                	j	8000296e <argraw+0x2c>
    return p->trapframe->a4;
    8000298a:	6d3c                	ld	a5,88(a0)
    8000298c:	6bc8                	ld	a0,144(a5)
    8000298e:	b7c5                	j	8000296e <argraw+0x2c>
    return p->trapframe->a5;
    80002990:	6d3c                	ld	a5,88(a0)
    80002992:	6fc8                	ld	a0,152(a5)
    80002994:	bfe9                	j	8000296e <argraw+0x2c>
  panic("argraw");
    80002996:	00005517          	auipc	a0,0x5
    8000299a:	a1250513          	addi	a0,a0,-1518 # 800073a8 <etext+0x3a8>
    8000299e:	e43fd0ef          	jal	800007e0 <panic>

00000000800029a2 <readcount_init>:
{
    800029a2:	1141                	addi	sp,sp,-16
    800029a4:	e406                	sd	ra,8(sp)
    800029a6:	e022                	sd	s0,0(sp)
    800029a8:	0800                	addi	s0,sp,16
  initlock(&read_count_lock, "readcount");
    800029aa:	00005597          	auipc	a1,0x5
    800029ae:	a0658593          	addi	a1,a1,-1530 # 800073b0 <etext+0x3b0>
    800029b2:	00016517          	auipc	a0,0x16
    800029b6:	6ee50513          	addi	a0,a0,1774 # 800190a0 <read_count_lock>
    800029ba:	994fe0ef          	jal	80000b4e <initlock>
}
    800029be:	60a2                	ld	ra,8(sp)
    800029c0:	6402                	ld	s0,0(sp)
    800029c2:	0141                	addi	sp,sp,16
    800029c4:	8082                	ret

00000000800029c6 <add_read_bytes>:
  if(bytes > 0) {
    800029c6:	00a04363          	bgtz	a0,800029cc <add_read_bytes+0x6>
    800029ca:	8082                	ret
{
    800029cc:	1101                	addi	sp,sp,-32
    800029ce:	ec06                	sd	ra,24(sp)
    800029d0:	e822                	sd	s0,16(sp)
    800029d2:	e426                	sd	s1,8(sp)
    800029d4:	e04a                	sd	s2,0(sp)
    800029d6:	1000                	addi	s0,sp,32
    800029d8:	84aa                	mv	s1,a0
    acquire(&read_count_lock);
    800029da:	00016917          	auipc	s2,0x16
    800029de:	6c690913          	addi	s2,s2,1734 # 800190a0 <read_count_lock>
    800029e2:	854a                	mv	a0,s2
    800029e4:	9eafe0ef          	jal	80000bce <acquire>
    total_bytes_read += bytes;
    800029e8:	00008717          	auipc	a4,0x8
    800029ec:	96870713          	addi	a4,a4,-1688 # 8000a350 <total_bytes_read>
    800029f0:	631c                	ld	a5,0(a4)
    800029f2:	97a6                	add	a5,a5,s1
    800029f4:	e31c                	sd	a5,0(a4)
    release(&read_count_lock);
    800029f6:	854a                	mv	a0,s2
    800029f8:	a6efe0ef          	jal	80000c66 <release>
}
    800029fc:	60e2                	ld	ra,24(sp)
    800029fe:	6442                	ld	s0,16(sp)
    80002a00:	64a2                	ld	s1,8(sp)
    80002a02:	6902                	ld	s2,0(sp)
    80002a04:	6105                	addi	sp,sp,32
    80002a06:	8082                	ret

0000000080002a08 <fetchaddr>:
{
    80002a08:	1101                	addi	sp,sp,-32
    80002a0a:	ec06                	sd	ra,24(sp)
    80002a0c:	e822                	sd	s0,16(sp)
    80002a0e:	e426                	sd	s1,8(sp)
    80002a10:	e04a                	sd	s2,0(sp)
    80002a12:	1000                	addi	s0,sp,32
    80002a14:	84aa                	mv	s1,a0
    80002a16:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002a18:	ebbfe0ef          	jal	800018d2 <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002a1c:	653c                	ld	a5,72(a0)
    80002a1e:	02f4f663          	bgeu	s1,a5,80002a4a <fetchaddr+0x42>
    80002a22:	00848713          	addi	a4,s1,8
    80002a26:	02e7e463          	bltu	a5,a4,80002a4e <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002a2a:	46a1                	li	a3,8
    80002a2c:	8626                	mv	a2,s1
    80002a2e:	85ca                	mv	a1,s2
    80002a30:	6928                	ld	a0,80(a0)
    80002a32:	c99fe0ef          	jal	800016ca <copyin>
    80002a36:	00a03533          	snez	a0,a0
    80002a3a:	40a00533          	neg	a0,a0
}
    80002a3e:	60e2                	ld	ra,24(sp)
    80002a40:	6442                	ld	s0,16(sp)
    80002a42:	64a2                	ld	s1,8(sp)
    80002a44:	6902                	ld	s2,0(sp)
    80002a46:	6105                	addi	sp,sp,32
    80002a48:	8082                	ret
    return -1;
    80002a4a:	557d                	li	a0,-1
    80002a4c:	bfcd                	j	80002a3e <fetchaddr+0x36>
    80002a4e:	557d                	li	a0,-1
    80002a50:	b7fd                	j	80002a3e <fetchaddr+0x36>

0000000080002a52 <fetchstr>:
{
    80002a52:	7179                	addi	sp,sp,-48
    80002a54:	f406                	sd	ra,40(sp)
    80002a56:	f022                	sd	s0,32(sp)
    80002a58:	ec26                	sd	s1,24(sp)
    80002a5a:	e84a                	sd	s2,16(sp)
    80002a5c:	e44e                	sd	s3,8(sp)
    80002a5e:	1800                	addi	s0,sp,48
    80002a60:	892a                	mv	s2,a0
    80002a62:	84ae                	mv	s1,a1
    80002a64:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80002a66:	e6dfe0ef          	jal	800018d2 <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    80002a6a:	86ce                	mv	a3,s3
    80002a6c:	864a                	mv	a2,s2
    80002a6e:	85a6                	mv	a1,s1
    80002a70:	6928                	ld	a0,80(a0)
    80002a72:	a1bfe0ef          	jal	8000148c <copyinstr>
    80002a76:	00054c63          	bltz	a0,80002a8e <fetchstr+0x3c>
  return strlen(buf);
    80002a7a:	8526                	mv	a0,s1
    80002a7c:	b96fe0ef          	jal	80000e12 <strlen>
}
    80002a80:	70a2                	ld	ra,40(sp)
    80002a82:	7402                	ld	s0,32(sp)
    80002a84:	64e2                	ld	s1,24(sp)
    80002a86:	6942                	ld	s2,16(sp)
    80002a88:	69a2                	ld	s3,8(sp)
    80002a8a:	6145                	addi	sp,sp,48
    80002a8c:	8082                	ret
    return -1;
    80002a8e:	557d                	li	a0,-1
    80002a90:	bfc5                	j	80002a80 <fetchstr+0x2e>

0000000080002a92 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002a92:	1101                	addi	sp,sp,-32
    80002a94:	ec06                	sd	ra,24(sp)
    80002a96:	e822                	sd	s0,16(sp)
    80002a98:	e426                	sd	s1,8(sp)
    80002a9a:	1000                	addi	s0,sp,32
    80002a9c:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002a9e:	ea5ff0ef          	jal	80002942 <argraw>
    80002aa2:	c088                	sw	a0,0(s1)
}
    80002aa4:	60e2                	ld	ra,24(sp)
    80002aa6:	6442                	ld	s0,16(sp)
    80002aa8:	64a2                	ld	s1,8(sp)
    80002aaa:	6105                	addi	sp,sp,32
    80002aac:	8082                	ret

0000000080002aae <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002aae:	1101                	addi	sp,sp,-32
    80002ab0:	ec06                	sd	ra,24(sp)
    80002ab2:	e822                	sd	s0,16(sp)
    80002ab4:	e426                	sd	s1,8(sp)
    80002ab6:	1000                	addi	s0,sp,32
    80002ab8:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002aba:	e89ff0ef          	jal	80002942 <argraw>
    80002abe:	e088                	sd	a0,0(s1)
}
    80002ac0:	60e2                	ld	ra,24(sp)
    80002ac2:	6442                	ld	s0,16(sp)
    80002ac4:	64a2                	ld	s1,8(sp)
    80002ac6:	6105                	addi	sp,sp,32
    80002ac8:	8082                	ret

0000000080002aca <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002aca:	7179                	addi	sp,sp,-48
    80002acc:	f406                	sd	ra,40(sp)
    80002ace:	f022                	sd	s0,32(sp)
    80002ad0:	ec26                	sd	s1,24(sp)
    80002ad2:	e84a                	sd	s2,16(sp)
    80002ad4:	1800                	addi	s0,sp,48
    80002ad6:	84ae                	mv	s1,a1
    80002ad8:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    80002ada:	fd840593          	addi	a1,s0,-40
    80002ade:	fd1ff0ef          	jal	80002aae <argaddr>
  return fetchstr(addr, buf, max);
    80002ae2:	864a                	mv	a2,s2
    80002ae4:	85a6                	mv	a1,s1
    80002ae6:	fd843503          	ld	a0,-40(s0)
    80002aea:	f69ff0ef          	jal	80002a52 <fetchstr>
}
    80002aee:	70a2                	ld	ra,40(sp)
    80002af0:	7402                	ld	s0,32(sp)
    80002af2:	64e2                	ld	s1,24(sp)
    80002af4:	6942                	ld	s2,16(sp)
    80002af6:	6145                	addi	sp,sp,48
    80002af8:	8082                	ret

0000000080002afa <syscall>:
[SYS_getreadcount] sys_getreadcount,
};

void
syscall(void)
{
    80002afa:	1101                	addi	sp,sp,-32
    80002afc:	ec06                	sd	ra,24(sp)
    80002afe:	e822                	sd	s0,16(sp)
    80002b00:	e426                	sd	s1,8(sp)
    80002b02:	e04a                	sd	s2,0(sp)
    80002b04:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002b06:	dcdfe0ef          	jal	800018d2 <myproc>
    80002b0a:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002b0c:	05853903          	ld	s2,88(a0)
    80002b10:	0a893783          	ld	a5,168(s2)
    80002b14:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002b18:	37fd                	addiw	a5,a5,-1
    80002b1a:	4755                	li	a4,21
    80002b1c:	00f76f63          	bltu	a4,a5,80002b3a <syscall+0x40>
    80002b20:	00369713          	slli	a4,a3,0x3
    80002b24:	00005797          	auipc	a5,0x5
    80002b28:	c9c78793          	addi	a5,a5,-868 # 800077c0 <syscalls>
    80002b2c:	97ba                	add	a5,a5,a4
    80002b2e:	639c                	ld	a5,0(a5)
    80002b30:	c789                	beqz	a5,80002b3a <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002b32:	9782                	jalr	a5
    80002b34:	06a93823          	sd	a0,112(s2)
    80002b38:	a829                	j	80002b52 <syscall+0x58>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002b3a:	15848613          	addi	a2,s1,344
    80002b3e:	588c                	lw	a1,48(s1)
    80002b40:	00005517          	auipc	a0,0x5
    80002b44:	88050513          	addi	a0,a0,-1920 # 800073c0 <etext+0x3c0>
    80002b48:	9b3fd0ef          	jal	800004fa <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002b4c:	6cbc                	ld	a5,88(s1)
    80002b4e:	577d                	li	a4,-1
    80002b50:	fbb8                	sd	a4,112(a5)
  }
}
    80002b52:	60e2                	ld	ra,24(sp)
    80002b54:	6442                	ld	s0,16(sp)
    80002b56:	64a2                	ld	s1,8(sp)
    80002b58:	6902                	ld	s2,0(sp)
    80002b5a:	6105                	addi	sp,sp,32
    80002b5c:	8082                	ret

0000000080002b5e <sys_exit>:
#include "proc.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002b5e:	1101                	addi	sp,sp,-32
    80002b60:	ec06                	sd	ra,24(sp)
    80002b62:	e822                	sd	s0,16(sp)
    80002b64:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002b66:	fec40593          	addi	a1,s0,-20
    80002b6a:	4501                	li	a0,0
    80002b6c:	f27ff0ef          	jal	80002a92 <argint>
  kexit(n);
    80002b70:	fec42503          	lw	a0,-20(s0)
    80002b74:	e00ff0ef          	jal	80002174 <kexit>
  return 0;  // not reached
}
    80002b78:	4501                	li	a0,0
    80002b7a:	60e2                	ld	ra,24(sp)
    80002b7c:	6442                	ld	s0,16(sp)
    80002b7e:	6105                	addi	sp,sp,32
    80002b80:	8082                	ret

0000000080002b82 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002b82:	1141                	addi	sp,sp,-16
    80002b84:	e406                	sd	ra,8(sp)
    80002b86:	e022                	sd	s0,0(sp)
    80002b88:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002b8a:	d49fe0ef          	jal	800018d2 <myproc>
}
    80002b8e:	5908                	lw	a0,48(a0)
    80002b90:	60a2                	ld	ra,8(sp)
    80002b92:	6402                	ld	s0,0(sp)
    80002b94:	0141                	addi	sp,sp,16
    80002b96:	8082                	ret

0000000080002b98 <sys_fork>:

uint64
sys_fork(void)
{
    80002b98:	1141                	addi	sp,sp,-16
    80002b9a:	e406                	sd	ra,8(sp)
    80002b9c:	e022                	sd	s0,0(sp)
    80002b9e:	0800                	addi	s0,sp,16
  return kfork();
    80002ba0:	976ff0ef          	jal	80001d16 <kfork>
}
    80002ba4:	60a2                	ld	ra,8(sp)
    80002ba6:	6402                	ld	s0,0(sp)
    80002ba8:	0141                	addi	sp,sp,16
    80002baa:	8082                	ret

0000000080002bac <sys_wait>:

uint64
sys_wait(void)
{
    80002bac:	1101                	addi	sp,sp,-32
    80002bae:	ec06                	sd	ra,24(sp)
    80002bb0:	e822                	sd	s0,16(sp)
    80002bb2:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002bb4:	fe840593          	addi	a1,s0,-24
    80002bb8:	4501                	li	a0,0
    80002bba:	ef5ff0ef          	jal	80002aae <argaddr>
  return kwait(p);
    80002bbe:	fe843503          	ld	a0,-24(s0)
    80002bc2:	f2cff0ef          	jal	800022ee <kwait>
}
    80002bc6:	60e2                	ld	ra,24(sp)
    80002bc8:	6442                	ld	s0,16(sp)
    80002bca:	6105                	addi	sp,sp,32
    80002bcc:	8082                	ret

0000000080002bce <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002bce:	7179                	addi	sp,sp,-48
    80002bd0:	f406                	sd	ra,40(sp)
    80002bd2:	f022                	sd	s0,32(sp)
    80002bd4:	ec26                	sd	s1,24(sp)
    80002bd6:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002bd8:	fd840593          	addi	a1,s0,-40
    80002bdc:	4501                	li	a0,0
    80002bde:	eb5ff0ef          	jal	80002a92 <argint>
  argint(1, &t);
    80002be2:	fdc40593          	addi	a1,s0,-36
    80002be6:	4505                	li	a0,1
    80002be8:	eabff0ef          	jal	80002a92 <argint>
  addr = myproc()->sz;
    80002bec:	ce7fe0ef          	jal	800018d2 <myproc>
    80002bf0:	6524                	ld	s1,72(a0)

  if(t == SBRK_EAGER || n < 0) {
    80002bf2:	fdc42703          	lw	a4,-36(s0)
    80002bf6:	4785                	li	a5,1
    80002bf8:	02f70163          	beq	a4,a5,80002c1a <sys_sbrk+0x4c>
    80002bfc:	fd842783          	lw	a5,-40(s0)
    80002c00:	0007cd63          	bltz	a5,80002c1a <sys_sbrk+0x4c>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
    80002c04:	97a6                	add	a5,a5,s1
    80002c06:	0297e863          	bltu	a5,s1,80002c36 <sys_sbrk+0x68>
      return -1;
    myproc()->sz += n;
    80002c0a:	cc9fe0ef          	jal	800018d2 <myproc>
    80002c0e:	fd842703          	lw	a4,-40(s0)
    80002c12:	653c                	ld	a5,72(a0)
    80002c14:	97ba                	add	a5,a5,a4
    80002c16:	e53c                	sd	a5,72(a0)
    80002c18:	a039                	j	80002c26 <sys_sbrk+0x58>
    if(growproc(n) < 0) {
    80002c1a:	fd842503          	lw	a0,-40(s0)
    80002c1e:	8a8ff0ef          	jal	80001cc6 <growproc>
    80002c22:	00054863          	bltz	a0,80002c32 <sys_sbrk+0x64>
  }
  return addr;
}
    80002c26:	8526                	mv	a0,s1
    80002c28:	70a2                	ld	ra,40(sp)
    80002c2a:	7402                	ld	s0,32(sp)
    80002c2c:	64e2                	ld	s1,24(sp)
    80002c2e:	6145                	addi	sp,sp,48
    80002c30:	8082                	ret
      return -1;
    80002c32:	54fd                	li	s1,-1
    80002c34:	bfcd                	j	80002c26 <sys_sbrk+0x58>
      return -1;
    80002c36:	54fd                	li	s1,-1
    80002c38:	b7fd                	j	80002c26 <sys_sbrk+0x58>

0000000080002c3a <sys_pause>:

uint64
sys_pause(void)
{
    80002c3a:	7139                	addi	sp,sp,-64
    80002c3c:	fc06                	sd	ra,56(sp)
    80002c3e:	f822                	sd	s0,48(sp)
    80002c40:	f04a                	sd	s2,32(sp)
    80002c42:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002c44:	fcc40593          	addi	a1,s0,-52
    80002c48:	4501                	li	a0,0
    80002c4a:	e49ff0ef          	jal	80002a92 <argint>
  if(n < 0)
    80002c4e:	fcc42783          	lw	a5,-52(s0)
    80002c52:	0607c763          	bltz	a5,80002cc0 <sys_pause+0x86>
    n = 0;
  acquire(&tickslock);
    80002c56:	00016517          	auipc	a0,0x16
    80002c5a:	43250513          	addi	a0,a0,1074 # 80019088 <tickslock>
    80002c5e:	f71fd0ef          	jal	80000bce <acquire>
  ticks0 = ticks;
    80002c62:	00007917          	auipc	s2,0x7
    80002c66:	6e692903          	lw	s2,1766(s2) # 8000a348 <ticks>
  while(ticks - ticks0 < n){
    80002c6a:	fcc42783          	lw	a5,-52(s0)
    80002c6e:	cf8d                	beqz	a5,80002ca8 <sys_pause+0x6e>
    80002c70:	f426                	sd	s1,40(sp)
    80002c72:	ec4e                	sd	s3,24(sp)
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002c74:	00016997          	auipc	s3,0x16
    80002c78:	41498993          	addi	s3,s3,1044 # 80019088 <tickslock>
    80002c7c:	00007497          	auipc	s1,0x7
    80002c80:	6cc48493          	addi	s1,s1,1740 # 8000a348 <ticks>
    if(killed(myproc())){
    80002c84:	c4ffe0ef          	jal	800018d2 <myproc>
    80002c88:	e3cff0ef          	jal	800022c4 <killed>
    80002c8c:	ed0d                	bnez	a0,80002cc6 <sys_pause+0x8c>
    sleep(&ticks, &tickslock);
    80002c8e:	85ce                	mv	a1,s3
    80002c90:	8526                	mv	a0,s1
    80002c92:	bd6ff0ef          	jal	80002068 <sleep>
  while(ticks - ticks0 < n){
    80002c96:	409c                	lw	a5,0(s1)
    80002c98:	412787bb          	subw	a5,a5,s2
    80002c9c:	fcc42703          	lw	a4,-52(s0)
    80002ca0:	fee7e2e3          	bltu	a5,a4,80002c84 <sys_pause+0x4a>
    80002ca4:	74a2                	ld	s1,40(sp)
    80002ca6:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002ca8:	00016517          	auipc	a0,0x16
    80002cac:	3e050513          	addi	a0,a0,992 # 80019088 <tickslock>
    80002cb0:	fb7fd0ef          	jal	80000c66 <release>
  return 0;
    80002cb4:	4501                	li	a0,0
}
    80002cb6:	70e2                	ld	ra,56(sp)
    80002cb8:	7442                	ld	s0,48(sp)
    80002cba:	7902                	ld	s2,32(sp)
    80002cbc:	6121                	addi	sp,sp,64
    80002cbe:	8082                	ret
    n = 0;
    80002cc0:	fc042623          	sw	zero,-52(s0)
    80002cc4:	bf49                	j	80002c56 <sys_pause+0x1c>
      release(&tickslock);
    80002cc6:	00016517          	auipc	a0,0x16
    80002cca:	3c250513          	addi	a0,a0,962 # 80019088 <tickslock>
    80002cce:	f99fd0ef          	jal	80000c66 <release>
      return -1;
    80002cd2:	557d                	li	a0,-1
    80002cd4:	74a2                	ld	s1,40(sp)
    80002cd6:	69e2                	ld	s3,24(sp)
    80002cd8:	bff9                	j	80002cb6 <sys_pause+0x7c>

0000000080002cda <sys_kill>:

uint64
sys_kill(void)
{
    80002cda:	1101                	addi	sp,sp,-32
    80002cdc:	ec06                	sd	ra,24(sp)
    80002cde:	e822                	sd	s0,16(sp)
    80002ce0:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002ce2:	fec40593          	addi	a1,s0,-20
    80002ce6:	4501                	li	a0,0
    80002ce8:	dabff0ef          	jal	80002a92 <argint>
  return kkill(pid);
    80002cec:	fec42503          	lw	a0,-20(s0)
    80002cf0:	d4aff0ef          	jal	8000223a <kkill>
}
    80002cf4:	60e2                	ld	ra,24(sp)
    80002cf6:	6442                	ld	s0,16(sp)
    80002cf8:	6105                	addi	sp,sp,32
    80002cfa:	8082                	ret

0000000080002cfc <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002cfc:	1101                	addi	sp,sp,-32
    80002cfe:	ec06                	sd	ra,24(sp)
    80002d00:	e822                	sd	s0,16(sp)
    80002d02:	e426                	sd	s1,8(sp)
    80002d04:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002d06:	00016517          	auipc	a0,0x16
    80002d0a:	38250513          	addi	a0,a0,898 # 80019088 <tickslock>
    80002d0e:	ec1fd0ef          	jal	80000bce <acquire>
  xticks = ticks;
    80002d12:	00007497          	auipc	s1,0x7
    80002d16:	6364a483          	lw	s1,1590(s1) # 8000a348 <ticks>
  release(&tickslock);
    80002d1a:	00016517          	auipc	a0,0x16
    80002d1e:	36e50513          	addi	a0,a0,878 # 80019088 <tickslock>
    80002d22:	f45fd0ef          	jal	80000c66 <release>
  return xticks;
}
    80002d26:	02049513          	slli	a0,s1,0x20
    80002d2a:	9101                	srli	a0,a0,0x20
    80002d2c:	60e2                	ld	ra,24(sp)
    80002d2e:	6442                	ld	s0,16(sp)
    80002d30:	64a2                	ld	s1,8(sp)
    80002d32:	6105                	addi	sp,sp,32
    80002d34:	8082                	ret

0000000080002d36 <sys_getreadcount>:

// return the total number of bytes read by read() system calls
uint64
sys_getreadcount(void)
{
    80002d36:	1101                	addi	sp,sp,-32
    80002d38:	ec06                	sd	ra,24(sp)
    80002d3a:	e822                	sd	s0,16(sp)
    80002d3c:	e426                	sd	s1,8(sp)
    80002d3e:	1000                	addi	s0,sp,32
  extern uint64 total_bytes_read;
  extern struct spinlock read_count_lock;
  uint64 count;
  
  acquire(&read_count_lock);
    80002d40:	00016517          	auipc	a0,0x16
    80002d44:	36050513          	addi	a0,a0,864 # 800190a0 <read_count_lock>
    80002d48:	e87fd0ef          	jal	80000bce <acquire>
  count = total_bytes_read;
    80002d4c:	00007497          	auipc	s1,0x7
    80002d50:	6044b483          	ld	s1,1540(s1) # 8000a350 <total_bytes_read>
  release(&read_count_lock);
    80002d54:	00016517          	auipc	a0,0x16
    80002d58:	34c50513          	addi	a0,a0,844 # 800190a0 <read_count_lock>
    80002d5c:	f0bfd0ef          	jal	80000c66 <release>
  return count;
}
    80002d60:	8526                	mv	a0,s1
    80002d62:	60e2                	ld	ra,24(sp)
    80002d64:	6442                	ld	s0,16(sp)
    80002d66:	64a2                	ld	s1,8(sp)
    80002d68:	6105                	addi	sp,sp,32
    80002d6a:	8082                	ret

0000000080002d6c <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002d6c:	7179                	addi	sp,sp,-48
    80002d6e:	f406                	sd	ra,40(sp)
    80002d70:	f022                	sd	s0,32(sp)
    80002d72:	ec26                	sd	s1,24(sp)
    80002d74:	e84a                	sd	s2,16(sp)
    80002d76:	e44e                	sd	s3,8(sp)
    80002d78:	e052                	sd	s4,0(sp)
    80002d7a:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002d7c:	00004597          	auipc	a1,0x4
    80002d80:	66458593          	addi	a1,a1,1636 # 800073e0 <etext+0x3e0>
    80002d84:	00016517          	auipc	a0,0x16
    80002d88:	33450513          	addi	a0,a0,820 # 800190b8 <bcache>
    80002d8c:	dc3fd0ef          	jal	80000b4e <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002d90:	0001e797          	auipc	a5,0x1e
    80002d94:	32878793          	addi	a5,a5,808 # 800210b8 <bcache+0x8000>
    80002d98:	0001e717          	auipc	a4,0x1e
    80002d9c:	58870713          	addi	a4,a4,1416 # 80021320 <bcache+0x8268>
    80002da0:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002da4:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002da8:	00016497          	auipc	s1,0x16
    80002dac:	32848493          	addi	s1,s1,808 # 800190d0 <bcache+0x18>
    b->next = bcache.head.next;
    80002db0:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002db2:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002db4:	00004a17          	auipc	s4,0x4
    80002db8:	634a0a13          	addi	s4,s4,1588 # 800073e8 <etext+0x3e8>
    b->next = bcache.head.next;
    80002dbc:	2b893783          	ld	a5,696(s2)
    80002dc0:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002dc2:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002dc6:	85d2                	mv	a1,s4
    80002dc8:	01048513          	addi	a0,s1,16
    80002dcc:	322010ef          	jal	800040ee <initsleeplock>
    bcache.head.next->prev = b;
    80002dd0:	2b893783          	ld	a5,696(s2)
    80002dd4:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002dd6:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002dda:	45848493          	addi	s1,s1,1112
    80002dde:	fd349fe3          	bne	s1,s3,80002dbc <binit+0x50>
  }
}
    80002de2:	70a2                	ld	ra,40(sp)
    80002de4:	7402                	ld	s0,32(sp)
    80002de6:	64e2                	ld	s1,24(sp)
    80002de8:	6942                	ld	s2,16(sp)
    80002dea:	69a2                	ld	s3,8(sp)
    80002dec:	6a02                	ld	s4,0(sp)
    80002dee:	6145                	addi	sp,sp,48
    80002df0:	8082                	ret

0000000080002df2 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002df2:	7179                	addi	sp,sp,-48
    80002df4:	f406                	sd	ra,40(sp)
    80002df6:	f022                	sd	s0,32(sp)
    80002df8:	ec26                	sd	s1,24(sp)
    80002dfa:	e84a                	sd	s2,16(sp)
    80002dfc:	e44e                	sd	s3,8(sp)
    80002dfe:	1800                	addi	s0,sp,48
    80002e00:	892a                	mv	s2,a0
    80002e02:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002e04:	00016517          	auipc	a0,0x16
    80002e08:	2b450513          	addi	a0,a0,692 # 800190b8 <bcache>
    80002e0c:	dc3fd0ef          	jal	80000bce <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002e10:	0001e497          	auipc	s1,0x1e
    80002e14:	5604b483          	ld	s1,1376(s1) # 80021370 <bcache+0x82b8>
    80002e18:	0001e797          	auipc	a5,0x1e
    80002e1c:	50878793          	addi	a5,a5,1288 # 80021320 <bcache+0x8268>
    80002e20:	02f48b63          	beq	s1,a5,80002e56 <bread+0x64>
    80002e24:	873e                	mv	a4,a5
    80002e26:	a021                	j	80002e2e <bread+0x3c>
    80002e28:	68a4                	ld	s1,80(s1)
    80002e2a:	02e48663          	beq	s1,a4,80002e56 <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80002e2e:	449c                	lw	a5,8(s1)
    80002e30:	ff279ce3          	bne	a5,s2,80002e28 <bread+0x36>
    80002e34:	44dc                	lw	a5,12(s1)
    80002e36:	ff3799e3          	bne	a5,s3,80002e28 <bread+0x36>
      b->refcnt++;
    80002e3a:	40bc                	lw	a5,64(s1)
    80002e3c:	2785                	addiw	a5,a5,1
    80002e3e:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002e40:	00016517          	auipc	a0,0x16
    80002e44:	27850513          	addi	a0,a0,632 # 800190b8 <bcache>
    80002e48:	e1ffd0ef          	jal	80000c66 <release>
      acquiresleep(&b->lock);
    80002e4c:	01048513          	addi	a0,s1,16
    80002e50:	2d4010ef          	jal	80004124 <acquiresleep>
      return b;
    80002e54:	a889                	j	80002ea6 <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002e56:	0001e497          	auipc	s1,0x1e
    80002e5a:	5124b483          	ld	s1,1298(s1) # 80021368 <bcache+0x82b0>
    80002e5e:	0001e797          	auipc	a5,0x1e
    80002e62:	4c278793          	addi	a5,a5,1218 # 80021320 <bcache+0x8268>
    80002e66:	00f48863          	beq	s1,a5,80002e76 <bread+0x84>
    80002e6a:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80002e6c:	40bc                	lw	a5,64(s1)
    80002e6e:	cb91                	beqz	a5,80002e82 <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002e70:	64a4                	ld	s1,72(s1)
    80002e72:	fee49de3          	bne	s1,a4,80002e6c <bread+0x7a>
  panic("bget: no buffers");
    80002e76:	00004517          	auipc	a0,0x4
    80002e7a:	57a50513          	addi	a0,a0,1402 # 800073f0 <etext+0x3f0>
    80002e7e:	963fd0ef          	jal	800007e0 <panic>
      b->dev = dev;
    80002e82:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002e86:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002e8a:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002e8e:	4785                	li	a5,1
    80002e90:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002e92:	00016517          	auipc	a0,0x16
    80002e96:	22650513          	addi	a0,a0,550 # 800190b8 <bcache>
    80002e9a:	dcdfd0ef          	jal	80000c66 <release>
      acquiresleep(&b->lock);
    80002e9e:	01048513          	addi	a0,s1,16
    80002ea2:	282010ef          	jal	80004124 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002ea6:	409c                	lw	a5,0(s1)
    80002ea8:	cb89                	beqz	a5,80002eba <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002eaa:	8526                	mv	a0,s1
    80002eac:	70a2                	ld	ra,40(sp)
    80002eae:	7402                	ld	s0,32(sp)
    80002eb0:	64e2                	ld	s1,24(sp)
    80002eb2:	6942                	ld	s2,16(sp)
    80002eb4:	69a2                	ld	s3,8(sp)
    80002eb6:	6145                	addi	sp,sp,48
    80002eb8:	8082                	ret
    virtio_disk_rw(b, 0);
    80002eba:	4581                	li	a1,0
    80002ebc:	8526                	mv	a0,s1
    80002ebe:	2d3020ef          	jal	80005990 <virtio_disk_rw>
    b->valid = 1;
    80002ec2:	4785                	li	a5,1
    80002ec4:	c09c                	sw	a5,0(s1)
  return b;
    80002ec6:	b7d5                	j	80002eaa <bread+0xb8>

0000000080002ec8 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002ec8:	1101                	addi	sp,sp,-32
    80002eca:	ec06                	sd	ra,24(sp)
    80002ecc:	e822                	sd	s0,16(sp)
    80002ece:	e426                	sd	s1,8(sp)
    80002ed0:	1000                	addi	s0,sp,32
    80002ed2:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002ed4:	0541                	addi	a0,a0,16
    80002ed6:	2cc010ef          	jal	800041a2 <holdingsleep>
    80002eda:	c911                	beqz	a0,80002eee <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002edc:	4585                	li	a1,1
    80002ede:	8526                	mv	a0,s1
    80002ee0:	2b1020ef          	jal	80005990 <virtio_disk_rw>
}
    80002ee4:	60e2                	ld	ra,24(sp)
    80002ee6:	6442                	ld	s0,16(sp)
    80002ee8:	64a2                	ld	s1,8(sp)
    80002eea:	6105                	addi	sp,sp,32
    80002eec:	8082                	ret
    panic("bwrite");
    80002eee:	00004517          	auipc	a0,0x4
    80002ef2:	51a50513          	addi	a0,a0,1306 # 80007408 <etext+0x408>
    80002ef6:	8ebfd0ef          	jal	800007e0 <panic>

0000000080002efa <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002efa:	1101                	addi	sp,sp,-32
    80002efc:	ec06                	sd	ra,24(sp)
    80002efe:	e822                	sd	s0,16(sp)
    80002f00:	e426                	sd	s1,8(sp)
    80002f02:	e04a                	sd	s2,0(sp)
    80002f04:	1000                	addi	s0,sp,32
    80002f06:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002f08:	01050913          	addi	s2,a0,16
    80002f0c:	854a                	mv	a0,s2
    80002f0e:	294010ef          	jal	800041a2 <holdingsleep>
    80002f12:	c135                	beqz	a0,80002f76 <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80002f14:	854a                	mv	a0,s2
    80002f16:	254010ef          	jal	8000416a <releasesleep>

  acquire(&bcache.lock);
    80002f1a:	00016517          	auipc	a0,0x16
    80002f1e:	19e50513          	addi	a0,a0,414 # 800190b8 <bcache>
    80002f22:	cadfd0ef          	jal	80000bce <acquire>
  b->refcnt--;
    80002f26:	40bc                	lw	a5,64(s1)
    80002f28:	37fd                	addiw	a5,a5,-1
    80002f2a:	0007871b          	sext.w	a4,a5
    80002f2e:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002f30:	e71d                	bnez	a4,80002f5e <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002f32:	68b8                	ld	a4,80(s1)
    80002f34:	64bc                	ld	a5,72(s1)
    80002f36:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002f38:	68b8                	ld	a4,80(s1)
    80002f3a:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002f3c:	0001e797          	auipc	a5,0x1e
    80002f40:	17c78793          	addi	a5,a5,380 # 800210b8 <bcache+0x8000>
    80002f44:	2b87b703          	ld	a4,696(a5)
    80002f48:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002f4a:	0001e717          	auipc	a4,0x1e
    80002f4e:	3d670713          	addi	a4,a4,982 # 80021320 <bcache+0x8268>
    80002f52:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002f54:	2b87b703          	ld	a4,696(a5)
    80002f58:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002f5a:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80002f5e:	00016517          	auipc	a0,0x16
    80002f62:	15a50513          	addi	a0,a0,346 # 800190b8 <bcache>
    80002f66:	d01fd0ef          	jal	80000c66 <release>
}
    80002f6a:	60e2                	ld	ra,24(sp)
    80002f6c:	6442                	ld	s0,16(sp)
    80002f6e:	64a2                	ld	s1,8(sp)
    80002f70:	6902                	ld	s2,0(sp)
    80002f72:	6105                	addi	sp,sp,32
    80002f74:	8082                	ret
    panic("brelse");
    80002f76:	00004517          	auipc	a0,0x4
    80002f7a:	49a50513          	addi	a0,a0,1178 # 80007410 <etext+0x410>
    80002f7e:	863fd0ef          	jal	800007e0 <panic>

0000000080002f82 <bpin>:

void
bpin(struct buf *b) {
    80002f82:	1101                	addi	sp,sp,-32
    80002f84:	ec06                	sd	ra,24(sp)
    80002f86:	e822                	sd	s0,16(sp)
    80002f88:	e426                	sd	s1,8(sp)
    80002f8a:	1000                	addi	s0,sp,32
    80002f8c:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002f8e:	00016517          	auipc	a0,0x16
    80002f92:	12a50513          	addi	a0,a0,298 # 800190b8 <bcache>
    80002f96:	c39fd0ef          	jal	80000bce <acquire>
  b->refcnt++;
    80002f9a:	40bc                	lw	a5,64(s1)
    80002f9c:	2785                	addiw	a5,a5,1
    80002f9e:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002fa0:	00016517          	auipc	a0,0x16
    80002fa4:	11850513          	addi	a0,a0,280 # 800190b8 <bcache>
    80002fa8:	cbffd0ef          	jal	80000c66 <release>
}
    80002fac:	60e2                	ld	ra,24(sp)
    80002fae:	6442                	ld	s0,16(sp)
    80002fb0:	64a2                	ld	s1,8(sp)
    80002fb2:	6105                	addi	sp,sp,32
    80002fb4:	8082                	ret

0000000080002fb6 <bunpin>:

void
bunpin(struct buf *b) {
    80002fb6:	1101                	addi	sp,sp,-32
    80002fb8:	ec06                	sd	ra,24(sp)
    80002fba:	e822                	sd	s0,16(sp)
    80002fbc:	e426                	sd	s1,8(sp)
    80002fbe:	1000                	addi	s0,sp,32
    80002fc0:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002fc2:	00016517          	auipc	a0,0x16
    80002fc6:	0f650513          	addi	a0,a0,246 # 800190b8 <bcache>
    80002fca:	c05fd0ef          	jal	80000bce <acquire>
  b->refcnt--;
    80002fce:	40bc                	lw	a5,64(s1)
    80002fd0:	37fd                	addiw	a5,a5,-1
    80002fd2:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002fd4:	00016517          	auipc	a0,0x16
    80002fd8:	0e450513          	addi	a0,a0,228 # 800190b8 <bcache>
    80002fdc:	c8bfd0ef          	jal	80000c66 <release>
}
    80002fe0:	60e2                	ld	ra,24(sp)
    80002fe2:	6442                	ld	s0,16(sp)
    80002fe4:	64a2                	ld	s1,8(sp)
    80002fe6:	6105                	addi	sp,sp,32
    80002fe8:	8082                	ret

0000000080002fea <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002fea:	1101                	addi	sp,sp,-32
    80002fec:	ec06                	sd	ra,24(sp)
    80002fee:	e822                	sd	s0,16(sp)
    80002ff0:	e426                	sd	s1,8(sp)
    80002ff2:	e04a                	sd	s2,0(sp)
    80002ff4:	1000                	addi	s0,sp,32
    80002ff6:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002ff8:	00d5d59b          	srliw	a1,a1,0xd
    80002ffc:	0001e797          	auipc	a5,0x1e
    80003000:	7987a783          	lw	a5,1944(a5) # 80021794 <sb+0x1c>
    80003004:	9dbd                	addw	a1,a1,a5
    80003006:	dedff0ef          	jal	80002df2 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    8000300a:	0074f713          	andi	a4,s1,7
    8000300e:	4785                	li	a5,1
    80003010:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    80003014:	14ce                	slli	s1,s1,0x33
    80003016:	90d9                	srli	s1,s1,0x36
    80003018:	00950733          	add	a4,a0,s1
    8000301c:	05874703          	lbu	a4,88(a4)
    80003020:	00e7f6b3          	and	a3,a5,a4
    80003024:	c29d                	beqz	a3,8000304a <bfree+0x60>
    80003026:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80003028:	94aa                	add	s1,s1,a0
    8000302a:	fff7c793          	not	a5,a5
    8000302e:	8f7d                	and	a4,a4,a5
    80003030:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80003034:	7f9000ef          	jal	8000402c <log_write>
  brelse(bp);
    80003038:	854a                	mv	a0,s2
    8000303a:	ec1ff0ef          	jal	80002efa <brelse>
}
    8000303e:	60e2                	ld	ra,24(sp)
    80003040:	6442                	ld	s0,16(sp)
    80003042:	64a2                	ld	s1,8(sp)
    80003044:	6902                	ld	s2,0(sp)
    80003046:	6105                	addi	sp,sp,32
    80003048:	8082                	ret
    panic("freeing free block");
    8000304a:	00004517          	auipc	a0,0x4
    8000304e:	3ce50513          	addi	a0,a0,974 # 80007418 <etext+0x418>
    80003052:	f8efd0ef          	jal	800007e0 <panic>

0000000080003056 <balloc>:
{
    80003056:	711d                	addi	sp,sp,-96
    80003058:	ec86                	sd	ra,88(sp)
    8000305a:	e8a2                	sd	s0,80(sp)
    8000305c:	e4a6                	sd	s1,72(sp)
    8000305e:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80003060:	0001e797          	auipc	a5,0x1e
    80003064:	71c7a783          	lw	a5,1820(a5) # 8002177c <sb+0x4>
    80003068:	0e078f63          	beqz	a5,80003166 <balloc+0x110>
    8000306c:	e0ca                	sd	s2,64(sp)
    8000306e:	fc4e                	sd	s3,56(sp)
    80003070:	f852                	sd	s4,48(sp)
    80003072:	f456                	sd	s5,40(sp)
    80003074:	f05a                	sd	s6,32(sp)
    80003076:	ec5e                	sd	s7,24(sp)
    80003078:	e862                	sd	s8,16(sp)
    8000307a:	e466                	sd	s9,8(sp)
    8000307c:	8baa                	mv	s7,a0
    8000307e:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003080:	0001eb17          	auipc	s6,0x1e
    80003084:	6f8b0b13          	addi	s6,s6,1784 # 80021778 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003088:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    8000308a:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000308c:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    8000308e:	6c89                	lui	s9,0x2
    80003090:	a0b5                	j	800030fc <balloc+0xa6>
        bp->data[bi/8] |= m;  // Mark block in use.
    80003092:	97ca                	add	a5,a5,s2
    80003094:	8e55                	or	a2,a2,a3
    80003096:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    8000309a:	854a                	mv	a0,s2
    8000309c:	791000ef          	jal	8000402c <log_write>
        brelse(bp);
    800030a0:	854a                	mv	a0,s2
    800030a2:	e59ff0ef          	jal	80002efa <brelse>
  bp = bread(dev, bno);
    800030a6:	85a6                	mv	a1,s1
    800030a8:	855e                	mv	a0,s7
    800030aa:	d49ff0ef          	jal	80002df2 <bread>
    800030ae:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    800030b0:	40000613          	li	a2,1024
    800030b4:	4581                	li	a1,0
    800030b6:	05850513          	addi	a0,a0,88
    800030ba:	be9fd0ef          	jal	80000ca2 <memset>
  log_write(bp);
    800030be:	854a                	mv	a0,s2
    800030c0:	76d000ef          	jal	8000402c <log_write>
  brelse(bp);
    800030c4:	854a                	mv	a0,s2
    800030c6:	e35ff0ef          	jal	80002efa <brelse>
}
    800030ca:	6906                	ld	s2,64(sp)
    800030cc:	79e2                	ld	s3,56(sp)
    800030ce:	7a42                	ld	s4,48(sp)
    800030d0:	7aa2                	ld	s5,40(sp)
    800030d2:	7b02                	ld	s6,32(sp)
    800030d4:	6be2                	ld	s7,24(sp)
    800030d6:	6c42                	ld	s8,16(sp)
    800030d8:	6ca2                	ld	s9,8(sp)
}
    800030da:	8526                	mv	a0,s1
    800030dc:	60e6                	ld	ra,88(sp)
    800030de:	6446                	ld	s0,80(sp)
    800030e0:	64a6                	ld	s1,72(sp)
    800030e2:	6125                	addi	sp,sp,96
    800030e4:	8082                	ret
    brelse(bp);
    800030e6:	854a                	mv	a0,s2
    800030e8:	e13ff0ef          	jal	80002efa <brelse>
  for(b = 0; b < sb.size; b += BPB){
    800030ec:	015c87bb          	addw	a5,s9,s5
    800030f0:	00078a9b          	sext.w	s5,a5
    800030f4:	004b2703          	lw	a4,4(s6)
    800030f8:	04eaff63          	bgeu	s5,a4,80003156 <balloc+0x100>
    bp = bread(dev, BBLOCK(b, sb));
    800030fc:	41fad79b          	sraiw	a5,s5,0x1f
    80003100:	0137d79b          	srliw	a5,a5,0x13
    80003104:	015787bb          	addw	a5,a5,s5
    80003108:	40d7d79b          	sraiw	a5,a5,0xd
    8000310c:	01cb2583          	lw	a1,28(s6)
    80003110:	9dbd                	addw	a1,a1,a5
    80003112:	855e                	mv	a0,s7
    80003114:	cdfff0ef          	jal	80002df2 <bread>
    80003118:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000311a:	004b2503          	lw	a0,4(s6)
    8000311e:	000a849b          	sext.w	s1,s5
    80003122:	8762                	mv	a4,s8
    80003124:	fca4f1e3          	bgeu	s1,a0,800030e6 <balloc+0x90>
      m = 1 << (bi % 8);
    80003128:	00777693          	andi	a3,a4,7
    8000312c:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80003130:	41f7579b          	sraiw	a5,a4,0x1f
    80003134:	01d7d79b          	srliw	a5,a5,0x1d
    80003138:	9fb9                	addw	a5,a5,a4
    8000313a:	4037d79b          	sraiw	a5,a5,0x3
    8000313e:	00f90633          	add	a2,s2,a5
    80003142:	05864603          	lbu	a2,88(a2)
    80003146:	00c6f5b3          	and	a1,a3,a2
    8000314a:	d5a1                	beqz	a1,80003092 <balloc+0x3c>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000314c:	2705                	addiw	a4,a4,1
    8000314e:	2485                	addiw	s1,s1,1
    80003150:	fd471ae3          	bne	a4,s4,80003124 <balloc+0xce>
    80003154:	bf49                	j	800030e6 <balloc+0x90>
    80003156:	6906                	ld	s2,64(sp)
    80003158:	79e2                	ld	s3,56(sp)
    8000315a:	7a42                	ld	s4,48(sp)
    8000315c:	7aa2                	ld	s5,40(sp)
    8000315e:	7b02                	ld	s6,32(sp)
    80003160:	6be2                	ld	s7,24(sp)
    80003162:	6c42                	ld	s8,16(sp)
    80003164:	6ca2                	ld	s9,8(sp)
  printf("balloc: out of blocks\n");
    80003166:	00004517          	auipc	a0,0x4
    8000316a:	2ca50513          	addi	a0,a0,714 # 80007430 <etext+0x430>
    8000316e:	b8cfd0ef          	jal	800004fa <printf>
  return 0;
    80003172:	4481                	li	s1,0
    80003174:	b79d                	j	800030da <balloc+0x84>

0000000080003176 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80003176:	7179                	addi	sp,sp,-48
    80003178:	f406                	sd	ra,40(sp)
    8000317a:	f022                	sd	s0,32(sp)
    8000317c:	ec26                	sd	s1,24(sp)
    8000317e:	e84a                	sd	s2,16(sp)
    80003180:	e44e                	sd	s3,8(sp)
    80003182:	1800                	addi	s0,sp,48
    80003184:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80003186:	47ad                	li	a5,11
    80003188:	02b7e663          	bltu	a5,a1,800031b4 <bmap+0x3e>
    if((addr = ip->addrs[bn]) == 0){
    8000318c:	02059793          	slli	a5,a1,0x20
    80003190:	01e7d593          	srli	a1,a5,0x1e
    80003194:	00b504b3          	add	s1,a0,a1
    80003198:	0504a903          	lw	s2,80(s1)
    8000319c:	06091a63          	bnez	s2,80003210 <bmap+0x9a>
      addr = balloc(ip->dev);
    800031a0:	4108                	lw	a0,0(a0)
    800031a2:	eb5ff0ef          	jal	80003056 <balloc>
    800031a6:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    800031aa:	06090363          	beqz	s2,80003210 <bmap+0x9a>
        return 0;
      ip->addrs[bn] = addr;
    800031ae:	0524a823          	sw	s2,80(s1)
    800031b2:	a8b9                	j	80003210 <bmap+0x9a>
    }
    return addr;
  }
  bn -= NDIRECT;
    800031b4:	ff45849b          	addiw	s1,a1,-12
    800031b8:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    800031bc:	0ff00793          	li	a5,255
    800031c0:	06e7ee63          	bltu	a5,a4,8000323c <bmap+0xc6>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    800031c4:	08052903          	lw	s2,128(a0)
    800031c8:	00091d63          	bnez	s2,800031e2 <bmap+0x6c>
      addr = balloc(ip->dev);
    800031cc:	4108                	lw	a0,0(a0)
    800031ce:	e89ff0ef          	jal	80003056 <balloc>
    800031d2:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    800031d6:	02090d63          	beqz	s2,80003210 <bmap+0x9a>
    800031da:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    800031dc:	0929a023          	sw	s2,128(s3)
    800031e0:	a011                	j	800031e4 <bmap+0x6e>
    800031e2:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    800031e4:	85ca                	mv	a1,s2
    800031e6:	0009a503          	lw	a0,0(s3)
    800031ea:	c09ff0ef          	jal	80002df2 <bread>
    800031ee:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    800031f0:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    800031f4:	02049713          	slli	a4,s1,0x20
    800031f8:	01e75593          	srli	a1,a4,0x1e
    800031fc:	00b784b3          	add	s1,a5,a1
    80003200:	0004a903          	lw	s2,0(s1)
    80003204:	00090e63          	beqz	s2,80003220 <bmap+0xaa>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80003208:	8552                	mv	a0,s4
    8000320a:	cf1ff0ef          	jal	80002efa <brelse>
    return addr;
    8000320e:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003210:	854a                	mv	a0,s2
    80003212:	70a2                	ld	ra,40(sp)
    80003214:	7402                	ld	s0,32(sp)
    80003216:	64e2                	ld	s1,24(sp)
    80003218:	6942                	ld	s2,16(sp)
    8000321a:	69a2                	ld	s3,8(sp)
    8000321c:	6145                	addi	sp,sp,48
    8000321e:	8082                	ret
      addr = balloc(ip->dev);
    80003220:	0009a503          	lw	a0,0(s3)
    80003224:	e33ff0ef          	jal	80003056 <balloc>
    80003228:	0005091b          	sext.w	s2,a0
      if(addr){
    8000322c:	fc090ee3          	beqz	s2,80003208 <bmap+0x92>
        a[bn] = addr;
    80003230:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    80003234:	8552                	mv	a0,s4
    80003236:	5f7000ef          	jal	8000402c <log_write>
    8000323a:	b7f9                	j	80003208 <bmap+0x92>
    8000323c:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    8000323e:	00004517          	auipc	a0,0x4
    80003242:	20a50513          	addi	a0,a0,522 # 80007448 <etext+0x448>
    80003246:	d9afd0ef          	jal	800007e0 <panic>

000000008000324a <iget>:
{
    8000324a:	7179                	addi	sp,sp,-48
    8000324c:	f406                	sd	ra,40(sp)
    8000324e:	f022                	sd	s0,32(sp)
    80003250:	ec26                	sd	s1,24(sp)
    80003252:	e84a                	sd	s2,16(sp)
    80003254:	e44e                	sd	s3,8(sp)
    80003256:	e052                	sd	s4,0(sp)
    80003258:	1800                	addi	s0,sp,48
    8000325a:	89aa                	mv	s3,a0
    8000325c:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    8000325e:	0001e517          	auipc	a0,0x1e
    80003262:	53a50513          	addi	a0,a0,1338 # 80021798 <itable>
    80003266:	969fd0ef          	jal	80000bce <acquire>
  empty = 0;
    8000326a:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    8000326c:	0001e497          	auipc	s1,0x1e
    80003270:	54448493          	addi	s1,s1,1348 # 800217b0 <itable+0x18>
    80003274:	00020697          	auipc	a3,0x20
    80003278:	fcc68693          	addi	a3,a3,-52 # 80023240 <log>
    8000327c:	a039                	j	8000328a <iget+0x40>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    8000327e:	02090963          	beqz	s2,800032b0 <iget+0x66>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80003282:	08848493          	addi	s1,s1,136
    80003286:	02d48863          	beq	s1,a3,800032b6 <iget+0x6c>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    8000328a:	449c                	lw	a5,8(s1)
    8000328c:	fef059e3          	blez	a5,8000327e <iget+0x34>
    80003290:	4098                	lw	a4,0(s1)
    80003292:	ff3716e3          	bne	a4,s3,8000327e <iget+0x34>
    80003296:	40d8                	lw	a4,4(s1)
    80003298:	ff4713e3          	bne	a4,s4,8000327e <iget+0x34>
      ip->ref++;
    8000329c:	2785                	addiw	a5,a5,1
    8000329e:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800032a0:	0001e517          	auipc	a0,0x1e
    800032a4:	4f850513          	addi	a0,a0,1272 # 80021798 <itable>
    800032a8:	9bffd0ef          	jal	80000c66 <release>
      return ip;
    800032ac:	8926                	mv	s2,s1
    800032ae:	a02d                	j	800032d8 <iget+0x8e>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800032b0:	fbe9                	bnez	a5,80003282 <iget+0x38>
      empty = ip;
    800032b2:	8926                	mv	s2,s1
    800032b4:	b7f9                	j	80003282 <iget+0x38>
  if(empty == 0)
    800032b6:	02090a63          	beqz	s2,800032ea <iget+0xa0>
  ip->dev = dev;
    800032ba:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    800032be:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    800032c2:	4785                	li	a5,1
    800032c4:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    800032c8:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    800032cc:	0001e517          	auipc	a0,0x1e
    800032d0:	4cc50513          	addi	a0,a0,1228 # 80021798 <itable>
    800032d4:	993fd0ef          	jal	80000c66 <release>
}
    800032d8:	854a                	mv	a0,s2
    800032da:	70a2                	ld	ra,40(sp)
    800032dc:	7402                	ld	s0,32(sp)
    800032de:	64e2                	ld	s1,24(sp)
    800032e0:	6942                	ld	s2,16(sp)
    800032e2:	69a2                	ld	s3,8(sp)
    800032e4:	6a02                	ld	s4,0(sp)
    800032e6:	6145                	addi	sp,sp,48
    800032e8:	8082                	ret
    panic("iget: no inodes");
    800032ea:	00004517          	auipc	a0,0x4
    800032ee:	17650513          	addi	a0,a0,374 # 80007460 <etext+0x460>
    800032f2:	ceefd0ef          	jal	800007e0 <panic>

00000000800032f6 <iinit>:
{
    800032f6:	7179                	addi	sp,sp,-48
    800032f8:	f406                	sd	ra,40(sp)
    800032fa:	f022                	sd	s0,32(sp)
    800032fc:	ec26                	sd	s1,24(sp)
    800032fe:	e84a                	sd	s2,16(sp)
    80003300:	e44e                	sd	s3,8(sp)
    80003302:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003304:	00004597          	auipc	a1,0x4
    80003308:	16c58593          	addi	a1,a1,364 # 80007470 <etext+0x470>
    8000330c:	0001e517          	auipc	a0,0x1e
    80003310:	48c50513          	addi	a0,a0,1164 # 80021798 <itable>
    80003314:	83bfd0ef          	jal	80000b4e <initlock>
  for(i = 0; i < NINODE; i++) {
    80003318:	0001e497          	auipc	s1,0x1e
    8000331c:	4a848493          	addi	s1,s1,1192 # 800217c0 <itable+0x28>
    80003320:	00020997          	auipc	s3,0x20
    80003324:	f3098993          	addi	s3,s3,-208 # 80023250 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003328:	00004917          	auipc	s2,0x4
    8000332c:	15090913          	addi	s2,s2,336 # 80007478 <etext+0x478>
    80003330:	85ca                	mv	a1,s2
    80003332:	8526                	mv	a0,s1
    80003334:	5bb000ef          	jal	800040ee <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    80003338:	08848493          	addi	s1,s1,136
    8000333c:	ff349ae3          	bne	s1,s3,80003330 <iinit+0x3a>
}
    80003340:	70a2                	ld	ra,40(sp)
    80003342:	7402                	ld	s0,32(sp)
    80003344:	64e2                	ld	s1,24(sp)
    80003346:	6942                	ld	s2,16(sp)
    80003348:	69a2                	ld	s3,8(sp)
    8000334a:	6145                	addi	sp,sp,48
    8000334c:	8082                	ret

000000008000334e <ialloc>:
{
    8000334e:	7139                	addi	sp,sp,-64
    80003350:	fc06                	sd	ra,56(sp)
    80003352:	f822                	sd	s0,48(sp)
    80003354:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    80003356:	0001e717          	auipc	a4,0x1e
    8000335a:	42e72703          	lw	a4,1070(a4) # 80021784 <sb+0xc>
    8000335e:	4785                	li	a5,1
    80003360:	06e7f063          	bgeu	a5,a4,800033c0 <ialloc+0x72>
    80003364:	f426                	sd	s1,40(sp)
    80003366:	f04a                	sd	s2,32(sp)
    80003368:	ec4e                	sd	s3,24(sp)
    8000336a:	e852                	sd	s4,16(sp)
    8000336c:	e456                	sd	s5,8(sp)
    8000336e:	e05a                	sd	s6,0(sp)
    80003370:	8aaa                	mv	s5,a0
    80003372:	8b2e                	mv	s6,a1
    80003374:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    80003376:	0001ea17          	auipc	s4,0x1e
    8000337a:	402a0a13          	addi	s4,s4,1026 # 80021778 <sb>
    8000337e:	00495593          	srli	a1,s2,0x4
    80003382:	018a2783          	lw	a5,24(s4)
    80003386:	9dbd                	addw	a1,a1,a5
    80003388:	8556                	mv	a0,s5
    8000338a:	a69ff0ef          	jal	80002df2 <bread>
    8000338e:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    80003390:	05850993          	addi	s3,a0,88
    80003394:	00f97793          	andi	a5,s2,15
    80003398:	079a                	slli	a5,a5,0x6
    8000339a:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    8000339c:	00099783          	lh	a5,0(s3)
    800033a0:	cb9d                	beqz	a5,800033d6 <ialloc+0x88>
    brelse(bp);
    800033a2:	b59ff0ef          	jal	80002efa <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    800033a6:	0905                	addi	s2,s2,1
    800033a8:	00ca2703          	lw	a4,12(s4)
    800033ac:	0009079b          	sext.w	a5,s2
    800033b0:	fce7e7e3          	bltu	a5,a4,8000337e <ialloc+0x30>
    800033b4:	74a2                	ld	s1,40(sp)
    800033b6:	7902                	ld	s2,32(sp)
    800033b8:	69e2                	ld	s3,24(sp)
    800033ba:	6a42                	ld	s4,16(sp)
    800033bc:	6aa2                	ld	s5,8(sp)
    800033be:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    800033c0:	00004517          	auipc	a0,0x4
    800033c4:	0c050513          	addi	a0,a0,192 # 80007480 <etext+0x480>
    800033c8:	932fd0ef          	jal	800004fa <printf>
  return 0;
    800033cc:	4501                	li	a0,0
}
    800033ce:	70e2                	ld	ra,56(sp)
    800033d0:	7442                	ld	s0,48(sp)
    800033d2:	6121                	addi	sp,sp,64
    800033d4:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    800033d6:	04000613          	li	a2,64
    800033da:	4581                	li	a1,0
    800033dc:	854e                	mv	a0,s3
    800033de:	8c5fd0ef          	jal	80000ca2 <memset>
      dip->type = type;
    800033e2:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    800033e6:	8526                	mv	a0,s1
    800033e8:	445000ef          	jal	8000402c <log_write>
      brelse(bp);
    800033ec:	8526                	mv	a0,s1
    800033ee:	b0dff0ef          	jal	80002efa <brelse>
      return iget(dev, inum);
    800033f2:	0009059b          	sext.w	a1,s2
    800033f6:	8556                	mv	a0,s5
    800033f8:	e53ff0ef          	jal	8000324a <iget>
    800033fc:	74a2                	ld	s1,40(sp)
    800033fe:	7902                	ld	s2,32(sp)
    80003400:	69e2                	ld	s3,24(sp)
    80003402:	6a42                	ld	s4,16(sp)
    80003404:	6aa2                	ld	s5,8(sp)
    80003406:	6b02                	ld	s6,0(sp)
    80003408:	b7d9                	j	800033ce <ialloc+0x80>

000000008000340a <iupdate>:
{
    8000340a:	1101                	addi	sp,sp,-32
    8000340c:	ec06                	sd	ra,24(sp)
    8000340e:	e822                	sd	s0,16(sp)
    80003410:	e426                	sd	s1,8(sp)
    80003412:	e04a                	sd	s2,0(sp)
    80003414:	1000                	addi	s0,sp,32
    80003416:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003418:	415c                	lw	a5,4(a0)
    8000341a:	0047d79b          	srliw	a5,a5,0x4
    8000341e:	0001e597          	auipc	a1,0x1e
    80003422:	3725a583          	lw	a1,882(a1) # 80021790 <sb+0x18>
    80003426:	9dbd                	addw	a1,a1,a5
    80003428:	4108                	lw	a0,0(a0)
    8000342a:	9c9ff0ef          	jal	80002df2 <bread>
    8000342e:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003430:	05850793          	addi	a5,a0,88
    80003434:	40d8                	lw	a4,4(s1)
    80003436:	8b3d                	andi	a4,a4,15
    80003438:	071a                	slli	a4,a4,0x6
    8000343a:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    8000343c:	04449703          	lh	a4,68(s1)
    80003440:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003444:	04649703          	lh	a4,70(s1)
    80003448:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    8000344c:	04849703          	lh	a4,72(s1)
    80003450:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003454:	04a49703          	lh	a4,74(s1)
    80003458:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    8000345c:	44f8                	lw	a4,76(s1)
    8000345e:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003460:	03400613          	li	a2,52
    80003464:	05048593          	addi	a1,s1,80
    80003468:	00c78513          	addi	a0,a5,12
    8000346c:	893fd0ef          	jal	80000cfe <memmove>
  log_write(bp);
    80003470:	854a                	mv	a0,s2
    80003472:	3bb000ef          	jal	8000402c <log_write>
  brelse(bp);
    80003476:	854a                	mv	a0,s2
    80003478:	a83ff0ef          	jal	80002efa <brelse>
}
    8000347c:	60e2                	ld	ra,24(sp)
    8000347e:	6442                	ld	s0,16(sp)
    80003480:	64a2                	ld	s1,8(sp)
    80003482:	6902                	ld	s2,0(sp)
    80003484:	6105                	addi	sp,sp,32
    80003486:	8082                	ret

0000000080003488 <idup>:
{
    80003488:	1101                	addi	sp,sp,-32
    8000348a:	ec06                	sd	ra,24(sp)
    8000348c:	e822                	sd	s0,16(sp)
    8000348e:	e426                	sd	s1,8(sp)
    80003490:	1000                	addi	s0,sp,32
    80003492:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003494:	0001e517          	auipc	a0,0x1e
    80003498:	30450513          	addi	a0,a0,772 # 80021798 <itable>
    8000349c:	f32fd0ef          	jal	80000bce <acquire>
  ip->ref++;
    800034a0:	449c                	lw	a5,8(s1)
    800034a2:	2785                	addiw	a5,a5,1
    800034a4:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800034a6:	0001e517          	auipc	a0,0x1e
    800034aa:	2f250513          	addi	a0,a0,754 # 80021798 <itable>
    800034ae:	fb8fd0ef          	jal	80000c66 <release>
}
    800034b2:	8526                	mv	a0,s1
    800034b4:	60e2                	ld	ra,24(sp)
    800034b6:	6442                	ld	s0,16(sp)
    800034b8:	64a2                	ld	s1,8(sp)
    800034ba:	6105                	addi	sp,sp,32
    800034bc:	8082                	ret

00000000800034be <ilock>:
{
    800034be:	1101                	addi	sp,sp,-32
    800034c0:	ec06                	sd	ra,24(sp)
    800034c2:	e822                	sd	s0,16(sp)
    800034c4:	e426                	sd	s1,8(sp)
    800034c6:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    800034c8:	cd19                	beqz	a0,800034e6 <ilock+0x28>
    800034ca:	84aa                	mv	s1,a0
    800034cc:	451c                	lw	a5,8(a0)
    800034ce:	00f05c63          	blez	a5,800034e6 <ilock+0x28>
  acquiresleep(&ip->lock);
    800034d2:	0541                	addi	a0,a0,16
    800034d4:	451000ef          	jal	80004124 <acquiresleep>
  if(ip->valid == 0){
    800034d8:	40bc                	lw	a5,64(s1)
    800034da:	cf89                	beqz	a5,800034f4 <ilock+0x36>
}
    800034dc:	60e2                	ld	ra,24(sp)
    800034de:	6442                	ld	s0,16(sp)
    800034e0:	64a2                	ld	s1,8(sp)
    800034e2:	6105                	addi	sp,sp,32
    800034e4:	8082                	ret
    800034e6:	e04a                	sd	s2,0(sp)
    panic("ilock");
    800034e8:	00004517          	auipc	a0,0x4
    800034ec:	fb050513          	addi	a0,a0,-80 # 80007498 <etext+0x498>
    800034f0:	af0fd0ef          	jal	800007e0 <panic>
    800034f4:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800034f6:	40dc                	lw	a5,4(s1)
    800034f8:	0047d79b          	srliw	a5,a5,0x4
    800034fc:	0001e597          	auipc	a1,0x1e
    80003500:	2945a583          	lw	a1,660(a1) # 80021790 <sb+0x18>
    80003504:	9dbd                	addw	a1,a1,a5
    80003506:	4088                	lw	a0,0(s1)
    80003508:	8ebff0ef          	jal	80002df2 <bread>
    8000350c:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    8000350e:	05850593          	addi	a1,a0,88
    80003512:	40dc                	lw	a5,4(s1)
    80003514:	8bbd                	andi	a5,a5,15
    80003516:	079a                	slli	a5,a5,0x6
    80003518:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    8000351a:	00059783          	lh	a5,0(a1)
    8000351e:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003522:	00259783          	lh	a5,2(a1)
    80003526:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    8000352a:	00459783          	lh	a5,4(a1)
    8000352e:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003532:	00659783          	lh	a5,6(a1)
    80003536:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    8000353a:	459c                	lw	a5,8(a1)
    8000353c:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    8000353e:	03400613          	li	a2,52
    80003542:	05b1                	addi	a1,a1,12
    80003544:	05048513          	addi	a0,s1,80
    80003548:	fb6fd0ef          	jal	80000cfe <memmove>
    brelse(bp);
    8000354c:	854a                	mv	a0,s2
    8000354e:	9adff0ef          	jal	80002efa <brelse>
    ip->valid = 1;
    80003552:	4785                	li	a5,1
    80003554:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    80003556:	04449783          	lh	a5,68(s1)
    8000355a:	c399                	beqz	a5,80003560 <ilock+0xa2>
    8000355c:	6902                	ld	s2,0(sp)
    8000355e:	bfbd                	j	800034dc <ilock+0x1e>
      panic("ilock: no type");
    80003560:	00004517          	auipc	a0,0x4
    80003564:	f4050513          	addi	a0,a0,-192 # 800074a0 <etext+0x4a0>
    80003568:	a78fd0ef          	jal	800007e0 <panic>

000000008000356c <iunlock>:
{
    8000356c:	1101                	addi	sp,sp,-32
    8000356e:	ec06                	sd	ra,24(sp)
    80003570:	e822                	sd	s0,16(sp)
    80003572:	e426                	sd	s1,8(sp)
    80003574:	e04a                	sd	s2,0(sp)
    80003576:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003578:	c505                	beqz	a0,800035a0 <iunlock+0x34>
    8000357a:	84aa                	mv	s1,a0
    8000357c:	01050913          	addi	s2,a0,16
    80003580:	854a                	mv	a0,s2
    80003582:	421000ef          	jal	800041a2 <holdingsleep>
    80003586:	cd09                	beqz	a0,800035a0 <iunlock+0x34>
    80003588:	449c                	lw	a5,8(s1)
    8000358a:	00f05b63          	blez	a5,800035a0 <iunlock+0x34>
  releasesleep(&ip->lock);
    8000358e:	854a                	mv	a0,s2
    80003590:	3db000ef          	jal	8000416a <releasesleep>
}
    80003594:	60e2                	ld	ra,24(sp)
    80003596:	6442                	ld	s0,16(sp)
    80003598:	64a2                	ld	s1,8(sp)
    8000359a:	6902                	ld	s2,0(sp)
    8000359c:	6105                	addi	sp,sp,32
    8000359e:	8082                	ret
    panic("iunlock");
    800035a0:	00004517          	auipc	a0,0x4
    800035a4:	f1050513          	addi	a0,a0,-240 # 800074b0 <etext+0x4b0>
    800035a8:	a38fd0ef          	jal	800007e0 <panic>

00000000800035ac <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800035ac:	7179                	addi	sp,sp,-48
    800035ae:	f406                	sd	ra,40(sp)
    800035b0:	f022                	sd	s0,32(sp)
    800035b2:	ec26                	sd	s1,24(sp)
    800035b4:	e84a                	sd	s2,16(sp)
    800035b6:	e44e                	sd	s3,8(sp)
    800035b8:	1800                	addi	s0,sp,48
    800035ba:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    800035bc:	05050493          	addi	s1,a0,80
    800035c0:	08050913          	addi	s2,a0,128
    800035c4:	a021                	j	800035cc <itrunc+0x20>
    800035c6:	0491                	addi	s1,s1,4
    800035c8:	01248b63          	beq	s1,s2,800035de <itrunc+0x32>
    if(ip->addrs[i]){
    800035cc:	408c                	lw	a1,0(s1)
    800035ce:	dde5                	beqz	a1,800035c6 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    800035d0:	0009a503          	lw	a0,0(s3)
    800035d4:	a17ff0ef          	jal	80002fea <bfree>
      ip->addrs[i] = 0;
    800035d8:	0004a023          	sw	zero,0(s1)
    800035dc:	b7ed                	j	800035c6 <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    800035de:	0809a583          	lw	a1,128(s3)
    800035e2:	ed89                	bnez	a1,800035fc <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    800035e4:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    800035e8:	854e                	mv	a0,s3
    800035ea:	e21ff0ef          	jal	8000340a <iupdate>
}
    800035ee:	70a2                	ld	ra,40(sp)
    800035f0:	7402                	ld	s0,32(sp)
    800035f2:	64e2                	ld	s1,24(sp)
    800035f4:	6942                	ld	s2,16(sp)
    800035f6:	69a2                	ld	s3,8(sp)
    800035f8:	6145                	addi	sp,sp,48
    800035fa:	8082                	ret
    800035fc:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    800035fe:	0009a503          	lw	a0,0(s3)
    80003602:	ff0ff0ef          	jal	80002df2 <bread>
    80003606:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80003608:	05850493          	addi	s1,a0,88
    8000360c:	45850913          	addi	s2,a0,1112
    80003610:	a021                	j	80003618 <itrunc+0x6c>
    80003612:	0491                	addi	s1,s1,4
    80003614:	01248963          	beq	s1,s2,80003626 <itrunc+0x7a>
      if(a[j])
    80003618:	408c                	lw	a1,0(s1)
    8000361a:	dde5                	beqz	a1,80003612 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    8000361c:	0009a503          	lw	a0,0(s3)
    80003620:	9cbff0ef          	jal	80002fea <bfree>
    80003624:	b7fd                	j	80003612 <itrunc+0x66>
    brelse(bp);
    80003626:	8552                	mv	a0,s4
    80003628:	8d3ff0ef          	jal	80002efa <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    8000362c:	0809a583          	lw	a1,128(s3)
    80003630:	0009a503          	lw	a0,0(s3)
    80003634:	9b7ff0ef          	jal	80002fea <bfree>
    ip->addrs[NDIRECT] = 0;
    80003638:	0809a023          	sw	zero,128(s3)
    8000363c:	6a02                	ld	s4,0(sp)
    8000363e:	b75d                	j	800035e4 <itrunc+0x38>

0000000080003640 <iput>:
{
    80003640:	1101                	addi	sp,sp,-32
    80003642:	ec06                	sd	ra,24(sp)
    80003644:	e822                	sd	s0,16(sp)
    80003646:	e426                	sd	s1,8(sp)
    80003648:	1000                	addi	s0,sp,32
    8000364a:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    8000364c:	0001e517          	auipc	a0,0x1e
    80003650:	14c50513          	addi	a0,a0,332 # 80021798 <itable>
    80003654:	d7afd0ef          	jal	80000bce <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003658:	4498                	lw	a4,8(s1)
    8000365a:	4785                	li	a5,1
    8000365c:	02f70063          	beq	a4,a5,8000367c <iput+0x3c>
  ip->ref--;
    80003660:	449c                	lw	a5,8(s1)
    80003662:	37fd                	addiw	a5,a5,-1
    80003664:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003666:	0001e517          	auipc	a0,0x1e
    8000366a:	13250513          	addi	a0,a0,306 # 80021798 <itable>
    8000366e:	df8fd0ef          	jal	80000c66 <release>
}
    80003672:	60e2                	ld	ra,24(sp)
    80003674:	6442                	ld	s0,16(sp)
    80003676:	64a2                	ld	s1,8(sp)
    80003678:	6105                	addi	sp,sp,32
    8000367a:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    8000367c:	40bc                	lw	a5,64(s1)
    8000367e:	d3ed                	beqz	a5,80003660 <iput+0x20>
    80003680:	04a49783          	lh	a5,74(s1)
    80003684:	fff1                	bnez	a5,80003660 <iput+0x20>
    80003686:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    80003688:	01048913          	addi	s2,s1,16
    8000368c:	854a                	mv	a0,s2
    8000368e:	297000ef          	jal	80004124 <acquiresleep>
    release(&itable.lock);
    80003692:	0001e517          	auipc	a0,0x1e
    80003696:	10650513          	addi	a0,a0,262 # 80021798 <itable>
    8000369a:	dccfd0ef          	jal	80000c66 <release>
    itrunc(ip);
    8000369e:	8526                	mv	a0,s1
    800036a0:	f0dff0ef          	jal	800035ac <itrunc>
    ip->type = 0;
    800036a4:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    800036a8:	8526                	mv	a0,s1
    800036aa:	d61ff0ef          	jal	8000340a <iupdate>
    ip->valid = 0;
    800036ae:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800036b2:	854a                	mv	a0,s2
    800036b4:	2b7000ef          	jal	8000416a <releasesleep>
    acquire(&itable.lock);
    800036b8:	0001e517          	auipc	a0,0x1e
    800036bc:	0e050513          	addi	a0,a0,224 # 80021798 <itable>
    800036c0:	d0efd0ef          	jal	80000bce <acquire>
    800036c4:	6902                	ld	s2,0(sp)
    800036c6:	bf69                	j	80003660 <iput+0x20>

00000000800036c8 <iunlockput>:
{
    800036c8:	1101                	addi	sp,sp,-32
    800036ca:	ec06                	sd	ra,24(sp)
    800036cc:	e822                	sd	s0,16(sp)
    800036ce:	e426                	sd	s1,8(sp)
    800036d0:	1000                	addi	s0,sp,32
    800036d2:	84aa                	mv	s1,a0
  iunlock(ip);
    800036d4:	e99ff0ef          	jal	8000356c <iunlock>
  iput(ip);
    800036d8:	8526                	mv	a0,s1
    800036da:	f67ff0ef          	jal	80003640 <iput>
}
    800036de:	60e2                	ld	ra,24(sp)
    800036e0:	6442                	ld	s0,16(sp)
    800036e2:	64a2                	ld	s1,8(sp)
    800036e4:	6105                	addi	sp,sp,32
    800036e6:	8082                	ret

00000000800036e8 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800036e8:	0001e717          	auipc	a4,0x1e
    800036ec:	09c72703          	lw	a4,156(a4) # 80021784 <sb+0xc>
    800036f0:	4785                	li	a5,1
    800036f2:	0ae7ff63          	bgeu	a5,a4,800037b0 <ireclaim+0xc8>
{
    800036f6:	7139                	addi	sp,sp,-64
    800036f8:	fc06                	sd	ra,56(sp)
    800036fa:	f822                	sd	s0,48(sp)
    800036fc:	f426                	sd	s1,40(sp)
    800036fe:	f04a                	sd	s2,32(sp)
    80003700:	ec4e                	sd	s3,24(sp)
    80003702:	e852                	sd	s4,16(sp)
    80003704:	e456                	sd	s5,8(sp)
    80003706:	e05a                	sd	s6,0(sp)
    80003708:	0080                	addi	s0,sp,64
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000370a:	4485                	li	s1,1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000370c:	00050a1b          	sext.w	s4,a0
    80003710:	0001ea97          	auipc	s5,0x1e
    80003714:	068a8a93          	addi	s5,s5,104 # 80021778 <sb>
      printf("ireclaim: orphaned inode %d\n", inum);
    80003718:	00004b17          	auipc	s6,0x4
    8000371c:	da0b0b13          	addi	s6,s6,-608 # 800074b8 <etext+0x4b8>
    80003720:	a099                	j	80003766 <ireclaim+0x7e>
    80003722:	85ce                	mv	a1,s3
    80003724:	855a                	mv	a0,s6
    80003726:	dd5fc0ef          	jal	800004fa <printf>
      ip = iget(dev, inum);
    8000372a:	85ce                	mv	a1,s3
    8000372c:	8552                	mv	a0,s4
    8000372e:	b1dff0ef          	jal	8000324a <iget>
    80003732:	89aa                	mv	s3,a0
    brelse(bp);
    80003734:	854a                	mv	a0,s2
    80003736:	fc4ff0ef          	jal	80002efa <brelse>
    if (ip) {
    8000373a:	00098f63          	beqz	s3,80003758 <ireclaim+0x70>
      begin_op();
    8000373e:	76a000ef          	jal	80003ea8 <begin_op>
      ilock(ip);
    80003742:	854e                	mv	a0,s3
    80003744:	d7bff0ef          	jal	800034be <ilock>
      iunlock(ip);
    80003748:	854e                	mv	a0,s3
    8000374a:	e23ff0ef          	jal	8000356c <iunlock>
      iput(ip);
    8000374e:	854e                	mv	a0,s3
    80003750:	ef1ff0ef          	jal	80003640 <iput>
      end_op();
    80003754:	7be000ef          	jal	80003f12 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003758:	0485                	addi	s1,s1,1
    8000375a:	00caa703          	lw	a4,12(s5)
    8000375e:	0004879b          	sext.w	a5,s1
    80003762:	02e7fd63          	bgeu	a5,a4,8000379c <ireclaim+0xb4>
    80003766:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000376a:	0044d593          	srli	a1,s1,0x4
    8000376e:	018aa783          	lw	a5,24(s5)
    80003772:	9dbd                	addw	a1,a1,a5
    80003774:	8552                	mv	a0,s4
    80003776:	e7cff0ef          	jal	80002df2 <bread>
    8000377a:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    8000377c:	05850793          	addi	a5,a0,88
    80003780:	00f9f713          	andi	a4,s3,15
    80003784:	071a                	slli	a4,a4,0x6
    80003786:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) {  // is an orphaned inode
    80003788:	00079703          	lh	a4,0(a5)
    8000378c:	c701                	beqz	a4,80003794 <ireclaim+0xac>
    8000378e:	00679783          	lh	a5,6(a5)
    80003792:	dbc1                	beqz	a5,80003722 <ireclaim+0x3a>
    brelse(bp);
    80003794:	854a                	mv	a0,s2
    80003796:	f64ff0ef          	jal	80002efa <brelse>
    if (ip) {
    8000379a:	bf7d                	j	80003758 <ireclaim+0x70>
}
    8000379c:	70e2                	ld	ra,56(sp)
    8000379e:	7442                	ld	s0,48(sp)
    800037a0:	74a2                	ld	s1,40(sp)
    800037a2:	7902                	ld	s2,32(sp)
    800037a4:	69e2                	ld	s3,24(sp)
    800037a6:	6a42                	ld	s4,16(sp)
    800037a8:	6aa2                	ld	s5,8(sp)
    800037aa:	6b02                	ld	s6,0(sp)
    800037ac:	6121                	addi	sp,sp,64
    800037ae:	8082                	ret
    800037b0:	8082                	ret

00000000800037b2 <fsinit>:
fsinit(int dev) {
    800037b2:	7179                	addi	sp,sp,-48
    800037b4:	f406                	sd	ra,40(sp)
    800037b6:	f022                	sd	s0,32(sp)
    800037b8:	ec26                	sd	s1,24(sp)
    800037ba:	e84a                	sd	s2,16(sp)
    800037bc:	e44e                	sd	s3,8(sp)
    800037be:	1800                	addi	s0,sp,48
    800037c0:	84aa                	mv	s1,a0
  bp = bread(dev, 1);
    800037c2:	4585                	li	a1,1
    800037c4:	e2eff0ef          	jal	80002df2 <bread>
    800037c8:	892a                	mv	s2,a0
  memmove(sb, bp->data, sizeof(*sb));
    800037ca:	0001e997          	auipc	s3,0x1e
    800037ce:	fae98993          	addi	s3,s3,-82 # 80021778 <sb>
    800037d2:	02000613          	li	a2,32
    800037d6:	05850593          	addi	a1,a0,88
    800037da:	854e                	mv	a0,s3
    800037dc:	d22fd0ef          	jal	80000cfe <memmove>
  brelse(bp);
    800037e0:	854a                	mv	a0,s2
    800037e2:	f18ff0ef          	jal	80002efa <brelse>
  if(sb.magic != FSMAGIC)
    800037e6:	0009a703          	lw	a4,0(s3)
    800037ea:	102037b7          	lui	a5,0x10203
    800037ee:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    800037f2:	02f71363          	bne	a4,a5,80003818 <fsinit+0x66>
  initlog(dev, &sb);
    800037f6:	0001e597          	auipc	a1,0x1e
    800037fa:	f8258593          	addi	a1,a1,-126 # 80021778 <sb>
    800037fe:	8526                	mv	a0,s1
    80003800:	62a000ef          	jal	80003e2a <initlog>
  ireclaim(dev);
    80003804:	8526                	mv	a0,s1
    80003806:	ee3ff0ef          	jal	800036e8 <ireclaim>
}
    8000380a:	70a2                	ld	ra,40(sp)
    8000380c:	7402                	ld	s0,32(sp)
    8000380e:	64e2                	ld	s1,24(sp)
    80003810:	6942                	ld	s2,16(sp)
    80003812:	69a2                	ld	s3,8(sp)
    80003814:	6145                	addi	sp,sp,48
    80003816:	8082                	ret
    panic("invalid file system");
    80003818:	00004517          	auipc	a0,0x4
    8000381c:	cc050513          	addi	a0,a0,-832 # 800074d8 <etext+0x4d8>
    80003820:	fc1fc0ef          	jal	800007e0 <panic>

0000000080003824 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003824:	1141                	addi	sp,sp,-16
    80003826:	e422                	sd	s0,8(sp)
    80003828:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    8000382a:	411c                	lw	a5,0(a0)
    8000382c:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    8000382e:	415c                	lw	a5,4(a0)
    80003830:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003832:	04451783          	lh	a5,68(a0)
    80003836:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    8000383a:	04a51783          	lh	a5,74(a0)
    8000383e:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003842:	04c56783          	lwu	a5,76(a0)
    80003846:	e99c                	sd	a5,16(a1)
}
    80003848:	6422                	ld	s0,8(sp)
    8000384a:	0141                	addi	sp,sp,16
    8000384c:	8082                	ret

000000008000384e <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    8000384e:	457c                	lw	a5,76(a0)
    80003850:	0ed7eb63          	bltu	a5,a3,80003946 <readi+0xf8>
{
    80003854:	7159                	addi	sp,sp,-112
    80003856:	f486                	sd	ra,104(sp)
    80003858:	f0a2                	sd	s0,96(sp)
    8000385a:	eca6                	sd	s1,88(sp)
    8000385c:	e0d2                	sd	s4,64(sp)
    8000385e:	fc56                	sd	s5,56(sp)
    80003860:	f85a                	sd	s6,48(sp)
    80003862:	f45e                	sd	s7,40(sp)
    80003864:	1880                	addi	s0,sp,112
    80003866:	8b2a                	mv	s6,a0
    80003868:	8bae                	mv	s7,a1
    8000386a:	8a32                	mv	s4,a2
    8000386c:	84b6                	mv	s1,a3
    8000386e:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    80003870:	9f35                	addw	a4,a4,a3
    return 0;
    80003872:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80003874:	0cd76063          	bltu	a4,a3,80003934 <readi+0xe6>
    80003878:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    8000387a:	00e7f463          	bgeu	a5,a4,80003882 <readi+0x34>
    n = ip->size - off;
    8000387e:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003882:	080a8f63          	beqz	s5,80003920 <readi+0xd2>
    80003886:	e8ca                	sd	s2,80(sp)
    80003888:	f062                	sd	s8,32(sp)
    8000388a:	ec66                	sd	s9,24(sp)
    8000388c:	e86a                	sd	s10,16(sp)
    8000388e:	e46e                	sd	s11,8(sp)
    80003890:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003892:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003896:	5c7d                	li	s8,-1
    80003898:	a80d                	j	800038ca <readi+0x7c>
    8000389a:	020d1d93          	slli	s11,s10,0x20
    8000389e:	020ddd93          	srli	s11,s11,0x20
    800038a2:	05890613          	addi	a2,s2,88
    800038a6:	86ee                	mv	a3,s11
    800038a8:	963a                	add	a2,a2,a4
    800038aa:	85d2                	mv	a1,s4
    800038ac:	855e                	mv	a0,s7
    800038ae:	b3bfe0ef          	jal	800023e8 <either_copyout>
    800038b2:	05850763          	beq	a0,s8,80003900 <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    800038b6:	854a                	mv	a0,s2
    800038b8:	e42ff0ef          	jal	80002efa <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800038bc:	013d09bb          	addw	s3,s10,s3
    800038c0:	009d04bb          	addw	s1,s10,s1
    800038c4:	9a6e                	add	s4,s4,s11
    800038c6:	0559f763          	bgeu	s3,s5,80003914 <readi+0xc6>
    uint addr = bmap(ip, off/BSIZE);
    800038ca:	00a4d59b          	srliw	a1,s1,0xa
    800038ce:	855a                	mv	a0,s6
    800038d0:	8a7ff0ef          	jal	80003176 <bmap>
    800038d4:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    800038d8:	c5b1                	beqz	a1,80003924 <readi+0xd6>
    bp = bread(ip->dev, addr);
    800038da:	000b2503          	lw	a0,0(s6)
    800038de:	d14ff0ef          	jal	80002df2 <bread>
    800038e2:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800038e4:	3ff4f713          	andi	a4,s1,1023
    800038e8:	40ec87bb          	subw	a5,s9,a4
    800038ec:	413a86bb          	subw	a3,s5,s3
    800038f0:	8d3e                	mv	s10,a5
    800038f2:	2781                	sext.w	a5,a5
    800038f4:	0006861b          	sext.w	a2,a3
    800038f8:	faf671e3          	bgeu	a2,a5,8000389a <readi+0x4c>
    800038fc:	8d36                	mv	s10,a3
    800038fe:	bf71                	j	8000389a <readi+0x4c>
      brelse(bp);
    80003900:	854a                	mv	a0,s2
    80003902:	df8ff0ef          	jal	80002efa <brelse>
      tot = -1;
    80003906:	59fd                	li	s3,-1
      break;
    80003908:	6946                	ld	s2,80(sp)
    8000390a:	7c02                	ld	s8,32(sp)
    8000390c:	6ce2                	ld	s9,24(sp)
    8000390e:	6d42                	ld	s10,16(sp)
    80003910:	6da2                	ld	s11,8(sp)
    80003912:	a831                	j	8000392e <readi+0xe0>
    80003914:	6946                	ld	s2,80(sp)
    80003916:	7c02                	ld	s8,32(sp)
    80003918:	6ce2                	ld	s9,24(sp)
    8000391a:	6d42                	ld	s10,16(sp)
    8000391c:	6da2                	ld	s11,8(sp)
    8000391e:	a801                	j	8000392e <readi+0xe0>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003920:	89d6                	mv	s3,s5
    80003922:	a031                	j	8000392e <readi+0xe0>
    80003924:	6946                	ld	s2,80(sp)
    80003926:	7c02                	ld	s8,32(sp)
    80003928:	6ce2                	ld	s9,24(sp)
    8000392a:	6d42                	ld	s10,16(sp)
    8000392c:	6da2                	ld	s11,8(sp)
  }
  return tot;
    8000392e:	0009851b          	sext.w	a0,s3
    80003932:	69a6                	ld	s3,72(sp)
}
    80003934:	70a6                	ld	ra,104(sp)
    80003936:	7406                	ld	s0,96(sp)
    80003938:	64e6                	ld	s1,88(sp)
    8000393a:	6a06                	ld	s4,64(sp)
    8000393c:	7ae2                	ld	s5,56(sp)
    8000393e:	7b42                	ld	s6,48(sp)
    80003940:	7ba2                	ld	s7,40(sp)
    80003942:	6165                	addi	sp,sp,112
    80003944:	8082                	ret
    return 0;
    80003946:	4501                	li	a0,0
}
    80003948:	8082                	ret

000000008000394a <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    8000394a:	457c                	lw	a5,76(a0)
    8000394c:	10d7e063          	bltu	a5,a3,80003a4c <writei+0x102>
{
    80003950:	7159                	addi	sp,sp,-112
    80003952:	f486                	sd	ra,104(sp)
    80003954:	f0a2                	sd	s0,96(sp)
    80003956:	e8ca                	sd	s2,80(sp)
    80003958:	e0d2                	sd	s4,64(sp)
    8000395a:	fc56                	sd	s5,56(sp)
    8000395c:	f85a                	sd	s6,48(sp)
    8000395e:	f45e                	sd	s7,40(sp)
    80003960:	1880                	addi	s0,sp,112
    80003962:	8aaa                	mv	s5,a0
    80003964:	8bae                	mv	s7,a1
    80003966:	8a32                	mv	s4,a2
    80003968:	8936                	mv	s2,a3
    8000396a:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    8000396c:	00e687bb          	addw	a5,a3,a4
    80003970:	0ed7e063          	bltu	a5,a3,80003a50 <writei+0x106>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80003974:	00043737          	lui	a4,0x43
    80003978:	0cf76e63          	bltu	a4,a5,80003a54 <writei+0x10a>
    8000397c:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    8000397e:	0a0b0f63          	beqz	s6,80003a3c <writei+0xf2>
    80003982:	eca6                	sd	s1,88(sp)
    80003984:	f062                	sd	s8,32(sp)
    80003986:	ec66                	sd	s9,24(sp)
    80003988:	e86a                	sd	s10,16(sp)
    8000398a:	e46e                	sd	s11,8(sp)
    8000398c:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    8000398e:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003992:	5c7d                	li	s8,-1
    80003994:	a825                	j	800039cc <writei+0x82>
    80003996:	020d1d93          	slli	s11,s10,0x20
    8000399a:	020ddd93          	srli	s11,s11,0x20
    8000399e:	05848513          	addi	a0,s1,88
    800039a2:	86ee                	mv	a3,s11
    800039a4:	8652                	mv	a2,s4
    800039a6:	85de                	mv	a1,s7
    800039a8:	953a                	add	a0,a0,a4
    800039aa:	a89fe0ef          	jal	80002432 <either_copyin>
    800039ae:	05850a63          	beq	a0,s8,80003a02 <writei+0xb8>
      brelse(bp);
      break;
    }
    log_write(bp);
    800039b2:	8526                	mv	a0,s1
    800039b4:	678000ef          	jal	8000402c <log_write>
    brelse(bp);
    800039b8:	8526                	mv	a0,s1
    800039ba:	d40ff0ef          	jal	80002efa <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800039be:	013d09bb          	addw	s3,s10,s3
    800039c2:	012d093b          	addw	s2,s10,s2
    800039c6:	9a6e                	add	s4,s4,s11
    800039c8:	0569f063          	bgeu	s3,s6,80003a08 <writei+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    800039cc:	00a9559b          	srliw	a1,s2,0xa
    800039d0:	8556                	mv	a0,s5
    800039d2:	fa4ff0ef          	jal	80003176 <bmap>
    800039d6:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    800039da:	c59d                	beqz	a1,80003a08 <writei+0xbe>
    bp = bread(ip->dev, addr);
    800039dc:	000aa503          	lw	a0,0(s5)
    800039e0:	c12ff0ef          	jal	80002df2 <bread>
    800039e4:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800039e6:	3ff97713          	andi	a4,s2,1023
    800039ea:	40ec87bb          	subw	a5,s9,a4
    800039ee:	413b06bb          	subw	a3,s6,s3
    800039f2:	8d3e                	mv	s10,a5
    800039f4:	2781                	sext.w	a5,a5
    800039f6:	0006861b          	sext.w	a2,a3
    800039fa:	f8f67ee3          	bgeu	a2,a5,80003996 <writei+0x4c>
    800039fe:	8d36                	mv	s10,a3
    80003a00:	bf59                	j	80003996 <writei+0x4c>
      brelse(bp);
    80003a02:	8526                	mv	a0,s1
    80003a04:	cf6ff0ef          	jal	80002efa <brelse>
  }

  if(off > ip->size)
    80003a08:	04caa783          	lw	a5,76(s5)
    80003a0c:	0327fa63          	bgeu	a5,s2,80003a40 <writei+0xf6>
    ip->size = off;
    80003a10:	052aa623          	sw	s2,76(s5)
    80003a14:	64e6                	ld	s1,88(sp)
    80003a16:	7c02                	ld	s8,32(sp)
    80003a18:	6ce2                	ld	s9,24(sp)
    80003a1a:	6d42                	ld	s10,16(sp)
    80003a1c:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003a1e:	8556                	mv	a0,s5
    80003a20:	9ebff0ef          	jal	8000340a <iupdate>

  return tot;
    80003a24:	0009851b          	sext.w	a0,s3
    80003a28:	69a6                	ld	s3,72(sp)
}
    80003a2a:	70a6                	ld	ra,104(sp)
    80003a2c:	7406                	ld	s0,96(sp)
    80003a2e:	6946                	ld	s2,80(sp)
    80003a30:	6a06                	ld	s4,64(sp)
    80003a32:	7ae2                	ld	s5,56(sp)
    80003a34:	7b42                	ld	s6,48(sp)
    80003a36:	7ba2                	ld	s7,40(sp)
    80003a38:	6165                	addi	sp,sp,112
    80003a3a:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003a3c:	89da                	mv	s3,s6
    80003a3e:	b7c5                	j	80003a1e <writei+0xd4>
    80003a40:	64e6                	ld	s1,88(sp)
    80003a42:	7c02                	ld	s8,32(sp)
    80003a44:	6ce2                	ld	s9,24(sp)
    80003a46:	6d42                	ld	s10,16(sp)
    80003a48:	6da2                	ld	s11,8(sp)
    80003a4a:	bfd1                	j	80003a1e <writei+0xd4>
    return -1;
    80003a4c:	557d                	li	a0,-1
}
    80003a4e:	8082                	ret
    return -1;
    80003a50:	557d                	li	a0,-1
    80003a52:	bfe1                	j	80003a2a <writei+0xe0>
    return -1;
    80003a54:	557d                	li	a0,-1
    80003a56:	bfd1                	j	80003a2a <writei+0xe0>

0000000080003a58 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003a58:	1141                	addi	sp,sp,-16
    80003a5a:	e406                	sd	ra,8(sp)
    80003a5c:	e022                	sd	s0,0(sp)
    80003a5e:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003a60:	4639                	li	a2,14
    80003a62:	b0cfd0ef          	jal	80000d6e <strncmp>
}
    80003a66:	60a2                	ld	ra,8(sp)
    80003a68:	6402                	ld	s0,0(sp)
    80003a6a:	0141                	addi	sp,sp,16
    80003a6c:	8082                	ret

0000000080003a6e <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003a6e:	7139                	addi	sp,sp,-64
    80003a70:	fc06                	sd	ra,56(sp)
    80003a72:	f822                	sd	s0,48(sp)
    80003a74:	f426                	sd	s1,40(sp)
    80003a76:	f04a                	sd	s2,32(sp)
    80003a78:	ec4e                	sd	s3,24(sp)
    80003a7a:	e852                	sd	s4,16(sp)
    80003a7c:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80003a7e:	04451703          	lh	a4,68(a0)
    80003a82:	4785                	li	a5,1
    80003a84:	00f71a63          	bne	a4,a5,80003a98 <dirlookup+0x2a>
    80003a88:	892a                	mv	s2,a0
    80003a8a:	89ae                	mv	s3,a1
    80003a8c:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80003a8e:	457c                	lw	a5,76(a0)
    80003a90:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003a92:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003a94:	e39d                	bnez	a5,80003aba <dirlookup+0x4c>
    80003a96:	a095                	j	80003afa <dirlookup+0x8c>
    panic("dirlookup not DIR");
    80003a98:	00004517          	auipc	a0,0x4
    80003a9c:	a5850513          	addi	a0,a0,-1448 # 800074f0 <etext+0x4f0>
    80003aa0:	d41fc0ef          	jal	800007e0 <panic>
      panic("dirlookup read");
    80003aa4:	00004517          	auipc	a0,0x4
    80003aa8:	a6450513          	addi	a0,a0,-1436 # 80007508 <etext+0x508>
    80003aac:	d35fc0ef          	jal	800007e0 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003ab0:	24c1                	addiw	s1,s1,16
    80003ab2:	04c92783          	lw	a5,76(s2)
    80003ab6:	04f4f163          	bgeu	s1,a5,80003af8 <dirlookup+0x8a>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003aba:	4741                	li	a4,16
    80003abc:	86a6                	mv	a3,s1
    80003abe:	fc040613          	addi	a2,s0,-64
    80003ac2:	4581                	li	a1,0
    80003ac4:	854a                	mv	a0,s2
    80003ac6:	d89ff0ef          	jal	8000384e <readi>
    80003aca:	47c1                	li	a5,16
    80003acc:	fcf51ce3          	bne	a0,a5,80003aa4 <dirlookup+0x36>
    if(de.inum == 0)
    80003ad0:	fc045783          	lhu	a5,-64(s0)
    80003ad4:	dff1                	beqz	a5,80003ab0 <dirlookup+0x42>
    if(namecmp(name, de.name) == 0){
    80003ad6:	fc240593          	addi	a1,s0,-62
    80003ada:	854e                	mv	a0,s3
    80003adc:	f7dff0ef          	jal	80003a58 <namecmp>
    80003ae0:	f961                	bnez	a0,80003ab0 <dirlookup+0x42>
      if(poff)
    80003ae2:	000a0463          	beqz	s4,80003aea <dirlookup+0x7c>
        *poff = off;
    80003ae6:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    80003aea:	fc045583          	lhu	a1,-64(s0)
    80003aee:	00092503          	lw	a0,0(s2)
    80003af2:	f58ff0ef          	jal	8000324a <iget>
    80003af6:	a011                	j	80003afa <dirlookup+0x8c>
  return 0;
    80003af8:	4501                	li	a0,0
}
    80003afa:	70e2                	ld	ra,56(sp)
    80003afc:	7442                	ld	s0,48(sp)
    80003afe:	74a2                	ld	s1,40(sp)
    80003b00:	7902                	ld	s2,32(sp)
    80003b02:	69e2                	ld	s3,24(sp)
    80003b04:	6a42                	ld	s4,16(sp)
    80003b06:	6121                	addi	sp,sp,64
    80003b08:	8082                	ret

0000000080003b0a <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80003b0a:	711d                	addi	sp,sp,-96
    80003b0c:	ec86                	sd	ra,88(sp)
    80003b0e:	e8a2                	sd	s0,80(sp)
    80003b10:	e4a6                	sd	s1,72(sp)
    80003b12:	e0ca                	sd	s2,64(sp)
    80003b14:	fc4e                	sd	s3,56(sp)
    80003b16:	f852                	sd	s4,48(sp)
    80003b18:	f456                	sd	s5,40(sp)
    80003b1a:	f05a                	sd	s6,32(sp)
    80003b1c:	ec5e                	sd	s7,24(sp)
    80003b1e:	e862                	sd	s8,16(sp)
    80003b20:	e466                	sd	s9,8(sp)
    80003b22:	1080                	addi	s0,sp,96
    80003b24:	84aa                	mv	s1,a0
    80003b26:	8b2e                	mv	s6,a1
    80003b28:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003b2a:	00054703          	lbu	a4,0(a0)
    80003b2e:	02f00793          	li	a5,47
    80003b32:	00f70e63          	beq	a4,a5,80003b4e <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003b36:	d9dfd0ef          	jal	800018d2 <myproc>
    80003b3a:	15053503          	ld	a0,336(a0)
    80003b3e:	94bff0ef          	jal	80003488 <idup>
    80003b42:	8a2a                	mv	s4,a0
  while(*path == '/')
    80003b44:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    80003b48:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003b4a:	4b85                	li	s7,1
    80003b4c:	a871                	j	80003be8 <namex+0xde>
    ip = iget(ROOTDEV, ROOTINO);
    80003b4e:	4585                	li	a1,1
    80003b50:	4505                	li	a0,1
    80003b52:	ef8ff0ef          	jal	8000324a <iget>
    80003b56:	8a2a                	mv	s4,a0
    80003b58:	b7f5                	j	80003b44 <namex+0x3a>
      iunlockput(ip);
    80003b5a:	8552                	mv	a0,s4
    80003b5c:	b6dff0ef          	jal	800036c8 <iunlockput>
      return 0;
    80003b60:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003b62:	8552                	mv	a0,s4
    80003b64:	60e6                	ld	ra,88(sp)
    80003b66:	6446                	ld	s0,80(sp)
    80003b68:	64a6                	ld	s1,72(sp)
    80003b6a:	6906                	ld	s2,64(sp)
    80003b6c:	79e2                	ld	s3,56(sp)
    80003b6e:	7a42                	ld	s4,48(sp)
    80003b70:	7aa2                	ld	s5,40(sp)
    80003b72:	7b02                	ld	s6,32(sp)
    80003b74:	6be2                	ld	s7,24(sp)
    80003b76:	6c42                	ld	s8,16(sp)
    80003b78:	6ca2                	ld	s9,8(sp)
    80003b7a:	6125                	addi	sp,sp,96
    80003b7c:	8082                	ret
      iunlock(ip);
    80003b7e:	8552                	mv	a0,s4
    80003b80:	9edff0ef          	jal	8000356c <iunlock>
      return ip;
    80003b84:	bff9                	j	80003b62 <namex+0x58>
      iunlockput(ip);
    80003b86:	8552                	mv	a0,s4
    80003b88:	b41ff0ef          	jal	800036c8 <iunlockput>
      return 0;
    80003b8c:	8a4e                	mv	s4,s3
    80003b8e:	bfd1                	j	80003b62 <namex+0x58>
  len = path - s;
    80003b90:	40998633          	sub	a2,s3,s1
    80003b94:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    80003b98:	099c5063          	bge	s8,s9,80003c18 <namex+0x10e>
    memmove(name, s, DIRSIZ);
    80003b9c:	4639                	li	a2,14
    80003b9e:	85a6                	mv	a1,s1
    80003ba0:	8556                	mv	a0,s5
    80003ba2:	95cfd0ef          	jal	80000cfe <memmove>
    80003ba6:	84ce                	mv	s1,s3
  while(*path == '/')
    80003ba8:	0004c783          	lbu	a5,0(s1)
    80003bac:	01279763          	bne	a5,s2,80003bba <namex+0xb0>
    path++;
    80003bb0:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003bb2:	0004c783          	lbu	a5,0(s1)
    80003bb6:	ff278de3          	beq	a5,s2,80003bb0 <namex+0xa6>
    ilock(ip);
    80003bba:	8552                	mv	a0,s4
    80003bbc:	903ff0ef          	jal	800034be <ilock>
    if(ip->type != T_DIR){
    80003bc0:	044a1783          	lh	a5,68(s4)
    80003bc4:	f9779be3          	bne	a5,s7,80003b5a <namex+0x50>
    if(nameiparent && *path == '\0'){
    80003bc8:	000b0563          	beqz	s6,80003bd2 <namex+0xc8>
    80003bcc:	0004c783          	lbu	a5,0(s1)
    80003bd0:	d7dd                	beqz	a5,80003b7e <namex+0x74>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003bd2:	4601                	li	a2,0
    80003bd4:	85d6                	mv	a1,s5
    80003bd6:	8552                	mv	a0,s4
    80003bd8:	e97ff0ef          	jal	80003a6e <dirlookup>
    80003bdc:	89aa                	mv	s3,a0
    80003bde:	d545                	beqz	a0,80003b86 <namex+0x7c>
    iunlockput(ip);
    80003be0:	8552                	mv	a0,s4
    80003be2:	ae7ff0ef          	jal	800036c8 <iunlockput>
    ip = next;
    80003be6:	8a4e                	mv	s4,s3
  while(*path == '/')
    80003be8:	0004c783          	lbu	a5,0(s1)
    80003bec:	01279763          	bne	a5,s2,80003bfa <namex+0xf0>
    path++;
    80003bf0:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003bf2:	0004c783          	lbu	a5,0(s1)
    80003bf6:	ff278de3          	beq	a5,s2,80003bf0 <namex+0xe6>
  if(*path == 0)
    80003bfa:	cb8d                	beqz	a5,80003c2c <namex+0x122>
  while(*path != '/' && *path != 0)
    80003bfc:	0004c783          	lbu	a5,0(s1)
    80003c00:	89a6                	mv	s3,s1
  len = path - s;
    80003c02:	4c81                	li	s9,0
    80003c04:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    80003c06:	01278963          	beq	a5,s2,80003c18 <namex+0x10e>
    80003c0a:	d3d9                	beqz	a5,80003b90 <namex+0x86>
    path++;
    80003c0c:	0985                	addi	s3,s3,1
  while(*path != '/' && *path != 0)
    80003c0e:	0009c783          	lbu	a5,0(s3)
    80003c12:	ff279ce3          	bne	a5,s2,80003c0a <namex+0x100>
    80003c16:	bfad                	j	80003b90 <namex+0x86>
    memmove(name, s, len);
    80003c18:	2601                	sext.w	a2,a2
    80003c1a:	85a6                	mv	a1,s1
    80003c1c:	8556                	mv	a0,s5
    80003c1e:	8e0fd0ef          	jal	80000cfe <memmove>
    name[len] = 0;
    80003c22:	9cd6                	add	s9,s9,s5
    80003c24:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80003c28:	84ce                	mv	s1,s3
    80003c2a:	bfbd                	j	80003ba8 <namex+0x9e>
  if(nameiparent){
    80003c2c:	f20b0be3          	beqz	s6,80003b62 <namex+0x58>
    iput(ip);
    80003c30:	8552                	mv	a0,s4
    80003c32:	a0fff0ef          	jal	80003640 <iput>
    return 0;
    80003c36:	4a01                	li	s4,0
    80003c38:	b72d                	j	80003b62 <namex+0x58>

0000000080003c3a <dirlink>:
{
    80003c3a:	7139                	addi	sp,sp,-64
    80003c3c:	fc06                	sd	ra,56(sp)
    80003c3e:	f822                	sd	s0,48(sp)
    80003c40:	f04a                	sd	s2,32(sp)
    80003c42:	ec4e                	sd	s3,24(sp)
    80003c44:	e852                	sd	s4,16(sp)
    80003c46:	0080                	addi	s0,sp,64
    80003c48:	892a                	mv	s2,a0
    80003c4a:	8a2e                	mv	s4,a1
    80003c4c:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003c4e:	4601                	li	a2,0
    80003c50:	e1fff0ef          	jal	80003a6e <dirlookup>
    80003c54:	e535                	bnez	a0,80003cc0 <dirlink+0x86>
    80003c56:	f426                	sd	s1,40(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003c58:	04c92483          	lw	s1,76(s2)
    80003c5c:	c48d                	beqz	s1,80003c86 <dirlink+0x4c>
    80003c5e:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003c60:	4741                	li	a4,16
    80003c62:	86a6                	mv	a3,s1
    80003c64:	fc040613          	addi	a2,s0,-64
    80003c68:	4581                	li	a1,0
    80003c6a:	854a                	mv	a0,s2
    80003c6c:	be3ff0ef          	jal	8000384e <readi>
    80003c70:	47c1                	li	a5,16
    80003c72:	04f51b63          	bne	a0,a5,80003cc8 <dirlink+0x8e>
    if(de.inum == 0)
    80003c76:	fc045783          	lhu	a5,-64(s0)
    80003c7a:	c791                	beqz	a5,80003c86 <dirlink+0x4c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003c7c:	24c1                	addiw	s1,s1,16
    80003c7e:	04c92783          	lw	a5,76(s2)
    80003c82:	fcf4efe3          	bltu	s1,a5,80003c60 <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    80003c86:	4639                	li	a2,14
    80003c88:	85d2                	mv	a1,s4
    80003c8a:	fc240513          	addi	a0,s0,-62
    80003c8e:	916fd0ef          	jal	80000da4 <strncpy>
  de.inum = inum;
    80003c92:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003c96:	4741                	li	a4,16
    80003c98:	86a6                	mv	a3,s1
    80003c9a:	fc040613          	addi	a2,s0,-64
    80003c9e:	4581                	li	a1,0
    80003ca0:	854a                	mv	a0,s2
    80003ca2:	ca9ff0ef          	jal	8000394a <writei>
    80003ca6:	1541                	addi	a0,a0,-16
    80003ca8:	00a03533          	snez	a0,a0
    80003cac:	40a00533          	neg	a0,a0
    80003cb0:	74a2                	ld	s1,40(sp)
}
    80003cb2:	70e2                	ld	ra,56(sp)
    80003cb4:	7442                	ld	s0,48(sp)
    80003cb6:	7902                	ld	s2,32(sp)
    80003cb8:	69e2                	ld	s3,24(sp)
    80003cba:	6a42                	ld	s4,16(sp)
    80003cbc:	6121                	addi	sp,sp,64
    80003cbe:	8082                	ret
    iput(ip);
    80003cc0:	981ff0ef          	jal	80003640 <iput>
    return -1;
    80003cc4:	557d                	li	a0,-1
    80003cc6:	b7f5                	j	80003cb2 <dirlink+0x78>
      panic("dirlink read");
    80003cc8:	00004517          	auipc	a0,0x4
    80003ccc:	85050513          	addi	a0,a0,-1968 # 80007518 <etext+0x518>
    80003cd0:	b11fc0ef          	jal	800007e0 <panic>

0000000080003cd4 <namei>:

struct inode*
namei(char *path)
{
    80003cd4:	1101                	addi	sp,sp,-32
    80003cd6:	ec06                	sd	ra,24(sp)
    80003cd8:	e822                	sd	s0,16(sp)
    80003cda:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003cdc:	fe040613          	addi	a2,s0,-32
    80003ce0:	4581                	li	a1,0
    80003ce2:	e29ff0ef          	jal	80003b0a <namex>
}
    80003ce6:	60e2                	ld	ra,24(sp)
    80003ce8:	6442                	ld	s0,16(sp)
    80003cea:	6105                	addi	sp,sp,32
    80003cec:	8082                	ret

0000000080003cee <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003cee:	1141                	addi	sp,sp,-16
    80003cf0:	e406                	sd	ra,8(sp)
    80003cf2:	e022                	sd	s0,0(sp)
    80003cf4:	0800                	addi	s0,sp,16
    80003cf6:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003cf8:	4585                	li	a1,1
    80003cfa:	e11ff0ef          	jal	80003b0a <namex>
}
    80003cfe:	60a2                	ld	ra,8(sp)
    80003d00:	6402                	ld	s0,0(sp)
    80003d02:	0141                	addi	sp,sp,16
    80003d04:	8082                	ret

0000000080003d06 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003d06:	1101                	addi	sp,sp,-32
    80003d08:	ec06                	sd	ra,24(sp)
    80003d0a:	e822                	sd	s0,16(sp)
    80003d0c:	e426                	sd	s1,8(sp)
    80003d0e:	e04a                	sd	s2,0(sp)
    80003d10:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003d12:	0001f917          	auipc	s2,0x1f
    80003d16:	52e90913          	addi	s2,s2,1326 # 80023240 <log>
    80003d1a:	01892583          	lw	a1,24(s2)
    80003d1e:	02492503          	lw	a0,36(s2)
    80003d22:	8d0ff0ef          	jal	80002df2 <bread>
    80003d26:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003d28:	02892603          	lw	a2,40(s2)
    80003d2c:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003d2e:	00c05f63          	blez	a2,80003d4c <write_head+0x46>
    80003d32:	0001f717          	auipc	a4,0x1f
    80003d36:	53a70713          	addi	a4,a4,1338 # 8002326c <log+0x2c>
    80003d3a:	87aa                	mv	a5,a0
    80003d3c:	060a                	slli	a2,a2,0x2
    80003d3e:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003d40:	4314                	lw	a3,0(a4)
    80003d42:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003d44:	0711                	addi	a4,a4,4
    80003d46:	0791                	addi	a5,a5,4
    80003d48:	fec79ce3          	bne	a5,a2,80003d40 <write_head+0x3a>
  }
  bwrite(buf);
    80003d4c:	8526                	mv	a0,s1
    80003d4e:	97aff0ef          	jal	80002ec8 <bwrite>
  brelse(buf);
    80003d52:	8526                	mv	a0,s1
    80003d54:	9a6ff0ef          	jal	80002efa <brelse>
}
    80003d58:	60e2                	ld	ra,24(sp)
    80003d5a:	6442                	ld	s0,16(sp)
    80003d5c:	64a2                	ld	s1,8(sp)
    80003d5e:	6902                	ld	s2,0(sp)
    80003d60:	6105                	addi	sp,sp,32
    80003d62:	8082                	ret

0000000080003d64 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003d64:	0001f797          	auipc	a5,0x1f
    80003d68:	5047a783          	lw	a5,1284(a5) # 80023268 <log+0x28>
    80003d6c:	0af05e63          	blez	a5,80003e28 <install_trans+0xc4>
{
    80003d70:	715d                	addi	sp,sp,-80
    80003d72:	e486                	sd	ra,72(sp)
    80003d74:	e0a2                	sd	s0,64(sp)
    80003d76:	fc26                	sd	s1,56(sp)
    80003d78:	f84a                	sd	s2,48(sp)
    80003d7a:	f44e                	sd	s3,40(sp)
    80003d7c:	f052                	sd	s4,32(sp)
    80003d7e:	ec56                	sd	s5,24(sp)
    80003d80:	e85a                	sd	s6,16(sp)
    80003d82:	e45e                	sd	s7,8(sp)
    80003d84:	0880                	addi	s0,sp,80
    80003d86:	8b2a                	mv	s6,a0
    80003d88:	0001fa97          	auipc	s5,0x1f
    80003d8c:	4e4a8a93          	addi	s5,s5,1252 # 8002326c <log+0x2c>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003d90:	4981                	li	s3,0
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003d92:	00003b97          	auipc	s7,0x3
    80003d96:	796b8b93          	addi	s7,s7,1942 # 80007528 <etext+0x528>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003d9a:	0001fa17          	auipc	s4,0x1f
    80003d9e:	4a6a0a13          	addi	s4,s4,1190 # 80023240 <log>
    80003da2:	a025                	j	80003dca <install_trans+0x66>
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003da4:	000aa603          	lw	a2,0(s5)
    80003da8:	85ce                	mv	a1,s3
    80003daa:	855e                	mv	a0,s7
    80003dac:	f4efc0ef          	jal	800004fa <printf>
    80003db0:	a839                	j	80003dce <install_trans+0x6a>
    brelse(lbuf);
    80003db2:	854a                	mv	a0,s2
    80003db4:	946ff0ef          	jal	80002efa <brelse>
    brelse(dbuf);
    80003db8:	8526                	mv	a0,s1
    80003dba:	940ff0ef          	jal	80002efa <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003dbe:	2985                	addiw	s3,s3,1
    80003dc0:	0a91                	addi	s5,s5,4
    80003dc2:	028a2783          	lw	a5,40(s4)
    80003dc6:	04f9d663          	bge	s3,a5,80003e12 <install_trans+0xae>
    if(recovering) {
    80003dca:	fc0b1de3          	bnez	s6,80003da4 <install_trans+0x40>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003dce:	018a2583          	lw	a1,24(s4)
    80003dd2:	013585bb          	addw	a1,a1,s3
    80003dd6:	2585                	addiw	a1,a1,1
    80003dd8:	024a2503          	lw	a0,36(s4)
    80003ddc:	816ff0ef          	jal	80002df2 <bread>
    80003de0:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80003de2:	000aa583          	lw	a1,0(s5)
    80003de6:	024a2503          	lw	a0,36(s4)
    80003dea:	808ff0ef          	jal	80002df2 <bread>
    80003dee:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003df0:	40000613          	li	a2,1024
    80003df4:	05890593          	addi	a1,s2,88
    80003df8:	05850513          	addi	a0,a0,88
    80003dfc:	f03fc0ef          	jal	80000cfe <memmove>
    bwrite(dbuf);  // write dst to disk
    80003e00:	8526                	mv	a0,s1
    80003e02:	8c6ff0ef          	jal	80002ec8 <bwrite>
    if(recovering == 0)
    80003e06:	fa0b16e3          	bnez	s6,80003db2 <install_trans+0x4e>
      bunpin(dbuf);
    80003e0a:	8526                	mv	a0,s1
    80003e0c:	9aaff0ef          	jal	80002fb6 <bunpin>
    80003e10:	b74d                	j	80003db2 <install_trans+0x4e>
}
    80003e12:	60a6                	ld	ra,72(sp)
    80003e14:	6406                	ld	s0,64(sp)
    80003e16:	74e2                	ld	s1,56(sp)
    80003e18:	7942                	ld	s2,48(sp)
    80003e1a:	79a2                	ld	s3,40(sp)
    80003e1c:	7a02                	ld	s4,32(sp)
    80003e1e:	6ae2                	ld	s5,24(sp)
    80003e20:	6b42                	ld	s6,16(sp)
    80003e22:	6ba2                	ld	s7,8(sp)
    80003e24:	6161                	addi	sp,sp,80
    80003e26:	8082                	ret
    80003e28:	8082                	ret

0000000080003e2a <initlog>:
{
    80003e2a:	7179                	addi	sp,sp,-48
    80003e2c:	f406                	sd	ra,40(sp)
    80003e2e:	f022                	sd	s0,32(sp)
    80003e30:	ec26                	sd	s1,24(sp)
    80003e32:	e84a                	sd	s2,16(sp)
    80003e34:	e44e                	sd	s3,8(sp)
    80003e36:	1800                	addi	s0,sp,48
    80003e38:	892a                	mv	s2,a0
    80003e3a:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003e3c:	0001f497          	auipc	s1,0x1f
    80003e40:	40448493          	addi	s1,s1,1028 # 80023240 <log>
    80003e44:	00003597          	auipc	a1,0x3
    80003e48:	70458593          	addi	a1,a1,1796 # 80007548 <etext+0x548>
    80003e4c:	8526                	mv	a0,s1
    80003e4e:	d01fc0ef          	jal	80000b4e <initlock>
  log.start = sb->logstart;
    80003e52:	0149a583          	lw	a1,20(s3)
    80003e56:	cc8c                	sw	a1,24(s1)
  log.dev = dev;
    80003e58:	0324a223          	sw	s2,36(s1)
  struct buf *buf = bread(log.dev, log.start);
    80003e5c:	854a                	mv	a0,s2
    80003e5e:	f95fe0ef          	jal	80002df2 <bread>
  log.lh.n = lh->n;
    80003e62:	4d30                	lw	a2,88(a0)
    80003e64:	d490                	sw	a2,40(s1)
  for (i = 0; i < log.lh.n; i++) {
    80003e66:	00c05f63          	blez	a2,80003e84 <initlog+0x5a>
    80003e6a:	87aa                	mv	a5,a0
    80003e6c:	0001f717          	auipc	a4,0x1f
    80003e70:	40070713          	addi	a4,a4,1024 # 8002326c <log+0x2c>
    80003e74:	060a                	slli	a2,a2,0x2
    80003e76:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003e78:	4ff4                	lw	a3,92(a5)
    80003e7a:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003e7c:	0791                	addi	a5,a5,4
    80003e7e:	0711                	addi	a4,a4,4
    80003e80:	fec79ce3          	bne	a5,a2,80003e78 <initlog+0x4e>
  brelse(buf);
    80003e84:	876ff0ef          	jal	80002efa <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003e88:	4505                	li	a0,1
    80003e8a:	edbff0ef          	jal	80003d64 <install_trans>
  log.lh.n = 0;
    80003e8e:	0001f797          	auipc	a5,0x1f
    80003e92:	3c07ad23          	sw	zero,986(a5) # 80023268 <log+0x28>
  write_head(); // clear the log
    80003e96:	e71ff0ef          	jal	80003d06 <write_head>
}
    80003e9a:	70a2                	ld	ra,40(sp)
    80003e9c:	7402                	ld	s0,32(sp)
    80003e9e:	64e2                	ld	s1,24(sp)
    80003ea0:	6942                	ld	s2,16(sp)
    80003ea2:	69a2                	ld	s3,8(sp)
    80003ea4:	6145                	addi	sp,sp,48
    80003ea6:	8082                	ret

0000000080003ea8 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003ea8:	1101                	addi	sp,sp,-32
    80003eaa:	ec06                	sd	ra,24(sp)
    80003eac:	e822                	sd	s0,16(sp)
    80003eae:	e426                	sd	s1,8(sp)
    80003eb0:	e04a                	sd	s2,0(sp)
    80003eb2:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003eb4:	0001f517          	auipc	a0,0x1f
    80003eb8:	38c50513          	addi	a0,a0,908 # 80023240 <log>
    80003ebc:	d13fc0ef          	jal	80000bce <acquire>
  while(1){
    if(log.committing){
    80003ec0:	0001f497          	auipc	s1,0x1f
    80003ec4:	38048493          	addi	s1,s1,896 # 80023240 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003ec8:	4979                	li	s2,30
    80003eca:	a029                	j	80003ed4 <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003ecc:	85a6                	mv	a1,s1
    80003ece:	8526                	mv	a0,s1
    80003ed0:	998fe0ef          	jal	80002068 <sleep>
    if(log.committing){
    80003ed4:	509c                	lw	a5,32(s1)
    80003ed6:	fbfd                	bnez	a5,80003ecc <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003ed8:	4cd8                	lw	a4,28(s1)
    80003eda:	2705                	addiw	a4,a4,1
    80003edc:	0027179b          	slliw	a5,a4,0x2
    80003ee0:	9fb9                	addw	a5,a5,a4
    80003ee2:	0017979b          	slliw	a5,a5,0x1
    80003ee6:	5494                	lw	a3,40(s1)
    80003ee8:	9fb5                	addw	a5,a5,a3
    80003eea:	00f95763          	bge	s2,a5,80003ef8 <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80003eee:	85a6                	mv	a1,s1
    80003ef0:	8526                	mv	a0,s1
    80003ef2:	976fe0ef          	jal	80002068 <sleep>
    80003ef6:	bff9                	j	80003ed4 <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80003ef8:	0001f517          	auipc	a0,0x1f
    80003efc:	34850513          	addi	a0,a0,840 # 80023240 <log>
    80003f00:	cd58                	sw	a4,28(a0)
      release(&log.lock);
    80003f02:	d65fc0ef          	jal	80000c66 <release>
      break;
    }
  }
}
    80003f06:	60e2                	ld	ra,24(sp)
    80003f08:	6442                	ld	s0,16(sp)
    80003f0a:	64a2                	ld	s1,8(sp)
    80003f0c:	6902                	ld	s2,0(sp)
    80003f0e:	6105                	addi	sp,sp,32
    80003f10:	8082                	ret

0000000080003f12 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003f12:	7139                	addi	sp,sp,-64
    80003f14:	fc06                	sd	ra,56(sp)
    80003f16:	f822                	sd	s0,48(sp)
    80003f18:	f426                	sd	s1,40(sp)
    80003f1a:	f04a                	sd	s2,32(sp)
    80003f1c:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003f1e:	0001f497          	auipc	s1,0x1f
    80003f22:	32248493          	addi	s1,s1,802 # 80023240 <log>
    80003f26:	8526                	mv	a0,s1
    80003f28:	ca7fc0ef          	jal	80000bce <acquire>
  log.outstanding -= 1;
    80003f2c:	4cdc                	lw	a5,28(s1)
    80003f2e:	37fd                	addiw	a5,a5,-1
    80003f30:	0007891b          	sext.w	s2,a5
    80003f34:	ccdc                	sw	a5,28(s1)
  if(log.committing)
    80003f36:	509c                	lw	a5,32(s1)
    80003f38:	ef9d                	bnez	a5,80003f76 <end_op+0x64>
    panic("log.committing");
  if(log.outstanding == 0){
    80003f3a:	04091763          	bnez	s2,80003f88 <end_op+0x76>
    do_commit = 1;
    log.committing = 1;
    80003f3e:	0001f497          	auipc	s1,0x1f
    80003f42:	30248493          	addi	s1,s1,770 # 80023240 <log>
    80003f46:	4785                	li	a5,1
    80003f48:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003f4a:	8526                	mv	a0,s1
    80003f4c:	d1bfc0ef          	jal	80000c66 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003f50:	549c                	lw	a5,40(s1)
    80003f52:	04f04b63          	bgtz	a5,80003fa8 <end_op+0x96>
    acquire(&log.lock);
    80003f56:	0001f497          	auipc	s1,0x1f
    80003f5a:	2ea48493          	addi	s1,s1,746 # 80023240 <log>
    80003f5e:	8526                	mv	a0,s1
    80003f60:	c6ffc0ef          	jal	80000bce <acquire>
    log.committing = 0;
    80003f64:	0204a023          	sw	zero,32(s1)
    wakeup(&log);
    80003f68:	8526                	mv	a0,s1
    80003f6a:	94afe0ef          	jal	800020b4 <wakeup>
    release(&log.lock);
    80003f6e:	8526                	mv	a0,s1
    80003f70:	cf7fc0ef          	jal	80000c66 <release>
}
    80003f74:	a025                	j	80003f9c <end_op+0x8a>
    80003f76:	ec4e                	sd	s3,24(sp)
    80003f78:	e852                	sd	s4,16(sp)
    80003f7a:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80003f7c:	00003517          	auipc	a0,0x3
    80003f80:	5d450513          	addi	a0,a0,1492 # 80007550 <etext+0x550>
    80003f84:	85dfc0ef          	jal	800007e0 <panic>
    wakeup(&log);
    80003f88:	0001f497          	auipc	s1,0x1f
    80003f8c:	2b848493          	addi	s1,s1,696 # 80023240 <log>
    80003f90:	8526                	mv	a0,s1
    80003f92:	922fe0ef          	jal	800020b4 <wakeup>
  release(&log.lock);
    80003f96:	8526                	mv	a0,s1
    80003f98:	ccffc0ef          	jal	80000c66 <release>
}
    80003f9c:	70e2                	ld	ra,56(sp)
    80003f9e:	7442                	ld	s0,48(sp)
    80003fa0:	74a2                	ld	s1,40(sp)
    80003fa2:	7902                	ld	s2,32(sp)
    80003fa4:	6121                	addi	sp,sp,64
    80003fa6:	8082                	ret
    80003fa8:	ec4e                	sd	s3,24(sp)
    80003faa:	e852                	sd	s4,16(sp)
    80003fac:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003fae:	0001fa97          	auipc	s5,0x1f
    80003fb2:	2bea8a93          	addi	s5,s5,702 # 8002326c <log+0x2c>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80003fb6:	0001fa17          	auipc	s4,0x1f
    80003fba:	28aa0a13          	addi	s4,s4,650 # 80023240 <log>
    80003fbe:	018a2583          	lw	a1,24(s4)
    80003fc2:	012585bb          	addw	a1,a1,s2
    80003fc6:	2585                	addiw	a1,a1,1
    80003fc8:	024a2503          	lw	a0,36(s4)
    80003fcc:	e27fe0ef          	jal	80002df2 <bread>
    80003fd0:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003fd2:	000aa583          	lw	a1,0(s5)
    80003fd6:	024a2503          	lw	a0,36(s4)
    80003fda:	e19fe0ef          	jal	80002df2 <bread>
    80003fde:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003fe0:	40000613          	li	a2,1024
    80003fe4:	05850593          	addi	a1,a0,88
    80003fe8:	05848513          	addi	a0,s1,88
    80003fec:	d13fc0ef          	jal	80000cfe <memmove>
    bwrite(to);  // write the log
    80003ff0:	8526                	mv	a0,s1
    80003ff2:	ed7fe0ef          	jal	80002ec8 <bwrite>
    brelse(from);
    80003ff6:	854e                	mv	a0,s3
    80003ff8:	f03fe0ef          	jal	80002efa <brelse>
    brelse(to);
    80003ffc:	8526                	mv	a0,s1
    80003ffe:	efdfe0ef          	jal	80002efa <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004002:	2905                	addiw	s2,s2,1
    80004004:	0a91                	addi	s5,s5,4
    80004006:	028a2783          	lw	a5,40(s4)
    8000400a:	faf94ae3          	blt	s2,a5,80003fbe <end_op+0xac>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    8000400e:	cf9ff0ef          	jal	80003d06 <write_head>
    install_trans(0); // Now install writes to home locations
    80004012:	4501                	li	a0,0
    80004014:	d51ff0ef          	jal	80003d64 <install_trans>
    log.lh.n = 0;
    80004018:	0001f797          	auipc	a5,0x1f
    8000401c:	2407a823          	sw	zero,592(a5) # 80023268 <log+0x28>
    write_head();    // Erase the transaction from the log
    80004020:	ce7ff0ef          	jal	80003d06 <write_head>
    80004024:	69e2                	ld	s3,24(sp)
    80004026:	6a42                	ld	s4,16(sp)
    80004028:	6aa2                	ld	s5,8(sp)
    8000402a:	b735                	j	80003f56 <end_op+0x44>

000000008000402c <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    8000402c:	1101                	addi	sp,sp,-32
    8000402e:	ec06                	sd	ra,24(sp)
    80004030:	e822                	sd	s0,16(sp)
    80004032:	e426                	sd	s1,8(sp)
    80004034:	e04a                	sd	s2,0(sp)
    80004036:	1000                	addi	s0,sp,32
    80004038:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    8000403a:	0001f917          	auipc	s2,0x1f
    8000403e:	20690913          	addi	s2,s2,518 # 80023240 <log>
    80004042:	854a                	mv	a0,s2
    80004044:	b8bfc0ef          	jal	80000bce <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80004048:	02892603          	lw	a2,40(s2)
    8000404c:	47f5                	li	a5,29
    8000404e:	04c7cc63          	blt	a5,a2,800040a6 <log_write+0x7a>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80004052:	0001f797          	auipc	a5,0x1f
    80004056:	20a7a783          	lw	a5,522(a5) # 8002325c <log+0x1c>
    8000405a:	04f05c63          	blez	a5,800040b2 <log_write+0x86>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    8000405e:	4781                	li	a5,0
    80004060:	04c05f63          	blez	a2,800040be <log_write+0x92>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80004064:	44cc                	lw	a1,12(s1)
    80004066:	0001f717          	auipc	a4,0x1f
    8000406a:	20670713          	addi	a4,a4,518 # 8002326c <log+0x2c>
  for (i = 0; i < log.lh.n; i++) {
    8000406e:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80004070:	4314                	lw	a3,0(a4)
    80004072:	04b68663          	beq	a3,a1,800040be <log_write+0x92>
  for (i = 0; i < log.lh.n; i++) {
    80004076:	2785                	addiw	a5,a5,1
    80004078:	0711                	addi	a4,a4,4
    8000407a:	fef61be3          	bne	a2,a5,80004070 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    8000407e:	0621                	addi	a2,a2,8
    80004080:	060a                	slli	a2,a2,0x2
    80004082:	0001f797          	auipc	a5,0x1f
    80004086:	1be78793          	addi	a5,a5,446 # 80023240 <log>
    8000408a:	97b2                	add	a5,a5,a2
    8000408c:	44d8                	lw	a4,12(s1)
    8000408e:	c7d8                	sw	a4,12(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80004090:	8526                	mv	a0,s1
    80004092:	ef1fe0ef          	jal	80002f82 <bpin>
    log.lh.n++;
    80004096:	0001f717          	auipc	a4,0x1f
    8000409a:	1aa70713          	addi	a4,a4,426 # 80023240 <log>
    8000409e:	571c                	lw	a5,40(a4)
    800040a0:	2785                	addiw	a5,a5,1
    800040a2:	d71c                	sw	a5,40(a4)
    800040a4:	a80d                	j	800040d6 <log_write+0xaa>
    panic("too big a transaction");
    800040a6:	00003517          	auipc	a0,0x3
    800040aa:	4ba50513          	addi	a0,a0,1210 # 80007560 <etext+0x560>
    800040ae:	f32fc0ef          	jal	800007e0 <panic>
    panic("log_write outside of trans");
    800040b2:	00003517          	auipc	a0,0x3
    800040b6:	4c650513          	addi	a0,a0,1222 # 80007578 <etext+0x578>
    800040ba:	f26fc0ef          	jal	800007e0 <panic>
  log.lh.block[i] = b->blockno;
    800040be:	00878693          	addi	a3,a5,8
    800040c2:	068a                	slli	a3,a3,0x2
    800040c4:	0001f717          	auipc	a4,0x1f
    800040c8:	17c70713          	addi	a4,a4,380 # 80023240 <log>
    800040cc:	9736                	add	a4,a4,a3
    800040ce:	44d4                	lw	a3,12(s1)
    800040d0:	c754                	sw	a3,12(a4)
  if (i == log.lh.n) {  // Add new block to log?
    800040d2:	faf60fe3          	beq	a2,a5,80004090 <log_write+0x64>
  }
  release(&log.lock);
    800040d6:	0001f517          	auipc	a0,0x1f
    800040da:	16a50513          	addi	a0,a0,362 # 80023240 <log>
    800040de:	b89fc0ef          	jal	80000c66 <release>
}
    800040e2:	60e2                	ld	ra,24(sp)
    800040e4:	6442                	ld	s0,16(sp)
    800040e6:	64a2                	ld	s1,8(sp)
    800040e8:	6902                	ld	s2,0(sp)
    800040ea:	6105                	addi	sp,sp,32
    800040ec:	8082                	ret

00000000800040ee <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800040ee:	1101                	addi	sp,sp,-32
    800040f0:	ec06                	sd	ra,24(sp)
    800040f2:	e822                	sd	s0,16(sp)
    800040f4:	e426                	sd	s1,8(sp)
    800040f6:	e04a                	sd	s2,0(sp)
    800040f8:	1000                	addi	s0,sp,32
    800040fa:	84aa                	mv	s1,a0
    800040fc:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    800040fe:	00003597          	auipc	a1,0x3
    80004102:	49a58593          	addi	a1,a1,1178 # 80007598 <etext+0x598>
    80004106:	0521                	addi	a0,a0,8
    80004108:	a47fc0ef          	jal	80000b4e <initlock>
  lk->name = name;
    8000410c:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80004110:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004114:	0204a423          	sw	zero,40(s1)
}
    80004118:	60e2                	ld	ra,24(sp)
    8000411a:	6442                	ld	s0,16(sp)
    8000411c:	64a2                	ld	s1,8(sp)
    8000411e:	6902                	ld	s2,0(sp)
    80004120:	6105                	addi	sp,sp,32
    80004122:	8082                	ret

0000000080004124 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004124:	1101                	addi	sp,sp,-32
    80004126:	ec06                	sd	ra,24(sp)
    80004128:	e822                	sd	s0,16(sp)
    8000412a:	e426                	sd	s1,8(sp)
    8000412c:	e04a                	sd	s2,0(sp)
    8000412e:	1000                	addi	s0,sp,32
    80004130:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004132:	00850913          	addi	s2,a0,8
    80004136:	854a                	mv	a0,s2
    80004138:	a97fc0ef          	jal	80000bce <acquire>
  while (lk->locked) {
    8000413c:	409c                	lw	a5,0(s1)
    8000413e:	c799                	beqz	a5,8000414c <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    80004140:	85ca                	mv	a1,s2
    80004142:	8526                	mv	a0,s1
    80004144:	f25fd0ef          	jal	80002068 <sleep>
  while (lk->locked) {
    80004148:	409c                	lw	a5,0(s1)
    8000414a:	fbfd                	bnez	a5,80004140 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    8000414c:	4785                	li	a5,1
    8000414e:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80004150:	f82fd0ef          	jal	800018d2 <myproc>
    80004154:	591c                	lw	a5,48(a0)
    80004156:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80004158:	854a                	mv	a0,s2
    8000415a:	b0dfc0ef          	jal	80000c66 <release>
}
    8000415e:	60e2                	ld	ra,24(sp)
    80004160:	6442                	ld	s0,16(sp)
    80004162:	64a2                	ld	s1,8(sp)
    80004164:	6902                	ld	s2,0(sp)
    80004166:	6105                	addi	sp,sp,32
    80004168:	8082                	ret

000000008000416a <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    8000416a:	1101                	addi	sp,sp,-32
    8000416c:	ec06                	sd	ra,24(sp)
    8000416e:	e822                	sd	s0,16(sp)
    80004170:	e426                	sd	s1,8(sp)
    80004172:	e04a                	sd	s2,0(sp)
    80004174:	1000                	addi	s0,sp,32
    80004176:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004178:	00850913          	addi	s2,a0,8
    8000417c:	854a                	mv	a0,s2
    8000417e:	a51fc0ef          	jal	80000bce <acquire>
  lk->locked = 0;
    80004182:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004186:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    8000418a:	8526                	mv	a0,s1
    8000418c:	f29fd0ef          	jal	800020b4 <wakeup>
  release(&lk->lk);
    80004190:	854a                	mv	a0,s2
    80004192:	ad5fc0ef          	jal	80000c66 <release>
}
    80004196:	60e2                	ld	ra,24(sp)
    80004198:	6442                	ld	s0,16(sp)
    8000419a:	64a2                	ld	s1,8(sp)
    8000419c:	6902                	ld	s2,0(sp)
    8000419e:	6105                	addi	sp,sp,32
    800041a0:	8082                	ret

00000000800041a2 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800041a2:	7179                	addi	sp,sp,-48
    800041a4:	f406                	sd	ra,40(sp)
    800041a6:	f022                	sd	s0,32(sp)
    800041a8:	ec26                	sd	s1,24(sp)
    800041aa:	e84a                	sd	s2,16(sp)
    800041ac:	1800                	addi	s0,sp,48
    800041ae:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    800041b0:	00850913          	addi	s2,a0,8
    800041b4:	854a                	mv	a0,s2
    800041b6:	a19fc0ef          	jal	80000bce <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    800041ba:	409c                	lw	a5,0(s1)
    800041bc:	ef81                	bnez	a5,800041d4 <holdingsleep+0x32>
    800041be:	4481                	li	s1,0
  release(&lk->lk);
    800041c0:	854a                	mv	a0,s2
    800041c2:	aa5fc0ef          	jal	80000c66 <release>
  return r;
}
    800041c6:	8526                	mv	a0,s1
    800041c8:	70a2                	ld	ra,40(sp)
    800041ca:	7402                	ld	s0,32(sp)
    800041cc:	64e2                	ld	s1,24(sp)
    800041ce:	6942                	ld	s2,16(sp)
    800041d0:	6145                	addi	sp,sp,48
    800041d2:	8082                	ret
    800041d4:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    800041d6:	0284a983          	lw	s3,40(s1)
    800041da:	ef8fd0ef          	jal	800018d2 <myproc>
    800041de:	5904                	lw	s1,48(a0)
    800041e0:	413484b3          	sub	s1,s1,s3
    800041e4:	0014b493          	seqz	s1,s1
    800041e8:	69a2                	ld	s3,8(sp)
    800041ea:	bfd9                	j	800041c0 <holdingsleep+0x1e>

00000000800041ec <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    800041ec:	1141                	addi	sp,sp,-16
    800041ee:	e406                	sd	ra,8(sp)
    800041f0:	e022                	sd	s0,0(sp)
    800041f2:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    800041f4:	00003597          	auipc	a1,0x3
    800041f8:	3b458593          	addi	a1,a1,948 # 800075a8 <etext+0x5a8>
    800041fc:	0001f517          	auipc	a0,0x1f
    80004200:	18c50513          	addi	a0,a0,396 # 80023388 <ftable>
    80004204:	94bfc0ef          	jal	80000b4e <initlock>
}
    80004208:	60a2                	ld	ra,8(sp)
    8000420a:	6402                	ld	s0,0(sp)
    8000420c:	0141                	addi	sp,sp,16
    8000420e:	8082                	ret

0000000080004210 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80004210:	1101                	addi	sp,sp,-32
    80004212:	ec06                	sd	ra,24(sp)
    80004214:	e822                	sd	s0,16(sp)
    80004216:	e426                	sd	s1,8(sp)
    80004218:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    8000421a:	0001f517          	auipc	a0,0x1f
    8000421e:	16e50513          	addi	a0,a0,366 # 80023388 <ftable>
    80004222:	9adfc0ef          	jal	80000bce <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80004226:	0001f497          	auipc	s1,0x1f
    8000422a:	17a48493          	addi	s1,s1,378 # 800233a0 <ftable+0x18>
    8000422e:	00020717          	auipc	a4,0x20
    80004232:	11270713          	addi	a4,a4,274 # 80024340 <disk>
    if(f->ref == 0){
    80004236:	40dc                	lw	a5,4(s1)
    80004238:	cf89                	beqz	a5,80004252 <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    8000423a:	02848493          	addi	s1,s1,40
    8000423e:	fee49ce3          	bne	s1,a4,80004236 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004242:	0001f517          	auipc	a0,0x1f
    80004246:	14650513          	addi	a0,a0,326 # 80023388 <ftable>
    8000424a:	a1dfc0ef          	jal	80000c66 <release>
  return 0;
    8000424e:	4481                	li	s1,0
    80004250:	a809                	j	80004262 <filealloc+0x52>
      f->ref = 1;
    80004252:	4785                	li	a5,1
    80004254:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80004256:	0001f517          	auipc	a0,0x1f
    8000425a:	13250513          	addi	a0,a0,306 # 80023388 <ftable>
    8000425e:	a09fc0ef          	jal	80000c66 <release>
}
    80004262:	8526                	mv	a0,s1
    80004264:	60e2                	ld	ra,24(sp)
    80004266:	6442                	ld	s0,16(sp)
    80004268:	64a2                	ld	s1,8(sp)
    8000426a:	6105                	addi	sp,sp,32
    8000426c:	8082                	ret

000000008000426e <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    8000426e:	1101                	addi	sp,sp,-32
    80004270:	ec06                	sd	ra,24(sp)
    80004272:	e822                	sd	s0,16(sp)
    80004274:	e426                	sd	s1,8(sp)
    80004276:	1000                	addi	s0,sp,32
    80004278:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    8000427a:	0001f517          	auipc	a0,0x1f
    8000427e:	10e50513          	addi	a0,a0,270 # 80023388 <ftable>
    80004282:	94dfc0ef          	jal	80000bce <acquire>
  if(f->ref < 1)
    80004286:	40dc                	lw	a5,4(s1)
    80004288:	02f05063          	blez	a5,800042a8 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    8000428c:	2785                	addiw	a5,a5,1
    8000428e:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80004290:	0001f517          	auipc	a0,0x1f
    80004294:	0f850513          	addi	a0,a0,248 # 80023388 <ftable>
    80004298:	9cffc0ef          	jal	80000c66 <release>
  return f;
}
    8000429c:	8526                	mv	a0,s1
    8000429e:	60e2                	ld	ra,24(sp)
    800042a0:	6442                	ld	s0,16(sp)
    800042a2:	64a2                	ld	s1,8(sp)
    800042a4:	6105                	addi	sp,sp,32
    800042a6:	8082                	ret
    panic("filedup");
    800042a8:	00003517          	auipc	a0,0x3
    800042ac:	30850513          	addi	a0,a0,776 # 800075b0 <etext+0x5b0>
    800042b0:	d30fc0ef          	jal	800007e0 <panic>

00000000800042b4 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    800042b4:	7139                	addi	sp,sp,-64
    800042b6:	fc06                	sd	ra,56(sp)
    800042b8:	f822                	sd	s0,48(sp)
    800042ba:	f426                	sd	s1,40(sp)
    800042bc:	0080                	addi	s0,sp,64
    800042be:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    800042c0:	0001f517          	auipc	a0,0x1f
    800042c4:	0c850513          	addi	a0,a0,200 # 80023388 <ftable>
    800042c8:	907fc0ef          	jal	80000bce <acquire>
  if(f->ref < 1)
    800042cc:	40dc                	lw	a5,4(s1)
    800042ce:	04f05a63          	blez	a5,80004322 <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    800042d2:	37fd                	addiw	a5,a5,-1
    800042d4:	0007871b          	sext.w	a4,a5
    800042d8:	c0dc                	sw	a5,4(s1)
    800042da:	04e04e63          	bgtz	a4,80004336 <fileclose+0x82>
    800042de:	f04a                	sd	s2,32(sp)
    800042e0:	ec4e                	sd	s3,24(sp)
    800042e2:	e852                	sd	s4,16(sp)
    800042e4:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    800042e6:	0004a903          	lw	s2,0(s1)
    800042ea:	0094ca83          	lbu	s5,9(s1)
    800042ee:	0104ba03          	ld	s4,16(s1)
    800042f2:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    800042f6:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    800042fa:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    800042fe:	0001f517          	auipc	a0,0x1f
    80004302:	08a50513          	addi	a0,a0,138 # 80023388 <ftable>
    80004306:	961fc0ef          	jal	80000c66 <release>

  if(ff.type == FD_PIPE){
    8000430a:	4785                	li	a5,1
    8000430c:	04f90063          	beq	s2,a5,8000434c <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80004310:	3979                	addiw	s2,s2,-2
    80004312:	4785                	li	a5,1
    80004314:	0527f563          	bgeu	a5,s2,8000435e <fileclose+0xaa>
    80004318:	7902                	ld	s2,32(sp)
    8000431a:	69e2                	ld	s3,24(sp)
    8000431c:	6a42                	ld	s4,16(sp)
    8000431e:	6aa2                	ld	s5,8(sp)
    80004320:	a00d                	j	80004342 <fileclose+0x8e>
    80004322:	f04a                	sd	s2,32(sp)
    80004324:	ec4e                	sd	s3,24(sp)
    80004326:	e852                	sd	s4,16(sp)
    80004328:	e456                	sd	s5,8(sp)
    panic("fileclose");
    8000432a:	00003517          	auipc	a0,0x3
    8000432e:	28e50513          	addi	a0,a0,654 # 800075b8 <etext+0x5b8>
    80004332:	caefc0ef          	jal	800007e0 <panic>
    release(&ftable.lock);
    80004336:	0001f517          	auipc	a0,0x1f
    8000433a:	05250513          	addi	a0,a0,82 # 80023388 <ftable>
    8000433e:	929fc0ef          	jal	80000c66 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80004342:	70e2                	ld	ra,56(sp)
    80004344:	7442                	ld	s0,48(sp)
    80004346:	74a2                	ld	s1,40(sp)
    80004348:	6121                	addi	sp,sp,64
    8000434a:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    8000434c:	85d6                	mv	a1,s5
    8000434e:	8552                	mv	a0,s4
    80004350:	336000ef          	jal	80004686 <pipeclose>
    80004354:	7902                	ld	s2,32(sp)
    80004356:	69e2                	ld	s3,24(sp)
    80004358:	6a42                	ld	s4,16(sp)
    8000435a:	6aa2                	ld	s5,8(sp)
    8000435c:	b7dd                	j	80004342 <fileclose+0x8e>
    begin_op();
    8000435e:	b4bff0ef          	jal	80003ea8 <begin_op>
    iput(ff.ip);
    80004362:	854e                	mv	a0,s3
    80004364:	adcff0ef          	jal	80003640 <iput>
    end_op();
    80004368:	babff0ef          	jal	80003f12 <end_op>
    8000436c:	7902                	ld	s2,32(sp)
    8000436e:	69e2                	ld	s3,24(sp)
    80004370:	6a42                	ld	s4,16(sp)
    80004372:	6aa2                	ld	s5,8(sp)
    80004374:	b7f9                	j	80004342 <fileclose+0x8e>

0000000080004376 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80004376:	715d                	addi	sp,sp,-80
    80004378:	e486                	sd	ra,72(sp)
    8000437a:	e0a2                	sd	s0,64(sp)
    8000437c:	fc26                	sd	s1,56(sp)
    8000437e:	f44e                	sd	s3,40(sp)
    80004380:	0880                	addi	s0,sp,80
    80004382:	84aa                	mv	s1,a0
    80004384:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    80004386:	d4cfd0ef          	jal	800018d2 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    8000438a:	409c                	lw	a5,0(s1)
    8000438c:	37f9                	addiw	a5,a5,-2
    8000438e:	4705                	li	a4,1
    80004390:	04f76063          	bltu	a4,a5,800043d0 <filestat+0x5a>
    80004394:	f84a                	sd	s2,48(sp)
    80004396:	892a                	mv	s2,a0
    ilock(f->ip);
    80004398:	6c88                	ld	a0,24(s1)
    8000439a:	924ff0ef          	jal	800034be <ilock>
    stati(f->ip, &st);
    8000439e:	fb840593          	addi	a1,s0,-72
    800043a2:	6c88                	ld	a0,24(s1)
    800043a4:	c80ff0ef          	jal	80003824 <stati>
    iunlock(f->ip);
    800043a8:	6c88                	ld	a0,24(s1)
    800043aa:	9c2ff0ef          	jal	8000356c <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    800043ae:	46e1                	li	a3,24
    800043b0:	fb840613          	addi	a2,s0,-72
    800043b4:	85ce                	mv	a1,s3
    800043b6:	05093503          	ld	a0,80(s2)
    800043ba:	a2cfd0ef          	jal	800015e6 <copyout>
    800043be:	41f5551b          	sraiw	a0,a0,0x1f
    800043c2:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800043c4:	60a6                	ld	ra,72(sp)
    800043c6:	6406                	ld	s0,64(sp)
    800043c8:	74e2                	ld	s1,56(sp)
    800043ca:	79a2                	ld	s3,40(sp)
    800043cc:	6161                	addi	sp,sp,80
    800043ce:	8082                	ret
  return -1;
    800043d0:	557d                	li	a0,-1
    800043d2:	bfcd                	j	800043c4 <filestat+0x4e>

00000000800043d4 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    800043d4:	7179                	addi	sp,sp,-48
    800043d6:	f406                	sd	ra,40(sp)
    800043d8:	f022                	sd	s0,32(sp)
    800043da:	e84a                	sd	s2,16(sp)
    800043dc:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    800043de:	00854783          	lbu	a5,8(a0)
    800043e2:	cfd1                	beqz	a5,8000447e <fileread+0xaa>
    800043e4:	ec26                	sd	s1,24(sp)
    800043e6:	e44e                	sd	s3,8(sp)
    800043e8:	84aa                	mv	s1,a0
    800043ea:	89ae                	mv	s3,a1
    800043ec:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    800043ee:	411c                	lw	a5,0(a0)
    800043f0:	4705                	li	a4,1
    800043f2:	04e78363          	beq	a5,a4,80004438 <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800043f6:	470d                	li	a4,3
    800043f8:	04e78763          	beq	a5,a4,80004446 <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    800043fc:	4709                	li	a4,2
    800043fe:	06e79a63          	bne	a5,a4,80004472 <fileread+0x9e>
    ilock(f->ip);
    80004402:	6d08                	ld	a0,24(a0)
    80004404:	8baff0ef          	jal	800034be <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004408:	874a                	mv	a4,s2
    8000440a:	5094                	lw	a3,32(s1)
    8000440c:	864e                	mv	a2,s3
    8000440e:	4585                	li	a1,1
    80004410:	6c88                	ld	a0,24(s1)
    80004412:	c3cff0ef          	jal	8000384e <readi>
    80004416:	892a                	mv	s2,a0
    80004418:	00a05563          	blez	a0,80004422 <fileread+0x4e>
      f->off += r;
    8000441c:	509c                	lw	a5,32(s1)
    8000441e:	9fa9                	addw	a5,a5,a0
    80004420:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004422:	6c88                	ld	a0,24(s1)
    80004424:	948ff0ef          	jal	8000356c <iunlock>
    80004428:	64e2                	ld	s1,24(sp)
    8000442a:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    8000442c:	854a                	mv	a0,s2
    8000442e:	70a2                	ld	ra,40(sp)
    80004430:	7402                	ld	s0,32(sp)
    80004432:	6942                	ld	s2,16(sp)
    80004434:	6145                	addi	sp,sp,48
    80004436:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004438:	6908                	ld	a0,16(a0)
    8000443a:	388000ef          	jal	800047c2 <piperead>
    8000443e:	892a                	mv	s2,a0
    80004440:	64e2                	ld	s1,24(sp)
    80004442:	69a2                	ld	s3,8(sp)
    80004444:	b7e5                	j	8000442c <fileread+0x58>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004446:	02451783          	lh	a5,36(a0)
    8000444a:	03079693          	slli	a3,a5,0x30
    8000444e:	92c1                	srli	a3,a3,0x30
    80004450:	4725                	li	a4,9
    80004452:	02d76863          	bltu	a4,a3,80004482 <fileread+0xae>
    80004456:	0792                	slli	a5,a5,0x4
    80004458:	0001f717          	auipc	a4,0x1f
    8000445c:	e9070713          	addi	a4,a4,-368 # 800232e8 <devsw>
    80004460:	97ba                	add	a5,a5,a4
    80004462:	639c                	ld	a5,0(a5)
    80004464:	c39d                	beqz	a5,8000448a <fileread+0xb6>
    r = devsw[f->major].read(1, addr, n);
    80004466:	4505                	li	a0,1
    80004468:	9782                	jalr	a5
    8000446a:	892a                	mv	s2,a0
    8000446c:	64e2                	ld	s1,24(sp)
    8000446e:	69a2                	ld	s3,8(sp)
    80004470:	bf75                	j	8000442c <fileread+0x58>
    panic("fileread");
    80004472:	00003517          	auipc	a0,0x3
    80004476:	15650513          	addi	a0,a0,342 # 800075c8 <etext+0x5c8>
    8000447a:	b66fc0ef          	jal	800007e0 <panic>
    return -1;
    8000447e:	597d                	li	s2,-1
    80004480:	b775                	j	8000442c <fileread+0x58>
      return -1;
    80004482:	597d                	li	s2,-1
    80004484:	64e2                	ld	s1,24(sp)
    80004486:	69a2                	ld	s3,8(sp)
    80004488:	b755                	j	8000442c <fileread+0x58>
    8000448a:	597d                	li	s2,-1
    8000448c:	64e2                	ld	s1,24(sp)
    8000448e:	69a2                	ld	s3,8(sp)
    80004490:	bf71                	j	8000442c <fileread+0x58>

0000000080004492 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    80004492:	00954783          	lbu	a5,9(a0)
    80004496:	10078b63          	beqz	a5,800045ac <filewrite+0x11a>
{
    8000449a:	715d                	addi	sp,sp,-80
    8000449c:	e486                	sd	ra,72(sp)
    8000449e:	e0a2                	sd	s0,64(sp)
    800044a0:	f84a                	sd	s2,48(sp)
    800044a2:	f052                	sd	s4,32(sp)
    800044a4:	e85a                	sd	s6,16(sp)
    800044a6:	0880                	addi	s0,sp,80
    800044a8:	892a                	mv	s2,a0
    800044aa:	8b2e                	mv	s6,a1
    800044ac:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    800044ae:	411c                	lw	a5,0(a0)
    800044b0:	4705                	li	a4,1
    800044b2:	02e78763          	beq	a5,a4,800044e0 <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800044b6:	470d                	li	a4,3
    800044b8:	02e78863          	beq	a5,a4,800044e8 <filewrite+0x56>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    800044bc:	4709                	li	a4,2
    800044be:	0ce79c63          	bne	a5,a4,80004596 <filewrite+0x104>
    800044c2:	f44e                	sd	s3,40(sp)
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    800044c4:	0ac05863          	blez	a2,80004574 <filewrite+0xe2>
    800044c8:	fc26                	sd	s1,56(sp)
    800044ca:	ec56                	sd	s5,24(sp)
    800044cc:	e45e                	sd	s7,8(sp)
    800044ce:	e062                	sd	s8,0(sp)
    int i = 0;
    800044d0:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    800044d2:	6b85                	lui	s7,0x1
    800044d4:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    800044d8:	6c05                	lui	s8,0x1
    800044da:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    800044de:	a8b5                	j	8000455a <filewrite+0xc8>
    ret = pipewrite(f->pipe, addr, n);
    800044e0:	6908                	ld	a0,16(a0)
    800044e2:	1fc000ef          	jal	800046de <pipewrite>
    800044e6:	a04d                	j	80004588 <filewrite+0xf6>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    800044e8:	02451783          	lh	a5,36(a0)
    800044ec:	03079693          	slli	a3,a5,0x30
    800044f0:	92c1                	srli	a3,a3,0x30
    800044f2:	4725                	li	a4,9
    800044f4:	0ad76e63          	bltu	a4,a3,800045b0 <filewrite+0x11e>
    800044f8:	0792                	slli	a5,a5,0x4
    800044fa:	0001f717          	auipc	a4,0x1f
    800044fe:	dee70713          	addi	a4,a4,-530 # 800232e8 <devsw>
    80004502:	97ba                	add	a5,a5,a4
    80004504:	679c                	ld	a5,8(a5)
    80004506:	c7dd                	beqz	a5,800045b4 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80004508:	4505                	li	a0,1
    8000450a:	9782                	jalr	a5
    8000450c:	a8b5                	j	80004588 <filewrite+0xf6>
      if(n1 > max)
    8000450e:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    80004512:	997ff0ef          	jal	80003ea8 <begin_op>
      ilock(f->ip);
    80004516:	01893503          	ld	a0,24(s2)
    8000451a:	fa5fe0ef          	jal	800034be <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    8000451e:	8756                	mv	a4,s5
    80004520:	02092683          	lw	a3,32(s2)
    80004524:	01698633          	add	a2,s3,s6
    80004528:	4585                	li	a1,1
    8000452a:	01893503          	ld	a0,24(s2)
    8000452e:	c1cff0ef          	jal	8000394a <writei>
    80004532:	84aa                	mv	s1,a0
    80004534:	00a05763          	blez	a0,80004542 <filewrite+0xb0>
        f->off += r;
    80004538:	02092783          	lw	a5,32(s2)
    8000453c:	9fa9                	addw	a5,a5,a0
    8000453e:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004542:	01893503          	ld	a0,24(s2)
    80004546:	826ff0ef          	jal	8000356c <iunlock>
      end_op();
    8000454a:	9c9ff0ef          	jal	80003f12 <end_op>

      if(r != n1){
    8000454e:	029a9563          	bne	s5,s1,80004578 <filewrite+0xe6>
        // error from writei
        break;
      }
      i += r;
    80004552:	013489bb          	addw	s3,s1,s3
    while(i < n){
    80004556:	0149da63          	bge	s3,s4,8000456a <filewrite+0xd8>
      int n1 = n - i;
    8000455a:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    8000455e:	0004879b          	sext.w	a5,s1
    80004562:	fafbd6e3          	bge	s7,a5,8000450e <filewrite+0x7c>
    80004566:	84e2                	mv	s1,s8
    80004568:	b75d                	j	8000450e <filewrite+0x7c>
    8000456a:	74e2                	ld	s1,56(sp)
    8000456c:	6ae2                	ld	s5,24(sp)
    8000456e:	6ba2                	ld	s7,8(sp)
    80004570:	6c02                	ld	s8,0(sp)
    80004572:	a039                	j	80004580 <filewrite+0xee>
    int i = 0;
    80004574:	4981                	li	s3,0
    80004576:	a029                	j	80004580 <filewrite+0xee>
    80004578:	74e2                	ld	s1,56(sp)
    8000457a:	6ae2                	ld	s5,24(sp)
    8000457c:	6ba2                	ld	s7,8(sp)
    8000457e:	6c02                	ld	s8,0(sp)
    }
    ret = (i == n ? n : -1);
    80004580:	033a1c63          	bne	s4,s3,800045b8 <filewrite+0x126>
    80004584:	8552                	mv	a0,s4
    80004586:	79a2                	ld	s3,40(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004588:	60a6                	ld	ra,72(sp)
    8000458a:	6406                	ld	s0,64(sp)
    8000458c:	7942                	ld	s2,48(sp)
    8000458e:	7a02                	ld	s4,32(sp)
    80004590:	6b42                	ld	s6,16(sp)
    80004592:	6161                	addi	sp,sp,80
    80004594:	8082                	ret
    80004596:	fc26                	sd	s1,56(sp)
    80004598:	f44e                	sd	s3,40(sp)
    8000459a:	ec56                	sd	s5,24(sp)
    8000459c:	e45e                	sd	s7,8(sp)
    8000459e:	e062                	sd	s8,0(sp)
    panic("filewrite");
    800045a0:	00003517          	auipc	a0,0x3
    800045a4:	03850513          	addi	a0,a0,56 # 800075d8 <etext+0x5d8>
    800045a8:	a38fc0ef          	jal	800007e0 <panic>
    return -1;
    800045ac:	557d                	li	a0,-1
}
    800045ae:	8082                	ret
      return -1;
    800045b0:	557d                	li	a0,-1
    800045b2:	bfd9                	j	80004588 <filewrite+0xf6>
    800045b4:	557d                	li	a0,-1
    800045b6:	bfc9                	j	80004588 <filewrite+0xf6>
    ret = (i == n ? n : -1);
    800045b8:	557d                	li	a0,-1
    800045ba:	79a2                	ld	s3,40(sp)
    800045bc:	b7f1                	j	80004588 <filewrite+0xf6>

00000000800045be <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    800045be:	7179                	addi	sp,sp,-48
    800045c0:	f406                	sd	ra,40(sp)
    800045c2:	f022                	sd	s0,32(sp)
    800045c4:	ec26                	sd	s1,24(sp)
    800045c6:	e052                	sd	s4,0(sp)
    800045c8:	1800                	addi	s0,sp,48
    800045ca:	84aa                	mv	s1,a0
    800045cc:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    800045ce:	0005b023          	sd	zero,0(a1)
    800045d2:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    800045d6:	c3bff0ef          	jal	80004210 <filealloc>
    800045da:	e088                	sd	a0,0(s1)
    800045dc:	c549                	beqz	a0,80004666 <pipealloc+0xa8>
    800045de:	c33ff0ef          	jal	80004210 <filealloc>
    800045e2:	00aa3023          	sd	a0,0(s4)
    800045e6:	cd25                	beqz	a0,8000465e <pipealloc+0xa0>
    800045e8:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    800045ea:	d14fc0ef          	jal	80000afe <kalloc>
    800045ee:	892a                	mv	s2,a0
    800045f0:	c12d                	beqz	a0,80004652 <pipealloc+0x94>
    800045f2:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    800045f4:	4985                	li	s3,1
    800045f6:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    800045fa:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    800045fe:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004602:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004606:	00003597          	auipc	a1,0x3
    8000460a:	fe258593          	addi	a1,a1,-30 # 800075e8 <etext+0x5e8>
    8000460e:	d40fc0ef          	jal	80000b4e <initlock>
  (*f0)->type = FD_PIPE;
    80004612:	609c                	ld	a5,0(s1)
    80004614:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004618:	609c                	ld	a5,0(s1)
    8000461a:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    8000461e:	609c                	ld	a5,0(s1)
    80004620:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004624:	609c                	ld	a5,0(s1)
    80004626:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    8000462a:	000a3783          	ld	a5,0(s4)
    8000462e:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004632:	000a3783          	ld	a5,0(s4)
    80004636:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    8000463a:	000a3783          	ld	a5,0(s4)
    8000463e:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004642:	000a3783          	ld	a5,0(s4)
    80004646:	0127b823          	sd	s2,16(a5)
  return 0;
    8000464a:	4501                	li	a0,0
    8000464c:	6942                	ld	s2,16(sp)
    8000464e:	69a2                	ld	s3,8(sp)
    80004650:	a01d                	j	80004676 <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80004652:	6088                	ld	a0,0(s1)
    80004654:	c119                	beqz	a0,8000465a <pipealloc+0x9c>
    80004656:	6942                	ld	s2,16(sp)
    80004658:	a029                	j	80004662 <pipealloc+0xa4>
    8000465a:	6942                	ld	s2,16(sp)
    8000465c:	a029                	j	80004666 <pipealloc+0xa8>
    8000465e:	6088                	ld	a0,0(s1)
    80004660:	c10d                	beqz	a0,80004682 <pipealloc+0xc4>
    fileclose(*f0);
    80004662:	c53ff0ef          	jal	800042b4 <fileclose>
  if(*f1)
    80004666:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    8000466a:	557d                	li	a0,-1
  if(*f1)
    8000466c:	c789                	beqz	a5,80004676 <pipealloc+0xb8>
    fileclose(*f1);
    8000466e:	853e                	mv	a0,a5
    80004670:	c45ff0ef          	jal	800042b4 <fileclose>
  return -1;
    80004674:	557d                	li	a0,-1
}
    80004676:	70a2                	ld	ra,40(sp)
    80004678:	7402                	ld	s0,32(sp)
    8000467a:	64e2                	ld	s1,24(sp)
    8000467c:	6a02                	ld	s4,0(sp)
    8000467e:	6145                	addi	sp,sp,48
    80004680:	8082                	ret
  return -1;
    80004682:	557d                	li	a0,-1
    80004684:	bfcd                	j	80004676 <pipealloc+0xb8>

0000000080004686 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004686:	1101                	addi	sp,sp,-32
    80004688:	ec06                	sd	ra,24(sp)
    8000468a:	e822                	sd	s0,16(sp)
    8000468c:	e426                	sd	s1,8(sp)
    8000468e:	e04a                	sd	s2,0(sp)
    80004690:	1000                	addi	s0,sp,32
    80004692:	84aa                	mv	s1,a0
    80004694:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004696:	d38fc0ef          	jal	80000bce <acquire>
  if(writable){
    8000469a:	02090763          	beqz	s2,800046c8 <pipeclose+0x42>
    pi->writeopen = 0;
    8000469e:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    800046a2:	21848513          	addi	a0,s1,536
    800046a6:	a0ffd0ef          	jal	800020b4 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    800046aa:	2204b783          	ld	a5,544(s1)
    800046ae:	e785                	bnez	a5,800046d6 <pipeclose+0x50>
    release(&pi->lock);
    800046b0:	8526                	mv	a0,s1
    800046b2:	db4fc0ef          	jal	80000c66 <release>
    kfree((char*)pi);
    800046b6:	8526                	mv	a0,s1
    800046b8:	b64fc0ef          	jal	80000a1c <kfree>
  } else
    release(&pi->lock);
}
    800046bc:	60e2                	ld	ra,24(sp)
    800046be:	6442                	ld	s0,16(sp)
    800046c0:	64a2                	ld	s1,8(sp)
    800046c2:	6902                	ld	s2,0(sp)
    800046c4:	6105                	addi	sp,sp,32
    800046c6:	8082                	ret
    pi->readopen = 0;
    800046c8:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    800046cc:	21c48513          	addi	a0,s1,540
    800046d0:	9e5fd0ef          	jal	800020b4 <wakeup>
    800046d4:	bfd9                	j	800046aa <pipeclose+0x24>
    release(&pi->lock);
    800046d6:	8526                	mv	a0,s1
    800046d8:	d8efc0ef          	jal	80000c66 <release>
}
    800046dc:	b7c5                	j	800046bc <pipeclose+0x36>

00000000800046de <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    800046de:	711d                	addi	sp,sp,-96
    800046e0:	ec86                	sd	ra,88(sp)
    800046e2:	e8a2                	sd	s0,80(sp)
    800046e4:	e4a6                	sd	s1,72(sp)
    800046e6:	e0ca                	sd	s2,64(sp)
    800046e8:	fc4e                	sd	s3,56(sp)
    800046ea:	f852                	sd	s4,48(sp)
    800046ec:	f456                	sd	s5,40(sp)
    800046ee:	1080                	addi	s0,sp,96
    800046f0:	84aa                	mv	s1,a0
    800046f2:	8aae                	mv	s5,a1
    800046f4:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    800046f6:	9dcfd0ef          	jal	800018d2 <myproc>
    800046fa:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    800046fc:	8526                	mv	a0,s1
    800046fe:	cd0fc0ef          	jal	80000bce <acquire>
  while(i < n){
    80004702:	0b405a63          	blez	s4,800047b6 <pipewrite+0xd8>
    80004706:	f05a                	sd	s6,32(sp)
    80004708:	ec5e                	sd	s7,24(sp)
    8000470a:	e862                	sd	s8,16(sp)
  int i = 0;
    8000470c:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    8000470e:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004710:	21848c13          	addi	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80004714:	21c48b93          	addi	s7,s1,540
    80004718:	a81d                	j	8000474e <pipewrite+0x70>
      release(&pi->lock);
    8000471a:	8526                	mv	a0,s1
    8000471c:	d4afc0ef          	jal	80000c66 <release>
      return -1;
    80004720:	597d                	li	s2,-1
    80004722:	7b02                	ld	s6,32(sp)
    80004724:	6be2                	ld	s7,24(sp)
    80004726:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004728:	854a                	mv	a0,s2
    8000472a:	60e6                	ld	ra,88(sp)
    8000472c:	6446                	ld	s0,80(sp)
    8000472e:	64a6                	ld	s1,72(sp)
    80004730:	6906                	ld	s2,64(sp)
    80004732:	79e2                	ld	s3,56(sp)
    80004734:	7a42                	ld	s4,48(sp)
    80004736:	7aa2                	ld	s5,40(sp)
    80004738:	6125                	addi	sp,sp,96
    8000473a:	8082                	ret
      wakeup(&pi->nread);
    8000473c:	8562                	mv	a0,s8
    8000473e:	977fd0ef          	jal	800020b4 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80004742:	85a6                	mv	a1,s1
    80004744:	855e                	mv	a0,s7
    80004746:	923fd0ef          	jal	80002068 <sleep>
  while(i < n){
    8000474a:	05495b63          	bge	s2,s4,800047a0 <pipewrite+0xc2>
    if(pi->readopen == 0 || killed(pr)){
    8000474e:	2204a783          	lw	a5,544(s1)
    80004752:	d7e1                	beqz	a5,8000471a <pipewrite+0x3c>
    80004754:	854e                	mv	a0,s3
    80004756:	b6ffd0ef          	jal	800022c4 <killed>
    8000475a:	f161                	bnez	a0,8000471a <pipewrite+0x3c>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    8000475c:	2184a783          	lw	a5,536(s1)
    80004760:	21c4a703          	lw	a4,540(s1)
    80004764:	2007879b          	addiw	a5,a5,512
    80004768:	fcf70ae3          	beq	a4,a5,8000473c <pipewrite+0x5e>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    8000476c:	4685                	li	a3,1
    8000476e:	01590633          	add	a2,s2,s5
    80004772:	faf40593          	addi	a1,s0,-81
    80004776:	0509b503          	ld	a0,80(s3)
    8000477a:	f51fc0ef          	jal	800016ca <copyin>
    8000477e:	03650e63          	beq	a0,s6,800047ba <pipewrite+0xdc>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004782:	21c4a783          	lw	a5,540(s1)
    80004786:	0017871b          	addiw	a4,a5,1
    8000478a:	20e4ae23          	sw	a4,540(s1)
    8000478e:	1ff7f793          	andi	a5,a5,511
    80004792:	97a6                	add	a5,a5,s1
    80004794:	faf44703          	lbu	a4,-81(s0)
    80004798:	00e78c23          	sb	a4,24(a5)
      i++;
    8000479c:	2905                	addiw	s2,s2,1
    8000479e:	b775                	j	8000474a <pipewrite+0x6c>
    800047a0:	7b02                	ld	s6,32(sp)
    800047a2:	6be2                	ld	s7,24(sp)
    800047a4:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    800047a6:	21848513          	addi	a0,s1,536
    800047aa:	90bfd0ef          	jal	800020b4 <wakeup>
  release(&pi->lock);
    800047ae:	8526                	mv	a0,s1
    800047b0:	cb6fc0ef          	jal	80000c66 <release>
  return i;
    800047b4:	bf95                	j	80004728 <pipewrite+0x4a>
  int i = 0;
    800047b6:	4901                	li	s2,0
    800047b8:	b7fd                	j	800047a6 <pipewrite+0xc8>
    800047ba:	7b02                	ld	s6,32(sp)
    800047bc:	6be2                	ld	s7,24(sp)
    800047be:	6c42                	ld	s8,16(sp)
    800047c0:	b7dd                	j	800047a6 <pipewrite+0xc8>

00000000800047c2 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    800047c2:	715d                	addi	sp,sp,-80
    800047c4:	e486                	sd	ra,72(sp)
    800047c6:	e0a2                	sd	s0,64(sp)
    800047c8:	fc26                	sd	s1,56(sp)
    800047ca:	f84a                	sd	s2,48(sp)
    800047cc:	f44e                	sd	s3,40(sp)
    800047ce:	f052                	sd	s4,32(sp)
    800047d0:	ec56                	sd	s5,24(sp)
    800047d2:	0880                	addi	s0,sp,80
    800047d4:	84aa                	mv	s1,a0
    800047d6:	892e                	mv	s2,a1
    800047d8:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    800047da:	8f8fd0ef          	jal	800018d2 <myproc>
    800047de:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    800047e0:	8526                	mv	a0,s1
    800047e2:	becfc0ef          	jal	80000bce <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800047e6:	2184a703          	lw	a4,536(s1)
    800047ea:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    800047ee:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800047f2:	02f71563          	bne	a4,a5,8000481c <piperead+0x5a>
    800047f6:	2244a783          	lw	a5,548(s1)
    800047fa:	cb85                	beqz	a5,8000482a <piperead+0x68>
    if(killed(pr)){
    800047fc:	8552                	mv	a0,s4
    800047fe:	ac7fd0ef          	jal	800022c4 <killed>
    80004802:	ed19                	bnez	a0,80004820 <piperead+0x5e>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004804:	85a6                	mv	a1,s1
    80004806:	854e                	mv	a0,s3
    80004808:	861fd0ef          	jal	80002068 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    8000480c:	2184a703          	lw	a4,536(s1)
    80004810:	21c4a783          	lw	a5,540(s1)
    80004814:	fef701e3          	beq	a4,a5,800047f6 <piperead+0x34>
    80004818:	e85a                	sd	s6,16(sp)
    8000481a:	a809                	j	8000482c <piperead+0x6a>
    8000481c:	e85a                	sd	s6,16(sp)
    8000481e:	a039                	j	8000482c <piperead+0x6a>
      release(&pi->lock);
    80004820:	8526                	mv	a0,s1
    80004822:	c44fc0ef          	jal	80000c66 <release>
      return -1;
    80004826:	59fd                	li	s3,-1
    80004828:	a8b1                	j	80004884 <piperead+0xc2>
    8000482a:	e85a                	sd	s6,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000482c:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    8000482e:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004830:	05505263          	blez	s5,80004874 <piperead+0xb2>
    if(pi->nread == pi->nwrite)
    80004834:	2184a783          	lw	a5,536(s1)
    80004838:	21c4a703          	lw	a4,540(s1)
    8000483c:	02f70c63          	beq	a4,a5,80004874 <piperead+0xb2>
    ch = pi->data[pi->nread++ % PIPESIZE];
    80004840:	0017871b          	addiw	a4,a5,1
    80004844:	20e4ac23          	sw	a4,536(s1)
    80004848:	1ff7f793          	andi	a5,a5,511
    8000484c:	97a6                	add	a5,a5,s1
    8000484e:	0187c783          	lbu	a5,24(a5)
    80004852:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004856:	4685                	li	a3,1
    80004858:	fbf40613          	addi	a2,s0,-65
    8000485c:	85ca                	mv	a1,s2
    8000485e:	050a3503          	ld	a0,80(s4)
    80004862:	d85fc0ef          	jal	800015e6 <copyout>
    80004866:	01650763          	beq	a0,s6,80004874 <piperead+0xb2>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000486a:	2985                	addiw	s3,s3,1
    8000486c:	0905                	addi	s2,s2,1
    8000486e:	fd3a93e3          	bne	s5,s3,80004834 <piperead+0x72>
    80004872:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80004874:	21c48513          	addi	a0,s1,540
    80004878:	83dfd0ef          	jal	800020b4 <wakeup>
  release(&pi->lock);
    8000487c:	8526                	mv	a0,s1
    8000487e:	be8fc0ef          	jal	80000c66 <release>
    80004882:	6b42                	ld	s6,16(sp)
  return i;
}
    80004884:	854e                	mv	a0,s3
    80004886:	60a6                	ld	ra,72(sp)
    80004888:	6406                	ld	s0,64(sp)
    8000488a:	74e2                	ld	s1,56(sp)
    8000488c:	7942                	ld	s2,48(sp)
    8000488e:	79a2                	ld	s3,40(sp)
    80004890:	7a02                	ld	s4,32(sp)
    80004892:	6ae2                	ld	s5,24(sp)
    80004894:	6161                	addi	sp,sp,80
    80004896:	8082                	ret

0000000080004898 <flags2perm>:

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    80004898:	1141                	addi	sp,sp,-16
    8000489a:	e422                	sd	s0,8(sp)
    8000489c:	0800                	addi	s0,sp,16
    8000489e:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    800048a0:	8905                	andi	a0,a0,1
    800048a2:	050e                	slli	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    800048a4:	8b89                	andi	a5,a5,2
    800048a6:	c399                	beqz	a5,800048ac <flags2perm+0x14>
      perm |= PTE_W;
    800048a8:	00456513          	ori	a0,a0,4
    return perm;
}
    800048ac:	6422                	ld	s0,8(sp)
    800048ae:	0141                	addi	sp,sp,16
    800048b0:	8082                	ret

00000000800048b2 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    800048b2:	df010113          	addi	sp,sp,-528
    800048b6:	20113423          	sd	ra,520(sp)
    800048ba:	20813023          	sd	s0,512(sp)
    800048be:	ffa6                	sd	s1,504(sp)
    800048c0:	fbca                	sd	s2,496(sp)
    800048c2:	0c00                	addi	s0,sp,528
    800048c4:	892a                	mv	s2,a0
    800048c6:	dea43c23          	sd	a0,-520(s0)
    800048ca:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    800048ce:	804fd0ef          	jal	800018d2 <myproc>
    800048d2:	84aa                	mv	s1,a0

  begin_op();
    800048d4:	dd4ff0ef          	jal	80003ea8 <begin_op>

  // Open the executable file.
  if((ip = namei(path)) == 0){
    800048d8:	854a                	mv	a0,s2
    800048da:	bfaff0ef          	jal	80003cd4 <namei>
    800048de:	c931                	beqz	a0,80004932 <kexec+0x80>
    800048e0:	f3d2                	sd	s4,480(sp)
    800048e2:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    800048e4:	bdbfe0ef          	jal	800034be <ilock>

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    800048e8:	04000713          	li	a4,64
    800048ec:	4681                	li	a3,0
    800048ee:	e5040613          	addi	a2,s0,-432
    800048f2:	4581                	li	a1,0
    800048f4:	8552                	mv	a0,s4
    800048f6:	f59fe0ef          	jal	8000384e <readi>
    800048fa:	04000793          	li	a5,64
    800048fe:	00f51a63          	bne	a0,a5,80004912 <kexec+0x60>
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    80004902:	e5042703          	lw	a4,-432(s0)
    80004906:	464c47b7          	lui	a5,0x464c4
    8000490a:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    8000490e:	02f70663          	beq	a4,a5,8000493a <kexec+0x88>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80004912:	8552                	mv	a0,s4
    80004914:	db5fe0ef          	jal	800036c8 <iunlockput>
    end_op();
    80004918:	dfaff0ef          	jal	80003f12 <end_op>
  }
  return -1;
    8000491c:	557d                	li	a0,-1
    8000491e:	7a1e                	ld	s4,480(sp)
}
    80004920:	20813083          	ld	ra,520(sp)
    80004924:	20013403          	ld	s0,512(sp)
    80004928:	74fe                	ld	s1,504(sp)
    8000492a:	795e                	ld	s2,496(sp)
    8000492c:	21010113          	addi	sp,sp,528
    80004930:	8082                	ret
    end_op();
    80004932:	de0ff0ef          	jal	80003f12 <end_op>
    return -1;
    80004936:	557d                	li	a0,-1
    80004938:	b7e5                	j	80004920 <kexec+0x6e>
    8000493a:	ebda                	sd	s6,464(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    8000493c:	8526                	mv	a0,s1
    8000493e:	950fd0ef          	jal	80001a8e <proc_pagetable>
    80004942:	8b2a                	mv	s6,a0
    80004944:	2c050b63          	beqz	a0,80004c1a <kexec+0x368>
    80004948:	f7ce                	sd	s3,488(sp)
    8000494a:	efd6                	sd	s5,472(sp)
    8000494c:	e7de                	sd	s7,456(sp)
    8000494e:	e3e2                	sd	s8,448(sp)
    80004950:	ff66                	sd	s9,440(sp)
    80004952:	fb6a                	sd	s10,432(sp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004954:	e7042d03          	lw	s10,-400(s0)
    80004958:	e8845783          	lhu	a5,-376(s0)
    8000495c:	12078963          	beqz	a5,80004a8e <kexec+0x1dc>
    80004960:	f76e                	sd	s11,424(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004962:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004964:	4d81                	li	s11,0
    if(ph.vaddr % PGSIZE != 0)
    80004966:	6c85                	lui	s9,0x1
    80004968:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    8000496c:	def43823          	sd	a5,-528(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    80004970:	6a85                	lui	s5,0x1
    80004972:	a085                	j	800049d2 <kexec+0x120>
      panic("loadseg: address should exist");
    80004974:	00003517          	auipc	a0,0x3
    80004978:	c7c50513          	addi	a0,a0,-900 # 800075f0 <etext+0x5f0>
    8000497c:	e65fb0ef          	jal	800007e0 <panic>
    if(sz - i < PGSIZE)
    80004980:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    80004982:	8726                	mv	a4,s1
    80004984:	012c06bb          	addw	a3,s8,s2
    80004988:	4581                	li	a1,0
    8000498a:	8552                	mv	a0,s4
    8000498c:	ec3fe0ef          	jal	8000384e <readi>
    80004990:	2501                	sext.w	a0,a0
    80004992:	24a49a63          	bne	s1,a0,80004be6 <kexec+0x334>
  for(i = 0; i < sz; i += PGSIZE){
    80004996:	012a893b          	addw	s2,s5,s2
    8000499a:	03397363          	bgeu	s2,s3,800049c0 <kexec+0x10e>
    pa = walkaddr(pagetable, va + i);
    8000499e:	02091593          	slli	a1,s2,0x20
    800049a2:	9181                	srli	a1,a1,0x20
    800049a4:	95de                	add	a1,a1,s7
    800049a6:	855a                	mv	a0,s6
    800049a8:	e0cfc0ef          	jal	80000fb4 <walkaddr>
    800049ac:	862a                	mv	a2,a0
    if(pa == 0)
    800049ae:	d179                	beqz	a0,80004974 <kexec+0xc2>
    if(sz - i < PGSIZE)
    800049b0:	412984bb          	subw	s1,s3,s2
    800049b4:	0004879b          	sext.w	a5,s1
    800049b8:	fcfcf4e3          	bgeu	s9,a5,80004980 <kexec+0xce>
    800049bc:	84d6                	mv	s1,s5
    800049be:	b7c9                	j	80004980 <kexec+0xce>
    sz = sz1;
    800049c0:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800049c4:	2d85                	addiw	s11,s11,1
    800049c6:	038d0d1b          	addiw	s10,s10,56 # 1038 <_entry-0x7fffefc8>
    800049ca:	e8845783          	lhu	a5,-376(s0)
    800049ce:	08fdd063          	bge	s11,a5,80004a4e <kexec+0x19c>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    800049d2:	2d01                	sext.w	s10,s10
    800049d4:	03800713          	li	a4,56
    800049d8:	86ea                	mv	a3,s10
    800049da:	e1840613          	addi	a2,s0,-488
    800049de:	4581                	li	a1,0
    800049e0:	8552                	mv	a0,s4
    800049e2:	e6dfe0ef          	jal	8000384e <readi>
    800049e6:	03800793          	li	a5,56
    800049ea:	1cf51663          	bne	a0,a5,80004bb6 <kexec+0x304>
    if(ph.type != ELF_PROG_LOAD)
    800049ee:	e1842783          	lw	a5,-488(s0)
    800049f2:	4705                	li	a4,1
    800049f4:	fce798e3          	bne	a5,a4,800049c4 <kexec+0x112>
    if(ph.memsz < ph.filesz)
    800049f8:	e4043483          	ld	s1,-448(s0)
    800049fc:	e3843783          	ld	a5,-456(s0)
    80004a00:	1af4ef63          	bltu	s1,a5,80004bbe <kexec+0x30c>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80004a04:	e2843783          	ld	a5,-472(s0)
    80004a08:	94be                	add	s1,s1,a5
    80004a0a:	1af4ee63          	bltu	s1,a5,80004bc6 <kexec+0x314>
    if(ph.vaddr % PGSIZE != 0)
    80004a0e:	df043703          	ld	a4,-528(s0)
    80004a12:	8ff9                	and	a5,a5,a4
    80004a14:	1a079d63          	bnez	a5,80004bce <kexec+0x31c>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80004a18:	e1c42503          	lw	a0,-484(s0)
    80004a1c:	e7dff0ef          	jal	80004898 <flags2perm>
    80004a20:	86aa                	mv	a3,a0
    80004a22:	8626                	mv	a2,s1
    80004a24:	85ca                	mv	a1,s2
    80004a26:	855a                	mv	a0,s6
    80004a28:	865fc0ef          	jal	8000128c <uvmalloc>
    80004a2c:	e0a43423          	sd	a0,-504(s0)
    80004a30:	1a050363          	beqz	a0,80004bd6 <kexec+0x324>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004a34:	e2843b83          	ld	s7,-472(s0)
    80004a38:	e2042c03          	lw	s8,-480(s0)
    80004a3c:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80004a40:	00098463          	beqz	s3,80004a48 <kexec+0x196>
    80004a44:	4901                	li	s2,0
    80004a46:	bfa1                	j	8000499e <kexec+0xec>
    sz = sz1;
    80004a48:	e0843903          	ld	s2,-504(s0)
    80004a4c:	bfa5                	j	800049c4 <kexec+0x112>
    80004a4e:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80004a50:	8552                	mv	a0,s4
    80004a52:	c77fe0ef          	jal	800036c8 <iunlockput>
  end_op();
    80004a56:	cbcff0ef          	jal	80003f12 <end_op>
  p = myproc();
    80004a5a:	e79fc0ef          	jal	800018d2 <myproc>
    80004a5e:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80004a60:	04853c83          	ld	s9,72(a0)
  sz = PGROUNDUP(sz);
    80004a64:	6985                	lui	s3,0x1
    80004a66:	19fd                	addi	s3,s3,-1 # fff <_entry-0x7ffff001>
    80004a68:	99ca                	add	s3,s3,s2
    80004a6a:	77fd                	lui	a5,0xfffff
    80004a6c:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    80004a70:	4691                	li	a3,4
    80004a72:	6609                	lui	a2,0x2
    80004a74:	964e                	add	a2,a2,s3
    80004a76:	85ce                	mv	a1,s3
    80004a78:	855a                	mv	a0,s6
    80004a7a:	813fc0ef          	jal	8000128c <uvmalloc>
    80004a7e:	892a                	mv	s2,a0
    80004a80:	e0a43423          	sd	a0,-504(s0)
    80004a84:	e519                	bnez	a0,80004a92 <kexec+0x1e0>
  if(pagetable)
    80004a86:	e1343423          	sd	s3,-504(s0)
    80004a8a:	4a01                	li	s4,0
    80004a8c:	aab1                	j	80004be8 <kexec+0x336>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004a8e:	4901                	li	s2,0
    80004a90:	b7c1                	j	80004a50 <kexec+0x19e>
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
    80004a92:	75f9                	lui	a1,0xffffe
    80004a94:	95aa                	add	a1,a1,a0
    80004a96:	855a                	mv	a0,s6
    80004a98:	9cbfc0ef          	jal	80001462 <uvmclear>
  stackbase = sp - USERSTACK*PGSIZE;
    80004a9c:	7bfd                	lui	s7,0xfffff
    80004a9e:	9bca                	add	s7,s7,s2
  for(argc = 0; argv[argc]; argc++) {
    80004aa0:	e0043783          	ld	a5,-512(s0)
    80004aa4:	6388                	ld	a0,0(a5)
    80004aa6:	cd39                	beqz	a0,80004b04 <kexec+0x252>
    80004aa8:	e9040993          	addi	s3,s0,-368
    80004aac:	f9040c13          	addi	s8,s0,-112
    80004ab0:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    80004ab2:	b60fc0ef          	jal	80000e12 <strlen>
    80004ab6:	0015079b          	addiw	a5,a0,1
    80004aba:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004abe:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    80004ac2:	11796e63          	bltu	s2,s7,80004bde <kexec+0x32c>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004ac6:	e0043d03          	ld	s10,-512(s0)
    80004aca:	000d3a03          	ld	s4,0(s10)
    80004ace:	8552                	mv	a0,s4
    80004ad0:	b42fc0ef          	jal	80000e12 <strlen>
    80004ad4:	0015069b          	addiw	a3,a0,1
    80004ad8:	8652                	mv	a2,s4
    80004ada:	85ca                	mv	a1,s2
    80004adc:	855a                	mv	a0,s6
    80004ade:	b09fc0ef          	jal	800015e6 <copyout>
    80004ae2:	10054063          	bltz	a0,80004be2 <kexec+0x330>
    ustack[argc] = sp;
    80004ae6:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80004aea:	0485                	addi	s1,s1,1
    80004aec:	008d0793          	addi	a5,s10,8
    80004af0:	e0f43023          	sd	a5,-512(s0)
    80004af4:	008d3503          	ld	a0,8(s10)
    80004af8:	c909                	beqz	a0,80004b0a <kexec+0x258>
    if(argc >= MAXARG)
    80004afa:	09a1                	addi	s3,s3,8
    80004afc:	fb899be3          	bne	s3,s8,80004ab2 <kexec+0x200>
  ip = 0;
    80004b00:	4a01                	li	s4,0
    80004b02:	a0dd                	j	80004be8 <kexec+0x336>
  sp = sz;
    80004b04:	e0843903          	ld	s2,-504(s0)
  for(argc = 0; argv[argc]; argc++) {
    80004b08:	4481                	li	s1,0
  ustack[argc] = 0;
    80004b0a:	00349793          	slli	a5,s1,0x3
    80004b0e:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffdab10>
    80004b12:	97a2                	add	a5,a5,s0
    80004b14:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80004b18:	00148693          	addi	a3,s1,1
    80004b1c:	068e                	slli	a3,a3,0x3
    80004b1e:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80004b22:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    80004b26:	e0843983          	ld	s3,-504(s0)
  if(sp < stackbase)
    80004b2a:	f5796ee3          	bltu	s2,s7,80004a86 <kexec+0x1d4>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80004b2e:	e9040613          	addi	a2,s0,-368
    80004b32:	85ca                	mv	a1,s2
    80004b34:	855a                	mv	a0,s6
    80004b36:	ab1fc0ef          	jal	800015e6 <copyout>
    80004b3a:	0e054263          	bltz	a0,80004c1e <kexec+0x36c>
  p->trapframe->a1 = sp;
    80004b3e:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    80004b42:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    80004b46:	df843783          	ld	a5,-520(s0)
    80004b4a:	0007c703          	lbu	a4,0(a5)
    80004b4e:	cf11                	beqz	a4,80004b6a <kexec+0x2b8>
    80004b50:	0785                	addi	a5,a5,1
    if(*s == '/')
    80004b52:	02f00693          	li	a3,47
    80004b56:	a039                	j	80004b64 <kexec+0x2b2>
      last = s+1;
    80004b58:	def43c23          	sd	a5,-520(s0)
  for(last=s=path; *s; s++)
    80004b5c:	0785                	addi	a5,a5,1
    80004b5e:	fff7c703          	lbu	a4,-1(a5)
    80004b62:	c701                	beqz	a4,80004b6a <kexec+0x2b8>
    if(*s == '/')
    80004b64:	fed71ce3          	bne	a4,a3,80004b5c <kexec+0x2aa>
    80004b68:	bfc5                	j	80004b58 <kexec+0x2a6>
  safestrcpy(p->name, last, sizeof(p->name));
    80004b6a:	4641                	li	a2,16
    80004b6c:	df843583          	ld	a1,-520(s0)
    80004b70:	158a8513          	addi	a0,s5,344
    80004b74:	a6cfc0ef          	jal	80000de0 <safestrcpy>
  oldpagetable = p->pagetable;
    80004b78:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    80004b7c:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    80004b80:	e0843783          	ld	a5,-504(s0)
    80004b84:	04fab423          	sd	a5,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    80004b88:	058ab783          	ld	a5,88(s5)
    80004b8c:	e6843703          	ld	a4,-408(s0)
    80004b90:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80004b92:	058ab783          	ld	a5,88(s5)
    80004b96:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004b9a:	85e6                	mv	a1,s9
    80004b9c:	f77fc0ef          	jal	80001b12 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004ba0:	0004851b          	sext.w	a0,s1
    80004ba4:	79be                	ld	s3,488(sp)
    80004ba6:	7a1e                	ld	s4,480(sp)
    80004ba8:	6afe                	ld	s5,472(sp)
    80004baa:	6b5e                	ld	s6,464(sp)
    80004bac:	6bbe                	ld	s7,456(sp)
    80004bae:	6c1e                	ld	s8,448(sp)
    80004bb0:	7cfa                	ld	s9,440(sp)
    80004bb2:	7d5a                	ld	s10,432(sp)
    80004bb4:	b3b5                	j	80004920 <kexec+0x6e>
    80004bb6:	e1243423          	sd	s2,-504(s0)
    80004bba:	7dba                	ld	s11,424(sp)
    80004bbc:	a035                	j	80004be8 <kexec+0x336>
    80004bbe:	e1243423          	sd	s2,-504(s0)
    80004bc2:	7dba                	ld	s11,424(sp)
    80004bc4:	a015                	j	80004be8 <kexec+0x336>
    80004bc6:	e1243423          	sd	s2,-504(s0)
    80004bca:	7dba                	ld	s11,424(sp)
    80004bcc:	a831                	j	80004be8 <kexec+0x336>
    80004bce:	e1243423          	sd	s2,-504(s0)
    80004bd2:	7dba                	ld	s11,424(sp)
    80004bd4:	a811                	j	80004be8 <kexec+0x336>
    80004bd6:	e1243423          	sd	s2,-504(s0)
    80004bda:	7dba                	ld	s11,424(sp)
    80004bdc:	a031                	j	80004be8 <kexec+0x336>
  ip = 0;
    80004bde:	4a01                	li	s4,0
    80004be0:	a021                	j	80004be8 <kexec+0x336>
    80004be2:	4a01                	li	s4,0
  if(pagetable)
    80004be4:	a011                	j	80004be8 <kexec+0x336>
    80004be6:	7dba                	ld	s11,424(sp)
    proc_freepagetable(pagetable, sz);
    80004be8:	e0843583          	ld	a1,-504(s0)
    80004bec:	855a                	mv	a0,s6
    80004bee:	f25fc0ef          	jal	80001b12 <proc_freepagetable>
  return -1;
    80004bf2:	557d                	li	a0,-1
  if(ip){
    80004bf4:	000a1b63          	bnez	s4,80004c0a <kexec+0x358>
    80004bf8:	79be                	ld	s3,488(sp)
    80004bfa:	7a1e                	ld	s4,480(sp)
    80004bfc:	6afe                	ld	s5,472(sp)
    80004bfe:	6b5e                	ld	s6,464(sp)
    80004c00:	6bbe                	ld	s7,456(sp)
    80004c02:	6c1e                	ld	s8,448(sp)
    80004c04:	7cfa                	ld	s9,440(sp)
    80004c06:	7d5a                	ld	s10,432(sp)
    80004c08:	bb21                	j	80004920 <kexec+0x6e>
    80004c0a:	79be                	ld	s3,488(sp)
    80004c0c:	6afe                	ld	s5,472(sp)
    80004c0e:	6b5e                	ld	s6,464(sp)
    80004c10:	6bbe                	ld	s7,456(sp)
    80004c12:	6c1e                	ld	s8,448(sp)
    80004c14:	7cfa                	ld	s9,440(sp)
    80004c16:	7d5a                	ld	s10,432(sp)
    80004c18:	b9ed                	j	80004912 <kexec+0x60>
    80004c1a:	6b5e                	ld	s6,464(sp)
    80004c1c:	b9dd                	j	80004912 <kexec+0x60>
  sz = sz1;
    80004c1e:	e0843983          	ld	s3,-504(s0)
    80004c22:	b595                	j	80004a86 <kexec+0x1d4>

0000000080004c24 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004c24:	7179                	addi	sp,sp,-48
    80004c26:	f406                	sd	ra,40(sp)
    80004c28:	f022                	sd	s0,32(sp)
    80004c2a:	ec26                	sd	s1,24(sp)
    80004c2c:	e84a                	sd	s2,16(sp)
    80004c2e:	1800                	addi	s0,sp,48
    80004c30:	892e                	mv	s2,a1
    80004c32:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004c34:	fdc40593          	addi	a1,s0,-36
    80004c38:	e5bfd0ef          	jal	80002a92 <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80004c3c:	fdc42703          	lw	a4,-36(s0)
    80004c40:	47bd                	li	a5,15
    80004c42:	02e7e963          	bltu	a5,a4,80004c74 <argfd+0x50>
    80004c46:	c8dfc0ef          	jal	800018d2 <myproc>
    80004c4a:	fdc42703          	lw	a4,-36(s0)
    80004c4e:	01a70793          	addi	a5,a4,26
    80004c52:	078e                	slli	a5,a5,0x3
    80004c54:	953e                	add	a0,a0,a5
    80004c56:	611c                	ld	a5,0(a0)
    80004c58:	c385                	beqz	a5,80004c78 <argfd+0x54>
    return -1;
  if(pfd)
    80004c5a:	00090463          	beqz	s2,80004c62 <argfd+0x3e>
    *pfd = fd;
    80004c5e:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80004c62:	4501                	li	a0,0
  if(pf)
    80004c64:	c091                	beqz	s1,80004c68 <argfd+0x44>
    *pf = f;
    80004c66:	e09c                	sd	a5,0(s1)
}
    80004c68:	70a2                	ld	ra,40(sp)
    80004c6a:	7402                	ld	s0,32(sp)
    80004c6c:	64e2                	ld	s1,24(sp)
    80004c6e:	6942                	ld	s2,16(sp)
    80004c70:	6145                	addi	sp,sp,48
    80004c72:	8082                	ret
    return -1;
    80004c74:	557d                	li	a0,-1
    80004c76:	bfcd                	j	80004c68 <argfd+0x44>
    80004c78:	557d                	li	a0,-1
    80004c7a:	b7fd                	j	80004c68 <argfd+0x44>

0000000080004c7c <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004c7c:	1101                	addi	sp,sp,-32
    80004c7e:	ec06                	sd	ra,24(sp)
    80004c80:	e822                	sd	s0,16(sp)
    80004c82:	e426                	sd	s1,8(sp)
    80004c84:	1000                	addi	s0,sp,32
    80004c86:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004c88:	c4bfc0ef          	jal	800018d2 <myproc>
    80004c8c:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80004c8e:	0d050793          	addi	a5,a0,208
    80004c92:	4501                	li	a0,0
    80004c94:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80004c96:	6398                	ld	a4,0(a5)
    80004c98:	cb19                	beqz	a4,80004cae <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80004c9a:	2505                	addiw	a0,a0,1
    80004c9c:	07a1                	addi	a5,a5,8
    80004c9e:	fed51ce3          	bne	a0,a3,80004c96 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004ca2:	557d                	li	a0,-1
}
    80004ca4:	60e2                	ld	ra,24(sp)
    80004ca6:	6442                	ld	s0,16(sp)
    80004ca8:	64a2                	ld	s1,8(sp)
    80004caa:	6105                	addi	sp,sp,32
    80004cac:	8082                	ret
      p->ofile[fd] = f;
    80004cae:	01a50793          	addi	a5,a0,26
    80004cb2:	078e                	slli	a5,a5,0x3
    80004cb4:	963e                	add	a2,a2,a5
    80004cb6:	e204                	sd	s1,0(a2)
      return fd;
    80004cb8:	b7f5                	j	80004ca4 <fdalloc+0x28>

0000000080004cba <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80004cba:	715d                	addi	sp,sp,-80
    80004cbc:	e486                	sd	ra,72(sp)
    80004cbe:	e0a2                	sd	s0,64(sp)
    80004cc0:	fc26                	sd	s1,56(sp)
    80004cc2:	f84a                	sd	s2,48(sp)
    80004cc4:	f44e                	sd	s3,40(sp)
    80004cc6:	ec56                	sd	s5,24(sp)
    80004cc8:	e85a                	sd	s6,16(sp)
    80004cca:	0880                	addi	s0,sp,80
    80004ccc:	8b2e                	mv	s6,a1
    80004cce:	89b2                	mv	s3,a2
    80004cd0:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80004cd2:	fb040593          	addi	a1,s0,-80
    80004cd6:	818ff0ef          	jal	80003cee <nameiparent>
    80004cda:	84aa                	mv	s1,a0
    80004cdc:	10050a63          	beqz	a0,80004df0 <create+0x136>
    return 0;

  ilock(dp);
    80004ce0:	fdefe0ef          	jal	800034be <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80004ce4:	4601                	li	a2,0
    80004ce6:	fb040593          	addi	a1,s0,-80
    80004cea:	8526                	mv	a0,s1
    80004cec:	d83fe0ef          	jal	80003a6e <dirlookup>
    80004cf0:	8aaa                	mv	s5,a0
    80004cf2:	c129                	beqz	a0,80004d34 <create+0x7a>
    iunlockput(dp);
    80004cf4:	8526                	mv	a0,s1
    80004cf6:	9d3fe0ef          	jal	800036c8 <iunlockput>
    ilock(ip);
    80004cfa:	8556                	mv	a0,s5
    80004cfc:	fc2fe0ef          	jal	800034be <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004d00:	4789                	li	a5,2
    80004d02:	02fb1463          	bne	s6,a5,80004d2a <create+0x70>
    80004d06:	044ad783          	lhu	a5,68(s5)
    80004d0a:	37f9                	addiw	a5,a5,-2
    80004d0c:	17c2                	slli	a5,a5,0x30
    80004d0e:	93c1                	srli	a5,a5,0x30
    80004d10:	4705                	li	a4,1
    80004d12:	00f76c63          	bltu	a4,a5,80004d2a <create+0x70>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004d16:	8556                	mv	a0,s5
    80004d18:	60a6                	ld	ra,72(sp)
    80004d1a:	6406                	ld	s0,64(sp)
    80004d1c:	74e2                	ld	s1,56(sp)
    80004d1e:	7942                	ld	s2,48(sp)
    80004d20:	79a2                	ld	s3,40(sp)
    80004d22:	6ae2                	ld	s5,24(sp)
    80004d24:	6b42                	ld	s6,16(sp)
    80004d26:	6161                	addi	sp,sp,80
    80004d28:	8082                	ret
    iunlockput(ip);
    80004d2a:	8556                	mv	a0,s5
    80004d2c:	99dfe0ef          	jal	800036c8 <iunlockput>
    return 0;
    80004d30:	4a81                	li	s5,0
    80004d32:	b7d5                	j	80004d16 <create+0x5c>
    80004d34:	f052                	sd	s4,32(sp)
  if((ip = ialloc(dp->dev, type)) == 0){
    80004d36:	85da                	mv	a1,s6
    80004d38:	4088                	lw	a0,0(s1)
    80004d3a:	e14fe0ef          	jal	8000334e <ialloc>
    80004d3e:	8a2a                	mv	s4,a0
    80004d40:	cd15                	beqz	a0,80004d7c <create+0xc2>
  ilock(ip);
    80004d42:	f7cfe0ef          	jal	800034be <ilock>
  ip->major = major;
    80004d46:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    80004d4a:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    80004d4e:	4905                	li	s2,1
    80004d50:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    80004d54:	8552                	mv	a0,s4
    80004d56:	eb4fe0ef          	jal	8000340a <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80004d5a:	032b0763          	beq	s6,s2,80004d88 <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    80004d5e:	004a2603          	lw	a2,4(s4)
    80004d62:	fb040593          	addi	a1,s0,-80
    80004d66:	8526                	mv	a0,s1
    80004d68:	ed3fe0ef          	jal	80003c3a <dirlink>
    80004d6c:	06054563          	bltz	a0,80004dd6 <create+0x11c>
  iunlockput(dp);
    80004d70:	8526                	mv	a0,s1
    80004d72:	957fe0ef          	jal	800036c8 <iunlockput>
  return ip;
    80004d76:	8ad2                	mv	s5,s4
    80004d78:	7a02                	ld	s4,32(sp)
    80004d7a:	bf71                	j	80004d16 <create+0x5c>
    iunlockput(dp);
    80004d7c:	8526                	mv	a0,s1
    80004d7e:	94bfe0ef          	jal	800036c8 <iunlockput>
    return 0;
    80004d82:	8ad2                	mv	s5,s4
    80004d84:	7a02                	ld	s4,32(sp)
    80004d86:	bf41                	j	80004d16 <create+0x5c>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004d88:	004a2603          	lw	a2,4(s4)
    80004d8c:	00003597          	auipc	a1,0x3
    80004d90:	88458593          	addi	a1,a1,-1916 # 80007610 <etext+0x610>
    80004d94:	8552                	mv	a0,s4
    80004d96:	ea5fe0ef          	jal	80003c3a <dirlink>
    80004d9a:	02054e63          	bltz	a0,80004dd6 <create+0x11c>
    80004d9e:	40d0                	lw	a2,4(s1)
    80004da0:	00003597          	auipc	a1,0x3
    80004da4:	87858593          	addi	a1,a1,-1928 # 80007618 <etext+0x618>
    80004da8:	8552                	mv	a0,s4
    80004daa:	e91fe0ef          	jal	80003c3a <dirlink>
    80004dae:	02054463          	bltz	a0,80004dd6 <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    80004db2:	004a2603          	lw	a2,4(s4)
    80004db6:	fb040593          	addi	a1,s0,-80
    80004dba:	8526                	mv	a0,s1
    80004dbc:	e7ffe0ef          	jal	80003c3a <dirlink>
    80004dc0:	00054b63          	bltz	a0,80004dd6 <create+0x11c>
    dp->nlink++;  // for ".."
    80004dc4:	04a4d783          	lhu	a5,74(s1)
    80004dc8:	2785                	addiw	a5,a5,1
    80004dca:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004dce:	8526                	mv	a0,s1
    80004dd0:	e3afe0ef          	jal	8000340a <iupdate>
    80004dd4:	bf71                	j	80004d70 <create+0xb6>
  ip->nlink = 0;
    80004dd6:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    80004dda:	8552                	mv	a0,s4
    80004ddc:	e2efe0ef          	jal	8000340a <iupdate>
  iunlockput(ip);
    80004de0:	8552                	mv	a0,s4
    80004de2:	8e7fe0ef          	jal	800036c8 <iunlockput>
  iunlockput(dp);
    80004de6:	8526                	mv	a0,s1
    80004de8:	8e1fe0ef          	jal	800036c8 <iunlockput>
  return 0;
    80004dec:	7a02                	ld	s4,32(sp)
    80004dee:	b725                	j	80004d16 <create+0x5c>
    return 0;
    80004df0:	8aaa                	mv	s5,a0
    80004df2:	b715                	j	80004d16 <create+0x5c>

0000000080004df4 <sys_dup>:
{
    80004df4:	7179                	addi	sp,sp,-48
    80004df6:	f406                	sd	ra,40(sp)
    80004df8:	f022                	sd	s0,32(sp)
    80004dfa:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80004dfc:	fd840613          	addi	a2,s0,-40
    80004e00:	4581                	li	a1,0
    80004e02:	4501                	li	a0,0
    80004e04:	e21ff0ef          	jal	80004c24 <argfd>
    return -1;
    80004e08:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80004e0a:	02054363          	bltz	a0,80004e30 <sys_dup+0x3c>
    80004e0e:	ec26                	sd	s1,24(sp)
    80004e10:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80004e12:	fd843903          	ld	s2,-40(s0)
    80004e16:	854a                	mv	a0,s2
    80004e18:	e65ff0ef          	jal	80004c7c <fdalloc>
    80004e1c:	84aa                	mv	s1,a0
    return -1;
    80004e1e:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80004e20:	00054d63          	bltz	a0,80004e3a <sys_dup+0x46>
  filedup(f);
    80004e24:	854a                	mv	a0,s2
    80004e26:	c48ff0ef          	jal	8000426e <filedup>
  return fd;
    80004e2a:	87a6                	mv	a5,s1
    80004e2c:	64e2                	ld	s1,24(sp)
    80004e2e:	6942                	ld	s2,16(sp)
}
    80004e30:	853e                	mv	a0,a5
    80004e32:	70a2                	ld	ra,40(sp)
    80004e34:	7402                	ld	s0,32(sp)
    80004e36:	6145                	addi	sp,sp,48
    80004e38:	8082                	ret
    80004e3a:	64e2                	ld	s1,24(sp)
    80004e3c:	6942                	ld	s2,16(sp)
    80004e3e:	bfcd                	j	80004e30 <sys_dup+0x3c>

0000000080004e40 <sys_read>:
{
    80004e40:	7139                	addi	sp,sp,-64
    80004e42:	fc06                	sd	ra,56(sp)
    80004e44:	f822                	sd	s0,48(sp)
    80004e46:	0080                	addi	s0,sp,64
  argaddr(1, &p);
    80004e48:	fc840593          	addi	a1,s0,-56
    80004e4c:	4505                	li	a0,1
    80004e4e:	c61fd0ef          	jal	80002aae <argaddr>
  argint(2, &n);
    80004e52:	fd440593          	addi	a1,s0,-44
    80004e56:	4509                	li	a0,2
    80004e58:	c3bfd0ef          	jal	80002a92 <argint>
  if(argfd(0, 0, &f) < 0)
    80004e5c:	fd840613          	addi	a2,s0,-40
    80004e60:	4581                	li	a1,0
    80004e62:	4501                	li	a0,0
    80004e64:	dc1ff0ef          	jal	80004c24 <argfd>
    80004e68:	87aa                	mv	a5,a0
    return -1;
    80004e6a:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004e6c:	0207c063          	bltz	a5,80004e8c <sys_read+0x4c>
    80004e70:	f426                	sd	s1,40(sp)
  result = fileread(f, p, n);
    80004e72:	fd442603          	lw	a2,-44(s0)
    80004e76:	fc843583          	ld	a1,-56(s0)
    80004e7a:	fd843503          	ld	a0,-40(s0)
    80004e7e:	d56ff0ef          	jal	800043d4 <fileread>
    80004e82:	84aa                	mv	s1,a0
  if(result > 0)
    80004e84:	00a04863          	bgtz	a0,80004e94 <sys_read+0x54>
  return result;
    80004e88:	8526                	mv	a0,s1
    80004e8a:	74a2                	ld	s1,40(sp)
}
    80004e8c:	70e2                	ld	ra,56(sp)
    80004e8e:	7442                	ld	s0,48(sp)
    80004e90:	6121                	addi	sp,sp,64
    80004e92:	8082                	ret
    add_read_bytes(result);
    80004e94:	b33fd0ef          	jal	800029c6 <add_read_bytes>
    80004e98:	bfc5                	j	80004e88 <sys_read+0x48>

0000000080004e9a <sys_write>:
{
    80004e9a:	7179                	addi	sp,sp,-48
    80004e9c:	f406                	sd	ra,40(sp)
    80004e9e:	f022                	sd	s0,32(sp)
    80004ea0:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004ea2:	fd840593          	addi	a1,s0,-40
    80004ea6:	4505                	li	a0,1
    80004ea8:	c07fd0ef          	jal	80002aae <argaddr>
  argint(2, &n);
    80004eac:	fe440593          	addi	a1,s0,-28
    80004eb0:	4509                	li	a0,2
    80004eb2:	be1fd0ef          	jal	80002a92 <argint>
  if(argfd(0, 0, &f) < 0)
    80004eb6:	fe840613          	addi	a2,s0,-24
    80004eba:	4581                	li	a1,0
    80004ebc:	4501                	li	a0,0
    80004ebe:	d67ff0ef          	jal	80004c24 <argfd>
    80004ec2:	87aa                	mv	a5,a0
    return -1;
    80004ec4:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004ec6:	0007ca63          	bltz	a5,80004eda <sys_write+0x40>
  return filewrite(f, p, n);
    80004eca:	fe442603          	lw	a2,-28(s0)
    80004ece:	fd843583          	ld	a1,-40(s0)
    80004ed2:	fe843503          	ld	a0,-24(s0)
    80004ed6:	dbcff0ef          	jal	80004492 <filewrite>
}
    80004eda:	70a2                	ld	ra,40(sp)
    80004edc:	7402                	ld	s0,32(sp)
    80004ede:	6145                	addi	sp,sp,48
    80004ee0:	8082                	ret

0000000080004ee2 <sys_close>:
{
    80004ee2:	1101                	addi	sp,sp,-32
    80004ee4:	ec06                	sd	ra,24(sp)
    80004ee6:	e822                	sd	s0,16(sp)
    80004ee8:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80004eea:	fe040613          	addi	a2,s0,-32
    80004eee:	fec40593          	addi	a1,s0,-20
    80004ef2:	4501                	li	a0,0
    80004ef4:	d31ff0ef          	jal	80004c24 <argfd>
    return -1;
    80004ef8:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80004efa:	02054063          	bltz	a0,80004f1a <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80004efe:	9d5fc0ef          	jal	800018d2 <myproc>
    80004f02:	fec42783          	lw	a5,-20(s0)
    80004f06:	07e9                	addi	a5,a5,26
    80004f08:	078e                	slli	a5,a5,0x3
    80004f0a:	953e                	add	a0,a0,a5
    80004f0c:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004f10:	fe043503          	ld	a0,-32(s0)
    80004f14:	ba0ff0ef          	jal	800042b4 <fileclose>
  return 0;
    80004f18:	4781                	li	a5,0
}
    80004f1a:	853e                	mv	a0,a5
    80004f1c:	60e2                	ld	ra,24(sp)
    80004f1e:	6442                	ld	s0,16(sp)
    80004f20:	6105                	addi	sp,sp,32
    80004f22:	8082                	ret

0000000080004f24 <sys_fstat>:
{
    80004f24:	1101                	addi	sp,sp,-32
    80004f26:	ec06                	sd	ra,24(sp)
    80004f28:	e822                	sd	s0,16(sp)
    80004f2a:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004f2c:	fe040593          	addi	a1,s0,-32
    80004f30:	4505                	li	a0,1
    80004f32:	b7dfd0ef          	jal	80002aae <argaddr>
  if(argfd(0, 0, &f) < 0)
    80004f36:	fe840613          	addi	a2,s0,-24
    80004f3a:	4581                	li	a1,0
    80004f3c:	4501                	li	a0,0
    80004f3e:	ce7ff0ef          	jal	80004c24 <argfd>
    80004f42:	87aa                	mv	a5,a0
    return -1;
    80004f44:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004f46:	0007c863          	bltz	a5,80004f56 <sys_fstat+0x32>
  return filestat(f, st);
    80004f4a:	fe043583          	ld	a1,-32(s0)
    80004f4e:	fe843503          	ld	a0,-24(s0)
    80004f52:	c24ff0ef          	jal	80004376 <filestat>
}
    80004f56:	60e2                	ld	ra,24(sp)
    80004f58:	6442                	ld	s0,16(sp)
    80004f5a:	6105                	addi	sp,sp,32
    80004f5c:	8082                	ret

0000000080004f5e <sys_link>:
{
    80004f5e:	7169                	addi	sp,sp,-304
    80004f60:	f606                	sd	ra,296(sp)
    80004f62:	f222                	sd	s0,288(sp)
    80004f64:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004f66:	08000613          	li	a2,128
    80004f6a:	ed040593          	addi	a1,s0,-304
    80004f6e:	4501                	li	a0,0
    80004f70:	b5bfd0ef          	jal	80002aca <argstr>
    return -1;
    80004f74:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004f76:	0c054e63          	bltz	a0,80005052 <sys_link+0xf4>
    80004f7a:	08000613          	li	a2,128
    80004f7e:	f5040593          	addi	a1,s0,-176
    80004f82:	4505                	li	a0,1
    80004f84:	b47fd0ef          	jal	80002aca <argstr>
    return -1;
    80004f88:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004f8a:	0c054463          	bltz	a0,80005052 <sys_link+0xf4>
    80004f8e:	ee26                	sd	s1,280(sp)
  begin_op();
    80004f90:	f19fe0ef          	jal	80003ea8 <begin_op>
  if((ip = namei(old)) == 0){
    80004f94:	ed040513          	addi	a0,s0,-304
    80004f98:	d3dfe0ef          	jal	80003cd4 <namei>
    80004f9c:	84aa                	mv	s1,a0
    80004f9e:	c53d                	beqz	a0,8000500c <sys_link+0xae>
  ilock(ip);
    80004fa0:	d1efe0ef          	jal	800034be <ilock>
  if(ip->type == T_DIR){
    80004fa4:	04449703          	lh	a4,68(s1)
    80004fa8:	4785                	li	a5,1
    80004faa:	06f70663          	beq	a4,a5,80005016 <sys_link+0xb8>
    80004fae:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80004fb0:	04a4d783          	lhu	a5,74(s1)
    80004fb4:	2785                	addiw	a5,a5,1
    80004fb6:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004fba:	8526                	mv	a0,s1
    80004fbc:	c4efe0ef          	jal	8000340a <iupdate>
  iunlock(ip);
    80004fc0:	8526                	mv	a0,s1
    80004fc2:	daafe0ef          	jal	8000356c <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80004fc6:	fd040593          	addi	a1,s0,-48
    80004fca:	f5040513          	addi	a0,s0,-176
    80004fce:	d21fe0ef          	jal	80003cee <nameiparent>
    80004fd2:	892a                	mv	s2,a0
    80004fd4:	cd21                	beqz	a0,8000502c <sys_link+0xce>
  ilock(dp);
    80004fd6:	ce8fe0ef          	jal	800034be <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80004fda:	00092703          	lw	a4,0(s2)
    80004fde:	409c                	lw	a5,0(s1)
    80004fe0:	04f71363          	bne	a4,a5,80005026 <sys_link+0xc8>
    80004fe4:	40d0                	lw	a2,4(s1)
    80004fe6:	fd040593          	addi	a1,s0,-48
    80004fea:	854a                	mv	a0,s2
    80004fec:	c4ffe0ef          	jal	80003c3a <dirlink>
    80004ff0:	02054b63          	bltz	a0,80005026 <sys_link+0xc8>
  iunlockput(dp);
    80004ff4:	854a                	mv	a0,s2
    80004ff6:	ed2fe0ef          	jal	800036c8 <iunlockput>
  iput(ip);
    80004ffa:	8526                	mv	a0,s1
    80004ffc:	e44fe0ef          	jal	80003640 <iput>
  end_op();
    80005000:	f13fe0ef          	jal	80003f12 <end_op>
  return 0;
    80005004:	4781                	li	a5,0
    80005006:	64f2                	ld	s1,280(sp)
    80005008:	6952                	ld	s2,272(sp)
    8000500a:	a0a1                	j	80005052 <sys_link+0xf4>
    end_op();
    8000500c:	f07fe0ef          	jal	80003f12 <end_op>
    return -1;
    80005010:	57fd                	li	a5,-1
    80005012:	64f2                	ld	s1,280(sp)
    80005014:	a83d                	j	80005052 <sys_link+0xf4>
    iunlockput(ip);
    80005016:	8526                	mv	a0,s1
    80005018:	eb0fe0ef          	jal	800036c8 <iunlockput>
    end_op();
    8000501c:	ef7fe0ef          	jal	80003f12 <end_op>
    return -1;
    80005020:	57fd                	li	a5,-1
    80005022:	64f2                	ld	s1,280(sp)
    80005024:	a03d                	j	80005052 <sys_link+0xf4>
    iunlockput(dp);
    80005026:	854a                	mv	a0,s2
    80005028:	ea0fe0ef          	jal	800036c8 <iunlockput>
  ilock(ip);
    8000502c:	8526                	mv	a0,s1
    8000502e:	c90fe0ef          	jal	800034be <ilock>
  ip->nlink--;
    80005032:	04a4d783          	lhu	a5,74(s1)
    80005036:	37fd                	addiw	a5,a5,-1
    80005038:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000503c:	8526                	mv	a0,s1
    8000503e:	bccfe0ef          	jal	8000340a <iupdate>
  iunlockput(ip);
    80005042:	8526                	mv	a0,s1
    80005044:	e84fe0ef          	jal	800036c8 <iunlockput>
  end_op();
    80005048:	ecbfe0ef          	jal	80003f12 <end_op>
  return -1;
    8000504c:	57fd                	li	a5,-1
    8000504e:	64f2                	ld	s1,280(sp)
    80005050:	6952                	ld	s2,272(sp)
}
    80005052:	853e                	mv	a0,a5
    80005054:	70b2                	ld	ra,296(sp)
    80005056:	7412                	ld	s0,288(sp)
    80005058:	6155                	addi	sp,sp,304
    8000505a:	8082                	ret

000000008000505c <sys_unlink>:
{
    8000505c:	7151                	addi	sp,sp,-240
    8000505e:	f586                	sd	ra,232(sp)
    80005060:	f1a2                	sd	s0,224(sp)
    80005062:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80005064:	08000613          	li	a2,128
    80005068:	f3040593          	addi	a1,s0,-208
    8000506c:	4501                	li	a0,0
    8000506e:	a5dfd0ef          	jal	80002aca <argstr>
    80005072:	16054063          	bltz	a0,800051d2 <sys_unlink+0x176>
    80005076:	eda6                	sd	s1,216(sp)
  begin_op();
    80005078:	e31fe0ef          	jal	80003ea8 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    8000507c:	fb040593          	addi	a1,s0,-80
    80005080:	f3040513          	addi	a0,s0,-208
    80005084:	c6bfe0ef          	jal	80003cee <nameiparent>
    80005088:	84aa                	mv	s1,a0
    8000508a:	c945                	beqz	a0,8000513a <sys_unlink+0xde>
  ilock(dp);
    8000508c:	c32fe0ef          	jal	800034be <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005090:	00002597          	auipc	a1,0x2
    80005094:	58058593          	addi	a1,a1,1408 # 80007610 <etext+0x610>
    80005098:	fb040513          	addi	a0,s0,-80
    8000509c:	9bdfe0ef          	jal	80003a58 <namecmp>
    800050a0:	10050e63          	beqz	a0,800051bc <sys_unlink+0x160>
    800050a4:	00002597          	auipc	a1,0x2
    800050a8:	57458593          	addi	a1,a1,1396 # 80007618 <etext+0x618>
    800050ac:	fb040513          	addi	a0,s0,-80
    800050b0:	9a9fe0ef          	jal	80003a58 <namecmp>
    800050b4:	10050463          	beqz	a0,800051bc <sys_unlink+0x160>
    800050b8:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    800050ba:	f2c40613          	addi	a2,s0,-212
    800050be:	fb040593          	addi	a1,s0,-80
    800050c2:	8526                	mv	a0,s1
    800050c4:	9abfe0ef          	jal	80003a6e <dirlookup>
    800050c8:	892a                	mv	s2,a0
    800050ca:	0e050863          	beqz	a0,800051ba <sys_unlink+0x15e>
  ilock(ip);
    800050ce:	bf0fe0ef          	jal	800034be <ilock>
  if(ip->nlink < 1)
    800050d2:	04a91783          	lh	a5,74(s2)
    800050d6:	06f05763          	blez	a5,80005144 <sys_unlink+0xe8>
  if(ip->type == T_DIR && !isdirempty(ip)){
    800050da:	04491703          	lh	a4,68(s2)
    800050de:	4785                	li	a5,1
    800050e0:	06f70963          	beq	a4,a5,80005152 <sys_unlink+0xf6>
  memset(&de, 0, sizeof(de));
    800050e4:	4641                	li	a2,16
    800050e6:	4581                	li	a1,0
    800050e8:	fc040513          	addi	a0,s0,-64
    800050ec:	bb7fb0ef          	jal	80000ca2 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800050f0:	4741                	li	a4,16
    800050f2:	f2c42683          	lw	a3,-212(s0)
    800050f6:	fc040613          	addi	a2,s0,-64
    800050fa:	4581                	li	a1,0
    800050fc:	8526                	mv	a0,s1
    800050fe:	84dfe0ef          	jal	8000394a <writei>
    80005102:	47c1                	li	a5,16
    80005104:	08f51b63          	bne	a0,a5,8000519a <sys_unlink+0x13e>
  if(ip->type == T_DIR){
    80005108:	04491703          	lh	a4,68(s2)
    8000510c:	4785                	li	a5,1
    8000510e:	08f70d63          	beq	a4,a5,800051a8 <sys_unlink+0x14c>
  iunlockput(dp);
    80005112:	8526                	mv	a0,s1
    80005114:	db4fe0ef          	jal	800036c8 <iunlockput>
  ip->nlink--;
    80005118:	04a95783          	lhu	a5,74(s2)
    8000511c:	37fd                	addiw	a5,a5,-1
    8000511e:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005122:	854a                	mv	a0,s2
    80005124:	ae6fe0ef          	jal	8000340a <iupdate>
  iunlockput(ip);
    80005128:	854a                	mv	a0,s2
    8000512a:	d9efe0ef          	jal	800036c8 <iunlockput>
  end_op();
    8000512e:	de5fe0ef          	jal	80003f12 <end_op>
  return 0;
    80005132:	4501                	li	a0,0
    80005134:	64ee                	ld	s1,216(sp)
    80005136:	694e                	ld	s2,208(sp)
    80005138:	a849                	j	800051ca <sys_unlink+0x16e>
    end_op();
    8000513a:	dd9fe0ef          	jal	80003f12 <end_op>
    return -1;
    8000513e:	557d                	li	a0,-1
    80005140:	64ee                	ld	s1,216(sp)
    80005142:	a061                	j	800051ca <sys_unlink+0x16e>
    80005144:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    80005146:	00002517          	auipc	a0,0x2
    8000514a:	4da50513          	addi	a0,a0,1242 # 80007620 <etext+0x620>
    8000514e:	e92fb0ef          	jal	800007e0 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005152:	04c92703          	lw	a4,76(s2)
    80005156:	02000793          	li	a5,32
    8000515a:	f8e7f5e3          	bgeu	a5,a4,800050e4 <sys_unlink+0x88>
    8000515e:	e5ce                	sd	s3,200(sp)
    80005160:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005164:	4741                	li	a4,16
    80005166:	86ce                	mv	a3,s3
    80005168:	f1840613          	addi	a2,s0,-232
    8000516c:	4581                	li	a1,0
    8000516e:	854a                	mv	a0,s2
    80005170:	edefe0ef          	jal	8000384e <readi>
    80005174:	47c1                	li	a5,16
    80005176:	00f51c63          	bne	a0,a5,8000518e <sys_unlink+0x132>
    if(de.inum != 0)
    8000517a:	f1845783          	lhu	a5,-232(s0)
    8000517e:	efa1                	bnez	a5,800051d6 <sys_unlink+0x17a>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005180:	29c1                	addiw	s3,s3,16
    80005182:	04c92783          	lw	a5,76(s2)
    80005186:	fcf9efe3          	bltu	s3,a5,80005164 <sys_unlink+0x108>
    8000518a:	69ae                	ld	s3,200(sp)
    8000518c:	bfa1                	j	800050e4 <sys_unlink+0x88>
      panic("isdirempty: readi");
    8000518e:	00002517          	auipc	a0,0x2
    80005192:	4aa50513          	addi	a0,a0,1194 # 80007638 <etext+0x638>
    80005196:	e4afb0ef          	jal	800007e0 <panic>
    8000519a:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    8000519c:	00002517          	auipc	a0,0x2
    800051a0:	4b450513          	addi	a0,a0,1204 # 80007650 <etext+0x650>
    800051a4:	e3cfb0ef          	jal	800007e0 <panic>
    dp->nlink--;
    800051a8:	04a4d783          	lhu	a5,74(s1)
    800051ac:	37fd                	addiw	a5,a5,-1
    800051ae:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800051b2:	8526                	mv	a0,s1
    800051b4:	a56fe0ef          	jal	8000340a <iupdate>
    800051b8:	bfa9                	j	80005112 <sys_unlink+0xb6>
    800051ba:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800051bc:	8526                	mv	a0,s1
    800051be:	d0afe0ef          	jal	800036c8 <iunlockput>
  end_op();
    800051c2:	d51fe0ef          	jal	80003f12 <end_op>
  return -1;
    800051c6:	557d                	li	a0,-1
    800051c8:	64ee                	ld	s1,216(sp)
}
    800051ca:	70ae                	ld	ra,232(sp)
    800051cc:	740e                	ld	s0,224(sp)
    800051ce:	616d                	addi	sp,sp,240
    800051d0:	8082                	ret
    return -1;
    800051d2:	557d                	li	a0,-1
    800051d4:	bfdd                	j	800051ca <sys_unlink+0x16e>
    iunlockput(ip);
    800051d6:	854a                	mv	a0,s2
    800051d8:	cf0fe0ef          	jal	800036c8 <iunlockput>
    goto bad;
    800051dc:	694e                	ld	s2,208(sp)
    800051de:	69ae                	ld	s3,200(sp)
    800051e0:	bff1                	j	800051bc <sys_unlink+0x160>

00000000800051e2 <sys_open>:

uint64
sys_open(void)
{
    800051e2:	7131                	addi	sp,sp,-192
    800051e4:	fd06                	sd	ra,184(sp)
    800051e6:	f922                	sd	s0,176(sp)
    800051e8:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800051ea:	f4c40593          	addi	a1,s0,-180
    800051ee:	4505                	li	a0,1
    800051f0:	8a3fd0ef          	jal	80002a92 <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    800051f4:	08000613          	li	a2,128
    800051f8:	f5040593          	addi	a1,s0,-176
    800051fc:	4501                	li	a0,0
    800051fe:	8cdfd0ef          	jal	80002aca <argstr>
    80005202:	87aa                	mv	a5,a0
    return -1;
    80005204:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    80005206:	0a07c263          	bltz	a5,800052aa <sys_open+0xc8>
    8000520a:	f526                	sd	s1,168(sp)

  begin_op();
    8000520c:	c9dfe0ef          	jal	80003ea8 <begin_op>

  if(omode & O_CREATE){
    80005210:	f4c42783          	lw	a5,-180(s0)
    80005214:	2007f793          	andi	a5,a5,512
    80005218:	c3d5                	beqz	a5,800052bc <sys_open+0xda>
    ip = create(path, T_FILE, 0, 0);
    8000521a:	4681                	li	a3,0
    8000521c:	4601                	li	a2,0
    8000521e:	4589                	li	a1,2
    80005220:	f5040513          	addi	a0,s0,-176
    80005224:	a97ff0ef          	jal	80004cba <create>
    80005228:	84aa                	mv	s1,a0
    if(ip == 0){
    8000522a:	c541                	beqz	a0,800052b2 <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    8000522c:	04449703          	lh	a4,68(s1)
    80005230:	478d                	li	a5,3
    80005232:	00f71763          	bne	a4,a5,80005240 <sys_open+0x5e>
    80005236:	0464d703          	lhu	a4,70(s1)
    8000523a:	47a5                	li	a5,9
    8000523c:	0ae7ed63          	bltu	a5,a4,800052f6 <sys_open+0x114>
    80005240:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80005242:	fcffe0ef          	jal	80004210 <filealloc>
    80005246:	892a                	mv	s2,a0
    80005248:	c179                	beqz	a0,8000530e <sys_open+0x12c>
    8000524a:	ed4e                	sd	s3,152(sp)
    8000524c:	a31ff0ef          	jal	80004c7c <fdalloc>
    80005250:	89aa                	mv	s3,a0
    80005252:	0a054a63          	bltz	a0,80005306 <sys_open+0x124>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80005256:	04449703          	lh	a4,68(s1)
    8000525a:	478d                	li	a5,3
    8000525c:	0cf70263          	beq	a4,a5,80005320 <sys_open+0x13e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80005260:	4789                	li	a5,2
    80005262:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005266:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    8000526a:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    8000526e:	f4c42783          	lw	a5,-180(s0)
    80005272:	0017c713          	xori	a4,a5,1
    80005276:	8b05                	andi	a4,a4,1
    80005278:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    8000527c:	0037f713          	andi	a4,a5,3
    80005280:	00e03733          	snez	a4,a4
    80005284:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80005288:	4007f793          	andi	a5,a5,1024
    8000528c:	c791                	beqz	a5,80005298 <sys_open+0xb6>
    8000528e:	04449703          	lh	a4,68(s1)
    80005292:	4789                	li	a5,2
    80005294:	08f70d63          	beq	a4,a5,8000532e <sys_open+0x14c>
    itrunc(ip);
  }

  iunlock(ip);
    80005298:	8526                	mv	a0,s1
    8000529a:	ad2fe0ef          	jal	8000356c <iunlock>
  end_op();
    8000529e:	c75fe0ef          	jal	80003f12 <end_op>

  return fd;
    800052a2:	854e                	mv	a0,s3
    800052a4:	74aa                	ld	s1,168(sp)
    800052a6:	790a                	ld	s2,160(sp)
    800052a8:	69ea                	ld	s3,152(sp)
}
    800052aa:	70ea                	ld	ra,184(sp)
    800052ac:	744a                	ld	s0,176(sp)
    800052ae:	6129                	addi	sp,sp,192
    800052b0:	8082                	ret
      end_op();
    800052b2:	c61fe0ef          	jal	80003f12 <end_op>
      return -1;
    800052b6:	557d                	li	a0,-1
    800052b8:	74aa                	ld	s1,168(sp)
    800052ba:	bfc5                	j	800052aa <sys_open+0xc8>
    if((ip = namei(path)) == 0){
    800052bc:	f5040513          	addi	a0,s0,-176
    800052c0:	a15fe0ef          	jal	80003cd4 <namei>
    800052c4:	84aa                	mv	s1,a0
    800052c6:	c11d                	beqz	a0,800052ec <sys_open+0x10a>
    ilock(ip);
    800052c8:	9f6fe0ef          	jal	800034be <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    800052cc:	04449703          	lh	a4,68(s1)
    800052d0:	4785                	li	a5,1
    800052d2:	f4f71de3          	bne	a4,a5,8000522c <sys_open+0x4a>
    800052d6:	f4c42783          	lw	a5,-180(s0)
    800052da:	d3bd                	beqz	a5,80005240 <sys_open+0x5e>
      iunlockput(ip);
    800052dc:	8526                	mv	a0,s1
    800052de:	beafe0ef          	jal	800036c8 <iunlockput>
      end_op();
    800052e2:	c31fe0ef          	jal	80003f12 <end_op>
      return -1;
    800052e6:	557d                	li	a0,-1
    800052e8:	74aa                	ld	s1,168(sp)
    800052ea:	b7c1                	j	800052aa <sys_open+0xc8>
      end_op();
    800052ec:	c27fe0ef          	jal	80003f12 <end_op>
      return -1;
    800052f0:	557d                	li	a0,-1
    800052f2:	74aa                	ld	s1,168(sp)
    800052f4:	bf5d                	j	800052aa <sys_open+0xc8>
    iunlockput(ip);
    800052f6:	8526                	mv	a0,s1
    800052f8:	bd0fe0ef          	jal	800036c8 <iunlockput>
    end_op();
    800052fc:	c17fe0ef          	jal	80003f12 <end_op>
    return -1;
    80005300:	557d                	li	a0,-1
    80005302:	74aa                	ld	s1,168(sp)
    80005304:	b75d                	j	800052aa <sys_open+0xc8>
      fileclose(f);
    80005306:	854a                	mv	a0,s2
    80005308:	fadfe0ef          	jal	800042b4 <fileclose>
    8000530c:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    8000530e:	8526                	mv	a0,s1
    80005310:	bb8fe0ef          	jal	800036c8 <iunlockput>
    end_op();
    80005314:	bfffe0ef          	jal	80003f12 <end_op>
    return -1;
    80005318:	557d                	li	a0,-1
    8000531a:	74aa                	ld	s1,168(sp)
    8000531c:	790a                	ld	s2,160(sp)
    8000531e:	b771                	j	800052aa <sys_open+0xc8>
    f->type = FD_DEVICE;
    80005320:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    80005324:	04649783          	lh	a5,70(s1)
    80005328:	02f91223          	sh	a5,36(s2)
    8000532c:	bf3d                	j	8000526a <sys_open+0x88>
    itrunc(ip);
    8000532e:	8526                	mv	a0,s1
    80005330:	a7cfe0ef          	jal	800035ac <itrunc>
    80005334:	b795                	j	80005298 <sys_open+0xb6>

0000000080005336 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005336:	7175                	addi	sp,sp,-144
    80005338:	e506                	sd	ra,136(sp)
    8000533a:	e122                	sd	s0,128(sp)
    8000533c:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000533e:	b6bfe0ef          	jal	80003ea8 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80005342:	08000613          	li	a2,128
    80005346:	f7040593          	addi	a1,s0,-144
    8000534a:	4501                	li	a0,0
    8000534c:	f7efd0ef          	jal	80002aca <argstr>
    80005350:	02054363          	bltz	a0,80005376 <sys_mkdir+0x40>
    80005354:	4681                	li	a3,0
    80005356:	4601                	li	a2,0
    80005358:	4585                	li	a1,1
    8000535a:	f7040513          	addi	a0,s0,-144
    8000535e:	95dff0ef          	jal	80004cba <create>
    80005362:	c911                	beqz	a0,80005376 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005364:	b64fe0ef          	jal	800036c8 <iunlockput>
  end_op();
    80005368:	babfe0ef          	jal	80003f12 <end_op>
  return 0;
    8000536c:	4501                	li	a0,0
}
    8000536e:	60aa                	ld	ra,136(sp)
    80005370:	640a                	ld	s0,128(sp)
    80005372:	6149                	addi	sp,sp,144
    80005374:	8082                	ret
    end_op();
    80005376:	b9dfe0ef          	jal	80003f12 <end_op>
    return -1;
    8000537a:	557d                	li	a0,-1
    8000537c:	bfcd                	j	8000536e <sys_mkdir+0x38>

000000008000537e <sys_mknod>:

uint64
sys_mknod(void)
{
    8000537e:	7135                	addi	sp,sp,-160
    80005380:	ed06                	sd	ra,152(sp)
    80005382:	e922                	sd	s0,144(sp)
    80005384:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005386:	b23fe0ef          	jal	80003ea8 <begin_op>
  argint(1, &major);
    8000538a:	f6c40593          	addi	a1,s0,-148
    8000538e:	4505                	li	a0,1
    80005390:	f02fd0ef          	jal	80002a92 <argint>
  argint(2, &minor);
    80005394:	f6840593          	addi	a1,s0,-152
    80005398:	4509                	li	a0,2
    8000539a:	ef8fd0ef          	jal	80002a92 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    8000539e:	08000613          	li	a2,128
    800053a2:	f7040593          	addi	a1,s0,-144
    800053a6:	4501                	li	a0,0
    800053a8:	f22fd0ef          	jal	80002aca <argstr>
    800053ac:	02054563          	bltz	a0,800053d6 <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    800053b0:	f6841683          	lh	a3,-152(s0)
    800053b4:	f6c41603          	lh	a2,-148(s0)
    800053b8:	458d                	li	a1,3
    800053ba:	f7040513          	addi	a0,s0,-144
    800053be:	8fdff0ef          	jal	80004cba <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800053c2:	c911                	beqz	a0,800053d6 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800053c4:	b04fe0ef          	jal	800036c8 <iunlockput>
  end_op();
    800053c8:	b4bfe0ef          	jal	80003f12 <end_op>
  return 0;
    800053cc:	4501                	li	a0,0
}
    800053ce:	60ea                	ld	ra,152(sp)
    800053d0:	644a                	ld	s0,144(sp)
    800053d2:	610d                	addi	sp,sp,160
    800053d4:	8082                	ret
    end_op();
    800053d6:	b3dfe0ef          	jal	80003f12 <end_op>
    return -1;
    800053da:	557d                	li	a0,-1
    800053dc:	bfcd                	j	800053ce <sys_mknod+0x50>

00000000800053de <sys_chdir>:

uint64
sys_chdir(void)
{
    800053de:	7135                	addi	sp,sp,-160
    800053e0:	ed06                	sd	ra,152(sp)
    800053e2:	e922                	sd	s0,144(sp)
    800053e4:	e14a                	sd	s2,128(sp)
    800053e6:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800053e8:	ceafc0ef          	jal	800018d2 <myproc>
    800053ec:	892a                	mv	s2,a0
  
  begin_op();
    800053ee:	abbfe0ef          	jal	80003ea8 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    800053f2:	08000613          	li	a2,128
    800053f6:	f6040593          	addi	a1,s0,-160
    800053fa:	4501                	li	a0,0
    800053fc:	ecefd0ef          	jal	80002aca <argstr>
    80005400:	04054363          	bltz	a0,80005446 <sys_chdir+0x68>
    80005404:	e526                	sd	s1,136(sp)
    80005406:	f6040513          	addi	a0,s0,-160
    8000540a:	8cbfe0ef          	jal	80003cd4 <namei>
    8000540e:	84aa                	mv	s1,a0
    80005410:	c915                	beqz	a0,80005444 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80005412:	8acfe0ef          	jal	800034be <ilock>
  if(ip->type != T_DIR){
    80005416:	04449703          	lh	a4,68(s1)
    8000541a:	4785                	li	a5,1
    8000541c:	02f71963          	bne	a4,a5,8000544e <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005420:	8526                	mv	a0,s1
    80005422:	94afe0ef          	jal	8000356c <iunlock>
  iput(p->cwd);
    80005426:	15093503          	ld	a0,336(s2)
    8000542a:	a16fe0ef          	jal	80003640 <iput>
  end_op();
    8000542e:	ae5fe0ef          	jal	80003f12 <end_op>
  p->cwd = ip;
    80005432:	14993823          	sd	s1,336(s2)
  return 0;
    80005436:	4501                	li	a0,0
    80005438:	64aa                	ld	s1,136(sp)
}
    8000543a:	60ea                	ld	ra,152(sp)
    8000543c:	644a                	ld	s0,144(sp)
    8000543e:	690a                	ld	s2,128(sp)
    80005440:	610d                	addi	sp,sp,160
    80005442:	8082                	ret
    80005444:	64aa                	ld	s1,136(sp)
    end_op();
    80005446:	acdfe0ef          	jal	80003f12 <end_op>
    return -1;
    8000544a:	557d                	li	a0,-1
    8000544c:	b7fd                	j	8000543a <sys_chdir+0x5c>
    iunlockput(ip);
    8000544e:	8526                	mv	a0,s1
    80005450:	a78fe0ef          	jal	800036c8 <iunlockput>
    end_op();
    80005454:	abffe0ef          	jal	80003f12 <end_op>
    return -1;
    80005458:	557d                	li	a0,-1
    8000545a:	64aa                	ld	s1,136(sp)
    8000545c:	bff9                	j	8000543a <sys_chdir+0x5c>

000000008000545e <sys_exec>:

uint64
sys_exec(void)
{
    8000545e:	7121                	addi	sp,sp,-448
    80005460:	ff06                	sd	ra,440(sp)
    80005462:	fb22                	sd	s0,432(sp)
    80005464:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005466:	e4840593          	addi	a1,s0,-440
    8000546a:	4505                	li	a0,1
    8000546c:	e42fd0ef          	jal	80002aae <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    80005470:	08000613          	li	a2,128
    80005474:	f5040593          	addi	a1,s0,-176
    80005478:	4501                	li	a0,0
    8000547a:	e50fd0ef          	jal	80002aca <argstr>
    8000547e:	87aa                	mv	a5,a0
    return -1;
    80005480:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    80005482:	0c07c463          	bltz	a5,8000554a <sys_exec+0xec>
    80005486:	f726                	sd	s1,424(sp)
    80005488:	f34a                	sd	s2,416(sp)
    8000548a:	ef4e                	sd	s3,408(sp)
    8000548c:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    8000548e:	10000613          	li	a2,256
    80005492:	4581                	li	a1,0
    80005494:	e5040513          	addi	a0,s0,-432
    80005498:	80bfb0ef          	jal	80000ca2 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    8000549c:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    800054a0:	89a6                	mv	s3,s1
    800054a2:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    800054a4:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    800054a8:	00391513          	slli	a0,s2,0x3
    800054ac:	e4040593          	addi	a1,s0,-448
    800054b0:	e4843783          	ld	a5,-440(s0)
    800054b4:	953e                	add	a0,a0,a5
    800054b6:	d52fd0ef          	jal	80002a08 <fetchaddr>
    800054ba:	02054663          	bltz	a0,800054e6 <sys_exec+0x88>
      goto bad;
    }
    if(uarg == 0){
    800054be:	e4043783          	ld	a5,-448(s0)
    800054c2:	c3a9                	beqz	a5,80005504 <sys_exec+0xa6>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    800054c4:	e3afb0ef          	jal	80000afe <kalloc>
    800054c8:	85aa                	mv	a1,a0
    800054ca:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    800054ce:	cd01                	beqz	a0,800054e6 <sys_exec+0x88>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    800054d0:	6605                	lui	a2,0x1
    800054d2:	e4043503          	ld	a0,-448(s0)
    800054d6:	d7cfd0ef          	jal	80002a52 <fetchstr>
    800054da:	00054663          	bltz	a0,800054e6 <sys_exec+0x88>
    if(i >= NELEM(argv)){
    800054de:	0905                	addi	s2,s2,1
    800054e0:	09a1                	addi	s3,s3,8
    800054e2:	fd4913e3          	bne	s2,s4,800054a8 <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800054e6:	f5040913          	addi	s2,s0,-176
    800054ea:	6088                	ld	a0,0(s1)
    800054ec:	c931                	beqz	a0,80005540 <sys_exec+0xe2>
    kfree(argv[i]);
    800054ee:	d2efb0ef          	jal	80000a1c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800054f2:	04a1                	addi	s1,s1,8
    800054f4:	ff249be3          	bne	s1,s2,800054ea <sys_exec+0x8c>
  return -1;
    800054f8:	557d                	li	a0,-1
    800054fa:	74ba                	ld	s1,424(sp)
    800054fc:	791a                	ld	s2,416(sp)
    800054fe:	69fa                	ld	s3,408(sp)
    80005500:	6a5a                	ld	s4,400(sp)
    80005502:	a0a1                	j	8000554a <sys_exec+0xec>
      argv[i] = 0;
    80005504:	0009079b          	sext.w	a5,s2
    80005508:	078e                	slli	a5,a5,0x3
    8000550a:	fd078793          	addi	a5,a5,-48
    8000550e:	97a2                	add	a5,a5,s0
    80005510:	e807b023          	sd	zero,-384(a5)
  int ret = kexec(path, argv);
    80005514:	e5040593          	addi	a1,s0,-432
    80005518:	f5040513          	addi	a0,s0,-176
    8000551c:	b96ff0ef          	jal	800048b2 <kexec>
    80005520:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005522:	f5040993          	addi	s3,s0,-176
    80005526:	6088                	ld	a0,0(s1)
    80005528:	c511                	beqz	a0,80005534 <sys_exec+0xd6>
    kfree(argv[i]);
    8000552a:	cf2fb0ef          	jal	80000a1c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000552e:	04a1                	addi	s1,s1,8
    80005530:	ff349be3          	bne	s1,s3,80005526 <sys_exec+0xc8>
  return ret;
    80005534:	854a                	mv	a0,s2
    80005536:	74ba                	ld	s1,424(sp)
    80005538:	791a                	ld	s2,416(sp)
    8000553a:	69fa                	ld	s3,408(sp)
    8000553c:	6a5a                	ld	s4,400(sp)
    8000553e:	a031                	j	8000554a <sys_exec+0xec>
  return -1;
    80005540:	557d                	li	a0,-1
    80005542:	74ba                	ld	s1,424(sp)
    80005544:	791a                	ld	s2,416(sp)
    80005546:	69fa                	ld	s3,408(sp)
    80005548:	6a5a                	ld	s4,400(sp)
}
    8000554a:	70fa                	ld	ra,440(sp)
    8000554c:	745a                	ld	s0,432(sp)
    8000554e:	6139                	addi	sp,sp,448
    80005550:	8082                	ret

0000000080005552 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005552:	7139                	addi	sp,sp,-64
    80005554:	fc06                	sd	ra,56(sp)
    80005556:	f822                	sd	s0,48(sp)
    80005558:	f426                	sd	s1,40(sp)
    8000555a:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    8000555c:	b76fc0ef          	jal	800018d2 <myproc>
    80005560:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005562:	fd840593          	addi	a1,s0,-40
    80005566:	4501                	li	a0,0
    80005568:	d46fd0ef          	jal	80002aae <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    8000556c:	fc840593          	addi	a1,s0,-56
    80005570:	fd040513          	addi	a0,s0,-48
    80005574:	84aff0ef          	jal	800045be <pipealloc>
    return -1;
    80005578:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    8000557a:	0a054463          	bltz	a0,80005622 <sys_pipe+0xd0>
  fd0 = -1;
    8000557e:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80005582:	fd043503          	ld	a0,-48(s0)
    80005586:	ef6ff0ef          	jal	80004c7c <fdalloc>
    8000558a:	fca42223          	sw	a0,-60(s0)
    8000558e:	08054163          	bltz	a0,80005610 <sys_pipe+0xbe>
    80005592:	fc843503          	ld	a0,-56(s0)
    80005596:	ee6ff0ef          	jal	80004c7c <fdalloc>
    8000559a:	fca42023          	sw	a0,-64(s0)
    8000559e:	06054063          	bltz	a0,800055fe <sys_pipe+0xac>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800055a2:	4691                	li	a3,4
    800055a4:	fc440613          	addi	a2,s0,-60
    800055a8:	fd843583          	ld	a1,-40(s0)
    800055ac:	68a8                	ld	a0,80(s1)
    800055ae:	838fc0ef          	jal	800015e6 <copyout>
    800055b2:	00054e63          	bltz	a0,800055ce <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    800055b6:	4691                	li	a3,4
    800055b8:	fc040613          	addi	a2,s0,-64
    800055bc:	fd843583          	ld	a1,-40(s0)
    800055c0:	0591                	addi	a1,a1,4
    800055c2:	68a8                	ld	a0,80(s1)
    800055c4:	822fc0ef          	jal	800015e6 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800055c8:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800055ca:	04055c63          	bgez	a0,80005622 <sys_pipe+0xd0>
    p->ofile[fd0] = 0;
    800055ce:	fc442783          	lw	a5,-60(s0)
    800055d2:	07e9                	addi	a5,a5,26
    800055d4:	078e                	slli	a5,a5,0x3
    800055d6:	97a6                	add	a5,a5,s1
    800055d8:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    800055dc:	fc042783          	lw	a5,-64(s0)
    800055e0:	07e9                	addi	a5,a5,26
    800055e2:	078e                	slli	a5,a5,0x3
    800055e4:	94be                	add	s1,s1,a5
    800055e6:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    800055ea:	fd043503          	ld	a0,-48(s0)
    800055ee:	cc7fe0ef          	jal	800042b4 <fileclose>
    fileclose(wf);
    800055f2:	fc843503          	ld	a0,-56(s0)
    800055f6:	cbffe0ef          	jal	800042b4 <fileclose>
    return -1;
    800055fa:	57fd                	li	a5,-1
    800055fc:	a01d                	j	80005622 <sys_pipe+0xd0>
    if(fd0 >= 0)
    800055fe:	fc442783          	lw	a5,-60(s0)
    80005602:	0007c763          	bltz	a5,80005610 <sys_pipe+0xbe>
      p->ofile[fd0] = 0;
    80005606:	07e9                	addi	a5,a5,26
    80005608:	078e                	slli	a5,a5,0x3
    8000560a:	97a6                	add	a5,a5,s1
    8000560c:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005610:	fd043503          	ld	a0,-48(s0)
    80005614:	ca1fe0ef          	jal	800042b4 <fileclose>
    fileclose(wf);
    80005618:	fc843503          	ld	a0,-56(s0)
    8000561c:	c99fe0ef          	jal	800042b4 <fileclose>
    return -1;
    80005620:	57fd                	li	a5,-1
}
    80005622:	853e                	mv	a0,a5
    80005624:	70e2                	ld	ra,56(sp)
    80005626:	7442                	ld	s0,48(sp)
    80005628:	74a2                	ld	s1,40(sp)
    8000562a:	6121                	addi	sp,sp,64
    8000562c:	8082                	ret
	...

0000000080005630 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005630:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005632:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005634:	e80e                	sd	gp,16(sp)
        sd tp, 24(sp)
    80005636:	ec12                	sd	tp,24(sp)
        sd t0, 32(sp)
    80005638:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    8000563a:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000563c:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000563e:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005640:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005642:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005644:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005646:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005648:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    8000564a:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000564c:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000564e:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005650:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005652:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005654:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005656:	a10fd0ef          	jal	80002866 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    8000565a:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    8000565c:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    8000565e:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80005660:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005662:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005664:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005666:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005668:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    8000566a:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    8000566c:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    8000566e:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80005670:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005672:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005674:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005676:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005678:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    8000567a:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    8000567c:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    8000567e:	10200073          	sret
	...

000000008000568e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    8000568e:	1141                	addi	sp,sp,-16
    80005690:	e422                	sd	s0,8(sp)
    80005692:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80005694:	0c0007b7          	lui	a5,0xc000
    80005698:	4705                	li	a4,1
    8000569a:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    8000569c:	0c0007b7          	lui	a5,0xc000
    800056a0:	c3d8                	sw	a4,4(a5)
}
    800056a2:	6422                	ld	s0,8(sp)
    800056a4:	0141                	addi	sp,sp,16
    800056a6:	8082                	ret

00000000800056a8 <plicinithart>:

void
plicinithart(void)
{
    800056a8:	1141                	addi	sp,sp,-16
    800056aa:	e406                	sd	ra,8(sp)
    800056ac:	e022                	sd	s0,0(sp)
    800056ae:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800056b0:	9f6fc0ef          	jal	800018a6 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    800056b4:	0085171b          	slliw	a4,a0,0x8
    800056b8:	0c0027b7          	lui	a5,0xc002
    800056bc:	97ba                	add	a5,a5,a4
    800056be:	40200713          	li	a4,1026
    800056c2:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    800056c6:	00d5151b          	slliw	a0,a0,0xd
    800056ca:	0c2017b7          	lui	a5,0xc201
    800056ce:	97aa                	add	a5,a5,a0
    800056d0:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    800056d4:	60a2                	ld	ra,8(sp)
    800056d6:	6402                	ld	s0,0(sp)
    800056d8:	0141                	addi	sp,sp,16
    800056da:	8082                	ret

00000000800056dc <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    800056dc:	1141                	addi	sp,sp,-16
    800056de:	e406                	sd	ra,8(sp)
    800056e0:	e022                	sd	s0,0(sp)
    800056e2:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800056e4:	9c2fc0ef          	jal	800018a6 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    800056e8:	00d5151b          	slliw	a0,a0,0xd
    800056ec:	0c2017b7          	lui	a5,0xc201
    800056f0:	97aa                	add	a5,a5,a0
  return irq;
}
    800056f2:	43c8                	lw	a0,4(a5)
    800056f4:	60a2                	ld	ra,8(sp)
    800056f6:	6402                	ld	s0,0(sp)
    800056f8:	0141                	addi	sp,sp,16
    800056fa:	8082                	ret

00000000800056fc <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    800056fc:	1101                	addi	sp,sp,-32
    800056fe:	ec06                	sd	ra,24(sp)
    80005700:	e822                	sd	s0,16(sp)
    80005702:	e426                	sd	s1,8(sp)
    80005704:	1000                	addi	s0,sp,32
    80005706:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005708:	99efc0ef          	jal	800018a6 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    8000570c:	00d5151b          	slliw	a0,a0,0xd
    80005710:	0c2017b7          	lui	a5,0xc201
    80005714:	97aa                	add	a5,a5,a0
    80005716:	c3c4                	sw	s1,4(a5)
}
    80005718:	60e2                	ld	ra,24(sp)
    8000571a:	6442                	ld	s0,16(sp)
    8000571c:	64a2                	ld	s1,8(sp)
    8000571e:	6105                	addi	sp,sp,32
    80005720:	8082                	ret

0000000080005722 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005722:	1141                	addi	sp,sp,-16
    80005724:	e406                	sd	ra,8(sp)
    80005726:	e022                	sd	s0,0(sp)
    80005728:	0800                	addi	s0,sp,16
  if(i >= NUM)
    8000572a:	479d                	li	a5,7
    8000572c:	04a7ca63          	blt	a5,a0,80005780 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    80005730:	0001f797          	auipc	a5,0x1f
    80005734:	c1078793          	addi	a5,a5,-1008 # 80024340 <disk>
    80005738:	97aa                	add	a5,a5,a0
    8000573a:	0187c783          	lbu	a5,24(a5)
    8000573e:	e7b9                	bnez	a5,8000578c <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005740:	00451693          	slli	a3,a0,0x4
    80005744:	0001f797          	auipc	a5,0x1f
    80005748:	bfc78793          	addi	a5,a5,-1028 # 80024340 <disk>
    8000574c:	6398                	ld	a4,0(a5)
    8000574e:	9736                	add	a4,a4,a3
    80005750:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80005754:	6398                	ld	a4,0(a5)
    80005756:	9736                	add	a4,a4,a3
    80005758:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    8000575c:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005760:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005764:	97aa                	add	a5,a5,a0
    80005766:	4705                	li	a4,1
    80005768:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    8000576c:	0001f517          	auipc	a0,0x1f
    80005770:	bec50513          	addi	a0,a0,-1044 # 80024358 <disk+0x18>
    80005774:	941fc0ef          	jal	800020b4 <wakeup>
}
    80005778:	60a2                	ld	ra,8(sp)
    8000577a:	6402                	ld	s0,0(sp)
    8000577c:	0141                	addi	sp,sp,16
    8000577e:	8082                	ret
    panic("free_desc 1");
    80005780:	00002517          	auipc	a0,0x2
    80005784:	ee050513          	addi	a0,a0,-288 # 80007660 <etext+0x660>
    80005788:	858fb0ef          	jal	800007e0 <panic>
    panic("free_desc 2");
    8000578c:	00002517          	auipc	a0,0x2
    80005790:	ee450513          	addi	a0,a0,-284 # 80007670 <etext+0x670>
    80005794:	84cfb0ef          	jal	800007e0 <panic>

0000000080005798 <virtio_disk_init>:
{
    80005798:	1101                	addi	sp,sp,-32
    8000579a:	ec06                	sd	ra,24(sp)
    8000579c:	e822                	sd	s0,16(sp)
    8000579e:	e426                	sd	s1,8(sp)
    800057a0:	e04a                	sd	s2,0(sp)
    800057a2:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800057a4:	00002597          	auipc	a1,0x2
    800057a8:	edc58593          	addi	a1,a1,-292 # 80007680 <etext+0x680>
    800057ac:	0001f517          	auipc	a0,0x1f
    800057b0:	cbc50513          	addi	a0,a0,-836 # 80024468 <disk+0x128>
    800057b4:	b9afb0ef          	jal	80000b4e <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800057b8:	100017b7          	lui	a5,0x10001
    800057bc:	4398                	lw	a4,0(a5)
    800057be:	2701                	sext.w	a4,a4
    800057c0:	747277b7          	lui	a5,0x74727
    800057c4:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    800057c8:	18f71063          	bne	a4,a5,80005948 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800057cc:	100017b7          	lui	a5,0x10001
    800057d0:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    800057d2:	439c                	lw	a5,0(a5)
    800057d4:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800057d6:	4709                	li	a4,2
    800057d8:	16e79863          	bne	a5,a4,80005948 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800057dc:	100017b7          	lui	a5,0x10001
    800057e0:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    800057e2:	439c                	lw	a5,0(a5)
    800057e4:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800057e6:	16e79163          	bne	a5,a4,80005948 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    800057ea:	100017b7          	lui	a5,0x10001
    800057ee:	47d8                	lw	a4,12(a5)
    800057f0:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800057f2:	554d47b7          	lui	a5,0x554d4
    800057f6:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    800057fa:	14f71763          	bne	a4,a5,80005948 <virtio_disk_init+0x1b0>
  *R(VIRTIO_MMIO_STATUS) = status;
    800057fe:	100017b7          	lui	a5,0x10001
    80005802:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005806:	4705                	li	a4,1
    80005808:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000580a:	470d                	li	a4,3
    8000580c:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    8000580e:	10001737          	lui	a4,0x10001
    80005812:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005814:	c7ffe737          	lui	a4,0xc7ffe
    80005818:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47fda2df>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    8000581c:	8ef9                	and	a3,a3,a4
    8000581e:	10001737          	lui	a4,0x10001
    80005822:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005824:	472d                	li	a4,11
    80005826:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005828:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    8000582c:	439c                	lw	a5,0(a5)
    8000582e:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005832:	8ba1                	andi	a5,a5,8
    80005834:	12078063          	beqz	a5,80005954 <virtio_disk_init+0x1bc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005838:	100017b7          	lui	a5,0x10001
    8000583c:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    80005840:	100017b7          	lui	a5,0x10001
    80005844:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    80005848:	439c                	lw	a5,0(a5)
    8000584a:	2781                	sext.w	a5,a5
    8000584c:	10079a63          	bnez	a5,80005960 <virtio_disk_init+0x1c8>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005850:	100017b7          	lui	a5,0x10001
    80005854:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    80005858:	439c                	lw	a5,0(a5)
    8000585a:	2781                	sext.w	a5,a5
  if(max == 0)
    8000585c:	10078863          	beqz	a5,8000596c <virtio_disk_init+0x1d4>
  if(max < NUM)
    80005860:	471d                	li	a4,7
    80005862:	10f77b63          	bgeu	a4,a5,80005978 <virtio_disk_init+0x1e0>
  disk.desc = kalloc();
    80005866:	a98fb0ef          	jal	80000afe <kalloc>
    8000586a:	0001f497          	auipc	s1,0x1f
    8000586e:	ad648493          	addi	s1,s1,-1322 # 80024340 <disk>
    80005872:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005874:	a8afb0ef          	jal	80000afe <kalloc>
    80005878:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    8000587a:	a84fb0ef          	jal	80000afe <kalloc>
    8000587e:	87aa                	mv	a5,a0
    80005880:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    80005882:	6088                	ld	a0,0(s1)
    80005884:	10050063          	beqz	a0,80005984 <virtio_disk_init+0x1ec>
    80005888:	0001f717          	auipc	a4,0x1f
    8000588c:	ac073703          	ld	a4,-1344(a4) # 80024348 <disk+0x8>
    80005890:	0e070a63          	beqz	a4,80005984 <virtio_disk_init+0x1ec>
    80005894:	0e078863          	beqz	a5,80005984 <virtio_disk_init+0x1ec>
  memset(disk.desc, 0, PGSIZE);
    80005898:	6605                	lui	a2,0x1
    8000589a:	4581                	li	a1,0
    8000589c:	c06fb0ef          	jal	80000ca2 <memset>
  memset(disk.avail, 0, PGSIZE);
    800058a0:	0001f497          	auipc	s1,0x1f
    800058a4:	aa048493          	addi	s1,s1,-1376 # 80024340 <disk>
    800058a8:	6605                	lui	a2,0x1
    800058aa:	4581                	li	a1,0
    800058ac:	6488                	ld	a0,8(s1)
    800058ae:	bf4fb0ef          	jal	80000ca2 <memset>
  memset(disk.used, 0, PGSIZE);
    800058b2:	6605                	lui	a2,0x1
    800058b4:	4581                	li	a1,0
    800058b6:	6888                	ld	a0,16(s1)
    800058b8:	beafb0ef          	jal	80000ca2 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800058bc:	100017b7          	lui	a5,0x10001
    800058c0:	4721                	li	a4,8
    800058c2:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    800058c4:	4098                	lw	a4,0(s1)
    800058c6:	100017b7          	lui	a5,0x10001
    800058ca:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    800058ce:	40d8                	lw	a4,4(s1)
    800058d0:	100017b7          	lui	a5,0x10001
    800058d4:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    800058d8:	649c                	ld	a5,8(s1)
    800058da:	0007869b          	sext.w	a3,a5
    800058de:	10001737          	lui	a4,0x10001
    800058e2:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    800058e6:	9781                	srai	a5,a5,0x20
    800058e8:	10001737          	lui	a4,0x10001
    800058ec:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    800058f0:	689c                	ld	a5,16(s1)
    800058f2:	0007869b          	sext.w	a3,a5
    800058f6:	10001737          	lui	a4,0x10001
    800058fa:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    800058fe:	9781                	srai	a5,a5,0x20
    80005900:	10001737          	lui	a4,0x10001
    80005904:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005908:	10001737          	lui	a4,0x10001
    8000590c:	4785                	li	a5,1
    8000590e:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005910:	00f48c23          	sb	a5,24(s1)
    80005914:	00f48ca3          	sb	a5,25(s1)
    80005918:	00f48d23          	sb	a5,26(s1)
    8000591c:	00f48da3          	sb	a5,27(s1)
    80005920:	00f48e23          	sb	a5,28(s1)
    80005924:	00f48ea3          	sb	a5,29(s1)
    80005928:	00f48f23          	sb	a5,30(s1)
    8000592c:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005930:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005934:	100017b7          	lui	a5,0x10001
    80005938:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    8000593c:	60e2                	ld	ra,24(sp)
    8000593e:	6442                	ld	s0,16(sp)
    80005940:	64a2                	ld	s1,8(sp)
    80005942:	6902                	ld	s2,0(sp)
    80005944:	6105                	addi	sp,sp,32
    80005946:	8082                	ret
    panic("could not find virtio disk");
    80005948:	00002517          	auipc	a0,0x2
    8000594c:	d4850513          	addi	a0,a0,-696 # 80007690 <etext+0x690>
    80005950:	e91fa0ef          	jal	800007e0 <panic>
    panic("virtio disk FEATURES_OK unset");
    80005954:	00002517          	auipc	a0,0x2
    80005958:	d5c50513          	addi	a0,a0,-676 # 800076b0 <etext+0x6b0>
    8000595c:	e85fa0ef          	jal	800007e0 <panic>
    panic("virtio disk should not be ready");
    80005960:	00002517          	auipc	a0,0x2
    80005964:	d7050513          	addi	a0,a0,-656 # 800076d0 <etext+0x6d0>
    80005968:	e79fa0ef          	jal	800007e0 <panic>
    panic("virtio disk has no queue 0");
    8000596c:	00002517          	auipc	a0,0x2
    80005970:	d8450513          	addi	a0,a0,-636 # 800076f0 <etext+0x6f0>
    80005974:	e6dfa0ef          	jal	800007e0 <panic>
    panic("virtio disk max queue too short");
    80005978:	00002517          	auipc	a0,0x2
    8000597c:	d9850513          	addi	a0,a0,-616 # 80007710 <etext+0x710>
    80005980:	e61fa0ef          	jal	800007e0 <panic>
    panic("virtio disk kalloc");
    80005984:	00002517          	auipc	a0,0x2
    80005988:	dac50513          	addi	a0,a0,-596 # 80007730 <etext+0x730>
    8000598c:	e55fa0ef          	jal	800007e0 <panic>

0000000080005990 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005990:	7159                	addi	sp,sp,-112
    80005992:	f486                	sd	ra,104(sp)
    80005994:	f0a2                	sd	s0,96(sp)
    80005996:	eca6                	sd	s1,88(sp)
    80005998:	e8ca                	sd	s2,80(sp)
    8000599a:	e4ce                	sd	s3,72(sp)
    8000599c:	e0d2                	sd	s4,64(sp)
    8000599e:	fc56                	sd	s5,56(sp)
    800059a0:	f85a                	sd	s6,48(sp)
    800059a2:	f45e                	sd	s7,40(sp)
    800059a4:	f062                	sd	s8,32(sp)
    800059a6:	ec66                	sd	s9,24(sp)
    800059a8:	1880                	addi	s0,sp,112
    800059aa:	8a2a                	mv	s4,a0
    800059ac:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800059ae:	00c52c83          	lw	s9,12(a0)
    800059b2:	001c9c9b          	slliw	s9,s9,0x1
    800059b6:	1c82                	slli	s9,s9,0x20
    800059b8:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    800059bc:	0001f517          	auipc	a0,0x1f
    800059c0:	aac50513          	addi	a0,a0,-1364 # 80024468 <disk+0x128>
    800059c4:	a0afb0ef          	jal	80000bce <acquire>
  for(int i = 0; i < 3; i++){
    800059c8:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    800059ca:	44a1                	li	s1,8
      disk.free[i] = 0;
    800059cc:	0001fb17          	auipc	s6,0x1f
    800059d0:	974b0b13          	addi	s6,s6,-1676 # 80024340 <disk>
  for(int i = 0; i < 3; i++){
    800059d4:	4a8d                	li	s5,3
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    800059d6:	0001fc17          	auipc	s8,0x1f
    800059da:	a92c0c13          	addi	s8,s8,-1390 # 80024468 <disk+0x128>
    800059de:	a8b9                	j	80005a3c <virtio_disk_rw+0xac>
      disk.free[i] = 0;
    800059e0:	00fb0733          	add	a4,s6,a5
    800059e4:	00070c23          	sb	zero,24(a4) # 10001018 <_entry-0x6fffefe8>
    idx[i] = alloc_desc();
    800059e8:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    800059ea:	0207c563          	bltz	a5,80005a14 <virtio_disk_rw+0x84>
  for(int i = 0; i < 3; i++){
    800059ee:	2905                	addiw	s2,s2,1
    800059f0:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    800059f2:	05590963          	beq	s2,s5,80005a44 <virtio_disk_rw+0xb4>
    idx[i] = alloc_desc();
    800059f6:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    800059f8:	0001f717          	auipc	a4,0x1f
    800059fc:	94870713          	addi	a4,a4,-1720 # 80024340 <disk>
    80005a00:	87ce                	mv	a5,s3
    if(disk.free[i]){
    80005a02:	01874683          	lbu	a3,24(a4)
    80005a06:	fee9                	bnez	a3,800059e0 <virtio_disk_rw+0x50>
  for(int i = 0; i < NUM; i++){
    80005a08:	2785                	addiw	a5,a5,1
    80005a0a:	0705                	addi	a4,a4,1
    80005a0c:	fe979be3          	bne	a5,s1,80005a02 <virtio_disk_rw+0x72>
    idx[i] = alloc_desc();
    80005a10:	57fd                	li	a5,-1
    80005a12:	c19c                	sw	a5,0(a1)
      for(int j = 0; j < i; j++)
    80005a14:	01205d63          	blez	s2,80005a2e <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005a18:	f9042503          	lw	a0,-112(s0)
    80005a1c:	d07ff0ef          	jal	80005722 <free_desc>
      for(int j = 0; j < i; j++)
    80005a20:	4785                	li	a5,1
    80005a22:	0127d663          	bge	a5,s2,80005a2e <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005a26:	f9442503          	lw	a0,-108(s0)
    80005a2a:	cf9ff0ef          	jal	80005722 <free_desc>
    sleep(&disk.free[0], &disk.vdisk_lock);
    80005a2e:	85e2                	mv	a1,s8
    80005a30:	0001f517          	auipc	a0,0x1f
    80005a34:	92850513          	addi	a0,a0,-1752 # 80024358 <disk+0x18>
    80005a38:	e30fc0ef          	jal	80002068 <sleep>
  for(int i = 0; i < 3; i++){
    80005a3c:	f9040613          	addi	a2,s0,-112
    80005a40:	894e                	mv	s2,s3
    80005a42:	bf55                	j	800059f6 <virtio_disk_rw+0x66>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005a44:	f9042503          	lw	a0,-112(s0)
    80005a48:	00451693          	slli	a3,a0,0x4

  if(write)
    80005a4c:	0001f797          	auipc	a5,0x1f
    80005a50:	8f478793          	addi	a5,a5,-1804 # 80024340 <disk>
    80005a54:	00a50713          	addi	a4,a0,10
    80005a58:	0712                	slli	a4,a4,0x4
    80005a5a:	973e                	add	a4,a4,a5
    80005a5c:	01703633          	snez	a2,s7
    80005a60:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80005a62:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80005a66:	01973823          	sd	s9,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80005a6a:	6398                	ld	a4,0(a5)
    80005a6c:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005a6e:	0a868613          	addi	a2,a3,168
    80005a72:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    80005a74:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005a76:	6390                	ld	a2,0(a5)
    80005a78:	00d605b3          	add	a1,a2,a3
    80005a7c:	4741                	li	a4,16
    80005a7e:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005a80:	4805                	li	a6,1
    80005a82:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    80005a86:	f9442703          	lw	a4,-108(s0)
    80005a8a:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80005a8e:	0712                	slli	a4,a4,0x4
    80005a90:	963a                	add	a2,a2,a4
    80005a92:	058a0593          	addi	a1,s4,88
    80005a96:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80005a98:	0007b883          	ld	a7,0(a5)
    80005a9c:	9746                	add	a4,a4,a7
    80005a9e:	40000613          	li	a2,1024
    80005aa2:	c710                	sw	a2,8(a4)
  if(write)
    80005aa4:	001bb613          	seqz	a2,s7
    80005aa8:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80005aac:	00166613          	ori	a2,a2,1
    80005ab0:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005ab4:	f9842583          	lw	a1,-104(s0)
    80005ab8:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80005abc:	00250613          	addi	a2,a0,2
    80005ac0:	0612                	slli	a2,a2,0x4
    80005ac2:	963e                	add	a2,a2,a5
    80005ac4:	577d                	li	a4,-1
    80005ac6:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80005aca:	0592                	slli	a1,a1,0x4
    80005acc:	98ae                	add	a7,a7,a1
    80005ace:	03068713          	addi	a4,a3,48
    80005ad2:	973e                	add	a4,a4,a5
    80005ad4:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005ad8:	6398                	ld	a4,0(a5)
    80005ada:	972e                	add	a4,a4,a1
    80005adc:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005ae0:	4689                	li	a3,2
    80005ae2:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005ae6:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005aea:	010a2223          	sw	a6,4(s4)
  disk.info[idx[0]].b = b;
    80005aee:	01463423          	sd	s4,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005af2:	6794                	ld	a3,8(a5)
    80005af4:	0026d703          	lhu	a4,2(a3)
    80005af8:	8b1d                	andi	a4,a4,7
    80005afa:	0706                	slli	a4,a4,0x1
    80005afc:	96ba                	add	a3,a3,a4
    80005afe:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80005b02:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005b06:	6798                	ld	a4,8(a5)
    80005b08:	00275783          	lhu	a5,2(a4)
    80005b0c:	2785                	addiw	a5,a5,1
    80005b0e:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80005b12:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005b16:	100017b7          	lui	a5,0x10001
    80005b1a:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80005b1e:	004a2783          	lw	a5,4(s4)
    sleep(b, &disk.vdisk_lock);
    80005b22:	0001f917          	auipc	s2,0x1f
    80005b26:	94690913          	addi	s2,s2,-1722 # 80024468 <disk+0x128>
  while(b->disk == 1) {
    80005b2a:	4485                	li	s1,1
    80005b2c:	01079a63          	bne	a5,a6,80005b40 <virtio_disk_rw+0x1b0>
    sleep(b, &disk.vdisk_lock);
    80005b30:	85ca                	mv	a1,s2
    80005b32:	8552                	mv	a0,s4
    80005b34:	d34fc0ef          	jal	80002068 <sleep>
  while(b->disk == 1) {
    80005b38:	004a2783          	lw	a5,4(s4)
    80005b3c:	fe978ae3          	beq	a5,s1,80005b30 <virtio_disk_rw+0x1a0>
  }

  disk.info[idx[0]].b = 0;
    80005b40:	f9042903          	lw	s2,-112(s0)
    80005b44:	00290713          	addi	a4,s2,2
    80005b48:	0712                	slli	a4,a4,0x4
    80005b4a:	0001e797          	auipc	a5,0x1e
    80005b4e:	7f678793          	addi	a5,a5,2038 # 80024340 <disk>
    80005b52:	97ba                	add	a5,a5,a4
    80005b54:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005b58:	0001e997          	auipc	s3,0x1e
    80005b5c:	7e898993          	addi	s3,s3,2024 # 80024340 <disk>
    80005b60:	00491713          	slli	a4,s2,0x4
    80005b64:	0009b783          	ld	a5,0(s3)
    80005b68:	97ba                	add	a5,a5,a4
    80005b6a:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005b6e:	854a                	mv	a0,s2
    80005b70:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005b74:	bafff0ef          	jal	80005722 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80005b78:	8885                	andi	s1,s1,1
    80005b7a:	f0fd                	bnez	s1,80005b60 <virtio_disk_rw+0x1d0>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005b7c:	0001f517          	auipc	a0,0x1f
    80005b80:	8ec50513          	addi	a0,a0,-1812 # 80024468 <disk+0x128>
    80005b84:	8e2fb0ef          	jal	80000c66 <release>
}
    80005b88:	70a6                	ld	ra,104(sp)
    80005b8a:	7406                	ld	s0,96(sp)
    80005b8c:	64e6                	ld	s1,88(sp)
    80005b8e:	6946                	ld	s2,80(sp)
    80005b90:	69a6                	ld	s3,72(sp)
    80005b92:	6a06                	ld	s4,64(sp)
    80005b94:	7ae2                	ld	s5,56(sp)
    80005b96:	7b42                	ld	s6,48(sp)
    80005b98:	7ba2                	ld	s7,40(sp)
    80005b9a:	7c02                	ld	s8,32(sp)
    80005b9c:	6ce2                	ld	s9,24(sp)
    80005b9e:	6165                	addi	sp,sp,112
    80005ba0:	8082                	ret

0000000080005ba2 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005ba2:	1101                	addi	sp,sp,-32
    80005ba4:	ec06                	sd	ra,24(sp)
    80005ba6:	e822                	sd	s0,16(sp)
    80005ba8:	e426                	sd	s1,8(sp)
    80005baa:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005bac:	0001e497          	auipc	s1,0x1e
    80005bb0:	79448493          	addi	s1,s1,1940 # 80024340 <disk>
    80005bb4:	0001f517          	auipc	a0,0x1f
    80005bb8:	8b450513          	addi	a0,a0,-1868 # 80024468 <disk+0x128>
    80005bbc:	812fb0ef          	jal	80000bce <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005bc0:	100017b7          	lui	a5,0x10001
    80005bc4:	53b8                	lw	a4,96(a5)
    80005bc6:	8b0d                	andi	a4,a4,3
    80005bc8:	100017b7          	lui	a5,0x10001
    80005bcc:	d3f8                	sw	a4,100(a5)

  __sync_synchronize();
    80005bce:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80005bd2:	689c                	ld	a5,16(s1)
    80005bd4:	0204d703          	lhu	a4,32(s1)
    80005bd8:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005bdc:	04f70663          	beq	a4,a5,80005c28 <virtio_disk_intr+0x86>
    __sync_synchronize();
    80005be0:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005be4:	6898                	ld	a4,16(s1)
    80005be6:	0204d783          	lhu	a5,32(s1)
    80005bea:	8b9d                	andi	a5,a5,7
    80005bec:	078e                	slli	a5,a5,0x3
    80005bee:	97ba                	add	a5,a5,a4
    80005bf0:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80005bf2:	00278713          	addi	a4,a5,2
    80005bf6:	0712                	slli	a4,a4,0x4
    80005bf8:	9726                	add	a4,a4,s1
    80005bfa:	01074703          	lbu	a4,16(a4)
    80005bfe:	e321                	bnez	a4,80005c3e <virtio_disk_intr+0x9c>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005c00:	0789                	addi	a5,a5,2
    80005c02:	0792                	slli	a5,a5,0x4
    80005c04:	97a6                	add	a5,a5,s1
    80005c06:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80005c08:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005c0c:	ca8fc0ef          	jal	800020b4 <wakeup>

    disk.used_idx += 1;
    80005c10:	0204d783          	lhu	a5,32(s1)
    80005c14:	2785                	addiw	a5,a5,1
    80005c16:	17c2                	slli	a5,a5,0x30
    80005c18:	93c1                	srli	a5,a5,0x30
    80005c1a:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80005c1e:	6898                	ld	a4,16(s1)
    80005c20:	00275703          	lhu	a4,2(a4)
    80005c24:	faf71ee3          	bne	a4,a5,80005be0 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005c28:	0001f517          	auipc	a0,0x1f
    80005c2c:	84050513          	addi	a0,a0,-1984 # 80024468 <disk+0x128>
    80005c30:	836fb0ef          	jal	80000c66 <release>
}
    80005c34:	60e2                	ld	ra,24(sp)
    80005c36:	6442                	ld	s0,16(sp)
    80005c38:	64a2                	ld	s1,8(sp)
    80005c3a:	6105                	addi	sp,sp,32
    80005c3c:	8082                	ret
      panic("virtio_disk_intr status");
    80005c3e:	00002517          	auipc	a0,0x2
    80005c42:	b0a50513          	addi	a0,a0,-1270 # 80007748 <etext+0x748>
    80005c46:	b9bfa0ef          	jal	800007e0 <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	12000073          	sfence.vma
    800060a0:	18051073          	csrw	satp,a0
    800060a4:	12000073          	sfence.vma
    800060a8:	02000537          	lui	a0,0x2000
    800060ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060ae:	0536                	slli	a0,a0,0xd
    800060b0:	02853083          	ld	ra,40(a0)
    800060b4:	03053103          	ld	sp,48(a0)
    800060b8:	03853183          	ld	gp,56(a0)
    800060bc:	04053203          	ld	tp,64(a0)
    800060c0:	04853283          	ld	t0,72(a0)
    800060c4:	05053303          	ld	t1,80(a0)
    800060c8:	05853383          	ld	t2,88(a0)
    800060cc:	7120                	ld	s0,96(a0)
    800060ce:	7524                	ld	s1,104(a0)
    800060d0:	7d2c                	ld	a1,120(a0)
    800060d2:	6150                	ld	a2,128(a0)
    800060d4:	6554                	ld	a3,136(a0)
    800060d6:	6958                	ld	a4,144(a0)
    800060d8:	6d5c                	ld	a5,152(a0)
    800060da:	0a053803          	ld	a6,160(a0)
    800060de:	0a853883          	ld	a7,168(a0)
    800060e2:	0b053903          	ld	s2,176(a0)
    800060e6:	0b853983          	ld	s3,184(a0)
    800060ea:	0c053a03          	ld	s4,192(a0)
    800060ee:	0c853a83          	ld	s5,200(a0)
    800060f2:	0d053b03          	ld	s6,208(a0)
    800060f6:	0d853b83          	ld	s7,216(a0)
    800060fa:	0e053c03          	ld	s8,224(a0)
    800060fe:	0e853c83          	ld	s9,232(a0)
    80006102:	0f053d03          	ld	s10,240(a0)
    80006106:	0f853d83          	ld	s11,248(a0)
    8000610a:	10053e03          	ld	t3,256(a0)
    8000610e:	10853e83          	ld	t4,264(a0)
    80006112:	11053f03          	ld	t5,272(a0)
    80006116:	11853f83          	ld	t6,280(a0)
    8000611a:	7928                	ld	a0,112(a0)
    8000611c:	10200073          	sret
	...
