
user/_readcount:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
#include "kernel/fcntl.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
   0:	7175                	addi	sp,sp,-144
   2:	e506                	sd	ra,136(sp)
   4:	e122                	sd	s0,128(sp)
   6:	fca6                	sd	s1,120(sp)
   8:	f8ca                	sd	s2,112(sp)
   a:	0900                	addi	s0,sp,144
  int fd;
  char buf[100];
  int initial_count, final_count;
  
  // Get initial read count
  initial_count = getreadcount();
   c:	478000ef          	jal	484 <getreadcount>
  10:	892a                	mv	s2,a0
  printf("Initial read count: %d\n", initial_count);
  12:	85aa                	mv	a1,a0
  14:	00001517          	auipc	a0,0x1
  18:	9ac50513          	addi	a0,a0,-1620 # 9c0 <malloc+0xf8>
  1c:	7f8000ef          	jal	814 <printf>
  
  // Create a test file with some content
  fd = open("test_file.txt", O_CREATE | O_WRONLY);
  20:	20100593          	li	a1,513
  24:	00001517          	auipc	a0,0x1
  28:	9b450513          	addi	a0,a0,-1612 # 9d8 <malloc+0x110>
  2c:	3f8000ef          	jal	424 <open>
  30:	84aa                	mv	s1,a0
  if(fd < 0) {
  32:	f7840693          	addi	a3,s0,-136
    printf("Error: cannot create test file\n");
    exit(1);
  }
  
  // Write exactly 100 bytes to the file
  for(int i = 0; i < 100; i++) {
  36:	4781                	li	a5,0
    buf[i] = 'A' + (i % 26);  // Fill with A-Z pattern
  38:	45e9                	li	a1,26
  for(int i = 0; i < 100; i++) {
  3a:	06400613          	li	a2,100
  if(fd < 0) {
  3e:	04054363          	bltz	a0,84 <main+0x84>
    buf[i] = 'A' + (i % 26);  // Fill with A-Z pattern
  42:	02b7e73b          	remw	a4,a5,a1
  46:	0417071b          	addiw	a4,a4,65
  4a:	00e68023          	sb	a4,0(a3)
  for(int i = 0; i < 100; i++) {
  4e:	2785                	addiw	a5,a5,1
  50:	0685                	addi	a3,a3,1
  52:	fec798e3          	bne	a5,a2,42 <main+0x42>
  }
  
  if(write(fd, buf, 100) != 100) {
  56:	06400613          	li	a2,100
  5a:	f7840593          	addi	a1,s0,-136
  5e:	8526                	mv	a0,s1
  60:	3a4000ef          	jal	404 <write>
  64:	06400793          	li	a5,100
  68:	02f50763          	beq	a0,a5,96 <main+0x96>
    printf("Error: cannot write to test file\n");
  6c:	00001517          	auipc	a0,0x1
  70:	9a450513          	addi	a0,a0,-1628 # a10 <malloc+0x148>
  74:	7a0000ef          	jal	814 <printf>
    close(fd);
  78:	8526                	mv	a0,s1
  7a:	392000ef          	jal	40c <close>
    exit(1);
  7e:	4505                	li	a0,1
  80:	364000ef          	jal	3e4 <exit>
    printf("Error: cannot create test file\n");
  84:	00001517          	auipc	a0,0x1
  88:	96c50513          	addi	a0,a0,-1684 # 9f0 <malloc+0x128>
  8c:	788000ef          	jal	814 <printf>
    exit(1);
  90:	4505                	li	a0,1
  92:	352000ef          	jal	3e4 <exit>
  }
  close(fd);
  96:	8526                	mv	a0,s1
  98:	374000ef          	jal	40c <close>
  
  // Read 100 bytes from the file
  fd = open("test_file.txt", O_RDONLY);
  9c:	4581                	li	a1,0
  9e:	00001517          	auipc	a0,0x1
  a2:	93a50513          	addi	a0,a0,-1734 # 9d8 <malloc+0x110>
  a6:	37e000ef          	jal	424 <open>
  aa:	84aa                	mv	s1,a0
  if(fd < 0) {
  ac:	02054863          	bltz	a0,dc <main+0xdc>
    printf("Error: cannot open test file for reading\n");
    exit(1);
  }
  
  if(read(fd, buf, 100) != 100) {
  b0:	06400613          	li	a2,100
  b4:	f7840593          	addi	a1,s0,-136
  b8:	344000ef          	jal	3fc <read>
  bc:	06400793          	li	a5,100
  c0:	02f50763          	beq	a0,a5,ee <main+0xee>
    printf("Error: cannot read from test file\n");
  c4:	00001517          	auipc	a0,0x1
  c8:	9a450513          	addi	a0,a0,-1628 # a68 <malloc+0x1a0>
  cc:	748000ef          	jal	814 <printf>
    close(fd);
  d0:	8526                	mv	a0,s1
  d2:	33a000ef          	jal	40c <close>
    exit(1);
  d6:	4505                	li	a0,1
  d8:	30c000ef          	jal	3e4 <exit>
    printf("Error: cannot open test file for reading\n");
  dc:	00001517          	auipc	a0,0x1
  e0:	95c50513          	addi	a0,a0,-1700 # a38 <malloc+0x170>
  e4:	730000ef          	jal	814 <printf>
    exit(1);
  e8:	4505                	li	a0,1
  ea:	2fa000ef          	jal	3e4 <exit>
  }
  close(fd);
  ee:	8526                	mv	a0,s1
  f0:	31c000ef          	jal	40c <close>
  
  // Get final read count
  final_count = getreadcount();
  f4:	390000ef          	jal	484 <getreadcount>
  f8:	84aa                	mv	s1,a0
  printf("Final read count: %d\n", final_count);
  fa:	85aa                	mv	a1,a0
  fc:	00001517          	auipc	a0,0x1
 100:	99450513          	addi	a0,a0,-1644 # a90 <malloc+0x1c8>
 104:	710000ef          	jal	814 <printf>
  
  // Verify the increase
  int increase = final_count - initial_count;
 108:	412484bb          	subw	s1,s1,s2
  printf("Read count increased by: %d bytes\n", increase);
 10c:	85a6                	mv	a1,s1
 10e:	00001517          	auipc	a0,0x1
 112:	99a50513          	addi	a0,a0,-1638 # aa8 <malloc+0x1e0>
 116:	6fe000ef          	jal	814 <printf>
  
  if(increase >= 100) {
 11a:	06300793          	li	a5,99
 11e:	0297d163          	bge	a5,s1,140 <main+0x140>
    printf("SUCCESS: Read count increased by at least 100 bytes as expected\n");
 122:	00001517          	auipc	a0,0x1
 126:	9ae50513          	addi	a0,a0,-1618 # ad0 <malloc+0x208>
 12a:	6ea000ef          	jal	814 <printf>
  } else {
    printf("FAILURE: Read count increased by only %d bytes, expected at least 100\n", increase);
  }
  
  // Clean up
  unlink("test_file.txt");
 12e:	00001517          	auipc	a0,0x1
 132:	8aa50513          	addi	a0,a0,-1878 # 9d8 <malloc+0x110>
 136:	2fe000ef          	jal	434 <unlink>
  
  exit(0);
 13a:	4501                	li	a0,0
 13c:	2a8000ef          	jal	3e4 <exit>
    printf("FAILURE: Read count increased by only %d bytes, expected at least 100\n", increase);
 140:	85a6                	mv	a1,s1
 142:	00001517          	auipc	a0,0x1
 146:	9d650513          	addi	a0,a0,-1578 # b18 <malloc+0x250>
 14a:	6ca000ef          	jal	814 <printf>
 14e:	b7c5                	j	12e <main+0x12e>

0000000000000150 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 150:	1141                	addi	sp,sp,-16
 152:	e406                	sd	ra,8(sp)
 154:	e022                	sd	s0,0(sp)
 156:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 158:	ea9ff0ef          	jal	0 <main>
  exit(r);
 15c:	288000ef          	jal	3e4 <exit>

0000000000000160 <strcpy>:
}

char*
strcpy(char *s, const char *t)
{
 160:	1141                	addi	sp,sp,-16
 162:	e422                	sd	s0,8(sp)
 164:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 166:	87aa                	mv	a5,a0
 168:	0585                	addi	a1,a1,1
 16a:	0785                	addi	a5,a5,1
 16c:	fff5c703          	lbu	a4,-1(a1)
 170:	fee78fa3          	sb	a4,-1(a5)
 174:	fb75                	bnez	a4,168 <strcpy+0x8>
    ;
  return os;
}
 176:	6422                	ld	s0,8(sp)
 178:	0141                	addi	sp,sp,16
 17a:	8082                	ret

000000000000017c <strcmp>:

int
strcmp(const char *p, const char *q)
{
 17c:	1141                	addi	sp,sp,-16
 17e:	e422                	sd	s0,8(sp)
 180:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 182:	00054783          	lbu	a5,0(a0)
 186:	cb91                	beqz	a5,19a <strcmp+0x1e>
 188:	0005c703          	lbu	a4,0(a1)
 18c:	00f71763          	bne	a4,a5,19a <strcmp+0x1e>
    p++, q++;
 190:	0505                	addi	a0,a0,1
 192:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 194:	00054783          	lbu	a5,0(a0)
 198:	fbe5                	bnez	a5,188 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 19a:	0005c503          	lbu	a0,0(a1)
}
 19e:	40a7853b          	subw	a0,a5,a0
 1a2:	6422                	ld	s0,8(sp)
 1a4:	0141                	addi	sp,sp,16
 1a6:	8082                	ret

00000000000001a8 <strlen>:

uint
strlen(const char *s)
{
 1a8:	1141                	addi	sp,sp,-16
 1aa:	e422                	sd	s0,8(sp)
 1ac:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 1ae:	00054783          	lbu	a5,0(a0)
 1b2:	cf91                	beqz	a5,1ce <strlen+0x26>
 1b4:	0505                	addi	a0,a0,1
 1b6:	87aa                	mv	a5,a0
 1b8:	86be                	mv	a3,a5
 1ba:	0785                	addi	a5,a5,1
 1bc:	fff7c703          	lbu	a4,-1(a5)
 1c0:	ff65                	bnez	a4,1b8 <strlen+0x10>
 1c2:	40a6853b          	subw	a0,a3,a0
 1c6:	2505                	addiw	a0,a0,1
    ;
  return n;
}
 1c8:	6422                	ld	s0,8(sp)
 1ca:	0141                	addi	sp,sp,16
 1cc:	8082                	ret
  for(n = 0; s[n]; n++)
 1ce:	4501                	li	a0,0
 1d0:	bfe5                	j	1c8 <strlen+0x20>

00000000000001d2 <memset>:

void*
memset(void *dst, int c, uint n)
{
 1d2:	1141                	addi	sp,sp,-16
 1d4:	e422                	sd	s0,8(sp)
 1d6:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 1d8:	ca19                	beqz	a2,1ee <memset+0x1c>
 1da:	87aa                	mv	a5,a0
 1dc:	1602                	slli	a2,a2,0x20
 1de:	9201                	srli	a2,a2,0x20
 1e0:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 1e4:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 1e8:	0785                	addi	a5,a5,1
 1ea:	fee79de3          	bne	a5,a4,1e4 <memset+0x12>
  }
  return dst;
}
 1ee:	6422                	ld	s0,8(sp)
 1f0:	0141                	addi	sp,sp,16
 1f2:	8082                	ret

00000000000001f4 <strchr>:

char*
strchr(const char *s, char c)
{
 1f4:	1141                	addi	sp,sp,-16
 1f6:	e422                	sd	s0,8(sp)
 1f8:	0800                	addi	s0,sp,16
  for(; *s; s++)
 1fa:	00054783          	lbu	a5,0(a0)
 1fe:	cb99                	beqz	a5,214 <strchr+0x20>
    if(*s == c)
 200:	00f58763          	beq	a1,a5,20e <strchr+0x1a>
  for(; *s; s++)
 204:	0505                	addi	a0,a0,1
 206:	00054783          	lbu	a5,0(a0)
 20a:	fbfd                	bnez	a5,200 <strchr+0xc>
      return (char*)s;
  return 0;
 20c:	4501                	li	a0,0
}
 20e:	6422                	ld	s0,8(sp)
 210:	0141                	addi	sp,sp,16
 212:	8082                	ret
  return 0;
 214:	4501                	li	a0,0
 216:	bfe5                	j	20e <strchr+0x1a>

0000000000000218 <gets>:

char*
gets(char *buf, int max)
{
 218:	711d                	addi	sp,sp,-96
 21a:	ec86                	sd	ra,88(sp)
 21c:	e8a2                	sd	s0,80(sp)
 21e:	e4a6                	sd	s1,72(sp)
 220:	e0ca                	sd	s2,64(sp)
 222:	fc4e                	sd	s3,56(sp)
 224:	f852                	sd	s4,48(sp)
 226:	f456                	sd	s5,40(sp)
 228:	f05a                	sd	s6,32(sp)
 22a:	ec5e                	sd	s7,24(sp)
 22c:	1080                	addi	s0,sp,96
 22e:	8baa                	mv	s7,a0
 230:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 232:	892a                	mv	s2,a0
 234:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 236:	4aa9                	li	s5,10
 238:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 23a:	89a6                	mv	s3,s1
 23c:	2485                	addiw	s1,s1,1
 23e:	0344d663          	bge	s1,s4,26a <gets+0x52>
    cc = read(0, &c, 1);
 242:	4605                	li	a2,1
 244:	faf40593          	addi	a1,s0,-81
 248:	4501                	li	a0,0
 24a:	1b2000ef          	jal	3fc <read>
    if(cc < 1)
 24e:	00a05e63          	blez	a0,26a <gets+0x52>
    buf[i++] = c;
 252:	faf44783          	lbu	a5,-81(s0)
 256:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 25a:	01578763          	beq	a5,s5,268 <gets+0x50>
 25e:	0905                	addi	s2,s2,1
 260:	fd679de3          	bne	a5,s6,23a <gets+0x22>
    buf[i++] = c;
 264:	89a6                	mv	s3,s1
 266:	a011                	j	26a <gets+0x52>
 268:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 26a:	99de                	add	s3,s3,s7
 26c:	00098023          	sb	zero,0(s3)
  return buf;
}
 270:	855e                	mv	a0,s7
 272:	60e6                	ld	ra,88(sp)
 274:	6446                	ld	s0,80(sp)
 276:	64a6                	ld	s1,72(sp)
 278:	6906                	ld	s2,64(sp)
 27a:	79e2                	ld	s3,56(sp)
 27c:	7a42                	ld	s4,48(sp)
 27e:	7aa2                	ld	s5,40(sp)
 280:	7b02                	ld	s6,32(sp)
 282:	6be2                	ld	s7,24(sp)
 284:	6125                	addi	sp,sp,96
 286:	8082                	ret

0000000000000288 <stat>:

int
stat(const char *n, struct stat *st)
{
 288:	1101                	addi	sp,sp,-32
 28a:	ec06                	sd	ra,24(sp)
 28c:	e822                	sd	s0,16(sp)
 28e:	e04a                	sd	s2,0(sp)
 290:	1000                	addi	s0,sp,32
 292:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 294:	4581                	li	a1,0
 296:	18e000ef          	jal	424 <open>
  if(fd < 0)
 29a:	02054263          	bltz	a0,2be <stat+0x36>
 29e:	e426                	sd	s1,8(sp)
 2a0:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 2a2:	85ca                	mv	a1,s2
 2a4:	198000ef          	jal	43c <fstat>
 2a8:	892a                	mv	s2,a0
  close(fd);
 2aa:	8526                	mv	a0,s1
 2ac:	160000ef          	jal	40c <close>
  return r;
 2b0:	64a2                	ld	s1,8(sp)
}
 2b2:	854a                	mv	a0,s2
 2b4:	60e2                	ld	ra,24(sp)
 2b6:	6442                	ld	s0,16(sp)
 2b8:	6902                	ld	s2,0(sp)
 2ba:	6105                	addi	sp,sp,32
 2bc:	8082                	ret
    return -1;
 2be:	597d                	li	s2,-1
 2c0:	bfcd                	j	2b2 <stat+0x2a>

00000000000002c2 <atoi>:

int
atoi(const char *s)
{
 2c2:	1141                	addi	sp,sp,-16
 2c4:	e422                	sd	s0,8(sp)
 2c6:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 2c8:	00054683          	lbu	a3,0(a0)
 2cc:	fd06879b          	addiw	a5,a3,-48
 2d0:	0ff7f793          	zext.b	a5,a5
 2d4:	4625                	li	a2,9
 2d6:	02f66863          	bltu	a2,a5,306 <atoi+0x44>
 2da:	872a                	mv	a4,a0
  n = 0;
 2dc:	4501                	li	a0,0
    n = n*10 + *s++ - '0';
 2de:	0705                	addi	a4,a4,1
 2e0:	0025179b          	slliw	a5,a0,0x2
 2e4:	9fa9                	addw	a5,a5,a0
 2e6:	0017979b          	slliw	a5,a5,0x1
 2ea:	9fb5                	addw	a5,a5,a3
 2ec:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 2f0:	00074683          	lbu	a3,0(a4)
 2f4:	fd06879b          	addiw	a5,a3,-48
 2f8:	0ff7f793          	zext.b	a5,a5
 2fc:	fef671e3          	bgeu	a2,a5,2de <atoi+0x1c>
  return n;
}
 300:	6422                	ld	s0,8(sp)
 302:	0141                	addi	sp,sp,16
 304:	8082                	ret
  n = 0;
 306:	4501                	li	a0,0
 308:	bfe5                	j	300 <atoi+0x3e>

000000000000030a <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 30a:	1141                	addi	sp,sp,-16
 30c:	e422                	sd	s0,8(sp)
 30e:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 310:	02b57463          	bgeu	a0,a1,338 <memmove+0x2e>
    while(n-- > 0)
 314:	00c05f63          	blez	a2,332 <memmove+0x28>
 318:	1602                	slli	a2,a2,0x20
 31a:	9201                	srli	a2,a2,0x20
 31c:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 320:	872a                	mv	a4,a0
      *dst++ = *src++;
 322:	0585                	addi	a1,a1,1
 324:	0705                	addi	a4,a4,1
 326:	fff5c683          	lbu	a3,-1(a1)
 32a:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 32e:	fef71ae3          	bne	a4,a5,322 <memmove+0x18>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 332:	6422                	ld	s0,8(sp)
 334:	0141                	addi	sp,sp,16
 336:	8082                	ret
    dst += n;
 338:	00c50733          	add	a4,a0,a2
    src += n;
 33c:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 33e:	fec05ae3          	blez	a2,332 <memmove+0x28>
 342:	fff6079b          	addiw	a5,a2,-1
 346:	1782                	slli	a5,a5,0x20
 348:	9381                	srli	a5,a5,0x20
 34a:	fff7c793          	not	a5,a5
 34e:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 350:	15fd                	addi	a1,a1,-1
 352:	177d                	addi	a4,a4,-1
 354:	0005c683          	lbu	a3,0(a1)
 358:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 35c:	fee79ae3          	bne	a5,a4,350 <memmove+0x46>
 360:	bfc9                	j	332 <memmove+0x28>

0000000000000362 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 362:	1141                	addi	sp,sp,-16
 364:	e422                	sd	s0,8(sp)
 366:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 368:	ca05                	beqz	a2,398 <memcmp+0x36>
 36a:	fff6069b          	addiw	a3,a2,-1
 36e:	1682                	slli	a3,a3,0x20
 370:	9281                	srli	a3,a3,0x20
 372:	0685                	addi	a3,a3,1
 374:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 376:	00054783          	lbu	a5,0(a0)
 37a:	0005c703          	lbu	a4,0(a1)
 37e:	00e79863          	bne	a5,a4,38e <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 382:	0505                	addi	a0,a0,1
    p2++;
 384:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 386:	fed518e3          	bne	a0,a3,376 <memcmp+0x14>
  }
  return 0;
 38a:	4501                	li	a0,0
 38c:	a019                	j	392 <memcmp+0x30>
      return *p1 - *p2;
 38e:	40e7853b          	subw	a0,a5,a4
}
 392:	6422                	ld	s0,8(sp)
 394:	0141                	addi	sp,sp,16
 396:	8082                	ret
  return 0;
 398:	4501                	li	a0,0
 39a:	bfe5                	j	392 <memcmp+0x30>

000000000000039c <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 39c:	1141                	addi	sp,sp,-16
 39e:	e406                	sd	ra,8(sp)
 3a0:	e022                	sd	s0,0(sp)
 3a2:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 3a4:	f67ff0ef          	jal	30a <memmove>
}
 3a8:	60a2                	ld	ra,8(sp)
 3aa:	6402                	ld	s0,0(sp)
 3ac:	0141                	addi	sp,sp,16
 3ae:	8082                	ret

00000000000003b0 <sbrk>:

char *
sbrk(int n) {
 3b0:	1141                	addi	sp,sp,-16
 3b2:	e406                	sd	ra,8(sp)
 3b4:	e022                	sd	s0,0(sp)
 3b6:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 3b8:	4585                	li	a1,1
 3ba:	0b2000ef          	jal	46c <sys_sbrk>
}
 3be:	60a2                	ld	ra,8(sp)
 3c0:	6402                	ld	s0,0(sp)
 3c2:	0141                	addi	sp,sp,16
 3c4:	8082                	ret

00000000000003c6 <sbrklazy>:

char *
sbrklazy(int n) {
 3c6:	1141                	addi	sp,sp,-16
 3c8:	e406                	sd	ra,8(sp)
 3ca:	e022                	sd	s0,0(sp)
 3cc:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 3ce:	4589                	li	a1,2
 3d0:	09c000ef          	jal	46c <sys_sbrk>
}
 3d4:	60a2                	ld	ra,8(sp)
 3d6:	6402                	ld	s0,0(sp)
 3d8:	0141                	addi	sp,sp,16
 3da:	8082                	ret

00000000000003dc <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 3dc:	4885                	li	a7,1
 ecall
 3de:	00000073          	ecall
 ret
 3e2:	8082                	ret

00000000000003e4 <exit>:
.global exit
exit:
 li a7, SYS_exit
 3e4:	4889                	li	a7,2
 ecall
 3e6:	00000073          	ecall
 ret
 3ea:	8082                	ret

00000000000003ec <wait>:
.global wait
wait:
 li a7, SYS_wait
 3ec:	488d                	li	a7,3
 ecall
 3ee:	00000073          	ecall
 ret
 3f2:	8082                	ret

00000000000003f4 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 3f4:	4891                	li	a7,4
 ecall
 3f6:	00000073          	ecall
 ret
 3fa:	8082                	ret

00000000000003fc <read>:
.global read
read:
 li a7, SYS_read
 3fc:	4895                	li	a7,5
 ecall
 3fe:	00000073          	ecall
 ret
 402:	8082                	ret

0000000000000404 <write>:
.global write
write:
 li a7, SYS_write
 404:	48c1                	li	a7,16
 ecall
 406:	00000073          	ecall
 ret
 40a:	8082                	ret

000000000000040c <close>:
.global close
close:
 li a7, SYS_close
 40c:	48d5                	li	a7,21
 ecall
 40e:	00000073          	ecall
 ret
 412:	8082                	ret

0000000000000414 <kill>:
.global kill
kill:
 li a7, SYS_kill
 414:	4899                	li	a7,6
 ecall
 416:	00000073          	ecall
 ret
 41a:	8082                	ret

000000000000041c <exec>:
.global exec
exec:
 li a7, SYS_exec
 41c:	489d                	li	a7,7
 ecall
 41e:	00000073          	ecall
 ret
 422:	8082                	ret

0000000000000424 <open>:
.global open
open:
 li a7, SYS_open
 424:	48bd                	li	a7,15
 ecall
 426:	00000073          	ecall
 ret
 42a:	8082                	ret

000000000000042c <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 42c:	48c5                	li	a7,17
 ecall
 42e:	00000073          	ecall
 ret
 432:	8082                	ret

0000000000000434 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 434:	48c9                	li	a7,18
 ecall
 436:	00000073          	ecall
 ret
 43a:	8082                	ret

000000000000043c <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 43c:	48a1                	li	a7,8
 ecall
 43e:	00000073          	ecall
 ret
 442:	8082                	ret

0000000000000444 <link>:
.global link
link:
 li a7, SYS_link
 444:	48cd                	li	a7,19
 ecall
 446:	00000073          	ecall
 ret
 44a:	8082                	ret

000000000000044c <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 44c:	48d1                	li	a7,20
 ecall
 44e:	00000073          	ecall
 ret
 452:	8082                	ret

0000000000000454 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 454:	48a5                	li	a7,9
 ecall
 456:	00000073          	ecall
 ret
 45a:	8082                	ret

000000000000045c <dup>:
.global dup
dup:
 li a7, SYS_dup
 45c:	48a9                	li	a7,10
 ecall
 45e:	00000073          	ecall
 ret
 462:	8082                	ret

0000000000000464 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 464:	48ad                	li	a7,11
 ecall
 466:	00000073          	ecall
 ret
 46a:	8082                	ret

000000000000046c <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 46c:	48b1                	li	a7,12
 ecall
 46e:	00000073          	ecall
 ret
 472:	8082                	ret

0000000000000474 <pause>:
.global pause
pause:
 li a7, SYS_pause
 474:	48b5                	li	a7,13
 ecall
 476:	00000073          	ecall
 ret
 47a:	8082                	ret

000000000000047c <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 47c:	48b9                	li	a7,14
 ecall
 47e:	00000073          	ecall
 ret
 482:	8082                	ret

0000000000000484 <getreadcount>:
.global getreadcount
getreadcount:
 li a7, SYS_getreadcount
 484:	48d9                	li	a7,22
 ecall
 486:	00000073          	ecall
 ret
 48a:	8082                	ret

000000000000048c <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 48c:	1101                	addi	sp,sp,-32
 48e:	ec06                	sd	ra,24(sp)
 490:	e822                	sd	s0,16(sp)
 492:	1000                	addi	s0,sp,32
 494:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 498:	4605                	li	a2,1
 49a:	fef40593          	addi	a1,s0,-17
 49e:	f67ff0ef          	jal	404 <write>
}
 4a2:	60e2                	ld	ra,24(sp)
 4a4:	6442                	ld	s0,16(sp)
 4a6:	6105                	addi	sp,sp,32
 4a8:	8082                	ret

00000000000004aa <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 4aa:	715d                	addi	sp,sp,-80
 4ac:	e486                	sd	ra,72(sp)
 4ae:	e0a2                	sd	s0,64(sp)
 4b0:	f84a                	sd	s2,48(sp)
 4b2:	0880                	addi	s0,sp,80
 4b4:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if(sgn && xx < 0){
 4b6:	c299                	beqz	a3,4bc <printint+0x12>
 4b8:	0805c363          	bltz	a1,53e <printint+0x94>
  neg = 0;
 4bc:	4881                	li	a7,0
 4be:	fb840693          	addi	a3,s0,-72
    x = -xx;
  } else {
    x = xx;
  }

  i = 0;
 4c2:	4781                	li	a5,0
  do{
    buf[i++] = digits[x % base];
 4c4:	00000517          	auipc	a0,0x0
 4c8:	6a450513          	addi	a0,a0,1700 # b68 <digits>
 4cc:	883e                	mv	a6,a5
 4ce:	2785                	addiw	a5,a5,1
 4d0:	02c5f733          	remu	a4,a1,a2
 4d4:	972a                	add	a4,a4,a0
 4d6:	00074703          	lbu	a4,0(a4)
 4da:	00e68023          	sb	a4,0(a3)
  }while((x /= base) != 0);
 4de:	872e                	mv	a4,a1
 4e0:	02c5d5b3          	divu	a1,a1,a2
 4e4:	0685                	addi	a3,a3,1
 4e6:	fec773e3          	bgeu	a4,a2,4cc <printint+0x22>
  if(neg)
 4ea:	00088b63          	beqz	a7,500 <printint+0x56>
    buf[i++] = '-';
 4ee:	fd078793          	addi	a5,a5,-48
 4f2:	97a2                	add	a5,a5,s0
 4f4:	02d00713          	li	a4,45
 4f8:	fee78423          	sb	a4,-24(a5)
 4fc:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
 500:	02f05a63          	blez	a5,534 <printint+0x8a>
 504:	fc26                	sd	s1,56(sp)
 506:	f44e                	sd	s3,40(sp)
 508:	fb840713          	addi	a4,s0,-72
 50c:	00f704b3          	add	s1,a4,a5
 510:	fff70993          	addi	s3,a4,-1
 514:	99be                	add	s3,s3,a5
 516:	37fd                	addiw	a5,a5,-1
 518:	1782                	slli	a5,a5,0x20
 51a:	9381                	srli	a5,a5,0x20
 51c:	40f989b3          	sub	s3,s3,a5
    putc(fd, buf[i]);
 520:	fff4c583          	lbu	a1,-1(s1)
 524:	854a                	mv	a0,s2
 526:	f67ff0ef          	jal	48c <putc>
  while(--i >= 0)
 52a:	14fd                	addi	s1,s1,-1
 52c:	ff349ae3          	bne	s1,s3,520 <printint+0x76>
 530:	74e2                	ld	s1,56(sp)
 532:	79a2                	ld	s3,40(sp)
}
 534:	60a6                	ld	ra,72(sp)
 536:	6406                	ld	s0,64(sp)
 538:	7942                	ld	s2,48(sp)
 53a:	6161                	addi	sp,sp,80
 53c:	8082                	ret
    x = -xx;
 53e:	40b005b3          	neg	a1,a1
    neg = 1;
 542:	4885                	li	a7,1
    x = -xx;
 544:	bfad                	j	4be <printint+0x14>

0000000000000546 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 546:	711d                	addi	sp,sp,-96
 548:	ec86                	sd	ra,88(sp)
 54a:	e8a2                	sd	s0,80(sp)
 54c:	e0ca                	sd	s2,64(sp)
 54e:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 550:	0005c903          	lbu	s2,0(a1)
 554:	28090663          	beqz	s2,7e0 <vprintf+0x29a>
 558:	e4a6                	sd	s1,72(sp)
 55a:	fc4e                	sd	s3,56(sp)
 55c:	f852                	sd	s4,48(sp)
 55e:	f456                	sd	s5,40(sp)
 560:	f05a                	sd	s6,32(sp)
 562:	ec5e                	sd	s7,24(sp)
 564:	e862                	sd	s8,16(sp)
 566:	e466                	sd	s9,8(sp)
 568:	8b2a                	mv	s6,a0
 56a:	8a2e                	mv	s4,a1
 56c:	8bb2                	mv	s7,a2
  state = 0;
 56e:	4981                	li	s3,0
  for(i = 0; fmt[i]; i++){
 570:	4481                	li	s1,0
 572:	4701                	li	a4,0
      if(c0 == '%'){
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if(state == '%'){
 574:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if(c0) c1 = fmt[i+1] & 0xff;
      if(c1) c2 = fmt[i+2] & 0xff;
      if(c0 == 'd'){
 578:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c0 == 'l' && c1 == 'd'){
 57c:	06c00c93          	li	s9,108
 580:	a005                	j	5a0 <vprintf+0x5a>
        putc(fd, c0);
 582:	85ca                	mv	a1,s2
 584:	855a                	mv	a0,s6
 586:	f07ff0ef          	jal	48c <putc>
 58a:	a019                	j	590 <vprintf+0x4a>
    } else if(state == '%'){
 58c:	03598263          	beq	s3,s5,5b0 <vprintf+0x6a>
  for(i = 0; fmt[i]; i++){
 590:	2485                	addiw	s1,s1,1
 592:	8726                	mv	a4,s1
 594:	009a07b3          	add	a5,s4,s1
 598:	0007c903          	lbu	s2,0(a5)
 59c:	22090a63          	beqz	s2,7d0 <vprintf+0x28a>
    c0 = fmt[i] & 0xff;
 5a0:	0009079b          	sext.w	a5,s2
    if(state == 0){
 5a4:	fe0994e3          	bnez	s3,58c <vprintf+0x46>
      if(c0 == '%'){
 5a8:	fd579de3          	bne	a5,s5,582 <vprintf+0x3c>
        state = '%';
 5ac:	89be                	mv	s3,a5
 5ae:	b7cd                	j	590 <vprintf+0x4a>
      if(c0) c1 = fmt[i+1] & 0xff;
 5b0:	00ea06b3          	add	a3,s4,a4
 5b4:	0016c683          	lbu	a3,1(a3)
      c1 = c2 = 0;
 5b8:	8636                	mv	a2,a3
      if(c1) c2 = fmt[i+2] & 0xff;
 5ba:	c681                	beqz	a3,5c2 <vprintf+0x7c>
 5bc:	9752                	add	a4,a4,s4
 5be:	00274603          	lbu	a2,2(a4)
      if(c0 == 'd'){
 5c2:	05878363          	beq	a5,s8,608 <vprintf+0xc2>
      } else if(c0 == 'l' && c1 == 'd'){
 5c6:	05978d63          	beq	a5,s9,620 <vprintf+0xda>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if(c0 == 'u'){
 5ca:	07500713          	li	a4,117
 5ce:	0ee78763          	beq	a5,a4,6bc <vprintf+0x176>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if(c0 == 'x'){
 5d2:	07800713          	li	a4,120
 5d6:	12e78963          	beq	a5,a4,708 <vprintf+0x1c2>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if(c0 == 'p'){
 5da:	07000713          	li	a4,112
 5de:	14e78e63          	beq	a5,a4,73a <vprintf+0x1f4>
        printptr(fd, va_arg(ap, uint64));
      } else if(c0 == 'c'){
 5e2:	06300713          	li	a4,99
 5e6:	18e78e63          	beq	a5,a4,782 <vprintf+0x23c>
        putc(fd, va_arg(ap, uint32));
      } else if(c0 == 's'){
 5ea:	07300713          	li	a4,115
 5ee:	1ae78463          	beq	a5,a4,796 <vprintf+0x250>
        if((s = va_arg(ap, char*)) == 0)
          s = "(null)";
        for(; *s; s++)
          putc(fd, *s);
      } else if(c0 == '%'){
 5f2:	02500713          	li	a4,37
 5f6:	04e79563          	bne	a5,a4,640 <vprintf+0xfa>
        putc(fd, '%');
 5fa:	02500593          	li	a1,37
 5fe:	855a                	mv	a0,s6
 600:	e8dff0ef          	jal	48c <putc>
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 604:	4981                	li	s3,0
 606:	b769                	j	590 <vprintf+0x4a>
        printint(fd, va_arg(ap, int), 10, 1);
 608:	008b8913          	addi	s2,s7,8
 60c:	4685                	li	a3,1
 60e:	4629                	li	a2,10
 610:	000ba583          	lw	a1,0(s7)
 614:	855a                	mv	a0,s6
 616:	e95ff0ef          	jal	4aa <printint>
 61a:	8bca                	mv	s7,s2
      state = 0;
 61c:	4981                	li	s3,0
 61e:	bf8d                	j	590 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'd'){
 620:	06400793          	li	a5,100
 624:	02f68963          	beq	a3,a5,656 <vprintf+0x110>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 628:	06c00793          	li	a5,108
 62c:	04f68263          	beq	a3,a5,670 <vprintf+0x12a>
      } else if(c0 == 'l' && c1 == 'u'){
 630:	07500793          	li	a5,117
 634:	0af68063          	beq	a3,a5,6d4 <vprintf+0x18e>
      } else if(c0 == 'l' && c1 == 'x'){
 638:	07800793          	li	a5,120
 63c:	0ef68263          	beq	a3,a5,720 <vprintf+0x1da>
        putc(fd, '%');
 640:	02500593          	li	a1,37
 644:	855a                	mv	a0,s6
 646:	e47ff0ef          	jal	48c <putc>
        putc(fd, c0);
 64a:	85ca                	mv	a1,s2
 64c:	855a                	mv	a0,s6
 64e:	e3fff0ef          	jal	48c <putc>
      state = 0;
 652:	4981                	li	s3,0
 654:	bf35                	j	590 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 656:	008b8913          	addi	s2,s7,8
 65a:	4685                	li	a3,1
 65c:	4629                	li	a2,10
 65e:	000bb583          	ld	a1,0(s7)
 662:	855a                	mv	a0,s6
 664:	e47ff0ef          	jal	4aa <printint>
        i += 1;
 668:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 66a:	8bca                	mv	s7,s2
      state = 0;
 66c:	4981                	li	s3,0
        i += 1;
 66e:	b70d                	j	590 <vprintf+0x4a>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
 670:	06400793          	li	a5,100
 674:	02f60763          	beq	a2,a5,6a2 <vprintf+0x15c>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
 678:	07500793          	li	a5,117
 67c:	06f60963          	beq	a2,a5,6ee <vprintf+0x1a8>
      } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
 680:	07800793          	li	a5,120
 684:	faf61ee3          	bne	a2,a5,640 <vprintf+0xfa>
        printint(fd, va_arg(ap, uint64), 16, 0);
 688:	008b8913          	addi	s2,s7,8
 68c:	4681                	li	a3,0
 68e:	4641                	li	a2,16
 690:	000bb583          	ld	a1,0(s7)
 694:	855a                	mv	a0,s6
 696:	e15ff0ef          	jal	4aa <printint>
        i += 2;
 69a:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 69c:	8bca                	mv	s7,s2
      state = 0;
 69e:	4981                	li	s3,0
        i += 2;
 6a0:	bdc5                	j	590 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 1);
 6a2:	008b8913          	addi	s2,s7,8
 6a6:	4685                	li	a3,1
 6a8:	4629                	li	a2,10
 6aa:	000bb583          	ld	a1,0(s7)
 6ae:	855a                	mv	a0,s6
 6b0:	dfbff0ef          	jal	4aa <printint>
        i += 2;
 6b4:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 6b6:	8bca                	mv	s7,s2
      state = 0;
 6b8:	4981                	li	s3,0
        i += 2;
 6ba:	bdd9                	j	590 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 10, 0);
 6bc:	008b8913          	addi	s2,s7,8
 6c0:	4681                	li	a3,0
 6c2:	4629                	li	a2,10
 6c4:	000be583          	lwu	a1,0(s7)
 6c8:	855a                	mv	a0,s6
 6ca:	de1ff0ef          	jal	4aa <printint>
 6ce:	8bca                	mv	s7,s2
      state = 0;
 6d0:	4981                	li	s3,0
 6d2:	bd7d                	j	590 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 6d4:	008b8913          	addi	s2,s7,8
 6d8:	4681                	li	a3,0
 6da:	4629                	li	a2,10
 6dc:	000bb583          	ld	a1,0(s7)
 6e0:	855a                	mv	a0,s6
 6e2:	dc9ff0ef          	jal	4aa <printint>
        i += 1;
 6e6:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 6e8:	8bca                	mv	s7,s2
      state = 0;
 6ea:	4981                	li	s3,0
        i += 1;
 6ec:	b555                	j	590 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 10, 0);
 6ee:	008b8913          	addi	s2,s7,8
 6f2:	4681                	li	a3,0
 6f4:	4629                	li	a2,10
 6f6:	000bb583          	ld	a1,0(s7)
 6fa:	855a                	mv	a0,s6
 6fc:	dafff0ef          	jal	4aa <printint>
        i += 2;
 700:	2489                	addiw	s1,s1,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 702:	8bca                	mv	s7,s2
      state = 0;
 704:	4981                	li	s3,0
        i += 2;
 706:	b569                	j	590 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint32), 16, 0);
 708:	008b8913          	addi	s2,s7,8
 70c:	4681                	li	a3,0
 70e:	4641                	li	a2,16
 710:	000be583          	lwu	a1,0(s7)
 714:	855a                	mv	a0,s6
 716:	d95ff0ef          	jal	4aa <printint>
 71a:	8bca                	mv	s7,s2
      state = 0;
 71c:	4981                	li	s3,0
 71e:	bd8d                	j	590 <vprintf+0x4a>
        printint(fd, va_arg(ap, uint64), 16, 0);
 720:	008b8913          	addi	s2,s7,8
 724:	4681                	li	a3,0
 726:	4641                	li	a2,16
 728:	000bb583          	ld	a1,0(s7)
 72c:	855a                	mv	a0,s6
 72e:	d7dff0ef          	jal	4aa <printint>
        i += 1;
 732:	2485                	addiw	s1,s1,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 734:	8bca                	mv	s7,s2
      state = 0;
 736:	4981                	li	s3,0
        i += 1;
 738:	bda1                	j	590 <vprintf+0x4a>
 73a:	e06a                	sd	s10,0(sp)
        printptr(fd, va_arg(ap, uint64));
 73c:	008b8d13          	addi	s10,s7,8
 740:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 744:	03000593          	li	a1,48
 748:	855a                	mv	a0,s6
 74a:	d43ff0ef          	jal	48c <putc>
  putc(fd, 'x');
 74e:	07800593          	li	a1,120
 752:	855a                	mv	a0,s6
 754:	d39ff0ef          	jal	48c <putc>
 758:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 75a:	00000b97          	auipc	s7,0x0
 75e:	40eb8b93          	addi	s7,s7,1038 # b68 <digits>
 762:	03c9d793          	srli	a5,s3,0x3c
 766:	97de                	add	a5,a5,s7
 768:	0007c583          	lbu	a1,0(a5)
 76c:	855a                	mv	a0,s6
 76e:	d1fff0ef          	jal	48c <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 772:	0992                	slli	s3,s3,0x4
 774:	397d                	addiw	s2,s2,-1
 776:	fe0916e3          	bnez	s2,762 <vprintf+0x21c>
        printptr(fd, va_arg(ap, uint64));
 77a:	8bea                	mv	s7,s10
      state = 0;
 77c:	4981                	li	s3,0
 77e:	6d02                	ld	s10,0(sp)
 780:	bd01                	j	590 <vprintf+0x4a>
        putc(fd, va_arg(ap, uint32));
 782:	008b8913          	addi	s2,s7,8
 786:	000bc583          	lbu	a1,0(s7)
 78a:	855a                	mv	a0,s6
 78c:	d01ff0ef          	jal	48c <putc>
 790:	8bca                	mv	s7,s2
      state = 0;
 792:	4981                	li	s3,0
 794:	bbf5                	j	590 <vprintf+0x4a>
        if((s = va_arg(ap, char*)) == 0)
 796:	008b8993          	addi	s3,s7,8
 79a:	000bb903          	ld	s2,0(s7)
 79e:	00090f63          	beqz	s2,7bc <vprintf+0x276>
        for(; *s; s++)
 7a2:	00094583          	lbu	a1,0(s2)
 7a6:	c195                	beqz	a1,7ca <vprintf+0x284>
          putc(fd, *s);
 7a8:	855a                	mv	a0,s6
 7aa:	ce3ff0ef          	jal	48c <putc>
        for(; *s; s++)
 7ae:	0905                	addi	s2,s2,1
 7b0:	00094583          	lbu	a1,0(s2)
 7b4:	f9f5                	bnez	a1,7a8 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 7b6:	8bce                	mv	s7,s3
      state = 0;
 7b8:	4981                	li	s3,0
 7ba:	bbd9                	j	590 <vprintf+0x4a>
          s = "(null)";
 7bc:	00000917          	auipc	s2,0x0
 7c0:	3a490913          	addi	s2,s2,932 # b60 <malloc+0x298>
        for(; *s; s++)
 7c4:	02800593          	li	a1,40
 7c8:	b7c5                	j	7a8 <vprintf+0x262>
        if((s = va_arg(ap, char*)) == 0)
 7ca:	8bce                	mv	s7,s3
      state = 0;
 7cc:	4981                	li	s3,0
 7ce:	b3c9                	j	590 <vprintf+0x4a>
 7d0:	64a6                	ld	s1,72(sp)
 7d2:	79e2                	ld	s3,56(sp)
 7d4:	7a42                	ld	s4,48(sp)
 7d6:	7aa2                	ld	s5,40(sp)
 7d8:	7b02                	ld	s6,32(sp)
 7da:	6be2                	ld	s7,24(sp)
 7dc:	6c42                	ld	s8,16(sp)
 7de:	6ca2                	ld	s9,8(sp)
    }
  }
}
 7e0:	60e6                	ld	ra,88(sp)
 7e2:	6446                	ld	s0,80(sp)
 7e4:	6906                	ld	s2,64(sp)
 7e6:	6125                	addi	sp,sp,96
 7e8:	8082                	ret

00000000000007ea <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 7ea:	715d                	addi	sp,sp,-80
 7ec:	ec06                	sd	ra,24(sp)
 7ee:	e822                	sd	s0,16(sp)
 7f0:	1000                	addi	s0,sp,32
 7f2:	e010                	sd	a2,0(s0)
 7f4:	e414                	sd	a3,8(s0)
 7f6:	e818                	sd	a4,16(s0)
 7f8:	ec1c                	sd	a5,24(s0)
 7fa:	03043023          	sd	a6,32(s0)
 7fe:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 802:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 806:	8622                	mv	a2,s0
 808:	d3fff0ef          	jal	546 <vprintf>
}
 80c:	60e2                	ld	ra,24(sp)
 80e:	6442                	ld	s0,16(sp)
 810:	6161                	addi	sp,sp,80
 812:	8082                	ret

0000000000000814 <printf>:

void
printf(const char *fmt, ...)
{
 814:	711d                	addi	sp,sp,-96
 816:	ec06                	sd	ra,24(sp)
 818:	e822                	sd	s0,16(sp)
 81a:	1000                	addi	s0,sp,32
 81c:	e40c                	sd	a1,8(s0)
 81e:	e810                	sd	a2,16(s0)
 820:	ec14                	sd	a3,24(s0)
 822:	f018                	sd	a4,32(s0)
 824:	f41c                	sd	a5,40(s0)
 826:	03043823          	sd	a6,48(s0)
 82a:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 82e:	00840613          	addi	a2,s0,8
 832:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 836:	85aa                	mv	a1,a0
 838:	4505                	li	a0,1
 83a:	d0dff0ef          	jal	546 <vprintf>
}
 83e:	60e2                	ld	ra,24(sp)
 840:	6442                	ld	s0,16(sp)
 842:	6125                	addi	sp,sp,96
 844:	8082                	ret

0000000000000846 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 846:	1141                	addi	sp,sp,-16
 848:	e422                	sd	s0,8(sp)
 84a:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 84c:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 850:	00000797          	auipc	a5,0x0
 854:	7b07b783          	ld	a5,1968(a5) # 1000 <freep>
 858:	a02d                	j	882 <free+0x3c>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 85a:	4618                	lw	a4,8(a2)
 85c:	9f2d                	addw	a4,a4,a1
 85e:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 862:	6398                	ld	a4,0(a5)
 864:	6310                	ld	a2,0(a4)
 866:	a83d                	j	8a4 <free+0x5e>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 868:	ff852703          	lw	a4,-8(a0)
 86c:	9f31                	addw	a4,a4,a2
 86e:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 870:	ff053683          	ld	a3,-16(a0)
 874:	a091                	j	8b8 <free+0x72>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 876:	6398                	ld	a4,0(a5)
 878:	00e7e463          	bltu	a5,a4,880 <free+0x3a>
 87c:	00e6ea63          	bltu	a3,a4,890 <free+0x4a>
{
 880:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 882:	fed7fae3          	bgeu	a5,a3,876 <free+0x30>
 886:	6398                	ld	a4,0(a5)
 888:	00e6e463          	bltu	a3,a4,890 <free+0x4a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 88c:	fee7eae3          	bltu	a5,a4,880 <free+0x3a>
  if(bp + bp->s.size == p->s.ptr){
 890:	ff852583          	lw	a1,-8(a0)
 894:	6390                	ld	a2,0(a5)
 896:	02059813          	slli	a6,a1,0x20
 89a:	01c85713          	srli	a4,a6,0x1c
 89e:	9736                	add	a4,a4,a3
 8a0:	fae60de3          	beq	a2,a4,85a <free+0x14>
    bp->s.ptr = p->s.ptr->s.ptr;
 8a4:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 8a8:	4790                	lw	a2,8(a5)
 8aa:	02061593          	slli	a1,a2,0x20
 8ae:	01c5d713          	srli	a4,a1,0x1c
 8b2:	973e                	add	a4,a4,a5
 8b4:	fae68ae3          	beq	a3,a4,868 <free+0x22>
    p->s.ptr = bp->s.ptr;
 8b8:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 8ba:	00000717          	auipc	a4,0x0
 8be:	74f73323          	sd	a5,1862(a4) # 1000 <freep>
}
 8c2:	6422                	ld	s0,8(sp)
 8c4:	0141                	addi	sp,sp,16
 8c6:	8082                	ret

00000000000008c8 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 8c8:	7139                	addi	sp,sp,-64
 8ca:	fc06                	sd	ra,56(sp)
 8cc:	f822                	sd	s0,48(sp)
 8ce:	f426                	sd	s1,40(sp)
 8d0:	ec4e                	sd	s3,24(sp)
 8d2:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 8d4:	02051493          	slli	s1,a0,0x20
 8d8:	9081                	srli	s1,s1,0x20
 8da:	04bd                	addi	s1,s1,15
 8dc:	8091                	srli	s1,s1,0x4
 8de:	0014899b          	addiw	s3,s1,1
 8e2:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 8e4:	00000517          	auipc	a0,0x0
 8e8:	71c53503          	ld	a0,1820(a0) # 1000 <freep>
 8ec:	c915                	beqz	a0,920 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 8ee:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 8f0:	4798                	lw	a4,8(a5)
 8f2:	08977a63          	bgeu	a4,s1,986 <malloc+0xbe>
 8f6:	f04a                	sd	s2,32(sp)
 8f8:	e852                	sd	s4,16(sp)
 8fa:	e456                	sd	s5,8(sp)
 8fc:	e05a                	sd	s6,0(sp)
  if(nu < 4096)
 8fe:	8a4e                	mv	s4,s3
 900:	0009871b          	sext.w	a4,s3
 904:	6685                	lui	a3,0x1
 906:	00d77363          	bgeu	a4,a3,90c <malloc+0x44>
 90a:	6a05                	lui	s4,0x1
 90c:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 910:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 914:	00000917          	auipc	s2,0x0
 918:	6ec90913          	addi	s2,s2,1772 # 1000 <freep>
  if(p == SBRK_ERROR)
 91c:	5afd                	li	s5,-1
 91e:	a081                	j	95e <malloc+0x96>
 920:	f04a                	sd	s2,32(sp)
 922:	e852                	sd	s4,16(sp)
 924:	e456                	sd	s5,8(sp)
 926:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 928:	00000797          	auipc	a5,0x0
 92c:	6e878793          	addi	a5,a5,1768 # 1010 <base>
 930:	00000717          	auipc	a4,0x0
 934:	6cf73823          	sd	a5,1744(a4) # 1000 <freep>
 938:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 93a:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 93e:	b7c1                	j	8fe <malloc+0x36>
        prevp->s.ptr = p->s.ptr;
 940:	6398                	ld	a4,0(a5)
 942:	e118                	sd	a4,0(a0)
 944:	a8a9                	j	99e <malloc+0xd6>
  hp->s.size = nu;
 946:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 94a:	0541                	addi	a0,a0,16
 94c:	efbff0ef          	jal	846 <free>
  return freep;
 950:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 954:	c12d                	beqz	a0,9b6 <malloc+0xee>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 956:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 958:	4798                	lw	a4,8(a5)
 95a:	02977263          	bgeu	a4,s1,97e <malloc+0xb6>
    if(p == freep)
 95e:	00093703          	ld	a4,0(s2)
 962:	853e                	mv	a0,a5
 964:	fef719e3          	bne	a4,a5,956 <malloc+0x8e>
  p = sbrk(nu * sizeof(Header));
 968:	8552                	mv	a0,s4
 96a:	a47ff0ef          	jal	3b0 <sbrk>
  if(p == SBRK_ERROR)
 96e:	fd551ce3          	bne	a0,s5,946 <malloc+0x7e>
        return 0;
 972:	4501                	li	a0,0
 974:	7902                	ld	s2,32(sp)
 976:	6a42                	ld	s4,16(sp)
 978:	6aa2                	ld	s5,8(sp)
 97a:	6b02                	ld	s6,0(sp)
 97c:	a03d                	j	9aa <malloc+0xe2>
 97e:	7902                	ld	s2,32(sp)
 980:	6a42                	ld	s4,16(sp)
 982:	6aa2                	ld	s5,8(sp)
 984:	6b02                	ld	s6,0(sp)
      if(p->s.size == nunits)
 986:	fae48de3          	beq	s1,a4,940 <malloc+0x78>
        p->s.size -= nunits;
 98a:	4137073b          	subw	a4,a4,s3
 98e:	c798                	sw	a4,8(a5)
        p += p->s.size;
 990:	02071693          	slli	a3,a4,0x20
 994:	01c6d713          	srli	a4,a3,0x1c
 998:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 99a:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 99e:	00000717          	auipc	a4,0x0
 9a2:	66a73123          	sd	a0,1634(a4) # 1000 <freep>
      return (void*)(p + 1);
 9a6:	01078513          	addi	a0,a5,16
  }
}
 9aa:	70e2                	ld	ra,56(sp)
 9ac:	7442                	ld	s0,48(sp)
 9ae:	74a2                	ld	s1,40(sp)
 9b0:	69e2                	ld	s3,24(sp)
 9b2:	6121                	addi	sp,sp,64
 9b4:	8082                	ret
 9b6:	7902                	ld	s2,32(sp)
 9b8:	6a42                	ld	s4,16(sp)
 9ba:	6aa2                	ld	s5,8(sp)
 9bc:	6b02                	ld	s6,0(sp)
 9be:	b7f5                	j	9aa <malloc+0xe2>
