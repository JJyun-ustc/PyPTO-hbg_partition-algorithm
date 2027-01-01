000000000001a118 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)>:
   1a118:	stp	x29, x30, [sp, #-32]!
   1a11c:	mov	x3, x0
   1a120:	movi	v0.4s, #0x0
   1a124:	mov	x29, sp
   1a128:	str	x20, [sp, #24]
   1a12c:	str	x1, [x3], #8
   1a130:	stp	xzr, xzr, [x0, #8]
   1a134:	stp	xzr, xzr, [x3, #16]
   1a138:	stp	xzr, xzr, [x3, #32]
   1a13c:	str	xzr, [x3, #48]
   1a140:	str	q0, [x0, #64]
   1a144:	str	q0, [x0, #80]
   1a148:	str	q0, [x0, #96]
   1a14c:	str	q0, [x0, #112]
   1a150:	str	q0, [x0, #128]
   1a154:	ldr	w7, [x2, #196]
   1a158:	ldr	x20, [x2, #200]
   1a15c:	str	xzr, [x0, #144]
   1a160:	cbz	w7, 1a180 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x68>
   1a164:	tst	x20, #0x3f
   1a168:	b.eq	1a198 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x80>  // b.none
   1a16c:	mov	w4, #0x0                   	// #0
   1a170:	mov	w0, w4
   1a174:	ldr	x20, [sp, #24]
   1a178:	ldp	x29, x30, [sp], #32
   1a17c:	ret
   1a180:	cmp	x20, #0x0
   1a184:	ldr	x20, [sp, #24]
   1a188:	cset	w4, eq	// eq = none
   1a18c:	mov	w0, w4
   1a190:	ldp	x29, x30, [sp], #32
   1a194:	ret
   1a198:	cmp	x20, #0x0
   1a19c:	mov	w5, w7
   1a1a0:	cset	w6, eq	// eq = none
   1a1a4:	cmp	x5, #0x67
   1a1a8:	cset	w4, ls	// ls = plast
   1a1ac:	orr	w4, w6, w4
   1a1b0:	cbnz	w4, 1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>
   1a1b4:	ldr	w6, [x20]
   1a1b8:	cmp	w6, #0x1
   1a1bc:	b.ne	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.any
   1a1c0:	ldr	w6, [x20, #4]
   1a1c4:	cmp	w6, #0x67
   1a1c8:	b.ls	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.plast
   1a1cc:	mov	w8, w6
   1a1d0:	cmp	x5, x8
   1a1d4:	b.cc	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.lo, b.ul, b.last
   1a1d8:	ldr	w5, [x20, #12]
   1a1dc:	cbz	w5, 1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>
   1a1e0:	ldr	w10, [x20, #80]
   1a1e4:	cbz	w10, 1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>
   1a1e8:	ldr	w9, [x20, #44]
   1a1ec:	cmp	w10, w9
   1a1f0:	b.hi	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.pmore
   1a1f4:	ldr	w16, [x20, #52]
   1a1f8:	ldr	w10, [x20, #76]
   1a1fc:	mov	w12, w16
   1a200:	umull	x16, w5, w16
   1a204:	cmp	x16, x10
   1a208:	b.ne	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.any
   1a20c:	ldp	w10, w13, [x20, #32]
   1a210:	str	x20, [x0, #8]
   1a214:	cmp	w10, #0x67
   1a218:	ccmp	w6, w10, #0x0, hi	// hi = pmore
   1a21c:	b.cs	1a42c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x314>  // b.hs, b.nlast
   1a220:	mov	x14, #0x0                   	// #0
   1a224:	ldr	w10, [x20, #40]
   1a228:	str	x14, [x3, #8]
   1a22c:	cmp	w10, #0x67
   1a230:	ccmp	w6, w10, #0x0, hi	// hi = pmore
   1a234:	b.cs	1a490 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x378>  // b.hs, b.nlast
   1a238:	mov	x15, #0x0                   	// #0
   1a23c:	ldr	w10, [x20, #48]
   1a240:	str	x15, [x3, #16]
   1a244:	cmp	w10, #0x67
   1a248:	ccmp	w6, w10, #0x0, hi	// hi = pmore
   1a24c:	b.cs	1a44c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x334>  // b.hs, b.nlast
   1a250:	mov	x13, #0x0                   	// #0
   1a254:	ldp	w10, w12, [x20, #56]
   1a258:	str	x13, [x3, #24]
   1a25c:	cmp	w10, #0x67
   1a260:	ccmp	w6, w10, #0x0, hi	// hi = pmore
   1a264:	b.cs	1a470 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x358>  // b.hs, b.nlast
   1a268:	mov	x12, #0x0                   	// #0
   1a26c:	ldp	w10, w17, [x20, #64]
   1a270:	str	x12, [x3, #32]
   1a274:	cmp	w10, #0x67
   1a278:	ccmp	w6, w10, #0x0, hi	// hi = pmore
   1a27c:	b.cs	1a2a0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x188>  // b.hs, b.nlast
   1a280:	mov	x11, #0x0                   	// #0
   1a284:	ldr	w10, [x20, #72]
   1a288:	str	x11, [x3, #40]
   1a28c:	cmp	w10, #0x67
   1a290:	ccmp	w6, w10, #0x0, hi	// hi = pmore
   1a294:	b.cs	1a2c0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1a8>  // b.hs, b.nlast
   1a298:	str	xzr, [x3, #48]
   1a29c:	b	1a170 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a2a0:	sub	w11, w6, w10
   1a2a4:	lsr	x11, x11, #2
   1a2a8:	cmp	x11, w17, uxtw
   1a2ac:	b.cc	1a280 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x168>  // b.lo, b.ul, b.last
   1a2b0:	add	x11, x20, w10, uxtw
   1a2b4:	tst	x10, #0x3
   1a2b8:	csel	x11, x11, xzr, eq	// eq = none
   1a2bc:	b	1a284 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x16c>
   1a2c0:	sub	w17, w6, w10
   1a2c4:	cmp	x16, x17, lsr #4
   1a2c8:	b.hi	1a298 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x180>  // b.pmore
   1a2cc:	tst	x10, #0x7
   1a2d0:	b.ne	1a298 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x180>  // b.any
   1a2d4:	cmp	x15, #0x0
   1a2d8:	add	x10, x20, w10, uxtw
   1a2dc:	ccmp	x14, #0x0, #0x4, ne	// ne = any
   1a2e0:	str	x10, [x3, #48]
   1a2e4:	ccmp	x13, #0x0, #0x4, ne	// ne = any
   1a2e8:	ccmp	x12, #0x0, #0x4, ne	// ne = any
   1a2ec:	ccmp	x11, #0x0, #0x4, ne	// ne = any
   1a2f0:	ccmp	x10, #0x0, #0x4, ne	// ne = any
   1a2f4:	b.eq	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.none
   1a2f8:	cmp	w7, w6
   1a2fc:	b.ne	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.any
   1a300:	ldr	w4, [x2, #208]
   1a304:	ldr	w3, [x20, #8]
   1a308:	cmp	w3, w4
   1a30c:	b.ne	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.any
   1a310:	tst	x7, #0x3f
   1a314:	b.ne	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.any
   1a318:	ldr	w2, [x2, #164]
   1a31c:	cmp	w2, w9
   1a320:	b.ne	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.any
   1a324:	add	x6, x1, #0x60, lsl #12
   1a328:	add	x1, x1, #0x5c, lsl #12
   1a32c:	ldr	w2, [x6, #2240]
   1a330:	ldr	w4, [x1, #15912]
   1a334:	cmp	w2, #0x0
   1a338:	ccmp	w4, #0x1, #0x0, ne	// ne = any
   1a33c:	b.ls	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.plast
   1a340:	ldr	w1, [x6, #2244]
   1a344:	ubfiz	x6, x2, #1, #32
   1a348:	ldp	w10, w9, [x20, #16]
   1a34c:	cmp	x6, w1, uxtw
   1a350:	ldr	w7, [x20, #24]
   1a354:	ccmp	w10, w2, #0x0, eq	// eq = none
   1a358:	ccmp	w9, w1, #0x0, eq	// eq = none
   1a35c:	ccmp	w7, w4, #0x0, eq	// eq = none
   1a360:	b.ne	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.any
   1a364:	cbz	w1, 1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>
   1a368:	udiv	w6, w1, w2
   1a36c:	msub	w1, w6, w2, w1
   1a370:	cbnz	w1, 1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>
   1a374:	add	x6, x6, #0x1
   1a378:	sub	w14, w2, #0x1
   1a37c:	mov	x10, x6
   1a380:	mov	w11, #0x0                   	// #0
   1a384:	mov	x12, #0xffffffffffffffff    	// #-1
   1a388:	mov	w7, #0x1                   	// #1
   1a38c:	udiv	w9, w14, w7
   1a390:	add	w9, w9, #0x1
   1a394:	add	x13, x9, x10
   1a398:	add	x10, x10, x6
   1a39c:	mul	x9, x6, x9
   1a3a0:	cmp	x9, #0x48
   1a3a4:	b.hi	1a3b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2a0>  // b.pmore
   1a3a8:	cmp	x13, x12
   1a3ac:	b.hi	1a3b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2a0>  // b.pmore
   1a3b0:	mov	w11, w7
   1a3b4:	mov	x12, x13
   1a3b8:	add	w7, w7, #0x1
   1a3bc:	cmp	w4, w7
   1a3c0:	b.ls	1a3cc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2b4>  // b.plast
   1a3c4:	cmp	w2, w7
   1a3c8:	b.cs	1a38c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x274>  // b.hs, b.nlast
   1a3cc:	cmp	w5, w11
   1a3d0:	b.ne	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.any
   1a3d4:	ldrb	w2, [x20, #28]
   1a3d8:	str	x19, [x29, #16]
   1a3dc:	str	w4, [x0, #152]
   1a3e0:	cmp	w2, #0x3
   1a3e4:	b.ne	1a3f0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2d8>  // b.any
   1a3e8:	sub	w1, w4, #0x1
   1a3ec:	sub	w1, w1, w5
   1a3f0:	mov	x19, x0
   1a3f4:	mov	w3, w3
   1a3f8:	add	x2, x8, x20
   1a3fc:	add	x0, x0, #0x40
   1a400:	stp	w4, w1, [x19, #156]
   1a404:	mov	x1, x20
   1a408:	bl	1ad30 <simpler::hbg::prg::Workspace::layout(simpler::hbg::prg::Program const&, char*, unsigned long)>
   1a40c:	ands	w4, w0, #0xff
   1a410:	b.eq	1a4b4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x39c>  // b.none
   1a414:	ldr	x1, [x19, #144]
   1a418:	ldr	w0, [x20, #8]
   1a41c:	ldr	x19, [x29, #16]
   1a420:	cmp	x1, x0
   1a424:	b.ne	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.any
   1a428:	b	1a170 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a42c:	sub	w11, w6, w10
   1a430:	lsr	x11, x11, #4
   1a434:	cmp	x11, w13, uxtw
   1a438:	b.cc	1a220 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x108>  // b.lo, b.ul, b.last
   1a43c:	add	x14, x20, w10, uxtw
   1a440:	tst	x10, #0x3
   1a444:	csel	x14, x14, xzr, eq	// eq = none
   1a448:	b	1a224 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x10c>
   1a44c:	sub	w11, w6, w10
   1a450:	mov	x13, #0x24                  	// #36
   1a454:	udiv	x11, x11, x13
   1a458:	cmp	x12, x11
   1a45c:	b.hi	1a250 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x138>  // b.pmore
   1a460:	add	x13, x20, w10, uxtw
   1a464:	tst	x10, #0x3
   1a468:	csel	x13, x13, xzr, eq	// eq = none
   1a46c:	b	1a254 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x13c>
   1a470:	sub	w11, w6, w10
   1a474:	lsr	x11, x11, #2
   1a478:	cmp	x11, w12, uxtw
   1a47c:	b.cc	1a268 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x150>  // b.lo, b.ul, b.last
   1a480:	add	x12, x20, w10, uxtw
   1a484:	tst	x10, #0x3
   1a488:	csel	x12, x12, xzr, eq	// eq = none
   1a48c:	b	1a26c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x154>
   1a490:	sub	w11, w6, w10
   1a494:	mov	x13, #0x14                  	// #20
   1a498:	udiv	x11, x11, x13
   1a49c:	cmp	x11, w9, uxtw
   1a4a0:	b.cc	1a238 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x120>  // b.lo, b.ul, b.last
   1a4a4:	add	x15, x20, w10, uxtw
   1a4a8:	tst	x10, #0x3
   1a4ac:	csel	x15, x15, xzr, eq	// eq = none
   1a4b0:	b	1a23c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x124>
   1a4b4:	ldr	x19, [x29, #16]
   1a4b8:	b	1a16c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>
   1a4bc:	nop
000000000001a4c0 <simpler::hbg::prg::Executor::boot()>:
   1a4c0:	sub	sp, sp, #0xa0
   1a4c4:	mvni	v0.2s, #0x0
   1a4c8:	stp	x29, x30, [sp, #32]
   1a4cc:	add	x29, sp, #0x20
   1a4d0:	str	x19, [sp, #48]
   1a4d4:	mov	x19, x0
   1a4d8:	add	x0, x0, #0x1c0
   1a4dc:	stp	x27, x28, [sp, #112]
   1a4e0:	ldr	x28, [x19, #8]
   1a4e4:	stp	xzr, xzr, [x19, #448]
   1a4e8:	stp	xzr, xzr, [x19, #464]
   1a4ec:	stp	xzr, xzr, [x19, #480]
   1a4f0:	stp	xzr, xzr, [x19, #496]
   1a4f4:	stp	xzr, xzr, [x0, #64]
   1a4f8:	stp	xzr, xzr, [x0, #80]
   1a4fc:	stp	xzr, xzr, [x0, #96]
   1a500:	str	xzr, [x19, #560]
   1a504:	str	d0, [x19, #528]
   1a508:	ldr	w0, [x28, #12]
   1a50c:	ldr	w27, [x28, #36]
   1a510:	cbz	w0, 1a610 <simpler::hbg::prg::Executor::boot()+0x150>
   1a514:	add	x27, x27, #0x1
   1a518:	stp	x24, x25, [x29, #56]
   1a51c:	lsl	x4, x27, #3
   1a520:	mov	x24, #0xfe40                	// #65088
   1a524:	stp	x20, x21, [x29, #24]
   1a528:	movk	x24, #0x5, lsl #16
   1a52c:	stp	x22, x23, [x29, #40]
   1a530:	mov	w21, #0x0                   	// #0
   1a534:	str	x26, [x29, #72]
   1a538:	mov	x22, #0x0                   	// #0
   1a53c:	mov	x3, #0xffffffffffffffff    	// #-1
   1a540:	mov	w2, #0x1                   	// #1
   1a544:	mov	x26, #0x0                   	// #0
   1a548:	ldp	x1, x0, [x19, #112]
   1a54c:	ldr	x25, [x19]
   1a550:	add	x1, x1, x22
   1a554:	add	x0, x0, x22
   1a558:	add	x20, x25, x24
   1a55c:	ldr	x23, [x19, #136]
   1a560:	add	x23, x23, x26
   1a564:	ldrb	w5, [x20, #24]
   1a568:	stp	xzr, xzr, [x1]
   1a56c:	stp	xzr, xzr, [x1, #16]
   1a570:	stp	xzr, xzr, [x1, #32]
   1a574:	stp	xzr, xzr, [x1, #48]
   1a578:	stp	xzr, xzr, [x0]
   1a57c:	stp	xzr, xzr, [x0, #16]
   1a580:	stp	xzr, xzr, [x0, #32]
   1a584:	stp	xzr, xzr, [x0, #48]
   1a588:	cbnz	w5, 1a5ac <simpler::hbg::prg::Executor::boot()+0xec>
   1a58c:	ldr	x1, [x25, x24]
   1a590:	mov	x0, x1
   1a594:	cbz	x1, 1a5ac <simpler::hbg::prg::Executor::boot()+0xec>
   1a598:	str	w2, [x29, #108]
   1a59c:	stp	x3, x4, [x29, #112]
   1a5a0:	bl	9060 <operator delete[](void*)@plt>
   1a5a4:	ldr	w2, [x29, #108]
   1a5a8:	ldp	x3, x4, [x29, #112]
   1a5ac:	mov	w0, w21
   1a5b0:	add	x0, x0, x0, lsl #1
   1a5b4:	add	x5, x20, #0x40
   1a5b8:	add	x0, x25, x0, lsl #6
   1a5bc:	add	x1, x0, #0x58, lsl #12
   1a5c0:	add	x0, x0, #0x5f, lsl #12
   1a5c4:	str	x23, [x1, #32320]
   1a5c8:	str	x27, [x1, #32328]
   1a5cc:	str	x3, [x1, #32336]
   1a5d0:	strb	w2, [x0, #3672]
   1a5d4:	str	xzr, [x5]
   1a5d8:	add	x20, x20, #0x80
   1a5dc:	str	xzr, [x20]
   1a5e0:	ldr	x0, [x19, #8]
   1a5e4:	add	w21, w21, #0x1
   1a5e8:	add	x22, x22, #0x40
   1a5ec:	add	x26, x26, x4
   1a5f0:	add	x24, x24, #0xc0
   1a5f4:	ldr	w0, [x0, #12]
   1a5f8:	cmp	w21, w0
   1a5fc:	b.cc	1a548 <simpler::hbg::prg::Executor::boot()+0x88>  // b.lo, b.ul, b.last
   1a600:	ldp	x20, x21, [x29, #24]
   1a604:	ldp	x22, x23, [x29, #40]
   1a608:	ldp	x24, x25, [x29, #56]
   1a60c:	ldr	x26, [x29, #72]
   1a610:	add	x0, x19, #0xc0
   1a614:	str	wzr, [x0]
   1a618:	ldr	w1, [x19, #156]
   1a61c:	add	x2, x19, #0x100
   1a620:	ldr	w0, [x28, #44]
   1a624:	cmp	w0, w1
   1a628:	csel	w0, w0, w1, ls	// ls = plast
   1a62c:	str	w0, [x2]
   1a630:	add	x0, x19, #0x140
   1a634:	str	wzr, [x0]
   1a638:	add	x0, x19, #0x180
   1a63c:	str	wzr, [x0]
   1a640:	add	x0, x19, #0x184
   1a644:	str	wzr, [x0]
   1a648:	ldr	w1, [x19, #160]
   1a64c:	mov	w3, #0x48                  	// #72
   1a650:	ldr	w2, [x28, #80]
   1a654:	ldr	x0, [x19, #8]
   1a658:	ldrb	w4, [x28, #28]
   1a65c:	ldp	w5, w6, [x28, #16]
   1a660:	str	w1, [sp, #8]
   1a664:	str	w2, [sp, #16]
   1a668:	adrp	x1, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1a66c:	adrp	x2, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1a670:	add	x1, x1, #0xce8
   1a674:	ldr	w7, [x19, #152]
   1a678:	add	x2, x2, #0xcd2
   1a67c:	ldr	w0, [x0, #12]
   1a680:	str	w0, [sp]
   1a684:	adrp	x0, 3e000 <ChipSwimlaneDeviceModule<TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul> >::on_switch_complete(ChipSwimlaneDeviceModule<TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul> >::Context, ChipSwimlaneAicpuTaskPool*, TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul>*)::__FUNCTION__+0x10>
   1a688:	add	x0, x0, #0x4e8
   1a68c:	bl	179b8 <unified_log_info>
   1a690:	ldr	x19, [sp, #48]
   1a694:	ldp	x27, x28, [sp, #112]
   1a698:	ldp	x29, x30, [sp, #32]
   1a69c:	add	sp, sp, #0xa0
   1a6a0:	ret
   1a6a4:	nop
000000000001a6a8 <simpler::hbg::prg::Executor::initialize(unsigned int)>:
   1a6a8:	ldr	x5, [x0, #8]
   1a6ac:	add	w2, w1, #0x1
   1a6b0:	ldr	w4, [x0, #152]
   1a6b4:	ubfiz	x3, x1, #6, #32
   1a6b8:	movi	v0.4s, #0x0
   1a6bc:	add	x3, x3, #0x240
   1a6c0:	add	x6, x0, x3
   1a6c4:	ldr	w5, [x5, #44]
   1a6c8:	str	q0, [x0, x3]
   1a6cc:	umull	x14, w5, w1
   1a6d0:	umull	x1, w2, w5
   1a6d4:	str	wzr, [x6, #16]
   1a6d8:	udiv	x2, x14, x4
   1a6dc:	udiv	x1, x1, x4
   1a6e0:	cmp	w2, w1
   1a6e4:	b.cs	1a7e0 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x138>  // b.hs, b.nlast
   1a6e8:	and	x11, x2, #0xffffffff
   1a6ec:	sub	w14, w1, #0x1
   1a6f0:	lsl	x12, x11, #2
   1a6f4:	add	x1, x11, #0x1
   1a6f8:	sub	w14, w14, w2
   1a6fc:	add	x13, x12, x11
   1a700:	add	x14, x14, x1
   1a704:	lsl	x13, x13, #2
   1a708:	lsl	x11, x11, #6
   1a70c:	lsl	x14, x14, #2
   1a710:	mov	w10, #0x24                  	// #36
   1a714:	mov	w15, #0x1                   	// #1
   1a718:	ldr	x3, [x0, #24]
   1a71c:	mov	w9, #0xffffffff            	// #-1
   1a720:	ldr	x1, [x0, #104]
   1a724:	add	x3, x3, x13
   1a728:	add	x4, x1, x11
   1a72c:	ldp	w7, w2, [x3, #8]
   1a730:	str	xzr, [x1, x11]
   1a734:	ldr	w1, [x3, #16]
   1a738:	add	w2, w7, w2
   1a73c:	cmp	w1, #0x0
   1a740:	sub	w6, w2, #0x1
   1a744:	cset	w1, eq	// eq = none
   1a748:	str	w1, [x4, #8]
   1a74c:	cmp	w2, w7
   1a750:	mov	x1, x6
   1a754:	b.ls	1a790 <simpler::hbg::prg::Executor::initialize(unsigned int)+0xe8>  // b.plast
   1a758:	ldr	x2, [x0, #32]
   1a75c:	lsl	x4, x6, #3
   1a760:	ldr	x5, [x0, #64]
   1a764:	add	x8, x5, x4
   1a768:	umaddl	x2, w6, w10, x2
   1a76c:	ldr	w2, [x2, #20]
   1a770:	str	w2, [x5, x4]
   1a774:	cbz	w2, 1a7e8 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x140>
   1a778:	mov	w2, w1
   1a77c:	strb	wzr, [x8, #4]
   1a780:	sub	w6, w2, #0x1
   1a784:	cmp	w2, w7
   1a788:	mov	x1, x6
   1a78c:	b.hi	1a758 <simpler::hbg::prg::Executor::initialize(unsigned int)+0xb0>  // b.pmore
   1a790:	ldr	x1, [x0, #80]
   1a794:	str	w9, [x1, x12]
   1a798:	ldp	w2, w1, [x3]
   1a79c:	add	w1, w2, w1
   1a7a0:	sub	w1, w1, #0x1
   1a7a4:	cmp	w2, w1
   1a7a8:	b.hi	1a7cc <simpler::hbg::prg::Executor::initialize(unsigned int)+0x124>  // b.pmore
   1a7ac:	ldr	x1, [x0, #72]
   1a7b0:	strb	wzr, [x1, w2, uxtw]
   1a7b4:	add	w2, w2, #0x1
   1a7b8:	ldp	w1, w4, [x3]
   1a7bc:	add	w1, w1, w4
   1a7c0:	sub	w1, w1, #0x1
   1a7c4:	cmp	w2, w1
   1a7c8:	b.ls	1a7ac <simpler::hbg::prg::Executor::initialize(unsigned int)+0x104>  // b.plast
   1a7cc:	add	x12, x12, #0x4
   1a7d0:	add	x13, x13, #0x14
   1a7d4:	add	x11, x11, #0x40
   1a7d8:	cmp	x14, x12
   1a7dc:	b.ne	1a718 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x70>  // b.any
   1a7e0:	ret
   1a7e4:	nop
   1a7e8:	ldr	x2, [x0, #96]
   1a7ec:	strb	w15, [x8, #4]
   1a7f0:	str	w9, [x2, x6, lsl #2]
   1a7f4:	mov	w9, w6
   1a7f8:	mov	w2, w1
   1a7fc:	ldr	w7, [x3, #8]
   1a800:	b	1a780 <simpler::hbg::prg::Executor::initialize(unsigned int)+0xd8>
   1a804:	nop
000000000001a808 <simpler::hbg::prg::Executor::outer(unsigned int)>:
   1a808:	ldr	x2, [x0]
   1a80c:	mov	w0, #0x140                 	// #320
   1a810:	ldr	x2, [x2]
   1a814:	ldr	x2, [x2]
   1a818:	ldr	x2, [x2]
   1a81c:	smaddl	x0, w1, w0, x2
   1a820:	add	x0, x0, #0x40
   1a824:	ret
000000000001a828 <simpler::hbg::prg::Executor::task(unsigned int)>:
   1a828:	stp	x29, x30, [sp, #-48]!
   1a82c:	mov	x29, sp
   1a830:	stp	x19, x20, [sp, #16]
   1a834:	mov	w20, w1
   1a838:	ldr	x2, [x0, #16]
   1a83c:	ubfiz	x1, x20, #4, #32
   1a840:	mov	w19, #0x14                  	// #20
   1a844:	ldr	w2, [x2, x1]
   1a848:	str	x21, [sp, #32]
   1a84c:	ldr	x21, [x0, #24]
   1a850:	mov	w1, w2
   1a854:	umull	x19, w2, w19
   1a858:	bl	1a808 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1a85c:	add	x1, x21, x19
   1a860:	ldr	w2, [x1, #16]
   1a864:	cbz	w2, 1a8b4 <simpler::hbg::prg::Executor::task(unsigned int)+0x8c>
   1a868:	ldr	w2, [x21, x19]
   1a86c:	ldr	w1, [x1, #4]
   1a870:	add	w1, w2, w1
   1a874:	sub	w1, w1, #0x1
   1a878:	cmp	w20, w1
   1a87c:	b.eq	1a8b4 <simpler::hbg::prg::Executor::task(unsigned int)+0x8c>  // b.none
   1a880:	ldrb	w1, [x0, #59]
   1a884:	ldr	x0, [x0, #32]
   1a888:	cmp	w1, #0x2
   1a88c:	b.eq	1a8a0 <simpler::hbg::prg::Executor::task(unsigned int)+0x78>  // b.none
   1a890:	mov	x0, #0x0                   	// #0
   1a894:	ldr	x0, [x0, #48]
   1a898:	brk	#0x3e8
   1a89c:	nop
   1a8a0:	ldr	x0, [x0, #48]
   1a8a4:	sub	w20, w20, w2
   1a8a8:	mov	w1, #0x140                 	// #320
   1a8ac:	smaddl	x0, w20, w1, x0
   1a8b0:	add	x0, x0, #0x40
   1a8b4:	ldp	x19, x20, [sp, #16]
   1a8b8:	ldr	x21, [sp, #32]
   1a8bc:	ldp	x29, x30, [sp], #48
   1a8c0:	ret
   1a8c4:	nop
000000000001a8c8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>:
   1a8c8:	stp	x29, x30, [sp, #-96]!
   1a8cc:	add	x4, x0, #0x100
   1a8d0:	mov	x29, sp
   1a8d4:	str	x19, [sp, #16]
   1a8d8:	ldar	w6, [x4]
   1a8dc:	add	x5, x0, #0xc0
   1a8e0:	ldr	w19, [x5]
   1a8e4:	cmp	w19, w6
   1a8e8:	b.cs	1a940 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x78>  // b.hs, b.nlast
   1a8ec:	mov	w7, #0x14                  	// #20
   1a8f0:	str	x23, [x29, #48]
   1a8f4:	str	x25, [x29, #64]
   1a8f8:	add	w4, w19, #0x1
   1a8fc:	ldxr	w25, [x5]
   1a900:	cmp	w25, w19
   1a904:	b.ne	1a910 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x48>  // b.any
   1a908:	stxr	w8, w4, [x5]
   1a90c:	cmp	w8, #0x0
   1a910:	mov	w19, w25
   1a914:	b.ne	1a930 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x68>  // b.any
   1a918:	umull	x23, w25, w7
   1a91c:	ldr	x4, [x0, #24]
   1a920:	add	x4, x4, x23
   1a924:	ldr	w4, [x4, #16]
   1a928:	cbnz	w4, 1a950 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x88>
   1a92c:	add	w19, w25, #0x1
   1a930:	cmp	w6, w19
   1a934:	b.hi	1a8f8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x30>  // b.pmore
   1a938:	ldr	x23, [x29, #48]
   1a93c:	ldr	x25, [x29, #64]
   1a940:	mov	w0, #0x0                   	// #0
   1a944:	ldr	x19, [sp, #16]
   1a948:	ldp	x29, x30, [sp], #96
   1a94c:	ret
   1a950:	stp	x20, x21, [x29, #24]
   1a954:	mov	w21, w3
   1a958:	stp	x26, x27, [x29, #72]
   1a95c:	mov	x20, x0
   1a960:	str	x22, [x29, #40]
   1a964:	mov	x26, x1
   1a968:	mov	x22, x2
   1a96c:	str	x24, [x29, #56]
   1a970:	bl	ba10 <get_sys_cnt_aicpu()>
   1a974:	mov	x24, x0
   1a978:	mov	w1, w25
   1a97c:	mov	x0, x20
   1a980:	bl	1a808 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1a984:	mov	x27, x0
   1a988:	mov	w2, #0x1                   	// #1
   1a98c:	mov	x1, x22
   1a990:	bl	32a48 <graph_execution_localize(ChipTaskSlotState&, GraphImageView const&, bool)>
   1a994:	cbz	x0, 1aa34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x16c>
   1a998:	ldr	x2, [x20, #24]
   1a99c:	ldr	w3, [x0, #20]
   1a9a0:	add	x23, x2, x23
   1a9a4:	add	w2, w3, #0x1
   1a9a8:	ldr	w1, [x23, #4]
   1a9ac:	cmp	w2, w1
   1a9b0:	b.ne	1aa34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x16c>  // b.any
   1a9b4:	mov	x1, x0
   1a9b8:	mov	x4, #0x0                   	// #0
   1a9bc:	mov	x2, x22
   1a9c0:	mov	x0, x27
   1a9c4:	bl	34ce0 <graph_execution_materialize_slice(ChipTaskSlotState&, GraphExecution&, GraphImageView const&, int, int*)>
   1a9c8:	and	w0, w0, #0xff
   1a9cc:	cmp	w0, #0x3
   1a9d0:	b.ne	1aa34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x16c>  // b.any
   1a9d4:	ldr	x22, [x20, #104]
   1a9d8:	bl	ba10 <get_sys_cnt_aicpu()>
   1a9dc:	ubfiz	x1, x21, #6, #32
   1a9e0:	ubfiz	x19, x19, #6, #32
   1a9e4:	add	x1, x20, x1
   1a9e8:	sub	x0, x0, x24
   1a9ec:	add	x2, x22, x19
   1a9f0:	add	x2, x2, #0x8
   1a9f4:	ldr	w3, [x1, #592]
   1a9f8:	ldr	x4, [x1, #576]
   1a9fc:	add	w3, w3, #0x1
   1aa00:	str	w3, [x1, #592]
   1aa04:	add	x4, x4, x0
   1aa08:	str	x4, [x1, #576]
   1aa0c:	str	x0, [x22, x19]
   1aa10:	mov	w0, #0x1                   	// #1
   1aa14:	stlr	w0, [x2]
   1aa18:	ldp	x20, x21, [x29, #24]
   1aa1c:	ldp	x22, x23, [x29, #40]
   1aa20:	ldp	x24, x25, [x29, #56]
   1aa24:	ldp	x26, x27, [x29, #72]
   1aa28:	ldr	x19, [sp, #16]
   1aa2c:	ldp	x29, x30, [sp], #96
   1aa30:	ret
   1aa34:	adrp	x0, 3e000 <ChipSwimlaneDeviceModule<TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul> >::on_switch_complete(ChipSwimlaneDeviceModule<TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul> >::Context, ChipSwimlaneAicpuTaskPool*, TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul>*)::__FUNCTION__+0x10>
   1aa38:	add	x0, x0, #0x4e8
   1aa3c:	mov	w4, w25
   1aa40:	mov	w3, #0x7b                  	// #123
   1aa44:	add	x0, x0, #0x8
   1aa48:	adrp	x2, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1aa4c:	adrp	x1, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1aa50:	add	x2, x2, #0xcd2
   1aa54:	add	x1, x1, #0xd48
   1aa58:	bl	177c0 <unified_log_error>
   1aa5c:	ldr	x0, [x20]
   1aa60:	mov	w2, w21
   1aa64:	mov	x1, x26
   1aa68:	mov	w3, #0x5                   	// #5
   1aa6c:	bl	a050 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1aa70:	mov	w0, #0x0                   	// #0
   1aa74:	ldp	x20, x21, [x29, #24]
   1aa78:	ldp	x22, x23, [x29, #40]
   1aa7c:	ldp	x24, x25, [x29, #56]
   1aa80:	ldp	x26, x27, [x29, #72]
   1aa84:	b	1aa28 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x160>
000000000001aa88 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)>:
   1aa88:	ldr	w3, [x0, #160]
   1aa8c:	cbnz	w3, 1aa98 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x10>
   1aa90:	mov	w0, #0x0                   	// #0
   1aa94:	ret
   1aa98:	stp	x29, x30, [sp, #-128]!
   1aa9c:	mov	x29, sp
   1aaa0:	stp	x19, x20, [sp, #16]
   1aaa4:	mov	x19, x0
   1aaa8:	ldp	w20, w0, [x1, #176]
   1aaac:	stp	x23, x24, [sp, #48]
   1aab0:	str	x25, [sp, #64]
   1aab4:	mov	w24, w2
   1aab8:	stp	x21, x22, [sp, #32]
   1aabc:	cmp	w0, #0x0
   1aac0:	mov	x25, x1
   1aac4:	ccmp	w20, #0x0, #0x4, ne	// ne = any
   1aac8:	b.eq	1aadc <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x54>  // b.none
   1aacc:	cmp	w0, #0x2
   1aad0:	b.eq	1ab90 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x108>  // b.none
   1aad4:	cmp	w0, #0x1
   1aad8:	b.eq	1aba0 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x118>  // b.none
   1aadc:	mov	w20, #0x0                   	// #0
   1aae0:	mov	x0, #0x0                   	// #0
   1aae4:	ldr	x1, [x19, #8]
   1aae8:	add	x23, x19, #0x140
   1aaec:	add	x22, x29, #0x58
   1aaf0:	ldr	w21, [x1, #12]
   1aaf4:	str	w20, [x29, #96]
   1aaf8:	mov	x20, #0x0                   	// #0
   1aafc:	sub	w21, w24, w21
   1ab00:	str	x0, [x29, #88]
   1ab04:	ldr	x3, [x19]
   1ab08:	add	x3, x3, #0x5f, lsl #12
   1ab0c:	add	x3, x3, #0xdcc
   1ab10:	ldarb	w0, [x3]
   1ab14:	tst	w0, #0xff
   1ab18:	b.ne	1ab48 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xc0>  // b.any
   1ab1c:	ldar	w0, [x23]
   1ab20:	cmp	w21, w0
   1ab24:	b.cc	1ab70 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xe8>  // b.lo, b.ul, b.last
   1ab28:	add	x20, x20, #0x1
   1ab2c:	yield
   1ab30:	ldr	x3, [x19]
   1ab34:	add	x3, x3, #0x5f, lsl #12
   1ab38:	add	x3, x3, #0xdcc
   1ab3c:	ldarb	w0, [x3]
   1ab40:	tst	w0, #0xff
   1ab44:	b.eq	1ab1c <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x94>  // b.none
   1ab48:	ubfiz	x2, x24, #6, #32
   1ab4c:	ldr	x25, [sp, #64]
   1ab50:	add	x19, x19, x2
   1ab54:	ldp	x21, x22, [sp, #32]
   1ab58:	ldp	x23, x24, [sp, #48]
   1ab5c:	str	x20, [x19, #584]
   1ab60:	ldr	w0, [x19, #592]
   1ab64:	ldp	x19, x20, [sp, #16]
   1ab68:	ldp	x29, x30, [sp], #128
   1ab6c:	ret
   1ab70:	mov	w3, w24
   1ab74:	mov	x2, x22
   1ab78:	mov	x1, x25
   1ab7c:	mov	x0, x19
   1ab80:	bl	1a8c8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1ab84:	tst	w0, #0xff
   1ab88:	b.eq	1ab28 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xa0>  // b.none
   1ab8c:	b	1ab04 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x7c>
   1ab90:	ldr	x0, [x1, #168]
   1ab94:	cbz	x0, 1aadc <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x54>
   1ab98:	b	1aae4 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x5c>
   1ab9c:	nop
   1aba0:	ldr	x0, [x1, #168]
   1aba4:	cbnz	x0, 1aadc <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x54>
   1aba8:	bl	c020 <platform_aicpu_affinity_thread_idx()>
   1abac:	add	x8, x29, #0x58
   1abb0:	bl	16430 <get_platform_entry_args(int)>
   1abb4:	ldr	x0, [x29, #88]
   1abb8:	cbz	x0, 1aadc <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x54>
   1abbc:	ldr	w1, [x29, #120]
   1abc0:	cmp	w1, #0x1
   1abc4:	b.ne	1aadc <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x54>  // b.any
   1abc8:	ldr	w1, [x29, #112]
   1abcc:	cmp	w1, #0xc0
   1abd0:	b.ne	1aadc <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x54>  // b.any
   1abd4:	ldr	w1, [x29, #116]
   1abd8:	cmp	w20, w1
   1abdc:	b.ne	1aadc <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x54>  // b.any
   1abe0:	add	x0, x0, #0xc0
   1abe4:	b	1aae4 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x5c>
000000000001abe8 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)>:
   1abe8:	sub	sp, sp, #0x50
   1abec:	stp	x29, x30, [sp, #16]
   1abf0:	add	x29, sp, #0x10
   1abf4:	stp	x21, x22, [sp, #48]
   1abf8:	mov	x21, x0
   1abfc:	ldr	x0, [x0, #8]
   1ac00:	stp	x19, x20, [sp, #32]
   1ac04:	mov	w20, w2
   1ac08:	stp	x23, x24, [sp, #64]
   1ac0c:	mov	x24, x1
   1ac10:	add	x1, x1, x20, lsl #2
   1ac14:	mov	x19, x20
   1ac18:	ldr	w0, [x0, #12]
   1ac1c:	ldr	w5, [x1, #80]
   1ac20:	cmp	w20, w0
   1ac24:	b.cc	1acf8 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x110>  // b.lo, b.ul, b.last
   1ac28:	ldr	w1, [x21, #152]
   1ac2c:	adrp	x0, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1ac30:	adrp	x6, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1ac34:	add	x0, x0, #0xd80
   1ac38:	sub	w1, w1, #0x1
   1ac3c:	add	x6, x6, #0xd90
   1ac40:	cmp	w1, w20
   1ac44:	csel	x6, x6, x0, eq	// eq = none
   1ac48:	adrp	x22, 3e000 <ChipSwimlaneDeviceModule<TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul> >::on_switch_complete(ChipSwimlaneDeviceModule<TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul> >::Context, ChipSwimlaneAicpuTaskPool*, TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul>*)::__FUNCTION__+0x10>
   1ac4c:	add	x0, x22, #0x4e8
   1ac50:	add	x0, x0, #0x10
   1ac54:	adrp	x23, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1ac58:	adrp	x1, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1ac5c:	mov	w4, w19
   1ac60:	mov	w3, #0xa2                  	// #162
   1ac64:	add	x2, x23, #0xcd2
   1ac68:	add	x1, x1, #0xd98
   1ac6c:	bl	179b8 <unified_log_info>
   1ac70:	ldr	x0, [x21, #8]
   1ac74:	ldr	w0, [x0, #12]
   1ac78:	cmp	w19, w0
   1ac7c:	b.cc	1ad18 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x130>  // b.lo, b.ul, b.last
   1ac80:	ldr	w0, [x21, #152]
   1ac84:	mov	w2, w19
   1ac88:	mov	x1, x24
   1ac8c:	sub	w0, w0, #0x1
   1ac90:	cmp	w0, w19
   1ac94:	mov	x0, x21
   1ac98:	b.eq	1ad08 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x120>  // b.none
   1ac9c:	bl	1aa88 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)>
   1aca0:	mov	w24, w0
   1aca4:	add	x2, x21, x20, lsl #6
   1aca8:	add	x0, x22, #0x4e8
   1acac:	mov	w5, w24
   1acb0:	mov	w4, w19
   1acb4:	mov	w3, #0xa6                  	// #166
   1acb8:	add	x0, x0, #0x10
   1acbc:	ldr	w6, [x2, #592]
   1acc0:	adrp	x1, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1acc4:	ldr	x7, [x2, #576]
   1acc8:	add	x1, x1, #0xdc8
   1accc:	ldr	x8, [x2, #584]
   1acd0:	add	x2, x23, #0xcd2
   1acd4:	str	x8, [sp]
   1acd8:	bl	179b8 <unified_log_info>
   1acdc:	mov	w0, w24
   1ace0:	ldp	x19, x20, [sp, #32]
   1ace4:	ldp	x21, x22, [sp, #48]
   1ace8:	ldp	x23, x24, [sp, #64]
   1acec:	ldp	x29, x30, [sp, #16]
   1acf0:	add	sp, sp, #0x50
   1acf4:	ret
   1acf8:	adrp	x6, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1acfc:	add	x6, x6, #0xd88
   1ad00:	b	1ac48 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x60>
   1ad04:	nop
   1ad08:	bl	1c2b0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)>
   1ad0c:	mov	w24, w0
   1ad10:	b	1aca4 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0xbc>
   1ad14:	nop
   1ad18:	mov	x1, x24
   1ad1c:	mov	w2, w19
   1ad20:	mov	x0, x21
   1ad24:	bl	1dd18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)>
   1ad28:	mov	w24, w0
   1ad2c:	b	1aca4 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0xbc>
000000000001af40 <simpler::hbg::prg::Executor::expose(unsigned int)>:
   1af40:	ldr	x4, [x0, #64]
   1af44:	mov	w5, w1
   1af48:	ldr	x6, [x0, #32]
   1af4c:	lsl	x3, x5, #3
   1af50:	mov	w2, #0x24                  	// #36
   1af54:	add	x7, x4, x3
   1af58:	ldr	w3, [x4, x3]
   1af5c:	umaddl	x2, w1, w2, x6
   1af60:	ldr	w2, [x2, #16]
   1af64:	cbnz	w3, 1afa8 <simpler::hbg::prg::Executor::expose(unsigned int)+0x68>
   1af68:	ldrb	w3, [x7, #4]
   1af6c:	cmp	w3, #0x2
   1af70:	b.eq	1afa8 <simpler::hbg::prg::Executor::expose(unsigned int)+0x68>  // b.none
   1af74:	ldr	w3, [x0, #488]
   1af78:	cmp	w3, w2
   1af7c:	b.ls	1afa0 <simpler::hbg::prg::Executor::expose(unsigned int)+0x60>  // b.plast
   1af80:	ldr	w2, [x0, #496]
   1af84:	mov	w4, #0x2                   	// #2
   1af88:	ldr	x3, [x0, #88]
   1af8c:	strb	w4, [x7, #4]
   1af90:	add	w4, w2, #0x1
   1af94:	str	w4, [x0, #496]
   1af98:	str	w1, [x3, w2, uxtw #2]
   1af9c:	ret
   1afa0:	mov	w3, #0x1                   	// #1
   1afa4:	strb	w3, [x7, #4]
   1afa8:	ldr	x3, [x0, #80]
   1afac:	mov	w2, w2
   1afb0:	ldr	x0, [x0, #96]
   1afb4:	ldr	w4, [x3, x2, lsl #2]
   1afb8:	str	w4, [x0, x5, lsl #2]
   1afbc:	str	w1, [x3, x2, lsl #2]
   1afc0:	ret
   1afc4:	nop
000000000001afc8 <simpler::hbg::prg::Executor::observe(unsigned long)>:
   1afc8:	stp	x29, x30, [sp, #-80]!
   1afcc:	mov	x29, sp
   1afd0:	ldr	x2, [x0, #8]
   1afd4:	str	x21, [sp, #32]
   1afd8:	add	x21, x0, #0x1c0
   1afdc:	str	x23, [sp, #48]
   1afe0:	ldr	w3, [x21, #40]
   1afe4:	ldr	w23, [x2, #44]
   1afe8:	cmp	w3, w23
   1afec:	b.eq	1b244 <simpler::hbg::prg::Executor::observe(unsigned long)+0x27c>  // b.none
   1aff0:	ldr	w2, [x21, #60]
   1aff4:	str	x20, [x29, #24]
   1aff8:	mov	x20, x0
   1affc:	str	x22, [x29, #40]
   1b000:	mov	x22, x1
   1b004:	ldr	x0, [x21, #104]
   1b008:	str	x22, [x21, #104]
   1b00c:	sub	x1, x1, x0
   1b010:	cbz	w2, 1b258 <simpler::hbg::prg::Executor::observe(unsigned long)+0x290>
   1b014:	ldr	x0, [x21, #96]
   1b018:	add	x0, x0, x1
   1b01c:	str	x0, [x21, #96]
   1b020:	b.cs	1b224 <simpler::hbg::prg::Executor::observe(unsigned long)+0x25c>  // b.hs, b.nlast
   1b024:	mov	w0, w3
   1b028:	stp	x24, x25, [x29, #56]
   1b02c:	str	x19, [x29, #16]
   1b030:	str	x26, [x29, #72]
   1b034:	ldr	x4, [x20, #104]
   1b038:	lsl	x0, x0, #6
   1b03c:	mov	x25, #0x0                   	// #0
   1b040:	mov	x24, #0x0                   	// #0
   1b044:	add	x1, x4, x0
   1b048:	mov	w26, #0x14                  	// #20
   1b04c:	add	x1, x1, #0x8
   1b050:	ldar	w1, [x1]
   1b054:	cbz	w1, 1b0d8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x110>
   1b058:	ldr	w1, [x21, #40]
   1b05c:	ldr	x2, [x20, #24]
   1b060:	add	w3, w1, #0x1
   1b064:	umaddl	x2, w1, w26, x2
   1b068:	ldr	w2, [x2, #16]
   1b06c:	str	w3, [x21, #40]
   1b070:	cbz	w2, 1b080 <simpler::hbg::prg::Executor::observe(unsigned long)+0xb8>
   1b074:	ldr	x0, [x4, x0]
   1b078:	add	w25, w25, #0x1
   1b07c:	add	x24, x24, x0
   1b080:	ldr	x0, [x20, #80]
   1b084:	ldr	w19, [x0, w1, uxtw #2]
   1b088:	cmn	w19, #0x1
   1b08c:	b.eq	1b0b0 <simpler::hbg::prg::Executor::observe(unsigned long)+0xe8>  // b.none
   1b090:	ldr	x3, [x20, #96]
   1b094:	mov	w1, w19
   1b098:	mov	x0, x20
   1b09c:	ldr	w19, [x3, w19, uxtw #2]
   1b0a0:	bl	1af40 <simpler::hbg::prg::Executor::expose(unsigned int)>
   1b0a4:	cmn	w19, #0x1
   1b0a8:	b.ne	1b090 <simpler::hbg::prg::Executor::observe(unsigned long)+0xc8>  // b.any
   1b0ac:	ldr	w3, [x21, #40]
   1b0b0:	str	x22, [x21, #112]
   1b0b4:	cmp	w23, w3
   1b0b8:	b.ls	1b0d8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x110>  // b.plast
   1b0bc:	mov	w0, w3
   1b0c0:	ldr	x4, [x20, #104]
   1b0c4:	lsl	x0, x0, #6
   1b0c8:	add	x1, x4, x0
   1b0cc:	add	x1, x1, #0x8
   1b0d0:	ldar	w1, [x1]
   1b0d4:	cbnz	w1, 1b058 <simpler::hbg::prg::Executor::observe(unsigned long)+0x90>
   1b0d8:	cbnz	w25, 1b148 <simpler::hbg::prg::Executor::observe(unsigned long)+0x180>
   1b0dc:	ldrb	w0, [x21, #28]
   1b0e0:	ldr	w1, [x21, #40]
   1b0e4:	cbnz	w0, 1b20c <simpler::hbg::prg::Executor::observe(unsigned long)+0x244>
   1b0e8:	cmp	w23, w1
   1b0ec:	b.ls	1b20c <simpler::hbg::prg::Executor::observe(unsigned long)+0x244>  // b.plast
   1b0f0:	ldr	x0, [x20, #80]
   1b0f4:	ldr	w0, [x0, w1, uxtw #2]
   1b0f8:	cmn	w0, #0x1
   1b0fc:	b.eq	1b308 <simpler::hbg::prg::Executor::observe(unsigned long)+0x340>  // b.none
   1b100:	ldr	w0, [x21, #60]
   1b104:	cbnz	w0, 1b308 <simpler::hbg::prg::Executor::observe(unsigned long)+0x340>
   1b108:	ldp	w1, w0, [x21, #48]
   1b10c:	cmp	w1, w0
   1b110:	b.ne	1b308 <simpler::hbg::prg::Executor::observe(unsigned long)+0x340>  // b.any
   1b114:	ldr	w0, [x20, #160]
   1b118:	mov	w1, #0x1                   	// #1
   1b11c:	strb	w1, [x21, #28]
   1b120:	cbz	w0, 1b308 <simpler::hbg::prg::Executor::observe(unsigned long)+0x340>
   1b124:	ldr	w1, [x21, #16]
   1b128:	mov	w0, #0x1                   	// #1
   1b12c:	ldp	x24, x25, [x29, #56]
   1b130:	add	w1, w1, w0
   1b134:	ldr	x19, [x29, #16]
   1b138:	ldr	x26, [x29, #72]
   1b13c:	stp	w1, w0, [x21, #16]
   1b140:	b	1b228 <simpler::hbg::prg::Executor::observe(unsigned long)+0x260>
   1b144:	nop
   1b148:	add	x0, x20, #0x100
   1b14c:	ldr	w3, [x0]
   1b150:	add	x0, x20, #0xc0
   1b154:	ldr	w2, [x0]
   1b158:	ldr	x0, [x21, #96]
   1b15c:	udiv	x24, x24, x25
   1b160:	ldrb	w4, [x21, #29]
   1b164:	ldr	w5, [x20, #160]
   1b168:	ldr	w1, [x21, #40]
   1b16c:	udiv	x25, x0, x25
   1b170:	cbz	w4, 1b194 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1cc>
   1b174:	ldr	x4, [x20, #448]
   1b178:	ldr	x0, [x21, #8]
   1b17c:	eor	x6, x24, x4
   1b180:	and	x24, x24, x4
   1b184:	eor	x4, x25, x0
   1b188:	and	x25, x25, x0
   1b18c:	add	x24, x24, x6, lsr #1
   1b190:	add	x25, x25, x4, lsr #1
   1b194:	str	x24, [x20, #448]
   1b198:	cmp	w1, w2
   1b19c:	mov	w0, #0x1                   	// #1
   1b1a0:	csel	w2, w1, w2, cs	// cs = hs, nlast
   1b1a4:	strb	w0, [x21, #29]
   1b1a8:	cmp	w2, w3
   1b1ac:	strb	w0, [x21, #28]
   1b1b0:	ccmp	x25, x24, #0x2, cc	// cc = lo, ul, last
   1b1b4:	str	x25, [x21, #8]
   1b1b8:	b.cc	1b2c0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2f8>  // b.lo, b.ul, b.last
   1b1bc:	cmp	w1, w3
   1b1c0:	b.cs	1b1d8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x210>  // b.hs, b.nlast
   1b1c4:	cmp	x25, x24
   1b1c8:	b.ls	1b204 <simpler::hbg::prg::Executor::observe(unsigned long)+0x23c>  // b.plast
   1b1cc:	sub	x24, x25, x24
   1b1d0:	cmp	x24, x25, lsr #2
   1b1d4:	b.ls	1b204 <simpler::hbg::prg::Executor::observe(unsigned long)+0x23c>  // b.plast
   1b1d8:	ldr	w0, [x21, #24]
   1b1dc:	tbz	w0, #31, 1b31c <simpler::hbg::prg::Executor::observe(unsigned long)+0x354>
   1b1e0:	ldr	w0, [x21, #20]
   1b1e4:	mov	w2, #0xfffffffe            	// #-2
   1b1e8:	str	w2, [x21, #24]
   1b1ec:	cbz	w0, 1b204 <simpler::hbg::prg::Executor::observe(unsigned long)+0x23c>
   1b1f0:	ldr	w2, [x21, #16]
   1b1f4:	sub	w0, w0, #0x1
   1b1f8:	str	w0, [x21, #20]
   1b1fc:	add	w0, w2, #0x1
   1b200:	str	w0, [x21, #16]
   1b204:	str	wzr, [x21, #24]
   1b208:	str	xzr, [x21, #96]
   1b20c:	mov	w0, #0x0                   	// #0
   1b210:	cmp	w23, w1
   1b214:	ldp	x24, x25, [x29, #56]
   1b218:	ldr	x19, [x29, #16]
   1b21c:	ldr	x26, [x29, #72]
   1b220:	b.eq	1b228 <simpler::hbg::prg::Executor::observe(unsigned long)+0x260>  // b.none
   1b224:	ldr	w0, [x21, #20]
   1b228:	add	x20, x20, #0x140
   1b22c:	ldr	w1, [x20]
   1b230:	cmp	w0, w1
   1b234:	b.eq	1b290 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2c8>  // b.none
   1b238:	stlr	w0, [x20]
   1b23c:	ldr	x20, [x29, #24]
   1b240:	ldr	x22, [x29, #40]
   1b244:	ldr	x21, [sp, #32]
   1b248:	ldr	x23, [sp, #48]
   1b24c:	ldp	x29, x30, [sp], #80
   1b250:	ret
   1b254:	nop
   1b258:	ldr	x2, [x20, #80]
   1b25c:	mov	w0, w3
   1b260:	ldr	w2, [x2, x0, lsl #2]
   1b264:	cmn	w2, #0x1
   1b268:	b.eq	1b278 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2b0>  // b.none
   1b26c:	ldp	w4, w2, [x21, #48]
   1b270:	cmp	w4, w2
   1b274:	b.eq	1b2a8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2e0>  // b.none
   1b278:	cmp	w3, w23
   1b27c:	b.cs	1b224 <simpler::hbg::prg::Executor::observe(unsigned long)+0x25c>  // b.hs, b.nlast
   1b280:	stp	x24, x25, [x29, #56]
   1b284:	str	x19, [x29, #16]
   1b288:	str	x26, [x29, #72]
   1b28c:	b	1b034 <simpler::hbg::prg::Executor::observe(unsigned long)+0x6c>
   1b290:	ldr	x20, [x29, #24]
   1b294:	ldr	x22, [x29, #40]
   1b298:	ldr	x21, [sp, #32]
   1b29c:	ldr	x23, [sp, #48]
   1b2a0:	ldp	x29, x30, [sp], #80
   1b2a4:	ret
   1b2a8:	ldr	x2, [x21, #88]
   1b2ac:	cmp	w3, w23
   1b2b0:	add	x1, x2, x1
   1b2b4:	str	x1, [x21, #88]
   1b2b8:	b.cc	1b280 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2b8>  // b.lo, b.ul, b.last
   1b2bc:	b	1b224 <simpler::hbg::prg::Executor::observe(unsigned long)+0x25c>
   1b2c0:	sub	x0, x24, x25
   1b2c4:	cmp	x0, x24, lsr #2
   1b2c8:	b.ls	1b1bc <simpler::hbg::prg::Executor::observe(unsigned long)+0x1f4>  // b.plast
   1b2cc:	ldr	w0, [x21, #24]
   1b2d0:	cmp	w0, #0x0
   1b2d4:	b.le	1b32c <simpler::hbg::prg::Executor::observe(unsigned long)+0x364>
   1b2d8:	mov	w2, #0x2                   	// #2
   1b2dc:	ldr	w0, [x21, #20]
   1b2e0:	str	w2, [x21, #24]
   1b2e4:	cmp	w5, w0
   1b2e8:	b.ls	1b204 <simpler::hbg::prg::Executor::observe(unsigned long)+0x23c>  // b.plast
   1b2ec:	ldr	w2, [x21, #16]
   1b2f0:	add	w0, w0, #0x1
   1b2f4:	str	wzr, [x21, #24]
   1b2f8:	str	w0, [x21, #20]
   1b2fc:	add	w0, w2, #0x1
   1b300:	str	w0, [x21, #16]
   1b304:	b	1b208 <simpler::hbg::prg::Executor::observe(unsigned long)+0x240>
   1b308:	ldp	x24, x25, [x29, #56]
   1b30c:	ldr	w0, [x21, #20]
   1b310:	ldr	x19, [x29, #16]
   1b314:	ldr	x26, [x29, #72]
   1b318:	b	1b228 <simpler::hbg::prg::Executor::observe(unsigned long)+0x260>
   1b31c:	mov	w0, #0xffffffff            	// #-1
   1b320:	str	xzr, [x21, #96]
   1b324:	str	w0, [x21, #24]
   1b328:	b	1b20c <simpler::hbg::prg::Executor::observe(unsigned long)+0x244>
   1b32c:	mov	w0, #0x1                   	// #1
   1b330:	str	xzr, [x21, #96]
   1b334:	str	w0, [x21, #24]
   1b338:	b	1b20c <simpler::hbg::prg::Executor::observe(unsigned long)+0x244>
   1b33c:	nop
000000000001b340 <simpler::hbg::prg::Executor::finish(unsigned int)>:
   1b340:	ldr	x3, [x0, #8]
   1b344:	ldr	w3, [x3, #36]
   1b348:	cmp	w3, w1
   1b34c:	b.ls	1b3b8 <simpler::hbg::prg::Executor::finish(unsigned int)+0x78>  // b.plast
   1b350:	stp	x29, x30, [sp, #-48]!
   1b354:	mov	w5, w1
   1b358:	mov	x29, sp
   1b35c:	ldr	x3, [x0, #72]
   1b360:	str	x19, [sp, #16]
   1b364:	mov	x19, x0
   1b368:	ldrb	w4, [x3, w1, uxtw]
   1b36c:	cbnz	w4, 1b3a4 <simpler::hbg::prg::Executor::finish(unsigned int)+0x64>
   1b370:	stp	x20, x21, [x29, #24]
   1b374:	lsl	x20, x5, #4
   1b378:	ldr	x5, [x0, #64]
   1b37c:	str	x22, [x29, #40]
   1b380:	ldr	x22, [x0, #16]
   1b384:	add	x21, x22, x20
   1b388:	ldr	w4, [x21, #12]
   1b38c:	add	x4, x5, x4, lsl #3
   1b390:	ldrb	w4, [x4, #4]
   1b394:	cmp	w4, #0x2
   1b398:	b.eq	1b3c0 <simpler::hbg::prg::Executor::finish(unsigned int)+0x80>  // b.none
   1b39c:	ldp	x20, x21, [x29, #24]
   1b3a0:	ldr	x22, [x29, #40]
   1b3a4:	mov	w0, #0x0                   	// #0
   1b3a8:	ldr	x19, [sp, #16]
   1b3ac:	ldp	x29, x30, [sp], #48
   1b3b0:	ret
   1b3b4:	nop
   1b3b8:	mov	w0, #0x0                   	// #0
   1b3bc:	ret
   1b3c0:	mov	w2, #0x1                   	// #1
   1b3c4:	strb	w2, [x3, w1, uxtw]
   1b3c8:	mov	w2, #0x14                  	// #20
   1b3cc:	ldr	w4, [x22, x20]
   1b3d0:	ldr	w3, [x0, #504]
   1b3d4:	ldr	x5, [x0, #24]
   1b3d8:	add	w3, w3, #0x1
   1b3dc:	str	w3, [x0, #504]
   1b3e0:	umull	x2, w4, w2
   1b3e4:	add	x3, x5, x2
   1b3e8:	ldr	w2, [x5, x2]
   1b3ec:	ldr	w5, [x3, #4]
   1b3f0:	add	w2, w2, w5
   1b3f4:	sub	w2, w2, #0x1
   1b3f8:	cmp	w1, w2
   1b3fc:	b.eq	1b498 <simpler::hbg::prg::Executor::finish(unsigned int)+0x158>  // b.none
   1b400:	ldr	w4, [x21, #8]
   1b404:	cbz	w4, 1b488 <simpler::hbg::prg::Executor::finish(unsigned int)+0x148>
   1b408:	ldr	x0, [x19, #40]
   1b40c:	ldr	w1, [x21, #4]
   1b410:	ldr	x2, [x19, #64]
   1b414:	ldr	w1, [x0, x1, lsl #2]
   1b418:	ubfiz	x0, x1, #3, #32
   1b41c:	add	x3, x2, x0
   1b420:	ldr	w0, [x2, x0]
   1b424:	cbz	w0, 1b39c <simpler::hbg::prg::Executor::finish(unsigned int)+0x5c>
   1b428:	mov	w20, #0x0                   	// #0
   1b42c:	b	1b460 <simpler::hbg::prg::Executor::finish(unsigned int)+0x120>
   1b430:	add	w20, w20, #0x1
   1b434:	cmp	w20, w4
   1b438:	b.cs	1b488 <simpler::hbg::prg::Executor::finish(unsigned int)+0x148>  // b.hs, b.nlast
   1b43c:	ldr	w0, [x21, #4]
   1b440:	ldr	x1, [x19, #40]
   1b444:	add	w0, w20, w0
   1b448:	ldr	x2, [x19, #64]
   1b44c:	ldr	w1, [x1, x0, lsl #2]
   1b450:	ubfiz	x0, x1, #3, #32
   1b454:	add	x3, x2, x0
   1b458:	ldr	w0, [x2, x0]
   1b45c:	cbz	w0, 1b39c <simpler::hbg::prg::Executor::finish(unsigned int)+0x5c>
   1b460:	ldrb	w2, [x3, #4]
   1b464:	cbnz	w2, 1b430 <simpler::hbg::prg::Executor::finish(unsigned int)+0xf0>
   1b468:	sub	w0, w0, #0x1
   1b46c:	str	w0, [x3]
   1b470:	cbnz	w0, 1b430 <simpler::hbg::prg::Executor::finish(unsigned int)+0xf0>
   1b474:	mov	x0, x19
   1b478:	bl	1af40 <simpler::hbg::prg::Executor::expose(unsigned int)>
   1b47c:	ldr	w4, [x21, #8]
   1b480:	b	1b430 <simpler::hbg::prg::Executor::finish(unsigned int)+0xf0>
   1b484:	nop
   1b488:	mov	w0, #0x1                   	// #1
   1b48c:	ldr	x22, [x29, #40]
   1b490:	ldp	x20, x21, [x29, #24]
   1b494:	b	1b3a8 <simpler::hbg::prg::Executor::finish(unsigned int)+0x68>
   1b498:	ldr	w1, [x3, #16]
   1b49c:	cbnz	w1, 1b558 <simpler::hbg::prg::Executor::finish(unsigned int)+0x218>
   1b4a0:	ldr	x0, [x19]
   1b4a4:	ldr	x0, [x0]
   1b4a8:	ldr	x0, [x0]
   1b4ac:	ldr	x1, [x0, #8]
   1b4b0:	mov	w0, #0x2                   	// #2
   1b4b4:	add	x4, x1, w4, sxtw
   1b4b8:	stlrb	w0, [x4]
   1b4bc:	ldr	x1, [x19, #8]
   1b4c0:	ldr	w0, [x19, #492]
   1b4c4:	ldr	w5, [x1, #44]
   1b4c8:	cmp	w5, w0
   1b4cc:	b.ls	1b538 <simpler::hbg::prg::Executor::finish(unsigned int)+0x1f8>  // b.plast
   1b4d0:	mov	w3, #0x14                  	// #20
   1b4d4:	ldr	x2, [x19, #24]
   1b4d8:	ldr	x6, [x19, #72]
   1b4dc:	umull	x1, w0, w3
   1b4e0:	add	x7, x2, x1
   1b4e4:	ldr	w4, [x2, x1]
   1b4e8:	ldr	w1, [x7, #4]
   1b4ec:	add	w1, w1, w4
   1b4f0:	sub	w1, w1, #0x1
   1b4f4:	ldrb	w1, [x6, w1, uxtw]
   1b4f8:	cbz	w1, 1b538 <simpler::hbg::prg::Executor::finish(unsigned int)+0x1f8>
   1b4fc:	add	w0, w0, #0x1
   1b500:	umaddl	x3, w0, w3, x2
   1b504:	b	1b52c <simpler::hbg::prg::Executor::finish(unsigned int)+0x1ec>
   1b508:	mov	x2, x3
   1b50c:	add	w4, w0, #0x1
   1b510:	add	x3, x3, #0x14
   1b514:	ldp	w1, w2, [x2]
   1b518:	add	w1, w1, w2
   1b51c:	sub	w1, w1, #0x1
   1b520:	ldrb	w1, [x6, w1, uxtw]
   1b524:	cbz	w1, 1b538 <simpler::hbg::prg::Executor::finish(unsigned int)+0x1f8>
   1b528:	mov	w0, w4
   1b52c:	str	w0, [x19, #492]
   1b530:	cmp	w5, w0
   1b534:	b.ne	1b508 <simpler::hbg::prg::Executor::finish(unsigned int)+0x1c8>  // b.any
   1b538:	ldr	w2, [x19, #156]
   1b53c:	add	x1, x19, #0x100
   1b540:	add	w0, w0, w2
   1b544:	cmp	w0, w5
   1b548:	csel	w0, w0, w5, ls	// ls = plast
   1b54c:	stlr	w0, [x1]
   1b550:	b	1b400 <simpler::hbg::prg::Executor::finish(unsigned int)+0xc0>
   1b554:	nop
   1b558:	mov	w1, w4
   1b55c:	bl	1a808 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1b560:	ldrb	w2, [x0, #59]
   1b564:	ldr	x1, [x0, #32]
   1b568:	cmp	w2, #0x2
   1b56c:	b.eq	1b584 <simpler::hbg::prg::Executor::finish(unsigned int)+0x244>  // b.none
   1b570:	mov	x0, #0x4                   	// #4
   1b574:	str	wzr, [x0]
   1b578:	mov	x0, #0x0                   	// #0
   1b57c:	ldr	w0, [x0, #20]
   1b580:	brk	#0x3e8
   1b584:	add	x0, x1, #0x4
   1b588:	str	wzr, [x0]
   1b58c:	add	x0, x1, #0x8
   1b590:	ldr	w2, [x1, #20]
   1b594:	str	w2, [x0]
   1b598:	ldrb	w0, [x1]
   1b59c:	and	w0, w0, #0xff
   1b5a0:	and	w2, w0, #0xfffffff8
   1b5a4:	and	w0, w0, #0xff
   1b5a8:	orr	w2, w2, #0x2
   1b5ac:	ldxrb	w3, [x1]
   1b5b0:	cmp	w3, w0
   1b5b4:	b.ne	1b5c0 <simpler::hbg::prg::Executor::finish(unsigned int)+0x280>  // b.any
   1b5b8:	stlxrb	w4, w2, [x1]
   1b5bc:	cmp	w4, #0x0
   1b5c0:	and	w0, w3, #0xff
   1b5c4:	b.ne	1b5a0 <simpler::hbg::prg::Executor::finish(unsigned int)+0x260>  // b.any
   1b5c8:	ldr	w4, [x22, x20]
   1b5cc:	b	1b4a0 <simpler::hbg::prg::Executor::finish(unsigned int)+0x160>
000000000001b5d0 <simpler::hbg::prg::Executor::finish_hardware(ChipTaskSlotState&)>:
   1b5d0:	ldur	x2, [x1, #-64]
   1b5d4:	ldr	x6, [x0, #8]
   1b5d8:	lsr	x5, x2, #62
   1b5dc:	ubfx	x3, x2, #32, #20
   1b5e0:	cmp	x5, #0x0
   1b5e4:	ldr	w6, [x6, #44]
   1b5e8:	csel	w3, w2, w3, eq	// eq = none
   1b5ec:	cmp	w6, w3
   1b5f0:	b.ls	1b658 <simpler::hbg::prg::Executor::finish_hardware(ChipTaskSlotState&)+0x88>  // b.plast
   1b5f4:	stp	x29, x30, [sp, #-48]!
   1b5f8:	mov	x29, sp
   1b5fc:	ldr	w6, [x0, #508]
   1b600:	str	x20, [sp, #24]
   1b604:	mov	x20, x0
   1b608:	cbz	w6, 1b648 <simpler::hbg::prg::Executor::finish_hardware(ChipTaskSlotState&)+0x78>
   1b60c:	mov	w7, #0x14                  	// #20
   1b610:	ldr	x6, [x0, #24]
   1b614:	cmp	x5, #0x0
   1b618:	str	x19, [x29, #16]
   1b61c:	umull	x3, w3, w7
   1b620:	add	x5, x6, x3
   1b624:	ldr	w19, [x6, x3]
   1b628:	ldr	w3, [x5, #4]
   1b62c:	add	w2, w19, w2
   1b630:	add	w3, w19, w3
   1b634:	csel	w19, w2, w19, ne	// ne = any
   1b638:	sub	w2, w3, #0x1
   1b63c:	cmp	w2, w19
   1b640:	b.cs	1b660 <simpler::hbg::prg::Executor::finish_hardware(ChipTaskSlotState&)+0x90>  // b.hs, b.nlast
   1b644:	ldr	x19, [x29, #16]
   1b648:	mov	w0, #0x0                   	// #0
   1b64c:	ldr	x20, [sp, #24]
   1b650:	ldp	x29, x30, [sp], #48
   1b654:	ret
   1b658:	mov	w0, #0x0                   	// #0
   1b65c:	ret
   1b660:	str	x21, [x29, #32]
   1b664:	mov	x21, x1
   1b668:	mov	w1, w19
   1b66c:	bl	1a828 <simpler::hbg::prg::Executor::task(unsigned int)>
   1b670:	cmp	x21, x0
   1b674:	b.eq	1b688 <simpler::hbg::prg::Executor::finish_hardware(ChipTaskSlotState&)+0xb8>  // b.none
   1b678:	ldr	x19, [x29, #16]
   1b67c:	ldr	x21, [x29, #32]
   1b680:	b	1b648 <simpler::hbg::prg::Executor::finish_hardware(ChipTaskSlotState&)+0x78>
   1b684:	nop
   1b688:	ldr	w2, [x20, #508]
   1b68c:	mov	w1, w19
   1b690:	ldr	x21, [x29, #32]
   1b694:	mov	x0, x20
   1b698:	ldr	x19, [x29, #16]
   1b69c:	sub	w2, w2, #0x1
   1b6a0:	str	w2, [x20, #508]
   1b6a4:	ldr	x20, [sp, #24]
   1b6a8:	ldp	x29, x30, [sp], #48
   1b6ac:	b	1b340 <simpler::hbg::prg::Executor::finish(unsigned int)>
000000000001b6b0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)::{lambda(void*, ChipTaskSlotState&)#1}::_FUN(void*, ChipTaskSlotState&)>:
   1b6b0:	dsb	ld
   1b6b4:	b	1b5d0 <simpler::hbg::prg::Executor::finish_hardware(ChipTaskSlotState&)>
000000000001b6b8 <simpler::hbg::prg::Executor::release(unsigned int)>:
   1b6b8:	stp	x29, x30, [sp, #-144]!
   1b6bc:	mov	w2, #0x24                  	// #36
   1b6c0:	mov	x29, sp
   1b6c4:	umull	x2, w1, w2
   1b6c8:	ldr	x3, [x0, #32]
   1b6cc:	str	x20, [sp, #24]
   1b6d0:	add	x20, x3, x2
   1b6d4:	ldrb	w4, [x20, #32]
   1b6d8:	cbz	w4, 1b9f8 <simpler::hbg::prg::Executor::release(unsigned int)+0x340>
   1b6dc:	stp	x22, x23, [x29, #40]
   1b6e0:	mov	w23, w1
   1b6e4:	ldr	w22, [x20, #24]
   1b6e8:	str	x19, [x29, #16]
   1b6ec:	mov	x19, x0
   1b6f0:	ldrb	w0, [x20, #34]
   1b6f4:	cmp	w22, #0x40
   1b6f8:	stp	x24, x25, [x29, #56]
   1b6fc:	mov	x24, #0x1                   	// #1
   1b700:	mov	x25, #0xffffffffffffffff    	// #-1
   1b704:	lsl	x22, x24, x22
   1b708:	add	x22, x22, x25
   1b70c:	csel	x22, x22, x25, cc	// cc = lo, ul, last
   1b710:	cbz	w0, 1b7c0 <simpler::hbg::prg::Executor::release(unsigned int)+0x108>
   1b714:	dsb	ld
   1b718:	ldr	w0, [x20, #24]
   1b71c:	cbz	w0, 1b7bc <simpler::hbg::prg::Executor::release(unsigned int)+0x104>
   1b720:	ubfiz	x0, x23, #2, #32
   1b724:	str	x28, [x29, #88]
   1b728:	str	x0, [x29, #112]
   1b72c:	mov	w28, #0x0                   	// #0
   1b730:	add	x0, x29, #0x88
   1b734:	stp	x26, x27, [x29, #72]
   1b738:	str	x21, [x29, #32]
   1b73c:	str	w25, [x29, #108]
   1b740:	str	x0, [x29, #120]
   1b744:	b	1b788 <simpler::hbg::prg::Executor::release(unsigned int)+0xd0>
   1b748:	ldr	x0, [x19, #48]
   1b74c:	add	w21, w28, w1
   1b750:	ldr	w21, [x0, x21, lsl #2]
   1b754:	ldr	w2, [x19, #516]
   1b758:	mov	w1, w21
   1b75c:	mov	x0, x19
   1b760:	add	w2, w2, #0x1
   1b764:	str	w2, [x19, #516]
   1b768:	bl	1a828 <simpler::hbg::prg::Executor::task(unsigned int)>
   1b76c:	add	x27, x0, #0xc0
   1b770:	ldrb	w25, [x27, #17]
   1b774:	cbnz	w25, 1b8f8 <simpler::hbg::prg::Executor::release(unsigned int)+0x240>
   1b778:	ldr	w0, [x20, #24]
   1b77c:	add	w28, w28, #0x1
   1b780:	cmp	w0, w28
   1b784:	b.ls	1b7b0 <simpler::hbg::prg::Executor::release(unsigned int)+0xf8>  // b.plast
   1b788:	ldr	w0, [x20, #12]
   1b78c:	ldr	w1, [x20]
   1b790:	cbz	w0, 1b748 <simpler::hbg::prg::Executor::release(unsigned int)+0x90>
   1b794:	udiv	w21, w28, w0
   1b798:	ldp	w2, w4, [x20, #4]
   1b79c:	msub	w0, w21, w0, w28
   1b7a0:	mul	w0, w0, w4
   1b7a4:	madd	w21, w21, w2, w0
   1b7a8:	add	w21, w21, w1
   1b7ac:	b	1b754 <simpler::hbg::prg::Executor::release(unsigned int)+0x9c>
   1b7b0:	ldp	x26, x27, [x29, #72]
   1b7b4:	ldr	x21, [x29, #32]
   1b7b8:	ldr	x28, [x29, #88]
   1b7bc:	cbz	x22, 1ba94 <simpler::hbg::prg::Executor::release(unsigned int)+0x3dc>
   1b7c0:	fmov	d0, x22
   1b7c4:	ldr	w0, [x20, #16]
   1b7c8:	cnt	v0.8b, v0.8b
   1b7cc:	addv	b0, v0.8b
   1b7d0:	umov	w1, v0.b[0]
   1b7d4:	and	x1, x1, #0xff
   1b7d8:	cbz	w0, 1b820 <simpler::hbg::prg::Executor::release(unsigned int)+0x168>
   1b7dc:	ldr	x2, [x19, #24]
   1b7e0:	mov	w3, #0x14                  	// #20
   1b7e4:	umaddl	x4, w0, w3, x2
   1b7e8:	ldr	w4, [x4, #16]
   1b7ec:	cbz	w4, 1b820 <simpler::hbg::prg::Executor::release(unsigned int)+0x168>
   1b7f0:	sub	w0, w0, #0x1
   1b7f4:	umull	x0, w0, w3
   1b7f8:	add	x3, x2, x0
   1b7fc:	ldr	w4, [x3, #16]
   1b800:	cbz	w4, 1b820 <simpler::hbg::prg::Executor::release(unsigned int)+0x168>
   1b804:	ldr	w0, [x2, x0]
   1b808:	ldr	w3, [x3, #4]
   1b80c:	ldr	x2, [x19, #72]
   1b810:	add	w0, w0, w3
   1b814:	sub	w0, w0, #0x1
   1b818:	ldrb	w0, [x2, w0, uxtw]
   1b81c:	cbz	w0, 1bb0c <simpler::hbg::prg::Executor::release(unsigned int)+0x454>
   1b820:	ldr	w2, [x19, #508]
   1b824:	ldrb	w0, [x20, #33]
   1b828:	add	w1, w2, w1
   1b82c:	str	w1, [x19, #508]
   1b830:	cbz	w0, 1ba18 <simpler::hbg::prg::Executor::release(unsigned int)+0x360>
   1b834:	ldrb	w1, [x19, #484]
   1b838:	cbnz	w1, 1b8d8 <simpler::hbg::prg::Executor::release(unsigned int)+0x220>
   1b83c:	ldr	w1, [x19, #480]
   1b840:	cmn	w1, #0x1
   1b844:	b.eq	1b8d8 <simpler::hbg::prg::Executor::release(unsigned int)+0x220>  // b.none
   1b848:	add	w1, w1, #0x1
   1b84c:	str	w1, [x19, #480]
   1b850:	add	x1, x19, #0xc0
   1b854:	mov	w2, #0x1                   	// #1
   1b858:	strb	w2, [x19, #484]
   1b85c:	ldaxr	w2, [x1]
   1b860:	orr	w2, w2, #0x80000000
   1b864:	stlxr	w3, w2, [x1]
   1b868:	cbnz	w3, 1b85c <simpler::hbg::prg::Executor::release(unsigned int)+0x1a4>
   1b86c:	ldr	x5, [x19, #8]
   1b870:	ldr	w1, [x5, #12]
   1b874:	str	w23, [x19, #392]
   1b878:	cbz	w1, 1b8a4 <simpler::hbg::prg::Executor::release(unsigned int)+0x1ec>
   1b87c:	ldp	x6, x7, [x19, #112]
   1b880:	mov	w1, #0x0                   	// #0
   1b884:	ubfiz	x2, x1, #6, #32
   1b888:	add	x3, x6, x2
   1b88c:	ldr	w4, [x3]
   1b890:	ldr	w3, [x5, #12]
   1b894:	add	w1, w1, #0x1
   1b898:	str	w4, [x7, x2]
   1b89c:	cmp	w1, w3
   1b8a0:	b.cc	1b884 <simpler::hbg::prg::Executor::release(unsigned int)+0x1cc>  // b.lo, b.ul, b.last
   1b8a4:	add	x1, x19, #0x180
   1b8a8:	ldr	w2, [x19, #480]
   1b8ac:	stlr	w2, [x1]
   1b8b0:	b	1b8dc <simpler::hbg::prg::Executor::release(unsigned int)+0x224>
   1b8b4:	nop
   1b8b8:	mov	w1, w21
   1b8bc:	mov	x0, x19
   1b8c0:	bl	1b340 <simpler::hbg::prg::Executor::finish(unsigned int)>
   1b8c4:	tst	w0, #0xff
   1b8c8:	b.ne	1b778 <simpler::hbg::prg::Executor::release(unsigned int)+0xc0>  // b.any
   1b8cc:	ldp	x26, x27, [x29, #72]
   1b8d0:	ldr	x21, [x29, #32]
   1b8d4:	ldr	x28, [x29, #88]
   1b8d8:	mov	w0, #0x0                   	// #0
   1b8dc:	ldp	x22, x23, [x29, #40]
   1b8e0:	ldp	x24, x25, [x29, #56]
   1b8e4:	ldr	x19, [x29, #16]
   1b8e8:	ldr	x20, [sp, #24]
   1b8ec:	ldp	x29, x30, [sp], #144
   1b8f0:	ret
   1b8f4:	nop
   1b8f8:	ldr	x1, [x0, #192]
   1b8fc:	ldr	x0, [x29, #120]
   1b900:	ldrb	w26, [x27, #16]
   1b904:	str	xzr, [x29, #136]
   1b908:	and	x2, x26, #0xff
   1b90c:	bl	8da0 <memcpy@plt>
   1b910:	lsl	w6, w26, #3
   1b914:	cmp	w6, #0x3f
   1b918:	b.hi	1b934 <simpler::hbg::prg::Executor::release(unsigned int)+0x27c>  // b.pmore
   1b91c:	ldr	x0, [x29, #136]
   1b920:	mov	w1, #0x40                  	// #64
   1b924:	sub	w6, w1, w6
   1b928:	lsl	x0, x0, x6
   1b92c:	asr	x6, x0, x6
   1b930:	str	x6, [x29, #136]
   1b934:	cmp	w25, #0x3
   1b938:	b.eq	1bae0 <simpler::hbg::prg::Executor::release(unsigned int)+0x428>  // b.none
   1b93c:	b.ls	1b9c0 <simpler::hbg::prg::Executor::release(unsigned int)+0x308>  // b.plast
   1b940:	cmp	w25, #0x5
   1b944:	b.eq	1bac8 <simpler::hbg::prg::Executor::release(unsigned int)+0x410>  // b.none
   1b948:	b.cc	1bab0 <simpler::hbg::prg::Executor::release(unsigned int)+0x3f8>  // b.lo, b.ul, b.last
   1b94c:	cmp	w25, #0x6
   1b950:	b.ne	1b778 <simpler::hbg::prg::Executor::release(unsigned int)+0xc0>  // b.any
   1b954:	ldr	x0, [x29, #136]
   1b958:	ldr	x1, [x27, #8]
   1b95c:	cmp	x1, x0
   1b960:	cset	w0, ge	// ge = tcont
   1b964:	cbnz	w0, 1b778 <simpler::hbg::prg::Executor::release(unsigned int)+0xc0>
   1b968:	ldr	x1, [x19, #8]
   1b96c:	lsl	x2, x24, x28
   1b970:	ldr	w0, [x19, #512]
   1b974:	bic	x22, x22, x2
   1b978:	add	w0, w0, #0x1
   1b97c:	str	w0, [x19, #512]
   1b980:	ldrb	w0, [x1, #28]
   1b984:	cmp	w0, #0x1
   1b988:	b.ne	1b8b8 <simpler::hbg::prg::Executor::release(unsigned int)+0x200>  // b.any
   1b98c:	ldr	w0, [x20, #24]
   1b990:	cmp	w0, #0x1
   1b994:	b.ne	1b8cc <simpler::hbg::prg::Executor::release(unsigned int)+0x214>  // b.any
   1b998:	ldr	x1, [x29, #112]
   1b99c:	ldr	x0, [x19, #96]
   1b9a0:	ldr	w2, [x29, #108]
   1b9a4:	str	w2, [x0, x1]
   1b9a8:	ldr	w1, [x19, #532]
   1b9ac:	cmn	w1, #0x1
   1b9b0:	b.eq	1b9e8 <simpler::hbg::prg::Executor::release(unsigned int)+0x330>  // b.none
   1b9b4:	str	w23, [x0, w1, uxtw #2]
   1b9b8:	str	w23, [x19, #532]
   1b9bc:	b	1b778 <simpler::hbg::prg::Executor::release(unsigned int)+0xc0>
   1b9c0:	cmp	w25, #0x1
   1b9c4:	b.eq	1baf8 <simpler::hbg::prg::Executor::release(unsigned int)+0x440>  // b.none
   1b9c8:	cmp	w25, #0x2
   1b9cc:	b.ne	1b778 <simpler::hbg::prg::Executor::release(unsigned int)+0xc0>  // b.any
   1b9d0:	ldr	x0, [x29, #136]
   1b9d4:	ldr	x1, [x27, #8]
   1b9d8:	cmp	x1, x0
   1b9dc:	cset	w0, ne	// ne = any
   1b9e0:	b	1b964 <simpler::hbg::prg::Executor::release(unsigned int)+0x2ac>
   1b9e4:	nop
   1b9e8:	str	w23, [x19, #528]
   1b9ec:	str	w23, [x19, #532]
   1b9f0:	b	1b778 <simpler::hbg::prg::Executor::release(unsigned int)+0xc0>
   1b9f4:	nop
   1b9f8:	ldr	w4, [x20, #12]
   1b9fc:	ldr	w1, [x3, x2]
   1ba00:	cbnz	w4, 1ba0c <simpler::hbg::prg::Executor::release(unsigned int)+0x354>
   1ba04:	ldr	x2, [x0, #48]
   1ba08:	ldr	w1, [x2, w1, uxtw #2]
   1ba0c:	ldr	x20, [sp, #24]
   1ba10:	ldp	x29, x30, [sp], #144
   1ba14:	b	1b340 <simpler::hbg::prg::Executor::finish(unsigned int)>
   1ba18:	ldr	x0, [x19, #8]
   1ba1c:	ldr	w2, [x0, #12]
   1ba20:	ldr	w6, [x0, #52]
   1ba24:	cbz	w2, 1ba94 <simpler::hbg::prg::Executor::release(unsigned int)+0x3dc>
   1ba28:	mov	w1, #0x0                   	// #0
   1ba2c:	madd	w0, w2, w23, w1
   1ba30:	ldr	x4, [x19, #56]
   1ba34:	ubfiz	x5, x1, #6, #32
   1ba38:	lsl	x0, x0, #4
   1ba3c:	ldr	x0, [x4, x0]
   1ba40:	ands	x0, x22, x0
   1ba44:	b.eq	1ba88 <simpler::hbg::prg::Executor::release(unsigned int)+0x3d0>  // b.none
   1ba48:	ldr	x3, [x19, #112]
   1ba4c:	add	x3, x3, x5
   1ba50:	ldr	w4, [x3]
   1ba54:	mov	w2, w4
   1ba58:	add	w5, w4, #0x1
   1ba5c:	cmp	w6, w4
   1ba60:	b.ls	1b8d8 <simpler::hbg::prg::Executor::release(unsigned int)+0x220>  // b.plast
   1ba64:	umaddl	x2, w1, w6, x2
   1ba68:	ldr	x4, [x19, #128]
   1ba6c:	lsl	x2, x2, #4
   1ba70:	add	x7, x4, x2
   1ba74:	str	x0, [x4, x2]
   1ba78:	str	w23, [x7, #8]
   1ba7c:	stlr	w5, [x3]
   1ba80:	ldr	x0, [x19, #8]
   1ba84:	ldr	w2, [x0, #12]
   1ba88:	add	w1, w1, #0x1
   1ba8c:	cmp	w1, w2
   1ba90:	b.cc	1ba2c <simpler::hbg::prg::Executor::release(unsigned int)+0x374>  // b.lo, b.ul, b.last
   1ba94:	ldp	x22, x23, [x29, #40]
   1ba98:	mov	w0, #0x1                   	// #1
   1ba9c:	ldp	x24, x25, [x29, #56]
   1baa0:	ldr	x19, [x29, #16]
   1baa4:	ldr	x20, [sp, #24]
   1baa8:	ldp	x29, x30, [sp], #144
   1baac:	ret
   1bab0:	ldr	x0, [x29, #136]
   1bab4:	ldr	x1, [x27, #8]
   1bab8:	cmp	x1, x0
   1babc:	cset	w0, gt
   1bac0:	b	1b964 <simpler::hbg::prg::Executor::release(unsigned int)+0x2ac>
   1bac4:	nop
   1bac8:	ldr	x0, [x29, #136]
   1bacc:	ldr	x1, [x27, #8]
   1bad0:	cmp	x1, x0
   1bad4:	cset	w0, le
   1bad8:	b	1b964 <simpler::hbg::prg::Executor::release(unsigned int)+0x2ac>
   1badc:	nop
   1bae0:	ldr	x0, [x29, #136]
   1bae4:	ldr	x1, [x27, #8]
   1bae8:	cmp	x1, x0
   1baec:	cset	w0, lt	// lt = tstop
   1baf0:	b	1b964 <simpler::hbg::prg::Executor::release(unsigned int)+0x2ac>
   1baf4:	nop
   1baf8:	ldr	x0, [x29, #136]
   1bafc:	ldr	x1, [x27, #8]
   1bb00:	cmp	x1, x0
   1bb04:	cset	w0, eq	// eq = none
   1bb08:	b	1b964 <simpler::hbg::prg::Executor::release(unsigned int)+0x2ac>
   1bb0c:	ldr	w0, [x19, #520]
   1bb10:	add	w0, w0, w1
   1bb14:	str	w0, [x19, #520]
   1bb18:	b	1b820 <simpler::hbg::prg::Executor::release(unsigned int)+0x168>
   1bb1c:	nop
000000000001bb20 <simpler::hbg::prg::Executor::advance()>:
   1bb20:	ldrb	w3, [x0, #484]
   1bb24:	cbz	w3, 1bb78 <simpler::hbg::prg::Executor::advance()+0x58>
   1bb28:	ldr	x4, [x0, #8]
   1bb2c:	ldr	w1, [x4, #12]
   1bb30:	cbz	w1, 1bbb0 <simpler::hbg::prg::Executor::advance()+0x90>
   1bb34:	mov	w2, #0x0                   	// #0
   1bb38:	cmp	w3, #0x1
   1bb3c:	ldr	w5, [x0, #480]
   1bb40:	ldr	x6, [x0, #120]
   1bb44:	b.ne	1bb5c <simpler::hbg::prg::Executor::advance()+0x3c>  // b.any
   1bb48:	b	1bb8c <simpler::hbg::prg::Executor::advance()+0x6c>
   1bb4c:	nop
   1bb50:	ldr	w1, [x4, #12]
   1bb54:	cmp	w2, w1
   1bb58:	b.cs	1bbb0 <simpler::hbg::prg::Executor::advance()+0x90>  // b.hs, b.nlast
   1bb5c:	ubfiz	x1, x2, #6, #32
   1bb60:	add	x1, x6, x1
   1bb64:	add	x1, x1, #0x8
   1bb68:	ldar	w1, [x1]
   1bb6c:	add	w2, w2, #0x1
   1bb70:	cmp	w1, w5
   1bb74:	b.eq	1bb50 <simpler::hbg::prg::Executor::advance()+0x30>  // b.none
   1bb78:	mov	w0, #0x0                   	// #0
   1bb7c:	ret
   1bb80:	ldr	w1, [x4, #12]
   1bb84:	cmp	w2, w1
   1bb88:	b.cs	1bbb0 <simpler::hbg::prg::Executor::advance()+0x90>  // b.hs, b.nlast
   1bb8c:	ubfiz	x1, x2, #6, #32
   1bb90:	add	x1, x6, x1
   1bb94:	add	x1, x1, #0x4
   1bb98:	ldar	w1, [x1]
   1bb9c:	add	w2, w2, #0x1
   1bba0:	cmp	w5, w1
   1bba4:	b.eq	1bb80 <simpler::hbg::prg::Executor::advance()+0x60>  // b.none
   1bba8:	mov	w0, #0x0                   	// #0
   1bbac:	b	1bb7c <simpler::hbg::prg::Executor::advance()+0x5c>
   1bbb0:	cmp	w3, #0x1
   1bbb4:	b.eq	1bbe8 <simpler::hbg::prg::Executor::advance()+0xc8>  // b.none
   1bbb8:	cmp	w3, #0x2
   1bbbc:	b.ne	1bb78 <simpler::hbg::prg::Executor::advance()+0x58>  // b.any
   1bbc0:	strb	wzr, [x0, #484]
   1bbc4:	cmp	w3, #0x1
   1bbc8:	b.eq	1bbf8 <simpler::hbg::prg::Executor::advance()+0xd8>  // b.none
   1bbcc:	add	x0, x0, #0xc0
   1bbd0:	ldxr	w1, [x0]
   1bbd4:	and	w1, w1, #0x7fffffff
   1bbd8:	stlxr	w2, w1, [x0]
   1bbdc:	cbnz	w2, 1bbd0 <simpler::hbg::prg::Executor::advance()+0xb0>
   1bbe0:	mov	w0, #0x1                   	// #1
   1bbe4:	ret
   1bbe8:	mov	w1, #0x2                   	// #2
   1bbec:	strb	w1, [x0, #484]
   1bbf0:	b	1bbc4 <simpler::hbg::prg::Executor::advance()+0xa4>
   1bbf4:	nop
   1bbf8:	add	x1, x0, #0x184
   1bbfc:	ldr	w0, [x0, #480]
   1bc00:	stlr	w0, [x1]
   1bc04:	mov	w0, w3
   1bc08:	ret
   1bc0c:	nop
000000000001bc10 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)>:
   1bc10:	stp	x29, x30, [sp, #-176]!
   1bc14:	mov	x29, sp
   1bc18:	stp	x25, x26, [sp, #64]
   1bc1c:	mov	x26, x0
   1bc20:	ldr	x0, [x0, #8]
   1bc24:	mov	w25, w2
   1bc28:	stp	x23, x24, [sp, #48]
   1bc2c:	mov	x24, x1
   1bc30:	stp	x19, x20, [sp, #16]
   1bc34:	stp	x21, x22, [sp, #32]
   1bc38:	ldr	w0, [x0, #12]
   1bc3c:	ldr	x2, [x26]
   1bc40:	cbz	w0, 1bcd0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xc0>
   1bc44:	mov	x22, #0xfe40                	// #65088
   1bc48:	mov	w21, #0x0                   	// #0
   1bc4c:	mov	w23, #0xc0                  	// #192
   1bc50:	movk	x22, #0x5, lsl #16
   1bc54:	mov	w19, w21
   1bc58:	umaddl	x20, w21, w23, x22
   1bc5c:	add	x19, x19, x19, lsl #1
   1bc60:	lsl	x19, x19, #6
   1bc64:	b	1bc98 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x88>
   1bc68:	ldr	x4, [x0, #32336]
   1bc6c:	add	x2, x1, #0x1
   1bc70:	ldr	x0, [x0, #32320]
   1bc74:	and	x1, x1, x4
   1bc78:	ldr	x1, [x0, x1, lsl #3]
   1bc7c:	stlr	x2, [x3]
   1bc80:	cbz	x1, 1be90 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x280>
   1bc84:	mov	x0, x26
   1bc88:	bl	1b5d0 <simpler::hbg::prg::Executor::finish_hardware(ChipTaskSlotState&)>
   1bc8c:	ands	w0, w0, #0xff
   1bc90:	b.eq	1be74 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x264>  // b.none
   1bc94:	ldr	x2, [x26]
   1bc98:	add	x0, x2, x20
   1bc9c:	add	x3, x0, #0x40
   1bca0:	ldr	x1, [x3]
   1bca4:	add	x0, x0, #0x80
   1bca8:	ldar	x4, [x0]
   1bcac:	add	x0, x2, x19
   1bcb0:	cmp	x1, x4
   1bcb4:	add	x0, x0, #0x58, lsl #12
   1bcb8:	b.ne	1bc68 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x58>  // b.any
   1bcbc:	ldr	x0, [x26, #8]
   1bcc0:	add	w21, w21, #0x1
   1bcc4:	ldr	w0, [x0, #12]
   1bcc8:	cmp	w21, w0
   1bccc:	b.cc	1bc54 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x44>  // b.lo, b.ul, b.last
   1bcd0:	ldr	x0, [x2, #8]
   1bcd4:	ldr	x22, [x0, #16]
   1bcd8:	cbz	x22, 1beac <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x29c>
   1bcdc:	ldr	x23, [x2]
   1bce0:	add	x21, x23, #0x680
   1bce4:	add	x0, x21, #0x30, lsl #12
   1bce8:	ldr	w0, [x0, #2056]
   1bcec:	cbnz	w0, 1bd04 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xf4>
   1bcf0:	add	x0, x22, #0x40
   1bcf4:	ldar	x1, [x0]
   1bcf8:	ldar	x0, [x22]
   1bcfc:	cmp	x1, x0
   1bd00:	b.cs	1beac <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x29c>  // b.hs, b.nlast
   1bd04:	adrp	x20, 1b000 <simpler::hbg::prg::Executor::observe(unsigned long)+0x38>
   1bd08:	stp	x27, x28, [x29, #80]
   1bd0c:	add	x0, x20, #0x6b0
   1bd10:	mov	w4, #0x1                   	// #1
   1bd14:	str	x0, [x29, #120]
   1bd18:	str	d8, [x29, #96]
   1bd1c:	ldaxr	w0, [x21]
   1bd20:	cmp	w0, #0x0
   1bd24:	b.ne	1bd30 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x120>  // b.any
   1bd28:	stxr	w1, w4, [x21]
   1bd2c:	cbnz	w1, 1bd1c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x10c>
   1bd30:	b.ne	1c2a8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x698>  // b.any
   1bd34:	movi	v8.2s, #0x0
   1bd38:	add	x27, x22, #0x40
   1bd3c:	add	x28, x21, #0x30, lsl #12
   1bd40:	mov	w20, #0xc20                 	// #3104
   1bd44:	mov	x19, #0x10                  	// #16
   1bd48:	str	wzr, [x29, #152]
   1bd4c:	ldr	x1, [x27]
   1bd50:	ldr	x0, [x22]
   1bd54:	cmp	x1, x0
   1bd58:	b.cc	1c000 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3f0>  // b.lo, b.ul, b.last
   1bd5c:	add	x0, x21, #0x30, lsl #12
   1bd60:	ldr	w0, [x0, #2056]
   1bd64:	subs	w28, w0, #0x1
   1bd68:	b.mi	1bfd8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3c8>  // b.first
   1bd6c:	mov	w0, #0xc20                 	// #3104
   1bd70:	adrp	x3, 57000 <__FRAME_END__+0x1082c>
   1bd74:	mov	w4, #0x1                   	// #1
   1bd78:	smull	x0, w28, w0
   1bd7c:	ldr	x22, [x3, #3912]
   1bd80:	add	x1, x0, #0x69c
   1bd84:	add	x0, x0, #0x18
   1bd88:	add	x19, x23, x1
   1bd8c:	add	x20, x21, x0
   1bd90:	ldr	w1, [x19, #3068]
   1bd94:	cmp	w1, #0x0
   1bd98:	b.le	1bf38 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x328>
   1bd9c:	ldr	x0, [x3, #3912]
   1bda0:	mov	x8, x20
   1bda4:	mov	x23, x19
   1bda8:	mov	x9, #0xffffffffffffffff    	// #-1
   1bdac:	mov	w2, #0x0                   	// #0
   1bdb0:	str	x0, [x29, #136]
   1bdb4:	ldrb	w0, [x23, #4]
   1bdb8:	cbnz	w0, 1bf24 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x314>
   1bdbc:	ldr	w0, [x23]
   1bdc0:	cbz	w0, 1beb8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2a8>
   1bdc4:	cmp	w0, #0x1
   1bdc8:	b.ls	1becc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2bc>  // b.plast
   1bdcc:	mov	w3, #0x65                  	// #101
   1bdd0:	stlr	wzr, [x21]
   1bdd4:	cbz	w3, 1bfdc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3cc>
   1bdd8:	b	1be58 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x248>
   1bddc:	nop
   1bde0:	cmp	w0, #0x1
   1bde4:	b.ne	1c27c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x66c>  // b.any
   1bde8:	ldr	w8, [x28, #2056]
   1bdec:	cmp	w8, #0x0
   1bdf0:	b.le	1be30 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x220>
   1bdf4:	ldr	x0, [x21, #16]
   1bdf8:	cmp	x3, x0
   1bdfc:	b.eq	1c128 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x518>  // b.none
   1be00:	mov	x0, #0x12b0                	// #4784
   1be04:	add	x2, x23, x0
   1be08:	mov	w0, #0x0                   	// #0
   1be0c:	b	1be1c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x20c>
   1be10:	ldr	x7, [x7]
   1be14:	cmp	x7, x3
   1be18:	b.eq	1c12c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x51c>  // b.none
   1be1c:	add	x2, x2, #0xc20
   1be20:	add	w0, w0, #0x1
   1be24:	sub	x7, x2, #0xc20
   1be28:	cmp	w0, w8
   1be2c:	b.ne	1be10 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x200>  // b.any
   1be30:	cbz	x23, 1c22c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x61c>
   1be34:	ldr	x2, [x29, #120]
   1be38:	mov	x0, x26
   1be3c:	str	w4, [x29, #168]
   1be40:	blr	x2
   1be44:	tst	w0, #0xff
   1be48:	ldr	w4, [x29, #168]
   1be4c:	b.ne	1c21c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x60c>  // b.any
   1be50:	stlr	wzr, [x21]
   1be54:	mov	w3, #0x65                  	// #101
   1be58:	ldr	x0, [x26]
   1be5c:	mov	w2, w25
   1be60:	mov	x1, x24
   1be64:	bl	a050 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1be68:	ldr	d8, [x29, #96]
   1be6c:	mov	w0, #0x0                   	// #0
   1be70:	ldp	x27, x28, [x29, #80]
   1be74:	ldp	x19, x20, [sp, #16]
   1be78:	ldp	x21, x22, [sp, #32]
   1be7c:	ldp	x23, x24, [sp, #48]
   1be80:	ldp	x25, x26, [sp, #64]
   1be84:	ldp	x29, x30, [sp], #176
   1be88:	ret
   1be8c:	nop
   1be90:	ldr	x0, [x26, #8]
   1be94:	add	w21, w21, #0x1
   1be98:	ldr	x2, [x26]
   1be9c:	ldr	w0, [x0, #12]
   1bea0:	cmp	w21, w0
   1bea4:	b.cc	1bc54 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x44>  // b.lo, b.ul, b.last
   1bea8:	b	1bcd0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xc0>
   1beac:	mov	w0, #0x1                   	// #1
   1beb0:	b	1be74 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x264>
   1beb4:	nop
   1beb8:	ldur	x1, [x23, #12]
   1bebc:	cbz	x1, 1becc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2bc>
   1bec0:	and	x27, x1, #0xffffffffffffffc0
   1bec4:	cmp	x27, x9
   1bec8:	b.ne	1c160 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x550>  // b.any
   1becc:	ldr	x1, [x29, #136]
   1bed0:	sbfiz	x0, x0, #4, #32
   1bed4:	str	x3, [x29, #144]
   1bed8:	str	w4, [x29, #156]
   1bedc:	str	x9, [x29, #160]
   1bee0:	ldr	x1, [x1, x0]
   1bee4:	str	w2, [x29, #168]
   1bee8:	cbz	x1, 1bdcc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1bc>
   1beec:	mov	x0, x8
   1bef0:	str	x8, [x29, #128]
   1bef4:	blr	x1
   1bef8:	and	w1, w0, #0xff
   1befc:	cmp	w1, #0x2
   1bf00:	ldr	w4, [x29, #156]
   1bf04:	ldr	w2, [x29, #168]
   1bf08:	ldr	x8, [x29, #128]
   1bf0c:	ldr	x3, [x29, #144]
   1bf10:	ldr	x9, [x29, #160]
   1bf14:	b.eq	1c294 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x684>  // b.none
   1bf18:	cmp	w1, #0x1
   1bf1c:	b.eq	1c268 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x658>  // b.none
   1bf20:	ldr	w1, [x19, #3068]
   1bf24:	add	w2, w2, #0x1
   1bf28:	add	x23, x23, #0x30
   1bf2c:	add	x8, x8, #0x30
   1bf30:	cmp	w2, w1
   1bf34:	b.lt	1bdb4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1a4>  // b.tstop
   1bf38:	ldrb	w0, [x19, #3076]
   1bf3c:	cbz	w0, 1bfc4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b4>
   1bf40:	ldr	w0, [x19, #3072]
   1bf44:	cmp	w0, #0x0
   1bf48:	b.gt	1bfc4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b4>
   1bf4c:	ldur	x1, [x19, #-20]
   1bf50:	mov	x0, x26
   1bf54:	ldr	x2, [x29, #120]
   1bf58:	str	x3, [x29, #160]
   1bf5c:	str	w4, [x29, #168]
   1bf60:	blr	x2
   1bf64:	tst	w0, #0xff
   1bf68:	ldr	w4, [x29, #168]
   1bf6c:	ldr	x3, [x29, #160]
   1bf70:	b.eq	1be50 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x240>  // b.none
   1bf74:	add	x0, x21, #0x30, lsl #12
   1bf78:	ldr	w1, [x29, #152]
   1bf7c:	add	w1, w1, #0x1
   1bf80:	str	w1, [x29, #152]
   1bf84:	ldr	w0, [x0, #2056]
   1bf88:	sub	w23, w0, #0x1
   1bf8c:	cmp	w23, w28
   1bf90:	b.eq	1bfbc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3ac>  // b.none
   1bf94:	mov	w1, #0xc20                 	// #3104
   1bf98:	str	x3, [x29, #160]
   1bf9c:	str	w4, [x29, #168]
   1bfa0:	mov	x2, #0xc19                 	// #3097
   1bfa4:	smaddl	x1, w23, w1, x21
   1bfa8:	sub	x0, x20, #0x10
   1bfac:	add	x1, x1, #0x8
   1bfb0:	bl	8da0 <memcpy@plt>
   1bfb4:	ldr	w4, [x29, #168]
   1bfb8:	ldr	x3, [x29, #160]
   1bfbc:	add	x0, x21, #0x30, lsl #12
   1bfc0:	str	w23, [x0, #2056]
   1bfc4:	sub	w28, w28, #0x1
   1bfc8:	sub	x19, x19, #0xc20
   1bfcc:	sub	x20, x20, #0xc20
   1bfd0:	cmn	w28, #0x1
   1bfd4:	b.ne	1bd90 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x180>  // b.any
   1bfd8:	stlr	wzr, [x21]
   1bfdc:	ldr	w1, [x26, #524]
   1bfe0:	mov	w0, #0x1                   	// #1
   1bfe4:	ldr	w2, [x29, #152]
   1bfe8:	ldp	x27, x28, [x29, #80]
   1bfec:	add	w19, w1, w2
   1bff0:	ldr	d8, [x29, #96]
   1bff4:	str	w19, [x26, #524]
   1bff8:	b	1be74 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x264>
   1bffc:	nop
   1c000:	and	x0, x1, #0xfff
   1c004:	add	x2, x0, #0x2
   1c008:	add	x2, x22, x2, lsl #6
   1c00c:	ldar	x7, [x2]
   1c010:	add	x1, x1, #0x1
   1c014:	cmp	x7, x1
   1c018:	b.ne	1bd5c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x14c>  // b.any
   1c01c:	add	x0, x22, x0, lsl #6
   1c020:	ldr	x3, [x2, #8]
   1c024:	ldp	w11, w12, [x0, #160]
   1c028:	ldr	w9, [x0, #168]
   1c02c:	ldp	x1, x10, [x0, #144]
   1c030:	ldr	w0, [x0, #172]
   1c034:	stlr	x7, [x27]
   1c038:	cbnz	w0, 1bde0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1d0>
   1c03c:	ldr	w8, [x28, #2056]
   1c040:	cmp	w8, #0x0
   1c044:	b.le	1c090 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x480>
   1c048:	ldr	x0, [x21, #16]
   1c04c:	cmp	x3, x0
   1c050:	b.eq	1c270 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x660>  // b.none
   1c054:	mov	x2, #0x12b0                	// #4784
   1c058:	mov	w0, #0x0                   	// #0
   1c05c:	add	x2, x23, x2
   1c060:	b	1c074 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x464>
   1c064:	nop
   1c068:	ldr	x7, [x7]
   1c06c:	cmp	x7, x3
   1c070:	b.eq	1c150 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x540>  // b.none
   1c074:	add	x2, x2, #0xc20
   1c078:	add	w0, w0, #0x1
   1c07c:	sub	x7, x2, #0xc20
   1c080:	cmp	w0, w8
   1c084:	b.ne	1c068 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x458>  // b.any
   1c088:	cmp	w8, #0x3f
   1c08c:	b.gt	1c288 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x678>
   1c090:	sxtw	x7, w8
   1c094:	smull	x0, w8, w20
   1c098:	add	x2, x7, x7, lsl #1
   1c09c:	add	w8, w8, #0x1
   1c0a0:	add	x2, x7, x2, lsl #5
   1c0a4:	add	x7, x21, x0
   1c0a8:	str	w8, [x28, #2056]
   1c0ac:	lsl	x2, x2, #5
   1c0b0:	add	x0, x0, #0x8
   1c0b4:	str	x3, [x7, #16]
   1c0b8:	add	x3, x21, x2
   1c0bc:	add	x0, x21, x0
   1c0c0:	str	xzr, [x3, #8]
   1c0c4:	strb	wzr, [x3, #3104]
   1c0c8:	str	d8, [x3, #3096]
   1c0cc:	ldr	w3, [x0, #3088]
   1c0d0:	cmp	w3, #0x3f
   1c0d4:	b.gt	1c27c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x66c>
   1c0d8:	sxtw	x2, w3
   1c0dc:	mov	w7, #0x30                  	// #48
   1c0e0:	add	x2, x2, x2, lsl #1
   1c0e4:	cmp	w9, #0x0
   1c0e8:	add	x2, x0, x2, lsl #4
   1c0ec:	smaddl	x7, w3, w7, x0
   1c0f0:	add	w3, w3, #0x1
   1c0f4:	str	w3, [x0, #3088]
   1c0f8:	str	x1, [x2, #40]
   1c0fc:	csel	x1, x1, xzr, eq	// eq = none
   1c100:	strb	wzr, [x2, #24]
   1c104:	strb	wzr, [x2, #25]
   1c108:	stp	w12, w9, [x2, #16]
   1c10c:	str	x10, [x7, #48]
   1c110:	str	x1, [x2, #32]
   1c114:	str	w11, [x7, #56]
   1c118:	ldr	w1, [x0, #3092]
   1c11c:	add	w1, w1, #0x1
   1c120:	str	w1, [x0, #3092]
   1c124:	b	1bd4c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x13c>
   1c128:	mov	w0, #0x0                   	// #0
   1c12c:	smaddl	x2, w0, w20, x23
   1c130:	ldr	x3, [x2, #1672]
   1c134:	cbz	x3, 1c1e0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5d0>
   1c138:	sxtw	x0, w0
   1c13c:	add	x1, x0, x0, lsl #1
   1c140:	add	x0, x0, x1, lsl #5
   1c144:	add	x0, x21, x0, lsl #5
   1c148:	strb	w4, [x0, #3104]
   1c14c:	b	1bd4c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x13c>
   1c150:	mov	x2, #0x8                   	// #8
   1c154:	smaddl	x0, w0, w20, x2
   1c158:	add	x0, x21, x0
   1c15c:	b	1c0cc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4bc>
   1c160:	mov	x0, x27
   1c164:	str	x3, [x29, #144]
   1c168:	str	w4, [x29, #156]
   1c16c:	mov	x1, #0x4                   	// #4
   1c170:	str	x8, [x29, #160]
   1c174:	str	w2, [x29, #168]
   1c178:	bl	aa90 <aicpu_cache_maintenance::invalidate_range_impl(void const*, unsigned long)>
   1c17c:	ldrb	w0, [x23, #4]
   1c180:	ldr	w4, [x29, #156]
   1c184:	ldr	w2, [x29, #168]
   1c188:	ldr	x3, [x29, #144]
   1c18c:	ldr	x8, [x29, #160]
   1c190:	cbz	w0, 1c29c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x68c>
   1c194:	ldrb	w0, [x23, #5]
   1c198:	strb	w4, [x23, #4]
   1c19c:	cbz	w0, 1c1cc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5bc>
   1c1a0:	ldr	w0, [x19, #3072]
   1c1a4:	add	w2, w2, #0x1
   1c1a8:	ldr	w1, [x19, #3068]
   1c1ac:	mov	x9, x27
   1c1b0:	sub	w0, w0, #0x1
   1c1b4:	str	w0, [x19, #3072]
   1c1b8:	add	x23, x23, #0x30
   1c1bc:	add	x8, x8, #0x30
   1c1c0:	cmp	w2, w1
   1c1c4:	b.lt	1bdb4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1a4>  // b.tstop
   1c1c8:	b	1bf38 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x328>
   1c1cc:	ldr	w0, [x23]
   1c1d0:	cmp	w0, #0x1
   1c1d4:	b.ls	1c1e8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5d8>  // b.plast
   1c1d8:	strb	w4, [x23, #5]
   1c1dc:	b	1c1a0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x590>
   1c1e0:	str	x1, [x2, #1672]
   1c1e4:	b	1c138 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x528>
   1c1e8:	add	x0, x22, w0, sxtw #4
   1c1ec:	ldr	x1, [x0, #8]
   1c1f0:	cbz	x1, 1c1d8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5c8>
   1c1f4:	mov	x0, x8
   1c1f8:	str	x3, [x29, #144]
   1c1fc:	stp	w4, w2, [x29, #156]
   1c200:	str	x8, [x29, #168]
   1c204:	blr	x1
   1c208:	ldp	w4, w2, [x29, #156]
   1c20c:	strb	w4, [x23, #5]
   1c210:	ldr	x3, [x29, #144]
   1c214:	ldr	x8, [x29, #168]
   1c218:	b	1c1a0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x590>
   1c21c:	ldr	w0, [x29, #152]
   1c220:	add	w0, w0, #0x1
   1c224:	str	w0, [x29, #152]
   1c228:	b	1bd4c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x13c>
   1c22c:	cmp	w8, #0x3f
   1c230:	b.gt	1c288 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x678>
   1c234:	sxtw	x2, w8
   1c238:	smaddl	x7, w8, w20, x19
   1c23c:	add	x0, x2, x2, lsl #1
   1c240:	add	w8, w8, #0x1
   1c244:	add	x0, x2, x0, lsl #5
   1c248:	str	w8, [x28, #2056]
   1c24c:	lsl	x0, x0, #5
   1c250:	add	x2, x21, x0
   1c254:	str	x3, [x21, x7]
   1c258:	str	x1, [x2, #8]
   1c25c:	str	d8, [x2, #3096]
   1c260:	strb	w4, [x2, #3104]
   1c264:	b	1bd4c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x13c>
   1c268:	mov	x27, x9
   1c26c:	b	1c194 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x584>
   1c270:	mov	x0, #0x8                   	// #8
   1c274:	add	x0, x21, x0
   1c278:	b	1c0cc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4bc>
   1c27c:	stlr	wzr, [x21]
   1c280:	mov	w3, #0x67                  	// #103
   1c284:	b	1be58 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x248>
   1c288:	stlr	wzr, [x21]
   1c28c:	mov	w3, #0x66                  	// #102
   1c290:	b	1be58 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x248>
   1c294:	lsr	x3, x0, #32
   1c298:	b	1bdd0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1c0>
   1c29c:	mov	x9, x27
   1c2a0:	ldr	w0, [x23]
   1c2a4:	b	1bdc4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1b4>
   1c2a8:	str	wzr, [x29, #152]
   1c2ac:	b	1bfdc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3cc>
000000000001c2b0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)>:
   1c2b0:	sub	sp, sp, #0xa0
   1c2b4:	stp	x29, x30, [sp, #64]
   1c2b8:	add	x29, sp, #0x40
   1c2bc:	stp	x25, x26, [sp, #128]
   1c2c0:	mov	w25, w2
   1c2c4:	stp	x19, x20, [sp, #80]
   1c2c8:	mov	x20, x0
   1c2cc:	stp	x23, x24, [sp, #112]
   1c2d0:	mov	x24, x1
   1c2d4:	ldr	x26, [x0, #8]
   1c2d8:	stp	x21, x22, [sp, #96]
   1c2dc:	str	x27, [sp, #144]
   1c2e0:	bl	d6e0 <get_scheduler_timeout_ms>
   1c2e4:	cmp	w0, #0x0
   1c2e8:	b.le	1c714 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x464>
   1c2ec:	mov	w23, #0xf080                	// #61568
   1c2f0:	mov	x1, #0xf7cf                	// #63439
   1c2f4:	movk	w23, #0x2fa, lsl #16
   1c2f8:	movk	x1, #0xe353, lsl #16
   1c2fc:	movk	x1, #0x9ba5, lsl #32
   1c300:	smull	x23, w0, w23
   1c304:	movk	x1, #0x20c4, lsl #48
   1c308:	lsr	x23, x23, #3
   1c30c:	umulh	x23, x23, x1
   1c310:	lsr	x23, x23, #4
   1c314:	add	x19, x20, #0x1c0
   1c318:	bl	ba10 <get_sys_cnt_aicpu()>
   1c31c:	ldr	x4, [x20]
   1c320:	mov	w22, #0x24                  	// #36
   1c324:	stp	x0, x0, [x19, #104]
   1c328:	add	x4, x4, #0x5f, lsl #12
   1c32c:	add	x4, x4, #0xdcc
   1c330:	ldarb	w0, [x4]
   1c334:	tst	w0, #0xff
   1c338:	b.ne	1c6f0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x440>  // b.any
   1c33c:	bl	ba10 <get_sys_cnt_aicpu()>
   1c340:	ldr	w27, [x19, #56]
   1c344:	mov	x1, x0
   1c348:	mov	x21, x0
   1c34c:	mov	x0, x20
   1c350:	bl	1afc8 <simpler::hbg::prg::Executor::observe(unsigned long)>
   1c354:	mov	w2, w25
   1c358:	mov	x1, x24
   1c35c:	mov	x0, x20
   1c360:	bl	1bc10 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)>
   1c364:	tst	w0, #0xff
   1c368:	b.eq	1c760 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x4b0>  // b.none
   1c36c:	mov	x0, x20
   1c370:	bl	1bb20 <simpler::hbg::prg::Executor::advance()>
   1c374:	tst	w0, #0xff
   1c378:	b.ne	1c388 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0xd8>  // b.any
   1c37c:	ldr	w0, [x19, #56]
   1c380:	cmp	w0, w27
   1c384:	b.eq	1c38c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0xdc>  // b.none
   1c388:	str	x21, [x19, #112]
   1c38c:	ldrb	w0, [x19, #36]
   1c390:	cbz	w0, 1c3c8 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x118>
   1c394:	b	1c3d4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x124>
   1c398:	ldr	x2, [x20, #88]
   1c39c:	add	w0, w1, #0x1
   1c3a0:	str	w0, [x19, #52]
   1c3a4:	mov	x0, x20
   1c3a8:	ldr	w27, [x2, w1, uxtw #2]
   1c3ac:	mov	w1, w27
   1c3b0:	bl	1b6b8 <simpler::hbg::prg::Executor::release(unsigned int)>
   1c3b4:	tst	w0, #0xff
   1c3b8:	b.eq	1c720 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x470>  // b.none
   1c3bc:	ldrb	w0, [x19, #36]
   1c3c0:	str	x21, [x19, #112]
   1c3c4:	cbnz	w0, 1c3d4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x124>
   1c3c8:	ldp	w0, w1, [x19, #48]
   1c3cc:	cmp	w1, w0
   1c3d0:	b.ne	1c398 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0xe8>  // b.any
   1c3d4:	ldr	w1, [x19, #80]
   1c3d8:	mov	x0, x20
   1c3dc:	cmn	w1, #0x1
   1c3e0:	b.eq	1c488 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1d8>  // b.none
   1c3e4:	ldr	x3, [x20, #96]
   1c3e8:	umull	x2, w1, w22
   1c3ec:	ldr	w1, [x3, w1, uxtw #2]
   1c3f0:	str	w1, [x19, #80]
   1c3f4:	cmn	w1, #0x1
   1c3f8:	b.ne	1c400 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x150>  // b.any
   1c3fc:	str	w1, [x19, #84]
   1c400:	ldr	x1, [x20, #32]
   1c404:	add	x3, x1, x2
   1c408:	ldr	w2, [x1, x2]
   1c40c:	ldr	w3, [x3, #12]
   1c410:	mov	w1, w2
   1c414:	cbnz	w3, 1c468 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1b8>
   1c418:	ldr	x1, [x20, #48]
   1c41c:	ldr	w1, [x1, w2, uxtw #2]
   1c420:	bl	1b340 <simpler::hbg::prg::Executor::finish(unsigned int)>
   1c424:	tst	w0, #0xff
   1c428:	b.ne	1c3d4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x124>  // b.any
   1c42c:	ldr	x0, [x20]
   1c430:	mov	w3, #0x5                   	// #5
   1c434:	mov	w2, w25
   1c438:	mov	x1, x24
   1c43c:	bl	a050 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1c440:	mov	w0, #0xffffffff            	// #-1
   1c444:	ldp	x19, x20, [sp, #80]
   1c448:	ldp	x21, x22, [sp, #96]
   1c44c:	ldp	x23, x24, [sp, #112]
   1c450:	ldp	x25, x26, [sp, #128]
   1c454:	ldp	x29, x30, [sp, #64]
   1c458:	ldr	x27, [sp, #144]
   1c45c:	add	sp, sp, #0xa0
   1c460:	ret
   1c464:	nop
   1c468:	mov	x0, x20
   1c46c:	bl	1b340 <simpler::hbg::prg::Executor::finish(unsigned int)>
   1c470:	tst	w0, #0xff
   1c474:	b.eq	1c42c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x17c>  // b.none
   1c478:	ldr	w1, [x19, #80]
   1c47c:	mov	x0, x20
   1c480:	cmn	w1, #0x1
   1c484:	b.ne	1c3e4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x134>  // b.any
   1c488:	ldr	w7, [x19, #56]
   1c48c:	ldr	w0, [x26, #36]
   1c490:	cmp	w7, w0
   1c494:	b.eq	1c4e0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x230>  // b.none
   1c498:	ldr	x0, [x19, #112]
   1c49c:	sub	x21, x21, x0
   1c4a0:	cmp	x21, x23
   1c4a4:	b.hi	1c77c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x4cc>  // b.pmore
   1c4a8:	ldr	x4, [x20]
   1c4ac:	ldr	x0, [x4]
   1c4b0:	ldr	x0, [x0]
   1c4b4:	add	x0, x0, #0x44
   1c4b8:	ldar	w0, [x0]
   1c4bc:	cbz	w0, 1c328 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x78>
   1c4c0:	mov	x0, x4
   1c4c4:	mov	w3, #0x5                   	// #5
   1c4c8:	mov	w2, w25
   1c4cc:	mov	x1, x24
   1c4d0:	bl	a050 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1c4d4:	mov	w0, #0xffffffff            	// #-1
   1c4d8:	b	1c6f4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x444>
   1c4dc:	nop
   1c4e0:	ldrb	w0, [x19, #36]
   1c4e4:	cbnz	w0, 1c498 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e8>
   1c4e8:	ldr	w21, [x19, #60]
   1c4ec:	cbnz	w21, 1c42c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x17c>
   1c4f0:	ldr	w1, [x19, #44]
   1c4f4:	ldr	w0, [x26, #44]
   1c4f8:	cmp	w1, w0
   1c4fc:	b.ne	1c42c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x17c>  // b.any
   1c500:	ldr	w1, [x19, #52]
   1c504:	ldr	w0, [x26, #52]
   1c508:	cmp	w1, w0
   1c50c:	b.ne	1c42c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x17c>  // b.any
   1c510:	bl	15c58 <get_platform_phase_base>
   1c514:	cbz	x0, 1c644 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x394>
   1c518:	ldr	x2, [x20, #8]
   1c51c:	ldr	w1, [x20, #152]
   1c520:	ldr	w2, [x2, #12]
   1c524:	add	w3, w2, #0x1
   1c528:	cmp	w3, w1
   1c52c:	b.cs	1c614 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x364>  // b.hs, b.nlast
   1c530:	ubfiz	x5, x2, #6, #32
   1c534:	add	w4, w2, #0x2
   1c538:	add	x5, x20, x5
   1c53c:	cmp	w1, w4
   1c540:	ldr	w21, [x5, #592]
   1c544:	b.ls	1c614 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x364>  // b.plast
   1c548:	ubfiz	x5, x3, #6, #32
   1c54c:	add	w3, w2, #0x3
   1c550:	add	x5, x20, x5
   1c554:	cmp	w1, w3
   1c558:	ldr	w5, [x5, #592]
   1c55c:	add	w21, w21, w5
   1c560:	b.ls	1c614 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x364>  // b.plast
   1c564:	ubfiz	x5, x4, #6, #32
   1c568:	add	w4, w2, #0x4
   1c56c:	add	x5, x20, x5
   1c570:	cmp	w1, w4
   1c574:	ldr	w5, [x5, #592]
   1c578:	add	w21, w21, w5
   1c57c:	b.ls	1c614 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x364>  // b.plast
   1c580:	ubfiz	x5, x3, #6, #32
   1c584:	add	w3, w2, #0x5
   1c588:	add	x5, x20, x5
   1c58c:	cmp	w3, w1
   1c590:	ldr	w5, [x5, #592]
   1c594:	add	w21, w21, w5
   1c598:	b.cs	1c614 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x364>  // b.hs, b.nlast
   1c59c:	ubfiz	x5, x4, #6, #32
   1c5a0:	add	w4, w2, #0x6
   1c5a4:	add	x5, x20, x5
   1c5a8:	cmp	w1, w4
   1c5ac:	ldr	w5, [x5, #592]
   1c5b0:	add	w21, w21, w5
   1c5b4:	b.ls	1c614 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x364>  // b.plast
   1c5b8:	ubfiz	x5, x3, #6, #32
   1c5bc:	add	w3, w2, #0x7
   1c5c0:	add	x5, x20, x5
   1c5c4:	cmp	w1, w3
   1c5c8:	ldr	w5, [x5, #592]
   1c5cc:	add	w21, w21, w5
   1c5d0:	b.ls	1c614 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x364>  // b.plast
   1c5d4:	ubfiz	x4, x4, #6, #32
   1c5d8:	add	w2, w2, #0x8
   1c5dc:	add	x4, x20, x4
   1c5e0:	cmp	w1, w2
   1c5e4:	ldr	w2, [x4, #592]
   1c5e8:	add	w21, w21, w2
   1c5ec:	b.ls	1c614 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x364>  // b.plast
   1c5f0:	mov	w2, w3
   1c5f4:	sub	w1, w1, #0x1
   1c5f8:	ubfiz	x3, x2, #6, #32
   1c5fc:	add	w2, w2, #0x1
   1c600:	add	x3, x20, x3
   1c604:	cmp	w2, w1
   1c608:	ldr	w3, [x3, #592]
   1c60c:	add	w21, w21, w3
   1c610:	b.ne	1c5f8 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x348>  // b.any
   1c614:	ldr	w3, [x19, #64]
   1c618:	mov	w1, #0xffff                	// #65535
   1c61c:	ldr	w2, [x19, #16]
   1c620:	cmp	w21, w1
   1c624:	csel	w21, w21, w1, ls	// ls = plast
   1c628:	cmp	w3, w1
   1c62c:	csel	w3, w3, w1, ls	// ls = plast
   1c630:	cmp	w2, w1
   1c634:	csel	w1, w2, w1, ls	// ls = plast
   1c638:	strh	w21, [x0, #10]
   1c63c:	strh	w3, [x0, #12]
   1c640:	strh	w1, [x0, #14]
   1c644:	ldr	x0, [x20]
   1c648:	ldr	w1, [x19, #44]
   1c64c:	add	x0, x0, #0x5f, lsl #12
   1c650:	add	x0, x0, #0xdc4
   1c654:	str	w1, [x0]
   1c658:	ldr	x0, [x20]
   1c65c:	mov	w1, #0x1                   	// #1
   1c660:	add	x0, x0, #0x5f, lsl #12
   1c664:	add	x0, x0, #0xdcc
   1c668:	stlrb	w1, [x0]
   1c66c:	ldr	w8, [x19, #16]
   1c670:	ldr	w7, [x19, #32]
   1c674:	ldr	w4, [x19, #44]
   1c678:	ldp	w6, w5, [x19, #52]
   1c67c:	ldr	x11, [x19, #8]
   1c680:	ldr	x9, [x19, #88]
   1c684:	ldr	x10, [x20, #448]
   1c688:	ldp	w1, w0, [x19, #64]
   1c68c:	ldp	w3, w2, [x19, #72]
   1c690:	str	w2, [sp, #16]
   1c694:	str	w0, [sp]
   1c698:	adrp	x2, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1c69c:	str	w1, [sp, #8]
   1c6a0:	add	x2, x2, #0xf02
   1c6a4:	str	w3, [sp, #24]
   1c6a8:	adrp	x1, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1c6ac:	str	w8, [sp, #32]
   1c6b0:	mov	w3, #0x117                 	// #279
   1c6b4:	stp	x9, x10, [sp, #40]
   1c6b8:	add	x1, x1, #0xf58
   1c6bc:	str	x11, [sp, #56]
   1c6c0:	adrp	x0, 3e000 <ChipSwimlaneDeviceModule<TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul> >::on_switch_complete(ChipSwimlaneDeviceModule<TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul> >::Context, ChipSwimlaneAicpuTaskPool*, TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul>*)::__FUNCTION__+0x10>
   1c6c4:	add	x0, x0, #0x568
   1c6c8:	bl	179b8 <unified_log_info>
   1c6cc:	ldr	x27, [sp, #144]
   1c6d0:	ldr	w0, [x19, #44]
   1c6d4:	ldp	x19, x20, [sp, #80]
   1c6d8:	ldp	x21, x22, [sp, #96]
   1c6dc:	ldp	x23, x24, [sp, #112]
   1c6e0:	ldp	x25, x26, [sp, #128]
   1c6e4:	ldp	x29, x30, [sp, #64]
   1c6e8:	add	sp, sp, #0xa0
   1c6ec:	ret
   1c6f0:	mov	w0, #0xffffffff            	// #-1
   1c6f4:	ldp	x19, x20, [sp, #80]
   1c6f8:	ldp	x21, x22, [sp, #96]
   1c6fc:	ldp	x23, x24, [sp, #112]
   1c700:	ldp	x25, x26, [sp, #128]
   1c704:	ldp	x29, x30, [sp, #64]
   1c708:	ldr	x27, [sp, #144]
   1c70c:	add	sp, sp, #0xa0
   1c710:	ret
   1c714:	mov	x23, #0xca00                	// #51712
   1c718:	movk	x23, #0x3b9a, lsl #16
   1c71c:	b	1c314 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x64>
   1c720:	mov	w4, w27
   1c724:	mov	w3, #0xf3                  	// #243
   1c728:	adrp	x2, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1c72c:	adrp	x1, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1c730:	add	x2, x2, #0xf02
   1c734:	add	x1, x1, #0xf18
   1c738:	adrp	x0, 3e000 <ChipSwimlaneDeviceModule<TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul> >::on_switch_complete(ChipSwimlaneDeviceModule<TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul> >::Context, ChipSwimlaneAicpuTaskPool*, TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul>*)::__FUNCTION__+0x10>
   1c73c:	add	x0, x0, #0x568
   1c740:	bl	177c0 <unified_log_error>
   1c744:	ldr	x0, [x20]
   1c748:	mov	w3, #0x5                   	// #5
   1c74c:	mov	w2, w25
   1c750:	mov	x1, x24
   1c754:	bl	a050 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1c758:	mov	w0, #0xffffffff            	// #-1
   1c75c:	b	1c444 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x194>
   1c760:	ldr	x0, [x20]
   1c764:	mov	w3, #0x65                  	// #101
   1c768:	mov	w2, w25
   1c76c:	mov	x1, x24
   1c770:	bl	a050 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1c774:	mov	w0, #0xffffffff            	// #-1
   1c778:	b	1c6f4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x444>
   1c77c:	ldp	w4, w5, [x19, #40]
   1c780:	mov	w3, #0x11c                 	// #284
   1c784:	ldr	w6, [x19, #52]
   1c788:	adrp	x2, 3b000 <simpler_aicpu_init::__FUNCTION__+0x1e20>
   1c78c:	ldrb	w1, [x19, #36]
   1c790:	add	x2, x2, #0xf02
   1c794:	ldr	w0, [x19, #60]
   1c798:	str	w0, [sp]
   1c79c:	str	w1, [sp, #8]
   1c7a0:	adrp	x0, 3e000 <ChipSwimlaneDeviceModule<TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul> >::on_switch_complete(ChipSwimlaneDeviceModule<TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul> >::Context, ChipSwimlaneAicpuTaskPool*, TypedBuffer<ChipSwimlaneAicpuOrchPhaseRecord, 16384ul>*)::__FUNCTION__+0x10>
   1c7a4:	adrp	x1, 3c000 <simpler_aicpu_init::__FUNCTION__+0x2e20>
   1c7a8:	add	x0, x0, #0x568
   1c7ac:	add	x1, x1, #0x8
   1c7b0:	bl	177c0 <unified_log_error>
   1c7b4:	ldr	x0, [x20]
   1c7b8:	mov	w3, #0x64                  	// #100
   1c7bc:	mov	w2, w25
   1c7c0:	mov	x1, x24
   1c7c4:	bl	a050 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1c7c8:	mov	w0, #0xffffffff            	// #-1
   1c7cc:	b	1c6f4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x444>
000000000001dd18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)>:
   1dd18:	sub	sp, sp, #0xa20
   1dd1c:	stp	x29, x30, [sp, #16]
   1dd20:	add	x29, sp, #0x10
   1dd24:	stp	x19, x20, [sp, #32]
   1dd28:	mov	x19, x0
   1dd2c:	ldp	w20, w0, [x1, #176]
   1dd30:	stp	x21, x22, [sp, #48]
   1dd34:	stp	x23, x24, [sp, #64]
   1dd38:	mov	w21, w2
   1dd3c:	stp	x25, x26, [sp, #80]
   1dd40:	cmp	w0, #0x0
   1dd44:	stp	x27, x28, [sp, #96]
   1dd48:	ccmp	w20, #0x0, #0x4, ne	// ne = any
   1dd4c:	str	x1, [x29, #184]
   1dd50:	b.eq	1dd64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4c>  // b.none
   1dd54:	cmp	w0, #0x2
   1dd58:	b.eq	1f278 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1560>  // b.none
   1dd5c:	cmp	w0, #0x1
   1dd60:	b.eq	1f284 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x156c>  // b.none
   1dd64:	mov	w20, #0x0                   	// #0
   1dd68:	mov	x3, #0x0                   	// #0
   1dd6c:	mov	w1, #0x180                 	// #384
   1dd70:	mov	x0, #0x1240                	// #4672
   1dd74:	mov	w2, w21
   1dd78:	lsl	w6, w21, #4
   1dd7c:	umull	x1, w21, w1
   1dd80:	lsl	x9, x2, #6
   1dd84:	lsl	x4, x2, #4
   1dd88:	add	x23, x29, #0x110
   1dd8c:	add	x8, x1, x0
   1dd90:	mov	x24, x19
   1dd94:	ldp	x0, x5, [x19]
   1dd98:	str	w20, [x29, #264]
   1dd9c:	ldp	x7, x10, [x19, #120]
   1dda0:	add	x1, x0, x1
   1dda4:	ldr	w2, [x5, #52]
   1dda8:	mov	x5, #0x3e0                 	// #992
   1ddac:	add	x5, x5, w6, sxtw #4
   1ddb0:	stp	x1, x5, [x29, #104]
   1ddb4:	add	x1, x29, #0xf7
   1ddb8:	add	x25, x0, x8
   1ddbc:	str	x1, [x29, #176]
   1ddc0:	add	x1, x29, #0xf8
   1ddc4:	mul	x2, x2, x4
   1ddc8:	add	x7, x7, x9
   1ddcc:	str	x1, [x29, #168]
   1ddd0:	mov	x20, #0x0                   	// #0
   1ddd4:	add	x1, x29, #0xfc
   1ddd8:	str	x9, [x29, #136]
   1dddc:	str	x2, [x29, #152]
   1dde0:	stp	x10, x7, [x29, #192]
   1dde4:	stp	wzr, wzr, [x29, #212]
   1dde8:	str	wzr, [x29, #232]
   1ddec:	str	wzr, [x29, #248]
   1ddf0:	str	x3, [x29, #256]
   1ddf4:	str	x1, [x29, #160]
   1ddf8:	add	x1, x0, #0x5f, lsl #12
   1ddfc:	add	x1, x1, #0xdcc
   1de00:	ldarb	w1, [x1]
   1de04:	tst	w1, #0xff
   1de08:	b.ne	1e550 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x838>  // b.any
   1de0c:	ldp	x4, x3, [x25, #16]
   1de10:	strb	wzr, [x29, #247]
   1de14:	ldp	x6, x5, [x25, #32]
   1de18:	ldp	x1, x2, [x25, #48]
   1de1c:	orr	x4, x4, x6
   1de20:	orr	x3, x3, x5
   1de24:	bic	x1, x4, x1
   1de28:	bic	x2, x3, x2
   1de2c:	orr	x1, x1, x2
   1de30:	cbz	x1, 1de64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14c>
   1de34:	ldp	x5, x1, [x29, #176]
   1de38:	str	wzr, [x29, #252]
   1de3c:	ldp	x3, x4, [x29, #160]
   1de40:	add	x2, x1, #0x140
   1de44:	mov	w1, w21
   1de48:	bl	24f70 <SchedulerContext::check_running_cores_for_completion(int, Handshake*, int&, int&, bool&)>
   1de4c:	ldr	x0, [x24]
   1de50:	add	x1, x0, #0x5f, lsl #12
   1de54:	add	x1, x1, #0xdcc
   1de58:	ldarb	w1, [x1]
   1de5c:	tst	w1, #0xff
   1de60:	b.ne	1e550 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x838>  // b.any
   1de64:	add	x1, x24, #0x180
   1de68:	ldar	w28, [x1]
   1de6c:	ldr	w1, [x29, #216]
   1de70:	cmp	w1, w28
   1de74:	b.eq	1e5a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x888>  // b.none
   1de78:	ldr	x1, [x29, #200]
   1de7c:	ldr	w19, [x1]
   1de80:	ldr	w1, [x29, #232]
   1de84:	cmp	w1, w19
   1de88:	b.cs	1e020 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x308>  // b.hs, b.nlast
   1de8c:	ldr	x0, [x29, #232]
   1de90:	mov	w1, #0x24                  	// #36
   1de94:	ldr	x2, [x29, #152]
   1de98:	ldr	x4, [x24, #32]
   1de9c:	ubfiz	x0, x0, #4, #32
   1dea0:	add	x0, x0, x2
   1dea4:	ldr	x2, [x29, #192]
   1dea8:	add	x2, x2, x0
   1deac:	ldr	w2, [x2, #8]
   1deb0:	umull	x1, w2, w1
   1deb4:	add	x28, x4, x1
   1deb8:	cbnz	x20, 1dec4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ac>
   1debc:	ldr	x3, [x29, #192]
   1dec0:	ldr	x20, [x3, x0]
   1dec4:	rbit	x3, x20
   1dec8:	ldr	w5, [x28, #24]
   1decc:	clz	x3, x3
   1ded0:	ldr	w1, [x4, x1]
   1ded4:	mov	w26, w3
   1ded8:	ldr	w0, [x28, #12]
   1dedc:	cmp	w5, #0x1
   1dee0:	b.ls	1e360 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>  // b.plast
   1dee4:	cbnz	w0, 1e650 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x938>
   1dee8:	ldr	x2, [x24, #48]
   1deec:	add	w0, w1, w3
   1def0:	ldr	w1, [x2, x0, lsl #2]
   1def4:	mov	x0, x24
   1def8:	bl	1a828 <simpler::hbg::prg::Executor::task(unsigned int)>
   1defc:	ldrb	w2, [x0, #56]
   1df00:	cbz	w2, 1e678 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x960>
   1df04:	mov	w0, w2
   1df08:	fmov	d0, x0
   1df0c:	cnt	v0.8b, v0.8b
   1df10:	addv	b0, v0.8b
   1df14:	umov	w5, v0.b[0]
   1df18:	cmp	w5, #0x1
   1df1c:	b.ne	1e7a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa88>  // b.any
   1df20:	tbnz	w2, #0, 1e8d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbc0>
   1df24:	ldp	x1, x0, [x25, #32]
   1df28:	ldp	x3, x2, [x25, #48]
   1df2c:	and	x19, x3, x1
   1df30:	and	x27, x2, x0
   1df34:	orr	x4, x19, x27
   1df38:	cbz	x4, 1f140 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1428>
   1df3c:	mov	w4, w5
   1df40:	mov	w1, #0x0                   	// #0
   1df44:	cbz	x20, 1e634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x91c>
   1df48:	mov	w3, w26
   1df4c:	str	x25, [x29, #224]
   1df50:	mov	w22, #0x0                   	// #0
   1df54:	mov	x25, x28
   1df58:	mov	w26, w1
   1df5c:	mov	x28, x27
   1df60:	mov	w27, w4
   1df64:	b	1dff0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d8>
   1df68:	ldr	x0, [x24, #48]
   1df6c:	ldr	w1, [x0, x2, lsl #2]
   1df70:	mov	x0, x24
   1df74:	bl	1a828 <simpler::hbg::prg::Executor::task(unsigned int)>
   1df78:	rbit	x2, x28
   1df7c:	rbit	x1, x19
   1df80:	clz	x2, x2
   1df84:	cmp	x19, #0x0
   1df88:	ldr	x9, [x24]
   1df8c:	clz	x1, x1
   1df90:	add	w2, w2, #0x40
   1df94:	strb	wzr, [sp]
   1df98:	csel	w2, w2, w1, eq	// eq = none
   1df9c:	subs	x3, x19, #0x1
   1dfa0:	sbc	x1, x28, xzr
   1dfa4:	sbfiz	x7, x22, #5, #32
   1dfa8:	and	x19, x19, x3
   1dfac:	and	x28, x28, x1
   1dfb0:	mov	x3, x0
   1dfb4:	mov	w1, w21
   1dfb8:	add	x7, x23, x7
   1dfbc:	mov	w6, #0x0                   	// #0
   1dfc0:	mov	w5, w26
   1dfc4:	mov	w4, w27
   1dfc8:	mov	x0, x9
   1dfcc:	bl	28510 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1dfd0:	sub	x1, x20, #0x1
   1dfd4:	add	w22, w22, w0
   1dfd8:	ands	x20, x20, x1
   1dfdc:	b.eq	1e6b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9a0>  // b.none
   1dfe0:	orr	x0, x19, x28
   1dfe4:	cbz	x0, 1e770 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa58>
   1dfe8:	rbit	x3, x20
   1dfec:	clz	x3, x3
   1dff0:	ldr	w0, [x25, #12]
   1dff4:	ldr	w1, [x25]
   1dff8:	add	w2, w3, w1
   1dffc:	cbz	w0, 1df68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x250>
   1e000:	udiv	w2, w3, w0
   1e004:	ldp	w4, w5, [x25, #4]
   1e008:	msub	w0, w2, w0, w3
   1e00c:	mul	w0, w0, w5
   1e010:	madd	w0, w2, w4, w0
   1e014:	add	w1, w0, w1
   1e018:	b	1df70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x258>
   1e01c:	nop
   1e020:	ldp	x4, x3, [x25, #16]
   1e024:	ldp	x6, x5, [x25, #32]
   1e028:	ldp	x1, x2, [x25, #48]
   1e02c:	orr	x4, x4, x6
   1e030:	orr	x3, x3, x5
   1e034:	bic	x1, x4, x1
   1e038:	bic	x2, x3, x2
   1e03c:	orr	x1, x1, x2
   1e040:	cbnz	x1, 1ddf8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe0>
   1e044:	ldr	w0, [x24, #392]
   1e048:	mov	w1, #0x24                  	// #36
   1e04c:	ldr	x3, [x24, #8]
   1e050:	ldr	x2, [x24, #32]
   1e054:	ldr	x22, [x24, #56]
   1e058:	umull	x1, w0, w1
   1e05c:	ldr	w4, [x3, #12]
   1e060:	add	x3, x2, x1
   1e064:	ldr	w1, [x2, x1]
   1e068:	madd	w0, w0, w4, w21
   1e06c:	ldr	w2, [x3, #12]
   1e070:	add	x0, x22, x0, lsl #4
   1e074:	str	x0, [x29, #216]
   1e078:	cbnz	w2, 1e084 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x36c>
   1e07c:	ldr	x0, [x24, #48]
   1e080:	ldr	w1, [x0, w1, uxtw #2]
   1e084:	mov	x0, x24
   1e088:	bl	1a828 <simpler::hbg::prg::Executor::task(unsigned int)>
   1e08c:	ldr	w1, [x29, #232]
   1e090:	cmp	x20, #0x0
   1e094:	mov	x14, x0
   1e098:	ccmp	w1, w19, #0x0, eq	// eq = none
   1e09c:	b.ne	20270 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2558>  // b.any
   1e0a0:	ldr	x1, [x29, #216]
   1e0a4:	ldrb	w0, [x0, #56]
   1e0a8:	ldp	w2, w20, [x1, #8]
   1e0ac:	str	w2, [x29, #224]
   1e0b0:	cbz	w0, 1e2f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x5d8>
   1e0b4:	mov	w1, w0
   1e0b8:	fmov	d0, x1
   1e0bc:	cnt	v0.8b, v0.8b
   1e0c0:	addv	b0, v0.8b
   1e0c4:	umov	w26, v0.b[0]
   1e0c8:	cmp	w26, #0x1
   1e0cc:	b.eq	1f0c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13b0>  // b.none
   1e0d0:	ldp	x1, x2, [x25, #16]
   1e0d4:	orr	x3, x1, x2
   1e0d8:	cbz	x3, 1e2f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x5d8>
   1e0dc:	and	w4, w0, #0x1
   1e0e0:	and	w3, w0, #0x2
   1e0e4:	tbz	w0, #2, 1f8a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b8c>
   1e0e8:	cbnz	w3, 1fe04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x20ec>
   1e0ec:	cbnz	w4, 2003c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2324>
   1e0f0:	mov	x19, #0x0                   	// #0
   1e0f4:	mov	x27, #0x0                   	// #0
   1e0f8:	mov	x12, #0x1                   	// #1
   1e0fc:	rbit	x0, x2
   1e100:	rbit	x3, x1
   1e104:	clz	x0, x0
   1e108:	cmp	x1, #0x0
   1e10c:	clz	x3, x3
   1e110:	add	w0, w0, #0x40
   1e114:	csel	w0, w0, w3, eq	// eq = none
   1e118:	subs	x4, x1, #0x1
   1e11c:	sub	w7, w0, #0x3e
   1e120:	sbc	x6, x2, xzr
   1e124:	add	w3, w0, #0x2
   1e128:	cmp	w7, #0x0
   1e12c:	lsl	x5, x12, x7
   1e130:	csel	x5, x5, xzr, ge	// ge = tcont
   1e134:	fmov	d0, x5
   1e138:	and	x4, x1, x4
   1e13c:	and	x6, x2, x6
   1e140:	lsl	x3, x12, x3
   1e144:	csel	x3, xzr, x3, ge	// ge = tcont
   1e148:	cnt	v0.8b, v0.8b
   1e14c:	mov	x1, x4
   1e150:	mov	x2, x6
   1e154:	orr	x7, x3, x5
   1e158:	cbz	x7, 1e1ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4d4>
   1e15c:	ldp	x7, x8, [x25, #64]
   1e160:	fmov	d1, x3
   1e164:	addv	b0, v0.8b
   1e168:	and	x7, x7, x3
   1e16c:	and	x8, x8, x5
   1e170:	cnt	v1.8b, v1.8b
   1e174:	orr	x7, x7, x8
   1e178:	cbnz	x7, 1e1ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4d4>
   1e17c:	ldp	x7, x8, [x25, #48]
   1e180:	addv	b2, v1.8b
   1e184:	and	x8, x8, x5
   1e188:	and	x5, x7, x3
   1e18c:	umov	w3, v0.b[0]
   1e190:	fmov	d0, x8
   1e194:	cnt	v1.8b, v0.8b
   1e198:	fmov	d0, x5
   1e19c:	umov	w5, v2.b[0]
   1e1a0:	cnt	v0.8b, v0.8b
   1e1a4:	and	x3, x3, #0xff
   1e1a8:	addv	b1, v1.8b
   1e1ac:	add	w3, w3, w5, uxtb
   1e1b0:	addv	b0, v0.8b
   1e1b4:	umov	w7, v1.b[0]
   1e1b8:	umov	w5, v0.b[0]
   1e1bc:	and	x7, x7, #0xff
   1e1c0:	add	w5, w7, w5, uxtb
   1e1c4:	cmp	w5, w3
   1e1c8:	b.ne	1e1ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4d4>  // b.any
   1e1cc:	sub	w5, w0, #0x40
   1e1d0:	lsl	x0, x12, x0
   1e1d4:	cmp	w5, #0x0
   1e1d8:	lsl	x3, x12, x5
   1e1dc:	csel	x0, xzr, x0, ge	// ge = tcont
   1e1e0:	csel	x3, x3, xzr, ge	// ge = tcont
   1e1e4:	orr	x19, x19, x0
   1e1e8:	orr	x27, x27, x3
   1e1ec:	orr	x4, x4, x6
   1e1f0:	cbnz	x4, 1e0fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   1e1f4:	orr	x0, x19, x27
   1e1f8:	mov	w22, #0x0                   	// #0
   1e1fc:	cmp	x0, #0x0
   1e200:	mov	w0, #0x2                   	// #2
   1e204:	mov	w3, w0
   1e208:	cset	w0, ne	// ne = any
   1e20c:	cmp	w20, #0x0
   1e210:	mov	w26, #0x0                   	// #0
   1e214:	csel	w0, w0, wzr, ne	// ne = any
   1e218:	cbz	w0, 1e2f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x5e0>
   1e21c:	str	w28, [x29, #128]
   1e220:	mov	w28, w22
   1e224:	str	x25, [x29, #144]
   1e228:	mov	w22, w3
   1e22c:	mov	w25, w26
   1e230:	mov	x26, x27
   1e234:	mov	w27, w20
   1e238:	mov	x20, x24
   1e23c:	mov	x24, x23
   1e240:	mov	w23, w21
   1e244:	mov	x21, x14
   1e248:	rbit	x2, x26
   1e24c:	rbit	x0, x19
   1e250:	clz	x2, x2
   1e254:	cmp	x19, #0x0
   1e258:	clz	x0, x0
   1e25c:	strb	wzr, [sp]
   1e260:	add	w2, w2, #0x40
   1e264:	sbfiz	x7, x28, #5, #32
   1e268:	csel	w2, w2, w0, eq	// eq = none
   1e26c:	subs	x0, x19, #0x1
   1e270:	and	x19, x19, x0
   1e274:	ldr	x0, [x20]
   1e278:	sbc	x1, x26, xzr
   1e27c:	add	x7, x24, x7
   1e280:	and	x26, x26, x1
   1e284:	ldr	w1, [x29, #224]
   1e288:	mov	w5, #0x0                   	// #0
   1e28c:	mov	w4, w22
   1e290:	add	w6, w1, w25
   1e294:	mov	x3, x21
   1e298:	mov	w1, w23
   1e29c:	bl	28510 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1e2a0:	orr	x1, x19, x26
   1e2a4:	add	w25, w25, #0x1
   1e2a8:	cmp	x1, #0x0
   1e2ac:	add	w28, w28, w0
   1e2b0:	cset	w1, ne	// ne = any
   1e2b4:	cmp	w27, w25
   1e2b8:	cset	w0, hi	// hi = pmore
   1e2bc:	tst	w1, w0
   1e2c0:	b.ne	1e248 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x530>  // b.any
   1e2c4:	ldr	x0, [x29, #216]
   1e2c8:	mov	w26, w25
   1e2cc:	mov	w22, w28
   1e2d0:	mov	w21, w23
   1e2d4:	ldr	w28, [x29, #128]
   1e2d8:	mov	x23, x24
   1e2dc:	ldr	x25, [x29, #144]
   1e2e0:	mov	x24, x20
   1e2e4:	ldr	w20, [x0, #12]
   1e2e8:	b	1e2f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x5e0>
   1e2ec:	nop
   1e2f0:	mov	w22, #0x0                   	// #0
   1e2f4:	mov	w26, #0x0                   	// #0
   1e2f8:	cmp	w26, w20
   1e2fc:	b.ne	20270 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2558>  // b.any
   1e300:	dsb	st
   1e304:	ldr	x0, [x29, #200]
   1e308:	add	x0, x0, #0x4
   1e30c:	stlr	w28, [x0]
   1e310:	add	x1, x24, #0x184
   1e314:	ldar	w0, [x1]
   1e318:	cmp	w28, w0
   1e31c:	b.eq	1e780 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa68>  // b.none
   1e320:	ldr	x0, [x24]
   1e324:	add	x0, x0, #0x5f, lsl #12
   1e328:	add	x0, x0, #0xdcc
   1e32c:	ldarb	w0, [x0]
   1e330:	tst	w0, #0xff
   1e334:	b.eq	1e314 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x5fc>  // b.none
   1e338:	mov	w0, #0xffffffff            	// #-1
   1e33c:	ldp	x19, x20, [sp, #32]
   1e340:	ldp	x21, x22, [sp, #48]
   1e344:	ldp	x23, x24, [sp, #64]
   1e348:	ldp	x25, x26, [sp, #80]
   1e34c:	ldp	x27, x28, [sp, #96]
   1e350:	ldp	x29, x30, [sp, #16]
   1e354:	add	sp, sp, #0xa20
   1e358:	ret
   1e35c:	nop
   1e360:	cbnz	w0, 1e610 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8f8>
   1e364:	ldr	x4, [x24, #48]
   1e368:	add	w0, w1, w3
   1e36c:	ldr	w1, [x4, x0, lsl #2]
   1e370:	ldr	x3, [x24, #8]
   1e374:	mov	x0, x24
   1e378:	ldr	x22, [x24, #56]
   1e37c:	ldr	w3, [x3, #12]
   1e380:	madd	w2, w2, w3, w21
   1e384:	add	x2, x22, x2, lsl #4
   1e388:	str	x2, [x29, #144]
   1e38c:	mov	x19, x2
   1e390:	bl	1a828 <simpler::hbg::prg::Executor::task(unsigned int)>
   1e394:	mov	x26, x0
   1e398:	ldp	w19, w1, [x19, #8]
   1e39c:	ldr	w0, [x29, #212]
   1e3a0:	ldrb	w2, [x26, #56]
   1e3a4:	sub	w0, w1, w0
   1e3a8:	str	w0, [x29, #224]
   1e3ac:	cbz	w2, 1e520 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x808>
   1e3b0:	mov	w0, w2
   1e3b4:	fmov	d0, x0
   1e3b8:	cnt	v0.8b, v0.8b
   1e3bc:	addv	b0, v0.8b
   1e3c0:	umov	w27, v0.b[0]
   1e3c4:	cmp	w27, #0x1
   1e3c8:	b.eq	1e918 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.none
   1e3cc:	ldp	x0, x3, [x25, #16]
   1e3d0:	orr	x4, x0, x3
   1e3d4:	cbz	x4, 1e520 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x808>
   1e3d8:	and	w5, w2, #0x1
   1e3dc:	and	w4, w2, #0x2
   1e3e0:	tbz	w2, #2, 1f168 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1450>
   1e3e4:	cbnz	w4, 1f630 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1918>
   1e3e8:	cbnz	w5, 1fabc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1da4>
   1e3ec:	mov	x27, #0x0                   	// #0
   1e3f0:	mov	x28, #0x0                   	// #0
   1e3f4:	mov	x12, #0x1                   	// #1
   1e3f8:	rbit	x2, x3
   1e3fc:	rbit	x4, x0
   1e400:	clz	x2, x2
   1e404:	cmp	x0, #0x0
   1e408:	clz	x4, x4
   1e40c:	add	w2, w2, #0x40
   1e410:	csel	w2, w2, w4, eq	// eq = none
   1e414:	subs	x5, x0, #0x1
   1e418:	sub	w8, w2, #0x3e
   1e41c:	sbc	x7, x3, xzr
   1e420:	add	w4, w2, #0x2
   1e424:	cmp	w8, #0x0
   1e428:	lsl	x6, x12, x8
   1e42c:	csel	x6, x6, xzr, ge	// ge = tcont
   1e430:	fmov	d0, x6
   1e434:	and	x5, x0, x5
   1e438:	and	x7, x3, x7
   1e43c:	lsl	x4, x12, x4
   1e440:	csel	x4, xzr, x4, ge	// ge = tcont
   1e444:	cnt	v0.8b, v0.8b
   1e448:	mov	x0, x5
   1e44c:	mov	x3, x7
   1e450:	orr	x8, x4, x6
   1e454:	cbz	x8, 1e4e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7d0>
   1e458:	ldp	x8, x9, [x25, #64]
   1e45c:	fmov	d1, x4
   1e460:	addv	b0, v0.8b
   1e464:	and	x8, x8, x4
   1e468:	and	x9, x9, x6
   1e46c:	cnt	v1.8b, v1.8b
   1e470:	orr	x8, x8, x9
   1e474:	cbnz	x8, 1e4e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7d0>
   1e478:	ldp	x8, x9, [x25, #48]
   1e47c:	addv	b2, v1.8b
   1e480:	and	x9, x9, x6
   1e484:	and	x6, x8, x4
   1e488:	umov	w4, v0.b[0]
   1e48c:	fmov	d0, x9
   1e490:	cnt	v1.8b, v0.8b
   1e494:	fmov	d0, x6
   1e498:	umov	w6, v2.b[0]
   1e49c:	cnt	v0.8b, v0.8b
   1e4a0:	and	x4, x4, #0xff
   1e4a4:	addv	b1, v1.8b
   1e4a8:	add	w4, w4, w6, uxtb
   1e4ac:	addv	b0, v0.8b
   1e4b0:	umov	w8, v1.b[0]
   1e4b4:	umov	w6, v0.b[0]
   1e4b8:	and	x8, x8, #0xff
   1e4bc:	add	w6, w8, w6, uxtb
   1e4c0:	cmp	w6, w4
   1e4c4:	b.ne	1e4e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7d0>  // b.any
   1e4c8:	sub	w6, w2, #0x40
   1e4cc:	lsl	x2, x12, x2
   1e4d0:	cmp	w6, #0x0
   1e4d4:	lsl	x4, x12, x6
   1e4d8:	csel	x2, xzr, x2, ge	// ge = tcont
   1e4dc:	csel	x4, x4, xzr, ge	// ge = tcont
   1e4e0:	orr	x27, x27, x2
   1e4e4:	orr	x28, x28, x4
   1e4e8:	orr	x5, x5, x7
   1e4ec:	cbnz	x5, 1e3f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x6e0>
   1e4f0:	ldr	w0, [x29, #224]
   1e4f4:	orr	x2, x27, x28
   1e4f8:	cmp	w0, #0x0
   1e4fc:	cset	w0, ne	// ne = any
   1e500:	cmp	x2, #0x0
   1e504:	csel	w0, w0, wzr, ne	// ne = any
   1e508:	mov	w2, #0x2                   	// #2
   1e50c:	mov	w5, w2
   1e510:	b	1e948 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc30>
   1e514:	nop
   1e518:	ldr	x0, [x29, #144]
   1e51c:	ldr	w1, [x0, #12]
   1e520:	ldr	w0, [x29, #212]
   1e524:	cmp	w0, w1
   1e528:	b.cc	1eb30 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe18>  // b.lo, b.ul, b.last
   1e52c:	ldr	w0, [x29, #212]
   1e530:	cmp	w1, w0
   1e534:	b.eq	1e578 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x860>  // b.none
   1e538:	ldr	x0, [x24]
   1e53c:	add	x1, x0, #0x5f, lsl #12
   1e540:	add	x1, x1, #0xdcc
   1e544:	ldarb	w1, [x1]
   1e548:	tst	w1, #0xff
   1e54c:	b.eq	1de0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf4>  // b.none
   1e550:	ldr	w0, [x29, #248]
   1e554:	ldp	x19, x20, [sp, #32]
   1e558:	ldp	x21, x22, [sp, #48]
   1e55c:	ldp	x23, x24, [sp, #64]
   1e560:	ldp	x25, x26, [sp, #80]
   1e564:	ldp	x27, x28, [sp, #96]
   1e568:	ldp	x29, x30, [sp, #16]
   1e56c:	add	sp, sp, #0xa20
   1e570:	ret
   1e574:	nop
   1e578:	sub	x0, x20, #0x1
   1e57c:	ands	x20, x20, x0
   1e580:	b.ne	1eb20 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe08>  // b.any
   1e584:	ldr	w0, [x29, #232]
   1e588:	str	wzr, [x29, #212]
   1e58c:	add	w0, w0, #0x1
   1e590:	str	w0, [x29, #232]
   1e594:	ldr	x0, [x24]
   1e598:	b	1ddf8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe0>
   1e59c:	nop
   1e5a0:	ldr	x1, [x24, #112]
   1e5a4:	ldr	x2, [x29, #136]
   1e5a8:	add	x1, x1, x2
   1e5ac:	ldar	w1, [x1]
   1e5b0:	ldr	w2, [x29, #232]
   1e5b4:	cmp	w2, w1
   1e5b8:	b.cc	1de8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x174>  // b.lo, b.ul, b.last
   1e5bc:	cbnz	w21, 1ddf8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe0>
   1e5c0:	ldp	x1, x2, [x25, #16]
   1e5c4:	ldp	x4, x3, [x25, #32]
   1e5c8:	orr	x4, x1, x4
   1e5cc:	orr	x3, x2, x3
   1e5d0:	ldp	x1, x2, [x25, #48]
   1e5d4:	bic	x1, x4, x1
   1e5d8:	bic	x2, x3, x2
   1e5dc:	orr	x1, x1, x2
   1e5e0:	cbnz	x1, 1ddf8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe0>
   1e5e4:	add	x1, x24, #0x140
   1e5e8:	ldar	w1, [x1]
   1e5ec:	cbnz	w1, 1ddf8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe0>
   1e5f0:	ldr	x1, [x29, #184]
   1e5f4:	mov	w3, #0x0                   	// #0
   1e5f8:	add	x2, x29, #0x100
   1e5fc:	mov	x0, x24
   1e600:	bl	1a8c8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1e604:	ldr	x0, [x24]
   1e608:	b	1ddf8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe0>
   1e60c:	nop
   1e610:	udiv	w4, w3, w0
   1e614:	ldp	w5, w6, [x28, #4]
   1e618:	msub	w0, w4, w0, w3
   1e61c:	mul	w0, w0, w6
   1e620:	madd	w0, w4, w5, w0
   1e624:	add	w1, w0, w1
   1e628:	b	1e370 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x658>
   1e62c:	nop
   1e630:	cbnz	x20, 1e538 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x820>
   1e634:	ldr	w0, [x29, #232]
   1e638:	mov	x20, #0x0                   	// #0
   1e63c:	add	w0, w0, #0x1
   1e640:	str	w0, [x29, #232]
   1e644:	ldr	x0, [x24]
   1e648:	b	1ddf8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe0>
   1e64c:	nop
   1e650:	udiv	w2, w3, w0
   1e654:	msub	w0, w2, w0, w3
   1e658:	ldp	w4, w3, [x28, #4]
   1e65c:	mul	w0, w0, w3
   1e660:	madd	w0, w2, w4, w0
   1e664:	add	w1, w0, w1
   1e668:	mov	x0, x24
   1e66c:	bl	1a828 <simpler::hbg::prg::Executor::task(unsigned int)>
   1e670:	ldrb	w2, [x0, #56]
   1e674:	cbnz	w2, 1df04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ec>
   1e678:	ldp	x1, x0, [x25, #32]
   1e67c:	mov	w4, #0x3                   	// #3
   1e680:	ldp	x3, x2, [x25, #48]
   1e684:	ldp	x19, x9, [x25, #64]
   1e688:	orr	x3, x19, x3
   1e68c:	orr	x2, x9, x2
   1e690:	bic	x19, x1, x3
   1e694:	bic	x27, x0, x2
   1e698:	mov	w0, #0x1                   	// #1
   1e69c:	mov	w1, w0
   1e6a0:	cbz	x20, 1e634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x91c>
   1e6a4:	orr	x0, x19, x27
   1e6a8:	cbnz	x0, 1df48 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x230>
   1e6ac:	ldr	x0, [x24]
   1e6b0:	b	1e53c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x824>
   1e6b4:	nop
   1e6b8:	ldr	x25, [x29, #224]
   1e6bc:	cbz	w22, 1e634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x91c>
   1e6c0:	dsb	st
   1e6c4:	ldr	x0, [x29, #288]
   1e6c8:	mov	x19, #0x0                   	// #0
   1e6cc:	cbz	x0, 1e6d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9c0>
   1e6d0:	bl	ba10 <get_sys_cnt_aicpu()>
   1e6d4:	mov	x19, x0
   1e6d8:	cmp	w22, #0x0
   1e6dc:	b.le	1e630 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x918>
   1e6e0:	sub	w22, w22, #0x1
   1e6e4:	add	x27, x23, #0x20
   1e6e8:	mov	w0, #0x20                  	// #32
   1e6ec:	mov	x26, x23
   1e6f0:	umaddl	x22, w22, w0, x27
   1e6f4:	b	1e718 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa00>
   1e6f8:	ldr	w1, [x26, #8]
   1e6fc:	ldr	x0, [x26]
   1e700:	mov	x26, x27
   1e704:	add	x0, x0, #0xa0
   1e708:	bl	ab08 <reg_store_release(unsigned int volatile*, unsigned int)>
   1e70c:	cmp	x27, x22
   1e710:	b.eq	1e630 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x918>  // b.none
   1e714:	add	x27, x27, #0x20
   1e718:	ldr	x0, [x26, #16]
   1e71c:	cbz	x0, 1e724 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa0c>
   1e720:	str	x19, [x0]
   1e724:	ldr	w28, [x26, #24]
   1e728:	cmp	w28, #0xf
   1e72c:	b.hi	1e6f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9e0>  // b.pmore
   1e730:	bl	15c58 <get_platform_phase_base>
   1e734:	cmp	x0, #0x0
   1e738:	ccmp	w21, #0x5, #0x2, ne	// ne = any
   1e73c:	b.hi	1e6f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9e0>  // b.pmore
   1e740:	ldr	x1, [x29, #112]
   1e744:	adds	x1, x0, x1
   1e748:	str	x1, [x29, #224]
   1e74c:	b.eq	1e6f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9e0>  // b.none
   1e750:	bl	ba10 <get_sys_cnt_aicpu()>
   1e754:	sbfiz	x28, x28, #4, #32
   1e758:	ldr	x1, [x29, #224]
   1e75c:	ldr	x2, [x1, x28]
   1e760:	cmp	x0, x2
   1e764:	b.cs	1e6f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9e0>  // b.hs, b.nlast
   1e768:	str	x0, [x1, x28]
   1e76c:	b	1e6f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9e0>
   1e770:	ldr	x25, [x29, #224]
   1e774:	cbnz	w22, 1e6c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9a8>
   1e778:	ldr	x0, [x24]
   1e77c:	b	1e53c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x824>
   1e780:	cbnz	w22, 1ec58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf40>
   1e784:	ldr	x0, [x29, #200]
   1e788:	add	x0, x0, #0x8
   1e78c:	stlr	w28, [x0]
   1e790:	mov	x20, #0x0                   	// #0
   1e794:	ldr	x0, [x24]
   1e798:	str	w28, [x29, #216]
   1e79c:	b	1ddf8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe0>
   1e7a0:	ldp	x0, x1, [x25, #16]
   1e7a4:	orr	x3, x0, x1
   1e7a8:	cbz	x3, 1f0b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13a0>
   1e7ac:	and	w4, w2, #0x1
   1e7b0:	and	w3, w2, #0x2
   1e7b4:	tbz	w2, #2, 1ed08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xff0>
   1e7b8:	cbnz	w3, 1ee40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1128>
   1e7bc:	cbnz	w4, 1f3e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x16cc>
   1e7c0:	mov	x19, #0x0                   	// #0
   1e7c4:	mov	x27, #0x0                   	// #0
   1e7c8:	mov	x12, #0x1                   	// #1
   1e7cc:	rbit	x2, x1
   1e7d0:	rbit	x3, x0
   1e7d4:	clz	x2, x2
   1e7d8:	cmp	x0, #0x0
   1e7dc:	clz	x3, x3
   1e7e0:	add	w2, w2, #0x40
   1e7e4:	csel	w2, w2, w3, eq	// eq = none
   1e7e8:	subs	x4, x0, #0x1
   1e7ec:	sub	w7, w2, #0x3e
   1e7f0:	sbc	x6, x1, xzr
   1e7f4:	add	w3, w2, #0x2
   1e7f8:	cmp	w7, #0x0
   1e7fc:	lsl	x5, x12, x7
   1e800:	csel	x5, x5, xzr, ge	// ge = tcont
   1e804:	fmov	d0, x5
   1e808:	and	x4, x0, x4
   1e80c:	and	x6, x1, x6
   1e810:	lsl	x3, x12, x3
   1e814:	csel	x3, xzr, x3, ge	// ge = tcont
   1e818:	cnt	v0.8b, v0.8b
   1e81c:	mov	x0, x4
   1e820:	mov	x1, x6
   1e824:	orr	x7, x3, x5
   1e828:	cbz	x7, 1e8bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xba4>
   1e82c:	ldp	x7, x8, [x25, #64]
   1e830:	fmov	d1, x3
   1e834:	addv	b0, v0.8b
   1e838:	and	x7, x7, x3
   1e83c:	and	x8, x8, x5
   1e840:	cnt	v1.8b, v1.8b
   1e844:	orr	x7, x7, x8
   1e848:	cbnz	x7, 1e8bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xba4>
   1e84c:	ldp	x7, x8, [x25, #48]
   1e850:	addv	b2, v1.8b
   1e854:	and	x8, x8, x5
   1e858:	and	x5, x7, x3
   1e85c:	umov	w3, v0.b[0]
   1e860:	fmov	d0, x8
   1e864:	cnt	v1.8b, v0.8b
   1e868:	fmov	d0, x5
   1e86c:	umov	w5, v2.b[0]
   1e870:	cnt	v0.8b, v0.8b
   1e874:	and	x3, x3, #0xff
   1e878:	addv	b1, v1.8b
   1e87c:	add	w5, w3, w5, uxtb
   1e880:	addv	b0, v0.8b
   1e884:	umov	w7, v1.b[0]
   1e888:	umov	w3, v0.b[0]
   1e88c:	and	x7, x7, #0xff
   1e890:	add	w3, w7, w3, uxtb
   1e894:	cmp	w5, w3
   1e898:	b.ne	1e8bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xba4>  // b.any
   1e89c:	sub	w5, w2, #0x40
   1e8a0:	lsl	x2, x12, x2
   1e8a4:	cmp	w5, #0x0
   1e8a8:	lsl	x3, x12, x5
   1e8ac:	csel	x2, xzr, x2, ge	// ge = tcont
   1e8b0:	csel	x3, x3, xzr, ge	// ge = tcont
   1e8b4:	orr	x19, x19, x2
   1e8b8:	orr	x27, x27, x3
   1e8bc:	orr	x4, x4, x6
   1e8c0:	cbnz	x4, 1e7cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xab4>
   1e8c4:	mov	w0, #0x2                   	// #2
   1e8c8:	mov	w1, #0x0                   	// #0
   1e8cc:	mov	w4, w0
   1e8d0:	b	1e6a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x988>
   1e8d4:	nop
   1e8d8:	ldp	x3, x2, [x25, #16]
   1e8dc:	ldp	x1, x0, [x25, #64]
   1e8e0:	ldp	x5, x4, [x25, #48]
   1e8e4:	and	x1, x1, x3
   1e8e8:	and	x0, x0, x2
   1e8ec:	mvn	x1, x1
   1e8f0:	mvn	x0, x0
   1e8f4:	and	x19, x5, x3
   1e8f8:	and	x9, x4, x2
   1e8fc:	and	x19, x19, x1
   1e900:	and	x27, x9, x0
   1e904:	orr	x6, x19, x27
   1e908:	cbz	x6, 1f148 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1430>
   1e90c:	mov	w4, #0x0                   	// #0
   1e910:	b	1df40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x228>
   1e914:	nop
   1e918:	ldr	w0, [x29, #224]
   1e91c:	ldp	x4, x3, [x25, #48]
   1e920:	cmp	w0, #0x0
   1e924:	cset	w0, ne	// ne = any
   1e928:	tbnz	w2, #0, 1eae8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xdd0>
   1e92c:	ldp	x9, x10, [x25, #32]
   1e930:	mov	w5, w27
   1e934:	and	x28, x10, x3
   1e938:	and	x27, x9, x4
   1e93c:	orr	x2, x27, x28
   1e940:	cmp	x2, #0x0
   1e944:	csel	w0, w0, wzr, ne	// ne = any
   1e948:	ldr	w2, [x29, #212]
   1e94c:	mov	w22, #0x0                   	// #0
   1e950:	add	w2, w2, w19
   1e954:	cbz	w0, 1e520 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x808>
   1e958:	stp	x25, x20, [x29, #120]
   1e95c:	mov	x19, x24
   1e960:	mov	w25, w22
   1e964:	mov	x24, x28
   1e968:	mov	w20, w2
   1e96c:	mov	w28, w5
   1e970:	rbit	x2, x24
   1e974:	rbit	x0, x27
   1e978:	clz	x2, x2
   1e97c:	cmp	x27, #0x0
   1e980:	clz	x0, x0
   1e984:	strb	wzr, [sp]
   1e988:	add	w2, w2, #0x40
   1e98c:	sbfiz	x7, x25, #5, #32
   1e990:	csel	w2, w2, w0, eq	// eq = none
   1e994:	subs	x0, x27, #0x1
   1e998:	and	x27, x27, x0
   1e99c:	ldr	x0, [x19]
   1e9a0:	sbc	x1, x24, xzr
   1e9a4:	add	w6, w20, w22
   1e9a8:	and	x24, x24, x1
   1e9ac:	add	x7, x23, x7
   1e9b0:	mov	w1, w21
   1e9b4:	mov	w5, #0x0                   	// #0
   1e9b8:	mov	w4, w28
   1e9bc:	mov	x3, x26
   1e9c0:	bl	28510 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1e9c4:	add	w25, w25, w0
   1e9c8:	orr	x1, x27, x24
   1e9cc:	ldr	w0, [x29, #224]
   1e9d0:	cmp	x1, #0x0
   1e9d4:	add	w22, w22, #0x1
   1e9d8:	cset	w1, ne	// ne = any
   1e9dc:	cmp	w22, w0
   1e9e0:	cset	w0, cc	// cc = lo, ul, last
   1e9e4:	tst	w1, w0
   1e9e8:	b.ne	1e970 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc58>  // b.any
   1e9ec:	ldr	w0, [x29, #212]
   1e9f0:	mov	x24, x19
   1e9f4:	mov	w19, w22
   1e9f8:	mov	w22, w25
   1e9fc:	add	w0, w0, w19
   1ea00:	str	w0, [x29, #212]
   1ea04:	ldp	x25, x20, [x29, #120]
   1ea08:	cbz	w22, 1e518 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x800>
   1ea0c:	dsb	st
   1ea10:	ldr	x0, [x29, #288]
   1ea14:	mov	x27, #0x0                   	// #0
   1ea18:	cbz	x0, 1ea24 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd0c>
   1ea1c:	bl	ba10 <get_sys_cnt_aicpu()>
   1ea20:	mov	x27, x0
   1ea24:	cmp	w22, #0x0
   1ea28:	b.le	1ead8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xdc0>
   1ea2c:	sub	w12, w22, #0x1
   1ea30:	add	x28, x23, #0x20
   1ea34:	mov	w26, #0x20                  	// #32
   1ea38:	mov	x19, x23
   1ea3c:	umaddl	x26, w12, w26, x28
   1ea40:	b	1ea68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd50>
   1ea44:	nop
   1ea48:	ldr	w1, [x19, #8]
   1ea4c:	ldr	x0, [x19]
   1ea50:	mov	x19, x28
   1ea54:	add	x0, x0, #0xa0
   1ea58:	bl	ab08 <reg_store_release(unsigned int volatile*, unsigned int)>
   1ea5c:	cmp	x28, x26
   1ea60:	b.eq	1ead8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xdc0>  // b.none
   1ea64:	add	x28, x28, #0x20
   1ea68:	ldr	x0, [x19, #16]
   1ea6c:	cbz	x0, 1ea74 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd5c>
   1ea70:	str	x27, [x0]
   1ea74:	ldr	w22, [x19, #24]
   1ea78:	cmp	w22, #0xf
   1ea7c:	b.hi	1ea48 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd30>  // b.pmore
   1ea80:	bl	15c58 <get_platform_phase_base>
   1ea84:	cmp	x0, #0x0
   1ea88:	ccmp	w21, #0x5, #0x2, ne	// ne = any
   1ea8c:	b.hi	1ea48 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd30>  // b.pmore
   1ea90:	ldr	x1, [x29, #112]
   1ea94:	adds	x1, x0, x1
   1ea98:	str	x1, [x29, #224]
   1ea9c:	b.eq	1ea48 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd30>  // b.none
   1eaa0:	bl	ba10 <get_sys_cnt_aicpu()>
   1eaa4:	sbfiz	x22, x22, #4, #32
   1eaa8:	ldr	x1, [x29, #224]
   1eaac:	ldr	x2, [x1, x22]
   1eab0:	cmp	x0, x2
   1eab4:	b.cs	1ea48 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd30>  // b.hs, b.nlast
   1eab8:	str	x0, [x1, x22]
   1eabc:	ldr	w1, [x19, #8]
   1eac0:	ldr	x0, [x19]
   1eac4:	mov	x19, x28
   1eac8:	add	x0, x0, #0xa0
   1eacc:	bl	ab08 <reg_store_release(unsigned int volatile*, unsigned int)>
   1ead0:	cmp	x28, x26
   1ead4:	b.ne	1ea64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd4c>  // b.any
   1ead8:	ldr	x0, [x29, #144]
   1eadc:	ldr	w1, [x0, #12]
   1eae0:	b	1e52c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x814>
   1eae4:	nop
   1eae8:	ldp	x5, x2, [x25, #16]
   1eaec:	ldp	x9, x10, [x25, #64]
   1eaf0:	and	x4, x5, x4
   1eaf4:	and	x3, x2, x3
   1eaf8:	and	x9, x9, x5
   1eafc:	and	x10, x10, x2
   1eb00:	bic	x27, x4, x9
   1eb04:	bic	x28, x3, x10
   1eb08:	orr	x2, x27, x28
   1eb0c:	mov	w5, #0x0                   	// #0
   1eb10:	cmp	x2, #0x0
   1eb14:	csel	w0, w0, wzr, ne	// ne = any
   1eb18:	b	1e948 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc30>
   1eb1c:	nop
   1eb20:	ldr	x0, [x24]
   1eb24:	str	wzr, [x29, #212]
   1eb28:	b	1ddf8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe0>
   1eb2c:	nop
   1eb30:	ldrb	w0, [x26, #56]
   1eb34:	cbnz	w0, 1ee08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10f0>
   1eb38:	ldp	x3, x2, [x25, #48]
   1eb3c:	mov	w0, #0x3                   	// #3
   1eb40:	ldp	x19, x9, [x25, #64]
   1eb44:	mov	w4, w0
   1eb48:	orr	x3, x3, x19
   1eb4c:	orr	x2, x2, x9
   1eb50:	ldp	x19, x9, [x25, #32]
   1eb54:	bic	x19, x19, x3
   1eb58:	bic	x28, x9, x2
   1eb5c:	ldr	w0, [x29, #212]
   1eb60:	sub	w0, w1, w0
   1eb64:	mov	w2, w0
   1eb68:	orr	x0, x19, x28
   1eb6c:	cbz	x0, 1e538 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x820>
   1eb70:	ldr	x0, [x29, #144]
   1eb74:	mov	w22, #0x0                   	// #0
   1eb78:	ldr	w1, [x29, #212]
   1eb7c:	mov	w27, #0x0                   	// #0
   1eb80:	stp	x25, x20, [x29, #120]
   1eb84:	mov	w25, w27
   1eb88:	mov	x20, x26
   1eb8c:	mov	x27, x28
   1eb90:	ldr	w0, [x0, #8]
   1eb94:	mov	w26, w2
   1eb98:	mov	w28, w4
   1eb9c:	add	w0, w0, w1
   1eba0:	str	w0, [x29, #224]
   1eba4:	mov	x0, x24
   1eba8:	mov	w24, w22
   1ebac:	mov	x22, x0
   1ebb0:	rbit	x2, x27
   1ebb4:	rbit	x0, x19
   1ebb8:	clz	x2, x2
   1ebbc:	cmp	x19, #0x0
   1ebc0:	strb	wzr, [sp]
   1ebc4:	clz	x0, x0
   1ebc8:	add	w2, w2, #0x40
   1ebcc:	sbfiz	x7, x24, #5, #32
   1ebd0:	csel	w2, w2, w0, eq	// eq = none
   1ebd4:	subs	x0, x19, #0x1
   1ebd8:	and	x19, x19, x0
   1ebdc:	ldr	x0, [x22]
   1ebe0:	sbc	x1, x27, xzr
   1ebe4:	add	x7, x23, x7
   1ebe8:	and	x27, x27, x1
   1ebec:	ldr	w1, [x29, #224]
   1ebf0:	mov	w5, #0x1                   	// #1
   1ebf4:	mov	w4, w28
   1ebf8:	add	w6, w1, w25
   1ebfc:	mov	x3, x20
   1ec00:	mov	w1, w21
   1ec04:	add	w25, w25, #0x1
   1ec08:	bl	28510 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1ec0c:	add	w24, w24, w0
   1ec10:	cmp	w26, w25
   1ec14:	orr	x1, x19, x27
   1ec18:	cset	w0, hi	// hi = pmore
   1ec1c:	cmp	x1, #0x0
   1ec20:	csel	w0, w0, wzr, ne	// ne = any
   1ec24:	cbnz	w0, 1ebb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe98>
   1ec28:	mov	x0, x22
   1ec2c:	mov	w22, w24
   1ec30:	mov	x24, x0
   1ec34:	ldr	w0, [x29, #212]
   1ec38:	add	w0, w0, w25
   1ec3c:	str	w0, [x29, #212]
   1ec40:	ldp	x25, x20, [x29, #120]
   1ec44:	cbnz	w22, 1ea0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xcf4>
   1ec48:	ldr	x0, [x29, #144]
   1ec4c:	ldr	w1, [x0, #12]
   1ec50:	b	1e52c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x814>
   1ec54:	nop
   1ec58:	dsb	st
   1ec5c:	ldr	x0, [x29, #288]
   1ec60:	mov	x20, #0x0                   	// #0
   1ec64:	cbz	x0, 1ec70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf58>
   1ec68:	bl	ba10 <get_sys_cnt_aicpu()>
   1ec6c:	mov	x20, x0
   1ec70:	cmp	w22, #0x0
   1ec74:	b.le	1e784 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa6c>
   1ec78:	sub	w12, w22, #0x1
   1ec7c:	add	x26, x23, #0x20
   1ec80:	mov	w19, #0x20                  	// #32
   1ec84:	mov	x22, x23
   1ec88:	umaddl	x19, w12, w19, x26
   1ec8c:	b	1ecb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf98>
   1ec90:	ldr	w1, [x22, #8]
   1ec94:	ldr	x0, [x22]
   1ec98:	mov	x22, x26
   1ec9c:	add	x0, x0, #0xa0
   1eca0:	bl	ab08 <reg_store_release(unsigned int volatile*, unsigned int)>
   1eca4:	cmp	x26, x19
   1eca8:	b.eq	1e784 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa6c>  // b.none
   1ecac:	add	x26, x26, #0x20
   1ecb0:	ldr	x0, [x22, #16]
   1ecb4:	cbz	x0, 1ecbc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfa4>
   1ecb8:	str	x20, [x0]
   1ecbc:	ldr	w27, [x22, #24]
   1ecc0:	cmp	w27, #0xf
   1ecc4:	b.hi	1ec90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf78>  // b.pmore
   1ecc8:	bl	15c58 <get_platform_phase_base>
   1eccc:	cmp	x0, #0x0
   1ecd0:	ccmp	w21, #0x5, #0x2, ne	// ne = any
   1ecd4:	b.hi	1ec90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf78>  // b.pmore
   1ecd8:	ldr	x1, [x29, #112]
   1ecdc:	adds	x1, x0, x1
   1ece0:	str	x1, [x29, #224]
   1ece4:	b.eq	1ec90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf78>  // b.none
   1ece8:	bl	ba10 <get_sys_cnt_aicpu()>
   1ecec:	sbfiz	x27, x27, #4, #32
   1ecf0:	ldr	x1, [x29, #224]
   1ecf4:	ldr	x2, [x1, x27]
   1ecf8:	cmp	x0, x2
   1ecfc:	b.cs	1ec90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf78>  // b.hs, b.nlast
   1ed00:	str	x0, [x1, x27]
   1ed04:	b	1ec90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf78>
   1ed08:	cbnz	w3, 1ef88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1270>
   1ed0c:	cbz	w4, 1f0a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1388>
   1ed10:	ldr	x2, [x29, #104]
   1ed14:	mov	x19, #0x0                   	// #0
   1ed18:	mov	x27, #0x0                   	// #0
   1ed1c:	mov	x11, #0x1                   	// #1
   1ed20:	ldr	x13, [x2, #4736]
   1ed24:	ldr	x12, [x2, #4744]
   1ed28:	rbit	x2, x1
   1ed2c:	rbit	x3, x0
   1ed30:	clz	x2, x2
   1ed34:	cmp	x0, #0x0
   1ed38:	clz	x3, x3
   1ed3c:	add	w2, w2, #0x40
   1ed40:	csel	w2, w2, w3, eq	// eq = none
   1ed44:	subs	x3, x0, #0x1
   1ed48:	sub	w6, w2, #0x40
   1ed4c:	sbc	x5, x1, xzr
   1ed50:	cmp	w6, #0x0
   1ed54:	lsl	x2, x11, x2
   1ed58:	lsl	x4, x11, x6
   1ed5c:	csel	x4, x4, xzr, ge	// ge = tcont
   1ed60:	fmov	d0, x4
   1ed64:	csel	x2, xzr, x2, ge	// ge = tcont
   1ed68:	and	x3, x0, x3
   1ed6c:	and	x5, x1, x5
   1ed70:	cnt	v1.8b, v0.8b
   1ed74:	fmov	d0, x2
   1ed78:	and	x6, x2, x13
   1ed7c:	and	x7, x4, x12
   1ed80:	mov	x0, x3
   1ed84:	cnt	v0.8b, v0.8b
   1ed88:	mov	x1, x5
   1ed8c:	orr	x6, x6, x7
   1ed90:	cbnz	x6, 1edf0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10d8>
   1ed94:	ldp	x6, x7, [x25, #48]
   1ed98:	addv	b2, v0.8b
   1ed9c:	addv	b3, v1.8b
   1eda0:	and	x7, x7, x4
   1eda4:	fmov	d0, x7
   1eda8:	and	x6, x6, x2
   1edac:	cnt	v1.8b, v0.8b
   1edb0:	fmov	d0, x6
   1edb4:	umov	w7, v2.b[0]
   1edb8:	cnt	v0.8b, v0.8b
   1edbc:	umov	w6, v3.b[0]
   1edc0:	addv	b1, v1.8b
   1edc4:	addv	b0, v0.8b
   1edc8:	and	x6, x6, #0xff
   1edcc:	add	w7, w6, w7, uxtb
   1edd0:	umov	w8, v1.b[0]
   1edd4:	umov	w6, v0.b[0]
   1edd8:	and	x8, x8, #0xff
   1eddc:	add	w6, w8, w6, uxtb
   1ede0:	cmp	w7, w6
   1ede4:	b.ne	1edf0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10d8>  // b.any
   1ede8:	orr	x19, x19, x2
   1edec:	orr	x27, x27, x4
   1edf0:	orr	x3, x3, x5
   1edf4:	cbnz	x3, 1ed28 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1010>
   1edf8:	mov	w0, #0x2                   	// #2
   1edfc:	mov	w1, #0x0                   	// #0
   1ee00:	mov	w4, w0
   1ee04:	b	1e6a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x988>
   1ee08:	mov	w2, w0
   1ee0c:	fmov	d0, x2
   1ee10:	cnt	v0.8b, v0.8b
   1ee14:	addv	b0, v0.8b
   1ee18:	umov	w28, v0.b[0]
   1ee1c:	cmp	w28, #0x1
   1ee20:	b.ne	1e538 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x820>  // b.any
   1ee24:	ldp	x3, x2, [x25, #48]
   1ee28:	ldp	x19, x9, [x25, #64]
   1ee2c:	mvn	x5, x3
   1ee30:	mvn	x4, x2
   1ee34:	tbnz	w0, #0, 1f87c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b64>
   1ee38:	mov	w4, w28
   1ee3c:	b	1eb48 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe30>
   1ee40:	cbnz	w4, 1f4f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x17e0>
   1ee44:	mov	x19, #0x0                   	// #0
   1ee48:	mov	x27, #0x0                   	// #0
   1ee4c:	mov	x7, #0x1                   	// #1
   1ee50:	rbit	x2, x1
   1ee54:	rbit	x3, x0
   1ee58:	clz	x2, x2
   1ee5c:	cmp	x0, #0x0
   1ee60:	clz	x3, x3
   1ee64:	add	w2, w2, #0x40
   1ee68:	csel	w2, w2, w3, eq	// eq = none
   1ee6c:	subs	x3, x0, #0x1
   1ee70:	sub	w6, w2, #0x3f
   1ee74:	add	w5, w2, #0x1
   1ee78:	sbc	x10, x1, xzr
   1ee7c:	sub	w9, w2, #0x3e
   1ee80:	cmp	w6, #0x0
   1ee84:	add	w4, w2, #0x2
   1ee88:	lsl	x8, x7, x6
   1ee8c:	csel	x8, x8, xzr, ge	// ge = tcont
   1ee90:	lsl	x5, x7, x5
   1ee94:	csel	x5, xzr, x5, ge	// ge = tcont
   1ee98:	cmp	w9, #0x0
   1ee9c:	lsl	x6, x7, x9
   1eea0:	lsl	x4, x7, x4
   1eea4:	csel	x6, x6, xzr, ge	// ge = tcont
   1eea8:	csel	x4, xzr, x4, ge	// ge = tcont
   1eeac:	orr	x6, x8, x6
   1eeb0:	orr	x4, x5, x4
   1eeb4:	fmov	d1, x6
   1eeb8:	fmov	d0, x4
   1eebc:	and	x3, x0, x3
   1eec0:	and	x4, x1, x10
   1eec4:	mov	x0, x3
   1eec8:	orr	v4.8b, v0.8b, v1.8b
   1eecc:	cnt	v3.8b, v1.8b
   1eed0:	mov	x1, x4
   1eed4:	cnt	v2.8b, v0.8b
   1eed8:	fmov	x5, d4
   1eedc:	cbz	x5, 1ef6c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1254>
   1eee0:	fmov	x8, d0
   1eee4:	addv	b3, v3.8b
   1eee8:	ldp	x5, x6, [x25, #64]
   1eeec:	addv	b2, v2.8b
   1eef0:	and	x5, x5, x8
   1eef4:	fmov	x8, d1
   1eef8:	and	x6, x6, x8
   1eefc:	orr	x5, x5, x6
   1ef00:	cbnz	x5, 1ef6c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1254>
   1ef04:	ldr	d4, [x25, #56]
   1ef08:	umov	w6, v3.b[0]
   1ef0c:	umov	w5, v2.b[0]
   1ef10:	and	v1.8b, v4.8b, v1.8b
   1ef14:	ldr	d4, [x25, #48]
   1ef18:	and	x6, x6, #0xff
   1ef1c:	add	w5, w6, w5, uxtb
   1ef20:	and	v0.8b, v4.8b, v0.8b
   1ef24:	cnt	v1.8b, v1.8b
   1ef28:	cnt	v0.8b, v0.8b
   1ef2c:	addv	b1, v1.8b
   1ef30:	addv	b0, v0.8b
   1ef34:	umov	w8, v1.b[0]
   1ef38:	umov	w6, v0.b[0]
   1ef3c:	and	x8, x8, #0xff
   1ef40:	add	w6, w8, w6, uxtb
   1ef44:	cmp	w5, w6
   1ef48:	b.ne	1ef6c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1254>  // b.any
   1ef4c:	sub	w6, w2, #0x40
   1ef50:	lsl	x2, x7, x2
   1ef54:	cmp	w6, #0x0
   1ef58:	lsl	x5, x7, x6
   1ef5c:	csel	x2, xzr, x2, ge	// ge = tcont
   1ef60:	csel	x5, x5, xzr, ge	// ge = tcont
   1ef64:	orr	x19, x19, x2
   1ef68:	orr	x27, x27, x5
   1ef6c:	orr	x3, x3, x4
   1ef70:	cbnz	x3, 1ee50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1138>
   1ef74:	mov	w0, #0x2                   	// #2
   1ef78:	mov	w1, #0x0                   	// #0
   1ef7c:	mov	w4, w0
   1ef80:	b	1e6a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x988>
   1ef84:	nop
   1ef88:	cbnz	w4, 1f2d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x15b8>
   1ef8c:	mov	x19, #0x0                   	// #0
   1ef90:	mov	x27, #0x0                   	// #0
   1ef94:	mov	x11, #0x1                   	// #1
   1ef98:	rbit	x2, x1
   1ef9c:	rbit	x3, x0
   1efa0:	clz	x2, x2
   1efa4:	cmp	x0, #0x0
   1efa8:	clz	x3, x3
   1efac:	add	w2, w2, #0x40
   1efb0:	csel	w2, w2, w3, eq	// eq = none
   1efb4:	subs	x4, x0, #0x1
   1efb8:	sub	w7, w2, #0x3f
   1efbc:	sbc	x6, x1, xzr
   1efc0:	add	w3, w2, #0x1
   1efc4:	cmp	w7, #0x0
   1efc8:	lsl	x5, x11, x7
   1efcc:	csel	x5, x5, xzr, ge	// ge = tcont
   1efd0:	fmov	d0, x5
   1efd4:	and	x4, x0, x4
   1efd8:	and	x6, x1, x6
   1efdc:	lsl	x3, x11, x3
   1efe0:	csel	x3, xzr, x3, ge	// ge = tcont
   1efe4:	cnt	v0.8b, v0.8b
   1efe8:	mov	x0, x4
   1efec:	mov	x1, x6
   1eff0:	orr	x7, x3, x5
   1eff4:	cbz	x7, 1f088 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1370>
   1eff8:	ldp	x7, x8, [x25, #64]
   1effc:	fmov	d1, x3
   1f000:	addv	b0, v0.8b
   1f004:	and	x7, x7, x3
   1f008:	and	x8, x8, x5
   1f00c:	cnt	v1.8b, v1.8b
   1f010:	orr	x7, x7, x8
   1f014:	cbnz	x7, 1f088 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1370>
   1f018:	ldp	x7, x8, [x25, #48]
   1f01c:	addv	b2, v1.8b
   1f020:	and	x8, x8, x5
   1f024:	and	x5, x7, x3
   1f028:	umov	w3, v0.b[0]
   1f02c:	fmov	d0, x8
   1f030:	cnt	v1.8b, v0.8b
   1f034:	fmov	d0, x5
   1f038:	umov	w5, v2.b[0]
   1f03c:	cnt	v0.8b, v0.8b
   1f040:	and	x3, x3, #0xff
   1f044:	addv	b1, v1.8b
   1f048:	add	w5, w3, w5, uxtb
   1f04c:	addv	b0, v0.8b
   1f050:	umov	w7, v1.b[0]
   1f054:	umov	w3, v0.b[0]
   1f058:	and	x7, x7, #0xff
   1f05c:	add	w3, w7, w3, uxtb
   1f060:	cmp	w5, w3
   1f064:	b.ne	1f088 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1370>  // b.any
   1f068:	sub	w5, w2, #0x40
   1f06c:	lsl	x2, x11, x2
   1f070:	cmp	w5, #0x0
   1f074:	lsl	x3, x11, x5
   1f078:	csel	x2, xzr, x2, ge	// ge = tcont
   1f07c:	csel	x3, x3, xzr, ge	// ge = tcont
   1f080:	orr	x19, x19, x2
   1f084:	orr	x27, x27, x3
   1f088:	orr	x4, x4, x6
   1f08c:	cbnz	x4, 1ef98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1280>
   1f090:	mov	w0, #0x2                   	// #2
   1f094:	mov	w1, #0x0                   	// #0
   1f098:	mov	w4, w0
   1f09c:	b	1e6a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x988>
   1f0a0:	subs	x2, x0, #0x1
   1f0a4:	and	x0, x0, x2
   1f0a8:	sbc	x2, x1, xzr
   1f0ac:	and	x1, x1, x2
   1f0b0:	orr	x2, x0, x1
   1f0b4:	cbnz	x2, 1f0a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1388>
   1f0b8:	cbz	x20, 1e634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x91c>
   1f0bc:	ldr	x0, [x24]
   1f0c0:	b	1e53c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x824>
   1f0c4:	nop
   1f0c8:	cmp	w20, #0x0
   1f0cc:	cset	w5, ne	// ne = any
   1f0d0:	ldp	x2, x1, [x25, #48]
   1f0d4:	tbnz	w0, #0, 1f108 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13f0>
   1f0d8:	ldp	x19, x10, [x25, #32]
   1f0dc:	mov	w3, w26
   1f0e0:	and	x19, x19, x2
   1f0e4:	and	x27, x10, x1
   1f0e8:	orr	x0, x19, x27
   1f0ec:	cmp	x0, #0x0
   1f0f0:	csel	w0, w5, wzr, ne	// ne = any
   1f0f4:	mov	w22, #0x0                   	// #0
   1f0f8:	mov	w26, #0x0                   	// #0
   1f0fc:	cbnz	w0, 1e21c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x504>
   1f100:	b	1e2f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x5e0>
   1f104:	nop
   1f108:	ldp	x4, x3, [x25, #16]
   1f10c:	ldp	x19, x10, [x25, #64]
   1f110:	and	x1, x3, x1
   1f114:	and	x2, x4, x2
   1f118:	and	x10, x10, x3
   1f11c:	and	x19, x19, x4
   1f120:	bic	x19, x2, x19
   1f124:	bic	x27, x1, x10
   1f128:	orr	x0, x19, x27
   1f12c:	mov	w3, #0x0                   	// #0
   1f130:	cmp	x0, #0x0
   1f134:	csel	w0, w5, wzr, ne	// ne = any
   1f138:	b	1f0f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13dc>
   1f13c:	nop
   1f140:	mov	w4, w5
   1f144:	b	1e684 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x96c>
   1f148:	bic	x2, x2, x4
   1f14c:	bic	x3, x3, x5
   1f150:	and	x19, x3, x1
   1f154:	and	x27, x2, x0
   1f158:	mov	w4, #0x0                   	// #0
   1f15c:	mov	w0, #0x1                   	// #1
   1f160:	mov	w1, w0
   1f164:	b	1e6a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x988>
   1f168:	cbz	w4, 1f768 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a50>
   1f16c:	cbnz	w5, 1f9b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c9c>
   1f170:	mov	x27, #0x0                   	// #0
   1f174:	mov	x28, #0x0                   	// #0
   1f178:	mov	x12, #0x1                   	// #1
   1f17c:	rbit	x2, x3
   1f180:	rbit	x4, x0
   1f184:	clz	x2, x2
   1f188:	cmp	x0, #0x0
   1f18c:	clz	x4, x4
   1f190:	add	w2, w2, #0x40
   1f194:	csel	w2, w2, w4, eq	// eq = none
   1f198:	subs	x5, x0, #0x1
   1f19c:	sub	w8, w2, #0x3f
   1f1a0:	sbc	x7, x3, xzr
   1f1a4:	add	w4, w2, #0x1
   1f1a8:	cmp	w8, #0x0
   1f1ac:	lsl	x6, x12, x8
   1f1b0:	csel	x6, x6, xzr, ge	// ge = tcont
   1f1b4:	fmov	d0, x6
   1f1b8:	and	x5, x0, x5
   1f1bc:	and	x7, x3, x7
   1f1c0:	lsl	x4, x12, x4
   1f1c4:	csel	x4, xzr, x4, ge	// ge = tcont
   1f1c8:	cnt	v0.8b, v0.8b
   1f1cc:	mov	x0, x5
   1f1d0:	mov	x3, x7
   1f1d4:	orr	x8, x4, x6
   1f1d8:	cbz	x8, 1f26c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1554>
   1f1dc:	ldp	x8, x9, [x25, #64]
   1f1e0:	fmov	d1, x4
   1f1e4:	addv	b0, v0.8b
   1f1e8:	and	x8, x8, x4
   1f1ec:	and	x9, x9, x6
   1f1f0:	cnt	v1.8b, v1.8b
   1f1f4:	orr	x8, x8, x9
   1f1f8:	cbnz	x8, 1f26c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1554>
   1f1fc:	ldp	x8, x9, [x25, #48]
   1f200:	addv	b2, v1.8b
   1f204:	and	x9, x9, x6
   1f208:	and	x6, x8, x4
   1f20c:	umov	w4, v0.b[0]
   1f210:	fmov	d0, x9
   1f214:	cnt	v1.8b, v0.8b
   1f218:	fmov	d0, x6
   1f21c:	umov	w6, v2.b[0]
   1f220:	cnt	v0.8b, v0.8b
   1f224:	and	x4, x4, #0xff
   1f228:	addv	b1, v1.8b
   1f22c:	add	w6, w4, w6, uxtb
   1f230:	addv	b0, v0.8b
   1f234:	umov	w8, v1.b[0]
   1f238:	umov	w4, v0.b[0]
   1f23c:	and	x8, x8, #0xff
   1f240:	add	w4, w8, w4, uxtb
   1f244:	cmp	w6, w4
   1f248:	b.ne	1f26c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1554>  // b.any
   1f24c:	sub	w6, w2, #0x40
   1f250:	lsl	x2, x12, x2
   1f254:	cmp	w6, #0x0
   1f258:	lsl	x4, x12, x6
   1f25c:	csel	x2, xzr, x2, ge	// ge = tcont
   1f260:	csel	x4, x4, xzr, ge	// ge = tcont
   1f264:	orr	x27, x27, x2
   1f268:	orr	x28, x28, x4
   1f26c:	orr	x5, x5, x7
   1f270:	cbnz	x5, 1f17c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1464>
   1f274:	b	1e4f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7d8>
   1f278:	ldr	x3, [x1, #168]
   1f27c:	cbz	x3, 1dd64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4c>
   1f280:	b	1dd6c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x54>
   1f284:	ldr	x0, [x1, #168]
   1f288:	cbnz	x0, 1dd64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4c>
   1f28c:	bl	c020 <platform_aicpu_affinity_thread_idx()>
   1f290:	add	x8, x29, #0x110
   1f294:	bl	16430 <get_platform_entry_args(int)>
   1f298:	ldr	x3, [x29, #272]
   1f29c:	cbz	x3, 1dd64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4c>
   1f2a0:	ldr	w0, [x29, #304]
   1f2a4:	cmp	w0, #0x1
   1f2a8:	b.ne	1dd64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4c>  // b.any
   1f2ac:	ldr	w0, [x29, #296]
   1f2b0:	cmp	w0, #0xc0
   1f2b4:	b.ne	1dd64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4c>  // b.any
   1f2b8:	ldr	w0, [x29, #300]
   1f2bc:	cmp	w20, w0
   1f2c0:	b.ne	1dd64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4c>  // b.any
   1f2c4:	add	x3, x3, #0xc0
   1f2c8:	b	1dd6c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x54>
   1f2cc:	nop
   1f2d0:	ldp	x5, x4, [x25, #64]
   1f2d4:	mov	x19, #0x0                   	// #0
   1f2d8:	mov	x27, #0x0                   	// #0
   1f2dc:	mov	x7, #0x1                   	// #1
   1f2e0:	rbit	x2, x1
   1f2e4:	rbit	x3, x0
   1f2e8:	clz	x2, x2
   1f2ec:	cmp	x0, #0x0
   1f2f0:	clz	x3, x3
   1f2f4:	add	w2, w2, #0x40
   1f2f8:	csel	w2, w2, w3, eq	// eq = none
   1f2fc:	subs	x3, x0, #0x1
   1f300:	sub	w6, w2, #0x40
   1f304:	sub	w11, w2, #0x3f
   1f308:	sbc	x8, x1, xzr
   1f30c:	cmp	w6, #0x0
   1f310:	lsl	x9, x7, x6
   1f314:	csel	x9, x9, xzr, ge	// ge = tcont
   1f318:	lsl	x10, x7, x2
   1f31c:	csel	x10, xzr, x10, ge	// ge = tcont
   1f320:	cmp	w11, #0x0
   1f324:	lsl	x6, x7, x11
   1f328:	add	w2, w2, #0x1
   1f32c:	csel	x6, x6, xzr, ge	// ge = tcont
   1f330:	orr	x6, x6, x9
   1f334:	fmov	d0, x6
   1f338:	lsl	x2, x7, x2
   1f33c:	csel	x2, xzr, x2, ge	// ge = tcont
   1f340:	orr	x2, x2, x10
   1f344:	cnt	v1.8b, v0.8b
   1f348:	fmov	d0, x2
   1f34c:	and	x3, x0, x3
   1f350:	and	x8, x1, x8
   1f354:	and	x11, x5, x2
   1f358:	and	x12, x4, x6
   1f35c:	cnt	v0.8b, v0.8b
   1f360:	mov	x0, x3
   1f364:	mov	x1, x8
   1f368:	orr	x11, x11, x12
   1f36c:	cbnz	x11, 1f3cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x16b4>
   1f370:	ldp	x11, x12, [x25, #48]
   1f374:	addv	b2, v0.8b
   1f378:	addv	b3, v1.8b
   1f37c:	and	x6, x12, x6
   1f380:	fmov	d0, x6
   1f384:	and	x2, x11, x2
   1f388:	cnt	v1.8b, v0.8b
   1f38c:	fmov	d0, x2
   1f390:	umov	w6, v2.b[0]
   1f394:	cnt	v0.8b, v0.8b
   1f398:	umov	w2, v3.b[0]
   1f39c:	addv	b1, v1.8b
   1f3a0:	addv	b0, v0.8b
   1f3a4:	and	x2, x2, #0xff
   1f3a8:	add	w6, w2, w6, uxtb
   1f3ac:	umov	w11, v1.b[0]
   1f3b0:	umov	w2, v0.b[0]
   1f3b4:	and	x11, x11, #0xff
   1f3b8:	add	w2, w11, w2, uxtb
   1f3bc:	cmp	w6, w2
   1f3c0:	b.ne	1f3cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x16b4>  // b.any
   1f3c4:	orr	x19, x19, x10
   1f3c8:	orr	x27, x27, x9
   1f3cc:	orr	x3, x3, x8
   1f3d0:	cbnz	x3, 1f2e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x15c8>
   1f3d4:	mov	w0, #0x2                   	// #2
   1f3d8:	mov	w1, #0x0                   	// #0
   1f3dc:	mov	w4, w0
   1f3e0:	b	1e6a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x988>
   1f3e4:	ldp	x5, x4, [x25, #64]
   1f3e8:	mov	x19, #0x0                   	// #0
   1f3ec:	mov	x27, #0x0                   	// #0
   1f3f0:	mov	x7, #0x1                   	// #1
   1f3f4:	rbit	x2, x1
   1f3f8:	rbit	x3, x0
   1f3fc:	clz	x2, x2
   1f400:	cmp	x0, #0x0
   1f404:	clz	x3, x3
   1f408:	add	w2, w2, #0x40
   1f40c:	csel	w2, w2, w3, eq	// eq = none
   1f410:	subs	x3, x0, #0x1
   1f414:	sub	w6, w2, #0x40
   1f418:	sub	w11, w2, #0x3e
   1f41c:	sbc	x8, x1, xzr
   1f420:	cmp	w6, #0x0
   1f424:	lsl	x9, x7, x6
   1f428:	csel	x9, x9, xzr, ge	// ge = tcont
   1f42c:	lsl	x10, x7, x2
   1f430:	csel	x10, xzr, x10, ge	// ge = tcont
   1f434:	cmp	w11, #0x0
   1f438:	lsl	x6, x7, x11
   1f43c:	add	w2, w2, #0x2
   1f440:	csel	x6, x6, xzr, ge	// ge = tcont
   1f444:	orr	x6, x6, x9
   1f448:	fmov	d0, x6
   1f44c:	lsl	x2, x7, x2
   1f450:	csel	x2, xzr, x2, ge	// ge = tcont
   1f454:	orr	x2, x2, x10
   1f458:	cnt	v1.8b, v0.8b
   1f45c:	fmov	d0, x2
   1f460:	and	x3, x0, x3
   1f464:	and	x8, x1, x8
   1f468:	and	x11, x5, x2
   1f46c:	and	x12, x4, x6
   1f470:	cnt	v0.8b, v0.8b
   1f474:	mov	x0, x3
   1f478:	mov	x1, x8
   1f47c:	orr	x11, x11, x12
   1f480:	cbnz	x11, 1f4e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x17c8>
   1f484:	ldp	x11, x12, [x25, #48]
   1f488:	addv	b2, v0.8b
   1f48c:	addv	b3, v1.8b
   1f490:	and	x6, x12, x6
   1f494:	fmov	d0, x6
   1f498:	and	x2, x11, x2
   1f49c:	cnt	v1.8b, v0.8b
   1f4a0:	fmov	d0, x2
   1f4a4:	umov	w6, v2.b[0]
   1f4a8:	cnt	v0.8b, v0.8b
   1f4ac:	umov	w2, v3.b[0]
   1f4b0:	addv	b1, v1.8b
   1f4b4:	addv	b0, v0.8b
   1f4b8:	and	x2, x2, #0xff
   1f4bc:	add	w6, w2, w6, uxtb
   1f4c0:	umov	w11, v1.b[0]
   1f4c4:	umov	w2, v0.b[0]
   1f4c8:	and	x11, x11, #0xff
   1f4cc:	add	w2, w11, w2, uxtb
   1f4d0:	cmp	w6, w2
   1f4d4:	b.ne	1f4e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x17c8>  // b.any
   1f4d8:	orr	x19, x19, x10
   1f4dc:	orr	x27, x27, x9
   1f4e0:	orr	x3, x3, x8
   1f4e4:	cbnz	x3, 1f3f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x16dc>
   1f4e8:	mov	w0, #0x2                   	// #2
   1f4ec:	mov	w1, #0x0                   	// #0
   1f4f0:	mov	w4, w0
   1f4f4:	b	1e6a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x988>
   1f4f8:	ldp	x5, x4, [x25, #64]
   1f4fc:	mov	x19, #0x0                   	// #0
   1f500:	mov	x27, #0x0                   	// #0
   1f504:	mov	x7, #0x1                   	// #1
   1f508:	rbit	x2, x1
   1f50c:	rbit	x3, x0
   1f510:	clz	x2, x2
   1f514:	cmp	x0, #0x0
   1f518:	clz	x3, x3
   1f51c:	add	w2, w2, #0x40
   1f520:	csel	w2, w2, w3, eq	// eq = none
   1f524:	subs	x9, x0, #0x1
   1f528:	sub	w3, w2, #0x40
   1f52c:	sbc	x8, x1, xzr
   1f530:	sub	w12, w2, #0x3f
   1f534:	cmp	w3, #0x0
   1f538:	lsl	x10, x7, x3
   1f53c:	add	w3, w2, #0x1
   1f540:	sub	w13, w2, #0x3e
   1f544:	csel	x10, x10, xzr, ge	// ge = tcont
   1f548:	lsl	x11, x7, x2
   1f54c:	add	w2, w2, #0x2
   1f550:	csel	x11, xzr, x11, ge	// ge = tcont
   1f554:	cmp	w12, #0x0
   1f558:	lsl	x6, x7, x12
   1f55c:	csel	x6, x6, xzr, ge	// ge = tcont
   1f560:	lsl	x3, x7, x3
   1f564:	csel	x3, xzr, x3, ge	// ge = tcont
   1f568:	cmp	w13, #0x0
   1f56c:	lsl	x12, x7, x13
   1f570:	lsl	x2, x7, x2
   1f574:	csel	x12, x12, xzr, ge	// ge = tcont
   1f578:	csel	x2, xzr, x2, ge	// ge = tcont
   1f57c:	and	x9, x0, x9
   1f580:	orr	x2, x3, x2
   1f584:	orr	x3, x6, x12
   1f588:	orr	x3, x3, x10
   1f58c:	fmov	d0, x3
   1f590:	orr	x2, x2, x11
   1f594:	and	x6, x1, x8
   1f598:	cnt	v1.8b, v0.8b
   1f59c:	fmov	d0, x2
   1f5a0:	and	x8, x5, x2
   1f5a4:	and	x12, x4, x3
   1f5a8:	cnt	v0.8b, v0.8b
   1f5ac:	mov	x0, x9
   1f5b0:	mov	x1, x6
   1f5b4:	orr	x8, x8, x12
   1f5b8:	cbnz	x8, 1f618 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1900>
   1f5bc:	ldp	x8, x12, [x25, #48]
   1f5c0:	addv	b2, v0.8b
   1f5c4:	addv	b3, v1.8b
   1f5c8:	and	x3, x12, x3
   1f5cc:	fmov	d0, x3
   1f5d0:	and	x2, x8, x2
   1f5d4:	cnt	v1.8b, v0.8b
   1f5d8:	fmov	d0, x2
   1f5dc:	umov	w2, v2.b[0]
   1f5e0:	cnt	v0.8b, v0.8b
   1f5e4:	umov	w3, v3.b[0]
   1f5e8:	addv	b1, v1.8b
   1f5ec:	addv	b0, v0.8b
   1f5f0:	and	x3, x3, #0xff
   1f5f4:	add	w2, w3, w2, uxtb
   1f5f8:	umov	w8, v1.b[0]
   1f5fc:	umov	w3, v0.b[0]
   1f600:	and	x8, x8, #0xff
   1f604:	add	w3, w8, w3, uxtb
   1f608:	cmp	w3, w2
   1f60c:	b.ne	1f618 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1900>  // b.any
   1f610:	orr	x19, x19, x11
   1f614:	orr	x27, x27, x10
   1f618:	orr	x9, x9, x6
   1f61c:	cbnz	x9, 1f508 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x17f0>
   1f620:	mov	w0, #0x2                   	// #2
   1f624:	mov	w1, #0x0                   	// #0
   1f628:	mov	w4, w0
   1f62c:	b	1e6a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x988>
   1f630:	cbnz	w5, 1fbc4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1eac>
   1f634:	mov	x27, #0x0                   	// #0
   1f638:	mov	x28, #0x0                   	// #0
   1f63c:	mov	x11, #0x1                   	// #1
   1f640:	rbit	x2, x3
   1f644:	rbit	x4, x0
   1f648:	clz	x2, x2
   1f64c:	cmp	x0, #0x0
   1f650:	clz	x4, x4
   1f654:	add	w2, w2, #0x40
   1f658:	csel	w2, w2, w4, eq	// eq = none
   1f65c:	subs	x4, x0, #0x1
   1f660:	sub	w7, w2, #0x3e
   1f664:	add	w6, w2, #0x2
   1f668:	sbc	x10, x3, xzr
   1f66c:	sub	w9, w2, #0x3f
   1f670:	cmp	w7, #0x0
   1f674:	add	w5, w2, #0x1
   1f678:	lsl	x8, x11, x7
   1f67c:	csel	x8, x8, xzr, ge	// ge = tcont
   1f680:	lsl	x6, x11, x6
   1f684:	csel	x6, xzr, x6, ge	// ge = tcont
   1f688:	cmp	w9, #0x0
   1f68c:	lsl	x7, x11, x9
   1f690:	lsl	x5, x11, x5
   1f694:	csel	x7, x7, xzr, ge	// ge = tcont
   1f698:	csel	x5, xzr, x5, ge	// ge = tcont
   1f69c:	orr	x7, x8, x7
   1f6a0:	orr	x5, x6, x5
   1f6a4:	fmov	d1, x7
   1f6a8:	fmov	d0, x5
   1f6ac:	and	x4, x0, x4
   1f6b0:	and	x5, x3, x10
   1f6b4:	mov	x0, x4
   1f6b8:	orr	v4.8b, v0.8b, v1.8b
   1f6bc:	cnt	v3.8b, v1.8b
   1f6c0:	mov	x3, x5
   1f6c4:	cnt	v2.8b, v0.8b
   1f6c8:	fmov	x6, d4
   1f6cc:	cbz	x6, 1f75c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a44>
   1f6d0:	fmov	x8, d0
   1f6d4:	addv	b3, v3.8b
   1f6d8:	ldp	x6, x7, [x25, #64]
   1f6dc:	addv	b2, v2.8b
   1f6e0:	and	x6, x6, x8
   1f6e4:	fmov	x8, d1
   1f6e8:	and	x7, x7, x8
   1f6ec:	orr	x6, x6, x7
   1f6f0:	cbnz	x6, 1f75c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a44>
   1f6f4:	ldr	d4, [x25, #56]
   1f6f8:	umov	w7, v3.b[0]
   1f6fc:	umov	w6, v2.b[0]
   1f700:	and	v1.8b, v4.8b, v1.8b
   1f704:	ldr	d4, [x25, #48]
   1f708:	and	x7, x7, #0xff
   1f70c:	add	w6, w7, w6, uxtb
   1f710:	and	v0.8b, v4.8b, v0.8b
   1f714:	cnt	v1.8b, v1.8b
   1f718:	cnt	v0.8b, v0.8b
   1f71c:	addv	b1, v1.8b
   1f720:	addv	b0, v0.8b
   1f724:	umov	w8, v1.b[0]
   1f728:	umov	w7, v0.b[0]
   1f72c:	and	x8, x8, #0xff
   1f730:	add	w7, w8, w7, uxtb
   1f734:	cmp	w7, w6
   1f738:	b.ne	1f75c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a44>  // b.any
   1f73c:	sub	w7, w2, #0x40
   1f740:	lsl	x2, x11, x2
   1f744:	cmp	w7, #0x0
   1f748:	lsl	x6, x11, x7
   1f74c:	csel	x2, xzr, x2, ge	// ge = tcont
   1f750:	csel	x6, x6, xzr, ge	// ge = tcont
   1f754:	orr	x27, x27, x2
   1f758:	orr	x28, x28, x6
   1f75c:	orr	x4, x4, x5
   1f760:	cbnz	x4, 1f640 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1928>
   1f764:	b	1e4f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7d8>
   1f768:	cbz	w5, 1f858 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b40>
   1f76c:	ldr	x2, [x29, #104]
   1f770:	mov	x27, #0x0                   	// #0
   1f774:	mov	x28, #0x0                   	// #0
   1f778:	mov	x7, #0x1                   	// #1
   1f77c:	ldr	x12, [x2, #4736]
   1f780:	ldr	x11, [x2, #4744]
   1f784:	rbit	x2, x3
   1f788:	rbit	x4, x0
   1f78c:	clz	x2, x2
   1f790:	cmp	x0, #0x0
   1f794:	clz	x4, x4
   1f798:	add	w2, w2, #0x40
   1f79c:	csel	w2, w2, w4, eq	// eq = none
   1f7a0:	subs	x4, x0, #0x1
   1f7a4:	sub	w8, w2, #0x40
   1f7a8:	sbc	x6, x3, xzr
   1f7ac:	cmp	w8, #0x0
   1f7b0:	lsl	x2, x7, x2
   1f7b4:	lsl	x5, x7, x8
   1f7b8:	csel	x5, x5, xzr, ge	// ge = tcont
   1f7bc:	fmov	d0, x5
   1f7c0:	csel	x2, xzr, x2, ge	// ge = tcont
   1f7c4:	and	x4, x0, x4
   1f7c8:	and	x6, x3, x6
   1f7cc:	cnt	v1.8b, v0.8b
   1f7d0:	fmov	d0, x2
   1f7d4:	and	x8, x2, x12
   1f7d8:	and	x9, x5, x11
   1f7dc:	mov	x0, x4
   1f7e0:	cnt	v0.8b, v0.8b
   1f7e4:	mov	x3, x6
   1f7e8:	orr	x8, x8, x9
   1f7ec:	cbnz	x8, 1f84c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b34>
   1f7f0:	ldp	x8, x9, [x25, #48]
   1f7f4:	addv	b2, v0.8b
   1f7f8:	addv	b3, v1.8b
   1f7fc:	and	x9, x9, x5
   1f800:	fmov	d0, x9
   1f804:	and	x8, x8, x2
   1f808:	cnt	v1.8b, v0.8b
   1f80c:	fmov	d0, x8
   1f810:	umov	w9, v2.b[0]
   1f814:	cnt	v0.8b, v0.8b
   1f818:	umov	w8, v3.b[0]
   1f81c:	addv	b1, v1.8b
   1f820:	addv	b0, v0.8b
   1f824:	and	x8, x8, #0xff
   1f828:	add	w9, w8, w9, uxtb
   1f82c:	umov	w10, v1.b[0]
   1f830:	umov	w8, v0.b[0]
   1f834:	and	x10, x10, #0xff
   1f838:	add	w8, w10, w8, uxtb
   1f83c:	cmp	w9, w8
   1f840:	b.ne	1f84c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b34>  // b.any
   1f844:	orr	x27, x27, x2
   1f848:	orr	x28, x28, x5
   1f84c:	orr	x4, x4, x6
   1f850:	cbnz	x4, 1f784 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a6c>
   1f854:	b	1e4f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7d8>
   1f858:	subs	x2, x0, #0x1
   1f85c:	and	x0, x0, x2
   1f860:	sbc	x2, x3, xzr
   1f864:	and	x3, x3, x2
   1f868:	orr	x2, x0, x3
   1f86c:	cbnz	x2, 1f858 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b40>
   1f870:	mov	x27, #0x0                   	// #0
   1f874:	mov	x28, #0x0                   	// #0
   1f878:	b	1e4f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7d8>
   1f87c:	ldr	x0, [x25, #16]
   1f880:	and	x3, x0, x19
   1f884:	and	x0, x0, x5
   1f888:	bic	x19, x0, x3
   1f88c:	ldr	x0, [x25, #24]
   1f890:	and	x2, x0, x9
   1f894:	and	x0, x0, x4
   1f898:	bic	x28, x0, x2
   1f89c:	mov	w4, #0x0                   	// #0
   1f8a0:	b	1eb5c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe44>
   1f8a4:	cbz	w3, 1fcf0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fd8>
   1f8a8:	cbnz	w4, 1ff34 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x221c>
   1f8ac:	mov	x19, #0x0                   	// #0
   1f8b0:	mov	x27, #0x0                   	// #0
   1f8b4:	mov	x12, #0x1                   	// #1
   1f8b8:	rbit	x0, x2
   1f8bc:	rbit	x3, x1
   1f8c0:	clz	x0, x0
   1f8c4:	cmp	x1, #0x0
   1f8c8:	clz	x3, x3
   1f8cc:	add	w0, w0, #0x40
   1f8d0:	csel	w0, w0, w3, eq	// eq = none
   1f8d4:	subs	x4, x1, #0x1
   1f8d8:	sub	w7, w0, #0x3f
   1f8dc:	sbc	x6, x2, xzr
   1f8e0:	add	w3, w0, #0x1
   1f8e4:	cmp	w7, #0x0
   1f8e8:	lsl	x5, x12, x7
   1f8ec:	csel	x5, x5, xzr, ge	// ge = tcont
   1f8f0:	fmov	d0, x5
   1f8f4:	and	x4, x1, x4
   1f8f8:	and	x6, x2, x6
   1f8fc:	lsl	x3, x12, x3
   1f900:	csel	x3, xzr, x3, ge	// ge = tcont
   1f904:	cnt	v0.8b, v0.8b
   1f908:	mov	x1, x4
   1f90c:	mov	x2, x6
   1f910:	orr	x7, x3, x5
   1f914:	cbz	x7, 1f9a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c90>
   1f918:	ldp	x7, x8, [x25, #64]
   1f91c:	fmov	d1, x3
   1f920:	addv	b0, v0.8b
   1f924:	and	x7, x7, x3
   1f928:	and	x8, x8, x5
   1f92c:	cnt	v1.8b, v1.8b
   1f930:	orr	x7, x7, x8
   1f934:	cbnz	x7, 1f9a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c90>
   1f938:	ldp	x7, x8, [x25, #48]
   1f93c:	addv	b2, v1.8b
   1f940:	and	x8, x8, x5
   1f944:	and	x5, x7, x3
   1f948:	umov	w3, v0.b[0]
   1f94c:	fmov	d0, x8
   1f950:	cnt	v1.8b, v0.8b
   1f954:	fmov	d0, x5
   1f958:	umov	w5, v2.b[0]
   1f95c:	cnt	v0.8b, v0.8b
   1f960:	and	x3, x3, #0xff
   1f964:	addv	b1, v1.8b
   1f968:	add	w3, w3, w5, uxtb
   1f96c:	addv	b0, v0.8b
   1f970:	umov	w7, v1.b[0]
   1f974:	umov	w5, v0.b[0]
   1f978:	and	x7, x7, #0xff
   1f97c:	add	w5, w7, w5, uxtb
   1f980:	cmp	w5, w3
   1f984:	b.ne	1f9a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c90>  // b.any
   1f988:	sub	w5, w0, #0x40
   1f98c:	lsl	x0, x12, x0
   1f990:	cmp	w5, #0x0
   1f994:	lsl	x3, x12, x5
   1f998:	csel	x0, xzr, x0, ge	// ge = tcont
   1f99c:	csel	x3, x3, xzr, ge	// ge = tcont
   1f9a0:	orr	x19, x19, x0
   1f9a4:	orr	x27, x27, x3
   1f9a8:	orr	x4, x4, x6
   1f9ac:	cbnz	x4, 1f8b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ba0>
   1f9b0:	b	1e1f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4dc>
   1f9b4:	ldp	x5, x4, [x25, #64]
   1f9b8:	mov	x27, #0x0                   	// #0
   1f9bc:	mov	x28, #0x0                   	// #0
   1f9c0:	mov	x11, #0x1                   	// #1
   1f9c4:	rbit	x2, x3
   1f9c8:	rbit	x6, x0
   1f9cc:	clz	x2, x2
   1f9d0:	cmp	x0, #0x0
   1f9d4:	clz	x6, x6
   1f9d8:	add	w2, w2, #0x40
   1f9dc:	csel	w2, w2, w6, eq	// eq = none
   1f9e0:	subs	x6, x0, #0x1
   1f9e4:	sub	w7, w2, #0x40
   1f9e8:	sub	w12, w2, #0x3f
   1f9ec:	sbc	x8, x3, xzr
   1f9f0:	cmp	w7, #0x0
   1f9f4:	lsl	x9, x11, x7
   1f9f8:	csel	x9, x9, xzr, ge	// ge = tcont
   1f9fc:	lsl	x10, x11, x2
   1fa00:	csel	x10, xzr, x10, ge	// ge = tcont
   1fa04:	cmp	w12, #0x0
   1fa08:	lsl	x7, x11, x12
   1fa0c:	add	w2, w2, #0x1
   1fa10:	csel	x7, x7, xzr, ge	// ge = tcont
   1fa14:	orr	x7, x7, x9
   1fa18:	fmov	d0, x7
   1fa1c:	lsl	x2, x11, x2
   1fa20:	csel	x2, xzr, x2, ge	// ge = tcont
   1fa24:	orr	x2, x2, x10
   1fa28:	cnt	v1.8b, v0.8b
   1fa2c:	fmov	d0, x2
   1fa30:	and	x6, x0, x6
   1fa34:	and	x8, x3, x8
   1fa38:	and	x12, x5, x2
   1fa3c:	and	x13, x4, x7
   1fa40:	cnt	v0.8b, v0.8b
   1fa44:	mov	x0, x6
   1fa48:	mov	x3, x8
   1fa4c:	orr	x12, x12, x13
   1fa50:	cbnz	x12, 1fab0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d98>
   1fa54:	ldp	x12, x13, [x25, #48]
   1fa58:	addv	b2, v0.8b
   1fa5c:	addv	b3, v1.8b
   1fa60:	and	x7, x13, x7
   1fa64:	fmov	d0, x7
   1fa68:	and	x2, x12, x2
   1fa6c:	cnt	v1.8b, v0.8b
   1fa70:	fmov	d0, x2
   1fa74:	umov	w7, v2.b[0]
   1fa78:	cnt	v0.8b, v0.8b
   1fa7c:	umov	w2, v3.b[0]
   1fa80:	addv	b1, v1.8b
   1fa84:	addv	b0, v0.8b
   1fa88:	and	x2, x2, #0xff
   1fa8c:	add	w7, w2, w7, uxtb
   1fa90:	umov	w12, v1.b[0]
   1fa94:	umov	w2, v0.b[0]
   1fa98:	and	x12, x12, #0xff
   1fa9c:	add	w2, w12, w2, uxtb
   1faa0:	cmp	w7, w2
   1faa4:	b.ne	1fab0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d98>  // b.any
   1faa8:	orr	x27, x27, x10
   1faac:	orr	x28, x28, x9
   1fab0:	orr	x6, x6, x8
   1fab4:	cbnz	x6, 1f9c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cac>
   1fab8:	b	1e4f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7d8>
   1fabc:	ldp	x5, x4, [x25, #64]
   1fac0:	mov	x27, #0x0                   	// #0
   1fac4:	mov	x28, #0x0                   	// #0
   1fac8:	mov	x11, #0x1                   	// #1
   1facc:	rbit	x2, x3
   1fad0:	rbit	x6, x0
   1fad4:	clz	x2, x2
   1fad8:	cmp	x0, #0x0
   1fadc:	clz	x6, x6
   1fae0:	add	w2, w2, #0x40
   1fae4:	csel	w2, w2, w6, eq	// eq = none
   1fae8:	subs	x6, x0, #0x1
   1faec:	sub	w7, w2, #0x40
   1faf0:	sub	w12, w2, #0x3e
   1faf4:	sbc	x8, x3, xzr
   1faf8:	cmp	w7, #0x0
   1fafc:	lsl	x9, x11, x7
   1fb00:	csel	x9, x9, xzr, ge	// ge = tcont
   1fb04:	lsl	x10, x11, x2
   1fb08:	csel	x10, xzr, x10, ge	// ge = tcont
   1fb0c:	cmp	w12, #0x0
   1fb10:	lsl	x7, x11, x12
   1fb14:	add	w2, w2, #0x2
   1fb18:	csel	x7, x7, xzr, ge	// ge = tcont
   1fb1c:	orr	x7, x7, x9
   1fb20:	fmov	d0, x7
   1fb24:	lsl	x2, x11, x2
   1fb28:	csel	x2, xzr, x2, ge	// ge = tcont
   1fb2c:	orr	x2, x2, x10
   1fb30:	cnt	v1.8b, v0.8b
   1fb34:	fmov	d0, x2
   1fb38:	and	x6, x0, x6
   1fb3c:	and	x8, x3, x8
   1fb40:	and	x12, x5, x2
   1fb44:	and	x13, x4, x7
   1fb48:	cnt	v0.8b, v0.8b
   1fb4c:	mov	x0, x6
   1fb50:	mov	x3, x8
   1fb54:	orr	x12, x12, x13
   1fb58:	cbnz	x12, 1fbb8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ea0>
   1fb5c:	ldp	x12, x13, [x25, #48]
   1fb60:	addv	b2, v0.8b
   1fb64:	addv	b3, v1.8b
   1fb68:	and	x7, x13, x7
   1fb6c:	fmov	d0, x7
   1fb70:	and	x2, x12, x2
   1fb74:	cnt	v1.8b, v0.8b
   1fb78:	fmov	d0, x2
   1fb7c:	umov	w7, v2.b[0]
   1fb80:	cnt	v0.8b, v0.8b
   1fb84:	umov	w2, v3.b[0]
   1fb88:	addv	b1, v1.8b
   1fb8c:	addv	b0, v0.8b
   1fb90:	and	x2, x2, #0xff
   1fb94:	add	w7, w2, w7, uxtb
   1fb98:	umov	w12, v1.b[0]
   1fb9c:	umov	w2, v0.b[0]
   1fba0:	and	x12, x12, #0xff
   1fba4:	add	w2, w12, w2, uxtb
   1fba8:	cmp	w7, w2
   1fbac:	b.ne	1fbb8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ea0>  // b.any
   1fbb0:	orr	x27, x27, x10
   1fbb4:	orr	x28, x28, x9
   1fbb8:	orr	x6, x6, x8
   1fbbc:	cbnz	x6, 1facc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1db4>
   1fbc0:	b	1e4f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7d8>
   1fbc4:	ldp	x5, x4, [x25, #64]
   1fbc8:	mov	x27, #0x0                   	// #0
   1fbcc:	mov	x28, #0x0                   	// #0
   1fbd0:	mov	x12, #0x1                   	// #1
   1fbd4:	rbit	x2, x3
   1fbd8:	rbit	x6, x0
   1fbdc:	clz	x2, x2
   1fbe0:	cmp	x0, #0x0
   1fbe4:	clz	x6, x6
   1fbe8:	add	w2, w2, #0x40
   1fbec:	csel	w2, w2, w6, eq	// eq = none
   1fbf0:	subs	x11, x0, #0x1
   1fbf4:	sub	w6, w2, #0x40
   1fbf8:	sbc	x8, x3, xzr
   1fbfc:	sub	w13, w2, #0x3f
   1fc00:	cmp	w6, #0x0
   1fc04:	lsl	x9, x12, x6
   1fc08:	add	w6, w2, #0x1
   1fc0c:	sub	w14, w2, #0x3e
   1fc10:	csel	x9, x9, xzr, ge	// ge = tcont
   1fc14:	lsl	x10, x12, x2
   1fc18:	add	w2, w2, #0x2
   1fc1c:	csel	x10, xzr, x10, ge	// ge = tcont
   1fc20:	cmp	w13, #0x0
   1fc24:	lsl	x7, x12, x13
   1fc28:	csel	x7, x7, xzr, ge	// ge = tcont
   1fc2c:	lsl	x6, x12, x6
   1fc30:	csel	x6, xzr, x6, ge	// ge = tcont
   1fc34:	cmp	w14, #0x0
   1fc38:	lsl	x13, x12, x14
   1fc3c:	lsl	x2, x12, x2
   1fc40:	csel	x13, x13, xzr, ge	// ge = tcont
   1fc44:	csel	x2, xzr, x2, ge	// ge = tcont
   1fc48:	and	x11, x0, x11
   1fc4c:	orr	x2, x6, x2
   1fc50:	orr	x6, x7, x13
   1fc54:	orr	x6, x6, x9
   1fc58:	fmov	d0, x6
   1fc5c:	orr	x2, x2, x10
   1fc60:	and	x7, x3, x8
   1fc64:	cnt	v1.8b, v0.8b
   1fc68:	fmov	d0, x2
   1fc6c:	and	x8, x5, x2
   1fc70:	and	x13, x4, x6
   1fc74:	cnt	v0.8b, v0.8b
   1fc78:	mov	x0, x11
   1fc7c:	mov	x3, x7
   1fc80:	orr	x8, x8, x13
   1fc84:	cbnz	x8, 1fce4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fcc>
   1fc88:	ldp	x8, x13, [x25, #48]
   1fc8c:	addv	b2, v0.8b
   1fc90:	addv	b3, v1.8b
   1fc94:	and	x6, x13, x6
   1fc98:	fmov	d0, x6
   1fc9c:	and	x2, x8, x2
   1fca0:	cnt	v1.8b, v0.8b
   1fca4:	fmov	d0, x2
   1fca8:	umov	w2, v2.b[0]
   1fcac:	cnt	v0.8b, v0.8b
   1fcb0:	umov	w6, v3.b[0]
   1fcb4:	addv	b1, v1.8b
   1fcb8:	addv	b0, v0.8b
   1fcbc:	and	x6, x6, #0xff
   1fcc0:	add	w2, w6, w2, uxtb
   1fcc4:	umov	w8, v1.b[0]
   1fcc8:	umov	w6, v0.b[0]
   1fccc:	and	x8, x8, #0xff
   1fcd0:	add	w6, w8, w6, uxtb
   1fcd4:	cmp	w6, w2
   1fcd8:	b.ne	1fce4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fcc>  // b.any
   1fcdc:	orr	x27, x27, x10
   1fce0:	orr	x28, x28, x9
   1fce4:	orr	x11, x11, x7
   1fce8:	cbnz	x11, 1fbd4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ebc>
   1fcec:	b	1e4f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7d8>
   1fcf0:	cbz	w4, 1fde0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x20c8>
   1fcf4:	ldr	x0, [x29, #104]
   1fcf8:	mov	x19, #0x0                   	// #0
   1fcfc:	mov	x27, #0x0                   	// #0
   1fd00:	mov	x11, #0x1                   	// #1
   1fd04:	ldr	x13, [x0, #4736]
   1fd08:	ldr	x12, [x0, #4744]
   1fd0c:	rbit	x0, x2
   1fd10:	rbit	x3, x1
   1fd14:	clz	x0, x0
   1fd18:	cmp	x1, #0x0
   1fd1c:	clz	x3, x3
   1fd20:	add	w0, w0, #0x40
   1fd24:	csel	w0, w0, w3, eq	// eq = none
   1fd28:	subs	x3, x1, #0x1
   1fd2c:	sub	w6, w0, #0x40
   1fd30:	sbc	x5, x2, xzr
   1fd34:	cmp	w6, #0x0
   1fd38:	lsl	x0, x11, x0
   1fd3c:	lsl	x4, x11, x6
   1fd40:	csel	x4, x4, xzr, ge	// ge = tcont
   1fd44:	fmov	d0, x4
   1fd48:	csel	x0, xzr, x0, ge	// ge = tcont
   1fd4c:	and	x3, x1, x3
   1fd50:	and	x5, x2, x5
   1fd54:	cnt	v1.8b, v0.8b
   1fd58:	fmov	d0, x0
   1fd5c:	and	x6, x0, x13
   1fd60:	and	x7, x4, x12
   1fd64:	mov	x1, x3
   1fd68:	cnt	v0.8b, v0.8b
   1fd6c:	mov	x2, x5
   1fd70:	orr	x6, x6, x7
   1fd74:	cbnz	x6, 1fdd4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x20bc>
   1fd78:	ldp	x6, x7, [x25, #48]
   1fd7c:	addv	b2, v0.8b
   1fd80:	addv	b3, v1.8b
   1fd84:	and	x7, x7, x4
   1fd88:	fmov	d0, x7
   1fd8c:	and	x6, x6, x0
   1fd90:	cnt	v1.8b, v0.8b
   1fd94:	fmov	d0, x6
   1fd98:	umov	w6, v2.b[0]
   1fd9c:	cnt	v0.8b, v0.8b
   1fda0:	umov	w7, v3.b[0]
   1fda4:	addv	b1, v1.8b
   1fda8:	addv	b0, v0.8b
   1fdac:	and	x7, x7, #0xff
   1fdb0:	add	w6, w7, w6, uxtb
   1fdb4:	umov	w8, v1.b[0]
   1fdb8:	umov	w7, v0.b[0]
   1fdbc:	and	x8, x8, #0xff
   1fdc0:	add	w7, w8, w7, uxtb
   1fdc4:	cmp	w7, w6
   1fdc8:	b.ne	1fdd4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x20bc>  // b.any
   1fdcc:	orr	x19, x19, x0
   1fdd0:	orr	x27, x27, x4
   1fdd4:	orr	x3, x3, x5
   1fdd8:	cbnz	x3, 1fd0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ff4>
   1fddc:	b	1e1f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4dc>
   1fde0:	subs	x0, x1, #0x1
   1fde4:	and	x1, x1, x0
   1fde8:	sbc	x0, x2, xzr
   1fdec:	and	x2, x2, x0
   1fdf0:	orr	x0, x1, x2
   1fdf4:	cbnz	x0, 1fde0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x20c8>
   1fdf8:	mov	x19, #0x0                   	// #0
   1fdfc:	mov	x27, #0x0                   	// #0
   1fe00:	b	1e1f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4dc>
   1fe04:	cbnz	w4, 20144 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x242c>
   1fe08:	mov	x19, #0x0                   	// #0
   1fe0c:	mov	x27, #0x0                   	// #0
   1fe10:	mov	x7, #0x1                   	// #1
   1fe14:	rbit	x0, x2
   1fe18:	rbit	x3, x1
   1fe1c:	clz	x0, x0
   1fe20:	cmp	x1, #0x0
   1fe24:	clz	x3, x3
   1fe28:	add	w0, w0, #0x40
   1fe2c:	csel	w0, w0, w3, eq	// eq = none
   1fe30:	subs	x5, x1, #0x1
   1fe34:	sub	w8, w0, #0x3e
   1fe38:	add	w3, w0, #0x2
   1fe3c:	sbc	x10, x2, xzr
   1fe40:	sub	w9, w0, #0x3f
   1fe44:	cmp	w8, #0x0
   1fe48:	lsl	x4, x7, x8
   1fe4c:	lsl	x3, x7, x3
   1fe50:	csel	x4, x4, xzr, ge	// ge = tcont
   1fe54:	csel	x3, xzr, x3, ge	// ge = tcont
   1fe58:	cmp	w9, #0x0
   1fe5c:	add	w6, w0, #0x1
   1fe60:	lsl	x8, x7, x9
   1fe64:	csel	x8, x8, xzr, ge	// ge = tcont
   1fe68:	and	x5, x1, x5
   1fe6c:	orr	x4, x4, x8
   1fe70:	fmov	d0, x4
   1fe74:	lsl	x6, x7, x6
   1fe78:	csel	x6, xzr, x6, ge	// ge = tcont
   1fe7c:	orr	x3, x3, x6
   1fe80:	cnt	v1.8b, v0.8b
   1fe84:	fmov	d0, x3
   1fe88:	and	x6, x2, x10
   1fe8c:	mov	x1, x5
   1fe90:	mov	x2, x6
   1fe94:	cnt	v0.8b, v0.8b
   1fe98:	orr	x8, x3, x4
   1fe9c:	cbz	x8, 1ff28 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2210>
   1fea0:	ldp	x8, x9, [x25, #64]
   1fea4:	addv	b1, v1.8b
   1fea8:	addv	b0, v0.8b
   1feac:	and	x8, x8, x3
   1feb0:	and	x9, x9, x4
   1feb4:	orr	x8, x8, x9
   1feb8:	cbnz	x8, 1ff28 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2210>
   1febc:	ldp	x8, x9, [x25, #48]
   1fec0:	and	x8, x8, x3
   1fec4:	and	x9, x9, x4
   1fec8:	umov	w3, v0.b[0]
   1fecc:	fmov	d0, x9
   1fed0:	umov	w4, v1.b[0]
   1fed4:	cnt	v1.8b, v0.8b
   1fed8:	fmov	d0, x8
   1fedc:	cnt	v0.8b, v0.8b
   1fee0:	and	x4, x4, #0xff
   1fee4:	addv	b1, v1.8b
   1fee8:	add	w3, w4, w3, uxtb
   1feec:	addv	b0, v0.8b
   1fef0:	umov	w8, v1.b[0]
   1fef4:	umov	w4, v0.b[0]
   1fef8:	and	x8, x8, #0xff
   1fefc:	add	w4, w8, w4, uxtb
   1ff00:	cmp	w4, w3
   1ff04:	b.ne	1ff28 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2210>  // b.any
   1ff08:	sub	w4, w0, #0x40
   1ff0c:	lsl	x0, x7, x0
   1ff10:	cmp	w4, #0x0
   1ff14:	lsl	x3, x7, x4
   1ff18:	csel	x0, xzr, x0, ge	// ge = tcont
   1ff1c:	csel	x3, x3, xzr, ge	// ge = tcont
   1ff20:	orr	x19, x19, x0
   1ff24:	orr	x27, x27, x3
   1ff28:	orr	x5, x5, x6
   1ff2c:	cbnz	x5, 1fe14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x20fc>
   1ff30:	b	1e1f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4dc>
   1ff34:	ldp	x5, x4, [x25, #64]
   1ff38:	mov	x19, #0x0                   	// #0
   1ff3c:	mov	x27, #0x0                   	// #0
   1ff40:	mov	x7, #0x1                   	// #1
   1ff44:	rbit	x0, x2
   1ff48:	rbit	x3, x1
   1ff4c:	clz	x0, x0
   1ff50:	cmp	x1, #0x0
   1ff54:	clz	x3, x3
   1ff58:	add	w0, w0, #0x40
   1ff5c:	csel	w0, w0, w3, eq	// eq = none
   1ff60:	subs	x3, x1, #0x1
   1ff64:	sub	w6, w0, #0x40
   1ff68:	sub	w11, w0, #0x3f
   1ff6c:	sbc	x8, x2, xzr
   1ff70:	cmp	w6, #0x0
   1ff74:	lsl	x9, x7, x6
   1ff78:	csel	x9, x9, xzr, ge	// ge = tcont
   1ff7c:	lsl	x10, x7, x0
   1ff80:	csel	x10, xzr, x10, ge	// ge = tcont
   1ff84:	cmp	w11, #0x0
   1ff88:	lsl	x6, x7, x11
   1ff8c:	add	w0, w0, #0x1
   1ff90:	csel	x6, x6, xzr, ge	// ge = tcont
   1ff94:	orr	x6, x6, x9
   1ff98:	fmov	d0, x6
   1ff9c:	lsl	x0, x7, x0
   1ffa0:	csel	x0, xzr, x0, ge	// ge = tcont
   1ffa4:	orr	x0, x0, x10
   1ffa8:	cnt	v1.8b, v0.8b
   1ffac:	fmov	d0, x0
   1ffb0:	and	x3, x1, x3
   1ffb4:	and	x8, x2, x8
   1ffb8:	and	x11, x5, x0
   1ffbc:	and	x12, x4, x6
   1ffc0:	cnt	v0.8b, v0.8b
   1ffc4:	mov	x1, x3
   1ffc8:	mov	x2, x8
   1ffcc:	orr	x11, x11, x12
   1ffd0:	cbnz	x11, 20030 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2318>
   1ffd4:	ldp	x11, x12, [x25, #48]
   1ffd8:	addv	b2, v0.8b
   1ffdc:	addv	b3, v1.8b
   1ffe0:	and	x6, x12, x6
   1ffe4:	fmov	d0, x6
   1ffe8:	and	x0, x11, x0
   1ffec:	cnt	v1.8b, v0.8b
   1fff0:	fmov	d0, x0
   1fff4:	umov	w0, v2.b[0]
   1fff8:	cnt	v0.8b, v0.8b
   1fffc:	umov	w6, v3.b[0]
   20000:	addv	b1, v1.8b
   20004:	addv	b0, v0.8b
   20008:	and	x6, x6, #0xff
   2000c:	add	w0, w6, w0, uxtb
   20010:	umov	w11, v1.b[0]
   20014:	umov	w6, v0.b[0]
   20018:	and	x11, x11, #0xff
   2001c:	add	w6, w11, w6, uxtb
   20020:	cmp	w6, w0
   20024:	b.ne	20030 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2318>  // b.any
   20028:	orr	x19, x19, x10
   2002c:	orr	x27, x27, x9
   20030:	orr	x3, x3, x8
   20034:	cbnz	x3, 1ff44 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x222c>
   20038:	b	1e1f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4dc>
   2003c:	ldp	x5, x4, [x25, #64]
   20040:	mov	x19, #0x0                   	// #0
   20044:	mov	x27, #0x0                   	// #0
   20048:	mov	x7, #0x1                   	// #1
   2004c:	rbit	x0, x2
   20050:	rbit	x3, x1
   20054:	clz	x0, x0
   20058:	cmp	x1, #0x0
   2005c:	clz	x3, x3
   20060:	add	w0, w0, #0x40
   20064:	csel	w0, w0, w3, eq	// eq = none
   20068:	subs	x3, x1, #0x1
   2006c:	sub	w6, w0, #0x40
   20070:	sub	w11, w0, #0x3e
   20074:	sbc	x8, x2, xzr
   20078:	cmp	w6, #0x0
   2007c:	lsl	x9, x7, x6
   20080:	csel	x9, x9, xzr, ge	// ge = tcont
   20084:	lsl	x10, x7, x0
   20088:	csel	x10, xzr, x10, ge	// ge = tcont
   2008c:	cmp	w11, #0x0
   20090:	lsl	x6, x7, x11
   20094:	add	w0, w0, #0x2
   20098:	csel	x6, x6, xzr, ge	// ge = tcont
   2009c:	orr	x6, x6, x9
   200a0:	fmov	d0, x6
   200a4:	lsl	x0, x7, x0
   200a8:	csel	x0, xzr, x0, ge	// ge = tcont
   200ac:	orr	x0, x0, x10
   200b0:	cnt	v1.8b, v0.8b
   200b4:	fmov	d0, x0
   200b8:	and	x3, x1, x3
   200bc:	and	x8, x2, x8
   200c0:	and	x11, x5, x0
   200c4:	and	x12, x4, x6
   200c8:	cnt	v0.8b, v0.8b
   200cc:	mov	x1, x3
   200d0:	mov	x2, x8
   200d4:	orr	x11, x11, x12
   200d8:	cbnz	x11, 20138 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2420>
   200dc:	ldp	x11, x12, [x25, #48]
   200e0:	addv	b2, v0.8b
   200e4:	addv	b3, v1.8b
   200e8:	and	x6, x12, x6
   200ec:	fmov	d0, x6
   200f0:	and	x0, x11, x0
   200f4:	cnt	v1.8b, v0.8b
   200f8:	fmov	d0, x0
   200fc:	umov	w0, v2.b[0]
   20100:	cnt	v0.8b, v0.8b
   20104:	umov	w6, v3.b[0]
   20108:	addv	b1, v1.8b
   2010c:	addv	b0, v0.8b
   20110:	and	x6, x6, #0xff
   20114:	add	w0, w6, w0, uxtb
   20118:	umov	w11, v1.b[0]
   2011c:	umov	w6, v0.b[0]
   20120:	and	x11, x11, #0xff
   20124:	add	w6, w11, w6, uxtb
   20128:	cmp	w6, w0
   2012c:	b.ne	20138 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2420>  // b.any
   20130:	orr	x19, x19, x10
   20134:	orr	x27, x27, x9
   20138:	orr	x3, x3, x8
   2013c:	cbnz	x3, 2004c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2334>
   20140:	b	1e1f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4dc>
   20144:	ldp	x5, x4, [x25, #64]
   20148:	mov	x19, #0x0                   	// #0
   2014c:	mov	x27, #0x0                   	// #0
   20150:	mov	x11, #0x1                   	// #1
   20154:	rbit	x0, x2
   20158:	rbit	x3, x1
   2015c:	clz	x0, x0
   20160:	cmp	x1, #0x0
   20164:	clz	x3, x3
   20168:	add	w0, w0, #0x40
   2016c:	csel	w0, w0, w3, eq	// eq = none
   20170:	subs	x8, x1, #0x1
   20174:	sub	w3, w0, #0x40
   20178:	sbc	x7, x2, xzr
   2017c:	sub	w12, w0, #0x3f
   20180:	cmp	w3, #0x0
   20184:	lsl	x9, x11, x3
   20188:	add	w3, w0, #0x1
   2018c:	sub	w13, w0, #0x3e
   20190:	csel	x9, x9, xzr, ge	// ge = tcont
   20194:	lsl	x10, x11, x0
   20198:	add	w0, w0, #0x2
   2019c:	csel	x10, xzr, x10, ge	// ge = tcont
   201a0:	cmp	w12, #0x0
   201a4:	lsl	x6, x11, x12
   201a8:	csel	x6, x6, xzr, ge	// ge = tcont
   201ac:	lsl	x3, x11, x3
   201b0:	csel	x3, xzr, x3, ge	// ge = tcont
   201b4:	cmp	w13, #0x0
   201b8:	lsl	x12, x11, x13
   201bc:	lsl	x0, x11, x0
   201c0:	csel	x12, x12, xzr, ge	// ge = tcont
   201c4:	csel	x0, xzr, x0, ge	// ge = tcont
   201c8:	and	x8, x1, x8
   201cc:	orr	x0, x3, x0
   201d0:	orr	x3, x6, x12
   201d4:	orr	x3, x3, x9
   201d8:	fmov	d0, x3
   201dc:	orr	x0, x0, x10
   201e0:	and	x6, x2, x7
   201e4:	cnt	v1.8b, v0.8b
   201e8:	fmov	d0, x0
   201ec:	and	x7, x5, x0
   201f0:	and	x12, x4, x3
   201f4:	cnt	v0.8b, v0.8b
   201f8:	mov	x1, x8
   201fc:	mov	x2, x6
   20200:	orr	x7, x7, x12
   20204:	cbnz	x7, 20264 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x254c>
   20208:	ldp	x7, x12, [x25, #48]
   2020c:	addv	b2, v0.8b
   20210:	addv	b3, v1.8b
   20214:	and	x3, x12, x3
   20218:	fmov	d0, x3
   2021c:	and	x0, x7, x0
   20220:	cnt	v1.8b, v0.8b
   20224:	fmov	d0, x0
   20228:	umov	w0, v2.b[0]
   2022c:	cnt	v0.8b, v0.8b
   20230:	umov	w3, v3.b[0]
   20234:	addv	b1, v1.8b
   20238:	addv	b0, v0.8b
   2023c:	and	x3, x3, #0xff
   20240:	add	w0, w3, w0, uxtb
   20244:	umov	w7, v1.b[0]
   20248:	umov	w3, v0.b[0]
   2024c:	and	x7, x7, #0xff
   20250:	add	w3, w7, w3, uxtb
   20254:	cmp	w3, w0
   20258:	b.ne	20264 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x254c>  // b.any
   2025c:	orr	x19, x19, x10
   20260:	orr	x27, x27, x9
   20264:	orr	x6, x8, x6
   20268:	cbnz	x6, 20154 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x243c>
   2026c:	b	1e1f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4dc>
   20270:	ldr	x0, [x24]
   20274:	mov	w3, #0x7                   	// #7
   20278:	ldr	x1, [x29, #184]
   2027c:	mov	w2, w21
   20280:	bl	a050 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   20284:	mov	w0, #0xffffffff            	// #-1
   20288:	b	1e33c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x624>
   2028c:	nop
