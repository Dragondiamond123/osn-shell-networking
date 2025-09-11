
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
    80000004:	22813103          	ld	sp,552(sp) # 8000a228 <_GLOBAL_OFFSET_TABLE_+0x8>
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
    8000006e:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffda45f>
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
    80000112:	212020ef          	jal	80002324 <either_copyin>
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
    80000190:	0f450513          	addi	a0,a0,244 # 80012280 <cons>
    80000194:	23b000ef          	jal	80000bce <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    80000198:	00012497          	auipc	s1,0x12
    8000019c:	0e848493          	addi	s1,s1,232 # 80012280 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001a0:	00012917          	auipc	s2,0x12
    800001a4:	17890913          	addi	s2,s2,376 # 80012318 <cons+0x98>
  while(n > 0){
    800001a8:	0b305d63          	blez	s3,80000262 <consoleread+0xf4>
    while(cons.r == cons.w){
    800001ac:	0984a783          	lw	a5,152(s1)
    800001b0:	09c4a703          	lw	a4,156(s1)
    800001b4:	0af71263          	bne	a4,a5,80000258 <consoleread+0xea>
      if(killed(myproc())){
    800001b8:	71a010ef          	jal	800018d2 <myproc>
    800001bc:	7fb010ef          	jal	800021b6 <killed>
    800001c0:	e12d                	bnez	a0,80000222 <consoleread+0xb4>
      sleep(&cons.r, &cons.lock);
    800001c2:	85a6                	mv	a1,s1
    800001c4:	854a                	mv	a0,s2
    800001c6:	595010ef          	jal	80001f5a <sleep>
    while(cons.r == cons.w){
    800001ca:	0984a783          	lw	a5,152(s1)
    800001ce:	09c4a703          	lw	a4,156(s1)
    800001d2:	fef703e3          	beq	a4,a5,800001b8 <consoleread+0x4a>
    800001d6:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001d8:	00012717          	auipc	a4,0x12
    800001dc:	0a870713          	addi	a4,a4,168 # 80012280 <cons>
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
    8000020a:	0d0020ef          	jal	800022da <either_copyout>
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
    80000226:	05e50513          	addi	a0,a0,94 # 80012280 <cons>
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
    80000250:	0cf72623          	sw	a5,204(a4) # 80012318 <cons+0x98>
    80000254:	6be2                	ld	s7,24(sp)
    80000256:	a031                	j	80000262 <consoleread+0xf4>
    80000258:	ec5e                	sd	s7,24(sp)
    8000025a:	bfbd                	j	800001d8 <consoleread+0x6a>
    8000025c:	6be2                	ld	s7,24(sp)
    8000025e:	a011                	j	80000262 <consoleread+0xf4>
    80000260:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    80000262:	00012517          	auipc	a0,0x12
    80000266:	01e50513          	addi	a0,a0,30 # 80012280 <cons>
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
    800002ba:	fca50513          	addi	a0,a0,-54 # 80012280 <cons>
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
    800002d8:	096020ef          	jal	8000236e <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800002dc:	00012517          	auipc	a0,0x12
    800002e0:	fa450513          	addi	a0,a0,-92 # 80012280 <cons>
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
    800002fe:	f8670713          	addi	a4,a4,-122 # 80012280 <cons>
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
    80000324:	f6078793          	addi	a5,a5,-160 # 80012280 <cons>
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
    80000352:	fca7a783          	lw	a5,-54(a5) # 80012318 <cons+0x98>
    80000356:	9f1d                	subw	a4,a4,a5
    80000358:	08000793          	li	a5,128
    8000035c:	f8f710e3          	bne	a4,a5,800002dc <consoleintr+0x32>
    80000360:	a07d                	j	8000040e <consoleintr+0x164>
    80000362:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    80000364:	00012717          	auipc	a4,0x12
    80000368:	f1c70713          	addi	a4,a4,-228 # 80012280 <cons>
    8000036c:	0a072783          	lw	a5,160(a4)
    80000370:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000374:	00012497          	auipc	s1,0x12
    80000378:	f0c48493          	addi	s1,s1,-244 # 80012280 <cons>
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
    800003ba:	eca70713          	addi	a4,a4,-310 # 80012280 <cons>
    800003be:	0a072783          	lw	a5,160(a4)
    800003c2:	09c72703          	lw	a4,156(a4)
    800003c6:	f0f70be3          	beq	a4,a5,800002dc <consoleintr+0x32>
      cons.e--;
    800003ca:	37fd                	addiw	a5,a5,-1
    800003cc:	00012717          	auipc	a4,0x12
    800003d0:	f4f72a23          	sw	a5,-172(a4) # 80012320 <cons+0xa0>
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
    800003ee:	e9678793          	addi	a5,a5,-362 # 80012280 <cons>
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
    80000412:	f0c7a723          	sw	a2,-242(a5) # 8001231c <cons+0x9c>
        wakeup(&cons.r);
    80000416:	00012517          	auipc	a0,0x12
    8000041a:	f0250513          	addi	a0,a0,-254 # 80012318 <cons+0x98>
    8000041e:	389010ef          	jal	80001fa6 <wakeup>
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
    80000438:	e4c50513          	addi	a0,a0,-436 # 80012280 <cons>
    8000043c:	712000ef          	jal	80000b4e <initlock>

  uartinit();
    80000440:	400000ef          	jal	80000840 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000444:	00023797          	auipc	a5,0x23
    80000448:	dc478793          	addi	a5,a5,-572 # 80023208 <devsw>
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
    80000482:	2ca60613          	addi	a2,a2,714 # 80007748 <digits>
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
    8000051c:	d2c7a783          	lw	a5,-724(a5) # 8000a244 <panicking>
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
    80000564:	dc850513          	addi	a0,a0,-568 # 80012328 <pr>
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
    8000072c:	020b8b93          	addi	s7,s7,32 # 80007748 <digits>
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
    800007c0:	a887a783          	lw	a5,-1400(a5) # 8000a244 <panicking>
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
    800007d6:	b5650513          	addi	a0,a0,-1194 # 80012328 <pr>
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
    800007f4:	a527aa23          	sw	s2,-1452(a5) # 8000a244 <panicking>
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
    80000816:	a327a723          	sw	s2,-1490(a5) # 8000a240 <panicked>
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
    80000830:	afc50513          	addi	a0,a0,-1284 # 80012328 <pr>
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
    80000888:	abc50513          	addi	a0,a0,-1348 # 80012340 <tx_lock>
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
    800008ac:	a9850513          	addi	a0,a0,-1384 # 80012340 <tx_lock>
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
    800008ca:	98648493          	addi	s1,s1,-1658 # 8000a24c <tx_busy>
      // wait for a UART transmit-complete interrupt
      // to set tx_busy to 0.
      sleep(&tx_chan, &tx_lock);
    800008ce:	00012997          	auipc	s3,0x12
    800008d2:	a7298993          	addi	s3,s3,-1422 # 80012340 <tx_lock>
    800008d6:	0000a917          	auipc	s2,0xa
    800008da:	97290913          	addi	s2,s2,-1678 # 8000a248 <tx_chan>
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
    800008ea:	670010ef          	jal	80001f5a <sleep>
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
    80000918:	a2c50513          	addi	a0,a0,-1492 # 80012340 <tx_lock>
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
    8000093c:	90c7a783          	lw	a5,-1780(a5) # 8000a244 <panicking>
    80000940:	cf95                	beqz	a5,8000097c <uartputc_sync+0x50>
    push_off();

  if(panicked){
    80000942:	0000a797          	auipc	a5,0xa
    80000946:	8fe7a783          	lw	a5,-1794(a5) # 8000a240 <panicked>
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
    8000096c:	8dc7a783          	lw	a5,-1828(a5) # 8000a244 <panicking>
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
    800009c8:	97c50513          	addi	a0,a0,-1668 # 80012340 <tx_lock>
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
    800009e4:	96050513          	addi	a0,a0,-1696 # 80012340 <tx_lock>
    800009e8:	27e000ef          	jal	80000c66 <release>

  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    800009ec:	54fd                	li	s1,-1
    800009ee:	a831                	j	80000a0a <uartintr+0x5a>
    tx_busy = 0;
    800009f0:	0000a797          	auipc	a5,0xa
    800009f4:	8407ae23          	sw	zero,-1956(a5) # 8000a24c <tx_busy>
    wakeup(&tx_chan);
    800009f8:	0000a517          	auipc	a0,0xa
    800009fc:	85050513          	addi	a0,a0,-1968 # 8000a248 <tx_chan>
    80000a00:	5a6010ef          	jal	80001fa6 <wakeup>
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
    80000a34:	97078793          	addi	a5,a5,-1680 # 800243a0 <end>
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
    80000a50:	90c90913          	addi	s2,s2,-1780 # 80012358 <kmem>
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
    80000ade:	87e50513          	addi	a0,a0,-1922 # 80012358 <kmem>
    80000ae2:	06c000ef          	jal	80000b4e <initlock>
  freerange(end, (void*)PHYSTOP);
    80000ae6:	45c5                	li	a1,17
    80000ae8:	05ee                	slli	a1,a1,0x1b
    80000aea:	00024517          	auipc	a0,0x24
    80000aee:	8b650513          	addi	a0,a0,-1866 # 800243a0 <end>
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
    80000b0c:	85048493          	addi	s1,s1,-1968 # 80012358 <kmem>
    80000b10:	8526                	mv	a0,s1
    80000b12:	0bc000ef          	jal	80000bce <acquire>
  r = kmem.freelist;
    80000b16:	6c84                	ld	s1,24(s1)
  if(r)
    80000b18:	c485                	beqz	s1,80000b40 <kalloc+0x42>
    kmem.freelist = r->next;
    80000b1a:	609c                	ld	a5,0(s1)
    80000b1c:	00012517          	auipc	a0,0x12
    80000b20:	83c50513          	addi	a0,a0,-1988 # 80012358 <kmem>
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
    80000b44:	81850513          	addi	a0,a0,-2024 # 80012358 <kmem>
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
    80000d16:	0705                	addi	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffdac61>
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
    80000e4c:	40870713          	addi	a4,a4,1032 # 8000a250 <started>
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
    80000e72:	62c010ef          	jal	8000249e <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000e76:	692040ef          	jal	80005508 <plicinithart>
  }

  scheduler();        
    80000e7a:	6f5000ef          	jal	80001d6e <scheduler>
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
    80000eba:	5c0010ef          	jal	8000247a <trapinit>
    trapinithart();  // install kernel trap vector
    80000ebe:	5e0010ef          	jal	8000249e <trapinithart>
    plicinit();      // set up interrupt controller
    80000ec2:	62c040ef          	jal	800054ee <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000ec6:	642040ef          	jal	80005508 <plicinithart>
    binit();         // buffer cache
    80000eca:	4f7010ef          	jal	80002bc0 <binit>
    iinit();         // inode table
    80000ece:	27c020ef          	jal	8000314a <iinit>
    fileinit();      // file table
    80000ed2:	16e030ef          	jal	80004040 <fileinit>
    readcount_init();// read count tracking
    80000ed6:	121010ef          	jal	800027f6 <readcount_init>
    virtio_disk_init(); // emulated hard disk
    80000eda:	71e040ef          	jal	800055f8 <virtio_disk_init>
    userinit();      // first user process
    80000ede:	4f7000ef          	jal	80001bd4 <userinit>
    __sync_synchronize();
    80000ee2:	0330000f          	fence	rw,rw
    started = 1;
    80000ee6:	4785                	li	a5,1
    80000ee8:	00009717          	auipc	a4,0x9
    80000eec:	36f72423          	sw	a5,872(a4) # 8000a250 <started>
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
    80000f00:	35c7b783          	ld	a5,860(a5) # 8000a258 <kernel_pagetable>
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
    80000f6e:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffdac57>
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
    8000118c:	0ca7b823          	sd	a0,208(a5) # 8000a258 <kernel_pagetable>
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
    80001772:	03a48493          	addi	s1,s1,58 # 800127a8 <proc>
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
    8000179e:	80ea8a93          	addi	s5,s5,-2034 # 80018fa8 <tickslock>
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
    80001810:	b6c50513          	addi	a0,a0,-1172 # 80012378 <pid_lock>
    80001814:	b3aff0ef          	jal	80000b4e <initlock>
  initlock(&wait_lock, "wait_lock");
    80001818:	00006597          	auipc	a1,0x6
    8000181c:	95058593          	addi	a1,a1,-1712 # 80007168 <etext+0x168>
    80001820:	00011517          	auipc	a0,0x11
    80001824:	b7050513          	addi	a0,a0,-1168 # 80012390 <wait_lock>
    80001828:	b26ff0ef          	jal	80000b4e <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    8000182c:	00011497          	auipc	s1,0x11
    80001830:	f7c48493          	addi	s1,s1,-132 # 800127a8 <proc>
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
    80001860:	00017a17          	auipc	s4,0x17
    80001864:	748a0a13          	addi	s4,s4,1864 # 80018fa8 <tickslock>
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
    8000187e:	2785                	addiw	a5,a5,1 # fffffffffffff001 <end+0xffffffff7ffdac61>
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
    800018c6:	ae650513          	addi	a0,a0,-1306 # 800123a8 <cpus>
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
    800018ea:	a9270713          	addi	a4,a4,-1390 # 80012378 <pid_lock>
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
    8000191a:	8fa7a783          	lw	a5,-1798(a5) # 8000a210 <first.1>
    8000191e:	cf8d                	beqz	a5,80001958 <forkret+0x56>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001920:	4505                	li	a0,1
    80001922:	4e5010ef          	jal	80003606 <fsinit>

    first = 0;
    80001926:	00009797          	auipc	a5,0x9
    8000192a:	8e07a523          	sw	zero,-1814(a5) # 8000a210 <first.1>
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
    80001946:	5c1020ef          	jal	80004706 <kexec>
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
    80001958:	35f000ef          	jal	800024b6 <prepare_return>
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
    800019aa:	9d290913          	addi	s2,s2,-1582 # 80012378 <pid_lock>
    800019ae:	854a                	mv	a0,s2
    800019b0:	a1eff0ef          	jal	80000bce <acquire>
  pid = nextpid;
    800019b4:	00009797          	auipc	a5,0x9
    800019b8:	86078793          	addi	a5,a5,-1952 # 8000a214 <nextpid>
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

00000000800019d8 <proc_pagetable>:
{
    800019d8:	1101                	addi	sp,sp,-32
    800019da:	ec06                	sd	ra,24(sp)
    800019dc:	e822                	sd	s0,16(sp)
    800019de:	e426                	sd	s1,8(sp)
    800019e0:	e04a                	sd	s2,0(sp)
    800019e2:	1000                	addi	s0,sp,32
    800019e4:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    800019e6:	fb2ff0ef          	jal	80001198 <uvmcreate>
    800019ea:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800019ec:	cd05                	beqz	a0,80001a24 <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    800019ee:	4729                	li	a4,10
    800019f0:	00004697          	auipc	a3,0x4
    800019f4:	61068693          	addi	a3,a3,1552 # 80006000 <_trampoline>
    800019f8:	6605                	lui	a2,0x1
    800019fa:	040005b7          	lui	a1,0x4000
    800019fe:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a00:	05b2                	slli	a1,a1,0xc
    80001a02:	df0ff0ef          	jal	80000ff2 <mappages>
    80001a06:	02054663          	bltz	a0,80001a32 <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001a0a:	4719                	li	a4,6
    80001a0c:	05893683          	ld	a3,88(s2)
    80001a10:	6605                	lui	a2,0x1
    80001a12:	020005b7          	lui	a1,0x2000
    80001a16:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001a18:	05b6                	slli	a1,a1,0xd
    80001a1a:	8526                	mv	a0,s1
    80001a1c:	dd6ff0ef          	jal	80000ff2 <mappages>
    80001a20:	00054f63          	bltz	a0,80001a3e <proc_pagetable+0x66>
}
    80001a24:	8526                	mv	a0,s1
    80001a26:	60e2                	ld	ra,24(sp)
    80001a28:	6442                	ld	s0,16(sp)
    80001a2a:	64a2                	ld	s1,8(sp)
    80001a2c:	6902                	ld	s2,0(sp)
    80001a2e:	6105                	addi	sp,sp,32
    80001a30:	8082                	ret
    uvmfree(pagetable, 0);
    80001a32:	4581                	li	a1,0
    80001a34:	8526                	mv	a0,s1
    80001a36:	95dff0ef          	jal	80001392 <uvmfree>
    return 0;
    80001a3a:	4481                	li	s1,0
    80001a3c:	b7e5                	j	80001a24 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001a3e:	4681                	li	a3,0
    80001a40:	4605                	li	a2,1
    80001a42:	040005b7          	lui	a1,0x4000
    80001a46:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a48:	05b2                	slli	a1,a1,0xc
    80001a4a:	8526                	mv	a0,s1
    80001a4c:	f72ff0ef          	jal	800011be <uvmunmap>
    uvmfree(pagetable, 0);
    80001a50:	4581                	li	a1,0
    80001a52:	8526                	mv	a0,s1
    80001a54:	93fff0ef          	jal	80001392 <uvmfree>
    return 0;
    80001a58:	4481                	li	s1,0
    80001a5a:	b7e9                	j	80001a24 <proc_pagetable+0x4c>

0000000080001a5c <proc_freepagetable>:
{
    80001a5c:	1101                	addi	sp,sp,-32
    80001a5e:	ec06                	sd	ra,24(sp)
    80001a60:	e822                	sd	s0,16(sp)
    80001a62:	e426                	sd	s1,8(sp)
    80001a64:	e04a                	sd	s2,0(sp)
    80001a66:	1000                	addi	s0,sp,32
    80001a68:	84aa                	mv	s1,a0
    80001a6a:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001a6c:	4681                	li	a3,0
    80001a6e:	4605                	li	a2,1
    80001a70:	040005b7          	lui	a1,0x4000
    80001a74:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a76:	05b2                	slli	a1,a1,0xc
    80001a78:	f46ff0ef          	jal	800011be <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001a7c:	4681                	li	a3,0
    80001a7e:	4605                	li	a2,1
    80001a80:	020005b7          	lui	a1,0x2000
    80001a84:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001a86:	05b6                	slli	a1,a1,0xd
    80001a88:	8526                	mv	a0,s1
    80001a8a:	f34ff0ef          	jal	800011be <uvmunmap>
  uvmfree(pagetable, sz);
    80001a8e:	85ca                	mv	a1,s2
    80001a90:	8526                	mv	a0,s1
    80001a92:	901ff0ef          	jal	80001392 <uvmfree>
}
    80001a96:	60e2                	ld	ra,24(sp)
    80001a98:	6442                	ld	s0,16(sp)
    80001a9a:	64a2                	ld	s1,8(sp)
    80001a9c:	6902                	ld	s2,0(sp)
    80001a9e:	6105                	addi	sp,sp,32
    80001aa0:	8082                	ret

0000000080001aa2 <freeproc>:
{
    80001aa2:	1101                	addi	sp,sp,-32
    80001aa4:	ec06                	sd	ra,24(sp)
    80001aa6:	e822                	sd	s0,16(sp)
    80001aa8:	e426                	sd	s1,8(sp)
    80001aaa:	1000                	addi	s0,sp,32
    80001aac:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001aae:	6d28                	ld	a0,88(a0)
    80001ab0:	c119                	beqz	a0,80001ab6 <freeproc+0x14>
    kfree((void*)p->trapframe);
    80001ab2:	f6bfe0ef          	jal	80000a1c <kfree>
  p->trapframe = 0;
    80001ab6:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001aba:	68a8                	ld	a0,80(s1)
    80001abc:	c501                	beqz	a0,80001ac4 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001abe:	64ac                	ld	a1,72(s1)
    80001ac0:	f9dff0ef          	jal	80001a5c <proc_freepagetable>
  p->pagetable = 0;
    80001ac4:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001ac8:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001acc:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80001ad0:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80001ad4:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001ad8:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001adc:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001ae0:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001ae4:	0004ac23          	sw	zero,24(s1)
}
    80001ae8:	60e2                	ld	ra,24(sp)
    80001aea:	6442                	ld	s0,16(sp)
    80001aec:	64a2                	ld	s1,8(sp)
    80001aee:	6105                	addi	sp,sp,32
    80001af0:	8082                	ret

0000000080001af2 <allocproc>:
{
    80001af2:	1101                	addi	sp,sp,-32
    80001af4:	ec06                	sd	ra,24(sp)
    80001af6:	e822                	sd	s0,16(sp)
    80001af8:	e426                	sd	s1,8(sp)
    80001afa:	e04a                	sd	s2,0(sp)
    80001afc:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001afe:	00011497          	auipc	s1,0x11
    80001b02:	caa48493          	addi	s1,s1,-854 # 800127a8 <proc>
    80001b06:	00017917          	auipc	s2,0x17
    80001b0a:	4a290913          	addi	s2,s2,1186 # 80018fa8 <tickslock>
    acquire(&p->lock);
    80001b0e:	8526                	mv	a0,s1
    80001b10:	8beff0ef          	jal	80000bce <acquire>
    if(p->state == UNUSED) {
    80001b14:	4c9c                	lw	a5,24(s1)
    80001b16:	cb91                	beqz	a5,80001b2a <allocproc+0x38>
      release(&p->lock);
    80001b18:	8526                	mv	a0,s1
    80001b1a:	94cff0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001b1e:	1a048493          	addi	s1,s1,416
    80001b22:	ff2496e3          	bne	s1,s2,80001b0e <allocproc+0x1c>
  return 0;
    80001b26:	4481                	li	s1,0
    80001b28:	a8bd                	j	80001ba6 <allocproc+0xb4>
  p->pid = allocpid();
    80001b2a:	e71ff0ef          	jal	8000199a <allocpid>
    80001b2e:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001b30:	4785                	li	a5,1
    80001b32:	cc9c                	sw	a5,24(s1)
  acquire(&tickslock);
    80001b34:	00017517          	auipc	a0,0x17
    80001b38:	47450513          	addi	a0,a0,1140 # 80018fa8 <tickslock>
    80001b3c:	892ff0ef          	jal	80000bce <acquire>
  p->ctime = ticks;
    80001b40:	00008797          	auipc	a5,0x8
    80001b44:	7287e783          	lwu	a5,1832(a5) # 8000a268 <ticks>
    80001b48:	16f4b423          	sd	a5,360(s1)
  p->rtime = 0;
    80001b4c:	1604b823          	sd	zero,368(s1)
  p->etime = 0;
    80001b50:	1604bc23          	sd	zero,376(s1)
  p->nice = 0;           // Default nice value
    80001b54:	1804a023          	sw	zero,384(s1)
  p->vruntime = 0;       // Initialize virtual runtime
    80001b58:	1804b423          	sd	zero,392(s1)
  p->timeslice = 0;      // Will be calculated when scheduled
    80001b5c:	1804b823          	sd	zero,400(s1)
  p->last_run = ticks;   // Initialize last run time
    80001b60:	18f4bc23          	sd	a5,408(s1)
  release(&tickslock);
    80001b64:	00017517          	auipc	a0,0x17
    80001b68:	44450513          	addi	a0,a0,1092 # 80018fa8 <tickslock>
    80001b6c:	8faff0ef          	jal	80000c66 <release>
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001b70:	f8ffe0ef          	jal	80000afe <kalloc>
    80001b74:	892a                	mv	s2,a0
    80001b76:	eca8                	sd	a0,88(s1)
    80001b78:	cd15                	beqz	a0,80001bb4 <allocproc+0xc2>
  p->pagetable = proc_pagetable(p);
    80001b7a:	8526                	mv	a0,s1
    80001b7c:	e5dff0ef          	jal	800019d8 <proc_pagetable>
    80001b80:	892a                	mv	s2,a0
    80001b82:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001b84:	c121                	beqz	a0,80001bc4 <allocproc+0xd2>
  memset(&p->context, 0, sizeof(p->context));
    80001b86:	07000613          	li	a2,112
    80001b8a:	4581                	li	a1,0
    80001b8c:	06048513          	addi	a0,s1,96
    80001b90:	912ff0ef          	jal	80000ca2 <memset>
  p->context.ra = (uint64)forkret;
    80001b94:	00000797          	auipc	a5,0x0
    80001b98:	d6e78793          	addi	a5,a5,-658 # 80001902 <forkret>
    80001b9c:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001b9e:	60bc                	ld	a5,64(s1)
    80001ba0:	6705                	lui	a4,0x1
    80001ba2:	97ba                	add	a5,a5,a4
    80001ba4:	f4bc                	sd	a5,104(s1)
}
    80001ba6:	8526                	mv	a0,s1
    80001ba8:	60e2                	ld	ra,24(sp)
    80001baa:	6442                	ld	s0,16(sp)
    80001bac:	64a2                	ld	s1,8(sp)
    80001bae:	6902                	ld	s2,0(sp)
    80001bb0:	6105                	addi	sp,sp,32
    80001bb2:	8082                	ret
    freeproc(p);
    80001bb4:	8526                	mv	a0,s1
    80001bb6:	eedff0ef          	jal	80001aa2 <freeproc>
    release(&p->lock);
    80001bba:	8526                	mv	a0,s1
    80001bbc:	8aaff0ef          	jal	80000c66 <release>
    return 0;
    80001bc0:	84ca                	mv	s1,s2
    80001bc2:	b7d5                	j	80001ba6 <allocproc+0xb4>
    freeproc(p);
    80001bc4:	8526                	mv	a0,s1
    80001bc6:	eddff0ef          	jal	80001aa2 <freeproc>
    release(&p->lock);
    80001bca:	8526                	mv	a0,s1
    80001bcc:	89aff0ef          	jal	80000c66 <release>
    return 0;
    80001bd0:	84ca                	mv	s1,s2
    80001bd2:	bfd1                	j	80001ba6 <allocproc+0xb4>

0000000080001bd4 <userinit>:
{
    80001bd4:	1101                	addi	sp,sp,-32
    80001bd6:	ec06                	sd	ra,24(sp)
    80001bd8:	e822                	sd	s0,16(sp)
    80001bda:	e426                	sd	s1,8(sp)
    80001bdc:	1000                	addi	s0,sp,32
  p = allocproc();
    80001bde:	f15ff0ef          	jal	80001af2 <allocproc>
    80001be2:	84aa                	mv	s1,a0
  initproc = p;
    80001be4:	00008797          	auipc	a5,0x8
    80001be8:	66a7be23          	sd	a0,1660(a5) # 8000a260 <initproc>
  p->cwd = namei("/");
    80001bec:	00005517          	auipc	a0,0x5
    80001bf0:	5a450513          	addi	a0,a0,1444 # 80007190 <etext+0x190>
    80001bf4:	735010ef          	jal	80003b28 <namei>
    80001bf8:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001bfc:	478d                	li	a5,3
    80001bfe:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001c00:	8526                	mv	a0,s1
    80001c02:	864ff0ef          	jal	80000c66 <release>
}
    80001c06:	60e2                	ld	ra,24(sp)
    80001c08:	6442                	ld	s0,16(sp)
    80001c0a:	64a2                	ld	s1,8(sp)
    80001c0c:	6105                	addi	sp,sp,32
    80001c0e:	8082                	ret

0000000080001c10 <growproc>:
{
    80001c10:	1101                	addi	sp,sp,-32
    80001c12:	ec06                	sd	ra,24(sp)
    80001c14:	e822                	sd	s0,16(sp)
    80001c16:	e426                	sd	s1,8(sp)
    80001c18:	e04a                	sd	s2,0(sp)
    80001c1a:	1000                	addi	s0,sp,32
    80001c1c:	892a                	mv	s2,a0
  struct proc *p = myproc();
    80001c1e:	cb5ff0ef          	jal	800018d2 <myproc>
    80001c22:	84aa                	mv	s1,a0
  sz = p->sz;
    80001c24:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001c26:	01204c63          	bgtz	s2,80001c3e <growproc+0x2e>
  } else if(n < 0){
    80001c2a:	02094463          	bltz	s2,80001c52 <growproc+0x42>
  p->sz = sz;
    80001c2e:	e4ac                	sd	a1,72(s1)
  return 0;
    80001c30:	4501                	li	a0,0
}
    80001c32:	60e2                	ld	ra,24(sp)
    80001c34:	6442                	ld	s0,16(sp)
    80001c36:	64a2                	ld	s1,8(sp)
    80001c38:	6902                	ld	s2,0(sp)
    80001c3a:	6105                	addi	sp,sp,32
    80001c3c:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001c3e:	4691                	li	a3,4
    80001c40:	00b90633          	add	a2,s2,a1
    80001c44:	6928                	ld	a0,80(a0)
    80001c46:	e46ff0ef          	jal	8000128c <uvmalloc>
    80001c4a:	85aa                	mv	a1,a0
    80001c4c:	f16d                	bnez	a0,80001c2e <growproc+0x1e>
      return -1;
    80001c4e:	557d                	li	a0,-1
    80001c50:	b7cd                	j	80001c32 <growproc+0x22>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001c52:	00b90633          	add	a2,s2,a1
    80001c56:	6928                	ld	a0,80(a0)
    80001c58:	df0ff0ef          	jal	80001248 <uvmdealloc>
    80001c5c:	85aa                	mv	a1,a0
    80001c5e:	bfc1                	j	80001c2e <growproc+0x1e>

0000000080001c60 <kfork>:
{
    80001c60:	7139                	addi	sp,sp,-64
    80001c62:	fc06                	sd	ra,56(sp)
    80001c64:	f822                	sd	s0,48(sp)
    80001c66:	f04a                	sd	s2,32(sp)
    80001c68:	e456                	sd	s5,8(sp)
    80001c6a:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001c6c:	c67ff0ef          	jal	800018d2 <myproc>
    80001c70:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80001c72:	e81ff0ef          	jal	80001af2 <allocproc>
    80001c76:	0e050a63          	beqz	a0,80001d6a <kfork+0x10a>
    80001c7a:	e852                	sd	s4,16(sp)
    80001c7c:	8a2a                	mv	s4,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001c7e:	048ab603          	ld	a2,72(s5)
    80001c82:	692c                	ld	a1,80(a0)
    80001c84:	050ab503          	ld	a0,80(s5)
    80001c88:	f3cff0ef          	jal	800013c4 <uvmcopy>
    80001c8c:	04054a63          	bltz	a0,80001ce0 <kfork+0x80>
    80001c90:	f426                	sd	s1,40(sp)
    80001c92:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001c94:	048ab783          	ld	a5,72(s5)
    80001c98:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001c9c:	058ab683          	ld	a3,88(s5)
    80001ca0:	87b6                	mv	a5,a3
    80001ca2:	058a3703          	ld	a4,88(s4)
    80001ca6:	12068693          	addi	a3,a3,288
    80001caa:	0007b803          	ld	a6,0(a5)
    80001cae:	6788                	ld	a0,8(a5)
    80001cb0:	6b8c                	ld	a1,16(a5)
    80001cb2:	6f90                	ld	a2,24(a5)
    80001cb4:	01073023          	sd	a6,0(a4) # 1000 <_entry-0x7ffff000>
    80001cb8:	e708                	sd	a0,8(a4)
    80001cba:	eb0c                	sd	a1,16(a4)
    80001cbc:	ef10                	sd	a2,24(a4)
    80001cbe:	02078793          	addi	a5,a5,32
    80001cc2:	02070713          	addi	a4,a4,32
    80001cc6:	fed792e3          	bne	a5,a3,80001caa <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001cca:	058a3783          	ld	a5,88(s4)
    80001cce:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001cd2:	0d0a8493          	addi	s1,s5,208
    80001cd6:	0d0a0913          	addi	s2,s4,208
    80001cda:	150a8993          	addi	s3,s5,336
    80001cde:	a831                	j	80001cfa <kfork+0x9a>
    freeproc(np);
    80001ce0:	8552                	mv	a0,s4
    80001ce2:	dc1ff0ef          	jal	80001aa2 <freeproc>
    release(&np->lock);
    80001ce6:	8552                	mv	a0,s4
    80001ce8:	f7ffe0ef          	jal	80000c66 <release>
    return -1;
    80001cec:	597d                	li	s2,-1
    80001cee:	6a42                	ld	s4,16(sp)
    80001cf0:	a0b5                	j	80001d5c <kfork+0xfc>
  for(i = 0; i < NOFILE; i++)
    80001cf2:	04a1                	addi	s1,s1,8
    80001cf4:	0921                	addi	s2,s2,8
    80001cf6:	01348963          	beq	s1,s3,80001d08 <kfork+0xa8>
    if(p->ofile[i])
    80001cfa:	6088                	ld	a0,0(s1)
    80001cfc:	d97d                	beqz	a0,80001cf2 <kfork+0x92>
      np->ofile[i] = filedup(p->ofile[i]);
    80001cfe:	3c4020ef          	jal	800040c2 <filedup>
    80001d02:	00a93023          	sd	a0,0(s2)
    80001d06:	b7f5                	j	80001cf2 <kfork+0x92>
  np->cwd = idup(p->cwd);
    80001d08:	150ab503          	ld	a0,336(s5)
    80001d0c:	5d0010ef          	jal	800032dc <idup>
    80001d10:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001d14:	4641                	li	a2,16
    80001d16:	158a8593          	addi	a1,s5,344
    80001d1a:	158a0513          	addi	a0,s4,344
    80001d1e:	8c2ff0ef          	jal	80000de0 <safestrcpy>
  pid = np->pid;
    80001d22:	030a2903          	lw	s2,48(s4)
  release(&np->lock);
    80001d26:	8552                	mv	a0,s4
    80001d28:	f3ffe0ef          	jal	80000c66 <release>
  acquire(&wait_lock);
    80001d2c:	00010497          	auipc	s1,0x10
    80001d30:	66448493          	addi	s1,s1,1636 # 80012390 <wait_lock>
    80001d34:	8526                	mv	a0,s1
    80001d36:	e99fe0ef          	jal	80000bce <acquire>
  np->parent = p;
    80001d3a:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001d3e:	8526                	mv	a0,s1
    80001d40:	f27fe0ef          	jal	80000c66 <release>
  acquire(&np->lock);
    80001d44:	8552                	mv	a0,s4
    80001d46:	e89fe0ef          	jal	80000bce <acquire>
  np->state = RUNNABLE;
    80001d4a:	478d                	li	a5,3
    80001d4c:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001d50:	8552                	mv	a0,s4
    80001d52:	f15fe0ef          	jal	80000c66 <release>
  return pid;
    80001d56:	74a2                	ld	s1,40(sp)
    80001d58:	69e2                	ld	s3,24(sp)
    80001d5a:	6a42                	ld	s4,16(sp)
}
    80001d5c:	854a                	mv	a0,s2
    80001d5e:	70e2                	ld	ra,56(sp)
    80001d60:	7442                	ld	s0,48(sp)
    80001d62:	7902                	ld	s2,32(sp)
    80001d64:	6aa2                	ld	s5,8(sp)
    80001d66:	6121                	addi	sp,sp,64
    80001d68:	8082                	ret
    return -1;
    80001d6a:	597d                	li	s2,-1
    80001d6c:	bfc5                	j	80001d5c <kfork+0xfc>

0000000080001d6e <scheduler>:
{
    80001d6e:	711d                	addi	sp,sp,-96
    80001d70:	ec86                	sd	ra,88(sp)
    80001d72:	e8a2                	sd	s0,80(sp)
    80001d74:	e4a6                	sd	s1,72(sp)
    80001d76:	e0ca                	sd	s2,64(sp)
    80001d78:	fc4e                	sd	s3,56(sp)
    80001d7a:	f852                	sd	s4,48(sp)
    80001d7c:	f456                	sd	s5,40(sp)
    80001d7e:	f05a                	sd	s6,32(sp)
    80001d80:	ec5e                	sd	s7,24(sp)
    80001d82:	e862                	sd	s8,16(sp)
    80001d84:	e466                	sd	s9,8(sp)
    80001d86:	e06a                	sd	s10,0(sp)
    80001d88:	1080                	addi	s0,sp,96
    80001d8a:	8792                	mv	a5,tp
  int id = r_tp();
    80001d8c:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001d8e:	00779c13          	slli	s8,a5,0x7
    80001d92:	00010717          	auipc	a4,0x10
    80001d96:	5e670713          	addi	a4,a4,1510 # 80012378 <pid_lock>
    80001d9a:	9762                	add	a4,a4,s8
    80001d9c:	02073823          	sd	zero,48(a4)
      swtch(&c->context, &earliest->context);
    80001da0:	00010717          	auipc	a4,0x10
    80001da4:	61070713          	addi	a4,a4,1552 # 800123b0 <cpus+0x8>
    80001da8:	9c3a                	add	s8,s8,a4
    uint64 earliest_ctime = 0;
    80001daa:	4b01                	li	s6,0
      if(p->state == RUNNABLE) {
    80001dac:	4a0d                	li	s4,3
    for(p = proc; p < &proc[NPROC]; p++) {
    80001dae:	00017997          	auipc	s3,0x17
    80001db2:	1fa98993          	addi	s3,s3,506 # 80018fa8 <tickslock>
      earliest->state = RUNNING;
    80001db6:	4d11                	li	s10,4
      c->proc = earliest;
    80001db8:	079e                	slli	a5,a5,0x7
    80001dba:	00010b97          	auipc	s7,0x10
    80001dbe:	5beb8b93          	addi	s7,s7,1470 # 80012378 <pid_lock>
    80001dc2:	9bbe                	add	s7,s7,a5
      earliest->last_run = ticks;
    80001dc4:	00008c97          	auipc	s9,0x8
    80001dc8:	4a4c8c93          	addi	s9,s9,1188 # 8000a268 <ticks>
    80001dcc:	a8bd                	j	80001e4a <scheduler+0xdc>
          release(&p->lock);
    80001dce:	8526                	mv	a0,s1
    80001dd0:	e97fe0ef          	jal	80000c66 <release>
    80001dd4:	a021                	j	80001ddc <scheduler+0x6e>
        release(&p->lock);
    80001dd6:	8526                	mv	a0,s1
    80001dd8:	e8ffe0ef          	jal	80000c66 <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001ddc:	1a048493          	addi	s1,s1,416
    80001de0:	03348563          	beq	s1,s3,80001e0a <scheduler+0x9c>
      acquire(&p->lock);
    80001de4:	8526                	mv	a0,s1
    80001de6:	de9fe0ef          	jal	80000bce <acquire>
      if(p->state == RUNNABLE) {
    80001dea:	4c9c                	lw	a5,24(s1)
    80001dec:	ff4795e3          	bne	a5,s4,80001dd6 <scheduler+0x68>
        if(earliest == 0 || p->ctime < earliest_ctime) {
    80001df0:	00090963          	beqz	s2,80001e02 <scheduler+0x94>
    80001df4:	1684b783          	ld	a5,360(s1)
    80001df8:	fd57fbe3          	bgeu	a5,s5,80001dce <scheduler+0x60>
            release(&earliest->lock);
    80001dfc:	854a                	mv	a0,s2
    80001dfe:	e69fe0ef          	jal	80000c66 <release>
          earliest_ctime = p->ctime;
    80001e02:	1684ba83          	ld	s5,360(s1)
          earliest = p;
    80001e06:	8926                	mv	s2,s1
          earliest_ctime = p->ctime;
    80001e08:	bfd1                	j	80001ddc <scheduler+0x6e>
    if(earliest != 0) {
    80001e0a:	06090263          	beqz	s2,80001e6e <scheduler+0x100>
      earliest->state = RUNNING;
    80001e0e:	01a92c23          	sw	s10,24(s2)
      c->proc = earliest;
    80001e12:	032bb823          	sd	s2,48(s7)
      acquire(&tickslock);
    80001e16:	00017517          	auipc	a0,0x17
    80001e1a:	19250513          	addi	a0,a0,402 # 80018fa8 <tickslock>
    80001e1e:	db1fe0ef          	jal	80000bce <acquire>
      earliest->last_run = ticks;
    80001e22:	000ce783          	lwu	a5,0(s9)
    80001e26:	18f93c23          	sd	a5,408(s2)
      release(&tickslock);
    80001e2a:	00017517          	auipc	a0,0x17
    80001e2e:	17e50513          	addi	a0,a0,382 # 80018fa8 <tickslock>
    80001e32:	e35fe0ef          	jal	80000c66 <release>
      swtch(&c->context, &earliest->context);
    80001e36:	06090593          	addi	a1,s2,96
    80001e3a:	8562                	mv	a0,s8
    80001e3c:	5d4000ef          	jal	80002410 <swtch>
      c->proc = 0;
    80001e40:	020bb823          	sd	zero,48(s7)
      release(&earliest->lock);
    80001e44:	854a                	mv	a0,s2
    80001e46:	e21fe0ef          	jal	80000c66 <release>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001e4a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001e4e:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001e52:	10079073          	csrw	sstatus,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001e56:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80001e5a:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001e5c:	10079073          	csrw	sstatus,a5
    uint64 earliest_ctime = 0;
    80001e60:	8ada                	mv	s5,s6
    struct proc *earliest = 0;
    80001e62:	895a                	mv	s2,s6
    for(p = proc; p < &proc[NPROC]; p++) {
    80001e64:	00011497          	auipc	s1,0x11
    80001e68:	94448493          	addi	s1,s1,-1724 # 800127a8 <proc>
    80001e6c:	bfa5                	j	80001de4 <scheduler+0x76>
      asm volatile("wfi");
    80001e6e:	10500073          	wfi
    80001e72:	bfe1                	j	80001e4a <scheduler+0xdc>

0000000080001e74 <sched>:
{
    80001e74:	7179                	addi	sp,sp,-48
    80001e76:	f406                	sd	ra,40(sp)
    80001e78:	f022                	sd	s0,32(sp)
    80001e7a:	ec26                	sd	s1,24(sp)
    80001e7c:	e84a                	sd	s2,16(sp)
    80001e7e:	e44e                	sd	s3,8(sp)
    80001e80:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001e82:	a51ff0ef          	jal	800018d2 <myproc>
    80001e86:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001e88:	cddfe0ef          	jal	80000b64 <holding>
    80001e8c:	c92d                	beqz	a0,80001efe <sched+0x8a>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001e8e:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80001e90:	2781                	sext.w	a5,a5
    80001e92:	079e                	slli	a5,a5,0x7
    80001e94:	00010717          	auipc	a4,0x10
    80001e98:	4e470713          	addi	a4,a4,1252 # 80012378 <pid_lock>
    80001e9c:	97ba                	add	a5,a5,a4
    80001e9e:	0a87a703          	lw	a4,168(a5)
    80001ea2:	4785                	li	a5,1
    80001ea4:	06f71363          	bne	a4,a5,80001f0a <sched+0x96>
  if(p->state == RUNNING)
    80001ea8:	4c98                	lw	a4,24(s1)
    80001eaa:	4791                	li	a5,4
    80001eac:	06f70563          	beq	a4,a5,80001f16 <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001eb0:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001eb4:	8b89                	andi	a5,a5,2
  if(intr_get())
    80001eb6:	e7b5                	bnez	a5,80001f22 <sched+0xae>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001eb8:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001eba:	00010917          	auipc	s2,0x10
    80001ebe:	4be90913          	addi	s2,s2,1214 # 80012378 <pid_lock>
    80001ec2:	2781                	sext.w	a5,a5
    80001ec4:	079e                	slli	a5,a5,0x7
    80001ec6:	97ca                	add	a5,a5,s2
    80001ec8:	0ac7a983          	lw	s3,172(a5)
    80001ecc:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001ece:	2781                	sext.w	a5,a5
    80001ed0:	079e                	slli	a5,a5,0x7
    80001ed2:	00010597          	auipc	a1,0x10
    80001ed6:	4de58593          	addi	a1,a1,1246 # 800123b0 <cpus+0x8>
    80001eda:	95be                	add	a1,a1,a5
    80001edc:	06048513          	addi	a0,s1,96
    80001ee0:	530000ef          	jal	80002410 <swtch>
    80001ee4:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001ee6:	2781                	sext.w	a5,a5
    80001ee8:	079e                	slli	a5,a5,0x7
    80001eea:	993e                	add	s2,s2,a5
    80001eec:	0b392623          	sw	s3,172(s2)
}
    80001ef0:	70a2                	ld	ra,40(sp)
    80001ef2:	7402                	ld	s0,32(sp)
    80001ef4:	64e2                	ld	s1,24(sp)
    80001ef6:	6942                	ld	s2,16(sp)
    80001ef8:	69a2                	ld	s3,8(sp)
    80001efa:	6145                	addi	sp,sp,48
    80001efc:	8082                	ret
    panic("sched p->lock");
    80001efe:	00005517          	auipc	a0,0x5
    80001f02:	29a50513          	addi	a0,a0,666 # 80007198 <etext+0x198>
    80001f06:	8dbfe0ef          	jal	800007e0 <panic>
    panic("sched locks");
    80001f0a:	00005517          	auipc	a0,0x5
    80001f0e:	29e50513          	addi	a0,a0,670 # 800071a8 <etext+0x1a8>
    80001f12:	8cffe0ef          	jal	800007e0 <panic>
    panic("sched RUNNING");
    80001f16:	00005517          	auipc	a0,0x5
    80001f1a:	2a250513          	addi	a0,a0,674 # 800071b8 <etext+0x1b8>
    80001f1e:	8c3fe0ef          	jal	800007e0 <panic>
    panic("sched interruptible");
    80001f22:	00005517          	auipc	a0,0x5
    80001f26:	2a650513          	addi	a0,a0,678 # 800071c8 <etext+0x1c8>
    80001f2a:	8b7fe0ef          	jal	800007e0 <panic>

0000000080001f2e <yield>:
{
    80001f2e:	1101                	addi	sp,sp,-32
    80001f30:	ec06                	sd	ra,24(sp)
    80001f32:	e822                	sd	s0,16(sp)
    80001f34:	e426                	sd	s1,8(sp)
    80001f36:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001f38:	99bff0ef          	jal	800018d2 <myproc>
    80001f3c:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001f3e:	c91fe0ef          	jal	80000bce <acquire>
  p->state = RUNNABLE;
    80001f42:	478d                	li	a5,3
    80001f44:	cc9c                	sw	a5,24(s1)
  sched();
    80001f46:	f2fff0ef          	jal	80001e74 <sched>
  release(&p->lock);
    80001f4a:	8526                	mv	a0,s1
    80001f4c:	d1bfe0ef          	jal	80000c66 <release>
}
    80001f50:	60e2                	ld	ra,24(sp)
    80001f52:	6442                	ld	s0,16(sp)
    80001f54:	64a2                	ld	s1,8(sp)
    80001f56:	6105                	addi	sp,sp,32
    80001f58:	8082                	ret

0000000080001f5a <sleep>:

// Sleep on channel chan, releasing condition lock lk.
// Re-acquires lk when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    80001f5a:	7179                	addi	sp,sp,-48
    80001f5c:	f406                	sd	ra,40(sp)
    80001f5e:	f022                	sd	s0,32(sp)
    80001f60:	ec26                	sd	s1,24(sp)
    80001f62:	e84a                	sd	s2,16(sp)
    80001f64:	e44e                	sd	s3,8(sp)
    80001f66:	1800                	addi	s0,sp,48
    80001f68:	89aa                	mv	s3,a0
    80001f6a:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80001f6c:	967ff0ef          	jal	800018d2 <myproc>
    80001f70:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    80001f72:	c5dfe0ef          	jal	80000bce <acquire>
  release(lk);
    80001f76:	854a                	mv	a0,s2
    80001f78:	ceffe0ef          	jal	80000c66 <release>

  // Go to sleep.
  p->chan = chan;
    80001f7c:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80001f80:	4789                	li	a5,2
    80001f82:	cc9c                	sw	a5,24(s1)

  sched();
    80001f84:	ef1ff0ef          	jal	80001e74 <sched>

  // Tidy up.
  p->chan = 0;
    80001f88:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    80001f8c:	8526                	mv	a0,s1
    80001f8e:	cd9fe0ef          	jal	80000c66 <release>
  acquire(lk);
    80001f92:	854a                	mv	a0,s2
    80001f94:	c3bfe0ef          	jal	80000bce <acquire>
}
    80001f98:	70a2                	ld	ra,40(sp)
    80001f9a:	7402                	ld	s0,32(sp)
    80001f9c:	64e2                	ld	s1,24(sp)
    80001f9e:	6942                	ld	s2,16(sp)
    80001fa0:	69a2                	ld	s3,8(sp)
    80001fa2:	6145                	addi	sp,sp,48
    80001fa4:	8082                	ret

0000000080001fa6 <wakeup>:

// Wake up all processes sleeping on channel chan.
// Caller should hold the condition lock.
void
wakeup(void *chan)
{
    80001fa6:	7139                	addi	sp,sp,-64
    80001fa8:	fc06                	sd	ra,56(sp)
    80001faa:	f822                	sd	s0,48(sp)
    80001fac:	f426                	sd	s1,40(sp)
    80001fae:	f04a                	sd	s2,32(sp)
    80001fb0:	ec4e                	sd	s3,24(sp)
    80001fb2:	e852                	sd	s4,16(sp)
    80001fb4:	e456                	sd	s5,8(sp)
    80001fb6:	0080                	addi	s0,sp,64
    80001fb8:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    80001fba:	00010497          	auipc	s1,0x10
    80001fbe:	7ee48493          	addi	s1,s1,2030 # 800127a8 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    80001fc2:	4989                	li	s3,2
        p->state = RUNNABLE;
    80001fc4:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    80001fc6:	00017917          	auipc	s2,0x17
    80001fca:	fe290913          	addi	s2,s2,-30 # 80018fa8 <tickslock>
    80001fce:	a801                	j	80001fde <wakeup+0x38>
      }
      release(&p->lock);
    80001fd0:	8526                	mv	a0,s1
    80001fd2:	c95fe0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001fd6:	1a048493          	addi	s1,s1,416
    80001fda:	03248263          	beq	s1,s2,80001ffe <wakeup+0x58>
    if(p != myproc()){
    80001fde:	8f5ff0ef          	jal	800018d2 <myproc>
    80001fe2:	fea48ae3          	beq	s1,a0,80001fd6 <wakeup+0x30>
      acquire(&p->lock);
    80001fe6:	8526                	mv	a0,s1
    80001fe8:	be7fe0ef          	jal	80000bce <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    80001fec:	4c9c                	lw	a5,24(s1)
    80001fee:	ff3791e3          	bne	a5,s3,80001fd0 <wakeup+0x2a>
    80001ff2:	709c                	ld	a5,32(s1)
    80001ff4:	fd479ee3          	bne	a5,s4,80001fd0 <wakeup+0x2a>
        p->state = RUNNABLE;
    80001ff8:	0154ac23          	sw	s5,24(s1)
    80001ffc:	bfd1                	j	80001fd0 <wakeup+0x2a>
    }
  }
}
    80001ffe:	70e2                	ld	ra,56(sp)
    80002000:	7442                	ld	s0,48(sp)
    80002002:	74a2                	ld	s1,40(sp)
    80002004:	7902                	ld	s2,32(sp)
    80002006:	69e2                	ld	s3,24(sp)
    80002008:	6a42                	ld	s4,16(sp)
    8000200a:	6aa2                	ld	s5,8(sp)
    8000200c:	6121                	addi	sp,sp,64
    8000200e:	8082                	ret

0000000080002010 <reparent>:
{
    80002010:	7179                	addi	sp,sp,-48
    80002012:	f406                	sd	ra,40(sp)
    80002014:	f022                	sd	s0,32(sp)
    80002016:	ec26                	sd	s1,24(sp)
    80002018:	e84a                	sd	s2,16(sp)
    8000201a:	e44e                	sd	s3,8(sp)
    8000201c:	e052                	sd	s4,0(sp)
    8000201e:	1800                	addi	s0,sp,48
    80002020:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80002022:	00010497          	auipc	s1,0x10
    80002026:	78648493          	addi	s1,s1,1926 # 800127a8 <proc>
      pp->parent = initproc;
    8000202a:	00008a17          	auipc	s4,0x8
    8000202e:	236a0a13          	addi	s4,s4,566 # 8000a260 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80002032:	00017997          	auipc	s3,0x17
    80002036:	f7698993          	addi	s3,s3,-138 # 80018fa8 <tickslock>
    8000203a:	a029                	j	80002044 <reparent+0x34>
    8000203c:	1a048493          	addi	s1,s1,416
    80002040:	01348b63          	beq	s1,s3,80002056 <reparent+0x46>
    if(pp->parent == p){
    80002044:	7c9c                	ld	a5,56(s1)
    80002046:	ff279be3          	bne	a5,s2,8000203c <reparent+0x2c>
      pp->parent = initproc;
    8000204a:	000a3503          	ld	a0,0(s4)
    8000204e:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    80002050:	f57ff0ef          	jal	80001fa6 <wakeup>
    80002054:	b7e5                	j	8000203c <reparent+0x2c>
}
    80002056:	70a2                	ld	ra,40(sp)
    80002058:	7402                	ld	s0,32(sp)
    8000205a:	64e2                	ld	s1,24(sp)
    8000205c:	6942                	ld	s2,16(sp)
    8000205e:	69a2                	ld	s3,8(sp)
    80002060:	6a02                	ld	s4,0(sp)
    80002062:	6145                	addi	sp,sp,48
    80002064:	8082                	ret

0000000080002066 <kexit>:
{
    80002066:	7179                	addi	sp,sp,-48
    80002068:	f406                	sd	ra,40(sp)
    8000206a:	f022                	sd	s0,32(sp)
    8000206c:	ec26                	sd	s1,24(sp)
    8000206e:	e84a                	sd	s2,16(sp)
    80002070:	e44e                	sd	s3,8(sp)
    80002072:	e052                	sd	s4,0(sp)
    80002074:	1800                	addi	s0,sp,48
    80002076:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80002078:	85bff0ef          	jal	800018d2 <myproc>
    8000207c:	89aa                	mv	s3,a0
  if(p == initproc)
    8000207e:	00008797          	auipc	a5,0x8
    80002082:	1e27b783          	ld	a5,482(a5) # 8000a260 <initproc>
    80002086:	0d050493          	addi	s1,a0,208
    8000208a:	15050913          	addi	s2,a0,336
    8000208e:	00a79f63          	bne	a5,a0,800020ac <kexit+0x46>
    panic("init exiting");
    80002092:	00005517          	auipc	a0,0x5
    80002096:	14e50513          	addi	a0,a0,334 # 800071e0 <etext+0x1e0>
    8000209a:	f46fe0ef          	jal	800007e0 <panic>
      fileclose(f);
    8000209e:	06a020ef          	jal	80004108 <fileclose>
      p->ofile[fd] = 0;
    800020a2:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    800020a6:	04a1                	addi	s1,s1,8
    800020a8:	01248563          	beq	s1,s2,800020b2 <kexit+0x4c>
    if(p->ofile[fd]){
    800020ac:	6088                	ld	a0,0(s1)
    800020ae:	f965                	bnez	a0,8000209e <kexit+0x38>
    800020b0:	bfdd                	j	800020a6 <kexit+0x40>
  begin_op();
    800020b2:	44b010ef          	jal	80003cfc <begin_op>
  iput(p->cwd);
    800020b6:	1509b503          	ld	a0,336(s3)
    800020ba:	3da010ef          	jal	80003494 <iput>
  end_op();
    800020be:	4a9010ef          	jal	80003d66 <end_op>
  p->cwd = 0;
    800020c2:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    800020c6:	00010497          	auipc	s1,0x10
    800020ca:	2ca48493          	addi	s1,s1,714 # 80012390 <wait_lock>
    800020ce:	8526                	mv	a0,s1
    800020d0:	afffe0ef          	jal	80000bce <acquire>
  reparent(p);
    800020d4:	854e                	mv	a0,s3
    800020d6:	f3bff0ef          	jal	80002010 <reparent>
  wakeup(p->parent);
    800020da:	0389b503          	ld	a0,56(s3)
    800020de:	ec9ff0ef          	jal	80001fa6 <wakeup>
  acquire(&p->lock);
    800020e2:	854e                	mv	a0,s3
    800020e4:	aebfe0ef          	jal	80000bce <acquire>
  p->xstate = status;
    800020e8:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    800020ec:	4795                	li	a5,5
    800020ee:	00f9ac23          	sw	a5,24(s3)
  acquire(&tickslock);
    800020f2:	00017517          	auipc	a0,0x17
    800020f6:	eb650513          	addi	a0,a0,-330 # 80018fa8 <tickslock>
    800020fa:	ad5fe0ef          	jal	80000bce <acquire>
  p->etime = ticks;
    800020fe:	00008797          	auipc	a5,0x8
    80002102:	16a7e783          	lwu	a5,362(a5) # 8000a268 <ticks>
    80002106:	16f9bc23          	sd	a5,376(s3)
  release(&tickslock);
    8000210a:	00017517          	auipc	a0,0x17
    8000210e:	e9e50513          	addi	a0,a0,-354 # 80018fa8 <tickslock>
    80002112:	b55fe0ef          	jal	80000c66 <release>
  release(&wait_lock);
    80002116:	8526                	mv	a0,s1
    80002118:	b4ffe0ef          	jal	80000c66 <release>
  sched();
    8000211c:	d59ff0ef          	jal	80001e74 <sched>
  panic("zombie exit");
    80002120:	00005517          	auipc	a0,0x5
    80002124:	0d050513          	addi	a0,a0,208 # 800071f0 <etext+0x1f0>
    80002128:	eb8fe0ef          	jal	800007e0 <panic>

000000008000212c <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    8000212c:	7179                	addi	sp,sp,-48
    8000212e:	f406                	sd	ra,40(sp)
    80002130:	f022                	sd	s0,32(sp)
    80002132:	ec26                	sd	s1,24(sp)
    80002134:	e84a                	sd	s2,16(sp)
    80002136:	e44e                	sd	s3,8(sp)
    80002138:	1800                	addi	s0,sp,48
    8000213a:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    8000213c:	00010497          	auipc	s1,0x10
    80002140:	66c48493          	addi	s1,s1,1644 # 800127a8 <proc>
    80002144:	00017997          	auipc	s3,0x17
    80002148:	e6498993          	addi	s3,s3,-412 # 80018fa8 <tickslock>
    acquire(&p->lock);
    8000214c:	8526                	mv	a0,s1
    8000214e:	a81fe0ef          	jal	80000bce <acquire>
    if(p->pid == pid){
    80002152:	589c                	lw	a5,48(s1)
    80002154:	01278b63          	beq	a5,s2,8000216a <kkill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002158:	8526                	mv	a0,s1
    8000215a:	b0dfe0ef          	jal	80000c66 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    8000215e:	1a048493          	addi	s1,s1,416
    80002162:	ff3495e3          	bne	s1,s3,8000214c <kkill+0x20>
  }
  return -1;
    80002166:	557d                	li	a0,-1
    80002168:	a819                	j	8000217e <kkill+0x52>
      p->killed = 1;
    8000216a:	4785                	li	a5,1
    8000216c:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    8000216e:	4c98                	lw	a4,24(s1)
    80002170:	4789                	li	a5,2
    80002172:	00f70d63          	beq	a4,a5,8000218c <kkill+0x60>
      release(&p->lock);
    80002176:	8526                	mv	a0,s1
    80002178:	aeffe0ef          	jal	80000c66 <release>
      return 0;
    8000217c:	4501                	li	a0,0
}
    8000217e:	70a2                	ld	ra,40(sp)
    80002180:	7402                	ld	s0,32(sp)
    80002182:	64e2                	ld	s1,24(sp)
    80002184:	6942                	ld	s2,16(sp)
    80002186:	69a2                	ld	s3,8(sp)
    80002188:	6145                	addi	sp,sp,48
    8000218a:	8082                	ret
        p->state = RUNNABLE;
    8000218c:	478d                	li	a5,3
    8000218e:	cc9c                	sw	a5,24(s1)
    80002190:	b7dd                	j	80002176 <kkill+0x4a>

0000000080002192 <setkilled>:

void
setkilled(struct proc *p)
{
    80002192:	1101                	addi	sp,sp,-32
    80002194:	ec06                	sd	ra,24(sp)
    80002196:	e822                	sd	s0,16(sp)
    80002198:	e426                	sd	s1,8(sp)
    8000219a:	1000                	addi	s0,sp,32
    8000219c:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000219e:	a31fe0ef          	jal	80000bce <acquire>
  p->killed = 1;
    800021a2:	4785                	li	a5,1
    800021a4:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    800021a6:	8526                	mv	a0,s1
    800021a8:	abffe0ef          	jal	80000c66 <release>
}
    800021ac:	60e2                	ld	ra,24(sp)
    800021ae:	6442                	ld	s0,16(sp)
    800021b0:	64a2                	ld	s1,8(sp)
    800021b2:	6105                	addi	sp,sp,32
    800021b4:	8082                	ret

00000000800021b6 <killed>:

int
killed(struct proc *p)
{
    800021b6:	1101                	addi	sp,sp,-32
    800021b8:	ec06                	sd	ra,24(sp)
    800021ba:	e822                	sd	s0,16(sp)
    800021bc:	e426                	sd	s1,8(sp)
    800021be:	e04a                	sd	s2,0(sp)
    800021c0:	1000                	addi	s0,sp,32
    800021c2:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    800021c4:	a0bfe0ef          	jal	80000bce <acquire>
  k = p->killed;
    800021c8:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    800021cc:	8526                	mv	a0,s1
    800021ce:	a99fe0ef          	jal	80000c66 <release>
  return k;
}
    800021d2:	854a                	mv	a0,s2
    800021d4:	60e2                	ld	ra,24(sp)
    800021d6:	6442                	ld	s0,16(sp)
    800021d8:	64a2                	ld	s1,8(sp)
    800021da:	6902                	ld	s2,0(sp)
    800021dc:	6105                	addi	sp,sp,32
    800021de:	8082                	ret

00000000800021e0 <kwait>:
{
    800021e0:	715d                	addi	sp,sp,-80
    800021e2:	e486                	sd	ra,72(sp)
    800021e4:	e0a2                	sd	s0,64(sp)
    800021e6:	fc26                	sd	s1,56(sp)
    800021e8:	f84a                	sd	s2,48(sp)
    800021ea:	f44e                	sd	s3,40(sp)
    800021ec:	f052                	sd	s4,32(sp)
    800021ee:	ec56                	sd	s5,24(sp)
    800021f0:	e85a                	sd	s6,16(sp)
    800021f2:	e45e                	sd	s7,8(sp)
    800021f4:	e062                	sd	s8,0(sp)
    800021f6:	0880                	addi	s0,sp,80
    800021f8:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    800021fa:	ed8ff0ef          	jal	800018d2 <myproc>
    800021fe:	892a                	mv	s2,a0
  acquire(&wait_lock);
    80002200:	00010517          	auipc	a0,0x10
    80002204:	19050513          	addi	a0,a0,400 # 80012390 <wait_lock>
    80002208:	9c7fe0ef          	jal	80000bce <acquire>
    havekids = 0;
    8000220c:	4b81                	li	s7,0
        if(pp->state == ZOMBIE){
    8000220e:	4a15                	li	s4,5
        havekids = 1;
    80002210:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002212:	00017997          	auipc	s3,0x17
    80002216:	d9698993          	addi	s3,s3,-618 # 80018fa8 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    8000221a:	00010c17          	auipc	s8,0x10
    8000221e:	176c0c13          	addi	s8,s8,374 # 80012390 <wait_lock>
    80002222:	a871                	j	800022be <kwait+0xde>
          pid = pp->pid;
    80002224:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    80002228:	000b0c63          	beqz	s6,80002240 <kwait+0x60>
    8000222c:	4691                	li	a3,4
    8000222e:	02c48613          	addi	a2,s1,44
    80002232:	85da                	mv	a1,s6
    80002234:	05093503          	ld	a0,80(s2)
    80002238:	baeff0ef          	jal	800015e6 <copyout>
    8000223c:	02054b63          	bltz	a0,80002272 <kwait+0x92>
          freeproc(pp);
    80002240:	8526                	mv	a0,s1
    80002242:	861ff0ef          	jal	80001aa2 <freeproc>
          release(&pp->lock);
    80002246:	8526                	mv	a0,s1
    80002248:	a1ffe0ef          	jal	80000c66 <release>
          release(&wait_lock);
    8000224c:	00010517          	auipc	a0,0x10
    80002250:	14450513          	addi	a0,a0,324 # 80012390 <wait_lock>
    80002254:	a13fe0ef          	jal	80000c66 <release>
}
    80002258:	854e                	mv	a0,s3
    8000225a:	60a6                	ld	ra,72(sp)
    8000225c:	6406                	ld	s0,64(sp)
    8000225e:	74e2                	ld	s1,56(sp)
    80002260:	7942                	ld	s2,48(sp)
    80002262:	79a2                	ld	s3,40(sp)
    80002264:	7a02                	ld	s4,32(sp)
    80002266:	6ae2                	ld	s5,24(sp)
    80002268:	6b42                	ld	s6,16(sp)
    8000226a:	6ba2                	ld	s7,8(sp)
    8000226c:	6c02                	ld	s8,0(sp)
    8000226e:	6161                	addi	sp,sp,80
    80002270:	8082                	ret
            release(&pp->lock);
    80002272:	8526                	mv	a0,s1
    80002274:	9f3fe0ef          	jal	80000c66 <release>
            release(&wait_lock);
    80002278:	00010517          	auipc	a0,0x10
    8000227c:	11850513          	addi	a0,a0,280 # 80012390 <wait_lock>
    80002280:	9e7fe0ef          	jal	80000c66 <release>
            return -1;
    80002284:	59fd                	li	s3,-1
    80002286:	bfc9                	j	80002258 <kwait+0x78>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002288:	1a048493          	addi	s1,s1,416
    8000228c:	03348063          	beq	s1,s3,800022ac <kwait+0xcc>
      if(pp->parent == p){
    80002290:	7c9c                	ld	a5,56(s1)
    80002292:	ff279be3          	bne	a5,s2,80002288 <kwait+0xa8>
        acquire(&pp->lock);
    80002296:	8526                	mv	a0,s1
    80002298:	937fe0ef          	jal	80000bce <acquire>
        if(pp->state == ZOMBIE){
    8000229c:	4c9c                	lw	a5,24(s1)
    8000229e:	f94783e3          	beq	a5,s4,80002224 <kwait+0x44>
        release(&pp->lock);
    800022a2:	8526                	mv	a0,s1
    800022a4:	9c3fe0ef          	jal	80000c66 <release>
        havekids = 1;
    800022a8:	8756                	mv	a4,s5
    800022aa:	bff9                	j	80002288 <kwait+0xa8>
    if(!havekids || killed(p)){
    800022ac:	cf19                	beqz	a4,800022ca <kwait+0xea>
    800022ae:	854a                	mv	a0,s2
    800022b0:	f07ff0ef          	jal	800021b6 <killed>
    800022b4:	e919                	bnez	a0,800022ca <kwait+0xea>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    800022b6:	85e2                	mv	a1,s8
    800022b8:	854a                	mv	a0,s2
    800022ba:	ca1ff0ef          	jal	80001f5a <sleep>
    havekids = 0;
    800022be:	875e                	mv	a4,s7
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800022c0:	00010497          	auipc	s1,0x10
    800022c4:	4e848493          	addi	s1,s1,1256 # 800127a8 <proc>
    800022c8:	b7e1                	j	80002290 <kwait+0xb0>
      release(&wait_lock);
    800022ca:	00010517          	auipc	a0,0x10
    800022ce:	0c650513          	addi	a0,a0,198 # 80012390 <wait_lock>
    800022d2:	995fe0ef          	jal	80000c66 <release>
      return -1;
    800022d6:	59fd                	li	s3,-1
    800022d8:	b741                	j	80002258 <kwait+0x78>

00000000800022da <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    800022da:	7179                	addi	sp,sp,-48
    800022dc:	f406                	sd	ra,40(sp)
    800022de:	f022                	sd	s0,32(sp)
    800022e0:	ec26                	sd	s1,24(sp)
    800022e2:	e84a                	sd	s2,16(sp)
    800022e4:	e44e                	sd	s3,8(sp)
    800022e6:	e052                	sd	s4,0(sp)
    800022e8:	1800                	addi	s0,sp,48
    800022ea:	84aa                	mv	s1,a0
    800022ec:	892e                	mv	s2,a1
    800022ee:	89b2                	mv	s3,a2
    800022f0:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800022f2:	de0ff0ef          	jal	800018d2 <myproc>
  if(user_dst){
    800022f6:	cc99                	beqz	s1,80002314 <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    800022f8:	86d2                	mv	a3,s4
    800022fa:	864e                	mv	a2,s3
    800022fc:	85ca                	mv	a1,s2
    800022fe:	6928                	ld	a0,80(a0)
    80002300:	ae6ff0ef          	jal	800015e6 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002304:	70a2                	ld	ra,40(sp)
    80002306:	7402                	ld	s0,32(sp)
    80002308:	64e2                	ld	s1,24(sp)
    8000230a:	6942                	ld	s2,16(sp)
    8000230c:	69a2                	ld	s3,8(sp)
    8000230e:	6a02                	ld	s4,0(sp)
    80002310:	6145                	addi	sp,sp,48
    80002312:	8082                	ret
    memmove((char *)dst, src, len);
    80002314:	000a061b          	sext.w	a2,s4
    80002318:	85ce                	mv	a1,s3
    8000231a:	854a                	mv	a0,s2
    8000231c:	9e3fe0ef          	jal	80000cfe <memmove>
    return 0;
    80002320:	8526                	mv	a0,s1
    80002322:	b7cd                	j	80002304 <either_copyout+0x2a>

0000000080002324 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80002324:	7179                	addi	sp,sp,-48
    80002326:	f406                	sd	ra,40(sp)
    80002328:	f022                	sd	s0,32(sp)
    8000232a:	ec26                	sd	s1,24(sp)
    8000232c:	e84a                	sd	s2,16(sp)
    8000232e:	e44e                	sd	s3,8(sp)
    80002330:	e052                	sd	s4,0(sp)
    80002332:	1800                	addi	s0,sp,48
    80002334:	892a                	mv	s2,a0
    80002336:	84ae                	mv	s1,a1
    80002338:	89b2                	mv	s3,a2
    8000233a:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    8000233c:	d96ff0ef          	jal	800018d2 <myproc>
  if(user_src){
    80002340:	cc99                	beqz	s1,8000235e <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    80002342:	86d2                	mv	a3,s4
    80002344:	864e                	mv	a2,s3
    80002346:	85ca                	mv	a1,s2
    80002348:	6928                	ld	a0,80(a0)
    8000234a:	b80ff0ef          	jal	800016ca <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    8000234e:	70a2                	ld	ra,40(sp)
    80002350:	7402                	ld	s0,32(sp)
    80002352:	64e2                	ld	s1,24(sp)
    80002354:	6942                	ld	s2,16(sp)
    80002356:	69a2                	ld	s3,8(sp)
    80002358:	6a02                	ld	s4,0(sp)
    8000235a:	6145                	addi	sp,sp,48
    8000235c:	8082                	ret
    memmove(dst, (char*)src, len);
    8000235e:	000a061b          	sext.w	a2,s4
    80002362:	85ce                	mv	a1,s3
    80002364:	854a                	mv	a0,s2
    80002366:	999fe0ef          	jal	80000cfe <memmove>
    return 0;
    8000236a:	8526                	mv	a0,s1
    8000236c:	b7cd                	j	8000234e <either_copyin+0x2a>

000000008000236e <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    8000236e:	7139                	addi	sp,sp,-64
    80002370:	fc06                	sd	ra,56(sp)
    80002372:	f822                	sd	s0,48(sp)
    80002374:	f426                	sd	s1,40(sp)
    80002376:	f04a                	sd	s2,32(sp)
    80002378:	ec4e                	sd	s3,24(sp)
    8000237a:	e852                	sd	s4,16(sp)
    8000237c:	e456                	sd	s5,8(sp)
    8000237e:	e05a                	sd	s6,0(sp)
    80002380:	0080                	addi	s0,sp,64
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80002382:	00005517          	auipc	a0,0x5
    80002386:	cf650513          	addi	a0,a0,-778 # 80007078 <etext+0x78>
    8000238a:	970fe0ef          	jal	800004fa <printf>
#ifdef FCFS
  printf("PID\tSTATE\tNAME\tCTIME\tRTIME\n");
    8000238e:	00005517          	auipc	a0,0x5
    80002392:	e7a50513          	addi	a0,a0,-390 # 80007208 <etext+0x208>
    80002396:	964fe0ef          	jal	800004fa <printf>
  printf("PID\tSTATE\tNAME\tNICE\tVRUNTIME\tRTIME\tTIMESLICE\n");
#else
  printf("PID\tSTATE\tNAME\tRTIME\n");
#endif

  for(p = proc; p < &proc[NPROC]; p++){
    8000239a:	00010497          	auipc	s1,0x10
    8000239e:	56648493          	addi	s1,s1,1382 # 80012900 <proc+0x158>
    800023a2:	00017917          	auipc	s2,0x17
    800023a6:	d5e90913          	addi	s2,s2,-674 # 80019100 <bcache+0x128>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800023aa:	4a95                	li	s5,5
      state = states[p->state];
    else
      state = "???";
    800023ac:	00005997          	auipc	s3,0x5
    800023b0:	e5498993          	addi	s3,s3,-428 # 80007200 <etext+0x200>
      
#ifdef FCFS
    printf("%d\t%s\t%s\t%lx\t%lx\n", p->pid, state, p->name, p->ctime, p->rtime);
    800023b4:	00005a17          	auipc	s4,0x5
    800023b8:	e74a0a13          	addi	s4,s4,-396 # 80007228 <etext+0x228>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800023bc:	00005b17          	auipc	s6,0x5
    800023c0:	3a4b0b13          	addi	s6,s6,932 # 80007760 <states.0>
    800023c4:	a821                	j	800023dc <procdump+0x6e>
    printf("%d\t%s\t%s\t%lx\t%lx\n", p->pid, state, p->name, p->ctime, p->rtime);
    800023c6:	6e9c                	ld	a5,24(a3)
    800023c8:	6a98                	ld	a4,16(a3)
    800023ca:	ed86a583          	lw	a1,-296(a3)
    800023ce:	8552                	mv	a0,s4
    800023d0:	92afe0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    800023d4:	1a048493          	addi	s1,s1,416
    800023d8:	03248263          	beq	s1,s2,800023fc <procdump+0x8e>
    if(p->state == UNUSED)
    800023dc:	86a6                	mv	a3,s1
    800023de:	ec04a783          	lw	a5,-320(s1)
    800023e2:	dbed                	beqz	a5,800023d4 <procdump+0x66>
      state = "???";
    800023e4:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800023e6:	fefae0e3          	bltu	s5,a5,800023c6 <procdump+0x58>
    800023ea:	02079713          	slli	a4,a5,0x20
    800023ee:	01d75793          	srli	a5,a4,0x1d
    800023f2:	97da                	add	a5,a5,s6
    800023f4:	6390                	ld	a2,0(a5)
    800023f6:	fa61                	bnez	a2,800023c6 <procdump+0x58>
      state = "???";
    800023f8:	864e                	mv	a2,s3
    800023fa:	b7f1                	j	800023c6 <procdump+0x58>
    printf("%d\t%s\t%s\t%d\t%lx\t%lx\t%lx\n", p->pid, state, p->name, p->nice, p->vruntime, p->rtime, p->timeslice);
#else
    printf("%d\t%s\t%s\t%lx\n", p->pid, state, p->name, p->rtime);
#endif
  }
}
    800023fc:	70e2                	ld	ra,56(sp)
    800023fe:	7442                	ld	s0,48(sp)
    80002400:	74a2                	ld	s1,40(sp)
    80002402:	7902                	ld	s2,32(sp)
    80002404:	69e2                	ld	s3,24(sp)
    80002406:	6a42                	ld	s4,16(sp)
    80002408:	6aa2                	ld	s5,8(sp)
    8000240a:	6b02                	ld	s6,0(sp)
    8000240c:	6121                	addi	sp,sp,64
    8000240e:	8082                	ret

0000000080002410 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80002410:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002414:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    80002418:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    8000241a:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    8000241c:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80002420:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    80002424:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    80002428:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    8000242c:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    80002430:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    80002434:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    80002438:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    8000243c:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    80002440:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    80002444:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    80002448:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    8000244c:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    8000244e:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    80002450:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    80002454:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    80002458:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    8000245c:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    80002460:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    80002464:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    80002468:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    8000246c:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    80002470:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    80002474:	0685bd83          	ld	s11,104(a1)
        
        ret
    80002478:	8082                	ret

000000008000247a <trapinit>:

extern int devintr();

void
trapinit(void)
{
    8000247a:	1141                	addi	sp,sp,-16
    8000247c:	e406                	sd	ra,8(sp)
    8000247e:	e022                	sd	s0,0(sp)
    80002480:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80002482:	00005597          	auipc	a1,0x5
    80002486:	dee58593          	addi	a1,a1,-530 # 80007270 <etext+0x270>
    8000248a:	00017517          	auipc	a0,0x17
    8000248e:	b1e50513          	addi	a0,a0,-1250 # 80018fa8 <tickslock>
    80002492:	ebcfe0ef          	jal	80000b4e <initlock>
}
    80002496:	60a2                	ld	ra,8(sp)
    80002498:	6402                	ld	s0,0(sp)
    8000249a:	0141                	addi	sp,sp,16
    8000249c:	8082                	ret

000000008000249e <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    8000249e:	1141                	addi	sp,sp,-16
    800024a0:	e422                	sd	s0,8(sp)
    800024a2:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    800024a4:	00003797          	auipc	a5,0x3
    800024a8:	fec78793          	addi	a5,a5,-20 # 80005490 <kernelvec>
    800024ac:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    800024b0:	6422                	ld	s0,8(sp)
    800024b2:	0141                	addi	sp,sp,16
    800024b4:	8082                	ret

00000000800024b6 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    800024b6:	1141                	addi	sp,sp,-16
    800024b8:	e406                	sd	ra,8(sp)
    800024ba:	e022                	sd	s0,0(sp)
    800024bc:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    800024be:	c14ff0ef          	jal	800018d2 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800024c2:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    800024c6:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800024c8:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    800024cc:	04000737          	lui	a4,0x4000
    800024d0:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    800024d2:	0732                	slli	a4,a4,0xc
    800024d4:	00004797          	auipc	a5,0x4
    800024d8:	b2c78793          	addi	a5,a5,-1236 # 80006000 <_trampoline>
    800024dc:	00004697          	auipc	a3,0x4
    800024e0:	b2468693          	addi	a3,a3,-1244 # 80006000 <_trampoline>
    800024e4:	8f95                	sub	a5,a5,a3
    800024e6:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r" (x));
    800024e8:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    800024ec:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    800024ee:	18002773          	csrr	a4,satp
    800024f2:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800024f4:	6d38                	ld	a4,88(a0)
    800024f6:	613c                	ld	a5,64(a0)
    800024f8:	6685                	lui	a3,0x1
    800024fa:	97b6                	add	a5,a5,a3
    800024fc:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800024fe:	6d3c                	ld	a5,88(a0)
    80002500:	00000717          	auipc	a4,0x0
    80002504:	0f870713          	addi	a4,a4,248 # 800025f8 <usertrap>
    80002508:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    8000250a:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    8000250c:	8712                	mv	a4,tp
    8000250e:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002510:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002514:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002518:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000251c:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002520:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002522:	6f9c                	ld	a5,24(a5)
    80002524:	14179073          	csrw	sepc,a5
}
    80002528:	60a2                	ld	ra,8(sp)
    8000252a:	6402                	ld	s0,0(sp)
    8000252c:	0141                	addi	sp,sp,16
    8000252e:	8082                	ret

0000000080002530 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002530:	1101                	addi	sp,sp,-32
    80002532:	ec06                	sd	ra,24(sp)
    80002534:	e822                	sd	s0,16(sp)
    80002536:	1000                	addi	s0,sp,32
  if(cpuid() == 0){
    80002538:	b6eff0ef          	jal	800018a6 <cpuid>
    8000253c:	cd11                	beqz	a0,80002558 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    8000253e:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    80002542:	000f4737          	lui	a4,0xf4
    80002546:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    8000254a:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    8000254c:	14d79073          	csrw	stimecmp,a5
}
    80002550:	60e2                	ld	ra,24(sp)
    80002552:	6442                	ld	s0,16(sp)
    80002554:	6105                	addi	sp,sp,32
    80002556:	8082                	ret
    80002558:	e426                	sd	s1,8(sp)
    acquire(&tickslock);
    8000255a:	00017497          	auipc	s1,0x17
    8000255e:	a4e48493          	addi	s1,s1,-1458 # 80018fa8 <tickslock>
    80002562:	8526                	mv	a0,s1
    80002564:	e6afe0ef          	jal	80000bce <acquire>
    ticks++;
    80002568:	00008517          	auipc	a0,0x8
    8000256c:	d0050513          	addi	a0,a0,-768 # 8000a268 <ticks>
    80002570:	411c                	lw	a5,0(a0)
    80002572:	2785                	addiw	a5,a5,1
    80002574:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    80002576:	a31ff0ef          	jal	80001fa6 <wakeup>
    release(&tickslock);
    8000257a:	8526                	mv	a0,s1
    8000257c:	eeafe0ef          	jal	80000c66 <release>
    80002580:	64a2                	ld	s1,8(sp)
    80002582:	bf75                	j	8000253e <clockintr+0xe>

0000000080002584 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80002584:	1101                	addi	sp,sp,-32
    80002586:	ec06                	sd	ra,24(sp)
    80002588:	e822                	sd	s0,16(sp)
    8000258a:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    8000258c:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    80002590:	57fd                	li	a5,-1
    80002592:	17fe                	slli	a5,a5,0x3f
    80002594:	07a5                	addi	a5,a5,9
    80002596:	00f70c63          	beq	a4,a5,800025ae <devintr+0x2a>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    8000259a:	57fd                	li	a5,-1
    8000259c:	17fe                	slli	a5,a5,0x3f
    8000259e:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    800025a0:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    800025a2:	04f70763          	beq	a4,a5,800025f0 <devintr+0x6c>
  }
}
    800025a6:	60e2                	ld	ra,24(sp)
    800025a8:	6442                	ld	s0,16(sp)
    800025aa:	6105                	addi	sp,sp,32
    800025ac:	8082                	ret
    800025ae:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    800025b0:	78d020ef          	jal	8000553c <plic_claim>
    800025b4:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    800025b6:	47a9                	li	a5,10
    800025b8:	00f50963          	beq	a0,a5,800025ca <devintr+0x46>
    } else if(irq == VIRTIO0_IRQ){
    800025bc:	4785                	li	a5,1
    800025be:	00f50963          	beq	a0,a5,800025d0 <devintr+0x4c>
    return 1;
    800025c2:	4505                	li	a0,1
    } else if(irq){
    800025c4:	e889                	bnez	s1,800025d6 <devintr+0x52>
    800025c6:	64a2                	ld	s1,8(sp)
    800025c8:	bff9                	j	800025a6 <devintr+0x22>
      uartintr();
    800025ca:	be6fe0ef          	jal	800009b0 <uartintr>
    if(irq)
    800025ce:	a819                	j	800025e4 <devintr+0x60>
      virtio_disk_intr();
    800025d0:	432030ef          	jal	80005a02 <virtio_disk_intr>
    if(irq)
    800025d4:	a801                	j	800025e4 <devintr+0x60>
      printf("unexpected interrupt irq=%d\n", irq);
    800025d6:	85a6                	mv	a1,s1
    800025d8:	00005517          	auipc	a0,0x5
    800025dc:	ca050513          	addi	a0,a0,-864 # 80007278 <etext+0x278>
    800025e0:	f1bfd0ef          	jal	800004fa <printf>
      plic_complete(irq);
    800025e4:	8526                	mv	a0,s1
    800025e6:	777020ef          	jal	8000555c <plic_complete>
    return 1;
    800025ea:	4505                	li	a0,1
    800025ec:	64a2                	ld	s1,8(sp)
    800025ee:	bf65                	j	800025a6 <devintr+0x22>
    clockintr();
    800025f0:	f41ff0ef          	jal	80002530 <clockintr>
    return 2;
    800025f4:	4509                	li	a0,2
    800025f6:	bf45                	j	800025a6 <devintr+0x22>

00000000800025f8 <usertrap>:
{
    800025f8:	1101                	addi	sp,sp,-32
    800025fa:	ec06                	sd	ra,24(sp)
    800025fc:	e822                	sd	s0,16(sp)
    800025fe:	e426                	sd	s1,8(sp)
    80002600:	e04a                	sd	s2,0(sp)
    80002602:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002604:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    80002608:	1007f793          	andi	a5,a5,256
    8000260c:	eba5                	bnez	a5,8000267c <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000260e:	00003797          	auipc	a5,0x3
    80002612:	e8278793          	addi	a5,a5,-382 # 80005490 <kernelvec>
    80002616:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    8000261a:	ab8ff0ef          	jal	800018d2 <myproc>
    8000261e:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80002620:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002622:	14102773          	csrr	a4,sepc
    80002626:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002628:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    8000262c:	47a1                	li	a5,8
    8000262e:	04f70d63          	beq	a4,a5,80002688 <usertrap+0x90>
  } else if((which_dev = devintr()) != 0){
    80002632:	f53ff0ef          	jal	80002584 <devintr>
    80002636:	892a                	mv	s2,a0
    80002638:	e945                	bnez	a0,800026e8 <usertrap+0xf0>
    8000263a:	14202773          	csrr	a4,scause
  } else if((r_scause() == 15 || r_scause() == 13) &&
    8000263e:	47bd                	li	a5,15
    80002640:	08f70863          	beq	a4,a5,800026d0 <usertrap+0xd8>
    80002644:	14202773          	csrr	a4,scause
    80002648:	47b5                	li	a5,13
    8000264a:	08f70363          	beq	a4,a5,800026d0 <usertrap+0xd8>
    8000264e:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80002652:	5890                	lw	a2,48(s1)
    80002654:	00005517          	auipc	a0,0x5
    80002658:	c6450513          	addi	a0,a0,-924 # 800072b8 <etext+0x2b8>
    8000265c:	e9ffd0ef          	jal	800004fa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002660:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002664:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80002668:	00005517          	auipc	a0,0x5
    8000266c:	c8050513          	addi	a0,a0,-896 # 800072e8 <etext+0x2e8>
    80002670:	e8bfd0ef          	jal	800004fa <printf>
    setkilled(p);
    80002674:	8526                	mv	a0,s1
    80002676:	b1dff0ef          	jal	80002192 <setkilled>
    8000267a:	a035                	j	800026a6 <usertrap+0xae>
    panic("usertrap: not from user mode");
    8000267c:	00005517          	auipc	a0,0x5
    80002680:	c1c50513          	addi	a0,a0,-996 # 80007298 <etext+0x298>
    80002684:	95cfe0ef          	jal	800007e0 <panic>
    if(killed(p))
    80002688:	b2fff0ef          	jal	800021b6 <killed>
    8000268c:	ed15                	bnez	a0,800026c8 <usertrap+0xd0>
    p->trapframe->epc += 4;
    8000268e:	6cb8                	ld	a4,88(s1)
    80002690:	6f1c                	ld	a5,24(a4)
    80002692:	0791                	addi	a5,a5,4
    80002694:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002696:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    8000269a:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000269e:	10079073          	csrw	sstatus,a5
    syscall();
    800026a2:	2ac000ef          	jal	8000294e <syscall>
  if(killed(p))
    800026a6:	8526                	mv	a0,s1
    800026a8:	b0fff0ef          	jal	800021b6 <killed>
    800026ac:	e139                	bnez	a0,800026f2 <usertrap+0xfa>
  prepare_return();
    800026ae:	e09ff0ef          	jal	800024b6 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    800026b2:	68a8                	ld	a0,80(s1)
    800026b4:	8131                	srli	a0,a0,0xc
    800026b6:	57fd                	li	a5,-1
    800026b8:	17fe                	slli	a5,a5,0x3f
    800026ba:	8d5d                	or	a0,a0,a5
}
    800026bc:	60e2                	ld	ra,24(sp)
    800026be:	6442                	ld	s0,16(sp)
    800026c0:	64a2                	ld	s1,8(sp)
    800026c2:	6902                	ld	s2,0(sp)
    800026c4:	6105                	addi	sp,sp,32
    800026c6:	8082                	ret
      kexit(-1);
    800026c8:	557d                	li	a0,-1
    800026ca:	99dff0ef          	jal	80002066 <kexit>
    800026ce:	b7c1                	j	8000268e <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r" (x) );
    800026d0:	143025f3          	csrr	a1,stval
  asm volatile("csrr %0, scause" : "=r" (x) );
    800026d4:	14202673          	csrr	a2,scause
            vmfault(p->pagetable, r_stval(), (r_scause() == 13)? 1 : 0) != 0) {
    800026d8:	164d                	addi	a2,a2,-13 # ff3 <_entry-0x7ffff00d>
    800026da:	00163613          	seqz	a2,a2
    800026de:	68a8                	ld	a0,80(s1)
    800026e0:	e85fe0ef          	jal	80001564 <vmfault>
  } else if((r_scause() == 15 || r_scause() == 13) &&
    800026e4:	f169                	bnez	a0,800026a6 <usertrap+0xae>
    800026e6:	b7a5                	j	8000264e <usertrap+0x56>
  if(killed(p))
    800026e8:	8526                	mv	a0,s1
    800026ea:	acdff0ef          	jal	800021b6 <killed>
    800026ee:	c511                	beqz	a0,800026fa <usertrap+0x102>
    800026f0:	a011                	j	800026f4 <usertrap+0xfc>
    800026f2:	4901                	li	s2,0
    kexit(-1);
    800026f4:	557d                	li	a0,-1
    800026f6:	971ff0ef          	jal	80002066 <kexit>
  if(which_dev == 2) {
    800026fa:	4789                	li	a5,2
    800026fc:	faf919e3          	bne	s2,a5,800026ae <usertrap+0xb6>
    yield();
    80002700:	82fff0ef          	jal	80001f2e <yield>
    80002704:	b76d                	j	800026ae <usertrap+0xb6>

0000000080002706 <kerneltrap>:
{
    80002706:	7179                	addi	sp,sp,-48
    80002708:	f406                	sd	ra,40(sp)
    8000270a:	f022                	sd	s0,32(sp)
    8000270c:	ec26                	sd	s1,24(sp)
    8000270e:	e84a                	sd	s2,16(sp)
    80002710:	e44e                	sd	s3,8(sp)
    80002712:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002714:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002718:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    8000271c:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    80002720:	1004f793          	andi	a5,s1,256
    80002724:	c795                	beqz	a5,80002750 <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002726:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    8000272a:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    8000272c:	eb85                	bnez	a5,8000275c <kerneltrap+0x56>
  if((which_dev = devintr()) == 0){
    8000272e:	e57ff0ef          	jal	80002584 <devintr>
    80002732:	c91d                	beqz	a0,80002768 <kerneltrap+0x62>
  if(which_dev == 2 && myproc() != 0) {
    80002734:	4789                	li	a5,2
    80002736:	04f50a63          	beq	a0,a5,8000278a <kerneltrap+0x84>
  asm volatile("csrw sepc, %0" : : "r" (x));
    8000273a:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000273e:	10049073          	csrw	sstatus,s1
}
    80002742:	70a2                	ld	ra,40(sp)
    80002744:	7402                	ld	s0,32(sp)
    80002746:	64e2                	ld	s1,24(sp)
    80002748:	6942                	ld	s2,16(sp)
    8000274a:	69a2                	ld	s3,8(sp)
    8000274c:	6145                	addi	sp,sp,48
    8000274e:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002750:	00005517          	auipc	a0,0x5
    80002754:	bc050513          	addi	a0,a0,-1088 # 80007310 <etext+0x310>
    80002758:	888fe0ef          	jal	800007e0 <panic>
    panic("kerneltrap: interrupts enabled");
    8000275c:	00005517          	auipc	a0,0x5
    80002760:	bdc50513          	addi	a0,a0,-1060 # 80007338 <etext+0x338>
    80002764:	87cfe0ef          	jal	800007e0 <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002768:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    8000276c:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    80002770:	85ce                	mv	a1,s3
    80002772:	00005517          	auipc	a0,0x5
    80002776:	be650513          	addi	a0,a0,-1050 # 80007358 <etext+0x358>
    8000277a:	d81fd0ef          	jal	800004fa <printf>
    panic("kerneltrap");
    8000277e:	00005517          	auipc	a0,0x5
    80002782:	c0250513          	addi	a0,a0,-1022 # 80007380 <etext+0x380>
    80002786:	85afe0ef          	jal	800007e0 <panic>
  if(which_dev == 2 && myproc() != 0) {
    8000278a:	948ff0ef          	jal	800018d2 <myproc>
    8000278e:	d555                	beqz	a0,8000273a <kerneltrap+0x34>
    yield();
    80002790:	f9eff0ef          	jal	80001f2e <yield>
    80002794:	b75d                	j	8000273a <kerneltrap+0x34>

0000000080002796 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002796:	1101                	addi	sp,sp,-32
    80002798:	ec06                	sd	ra,24(sp)
    8000279a:	e822                	sd	s0,16(sp)
    8000279c:	e426                	sd	s1,8(sp)
    8000279e:	1000                	addi	s0,sp,32
    800027a0:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    800027a2:	930ff0ef          	jal	800018d2 <myproc>
  switch (n) {
    800027a6:	4795                	li	a5,5
    800027a8:	0497e163          	bltu	a5,s1,800027ea <argraw+0x54>
    800027ac:	048a                	slli	s1,s1,0x2
    800027ae:	00005717          	auipc	a4,0x5
    800027b2:	fe270713          	addi	a4,a4,-30 # 80007790 <states.0+0x30>
    800027b6:	94ba                	add	s1,s1,a4
    800027b8:	409c                	lw	a5,0(s1)
    800027ba:	97ba                	add	a5,a5,a4
    800027bc:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    800027be:	6d3c                	ld	a5,88(a0)
    800027c0:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    800027c2:	60e2                	ld	ra,24(sp)
    800027c4:	6442                	ld	s0,16(sp)
    800027c6:	64a2                	ld	s1,8(sp)
    800027c8:	6105                	addi	sp,sp,32
    800027ca:	8082                	ret
    return p->trapframe->a1;
    800027cc:	6d3c                	ld	a5,88(a0)
    800027ce:	7fa8                	ld	a0,120(a5)
    800027d0:	bfcd                	j	800027c2 <argraw+0x2c>
    return p->trapframe->a2;
    800027d2:	6d3c                	ld	a5,88(a0)
    800027d4:	63c8                	ld	a0,128(a5)
    800027d6:	b7f5                	j	800027c2 <argraw+0x2c>
    return p->trapframe->a3;
    800027d8:	6d3c                	ld	a5,88(a0)
    800027da:	67c8                	ld	a0,136(a5)
    800027dc:	b7dd                	j	800027c2 <argraw+0x2c>
    return p->trapframe->a4;
    800027de:	6d3c                	ld	a5,88(a0)
    800027e0:	6bc8                	ld	a0,144(a5)
    800027e2:	b7c5                	j	800027c2 <argraw+0x2c>
    return p->trapframe->a5;
    800027e4:	6d3c                	ld	a5,88(a0)
    800027e6:	6fc8                	ld	a0,152(a5)
    800027e8:	bfe9                	j	800027c2 <argraw+0x2c>
  panic("argraw");
    800027ea:	00005517          	auipc	a0,0x5
    800027ee:	ba650513          	addi	a0,a0,-1114 # 80007390 <etext+0x390>
    800027f2:	feffd0ef          	jal	800007e0 <panic>

00000000800027f6 <readcount_init>:
{
    800027f6:	1141                	addi	sp,sp,-16
    800027f8:	e406                	sd	ra,8(sp)
    800027fa:	e022                	sd	s0,0(sp)
    800027fc:	0800                	addi	s0,sp,16
  initlock(&read_count_lock, "readcount");
    800027fe:	00005597          	auipc	a1,0x5
    80002802:	b9a58593          	addi	a1,a1,-1126 # 80007398 <etext+0x398>
    80002806:	00016517          	auipc	a0,0x16
    8000280a:	7ba50513          	addi	a0,a0,1978 # 80018fc0 <read_count_lock>
    8000280e:	b40fe0ef          	jal	80000b4e <initlock>
}
    80002812:	60a2                	ld	ra,8(sp)
    80002814:	6402                	ld	s0,0(sp)
    80002816:	0141                	addi	sp,sp,16
    80002818:	8082                	ret

000000008000281a <add_read_bytes>:
  if(bytes > 0) {
    8000281a:	00a04363          	bgtz	a0,80002820 <add_read_bytes+0x6>
    8000281e:	8082                	ret
{
    80002820:	1101                	addi	sp,sp,-32
    80002822:	ec06                	sd	ra,24(sp)
    80002824:	e822                	sd	s0,16(sp)
    80002826:	e426                	sd	s1,8(sp)
    80002828:	e04a                	sd	s2,0(sp)
    8000282a:	1000                	addi	s0,sp,32
    8000282c:	84aa                	mv	s1,a0
    acquire(&read_count_lock);
    8000282e:	00016917          	auipc	s2,0x16
    80002832:	79290913          	addi	s2,s2,1938 # 80018fc0 <read_count_lock>
    80002836:	854a                	mv	a0,s2
    80002838:	b96fe0ef          	jal	80000bce <acquire>
    total_bytes_read += bytes;
    8000283c:	00008717          	auipc	a4,0x8
    80002840:	a3470713          	addi	a4,a4,-1484 # 8000a270 <total_bytes_read>
    80002844:	631c                	ld	a5,0(a4)
    80002846:	97a6                	add	a5,a5,s1
    80002848:	e31c                	sd	a5,0(a4)
    release(&read_count_lock);
    8000284a:	854a                	mv	a0,s2
    8000284c:	c1afe0ef          	jal	80000c66 <release>
}
    80002850:	60e2                	ld	ra,24(sp)
    80002852:	6442                	ld	s0,16(sp)
    80002854:	64a2                	ld	s1,8(sp)
    80002856:	6902                	ld	s2,0(sp)
    80002858:	6105                	addi	sp,sp,32
    8000285a:	8082                	ret

000000008000285c <fetchaddr>:
{
    8000285c:	1101                	addi	sp,sp,-32
    8000285e:	ec06                	sd	ra,24(sp)
    80002860:	e822                	sd	s0,16(sp)
    80002862:	e426                	sd	s1,8(sp)
    80002864:	e04a                	sd	s2,0(sp)
    80002866:	1000                	addi	s0,sp,32
    80002868:	84aa                	mv	s1,a0
    8000286a:	892e                	mv	s2,a1
  struct proc *p = myproc();
    8000286c:	866ff0ef          	jal	800018d2 <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002870:	653c                	ld	a5,72(a0)
    80002872:	02f4f663          	bgeu	s1,a5,8000289e <fetchaddr+0x42>
    80002876:	00848713          	addi	a4,s1,8
    8000287a:	02e7e463          	bltu	a5,a4,800028a2 <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    8000287e:	46a1                	li	a3,8
    80002880:	8626                	mv	a2,s1
    80002882:	85ca                	mv	a1,s2
    80002884:	6928                	ld	a0,80(a0)
    80002886:	e45fe0ef          	jal	800016ca <copyin>
    8000288a:	00a03533          	snez	a0,a0
    8000288e:	40a00533          	neg	a0,a0
}
    80002892:	60e2                	ld	ra,24(sp)
    80002894:	6442                	ld	s0,16(sp)
    80002896:	64a2                	ld	s1,8(sp)
    80002898:	6902                	ld	s2,0(sp)
    8000289a:	6105                	addi	sp,sp,32
    8000289c:	8082                	ret
    return -1;
    8000289e:	557d                	li	a0,-1
    800028a0:	bfcd                	j	80002892 <fetchaddr+0x36>
    800028a2:	557d                	li	a0,-1
    800028a4:	b7fd                	j	80002892 <fetchaddr+0x36>

00000000800028a6 <fetchstr>:
{
    800028a6:	7179                	addi	sp,sp,-48
    800028a8:	f406                	sd	ra,40(sp)
    800028aa:	f022                	sd	s0,32(sp)
    800028ac:	ec26                	sd	s1,24(sp)
    800028ae:	e84a                	sd	s2,16(sp)
    800028b0:	e44e                	sd	s3,8(sp)
    800028b2:	1800                	addi	s0,sp,48
    800028b4:	892a                	mv	s2,a0
    800028b6:	84ae                	mv	s1,a1
    800028b8:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    800028ba:	818ff0ef          	jal	800018d2 <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    800028be:	86ce                	mv	a3,s3
    800028c0:	864a                	mv	a2,s2
    800028c2:	85a6                	mv	a1,s1
    800028c4:	6928                	ld	a0,80(a0)
    800028c6:	bc7fe0ef          	jal	8000148c <copyinstr>
    800028ca:	00054c63          	bltz	a0,800028e2 <fetchstr+0x3c>
  return strlen(buf);
    800028ce:	8526                	mv	a0,s1
    800028d0:	d42fe0ef          	jal	80000e12 <strlen>
}
    800028d4:	70a2                	ld	ra,40(sp)
    800028d6:	7402                	ld	s0,32(sp)
    800028d8:	64e2                	ld	s1,24(sp)
    800028da:	6942                	ld	s2,16(sp)
    800028dc:	69a2                	ld	s3,8(sp)
    800028de:	6145                	addi	sp,sp,48
    800028e0:	8082                	ret
    return -1;
    800028e2:	557d                	li	a0,-1
    800028e4:	bfc5                	j	800028d4 <fetchstr+0x2e>

00000000800028e6 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    800028e6:	1101                	addi	sp,sp,-32
    800028e8:	ec06                	sd	ra,24(sp)
    800028ea:	e822                	sd	s0,16(sp)
    800028ec:	e426                	sd	s1,8(sp)
    800028ee:	1000                	addi	s0,sp,32
    800028f0:	84ae                	mv	s1,a1
  *ip = argraw(n);
    800028f2:	ea5ff0ef          	jal	80002796 <argraw>
    800028f6:	c088                	sw	a0,0(s1)
}
    800028f8:	60e2                	ld	ra,24(sp)
    800028fa:	6442                	ld	s0,16(sp)
    800028fc:	64a2                	ld	s1,8(sp)
    800028fe:	6105                	addi	sp,sp,32
    80002900:	8082                	ret

0000000080002902 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002902:	1101                	addi	sp,sp,-32
    80002904:	ec06                	sd	ra,24(sp)
    80002906:	e822                	sd	s0,16(sp)
    80002908:	e426                	sd	s1,8(sp)
    8000290a:	1000                	addi	s0,sp,32
    8000290c:	84ae                	mv	s1,a1
  *ip = argraw(n);
    8000290e:	e89ff0ef          	jal	80002796 <argraw>
    80002912:	e088                	sd	a0,0(s1)
}
    80002914:	60e2                	ld	ra,24(sp)
    80002916:	6442                	ld	s0,16(sp)
    80002918:	64a2                	ld	s1,8(sp)
    8000291a:	6105                	addi	sp,sp,32
    8000291c:	8082                	ret

000000008000291e <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    8000291e:	7179                	addi	sp,sp,-48
    80002920:	f406                	sd	ra,40(sp)
    80002922:	f022                	sd	s0,32(sp)
    80002924:	ec26                	sd	s1,24(sp)
    80002926:	e84a                	sd	s2,16(sp)
    80002928:	1800                	addi	s0,sp,48
    8000292a:	84ae                	mv	s1,a1
    8000292c:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    8000292e:	fd840593          	addi	a1,s0,-40
    80002932:	fd1ff0ef          	jal	80002902 <argaddr>
  return fetchstr(addr, buf, max);
    80002936:	864a                	mv	a2,s2
    80002938:	85a6                	mv	a1,s1
    8000293a:	fd843503          	ld	a0,-40(s0)
    8000293e:	f69ff0ef          	jal	800028a6 <fetchstr>
}
    80002942:	70a2                	ld	ra,40(sp)
    80002944:	7402                	ld	s0,32(sp)
    80002946:	64e2                	ld	s1,24(sp)
    80002948:	6942                	ld	s2,16(sp)
    8000294a:	6145                	addi	sp,sp,48
    8000294c:	8082                	ret

000000008000294e <syscall>:
[SYS_getreadcount] sys_getreadcount,
};

void
syscall(void)
{
    8000294e:	1101                	addi	sp,sp,-32
    80002950:	ec06                	sd	ra,24(sp)
    80002952:	e822                	sd	s0,16(sp)
    80002954:	e426                	sd	s1,8(sp)
    80002956:	e04a                	sd	s2,0(sp)
    80002958:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    8000295a:	f79fe0ef          	jal	800018d2 <myproc>
    8000295e:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002960:	05853903          	ld	s2,88(a0)
    80002964:	0a893783          	ld	a5,168(s2)
    80002968:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    8000296c:	37fd                	addiw	a5,a5,-1
    8000296e:	4755                	li	a4,21
    80002970:	00f76f63          	bltu	a4,a5,8000298e <syscall+0x40>
    80002974:	00369713          	slli	a4,a3,0x3
    80002978:	00005797          	auipc	a5,0x5
    8000297c:	e3078793          	addi	a5,a5,-464 # 800077a8 <syscalls>
    80002980:	97ba                	add	a5,a5,a4
    80002982:	639c                	ld	a5,0(a5)
    80002984:	c789                	beqz	a5,8000298e <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002986:	9782                	jalr	a5
    80002988:	06a93823          	sd	a0,112(s2)
    8000298c:	a829                	j	800029a6 <syscall+0x58>
  } else {
    printf("%d %s: unknown sys call %d\n",
    8000298e:	15848613          	addi	a2,s1,344
    80002992:	588c                	lw	a1,48(s1)
    80002994:	00005517          	auipc	a0,0x5
    80002998:	a1450513          	addi	a0,a0,-1516 # 800073a8 <etext+0x3a8>
    8000299c:	b5ffd0ef          	jal	800004fa <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    800029a0:	6cbc                	ld	a5,88(s1)
    800029a2:	577d                	li	a4,-1
    800029a4:	fbb8                	sd	a4,112(a5)
  }
}
    800029a6:	60e2                	ld	ra,24(sp)
    800029a8:	6442                	ld	s0,16(sp)
    800029aa:	64a2                	ld	s1,8(sp)
    800029ac:	6902                	ld	s2,0(sp)
    800029ae:	6105                	addi	sp,sp,32
    800029b0:	8082                	ret

00000000800029b2 <sys_exit>:
#include "proc.h"
#include "vm.h"

uint64
sys_exit(void)
{
    800029b2:	1101                	addi	sp,sp,-32
    800029b4:	ec06                	sd	ra,24(sp)
    800029b6:	e822                	sd	s0,16(sp)
    800029b8:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    800029ba:	fec40593          	addi	a1,s0,-20
    800029be:	4501                	li	a0,0
    800029c0:	f27ff0ef          	jal	800028e6 <argint>
  kexit(n);
    800029c4:	fec42503          	lw	a0,-20(s0)
    800029c8:	e9eff0ef          	jal	80002066 <kexit>
  return 0;  // not reached
}
    800029cc:	4501                	li	a0,0
    800029ce:	60e2                	ld	ra,24(sp)
    800029d0:	6442                	ld	s0,16(sp)
    800029d2:	6105                	addi	sp,sp,32
    800029d4:	8082                	ret

00000000800029d6 <sys_getpid>:

uint64
sys_getpid(void)
{
    800029d6:	1141                	addi	sp,sp,-16
    800029d8:	e406                	sd	ra,8(sp)
    800029da:	e022                	sd	s0,0(sp)
    800029dc:	0800                	addi	s0,sp,16
  return myproc()->pid;
    800029de:	ef5fe0ef          	jal	800018d2 <myproc>
}
    800029e2:	5908                	lw	a0,48(a0)
    800029e4:	60a2                	ld	ra,8(sp)
    800029e6:	6402                	ld	s0,0(sp)
    800029e8:	0141                	addi	sp,sp,16
    800029ea:	8082                	ret

00000000800029ec <sys_fork>:

uint64
sys_fork(void)
{
    800029ec:	1141                	addi	sp,sp,-16
    800029ee:	e406                	sd	ra,8(sp)
    800029f0:	e022                	sd	s0,0(sp)
    800029f2:	0800                	addi	s0,sp,16
  return kfork();
    800029f4:	a6cff0ef          	jal	80001c60 <kfork>
}
    800029f8:	60a2                	ld	ra,8(sp)
    800029fa:	6402                	ld	s0,0(sp)
    800029fc:	0141                	addi	sp,sp,16
    800029fe:	8082                	ret

0000000080002a00 <sys_wait>:

uint64
sys_wait(void)
{
    80002a00:	1101                	addi	sp,sp,-32
    80002a02:	ec06                	sd	ra,24(sp)
    80002a04:	e822                	sd	s0,16(sp)
    80002a06:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002a08:	fe840593          	addi	a1,s0,-24
    80002a0c:	4501                	li	a0,0
    80002a0e:	ef5ff0ef          	jal	80002902 <argaddr>
  return kwait(p);
    80002a12:	fe843503          	ld	a0,-24(s0)
    80002a16:	fcaff0ef          	jal	800021e0 <kwait>
}
    80002a1a:	60e2                	ld	ra,24(sp)
    80002a1c:	6442                	ld	s0,16(sp)
    80002a1e:	6105                	addi	sp,sp,32
    80002a20:	8082                	ret

0000000080002a22 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002a22:	7179                	addi	sp,sp,-48
    80002a24:	f406                	sd	ra,40(sp)
    80002a26:	f022                	sd	s0,32(sp)
    80002a28:	ec26                	sd	s1,24(sp)
    80002a2a:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002a2c:	fd840593          	addi	a1,s0,-40
    80002a30:	4501                	li	a0,0
    80002a32:	eb5ff0ef          	jal	800028e6 <argint>
  argint(1, &t);
    80002a36:	fdc40593          	addi	a1,s0,-36
    80002a3a:	4505                	li	a0,1
    80002a3c:	eabff0ef          	jal	800028e6 <argint>
  addr = myproc()->sz;
    80002a40:	e93fe0ef          	jal	800018d2 <myproc>
    80002a44:	6524                	ld	s1,72(a0)

  if(t == SBRK_EAGER || n < 0) {
    80002a46:	fdc42703          	lw	a4,-36(s0)
    80002a4a:	4785                	li	a5,1
    80002a4c:	02f70163          	beq	a4,a5,80002a6e <sys_sbrk+0x4c>
    80002a50:	fd842783          	lw	a5,-40(s0)
    80002a54:	0007cd63          	bltz	a5,80002a6e <sys_sbrk+0x4c>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
    80002a58:	97a6                	add	a5,a5,s1
    80002a5a:	0297e863          	bltu	a5,s1,80002a8a <sys_sbrk+0x68>
      return -1;
    myproc()->sz += n;
    80002a5e:	e75fe0ef          	jal	800018d2 <myproc>
    80002a62:	fd842703          	lw	a4,-40(s0)
    80002a66:	653c                	ld	a5,72(a0)
    80002a68:	97ba                	add	a5,a5,a4
    80002a6a:	e53c                	sd	a5,72(a0)
    80002a6c:	a039                	j	80002a7a <sys_sbrk+0x58>
    if(growproc(n) < 0) {
    80002a6e:	fd842503          	lw	a0,-40(s0)
    80002a72:	99eff0ef          	jal	80001c10 <growproc>
    80002a76:	00054863          	bltz	a0,80002a86 <sys_sbrk+0x64>
  }
  return addr;
}
    80002a7a:	8526                	mv	a0,s1
    80002a7c:	70a2                	ld	ra,40(sp)
    80002a7e:	7402                	ld	s0,32(sp)
    80002a80:	64e2                	ld	s1,24(sp)
    80002a82:	6145                	addi	sp,sp,48
    80002a84:	8082                	ret
      return -1;
    80002a86:	54fd                	li	s1,-1
    80002a88:	bfcd                	j	80002a7a <sys_sbrk+0x58>
      return -1;
    80002a8a:	54fd                	li	s1,-1
    80002a8c:	b7fd                	j	80002a7a <sys_sbrk+0x58>

0000000080002a8e <sys_pause>:

uint64
sys_pause(void)
{
    80002a8e:	7139                	addi	sp,sp,-64
    80002a90:	fc06                	sd	ra,56(sp)
    80002a92:	f822                	sd	s0,48(sp)
    80002a94:	f04a                	sd	s2,32(sp)
    80002a96:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002a98:	fcc40593          	addi	a1,s0,-52
    80002a9c:	4501                	li	a0,0
    80002a9e:	e49ff0ef          	jal	800028e6 <argint>
  if(n < 0)
    80002aa2:	fcc42783          	lw	a5,-52(s0)
    80002aa6:	0607c763          	bltz	a5,80002b14 <sys_pause+0x86>
    n = 0;
  acquire(&tickslock);
    80002aaa:	00016517          	auipc	a0,0x16
    80002aae:	4fe50513          	addi	a0,a0,1278 # 80018fa8 <tickslock>
    80002ab2:	91cfe0ef          	jal	80000bce <acquire>
  ticks0 = ticks;
    80002ab6:	00007917          	auipc	s2,0x7
    80002aba:	7b292903          	lw	s2,1970(s2) # 8000a268 <ticks>
  while(ticks - ticks0 < n){
    80002abe:	fcc42783          	lw	a5,-52(s0)
    80002ac2:	cf8d                	beqz	a5,80002afc <sys_pause+0x6e>
    80002ac4:	f426                	sd	s1,40(sp)
    80002ac6:	ec4e                	sd	s3,24(sp)
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002ac8:	00016997          	auipc	s3,0x16
    80002acc:	4e098993          	addi	s3,s3,1248 # 80018fa8 <tickslock>
    80002ad0:	00007497          	auipc	s1,0x7
    80002ad4:	79848493          	addi	s1,s1,1944 # 8000a268 <ticks>
    if(killed(myproc())){
    80002ad8:	dfbfe0ef          	jal	800018d2 <myproc>
    80002adc:	edaff0ef          	jal	800021b6 <killed>
    80002ae0:	ed0d                	bnez	a0,80002b1a <sys_pause+0x8c>
    sleep(&ticks, &tickslock);
    80002ae2:	85ce                	mv	a1,s3
    80002ae4:	8526                	mv	a0,s1
    80002ae6:	c74ff0ef          	jal	80001f5a <sleep>
  while(ticks - ticks0 < n){
    80002aea:	409c                	lw	a5,0(s1)
    80002aec:	412787bb          	subw	a5,a5,s2
    80002af0:	fcc42703          	lw	a4,-52(s0)
    80002af4:	fee7e2e3          	bltu	a5,a4,80002ad8 <sys_pause+0x4a>
    80002af8:	74a2                	ld	s1,40(sp)
    80002afa:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002afc:	00016517          	auipc	a0,0x16
    80002b00:	4ac50513          	addi	a0,a0,1196 # 80018fa8 <tickslock>
    80002b04:	962fe0ef          	jal	80000c66 <release>
  return 0;
    80002b08:	4501                	li	a0,0
}
    80002b0a:	70e2                	ld	ra,56(sp)
    80002b0c:	7442                	ld	s0,48(sp)
    80002b0e:	7902                	ld	s2,32(sp)
    80002b10:	6121                	addi	sp,sp,64
    80002b12:	8082                	ret
    n = 0;
    80002b14:	fc042623          	sw	zero,-52(s0)
    80002b18:	bf49                	j	80002aaa <sys_pause+0x1c>
      release(&tickslock);
    80002b1a:	00016517          	auipc	a0,0x16
    80002b1e:	48e50513          	addi	a0,a0,1166 # 80018fa8 <tickslock>
    80002b22:	944fe0ef          	jal	80000c66 <release>
      return -1;
    80002b26:	557d                	li	a0,-1
    80002b28:	74a2                	ld	s1,40(sp)
    80002b2a:	69e2                	ld	s3,24(sp)
    80002b2c:	bff9                	j	80002b0a <sys_pause+0x7c>

0000000080002b2e <sys_kill>:

uint64
sys_kill(void)
{
    80002b2e:	1101                	addi	sp,sp,-32
    80002b30:	ec06                	sd	ra,24(sp)
    80002b32:	e822                	sd	s0,16(sp)
    80002b34:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002b36:	fec40593          	addi	a1,s0,-20
    80002b3a:	4501                	li	a0,0
    80002b3c:	dabff0ef          	jal	800028e6 <argint>
  return kkill(pid);
    80002b40:	fec42503          	lw	a0,-20(s0)
    80002b44:	de8ff0ef          	jal	8000212c <kkill>
}
    80002b48:	60e2                	ld	ra,24(sp)
    80002b4a:	6442                	ld	s0,16(sp)
    80002b4c:	6105                	addi	sp,sp,32
    80002b4e:	8082                	ret

0000000080002b50 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002b50:	1101                	addi	sp,sp,-32
    80002b52:	ec06                	sd	ra,24(sp)
    80002b54:	e822                	sd	s0,16(sp)
    80002b56:	e426                	sd	s1,8(sp)
    80002b58:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002b5a:	00016517          	auipc	a0,0x16
    80002b5e:	44e50513          	addi	a0,a0,1102 # 80018fa8 <tickslock>
    80002b62:	86cfe0ef          	jal	80000bce <acquire>
  xticks = ticks;
    80002b66:	00007497          	auipc	s1,0x7
    80002b6a:	7024a483          	lw	s1,1794(s1) # 8000a268 <ticks>
  release(&tickslock);
    80002b6e:	00016517          	auipc	a0,0x16
    80002b72:	43a50513          	addi	a0,a0,1082 # 80018fa8 <tickslock>
    80002b76:	8f0fe0ef          	jal	80000c66 <release>
  return xticks;
}
    80002b7a:	02049513          	slli	a0,s1,0x20
    80002b7e:	9101                	srli	a0,a0,0x20
    80002b80:	60e2                	ld	ra,24(sp)
    80002b82:	6442                	ld	s0,16(sp)
    80002b84:	64a2                	ld	s1,8(sp)
    80002b86:	6105                	addi	sp,sp,32
    80002b88:	8082                	ret

0000000080002b8a <sys_getreadcount>:

// return the total number of bytes read by read() system calls
uint64
sys_getreadcount(void)
{
    80002b8a:	1101                	addi	sp,sp,-32
    80002b8c:	ec06                	sd	ra,24(sp)
    80002b8e:	e822                	sd	s0,16(sp)
    80002b90:	e426                	sd	s1,8(sp)
    80002b92:	1000                	addi	s0,sp,32
  extern uint64 total_bytes_read;
  extern struct spinlock read_count_lock;
  uint64 count;
  
  acquire(&read_count_lock);
    80002b94:	00016517          	auipc	a0,0x16
    80002b98:	42c50513          	addi	a0,a0,1068 # 80018fc0 <read_count_lock>
    80002b9c:	832fe0ef          	jal	80000bce <acquire>
  count = total_bytes_read;
    80002ba0:	00007497          	auipc	s1,0x7
    80002ba4:	6d04b483          	ld	s1,1744(s1) # 8000a270 <total_bytes_read>
  release(&read_count_lock);
    80002ba8:	00016517          	auipc	a0,0x16
    80002bac:	41850513          	addi	a0,a0,1048 # 80018fc0 <read_count_lock>
    80002bb0:	8b6fe0ef          	jal	80000c66 <release>
  return count;
}
    80002bb4:	8526                	mv	a0,s1
    80002bb6:	60e2                	ld	ra,24(sp)
    80002bb8:	6442                	ld	s0,16(sp)
    80002bba:	64a2                	ld	s1,8(sp)
    80002bbc:	6105                	addi	sp,sp,32
    80002bbe:	8082                	ret

0000000080002bc0 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002bc0:	7179                	addi	sp,sp,-48
    80002bc2:	f406                	sd	ra,40(sp)
    80002bc4:	f022                	sd	s0,32(sp)
    80002bc6:	ec26                	sd	s1,24(sp)
    80002bc8:	e84a                	sd	s2,16(sp)
    80002bca:	e44e                	sd	s3,8(sp)
    80002bcc:	e052                	sd	s4,0(sp)
    80002bce:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002bd0:	00004597          	auipc	a1,0x4
    80002bd4:	7f858593          	addi	a1,a1,2040 # 800073c8 <etext+0x3c8>
    80002bd8:	00016517          	auipc	a0,0x16
    80002bdc:	40050513          	addi	a0,a0,1024 # 80018fd8 <bcache>
    80002be0:	f6ffd0ef          	jal	80000b4e <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002be4:	0001e797          	auipc	a5,0x1e
    80002be8:	3f478793          	addi	a5,a5,1012 # 80020fd8 <bcache+0x8000>
    80002bec:	0001e717          	auipc	a4,0x1e
    80002bf0:	65470713          	addi	a4,a4,1620 # 80021240 <bcache+0x8268>
    80002bf4:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002bf8:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002bfc:	00016497          	auipc	s1,0x16
    80002c00:	3f448493          	addi	s1,s1,1012 # 80018ff0 <bcache+0x18>
    b->next = bcache.head.next;
    80002c04:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002c06:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002c08:	00004a17          	auipc	s4,0x4
    80002c0c:	7c8a0a13          	addi	s4,s4,1992 # 800073d0 <etext+0x3d0>
    b->next = bcache.head.next;
    80002c10:	2b893783          	ld	a5,696(s2)
    80002c14:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002c16:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002c1a:	85d2                	mv	a1,s4
    80002c1c:	01048513          	addi	a0,s1,16
    80002c20:	322010ef          	jal	80003f42 <initsleeplock>
    bcache.head.next->prev = b;
    80002c24:	2b893783          	ld	a5,696(s2)
    80002c28:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002c2a:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002c2e:	45848493          	addi	s1,s1,1112
    80002c32:	fd349fe3          	bne	s1,s3,80002c10 <binit+0x50>
  }
}
    80002c36:	70a2                	ld	ra,40(sp)
    80002c38:	7402                	ld	s0,32(sp)
    80002c3a:	64e2                	ld	s1,24(sp)
    80002c3c:	6942                	ld	s2,16(sp)
    80002c3e:	69a2                	ld	s3,8(sp)
    80002c40:	6a02                	ld	s4,0(sp)
    80002c42:	6145                	addi	sp,sp,48
    80002c44:	8082                	ret

0000000080002c46 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002c46:	7179                	addi	sp,sp,-48
    80002c48:	f406                	sd	ra,40(sp)
    80002c4a:	f022                	sd	s0,32(sp)
    80002c4c:	ec26                	sd	s1,24(sp)
    80002c4e:	e84a                	sd	s2,16(sp)
    80002c50:	e44e                	sd	s3,8(sp)
    80002c52:	1800                	addi	s0,sp,48
    80002c54:	892a                	mv	s2,a0
    80002c56:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002c58:	00016517          	auipc	a0,0x16
    80002c5c:	38050513          	addi	a0,a0,896 # 80018fd8 <bcache>
    80002c60:	f6ffd0ef          	jal	80000bce <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002c64:	0001e497          	auipc	s1,0x1e
    80002c68:	62c4b483          	ld	s1,1580(s1) # 80021290 <bcache+0x82b8>
    80002c6c:	0001e797          	auipc	a5,0x1e
    80002c70:	5d478793          	addi	a5,a5,1492 # 80021240 <bcache+0x8268>
    80002c74:	02f48b63          	beq	s1,a5,80002caa <bread+0x64>
    80002c78:	873e                	mv	a4,a5
    80002c7a:	a021                	j	80002c82 <bread+0x3c>
    80002c7c:	68a4                	ld	s1,80(s1)
    80002c7e:	02e48663          	beq	s1,a4,80002caa <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80002c82:	449c                	lw	a5,8(s1)
    80002c84:	ff279ce3          	bne	a5,s2,80002c7c <bread+0x36>
    80002c88:	44dc                	lw	a5,12(s1)
    80002c8a:	ff3799e3          	bne	a5,s3,80002c7c <bread+0x36>
      b->refcnt++;
    80002c8e:	40bc                	lw	a5,64(s1)
    80002c90:	2785                	addiw	a5,a5,1
    80002c92:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002c94:	00016517          	auipc	a0,0x16
    80002c98:	34450513          	addi	a0,a0,836 # 80018fd8 <bcache>
    80002c9c:	fcbfd0ef          	jal	80000c66 <release>
      acquiresleep(&b->lock);
    80002ca0:	01048513          	addi	a0,s1,16
    80002ca4:	2d4010ef          	jal	80003f78 <acquiresleep>
      return b;
    80002ca8:	a889                	j	80002cfa <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002caa:	0001e497          	auipc	s1,0x1e
    80002cae:	5de4b483          	ld	s1,1502(s1) # 80021288 <bcache+0x82b0>
    80002cb2:	0001e797          	auipc	a5,0x1e
    80002cb6:	58e78793          	addi	a5,a5,1422 # 80021240 <bcache+0x8268>
    80002cba:	00f48863          	beq	s1,a5,80002cca <bread+0x84>
    80002cbe:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80002cc0:	40bc                	lw	a5,64(s1)
    80002cc2:	cb91                	beqz	a5,80002cd6 <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002cc4:	64a4                	ld	s1,72(s1)
    80002cc6:	fee49de3          	bne	s1,a4,80002cc0 <bread+0x7a>
  panic("bget: no buffers");
    80002cca:	00004517          	auipc	a0,0x4
    80002cce:	70e50513          	addi	a0,a0,1806 # 800073d8 <etext+0x3d8>
    80002cd2:	b0ffd0ef          	jal	800007e0 <panic>
      b->dev = dev;
    80002cd6:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002cda:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002cde:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002ce2:	4785                	li	a5,1
    80002ce4:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002ce6:	00016517          	auipc	a0,0x16
    80002cea:	2f250513          	addi	a0,a0,754 # 80018fd8 <bcache>
    80002cee:	f79fd0ef          	jal	80000c66 <release>
      acquiresleep(&b->lock);
    80002cf2:	01048513          	addi	a0,s1,16
    80002cf6:	282010ef          	jal	80003f78 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002cfa:	409c                	lw	a5,0(s1)
    80002cfc:	cb89                	beqz	a5,80002d0e <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002cfe:	8526                	mv	a0,s1
    80002d00:	70a2                	ld	ra,40(sp)
    80002d02:	7402                	ld	s0,32(sp)
    80002d04:	64e2                	ld	s1,24(sp)
    80002d06:	6942                	ld	s2,16(sp)
    80002d08:	69a2                	ld	s3,8(sp)
    80002d0a:	6145                	addi	sp,sp,48
    80002d0c:	8082                	ret
    virtio_disk_rw(b, 0);
    80002d0e:	4581                	li	a1,0
    80002d10:	8526                	mv	a0,s1
    80002d12:	2df020ef          	jal	800057f0 <virtio_disk_rw>
    b->valid = 1;
    80002d16:	4785                	li	a5,1
    80002d18:	c09c                	sw	a5,0(s1)
  return b;
    80002d1a:	b7d5                	j	80002cfe <bread+0xb8>

0000000080002d1c <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002d1c:	1101                	addi	sp,sp,-32
    80002d1e:	ec06                	sd	ra,24(sp)
    80002d20:	e822                	sd	s0,16(sp)
    80002d22:	e426                	sd	s1,8(sp)
    80002d24:	1000                	addi	s0,sp,32
    80002d26:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002d28:	0541                	addi	a0,a0,16
    80002d2a:	2cc010ef          	jal	80003ff6 <holdingsleep>
    80002d2e:	c911                	beqz	a0,80002d42 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002d30:	4585                	li	a1,1
    80002d32:	8526                	mv	a0,s1
    80002d34:	2bd020ef          	jal	800057f0 <virtio_disk_rw>
}
    80002d38:	60e2                	ld	ra,24(sp)
    80002d3a:	6442                	ld	s0,16(sp)
    80002d3c:	64a2                	ld	s1,8(sp)
    80002d3e:	6105                	addi	sp,sp,32
    80002d40:	8082                	ret
    panic("bwrite");
    80002d42:	00004517          	auipc	a0,0x4
    80002d46:	6ae50513          	addi	a0,a0,1710 # 800073f0 <etext+0x3f0>
    80002d4a:	a97fd0ef          	jal	800007e0 <panic>

0000000080002d4e <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002d4e:	1101                	addi	sp,sp,-32
    80002d50:	ec06                	sd	ra,24(sp)
    80002d52:	e822                	sd	s0,16(sp)
    80002d54:	e426                	sd	s1,8(sp)
    80002d56:	e04a                	sd	s2,0(sp)
    80002d58:	1000                	addi	s0,sp,32
    80002d5a:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002d5c:	01050913          	addi	s2,a0,16
    80002d60:	854a                	mv	a0,s2
    80002d62:	294010ef          	jal	80003ff6 <holdingsleep>
    80002d66:	c135                	beqz	a0,80002dca <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80002d68:	854a                	mv	a0,s2
    80002d6a:	254010ef          	jal	80003fbe <releasesleep>

  acquire(&bcache.lock);
    80002d6e:	00016517          	auipc	a0,0x16
    80002d72:	26a50513          	addi	a0,a0,618 # 80018fd8 <bcache>
    80002d76:	e59fd0ef          	jal	80000bce <acquire>
  b->refcnt--;
    80002d7a:	40bc                	lw	a5,64(s1)
    80002d7c:	37fd                	addiw	a5,a5,-1
    80002d7e:	0007871b          	sext.w	a4,a5
    80002d82:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002d84:	e71d                	bnez	a4,80002db2 <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002d86:	68b8                	ld	a4,80(s1)
    80002d88:	64bc                	ld	a5,72(s1)
    80002d8a:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002d8c:	68b8                	ld	a4,80(s1)
    80002d8e:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002d90:	0001e797          	auipc	a5,0x1e
    80002d94:	24878793          	addi	a5,a5,584 # 80020fd8 <bcache+0x8000>
    80002d98:	2b87b703          	ld	a4,696(a5)
    80002d9c:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002d9e:	0001e717          	auipc	a4,0x1e
    80002da2:	4a270713          	addi	a4,a4,1186 # 80021240 <bcache+0x8268>
    80002da6:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002da8:	2b87b703          	ld	a4,696(a5)
    80002dac:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002dae:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80002db2:	00016517          	auipc	a0,0x16
    80002db6:	22650513          	addi	a0,a0,550 # 80018fd8 <bcache>
    80002dba:	eadfd0ef          	jal	80000c66 <release>
}
    80002dbe:	60e2                	ld	ra,24(sp)
    80002dc0:	6442                	ld	s0,16(sp)
    80002dc2:	64a2                	ld	s1,8(sp)
    80002dc4:	6902                	ld	s2,0(sp)
    80002dc6:	6105                	addi	sp,sp,32
    80002dc8:	8082                	ret
    panic("brelse");
    80002dca:	00004517          	auipc	a0,0x4
    80002dce:	62e50513          	addi	a0,a0,1582 # 800073f8 <etext+0x3f8>
    80002dd2:	a0ffd0ef          	jal	800007e0 <panic>

0000000080002dd6 <bpin>:

void
bpin(struct buf *b) {
    80002dd6:	1101                	addi	sp,sp,-32
    80002dd8:	ec06                	sd	ra,24(sp)
    80002dda:	e822                	sd	s0,16(sp)
    80002ddc:	e426                	sd	s1,8(sp)
    80002dde:	1000                	addi	s0,sp,32
    80002de0:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002de2:	00016517          	auipc	a0,0x16
    80002de6:	1f650513          	addi	a0,a0,502 # 80018fd8 <bcache>
    80002dea:	de5fd0ef          	jal	80000bce <acquire>
  b->refcnt++;
    80002dee:	40bc                	lw	a5,64(s1)
    80002df0:	2785                	addiw	a5,a5,1
    80002df2:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002df4:	00016517          	auipc	a0,0x16
    80002df8:	1e450513          	addi	a0,a0,484 # 80018fd8 <bcache>
    80002dfc:	e6bfd0ef          	jal	80000c66 <release>
}
    80002e00:	60e2                	ld	ra,24(sp)
    80002e02:	6442                	ld	s0,16(sp)
    80002e04:	64a2                	ld	s1,8(sp)
    80002e06:	6105                	addi	sp,sp,32
    80002e08:	8082                	ret

0000000080002e0a <bunpin>:

void
bunpin(struct buf *b) {
    80002e0a:	1101                	addi	sp,sp,-32
    80002e0c:	ec06                	sd	ra,24(sp)
    80002e0e:	e822                	sd	s0,16(sp)
    80002e10:	e426                	sd	s1,8(sp)
    80002e12:	1000                	addi	s0,sp,32
    80002e14:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002e16:	00016517          	auipc	a0,0x16
    80002e1a:	1c250513          	addi	a0,a0,450 # 80018fd8 <bcache>
    80002e1e:	db1fd0ef          	jal	80000bce <acquire>
  b->refcnt--;
    80002e22:	40bc                	lw	a5,64(s1)
    80002e24:	37fd                	addiw	a5,a5,-1
    80002e26:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002e28:	00016517          	auipc	a0,0x16
    80002e2c:	1b050513          	addi	a0,a0,432 # 80018fd8 <bcache>
    80002e30:	e37fd0ef          	jal	80000c66 <release>
}
    80002e34:	60e2                	ld	ra,24(sp)
    80002e36:	6442                	ld	s0,16(sp)
    80002e38:	64a2                	ld	s1,8(sp)
    80002e3a:	6105                	addi	sp,sp,32
    80002e3c:	8082                	ret

0000000080002e3e <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002e3e:	1101                	addi	sp,sp,-32
    80002e40:	ec06                	sd	ra,24(sp)
    80002e42:	e822                	sd	s0,16(sp)
    80002e44:	e426                	sd	s1,8(sp)
    80002e46:	e04a                	sd	s2,0(sp)
    80002e48:	1000                	addi	s0,sp,32
    80002e4a:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002e4c:	00d5d59b          	srliw	a1,a1,0xd
    80002e50:	0001f797          	auipc	a5,0x1f
    80002e54:	8647a783          	lw	a5,-1948(a5) # 800216b4 <sb+0x1c>
    80002e58:	9dbd                	addw	a1,a1,a5
    80002e5a:	dedff0ef          	jal	80002c46 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002e5e:	0074f713          	andi	a4,s1,7
    80002e62:	4785                	li	a5,1
    80002e64:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    80002e68:	14ce                	slli	s1,s1,0x33
    80002e6a:	90d9                	srli	s1,s1,0x36
    80002e6c:	00950733          	add	a4,a0,s1
    80002e70:	05874703          	lbu	a4,88(a4)
    80002e74:	00e7f6b3          	and	a3,a5,a4
    80002e78:	c29d                	beqz	a3,80002e9e <bfree+0x60>
    80002e7a:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80002e7c:	94aa                	add	s1,s1,a0
    80002e7e:	fff7c793          	not	a5,a5
    80002e82:	8f7d                	and	a4,a4,a5
    80002e84:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80002e88:	7f9000ef          	jal	80003e80 <log_write>
  brelse(bp);
    80002e8c:	854a                	mv	a0,s2
    80002e8e:	ec1ff0ef          	jal	80002d4e <brelse>
}
    80002e92:	60e2                	ld	ra,24(sp)
    80002e94:	6442                	ld	s0,16(sp)
    80002e96:	64a2                	ld	s1,8(sp)
    80002e98:	6902                	ld	s2,0(sp)
    80002e9a:	6105                	addi	sp,sp,32
    80002e9c:	8082                	ret
    panic("freeing free block");
    80002e9e:	00004517          	auipc	a0,0x4
    80002ea2:	56250513          	addi	a0,a0,1378 # 80007400 <etext+0x400>
    80002ea6:	93bfd0ef          	jal	800007e0 <panic>

0000000080002eaa <balloc>:
{
    80002eaa:	711d                	addi	sp,sp,-96
    80002eac:	ec86                	sd	ra,88(sp)
    80002eae:	e8a2                	sd	s0,80(sp)
    80002eb0:	e4a6                	sd	s1,72(sp)
    80002eb2:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80002eb4:	0001e797          	auipc	a5,0x1e
    80002eb8:	7e87a783          	lw	a5,2024(a5) # 8002169c <sb+0x4>
    80002ebc:	0e078f63          	beqz	a5,80002fba <balloc+0x110>
    80002ec0:	e0ca                	sd	s2,64(sp)
    80002ec2:	fc4e                	sd	s3,56(sp)
    80002ec4:	f852                	sd	s4,48(sp)
    80002ec6:	f456                	sd	s5,40(sp)
    80002ec8:	f05a                	sd	s6,32(sp)
    80002eca:	ec5e                	sd	s7,24(sp)
    80002ecc:	e862                	sd	s8,16(sp)
    80002ece:	e466                	sd	s9,8(sp)
    80002ed0:	8baa                	mv	s7,a0
    80002ed2:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80002ed4:	0001eb17          	auipc	s6,0x1e
    80002ed8:	7c4b0b13          	addi	s6,s6,1988 # 80021698 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002edc:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    80002ede:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002ee0:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80002ee2:	6c89                	lui	s9,0x2
    80002ee4:	a0b5                	j	80002f50 <balloc+0xa6>
        bp->data[bi/8] |= m;  // Mark block in use.
    80002ee6:	97ca                	add	a5,a5,s2
    80002ee8:	8e55                	or	a2,a2,a3
    80002eea:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80002eee:	854a                	mv	a0,s2
    80002ef0:	791000ef          	jal	80003e80 <log_write>
        brelse(bp);
    80002ef4:	854a                	mv	a0,s2
    80002ef6:	e59ff0ef          	jal	80002d4e <brelse>
  bp = bread(dev, bno);
    80002efa:	85a6                	mv	a1,s1
    80002efc:	855e                	mv	a0,s7
    80002efe:	d49ff0ef          	jal	80002c46 <bread>
    80002f02:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002f04:	40000613          	li	a2,1024
    80002f08:	4581                	li	a1,0
    80002f0a:	05850513          	addi	a0,a0,88
    80002f0e:	d95fd0ef          	jal	80000ca2 <memset>
  log_write(bp);
    80002f12:	854a                	mv	a0,s2
    80002f14:	76d000ef          	jal	80003e80 <log_write>
  brelse(bp);
    80002f18:	854a                	mv	a0,s2
    80002f1a:	e35ff0ef          	jal	80002d4e <brelse>
}
    80002f1e:	6906                	ld	s2,64(sp)
    80002f20:	79e2                	ld	s3,56(sp)
    80002f22:	7a42                	ld	s4,48(sp)
    80002f24:	7aa2                	ld	s5,40(sp)
    80002f26:	7b02                	ld	s6,32(sp)
    80002f28:	6be2                	ld	s7,24(sp)
    80002f2a:	6c42                	ld	s8,16(sp)
    80002f2c:	6ca2                	ld	s9,8(sp)
}
    80002f2e:	8526                	mv	a0,s1
    80002f30:	60e6                	ld	ra,88(sp)
    80002f32:	6446                	ld	s0,80(sp)
    80002f34:	64a6                	ld	s1,72(sp)
    80002f36:	6125                	addi	sp,sp,96
    80002f38:	8082                	ret
    brelse(bp);
    80002f3a:	854a                	mv	a0,s2
    80002f3c:	e13ff0ef          	jal	80002d4e <brelse>
  for(b = 0; b < sb.size; b += BPB){
    80002f40:	015c87bb          	addw	a5,s9,s5
    80002f44:	00078a9b          	sext.w	s5,a5
    80002f48:	004b2703          	lw	a4,4(s6)
    80002f4c:	04eaff63          	bgeu	s5,a4,80002faa <balloc+0x100>
    bp = bread(dev, BBLOCK(b, sb));
    80002f50:	41fad79b          	sraiw	a5,s5,0x1f
    80002f54:	0137d79b          	srliw	a5,a5,0x13
    80002f58:	015787bb          	addw	a5,a5,s5
    80002f5c:	40d7d79b          	sraiw	a5,a5,0xd
    80002f60:	01cb2583          	lw	a1,28(s6)
    80002f64:	9dbd                	addw	a1,a1,a5
    80002f66:	855e                	mv	a0,s7
    80002f68:	cdfff0ef          	jal	80002c46 <bread>
    80002f6c:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002f6e:	004b2503          	lw	a0,4(s6)
    80002f72:	000a849b          	sext.w	s1,s5
    80002f76:	8762                	mv	a4,s8
    80002f78:	fca4f1e3          	bgeu	s1,a0,80002f3a <balloc+0x90>
      m = 1 << (bi % 8);
    80002f7c:	00777693          	andi	a3,a4,7
    80002f80:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80002f84:	41f7579b          	sraiw	a5,a4,0x1f
    80002f88:	01d7d79b          	srliw	a5,a5,0x1d
    80002f8c:	9fb9                	addw	a5,a5,a4
    80002f8e:	4037d79b          	sraiw	a5,a5,0x3
    80002f92:	00f90633          	add	a2,s2,a5
    80002f96:	05864603          	lbu	a2,88(a2)
    80002f9a:	00c6f5b3          	and	a1,a3,a2
    80002f9e:	d5a1                	beqz	a1,80002ee6 <balloc+0x3c>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002fa0:	2705                	addiw	a4,a4,1
    80002fa2:	2485                	addiw	s1,s1,1
    80002fa4:	fd471ae3          	bne	a4,s4,80002f78 <balloc+0xce>
    80002fa8:	bf49                	j	80002f3a <balloc+0x90>
    80002faa:	6906                	ld	s2,64(sp)
    80002fac:	79e2                	ld	s3,56(sp)
    80002fae:	7a42                	ld	s4,48(sp)
    80002fb0:	7aa2                	ld	s5,40(sp)
    80002fb2:	7b02                	ld	s6,32(sp)
    80002fb4:	6be2                	ld	s7,24(sp)
    80002fb6:	6c42                	ld	s8,16(sp)
    80002fb8:	6ca2                	ld	s9,8(sp)
  printf("balloc: out of blocks\n");
    80002fba:	00004517          	auipc	a0,0x4
    80002fbe:	45e50513          	addi	a0,a0,1118 # 80007418 <etext+0x418>
    80002fc2:	d38fd0ef          	jal	800004fa <printf>
  return 0;
    80002fc6:	4481                	li	s1,0
    80002fc8:	b79d                	j	80002f2e <balloc+0x84>

0000000080002fca <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80002fca:	7179                	addi	sp,sp,-48
    80002fcc:	f406                	sd	ra,40(sp)
    80002fce:	f022                	sd	s0,32(sp)
    80002fd0:	ec26                	sd	s1,24(sp)
    80002fd2:	e84a                	sd	s2,16(sp)
    80002fd4:	e44e                	sd	s3,8(sp)
    80002fd6:	1800                	addi	s0,sp,48
    80002fd8:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80002fda:	47ad                	li	a5,11
    80002fdc:	02b7e663          	bltu	a5,a1,80003008 <bmap+0x3e>
    if((addr = ip->addrs[bn]) == 0){
    80002fe0:	02059793          	slli	a5,a1,0x20
    80002fe4:	01e7d593          	srli	a1,a5,0x1e
    80002fe8:	00b504b3          	add	s1,a0,a1
    80002fec:	0504a903          	lw	s2,80(s1)
    80002ff0:	06091a63          	bnez	s2,80003064 <bmap+0x9a>
      addr = balloc(ip->dev);
    80002ff4:	4108                	lw	a0,0(a0)
    80002ff6:	eb5ff0ef          	jal	80002eaa <balloc>
    80002ffa:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80002ffe:	06090363          	beqz	s2,80003064 <bmap+0x9a>
        return 0;
      ip->addrs[bn] = addr;
    80003002:	0524a823          	sw	s2,80(s1)
    80003006:	a8b9                	j	80003064 <bmap+0x9a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003008:	ff45849b          	addiw	s1,a1,-12
    8000300c:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    80003010:	0ff00793          	li	a5,255
    80003014:	06e7ee63          	bltu	a5,a4,80003090 <bmap+0xc6>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    80003018:	08052903          	lw	s2,128(a0)
    8000301c:	00091d63          	bnez	s2,80003036 <bmap+0x6c>
      addr = balloc(ip->dev);
    80003020:	4108                	lw	a0,0(a0)
    80003022:	e89ff0ef          	jal	80002eaa <balloc>
    80003026:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    8000302a:	02090d63          	beqz	s2,80003064 <bmap+0x9a>
    8000302e:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003030:	0929a023          	sw	s2,128(s3)
    80003034:	a011                	j	80003038 <bmap+0x6e>
    80003036:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80003038:	85ca                	mv	a1,s2
    8000303a:	0009a503          	lw	a0,0(s3)
    8000303e:	c09ff0ef          	jal	80002c46 <bread>
    80003042:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    80003044:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    80003048:	02049713          	slli	a4,s1,0x20
    8000304c:	01e75593          	srli	a1,a4,0x1e
    80003050:	00b784b3          	add	s1,a5,a1
    80003054:	0004a903          	lw	s2,0(s1)
    80003058:	00090e63          	beqz	s2,80003074 <bmap+0xaa>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    8000305c:	8552                	mv	a0,s4
    8000305e:	cf1ff0ef          	jal	80002d4e <brelse>
    return addr;
    80003062:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003064:	854a                	mv	a0,s2
    80003066:	70a2                	ld	ra,40(sp)
    80003068:	7402                	ld	s0,32(sp)
    8000306a:	64e2                	ld	s1,24(sp)
    8000306c:	6942                	ld	s2,16(sp)
    8000306e:	69a2                	ld	s3,8(sp)
    80003070:	6145                	addi	sp,sp,48
    80003072:	8082                	ret
      addr = balloc(ip->dev);
    80003074:	0009a503          	lw	a0,0(s3)
    80003078:	e33ff0ef          	jal	80002eaa <balloc>
    8000307c:	0005091b          	sext.w	s2,a0
      if(addr){
    80003080:	fc090ee3          	beqz	s2,8000305c <bmap+0x92>
        a[bn] = addr;
    80003084:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    80003088:	8552                	mv	a0,s4
    8000308a:	5f7000ef          	jal	80003e80 <log_write>
    8000308e:	b7f9                	j	8000305c <bmap+0x92>
    80003090:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003092:	00004517          	auipc	a0,0x4
    80003096:	39e50513          	addi	a0,a0,926 # 80007430 <etext+0x430>
    8000309a:	f46fd0ef          	jal	800007e0 <panic>

000000008000309e <iget>:
{
    8000309e:	7179                	addi	sp,sp,-48
    800030a0:	f406                	sd	ra,40(sp)
    800030a2:	f022                	sd	s0,32(sp)
    800030a4:	ec26                	sd	s1,24(sp)
    800030a6:	e84a                	sd	s2,16(sp)
    800030a8:	e44e                	sd	s3,8(sp)
    800030aa:	e052                	sd	s4,0(sp)
    800030ac:	1800                	addi	s0,sp,48
    800030ae:	89aa                	mv	s3,a0
    800030b0:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800030b2:	0001e517          	auipc	a0,0x1e
    800030b6:	60650513          	addi	a0,a0,1542 # 800216b8 <itable>
    800030ba:	b15fd0ef          	jal	80000bce <acquire>
  empty = 0;
    800030be:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800030c0:	0001e497          	auipc	s1,0x1e
    800030c4:	61048493          	addi	s1,s1,1552 # 800216d0 <itable+0x18>
    800030c8:	00020697          	auipc	a3,0x20
    800030cc:	09868693          	addi	a3,a3,152 # 80023160 <log>
    800030d0:	a039                	j	800030de <iget+0x40>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800030d2:	02090963          	beqz	s2,80003104 <iget+0x66>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800030d6:	08848493          	addi	s1,s1,136
    800030da:	02d48863          	beq	s1,a3,8000310a <iget+0x6c>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    800030de:	449c                	lw	a5,8(s1)
    800030e0:	fef059e3          	blez	a5,800030d2 <iget+0x34>
    800030e4:	4098                	lw	a4,0(s1)
    800030e6:	ff3716e3          	bne	a4,s3,800030d2 <iget+0x34>
    800030ea:	40d8                	lw	a4,4(s1)
    800030ec:	ff4713e3          	bne	a4,s4,800030d2 <iget+0x34>
      ip->ref++;
    800030f0:	2785                	addiw	a5,a5,1
    800030f2:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800030f4:	0001e517          	auipc	a0,0x1e
    800030f8:	5c450513          	addi	a0,a0,1476 # 800216b8 <itable>
    800030fc:	b6bfd0ef          	jal	80000c66 <release>
      return ip;
    80003100:	8926                	mv	s2,s1
    80003102:	a02d                	j	8000312c <iget+0x8e>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80003104:	fbe9                	bnez	a5,800030d6 <iget+0x38>
      empty = ip;
    80003106:	8926                	mv	s2,s1
    80003108:	b7f9                	j	800030d6 <iget+0x38>
  if(empty == 0)
    8000310a:	02090a63          	beqz	s2,8000313e <iget+0xa0>
  ip->dev = dev;
    8000310e:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80003112:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    80003116:	4785                	li	a5,1
    80003118:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    8000311c:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    80003120:	0001e517          	auipc	a0,0x1e
    80003124:	59850513          	addi	a0,a0,1432 # 800216b8 <itable>
    80003128:	b3ffd0ef          	jal	80000c66 <release>
}
    8000312c:	854a                	mv	a0,s2
    8000312e:	70a2                	ld	ra,40(sp)
    80003130:	7402                	ld	s0,32(sp)
    80003132:	64e2                	ld	s1,24(sp)
    80003134:	6942                	ld	s2,16(sp)
    80003136:	69a2                	ld	s3,8(sp)
    80003138:	6a02                	ld	s4,0(sp)
    8000313a:	6145                	addi	sp,sp,48
    8000313c:	8082                	ret
    panic("iget: no inodes");
    8000313e:	00004517          	auipc	a0,0x4
    80003142:	30a50513          	addi	a0,a0,778 # 80007448 <etext+0x448>
    80003146:	e9afd0ef          	jal	800007e0 <panic>

000000008000314a <iinit>:
{
    8000314a:	7179                	addi	sp,sp,-48
    8000314c:	f406                	sd	ra,40(sp)
    8000314e:	f022                	sd	s0,32(sp)
    80003150:	ec26                	sd	s1,24(sp)
    80003152:	e84a                	sd	s2,16(sp)
    80003154:	e44e                	sd	s3,8(sp)
    80003156:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003158:	00004597          	auipc	a1,0x4
    8000315c:	30058593          	addi	a1,a1,768 # 80007458 <etext+0x458>
    80003160:	0001e517          	auipc	a0,0x1e
    80003164:	55850513          	addi	a0,a0,1368 # 800216b8 <itable>
    80003168:	9e7fd0ef          	jal	80000b4e <initlock>
  for(i = 0; i < NINODE; i++) {
    8000316c:	0001e497          	auipc	s1,0x1e
    80003170:	57448493          	addi	s1,s1,1396 # 800216e0 <itable+0x28>
    80003174:	00020997          	auipc	s3,0x20
    80003178:	ffc98993          	addi	s3,s3,-4 # 80023170 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    8000317c:	00004917          	auipc	s2,0x4
    80003180:	2e490913          	addi	s2,s2,740 # 80007460 <etext+0x460>
    80003184:	85ca                	mv	a1,s2
    80003186:	8526                	mv	a0,s1
    80003188:	5bb000ef          	jal	80003f42 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    8000318c:	08848493          	addi	s1,s1,136
    80003190:	ff349ae3          	bne	s1,s3,80003184 <iinit+0x3a>
}
    80003194:	70a2                	ld	ra,40(sp)
    80003196:	7402                	ld	s0,32(sp)
    80003198:	64e2                	ld	s1,24(sp)
    8000319a:	6942                	ld	s2,16(sp)
    8000319c:	69a2                	ld	s3,8(sp)
    8000319e:	6145                	addi	sp,sp,48
    800031a0:	8082                	ret

00000000800031a2 <ialloc>:
{
    800031a2:	7139                	addi	sp,sp,-64
    800031a4:	fc06                	sd	ra,56(sp)
    800031a6:	f822                	sd	s0,48(sp)
    800031a8:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    800031aa:	0001e717          	auipc	a4,0x1e
    800031ae:	4fa72703          	lw	a4,1274(a4) # 800216a4 <sb+0xc>
    800031b2:	4785                	li	a5,1
    800031b4:	06e7f063          	bgeu	a5,a4,80003214 <ialloc+0x72>
    800031b8:	f426                	sd	s1,40(sp)
    800031ba:	f04a                	sd	s2,32(sp)
    800031bc:	ec4e                	sd	s3,24(sp)
    800031be:	e852                	sd	s4,16(sp)
    800031c0:	e456                	sd	s5,8(sp)
    800031c2:	e05a                	sd	s6,0(sp)
    800031c4:	8aaa                	mv	s5,a0
    800031c6:	8b2e                	mv	s6,a1
    800031c8:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    800031ca:	0001ea17          	auipc	s4,0x1e
    800031ce:	4cea0a13          	addi	s4,s4,1230 # 80021698 <sb>
    800031d2:	00495593          	srli	a1,s2,0x4
    800031d6:	018a2783          	lw	a5,24(s4)
    800031da:	9dbd                	addw	a1,a1,a5
    800031dc:	8556                	mv	a0,s5
    800031de:	a69ff0ef          	jal	80002c46 <bread>
    800031e2:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    800031e4:	05850993          	addi	s3,a0,88
    800031e8:	00f97793          	andi	a5,s2,15
    800031ec:	079a                	slli	a5,a5,0x6
    800031ee:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    800031f0:	00099783          	lh	a5,0(s3)
    800031f4:	cb9d                	beqz	a5,8000322a <ialloc+0x88>
    brelse(bp);
    800031f6:	b59ff0ef          	jal	80002d4e <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    800031fa:	0905                	addi	s2,s2,1
    800031fc:	00ca2703          	lw	a4,12(s4)
    80003200:	0009079b          	sext.w	a5,s2
    80003204:	fce7e7e3          	bltu	a5,a4,800031d2 <ialloc+0x30>
    80003208:	74a2                	ld	s1,40(sp)
    8000320a:	7902                	ld	s2,32(sp)
    8000320c:	69e2                	ld	s3,24(sp)
    8000320e:	6a42                	ld	s4,16(sp)
    80003210:	6aa2                	ld	s5,8(sp)
    80003212:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    80003214:	00004517          	auipc	a0,0x4
    80003218:	25450513          	addi	a0,a0,596 # 80007468 <etext+0x468>
    8000321c:	adefd0ef          	jal	800004fa <printf>
  return 0;
    80003220:	4501                	li	a0,0
}
    80003222:	70e2                	ld	ra,56(sp)
    80003224:	7442                	ld	s0,48(sp)
    80003226:	6121                	addi	sp,sp,64
    80003228:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    8000322a:	04000613          	li	a2,64
    8000322e:	4581                	li	a1,0
    80003230:	854e                	mv	a0,s3
    80003232:	a71fd0ef          	jal	80000ca2 <memset>
      dip->type = type;
    80003236:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    8000323a:	8526                	mv	a0,s1
    8000323c:	445000ef          	jal	80003e80 <log_write>
      brelse(bp);
    80003240:	8526                	mv	a0,s1
    80003242:	b0dff0ef          	jal	80002d4e <brelse>
      return iget(dev, inum);
    80003246:	0009059b          	sext.w	a1,s2
    8000324a:	8556                	mv	a0,s5
    8000324c:	e53ff0ef          	jal	8000309e <iget>
    80003250:	74a2                	ld	s1,40(sp)
    80003252:	7902                	ld	s2,32(sp)
    80003254:	69e2                	ld	s3,24(sp)
    80003256:	6a42                	ld	s4,16(sp)
    80003258:	6aa2                	ld	s5,8(sp)
    8000325a:	6b02                	ld	s6,0(sp)
    8000325c:	b7d9                	j	80003222 <ialloc+0x80>

000000008000325e <iupdate>:
{
    8000325e:	1101                	addi	sp,sp,-32
    80003260:	ec06                	sd	ra,24(sp)
    80003262:	e822                	sd	s0,16(sp)
    80003264:	e426                	sd	s1,8(sp)
    80003266:	e04a                	sd	s2,0(sp)
    80003268:	1000                	addi	s0,sp,32
    8000326a:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000326c:	415c                	lw	a5,4(a0)
    8000326e:	0047d79b          	srliw	a5,a5,0x4
    80003272:	0001e597          	auipc	a1,0x1e
    80003276:	43e5a583          	lw	a1,1086(a1) # 800216b0 <sb+0x18>
    8000327a:	9dbd                	addw	a1,a1,a5
    8000327c:	4108                	lw	a0,0(a0)
    8000327e:	9c9ff0ef          	jal	80002c46 <bread>
    80003282:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003284:	05850793          	addi	a5,a0,88
    80003288:	40d8                	lw	a4,4(s1)
    8000328a:	8b3d                	andi	a4,a4,15
    8000328c:	071a                	slli	a4,a4,0x6
    8000328e:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003290:	04449703          	lh	a4,68(s1)
    80003294:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003298:	04649703          	lh	a4,70(s1)
    8000329c:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    800032a0:	04849703          	lh	a4,72(s1)
    800032a4:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    800032a8:	04a49703          	lh	a4,74(s1)
    800032ac:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800032b0:	44f8                	lw	a4,76(s1)
    800032b2:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800032b4:	03400613          	li	a2,52
    800032b8:	05048593          	addi	a1,s1,80
    800032bc:	00c78513          	addi	a0,a5,12
    800032c0:	a3ffd0ef          	jal	80000cfe <memmove>
  log_write(bp);
    800032c4:	854a                	mv	a0,s2
    800032c6:	3bb000ef          	jal	80003e80 <log_write>
  brelse(bp);
    800032ca:	854a                	mv	a0,s2
    800032cc:	a83ff0ef          	jal	80002d4e <brelse>
}
    800032d0:	60e2                	ld	ra,24(sp)
    800032d2:	6442                	ld	s0,16(sp)
    800032d4:	64a2                	ld	s1,8(sp)
    800032d6:	6902                	ld	s2,0(sp)
    800032d8:	6105                	addi	sp,sp,32
    800032da:	8082                	ret

00000000800032dc <idup>:
{
    800032dc:	1101                	addi	sp,sp,-32
    800032de:	ec06                	sd	ra,24(sp)
    800032e0:	e822                	sd	s0,16(sp)
    800032e2:	e426                	sd	s1,8(sp)
    800032e4:	1000                	addi	s0,sp,32
    800032e6:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800032e8:	0001e517          	auipc	a0,0x1e
    800032ec:	3d050513          	addi	a0,a0,976 # 800216b8 <itable>
    800032f0:	8dffd0ef          	jal	80000bce <acquire>
  ip->ref++;
    800032f4:	449c                	lw	a5,8(s1)
    800032f6:	2785                	addiw	a5,a5,1
    800032f8:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800032fa:	0001e517          	auipc	a0,0x1e
    800032fe:	3be50513          	addi	a0,a0,958 # 800216b8 <itable>
    80003302:	965fd0ef          	jal	80000c66 <release>
}
    80003306:	8526                	mv	a0,s1
    80003308:	60e2                	ld	ra,24(sp)
    8000330a:	6442                	ld	s0,16(sp)
    8000330c:	64a2                	ld	s1,8(sp)
    8000330e:	6105                	addi	sp,sp,32
    80003310:	8082                	ret

0000000080003312 <ilock>:
{
    80003312:	1101                	addi	sp,sp,-32
    80003314:	ec06                	sd	ra,24(sp)
    80003316:	e822                	sd	s0,16(sp)
    80003318:	e426                	sd	s1,8(sp)
    8000331a:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    8000331c:	cd19                	beqz	a0,8000333a <ilock+0x28>
    8000331e:	84aa                	mv	s1,a0
    80003320:	451c                	lw	a5,8(a0)
    80003322:	00f05c63          	blez	a5,8000333a <ilock+0x28>
  acquiresleep(&ip->lock);
    80003326:	0541                	addi	a0,a0,16
    80003328:	451000ef          	jal	80003f78 <acquiresleep>
  if(ip->valid == 0){
    8000332c:	40bc                	lw	a5,64(s1)
    8000332e:	cf89                	beqz	a5,80003348 <ilock+0x36>
}
    80003330:	60e2                	ld	ra,24(sp)
    80003332:	6442                	ld	s0,16(sp)
    80003334:	64a2                	ld	s1,8(sp)
    80003336:	6105                	addi	sp,sp,32
    80003338:	8082                	ret
    8000333a:	e04a                	sd	s2,0(sp)
    panic("ilock");
    8000333c:	00004517          	auipc	a0,0x4
    80003340:	14450513          	addi	a0,a0,324 # 80007480 <etext+0x480>
    80003344:	c9cfd0ef          	jal	800007e0 <panic>
    80003348:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000334a:	40dc                	lw	a5,4(s1)
    8000334c:	0047d79b          	srliw	a5,a5,0x4
    80003350:	0001e597          	auipc	a1,0x1e
    80003354:	3605a583          	lw	a1,864(a1) # 800216b0 <sb+0x18>
    80003358:	9dbd                	addw	a1,a1,a5
    8000335a:	4088                	lw	a0,0(s1)
    8000335c:	8ebff0ef          	jal	80002c46 <bread>
    80003360:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003362:	05850593          	addi	a1,a0,88
    80003366:	40dc                	lw	a5,4(s1)
    80003368:	8bbd                	andi	a5,a5,15
    8000336a:	079a                	slli	a5,a5,0x6
    8000336c:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    8000336e:	00059783          	lh	a5,0(a1)
    80003372:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003376:	00259783          	lh	a5,2(a1)
    8000337a:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    8000337e:	00459783          	lh	a5,4(a1)
    80003382:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003386:	00659783          	lh	a5,6(a1)
    8000338a:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    8000338e:	459c                	lw	a5,8(a1)
    80003390:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003392:	03400613          	li	a2,52
    80003396:	05b1                	addi	a1,a1,12
    80003398:	05048513          	addi	a0,s1,80
    8000339c:	963fd0ef          	jal	80000cfe <memmove>
    brelse(bp);
    800033a0:	854a                	mv	a0,s2
    800033a2:	9adff0ef          	jal	80002d4e <brelse>
    ip->valid = 1;
    800033a6:	4785                	li	a5,1
    800033a8:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    800033aa:	04449783          	lh	a5,68(s1)
    800033ae:	c399                	beqz	a5,800033b4 <ilock+0xa2>
    800033b0:	6902                	ld	s2,0(sp)
    800033b2:	bfbd                	j	80003330 <ilock+0x1e>
      panic("ilock: no type");
    800033b4:	00004517          	auipc	a0,0x4
    800033b8:	0d450513          	addi	a0,a0,212 # 80007488 <etext+0x488>
    800033bc:	c24fd0ef          	jal	800007e0 <panic>

00000000800033c0 <iunlock>:
{
    800033c0:	1101                	addi	sp,sp,-32
    800033c2:	ec06                	sd	ra,24(sp)
    800033c4:	e822                	sd	s0,16(sp)
    800033c6:	e426                	sd	s1,8(sp)
    800033c8:	e04a                	sd	s2,0(sp)
    800033ca:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800033cc:	c505                	beqz	a0,800033f4 <iunlock+0x34>
    800033ce:	84aa                	mv	s1,a0
    800033d0:	01050913          	addi	s2,a0,16
    800033d4:	854a                	mv	a0,s2
    800033d6:	421000ef          	jal	80003ff6 <holdingsleep>
    800033da:	cd09                	beqz	a0,800033f4 <iunlock+0x34>
    800033dc:	449c                	lw	a5,8(s1)
    800033de:	00f05b63          	blez	a5,800033f4 <iunlock+0x34>
  releasesleep(&ip->lock);
    800033e2:	854a                	mv	a0,s2
    800033e4:	3db000ef          	jal	80003fbe <releasesleep>
}
    800033e8:	60e2                	ld	ra,24(sp)
    800033ea:	6442                	ld	s0,16(sp)
    800033ec:	64a2                	ld	s1,8(sp)
    800033ee:	6902                	ld	s2,0(sp)
    800033f0:	6105                	addi	sp,sp,32
    800033f2:	8082                	ret
    panic("iunlock");
    800033f4:	00004517          	auipc	a0,0x4
    800033f8:	0a450513          	addi	a0,a0,164 # 80007498 <etext+0x498>
    800033fc:	be4fd0ef          	jal	800007e0 <panic>

0000000080003400 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003400:	7179                	addi	sp,sp,-48
    80003402:	f406                	sd	ra,40(sp)
    80003404:	f022                	sd	s0,32(sp)
    80003406:	ec26                	sd	s1,24(sp)
    80003408:	e84a                	sd	s2,16(sp)
    8000340a:	e44e                	sd	s3,8(sp)
    8000340c:	1800                	addi	s0,sp,48
    8000340e:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80003410:	05050493          	addi	s1,a0,80
    80003414:	08050913          	addi	s2,a0,128
    80003418:	a021                	j	80003420 <itrunc+0x20>
    8000341a:	0491                	addi	s1,s1,4
    8000341c:	01248b63          	beq	s1,s2,80003432 <itrunc+0x32>
    if(ip->addrs[i]){
    80003420:	408c                	lw	a1,0(s1)
    80003422:	dde5                	beqz	a1,8000341a <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80003424:	0009a503          	lw	a0,0(s3)
    80003428:	a17ff0ef          	jal	80002e3e <bfree>
      ip->addrs[i] = 0;
    8000342c:	0004a023          	sw	zero,0(s1)
    80003430:	b7ed                	j	8000341a <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    80003432:	0809a583          	lw	a1,128(s3)
    80003436:	ed89                	bnez	a1,80003450 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003438:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    8000343c:	854e                	mv	a0,s3
    8000343e:	e21ff0ef          	jal	8000325e <iupdate>
}
    80003442:	70a2                	ld	ra,40(sp)
    80003444:	7402                	ld	s0,32(sp)
    80003446:	64e2                	ld	s1,24(sp)
    80003448:	6942                	ld	s2,16(sp)
    8000344a:	69a2                	ld	s3,8(sp)
    8000344c:	6145                	addi	sp,sp,48
    8000344e:	8082                	ret
    80003450:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003452:	0009a503          	lw	a0,0(s3)
    80003456:	ff0ff0ef          	jal	80002c46 <bread>
    8000345a:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    8000345c:	05850493          	addi	s1,a0,88
    80003460:	45850913          	addi	s2,a0,1112
    80003464:	a021                	j	8000346c <itrunc+0x6c>
    80003466:	0491                	addi	s1,s1,4
    80003468:	01248963          	beq	s1,s2,8000347a <itrunc+0x7a>
      if(a[j])
    8000346c:	408c                	lw	a1,0(s1)
    8000346e:	dde5                	beqz	a1,80003466 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003470:	0009a503          	lw	a0,0(s3)
    80003474:	9cbff0ef          	jal	80002e3e <bfree>
    80003478:	b7fd                	j	80003466 <itrunc+0x66>
    brelse(bp);
    8000347a:	8552                	mv	a0,s4
    8000347c:	8d3ff0ef          	jal	80002d4e <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003480:	0809a583          	lw	a1,128(s3)
    80003484:	0009a503          	lw	a0,0(s3)
    80003488:	9b7ff0ef          	jal	80002e3e <bfree>
    ip->addrs[NDIRECT] = 0;
    8000348c:	0809a023          	sw	zero,128(s3)
    80003490:	6a02                	ld	s4,0(sp)
    80003492:	b75d                	j	80003438 <itrunc+0x38>

0000000080003494 <iput>:
{
    80003494:	1101                	addi	sp,sp,-32
    80003496:	ec06                	sd	ra,24(sp)
    80003498:	e822                	sd	s0,16(sp)
    8000349a:	e426                	sd	s1,8(sp)
    8000349c:	1000                	addi	s0,sp,32
    8000349e:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800034a0:	0001e517          	auipc	a0,0x1e
    800034a4:	21850513          	addi	a0,a0,536 # 800216b8 <itable>
    800034a8:	f26fd0ef          	jal	80000bce <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800034ac:	4498                	lw	a4,8(s1)
    800034ae:	4785                	li	a5,1
    800034b0:	02f70063          	beq	a4,a5,800034d0 <iput+0x3c>
  ip->ref--;
    800034b4:	449c                	lw	a5,8(s1)
    800034b6:	37fd                	addiw	a5,a5,-1
    800034b8:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800034ba:	0001e517          	auipc	a0,0x1e
    800034be:	1fe50513          	addi	a0,a0,510 # 800216b8 <itable>
    800034c2:	fa4fd0ef          	jal	80000c66 <release>
}
    800034c6:	60e2                	ld	ra,24(sp)
    800034c8:	6442                	ld	s0,16(sp)
    800034ca:	64a2                	ld	s1,8(sp)
    800034cc:	6105                	addi	sp,sp,32
    800034ce:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800034d0:	40bc                	lw	a5,64(s1)
    800034d2:	d3ed                	beqz	a5,800034b4 <iput+0x20>
    800034d4:	04a49783          	lh	a5,74(s1)
    800034d8:	fff1                	bnez	a5,800034b4 <iput+0x20>
    800034da:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    800034dc:	01048913          	addi	s2,s1,16
    800034e0:	854a                	mv	a0,s2
    800034e2:	297000ef          	jal	80003f78 <acquiresleep>
    release(&itable.lock);
    800034e6:	0001e517          	auipc	a0,0x1e
    800034ea:	1d250513          	addi	a0,a0,466 # 800216b8 <itable>
    800034ee:	f78fd0ef          	jal	80000c66 <release>
    itrunc(ip);
    800034f2:	8526                	mv	a0,s1
    800034f4:	f0dff0ef          	jal	80003400 <itrunc>
    ip->type = 0;
    800034f8:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    800034fc:	8526                	mv	a0,s1
    800034fe:	d61ff0ef          	jal	8000325e <iupdate>
    ip->valid = 0;
    80003502:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003506:	854a                	mv	a0,s2
    80003508:	2b7000ef          	jal	80003fbe <releasesleep>
    acquire(&itable.lock);
    8000350c:	0001e517          	auipc	a0,0x1e
    80003510:	1ac50513          	addi	a0,a0,428 # 800216b8 <itable>
    80003514:	ebafd0ef          	jal	80000bce <acquire>
    80003518:	6902                	ld	s2,0(sp)
    8000351a:	bf69                	j	800034b4 <iput+0x20>

000000008000351c <iunlockput>:
{
    8000351c:	1101                	addi	sp,sp,-32
    8000351e:	ec06                	sd	ra,24(sp)
    80003520:	e822                	sd	s0,16(sp)
    80003522:	e426                	sd	s1,8(sp)
    80003524:	1000                	addi	s0,sp,32
    80003526:	84aa                	mv	s1,a0
  iunlock(ip);
    80003528:	e99ff0ef          	jal	800033c0 <iunlock>
  iput(ip);
    8000352c:	8526                	mv	a0,s1
    8000352e:	f67ff0ef          	jal	80003494 <iput>
}
    80003532:	60e2                	ld	ra,24(sp)
    80003534:	6442                	ld	s0,16(sp)
    80003536:	64a2                	ld	s1,8(sp)
    80003538:	6105                	addi	sp,sp,32
    8000353a:	8082                	ret

000000008000353c <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000353c:	0001e717          	auipc	a4,0x1e
    80003540:	16872703          	lw	a4,360(a4) # 800216a4 <sb+0xc>
    80003544:	4785                	li	a5,1
    80003546:	0ae7ff63          	bgeu	a5,a4,80003604 <ireclaim+0xc8>
{
    8000354a:	7139                	addi	sp,sp,-64
    8000354c:	fc06                	sd	ra,56(sp)
    8000354e:	f822                	sd	s0,48(sp)
    80003550:	f426                	sd	s1,40(sp)
    80003552:	f04a                	sd	s2,32(sp)
    80003554:	ec4e                	sd	s3,24(sp)
    80003556:	e852                	sd	s4,16(sp)
    80003558:	e456                	sd	s5,8(sp)
    8000355a:	e05a                	sd	s6,0(sp)
    8000355c:	0080                	addi	s0,sp,64
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000355e:	4485                	li	s1,1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003560:	00050a1b          	sext.w	s4,a0
    80003564:	0001ea97          	auipc	s5,0x1e
    80003568:	134a8a93          	addi	s5,s5,308 # 80021698 <sb>
      printf("ireclaim: orphaned inode %d\n", inum);
    8000356c:	00004b17          	auipc	s6,0x4
    80003570:	f34b0b13          	addi	s6,s6,-204 # 800074a0 <etext+0x4a0>
    80003574:	a099                	j	800035ba <ireclaim+0x7e>
    80003576:	85ce                	mv	a1,s3
    80003578:	855a                	mv	a0,s6
    8000357a:	f81fc0ef          	jal	800004fa <printf>
      ip = iget(dev, inum);
    8000357e:	85ce                	mv	a1,s3
    80003580:	8552                	mv	a0,s4
    80003582:	b1dff0ef          	jal	8000309e <iget>
    80003586:	89aa                	mv	s3,a0
    brelse(bp);
    80003588:	854a                	mv	a0,s2
    8000358a:	fc4ff0ef          	jal	80002d4e <brelse>
    if (ip) {
    8000358e:	00098f63          	beqz	s3,800035ac <ireclaim+0x70>
      begin_op();
    80003592:	76a000ef          	jal	80003cfc <begin_op>
      ilock(ip);
    80003596:	854e                	mv	a0,s3
    80003598:	d7bff0ef          	jal	80003312 <ilock>
      iunlock(ip);
    8000359c:	854e                	mv	a0,s3
    8000359e:	e23ff0ef          	jal	800033c0 <iunlock>
      iput(ip);
    800035a2:	854e                	mv	a0,s3
    800035a4:	ef1ff0ef          	jal	80003494 <iput>
      end_op();
    800035a8:	7be000ef          	jal	80003d66 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800035ac:	0485                	addi	s1,s1,1
    800035ae:	00caa703          	lw	a4,12(s5)
    800035b2:	0004879b          	sext.w	a5,s1
    800035b6:	02e7fd63          	bgeu	a5,a4,800035f0 <ireclaim+0xb4>
    800035ba:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800035be:	0044d593          	srli	a1,s1,0x4
    800035c2:	018aa783          	lw	a5,24(s5)
    800035c6:	9dbd                	addw	a1,a1,a5
    800035c8:	8552                	mv	a0,s4
    800035ca:	e7cff0ef          	jal	80002c46 <bread>
    800035ce:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800035d0:	05850793          	addi	a5,a0,88
    800035d4:	00f9f713          	andi	a4,s3,15
    800035d8:	071a                	slli	a4,a4,0x6
    800035da:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) {  // is an orphaned inode
    800035dc:	00079703          	lh	a4,0(a5)
    800035e0:	c701                	beqz	a4,800035e8 <ireclaim+0xac>
    800035e2:	00679783          	lh	a5,6(a5)
    800035e6:	dbc1                	beqz	a5,80003576 <ireclaim+0x3a>
    brelse(bp);
    800035e8:	854a                	mv	a0,s2
    800035ea:	f64ff0ef          	jal	80002d4e <brelse>
    if (ip) {
    800035ee:	bf7d                	j	800035ac <ireclaim+0x70>
}
    800035f0:	70e2                	ld	ra,56(sp)
    800035f2:	7442                	ld	s0,48(sp)
    800035f4:	74a2                	ld	s1,40(sp)
    800035f6:	7902                	ld	s2,32(sp)
    800035f8:	69e2                	ld	s3,24(sp)
    800035fa:	6a42                	ld	s4,16(sp)
    800035fc:	6aa2                	ld	s5,8(sp)
    800035fe:	6b02                	ld	s6,0(sp)
    80003600:	6121                	addi	sp,sp,64
    80003602:	8082                	ret
    80003604:	8082                	ret

0000000080003606 <fsinit>:
fsinit(int dev) {
    80003606:	7179                	addi	sp,sp,-48
    80003608:	f406                	sd	ra,40(sp)
    8000360a:	f022                	sd	s0,32(sp)
    8000360c:	ec26                	sd	s1,24(sp)
    8000360e:	e84a                	sd	s2,16(sp)
    80003610:	e44e                	sd	s3,8(sp)
    80003612:	1800                	addi	s0,sp,48
    80003614:	84aa                	mv	s1,a0
  bp = bread(dev, 1);
    80003616:	4585                	li	a1,1
    80003618:	e2eff0ef          	jal	80002c46 <bread>
    8000361c:	892a                	mv	s2,a0
  memmove(sb, bp->data, sizeof(*sb));
    8000361e:	0001e997          	auipc	s3,0x1e
    80003622:	07a98993          	addi	s3,s3,122 # 80021698 <sb>
    80003626:	02000613          	li	a2,32
    8000362a:	05850593          	addi	a1,a0,88
    8000362e:	854e                	mv	a0,s3
    80003630:	ecefd0ef          	jal	80000cfe <memmove>
  brelse(bp);
    80003634:	854a                	mv	a0,s2
    80003636:	f18ff0ef          	jal	80002d4e <brelse>
  if(sb.magic != FSMAGIC)
    8000363a:	0009a703          	lw	a4,0(s3)
    8000363e:	102037b7          	lui	a5,0x10203
    80003642:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003646:	02f71363          	bne	a4,a5,8000366c <fsinit+0x66>
  initlog(dev, &sb);
    8000364a:	0001e597          	auipc	a1,0x1e
    8000364e:	04e58593          	addi	a1,a1,78 # 80021698 <sb>
    80003652:	8526                	mv	a0,s1
    80003654:	62a000ef          	jal	80003c7e <initlog>
  ireclaim(dev);
    80003658:	8526                	mv	a0,s1
    8000365a:	ee3ff0ef          	jal	8000353c <ireclaim>
}
    8000365e:	70a2                	ld	ra,40(sp)
    80003660:	7402                	ld	s0,32(sp)
    80003662:	64e2                	ld	s1,24(sp)
    80003664:	6942                	ld	s2,16(sp)
    80003666:	69a2                	ld	s3,8(sp)
    80003668:	6145                	addi	sp,sp,48
    8000366a:	8082                	ret
    panic("invalid file system");
    8000366c:	00004517          	auipc	a0,0x4
    80003670:	e5450513          	addi	a0,a0,-428 # 800074c0 <etext+0x4c0>
    80003674:	96cfd0ef          	jal	800007e0 <panic>

0000000080003678 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003678:	1141                	addi	sp,sp,-16
    8000367a:	e422                	sd	s0,8(sp)
    8000367c:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    8000367e:	411c                	lw	a5,0(a0)
    80003680:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003682:	415c                	lw	a5,4(a0)
    80003684:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003686:	04451783          	lh	a5,68(a0)
    8000368a:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    8000368e:	04a51783          	lh	a5,74(a0)
    80003692:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003696:	04c56783          	lwu	a5,76(a0)
    8000369a:	e99c                	sd	a5,16(a1)
}
    8000369c:	6422                	ld	s0,8(sp)
    8000369e:	0141                	addi	sp,sp,16
    800036a0:	8082                	ret

00000000800036a2 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    800036a2:	457c                	lw	a5,76(a0)
    800036a4:	0ed7eb63          	bltu	a5,a3,8000379a <readi+0xf8>
{
    800036a8:	7159                	addi	sp,sp,-112
    800036aa:	f486                	sd	ra,104(sp)
    800036ac:	f0a2                	sd	s0,96(sp)
    800036ae:	eca6                	sd	s1,88(sp)
    800036b0:	e0d2                	sd	s4,64(sp)
    800036b2:	fc56                	sd	s5,56(sp)
    800036b4:	f85a                	sd	s6,48(sp)
    800036b6:	f45e                	sd	s7,40(sp)
    800036b8:	1880                	addi	s0,sp,112
    800036ba:	8b2a                	mv	s6,a0
    800036bc:	8bae                	mv	s7,a1
    800036be:	8a32                	mv	s4,a2
    800036c0:	84b6                	mv	s1,a3
    800036c2:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    800036c4:	9f35                	addw	a4,a4,a3
    return 0;
    800036c6:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    800036c8:	0cd76063          	bltu	a4,a3,80003788 <readi+0xe6>
    800036cc:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    800036ce:	00e7f463          	bgeu	a5,a4,800036d6 <readi+0x34>
    n = ip->size - off;
    800036d2:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800036d6:	080a8f63          	beqz	s5,80003774 <readi+0xd2>
    800036da:	e8ca                	sd	s2,80(sp)
    800036dc:	f062                	sd	s8,32(sp)
    800036de:	ec66                	sd	s9,24(sp)
    800036e0:	e86a                	sd	s10,16(sp)
    800036e2:	e46e                	sd	s11,8(sp)
    800036e4:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800036e6:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    800036ea:	5c7d                	li	s8,-1
    800036ec:	a80d                	j	8000371e <readi+0x7c>
    800036ee:	020d1d93          	slli	s11,s10,0x20
    800036f2:	020ddd93          	srli	s11,s11,0x20
    800036f6:	05890613          	addi	a2,s2,88
    800036fa:	86ee                	mv	a3,s11
    800036fc:	963a                	add	a2,a2,a4
    800036fe:	85d2                	mv	a1,s4
    80003700:	855e                	mv	a0,s7
    80003702:	bd9fe0ef          	jal	800022da <either_copyout>
    80003706:	05850763          	beq	a0,s8,80003754 <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    8000370a:	854a                	mv	a0,s2
    8000370c:	e42ff0ef          	jal	80002d4e <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003710:	013d09bb          	addw	s3,s10,s3
    80003714:	009d04bb          	addw	s1,s10,s1
    80003718:	9a6e                	add	s4,s4,s11
    8000371a:	0559f763          	bgeu	s3,s5,80003768 <readi+0xc6>
    uint addr = bmap(ip, off/BSIZE);
    8000371e:	00a4d59b          	srliw	a1,s1,0xa
    80003722:	855a                	mv	a0,s6
    80003724:	8a7ff0ef          	jal	80002fca <bmap>
    80003728:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    8000372c:	c5b1                	beqz	a1,80003778 <readi+0xd6>
    bp = bread(ip->dev, addr);
    8000372e:	000b2503          	lw	a0,0(s6)
    80003732:	d14ff0ef          	jal	80002c46 <bread>
    80003736:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003738:	3ff4f713          	andi	a4,s1,1023
    8000373c:	40ec87bb          	subw	a5,s9,a4
    80003740:	413a86bb          	subw	a3,s5,s3
    80003744:	8d3e                	mv	s10,a5
    80003746:	2781                	sext.w	a5,a5
    80003748:	0006861b          	sext.w	a2,a3
    8000374c:	faf671e3          	bgeu	a2,a5,800036ee <readi+0x4c>
    80003750:	8d36                	mv	s10,a3
    80003752:	bf71                	j	800036ee <readi+0x4c>
      brelse(bp);
    80003754:	854a                	mv	a0,s2
    80003756:	df8ff0ef          	jal	80002d4e <brelse>
      tot = -1;
    8000375a:	59fd                	li	s3,-1
      break;
    8000375c:	6946                	ld	s2,80(sp)
    8000375e:	7c02                	ld	s8,32(sp)
    80003760:	6ce2                	ld	s9,24(sp)
    80003762:	6d42                	ld	s10,16(sp)
    80003764:	6da2                	ld	s11,8(sp)
    80003766:	a831                	j	80003782 <readi+0xe0>
    80003768:	6946                	ld	s2,80(sp)
    8000376a:	7c02                	ld	s8,32(sp)
    8000376c:	6ce2                	ld	s9,24(sp)
    8000376e:	6d42                	ld	s10,16(sp)
    80003770:	6da2                	ld	s11,8(sp)
    80003772:	a801                	j	80003782 <readi+0xe0>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003774:	89d6                	mv	s3,s5
    80003776:	a031                	j	80003782 <readi+0xe0>
    80003778:	6946                	ld	s2,80(sp)
    8000377a:	7c02                	ld	s8,32(sp)
    8000377c:	6ce2                	ld	s9,24(sp)
    8000377e:	6d42                	ld	s10,16(sp)
    80003780:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003782:	0009851b          	sext.w	a0,s3
    80003786:	69a6                	ld	s3,72(sp)
}
    80003788:	70a6                	ld	ra,104(sp)
    8000378a:	7406                	ld	s0,96(sp)
    8000378c:	64e6                	ld	s1,88(sp)
    8000378e:	6a06                	ld	s4,64(sp)
    80003790:	7ae2                	ld	s5,56(sp)
    80003792:	7b42                	ld	s6,48(sp)
    80003794:	7ba2                	ld	s7,40(sp)
    80003796:	6165                	addi	sp,sp,112
    80003798:	8082                	ret
    return 0;
    8000379a:	4501                	li	a0,0
}
    8000379c:	8082                	ret

000000008000379e <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    8000379e:	457c                	lw	a5,76(a0)
    800037a0:	10d7e063          	bltu	a5,a3,800038a0 <writei+0x102>
{
    800037a4:	7159                	addi	sp,sp,-112
    800037a6:	f486                	sd	ra,104(sp)
    800037a8:	f0a2                	sd	s0,96(sp)
    800037aa:	e8ca                	sd	s2,80(sp)
    800037ac:	e0d2                	sd	s4,64(sp)
    800037ae:	fc56                	sd	s5,56(sp)
    800037b0:	f85a                	sd	s6,48(sp)
    800037b2:	f45e                	sd	s7,40(sp)
    800037b4:	1880                	addi	s0,sp,112
    800037b6:	8aaa                	mv	s5,a0
    800037b8:	8bae                	mv	s7,a1
    800037ba:	8a32                	mv	s4,a2
    800037bc:	8936                	mv	s2,a3
    800037be:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    800037c0:	00e687bb          	addw	a5,a3,a4
    800037c4:	0ed7e063          	bltu	a5,a3,800038a4 <writei+0x106>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    800037c8:	00043737          	lui	a4,0x43
    800037cc:	0cf76e63          	bltu	a4,a5,800038a8 <writei+0x10a>
    800037d0:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800037d2:	0a0b0f63          	beqz	s6,80003890 <writei+0xf2>
    800037d6:	eca6                	sd	s1,88(sp)
    800037d8:	f062                	sd	s8,32(sp)
    800037da:	ec66                	sd	s9,24(sp)
    800037dc:	e86a                	sd	s10,16(sp)
    800037de:	e46e                	sd	s11,8(sp)
    800037e0:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800037e2:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    800037e6:	5c7d                	li	s8,-1
    800037e8:	a825                	j	80003820 <writei+0x82>
    800037ea:	020d1d93          	slli	s11,s10,0x20
    800037ee:	020ddd93          	srli	s11,s11,0x20
    800037f2:	05848513          	addi	a0,s1,88
    800037f6:	86ee                	mv	a3,s11
    800037f8:	8652                	mv	a2,s4
    800037fa:	85de                	mv	a1,s7
    800037fc:	953a                	add	a0,a0,a4
    800037fe:	b27fe0ef          	jal	80002324 <either_copyin>
    80003802:	05850a63          	beq	a0,s8,80003856 <writei+0xb8>
      brelse(bp);
      break;
    }
    log_write(bp);
    80003806:	8526                	mv	a0,s1
    80003808:	678000ef          	jal	80003e80 <log_write>
    brelse(bp);
    8000380c:	8526                	mv	a0,s1
    8000380e:	d40ff0ef          	jal	80002d4e <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003812:	013d09bb          	addw	s3,s10,s3
    80003816:	012d093b          	addw	s2,s10,s2
    8000381a:	9a6e                	add	s4,s4,s11
    8000381c:	0569f063          	bgeu	s3,s6,8000385c <writei+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    80003820:	00a9559b          	srliw	a1,s2,0xa
    80003824:	8556                	mv	a0,s5
    80003826:	fa4ff0ef          	jal	80002fca <bmap>
    8000382a:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    8000382e:	c59d                	beqz	a1,8000385c <writei+0xbe>
    bp = bread(ip->dev, addr);
    80003830:	000aa503          	lw	a0,0(s5)
    80003834:	c12ff0ef          	jal	80002c46 <bread>
    80003838:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    8000383a:	3ff97713          	andi	a4,s2,1023
    8000383e:	40ec87bb          	subw	a5,s9,a4
    80003842:	413b06bb          	subw	a3,s6,s3
    80003846:	8d3e                	mv	s10,a5
    80003848:	2781                	sext.w	a5,a5
    8000384a:	0006861b          	sext.w	a2,a3
    8000384e:	f8f67ee3          	bgeu	a2,a5,800037ea <writei+0x4c>
    80003852:	8d36                	mv	s10,a3
    80003854:	bf59                	j	800037ea <writei+0x4c>
      brelse(bp);
    80003856:	8526                	mv	a0,s1
    80003858:	cf6ff0ef          	jal	80002d4e <brelse>
  }

  if(off > ip->size)
    8000385c:	04caa783          	lw	a5,76(s5)
    80003860:	0327fa63          	bgeu	a5,s2,80003894 <writei+0xf6>
    ip->size = off;
    80003864:	052aa623          	sw	s2,76(s5)
    80003868:	64e6                	ld	s1,88(sp)
    8000386a:	7c02                	ld	s8,32(sp)
    8000386c:	6ce2                	ld	s9,24(sp)
    8000386e:	6d42                	ld	s10,16(sp)
    80003870:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003872:	8556                	mv	a0,s5
    80003874:	9ebff0ef          	jal	8000325e <iupdate>

  return tot;
    80003878:	0009851b          	sext.w	a0,s3
    8000387c:	69a6                	ld	s3,72(sp)
}
    8000387e:	70a6                	ld	ra,104(sp)
    80003880:	7406                	ld	s0,96(sp)
    80003882:	6946                	ld	s2,80(sp)
    80003884:	6a06                	ld	s4,64(sp)
    80003886:	7ae2                	ld	s5,56(sp)
    80003888:	7b42                	ld	s6,48(sp)
    8000388a:	7ba2                	ld	s7,40(sp)
    8000388c:	6165                	addi	sp,sp,112
    8000388e:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003890:	89da                	mv	s3,s6
    80003892:	b7c5                	j	80003872 <writei+0xd4>
    80003894:	64e6                	ld	s1,88(sp)
    80003896:	7c02                	ld	s8,32(sp)
    80003898:	6ce2                	ld	s9,24(sp)
    8000389a:	6d42                	ld	s10,16(sp)
    8000389c:	6da2                	ld	s11,8(sp)
    8000389e:	bfd1                	j	80003872 <writei+0xd4>
    return -1;
    800038a0:	557d                	li	a0,-1
}
    800038a2:	8082                	ret
    return -1;
    800038a4:	557d                	li	a0,-1
    800038a6:	bfe1                	j	8000387e <writei+0xe0>
    return -1;
    800038a8:	557d                	li	a0,-1
    800038aa:	bfd1                	j	8000387e <writei+0xe0>

00000000800038ac <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    800038ac:	1141                	addi	sp,sp,-16
    800038ae:	e406                	sd	ra,8(sp)
    800038b0:	e022                	sd	s0,0(sp)
    800038b2:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    800038b4:	4639                	li	a2,14
    800038b6:	cb8fd0ef          	jal	80000d6e <strncmp>
}
    800038ba:	60a2                	ld	ra,8(sp)
    800038bc:	6402                	ld	s0,0(sp)
    800038be:	0141                	addi	sp,sp,16
    800038c0:	8082                	ret

00000000800038c2 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    800038c2:	7139                	addi	sp,sp,-64
    800038c4:	fc06                	sd	ra,56(sp)
    800038c6:	f822                	sd	s0,48(sp)
    800038c8:	f426                	sd	s1,40(sp)
    800038ca:	f04a                	sd	s2,32(sp)
    800038cc:	ec4e                	sd	s3,24(sp)
    800038ce:	e852                	sd	s4,16(sp)
    800038d0:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    800038d2:	04451703          	lh	a4,68(a0)
    800038d6:	4785                	li	a5,1
    800038d8:	00f71a63          	bne	a4,a5,800038ec <dirlookup+0x2a>
    800038dc:	892a                	mv	s2,a0
    800038de:	89ae                	mv	s3,a1
    800038e0:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    800038e2:	457c                	lw	a5,76(a0)
    800038e4:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    800038e6:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    800038e8:	e39d                	bnez	a5,8000390e <dirlookup+0x4c>
    800038ea:	a095                	j	8000394e <dirlookup+0x8c>
    panic("dirlookup not DIR");
    800038ec:	00004517          	auipc	a0,0x4
    800038f0:	bec50513          	addi	a0,a0,-1044 # 800074d8 <etext+0x4d8>
    800038f4:	eedfc0ef          	jal	800007e0 <panic>
      panic("dirlookup read");
    800038f8:	00004517          	auipc	a0,0x4
    800038fc:	bf850513          	addi	a0,a0,-1032 # 800074f0 <etext+0x4f0>
    80003900:	ee1fc0ef          	jal	800007e0 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003904:	24c1                	addiw	s1,s1,16
    80003906:	04c92783          	lw	a5,76(s2)
    8000390a:	04f4f163          	bgeu	s1,a5,8000394c <dirlookup+0x8a>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000390e:	4741                	li	a4,16
    80003910:	86a6                	mv	a3,s1
    80003912:	fc040613          	addi	a2,s0,-64
    80003916:	4581                	li	a1,0
    80003918:	854a                	mv	a0,s2
    8000391a:	d89ff0ef          	jal	800036a2 <readi>
    8000391e:	47c1                	li	a5,16
    80003920:	fcf51ce3          	bne	a0,a5,800038f8 <dirlookup+0x36>
    if(de.inum == 0)
    80003924:	fc045783          	lhu	a5,-64(s0)
    80003928:	dff1                	beqz	a5,80003904 <dirlookup+0x42>
    if(namecmp(name, de.name) == 0){
    8000392a:	fc240593          	addi	a1,s0,-62
    8000392e:	854e                	mv	a0,s3
    80003930:	f7dff0ef          	jal	800038ac <namecmp>
    80003934:	f961                	bnez	a0,80003904 <dirlookup+0x42>
      if(poff)
    80003936:	000a0463          	beqz	s4,8000393e <dirlookup+0x7c>
        *poff = off;
    8000393a:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    8000393e:	fc045583          	lhu	a1,-64(s0)
    80003942:	00092503          	lw	a0,0(s2)
    80003946:	f58ff0ef          	jal	8000309e <iget>
    8000394a:	a011                	j	8000394e <dirlookup+0x8c>
  return 0;
    8000394c:	4501                	li	a0,0
}
    8000394e:	70e2                	ld	ra,56(sp)
    80003950:	7442                	ld	s0,48(sp)
    80003952:	74a2                	ld	s1,40(sp)
    80003954:	7902                	ld	s2,32(sp)
    80003956:	69e2                	ld	s3,24(sp)
    80003958:	6a42                	ld	s4,16(sp)
    8000395a:	6121                	addi	sp,sp,64
    8000395c:	8082                	ret

000000008000395e <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    8000395e:	711d                	addi	sp,sp,-96
    80003960:	ec86                	sd	ra,88(sp)
    80003962:	e8a2                	sd	s0,80(sp)
    80003964:	e4a6                	sd	s1,72(sp)
    80003966:	e0ca                	sd	s2,64(sp)
    80003968:	fc4e                	sd	s3,56(sp)
    8000396a:	f852                	sd	s4,48(sp)
    8000396c:	f456                	sd	s5,40(sp)
    8000396e:	f05a                	sd	s6,32(sp)
    80003970:	ec5e                	sd	s7,24(sp)
    80003972:	e862                	sd	s8,16(sp)
    80003974:	e466                	sd	s9,8(sp)
    80003976:	1080                	addi	s0,sp,96
    80003978:	84aa                	mv	s1,a0
    8000397a:	8b2e                	mv	s6,a1
    8000397c:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    8000397e:	00054703          	lbu	a4,0(a0)
    80003982:	02f00793          	li	a5,47
    80003986:	00f70e63          	beq	a4,a5,800039a2 <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    8000398a:	f49fd0ef          	jal	800018d2 <myproc>
    8000398e:	15053503          	ld	a0,336(a0)
    80003992:	94bff0ef          	jal	800032dc <idup>
    80003996:	8a2a                	mv	s4,a0
  while(*path == '/')
    80003998:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    8000399c:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    8000399e:	4b85                	li	s7,1
    800039a0:	a871                	j	80003a3c <namex+0xde>
    ip = iget(ROOTDEV, ROOTINO);
    800039a2:	4585                	li	a1,1
    800039a4:	4505                	li	a0,1
    800039a6:	ef8ff0ef          	jal	8000309e <iget>
    800039aa:	8a2a                	mv	s4,a0
    800039ac:	b7f5                	j	80003998 <namex+0x3a>
      iunlockput(ip);
    800039ae:	8552                	mv	a0,s4
    800039b0:	b6dff0ef          	jal	8000351c <iunlockput>
      return 0;
    800039b4:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    800039b6:	8552                	mv	a0,s4
    800039b8:	60e6                	ld	ra,88(sp)
    800039ba:	6446                	ld	s0,80(sp)
    800039bc:	64a6                	ld	s1,72(sp)
    800039be:	6906                	ld	s2,64(sp)
    800039c0:	79e2                	ld	s3,56(sp)
    800039c2:	7a42                	ld	s4,48(sp)
    800039c4:	7aa2                	ld	s5,40(sp)
    800039c6:	7b02                	ld	s6,32(sp)
    800039c8:	6be2                	ld	s7,24(sp)
    800039ca:	6c42                	ld	s8,16(sp)
    800039cc:	6ca2                	ld	s9,8(sp)
    800039ce:	6125                	addi	sp,sp,96
    800039d0:	8082                	ret
      iunlock(ip);
    800039d2:	8552                	mv	a0,s4
    800039d4:	9edff0ef          	jal	800033c0 <iunlock>
      return ip;
    800039d8:	bff9                	j	800039b6 <namex+0x58>
      iunlockput(ip);
    800039da:	8552                	mv	a0,s4
    800039dc:	b41ff0ef          	jal	8000351c <iunlockput>
      return 0;
    800039e0:	8a4e                	mv	s4,s3
    800039e2:	bfd1                	j	800039b6 <namex+0x58>
  len = path - s;
    800039e4:	40998633          	sub	a2,s3,s1
    800039e8:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    800039ec:	099c5063          	bge	s8,s9,80003a6c <namex+0x10e>
    memmove(name, s, DIRSIZ);
    800039f0:	4639                	li	a2,14
    800039f2:	85a6                	mv	a1,s1
    800039f4:	8556                	mv	a0,s5
    800039f6:	b08fd0ef          	jal	80000cfe <memmove>
    800039fa:	84ce                	mv	s1,s3
  while(*path == '/')
    800039fc:	0004c783          	lbu	a5,0(s1)
    80003a00:	01279763          	bne	a5,s2,80003a0e <namex+0xb0>
    path++;
    80003a04:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003a06:	0004c783          	lbu	a5,0(s1)
    80003a0a:	ff278de3          	beq	a5,s2,80003a04 <namex+0xa6>
    ilock(ip);
    80003a0e:	8552                	mv	a0,s4
    80003a10:	903ff0ef          	jal	80003312 <ilock>
    if(ip->type != T_DIR){
    80003a14:	044a1783          	lh	a5,68(s4)
    80003a18:	f9779be3          	bne	a5,s7,800039ae <namex+0x50>
    if(nameiparent && *path == '\0'){
    80003a1c:	000b0563          	beqz	s6,80003a26 <namex+0xc8>
    80003a20:	0004c783          	lbu	a5,0(s1)
    80003a24:	d7dd                	beqz	a5,800039d2 <namex+0x74>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003a26:	4601                	li	a2,0
    80003a28:	85d6                	mv	a1,s5
    80003a2a:	8552                	mv	a0,s4
    80003a2c:	e97ff0ef          	jal	800038c2 <dirlookup>
    80003a30:	89aa                	mv	s3,a0
    80003a32:	d545                	beqz	a0,800039da <namex+0x7c>
    iunlockput(ip);
    80003a34:	8552                	mv	a0,s4
    80003a36:	ae7ff0ef          	jal	8000351c <iunlockput>
    ip = next;
    80003a3a:	8a4e                	mv	s4,s3
  while(*path == '/')
    80003a3c:	0004c783          	lbu	a5,0(s1)
    80003a40:	01279763          	bne	a5,s2,80003a4e <namex+0xf0>
    path++;
    80003a44:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003a46:	0004c783          	lbu	a5,0(s1)
    80003a4a:	ff278de3          	beq	a5,s2,80003a44 <namex+0xe6>
  if(*path == 0)
    80003a4e:	cb8d                	beqz	a5,80003a80 <namex+0x122>
  while(*path != '/' && *path != 0)
    80003a50:	0004c783          	lbu	a5,0(s1)
    80003a54:	89a6                	mv	s3,s1
  len = path - s;
    80003a56:	4c81                	li	s9,0
    80003a58:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    80003a5a:	01278963          	beq	a5,s2,80003a6c <namex+0x10e>
    80003a5e:	d3d9                	beqz	a5,800039e4 <namex+0x86>
    path++;
    80003a60:	0985                	addi	s3,s3,1
  while(*path != '/' && *path != 0)
    80003a62:	0009c783          	lbu	a5,0(s3)
    80003a66:	ff279ce3          	bne	a5,s2,80003a5e <namex+0x100>
    80003a6a:	bfad                	j	800039e4 <namex+0x86>
    memmove(name, s, len);
    80003a6c:	2601                	sext.w	a2,a2
    80003a6e:	85a6                	mv	a1,s1
    80003a70:	8556                	mv	a0,s5
    80003a72:	a8cfd0ef          	jal	80000cfe <memmove>
    name[len] = 0;
    80003a76:	9cd6                	add	s9,s9,s5
    80003a78:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80003a7c:	84ce                	mv	s1,s3
    80003a7e:	bfbd                	j	800039fc <namex+0x9e>
  if(nameiparent){
    80003a80:	f20b0be3          	beqz	s6,800039b6 <namex+0x58>
    iput(ip);
    80003a84:	8552                	mv	a0,s4
    80003a86:	a0fff0ef          	jal	80003494 <iput>
    return 0;
    80003a8a:	4a01                	li	s4,0
    80003a8c:	b72d                	j	800039b6 <namex+0x58>

0000000080003a8e <dirlink>:
{
    80003a8e:	7139                	addi	sp,sp,-64
    80003a90:	fc06                	sd	ra,56(sp)
    80003a92:	f822                	sd	s0,48(sp)
    80003a94:	f04a                	sd	s2,32(sp)
    80003a96:	ec4e                	sd	s3,24(sp)
    80003a98:	e852                	sd	s4,16(sp)
    80003a9a:	0080                	addi	s0,sp,64
    80003a9c:	892a                	mv	s2,a0
    80003a9e:	8a2e                	mv	s4,a1
    80003aa0:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003aa2:	4601                	li	a2,0
    80003aa4:	e1fff0ef          	jal	800038c2 <dirlookup>
    80003aa8:	e535                	bnez	a0,80003b14 <dirlink+0x86>
    80003aaa:	f426                	sd	s1,40(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003aac:	04c92483          	lw	s1,76(s2)
    80003ab0:	c48d                	beqz	s1,80003ada <dirlink+0x4c>
    80003ab2:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003ab4:	4741                	li	a4,16
    80003ab6:	86a6                	mv	a3,s1
    80003ab8:	fc040613          	addi	a2,s0,-64
    80003abc:	4581                	li	a1,0
    80003abe:	854a                	mv	a0,s2
    80003ac0:	be3ff0ef          	jal	800036a2 <readi>
    80003ac4:	47c1                	li	a5,16
    80003ac6:	04f51b63          	bne	a0,a5,80003b1c <dirlink+0x8e>
    if(de.inum == 0)
    80003aca:	fc045783          	lhu	a5,-64(s0)
    80003ace:	c791                	beqz	a5,80003ada <dirlink+0x4c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003ad0:	24c1                	addiw	s1,s1,16
    80003ad2:	04c92783          	lw	a5,76(s2)
    80003ad6:	fcf4efe3          	bltu	s1,a5,80003ab4 <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    80003ada:	4639                	li	a2,14
    80003adc:	85d2                	mv	a1,s4
    80003ade:	fc240513          	addi	a0,s0,-62
    80003ae2:	ac2fd0ef          	jal	80000da4 <strncpy>
  de.inum = inum;
    80003ae6:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003aea:	4741                	li	a4,16
    80003aec:	86a6                	mv	a3,s1
    80003aee:	fc040613          	addi	a2,s0,-64
    80003af2:	4581                	li	a1,0
    80003af4:	854a                	mv	a0,s2
    80003af6:	ca9ff0ef          	jal	8000379e <writei>
    80003afa:	1541                	addi	a0,a0,-16
    80003afc:	00a03533          	snez	a0,a0
    80003b00:	40a00533          	neg	a0,a0
    80003b04:	74a2                	ld	s1,40(sp)
}
    80003b06:	70e2                	ld	ra,56(sp)
    80003b08:	7442                	ld	s0,48(sp)
    80003b0a:	7902                	ld	s2,32(sp)
    80003b0c:	69e2                	ld	s3,24(sp)
    80003b0e:	6a42                	ld	s4,16(sp)
    80003b10:	6121                	addi	sp,sp,64
    80003b12:	8082                	ret
    iput(ip);
    80003b14:	981ff0ef          	jal	80003494 <iput>
    return -1;
    80003b18:	557d                	li	a0,-1
    80003b1a:	b7f5                	j	80003b06 <dirlink+0x78>
      panic("dirlink read");
    80003b1c:	00004517          	auipc	a0,0x4
    80003b20:	9e450513          	addi	a0,a0,-1564 # 80007500 <etext+0x500>
    80003b24:	cbdfc0ef          	jal	800007e0 <panic>

0000000080003b28 <namei>:

struct inode*
namei(char *path)
{
    80003b28:	1101                	addi	sp,sp,-32
    80003b2a:	ec06                	sd	ra,24(sp)
    80003b2c:	e822                	sd	s0,16(sp)
    80003b2e:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003b30:	fe040613          	addi	a2,s0,-32
    80003b34:	4581                	li	a1,0
    80003b36:	e29ff0ef          	jal	8000395e <namex>
}
    80003b3a:	60e2                	ld	ra,24(sp)
    80003b3c:	6442                	ld	s0,16(sp)
    80003b3e:	6105                	addi	sp,sp,32
    80003b40:	8082                	ret

0000000080003b42 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003b42:	1141                	addi	sp,sp,-16
    80003b44:	e406                	sd	ra,8(sp)
    80003b46:	e022                	sd	s0,0(sp)
    80003b48:	0800                	addi	s0,sp,16
    80003b4a:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003b4c:	4585                	li	a1,1
    80003b4e:	e11ff0ef          	jal	8000395e <namex>
}
    80003b52:	60a2                	ld	ra,8(sp)
    80003b54:	6402                	ld	s0,0(sp)
    80003b56:	0141                	addi	sp,sp,16
    80003b58:	8082                	ret

0000000080003b5a <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003b5a:	1101                	addi	sp,sp,-32
    80003b5c:	ec06                	sd	ra,24(sp)
    80003b5e:	e822                	sd	s0,16(sp)
    80003b60:	e426                	sd	s1,8(sp)
    80003b62:	e04a                	sd	s2,0(sp)
    80003b64:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003b66:	0001f917          	auipc	s2,0x1f
    80003b6a:	5fa90913          	addi	s2,s2,1530 # 80023160 <log>
    80003b6e:	01892583          	lw	a1,24(s2)
    80003b72:	02492503          	lw	a0,36(s2)
    80003b76:	8d0ff0ef          	jal	80002c46 <bread>
    80003b7a:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003b7c:	02892603          	lw	a2,40(s2)
    80003b80:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003b82:	00c05f63          	blez	a2,80003ba0 <write_head+0x46>
    80003b86:	0001f717          	auipc	a4,0x1f
    80003b8a:	60670713          	addi	a4,a4,1542 # 8002318c <log+0x2c>
    80003b8e:	87aa                	mv	a5,a0
    80003b90:	060a                	slli	a2,a2,0x2
    80003b92:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003b94:	4314                	lw	a3,0(a4)
    80003b96:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003b98:	0711                	addi	a4,a4,4
    80003b9a:	0791                	addi	a5,a5,4
    80003b9c:	fec79ce3          	bne	a5,a2,80003b94 <write_head+0x3a>
  }
  bwrite(buf);
    80003ba0:	8526                	mv	a0,s1
    80003ba2:	97aff0ef          	jal	80002d1c <bwrite>
  brelse(buf);
    80003ba6:	8526                	mv	a0,s1
    80003ba8:	9a6ff0ef          	jal	80002d4e <brelse>
}
    80003bac:	60e2                	ld	ra,24(sp)
    80003bae:	6442                	ld	s0,16(sp)
    80003bb0:	64a2                	ld	s1,8(sp)
    80003bb2:	6902                	ld	s2,0(sp)
    80003bb4:	6105                	addi	sp,sp,32
    80003bb6:	8082                	ret

0000000080003bb8 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003bb8:	0001f797          	auipc	a5,0x1f
    80003bbc:	5d07a783          	lw	a5,1488(a5) # 80023188 <log+0x28>
    80003bc0:	0af05e63          	blez	a5,80003c7c <install_trans+0xc4>
{
    80003bc4:	715d                	addi	sp,sp,-80
    80003bc6:	e486                	sd	ra,72(sp)
    80003bc8:	e0a2                	sd	s0,64(sp)
    80003bca:	fc26                	sd	s1,56(sp)
    80003bcc:	f84a                	sd	s2,48(sp)
    80003bce:	f44e                	sd	s3,40(sp)
    80003bd0:	f052                	sd	s4,32(sp)
    80003bd2:	ec56                	sd	s5,24(sp)
    80003bd4:	e85a                	sd	s6,16(sp)
    80003bd6:	e45e                	sd	s7,8(sp)
    80003bd8:	0880                	addi	s0,sp,80
    80003bda:	8b2a                	mv	s6,a0
    80003bdc:	0001fa97          	auipc	s5,0x1f
    80003be0:	5b0a8a93          	addi	s5,s5,1456 # 8002318c <log+0x2c>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003be4:	4981                	li	s3,0
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003be6:	00004b97          	auipc	s7,0x4
    80003bea:	92ab8b93          	addi	s7,s7,-1750 # 80007510 <etext+0x510>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003bee:	0001fa17          	auipc	s4,0x1f
    80003bf2:	572a0a13          	addi	s4,s4,1394 # 80023160 <log>
    80003bf6:	a025                	j	80003c1e <install_trans+0x66>
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003bf8:	000aa603          	lw	a2,0(s5)
    80003bfc:	85ce                	mv	a1,s3
    80003bfe:	855e                	mv	a0,s7
    80003c00:	8fbfc0ef          	jal	800004fa <printf>
    80003c04:	a839                	j	80003c22 <install_trans+0x6a>
    brelse(lbuf);
    80003c06:	854a                	mv	a0,s2
    80003c08:	946ff0ef          	jal	80002d4e <brelse>
    brelse(dbuf);
    80003c0c:	8526                	mv	a0,s1
    80003c0e:	940ff0ef          	jal	80002d4e <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003c12:	2985                	addiw	s3,s3,1
    80003c14:	0a91                	addi	s5,s5,4
    80003c16:	028a2783          	lw	a5,40(s4)
    80003c1a:	04f9d663          	bge	s3,a5,80003c66 <install_trans+0xae>
    if(recovering) {
    80003c1e:	fc0b1de3          	bnez	s6,80003bf8 <install_trans+0x40>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003c22:	018a2583          	lw	a1,24(s4)
    80003c26:	013585bb          	addw	a1,a1,s3
    80003c2a:	2585                	addiw	a1,a1,1
    80003c2c:	024a2503          	lw	a0,36(s4)
    80003c30:	816ff0ef          	jal	80002c46 <bread>
    80003c34:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80003c36:	000aa583          	lw	a1,0(s5)
    80003c3a:	024a2503          	lw	a0,36(s4)
    80003c3e:	808ff0ef          	jal	80002c46 <bread>
    80003c42:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003c44:	40000613          	li	a2,1024
    80003c48:	05890593          	addi	a1,s2,88
    80003c4c:	05850513          	addi	a0,a0,88
    80003c50:	8aefd0ef          	jal	80000cfe <memmove>
    bwrite(dbuf);  // write dst to disk
    80003c54:	8526                	mv	a0,s1
    80003c56:	8c6ff0ef          	jal	80002d1c <bwrite>
    if(recovering == 0)
    80003c5a:	fa0b16e3          	bnez	s6,80003c06 <install_trans+0x4e>
      bunpin(dbuf);
    80003c5e:	8526                	mv	a0,s1
    80003c60:	9aaff0ef          	jal	80002e0a <bunpin>
    80003c64:	b74d                	j	80003c06 <install_trans+0x4e>
}
    80003c66:	60a6                	ld	ra,72(sp)
    80003c68:	6406                	ld	s0,64(sp)
    80003c6a:	74e2                	ld	s1,56(sp)
    80003c6c:	7942                	ld	s2,48(sp)
    80003c6e:	79a2                	ld	s3,40(sp)
    80003c70:	7a02                	ld	s4,32(sp)
    80003c72:	6ae2                	ld	s5,24(sp)
    80003c74:	6b42                	ld	s6,16(sp)
    80003c76:	6ba2                	ld	s7,8(sp)
    80003c78:	6161                	addi	sp,sp,80
    80003c7a:	8082                	ret
    80003c7c:	8082                	ret

0000000080003c7e <initlog>:
{
    80003c7e:	7179                	addi	sp,sp,-48
    80003c80:	f406                	sd	ra,40(sp)
    80003c82:	f022                	sd	s0,32(sp)
    80003c84:	ec26                	sd	s1,24(sp)
    80003c86:	e84a                	sd	s2,16(sp)
    80003c88:	e44e                	sd	s3,8(sp)
    80003c8a:	1800                	addi	s0,sp,48
    80003c8c:	892a                	mv	s2,a0
    80003c8e:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003c90:	0001f497          	auipc	s1,0x1f
    80003c94:	4d048493          	addi	s1,s1,1232 # 80023160 <log>
    80003c98:	00004597          	auipc	a1,0x4
    80003c9c:	89858593          	addi	a1,a1,-1896 # 80007530 <etext+0x530>
    80003ca0:	8526                	mv	a0,s1
    80003ca2:	eadfc0ef          	jal	80000b4e <initlock>
  log.start = sb->logstart;
    80003ca6:	0149a583          	lw	a1,20(s3)
    80003caa:	cc8c                	sw	a1,24(s1)
  log.dev = dev;
    80003cac:	0324a223          	sw	s2,36(s1)
  struct buf *buf = bread(log.dev, log.start);
    80003cb0:	854a                	mv	a0,s2
    80003cb2:	f95fe0ef          	jal	80002c46 <bread>
  log.lh.n = lh->n;
    80003cb6:	4d30                	lw	a2,88(a0)
    80003cb8:	d490                	sw	a2,40(s1)
  for (i = 0; i < log.lh.n; i++) {
    80003cba:	00c05f63          	blez	a2,80003cd8 <initlog+0x5a>
    80003cbe:	87aa                	mv	a5,a0
    80003cc0:	0001f717          	auipc	a4,0x1f
    80003cc4:	4cc70713          	addi	a4,a4,1228 # 8002318c <log+0x2c>
    80003cc8:	060a                	slli	a2,a2,0x2
    80003cca:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003ccc:	4ff4                	lw	a3,92(a5)
    80003cce:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003cd0:	0791                	addi	a5,a5,4
    80003cd2:	0711                	addi	a4,a4,4
    80003cd4:	fec79ce3          	bne	a5,a2,80003ccc <initlog+0x4e>
  brelse(buf);
    80003cd8:	876ff0ef          	jal	80002d4e <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003cdc:	4505                	li	a0,1
    80003cde:	edbff0ef          	jal	80003bb8 <install_trans>
  log.lh.n = 0;
    80003ce2:	0001f797          	auipc	a5,0x1f
    80003ce6:	4a07a323          	sw	zero,1190(a5) # 80023188 <log+0x28>
  write_head(); // clear the log
    80003cea:	e71ff0ef          	jal	80003b5a <write_head>
}
    80003cee:	70a2                	ld	ra,40(sp)
    80003cf0:	7402                	ld	s0,32(sp)
    80003cf2:	64e2                	ld	s1,24(sp)
    80003cf4:	6942                	ld	s2,16(sp)
    80003cf6:	69a2                	ld	s3,8(sp)
    80003cf8:	6145                	addi	sp,sp,48
    80003cfa:	8082                	ret

0000000080003cfc <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003cfc:	1101                	addi	sp,sp,-32
    80003cfe:	ec06                	sd	ra,24(sp)
    80003d00:	e822                	sd	s0,16(sp)
    80003d02:	e426                	sd	s1,8(sp)
    80003d04:	e04a                	sd	s2,0(sp)
    80003d06:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003d08:	0001f517          	auipc	a0,0x1f
    80003d0c:	45850513          	addi	a0,a0,1112 # 80023160 <log>
    80003d10:	ebffc0ef          	jal	80000bce <acquire>
  while(1){
    if(log.committing){
    80003d14:	0001f497          	auipc	s1,0x1f
    80003d18:	44c48493          	addi	s1,s1,1100 # 80023160 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003d1c:	4979                	li	s2,30
    80003d1e:	a029                	j	80003d28 <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003d20:	85a6                	mv	a1,s1
    80003d22:	8526                	mv	a0,s1
    80003d24:	a36fe0ef          	jal	80001f5a <sleep>
    if(log.committing){
    80003d28:	509c                	lw	a5,32(s1)
    80003d2a:	fbfd                	bnez	a5,80003d20 <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003d2c:	4cd8                	lw	a4,28(s1)
    80003d2e:	2705                	addiw	a4,a4,1
    80003d30:	0027179b          	slliw	a5,a4,0x2
    80003d34:	9fb9                	addw	a5,a5,a4
    80003d36:	0017979b          	slliw	a5,a5,0x1
    80003d3a:	5494                	lw	a3,40(s1)
    80003d3c:	9fb5                	addw	a5,a5,a3
    80003d3e:	00f95763          	bge	s2,a5,80003d4c <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80003d42:	85a6                	mv	a1,s1
    80003d44:	8526                	mv	a0,s1
    80003d46:	a14fe0ef          	jal	80001f5a <sleep>
    80003d4a:	bff9                	j	80003d28 <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80003d4c:	0001f517          	auipc	a0,0x1f
    80003d50:	41450513          	addi	a0,a0,1044 # 80023160 <log>
    80003d54:	cd58                	sw	a4,28(a0)
      release(&log.lock);
    80003d56:	f11fc0ef          	jal	80000c66 <release>
      break;
    }
  }
}
    80003d5a:	60e2                	ld	ra,24(sp)
    80003d5c:	6442                	ld	s0,16(sp)
    80003d5e:	64a2                	ld	s1,8(sp)
    80003d60:	6902                	ld	s2,0(sp)
    80003d62:	6105                	addi	sp,sp,32
    80003d64:	8082                	ret

0000000080003d66 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003d66:	7139                	addi	sp,sp,-64
    80003d68:	fc06                	sd	ra,56(sp)
    80003d6a:	f822                	sd	s0,48(sp)
    80003d6c:	f426                	sd	s1,40(sp)
    80003d6e:	f04a                	sd	s2,32(sp)
    80003d70:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003d72:	0001f497          	auipc	s1,0x1f
    80003d76:	3ee48493          	addi	s1,s1,1006 # 80023160 <log>
    80003d7a:	8526                	mv	a0,s1
    80003d7c:	e53fc0ef          	jal	80000bce <acquire>
  log.outstanding -= 1;
    80003d80:	4cdc                	lw	a5,28(s1)
    80003d82:	37fd                	addiw	a5,a5,-1
    80003d84:	0007891b          	sext.w	s2,a5
    80003d88:	ccdc                	sw	a5,28(s1)
  if(log.committing)
    80003d8a:	509c                	lw	a5,32(s1)
    80003d8c:	ef9d                	bnez	a5,80003dca <end_op+0x64>
    panic("log.committing");
  if(log.outstanding == 0){
    80003d8e:	04091763          	bnez	s2,80003ddc <end_op+0x76>
    do_commit = 1;
    log.committing = 1;
    80003d92:	0001f497          	auipc	s1,0x1f
    80003d96:	3ce48493          	addi	s1,s1,974 # 80023160 <log>
    80003d9a:	4785                	li	a5,1
    80003d9c:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003d9e:	8526                	mv	a0,s1
    80003da0:	ec7fc0ef          	jal	80000c66 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003da4:	549c                	lw	a5,40(s1)
    80003da6:	04f04b63          	bgtz	a5,80003dfc <end_op+0x96>
    acquire(&log.lock);
    80003daa:	0001f497          	auipc	s1,0x1f
    80003dae:	3b648493          	addi	s1,s1,950 # 80023160 <log>
    80003db2:	8526                	mv	a0,s1
    80003db4:	e1bfc0ef          	jal	80000bce <acquire>
    log.committing = 0;
    80003db8:	0204a023          	sw	zero,32(s1)
    wakeup(&log);
    80003dbc:	8526                	mv	a0,s1
    80003dbe:	9e8fe0ef          	jal	80001fa6 <wakeup>
    release(&log.lock);
    80003dc2:	8526                	mv	a0,s1
    80003dc4:	ea3fc0ef          	jal	80000c66 <release>
}
    80003dc8:	a025                	j	80003df0 <end_op+0x8a>
    80003dca:	ec4e                	sd	s3,24(sp)
    80003dcc:	e852                	sd	s4,16(sp)
    80003dce:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80003dd0:	00003517          	auipc	a0,0x3
    80003dd4:	76850513          	addi	a0,a0,1896 # 80007538 <etext+0x538>
    80003dd8:	a09fc0ef          	jal	800007e0 <panic>
    wakeup(&log);
    80003ddc:	0001f497          	auipc	s1,0x1f
    80003de0:	38448493          	addi	s1,s1,900 # 80023160 <log>
    80003de4:	8526                	mv	a0,s1
    80003de6:	9c0fe0ef          	jal	80001fa6 <wakeup>
  release(&log.lock);
    80003dea:	8526                	mv	a0,s1
    80003dec:	e7bfc0ef          	jal	80000c66 <release>
}
    80003df0:	70e2                	ld	ra,56(sp)
    80003df2:	7442                	ld	s0,48(sp)
    80003df4:	74a2                	ld	s1,40(sp)
    80003df6:	7902                	ld	s2,32(sp)
    80003df8:	6121                	addi	sp,sp,64
    80003dfa:	8082                	ret
    80003dfc:	ec4e                	sd	s3,24(sp)
    80003dfe:	e852                	sd	s4,16(sp)
    80003e00:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003e02:	0001fa97          	auipc	s5,0x1f
    80003e06:	38aa8a93          	addi	s5,s5,906 # 8002318c <log+0x2c>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80003e0a:	0001fa17          	auipc	s4,0x1f
    80003e0e:	356a0a13          	addi	s4,s4,854 # 80023160 <log>
    80003e12:	018a2583          	lw	a1,24(s4)
    80003e16:	012585bb          	addw	a1,a1,s2
    80003e1a:	2585                	addiw	a1,a1,1
    80003e1c:	024a2503          	lw	a0,36(s4)
    80003e20:	e27fe0ef          	jal	80002c46 <bread>
    80003e24:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003e26:	000aa583          	lw	a1,0(s5)
    80003e2a:	024a2503          	lw	a0,36(s4)
    80003e2e:	e19fe0ef          	jal	80002c46 <bread>
    80003e32:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003e34:	40000613          	li	a2,1024
    80003e38:	05850593          	addi	a1,a0,88
    80003e3c:	05848513          	addi	a0,s1,88
    80003e40:	ebffc0ef          	jal	80000cfe <memmove>
    bwrite(to);  // write the log
    80003e44:	8526                	mv	a0,s1
    80003e46:	ed7fe0ef          	jal	80002d1c <bwrite>
    brelse(from);
    80003e4a:	854e                	mv	a0,s3
    80003e4c:	f03fe0ef          	jal	80002d4e <brelse>
    brelse(to);
    80003e50:	8526                	mv	a0,s1
    80003e52:	efdfe0ef          	jal	80002d4e <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003e56:	2905                	addiw	s2,s2,1
    80003e58:	0a91                	addi	s5,s5,4
    80003e5a:	028a2783          	lw	a5,40(s4)
    80003e5e:	faf94ae3          	blt	s2,a5,80003e12 <end_op+0xac>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    80003e62:	cf9ff0ef          	jal	80003b5a <write_head>
    install_trans(0); // Now install writes to home locations
    80003e66:	4501                	li	a0,0
    80003e68:	d51ff0ef          	jal	80003bb8 <install_trans>
    log.lh.n = 0;
    80003e6c:	0001f797          	auipc	a5,0x1f
    80003e70:	3007ae23          	sw	zero,796(a5) # 80023188 <log+0x28>
    write_head();    // Erase the transaction from the log
    80003e74:	ce7ff0ef          	jal	80003b5a <write_head>
    80003e78:	69e2                	ld	s3,24(sp)
    80003e7a:	6a42                	ld	s4,16(sp)
    80003e7c:	6aa2                	ld	s5,8(sp)
    80003e7e:	b735                	j	80003daa <end_op+0x44>

0000000080003e80 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80003e80:	1101                	addi	sp,sp,-32
    80003e82:	ec06                	sd	ra,24(sp)
    80003e84:	e822                	sd	s0,16(sp)
    80003e86:	e426                	sd	s1,8(sp)
    80003e88:	e04a                	sd	s2,0(sp)
    80003e8a:	1000                	addi	s0,sp,32
    80003e8c:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80003e8e:	0001f917          	auipc	s2,0x1f
    80003e92:	2d290913          	addi	s2,s2,722 # 80023160 <log>
    80003e96:	854a                	mv	a0,s2
    80003e98:	d37fc0ef          	jal	80000bce <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80003e9c:	02892603          	lw	a2,40(s2)
    80003ea0:	47f5                	li	a5,29
    80003ea2:	04c7cc63          	blt	a5,a2,80003efa <log_write+0x7a>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003ea6:	0001f797          	auipc	a5,0x1f
    80003eaa:	2d67a783          	lw	a5,726(a5) # 8002317c <log+0x1c>
    80003eae:	04f05c63          	blez	a5,80003f06 <log_write+0x86>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80003eb2:	4781                	li	a5,0
    80003eb4:	04c05f63          	blez	a2,80003f12 <log_write+0x92>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003eb8:	44cc                	lw	a1,12(s1)
    80003eba:	0001f717          	auipc	a4,0x1f
    80003ebe:	2d270713          	addi	a4,a4,722 # 8002318c <log+0x2c>
  for (i = 0; i < log.lh.n; i++) {
    80003ec2:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003ec4:	4314                	lw	a3,0(a4)
    80003ec6:	04b68663          	beq	a3,a1,80003f12 <log_write+0x92>
  for (i = 0; i < log.lh.n; i++) {
    80003eca:	2785                	addiw	a5,a5,1
    80003ecc:	0711                	addi	a4,a4,4
    80003ece:	fef61be3          	bne	a2,a5,80003ec4 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80003ed2:	0621                	addi	a2,a2,8
    80003ed4:	060a                	slli	a2,a2,0x2
    80003ed6:	0001f797          	auipc	a5,0x1f
    80003eda:	28a78793          	addi	a5,a5,650 # 80023160 <log>
    80003ede:	97b2                	add	a5,a5,a2
    80003ee0:	44d8                	lw	a4,12(s1)
    80003ee2:	c7d8                	sw	a4,12(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80003ee4:	8526                	mv	a0,s1
    80003ee6:	ef1fe0ef          	jal	80002dd6 <bpin>
    log.lh.n++;
    80003eea:	0001f717          	auipc	a4,0x1f
    80003eee:	27670713          	addi	a4,a4,630 # 80023160 <log>
    80003ef2:	571c                	lw	a5,40(a4)
    80003ef4:	2785                	addiw	a5,a5,1
    80003ef6:	d71c                	sw	a5,40(a4)
    80003ef8:	a80d                	j	80003f2a <log_write+0xaa>
    panic("too big a transaction");
    80003efa:	00003517          	auipc	a0,0x3
    80003efe:	64e50513          	addi	a0,a0,1614 # 80007548 <etext+0x548>
    80003f02:	8dffc0ef          	jal	800007e0 <panic>
    panic("log_write outside of trans");
    80003f06:	00003517          	auipc	a0,0x3
    80003f0a:	65a50513          	addi	a0,a0,1626 # 80007560 <etext+0x560>
    80003f0e:	8d3fc0ef          	jal	800007e0 <panic>
  log.lh.block[i] = b->blockno;
    80003f12:	00878693          	addi	a3,a5,8
    80003f16:	068a                	slli	a3,a3,0x2
    80003f18:	0001f717          	auipc	a4,0x1f
    80003f1c:	24870713          	addi	a4,a4,584 # 80023160 <log>
    80003f20:	9736                	add	a4,a4,a3
    80003f22:	44d4                	lw	a3,12(s1)
    80003f24:	c754                	sw	a3,12(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80003f26:	faf60fe3          	beq	a2,a5,80003ee4 <log_write+0x64>
  }
  release(&log.lock);
    80003f2a:	0001f517          	auipc	a0,0x1f
    80003f2e:	23650513          	addi	a0,a0,566 # 80023160 <log>
    80003f32:	d35fc0ef          	jal	80000c66 <release>
}
    80003f36:	60e2                	ld	ra,24(sp)
    80003f38:	6442                	ld	s0,16(sp)
    80003f3a:	64a2                	ld	s1,8(sp)
    80003f3c:	6902                	ld	s2,0(sp)
    80003f3e:	6105                	addi	sp,sp,32
    80003f40:	8082                	ret

0000000080003f42 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80003f42:	1101                	addi	sp,sp,-32
    80003f44:	ec06                	sd	ra,24(sp)
    80003f46:	e822                	sd	s0,16(sp)
    80003f48:	e426                	sd	s1,8(sp)
    80003f4a:	e04a                	sd	s2,0(sp)
    80003f4c:	1000                	addi	s0,sp,32
    80003f4e:	84aa                	mv	s1,a0
    80003f50:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80003f52:	00003597          	auipc	a1,0x3
    80003f56:	62e58593          	addi	a1,a1,1582 # 80007580 <etext+0x580>
    80003f5a:	0521                	addi	a0,a0,8
    80003f5c:	bf3fc0ef          	jal	80000b4e <initlock>
  lk->name = name;
    80003f60:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80003f64:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003f68:	0204a423          	sw	zero,40(s1)
}
    80003f6c:	60e2                	ld	ra,24(sp)
    80003f6e:	6442                	ld	s0,16(sp)
    80003f70:	64a2                	ld	s1,8(sp)
    80003f72:	6902                	ld	s2,0(sp)
    80003f74:	6105                	addi	sp,sp,32
    80003f76:	8082                	ret

0000000080003f78 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80003f78:	1101                	addi	sp,sp,-32
    80003f7a:	ec06                	sd	ra,24(sp)
    80003f7c:	e822                	sd	s0,16(sp)
    80003f7e:	e426                	sd	s1,8(sp)
    80003f80:	e04a                	sd	s2,0(sp)
    80003f82:	1000                	addi	s0,sp,32
    80003f84:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80003f86:	00850913          	addi	s2,a0,8
    80003f8a:	854a                	mv	a0,s2
    80003f8c:	c43fc0ef          	jal	80000bce <acquire>
  while (lk->locked) {
    80003f90:	409c                	lw	a5,0(s1)
    80003f92:	c799                	beqz	a5,80003fa0 <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    80003f94:	85ca                	mv	a1,s2
    80003f96:	8526                	mv	a0,s1
    80003f98:	fc3fd0ef          	jal	80001f5a <sleep>
  while (lk->locked) {
    80003f9c:	409c                	lw	a5,0(s1)
    80003f9e:	fbfd                	bnez	a5,80003f94 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80003fa0:	4785                	li	a5,1
    80003fa2:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80003fa4:	92ffd0ef          	jal	800018d2 <myproc>
    80003fa8:	591c                	lw	a5,48(a0)
    80003faa:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80003fac:	854a                	mv	a0,s2
    80003fae:	cb9fc0ef          	jal	80000c66 <release>
}
    80003fb2:	60e2                	ld	ra,24(sp)
    80003fb4:	6442                	ld	s0,16(sp)
    80003fb6:	64a2                	ld	s1,8(sp)
    80003fb8:	6902                	ld	s2,0(sp)
    80003fba:	6105                	addi	sp,sp,32
    80003fbc:	8082                	ret

0000000080003fbe <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80003fbe:	1101                	addi	sp,sp,-32
    80003fc0:	ec06                	sd	ra,24(sp)
    80003fc2:	e822                	sd	s0,16(sp)
    80003fc4:	e426                	sd	s1,8(sp)
    80003fc6:	e04a                	sd	s2,0(sp)
    80003fc8:	1000                	addi	s0,sp,32
    80003fca:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80003fcc:	00850913          	addi	s2,a0,8
    80003fd0:	854a                	mv	a0,s2
    80003fd2:	bfdfc0ef          	jal	80000bce <acquire>
  lk->locked = 0;
    80003fd6:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003fda:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80003fde:	8526                	mv	a0,s1
    80003fe0:	fc7fd0ef          	jal	80001fa6 <wakeup>
  release(&lk->lk);
    80003fe4:	854a                	mv	a0,s2
    80003fe6:	c81fc0ef          	jal	80000c66 <release>
}
    80003fea:	60e2                	ld	ra,24(sp)
    80003fec:	6442                	ld	s0,16(sp)
    80003fee:	64a2                	ld	s1,8(sp)
    80003ff0:	6902                	ld	s2,0(sp)
    80003ff2:	6105                	addi	sp,sp,32
    80003ff4:	8082                	ret

0000000080003ff6 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80003ff6:	7179                	addi	sp,sp,-48
    80003ff8:	f406                	sd	ra,40(sp)
    80003ffa:	f022                	sd	s0,32(sp)
    80003ffc:	ec26                	sd	s1,24(sp)
    80003ffe:	e84a                	sd	s2,16(sp)
    80004000:	1800                	addi	s0,sp,48
    80004002:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    80004004:	00850913          	addi	s2,a0,8
    80004008:	854a                	mv	a0,s2
    8000400a:	bc5fc0ef          	jal	80000bce <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    8000400e:	409c                	lw	a5,0(s1)
    80004010:	ef81                	bnez	a5,80004028 <holdingsleep+0x32>
    80004012:	4481                	li	s1,0
  release(&lk->lk);
    80004014:	854a                	mv	a0,s2
    80004016:	c51fc0ef          	jal	80000c66 <release>
  return r;
}
    8000401a:	8526                	mv	a0,s1
    8000401c:	70a2                	ld	ra,40(sp)
    8000401e:	7402                	ld	s0,32(sp)
    80004020:	64e2                	ld	s1,24(sp)
    80004022:	6942                	ld	s2,16(sp)
    80004024:	6145                	addi	sp,sp,48
    80004026:	8082                	ret
    80004028:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    8000402a:	0284a983          	lw	s3,40(s1)
    8000402e:	8a5fd0ef          	jal	800018d2 <myproc>
    80004032:	5904                	lw	s1,48(a0)
    80004034:	413484b3          	sub	s1,s1,s3
    80004038:	0014b493          	seqz	s1,s1
    8000403c:	69a2                	ld	s3,8(sp)
    8000403e:	bfd9                	j	80004014 <holdingsleep+0x1e>

0000000080004040 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004040:	1141                	addi	sp,sp,-16
    80004042:	e406                	sd	ra,8(sp)
    80004044:	e022                	sd	s0,0(sp)
    80004046:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80004048:	00003597          	auipc	a1,0x3
    8000404c:	54858593          	addi	a1,a1,1352 # 80007590 <etext+0x590>
    80004050:	0001f517          	auipc	a0,0x1f
    80004054:	25850513          	addi	a0,a0,600 # 800232a8 <ftable>
    80004058:	af7fc0ef          	jal	80000b4e <initlock>
}
    8000405c:	60a2                	ld	ra,8(sp)
    8000405e:	6402                	ld	s0,0(sp)
    80004060:	0141                	addi	sp,sp,16
    80004062:	8082                	ret

0000000080004064 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80004064:	1101                	addi	sp,sp,-32
    80004066:	ec06                	sd	ra,24(sp)
    80004068:	e822                	sd	s0,16(sp)
    8000406a:	e426                	sd	s1,8(sp)
    8000406c:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    8000406e:	0001f517          	auipc	a0,0x1f
    80004072:	23a50513          	addi	a0,a0,570 # 800232a8 <ftable>
    80004076:	b59fc0ef          	jal	80000bce <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    8000407a:	0001f497          	auipc	s1,0x1f
    8000407e:	24648493          	addi	s1,s1,582 # 800232c0 <ftable+0x18>
    80004082:	00020717          	auipc	a4,0x20
    80004086:	1de70713          	addi	a4,a4,478 # 80024260 <disk>
    if(f->ref == 0){
    8000408a:	40dc                	lw	a5,4(s1)
    8000408c:	cf89                	beqz	a5,800040a6 <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    8000408e:	02848493          	addi	s1,s1,40
    80004092:	fee49ce3          	bne	s1,a4,8000408a <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004096:	0001f517          	auipc	a0,0x1f
    8000409a:	21250513          	addi	a0,a0,530 # 800232a8 <ftable>
    8000409e:	bc9fc0ef          	jal	80000c66 <release>
  return 0;
    800040a2:	4481                	li	s1,0
    800040a4:	a809                	j	800040b6 <filealloc+0x52>
      f->ref = 1;
    800040a6:	4785                	li	a5,1
    800040a8:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800040aa:	0001f517          	auipc	a0,0x1f
    800040ae:	1fe50513          	addi	a0,a0,510 # 800232a8 <ftable>
    800040b2:	bb5fc0ef          	jal	80000c66 <release>
}
    800040b6:	8526                	mv	a0,s1
    800040b8:	60e2                	ld	ra,24(sp)
    800040ba:	6442                	ld	s0,16(sp)
    800040bc:	64a2                	ld	s1,8(sp)
    800040be:	6105                	addi	sp,sp,32
    800040c0:	8082                	ret

00000000800040c2 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    800040c2:	1101                	addi	sp,sp,-32
    800040c4:	ec06                	sd	ra,24(sp)
    800040c6:	e822                	sd	s0,16(sp)
    800040c8:	e426                	sd	s1,8(sp)
    800040ca:	1000                	addi	s0,sp,32
    800040cc:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800040ce:	0001f517          	auipc	a0,0x1f
    800040d2:	1da50513          	addi	a0,a0,474 # 800232a8 <ftable>
    800040d6:	af9fc0ef          	jal	80000bce <acquire>
  if(f->ref < 1)
    800040da:	40dc                	lw	a5,4(s1)
    800040dc:	02f05063          	blez	a5,800040fc <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800040e0:	2785                	addiw	a5,a5,1
    800040e2:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800040e4:	0001f517          	auipc	a0,0x1f
    800040e8:	1c450513          	addi	a0,a0,452 # 800232a8 <ftable>
    800040ec:	b7bfc0ef          	jal	80000c66 <release>
  return f;
}
    800040f0:	8526                	mv	a0,s1
    800040f2:	60e2                	ld	ra,24(sp)
    800040f4:	6442                	ld	s0,16(sp)
    800040f6:	64a2                	ld	s1,8(sp)
    800040f8:	6105                	addi	sp,sp,32
    800040fa:	8082                	ret
    panic("filedup");
    800040fc:	00003517          	auipc	a0,0x3
    80004100:	49c50513          	addi	a0,a0,1180 # 80007598 <etext+0x598>
    80004104:	edcfc0ef          	jal	800007e0 <panic>

0000000080004108 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004108:	7139                	addi	sp,sp,-64
    8000410a:	fc06                	sd	ra,56(sp)
    8000410c:	f822                	sd	s0,48(sp)
    8000410e:	f426                	sd	s1,40(sp)
    80004110:	0080                	addi	s0,sp,64
    80004112:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004114:	0001f517          	auipc	a0,0x1f
    80004118:	19450513          	addi	a0,a0,404 # 800232a8 <ftable>
    8000411c:	ab3fc0ef          	jal	80000bce <acquire>
  if(f->ref < 1)
    80004120:	40dc                	lw	a5,4(s1)
    80004122:	04f05a63          	blez	a5,80004176 <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    80004126:	37fd                	addiw	a5,a5,-1
    80004128:	0007871b          	sext.w	a4,a5
    8000412c:	c0dc                	sw	a5,4(s1)
    8000412e:	04e04e63          	bgtz	a4,8000418a <fileclose+0x82>
    80004132:	f04a                	sd	s2,32(sp)
    80004134:	ec4e                	sd	s3,24(sp)
    80004136:	e852                	sd	s4,16(sp)
    80004138:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    8000413a:	0004a903          	lw	s2,0(s1)
    8000413e:	0094ca83          	lbu	s5,9(s1)
    80004142:	0104ba03          	ld	s4,16(s1)
    80004146:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    8000414a:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    8000414e:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004152:	0001f517          	auipc	a0,0x1f
    80004156:	15650513          	addi	a0,a0,342 # 800232a8 <ftable>
    8000415a:	b0dfc0ef          	jal	80000c66 <release>

  if(ff.type == FD_PIPE){
    8000415e:	4785                	li	a5,1
    80004160:	04f90063          	beq	s2,a5,800041a0 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80004164:	3979                	addiw	s2,s2,-2
    80004166:	4785                	li	a5,1
    80004168:	0527f563          	bgeu	a5,s2,800041b2 <fileclose+0xaa>
    8000416c:	7902                	ld	s2,32(sp)
    8000416e:	69e2                	ld	s3,24(sp)
    80004170:	6a42                	ld	s4,16(sp)
    80004172:	6aa2                	ld	s5,8(sp)
    80004174:	a00d                	j	80004196 <fileclose+0x8e>
    80004176:	f04a                	sd	s2,32(sp)
    80004178:	ec4e                	sd	s3,24(sp)
    8000417a:	e852                	sd	s4,16(sp)
    8000417c:	e456                	sd	s5,8(sp)
    panic("fileclose");
    8000417e:	00003517          	auipc	a0,0x3
    80004182:	42250513          	addi	a0,a0,1058 # 800075a0 <etext+0x5a0>
    80004186:	e5afc0ef          	jal	800007e0 <panic>
    release(&ftable.lock);
    8000418a:	0001f517          	auipc	a0,0x1f
    8000418e:	11e50513          	addi	a0,a0,286 # 800232a8 <ftable>
    80004192:	ad5fc0ef          	jal	80000c66 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80004196:	70e2                	ld	ra,56(sp)
    80004198:	7442                	ld	s0,48(sp)
    8000419a:	74a2                	ld	s1,40(sp)
    8000419c:	6121                	addi	sp,sp,64
    8000419e:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800041a0:	85d6                	mv	a1,s5
    800041a2:	8552                	mv	a0,s4
    800041a4:	336000ef          	jal	800044da <pipeclose>
    800041a8:	7902                	ld	s2,32(sp)
    800041aa:	69e2                	ld	s3,24(sp)
    800041ac:	6a42                	ld	s4,16(sp)
    800041ae:	6aa2                	ld	s5,8(sp)
    800041b0:	b7dd                	j	80004196 <fileclose+0x8e>
    begin_op();
    800041b2:	b4bff0ef          	jal	80003cfc <begin_op>
    iput(ff.ip);
    800041b6:	854e                	mv	a0,s3
    800041b8:	adcff0ef          	jal	80003494 <iput>
    end_op();
    800041bc:	babff0ef          	jal	80003d66 <end_op>
    800041c0:	7902                	ld	s2,32(sp)
    800041c2:	69e2                	ld	s3,24(sp)
    800041c4:	6a42                	ld	s4,16(sp)
    800041c6:	6aa2                	ld	s5,8(sp)
    800041c8:	b7f9                	j	80004196 <fileclose+0x8e>

00000000800041ca <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800041ca:	715d                	addi	sp,sp,-80
    800041cc:	e486                	sd	ra,72(sp)
    800041ce:	e0a2                	sd	s0,64(sp)
    800041d0:	fc26                	sd	s1,56(sp)
    800041d2:	f44e                	sd	s3,40(sp)
    800041d4:	0880                	addi	s0,sp,80
    800041d6:	84aa                	mv	s1,a0
    800041d8:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    800041da:	ef8fd0ef          	jal	800018d2 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    800041de:	409c                	lw	a5,0(s1)
    800041e0:	37f9                	addiw	a5,a5,-2
    800041e2:	4705                	li	a4,1
    800041e4:	04f76063          	bltu	a4,a5,80004224 <filestat+0x5a>
    800041e8:	f84a                	sd	s2,48(sp)
    800041ea:	892a                	mv	s2,a0
    ilock(f->ip);
    800041ec:	6c88                	ld	a0,24(s1)
    800041ee:	924ff0ef          	jal	80003312 <ilock>
    stati(f->ip, &st);
    800041f2:	fb840593          	addi	a1,s0,-72
    800041f6:	6c88                	ld	a0,24(s1)
    800041f8:	c80ff0ef          	jal	80003678 <stati>
    iunlock(f->ip);
    800041fc:	6c88                	ld	a0,24(s1)
    800041fe:	9c2ff0ef          	jal	800033c0 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80004202:	46e1                	li	a3,24
    80004204:	fb840613          	addi	a2,s0,-72
    80004208:	85ce                	mv	a1,s3
    8000420a:	05093503          	ld	a0,80(s2)
    8000420e:	bd8fd0ef          	jal	800015e6 <copyout>
    80004212:	41f5551b          	sraiw	a0,a0,0x1f
    80004216:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80004218:	60a6                	ld	ra,72(sp)
    8000421a:	6406                	ld	s0,64(sp)
    8000421c:	74e2                	ld	s1,56(sp)
    8000421e:	79a2                	ld	s3,40(sp)
    80004220:	6161                	addi	sp,sp,80
    80004222:	8082                	ret
  return -1;
    80004224:	557d                	li	a0,-1
    80004226:	bfcd                	j	80004218 <filestat+0x4e>

0000000080004228 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004228:	7179                	addi	sp,sp,-48
    8000422a:	f406                	sd	ra,40(sp)
    8000422c:	f022                	sd	s0,32(sp)
    8000422e:	e84a                	sd	s2,16(sp)
    80004230:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80004232:	00854783          	lbu	a5,8(a0)
    80004236:	cfd1                	beqz	a5,800042d2 <fileread+0xaa>
    80004238:	ec26                	sd	s1,24(sp)
    8000423a:	e44e                	sd	s3,8(sp)
    8000423c:	84aa                	mv	s1,a0
    8000423e:	89ae                	mv	s3,a1
    80004240:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80004242:	411c                	lw	a5,0(a0)
    80004244:	4705                	li	a4,1
    80004246:	04e78363          	beq	a5,a4,8000428c <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    8000424a:	470d                	li	a4,3
    8000424c:	04e78763          	beq	a5,a4,8000429a <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    80004250:	4709                	li	a4,2
    80004252:	06e79a63          	bne	a5,a4,800042c6 <fileread+0x9e>
    ilock(f->ip);
    80004256:	6d08                	ld	a0,24(a0)
    80004258:	8baff0ef          	jal	80003312 <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    8000425c:	874a                	mv	a4,s2
    8000425e:	5094                	lw	a3,32(s1)
    80004260:	864e                	mv	a2,s3
    80004262:	4585                	li	a1,1
    80004264:	6c88                	ld	a0,24(s1)
    80004266:	c3cff0ef          	jal	800036a2 <readi>
    8000426a:	892a                	mv	s2,a0
    8000426c:	00a05563          	blez	a0,80004276 <fileread+0x4e>
      f->off += r;
    80004270:	509c                	lw	a5,32(s1)
    80004272:	9fa9                	addw	a5,a5,a0
    80004274:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004276:	6c88                	ld	a0,24(s1)
    80004278:	948ff0ef          	jal	800033c0 <iunlock>
    8000427c:	64e2                	ld	s1,24(sp)
    8000427e:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80004280:	854a                	mv	a0,s2
    80004282:	70a2                	ld	ra,40(sp)
    80004284:	7402                	ld	s0,32(sp)
    80004286:	6942                	ld	s2,16(sp)
    80004288:	6145                	addi	sp,sp,48
    8000428a:	8082                	ret
    r = piperead(f->pipe, addr, n);
    8000428c:	6908                	ld	a0,16(a0)
    8000428e:	388000ef          	jal	80004616 <piperead>
    80004292:	892a                	mv	s2,a0
    80004294:	64e2                	ld	s1,24(sp)
    80004296:	69a2                	ld	s3,8(sp)
    80004298:	b7e5                	j	80004280 <fileread+0x58>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    8000429a:	02451783          	lh	a5,36(a0)
    8000429e:	03079693          	slli	a3,a5,0x30
    800042a2:	92c1                	srli	a3,a3,0x30
    800042a4:	4725                	li	a4,9
    800042a6:	02d76863          	bltu	a4,a3,800042d6 <fileread+0xae>
    800042aa:	0792                	slli	a5,a5,0x4
    800042ac:	0001f717          	auipc	a4,0x1f
    800042b0:	f5c70713          	addi	a4,a4,-164 # 80023208 <devsw>
    800042b4:	97ba                	add	a5,a5,a4
    800042b6:	639c                	ld	a5,0(a5)
    800042b8:	c39d                	beqz	a5,800042de <fileread+0xb6>
    r = devsw[f->major].read(1, addr, n);
    800042ba:	4505                	li	a0,1
    800042bc:	9782                	jalr	a5
    800042be:	892a                	mv	s2,a0
    800042c0:	64e2                	ld	s1,24(sp)
    800042c2:	69a2                	ld	s3,8(sp)
    800042c4:	bf75                	j	80004280 <fileread+0x58>
    panic("fileread");
    800042c6:	00003517          	auipc	a0,0x3
    800042ca:	2ea50513          	addi	a0,a0,746 # 800075b0 <etext+0x5b0>
    800042ce:	d12fc0ef          	jal	800007e0 <panic>
    return -1;
    800042d2:	597d                	li	s2,-1
    800042d4:	b775                	j	80004280 <fileread+0x58>
      return -1;
    800042d6:	597d                	li	s2,-1
    800042d8:	64e2                	ld	s1,24(sp)
    800042da:	69a2                	ld	s3,8(sp)
    800042dc:	b755                	j	80004280 <fileread+0x58>
    800042de:	597d                	li	s2,-1
    800042e0:	64e2                	ld	s1,24(sp)
    800042e2:	69a2                	ld	s3,8(sp)
    800042e4:	bf71                	j	80004280 <fileread+0x58>

00000000800042e6 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    800042e6:	00954783          	lbu	a5,9(a0)
    800042ea:	10078b63          	beqz	a5,80004400 <filewrite+0x11a>
{
    800042ee:	715d                	addi	sp,sp,-80
    800042f0:	e486                	sd	ra,72(sp)
    800042f2:	e0a2                	sd	s0,64(sp)
    800042f4:	f84a                	sd	s2,48(sp)
    800042f6:	f052                	sd	s4,32(sp)
    800042f8:	e85a                	sd	s6,16(sp)
    800042fa:	0880                	addi	s0,sp,80
    800042fc:	892a                	mv	s2,a0
    800042fe:	8b2e                	mv	s6,a1
    80004300:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    80004302:	411c                	lw	a5,0(a0)
    80004304:	4705                	li	a4,1
    80004306:	02e78763          	beq	a5,a4,80004334 <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    8000430a:	470d                	li	a4,3
    8000430c:	02e78863          	beq	a5,a4,8000433c <filewrite+0x56>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80004310:	4709                	li	a4,2
    80004312:	0ce79c63          	bne	a5,a4,800043ea <filewrite+0x104>
    80004316:	f44e                	sd	s3,40(sp)
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80004318:	0ac05863          	blez	a2,800043c8 <filewrite+0xe2>
    8000431c:	fc26                	sd	s1,56(sp)
    8000431e:	ec56                	sd	s5,24(sp)
    80004320:	e45e                	sd	s7,8(sp)
    80004322:	e062                	sd	s8,0(sp)
    int i = 0;
    80004324:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    80004326:	6b85                	lui	s7,0x1
    80004328:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    8000432c:	6c05                	lui	s8,0x1
    8000432e:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    80004332:	a8b5                	j	800043ae <filewrite+0xc8>
    ret = pipewrite(f->pipe, addr, n);
    80004334:	6908                	ld	a0,16(a0)
    80004336:	1fc000ef          	jal	80004532 <pipewrite>
    8000433a:	a04d                	j	800043dc <filewrite+0xf6>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    8000433c:	02451783          	lh	a5,36(a0)
    80004340:	03079693          	slli	a3,a5,0x30
    80004344:	92c1                	srli	a3,a3,0x30
    80004346:	4725                	li	a4,9
    80004348:	0ad76e63          	bltu	a4,a3,80004404 <filewrite+0x11e>
    8000434c:	0792                	slli	a5,a5,0x4
    8000434e:	0001f717          	auipc	a4,0x1f
    80004352:	eba70713          	addi	a4,a4,-326 # 80023208 <devsw>
    80004356:	97ba                	add	a5,a5,a4
    80004358:	679c                	ld	a5,8(a5)
    8000435a:	c7dd                	beqz	a5,80004408 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    8000435c:	4505                	li	a0,1
    8000435e:	9782                	jalr	a5
    80004360:	a8b5                	j	800043dc <filewrite+0xf6>
      if(n1 > max)
    80004362:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    80004366:	997ff0ef          	jal	80003cfc <begin_op>
      ilock(f->ip);
    8000436a:	01893503          	ld	a0,24(s2)
    8000436e:	fa5fe0ef          	jal	80003312 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004372:	8756                	mv	a4,s5
    80004374:	02092683          	lw	a3,32(s2)
    80004378:	01698633          	add	a2,s3,s6
    8000437c:	4585                	li	a1,1
    8000437e:	01893503          	ld	a0,24(s2)
    80004382:	c1cff0ef          	jal	8000379e <writei>
    80004386:	84aa                	mv	s1,a0
    80004388:	00a05763          	blez	a0,80004396 <filewrite+0xb0>
        f->off += r;
    8000438c:	02092783          	lw	a5,32(s2)
    80004390:	9fa9                	addw	a5,a5,a0
    80004392:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004396:	01893503          	ld	a0,24(s2)
    8000439a:	826ff0ef          	jal	800033c0 <iunlock>
      end_op();
    8000439e:	9c9ff0ef          	jal	80003d66 <end_op>

      if(r != n1){
    800043a2:	029a9563          	bne	s5,s1,800043cc <filewrite+0xe6>
        // error from writei
        break;
      }
      i += r;
    800043a6:	013489bb          	addw	s3,s1,s3
    while(i < n){
    800043aa:	0149da63          	bge	s3,s4,800043be <filewrite+0xd8>
      int n1 = n - i;
    800043ae:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    800043b2:	0004879b          	sext.w	a5,s1
    800043b6:	fafbd6e3          	bge	s7,a5,80004362 <filewrite+0x7c>
    800043ba:	84e2                	mv	s1,s8
    800043bc:	b75d                	j	80004362 <filewrite+0x7c>
    800043be:	74e2                	ld	s1,56(sp)
    800043c0:	6ae2                	ld	s5,24(sp)
    800043c2:	6ba2                	ld	s7,8(sp)
    800043c4:	6c02                	ld	s8,0(sp)
    800043c6:	a039                	j	800043d4 <filewrite+0xee>
    int i = 0;
    800043c8:	4981                	li	s3,0
    800043ca:	a029                	j	800043d4 <filewrite+0xee>
    800043cc:	74e2                	ld	s1,56(sp)
    800043ce:	6ae2                	ld	s5,24(sp)
    800043d0:	6ba2                	ld	s7,8(sp)
    800043d2:	6c02                	ld	s8,0(sp)
    }
    ret = (i == n ? n : -1);
    800043d4:	033a1c63          	bne	s4,s3,8000440c <filewrite+0x126>
    800043d8:	8552                	mv	a0,s4
    800043da:	79a2                	ld	s3,40(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    800043dc:	60a6                	ld	ra,72(sp)
    800043de:	6406                	ld	s0,64(sp)
    800043e0:	7942                	ld	s2,48(sp)
    800043e2:	7a02                	ld	s4,32(sp)
    800043e4:	6b42                	ld	s6,16(sp)
    800043e6:	6161                	addi	sp,sp,80
    800043e8:	8082                	ret
    800043ea:	fc26                	sd	s1,56(sp)
    800043ec:	f44e                	sd	s3,40(sp)
    800043ee:	ec56                	sd	s5,24(sp)
    800043f0:	e45e                	sd	s7,8(sp)
    800043f2:	e062                	sd	s8,0(sp)
    panic("filewrite");
    800043f4:	00003517          	auipc	a0,0x3
    800043f8:	1cc50513          	addi	a0,a0,460 # 800075c0 <etext+0x5c0>
    800043fc:	be4fc0ef          	jal	800007e0 <panic>
    return -1;
    80004400:	557d                	li	a0,-1
}
    80004402:	8082                	ret
      return -1;
    80004404:	557d                	li	a0,-1
    80004406:	bfd9                	j	800043dc <filewrite+0xf6>
    80004408:	557d                	li	a0,-1
    8000440a:	bfc9                	j	800043dc <filewrite+0xf6>
    ret = (i == n ? n : -1);
    8000440c:	557d                	li	a0,-1
    8000440e:	79a2                	ld	s3,40(sp)
    80004410:	b7f1                	j	800043dc <filewrite+0xf6>

0000000080004412 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004412:	7179                	addi	sp,sp,-48
    80004414:	f406                	sd	ra,40(sp)
    80004416:	f022                	sd	s0,32(sp)
    80004418:	ec26                	sd	s1,24(sp)
    8000441a:	e052                	sd	s4,0(sp)
    8000441c:	1800                	addi	s0,sp,48
    8000441e:	84aa                	mv	s1,a0
    80004420:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004422:	0005b023          	sd	zero,0(a1)
    80004426:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    8000442a:	c3bff0ef          	jal	80004064 <filealloc>
    8000442e:	e088                	sd	a0,0(s1)
    80004430:	c549                	beqz	a0,800044ba <pipealloc+0xa8>
    80004432:	c33ff0ef          	jal	80004064 <filealloc>
    80004436:	00aa3023          	sd	a0,0(s4)
    8000443a:	cd25                	beqz	a0,800044b2 <pipealloc+0xa0>
    8000443c:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    8000443e:	ec0fc0ef          	jal	80000afe <kalloc>
    80004442:	892a                	mv	s2,a0
    80004444:	c12d                	beqz	a0,800044a6 <pipealloc+0x94>
    80004446:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004448:	4985                	li	s3,1
    8000444a:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    8000444e:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004452:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004456:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    8000445a:	00003597          	auipc	a1,0x3
    8000445e:	17658593          	addi	a1,a1,374 # 800075d0 <etext+0x5d0>
    80004462:	eecfc0ef          	jal	80000b4e <initlock>
  (*f0)->type = FD_PIPE;
    80004466:	609c                	ld	a5,0(s1)
    80004468:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    8000446c:	609c                	ld	a5,0(s1)
    8000446e:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004472:	609c                	ld	a5,0(s1)
    80004474:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004478:	609c                	ld	a5,0(s1)
    8000447a:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    8000447e:	000a3783          	ld	a5,0(s4)
    80004482:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004486:	000a3783          	ld	a5,0(s4)
    8000448a:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    8000448e:	000a3783          	ld	a5,0(s4)
    80004492:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004496:	000a3783          	ld	a5,0(s4)
    8000449a:	0127b823          	sd	s2,16(a5)
  return 0;
    8000449e:	4501                	li	a0,0
    800044a0:	6942                	ld	s2,16(sp)
    800044a2:	69a2                	ld	s3,8(sp)
    800044a4:	a01d                	j	800044ca <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    800044a6:	6088                	ld	a0,0(s1)
    800044a8:	c119                	beqz	a0,800044ae <pipealloc+0x9c>
    800044aa:	6942                	ld	s2,16(sp)
    800044ac:	a029                	j	800044b6 <pipealloc+0xa4>
    800044ae:	6942                	ld	s2,16(sp)
    800044b0:	a029                	j	800044ba <pipealloc+0xa8>
    800044b2:	6088                	ld	a0,0(s1)
    800044b4:	c10d                	beqz	a0,800044d6 <pipealloc+0xc4>
    fileclose(*f0);
    800044b6:	c53ff0ef          	jal	80004108 <fileclose>
  if(*f1)
    800044ba:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    800044be:	557d                	li	a0,-1
  if(*f1)
    800044c0:	c789                	beqz	a5,800044ca <pipealloc+0xb8>
    fileclose(*f1);
    800044c2:	853e                	mv	a0,a5
    800044c4:	c45ff0ef          	jal	80004108 <fileclose>
  return -1;
    800044c8:	557d                	li	a0,-1
}
    800044ca:	70a2                	ld	ra,40(sp)
    800044cc:	7402                	ld	s0,32(sp)
    800044ce:	64e2                	ld	s1,24(sp)
    800044d0:	6a02                	ld	s4,0(sp)
    800044d2:	6145                	addi	sp,sp,48
    800044d4:	8082                	ret
  return -1;
    800044d6:	557d                	li	a0,-1
    800044d8:	bfcd                	j	800044ca <pipealloc+0xb8>

00000000800044da <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    800044da:	1101                	addi	sp,sp,-32
    800044dc:	ec06                	sd	ra,24(sp)
    800044de:	e822                	sd	s0,16(sp)
    800044e0:	e426                	sd	s1,8(sp)
    800044e2:	e04a                	sd	s2,0(sp)
    800044e4:	1000                	addi	s0,sp,32
    800044e6:	84aa                	mv	s1,a0
    800044e8:	892e                	mv	s2,a1
  acquire(&pi->lock);
    800044ea:	ee4fc0ef          	jal	80000bce <acquire>
  if(writable){
    800044ee:	02090763          	beqz	s2,8000451c <pipeclose+0x42>
    pi->writeopen = 0;
    800044f2:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    800044f6:	21848513          	addi	a0,s1,536
    800044fa:	aadfd0ef          	jal	80001fa6 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    800044fe:	2204b783          	ld	a5,544(s1)
    80004502:	e785                	bnez	a5,8000452a <pipeclose+0x50>
    release(&pi->lock);
    80004504:	8526                	mv	a0,s1
    80004506:	f60fc0ef          	jal	80000c66 <release>
    kfree((char*)pi);
    8000450a:	8526                	mv	a0,s1
    8000450c:	d10fc0ef          	jal	80000a1c <kfree>
  } else
    release(&pi->lock);
}
    80004510:	60e2                	ld	ra,24(sp)
    80004512:	6442                	ld	s0,16(sp)
    80004514:	64a2                	ld	s1,8(sp)
    80004516:	6902                	ld	s2,0(sp)
    80004518:	6105                	addi	sp,sp,32
    8000451a:	8082                	ret
    pi->readopen = 0;
    8000451c:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004520:	21c48513          	addi	a0,s1,540
    80004524:	a83fd0ef          	jal	80001fa6 <wakeup>
    80004528:	bfd9                	j	800044fe <pipeclose+0x24>
    release(&pi->lock);
    8000452a:	8526                	mv	a0,s1
    8000452c:	f3afc0ef          	jal	80000c66 <release>
}
    80004530:	b7c5                	j	80004510 <pipeclose+0x36>

0000000080004532 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004532:	711d                	addi	sp,sp,-96
    80004534:	ec86                	sd	ra,88(sp)
    80004536:	e8a2                	sd	s0,80(sp)
    80004538:	e4a6                	sd	s1,72(sp)
    8000453a:	e0ca                	sd	s2,64(sp)
    8000453c:	fc4e                	sd	s3,56(sp)
    8000453e:	f852                	sd	s4,48(sp)
    80004540:	f456                	sd	s5,40(sp)
    80004542:	1080                	addi	s0,sp,96
    80004544:	84aa                	mv	s1,a0
    80004546:	8aae                	mv	s5,a1
    80004548:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    8000454a:	b88fd0ef          	jal	800018d2 <myproc>
    8000454e:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004550:	8526                	mv	a0,s1
    80004552:	e7cfc0ef          	jal	80000bce <acquire>
  while(i < n){
    80004556:	0b405a63          	blez	s4,8000460a <pipewrite+0xd8>
    8000455a:	f05a                	sd	s6,32(sp)
    8000455c:	ec5e                	sd	s7,24(sp)
    8000455e:	e862                	sd	s8,16(sp)
  int i = 0;
    80004560:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004562:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004564:	21848c13          	addi	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80004568:	21c48b93          	addi	s7,s1,540
    8000456c:	a81d                	j	800045a2 <pipewrite+0x70>
      release(&pi->lock);
    8000456e:	8526                	mv	a0,s1
    80004570:	ef6fc0ef          	jal	80000c66 <release>
      return -1;
    80004574:	597d                	li	s2,-1
    80004576:	7b02                	ld	s6,32(sp)
    80004578:	6be2                	ld	s7,24(sp)
    8000457a:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    8000457c:	854a                	mv	a0,s2
    8000457e:	60e6                	ld	ra,88(sp)
    80004580:	6446                	ld	s0,80(sp)
    80004582:	64a6                	ld	s1,72(sp)
    80004584:	6906                	ld	s2,64(sp)
    80004586:	79e2                	ld	s3,56(sp)
    80004588:	7a42                	ld	s4,48(sp)
    8000458a:	7aa2                	ld	s5,40(sp)
    8000458c:	6125                	addi	sp,sp,96
    8000458e:	8082                	ret
      wakeup(&pi->nread);
    80004590:	8562                	mv	a0,s8
    80004592:	a15fd0ef          	jal	80001fa6 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80004596:	85a6                	mv	a1,s1
    80004598:	855e                	mv	a0,s7
    8000459a:	9c1fd0ef          	jal	80001f5a <sleep>
  while(i < n){
    8000459e:	05495b63          	bge	s2,s4,800045f4 <pipewrite+0xc2>
    if(pi->readopen == 0 || killed(pr)){
    800045a2:	2204a783          	lw	a5,544(s1)
    800045a6:	d7e1                	beqz	a5,8000456e <pipewrite+0x3c>
    800045a8:	854e                	mv	a0,s3
    800045aa:	c0dfd0ef          	jal	800021b6 <killed>
    800045ae:	f161                	bnez	a0,8000456e <pipewrite+0x3c>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    800045b0:	2184a783          	lw	a5,536(s1)
    800045b4:	21c4a703          	lw	a4,540(s1)
    800045b8:	2007879b          	addiw	a5,a5,512
    800045bc:	fcf70ae3          	beq	a4,a5,80004590 <pipewrite+0x5e>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    800045c0:	4685                	li	a3,1
    800045c2:	01590633          	add	a2,s2,s5
    800045c6:	faf40593          	addi	a1,s0,-81
    800045ca:	0509b503          	ld	a0,80(s3)
    800045ce:	8fcfd0ef          	jal	800016ca <copyin>
    800045d2:	03650e63          	beq	a0,s6,8000460e <pipewrite+0xdc>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    800045d6:	21c4a783          	lw	a5,540(s1)
    800045da:	0017871b          	addiw	a4,a5,1
    800045de:	20e4ae23          	sw	a4,540(s1)
    800045e2:	1ff7f793          	andi	a5,a5,511
    800045e6:	97a6                	add	a5,a5,s1
    800045e8:	faf44703          	lbu	a4,-81(s0)
    800045ec:	00e78c23          	sb	a4,24(a5)
      i++;
    800045f0:	2905                	addiw	s2,s2,1
    800045f2:	b775                	j	8000459e <pipewrite+0x6c>
    800045f4:	7b02                	ld	s6,32(sp)
    800045f6:	6be2                	ld	s7,24(sp)
    800045f8:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    800045fa:	21848513          	addi	a0,s1,536
    800045fe:	9a9fd0ef          	jal	80001fa6 <wakeup>
  release(&pi->lock);
    80004602:	8526                	mv	a0,s1
    80004604:	e62fc0ef          	jal	80000c66 <release>
  return i;
    80004608:	bf95                	j	8000457c <pipewrite+0x4a>
  int i = 0;
    8000460a:	4901                	li	s2,0
    8000460c:	b7fd                	j	800045fa <pipewrite+0xc8>
    8000460e:	7b02                	ld	s6,32(sp)
    80004610:	6be2                	ld	s7,24(sp)
    80004612:	6c42                	ld	s8,16(sp)
    80004614:	b7dd                	j	800045fa <pipewrite+0xc8>

0000000080004616 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004616:	715d                	addi	sp,sp,-80
    80004618:	e486                	sd	ra,72(sp)
    8000461a:	e0a2                	sd	s0,64(sp)
    8000461c:	fc26                	sd	s1,56(sp)
    8000461e:	f84a                	sd	s2,48(sp)
    80004620:	f44e                	sd	s3,40(sp)
    80004622:	f052                	sd	s4,32(sp)
    80004624:	ec56                	sd	s5,24(sp)
    80004626:	0880                	addi	s0,sp,80
    80004628:	84aa                	mv	s1,a0
    8000462a:	892e                	mv	s2,a1
    8000462c:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    8000462e:	aa4fd0ef          	jal	800018d2 <myproc>
    80004632:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    80004634:	8526                	mv	a0,s1
    80004636:	d98fc0ef          	jal	80000bce <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    8000463a:	2184a703          	lw	a4,536(s1)
    8000463e:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004642:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004646:	02f71563          	bne	a4,a5,80004670 <piperead+0x5a>
    8000464a:	2244a783          	lw	a5,548(s1)
    8000464e:	cb85                	beqz	a5,8000467e <piperead+0x68>
    if(killed(pr)){
    80004650:	8552                	mv	a0,s4
    80004652:	b65fd0ef          	jal	800021b6 <killed>
    80004656:	ed19                	bnez	a0,80004674 <piperead+0x5e>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004658:	85a6                	mv	a1,s1
    8000465a:	854e                	mv	a0,s3
    8000465c:	8fffd0ef          	jal	80001f5a <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004660:	2184a703          	lw	a4,536(s1)
    80004664:	21c4a783          	lw	a5,540(s1)
    80004668:	fef701e3          	beq	a4,a5,8000464a <piperead+0x34>
    8000466c:	e85a                	sd	s6,16(sp)
    8000466e:	a809                	j	80004680 <piperead+0x6a>
    80004670:	e85a                	sd	s6,16(sp)
    80004672:	a039                	j	80004680 <piperead+0x6a>
      release(&pi->lock);
    80004674:	8526                	mv	a0,s1
    80004676:	df0fc0ef          	jal	80000c66 <release>
      return -1;
    8000467a:	59fd                	li	s3,-1
    8000467c:	a8b1                	j	800046d8 <piperead+0xc2>
    8000467e:	e85a                	sd	s6,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004680:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004682:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004684:	05505263          	blez	s5,800046c8 <piperead+0xb2>
    if(pi->nread == pi->nwrite)
    80004688:	2184a783          	lw	a5,536(s1)
    8000468c:	21c4a703          	lw	a4,540(s1)
    80004690:	02f70c63          	beq	a4,a5,800046c8 <piperead+0xb2>
    ch = pi->data[pi->nread++ % PIPESIZE];
    80004694:	0017871b          	addiw	a4,a5,1
    80004698:	20e4ac23          	sw	a4,536(s1)
    8000469c:	1ff7f793          	andi	a5,a5,511
    800046a0:	97a6                	add	a5,a5,s1
    800046a2:	0187c783          	lbu	a5,24(a5)
    800046a6:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    800046aa:	4685                	li	a3,1
    800046ac:	fbf40613          	addi	a2,s0,-65
    800046b0:	85ca                	mv	a1,s2
    800046b2:	050a3503          	ld	a0,80(s4)
    800046b6:	f31fc0ef          	jal	800015e6 <copyout>
    800046ba:	01650763          	beq	a0,s6,800046c8 <piperead+0xb2>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    800046be:	2985                	addiw	s3,s3,1
    800046c0:	0905                	addi	s2,s2,1
    800046c2:	fd3a93e3          	bne	s5,s3,80004688 <piperead+0x72>
    800046c6:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    800046c8:	21c48513          	addi	a0,s1,540
    800046cc:	8dbfd0ef          	jal	80001fa6 <wakeup>
  release(&pi->lock);
    800046d0:	8526                	mv	a0,s1
    800046d2:	d94fc0ef          	jal	80000c66 <release>
    800046d6:	6b42                	ld	s6,16(sp)
  return i;
}
    800046d8:	854e                	mv	a0,s3
    800046da:	60a6                	ld	ra,72(sp)
    800046dc:	6406                	ld	s0,64(sp)
    800046de:	74e2                	ld	s1,56(sp)
    800046e0:	7942                	ld	s2,48(sp)
    800046e2:	79a2                	ld	s3,40(sp)
    800046e4:	7a02                	ld	s4,32(sp)
    800046e6:	6ae2                	ld	s5,24(sp)
    800046e8:	6161                	addi	sp,sp,80
    800046ea:	8082                	ret

00000000800046ec <flags2perm>:

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    800046ec:	1141                	addi	sp,sp,-16
    800046ee:	e422                	sd	s0,8(sp)
    800046f0:	0800                	addi	s0,sp,16
    800046f2:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    800046f4:	8905                	andi	a0,a0,1
    800046f6:	050e                	slli	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    800046f8:	8b89                	andi	a5,a5,2
    800046fa:	c399                	beqz	a5,80004700 <flags2perm+0x14>
      perm |= PTE_W;
    800046fc:	00456513          	ori	a0,a0,4
    return perm;
}
    80004700:	6422                	ld	s0,8(sp)
    80004702:	0141                	addi	sp,sp,16
    80004704:	8082                	ret

0000000080004706 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004706:	df010113          	addi	sp,sp,-528
    8000470a:	20113423          	sd	ra,520(sp)
    8000470e:	20813023          	sd	s0,512(sp)
    80004712:	ffa6                	sd	s1,504(sp)
    80004714:	fbca                	sd	s2,496(sp)
    80004716:	0c00                	addi	s0,sp,528
    80004718:	892a                	mv	s2,a0
    8000471a:	dea43c23          	sd	a0,-520(s0)
    8000471e:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004722:	9b0fd0ef          	jal	800018d2 <myproc>
    80004726:	84aa                	mv	s1,a0

  begin_op();
    80004728:	dd4ff0ef          	jal	80003cfc <begin_op>

  // Open the executable file.
  if((ip = namei(path)) == 0){
    8000472c:	854a                	mv	a0,s2
    8000472e:	bfaff0ef          	jal	80003b28 <namei>
    80004732:	c931                	beqz	a0,80004786 <kexec+0x80>
    80004734:	f3d2                	sd	s4,480(sp)
    80004736:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004738:	bdbfe0ef          	jal	80003312 <ilock>

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    8000473c:	04000713          	li	a4,64
    80004740:	4681                	li	a3,0
    80004742:	e5040613          	addi	a2,s0,-432
    80004746:	4581                	li	a1,0
    80004748:	8552                	mv	a0,s4
    8000474a:	f59fe0ef          	jal	800036a2 <readi>
    8000474e:	04000793          	li	a5,64
    80004752:	00f51a63          	bne	a0,a5,80004766 <kexec+0x60>
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    80004756:	e5042703          	lw	a4,-432(s0)
    8000475a:	464c47b7          	lui	a5,0x464c4
    8000475e:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004762:	02f70663          	beq	a4,a5,8000478e <kexec+0x88>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80004766:	8552                	mv	a0,s4
    80004768:	db5fe0ef          	jal	8000351c <iunlockput>
    end_op();
    8000476c:	dfaff0ef          	jal	80003d66 <end_op>
  }
  return -1;
    80004770:	557d                	li	a0,-1
    80004772:	7a1e                	ld	s4,480(sp)
}
    80004774:	20813083          	ld	ra,520(sp)
    80004778:	20013403          	ld	s0,512(sp)
    8000477c:	74fe                	ld	s1,504(sp)
    8000477e:	795e                	ld	s2,496(sp)
    80004780:	21010113          	addi	sp,sp,528
    80004784:	8082                	ret
    end_op();
    80004786:	de0ff0ef          	jal	80003d66 <end_op>
    return -1;
    8000478a:	557d                	li	a0,-1
    8000478c:	b7e5                	j	80004774 <kexec+0x6e>
    8000478e:	ebda                	sd	s6,464(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    80004790:	8526                	mv	a0,s1
    80004792:	a46fd0ef          	jal	800019d8 <proc_pagetable>
    80004796:	8b2a                	mv	s6,a0
    80004798:	2c050b63          	beqz	a0,80004a6e <kexec+0x368>
    8000479c:	f7ce                	sd	s3,488(sp)
    8000479e:	efd6                	sd	s5,472(sp)
    800047a0:	e7de                	sd	s7,456(sp)
    800047a2:	e3e2                	sd	s8,448(sp)
    800047a4:	ff66                	sd	s9,440(sp)
    800047a6:	fb6a                	sd	s10,432(sp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800047a8:	e7042d03          	lw	s10,-400(s0)
    800047ac:	e8845783          	lhu	a5,-376(s0)
    800047b0:	12078963          	beqz	a5,800048e2 <kexec+0x1dc>
    800047b4:	f76e                	sd	s11,424(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800047b6:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800047b8:	4d81                	li	s11,0
    if(ph.vaddr % PGSIZE != 0)
    800047ba:	6c85                	lui	s9,0x1
    800047bc:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    800047c0:	def43823          	sd	a5,-528(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    800047c4:	6a85                	lui	s5,0x1
    800047c6:	a085                	j	80004826 <kexec+0x120>
      panic("loadseg: address should exist");
    800047c8:	00003517          	auipc	a0,0x3
    800047cc:	e1050513          	addi	a0,a0,-496 # 800075d8 <etext+0x5d8>
    800047d0:	810fc0ef          	jal	800007e0 <panic>
    if(sz - i < PGSIZE)
    800047d4:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    800047d6:	8726                	mv	a4,s1
    800047d8:	012c06bb          	addw	a3,s8,s2
    800047dc:	4581                	li	a1,0
    800047de:	8552                	mv	a0,s4
    800047e0:	ec3fe0ef          	jal	800036a2 <readi>
    800047e4:	2501                	sext.w	a0,a0
    800047e6:	24a49a63          	bne	s1,a0,80004a3a <kexec+0x334>
  for(i = 0; i < sz; i += PGSIZE){
    800047ea:	012a893b          	addw	s2,s5,s2
    800047ee:	03397363          	bgeu	s2,s3,80004814 <kexec+0x10e>
    pa = walkaddr(pagetable, va + i);
    800047f2:	02091593          	slli	a1,s2,0x20
    800047f6:	9181                	srli	a1,a1,0x20
    800047f8:	95de                	add	a1,a1,s7
    800047fa:	855a                	mv	a0,s6
    800047fc:	fb8fc0ef          	jal	80000fb4 <walkaddr>
    80004800:	862a                	mv	a2,a0
    if(pa == 0)
    80004802:	d179                	beqz	a0,800047c8 <kexec+0xc2>
    if(sz - i < PGSIZE)
    80004804:	412984bb          	subw	s1,s3,s2
    80004808:	0004879b          	sext.w	a5,s1
    8000480c:	fcfcf4e3          	bgeu	s9,a5,800047d4 <kexec+0xce>
    80004810:	84d6                	mv	s1,s5
    80004812:	b7c9                	j	800047d4 <kexec+0xce>
    sz = sz1;
    80004814:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004818:	2d85                	addiw	s11,s11,1
    8000481a:	038d0d1b          	addiw	s10,s10,56 # 1038 <_entry-0x7fffefc8>
    8000481e:	e8845783          	lhu	a5,-376(s0)
    80004822:	08fdd063          	bge	s11,a5,800048a2 <kexec+0x19c>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004826:	2d01                	sext.w	s10,s10
    80004828:	03800713          	li	a4,56
    8000482c:	86ea                	mv	a3,s10
    8000482e:	e1840613          	addi	a2,s0,-488
    80004832:	4581                	li	a1,0
    80004834:	8552                	mv	a0,s4
    80004836:	e6dfe0ef          	jal	800036a2 <readi>
    8000483a:	03800793          	li	a5,56
    8000483e:	1cf51663          	bne	a0,a5,80004a0a <kexec+0x304>
    if(ph.type != ELF_PROG_LOAD)
    80004842:	e1842783          	lw	a5,-488(s0)
    80004846:	4705                	li	a4,1
    80004848:	fce798e3          	bne	a5,a4,80004818 <kexec+0x112>
    if(ph.memsz < ph.filesz)
    8000484c:	e4043483          	ld	s1,-448(s0)
    80004850:	e3843783          	ld	a5,-456(s0)
    80004854:	1af4ef63          	bltu	s1,a5,80004a12 <kexec+0x30c>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80004858:	e2843783          	ld	a5,-472(s0)
    8000485c:	94be                	add	s1,s1,a5
    8000485e:	1af4ee63          	bltu	s1,a5,80004a1a <kexec+0x314>
    if(ph.vaddr % PGSIZE != 0)
    80004862:	df043703          	ld	a4,-528(s0)
    80004866:	8ff9                	and	a5,a5,a4
    80004868:	1a079d63          	bnez	a5,80004a22 <kexec+0x31c>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    8000486c:	e1c42503          	lw	a0,-484(s0)
    80004870:	e7dff0ef          	jal	800046ec <flags2perm>
    80004874:	86aa                	mv	a3,a0
    80004876:	8626                	mv	a2,s1
    80004878:	85ca                	mv	a1,s2
    8000487a:	855a                	mv	a0,s6
    8000487c:	a11fc0ef          	jal	8000128c <uvmalloc>
    80004880:	e0a43423          	sd	a0,-504(s0)
    80004884:	1a050363          	beqz	a0,80004a2a <kexec+0x324>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004888:	e2843b83          	ld	s7,-472(s0)
    8000488c:	e2042c03          	lw	s8,-480(s0)
    80004890:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80004894:	00098463          	beqz	s3,8000489c <kexec+0x196>
    80004898:	4901                	li	s2,0
    8000489a:	bfa1                	j	800047f2 <kexec+0xec>
    sz = sz1;
    8000489c:	e0843903          	ld	s2,-504(s0)
    800048a0:	bfa5                	j	80004818 <kexec+0x112>
    800048a2:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    800048a4:	8552                	mv	a0,s4
    800048a6:	c77fe0ef          	jal	8000351c <iunlockput>
  end_op();
    800048aa:	cbcff0ef          	jal	80003d66 <end_op>
  p = myproc();
    800048ae:	824fd0ef          	jal	800018d2 <myproc>
    800048b2:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    800048b4:	04853c83          	ld	s9,72(a0)
  sz = PGROUNDUP(sz);
    800048b8:	6985                	lui	s3,0x1
    800048ba:	19fd                	addi	s3,s3,-1 # fff <_entry-0x7ffff001>
    800048bc:	99ca                	add	s3,s3,s2
    800048be:	77fd                	lui	a5,0xfffff
    800048c0:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    800048c4:	4691                	li	a3,4
    800048c6:	6609                	lui	a2,0x2
    800048c8:	964e                	add	a2,a2,s3
    800048ca:	85ce                	mv	a1,s3
    800048cc:	855a                	mv	a0,s6
    800048ce:	9bffc0ef          	jal	8000128c <uvmalloc>
    800048d2:	892a                	mv	s2,a0
    800048d4:	e0a43423          	sd	a0,-504(s0)
    800048d8:	e519                	bnez	a0,800048e6 <kexec+0x1e0>
  if(pagetable)
    800048da:	e1343423          	sd	s3,-504(s0)
    800048de:	4a01                	li	s4,0
    800048e0:	aab1                	j	80004a3c <kexec+0x336>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800048e2:	4901                	li	s2,0
    800048e4:	b7c1                	j	800048a4 <kexec+0x19e>
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
    800048e6:	75f9                	lui	a1,0xffffe
    800048e8:	95aa                	add	a1,a1,a0
    800048ea:	855a                	mv	a0,s6
    800048ec:	b77fc0ef          	jal	80001462 <uvmclear>
  stackbase = sp - USERSTACK*PGSIZE;
    800048f0:	7bfd                	lui	s7,0xfffff
    800048f2:	9bca                	add	s7,s7,s2
  for(argc = 0; argv[argc]; argc++) {
    800048f4:	e0043783          	ld	a5,-512(s0)
    800048f8:	6388                	ld	a0,0(a5)
    800048fa:	cd39                	beqz	a0,80004958 <kexec+0x252>
    800048fc:	e9040993          	addi	s3,s0,-368
    80004900:	f9040c13          	addi	s8,s0,-112
    80004904:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    80004906:	d0cfc0ef          	jal	80000e12 <strlen>
    8000490a:	0015079b          	addiw	a5,a0,1
    8000490e:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004912:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    80004916:	11796e63          	bltu	s2,s7,80004a32 <kexec+0x32c>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    8000491a:	e0043d03          	ld	s10,-512(s0)
    8000491e:	000d3a03          	ld	s4,0(s10)
    80004922:	8552                	mv	a0,s4
    80004924:	ceefc0ef          	jal	80000e12 <strlen>
    80004928:	0015069b          	addiw	a3,a0,1
    8000492c:	8652                	mv	a2,s4
    8000492e:	85ca                	mv	a1,s2
    80004930:	855a                	mv	a0,s6
    80004932:	cb5fc0ef          	jal	800015e6 <copyout>
    80004936:	10054063          	bltz	a0,80004a36 <kexec+0x330>
    ustack[argc] = sp;
    8000493a:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    8000493e:	0485                	addi	s1,s1,1
    80004940:	008d0793          	addi	a5,s10,8
    80004944:	e0f43023          	sd	a5,-512(s0)
    80004948:	008d3503          	ld	a0,8(s10)
    8000494c:	c909                	beqz	a0,8000495e <kexec+0x258>
    if(argc >= MAXARG)
    8000494e:	09a1                	addi	s3,s3,8
    80004950:	fb899be3          	bne	s3,s8,80004906 <kexec+0x200>
  ip = 0;
    80004954:	4a01                	li	s4,0
    80004956:	a0dd                	j	80004a3c <kexec+0x336>
  sp = sz;
    80004958:	e0843903          	ld	s2,-504(s0)
  for(argc = 0; argv[argc]; argc++) {
    8000495c:	4481                	li	s1,0
  ustack[argc] = 0;
    8000495e:	00349793          	slli	a5,s1,0x3
    80004962:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffdabf0>
    80004966:	97a2                	add	a5,a5,s0
    80004968:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    8000496c:	00148693          	addi	a3,s1,1
    80004970:	068e                	slli	a3,a3,0x3
    80004972:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80004976:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    8000497a:	e0843983          	ld	s3,-504(s0)
  if(sp < stackbase)
    8000497e:	f5796ee3          	bltu	s2,s7,800048da <kexec+0x1d4>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80004982:	e9040613          	addi	a2,s0,-368
    80004986:	85ca                	mv	a1,s2
    80004988:	855a                	mv	a0,s6
    8000498a:	c5dfc0ef          	jal	800015e6 <copyout>
    8000498e:	0e054263          	bltz	a0,80004a72 <kexec+0x36c>
  p->trapframe->a1 = sp;
    80004992:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    80004996:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    8000499a:	df843783          	ld	a5,-520(s0)
    8000499e:	0007c703          	lbu	a4,0(a5)
    800049a2:	cf11                	beqz	a4,800049be <kexec+0x2b8>
    800049a4:	0785                	addi	a5,a5,1
    if(*s == '/')
    800049a6:	02f00693          	li	a3,47
    800049aa:	a039                	j	800049b8 <kexec+0x2b2>
      last = s+1;
    800049ac:	def43c23          	sd	a5,-520(s0)
  for(last=s=path; *s; s++)
    800049b0:	0785                	addi	a5,a5,1
    800049b2:	fff7c703          	lbu	a4,-1(a5)
    800049b6:	c701                	beqz	a4,800049be <kexec+0x2b8>
    if(*s == '/')
    800049b8:	fed71ce3          	bne	a4,a3,800049b0 <kexec+0x2aa>
    800049bc:	bfc5                	j	800049ac <kexec+0x2a6>
  safestrcpy(p->name, last, sizeof(p->name));
    800049be:	4641                	li	a2,16
    800049c0:	df843583          	ld	a1,-520(s0)
    800049c4:	158a8513          	addi	a0,s5,344
    800049c8:	c18fc0ef          	jal	80000de0 <safestrcpy>
  oldpagetable = p->pagetable;
    800049cc:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    800049d0:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    800049d4:	e0843783          	ld	a5,-504(s0)
    800049d8:	04fab423          	sd	a5,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    800049dc:	058ab783          	ld	a5,88(s5)
    800049e0:	e6843703          	ld	a4,-408(s0)
    800049e4:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    800049e6:	058ab783          	ld	a5,88(s5)
    800049ea:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    800049ee:	85e6                	mv	a1,s9
    800049f0:	86cfd0ef          	jal	80001a5c <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    800049f4:	0004851b          	sext.w	a0,s1
    800049f8:	79be                	ld	s3,488(sp)
    800049fa:	7a1e                	ld	s4,480(sp)
    800049fc:	6afe                	ld	s5,472(sp)
    800049fe:	6b5e                	ld	s6,464(sp)
    80004a00:	6bbe                	ld	s7,456(sp)
    80004a02:	6c1e                	ld	s8,448(sp)
    80004a04:	7cfa                	ld	s9,440(sp)
    80004a06:	7d5a                	ld	s10,432(sp)
    80004a08:	b3b5                	j	80004774 <kexec+0x6e>
    80004a0a:	e1243423          	sd	s2,-504(s0)
    80004a0e:	7dba                	ld	s11,424(sp)
    80004a10:	a035                	j	80004a3c <kexec+0x336>
    80004a12:	e1243423          	sd	s2,-504(s0)
    80004a16:	7dba                	ld	s11,424(sp)
    80004a18:	a015                	j	80004a3c <kexec+0x336>
    80004a1a:	e1243423          	sd	s2,-504(s0)
    80004a1e:	7dba                	ld	s11,424(sp)
    80004a20:	a831                	j	80004a3c <kexec+0x336>
    80004a22:	e1243423          	sd	s2,-504(s0)
    80004a26:	7dba                	ld	s11,424(sp)
    80004a28:	a811                	j	80004a3c <kexec+0x336>
    80004a2a:	e1243423          	sd	s2,-504(s0)
    80004a2e:	7dba                	ld	s11,424(sp)
    80004a30:	a031                	j	80004a3c <kexec+0x336>
  ip = 0;
    80004a32:	4a01                	li	s4,0
    80004a34:	a021                	j	80004a3c <kexec+0x336>
    80004a36:	4a01                	li	s4,0
  if(pagetable)
    80004a38:	a011                	j	80004a3c <kexec+0x336>
    80004a3a:	7dba                	ld	s11,424(sp)
    proc_freepagetable(pagetable, sz);
    80004a3c:	e0843583          	ld	a1,-504(s0)
    80004a40:	855a                	mv	a0,s6
    80004a42:	81afd0ef          	jal	80001a5c <proc_freepagetable>
  return -1;
    80004a46:	557d                	li	a0,-1
  if(ip){
    80004a48:	000a1b63          	bnez	s4,80004a5e <kexec+0x358>
    80004a4c:	79be                	ld	s3,488(sp)
    80004a4e:	7a1e                	ld	s4,480(sp)
    80004a50:	6afe                	ld	s5,472(sp)
    80004a52:	6b5e                	ld	s6,464(sp)
    80004a54:	6bbe                	ld	s7,456(sp)
    80004a56:	6c1e                	ld	s8,448(sp)
    80004a58:	7cfa                	ld	s9,440(sp)
    80004a5a:	7d5a                	ld	s10,432(sp)
    80004a5c:	bb21                	j	80004774 <kexec+0x6e>
    80004a5e:	79be                	ld	s3,488(sp)
    80004a60:	6afe                	ld	s5,472(sp)
    80004a62:	6b5e                	ld	s6,464(sp)
    80004a64:	6bbe                	ld	s7,456(sp)
    80004a66:	6c1e                	ld	s8,448(sp)
    80004a68:	7cfa                	ld	s9,440(sp)
    80004a6a:	7d5a                	ld	s10,432(sp)
    80004a6c:	b9ed                	j	80004766 <kexec+0x60>
    80004a6e:	6b5e                	ld	s6,464(sp)
    80004a70:	b9dd                	j	80004766 <kexec+0x60>
  sz = sz1;
    80004a72:	e0843983          	ld	s3,-504(s0)
    80004a76:	b595                	j	800048da <kexec+0x1d4>

0000000080004a78 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004a78:	7179                	addi	sp,sp,-48
    80004a7a:	f406                	sd	ra,40(sp)
    80004a7c:	f022                	sd	s0,32(sp)
    80004a7e:	ec26                	sd	s1,24(sp)
    80004a80:	e84a                	sd	s2,16(sp)
    80004a82:	1800                	addi	s0,sp,48
    80004a84:	892e                	mv	s2,a1
    80004a86:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004a88:	fdc40593          	addi	a1,s0,-36
    80004a8c:	e5bfd0ef          	jal	800028e6 <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80004a90:	fdc42703          	lw	a4,-36(s0)
    80004a94:	47bd                	li	a5,15
    80004a96:	02e7e963          	bltu	a5,a4,80004ac8 <argfd+0x50>
    80004a9a:	e39fc0ef          	jal	800018d2 <myproc>
    80004a9e:	fdc42703          	lw	a4,-36(s0)
    80004aa2:	01a70793          	addi	a5,a4,26
    80004aa6:	078e                	slli	a5,a5,0x3
    80004aa8:	953e                	add	a0,a0,a5
    80004aaa:	611c                	ld	a5,0(a0)
    80004aac:	c385                	beqz	a5,80004acc <argfd+0x54>
    return -1;
  if(pfd)
    80004aae:	00090463          	beqz	s2,80004ab6 <argfd+0x3e>
    *pfd = fd;
    80004ab2:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80004ab6:	4501                	li	a0,0
  if(pf)
    80004ab8:	c091                	beqz	s1,80004abc <argfd+0x44>
    *pf = f;
    80004aba:	e09c                	sd	a5,0(s1)
}
    80004abc:	70a2                	ld	ra,40(sp)
    80004abe:	7402                	ld	s0,32(sp)
    80004ac0:	64e2                	ld	s1,24(sp)
    80004ac2:	6942                	ld	s2,16(sp)
    80004ac4:	6145                	addi	sp,sp,48
    80004ac6:	8082                	ret
    return -1;
    80004ac8:	557d                	li	a0,-1
    80004aca:	bfcd                	j	80004abc <argfd+0x44>
    80004acc:	557d                	li	a0,-1
    80004ace:	b7fd                	j	80004abc <argfd+0x44>

0000000080004ad0 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004ad0:	1101                	addi	sp,sp,-32
    80004ad2:	ec06                	sd	ra,24(sp)
    80004ad4:	e822                	sd	s0,16(sp)
    80004ad6:	e426                	sd	s1,8(sp)
    80004ad8:	1000                	addi	s0,sp,32
    80004ada:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004adc:	df7fc0ef          	jal	800018d2 <myproc>
    80004ae0:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80004ae2:	0d050793          	addi	a5,a0,208
    80004ae6:	4501                	li	a0,0
    80004ae8:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80004aea:	6398                	ld	a4,0(a5)
    80004aec:	cb19                	beqz	a4,80004b02 <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80004aee:	2505                	addiw	a0,a0,1
    80004af0:	07a1                	addi	a5,a5,8
    80004af2:	fed51ce3          	bne	a0,a3,80004aea <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004af6:	557d                	li	a0,-1
}
    80004af8:	60e2                	ld	ra,24(sp)
    80004afa:	6442                	ld	s0,16(sp)
    80004afc:	64a2                	ld	s1,8(sp)
    80004afe:	6105                	addi	sp,sp,32
    80004b00:	8082                	ret
      p->ofile[fd] = f;
    80004b02:	01a50793          	addi	a5,a0,26
    80004b06:	078e                	slli	a5,a5,0x3
    80004b08:	963e                	add	a2,a2,a5
    80004b0a:	e204                	sd	s1,0(a2)
      return fd;
    80004b0c:	b7f5                	j	80004af8 <fdalloc+0x28>

0000000080004b0e <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80004b0e:	715d                	addi	sp,sp,-80
    80004b10:	e486                	sd	ra,72(sp)
    80004b12:	e0a2                	sd	s0,64(sp)
    80004b14:	fc26                	sd	s1,56(sp)
    80004b16:	f84a                	sd	s2,48(sp)
    80004b18:	f44e                	sd	s3,40(sp)
    80004b1a:	ec56                	sd	s5,24(sp)
    80004b1c:	e85a                	sd	s6,16(sp)
    80004b1e:	0880                	addi	s0,sp,80
    80004b20:	8b2e                	mv	s6,a1
    80004b22:	89b2                	mv	s3,a2
    80004b24:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80004b26:	fb040593          	addi	a1,s0,-80
    80004b2a:	818ff0ef          	jal	80003b42 <nameiparent>
    80004b2e:	84aa                	mv	s1,a0
    80004b30:	10050a63          	beqz	a0,80004c44 <create+0x136>
    return 0;

  ilock(dp);
    80004b34:	fdefe0ef          	jal	80003312 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80004b38:	4601                	li	a2,0
    80004b3a:	fb040593          	addi	a1,s0,-80
    80004b3e:	8526                	mv	a0,s1
    80004b40:	d83fe0ef          	jal	800038c2 <dirlookup>
    80004b44:	8aaa                	mv	s5,a0
    80004b46:	c129                	beqz	a0,80004b88 <create+0x7a>
    iunlockput(dp);
    80004b48:	8526                	mv	a0,s1
    80004b4a:	9d3fe0ef          	jal	8000351c <iunlockput>
    ilock(ip);
    80004b4e:	8556                	mv	a0,s5
    80004b50:	fc2fe0ef          	jal	80003312 <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004b54:	4789                	li	a5,2
    80004b56:	02fb1463          	bne	s6,a5,80004b7e <create+0x70>
    80004b5a:	044ad783          	lhu	a5,68(s5)
    80004b5e:	37f9                	addiw	a5,a5,-2
    80004b60:	17c2                	slli	a5,a5,0x30
    80004b62:	93c1                	srli	a5,a5,0x30
    80004b64:	4705                	li	a4,1
    80004b66:	00f76c63          	bltu	a4,a5,80004b7e <create+0x70>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004b6a:	8556                	mv	a0,s5
    80004b6c:	60a6                	ld	ra,72(sp)
    80004b6e:	6406                	ld	s0,64(sp)
    80004b70:	74e2                	ld	s1,56(sp)
    80004b72:	7942                	ld	s2,48(sp)
    80004b74:	79a2                	ld	s3,40(sp)
    80004b76:	6ae2                	ld	s5,24(sp)
    80004b78:	6b42                	ld	s6,16(sp)
    80004b7a:	6161                	addi	sp,sp,80
    80004b7c:	8082                	ret
    iunlockput(ip);
    80004b7e:	8556                	mv	a0,s5
    80004b80:	99dfe0ef          	jal	8000351c <iunlockput>
    return 0;
    80004b84:	4a81                	li	s5,0
    80004b86:	b7d5                	j	80004b6a <create+0x5c>
    80004b88:	f052                	sd	s4,32(sp)
  if((ip = ialloc(dp->dev, type)) == 0){
    80004b8a:	85da                	mv	a1,s6
    80004b8c:	4088                	lw	a0,0(s1)
    80004b8e:	e14fe0ef          	jal	800031a2 <ialloc>
    80004b92:	8a2a                	mv	s4,a0
    80004b94:	cd15                	beqz	a0,80004bd0 <create+0xc2>
  ilock(ip);
    80004b96:	f7cfe0ef          	jal	80003312 <ilock>
  ip->major = major;
    80004b9a:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    80004b9e:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    80004ba2:	4905                	li	s2,1
    80004ba4:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    80004ba8:	8552                	mv	a0,s4
    80004baa:	eb4fe0ef          	jal	8000325e <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80004bae:	032b0763          	beq	s6,s2,80004bdc <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    80004bb2:	004a2603          	lw	a2,4(s4)
    80004bb6:	fb040593          	addi	a1,s0,-80
    80004bba:	8526                	mv	a0,s1
    80004bbc:	ed3fe0ef          	jal	80003a8e <dirlink>
    80004bc0:	06054563          	bltz	a0,80004c2a <create+0x11c>
  iunlockput(dp);
    80004bc4:	8526                	mv	a0,s1
    80004bc6:	957fe0ef          	jal	8000351c <iunlockput>
  return ip;
    80004bca:	8ad2                	mv	s5,s4
    80004bcc:	7a02                	ld	s4,32(sp)
    80004bce:	bf71                	j	80004b6a <create+0x5c>
    iunlockput(dp);
    80004bd0:	8526                	mv	a0,s1
    80004bd2:	94bfe0ef          	jal	8000351c <iunlockput>
    return 0;
    80004bd6:	8ad2                	mv	s5,s4
    80004bd8:	7a02                	ld	s4,32(sp)
    80004bda:	bf41                	j	80004b6a <create+0x5c>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004bdc:	004a2603          	lw	a2,4(s4)
    80004be0:	00003597          	auipc	a1,0x3
    80004be4:	a1858593          	addi	a1,a1,-1512 # 800075f8 <etext+0x5f8>
    80004be8:	8552                	mv	a0,s4
    80004bea:	ea5fe0ef          	jal	80003a8e <dirlink>
    80004bee:	02054e63          	bltz	a0,80004c2a <create+0x11c>
    80004bf2:	40d0                	lw	a2,4(s1)
    80004bf4:	00003597          	auipc	a1,0x3
    80004bf8:	a0c58593          	addi	a1,a1,-1524 # 80007600 <etext+0x600>
    80004bfc:	8552                	mv	a0,s4
    80004bfe:	e91fe0ef          	jal	80003a8e <dirlink>
    80004c02:	02054463          	bltz	a0,80004c2a <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    80004c06:	004a2603          	lw	a2,4(s4)
    80004c0a:	fb040593          	addi	a1,s0,-80
    80004c0e:	8526                	mv	a0,s1
    80004c10:	e7ffe0ef          	jal	80003a8e <dirlink>
    80004c14:	00054b63          	bltz	a0,80004c2a <create+0x11c>
    dp->nlink++;  // for ".."
    80004c18:	04a4d783          	lhu	a5,74(s1)
    80004c1c:	2785                	addiw	a5,a5,1
    80004c1e:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004c22:	8526                	mv	a0,s1
    80004c24:	e3afe0ef          	jal	8000325e <iupdate>
    80004c28:	bf71                	j	80004bc4 <create+0xb6>
  ip->nlink = 0;
    80004c2a:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    80004c2e:	8552                	mv	a0,s4
    80004c30:	e2efe0ef          	jal	8000325e <iupdate>
  iunlockput(ip);
    80004c34:	8552                	mv	a0,s4
    80004c36:	8e7fe0ef          	jal	8000351c <iunlockput>
  iunlockput(dp);
    80004c3a:	8526                	mv	a0,s1
    80004c3c:	8e1fe0ef          	jal	8000351c <iunlockput>
  return 0;
    80004c40:	7a02                	ld	s4,32(sp)
    80004c42:	b725                	j	80004b6a <create+0x5c>
    return 0;
    80004c44:	8aaa                	mv	s5,a0
    80004c46:	b715                	j	80004b6a <create+0x5c>

0000000080004c48 <sys_dup>:
{
    80004c48:	7179                	addi	sp,sp,-48
    80004c4a:	f406                	sd	ra,40(sp)
    80004c4c:	f022                	sd	s0,32(sp)
    80004c4e:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80004c50:	fd840613          	addi	a2,s0,-40
    80004c54:	4581                	li	a1,0
    80004c56:	4501                	li	a0,0
    80004c58:	e21ff0ef          	jal	80004a78 <argfd>
    return -1;
    80004c5c:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80004c5e:	02054363          	bltz	a0,80004c84 <sys_dup+0x3c>
    80004c62:	ec26                	sd	s1,24(sp)
    80004c64:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80004c66:	fd843903          	ld	s2,-40(s0)
    80004c6a:	854a                	mv	a0,s2
    80004c6c:	e65ff0ef          	jal	80004ad0 <fdalloc>
    80004c70:	84aa                	mv	s1,a0
    return -1;
    80004c72:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80004c74:	00054d63          	bltz	a0,80004c8e <sys_dup+0x46>
  filedup(f);
    80004c78:	854a                	mv	a0,s2
    80004c7a:	c48ff0ef          	jal	800040c2 <filedup>
  return fd;
    80004c7e:	87a6                	mv	a5,s1
    80004c80:	64e2                	ld	s1,24(sp)
    80004c82:	6942                	ld	s2,16(sp)
}
    80004c84:	853e                	mv	a0,a5
    80004c86:	70a2                	ld	ra,40(sp)
    80004c88:	7402                	ld	s0,32(sp)
    80004c8a:	6145                	addi	sp,sp,48
    80004c8c:	8082                	ret
    80004c8e:	64e2                	ld	s1,24(sp)
    80004c90:	6942                	ld	s2,16(sp)
    80004c92:	bfcd                	j	80004c84 <sys_dup+0x3c>

0000000080004c94 <sys_read>:
{
    80004c94:	7139                	addi	sp,sp,-64
    80004c96:	fc06                	sd	ra,56(sp)
    80004c98:	f822                	sd	s0,48(sp)
    80004c9a:	0080                	addi	s0,sp,64
  argaddr(1, &p);
    80004c9c:	fc840593          	addi	a1,s0,-56
    80004ca0:	4505                	li	a0,1
    80004ca2:	c61fd0ef          	jal	80002902 <argaddr>
  argint(2, &n);
    80004ca6:	fd440593          	addi	a1,s0,-44
    80004caa:	4509                	li	a0,2
    80004cac:	c3bfd0ef          	jal	800028e6 <argint>
  if(argfd(0, 0, &f) < 0)
    80004cb0:	fd840613          	addi	a2,s0,-40
    80004cb4:	4581                	li	a1,0
    80004cb6:	4501                	li	a0,0
    80004cb8:	dc1ff0ef          	jal	80004a78 <argfd>
    80004cbc:	87aa                	mv	a5,a0
    return -1;
    80004cbe:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004cc0:	0207c063          	bltz	a5,80004ce0 <sys_read+0x4c>
    80004cc4:	f426                	sd	s1,40(sp)
  result = fileread(f, p, n);
    80004cc6:	fd442603          	lw	a2,-44(s0)
    80004cca:	fc843583          	ld	a1,-56(s0)
    80004cce:	fd843503          	ld	a0,-40(s0)
    80004cd2:	d56ff0ef          	jal	80004228 <fileread>
    80004cd6:	84aa                	mv	s1,a0
  if(result > 0)
    80004cd8:	00a04863          	bgtz	a0,80004ce8 <sys_read+0x54>
  return result;
    80004cdc:	8526                	mv	a0,s1
    80004cde:	74a2                	ld	s1,40(sp)
}
    80004ce0:	70e2                	ld	ra,56(sp)
    80004ce2:	7442                	ld	s0,48(sp)
    80004ce4:	6121                	addi	sp,sp,64
    80004ce6:	8082                	ret
    add_read_bytes(result);
    80004ce8:	b33fd0ef          	jal	8000281a <add_read_bytes>
    80004cec:	bfc5                	j	80004cdc <sys_read+0x48>

0000000080004cee <sys_write>:
{
    80004cee:	7179                	addi	sp,sp,-48
    80004cf0:	f406                	sd	ra,40(sp)
    80004cf2:	f022                	sd	s0,32(sp)
    80004cf4:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004cf6:	fd840593          	addi	a1,s0,-40
    80004cfa:	4505                	li	a0,1
    80004cfc:	c07fd0ef          	jal	80002902 <argaddr>
  argint(2, &n);
    80004d00:	fe440593          	addi	a1,s0,-28
    80004d04:	4509                	li	a0,2
    80004d06:	be1fd0ef          	jal	800028e6 <argint>
  if(argfd(0, 0, &f) < 0)
    80004d0a:	fe840613          	addi	a2,s0,-24
    80004d0e:	4581                	li	a1,0
    80004d10:	4501                	li	a0,0
    80004d12:	d67ff0ef          	jal	80004a78 <argfd>
    80004d16:	87aa                	mv	a5,a0
    return -1;
    80004d18:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004d1a:	0007ca63          	bltz	a5,80004d2e <sys_write+0x40>
  return filewrite(f, p, n);
    80004d1e:	fe442603          	lw	a2,-28(s0)
    80004d22:	fd843583          	ld	a1,-40(s0)
    80004d26:	fe843503          	ld	a0,-24(s0)
    80004d2a:	dbcff0ef          	jal	800042e6 <filewrite>
}
    80004d2e:	70a2                	ld	ra,40(sp)
    80004d30:	7402                	ld	s0,32(sp)
    80004d32:	6145                	addi	sp,sp,48
    80004d34:	8082                	ret

0000000080004d36 <sys_close>:
{
    80004d36:	1101                	addi	sp,sp,-32
    80004d38:	ec06                	sd	ra,24(sp)
    80004d3a:	e822                	sd	s0,16(sp)
    80004d3c:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80004d3e:	fe040613          	addi	a2,s0,-32
    80004d42:	fec40593          	addi	a1,s0,-20
    80004d46:	4501                	li	a0,0
    80004d48:	d31ff0ef          	jal	80004a78 <argfd>
    return -1;
    80004d4c:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80004d4e:	02054063          	bltz	a0,80004d6e <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80004d52:	b81fc0ef          	jal	800018d2 <myproc>
    80004d56:	fec42783          	lw	a5,-20(s0)
    80004d5a:	07e9                	addi	a5,a5,26
    80004d5c:	078e                	slli	a5,a5,0x3
    80004d5e:	953e                	add	a0,a0,a5
    80004d60:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004d64:	fe043503          	ld	a0,-32(s0)
    80004d68:	ba0ff0ef          	jal	80004108 <fileclose>
  return 0;
    80004d6c:	4781                	li	a5,0
}
    80004d6e:	853e                	mv	a0,a5
    80004d70:	60e2                	ld	ra,24(sp)
    80004d72:	6442                	ld	s0,16(sp)
    80004d74:	6105                	addi	sp,sp,32
    80004d76:	8082                	ret

0000000080004d78 <sys_fstat>:
{
    80004d78:	1101                	addi	sp,sp,-32
    80004d7a:	ec06                	sd	ra,24(sp)
    80004d7c:	e822                	sd	s0,16(sp)
    80004d7e:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004d80:	fe040593          	addi	a1,s0,-32
    80004d84:	4505                	li	a0,1
    80004d86:	b7dfd0ef          	jal	80002902 <argaddr>
  if(argfd(0, 0, &f) < 0)
    80004d8a:	fe840613          	addi	a2,s0,-24
    80004d8e:	4581                	li	a1,0
    80004d90:	4501                	li	a0,0
    80004d92:	ce7ff0ef          	jal	80004a78 <argfd>
    80004d96:	87aa                	mv	a5,a0
    return -1;
    80004d98:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004d9a:	0007c863          	bltz	a5,80004daa <sys_fstat+0x32>
  return filestat(f, st);
    80004d9e:	fe043583          	ld	a1,-32(s0)
    80004da2:	fe843503          	ld	a0,-24(s0)
    80004da6:	c24ff0ef          	jal	800041ca <filestat>
}
    80004daa:	60e2                	ld	ra,24(sp)
    80004dac:	6442                	ld	s0,16(sp)
    80004dae:	6105                	addi	sp,sp,32
    80004db0:	8082                	ret

0000000080004db2 <sys_link>:
{
    80004db2:	7169                	addi	sp,sp,-304
    80004db4:	f606                	sd	ra,296(sp)
    80004db6:	f222                	sd	s0,288(sp)
    80004db8:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004dba:	08000613          	li	a2,128
    80004dbe:	ed040593          	addi	a1,s0,-304
    80004dc2:	4501                	li	a0,0
    80004dc4:	b5bfd0ef          	jal	8000291e <argstr>
    return -1;
    80004dc8:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004dca:	0c054e63          	bltz	a0,80004ea6 <sys_link+0xf4>
    80004dce:	08000613          	li	a2,128
    80004dd2:	f5040593          	addi	a1,s0,-176
    80004dd6:	4505                	li	a0,1
    80004dd8:	b47fd0ef          	jal	8000291e <argstr>
    return -1;
    80004ddc:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004dde:	0c054463          	bltz	a0,80004ea6 <sys_link+0xf4>
    80004de2:	ee26                	sd	s1,280(sp)
  begin_op();
    80004de4:	f19fe0ef          	jal	80003cfc <begin_op>
  if((ip = namei(old)) == 0){
    80004de8:	ed040513          	addi	a0,s0,-304
    80004dec:	d3dfe0ef          	jal	80003b28 <namei>
    80004df0:	84aa                	mv	s1,a0
    80004df2:	c53d                	beqz	a0,80004e60 <sys_link+0xae>
  ilock(ip);
    80004df4:	d1efe0ef          	jal	80003312 <ilock>
  if(ip->type == T_DIR){
    80004df8:	04449703          	lh	a4,68(s1)
    80004dfc:	4785                	li	a5,1
    80004dfe:	06f70663          	beq	a4,a5,80004e6a <sys_link+0xb8>
    80004e02:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80004e04:	04a4d783          	lhu	a5,74(s1)
    80004e08:	2785                	addiw	a5,a5,1
    80004e0a:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004e0e:	8526                	mv	a0,s1
    80004e10:	c4efe0ef          	jal	8000325e <iupdate>
  iunlock(ip);
    80004e14:	8526                	mv	a0,s1
    80004e16:	daafe0ef          	jal	800033c0 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80004e1a:	fd040593          	addi	a1,s0,-48
    80004e1e:	f5040513          	addi	a0,s0,-176
    80004e22:	d21fe0ef          	jal	80003b42 <nameiparent>
    80004e26:	892a                	mv	s2,a0
    80004e28:	cd21                	beqz	a0,80004e80 <sys_link+0xce>
  ilock(dp);
    80004e2a:	ce8fe0ef          	jal	80003312 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80004e2e:	00092703          	lw	a4,0(s2)
    80004e32:	409c                	lw	a5,0(s1)
    80004e34:	04f71363          	bne	a4,a5,80004e7a <sys_link+0xc8>
    80004e38:	40d0                	lw	a2,4(s1)
    80004e3a:	fd040593          	addi	a1,s0,-48
    80004e3e:	854a                	mv	a0,s2
    80004e40:	c4ffe0ef          	jal	80003a8e <dirlink>
    80004e44:	02054b63          	bltz	a0,80004e7a <sys_link+0xc8>
  iunlockput(dp);
    80004e48:	854a                	mv	a0,s2
    80004e4a:	ed2fe0ef          	jal	8000351c <iunlockput>
  iput(ip);
    80004e4e:	8526                	mv	a0,s1
    80004e50:	e44fe0ef          	jal	80003494 <iput>
  end_op();
    80004e54:	f13fe0ef          	jal	80003d66 <end_op>
  return 0;
    80004e58:	4781                	li	a5,0
    80004e5a:	64f2                	ld	s1,280(sp)
    80004e5c:	6952                	ld	s2,272(sp)
    80004e5e:	a0a1                	j	80004ea6 <sys_link+0xf4>
    end_op();
    80004e60:	f07fe0ef          	jal	80003d66 <end_op>
    return -1;
    80004e64:	57fd                	li	a5,-1
    80004e66:	64f2                	ld	s1,280(sp)
    80004e68:	a83d                	j	80004ea6 <sys_link+0xf4>
    iunlockput(ip);
    80004e6a:	8526                	mv	a0,s1
    80004e6c:	eb0fe0ef          	jal	8000351c <iunlockput>
    end_op();
    80004e70:	ef7fe0ef          	jal	80003d66 <end_op>
    return -1;
    80004e74:	57fd                	li	a5,-1
    80004e76:	64f2                	ld	s1,280(sp)
    80004e78:	a03d                	j	80004ea6 <sys_link+0xf4>
    iunlockput(dp);
    80004e7a:	854a                	mv	a0,s2
    80004e7c:	ea0fe0ef          	jal	8000351c <iunlockput>
  ilock(ip);
    80004e80:	8526                	mv	a0,s1
    80004e82:	c90fe0ef          	jal	80003312 <ilock>
  ip->nlink--;
    80004e86:	04a4d783          	lhu	a5,74(s1)
    80004e8a:	37fd                	addiw	a5,a5,-1
    80004e8c:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004e90:	8526                	mv	a0,s1
    80004e92:	bccfe0ef          	jal	8000325e <iupdate>
  iunlockput(ip);
    80004e96:	8526                	mv	a0,s1
    80004e98:	e84fe0ef          	jal	8000351c <iunlockput>
  end_op();
    80004e9c:	ecbfe0ef          	jal	80003d66 <end_op>
  return -1;
    80004ea0:	57fd                	li	a5,-1
    80004ea2:	64f2                	ld	s1,280(sp)
    80004ea4:	6952                	ld	s2,272(sp)
}
    80004ea6:	853e                	mv	a0,a5
    80004ea8:	70b2                	ld	ra,296(sp)
    80004eaa:	7412                	ld	s0,288(sp)
    80004eac:	6155                	addi	sp,sp,304
    80004eae:	8082                	ret

0000000080004eb0 <sys_unlink>:
{
    80004eb0:	7151                	addi	sp,sp,-240
    80004eb2:	f586                	sd	ra,232(sp)
    80004eb4:	f1a2                	sd	s0,224(sp)
    80004eb6:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80004eb8:	08000613          	li	a2,128
    80004ebc:	f3040593          	addi	a1,s0,-208
    80004ec0:	4501                	li	a0,0
    80004ec2:	a5dfd0ef          	jal	8000291e <argstr>
    80004ec6:	16054063          	bltz	a0,80005026 <sys_unlink+0x176>
    80004eca:	eda6                	sd	s1,216(sp)
  begin_op();
    80004ecc:	e31fe0ef          	jal	80003cfc <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80004ed0:	fb040593          	addi	a1,s0,-80
    80004ed4:	f3040513          	addi	a0,s0,-208
    80004ed8:	c6bfe0ef          	jal	80003b42 <nameiparent>
    80004edc:	84aa                	mv	s1,a0
    80004ede:	c945                	beqz	a0,80004f8e <sys_unlink+0xde>
  ilock(dp);
    80004ee0:	c32fe0ef          	jal	80003312 <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80004ee4:	00002597          	auipc	a1,0x2
    80004ee8:	71458593          	addi	a1,a1,1812 # 800075f8 <etext+0x5f8>
    80004eec:	fb040513          	addi	a0,s0,-80
    80004ef0:	9bdfe0ef          	jal	800038ac <namecmp>
    80004ef4:	10050e63          	beqz	a0,80005010 <sys_unlink+0x160>
    80004ef8:	00002597          	auipc	a1,0x2
    80004efc:	70858593          	addi	a1,a1,1800 # 80007600 <etext+0x600>
    80004f00:	fb040513          	addi	a0,s0,-80
    80004f04:	9a9fe0ef          	jal	800038ac <namecmp>
    80004f08:	10050463          	beqz	a0,80005010 <sys_unlink+0x160>
    80004f0c:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    80004f0e:	f2c40613          	addi	a2,s0,-212
    80004f12:	fb040593          	addi	a1,s0,-80
    80004f16:	8526                	mv	a0,s1
    80004f18:	9abfe0ef          	jal	800038c2 <dirlookup>
    80004f1c:	892a                	mv	s2,a0
    80004f1e:	0e050863          	beqz	a0,8000500e <sys_unlink+0x15e>
  ilock(ip);
    80004f22:	bf0fe0ef          	jal	80003312 <ilock>
  if(ip->nlink < 1)
    80004f26:	04a91783          	lh	a5,74(s2)
    80004f2a:	06f05763          	blez	a5,80004f98 <sys_unlink+0xe8>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80004f2e:	04491703          	lh	a4,68(s2)
    80004f32:	4785                	li	a5,1
    80004f34:	06f70963          	beq	a4,a5,80004fa6 <sys_unlink+0xf6>
  memset(&de, 0, sizeof(de));
    80004f38:	4641                	li	a2,16
    80004f3a:	4581                	li	a1,0
    80004f3c:	fc040513          	addi	a0,s0,-64
    80004f40:	d63fb0ef          	jal	80000ca2 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004f44:	4741                	li	a4,16
    80004f46:	f2c42683          	lw	a3,-212(s0)
    80004f4a:	fc040613          	addi	a2,s0,-64
    80004f4e:	4581                	li	a1,0
    80004f50:	8526                	mv	a0,s1
    80004f52:	84dfe0ef          	jal	8000379e <writei>
    80004f56:	47c1                	li	a5,16
    80004f58:	08f51b63          	bne	a0,a5,80004fee <sys_unlink+0x13e>
  if(ip->type == T_DIR){
    80004f5c:	04491703          	lh	a4,68(s2)
    80004f60:	4785                	li	a5,1
    80004f62:	08f70d63          	beq	a4,a5,80004ffc <sys_unlink+0x14c>
  iunlockput(dp);
    80004f66:	8526                	mv	a0,s1
    80004f68:	db4fe0ef          	jal	8000351c <iunlockput>
  ip->nlink--;
    80004f6c:	04a95783          	lhu	a5,74(s2)
    80004f70:	37fd                	addiw	a5,a5,-1
    80004f72:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004f76:	854a                	mv	a0,s2
    80004f78:	ae6fe0ef          	jal	8000325e <iupdate>
  iunlockput(ip);
    80004f7c:	854a                	mv	a0,s2
    80004f7e:	d9efe0ef          	jal	8000351c <iunlockput>
  end_op();
    80004f82:	de5fe0ef          	jal	80003d66 <end_op>
  return 0;
    80004f86:	4501                	li	a0,0
    80004f88:	64ee                	ld	s1,216(sp)
    80004f8a:	694e                	ld	s2,208(sp)
    80004f8c:	a849                	j	8000501e <sys_unlink+0x16e>
    end_op();
    80004f8e:	dd9fe0ef          	jal	80003d66 <end_op>
    return -1;
    80004f92:	557d                	li	a0,-1
    80004f94:	64ee                	ld	s1,216(sp)
    80004f96:	a061                	j	8000501e <sys_unlink+0x16e>
    80004f98:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    80004f9a:	00002517          	auipc	a0,0x2
    80004f9e:	66e50513          	addi	a0,a0,1646 # 80007608 <etext+0x608>
    80004fa2:	83ffb0ef          	jal	800007e0 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004fa6:	04c92703          	lw	a4,76(s2)
    80004faa:	02000793          	li	a5,32
    80004fae:	f8e7f5e3          	bgeu	a5,a4,80004f38 <sys_unlink+0x88>
    80004fb2:	e5ce                	sd	s3,200(sp)
    80004fb4:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004fb8:	4741                	li	a4,16
    80004fba:	86ce                	mv	a3,s3
    80004fbc:	f1840613          	addi	a2,s0,-232
    80004fc0:	4581                	li	a1,0
    80004fc2:	854a                	mv	a0,s2
    80004fc4:	edefe0ef          	jal	800036a2 <readi>
    80004fc8:	47c1                	li	a5,16
    80004fca:	00f51c63          	bne	a0,a5,80004fe2 <sys_unlink+0x132>
    if(de.inum != 0)
    80004fce:	f1845783          	lhu	a5,-232(s0)
    80004fd2:	efa1                	bnez	a5,8000502a <sys_unlink+0x17a>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004fd4:	29c1                	addiw	s3,s3,16
    80004fd6:	04c92783          	lw	a5,76(s2)
    80004fda:	fcf9efe3          	bltu	s3,a5,80004fb8 <sys_unlink+0x108>
    80004fde:	69ae                	ld	s3,200(sp)
    80004fe0:	bfa1                	j	80004f38 <sys_unlink+0x88>
      panic("isdirempty: readi");
    80004fe2:	00002517          	auipc	a0,0x2
    80004fe6:	63e50513          	addi	a0,a0,1598 # 80007620 <etext+0x620>
    80004fea:	ff6fb0ef          	jal	800007e0 <panic>
    80004fee:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    80004ff0:	00002517          	auipc	a0,0x2
    80004ff4:	64850513          	addi	a0,a0,1608 # 80007638 <etext+0x638>
    80004ff8:	fe8fb0ef          	jal	800007e0 <panic>
    dp->nlink--;
    80004ffc:	04a4d783          	lhu	a5,74(s1)
    80005000:	37fd                	addiw	a5,a5,-1
    80005002:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005006:	8526                	mv	a0,s1
    80005008:	a56fe0ef          	jal	8000325e <iupdate>
    8000500c:	bfa9                	j	80004f66 <sys_unlink+0xb6>
    8000500e:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    80005010:	8526                	mv	a0,s1
    80005012:	d0afe0ef          	jal	8000351c <iunlockput>
  end_op();
    80005016:	d51fe0ef          	jal	80003d66 <end_op>
  return -1;
    8000501a:	557d                	li	a0,-1
    8000501c:	64ee                	ld	s1,216(sp)
}
    8000501e:	70ae                	ld	ra,232(sp)
    80005020:	740e                	ld	s0,224(sp)
    80005022:	616d                	addi	sp,sp,240
    80005024:	8082                	ret
    return -1;
    80005026:	557d                	li	a0,-1
    80005028:	bfdd                	j	8000501e <sys_unlink+0x16e>
    iunlockput(ip);
    8000502a:	854a                	mv	a0,s2
    8000502c:	cf0fe0ef          	jal	8000351c <iunlockput>
    goto bad;
    80005030:	694e                	ld	s2,208(sp)
    80005032:	69ae                	ld	s3,200(sp)
    80005034:	bff1                	j	80005010 <sys_unlink+0x160>

0000000080005036 <sys_open>:

uint64
sys_open(void)
{
    80005036:	7131                	addi	sp,sp,-192
    80005038:	fd06                	sd	ra,184(sp)
    8000503a:	f922                	sd	s0,176(sp)
    8000503c:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    8000503e:	f4c40593          	addi	a1,s0,-180
    80005042:	4505                	li	a0,1
    80005044:	8a3fd0ef          	jal	800028e6 <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    80005048:	08000613          	li	a2,128
    8000504c:	f5040593          	addi	a1,s0,-176
    80005050:	4501                	li	a0,0
    80005052:	8cdfd0ef          	jal	8000291e <argstr>
    80005056:	87aa                	mv	a5,a0
    return -1;
    80005058:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    8000505a:	0a07c263          	bltz	a5,800050fe <sys_open+0xc8>
    8000505e:	f526                	sd	s1,168(sp)

  begin_op();
    80005060:	c9dfe0ef          	jal	80003cfc <begin_op>

  if(omode & O_CREATE){
    80005064:	f4c42783          	lw	a5,-180(s0)
    80005068:	2007f793          	andi	a5,a5,512
    8000506c:	c3d5                	beqz	a5,80005110 <sys_open+0xda>
    ip = create(path, T_FILE, 0, 0);
    8000506e:	4681                	li	a3,0
    80005070:	4601                	li	a2,0
    80005072:	4589                	li	a1,2
    80005074:	f5040513          	addi	a0,s0,-176
    80005078:	a97ff0ef          	jal	80004b0e <create>
    8000507c:	84aa                	mv	s1,a0
    if(ip == 0){
    8000507e:	c541                	beqz	a0,80005106 <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80005080:	04449703          	lh	a4,68(s1)
    80005084:	478d                	li	a5,3
    80005086:	00f71763          	bne	a4,a5,80005094 <sys_open+0x5e>
    8000508a:	0464d703          	lhu	a4,70(s1)
    8000508e:	47a5                	li	a5,9
    80005090:	0ae7ed63          	bltu	a5,a4,8000514a <sys_open+0x114>
    80005094:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80005096:	fcffe0ef          	jal	80004064 <filealloc>
    8000509a:	892a                	mv	s2,a0
    8000509c:	c179                	beqz	a0,80005162 <sys_open+0x12c>
    8000509e:	ed4e                	sd	s3,152(sp)
    800050a0:	a31ff0ef          	jal	80004ad0 <fdalloc>
    800050a4:	89aa                	mv	s3,a0
    800050a6:	0a054a63          	bltz	a0,8000515a <sys_open+0x124>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    800050aa:	04449703          	lh	a4,68(s1)
    800050ae:	478d                	li	a5,3
    800050b0:	0cf70263          	beq	a4,a5,80005174 <sys_open+0x13e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    800050b4:	4789                	li	a5,2
    800050b6:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    800050ba:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    800050be:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    800050c2:	f4c42783          	lw	a5,-180(s0)
    800050c6:	0017c713          	xori	a4,a5,1
    800050ca:	8b05                	andi	a4,a4,1
    800050cc:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    800050d0:	0037f713          	andi	a4,a5,3
    800050d4:	00e03733          	snez	a4,a4
    800050d8:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    800050dc:	4007f793          	andi	a5,a5,1024
    800050e0:	c791                	beqz	a5,800050ec <sys_open+0xb6>
    800050e2:	04449703          	lh	a4,68(s1)
    800050e6:	4789                	li	a5,2
    800050e8:	08f70d63          	beq	a4,a5,80005182 <sys_open+0x14c>
    itrunc(ip);
  }

  iunlock(ip);
    800050ec:	8526                	mv	a0,s1
    800050ee:	ad2fe0ef          	jal	800033c0 <iunlock>
  end_op();
    800050f2:	c75fe0ef          	jal	80003d66 <end_op>

  return fd;
    800050f6:	854e                	mv	a0,s3
    800050f8:	74aa                	ld	s1,168(sp)
    800050fa:	790a                	ld	s2,160(sp)
    800050fc:	69ea                	ld	s3,152(sp)
}
    800050fe:	70ea                	ld	ra,184(sp)
    80005100:	744a                	ld	s0,176(sp)
    80005102:	6129                	addi	sp,sp,192
    80005104:	8082                	ret
      end_op();
    80005106:	c61fe0ef          	jal	80003d66 <end_op>
      return -1;
    8000510a:	557d                	li	a0,-1
    8000510c:	74aa                	ld	s1,168(sp)
    8000510e:	bfc5                	j	800050fe <sys_open+0xc8>
    if((ip = namei(path)) == 0){
    80005110:	f5040513          	addi	a0,s0,-176
    80005114:	a15fe0ef          	jal	80003b28 <namei>
    80005118:	84aa                	mv	s1,a0
    8000511a:	c11d                	beqz	a0,80005140 <sys_open+0x10a>
    ilock(ip);
    8000511c:	9f6fe0ef          	jal	80003312 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80005120:	04449703          	lh	a4,68(s1)
    80005124:	4785                	li	a5,1
    80005126:	f4f71de3          	bne	a4,a5,80005080 <sys_open+0x4a>
    8000512a:	f4c42783          	lw	a5,-180(s0)
    8000512e:	d3bd                	beqz	a5,80005094 <sys_open+0x5e>
      iunlockput(ip);
    80005130:	8526                	mv	a0,s1
    80005132:	beafe0ef          	jal	8000351c <iunlockput>
      end_op();
    80005136:	c31fe0ef          	jal	80003d66 <end_op>
      return -1;
    8000513a:	557d                	li	a0,-1
    8000513c:	74aa                	ld	s1,168(sp)
    8000513e:	b7c1                	j	800050fe <sys_open+0xc8>
      end_op();
    80005140:	c27fe0ef          	jal	80003d66 <end_op>
      return -1;
    80005144:	557d                	li	a0,-1
    80005146:	74aa                	ld	s1,168(sp)
    80005148:	bf5d                	j	800050fe <sys_open+0xc8>
    iunlockput(ip);
    8000514a:	8526                	mv	a0,s1
    8000514c:	bd0fe0ef          	jal	8000351c <iunlockput>
    end_op();
    80005150:	c17fe0ef          	jal	80003d66 <end_op>
    return -1;
    80005154:	557d                	li	a0,-1
    80005156:	74aa                	ld	s1,168(sp)
    80005158:	b75d                	j	800050fe <sys_open+0xc8>
      fileclose(f);
    8000515a:	854a                	mv	a0,s2
    8000515c:	fadfe0ef          	jal	80004108 <fileclose>
    80005160:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    80005162:	8526                	mv	a0,s1
    80005164:	bb8fe0ef          	jal	8000351c <iunlockput>
    end_op();
    80005168:	bfffe0ef          	jal	80003d66 <end_op>
    return -1;
    8000516c:	557d                	li	a0,-1
    8000516e:	74aa                	ld	s1,168(sp)
    80005170:	790a                	ld	s2,160(sp)
    80005172:	b771                	j	800050fe <sys_open+0xc8>
    f->type = FD_DEVICE;
    80005174:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    80005178:	04649783          	lh	a5,70(s1)
    8000517c:	02f91223          	sh	a5,36(s2)
    80005180:	bf3d                	j	800050be <sys_open+0x88>
    itrunc(ip);
    80005182:	8526                	mv	a0,s1
    80005184:	a7cfe0ef          	jal	80003400 <itrunc>
    80005188:	b795                	j	800050ec <sys_open+0xb6>

000000008000518a <sys_mkdir>:

uint64
sys_mkdir(void)
{
    8000518a:	7175                	addi	sp,sp,-144
    8000518c:	e506                	sd	ra,136(sp)
    8000518e:	e122                	sd	s0,128(sp)
    80005190:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005192:	b6bfe0ef          	jal	80003cfc <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80005196:	08000613          	li	a2,128
    8000519a:	f7040593          	addi	a1,s0,-144
    8000519e:	4501                	li	a0,0
    800051a0:	f7efd0ef          	jal	8000291e <argstr>
    800051a4:	02054363          	bltz	a0,800051ca <sys_mkdir+0x40>
    800051a8:	4681                	li	a3,0
    800051aa:	4601                	li	a2,0
    800051ac:	4585                	li	a1,1
    800051ae:	f7040513          	addi	a0,s0,-144
    800051b2:	95dff0ef          	jal	80004b0e <create>
    800051b6:	c911                	beqz	a0,800051ca <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800051b8:	b64fe0ef          	jal	8000351c <iunlockput>
  end_op();
    800051bc:	babfe0ef          	jal	80003d66 <end_op>
  return 0;
    800051c0:	4501                	li	a0,0
}
    800051c2:	60aa                	ld	ra,136(sp)
    800051c4:	640a                	ld	s0,128(sp)
    800051c6:	6149                	addi	sp,sp,144
    800051c8:	8082                	ret
    end_op();
    800051ca:	b9dfe0ef          	jal	80003d66 <end_op>
    return -1;
    800051ce:	557d                	li	a0,-1
    800051d0:	bfcd                	j	800051c2 <sys_mkdir+0x38>

00000000800051d2 <sys_mknod>:

uint64
sys_mknod(void)
{
    800051d2:	7135                	addi	sp,sp,-160
    800051d4:	ed06                	sd	ra,152(sp)
    800051d6:	e922                	sd	s0,144(sp)
    800051d8:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    800051da:	b23fe0ef          	jal	80003cfc <begin_op>
  argint(1, &major);
    800051de:	f6c40593          	addi	a1,s0,-148
    800051e2:	4505                	li	a0,1
    800051e4:	f02fd0ef          	jal	800028e6 <argint>
  argint(2, &minor);
    800051e8:	f6840593          	addi	a1,s0,-152
    800051ec:	4509                	li	a0,2
    800051ee:	ef8fd0ef          	jal	800028e6 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800051f2:	08000613          	li	a2,128
    800051f6:	f7040593          	addi	a1,s0,-144
    800051fa:	4501                	li	a0,0
    800051fc:	f22fd0ef          	jal	8000291e <argstr>
    80005200:	02054563          	bltz	a0,8000522a <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    80005204:	f6841683          	lh	a3,-152(s0)
    80005208:	f6c41603          	lh	a2,-148(s0)
    8000520c:	458d                	li	a1,3
    8000520e:	f7040513          	addi	a0,s0,-144
    80005212:	8fdff0ef          	jal	80004b0e <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80005216:	c911                	beqz	a0,8000522a <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005218:	b04fe0ef          	jal	8000351c <iunlockput>
  end_op();
    8000521c:	b4bfe0ef          	jal	80003d66 <end_op>
  return 0;
    80005220:	4501                	li	a0,0
}
    80005222:	60ea                	ld	ra,152(sp)
    80005224:	644a                	ld	s0,144(sp)
    80005226:	610d                	addi	sp,sp,160
    80005228:	8082                	ret
    end_op();
    8000522a:	b3dfe0ef          	jal	80003d66 <end_op>
    return -1;
    8000522e:	557d                	li	a0,-1
    80005230:	bfcd                	j	80005222 <sys_mknod+0x50>

0000000080005232 <sys_chdir>:

uint64
sys_chdir(void)
{
    80005232:	7135                	addi	sp,sp,-160
    80005234:	ed06                	sd	ra,152(sp)
    80005236:	e922                	sd	s0,144(sp)
    80005238:	e14a                	sd	s2,128(sp)
    8000523a:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    8000523c:	e96fc0ef          	jal	800018d2 <myproc>
    80005240:	892a                	mv	s2,a0
  
  begin_op();
    80005242:	abbfe0ef          	jal	80003cfc <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80005246:	08000613          	li	a2,128
    8000524a:	f6040593          	addi	a1,s0,-160
    8000524e:	4501                	li	a0,0
    80005250:	ecefd0ef          	jal	8000291e <argstr>
    80005254:	04054363          	bltz	a0,8000529a <sys_chdir+0x68>
    80005258:	e526                	sd	s1,136(sp)
    8000525a:	f6040513          	addi	a0,s0,-160
    8000525e:	8cbfe0ef          	jal	80003b28 <namei>
    80005262:	84aa                	mv	s1,a0
    80005264:	c915                	beqz	a0,80005298 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80005266:	8acfe0ef          	jal	80003312 <ilock>
  if(ip->type != T_DIR){
    8000526a:	04449703          	lh	a4,68(s1)
    8000526e:	4785                	li	a5,1
    80005270:	02f71963          	bne	a4,a5,800052a2 <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005274:	8526                	mv	a0,s1
    80005276:	94afe0ef          	jal	800033c0 <iunlock>
  iput(p->cwd);
    8000527a:	15093503          	ld	a0,336(s2)
    8000527e:	a16fe0ef          	jal	80003494 <iput>
  end_op();
    80005282:	ae5fe0ef          	jal	80003d66 <end_op>
  p->cwd = ip;
    80005286:	14993823          	sd	s1,336(s2)
  return 0;
    8000528a:	4501                	li	a0,0
    8000528c:	64aa                	ld	s1,136(sp)
}
    8000528e:	60ea                	ld	ra,152(sp)
    80005290:	644a                	ld	s0,144(sp)
    80005292:	690a                	ld	s2,128(sp)
    80005294:	610d                	addi	sp,sp,160
    80005296:	8082                	ret
    80005298:	64aa                	ld	s1,136(sp)
    end_op();
    8000529a:	acdfe0ef          	jal	80003d66 <end_op>
    return -1;
    8000529e:	557d                	li	a0,-1
    800052a0:	b7fd                	j	8000528e <sys_chdir+0x5c>
    iunlockput(ip);
    800052a2:	8526                	mv	a0,s1
    800052a4:	a78fe0ef          	jal	8000351c <iunlockput>
    end_op();
    800052a8:	abffe0ef          	jal	80003d66 <end_op>
    return -1;
    800052ac:	557d                	li	a0,-1
    800052ae:	64aa                	ld	s1,136(sp)
    800052b0:	bff9                	j	8000528e <sys_chdir+0x5c>

00000000800052b2 <sys_exec>:

uint64
sys_exec(void)
{
    800052b2:	7121                	addi	sp,sp,-448
    800052b4:	ff06                	sd	ra,440(sp)
    800052b6:	fb22                	sd	s0,432(sp)
    800052b8:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    800052ba:	e4840593          	addi	a1,s0,-440
    800052be:	4505                	li	a0,1
    800052c0:	e42fd0ef          	jal	80002902 <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    800052c4:	08000613          	li	a2,128
    800052c8:	f5040593          	addi	a1,s0,-176
    800052cc:	4501                	li	a0,0
    800052ce:	e50fd0ef          	jal	8000291e <argstr>
    800052d2:	87aa                	mv	a5,a0
    return -1;
    800052d4:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    800052d6:	0c07c463          	bltz	a5,8000539e <sys_exec+0xec>
    800052da:	f726                	sd	s1,424(sp)
    800052dc:	f34a                	sd	s2,416(sp)
    800052de:	ef4e                	sd	s3,408(sp)
    800052e0:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    800052e2:	10000613          	li	a2,256
    800052e6:	4581                	li	a1,0
    800052e8:	e5040513          	addi	a0,s0,-432
    800052ec:	9b7fb0ef          	jal	80000ca2 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    800052f0:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    800052f4:	89a6                	mv	s3,s1
    800052f6:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    800052f8:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    800052fc:	00391513          	slli	a0,s2,0x3
    80005300:	e4040593          	addi	a1,s0,-448
    80005304:	e4843783          	ld	a5,-440(s0)
    80005308:	953e                	add	a0,a0,a5
    8000530a:	d52fd0ef          	jal	8000285c <fetchaddr>
    8000530e:	02054663          	bltz	a0,8000533a <sys_exec+0x88>
      goto bad;
    }
    if(uarg == 0){
    80005312:	e4043783          	ld	a5,-448(s0)
    80005316:	c3a9                	beqz	a5,80005358 <sys_exec+0xa6>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80005318:	fe6fb0ef          	jal	80000afe <kalloc>
    8000531c:	85aa                	mv	a1,a0
    8000531e:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80005322:	cd01                	beqz	a0,8000533a <sys_exec+0x88>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005324:	6605                	lui	a2,0x1
    80005326:	e4043503          	ld	a0,-448(s0)
    8000532a:	d7cfd0ef          	jal	800028a6 <fetchstr>
    8000532e:	00054663          	bltz	a0,8000533a <sys_exec+0x88>
    if(i >= NELEM(argv)){
    80005332:	0905                	addi	s2,s2,1
    80005334:	09a1                	addi	s3,s3,8
    80005336:	fd4913e3          	bne	s2,s4,800052fc <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000533a:	f5040913          	addi	s2,s0,-176
    8000533e:	6088                	ld	a0,0(s1)
    80005340:	c931                	beqz	a0,80005394 <sys_exec+0xe2>
    kfree(argv[i]);
    80005342:	edafb0ef          	jal	80000a1c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005346:	04a1                	addi	s1,s1,8
    80005348:	ff249be3          	bne	s1,s2,8000533e <sys_exec+0x8c>
  return -1;
    8000534c:	557d                	li	a0,-1
    8000534e:	74ba                	ld	s1,424(sp)
    80005350:	791a                	ld	s2,416(sp)
    80005352:	69fa                	ld	s3,408(sp)
    80005354:	6a5a                	ld	s4,400(sp)
    80005356:	a0a1                	j	8000539e <sys_exec+0xec>
      argv[i] = 0;
    80005358:	0009079b          	sext.w	a5,s2
    8000535c:	078e                	slli	a5,a5,0x3
    8000535e:	fd078793          	addi	a5,a5,-48
    80005362:	97a2                	add	a5,a5,s0
    80005364:	e807b023          	sd	zero,-384(a5)
  int ret = kexec(path, argv);
    80005368:	e5040593          	addi	a1,s0,-432
    8000536c:	f5040513          	addi	a0,s0,-176
    80005370:	b96ff0ef          	jal	80004706 <kexec>
    80005374:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005376:	f5040993          	addi	s3,s0,-176
    8000537a:	6088                	ld	a0,0(s1)
    8000537c:	c511                	beqz	a0,80005388 <sys_exec+0xd6>
    kfree(argv[i]);
    8000537e:	e9efb0ef          	jal	80000a1c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005382:	04a1                	addi	s1,s1,8
    80005384:	ff349be3          	bne	s1,s3,8000537a <sys_exec+0xc8>
  return ret;
    80005388:	854a                	mv	a0,s2
    8000538a:	74ba                	ld	s1,424(sp)
    8000538c:	791a                	ld	s2,416(sp)
    8000538e:	69fa                	ld	s3,408(sp)
    80005390:	6a5a                	ld	s4,400(sp)
    80005392:	a031                	j	8000539e <sys_exec+0xec>
  return -1;
    80005394:	557d                	li	a0,-1
    80005396:	74ba                	ld	s1,424(sp)
    80005398:	791a                	ld	s2,416(sp)
    8000539a:	69fa                	ld	s3,408(sp)
    8000539c:	6a5a                	ld	s4,400(sp)
}
    8000539e:	70fa                	ld	ra,440(sp)
    800053a0:	745a                	ld	s0,432(sp)
    800053a2:	6139                	addi	sp,sp,448
    800053a4:	8082                	ret

00000000800053a6 <sys_pipe>:

uint64
sys_pipe(void)
{
    800053a6:	7139                	addi	sp,sp,-64
    800053a8:	fc06                	sd	ra,56(sp)
    800053aa:	f822                	sd	s0,48(sp)
    800053ac:	f426                	sd	s1,40(sp)
    800053ae:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    800053b0:	d22fc0ef          	jal	800018d2 <myproc>
    800053b4:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    800053b6:	fd840593          	addi	a1,s0,-40
    800053ba:	4501                	li	a0,0
    800053bc:	d46fd0ef          	jal	80002902 <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    800053c0:	fc840593          	addi	a1,s0,-56
    800053c4:	fd040513          	addi	a0,s0,-48
    800053c8:	84aff0ef          	jal	80004412 <pipealloc>
    return -1;
    800053cc:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    800053ce:	0a054463          	bltz	a0,80005476 <sys_pipe+0xd0>
  fd0 = -1;
    800053d2:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    800053d6:	fd043503          	ld	a0,-48(s0)
    800053da:	ef6ff0ef          	jal	80004ad0 <fdalloc>
    800053de:	fca42223          	sw	a0,-60(s0)
    800053e2:	08054163          	bltz	a0,80005464 <sys_pipe+0xbe>
    800053e6:	fc843503          	ld	a0,-56(s0)
    800053ea:	ee6ff0ef          	jal	80004ad0 <fdalloc>
    800053ee:	fca42023          	sw	a0,-64(s0)
    800053f2:	06054063          	bltz	a0,80005452 <sys_pipe+0xac>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800053f6:	4691                	li	a3,4
    800053f8:	fc440613          	addi	a2,s0,-60
    800053fc:	fd843583          	ld	a1,-40(s0)
    80005400:	68a8                	ld	a0,80(s1)
    80005402:	9e4fc0ef          	jal	800015e6 <copyout>
    80005406:	00054e63          	bltz	a0,80005422 <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    8000540a:	4691                	li	a3,4
    8000540c:	fc040613          	addi	a2,s0,-64
    80005410:	fd843583          	ld	a1,-40(s0)
    80005414:	0591                	addi	a1,a1,4
    80005416:	68a8                	ld	a0,80(s1)
    80005418:	9cefc0ef          	jal	800015e6 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    8000541c:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    8000541e:	04055c63          	bgez	a0,80005476 <sys_pipe+0xd0>
    p->ofile[fd0] = 0;
    80005422:	fc442783          	lw	a5,-60(s0)
    80005426:	07e9                	addi	a5,a5,26
    80005428:	078e                	slli	a5,a5,0x3
    8000542a:	97a6                	add	a5,a5,s1
    8000542c:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005430:	fc042783          	lw	a5,-64(s0)
    80005434:	07e9                	addi	a5,a5,26
    80005436:	078e                	slli	a5,a5,0x3
    80005438:	94be                	add	s1,s1,a5
    8000543a:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    8000543e:	fd043503          	ld	a0,-48(s0)
    80005442:	cc7fe0ef          	jal	80004108 <fileclose>
    fileclose(wf);
    80005446:	fc843503          	ld	a0,-56(s0)
    8000544a:	cbffe0ef          	jal	80004108 <fileclose>
    return -1;
    8000544e:	57fd                	li	a5,-1
    80005450:	a01d                	j	80005476 <sys_pipe+0xd0>
    if(fd0 >= 0)
    80005452:	fc442783          	lw	a5,-60(s0)
    80005456:	0007c763          	bltz	a5,80005464 <sys_pipe+0xbe>
      p->ofile[fd0] = 0;
    8000545a:	07e9                	addi	a5,a5,26
    8000545c:	078e                	slli	a5,a5,0x3
    8000545e:	97a6                	add	a5,a5,s1
    80005460:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005464:	fd043503          	ld	a0,-48(s0)
    80005468:	ca1fe0ef          	jal	80004108 <fileclose>
    fileclose(wf);
    8000546c:	fc843503          	ld	a0,-56(s0)
    80005470:	c99fe0ef          	jal	80004108 <fileclose>
    return -1;
    80005474:	57fd                	li	a5,-1
}
    80005476:	853e                	mv	a0,a5
    80005478:	70e2                	ld	ra,56(sp)
    8000547a:	7442                	ld	s0,48(sp)
    8000547c:	74a2                	ld	s1,40(sp)
    8000547e:	6121                	addi	sp,sp,64
    80005480:	8082                	ret
	...

0000000080005490 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005490:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005492:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005494:	e80e                	sd	gp,16(sp)
        sd tp, 24(sp)
    80005496:	ec12                	sd	tp,24(sp)
        sd t0, 32(sp)
    80005498:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    8000549a:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000549c:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000549e:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    800054a0:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    800054a2:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    800054a4:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    800054a6:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    800054a8:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    800054aa:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    800054ac:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    800054ae:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    800054b0:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    800054b2:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    800054b4:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    800054b6:	a50fd0ef          	jal	80002706 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    800054ba:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    800054bc:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    800054be:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    800054c0:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    800054c2:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    800054c4:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    800054c6:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    800054c8:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    800054ca:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    800054cc:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    800054ce:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    800054d0:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    800054d2:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    800054d4:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    800054d6:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    800054d8:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    800054da:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    800054dc:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    800054de:	10200073          	sret
	...

00000000800054ee <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    800054ee:	1141                	addi	sp,sp,-16
    800054f0:	e422                	sd	s0,8(sp)
    800054f2:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    800054f4:	0c0007b7          	lui	a5,0xc000
    800054f8:	4705                	li	a4,1
    800054fa:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    800054fc:	0c0007b7          	lui	a5,0xc000
    80005500:	c3d8                	sw	a4,4(a5)
}
    80005502:	6422                	ld	s0,8(sp)
    80005504:	0141                	addi	sp,sp,16
    80005506:	8082                	ret

0000000080005508 <plicinithart>:

void
plicinithart(void)
{
    80005508:	1141                	addi	sp,sp,-16
    8000550a:	e406                	sd	ra,8(sp)
    8000550c:	e022                	sd	s0,0(sp)
    8000550e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005510:	b96fc0ef          	jal	800018a6 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80005514:	0085171b          	slliw	a4,a0,0x8
    80005518:	0c0027b7          	lui	a5,0xc002
    8000551c:	97ba                	add	a5,a5,a4
    8000551e:	40200713          	li	a4,1026
    80005522:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80005526:	00d5151b          	slliw	a0,a0,0xd
    8000552a:	0c2017b7          	lui	a5,0xc201
    8000552e:	97aa                	add	a5,a5,a0
    80005530:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    80005534:	60a2                	ld	ra,8(sp)
    80005536:	6402                	ld	s0,0(sp)
    80005538:	0141                	addi	sp,sp,16
    8000553a:	8082                	ret

000000008000553c <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    8000553c:	1141                	addi	sp,sp,-16
    8000553e:	e406                	sd	ra,8(sp)
    80005540:	e022                	sd	s0,0(sp)
    80005542:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005544:	b62fc0ef          	jal	800018a6 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80005548:	00d5151b          	slliw	a0,a0,0xd
    8000554c:	0c2017b7          	lui	a5,0xc201
    80005550:	97aa                	add	a5,a5,a0
  return irq;
}
    80005552:	43c8                	lw	a0,4(a5)
    80005554:	60a2                	ld	ra,8(sp)
    80005556:	6402                	ld	s0,0(sp)
    80005558:	0141                	addi	sp,sp,16
    8000555a:	8082                	ret

000000008000555c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    8000555c:	1101                	addi	sp,sp,-32
    8000555e:	ec06                	sd	ra,24(sp)
    80005560:	e822                	sd	s0,16(sp)
    80005562:	e426                	sd	s1,8(sp)
    80005564:	1000                	addi	s0,sp,32
    80005566:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005568:	b3efc0ef          	jal	800018a6 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    8000556c:	00d5151b          	slliw	a0,a0,0xd
    80005570:	0c2017b7          	lui	a5,0xc201
    80005574:	97aa                	add	a5,a5,a0
    80005576:	c3c4                	sw	s1,4(a5)
}
    80005578:	60e2                	ld	ra,24(sp)
    8000557a:	6442                	ld	s0,16(sp)
    8000557c:	64a2                	ld	s1,8(sp)
    8000557e:	6105                	addi	sp,sp,32
    80005580:	8082                	ret

0000000080005582 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005582:	1141                	addi	sp,sp,-16
    80005584:	e406                	sd	ra,8(sp)
    80005586:	e022                	sd	s0,0(sp)
    80005588:	0800                	addi	s0,sp,16
  if(i >= NUM)
    8000558a:	479d                	li	a5,7
    8000558c:	04a7ca63          	blt	a5,a0,800055e0 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    80005590:	0001f797          	auipc	a5,0x1f
    80005594:	cd078793          	addi	a5,a5,-816 # 80024260 <disk>
    80005598:	97aa                	add	a5,a5,a0
    8000559a:	0187c783          	lbu	a5,24(a5)
    8000559e:	e7b9                	bnez	a5,800055ec <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    800055a0:	00451693          	slli	a3,a0,0x4
    800055a4:	0001f797          	auipc	a5,0x1f
    800055a8:	cbc78793          	addi	a5,a5,-836 # 80024260 <disk>
    800055ac:	6398                	ld	a4,0(a5)
    800055ae:	9736                	add	a4,a4,a3
    800055b0:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    800055b4:	6398                	ld	a4,0(a5)
    800055b6:	9736                	add	a4,a4,a3
    800055b8:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    800055bc:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    800055c0:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    800055c4:	97aa                	add	a5,a5,a0
    800055c6:	4705                	li	a4,1
    800055c8:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    800055cc:	0001f517          	auipc	a0,0x1f
    800055d0:	cac50513          	addi	a0,a0,-852 # 80024278 <disk+0x18>
    800055d4:	9d3fc0ef          	jal	80001fa6 <wakeup>
}
    800055d8:	60a2                	ld	ra,8(sp)
    800055da:	6402                	ld	s0,0(sp)
    800055dc:	0141                	addi	sp,sp,16
    800055de:	8082                	ret
    panic("free_desc 1");
    800055e0:	00002517          	auipc	a0,0x2
    800055e4:	06850513          	addi	a0,a0,104 # 80007648 <etext+0x648>
    800055e8:	9f8fb0ef          	jal	800007e0 <panic>
    panic("free_desc 2");
    800055ec:	00002517          	auipc	a0,0x2
    800055f0:	06c50513          	addi	a0,a0,108 # 80007658 <etext+0x658>
    800055f4:	9ecfb0ef          	jal	800007e0 <panic>

00000000800055f8 <virtio_disk_init>:
{
    800055f8:	1101                	addi	sp,sp,-32
    800055fa:	ec06                	sd	ra,24(sp)
    800055fc:	e822                	sd	s0,16(sp)
    800055fe:	e426                	sd	s1,8(sp)
    80005600:	e04a                	sd	s2,0(sp)
    80005602:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005604:	00002597          	auipc	a1,0x2
    80005608:	06458593          	addi	a1,a1,100 # 80007668 <etext+0x668>
    8000560c:	0001f517          	auipc	a0,0x1f
    80005610:	d7c50513          	addi	a0,a0,-644 # 80024388 <disk+0x128>
    80005614:	d3afb0ef          	jal	80000b4e <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005618:	100017b7          	lui	a5,0x10001
    8000561c:	4398                	lw	a4,0(a5)
    8000561e:	2701                	sext.w	a4,a4
    80005620:	747277b7          	lui	a5,0x74727
    80005624:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005628:	18f71063          	bne	a4,a5,800057a8 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    8000562c:	100017b7          	lui	a5,0x10001
    80005630:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    80005632:	439c                	lw	a5,0(a5)
    80005634:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005636:	4709                	li	a4,2
    80005638:	16e79863          	bne	a5,a4,800057a8 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000563c:	100017b7          	lui	a5,0x10001
    80005640:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    80005642:	439c                	lw	a5,0(a5)
    80005644:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80005646:	16e79163          	bne	a5,a4,800057a8 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    8000564a:	100017b7          	lui	a5,0x10001
    8000564e:	47d8                	lw	a4,12(a5)
    80005650:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005652:	554d47b7          	lui	a5,0x554d4
    80005656:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    8000565a:	14f71763          	bne	a4,a5,800057a8 <virtio_disk_init+0x1b0>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000565e:	100017b7          	lui	a5,0x10001
    80005662:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005666:	4705                	li	a4,1
    80005668:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000566a:	470d                	li	a4,3
    8000566c:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    8000566e:	10001737          	lui	a4,0x10001
    80005672:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005674:	c7ffe737          	lui	a4,0xc7ffe
    80005678:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47fda3bf>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    8000567c:	8ef9                	and	a3,a3,a4
    8000567e:	10001737          	lui	a4,0x10001
    80005682:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005684:	472d                	li	a4,11
    80005686:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005688:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    8000568c:	439c                	lw	a5,0(a5)
    8000568e:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005692:	8ba1                	andi	a5,a5,8
    80005694:	12078063          	beqz	a5,800057b4 <virtio_disk_init+0x1bc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005698:	100017b7          	lui	a5,0x10001
    8000569c:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    800056a0:	100017b7          	lui	a5,0x10001
    800056a4:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    800056a8:	439c                	lw	a5,0(a5)
    800056aa:	2781                	sext.w	a5,a5
    800056ac:	10079a63          	bnez	a5,800057c0 <virtio_disk_init+0x1c8>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    800056b0:	100017b7          	lui	a5,0x10001
    800056b4:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    800056b8:	439c                	lw	a5,0(a5)
    800056ba:	2781                	sext.w	a5,a5
  if(max == 0)
    800056bc:	10078863          	beqz	a5,800057cc <virtio_disk_init+0x1d4>
  if(max < NUM)
    800056c0:	471d                	li	a4,7
    800056c2:	10f77b63          	bgeu	a4,a5,800057d8 <virtio_disk_init+0x1e0>
  disk.desc = kalloc();
    800056c6:	c38fb0ef          	jal	80000afe <kalloc>
    800056ca:	0001f497          	auipc	s1,0x1f
    800056ce:	b9648493          	addi	s1,s1,-1130 # 80024260 <disk>
    800056d2:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    800056d4:	c2afb0ef          	jal	80000afe <kalloc>
    800056d8:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    800056da:	c24fb0ef          	jal	80000afe <kalloc>
    800056de:	87aa                	mv	a5,a0
    800056e0:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    800056e2:	6088                	ld	a0,0(s1)
    800056e4:	10050063          	beqz	a0,800057e4 <virtio_disk_init+0x1ec>
    800056e8:	0001f717          	auipc	a4,0x1f
    800056ec:	b8073703          	ld	a4,-1152(a4) # 80024268 <disk+0x8>
    800056f0:	0e070a63          	beqz	a4,800057e4 <virtio_disk_init+0x1ec>
    800056f4:	0e078863          	beqz	a5,800057e4 <virtio_disk_init+0x1ec>
  memset(disk.desc, 0, PGSIZE);
    800056f8:	6605                	lui	a2,0x1
    800056fa:	4581                	li	a1,0
    800056fc:	da6fb0ef          	jal	80000ca2 <memset>
  memset(disk.avail, 0, PGSIZE);
    80005700:	0001f497          	auipc	s1,0x1f
    80005704:	b6048493          	addi	s1,s1,-1184 # 80024260 <disk>
    80005708:	6605                	lui	a2,0x1
    8000570a:	4581                	li	a1,0
    8000570c:	6488                	ld	a0,8(s1)
    8000570e:	d94fb0ef          	jal	80000ca2 <memset>
  memset(disk.used, 0, PGSIZE);
    80005712:	6605                	lui	a2,0x1
    80005714:	4581                	li	a1,0
    80005716:	6888                	ld	a0,16(s1)
    80005718:	d8afb0ef          	jal	80000ca2 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    8000571c:	100017b7          	lui	a5,0x10001
    80005720:	4721                	li	a4,8
    80005722:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005724:	4098                	lw	a4,0(s1)
    80005726:	100017b7          	lui	a5,0x10001
    8000572a:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    8000572e:	40d8                	lw	a4,4(s1)
    80005730:	100017b7          	lui	a5,0x10001
    80005734:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005738:	649c                	ld	a5,8(s1)
    8000573a:	0007869b          	sext.w	a3,a5
    8000573e:	10001737          	lui	a4,0x10001
    80005742:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005746:	9781                	srai	a5,a5,0x20
    80005748:	10001737          	lui	a4,0x10001
    8000574c:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005750:	689c                	ld	a5,16(s1)
    80005752:	0007869b          	sext.w	a3,a5
    80005756:	10001737          	lui	a4,0x10001
    8000575a:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    8000575e:	9781                	srai	a5,a5,0x20
    80005760:	10001737          	lui	a4,0x10001
    80005764:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005768:	10001737          	lui	a4,0x10001
    8000576c:	4785                	li	a5,1
    8000576e:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005770:	00f48c23          	sb	a5,24(s1)
    80005774:	00f48ca3          	sb	a5,25(s1)
    80005778:	00f48d23          	sb	a5,26(s1)
    8000577c:	00f48da3          	sb	a5,27(s1)
    80005780:	00f48e23          	sb	a5,28(s1)
    80005784:	00f48ea3          	sb	a5,29(s1)
    80005788:	00f48f23          	sb	a5,30(s1)
    8000578c:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005790:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005794:	100017b7          	lui	a5,0x10001
    80005798:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    8000579c:	60e2                	ld	ra,24(sp)
    8000579e:	6442                	ld	s0,16(sp)
    800057a0:	64a2                	ld	s1,8(sp)
    800057a2:	6902                	ld	s2,0(sp)
    800057a4:	6105                	addi	sp,sp,32
    800057a6:	8082                	ret
    panic("could not find virtio disk");
    800057a8:	00002517          	auipc	a0,0x2
    800057ac:	ed050513          	addi	a0,a0,-304 # 80007678 <etext+0x678>
    800057b0:	830fb0ef          	jal	800007e0 <panic>
    panic("virtio disk FEATURES_OK unset");
    800057b4:	00002517          	auipc	a0,0x2
    800057b8:	ee450513          	addi	a0,a0,-284 # 80007698 <etext+0x698>
    800057bc:	824fb0ef          	jal	800007e0 <panic>
    panic("virtio disk should not be ready");
    800057c0:	00002517          	auipc	a0,0x2
    800057c4:	ef850513          	addi	a0,a0,-264 # 800076b8 <etext+0x6b8>
    800057c8:	818fb0ef          	jal	800007e0 <panic>
    panic("virtio disk has no queue 0");
    800057cc:	00002517          	auipc	a0,0x2
    800057d0:	f0c50513          	addi	a0,a0,-244 # 800076d8 <etext+0x6d8>
    800057d4:	80cfb0ef          	jal	800007e0 <panic>
    panic("virtio disk max queue too short");
    800057d8:	00002517          	auipc	a0,0x2
    800057dc:	f2050513          	addi	a0,a0,-224 # 800076f8 <etext+0x6f8>
    800057e0:	800fb0ef          	jal	800007e0 <panic>
    panic("virtio disk kalloc");
    800057e4:	00002517          	auipc	a0,0x2
    800057e8:	f3450513          	addi	a0,a0,-204 # 80007718 <etext+0x718>
    800057ec:	ff5fa0ef          	jal	800007e0 <panic>

00000000800057f0 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    800057f0:	7159                	addi	sp,sp,-112
    800057f2:	f486                	sd	ra,104(sp)
    800057f4:	f0a2                	sd	s0,96(sp)
    800057f6:	eca6                	sd	s1,88(sp)
    800057f8:	e8ca                	sd	s2,80(sp)
    800057fa:	e4ce                	sd	s3,72(sp)
    800057fc:	e0d2                	sd	s4,64(sp)
    800057fe:	fc56                	sd	s5,56(sp)
    80005800:	f85a                	sd	s6,48(sp)
    80005802:	f45e                	sd	s7,40(sp)
    80005804:	f062                	sd	s8,32(sp)
    80005806:	ec66                	sd	s9,24(sp)
    80005808:	1880                	addi	s0,sp,112
    8000580a:	8a2a                	mv	s4,a0
    8000580c:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    8000580e:	00c52c83          	lw	s9,12(a0)
    80005812:	001c9c9b          	slliw	s9,s9,0x1
    80005816:	1c82                	slli	s9,s9,0x20
    80005818:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    8000581c:	0001f517          	auipc	a0,0x1f
    80005820:	b6c50513          	addi	a0,a0,-1172 # 80024388 <disk+0x128>
    80005824:	baafb0ef          	jal	80000bce <acquire>
  for(int i = 0; i < 3; i++){
    80005828:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    8000582a:	44a1                	li	s1,8
      disk.free[i] = 0;
    8000582c:	0001fb17          	auipc	s6,0x1f
    80005830:	a34b0b13          	addi	s6,s6,-1484 # 80024260 <disk>
  for(int i = 0; i < 3; i++){
    80005834:	4a8d                	li	s5,3
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80005836:	0001fc17          	auipc	s8,0x1f
    8000583a:	b52c0c13          	addi	s8,s8,-1198 # 80024388 <disk+0x128>
    8000583e:	a8b9                	j	8000589c <virtio_disk_rw+0xac>
      disk.free[i] = 0;
    80005840:	00fb0733          	add	a4,s6,a5
    80005844:	00070c23          	sb	zero,24(a4) # 10001018 <_entry-0x6fffefe8>
    idx[i] = alloc_desc();
    80005848:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    8000584a:	0207c563          	bltz	a5,80005874 <virtio_disk_rw+0x84>
  for(int i = 0; i < 3; i++){
    8000584e:	2905                	addiw	s2,s2,1
    80005850:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005852:	05590963          	beq	s2,s5,800058a4 <virtio_disk_rw+0xb4>
    idx[i] = alloc_desc();
    80005856:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    80005858:	0001f717          	auipc	a4,0x1f
    8000585c:	a0870713          	addi	a4,a4,-1528 # 80024260 <disk>
    80005860:	87ce                	mv	a5,s3
    if(disk.free[i]){
    80005862:	01874683          	lbu	a3,24(a4)
    80005866:	fee9                	bnez	a3,80005840 <virtio_disk_rw+0x50>
  for(int i = 0; i < NUM; i++){
    80005868:	2785                	addiw	a5,a5,1
    8000586a:	0705                	addi	a4,a4,1
    8000586c:	fe979be3          	bne	a5,s1,80005862 <virtio_disk_rw+0x72>
    idx[i] = alloc_desc();
    80005870:	57fd                	li	a5,-1
    80005872:	c19c                	sw	a5,0(a1)
      for(int j = 0; j < i; j++)
    80005874:	01205d63          	blez	s2,8000588e <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005878:	f9042503          	lw	a0,-112(s0)
    8000587c:	d07ff0ef          	jal	80005582 <free_desc>
      for(int j = 0; j < i; j++)
    80005880:	4785                	li	a5,1
    80005882:	0127d663          	bge	a5,s2,8000588e <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005886:	f9442503          	lw	a0,-108(s0)
    8000588a:	cf9ff0ef          	jal	80005582 <free_desc>
    sleep(&disk.free[0], &disk.vdisk_lock);
    8000588e:	85e2                	mv	a1,s8
    80005890:	0001f517          	auipc	a0,0x1f
    80005894:	9e850513          	addi	a0,a0,-1560 # 80024278 <disk+0x18>
    80005898:	ec2fc0ef          	jal	80001f5a <sleep>
  for(int i = 0; i < 3; i++){
    8000589c:	f9040613          	addi	a2,s0,-112
    800058a0:	894e                	mv	s2,s3
    800058a2:	bf55                	j	80005856 <virtio_disk_rw+0x66>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800058a4:	f9042503          	lw	a0,-112(s0)
    800058a8:	00451693          	slli	a3,a0,0x4

  if(write)
    800058ac:	0001f797          	auipc	a5,0x1f
    800058b0:	9b478793          	addi	a5,a5,-1612 # 80024260 <disk>
    800058b4:	00a50713          	addi	a4,a0,10
    800058b8:	0712                	slli	a4,a4,0x4
    800058ba:	973e                	add	a4,a4,a5
    800058bc:	01703633          	snez	a2,s7
    800058c0:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    800058c2:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    800058c6:	01973823          	sd	s9,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    800058ca:	6398                	ld	a4,0(a5)
    800058cc:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800058ce:	0a868613          	addi	a2,a3,168
    800058d2:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    800058d4:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    800058d6:	6390                	ld	a2,0(a5)
    800058d8:	00d605b3          	add	a1,a2,a3
    800058dc:	4741                	li	a4,16
    800058de:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800058e0:	4805                	li	a6,1
    800058e2:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    800058e6:	f9442703          	lw	a4,-108(s0)
    800058ea:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64) b->data;
    800058ee:	0712                	slli	a4,a4,0x4
    800058f0:	963a                	add	a2,a2,a4
    800058f2:	058a0593          	addi	a1,s4,88
    800058f6:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    800058f8:	0007b883          	ld	a7,0(a5)
    800058fc:	9746                	add	a4,a4,a7
    800058fe:	40000613          	li	a2,1024
    80005902:	c710                	sw	a2,8(a4)
  if(write)
    80005904:	001bb613          	seqz	a2,s7
    80005908:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    8000590c:	00166613          	ori	a2,a2,1
    80005910:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005914:	f9842583          	lw	a1,-104(s0)
    80005918:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    8000591c:	00250613          	addi	a2,a0,2
    80005920:	0612                	slli	a2,a2,0x4
    80005922:	963e                	add	a2,a2,a5
    80005924:	577d                	li	a4,-1
    80005926:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    8000592a:	0592                	slli	a1,a1,0x4
    8000592c:	98ae                	add	a7,a7,a1
    8000592e:	03068713          	addi	a4,a3,48
    80005932:	973e                	add	a4,a4,a5
    80005934:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005938:	6398                	ld	a4,0(a5)
    8000593a:	972e                	add	a4,a4,a1
    8000593c:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005940:	4689                	li	a3,2
    80005942:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005946:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    8000594a:	010a2223          	sw	a6,4(s4)
  disk.info[idx[0]].b = b;
    8000594e:	01463423          	sd	s4,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005952:	6794                	ld	a3,8(a5)
    80005954:	0026d703          	lhu	a4,2(a3)
    80005958:	8b1d                	andi	a4,a4,7
    8000595a:	0706                	slli	a4,a4,0x1
    8000595c:	96ba                	add	a3,a3,a4
    8000595e:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80005962:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005966:	6798                	ld	a4,8(a5)
    80005968:	00275783          	lhu	a5,2(a4)
    8000596c:	2785                	addiw	a5,a5,1
    8000596e:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80005972:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005976:	100017b7          	lui	a5,0x10001
    8000597a:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    8000597e:	004a2783          	lw	a5,4(s4)
    sleep(b, &disk.vdisk_lock);
    80005982:	0001f917          	auipc	s2,0x1f
    80005986:	a0690913          	addi	s2,s2,-1530 # 80024388 <disk+0x128>
  while(b->disk == 1) {
    8000598a:	4485                	li	s1,1
    8000598c:	01079a63          	bne	a5,a6,800059a0 <virtio_disk_rw+0x1b0>
    sleep(b, &disk.vdisk_lock);
    80005990:	85ca                	mv	a1,s2
    80005992:	8552                	mv	a0,s4
    80005994:	dc6fc0ef          	jal	80001f5a <sleep>
  while(b->disk == 1) {
    80005998:	004a2783          	lw	a5,4(s4)
    8000599c:	fe978ae3          	beq	a5,s1,80005990 <virtio_disk_rw+0x1a0>
  }

  disk.info[idx[0]].b = 0;
    800059a0:	f9042903          	lw	s2,-112(s0)
    800059a4:	00290713          	addi	a4,s2,2
    800059a8:	0712                	slli	a4,a4,0x4
    800059aa:	0001f797          	auipc	a5,0x1f
    800059ae:	8b678793          	addi	a5,a5,-1866 # 80024260 <disk>
    800059b2:	97ba                	add	a5,a5,a4
    800059b4:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    800059b8:	0001f997          	auipc	s3,0x1f
    800059bc:	8a898993          	addi	s3,s3,-1880 # 80024260 <disk>
    800059c0:	00491713          	slli	a4,s2,0x4
    800059c4:	0009b783          	ld	a5,0(s3)
    800059c8:	97ba                	add	a5,a5,a4
    800059ca:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    800059ce:	854a                	mv	a0,s2
    800059d0:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    800059d4:	bafff0ef          	jal	80005582 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    800059d8:	8885                	andi	s1,s1,1
    800059da:	f0fd                	bnez	s1,800059c0 <virtio_disk_rw+0x1d0>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    800059dc:	0001f517          	auipc	a0,0x1f
    800059e0:	9ac50513          	addi	a0,a0,-1620 # 80024388 <disk+0x128>
    800059e4:	a82fb0ef          	jal	80000c66 <release>
}
    800059e8:	70a6                	ld	ra,104(sp)
    800059ea:	7406                	ld	s0,96(sp)
    800059ec:	64e6                	ld	s1,88(sp)
    800059ee:	6946                	ld	s2,80(sp)
    800059f0:	69a6                	ld	s3,72(sp)
    800059f2:	6a06                	ld	s4,64(sp)
    800059f4:	7ae2                	ld	s5,56(sp)
    800059f6:	7b42                	ld	s6,48(sp)
    800059f8:	7ba2                	ld	s7,40(sp)
    800059fa:	7c02                	ld	s8,32(sp)
    800059fc:	6ce2                	ld	s9,24(sp)
    800059fe:	6165                	addi	sp,sp,112
    80005a00:	8082                	ret

0000000080005a02 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005a02:	1101                	addi	sp,sp,-32
    80005a04:	ec06                	sd	ra,24(sp)
    80005a06:	e822                	sd	s0,16(sp)
    80005a08:	e426                	sd	s1,8(sp)
    80005a0a:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005a0c:	0001f497          	auipc	s1,0x1f
    80005a10:	85448493          	addi	s1,s1,-1964 # 80024260 <disk>
    80005a14:	0001f517          	auipc	a0,0x1f
    80005a18:	97450513          	addi	a0,a0,-1676 # 80024388 <disk+0x128>
    80005a1c:	9b2fb0ef          	jal	80000bce <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005a20:	100017b7          	lui	a5,0x10001
    80005a24:	53b8                	lw	a4,96(a5)
    80005a26:	8b0d                	andi	a4,a4,3
    80005a28:	100017b7          	lui	a5,0x10001
    80005a2c:	d3f8                	sw	a4,100(a5)

  __sync_synchronize();
    80005a2e:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80005a32:	689c                	ld	a5,16(s1)
    80005a34:	0204d703          	lhu	a4,32(s1)
    80005a38:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005a3c:	04f70663          	beq	a4,a5,80005a88 <virtio_disk_intr+0x86>
    __sync_synchronize();
    80005a40:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005a44:	6898                	ld	a4,16(s1)
    80005a46:	0204d783          	lhu	a5,32(s1)
    80005a4a:	8b9d                	andi	a5,a5,7
    80005a4c:	078e                	slli	a5,a5,0x3
    80005a4e:	97ba                	add	a5,a5,a4
    80005a50:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80005a52:	00278713          	addi	a4,a5,2
    80005a56:	0712                	slli	a4,a4,0x4
    80005a58:	9726                	add	a4,a4,s1
    80005a5a:	01074703          	lbu	a4,16(a4)
    80005a5e:	e321                	bnez	a4,80005a9e <virtio_disk_intr+0x9c>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005a60:	0789                	addi	a5,a5,2
    80005a62:	0792                	slli	a5,a5,0x4
    80005a64:	97a6                	add	a5,a5,s1
    80005a66:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80005a68:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005a6c:	d3afc0ef          	jal	80001fa6 <wakeup>

    disk.used_idx += 1;
    80005a70:	0204d783          	lhu	a5,32(s1)
    80005a74:	2785                	addiw	a5,a5,1
    80005a76:	17c2                	slli	a5,a5,0x30
    80005a78:	93c1                	srli	a5,a5,0x30
    80005a7a:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80005a7e:	6898                	ld	a4,16(s1)
    80005a80:	00275703          	lhu	a4,2(a4)
    80005a84:	faf71ee3          	bne	a4,a5,80005a40 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005a88:	0001f517          	auipc	a0,0x1f
    80005a8c:	90050513          	addi	a0,a0,-1792 # 80024388 <disk+0x128>
    80005a90:	9d6fb0ef          	jal	80000c66 <release>
}
    80005a94:	60e2                	ld	ra,24(sp)
    80005a96:	6442                	ld	s0,16(sp)
    80005a98:	64a2                	ld	s1,8(sp)
    80005a9a:	6105                	addi	sp,sp,32
    80005a9c:	8082                	ret
      panic("virtio_disk_intr status");
    80005a9e:	00002517          	auipc	a0,0x2
    80005aa2:	c9250513          	addi	a0,a0,-878 # 80007730 <etext+0x730>
    80005aa6:	d3bfa0ef          	jal	800007e0 <panic>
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
