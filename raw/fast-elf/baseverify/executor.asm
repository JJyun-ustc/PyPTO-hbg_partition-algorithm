000000000001a1e8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)>:
   1a1e8:	stp	x29, x30, [sp, #-48]!
   1a1ec:	mov	x3, x0
   1a1f0:	movi	v0.4s, #0x0
   1a1f4:	mov	x29, sp
   1a1f8:	str	x19, [sp, #16]
   1a1fc:	str	x1, [x3], #8
   1a200:	stp	xzr, xzr, [x0, #8]
   1a204:	stp	xzr, xzr, [x3, #16]
   1a208:	stp	xzr, xzr, [x3, #32]
   1a20c:	stp	xzr, xzr, [x3, #48]
   1a210:	stp	xzr, xzr, [x3, #64]
   1a214:	str	xzr, [x3, #80]
   1a218:	str	q0, [x0, #96]
   1a21c:	str	q0, [x0, #112]
   1a220:	str	q0, [x0, #128]
   1a224:	ldr	w6, [x2, #196]
   1a228:	ldr	x19, [x2, #200]
   1a22c:	stp	xzr, xzr, [x0, #144]
   1a230:	cbz	w6, 1a250 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x68>
   1a234:	tst	x19, #0x3f
   1a238:	b.eq	1a268 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x80>  // b.none
   1a23c:	mov	w4, #0x0                   	// #0
   1a240:	mov	w0, w4
   1a244:	ldr	x19, [sp, #16]
   1a248:	ldp	x29, x30, [sp], #48
   1a24c:	ret
   1a250:	cmp	x19, #0x0
   1a254:	ldr	x19, [sp, #16]
   1a258:	cset	w4, eq	// eq = none
   1a25c:	mov	w0, w4
   1a260:	ldp	x29, x30, [sp], #48
   1a264:	ret
   1a268:	cmp	x19, #0x0
   1a26c:	mov	w7, w6
   1a270:	cset	w5, eq	// eq = none
   1a274:	cmp	x7, #0x9f
   1a278:	cset	w4, ls	// ls = plast
   1a27c:	orr	w4, w5, w4
   1a280:	cbnz	w4, 1a23c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>
   1a284:	ldr	w5, [x19]
   1a288:	cmp	w5, #0x2
   1a28c:	b.ne	1a23c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.any
   1a290:	ldr	w5, [x19, #4]
   1a294:	cmp	w5, #0x9f
   1a298:	b.ls	1a23c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.plast
   1a29c:	cmp	x7, w5, uxtw
   1a2a0:	b.cc	1a23c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.lo, b.ul, b.last
   1a2a4:	ldr	w8, [x19, #12]
   1a2a8:	cbz	w8, 1a23c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>
   1a2ac:	ldr	w10, [x19, #136]
   1a2b0:	cbz	w10, 1a23c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>
   1a2b4:	ldr	w9, [x19, #44]
   1a2b8:	cmp	w10, w9
   1a2bc:	b.hi	1a23c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.pmore
   1a2c0:	ldr	w11, [x19, #52]
   1a2c4:	ldr	w10, [x19, #76]
   1a2c8:	mov	w15, w11
   1a2cc:	umull	x18, w8, w11
   1a2d0:	cmp	x18, x10
   1a2d4:	b.ne	1a23c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.any
   1a2d8:	ldr	w10, [x19, #32]
   1a2dc:	str	x20, [x29, #24]
   1a2e0:	ldr	w20, [x19, #36]
   1a2e4:	cmp	w10, #0x9f
   1a2e8:	str	x19, [x0, #8]
   1a2ec:	ccmp	w5, w10, #0x0, hi	// hi = pmore
   1a2f0:	b.cs	1a404 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x21c>  // b.hs, b.nlast
   1a2f4:	mov	x13, #0x0                   	// #0
   1a2f8:	ldr	w10, [x19, #40]
   1a2fc:	str	x13, [x3, #8]
   1a300:	cmp	w10, #0x9f
   1a304:	ccmp	w5, w10, #0x0, hi	// hi = pmore
   1a308:	b.cs	1a428 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x240>  // b.hs, b.nlast
   1a30c:	mov	x14, #0x0                   	// #0
   1a310:	ldr	w10, [x19, #48]
   1a314:	str	x14, [x3, #16]
   1a318:	cmp	w10, #0x9f
   1a31c:	ccmp	w5, w10, #0x0, hi	// hi = pmore
   1a320:	b.cs	1a44c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x264>  // b.hs, b.nlast
   1a324:	mov	x15, #0x0                   	// #0
   1a328:	ldp	w10, w16, [x19, #56]
   1a32c:	str	x15, [x3, #24]
   1a330:	cmp	w10, #0x9f
   1a334:	ccmp	w5, w10, #0x0, hi	// hi = pmore
   1a338:	b.cs	1a470 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x288>  // b.hs, b.nlast
   1a33c:	mov	x16, #0x0                   	// #0
   1a340:	ldp	w10, w17, [x19, #64]
   1a344:	str	x16, [x3, #32]
   1a348:	cmp	w10, #0x9f
   1a34c:	ccmp	w5, w10, #0x0, hi	// hi = pmore
   1a350:	b.cs	1a3e4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1fc>  // b.hs, b.nlast
   1a354:	mov	x17, #0x0                   	// #0
   1a358:	ldr	w10, [x19, #72]
   1a35c:	str	x17, [x3, #40]
   1a360:	cmp	w10, #0x9f
   1a364:	ccmp	w5, w10, #0x0, hi	// hi = pmore
   1a368:	b.cs	1a490 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2a8>  // b.hs, b.nlast
   1a36c:	mov	x18, #0x0                   	// #0
   1a370:	ldr	w30, [x19, #84]
   1a374:	str	x18, [x3, #48]
   1a378:	cbz	w30, 1a510 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x328>
   1a37c:	ldr	w10, [x19, #80]
   1a380:	str	x21, [x29, #32]
   1a384:	cmp	w10, #0x9f
   1a388:	ccmp	w5, w10, #0x0, hi	// hi = pmore
   1a38c:	b.cs	1a4ec <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x304>  // b.hs, b.nlast
   1a390:	mov	x20, #0x0                   	// #0
   1a394:	ldp	w10, w12, [x19, #88]
   1a398:	str	x20, [x3, #56]
   1a39c:	cmp	w10, #0x9f
   1a3a0:	ccmp	w5, w10, #0x0, hi	// hi = pmore
   1a3a4:	b.cs	1a4ac <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2c4>  // b.hs, b.nlast
   1a3a8:	mov	x11, #0x0                   	// #0
   1a3ac:	ldp	w10, w21, [x19, #96]
   1a3b0:	str	x11, [x3, #64]
   1a3b4:	cmp	w10, #0x9f
   1a3b8:	ccmp	w5, w10, #0x0, hi	// hi = pmore
   1a3bc:	b.cs	1a4cc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2e4>  // b.hs, b.nlast
   1a3c0:	mov	x10, #0x0                   	// #0
   1a3c4:	ldr	w12, [x19, #104]
   1a3c8:	str	x10, [x3, #72]
   1a3cc:	cmp	w12, #0x9f
   1a3d0:	ccmp	w5, w12, #0x0, hi	// hi = pmore
   1a3d4:	b.cs	1a6fc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x514>  // b.hs, b.nlast
   1a3d8:	ldp	x20, x21, [x29, #24]
   1a3dc:	str	xzr, [x3, #80]
   1a3e0:	b	1a240 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a3e4:	sub	w12, w5, w10
   1a3e8:	lsr	x12, x12, #2
   1a3ec:	cmp	x12, w17, uxtw
   1a3f0:	b.cc	1a354 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x16c>  // b.lo, b.ul, b.last
   1a3f4:	add	x17, x19, w10, uxtw
   1a3f8:	tst	x10, #0x3
   1a3fc:	csel	x17, x17, xzr, eq	// eq = none
   1a400:	b	1a358 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x170>
   1a404:	sub	w12, w5, w10
   1a408:	mov	x13, #0x14                  	// #20
   1a40c:	udiv	x12, x12, x13
   1a410:	cmp	x12, w20, uxtw
   1a414:	b.cc	1a2f4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x10c>  // b.lo, b.ul, b.last
   1a418:	add	x13, x19, w10, uxtw
   1a41c:	tst	x10, #0x3
   1a420:	csel	x13, x13, xzr, eq	// eq = none
   1a424:	b	1a2f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x110>
   1a428:	sub	w12, w5, w10
   1a42c:	mov	x14, #0x14                  	// #20
   1a430:	udiv	x12, x12, x14
   1a434:	cmp	x12, w9, uxtw
   1a438:	b.cc	1a30c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x124>  // b.lo, b.ul, b.last
   1a43c:	add	x14, x19, w10, uxtw
   1a440:	tst	x10, #0x3
   1a444:	csel	x14, x14, xzr, eq	// eq = none
   1a448:	b	1a310 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x128>
   1a44c:	sub	w12, w5, w10
   1a450:	mov	x16, #0x24                  	// #36
   1a454:	udiv	x12, x12, x16
   1a458:	cmp	x15, x12
   1a45c:	b.hi	1a324 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x13c>  // b.pmore
   1a460:	add	x15, x19, w10, uxtw
   1a464:	tst	x10, #0x3
   1a468:	csel	x15, x15, xzr, eq	// eq = none
   1a46c:	b	1a328 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x140>
   1a470:	sub	w12, w5, w10
   1a474:	lsr	x12, x12, #2
   1a478:	cmp	x12, w16, uxtw
   1a47c:	b.cc	1a33c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x154>  // b.lo, b.ul, b.last
   1a480:	add	x16, x19, w10, uxtw
   1a484:	tst	x10, #0x3
   1a488:	csel	x16, x16, xzr, eq	// eq = none
   1a48c:	b	1a340 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x158>
   1a490:	sub	w12, w5, w10
   1a494:	cmp	x18, x12, lsr #4
   1a498:	b.hi	1a36c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x184>  // b.pmore
   1a49c:	add	x18, x19, w10, uxtw
   1a4a0:	tst	x10, #0x7
   1a4a4:	csel	x18, x18, xzr, eq	// eq = none
   1a4a8:	b	1a370 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x188>
   1a4ac:	sub	w11, w5, w10
   1a4b0:	lsr	x11, x11, #3
   1a4b4:	cmp	x11, w12, uxtw
   1a4b8:	b.cc	1a3a8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1c0>  // b.lo, b.ul, b.last
   1a4bc:	tst	x10, #0x3
   1a4c0:	add	x10, x19, w10, uxtw
   1a4c4:	csel	x11, x10, xzr, eq	// eq = none
   1a4c8:	b	1a3ac <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1c4>
   1a4cc:	sub	w12, w5, w10
   1a4d0:	lsr	x12, x12, #3
   1a4d4:	cmp	x12, w21, uxtw
   1a4d8:	b.cc	1a3c0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1d8>  // b.lo, b.ul, b.last
   1a4dc:	tst	x10, #0x3
   1a4e0:	add	x10, x19, w10, uxtw
   1a4e4:	csel	x10, x10, xzr, eq	// eq = none
   1a4e8:	b	1a3c4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1dc>
   1a4ec:	sub	w11, w5, w10
   1a4f0:	mov	x12, #0x18                  	// #24
   1a4f4:	udiv	x11, x11, x12
   1a4f8:	cmp	x11, w30, uxtw
   1a4fc:	b.cc	1a390 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1a8>  // b.lo, b.ul, b.last
   1a500:	add	x20, x19, w10, uxtw
   1a504:	tst	x10, #0x3
   1a508:	csel	x20, x20, xzr, eq	// eq = none
   1a50c:	b	1a394 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1ac>
   1a510:	ldr	w4, [x19, #112]
   1a514:	str	xzr, [x3, #56]
   1a518:	cmp	w20, w4
   1a51c:	b.eq	1a528 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x340>  // b.none
   1a520:	ldr	x20, [x29, #24]
   1a524:	b	1a23c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>
   1a528:	ldr	w3, [x19, #116]
   1a52c:	cmp	w11, w3
   1a530:	b.ne	1a520 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x338>  // b.any
   1a534:	cmp	x15, #0x0
   1a538:	ccmp	x16, #0x0, #0x4, ne	// ne = any
   1a53c:	cset	w3, ne	// ne = any
   1a540:	cmp	x14, #0x0
   1a544:	ccmp	x13, #0x0, #0x4, ne	// ne = any
   1a548:	csel	w3, w3, wzr, ne	// ne = any
   1a54c:	cmp	x18, #0x0
   1a550:	ccmp	x17, #0x0, #0x4, ne	// ne = any
   1a554:	csel	w3, w3, wzr, ne	// ne = any
   1a558:	cbz	w3, 1a520 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x338>
   1a55c:	cmp	w6, w5
   1a560:	b.ne	1a520 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x338>  // b.any
   1a564:	ldr	w4, [x2, #208]
   1a568:	ldr	w3, [x19, #8]
   1a56c:	cmp	w3, w4
   1a570:	b.ne	1a520 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x338>  // b.any
   1a574:	ands	w6, w6, #0x3f
   1a578:	b.ne	1a520 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x338>  // b.any
   1a57c:	ldr	w2, [x2, #164]
   1a580:	cmp	w9, w2
   1a584:	b.ne	1a520 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x338>  // b.any
   1a588:	add	x10, x1, #0x60, lsl #12
   1a58c:	add	x1, x1, #0x5c, lsl #12
   1a590:	ldr	w2, [x10, #3904]
   1a594:	ldr	w5, [x1, #15912]
   1a598:	cmp	w2, #0x0
   1a59c:	ccmp	w5, #0x1, #0x0, ne	// ne = any
   1a5a0:	b.ls	1a520 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x338>  // b.plast
   1a5a4:	ldr	w11, [x10, #3908]
   1a5a8:	mov	w14, w2
   1a5ac:	ldp	w10, w12, [x19, #16]
   1a5b0:	ldr	w4, [x19, #24]
   1a5b4:	mov	w1, w11
   1a5b8:	cmp	x1, x14, lsl #1
   1a5bc:	ccmp	w4, w5, #0x0, eq	// eq = none
   1a5c0:	cset	w4, ne	// ne = any
   1a5c4:	cmp	w12, w11
   1a5c8:	ccmp	w10, w2, #0x0, eq	// eq = none
   1a5cc:	csinc	w4, w4, wzr, eq	// eq = none
   1a5d0:	cbnz	w4, 1a520 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x338>
   1a5d4:	cbz	w11, 1a760 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x578>
   1a5d8:	udiv	w10, w11, w2
   1a5dc:	mov	w13, #0x0                   	// #0
   1a5e0:	msub	w11, w10, w2, w11
   1a5e4:	cbnz	w11, 1a63c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x454>
   1a5e8:	add	x10, x10, #0x1
   1a5ec:	sub	w17, w2, #0x1
   1a5f0:	mov	x4, x10
   1a5f4:	mov	x15, #0xffffffffffffffff    	// #-1
   1a5f8:	mov	w11, #0x1                   	// #1
   1a5fc:	udiv	w12, w17, w11
   1a600:	add	w12, w12, #0x1
   1a604:	add	x16, x12, x4
   1a608:	add	x4, x4, x10
   1a60c:	mul	x12, x10, x12
   1a610:	cmp	x12, #0x48
   1a614:	b.hi	1a628 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x440>  // b.pmore
   1a618:	cmp	x16, x15
   1a61c:	b.hi	1a628 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x440>  // b.pmore
   1a620:	mov	w13, w11
   1a624:	mov	x15, x16
   1a628:	add	w11, w11, #0x1
   1a62c:	cmp	w5, w11
   1a630:	b.ls	1a63c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x454>  // b.plast
   1a634:	cmp	w2, w11
   1a638:	b.cs	1a5fc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x414>  // b.hs, b.nlast
   1a63c:	cmp	w8, w13
   1a640:	b.ne	1a520 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x338>  // b.any
   1a644:	ldrb	w2, [x19, #28]
   1a648:	str	w5, [x0, #160]
   1a64c:	cmp	w2, #0x3
   1a650:	b.ne	1a664 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x47c>  // b.any
   1a654:	ldr	x2, [x0, #8]
   1a658:	sub	w6, w5, #0x1
   1a65c:	ldr	w2, [x2, #12]
   1a660:	sub	w6, w6, w2
   1a664:	ldp	w2, w4, [x19, #112]
   1a668:	str	w4, [x0, #176]
   1a66c:	str	w6, [x0, #168]
   1a670:	add	x4, x1, x14
   1a674:	subs	w2, w2, w9
   1a678:	b.eq	1a520 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x338>  // b.none
   1a67c:	ldr	w8, [x19, #136]
   1a680:	mov	w6, w2
   1a684:	sub	x1, x6, #0x1
   1a688:	mov	x20, x0
   1a68c:	ldr	x0, [x0, #8]
   1a690:	add	x2, x7, x19
   1a694:	mov	w5, w5
   1a698:	mov	w9, w9
   1a69c:	madd	x4, x8, x4, x1
   1a6a0:	mov	w3, w3
   1a6a4:	mov	x1, x19
   1a6a8:	ldr	w7, [x0, #12]
   1a6ac:	add	x0, x20, #0x60
   1a6b0:	udiv	x4, x4, x6
   1a6b4:	cmp	x4, x8
   1a6b8:	csel	x4, x4, x8, ls	// ls = plast
   1a6bc:	str	w4, [x20, #172]
   1a6c0:	add	x4, x7, x4, lsl #1
   1a6c4:	cmp	x4, x5
   1a6c8:	csel	x4, x4, x5, cs	// cs = hs, nlast
   1a6cc:	cmp	x4, x9
   1a6d0:	csel	x4, x4, x9, ls	// ls = plast
   1a6d4:	str	w4, [x20, #164]
   1a6d8:	bl	1b088 <simpler::hbg::prg::Workspace::layout(simpler::hbg::prg::Program const&, char*, unsigned long)>
   1a6dc:	ands	w4, w0, #0xff
   1a6e0:	b.eq	1a520 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x338>  // b.none
   1a6e4:	ldr	x1, [x20, #152]
   1a6e8:	ldr	w0, [x19, #8]
   1a6ec:	ldr	x20, [x29, #24]
   1a6f0:	cmp	x1, x0
   1a6f4:	b.ne	1a23c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>  // b.any
   1a6f8:	b	1a240 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a6fc:	ldr	w21, [x19, #108]
   1a700:	str	x22, [x29, #40]
   1a704:	sub	w22, w5, w12
   1a708:	cmp	x21, x22, lsr #3
   1a70c:	b.hi	1a74c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x564>  // b.pmore
   1a710:	tst	x12, #0x3
   1a714:	b.ne	1a74c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x564>  // b.any
   1a718:	cmp	x11, #0x0
   1a71c:	add	x12, x19, w12, uxtw
   1a720:	ccmp	x20, #0x0, #0x4, ne	// ne = any
   1a724:	str	x12, [x3, #80]
   1a728:	cset	w3, eq	// eq = none
   1a72c:	cmp	x12, #0x0
   1a730:	ccmp	w9, w30, #0x0, ne	// ne = any
   1a734:	csinc	w3, w3, wzr, eq	// eq = none
   1a738:	cmp	x10, #0x0
   1a73c:	csinc	w3, w3, wzr, ne	// ne = any
   1a740:	cbnz	w3, 1a754 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x56c>
   1a744:	ldp	x21, x22, [x29, #32]
   1a748:	b	1a534 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x34c>
   1a74c:	ldr	x22, [x29, #40]
   1a750:	b	1a3d8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1f0>
   1a754:	ldp	x20, x21, [x29, #24]
   1a758:	ldr	x22, [x29, #40]
   1a75c:	b	1a23c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x54>
   1a760:	mov	w13, #0x0                   	// #0
   1a764:	b	1a63c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x454>
000000000001a768 <simpler::hbg::prg::Executor::boot()>:
   1a768:	sub	sp, sp, #0x30
   1a76c:	add	x1, x0, #0x6c0
   1a770:	mvni	v0.2s, #0x0
   1a774:	mov	w3, #0xffffffff            	// #-1
   1a778:	stp	x29, x30, [sp, #32]
   1a77c:	add	x29, sp, #0x20
   1a780:	ldr	x7, [x0, #8]
   1a784:	stp	xzr, xzr, [x1]
   1a788:	stp	xzr, xzr, [x1, #16]
   1a78c:	stp	xzr, xzr, [x1, #32]
   1a790:	stp	xzr, xzr, [x1, #48]
   1a794:	stp	xzr, xzr, [x1, #64]
   1a798:	stp	xzr, xzr, [x1, #80]
   1a79c:	str	w3, [x0, #448]
   1a7a0:	str	d0, [x0, #1768]
   1a7a4:	ldr	w4, [x7, #12]
   1a7a8:	str	w3, [x0, #512]
   1a7ac:	cbz	w4, 1a7f4 <simpler::hbg::prg::Executor::boot()+0x8c>
   1a7b0:	add	w4, w4, w3
   1a7b4:	add	x5, x0, #0x300
   1a7b8:	mov	w6, #0xc0                  	// #192
   1a7bc:	ldr	x2, [x0, #136]
   1a7c0:	add	x1, x0, #0x240
   1a7c4:	umaddl	x4, w4, w6, x5
   1a7c8:	stp	xzr, xzr, [x2]
   1a7cc:	add	x1, x1, #0xc0
   1a7d0:	stp	xzr, xzr, [x2, #16]
   1a7d4:	add	x2, x2, #0x40
   1a7d8:	stp	xzr, xzr, [x2, #-32]
   1a7dc:	stp	xzr, xzr, [x2, #-16]
   1a7e0:	stur	w3, [x1, #-192]
   1a7e4:	stur	w3, [x1, #-128]
   1a7e8:	stur	w3, [x1, #-64]
   1a7ec:	cmp	x4, x1
   1a7f0:	b.ne	1a7c8 <simpler::hbg::prg::Executor::boot()+0x60>  // b.any
   1a7f4:	add	x1, x0, #0xc0
   1a7f8:	str	wzr, [x1]
   1a7fc:	ldr	w2, [x0, #164]
   1a800:	add	x3, x0, #0x100
   1a804:	ldr	w1, [x7, #44]
   1a808:	cmp	w1, w2
   1a80c:	csel	w1, w1, w2, ls	// ls = plast
   1a810:	str	w1, [x3]
   1a814:	add	x1, x0, #0x140
   1a818:	str	wzr, [x1]
   1a81c:	add	x1, x0, #0x180
   1a820:	str	wzr, [x1]
   1a824:	add	x1, x0, #0x184
   1a828:	str	wzr, [x1]
   1a82c:	ldr	w2, [x0, #168]
   1a830:	ldr	w3, [x7, #136]
   1a834:	ldr	x1, [x0, #8]
   1a838:	ldrb	w4, [x7, #28]
   1a83c:	ldp	w5, w6, [x7, #16]
   1a840:	str	w2, [sp, #8]
   1a844:	str	w3, [sp, #16]
   1a848:	adrp	x2, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1a84c:	mov	w3, #0x50                  	// #80
   1a850:	add	x2, x2, #0x8a2
   1a854:	ldr	w7, [x0, #160]
   1a858:	ldr	w0, [x1, #12]
   1a85c:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1a860:	str	w0, [sp]
   1a864:	add	x1, x1, #0x8b8
   1a868:	adrp	x0, 40000 <aicpu_execute::__FUNCTION__+0x168>
   1a86c:	add	x0, x0, #0x880
   1a870:	bl	17a88 <unified_log_info>
   1a874:	ldp	x29, x30, [sp, #32]
   1a878:	add	sp, sp, #0x30
   1a87c:	ret
000000000001a880 <simpler::hbg::prg::Executor::initialize(unsigned int)>:
   1a880:	stp	x29, x30, [sp, #-32]!
   1a884:	mov	x2, #0x80                  	// #128
   1a888:	mov	x29, sp
   1a88c:	stp	x19, x20, [sp, #16]
   1a890:	mov	w20, w1
   1a894:	mov	x19, x0
   1a898:	ubfiz	x0, x20, #7, #32
   1a89c:	adrp	x1, 40000 <aicpu_execute::__FUNCTION__+0x168>
   1a8a0:	add	x0, x19, x0
   1a8a4:	add	x1, x1, #0x880
   1a8a8:	add	x0, x0, #0x740
   1a8ac:	add	x1, x1, #0x40
   1a8b0:	bl	8e50 <memcpy@plt>
   1a8b4:	ldr	x2, [x19, #8]
   1a8b8:	add	w1, w20, #0x1
   1a8bc:	ldr	w0, [x19, #160]
   1a8c0:	ldr	w3, [x2, #44]
   1a8c4:	umull	x2, w3, w20
   1a8c8:	umull	x1, w1, w3
   1a8cc:	udiv	x2, x2, x0
   1a8d0:	udiv	x1, x1, x0
   1a8d4:	cmp	w2, w1
   1a8d8:	b.cs	1aa98 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x218>  // b.hs, b.nlast
   1a8dc:	and	x0, x2, #0xffffffff
   1a8e0:	sub	w11, w1, #0x1
   1a8e4:	sub	w11, w11, w2
   1a8e8:	add	x14, x0, #0x1
   1a8ec:	lsl	x12, x0, #2
   1a8f0:	add	x11, x11, x14
   1a8f4:	add	x9, x12, x0
   1a8f8:	add	x13, x0, x0, lsl #1
   1a8fc:	add	x11, x11, x11, lsl #2
   1a900:	lsl	x9, x9, #2
   1a904:	lsl	x10, x0, #6
   1a908:	lsl	x13, x13, #3
   1a90c:	lsl	x11, x11, #2
   1a910:	mov	w8, #0x24                  	// #36
   1a914:	mov	w15, #0x1                   	// #1
   1a918:	ldr	x2, [x19, #24]
   1a91c:	ldr	x1, [x19, #128]
   1a920:	add	x2, x2, x9
   1a924:	ldr	x3, [x19, #104]
   1a928:	add	x4, x1, x10
   1a92c:	str	xzr, [x1, x10]
   1a930:	ldr	w1, [x2, #16]
   1a934:	cmp	w1, #0x0
   1a938:	cset	w1, eq	// eq = none
   1a93c:	str	w1, [x4, #8]
   1a940:	strb	wzr, [x3, x0]
   1a944:	ldr	x4, [x19, #64]
   1a948:	cbz	x4, 1aa38 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1b8>
   1a94c:	add	x4, x4, x13
   1a950:	ldr	w0, [x2, #12]
   1a954:	mov	w6, #0xffffffff            	// #-1
   1a958:	ldr	w7, [x4, #4]
   1a95c:	sub	w0, w0, #0x1
   1a960:	add	w5, w7, w0
   1a964:	cmn	w0, #0x1
   1a968:	b.eq	1a99c <simpler::hbg::prg::Executor::initialize(unsigned int)+0x11c>  // b.none
   1a96c:	ldr	x1, [x19, #32]
   1a970:	ldr	w3, [x2, #8]
   1a974:	ldr	x16, [x19, #96]
   1a978:	add	w3, w0, w3
   1a97c:	umaddl	x1, w5, w8, x1
   1a980:	ldr	w1, [x1, #20]
   1a984:	cbz	w1, 1aa18 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x198>
   1a988:	str	w1, [x16, x3, lsl #2]
   1a98c:	sub	w0, w0, #0x1
   1a990:	add	w5, w7, w0
   1a994:	cmn	w0, #0x1
   1a998:	b.ne	1a96c <simpler::hbg::prg::Executor::initialize(unsigned int)+0xec>  // b.any
   1a99c:	ldr	w0, [x4, #16]
   1a9a0:	cbz	w0, 1a9ec <simpler::hbg::prg::Executor::initialize(unsigned int)+0x16c>
   1a9a4:	ldp	x16, x5, [x19, #88]
   1a9a8:	mov	w3, #0x0                   	// #0
   1a9ac:	ldr	w1, [x4, #12]
   1a9b0:	ldr	w0, [x2, #8]
   1a9b4:	add	w1, w3, w1
   1a9b8:	add	w3, w3, #0x1
   1a9bc:	lsl	x1, x1, #3
   1a9c0:	sub	w0, w0, w7
   1a9c4:	add	x17, x16, x1
   1a9c8:	ldr	w1, [x16, x1]
   1a9cc:	ldr	w17, [x17, #4]
   1a9d0:	add	w0, w0, w1
   1a9d4:	ldr	w1, [x5, x0, lsl #2]
   1a9d8:	add	w1, w1, w17
   1a9dc:	str	w1, [x5, x0, lsl #2]
   1a9e0:	ldr	w0, [x4, #16]
   1a9e4:	cmp	w0, w3
   1a9e8:	b.hi	1a9ac <simpler::hbg::prg::Executor::initialize(unsigned int)+0x12c>  // b.pmore
   1a9ec:	ldr	x1, [x19, #112]
   1a9f0:	add	x9, x9, #0x14
   1a9f4:	add	x10, x10, #0x40
   1a9f8:	mov	x0, x14
   1a9fc:	add	x13, x13, #0x18
   1aa00:	cmp	x11, x9
   1aa04:	str	w6, [x1, x12]
   1aa08:	add	x12, x12, #0x4
   1aa0c:	b.eq	1aa98 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x218>  // b.none
   1aa10:	add	x14, x14, #0x1
   1aa14:	b	1a918 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x98>
   1aa18:	str	w15, [x16, x3, lsl #2]
   1aa1c:	ldr	x3, [x19, #120]
   1aa20:	ldr	w1, [x2, #8]
   1aa24:	add	w1, w0, w1
   1aa28:	str	w6, [x3, x1, lsl #2]
   1aa2c:	mov	w6, w5
   1aa30:	b	1a95c <simpler::hbg::prg::Executor::initialize(unsigned int)+0xdc>
   1aa34:	nop
   1aa38:	ldr	x1, [x19, #24]
   1aa3c:	mov	w6, #0xffffffff            	// #-1
   1aa40:	ldr	w0, [x2, #12]
   1aa44:	add	x1, x1, x9
   1aa48:	ldr	w16, [x1, #8]
   1aa4c:	b	1aa84 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x204>
   1aa50:	ldr	x3, [x19, #32]
   1aa54:	ldr	w1, [x2, #8]
   1aa58:	ldr	x7, [x19, #96]
   1aa5c:	add	w1, w0, w1
   1aa60:	ldr	x5, [x19, #120]
   1aa64:	umaddl	x3, w4, w8, x3
   1aa68:	ldr	w3, [x3, #20]
   1aa6c:	add	w3, w3, #0x1
   1aa70:	str	w3, [x7, x1, lsl #2]
   1aa74:	ldr	w1, [x2, #8]
   1aa78:	add	w1, w0, w1
   1aa7c:	str	w6, [x5, x1, lsl #2]
   1aa80:	mov	w6, w4
   1aa84:	sub	w0, w0, #0x1
   1aa88:	add	w4, w0, w16
   1aa8c:	cmn	w0, #0x1
   1aa90:	b.ne	1aa50 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1d0>  // b.any
   1aa94:	b	1a9ec <simpler::hbg::prg::Executor::initialize(unsigned int)+0x16c>
   1aa98:	ldp	x19, x20, [sp, #16]
   1aa9c:	ldp	x29, x30, [sp], #32
   1aaa0:	ret
   1aaa4:	nop
000000000001aaa8 <simpler::hbg::prg::Executor::outer(unsigned int)>:
   1aaa8:	ldr	x2, [x0]
   1aaac:	mov	w0, #0x140                 	// #320
   1aab0:	ldr	x2, [x2]
   1aab4:	ldr	x2, [x2]
   1aab8:	ldr	x2, [x2]
   1aabc:	smaddl	x0, w1, w0, x2
   1aac0:	add	x0, x0, #0x40
   1aac4:	ret
000000000001aac8 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>:
   1aac8:	stp	x29, x30, [sp, #-48]!
   1aacc:	mov	x29, sp
   1aad0:	stp	x21, x22, [sp, #32]
   1aad4:	mov	x22, x0
   1aad8:	mov	w21, #0x14                  	// #20
   1aadc:	stp	x19, x20, [sp, #16]
   1aae0:	ldr	x20, [x0, #24]
   1aae4:	mov	x19, x1
   1aae8:	umull	x21, w1, w21
   1aaec:	bl	1aaa8 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1aaf0:	ldr	x2, [x22, #64]
   1aaf4:	add	x20, x20, x21
   1aaf8:	cbz	x2, 1ab68 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0xa0>
   1aafc:	mov	w1, #0x18                  	// #24
   1ab00:	umull	x1, w19, w1
   1ab04:	ldr	w2, [x2, x1]
   1ab08:	ldr	w1, [x20, #16]
   1ab0c:	cbz	w1, 1ab58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x90>
   1ab10:	lsr	x19, x19, #32
   1ab14:	ldr	w1, [x20, #4]
   1ab18:	sub	w19, w19, w2
   1ab1c:	add	w2, w19, #0x1
   1ab20:	cmp	w2, w1
   1ab24:	b.eq	1ab58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x90>  // b.none
   1ab28:	ldrb	w1, [x0, #59]
   1ab2c:	ldr	x0, [x0, #32]
   1ab30:	cmp	w1, #0x2
   1ab34:	b.eq	1ab48 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x80>  // b.none
   1ab38:	mov	x0, #0x0                   	// #0
   1ab3c:	ldr	x0, [x0, #48]
   1ab40:	brk	#0x3e8
   1ab44:	nop
   1ab48:	ldr	x0, [x0, #48]
   1ab4c:	mov	w1, #0x140                 	// #320
   1ab50:	smaddl	x19, w19, w1, x0
   1ab54:	add	x0, x19, #0x40
   1ab58:	ldp	x19, x20, [sp, #16]
   1ab5c:	ldp	x21, x22, [sp, #32]
   1ab60:	ldp	x29, x30, [sp], #48
   1ab64:	ret
   1ab68:	ldr	x1, [x22, #24]
   1ab6c:	ldr	w2, [x1, x21]
   1ab70:	b	1ab08 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x40>
   1ab74:	nop
000000000001ab78 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>:
   1ab78:	stp	x29, x30, [sp, #-96]!
   1ab7c:	add	x4, x0, #0x100
   1ab80:	mov	x29, sp
   1ab84:	str	x19, [sp, #16]
   1ab88:	ldar	w6, [x4]
   1ab8c:	add	x5, x0, #0xc0
   1ab90:	ldr	w19, [x5]
   1ab94:	cmp	w19, w6
   1ab98:	b.cs	1abf0 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x78>  // b.hs, b.nlast
   1ab9c:	mov	w7, #0x14                  	// #20
   1aba0:	str	x23, [x29, #48]
   1aba4:	str	x25, [x29, #64]
   1aba8:	add	w4, w19, #0x1
   1abac:	ldxr	w25, [x5]
   1abb0:	cmp	w25, w19
   1abb4:	b.ne	1abc0 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x48>  // b.any
   1abb8:	stxr	w8, w4, [x5]
   1abbc:	cmp	w8, #0x0
   1abc0:	mov	w19, w25
   1abc4:	b.ne	1abe0 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x68>  // b.any
   1abc8:	umull	x23, w25, w7
   1abcc:	ldr	x4, [x0, #24]
   1abd0:	add	x4, x4, x23
   1abd4:	ldr	w4, [x4, #16]
   1abd8:	cbnz	w4, 1ac00 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x88>
   1abdc:	add	w19, w25, #0x1
   1abe0:	cmp	w6, w19
   1abe4:	b.hi	1aba8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x30>  // b.pmore
   1abe8:	ldr	x23, [x29, #48]
   1abec:	ldr	x25, [x29, #64]
   1abf0:	mov	w0, #0x0                   	// #0
   1abf4:	ldr	x19, [sp, #16]
   1abf8:	ldp	x29, x30, [sp], #96
   1abfc:	ret
   1ac00:	stp	x20, x21, [x29, #24]
   1ac04:	mov	w21, w3
   1ac08:	stp	x26, x27, [x29, #72]
   1ac0c:	mov	x20, x0
   1ac10:	str	x22, [x29, #40]
   1ac14:	mov	x26, x1
   1ac18:	mov	x22, x2
   1ac1c:	str	x24, [x29, #56]
   1ac20:	bl	bae0 <get_sys_cnt_aicpu()>
   1ac24:	mov	x24, x0
   1ac28:	mov	w1, w25
   1ac2c:	mov	x0, x20
   1ac30:	bl	1aaa8 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1ac34:	mov	x27, x0
   1ac38:	mov	w2, #0x1                   	// #1
   1ac3c:	mov	x1, x22
   1ac40:	bl	34610 <graph_execution_localize(ChipTaskSlotState&, GraphImageView const&, bool)>
   1ac44:	cbz	x0, 1ace4 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x16c>
   1ac48:	ldr	x2, [x20, #24]
   1ac4c:	ldr	w3, [x0, #20]
   1ac50:	add	x23, x2, x23
   1ac54:	add	w2, w3, #0x1
   1ac58:	ldr	w1, [x23, #4]
   1ac5c:	cmp	w2, w1
   1ac60:	b.ne	1ace4 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x16c>  // b.any
   1ac64:	mov	x1, x0
   1ac68:	mov	x4, #0x0                   	// #0
   1ac6c:	mov	x2, x22
   1ac70:	mov	x0, x27
   1ac74:	bl	368a8 <graph_execution_materialize_slice(ChipTaskSlotState&, GraphExecution&, GraphImageView const&, int, int*)>
   1ac78:	and	w0, w0, #0xff
   1ac7c:	cmp	w0, #0x3
   1ac80:	b.ne	1ace4 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x16c>  // b.any
   1ac84:	ldr	x22, [x20, #128]
   1ac88:	bl	bae0 <get_sys_cnt_aicpu()>
   1ac8c:	ubfiz	x1, x21, #7, #32
   1ac90:	ubfiz	x19, x19, #6, #32
   1ac94:	add	x1, x20, x1
   1ac98:	sub	x0, x0, x24
   1ac9c:	add	x2, x22, x19
   1aca0:	add	x2, x2, #0x8
   1aca4:	ldr	w3, [x1, #1928]
   1aca8:	ldr	x4, [x1, #1912]
   1acac:	add	w3, w3, #0x1
   1acb0:	str	w3, [x1, #1928]
   1acb4:	add	x4, x4, x0
   1acb8:	str	x4, [x1, #1912]
   1acbc:	str	x0, [x22, x19]
   1acc0:	mov	w0, #0x1                   	// #1
   1acc4:	stlr	w0, [x2]
   1acc8:	ldp	x20, x21, [x29, #24]
   1accc:	ldp	x22, x23, [x29, #40]
   1acd0:	ldp	x24, x25, [x29, #56]
   1acd4:	ldp	x26, x27, [x29, #72]
   1acd8:	ldr	x19, [sp, #16]
   1acdc:	ldp	x29, x30, [sp], #96
   1ace0:	ret
   1ace4:	adrp	x0, 40000 <aicpu_execute::__FUNCTION__+0x168>
   1ace8:	add	x0, x0, #0x880
   1acec:	mov	w4, w25
   1acf0:	mov	w3, #0x8e                  	// #142
   1acf4:	add	x0, x0, #0xc0
   1acf8:	adrp	x2, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1acfc:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1ad00:	add	x2, x2, #0x8a2
   1ad04:	add	x1, x1, #0x918
   1ad08:	bl	17890 <unified_log_error>
   1ad0c:	ldr	x0, [x20]
   1ad10:	mov	w2, w21
   1ad14:	mov	x1, x26
   1ad18:	mov	w3, #0x5                   	// #5
   1ad1c:	bl	a100 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1ad20:	mov	w0, #0x0                   	// #0
   1ad24:	ldp	x20, x21, [x29, #24]
   1ad28:	ldp	x22, x23, [x29, #40]
   1ad2c:	ldp	x24, x25, [x29, #56]
   1ad30:	ldp	x26, x27, [x29, #72]
   1ad34:	b	1acd8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x160>
000000000001ad38 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)>:
   1ad38:	stp	x29, x30, [sp, #-128]!
   1ad3c:	mov	x29, sp
   1ad40:	str	x19, [sp, #16]
   1ad44:	mov	x19, x0
   1ad48:	ldr	w0, [x0, #168]
   1ad4c:	cbz	w0, 1ad78 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x40>
   1ad50:	ldr	x3, [x19, #8]
   1ad54:	mov	w0, #0x0                   	// #0
   1ad58:	ldr	w4, [x19, #160]
   1ad5c:	ldr	w5, [x3, #136]
   1ad60:	cmp	w5, w4
   1ad64:	b.hi	1ad88 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x50>  // b.pmore
   1ad68:	ldr	x19, [sp, #16]
   1ad6c:	ldp	x29, x30, [sp], #128
   1ad70:	ret
   1ad74:	nop
   1ad78:	ldr	x19, [sp, #16]
   1ad7c:	mov	w0, #0x0                   	// #0
   1ad80:	ldp	x29, x30, [sp], #128
   1ad84:	ret
   1ad88:	stp	x24, x25, [x29, #56]
   1ad8c:	ldp	w24, w0, [x1, #176]
   1ad90:	stp	x20, x21, [x29, #24]
   1ad94:	stp	x22, x23, [x29, #40]
   1ad98:	mov	w20, w2
   1ad9c:	str	x26, [x29, #72]
   1ada0:	cmp	w0, #0x0
   1ada4:	mov	x21, x1
   1ada8:	ccmp	w24, #0x0, #0x4, ne	// ne = any
   1adac:	b.eq	1adc0 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x88>  // b.none
   1adb0:	cmp	w0, #0x2
   1adb4:	b.eq	1aed8 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x1a0>  // b.none
   1adb8:	cmp	w0, #0x1
   1adbc:	b.eq	1ae88 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x150>  // b.none
   1adc0:	mov	w24, #0x0                   	// #0
   1adc4:	mov	x0, #0x0                   	// #0
   1adc8:	ldr	w25, [x3, #12]
   1adcc:	add	x26, x19, #0x140
   1add0:	add	x23, x29, #0x58
   1add4:	add	x22, x19, #0xc0
   1add8:	sub	w25, w20, w25
   1addc:	str	w24, [x29, #96]
   1ade0:	str	x0, [x29, #88]
   1ade4:	mov	x24, #0x0                   	// #0
   1ade8:	ldr	x3, [x19]
   1adec:	add	x3, x3, #0x5f, lsl #12
   1adf0:	add	x3, x3, #0xdcc
   1adf4:	ldarb	w0, [x3]
   1adf8:	tst	w0, #0xff
   1adfc:	b.ne	1ae5c <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x124>  // b.any
   1ae00:	ldar	w0, [x26]
   1ae04:	cmp	w25, w0
   1ae08:	b.cs	1ae28 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xf0>  // b.hs, b.nlast
   1ae0c:	mov	w3, w20
   1ae10:	mov	x2, x23
   1ae14:	mov	x1, x21
   1ae18:	mov	x0, x19
   1ae1c:	bl	1ab78 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1ae20:	tst	w0, #0xff
   1ae24:	b.ne	1ade8 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xb0>  // b.any
   1ae28:	ldr	w1, [x22]
   1ae2c:	ldr	x0, [x19, #8]
   1ae30:	ldr	w0, [x0, #44]
   1ae34:	cmp	w1, w0
   1ae38:	b.cs	1ae5c <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x124>  // b.hs, b.nlast
   1ae3c:	add	x24, x24, #0x1
   1ae40:	yield
   1ae44:	ldr	x3, [x19]
   1ae48:	add	x3, x3, #0x5f, lsl #12
   1ae4c:	add	x3, x3, #0xdcc
   1ae50:	ldarb	w0, [x3]
   1ae54:	tst	w0, #0xff
   1ae58:	b.eq	1ae00 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xc8>  // b.none
   1ae5c:	ubfiz	x20, x20, #7, #32
   1ae60:	ldr	x26, [x29, #72]
   1ae64:	add	x19, x19, x20
   1ae68:	ldp	x22, x23, [x29, #40]
   1ae6c:	ldp	x20, x21, [x29, #24]
   1ae70:	str	x24, [x19, #1920]
   1ae74:	ldr	w0, [x19, #1928]
   1ae78:	ldp	x24, x25, [x29, #56]
   1ae7c:	ldr	x19, [sp, #16]
   1ae80:	ldp	x29, x30, [sp], #128
   1ae84:	ret
   1ae88:	ldr	x0, [x1, #168]
   1ae8c:	cbnz	x0, 1adc0 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x88>
   1ae90:	bl	c0f0 <platform_aicpu_affinity_thread_idx()>
   1ae94:	add	x8, x29, #0x58
   1ae98:	bl	16500 <get_platform_entry_args(int)>
   1ae9c:	ldr	x0, [x29, #88]
   1aea0:	cbz	x0, 1aee8 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x1b0>
   1aea4:	ldr	w1, [x29, #120]
   1aea8:	ldr	x3, [x19, #8]
   1aeac:	cmp	w1, #0x1
   1aeb0:	b.ne	1adc0 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x88>  // b.any
   1aeb4:	ldr	w1, [x29, #112]
   1aeb8:	cmp	w1, #0xc0
   1aebc:	b.ne	1adc0 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x88>  // b.any
   1aec0:	ldr	w1, [x29, #116]
   1aec4:	add	x0, x0, #0xc0
   1aec8:	cmp	w24, w1
   1aecc:	b.ne	1adc0 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x88>  // b.any
   1aed0:	b	1adc8 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x90>
   1aed4:	nop
   1aed8:	ldr	x0, [x1, #168]
   1aedc:	cmp	x0, #0x0
   1aee0:	csel	w24, w24, wzr, ne	// ne = any
   1aee4:	b	1adc8 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x90>
   1aee8:	mov	w24, #0x0                   	// #0
   1aeec:	ldr	x3, [x19, #8]
   1aef0:	b	1adc8 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x90>
   1aef4:	nop
000000000001aef8 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)>:
   1aef8:	sub	sp, sp, #0x60
   1aefc:	stp	x29, x30, [sp, #32]
   1af00:	add	x29, sp, #0x20
   1af04:	stp	x21, x22, [sp, #64]
   1af08:	mov	x22, x0
   1af0c:	ldr	x0, [x0, #8]
   1af10:	stp	x19, x20, [sp, #48]
   1af14:	mov	w19, w2
   1af18:	stp	x23, x24, [sp, #80]
   1af1c:	mov	x24, x1
   1af20:	add	x1, x1, x19, lsl #2
   1af24:	mov	x20, x19
   1af28:	ldr	w0, [x0, #12]
   1af2c:	ldr	w5, [x1, #80]
   1af30:	cmp	w19, w0
   1af34:	b.cc	1b050 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x158>  // b.lo, b.ul, b.last
   1af38:	ldr	w1, [x22, #160]
   1af3c:	adrp	x0, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1af40:	adrp	x6, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1af44:	add	x0, x0, #0x950
   1af48:	sub	w1, w1, #0x1
   1af4c:	add	x6, x6, #0x960
   1af50:	cmp	w1, w19
   1af54:	csel	x6, x6, x0, eq	// eq = none
   1af58:	adrp	x21, 40000 <aicpu_execute::__FUNCTION__+0x168>
   1af5c:	add	x0, x21, #0x880
   1af60:	add	x0, x0, #0xc8
   1af64:	adrp	x23, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1af68:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1af6c:	mov	w4, w20
   1af70:	mov	w3, #0xb6                  	// #182
   1af74:	add	x2, x23, #0x8a2
   1af78:	add	x1, x1, #0x968
   1af7c:	bl	17a88 <unified_log_info>
   1af80:	ldr	x0, [x22, #8]
   1af84:	ldr	w0, [x0, #12]
   1af88:	cmp	w20, w0
   1af8c:	b.cc	1b070 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x178>  // b.lo, b.ul, b.last
   1af90:	ldr	w0, [x22, #160]
   1af94:	mov	w2, w20
   1af98:	mov	x1, x24
   1af9c:	sub	w0, w0, #0x1
   1afa0:	cmp	w0, w20
   1afa4:	mov	x0, x22
   1afa8:	b.eq	1b060 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x168>  // b.none
   1afac:	bl	1ad38 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)>
   1afb0:	mov	w24, w0
   1afb4:	add	x19, x22, x19, lsl #7
   1afb8:	add	x21, x21, #0x880
   1afbc:	add	x8, x19, #0x700
   1afc0:	add	x21, x21, #0xc8
   1afc4:	add	x23, x23, #0x8a2
   1afc8:	mov	w4, w20
   1afcc:	ldr	w1, [x19, #1932]
   1afd0:	mov	w3, #0xbb                  	// #187
   1afd4:	ldp	w5, w6, [x8, #160]
   1afd8:	ldp	w7, w0, [x8, #168]
   1afdc:	ldr	w2, [x19, #1936]
   1afe0:	str	w2, [sp, #16]
   1afe4:	mov	x2, x23
   1afe8:	str	w0, [sp]
   1afec:	mov	x0, x21
   1aff0:	str	w1, [sp, #8]
   1aff4:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1aff8:	add	x1, x1, #0x998
   1affc:	bl	17a88 <unified_log_info>
   1b000:	ldr	w6, [x19, #1928]
   1b004:	mov	w5, w24
   1b008:	ldr	x7, [x19, #1912]
   1b00c:	mov	w4, w20
   1b010:	ldr	x0, [x19, #1920]
   1b014:	mov	x2, x23
   1b018:	str	x0, [sp]
   1b01c:	mov	w3, #0xbd                  	// #189
   1b020:	mov	x0, x21
   1b024:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1b028:	add	x1, x1, #0x9f8
   1b02c:	bl	17a88 <unified_log_info>
   1b030:	mov	w0, w24
   1b034:	ldp	x19, x20, [sp, #48]
   1b038:	ldp	x21, x22, [sp, #64]
   1b03c:	ldp	x23, x24, [sp, #80]
   1b040:	ldp	x29, x30, [sp, #32]
   1b044:	add	sp, sp, #0x60
   1b048:	ret
   1b04c:	nop
   1b050:	adrp	x6, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1b054:	add	x6, x6, #0x958
   1b058:	b	1af58 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x60>
   1b05c:	nop
   1b060:	bl	1cdc8 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)>
   1b064:	mov	w24, w0
   1b068:	b	1afb4 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0xbc>
   1b06c:	nop
   1b070:	mov	x1, x24
   1b074:	mov	w2, w20
   1b078:	mov	x0, x22
   1b07c:	bl	1e5e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)>
   1b080:	mov	w24, w0
   1b084:	b	1afb4 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0xbc>
000000000001b218 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>:
   1b218:	stp	x29, x30, [sp, #-48]!
   1b21c:	lsr	x5, x2, #32
   1b220:	mov	w10, #0x24                  	// #36
   1b224:	mov	w17, w2
   1b228:	mov	x29, sp
   1b22c:	umull	x10, w5, w10
   1b230:	ldr	x4, [x0, #32]
   1b234:	str	x21, [sp, #32]
   1b238:	mov	w8, w5
   1b23c:	add	x4, x4, x10
   1b240:	cbz	w2, 1b258 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1b244:	ldr	x7, [x0, #24]
   1b248:	mov	w9, #0x14                  	// #20
   1b24c:	umaddl	x6, w2, w9, x7
   1b250:	ldr	w6, [x6, #16]
   1b254:	cbnz	w6, 1b440 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x228>
   1b258:	ldr	x11, [x0, #8]
   1b25c:	ldrb	w6, [x4, #33]
   1b260:	ldr	w21, [x11, #12]
   1b264:	cbz	w6, 1b2e8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xd0>
   1b268:	ldr	x6, [x0, #24]
   1b26c:	mov	w1, #0x14                  	// #20
   1b270:	ldr	w4, [x0, #176]
   1b274:	ldr	x3, [x0, #64]
   1b278:	umaddl	x1, w2, w1, x6
   1b27c:	ldr	w1, [x1, #8]
   1b280:	madd	w4, w21, w4, w1
   1b284:	cbz	x3, 1b294 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x7c>
   1b288:	mov	w1, #0x18                  	// #24
   1b28c:	umaddl	x1, w2, w1, x3
   1b290:	ldr	w1, [x1, #4]
   1b294:	sub	w1, w5, w1
   1b298:	mov	w3, #0x18                  	// #24
   1b29c:	add	w4, w1, w4
   1b2a0:	ldr	x6, [x0, #144]
   1b2a4:	add	x0, x0, #0x1c0
   1b2a8:	umull	x1, w4, w3
   1b2ac:	add	x3, x6, x1
   1b2b0:	str	w2, [x6, x1]
   1b2b4:	str	w5, [x3, #4]
   1b2b8:	ldr	w1, [x0]
   1b2bc:	str	w1, [x3, #8]
   1b2c0:	ldaxr	w2, [x0]
   1b2c4:	cmp	w2, w1
   1b2c8:	b.ne	1b2d4 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xbc>  // b.any
   1b2cc:	stlxr	w5, w4, [x0]
   1b2d0:	cmp	w5, #0x0
   1b2d4:	mov	w1, w2
   1b2d8:	b.ne	1b2bc <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xa4>  // b.any
   1b2dc:	ldr	x21, [sp, #32]
   1b2e0:	ldp	x29, x30, [sp], #48
   1b2e4:	ret
   1b2e8:	ldrb	w12, [x4, #32]
   1b2ec:	sub	w12, w12, #0x1
   1b2f0:	cbz	w21, 1b2dc <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xc4>
   1b2f4:	mov	w14, w1
   1b2f8:	mov	w13, #0x18                  	// #24
   1b2fc:	add	x16, x12, x14, lsl #4
   1b300:	mov	w4, #0x14                  	// #20
   1b304:	add	x15, x12, #0xe8
   1b308:	add	x16, x16, #0xe8
   1b30c:	add	x15, x15, w1, uxtw #4
   1b310:	stp	x19, x20, [x29, #16]
   1b314:	umull	x30, w2, w13
   1b318:	add	x9, x0, #0x8
   1b31c:	umull	x2, w2, w4
   1b320:	add	x20, x12, #0x9
   1b324:	add	x14, x0, x14, lsl #7
   1b328:	lsl	x15, x15, #3
   1b32c:	add	x16, x0, x16, lsl #3
   1b330:	mov	w6, #0x0                   	// #0
   1b334:	mov	x18, #0xffffffff            	// #4294967295
   1b338:	mov	w19, #0x3                   	// #3
   1b33c:	str	x22, [x29, #40]
   1b340:	b	1b3f4 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x1dc>
   1b344:	nop
   1b348:	madd	w4, w8, w21, w4
   1b34c:	ldr	x5, [x0, #56]
   1b350:	lsl	x4, x4, #4
   1b354:	ldr	x4, [x5, x4]
   1b358:	ands	x21, x3, x4
   1b35c:	b.eq	1b3e4 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x1cc>  // b.none
   1b360:	ldr	x5, [x9, #16]
   1b364:	ldr	w4, [x0, #176]
   1b368:	add	x5, x5, x2
   1b36c:	ldr	w5, [x5, #8]
   1b370:	mul	w4, w6, w4
   1b374:	add	w22, w8, w5
   1b378:	cbz	x7, 1b384 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x16c>
   1b37c:	add	x5, x7, x30
   1b380:	ldr	w5, [x5, #4]
   1b384:	sub	w4, w4, w5
   1b388:	ldr	x7, [x0, #144]
   1b38c:	add	w4, w4, w22
   1b390:	cmp	w1, w6
   1b394:	umull	x22, w4, w13
   1b398:	add	x5, x7, x22
   1b39c:	str	w17, [x7, x22]
   1b3a0:	str	w8, [x5, #4]
   1b3a4:	stp	x18, x21, [x5, #8]
   1b3a8:	b.ne	1b490 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x278>  // b.any
   1b3ac:	ldr	w5, [x0, x15]
   1b3b0:	cmn	w5, #0x1
   1b3b4:	b.eq	1b4f0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2d8>  // b.none
   1b3b8:	ldr	w5, [x16, #4]
   1b3bc:	umaddl	x7, w5, w13, x7
   1b3c0:	str	w4, [x7, #8]
   1b3c4:	mov	w5, w6
   1b3c8:	add	x7, x12, x5, lsl #4
   1b3cc:	add	x5, x0, x5, lsl #7
   1b3d0:	add	x7, x0, x7, lsl #3
   1b3d4:	str	w4, [x7, #1860]
   1b3d8:	ldr	w4, [x5, #1952]
   1b3dc:	add	w4, w4, #0x1
   1b3e0:	str	w4, [x5, #1952]
   1b3e4:	ldr	w21, [x11, #12]
   1b3e8:	add	w6, w6, #0x1
   1b3ec:	cmp	w6, w21
   1b3f0:	b.cs	1b4dc <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2c4>  // b.hs, b.nlast
   1b3f4:	ldr	x7, [x9, #56]
   1b3f8:	mov	w4, w6
   1b3fc:	cbz	x7, 1b348 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x130>
   1b400:	ldr	x5, [x9, #24]
   1b404:	add	x5, x5, x10
   1b408:	ldr	w22, [x5, #28]
   1b40c:	cmp	w22, #0x1
   1b410:	b.ne	1b348 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x130>  // b.any
   1b414:	ldrb	w5, [x5, #33]
   1b418:	cbnz	w5, 1b348 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x130>
   1b41c:	add	x4, x7, x30
   1b420:	ldr	w5, [x4, #20]
   1b424:	add	w4, w6, w21
   1b428:	cmp	w6, w5
   1b42c:	sub	w4, w4, w5
   1b430:	sub	w5, w6, w5
   1b434:	csel	w4, w5, w4, cs	// cs = hs, nlast
   1b438:	b	1b348 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x130>
   1b43c:	nop
   1b440:	sub	w11, w2, #0x1
   1b444:	umaddl	x6, w11, w9, x7
   1b448:	ldr	w6, [x6, #16]
   1b44c:	cbz	w6, 1b258 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1b450:	ldr	x6, [x0, #104]
   1b454:	add	x11, x6, x11
   1b458:	ldarb	w6, [x11]
   1b45c:	tst	w6, #0xff
   1b460:	b.ne	1b258 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>  // b.any
   1b464:	fmov	d0, x3
   1b468:	ubfiz	x7, x1, #7, #32
   1b46c:	add	x7, x0, x7
   1b470:	cnt	v0.8b, v0.8b
   1b474:	ldr	w9, [x7, #1948]
   1b478:	addv	b0, v0.8b
   1b47c:	umov	w6, v0.b[0]
   1b480:	add	w6, w9, w6, uxtb
   1b484:	str	w6, [x7, #1948]
   1b488:	b	1b258 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1b48c:	nop
   1b490:	umaddl	x7, w6, w19, x20
   1b494:	add	x7, x0, x7, lsl #6
   1b498:	ldr	w11, [x7]
   1b49c:	str	w11, [x5, #8]
   1b4a0:	ldaxr	w21, [x7]
   1b4a4:	cmp	w21, w11
   1b4a8:	b.ne	1b4b4 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x29c>  // b.any
   1b4ac:	stlxr	w22, w4, [x7]
   1b4b0:	cmp	w22, #0x0
   1b4b4:	mov	w11, w21
   1b4b8:	b.ne	1b49c <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x284>  // b.any
   1b4bc:	ldr	x11, [x0, #8]
   1b4c0:	add	w6, w6, #0x1
   1b4c4:	ldr	w4, [x14, #1956]
   1b4c8:	add	w4, w4, #0x1
   1b4cc:	str	w4, [x14, #1956]
   1b4d0:	ldr	w21, [x11, #12]
   1b4d4:	cmp	w6, w21
   1b4d8:	b.cc	1b3f4 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x1dc>  // b.lo, b.ul, b.last
   1b4dc:	ldp	x19, x20, [x29, #16]
   1b4e0:	ldr	x22, [x29, #40]
   1b4e4:	ldr	x21, [sp, #32]
   1b4e8:	ldp	x29, x30, [sp], #48
   1b4ec:	ret
   1b4f0:	str	w4, [x16]
   1b4f4:	b	1b3c4 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x1ac>
000000000001b4f8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>:
   1b4f8:	add	x9, x0, #0x8
   1b4fc:	stp	x29, x30, [sp, #-32]!
   1b500:	mov	w5, #0x14                  	// #20
   1b504:	lsr	x4, x2, #32
   1b508:	mov	x29, sp
   1b50c:	umull	x5, w2, w5
   1b510:	ldr	x6, [x9, #16]
   1b514:	ldr	x8, [x0, #64]
   1b518:	mov	w3, w4
   1b51c:	add	x6, x6, x5
   1b520:	ldr	x10, [x0, #96]
   1b524:	ldr	w6, [x6, #8]
   1b528:	str	x19, [sp, #16]
   1b52c:	cbz	x8, 1b544 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x4c>
   1b530:	mov	w7, #0x18                  	// #24
   1b534:	add	w6, w6, w4
   1b538:	umaddl	x7, w2, w7, x8
   1b53c:	ldr	w3, [x7, #4]
   1b540:	sub	w3, w6, w3
   1b544:	add	x3, x10, w3, uxtw #2
   1b548:	ldaxr	w6, [x3]
   1b54c:	sub	w7, w6, #0x1
   1b550:	stlxr	w8, w7, [x3]
   1b554:	cbnz	w8, 1b548 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x50>
   1b558:	cmp	w6, #0x1
   1b55c:	b.eq	1b578 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x80>  // b.none
   1b560:	cmp	w6, #0x0
   1b564:	cset	w19, ne	// ne = any
   1b568:	mov	w0, w19
   1b56c:	ldr	x19, [sp, #16]
   1b570:	ldp	x29, x30, [sp], #32
   1b574:	ret
   1b578:	mov	w3, #0x24                  	// #36
   1b57c:	ldr	x6, [x0, #32]
   1b580:	mov	w7, w1
   1b584:	umull	x3, w4, w3
   1b588:	add	x8, x0, x7, lsl #7
   1b58c:	add	x6, x6, x3
   1b590:	ldr	w3, [x8, #1936]
   1b594:	ldrb	w10, [x6, #32]
   1b598:	add	w3, w3, #0x1
   1b59c:	ldrb	w19, [x6, #34]
   1b5a0:	str	w3, [x8, #1936]
   1b5a4:	cbz	w10, 1b5d0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xd8>
   1b5a8:	cbnz	w19, 1b5d0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xd8>
   1b5ac:	ldr	w3, [x6, #24]
   1b5b0:	mov	x19, #0x1                   	// #1
   1b5b4:	cmp	w3, #0x40
   1b5b8:	lsl	x3, x19, x3
   1b5bc:	sub	x3, x3, #0x1
   1b5c0:	csinv	x3, x3, xzr, cc	// cc = lo, ul, last
   1b5c4:	bl	1b218 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>
   1b5c8:	b	1b568 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x70>
   1b5cc:	nop
   1b5d0:	ldr	x9, [x9, #16]
   1b5d4:	ldr	x11, [x0, #8]
   1b5d8:	add	x5, x9, x5
   1b5dc:	ldr	w6, [x0, #176]
   1b5e0:	ldr	x10, [x0, #64]
   1b5e4:	ldr	w5, [x5, #8]
   1b5e8:	ldr	w9, [x11, #12]
   1b5ec:	madd	w6, w6, w9, w5
   1b5f0:	cbz	x10, 1b600 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x108>
   1b5f4:	mov	w5, #0x18                  	// #24
   1b5f8:	umaddl	x5, w2, w5, x10
   1b5fc:	ldr	w5, [x5, #4]
   1b600:	sub	w4, w4, w5
   1b604:	mov	w5, #0x18                  	// #24
   1b608:	add	w4, w4, w6
   1b60c:	ldr	x6, [x0, #144]
   1b610:	umull	x5, w4, w5
   1b614:	add	x9, x6, x5
   1b618:	str	x2, [x6, x5]
   1b61c:	cbz	w19, 1b62c <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x134>
   1b620:	ldrb	w2, [x11, #28]
   1b624:	cmp	w2, #0x1
   1b628:	b.eq	1b680 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x188>  // b.none
   1b62c:	mov	w1, #0xffffffff            	// #-1
   1b630:	str	w1, [x9, #8]
   1b634:	ldr	w1, [x8, #1904]
   1b638:	cmn	w1, #0x1
   1b63c:	b.eq	1b670 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x178>  // b.none
   1b640:	add	x1, x0, x7, lsl #7
   1b644:	mov	w2, #0x18                  	// #24
   1b648:	ldr	w1, [x1, #1908]
   1b64c:	umaddl	x6, w1, w2, x6
   1b650:	str	w4, [x6, #8]
   1b654:	add	x0, x0, x7, lsl #7
   1b658:	mov	w19, #0x1                   	// #1
   1b65c:	str	w4, [x0, #1908]
   1b660:	mov	w0, w19
   1b664:	ldr	x19, [sp, #16]
   1b668:	ldp	x29, x30, [sp], #32
   1b66c:	ret
   1b670:	add	x1, x0, x7, lsl #7
   1b674:	str	w4, [x1, #1904]
   1b678:	b	1b654 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x15c>
   1b67c:	nop
   1b680:	ldr	w2, [x0, #160]
   1b684:	sub	w2, w2, #0x1
   1b688:	cmp	w1, w2
   1b68c:	b.eq	1b62c <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x134>  // b.none
   1b690:	add	x0, x0, #0x200
   1b694:	ldr	w1, [x0]
   1b698:	str	w1, [x9, #8]
   1b69c:	ldaxr	w2, [x0]
   1b6a0:	cmp	w2, w1
   1b6a4:	b.ne	1b6b0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x1b8>  // b.any
   1b6a8:	stlxr	w3, w4, [x0]
   1b6ac:	cmp	w3, #0x0
   1b6b0:	mov	w1, w2
   1b6b4:	b.eq	1b568 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x70>  // b.none
   1b6b8:	b	1b698 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x1a0>
   1b6bc:	nop
000000000001b6c0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>:
   1b6c0:	stp	x29, x30, [sp, #-96]!
   1b6c4:	mov	x29, sp
   1b6c8:	stp	x21, x22, [sp, #32]
   1b6cc:	mov	w22, w1
   1b6d0:	stp	x27, x28, [sp, #80]
   1b6d4:	mov	x21, x0
   1b6d8:	add	x27, x0, #0x8
   1b6dc:	ubfiz	x0, x22, #7, #32
   1b6e0:	add	x0, x21, x0
   1b6e4:	ldr	x28, [x27, #8]
   1b6e8:	stp	x23, x24, [sp, #48]
   1b6ec:	mov	x24, x2
   1b6f0:	stp	x19, x20, [sp, #16]
   1b6f4:	ldr	w1, [x0, #1932]
   1b6f8:	str	x25, [sp, #64]
   1b6fc:	lsr	x25, x2, #32
   1b700:	mov	w2, #0x14                  	// #20
   1b704:	add	w1, w1, #0x1
   1b708:	umull	x2, w25, w2
   1b70c:	add	x28, x28, x2
   1b710:	ldr	w2, [x28, #8]
   1b714:	str	w1, [x0, #1932]
   1b718:	cbz	w2, 1b7cc <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x10c>
   1b71c:	str	x26, [x29, #72]
   1b720:	mov	w23, w24
   1b724:	mov	w19, #0x0                   	// #0
   1b728:	mov	w26, #0x24                  	// #36
   1b72c:	b	1b754 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x94>
   1b730:	bfxil	x20, x3, #0, #32
   1b734:	bfi	x20, x2, #32, #32
   1b738:	mov	x2, x20
   1b73c:	bl	1b4f8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1b740:	tst	w0, #0xff
   1b744:	b.eq	1b7a0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xe0>  // b.none
   1b748:	ldr	w0, [x28, #8]
   1b74c:	cmp	w0, w19
   1b750:	b.ls	1b7c8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x108>  // b.plast
   1b754:	ldr	w2, [x28, #4]
   1b758:	mov	w3, w23
   1b75c:	ldr	x5, [x27, #32]
   1b760:	mov	w1, w22
   1b764:	ldr	x4, [x27, #56]
   1b768:	add	w2, w19, w2
   1b76c:	mov	x0, x21
   1b770:	add	w19, w19, #0x1
   1b774:	ldr	w2, [x5, x2, lsl #2]
   1b778:	cbnz	x4, 1b730 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x70>
   1b77c:	ldr	x3, [x27, #24]
   1b780:	umaddl	x3, w2, w26, x3
   1b784:	ldr	w3, [x3, #16]
   1b788:	bfxil	x20, x3, #0, #32
   1b78c:	bfi	x20, x2, #32, #32
   1b790:	mov	x2, x20
   1b794:	bl	1b4f8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1b798:	tst	w0, #0xff
   1b79c:	b.ne	1b748 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x88>  // b.any
   1b7a0:	ldr	x26, [x29, #72]
   1b7a4:	mov	w0, #0x0                   	// #0
   1b7a8:	ldp	x19, x20, [sp, #16]
   1b7ac:	ldp	x21, x22, [sp, #32]
   1b7b0:	ldp	x23, x24, [sp, #48]
   1b7b4:	ldp	x27, x28, [sp, #80]
   1b7b8:	ldr	x25, [sp, #64]
   1b7bc:	ldp	x29, x30, [sp], #96
   1b7c0:	ret
   1b7c4:	nop
   1b7c8:	ldr	x26, [x29, #72]
   1b7cc:	ldr	x1, [x27, #56]
   1b7d0:	mov	w20, w24
   1b7d4:	cbz	x1, 1b8b0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1f0>
   1b7d8:	ldr	w0, [x28, #16]
   1b7dc:	cmn	w0, #0x1
   1b7e0:	b.eq	1b8c8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x208>  // b.none
   1b7e4:	mov	w2, #0x18                  	// #24
   1b7e8:	ldr	x23, [x27, #64]
   1b7ec:	umaddl	x2, w24, w2, x1
   1b7f0:	ldr	w2, [x2, #8]
   1b7f4:	add	w0, w0, w2
   1b7f8:	add	x23, x23, x0, lsl #3
   1b7fc:	ldr	w0, [x23, #4]
   1b800:	cbz	w0, 1b8c8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x208>
   1b804:	mov	w19, #0x0                   	// #0
   1b808:	b	1b81c <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x15c>
   1b80c:	nop
   1b810:	ldr	w0, [x23, #4]
   1b814:	cmp	w0, w19
   1b818:	b.ls	1b848 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x188>  // b.plast
   1b81c:	ldr	w2, [x23]
   1b820:	mov	w1, w22
   1b824:	ldr	x3, [x27, #72]
   1b828:	mov	x0, x21
   1b82c:	add	w2, w19, w2
   1b830:	add	w19, w19, #0x1
   1b834:	ldr	x2, [x3, x2, lsl #3]
   1b838:	bl	1b4f8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1b83c:	tst	w0, #0xff
   1b840:	b.ne	1b810 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x150>  // b.any
   1b844:	b	1b7a4 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xe4>
   1b848:	ldr	x2, [x21, #24]
   1b84c:	mov	w0, #0x14                  	// #20
   1b850:	ldr	x1, [x21, #64]
   1b854:	add	w25, w25, #0x1
   1b858:	umaddl	x0, w24, w0, x2
   1b85c:	cbz	x1, 1b8c0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x200>
   1b860:	mov	w2, #0x18                  	// #24
   1b864:	umull	x24, w24, w2
   1b868:	ldr	w1, [x1, x24]
   1b86c:	ldr	w2, [x0, #4]
   1b870:	mov	w0, #0x1                   	// #1
   1b874:	add	w1, w1, w2
   1b878:	cmp	w1, w25
   1b87c:	b.ne	1b7a8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xe8>  // b.any
   1b880:	ldr	x1, [x21, #104]
   1b884:	add	x20, x1, x20
   1b888:	mov	w1, #0x1                   	// #1
   1b88c:	stlrb	w1, [x20]
   1b890:	ldp	x19, x20, [sp, #16]
   1b894:	ldp	x21, x22, [sp, #32]
   1b898:	ldp	x23, x24, [sp, #48]
   1b89c:	ldp	x27, x28, [sp, #80]
   1b8a0:	ldr	x25, [sp, #64]
   1b8a4:	ldp	x29, x30, [sp], #96
   1b8a8:	ret
   1b8ac:	nop
   1b8b0:	ldr	x1, [x21, #24]
   1b8b4:	mov	w0, #0x14                  	// #20
   1b8b8:	add	w25, w25, #0x1
   1b8bc:	umaddl	x0, w24, w0, x1
   1b8c0:	ldr	w1, [x0]
   1b8c4:	b	1b86c <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1ac>
   1b8c8:	ldr	x2, [x21, #24]
   1b8cc:	mov	w0, #0x14                  	// #20
   1b8d0:	add	w25, w25, #0x1
   1b8d4:	umaddl	x0, w24, w0, x2
   1b8d8:	b	1b860 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1a0>
   1b8dc:	nop
000000000001b8e0 <simpler::hbg::prg::Executor::software(unsigned int)>:
   1b8e0:	stp	x29, x30, [sp, #-176]!
   1b8e4:	mov	x29, sp
   1b8e8:	stp	x19, x20, [sp, #16]
   1b8ec:	mov	x19, x0
   1b8f0:	add	x0, x29, #0xa8
   1b8f4:	stp	x21, x22, [sp, #32]
   1b8f8:	str	w1, [x29, #152]
   1b8fc:	ubfiz	x1, x1, #7, #32
   1b900:	str	x0, [x29, #144]
   1b904:	add	x0, x1, #0x770
   1b908:	str	x1, [x29, #104]
   1b90c:	add	x0, x19, x0
   1b910:	add	x1, x19, x1
   1b914:	stp	x26, x27, [sp, #72]
   1b918:	stp	x0, x1, [x29, #128]
   1b91c:	str	x28, [sp, #88]
   1b920:	ldr	x0, [x29, #128]
   1b924:	ldr	w0, [x0]
   1b928:	cmn	w0, #0x1
   1b92c:	b.eq	1bbb0 <simpler::hbg::prg::Executor::software(unsigned int)+0x2d0>  // b.none
   1b930:	mov	w1, #0x18                  	// #24
   1b934:	ldr	x2, [x19, #144]
   1b938:	ldr	x4, [x29, #136]
   1b93c:	umull	x0, w0, w1
   1b940:	add	x3, x2, x0
   1b944:	ldr	w1, [x3, #8]
   1b948:	str	w1, [x4, #1904]
   1b94c:	cmn	w1, #0x1
   1b950:	b.ne	1b958 <simpler::hbg::prg::Executor::software(unsigned int)+0x78>  // b.any
   1b954:	str	w1, [x4, #1908]
   1b958:	ldr	w4, [x3, #4]
   1b95c:	mov	w1, #0x24                  	// #36
   1b960:	ldr	x5, [x2, x0]
   1b964:	ldr	w20, [x2, x0]
   1b968:	ldr	x3, [x19, #32]
   1b96c:	umull	x0, w4, w1
   1b970:	str	x5, [x29, #112]
   1b974:	str	w4, [x29, #120]
   1b978:	add	x28, x3, x0
   1b97c:	ldrb	w1, [x28, #32]
   1b980:	cbnz	w1, 1b9d0 <simpler::hbg::prg::Executor::software(unsigned int)+0xf0>
   1b984:	ldr	w1, [x28, #12]
   1b988:	bfxil	x27, x20, #0, #32
   1b98c:	ldr	w0, [x3, x0]
   1b990:	cbnz	w1, 1b99c <simpler::hbg::prg::Executor::software(unsigned int)+0xbc>
   1b994:	ldr	x1, [x19, #48]
   1b998:	ldr	w0, [x1, w0, uxtw #2]
   1b99c:	ldr	w1, [x29, #152]
   1b9a0:	bfi	x27, x0, #32, #32
   1b9a4:	mov	x2, x27
   1b9a8:	mov	x0, x19
   1b9ac:	bl	1b6c0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1b9b0:	ands	w0, w0, #0xff
   1b9b4:	b.ne	1b920 <simpler::hbg::prg::Executor::software(unsigned int)+0x40>  // b.any
   1b9b8:	ldp	x19, x20, [sp, #16]
   1b9bc:	ldp	x21, x22, [sp, #32]
   1b9c0:	ldp	x26, x27, [sp, #72]
   1b9c4:	ldr	x28, [sp, #88]
   1b9c8:	ldp	x29, x30, [sp], #176
   1b9cc:	ret
   1b9d0:	dsb	ld
   1b9d4:	ldr	w0, [x28, #24]
   1b9d8:	cmp	w0, #0x3f
   1b9dc:	b.ls	1bbd0 <simpler::hbg::prg::Executor::software(unsigned int)+0x2f0>  // b.plast
   1b9e0:	ldr	x1, [x29, #104]
   1b9e4:	mov	x21, #0xffffffffffffffff    	// #-1
   1b9e8:	stp	x23, x24, [x29, #48]
   1b9ec:	add	x22, x19, x1
   1b9f0:	ldr	w1, [x22, #1944]
   1b9f4:	str	x25, [x29, #64]
   1b9f8:	add	w0, w1, w0
   1b9fc:	str	w0, [x22, #1944]
   1ba00:	mov	w25, #0x0                   	// #0
   1ba04:	b	1ba40 <simpler::hbg::prg::Executor::software(unsigned int)+0x160>
   1ba08:	ldr	x1, [x19, #48]
   1ba0c:	add	w0, w25, w2
   1ba10:	ldr	w0, [x1, x0, lsl #2]
   1ba14:	bfi	x26, x0, #32, #32
   1ba18:	mov	x0, x19
   1ba1c:	mov	x1, x26
   1ba20:	bl	1aac8 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1ba24:	add	x24, x0, #0xc0
   1ba28:	ldrb	w23, [x24, #17]
   1ba2c:	cbnz	w23, 1ba84 <simpler::hbg::prg::Executor::software(unsigned int)+0x1a4>
   1ba30:	ldr	w0, [x28, #24]
   1ba34:	add	w25, w25, #0x1
   1ba38:	cmp	w0, w25
   1ba3c:	b.ls	1bb78 <simpler::hbg::prg::Executor::software(unsigned int)+0x298>  // b.plast
   1ba40:	ldr	w0, [x28, #12]
   1ba44:	bfxil	x26, x20, #0, #32
   1ba48:	ldr	w2, [x28]
   1ba4c:	cbz	w0, 1ba08 <simpler::hbg::prg::Executor::software(unsigned int)+0x128>
   1ba50:	udiv	w1, w25, w0
   1ba54:	ldp	w6, w7, [x28, #4]
   1ba58:	msub	w0, w1, w0, w25
   1ba5c:	mul	w0, w0, w7
   1ba60:	madd	w0, w1, w6, w0
   1ba64:	add	w0, w0, w2
   1ba68:	bfi	x26, x0, #32, #32
   1ba6c:	mov	x0, x19
   1ba70:	mov	x1, x26
   1ba74:	bl	1aac8 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1ba78:	add	x24, x0, #0xc0
   1ba7c:	ldrb	w23, [x24, #17]
   1ba80:	cbz	w23, 1ba30 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>
   1ba84:	ldrb	w8, [x24, #16]
   1ba88:	ldr	x1, [x0, #192]
   1ba8c:	ldr	x0, [x29, #144]
   1ba90:	and	x2, x8, #0xff
   1ba94:	str	w8, [x29, #156]
   1ba98:	str	xzr, [x29, #168]
   1ba9c:	bl	8e50 <memcpy@plt>
   1baa0:	ldr	w8, [x29, #156]
   1baa4:	lsl	w8, w8, #3
   1baa8:	cmp	w8, #0x3f
   1baac:	b.hi	1bac8 <simpler::hbg::prg::Executor::software(unsigned int)+0x1e8>  // b.pmore
   1bab0:	ldr	x0, [x29, #168]
   1bab4:	mov	w1, #0x40                  	// #64
   1bab8:	sub	w8, w1, w8
   1babc:	lsl	x0, x0, x8
   1bac0:	asr	x8, x0, x8
   1bac4:	str	x8, [x29, #168]
   1bac8:	cmp	w23, #0x3
   1bacc:	b.eq	1bc00 <simpler::hbg::prg::Executor::software(unsigned int)+0x320>  // b.none
   1bad0:	b.ls	1bb50 <simpler::hbg::prg::Executor::software(unsigned int)+0x270>  // b.plast
   1bad4:	cmp	w23, #0x5
   1bad8:	b.eq	1bc48 <simpler::hbg::prg::Executor::software(unsigned int)+0x368>  // b.none
   1badc:	b.cc	1bc30 <simpler::hbg::prg::Executor::software(unsigned int)+0x350>  // b.lo, b.ul, b.last
   1bae0:	cmp	w23, #0x6
   1bae4:	b.ne	1ba30 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1bae8:	ldr	x0, [x29, #168]
   1baec:	ldr	x1, [x24, #8]
   1baf0:	cmp	x1, x0
   1baf4:	cset	w0, ge	// ge = tcont
   1baf8:	cbnz	w0, 1ba30 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>
   1bafc:	mov	x1, #0x1                   	// #1
   1bb00:	ldr	w0, [x22, #1940]
   1bb04:	lsl	x1, x1, x25
   1bb08:	bic	x21, x21, x1
   1bb0c:	ldr	w1, [x29, #152]
   1bb10:	add	w0, w0, #0x1
   1bb14:	str	w0, [x22, #1940]
   1bb18:	mov	x2, x26
   1bb1c:	mov	x0, x19
   1bb20:	bl	1b6c0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1bb24:	ands	w0, w0, #0xff
   1bb28:	b.ne	1ba30 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1bb2c:	ldp	x23, x24, [x29, #48]
   1bb30:	ldr	x25, [x29, #64]
   1bb34:	ldp	x19, x20, [sp, #16]
   1bb38:	ldp	x21, x22, [sp, #32]
   1bb3c:	ldp	x26, x27, [sp, #72]
   1bb40:	ldr	x28, [sp, #88]
   1bb44:	ldp	x29, x30, [sp], #176
   1bb48:	ret
   1bb4c:	nop
   1bb50:	cmp	w23, #0x1
   1bb54:	b.eq	1bc18 <simpler::hbg::prg::Executor::software(unsigned int)+0x338>  // b.none
   1bb58:	cmp	w23, #0x2
   1bb5c:	b.ne	1ba30 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1bb60:	ldr	x0, [x29, #168]
   1bb64:	ldr	x1, [x24, #8]
   1bb68:	cmp	x1, x0
   1bb6c:	cset	w0, ne	// ne = any
   1bb70:	b	1baf8 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1bb74:	nop
   1bb78:	ldp	x23, x24, [x29, #48]
   1bb7c:	ldr	x25, [x29, #64]
   1bb80:	cbz	x21, 1b920 <simpler::hbg::prg::Executor::software(unsigned int)+0x40>
   1bb84:	ldp	x2, x4, [x29, #112]
   1bb88:	mov	x0, x19
   1bb8c:	ldr	w1, [x29, #152]
   1bb90:	mov	x3, x21
   1bb94:	bfxil	x2, x20, #0, #32
   1bb98:	bfi	x2, x4, #32, #32
   1bb9c:	bl	1b218 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>
   1bba0:	ldr	x0, [x29, #128]
   1bba4:	ldr	w0, [x0]
   1bba8:	cmn	w0, #0x1
   1bbac:	b.ne	1b930 <simpler::hbg::prg::Executor::software(unsigned int)+0x50>  // b.any
   1bbb0:	ldp	x19, x20, [sp, #16]
   1bbb4:	mov	w0, #0x1                   	// #1
   1bbb8:	ldp	x21, x22, [sp, #32]
   1bbbc:	ldp	x26, x27, [sp, #72]
   1bbc0:	ldr	x28, [sp, #88]
   1bbc4:	ldp	x29, x30, [sp], #176
   1bbc8:	ret
   1bbcc:	nop
   1bbd0:	ldr	x1, [x29, #104]
   1bbd4:	mov	x21, #0x1                   	// #1
   1bbd8:	lsl	x21, x21, x0
   1bbdc:	sub	x21, x21, #0x1
   1bbe0:	add	x22, x19, x1
   1bbe4:	ldr	w1, [x22, #1944]
   1bbe8:	add	w1, w1, w0
   1bbec:	str	w1, [x22, #1944]
   1bbf0:	cbz	w0, 1bb80 <simpler::hbg::prg::Executor::software(unsigned int)+0x2a0>
   1bbf4:	stp	x23, x24, [x29, #48]
   1bbf8:	str	x25, [x29, #64]
   1bbfc:	b	1ba00 <simpler::hbg::prg::Executor::software(unsigned int)+0x120>
   1bc00:	ldr	x0, [x29, #168]
   1bc04:	ldr	x1, [x24, #8]
   1bc08:	cmp	x1, x0
   1bc0c:	cset	w0, lt	// lt = tstop
   1bc10:	b	1baf8 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1bc14:	nop
   1bc18:	ldr	x0, [x29, #168]
   1bc1c:	ldr	x1, [x24, #8]
   1bc20:	cmp	x1, x0
   1bc24:	cset	w0, eq	// eq = none
   1bc28:	b	1baf8 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1bc2c:	nop
   1bc30:	ldr	x0, [x29, #168]
   1bc34:	ldr	x1, [x24, #8]
   1bc38:	cmp	x1, x0
   1bc3c:	cset	w0, gt
   1bc40:	b	1baf8 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1bc44:	nop
   1bc48:	ldr	x0, [x29, #168]
   1bc4c:	ldr	x1, [x24, #8]
   1bc50:	cmp	x1, x0
   1bc54:	cset	w0, le
   1bc58:	b	1baf8 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1bc5c:	nop
000000000001bc60 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)>:
   1bc60:	ldr	x4, [x0, #8]
   1bc64:	ldur	x3, [x2, #-64]
   1bc68:	ldr	w4, [x4, #44]
   1bc6c:	lsr	x5, x3, #62
   1bc70:	cbnz	x5, 1bcb0 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x50>
   1bc74:	mov	w5, w3
   1bc78:	cmp	w3, w4
   1bc7c:	b.cs	1bca8 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.hs, b.nlast
   1bc80:	ldr	x7, [x0, #24]
   1bc84:	and	x6, x3, #0xffffffff
   1bc88:	add	x4, x6, x6, lsl #2
   1bc8c:	mov	w3, #0x0                   	// #0
   1bc90:	add	x4, x7, x4, lsl #2
   1bc94:	ldr	w7, [x4, #4]
   1bc98:	ldr	w8, [x4, #16]
   1bc9c:	sub	w7, w7, w8
   1bca0:	cmp	w7, w3
   1bca4:	b.hi	1bce0 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x80>  // b.pmore
   1bca8:	mov	w0, #0x0                   	// #0
   1bcac:	ret
   1bcb0:	ubfx	x5, x3, #32, #20
   1bcb4:	cmp	w5, w4
   1bcb8:	b.cs	1bca8 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.hs, b.nlast
   1bcbc:	ldr	x7, [x0, #24]
   1bcc0:	mov	w4, #0x14                  	// #20
   1bcc4:	mov	w6, w5
   1bcc8:	umaddl	x4, w5, w4, x7
   1bccc:	ldr	w7, [x4, #4]
   1bcd0:	ldr	w8, [x4, #16]
   1bcd4:	sub	w7, w7, w8
   1bcd8:	cmp	w7, w3
   1bcdc:	b.ls	1bca8 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.plast
   1bce0:	stp	x29, x30, [sp, #-48]!
   1bce4:	mov	x29, sp
   1bce8:	ldr	x7, [x0, #64]
   1bcec:	stp	x21, x22, [sp, #32]
   1bcf0:	mov	x22, #0x0                   	// #0
   1bcf4:	stp	x19, x20, [sp, #16]
   1bcf8:	bfxil	x22, x5, #0, #32
   1bcfc:	cbz	x7, 1bd90 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x130>
   1bd00:	add	x6, x6, x6, lsl #1
   1bd04:	lsl	x6, x6, #3
   1bd08:	ldr	w4, [x7, x6]
   1bd0c:	add	w3, w4, w3
   1bd10:	mov	x20, x2
   1bd14:	mov	w21, w1
   1bd18:	mov	x19, x0
   1bd1c:	bfi	x22, x3, #32, #32
   1bd20:	mov	x1, x22
   1bd24:	bl	1aac8 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1bd28:	cmp	x20, x0
   1bd2c:	b.eq	1bd48 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xe8>  // b.none
   1bd30:	mov	w0, #0x0                   	// #0
   1bd34:	ldp	x19, x20, [sp, #16]
   1bd38:	ldp	x21, x22, [sp, #32]
   1bd3c:	ldp	x29, x30, [sp], #48
   1bd40:	ret
   1bd44:	nop
   1bd48:	mov	x2, x22
   1bd4c:	mov	w1, w21
   1bd50:	mov	x0, x19
   1bd54:	bl	1b6c0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1bd58:	ands	w0, w0, #0xff
   1bd5c:	b.eq	1bd30 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xd0>  // b.none
   1bd60:	ubfiz	x1, x21, #7, #32
   1bd64:	add	x1, x1, #0x770
   1bd68:	ldr	w1, [x19, x1]
   1bd6c:	cmn	w1, #0x1
   1bd70:	b.eq	1bd34 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xd4>  // b.none
   1bd74:	mov	w1, w21
   1bd78:	mov	x0, x19
   1bd7c:	ldp	x21, x22, [sp, #32]
   1bd80:	ldp	x19, x20, [sp, #16]
   1bd84:	ldp	x29, x30, [sp], #48
   1bd88:	b	1b8e0 <simpler::hbg::prg::Executor::software(unsigned int)>
   1bd8c:	nop
   1bd90:	ldr	w4, [x4]
   1bd94:	b	1bd0c <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xac>
000000000001bd98 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)::{lambda(void*, ChipTaskSlotState&)#1}::_FUN(void*, ChipTaskSlotState&)>:
   1bd98:	dsb	ld
   1bd9c:	ldr	w3, [x0, #160]
   1bda0:	mov	x2, x1
   1bda4:	sub	w1, w3, #0x1
   1bda8:	b	1bc60 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)>
   1bdac:	nop
000000000001bdb0 <simpler::hbg::prg::Executor::advance()>:
   1bdb0:	ldrb	w6, [x0, #1764]
   1bdb4:	cbz	w6, 1be78 <simpler::hbg::prg::Executor::advance()+0xc8>
   1bdb8:	ldr	x3, [x0, #8]
   1bdbc:	ldr	w1, [x3, #12]
   1bdc0:	cbz	w1, 1be48 <simpler::hbg::prg::Executor::advance()+0x98>
   1bdc4:	cmp	w6, #0x1
   1bdc8:	ldr	w5, [x0, #1760]
   1bdcc:	ldr	x4, [x0, #136]
   1bdd0:	b.eq	1be18 <simpler::hbg::prg::Executor::advance()+0x68>  // b.none
   1bdd4:	mov	w2, #0x0                   	// #0
   1bdd8:	b	1bdec <simpler::hbg::prg::Executor::advance()+0x3c>
   1bddc:	nop
   1bde0:	ldr	w1, [x3, #12]
   1bde4:	cmp	w1, w2
   1bde8:	b.ls	1be48 <simpler::hbg::prg::Executor::advance()+0x98>  // b.plast
   1bdec:	ubfiz	x1, x2, #6, #32
   1bdf0:	add	x1, x4, x1
   1bdf4:	add	x1, x1, #0x4
   1bdf8:	ldar	w1, [x1]
   1bdfc:	add	w2, w2, #0x1
   1be00:	cmp	w5, w1
   1be04:	b.eq	1bde0 <simpler::hbg::prg::Executor::advance()+0x30>  // b.none
   1be08:	mov	w1, #0x0                   	// #0
   1be0c:	mov	w0, w1
   1be10:	ret
   1be14:	nop
   1be18:	mov	w1, #0x0                   	// #0
   1be1c:	b	1be2c <simpler::hbg::prg::Executor::advance()+0x7c>
   1be20:	ldr	w2, [x3, #12]
   1be24:	cmp	w1, w2
   1be28:	b.cs	1be48 <simpler::hbg::prg::Executor::advance()+0x98>  // b.hs, b.nlast
   1be2c:	ubfiz	x2, x1, #6, #32
   1be30:	add	x2, x4, x2
   1be34:	ldar	w2, [x2]
   1be38:	add	w1, w1, #0x1
   1be3c:	cmp	w5, w2
   1be40:	b.eq	1be20 <simpler::hbg::prg::Executor::advance()+0x70>  // b.none
   1be44:	b	1be08 <simpler::hbg::prg::Executor::advance()+0x58>
   1be48:	cmp	w6, #0x1
   1be4c:	b.eq	1bf68 <simpler::hbg::prg::Executor::advance()+0x1b8>  // b.none
   1be50:	cmp	w6, #0x2
   1be54:	b.ne	1be08 <simpler::hbg::prg::Executor::advance()+0x58>  // b.any
   1be58:	strb	wzr, [x0, #1764]
   1be5c:	mov	w1, #0x1                   	// #1
   1be60:	cmp	w6, w1
   1be64:	b.ne	1be0c <simpler::hbg::prg::Executor::advance()+0x5c>  // b.any
   1be68:	add	x2, x0, #0x184
   1be6c:	ldr	w0, [x0, #1760]
   1be70:	stlr	w0, [x2]
   1be74:	b	1be0c <simpler::hbg::prg::Executor::advance()+0x5c>
   1be78:	add	x1, x0, #0x1c0
   1be7c:	ldr	x5, [x0, #144]
   1be80:	ldr	w2, [x1]
   1be84:	cmn	w2, #0x1
   1be88:	mov	w4, #0xffffffff            	// #-1
   1be8c:	b.eq	1bf60 <simpler::hbg::prg::Executor::advance()+0x1b0>  // b.none
   1be90:	ldaxr	w7, [x1]
   1be94:	stxr	w2, w4, [x1]
   1be98:	cbnz	w2, 1be90 <simpler::hbg::prg::Executor::advance()+0xe0>
   1be9c:	mov	w1, w7
   1bea0:	mov	w6, #0x18                  	// #24
   1bea4:	cmp	w7, w4
   1bea8:	b.ne	1beb4 <simpler::hbg::prg::Executor::advance()+0x104>  // b.any
   1beac:	b	1bf60 <simpler::hbg::prg::Executor::advance()+0x1b0>
   1beb0:	mov	w1, w3
   1beb4:	umaddl	x2, w1, w6, x5
   1beb8:	ldr	w3, [x2, #8]
   1bebc:	str	w4, [x2, #8]
   1bec0:	mov	w4, w1
   1bec4:	cmn	w3, #0x1
   1bec8:	b.ne	1beb0 <simpler::hbg::prg::Executor::advance()+0x100>  // b.any
   1becc:	ldr	w2, [x0, #1768]
   1bed0:	cmn	w2, #0x1
   1bed4:	b.eq	1bf58 <simpler::hbg::prg::Executor::advance()+0x1a8>  // b.none
   1bed8:	ldr	w2, [x0, #1772]
   1bedc:	umaddl	x5, w2, w6, x5
   1bee0:	str	w1, [x5, #8]
   1bee4:	ldr	w1, [x0, #1768]
   1bee8:	str	w7, [x0, #1772]
   1beec:	cmn	w1, #0x1
   1bef0:	b.eq	1be08 <simpler::hbg::prg::Executor::advance()+0x58>  // b.none
   1bef4:	ldrb	w2, [x0, #1764]
   1bef8:	cbnz	w2, 1be08 <simpler::hbg::prg::Executor::advance()+0x58>
   1befc:	ldr	w2, [x0, #1760]
   1bf00:	cmn	w2, #0x1
   1bf04:	b.eq	1be08 <simpler::hbg::prg::Executor::advance()+0x58>  // b.none
   1bf08:	mov	w5, #0x18                  	// #24
   1bf0c:	ldr	x4, [x0, #144]
   1bf10:	mov	w3, #0x1                   	// #1
   1bf14:	strb	w3, [x0, #1764]
   1bf18:	umull	x1, w1, w5
   1bf1c:	add	w2, w2, #0x1
   1bf20:	add	x3, x4, x1
   1bf24:	ldr	w3, [x3, #8]
   1bf28:	str	w3, [x0, #1768]
   1bf2c:	str	w2, [x0, #1760]
   1bf30:	cmn	w3, #0x1
   1bf34:	b.ne	1bf3c <simpler::hbg::prg::Executor::advance()+0x18c>  // b.any
   1bf38:	str	w3, [x0, #1772]
   1bf3c:	ldr	x3, [x4, x1]
   1bf40:	add	x1, x0, #0x180
   1bf44:	str	x3, [x0, #392]
   1bf48:	stlr	w2, [x1]
   1bf4c:	mov	w1, #0x1                   	// #1
   1bf50:	b	1be0c <simpler::hbg::prg::Executor::advance()+0x5c>
   1bf54:	nop
   1bf58:	str	w1, [x0, #1768]
   1bf5c:	b	1bee8 <simpler::hbg::prg::Executor::advance()+0x138>
   1bf60:	ldr	w1, [x0, #1768]
   1bf64:	b	1beec <simpler::hbg::prg::Executor::advance()+0x13c>
   1bf68:	mov	w1, #0x2                   	// #2
   1bf6c:	strb	w1, [x0, #1764]
   1bf70:	b	1be5c <simpler::hbg::prg::Executor::advance()+0xac>
   1bf74:	nop
000000000001bf78 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)>:
   1bf78:	stp	x29, x30, [sp, #-176]!
   1bf7c:	mov	x29, sp
   1bf80:	ldr	x3, [x0]
   1bf84:	str	x25, [sp, #64]
   1bf88:	ldr	x4, [x3, #8]
   1bf8c:	ldr	x25, [x4, #16]
   1bf90:	cbz	x25, 1c3f4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x47c>
   1bf94:	str	x24, [x29, #56]
   1bf98:	str	x26, [x29, #72]
   1bf9c:	ldr	x26, [x3]
   1bfa0:	add	x24, x26, #0x680
   1bfa4:	add	x3, x24, #0x30, lsl #12
   1bfa8:	ldr	w3, [x3, #2056]
   1bfac:	cbz	w3, 1c3d8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x460>
   1bfb0:	stp	x21, x22, [x29, #32]
   1bfb4:	mov	w4, #0x1                   	// #1
   1bfb8:	adrp	x22, 1b000 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x108>
   1bfbc:	str	x0, [x29, #152]
   1bfc0:	stp	x19, x20, [x29, #16]
   1bfc4:	add	x0, x22, #0xd98
   1bfc8:	stp	x27, x28, [x29, #80]
   1bfcc:	str	x23, [x29, #48]
   1bfd0:	str	x1, [x29, #120]
   1bfd4:	str	w2, [x29, #168]
   1bfd8:	str	x0, [x29, #128]
   1bfdc:	str	d8, [x29, #96]
   1bfe0:	ldaxr	w0, [x24]
   1bfe4:	cmp	w0, #0x0
   1bfe8:	b.ne	1bff4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x7c>  // b.any
   1bfec:	stxr	w1, w4, [x24]
   1bff0:	cbnz	w1, 1bfe0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x68>
   1bff4:	b.ne	1c538 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5c0>  // b.any
   1bff8:	movi	v8.2s, #0x0
   1bffc:	add	x27, x25, #0x40
   1c000:	add	x28, x24, #0x30, lsl #12
   1c004:	mov	w22, w4
   1c008:	mov	w21, #0xc20                 	// #3104
   1c00c:	mov	x20, #0x10                  	// #16
   1c010:	str	wzr, [x29, #172]
   1c014:	ldr	x1, [x27]
   1c018:	ldr	x0, [x25]
   1c01c:	cmp	x1, x0
   1c020:	b.cc	1c190 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x218>  // b.lo, b.ul, b.last
   1c024:	add	x0, x24, #0x30, lsl #12
   1c028:	ldr	w0, [x0, #2056]
   1c02c:	subs	w28, w0, #0x1
   1c030:	b.mi	1c170 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1f8>  // b.first
   1c034:	mov	w0, #0xc20                 	// #3104
   1c038:	adrp	x23, 59000 <__FRAME_END__+0x102fc>
   1c03c:	mov	w25, #0x1                   	// #1
   1c040:	smull	x0, w28, w0
   1c044:	ldr	x22, [x23, #3912]
   1c048:	add	x1, x0, #0x69c
   1c04c:	add	x0, x0, #0x18
   1c050:	add	x21, x26, x1
   1c054:	add	x20, x24, x0
   1c058:	ldr	w1, [x21, #3068]
   1c05c:	cmp	w1, #0x0
   1c060:	b.le	1c148 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1d0>
   1c064:	ldr	x0, [x23, #3912]
   1c068:	mov	x8, x20
   1c06c:	mov	x26, x21
   1c070:	mov	x9, #0xffffffffffffffff    	// #-1
   1c074:	mov	w19, #0x0                   	// #0
   1c078:	str	x0, [x29, #144]
   1c07c:	ldrb	w0, [x26, #4]
   1c080:	cbnz	w0, 1c134 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1bc>
   1c084:	ldr	w0, [x26]
   1c088:	cbz	w0, 1c0e0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x168>
   1c08c:	cmp	w0, #0x1
   1c090:	b.ls	1c0f4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x17c>  // b.plast
   1c094:	mov	w3, #0x65                  	// #101
   1c098:	stlr	wzr, [x24]
   1c09c:	cbnz	w3, 1c328 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1c0a0:	ldr	x2, [x29, #152]
   1c0a4:	mov	w0, #0x1                   	// #1
   1c0a8:	ldr	w3, [x29, #172]
   1c0ac:	ldr	w1, [x2, #1784]
   1c0b0:	add	w23, w1, w3
   1c0b4:	str	w23, [x2, #1784]
   1c0b8:	ldp	x19, x20, [x29, #16]
   1c0bc:	ldp	x21, x22, [x29, #32]
   1c0c0:	ldp	x23, x24, [x29, #48]
   1c0c4:	ldp	x26, x27, [x29, #72]
   1c0c8:	ldr	x28, [x29, #88]
   1c0cc:	ldr	d8, [x29, #96]
   1c0d0:	ldr	x25, [sp, #64]
   1c0d4:	ldp	x29, x30, [sp], #176
   1c0d8:	ret
   1c0dc:	nop
   1c0e0:	ldur	x1, [x26, #12]
   1c0e4:	cbz	x1, 1c0f4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x17c>
   1c0e8:	and	x27, x1, #0xffffffffffffffc0
   1c0ec:	cmp	x27, x9
   1c0f0:	b.ne	1c380 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x408>  // b.any
   1c0f4:	ldr	x1, [x29, #144]
   1c0f8:	sbfiz	x0, x0, #4, #32
   1c0fc:	str	x9, [x29, #160]
   1c100:	ldr	x1, [x1, x0]
   1c104:	cbz	x1, 1c094 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x11c>
   1c108:	mov	x0, x8
   1c10c:	str	x8, [x29, #136]
   1c110:	blr	x1
   1c114:	and	w1, w0, #0xff
   1c118:	cmp	w1, #0x2
   1c11c:	ldr	x8, [x29, #136]
   1c120:	ldr	x9, [x29, #160]
   1c124:	b.eq	1c540 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5c8>  // b.none
   1c128:	cmp	w1, #0x1
   1c12c:	b.eq	1c500 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x588>  // b.none
   1c130:	ldr	w1, [x21, #3068]
   1c134:	add	w19, w19, #0x1
   1c138:	add	x26, x26, #0x30
   1c13c:	add	x8, x8, #0x30
   1c140:	cmp	w19, w1
   1c144:	b.lt	1c07c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x104>  // b.tstop
   1c148:	ldrb	w0, [x21, #3076]
   1c14c:	cbz	w0, 1c15c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1e4>
   1c150:	ldr	w0, [x21, #3072]
   1c154:	cmp	w0, #0x0
   1c158:	b.le	1c4a0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x528>
   1c15c:	sub	w28, w28, #0x1
   1c160:	sub	x21, x21, #0xc20
   1c164:	sub	x20, x20, #0xc20
   1c168:	cmn	w28, #0x1
   1c16c:	b.ne	1c058 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xe0>  // b.any
   1c170:	stlr	wzr, [x24]
   1c174:	ldr	x2, [x29, #152]
   1c178:	mov	w0, #0x1                   	// #1
   1c17c:	ldr	w3, [x29, #172]
   1c180:	ldr	w1, [x2, #1784]
   1c184:	add	w23, w1, w3
   1c188:	str	w23, [x2, #1784]
   1c18c:	b	1c0b8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x140>
   1c190:	and	x0, x1, #0xfff
   1c194:	add	x2, x0, #0x2
   1c198:	add	x2, x25, x2, lsl #6
   1c19c:	ldar	x3, [x2]
   1c1a0:	add	x1, x1, #0x1
   1c1a4:	cmp	x3, x1
   1c1a8:	b.ne	1c024 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xac>  // b.any
   1c1ac:	add	x0, x25, x0, lsl #6
   1c1b0:	ldr	x2, [x2, #8]
   1c1b4:	ldp	w11, w12, [x0, #160]
   1c1b8:	ldr	w9, [x0, #168]
   1c1bc:	ldp	x1, x10, [x0, #144]
   1c1c0:	ldr	w0, [x0, #172]
   1c1c4:	stlr	x3, [x27]
   1c1c8:	cbnz	w0, 1c2b8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x340>
   1c1cc:	ldr	w8, [x28, #2056]
   1c1d0:	cmp	w8, #0x0
   1c1d4:	b.le	1c220 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2a8>
   1c1d8:	ldr	x0, [x24, #16]
   1c1dc:	cmp	x2, x0
   1c1e0:	b.eq	1c508 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x590>  // b.none
   1c1e4:	mov	x3, #0x12b0                	// #4784
   1c1e8:	add	x0, x26, x3
   1c1ec:	mov	w3, #0x0                   	// #0
   1c1f0:	b	1c204 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x28c>
   1c1f4:	nop
   1c1f8:	ldr	x7, [x7]
   1c1fc:	cmp	x7, x2
   1c200:	b.eq	1c370 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3f8>  // b.none
   1c204:	add	x0, x0, #0xc20
   1c208:	add	w3, w3, #0x1
   1c20c:	sub	x7, x0, #0xc20
   1c210:	cmp	w3, w8
   1c214:	b.ne	1c1f8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x280>  // b.any
   1c218:	cmp	w8, #0x3f
   1c21c:	b.gt	1c520 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5a8>
   1c220:	sxtw	x7, w8
   1c224:	smull	x3, w8, w21
   1c228:	add	x0, x7, x7, lsl #1
   1c22c:	add	w8, w8, #0x1
   1c230:	add	x0, x7, x0, lsl #5
   1c234:	add	x7, x24, x3
   1c238:	str	w8, [x28, #2056]
   1c23c:	lsl	x0, x0, #5
   1c240:	add	x3, x3, #0x8
   1c244:	str	x2, [x7, #16]
   1c248:	add	x2, x24, x0
   1c24c:	add	x3, x24, x3
   1c250:	str	xzr, [x2, #8]
   1c254:	strb	wzr, [x2, #3104]
   1c258:	str	d8, [x2, #3096]
   1c25c:	ldr	w2, [x3, #3088]
   1c260:	cmp	w2, #0x3f
   1c264:	b.gt	1c514 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x59c>
   1c268:	sxtw	x0, w2
   1c26c:	mov	w8, #0x30                  	// #48
   1c270:	add	x0, x0, x0, lsl #1
   1c274:	add	w7, w2, #0x1
   1c278:	add	x0, x3, x0, lsl #4
   1c27c:	smaddl	x2, w2, w8, x3
   1c280:	str	w7, [x3, #3088]
   1c284:	cmp	w9, #0x0
   1c288:	str	x1, [x0, #40]
   1c28c:	csel	x1, x1, xzr, eq	// eq = none
   1c290:	strb	wzr, [x0, #24]
   1c294:	strb	wzr, [x0, #25]
   1c298:	stp	w12, w9, [x0, #16]
   1c29c:	str	x10, [x2, #48]
   1c2a0:	str	x1, [x0, #32]
   1c2a4:	str	w11, [x2, #56]
   1c2a8:	ldr	w0, [x3, #3092]
   1c2ac:	add	w0, w0, #0x1
   1c2b0:	str	w0, [x3, #3092]
   1c2b4:	b	1c014 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1c2b8:	cmp	w0, #0x1
   1c2bc:	b.ne	1c514 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x59c>  // b.any
   1c2c0:	ldr	w8, [x28, #2056]
   1c2c4:	cmp	w8, #0x0
   1c2c8:	b.le	1c308 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x390>
   1c2cc:	ldr	x0, [x24, #16]
   1c2d0:	cmp	x2, x0
   1c2d4:	b.eq	1c348 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3d0>  // b.none
   1c2d8:	mov	x0, #0x12b0                	// #4784
   1c2dc:	mov	w3, #0x0                   	// #0
   1c2e0:	add	x0, x26, x0
   1c2e4:	b	1c2f4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x37c>
   1c2e8:	ldr	x7, [x7]
   1c2ec:	cmp	x7, x2
   1c2f0:	b.eq	1c34c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3d4>  // b.none
   1c2f4:	add	x0, x0, #0xc20
   1c2f8:	add	w3, w3, #0x1
   1c2fc:	sub	x7, x0, #0xc20
   1c300:	cmp	w3, w8
   1c304:	b.ne	1c2e8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x370>  // b.any
   1c308:	cbz	x26, 1c428 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4b0>
   1c30c:	ldr	x2, [x29, #128]
   1c310:	ldr	x0, [x29, #152]
   1c314:	blr	x2
   1c318:	tst	w0, #0xff
   1c31c:	b.ne	1c490 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x518>  // b.any
   1c320:	stlr	wzr, [x24]
   1c324:	mov	w3, #0x65                  	// #101
   1c328:	ldr	x0, [x29, #152]
   1c32c:	ldr	w2, [x29, #168]
   1c330:	ldr	x1, [x29, #120]
   1c334:	ldr	x0, [x0]
   1c338:	bl	a100 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1c33c:	mov	w0, #0x0                   	// #0
   1c340:	b	1c0b8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x140>
   1c344:	nop
   1c348:	mov	w3, #0x0                   	// #0
   1c34c:	smaddl	x0, w3, w21, x26
   1c350:	ldr	x2, [x0, #1672]
   1c354:	cbz	x2, 1c420 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4a8>
   1c358:	sxtw	x3, w3
   1c35c:	add	x0, x3, x3, lsl #1
   1c360:	add	x3, x3, x0, lsl #5
   1c364:	add	x3, x24, x3, lsl #5
   1c368:	strb	w22, [x3, #3104]
   1c36c:	b	1c014 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1c370:	mov	x0, #0x8                   	// #8
   1c374:	smaddl	x3, w3, w21, x0
   1c378:	add	x3, x24, x3
   1c37c:	b	1c25c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2e4>
   1c380:	mov	x0, x27
   1c384:	str	x8, [x29, #160]
   1c388:	mov	x1, #0x4                   	// #4
   1c38c:	bl	ab60 <aicpu_cache_maintenance::invalidate_range_impl(void const*, unsigned long)>
   1c390:	ldrb	w0, [x26, #4]
   1c394:	ldr	x8, [x29, #160]
   1c398:	cbz	w0, 1c52c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5b4>
   1c39c:	ldrb	w0, [x26, #5]
   1c3a0:	strb	w25, [x26, #4]
   1c3a4:	cbz	w0, 1c408 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x490>
   1c3a8:	ldr	w0, [x21, #3072]
   1c3ac:	add	w19, w19, #0x1
   1c3b0:	ldr	w1, [x21, #3068]
   1c3b4:	mov	x9, x27
   1c3b8:	sub	w0, w0, #0x1
   1c3bc:	str	w0, [x21, #3072]
   1c3c0:	add	x26, x26, #0x30
   1c3c4:	add	x8, x8, #0x30
   1c3c8:	cmp	w19, w1
   1c3cc:	b.lt	1c07c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x104>  // b.tstop
   1c3d0:	b	1c148 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1d0>
   1c3d4:	nop
   1c3d8:	add	x3, x25, #0x40
   1c3dc:	ldar	x4, [x3]
   1c3e0:	ldar	x3, [x25]
   1c3e4:	cmp	x4, x3
   1c3e8:	b.cc	1bfb0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x38>  // b.lo, b.ul, b.last
   1c3ec:	ldr	x24, [x29, #56]
   1c3f0:	ldr	x26, [x29, #72]
   1c3f4:	ldr	x25, [sp, #64]
   1c3f8:	mov	w0, #0x1                   	// #1
   1c3fc:	ldp	x29, x30, [sp], #176
   1c400:	ret
   1c404:	nop
   1c408:	ldr	w0, [x26]
   1c40c:	cmp	w0, #0x1
   1c410:	b.ls	1c468 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4f0>  // b.plast
   1c414:	strb	w25, [x26, #5]
   1c418:	b	1c3a8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x430>
   1c41c:	nop
   1c420:	str	x1, [x0, #1672]
   1c424:	b	1c358 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3e0>
   1c428:	cmp	w8, #0x3f
   1c42c:	b.gt	1c520 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5a8>
   1c430:	sxtw	x3, w8
   1c434:	smaddl	x7, w8, w21, x20
   1c438:	add	x0, x3, x3, lsl #1
   1c43c:	add	w8, w8, #0x1
   1c440:	add	x0, x3, x0, lsl #5
   1c444:	str	w8, [x28, #2056]
   1c448:	lsl	x0, x0, #5
   1c44c:	add	x3, x24, x0
   1c450:	str	x2, [x24, x7]
   1c454:	str	x1, [x3, #8]
   1c458:	str	d8, [x3, #3096]
   1c45c:	strb	w22, [x3, #3104]
   1c460:	b	1c014 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1c464:	nop
   1c468:	add	x0, x22, w0, sxtw #4
   1c46c:	ldr	x1, [x0, #8]
   1c470:	cbz	x1, 1c414 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x49c>
   1c474:	mov	x0, x8
   1c478:	str	x8, [x29, #160]
   1c47c:	blr	x1
   1c480:	strb	w25, [x26, #5]
   1c484:	ldr	x8, [x29, #160]
   1c488:	b	1c3a8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x430>
   1c48c:	nop
   1c490:	ldr	w0, [x29, #172]
   1c494:	add	w0, w0, #0x1
   1c498:	str	w0, [x29, #172]
   1c49c:	b	1c014 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1c4a0:	ldur	x1, [x21, #-20]
   1c4a4:	ldr	x2, [x29, #128]
   1c4a8:	ldr	x0, [x29, #152]
   1c4ac:	blr	x2
   1c4b0:	tst	w0, #0xff
   1c4b4:	b.eq	1c320 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3a8>  // b.none
   1c4b8:	add	x0, x24, #0x30, lsl #12
   1c4bc:	ldr	w1, [x29, #172]
   1c4c0:	add	w1, w1, #0x1
   1c4c4:	str	w1, [x29, #172]
   1c4c8:	ldr	w0, [x0, #2056]
   1c4cc:	sub	w19, w0, #0x1
   1c4d0:	cmp	w19, w28
   1c4d4:	b.eq	1c4f0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x578>  // b.none
   1c4d8:	mov	w1, #0xc20                 	// #3104
   1c4dc:	mov	x2, #0xc19                 	// #3097
   1c4e0:	sub	x0, x20, #0x10
   1c4e4:	smaddl	x1, w19, w1, x24
   1c4e8:	add	x1, x1, #0x8
   1c4ec:	bl	8e50 <memcpy@plt>
   1c4f0:	add	x0, x24, #0x30, lsl #12
   1c4f4:	str	w19, [x0, #2056]
   1c4f8:	b	1c15c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1e4>
   1c4fc:	nop
   1c500:	mov	x27, x9
   1c504:	b	1c39c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x424>
   1c508:	mov	x3, #0x8                   	// #8
   1c50c:	add	x3, x24, x3
   1c510:	b	1c25c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2e4>
   1c514:	stlr	wzr, [x24]
   1c518:	mov	w3, #0x67                  	// #103
   1c51c:	b	1c328 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1c520:	stlr	wzr, [x24]
   1c524:	mov	w3, #0x66                  	// #102
   1c528:	b	1c328 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1c52c:	mov	x9, x27
   1c530:	ldr	w0, [x26]
   1c534:	b	1c08c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x114>
   1c538:	str	wzr, [x29, #172]
   1c53c:	b	1c174 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1fc>
   1c540:	lsr	x3, x0, #32
   1c544:	b	1c098 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x120>
000000000001c548 <simpler::hbg::prg::Executor::observe(unsigned long)>:
   1c548:	stp	x29, x30, [sp, #-112]!
   1c54c:	mov	x29, sp
   1c550:	stp	x19, x20, [sp, #16]
   1c554:	add	x20, x0, #0x6c0
   1c558:	stp	x23, x24, [sp, #48]
   1c55c:	mov	x24, x1
   1c560:	ldr	x1, [x0, #8]
   1c564:	stp	x27, x28, [sp, #80]
   1c568:	mov	x28, x0
   1c56c:	stp	x21, x22, [sp, #32]
   1c570:	stp	x25, x26, [sp, #64]
   1c574:	ldp	w19, w2, [x20, #48]
   1c578:	ldr	w21, [x0, #160]
   1c57c:	ldr	w27, [x1, #44]
   1c580:	cmp	w19, w2
   1c584:	ldr	x0, [x20, #80]
   1c588:	sub	w21, w21, #0x1
   1c58c:	str	x24, [x20, #80]
   1c590:	sub	x0, x24, x0
   1c594:	b.ls	1c798 <simpler::hbg::prg::Executor::observe(unsigned long)+0x250>  // b.plast
   1c598:	ldr	x2, [x20, #72]
   1c59c:	cmp	w27, w19
   1c5a0:	add	x0, x2, x0
   1c5a4:	str	x0, [x20, #72]
   1c5a8:	b.ls	1c7a0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x258>  // b.plast
   1c5ac:	str	xzr, [x29, #96]
   1c5b0:	str	wzr, [x29, #108]
   1c5b4:	mov	w2, w19
   1c5b8:	ldr	x5, [x28, #128]
   1c5bc:	lsl	x1, x2, #6
   1c5c0:	add	x0, x5, x1
   1c5c4:	add	x0, x0, #0x8
   1c5c8:	ldar	w0, [x0]
   1c5cc:	cbz	w0, 1c6c0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x178>
   1c5d0:	mov	w3, #0x14                  	// #20
   1c5d4:	ldr	x0, [x28, #24]
   1c5d8:	umull	x22, w19, w3
   1c5dc:	add	x0, x0, x22
   1c5e0:	ldr	w6, [x0, #16]
   1c5e4:	cbz	w6, 1c604 <simpler::hbg::prg::Executor::observe(unsigned long)+0xbc>
   1c5e8:	ldr	w3, [x29, #108]
   1c5ec:	ldr	x1, [x5, x1]
   1c5f0:	add	w3, w3, #0x1
   1c5f4:	str	w3, [x29, #108]
   1c5f8:	ldr	x3, [x29, #96]
   1c5fc:	add	x1, x3, x1
   1c600:	str	x1, [x29, #96]
   1c604:	ldr	w1, [x20, #48]
   1c608:	ldr	x5, [x28, #112]
   1c60c:	add	w1, w1, #0x1
   1c610:	str	w1, [x20, #48]
   1c614:	ldr	w2, [x5, x2, lsl #2]
   1c618:	cmn	w2, #0x1
   1c61c:	b.eq	1c9d8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x490>  // b.none
   1c620:	mov	w1, #0x18                  	// #24
   1c624:	umull	x23, w19, w1
   1c628:	b	1c644 <simpler::hbg::prg::Executor::observe(unsigned long)+0xfc>
   1c62c:	nop
   1c630:	cmn	w26, #0x1
   1c634:	b.eq	1c6b0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x168>  // b.none
   1c638:	ldr	x0, [x28, #24]
   1c63c:	mov	w2, w26
   1c640:	add	x0, x0, x22
   1c644:	ldr	x1, [x28, #64]
   1c648:	mov	w5, w2
   1c64c:	ldr	w0, [x0, #8]
   1c650:	ldr	x6, [x28, #120]
   1c654:	cbz	x1, 1c668 <simpler::hbg::prg::Executor::observe(unsigned long)+0x120>
   1c658:	add	x1, x1, x23
   1c65c:	ldr	w1, [x1, #4]
   1c660:	sub	w0, w0, w1
   1c664:	add	w5, w0, w2
   1c668:	bfxil	x25, x19, #0, #32
   1c66c:	ldr	w26, [x6, w5, uxtw #2]
   1c670:	mov	w1, w21
   1c674:	mov	x0, x28
   1c678:	bfi	x25, x2, #32, #32
   1c67c:	mov	x2, x25
   1c680:	bl	1b4f8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1c684:	tst	w0, #0xff
   1c688:	b.ne	1c630 <simpler::hbg::prg::Executor::observe(unsigned long)+0xe8>  // b.any
   1c68c:	ldp	x19, x20, [sp, #16]
   1c690:	mov	w0, #0x0                   	// #0
   1c694:	ldp	x21, x22, [sp, #32]
   1c698:	ldp	x23, x24, [sp, #48]
   1c69c:	ldp	x25, x26, [sp, #64]
   1c6a0:	ldp	x27, x28, [sp, #80]
   1c6a4:	ldp	x29, x30, [sp], #112
   1c6a8:	ret
   1c6ac:	nop
   1c6b0:	ldr	w19, [x20, #48]
   1c6b4:	str	x24, [x20, #88]
   1c6b8:	cmp	w27, w19
   1c6bc:	b.hi	1c5b4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x6c>  // b.pmore
   1c6c0:	ldr	x1, [x28, #8]
   1c6c4:	ubfiz	x0, x21, #7, #32
   1c6c8:	add	x0, x0, #0x770
   1c6cc:	ldrb	w1, [x1, #28]
   1c6d0:	cmp	w1, #0x1
   1c6d4:	b.eq	1c7bc <simpler::hbg::prg::Executor::observe(unsigned long)+0x274>  // b.none
   1c6d8:	ldr	w0, [x28, x0]
   1c6dc:	cmn	w0, #0x1
   1c6e0:	b.eq	1c6f8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1b0>  // b.none
   1c6e4:	mov	w1, w21
   1c6e8:	mov	x0, x28
   1c6ec:	bl	1b8e0 <simpler::hbg::prg::Executor::software(unsigned int)>
   1c6f0:	tst	w0, #0xff
   1c6f4:	b.eq	1c68c <simpler::hbg::prg::Executor::observe(unsigned long)+0x144>  // b.none
   1c6f8:	ldp	w1, w22, [x20, #48]
   1c6fc:	mov	w21, #0x14                  	// #20
   1c700:	mov	w0, w22
   1c704:	cmp	w22, w1
   1c708:	b.cc	1c738 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1f0>  // b.lo, b.ul, b.last
   1c70c:	b	1c8c0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x378>
   1c710:	ldr	x0, [x28]
   1c714:	ldr	x0, [x0]
   1c718:	ldr	x0, [x0]
   1c71c:	ldr	x0, [x0, #8]
   1c720:	add	x19, x0, w19, sxtw
   1c724:	mov	w0, #0x2                   	// #2
   1c728:	stlrb	w0, [x19]
   1c72c:	ldp	w1, w0, [x20, #48]
   1c730:	cmp	w0, w1
   1c734:	b.cs	1c89c <simpler::hbg::prg::Executor::observe(unsigned long)+0x354>  // b.hs, b.nlast
   1c738:	ldr	x1, [x28, #104]
   1c73c:	add	x0, x1, w0, uxtw
   1c740:	ldarb	w0, [x0]
   1c744:	tst	w0, #0xff
   1c748:	b.eq	1c898 <simpler::hbg::prg::Executor::observe(unsigned long)+0x350>  // b.none
   1c74c:	ldr	w19, [x20, #52]
   1c750:	ldr	x0, [x28, #24]
   1c754:	add	w1, w19, #0x1
   1c758:	umaddl	x0, w19, w21, x0
   1c75c:	ldr	w0, [x0, #16]
   1c760:	str	w1, [x20, #52]
   1c764:	cbz	w0, 1c710 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1c8>
   1c768:	mov	w1, w19
   1c76c:	mov	x0, x28
   1c770:	bl	1aaa8 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1c774:	ldrb	w2, [x0, #59]
   1c778:	ldr	x1, [x0, #32]
   1c77c:	cmp	w2, #0x2
   1c780:	b.eq	1c850 <simpler::hbg::prg::Executor::observe(unsigned long)+0x308>  // b.none
   1c784:	mov	x0, #0x4                   	// #4
   1c788:	str	wzr, [x0]
   1c78c:	mov	x0, #0x0                   	// #0
   1c790:	ldr	w0, [x0, #20]
   1c794:	brk	#0x3e8
   1c798:	cmp	w27, w19
   1c79c:	b.hi	1c840 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2f8>  // b.pmore
   1c7a0:	ldrb	w1, [x1, #28]
   1c7a4:	ubfiz	x0, x21, #7, #32
   1c7a8:	str	xzr, [x29, #96]
   1c7ac:	add	x0, x0, #0x770
   1c7b0:	str	wzr, [x29, #108]
   1c7b4:	cmp	w1, #0x1
   1c7b8:	b.ne	1c6d8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x190>  // b.any
   1c7bc:	add	x1, x28, #0x200
   1c7c0:	ldr	x6, [x28, #144]
   1c7c4:	ldr	w2, [x1]
   1c7c8:	cmn	w2, #0x1
   1c7cc:	b.eq	1c6d8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x190>  // b.none
   1c7d0:	mov	w5, #0xffffffff            	// #-1
   1c7d4:	ldaxr	w8, [x1]
   1c7d8:	stxr	w2, w5, [x1]
   1c7dc:	cbnz	w2, 1c7d4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x28c>
   1c7e0:	cmp	w8, w5
   1c7e4:	b.eq	1c6d8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x190>  // b.none
   1c7e8:	mov	w1, w8
   1c7ec:	mov	w7, #0x18                  	// #24
   1c7f0:	b	1c7fc <simpler::hbg::prg::Executor::observe(unsigned long)+0x2b4>
   1c7f4:	nop
   1c7f8:	mov	w1, w4
   1c7fc:	umaddl	x2, w1, w7, x6
   1c800:	ldr	w4, [x2, #8]
   1c804:	str	w5, [x2, #8]
   1c808:	mov	w5, w1
   1c80c:	cmn	w4, #0x1
   1c810:	b.ne	1c7f8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2b0>  // b.any
   1c814:	ldr	w2, [x28, x0]
   1c818:	cmn	w2, #0x1
   1c81c:	mov	w2, w21
   1c820:	add	x4, x28, x2, lsl #7
   1c824:	b.eq	1c9e0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x498>  // b.none
   1c828:	ldr	w4, [x4, #1908]
   1c82c:	umaddl	x6, w4, w7, x6
   1c830:	str	w1, [x6, #8]
   1c834:	add	x2, x28, x2, lsl #7
   1c838:	str	w8, [x2, #1908]
   1c83c:	b	1c6d8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x190>
   1c840:	ldr	x1, [x20, #64]
   1c844:	add	x0, x1, x0
   1c848:	str	x0, [x20, #64]
   1c84c:	b	1c5ac <simpler::hbg::prg::Executor::observe(unsigned long)+0x64>
   1c850:	add	x0, x1, #0x4
   1c854:	str	wzr, [x0]
   1c858:	add	x0, x1, #0x8
   1c85c:	ldr	w2, [x1, #20]
   1c860:	str	w2, [x0]
   1c864:	ldrb	w0, [x1]
   1c868:	and	w0, w0, #0xff
   1c86c:	and	w2, w0, #0xfffffff8
   1c870:	and	w0, w0, #0xff
   1c874:	orr	w2, w2, #0x2
   1c878:	ldxrb	w4, [x1]
   1c87c:	cmp	w4, w0
   1c880:	b.ne	1c88c <simpler::hbg::prg::Executor::observe(unsigned long)+0x344>  // b.any
   1c884:	stlxrb	w3, w2, [x1]
   1c888:	cmp	w3, #0x0
   1c88c:	and	w0, w4, #0xff
   1c890:	b.eq	1c710 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1c8>  // b.none
   1c894:	b	1c86c <simpler::hbg::prg::Executor::observe(unsigned long)+0x324>
   1c898:	ldr	w0, [x20, #52]
   1c89c:	cmp	w22, w0
   1c8a0:	b.eq	1c8c0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x378>  // b.none
   1c8a4:	ldr	w2, [x28, #164]
   1c8a8:	add	x1, x28, #0x100
   1c8ac:	str	x24, [x20, #88]
   1c8b0:	add	w0, w0, w2
   1c8b4:	cmp	w0, w27
   1c8b8:	csel	w0, w0, w27, ls	// ls = plast
   1c8bc:	stlr	w0, [x1]
   1c8c0:	ldr	w0, [x29, #108]
   1c8c4:	cbz	w0, 1c9b8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x470>
   1c8c8:	ldr	w1, [x28, #168]
   1c8cc:	cbz	w1, 1c9b8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x470>
   1c8d0:	ldr	x2, [x28, #8]
   1c8d4:	ldr	w0, [x28, #160]
   1c8d8:	ldr	w2, [x2, #136]
   1c8dc:	cmp	w2, w0
   1c8e0:	b.ls	1c9b8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x470>  // b.plast
   1c8e4:	add	x0, x28, #0x100
   1c8e8:	ldr	w6, [x0]
   1c8ec:	add	x0, x28, #0xc0
   1c8f0:	ldr	w4, [x0]
   1c8f4:	ldr	w26, [x29, #108]
   1c8f8:	ldp	w2, w5, [x20, #48]
   1c8fc:	ldr	x0, [x20, #72]
   1c900:	ldr	x3, [x29, #96]
   1c904:	sub	w5, w2, w5
   1c908:	ldr	w7, [x28, #172]
   1c90c:	cmp	w5, w7
   1c910:	udiv	x25, x3, x26
   1c914:	udiv	x26, x0, x26
   1c918:	b.cs	1c928 <simpler::hbg::prg::Executor::observe(unsigned long)+0x3e0>  // b.hs, b.nlast
   1c91c:	cmp	x25, x26
   1c920:	csel	x0, x25, x26, ls	// ls = plast
   1c924:	sub	x26, x26, x0
   1c928:	ldrb	w0, [x20, #29]
   1c92c:	cbz	w0, 1c950 <simpler::hbg::prg::Executor::observe(unsigned long)+0x408>
   1c930:	ldr	x5, [x28, #1728]
   1c934:	ldr	x0, [x20, #8]
   1c938:	eor	x7, x25, x5
   1c93c:	and	x25, x25, x5
   1c940:	eor	x5, x26, x0
   1c944:	and	x26, x26, x0
   1c948:	add	x25, x25, x7, lsr #1
   1c94c:	add	x26, x26, x5, lsr #1
   1c950:	str	x25, [x28, #1728]
   1c954:	cmp	w2, w4
   1c958:	mov	w0, #0x1                   	// #1
   1c95c:	csel	w4, w2, w4, cs	// cs = hs, nlast
   1c960:	strb	w0, [x20, #29]
   1c964:	cmp	w6, w4
   1c968:	strb	w0, [x20, #28]
   1c96c:	ccmp	x26, x25, #0x2, hi	// hi = pmore
   1c970:	str	x26, [x20, #8]
   1c974:	b.cc	1ca04 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4bc>  // b.lo, b.ul, b.last
   1c978:	cmp	w2, w6
   1c97c:	b.cc	1c9e8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4a0>  // b.lo, b.ul, b.last
   1c980:	ldr	w0, [x20, #24]
   1c984:	tbnz	w0, #31, 1ca4c <simpler::hbg::prg::Executor::observe(unsigned long)+0x504>
   1c988:	mov	w0, #0xffffffff            	// #-1
   1c98c:	str	w0, [x20, #24]
   1c990:	str	xzr, [x20, #72]
   1c994:	mov	w0, #0x0                   	// #0
   1c998:	cmp	w27, w2
   1c99c:	b.eq	1c9a4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x45c>  // b.none
   1c9a0:	ldr	w0, [x20, #20]
   1c9a4:	add	x3, x28, #0x140
   1c9a8:	ldr	w1, [x3]
   1c9ac:	cmp	w0, w1
   1c9b0:	b.eq	1c9b8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x470>  // b.none
   1c9b4:	stlr	w0, [x3]
   1c9b8:	ldp	x19, x20, [sp, #16]
   1c9bc:	mov	w0, #0x1                   	// #1
   1c9c0:	ldp	x21, x22, [sp, #32]
   1c9c4:	ldp	x23, x24, [sp, #48]
   1c9c8:	ldp	x25, x26, [sp, #64]
   1c9cc:	ldp	x27, x28, [sp, #80]
   1c9d0:	ldp	x29, x30, [sp], #112
   1c9d4:	ret
   1c9d8:	mov	w19, w1
   1c9dc:	b	1c6b4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x16c>
   1c9e0:	str	w1, [x4, #1904]
   1c9e4:	b	1c834 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2ec>
   1c9e8:	cmp	x26, x25
   1c9ec:	b.ls	1c9fc <simpler::hbg::prg::Executor::observe(unsigned long)+0x4b4>  // b.plast
   1c9f0:	sub	x25, x26, x25
   1c9f4:	cmp	x25, x26, lsr #2
   1c9f8:	b.hi	1c980 <simpler::hbg::prg::Executor::observe(unsigned long)+0x438>  // b.pmore
   1c9fc:	str	wzr, [x20, #24]
   1ca00:	b	1c990 <simpler::hbg::prg::Executor::observe(unsigned long)+0x448>
   1ca04:	sub	x0, x25, x26
   1ca08:	cmp	x0, x25, lsr #2
   1ca0c:	b.ls	1c978 <simpler::hbg::prg::Executor::observe(unsigned long)+0x430>  // b.plast
   1ca10:	ldr	w0, [x20, #24]
   1ca14:	cmp	w0, #0x0
   1ca18:	b.le	1ca78 <simpler::hbg::prg::Executor::observe(unsigned long)+0x530>
   1ca1c:	mov	w4, #0x2                   	// #2
   1ca20:	ldr	w0, [x20, #20]
   1ca24:	str	w4, [x20, #24]
   1ca28:	cmp	w1, w0
   1ca2c:	b.ls	1c9fc <simpler::hbg::prg::Executor::observe(unsigned long)+0x4b4>  // b.plast
   1ca30:	ldr	w1, [x20, #16]
   1ca34:	add	w0, w0, #0x1
   1ca38:	str	wzr, [x20, #24]
   1ca3c:	str	w0, [x20, #20]
   1ca40:	add	w0, w1, #0x1
   1ca44:	str	w0, [x20, #16]
   1ca48:	b	1c990 <simpler::hbg::prg::Executor::observe(unsigned long)+0x448>
   1ca4c:	ldr	w0, [x20, #20]
   1ca50:	mov	w1, #0xfffffffe            	// #-2
   1ca54:	str	w1, [x20, #24]
   1ca58:	cbz	w0, 1c9fc <simpler::hbg::prg::Executor::observe(unsigned long)+0x4b4>
   1ca5c:	ldr	w1, [x20, #16]
   1ca60:	sub	w0, w0, #0x1
   1ca64:	str	wzr, [x20, #24]
   1ca68:	str	w0, [x20, #20]
   1ca6c:	add	w0, w1, #0x1
   1ca70:	str	w0, [x20, #16]
   1ca74:	b	1c990 <simpler::hbg::prg::Executor::observe(unsigned long)+0x448>
   1ca78:	mov	w0, #0x1                   	// #1
   1ca7c:	str	w0, [x20, #24]
   1ca80:	b	1c990 <simpler::hbg::prg::Executor::observe(unsigned long)+0x448>
   1ca84:	nop
000000000001ca88 <simpler::hbg::prg::Executor::reconcile()>:
   1ca88:	sub	sp, sp, #0x90
   1ca8c:	stp	x29, x30, [sp, #64]
   1ca90:	add	x29, sp, #0x40
   1ca94:	ldr	w9, [x0, #160]
   1ca98:	ldr	x11, [x0, #8]
   1ca9c:	stp	x20, x21, [sp, #88]
   1caa0:	stp	x22, x23, [sp, #104]
   1caa4:	str	x24, [sp, #120]
   1caa8:	cbz	w9, 1ccf8 <simpler::hbg::prg::Executor::reconcile()+0x270>
   1caac:	ldr	w3, [x11, #12]
   1cab0:	cbnz	w3, 1cb48 <simpler::hbg::prg::Executor::reconcile()+0xc0>
   1cab4:	mov	w2, #0x0                   	// #0
   1cab8:	mov	w22, #0x0                   	// #0
   1cabc:	mov	w21, #0x0                   	// #0
   1cac0:	mov	w20, #0x0                   	// #0
   1cac4:	mov	w4, #0x0                   	// #0
   1cac8:	sub	w10, w9, #0x1
   1cacc:	mov	w23, #0x0                   	// #0
   1cad0:	mov	w1, w2
   1cad4:	cmp	w2, w10
   1cad8:	add	x5, x0, x1, lsl #7
   1cadc:	add	w2, w2, #0x1
   1cae0:	mov	x1, x5
   1cae4:	b.eq	1caf0 <simpler::hbg::prg::Executor::reconcile()+0x68>  // b.none
   1cae8:	ldr	w5, [x5, #1928]
   1caec:	add	w23, w23, w5
   1caf0:	add	x12, x1, #0x700
   1caf4:	ldr	w1, [x1, #1948]
   1caf8:	cmp	w9, w2
   1cafc:	add	w22, w22, w1
   1cb00:	ldp	w8, w7, [x12, #140]
   1cb04:	ldp	w6, w5, [x12, #148]
   1cb08:	add	w3, w3, w8
   1cb0c:	add	w4, w4, w7
   1cb10:	add	w20, w20, w6
   1cb14:	add	w21, w21, w5
   1cb18:	b.hi	1cad0 <simpler::hbg::prg::Executor::reconcile()+0x48>  // b.pmore
   1cb1c:	ldr	w24, [x11, #112]
   1cb20:	mov	w1, #0x0                   	// #0
   1cb24:	cmp	w24, w3
   1cb28:	b.eq	1ccc4 <simpler::hbg::prg::Executor::reconcile()+0x23c>  // b.none
   1cb2c:	mov	w0, w1
   1cb30:	ldr	x24, [sp, #120]
   1cb34:	ldp	x20, x21, [sp, #88]
   1cb38:	ldp	x22, x23, [sp, #104]
   1cb3c:	ldp	x29, x30, [sp, #64]
   1cb40:	add	sp, sp, #0x90
   1cb44:	ret
   1cb48:	add	x22, x0, #0x700
   1cb4c:	cmp	w3, w9
   1cb50:	csel	w2, w3, w9, ls	// ls = plast
   1cb54:	cmp	w2, #0x1
   1cb58:	ldp	w3, w4, [x22, #140]
   1cb5c:	ldp	w20, w21, [x22, #148]
   1cb60:	ldr	w22, [x0, #1948]
   1cb64:	b.eq	1cca8 <simpler::hbg::prg::Executor::reconcile()+0x220>  // b.none
   1cb68:	add	x18, x0, #0x800
   1cb6c:	ldr	w1, [x0, #2076]
   1cb70:	cmp	w2, #0x2
   1cb74:	add	w22, w22, w1
   1cb78:	ldp	w8, w7, [x18, #12]
   1cb7c:	ldp	w6, w5, [x18, #20]
   1cb80:	add	w3, w3, w8
   1cb84:	add	w4, w4, w7
   1cb88:	add	w20, w20, w6
   1cb8c:	add	w21, w21, w5
   1cb90:	b.eq	1cca8 <simpler::hbg::prg::Executor::reconcile()+0x220>  // b.none
   1cb94:	add	x17, x0, #0x800
   1cb98:	ldr	w1, [x0, #2204]
   1cb9c:	cmp	w2, #0x3
   1cba0:	add	w22, w22, w1
   1cba4:	ldp	w8, w7, [x17, #140]
   1cba8:	ldp	w6, w5, [x17, #148]
   1cbac:	add	w3, w3, w8
   1cbb0:	add	w4, w4, w7
   1cbb4:	add	w20, w20, w6
   1cbb8:	add	w21, w21, w5
   1cbbc:	b.eq	1cca8 <simpler::hbg::prg::Executor::reconcile()+0x220>  // b.none
   1cbc0:	add	x16, x0, #0x900
   1cbc4:	ldr	w1, [x0, #2332]
   1cbc8:	cmp	w2, #0x4
   1cbcc:	add	w22, w22, w1
   1cbd0:	ldp	w8, w7, [x16, #12]
   1cbd4:	ldp	w6, w5, [x16, #20]
   1cbd8:	add	w3, w3, w8
   1cbdc:	add	w4, w4, w7
   1cbe0:	add	w20, w20, w6
   1cbe4:	add	w21, w21, w5
   1cbe8:	b.eq	1cca8 <simpler::hbg::prg::Executor::reconcile()+0x220>  // b.none
   1cbec:	add	x15, x0, #0x900
   1cbf0:	ldr	w1, [x0, #2460]
   1cbf4:	cmp	w2, #0x5
   1cbf8:	add	w22, w22, w1
   1cbfc:	ldp	w8, w7, [x15, #140]
   1cc00:	ldp	w6, w5, [x15, #148]
   1cc04:	add	w3, w3, w8
   1cc08:	add	w4, w4, w7
   1cc0c:	add	w20, w20, w6
   1cc10:	add	w21, w21, w5
   1cc14:	b.eq	1cca8 <simpler::hbg::prg::Executor::reconcile()+0x220>  // b.none
   1cc18:	add	x14, x0, #0xa00
   1cc1c:	ldr	w1, [x0, #2588]
   1cc20:	cmp	w2, #0x6
   1cc24:	add	w22, w22, w1
   1cc28:	ldp	w8, w7, [x14, #12]
   1cc2c:	ldp	w6, w5, [x14, #20]
   1cc30:	add	w3, w3, w8
   1cc34:	add	w4, w4, w7
   1cc38:	add	w20, w20, w6
   1cc3c:	add	w21, w21, w5
   1cc40:	b.eq	1cca8 <simpler::hbg::prg::Executor::reconcile()+0x220>  // b.none
   1cc44:	add	x13, x0, #0xa00
   1cc48:	ldr	w1, [x0, #2716]
   1cc4c:	cmp	w2, #0x7
   1cc50:	add	w22, w22, w1
   1cc54:	ldp	w8, w7, [x13, #140]
   1cc58:	ldp	w6, w5, [x13, #148]
   1cc5c:	add	w3, w3, w8
   1cc60:	add	w4, w4, w7
   1cc64:	add	w20, w20, w6
   1cc68:	add	w21, w21, w5
   1cc6c:	b.eq	1cca8 <simpler::hbg::prg::Executor::reconcile()+0x220>  // b.none
   1cc70:	add	x1, x0, #0xb0c
   1cc74:	mov	w5, #0x7                   	// #7
   1cc78:	ldp	w12, w10, [x1]
   1cc7c:	add	w5, w5, #0x1
   1cc80:	ldp	w8, w7, [x1, #8]
   1cc84:	cmp	w5, w2
   1cc88:	ldr	w6, [x1, #16]
   1cc8c:	add	w3, w3, w12
   1cc90:	add	w4, w4, w10
   1cc94:	add	w20, w20, w8
   1cc98:	add	w21, w21, w7
   1cc9c:	add	w22, w22, w6
   1cca0:	add	x1, x1, #0x80
   1cca4:	b.ne	1cc78 <simpler::hbg::prg::Executor::reconcile()+0x1f0>  // b.any
   1cca8:	cmp	w9, w2
   1ccac:	b.hi	1cac8 <simpler::hbg::prg::Executor::reconcile()+0x40>  // b.pmore
   1ccb0:	mov	w23, #0x0                   	// #0
   1ccb4:	ldr	w24, [x11, #112]
   1ccb8:	mov	w1, #0x0                   	// #0
   1ccbc:	cmp	w24, w3
   1ccc0:	b.ne	1cb2c <simpler::hbg::prg::Executor::reconcile()+0xa4>  // b.any
   1ccc4:	str	x25, [x29, #64]
   1ccc8:	ldr	w25, [x11, #116]
   1cccc:	cmp	w25, w4
   1ccd0:	b.eq	1cd18 <simpler::hbg::prg::Executor::reconcile()+0x290>  // b.none
   1ccd4:	ldr	x25, [x29, #64]
   1ccd8:	mov	w0, w1
   1ccdc:	ldp	x20, x21, [sp, #88]
   1cce0:	ldp	x22, x23, [sp, #104]
   1cce4:	ldp	x29, x30, [sp, #64]
   1cce8:	ldr	x24, [sp, #120]
   1ccec:	add	sp, sp, #0x90
   1ccf0:	ret
   1ccf4:	nop
   1ccf8:	mov	w22, #0x0                   	// #0
   1ccfc:	mov	w21, #0x0                   	// #0
   1cd00:	mov	w20, #0x0                   	// #0
   1cd04:	mov	w4, #0x0                   	// #0
   1cd08:	mov	w3, #0x0                   	// #0
   1cd0c:	mov	w23, #0x0                   	// #0
   1cd10:	b	1ccb4 <simpler::hbg::prg::Executor::reconcile()+0x22c>
   1cd14:	nop
   1cd18:	str	x19, [x29, #16]
   1cd1c:	mov	x19, x0
   1cd20:	bl	15d28 <get_platform_phase_base>
   1cd24:	add	x1, x19, #0x6c0
   1cd28:	cbnz	x0, 1cd98 <simpler::hbg::prg::Executor::reconcile()+0x310>
   1cd2c:	ldr	w3, [x1, #16]
   1cd30:	ldp	w4, w0, [x1, #52]
   1cd34:	ldr	w7, [x1, #32]
   1cd38:	ldr	x6, [x1, #8]
   1cd3c:	ldr	x2, [x1, #64]
   1cd40:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1cd44:	ldr	x5, [x19, #1728]
   1cd48:	add	x1, x1, #0xb48
   1cd4c:	stp	x2, x5, [sp, #40]
   1cd50:	adrp	x2, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1cd54:	str	w0, [sp, #16]
   1cd58:	mov	w5, w24
   1cd5c:	str	w3, [sp, #32]
   1cd60:	adrp	x0, 40000 <aicpu_execute::__FUNCTION__+0x168>
   1cd64:	str	x6, [sp, #56]
   1cd68:	mov	w3, #0x10f                 	// #271
   1cd6c:	str	w21, [sp]
   1cd70:	mov	w6, w25
   1cd74:	str	w20, [sp, #8]
   1cd78:	add	x2, x2, #0xb32
   1cd7c:	str	w22, [sp, #24]
   1cd80:	add	x0, x0, #0x9b8
   1cd84:	bl	17a88 <unified_log_info>
   1cd88:	ldr	x19, [x29, #16]
   1cd8c:	mov	w1, #0x1                   	// #1
   1cd90:	ldr	x25, [x29, #64]
   1cd94:	b	1cb2c <simpler::hbg::prg::Executor::reconcile()+0xa4>
   1cd98:	mov	w2, #0xffff                	// #65535
   1cd9c:	ldr	w3, [x19, #1744]
   1cda0:	cmp	w23, w2
   1cda4:	csel	w23, w23, w2, ls	// ls = plast
   1cda8:	cmp	w20, w2
   1cdac:	csel	w4, w20, w2, ls	// ls = plast
   1cdb0:	cmp	w3, w2
   1cdb4:	csel	w2, w3, w2, ls	// ls = plast
   1cdb8:	strh	w23, [x0, #10]
   1cdbc:	strh	w4, [x0, #12]
   1cdc0:	strh	w2, [x0, #14]
   1cdc4:	b	1cd30 <simpler::hbg::prg::Executor::reconcile()+0x2a8>
000000000001cdc8 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)>:
   1cdc8:	stp	x29, x30, [sp, #-128]!
   1cdcc:	mov	x29, sp
   1cdd0:	stp	x19, x20, [sp, #16]
   1cdd4:	mov	x19, x0
   1cdd8:	ldp	w20, w0, [x1, #176]
   1cddc:	stp	x21, x22, [sp, #32]
   1cde0:	stp	x23, x24, [sp, #48]
   1cde4:	mov	x22, x1
   1cde8:	str	x25, [sp, #64]
   1cdec:	cmp	w0, #0x0
   1cdf0:	mov	w23, w2
   1cdf4:	ccmp	w20, #0x0, #0x4, ne	// ne = any
   1cdf8:	b.eq	1ce0c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x44>  // b.none
   1cdfc:	cmp	w0, #0x2
   1ce00:	b.eq	1d014 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x24c>  // b.none
   1ce04:	cmp	w0, #0x1
   1ce08:	b.eq	1d020 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x258>  // b.none
   1ce0c:	mov	w20, #0x0                   	// #0
   1ce10:	mov	x0, #0x0                   	// #0
   1ce14:	str	x0, [x29, #88]
   1ce18:	str	w20, [x29, #96]
   1ce1c:	bl	d7b0 <get_scheduler_timeout_ms>
   1ce20:	cmp	w0, #0x0
   1ce24:	b.le	1d008 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x240>
   1ce28:	mov	w24, #0xf080                	// #61568
   1ce2c:	mov	x1, #0xf7cf                	// #63439
   1ce30:	movk	w24, #0x2fa, lsl #16
   1ce34:	movk	x1, #0xe353, lsl #16
   1ce38:	movk	x1, #0x9ba5, lsl #32
   1ce3c:	smull	x24, w0, w24
   1ce40:	movk	x1, #0x20c4, lsl #48
   1ce44:	lsr	x24, x24, #3
   1ce48:	umulh	x24, x24, x1
   1ce4c:	lsr	x24, x24, #4
   1ce50:	add	x21, x19, #0x6c0
   1ce54:	add	x25, x29, #0x58
   1ce58:	bl	bae0 <get_sys_cnt_aicpu()>
   1ce5c:	stp	x0, x0, [x21, #80]
   1ce60:	ldr	x0, [x19]
   1ce64:	b	1ce9c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0xd4>
   1ce68:	ldr	w0, [x0, #44]
   1ce6c:	ldr	w1, [x21, #52]
   1ce70:	str	x20, [x21, #88]
   1ce74:	cmp	w1, w0
   1ce78:	b.eq	1cfc0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1f8>  // b.none
   1ce7c:	ldr	x0, [x19]
   1ce80:	ldr	x1, [x0]
   1ce84:	ldr	x1, [x1]
   1ce88:	add	x1, x1, #0x44
   1ce8c:	ldar	w1, [x1]
   1ce90:	cbnz	w1, 1d084 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x2bc>
   1ce94:	ldrb	w1, [x21, #36]
   1ce98:	cbz	w1, 1cff0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x228>
   1ce9c:	add	x0, x0, #0x5f, lsl #12
   1cea0:	add	x0, x0, #0xdcc
   1cea4:	ldarb	w0, [x0]
   1cea8:	tst	w0, #0xff
   1ceac:	b.ne	1cfd0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x208>  // b.any
   1ceb0:	bl	bae0 <get_sys_cnt_aicpu()>
   1ceb4:	mov	x20, x0
   1ceb8:	mov	w2, w23
   1cebc:	mov	x1, x22
   1cec0:	mov	x0, x19
   1cec4:	bl	1bf78 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)>
   1cec8:	tst	w0, #0xff
   1cecc:	b.eq	1d068 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x2a0>  // b.none
   1ced0:	mov	x1, x20
   1ced4:	mov	x0, x19
   1ced8:	bl	1c548 <simpler::hbg::prg::Executor::observe(unsigned long)>
   1cedc:	tst	w0, #0xff
   1cee0:	b.eq	1d068 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x2a0>  // b.none
   1cee4:	mov	x0, x19
   1cee8:	bl	1bdb0 <simpler::hbg::prg::Executor::advance()>
   1ceec:	tst	w0, #0xff
   1cef0:	ldr	x0, [x19, #8]
   1cef4:	b.ne	1ce68 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0xa0>  // b.any
   1cef8:	ldr	w0, [x0, #44]
   1cefc:	ldr	w5, [x21, #52]
   1cf00:	cmp	w5, w0
   1cf04:	b.eq	1cf60 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x198>  // b.none
   1cf08:	ldr	x0, [x21, #88]
   1cf0c:	sub	x20, x20, x0
   1cf10:	cmp	x20, x24
   1cf14:	b.ls	1ce7c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0xb4>  // b.plast
   1cf18:	ldrb	w6, [x21, #36]
   1cf1c:	adrp	x0, 40000 <aicpu_execute::__FUNCTION__+0x168>
   1cf20:	ldr	w4, [x21, #48]
   1cf24:	add	x0, x0, #0x9b8
   1cf28:	mov	w3, #0x12c                 	// #300
   1cf2c:	add	x0, x0, #0x10
   1cf30:	adrp	x2, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1cf34:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x2250>
   1cf38:	add	x2, x2, #0xb32
   1cf3c:	add	x1, x1, #0xbf8
   1cf40:	bl	17890 <unified_log_error>
   1cf44:	ldr	x0, [x19]
   1cf48:	mov	w3, #0x64                  	// #100
   1cf4c:	mov	w2, w23
   1cf50:	mov	x1, x22
   1cf54:	bl	a100 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1cf58:	mov	w0, #0xffffffff            	// #-1
   1cf5c:	b	1cfd4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x20c>
   1cf60:	ldrb	w0, [x21, #36]
   1cf64:	cbnz	w0, 1cf08 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x140>
   1cf68:	mov	x0, x19
   1cf6c:	bl	1ca88 <simpler::hbg::prg::Executor::reconcile()>
   1cf70:	tst	w0, #0xff
   1cf74:	ldr	x0, [x19]
   1cf78:	b.eq	1d084 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x2bc>  // b.none
   1cf7c:	add	x0, x0, #0x5f, lsl #12
   1cf80:	ldr	w1, [x21, #52]
   1cf84:	add	x0, x0, #0xdc4
   1cf88:	str	w1, [x0]
   1cf8c:	ldr	x0, [x19]
   1cf90:	mov	w1, #0x1                   	// #1
   1cf94:	add	x0, x0, #0x5f, lsl #12
   1cf98:	add	x0, x0, #0xdcc
   1cf9c:	stlrb	w1, [x0]
   1cfa0:	ldr	w0, [x21, #52]
   1cfa4:	ldp	x19, x20, [sp, #16]
   1cfa8:	ldp	x21, x22, [sp, #32]
   1cfac:	ldp	x23, x24, [sp, #48]
   1cfb0:	ldr	x25, [sp, #64]
   1cfb4:	ldp	x29, x30, [sp], #128
   1cfb8:	ret
   1cfbc:	nop
   1cfc0:	ldrb	w0, [x21, #36]
   1cfc4:	cbnz	w0, 1ce7c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0xb4>
   1cfc8:	b	1cf68 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1a0>
   1cfcc:	nop
   1cfd0:	mov	w0, #0xffffffff            	// #-1
   1cfd4:	ldp	x19, x20, [sp, #16]
   1cfd8:	ldp	x21, x22, [sp, #32]
   1cfdc:	ldp	x23, x24, [sp, #48]
   1cfe0:	ldr	x25, [sp, #64]
   1cfe4:	ldp	x29, x30, [sp], #128
   1cfe8:	ret
   1cfec:	nop
   1cff0:	mov	w3, w23
   1cff4:	mov	x2, x25
   1cff8:	mov	x1, x22
   1cffc:	mov	x0, x19
   1d000:	bl	1ab78 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1d004:	b	1ce60 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x98>
   1d008:	mov	x24, #0xca00                	// #51712
   1d00c:	movk	x24, #0x3b9a, lsl #16
   1d010:	b	1ce50 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x88>
   1d014:	ldr	x0, [x1, #168]
   1d018:	cbz	x0, 1ce0c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x44>
   1d01c:	b	1ce14 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x4c>
   1d020:	ldr	x0, [x1, #168]
   1d024:	cbnz	x0, 1ce0c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x44>
   1d028:	bl	c0f0 <platform_aicpu_affinity_thread_idx()>
   1d02c:	add	x8, x29, #0x58
   1d030:	bl	16500 <get_platform_entry_args(int)>
   1d034:	ldr	x0, [x29, #88]
   1d038:	cbz	x0, 1ce0c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x44>
   1d03c:	ldr	w1, [x29, #120]
   1d040:	cmp	w1, #0x1
   1d044:	b.ne	1ce0c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x44>  // b.any
   1d048:	ldr	w1, [x29, #112]
   1d04c:	cmp	w1, #0xc0
   1d050:	b.ne	1ce0c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x44>  // b.any
   1d054:	ldr	w1, [x29, #116]
   1d058:	cmp	w20, w1
   1d05c:	b.ne	1ce0c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x44>  // b.any
   1d060:	add	x0, x0, #0xc0
   1d064:	b	1ce14 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x4c>
   1d068:	ldr	x0, [x19]
   1d06c:	mov	w3, #0x65                  	// #101
   1d070:	mov	w2, w23
   1d074:	mov	x1, x22
   1d078:	bl	a100 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1d07c:	mov	w0, #0xffffffff            	// #-1
   1d080:	b	1cfd4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x20c>
   1d084:	mov	w3, #0x5                   	// #5
   1d088:	mov	w2, w23
   1d08c:	mov	x1, x22
   1d090:	bl	a100 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1d094:	mov	w0, #0xffffffff            	// #-1
   1d098:	b	1cfd4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x20c>
   1d09c:	nop
000000000001e5e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)>:
   1e5e8:	sub	sp, sp, #0xaf0
   1e5ec:	stp	x29, x30, [sp, #16]
   1e5f0:	add	x29, sp, #0x10
   1e5f4:	stp	x19, x20, [sp, #32]
   1e5f8:	stp	x25, x26, [sp, #80]
   1e5fc:	mov	x26, x0
   1e600:	ldp	w19, w0, [x1, #176]
   1e604:	stp	x21, x22, [sp, #48]
   1e608:	stp	x23, x24, [sp, #64]
   1e60c:	stp	x27, x28, [sp, #96]
   1e610:	cmp	w0, #0x0
   1e614:	str	x1, [x29, #144]
   1e618:	ccmp	w19, #0x0, #0x4, ne	// ne = any
   1e61c:	str	w2, [x29, #348]
   1e620:	b.eq	1e688 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa0>  // b.none
   1e624:	cmp	w0, #0x2
   1e628:	b.eq	2189c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32b4>  // b.none
   1e62c:	add	x1, x29, #0x1e0
   1e630:	str	x1, [x29, #336]
   1e634:	cmp	w0, #0x1
   1e638:	b.ne	1e690 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa8>  // b.any
   1e63c:	ldr	x0, [x29, #144]
   1e640:	ldr	x0, [x0, #168]
   1e644:	cbnz	x0, 1e690 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa8>
   1e648:	bl	c0f0 <platform_aicpu_affinity_thread_idx()>
   1e64c:	ldr	x8, [x29, #336]
   1e650:	bl	16500 <get_platform_entry_args(int)>
   1e654:	ldr	x1, [x29, #480]
   1e658:	ldr	w0, [x29, #504]
   1e65c:	cbz	x1, 1e690 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa8>
   1e660:	ldr	w2, [x29, #512]
   1e664:	cmp	w2, #0x1
   1e668:	b.ne	1e690 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa8>  // b.any
   1e66c:	cmp	w0, #0xc0
   1e670:	b.ne	1e690 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa8>  // b.any
   1e674:	ldr	w0, [x29, #508]
   1e678:	cmp	w19, w0
   1e67c:	b.ne	1e690 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa8>  // b.any
   1e680:	add	x1, x1, #0xc0
   1e684:	b	1e698 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xb0>
   1e688:	add	x0, x29, #0x1e0
   1e68c:	str	x0, [x29, #336]
   1e690:	mov	w19, #0x0                   	// #0
   1e694:	mov	x1, #0x0                   	// #0
   1e698:	ldr	w2, [x29, #348]
   1e69c:	mov	w5, #0x180                 	// #384
   1e6a0:	mov	x3, #0x1240                	// #4672
   1e6a4:	str	x1, [x29, #376]
   1e6a8:	ldr	x1, [x29, #336]
   1e6ac:	mov	w4, w2
   1e6b0:	str	x1, [x29, #392]
   1e6b4:	umull	x2, w2, w5
   1e6b8:	lsl	x5, x4, #7
   1e6bc:	add	x10, x5, #0x740
   1e6c0:	add	x9, x5, #0x750
   1e6c4:	add	x12, x2, x3
   1e6c8:	add	x8, x5, #0x768
   1e6cc:	ldp	x11, x3, [x26, #136]
   1e6d0:	add	x7, x5, #0x758
   1e6d4:	add	x1, x29, #0x170
   1e6d8:	ldr	x0, [x26]
   1e6dc:	add	x6, x5, #0x748
   1e6e0:	str	x1, [x29, #120]
   1e6e4:	add	x4, x11, x4, lsl #6
   1e6e8:	str	x4, [x29, #112]
   1e6ec:	add	x4, x26, x10
   1e6f0:	str	x4, [x29, #304]
   1e6f4:	add	x4, x26, x9
   1e6f8:	str	x4, [x29, #256]
   1e6fc:	add	x4, x26, x8
   1e700:	add	x1, x29, #0x1c0
   1e704:	str	x4, [x29, #224]
   1e708:	add	x4, x26, x7
   1e70c:	str	x5, [x29, #280]
   1e710:	add	x5, x5, #0x760
   1e714:	str	x3, [x29, #312]
   1e718:	add	x3, x29, #0x16f
   1e71c:	str	x1, [x29, #104]
   1e720:	add	x1, x29, #0x1e0
   1e724:	str	x4, [x29, #232]
   1e728:	add	x4, x26, x6
   1e72c:	str	x3, [x29, #128]
   1e730:	add	x12, x0, x12
   1e734:	str	x1, [x29, #96]
   1e738:	add	x2, x0, x2
   1e73c:	str	x4, [x29, #264]
   1e740:	add	x3, x29, #0x15c
   1e744:	stp	xzr, xzr, [x29, #416]
   1e748:	add	x4, x26, x5
   1e74c:	stp	xzr, xzr, [x29, #432]
   1e750:	add	x1, x0, #0x5f, lsl #12
   1e754:	str	wzr, [x29, #140]
   1e758:	add	x1, x1, #0xdcc
   1e75c:	str	x2, [x29, #152]
   1e760:	str	x24, [x29, #184]
   1e764:	stp	wzr, wzr, [x29, #192]
   1e768:	str	x25, [x29, #200]
   1e76c:	str	x12, [x29, #248]
   1e770:	str	wzr, [x29, #368]
   1e774:	str	w19, [x29, #384]
   1e778:	str	x3, [x29, #408]
   1e77c:	str	x4, [x29, #240]
   1e780:	stp	x22, x23, [x29, #168]
   1e784:	ldarb	w1, [x1]
   1e788:	tst	w1, #0xff
   1e78c:	b.ne	1fc50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1668>  // b.any
   1e790:	ldr	x2, [x29, #248]
   1e794:	strb	wzr, [x29, #367]
   1e798:	ldr	x1, [x2, #16]
   1e79c:	ldr	x4, [x2, #32]
   1e7a0:	orr	x4, x1, x4
   1e7a4:	mov	x1, x2
   1e7a8:	ldr	x2, [x2, #24]
   1e7ac:	ldr	x3, [x1, #40]
   1e7b0:	orr	x3, x2, x3
   1e7b4:	ldp	x1, x2, [x1, #48]
   1e7b8:	bic	x1, x4, x1
   1e7bc:	bic	x2, x3, x2
   1e7c0:	orr	x1, x1, x2
   1e7c4:	cbz	x1, 1e7fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x214>
   1e7c8:	ldr	w1, [x29, #348]
   1e7cc:	add	x3, x29, #0x174
   1e7d0:	ldp	x4, x5, [x29, #120]
   1e7d4:	str	wzr, [x29, #372]
   1e7d8:	ldr	x2, [x29, #144]
   1e7dc:	add	x2, x2, #0x140
   1e7e0:	bl	26b38 <SchedulerContext::check_running_cores_for_completion(int, Handshake*, int&, int&, bool&)>
   1e7e4:	ldr	x0, [x26]
   1e7e8:	add	x0, x0, #0x5f, lsl #12
   1e7ec:	add	x0, x0, #0xdcc
   1e7f0:	ldarb	w0, [x0]
   1e7f4:	tst	w0, #0xff
   1e7f8:	b.ne	1fc50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1668>  // b.any
   1e7fc:	add	x0, x26, #0x180
   1e800:	ldar	w0, [x0]
   1e804:	ldr	w1, [x29, #196]
   1e808:	str	w0, [x29, #344]
   1e80c:	cmp	w1, w0
   1e810:	b.eq	1eb44 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x55c>  // b.none
   1e814:	ldr	x2, [x26, #8]
   1e818:	mov	w1, #0x24                  	// #36
   1e81c:	ldr	w0, [x26, #396]
   1e820:	ldr	w21, [x29, #348]
   1e824:	ldr	x4, [x26, #32]
   1e828:	ldr	w6, [x2, #12]
   1e82c:	mov	w22, w21
   1e830:	ldr	x2, [x26, #64]
   1e834:	umull	x1, w0, w1
   1e838:	ldr	w5, [x26, #392]
   1e83c:	add	x3, x4, x1
   1e840:	cbz	x2, 1e850 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x268>
   1e844:	ldr	w7, [x3, #28]
   1e848:	cmp	w7, #0x1
   1e84c:	b.eq	2107c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a94>  // b.none
   1e850:	ldr	x2, [x29, #216]
   1e854:	madd	w0, w0, w6, w22
   1e858:	ldr	x22, [x26, #56]
   1e85c:	ldr	w1, [x4, x1]
   1e860:	bfxil	x2, x5, #0, #32
   1e864:	str	x2, [x29, #216]
   1e868:	ldr	w2, [x3, #12]
   1e86c:	add	x22, x22, x0, lsl #4
   1e870:	cbnz	w2, 1e87c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x294>
   1e874:	ldr	x0, [x26, #48]
   1e878:	ldr	w1, [x0, w1, uxtw #2]
   1e87c:	ldr	x0, [x29, #216]
   1e880:	bfi	x0, x1, #32, #32
   1e884:	mov	x1, x0
   1e888:	mov	x0, x26
   1e88c:	str	x1, [x29, #216]
   1e890:	bl	1aac8 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1e894:	ldr	w1, [x29, #344]
   1e898:	mov	x19, x0
   1e89c:	ldr	w0, [x29, #192]
   1e8a0:	cmp	w0, w1
   1e8a4:	b.eq	1ea1c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x434>  // b.none
   1e8a8:	ldrb	w1, [x19, #56]
   1e8ac:	cbz	w1, 210ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ac4>
   1e8b0:	mov	w0, w1
   1e8b4:	fmov	d0, x0
   1e8b8:	ldr	x0, [x29, #248]
   1e8bc:	and	w20, w1, #0x1
   1e8c0:	cnt	v0.8b, v0.8b
   1e8c4:	and	w23, w1, #0x2
   1e8c8:	and	w8, w1, #0x4
   1e8cc:	ldr	w2, [x22, #12]
   1e8d0:	ldp	x6, x5, [x0, #16]
   1e8d4:	addv	b0, v0.8b
   1e8d8:	umov	w21, v0.b[0]
   1e8dc:	cmp	w21, #0x1
   1e8e0:	b.eq	20ea4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28bc>  // b.none
   1e8e4:	orr	x0, x6, x5
   1e8e8:	mov	x1, #0x0                   	// #0
   1e8ec:	cbz	x0, 1ea14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x42c>
   1e8f0:	cbnz	w8, 21278 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c90>
   1e8f4:	cbz	w23, 2150c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f24>
   1e8f8:	cbnz	w20, 21b7c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3594>
   1e8fc:	ldr	x12, [x29, #248]
   1e900:	mov	x13, x6
   1e904:	mov	x15, x5
   1e908:	mov	x0, #0x0                   	// #0
   1e90c:	mov	x1, #0x0                   	// #0
   1e910:	mov	x14, #0x1                   	// #1
   1e914:	rbit	x3, x15
   1e918:	rbit	x4, x13
   1e91c:	clz	x3, x3
   1e920:	cmp	x13, #0x0
   1e924:	clz	x4, x4
   1e928:	add	w3, w3, #0x40
   1e92c:	csel	w3, w3, w4, eq	// eq = none
   1e930:	subs	x7, x13, #0x1
   1e934:	sub	w10, w3, #0x3f
   1e938:	sbc	x11, x15, xzr
   1e93c:	add	w4, w3, #0x1
   1e940:	cmp	w10, #0x0
   1e944:	lsl	x9, x14, x10
   1e948:	csel	x9, x9, xzr, ge	// ge = tcont
   1e94c:	fmov	d0, x9
   1e950:	and	x7, x13, x7
   1e954:	and	x11, x15, x11
   1e958:	lsl	x4, x14, x4
   1e95c:	csel	x4, xzr, x4, ge	// ge = tcont
   1e960:	cnt	v0.8b, v0.8b
   1e964:	mov	x13, x7
   1e968:	mov	x15, x11
   1e96c:	orr	x10, x4, x9
   1e970:	cbz	x10, 1ea04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x41c>
   1e974:	ldp	x10, x16, [x12, #64]
   1e978:	fmov	d1, x4
   1e97c:	addv	b0, v0.8b
   1e980:	and	x10, x10, x4
   1e984:	and	x16, x16, x9
   1e988:	cnt	v2.8b, v1.8b
   1e98c:	orr	x10, x10, x16
   1e990:	cbnz	x10, 1ea04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x41c>
   1e994:	ldp	x10, x16, [x12, #48]
   1e998:	addv	b2, v2.8b
   1e99c:	and	x16, x16, x9
   1e9a0:	and	x9, x10, x4
   1e9a4:	umov	w4, v0.b[0]
   1e9a8:	fmov	d0, x16
   1e9ac:	cnt	v1.8b, v0.8b
   1e9b0:	fmov	d0, x9
   1e9b4:	umov	w9, v2.b[0]
   1e9b8:	cnt	v0.8b, v0.8b
   1e9bc:	and	x4, x4, #0xff
   1e9c0:	addv	b1, v1.8b
   1e9c4:	add	w9, w4, w9, uxtb
   1e9c8:	addv	b0, v0.8b
   1e9cc:	umov	w10, v1.b[0]
   1e9d0:	umov	w4, v0.b[0]
   1e9d4:	and	x10, x10, #0xff
   1e9d8:	add	w4, w10, w4, uxtb
   1e9dc:	cmp	w9, w4
   1e9e0:	b.ne	1ea04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x41c>  // b.any
   1e9e4:	sub	w9, w3, #0x40
   1e9e8:	lsl	x3, x14, x3
   1e9ec:	cmp	w9, #0x0
   1e9f0:	lsl	x4, x14, x9
   1e9f4:	csel	x3, xzr, x3, ge	// ge = tcont
   1e9f8:	csel	x4, x4, xzr, ge	// ge = tcont
   1e9fc:	orr	x0, x0, x3
   1ea00:	orr	x1, x1, x4
   1ea04:	orr	x7, x7, x11
   1ea08:	cbnz	x7, 1e914 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32c>
   1ea0c:	bic	x6, x6, x0
   1ea10:	bic	x5, x5, x1
   1ea14:	mov	w21, #0x2                   	// #2
   1ea18:	b	20edc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28f4>
   1ea1c:	ldr	w0, [x29, #140]
   1ea20:	cbz	w0, 20fa4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29bc>
   1ea24:	add	x0, x26, #0x184
   1ea28:	ldar	w0, [x0]
   1ea2c:	ldr	w1, [x29, #344]
   1ea30:	cmp	w1, w0
   1ea34:	mov	w0, #0x1                   	// #1
   1ea38:	str	w0, [x29, #140]
   1ea3c:	b.ne	1eb44 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x55c>  // b.any
   1ea40:	ldp	x25, x27, [x29, #432]
   1ea44:	ldr	w21, [x22, #8]
   1ea48:	orr	x0, x25, x27
   1ea4c:	cbz	x0, 1eb0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x524>
   1ea50:	ldr	w23, [x29, #348]
   1ea54:	mov	x24, x22
   1ea58:	mov	w22, w21
   1ea5c:	mov	w28, #0x0                   	// #0
   1ea60:	rbit	x2, x27
   1ea64:	rbit	x0, x25
   1ea68:	clz	x2, x2
   1ea6c:	cmp	x25, #0x0
   1ea70:	clz	x0, x0
   1ea74:	add	w2, w2, #0x40
   1ea78:	csel	w2, w2, w0, eq	// eq = none
   1ea7c:	subs	x20, x25, #0x1
   1ea80:	ldrb	w4, [x19, #56]
   1ea84:	sbc	x21, x27, xzr
   1ea88:	and	x20, x25, x20
   1ea8c:	and	x21, x27, x21
   1ea90:	fmov	d0, x4
   1ea94:	stp	x20, x21, [x29, #432]
   1ea98:	mvn	w0, w4
   1ea9c:	mov	x1, x4
   1eaa0:	and	w3, w0, #0x1
   1eaa4:	mov	x25, x20
   1eaa8:	mov	x27, x21
   1eaac:	sbfiz	x7, x28, #5, #32
   1eab0:	cnt	v0.8b, v0.8b
   1eab4:	mov	w4, #0x3                   	// #3
   1eab8:	ldr	x0, [x26]
   1eabc:	cbz	w1, 1ead4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4ec>
   1eac0:	addv	b0, v0.8b
   1eac4:	umov	w1, v0.b[0]
   1eac8:	cmp	w1, #0x1
   1eacc:	mov	w1, #0x2                   	// #2
   1ead0:	csel	w4, w3, w1, eq	// eq = none
   1ead4:	ldr	x1, [x29, #336]
   1ead8:	mov	w6, w22
   1eadc:	strb	wzr, [sp]
   1eae0:	mov	w5, #0x0                   	// #0
   1eae4:	add	x7, x1, x7
   1eae8:	mov	x3, x19
   1eaec:	mov	w1, w23
   1eaf0:	add	w22, w22, #0x1
   1eaf4:	bl	2a0d8 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1eaf8:	orr	x20, x20, x21
   1eafc:	add	w28, w28, w0
   1eb00:	cbnz	x20, 1ea60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x478>
   1eb04:	mov	x22, x24
   1eb08:	cbnz	w28, 218b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32c8>
   1eb0c:	ldr	x0, [x29, #280]
   1eb10:	ldr	w3, [x22, #12]
   1eb14:	add	x2, x26, x0
   1eb18:	stp	xzr, xzr, [x29, #416]
   1eb1c:	ldr	x0, [x29, #112]
   1eb20:	ldr	w1, [x2, #1964]
   1eb24:	add	x0, x0, #0x4
   1eb28:	add	w1, w1, w3
   1eb2c:	str	w1, [x2, #1964]
   1eb30:	ldr	w1, [x29, #344]
   1eb34:	stlr	w1, [x0]
   1eb38:	str	w1, [x29, #196]
   1eb3c:	mov	w0, #0x1                   	// #1
   1eb40:	str	w0, [x29, #140]
   1eb44:	ldr	x0, [x29, #304]
   1eb48:	ldr	w0, [x0, #40]
   1eb4c:	cmn	w0, #0x1
   1eb50:	b.eq	20ff0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a08>  // b.none
   1eb54:	ldr	x0, [x29, #304]
   1eb58:	ldr	w0, [x0, #16]
   1eb5c:	cmn	w0, #0x1
   1eb60:	b.eq	20c58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2670>  // b.none
   1eb64:	ldr	x1, [x29, #152]
   1eb68:	cmn	w0, #0x1
   1eb6c:	ldr	x0, [x29, #256]
   1eb70:	mov	x2, #0x1200                	// #4608
   1eb74:	str	x0, [x29, #288]
   1eb78:	add	x1, x1, x2
   1eb7c:	str	x1, [x29, #208]
   1eb80:	mov	w23, #0x0                   	// #0
   1eb84:	mov	x25, x26
   1eb88:	ldr	x28, [x29, #200]
   1eb8c:	ldr	x27, [x29, #248]
   1eb90:	b.eq	1f00c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa24>  // b.none
   1eb94:	ldr	w1, [x0]
   1eb98:	mov	w0, #0x18                  	// #24
   1eb9c:	ldr	x2, [x25, #8]
   1eba0:	ldr	x3, [x25, #64]
   1eba4:	ldr	w5, [x29, #348]
   1eba8:	umull	x1, w1, w0
   1ebac:	mov	w0, #0x24                  	// #36
   1ebb0:	ldr	w4, [x2, #12]
   1ebb4:	ldr	x2, [x29, #312]
   1ebb8:	str	w5, [x29, #320]
   1ebbc:	add	x26, x2, x1
   1ebc0:	ldr	w1, [x2, x1]
   1ebc4:	ldr	w21, [x26, #4]
   1ebc8:	ldr	x2, [x25, #32]
   1ebcc:	str	w1, [x29, #328]
   1ebd0:	mov	w1, w5
   1ebd4:	umull	x0, w21, w0
   1ebd8:	add	x24, x2, x0
   1ebdc:	cbz	x3, 1ebf0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x608>
   1ebe0:	ldr	w1, [x24, #28]
   1ebe4:	cmp	w1, #0x1
   1ebe8:	mov	w1, w5
   1ebec:	b.eq	1f410 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe28>  // b.none
   1ebf0:	madd	w21, w21, w4, w1
   1ebf4:	ldr	w3, [x2, x0]
   1ebf8:	ldr	x1, [x29, #328]
   1ebfc:	ldr	x0, [x29, #296]
   1ec00:	bfxil	x0, x1, #0, #32
   1ec04:	ldr	x1, [x25, #56]
   1ec08:	str	x0, [x29, #296]
   1ec0c:	ldr	w0, [x24, #12]
   1ec10:	add	x21, x1, x21, lsl #4
   1ec14:	ldr	x1, [x26, #16]
   1ec18:	rbit	x1, x1
   1ec1c:	clz	x1, x1
   1ec20:	cbnz	w0, 1f2c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xce0>
   1ec24:	add	w0, w3, w1
   1ec28:	ldr	x1, [x25, #48]
   1ec2c:	ldr	w0, [x1, x0, lsl #2]
   1ec30:	ldr	x1, [x29, #296]
   1ec34:	bfi	x1, x0, #32, #32
   1ec38:	mov	x0, x25
   1ec3c:	str	x1, [x29, #296]
   1ec40:	bl	1aac8 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1ec44:	ldrb	w2, [x0, #56]
   1ec48:	ldp	x0, x1, [x27, #16]
   1ec4c:	ldp	x12, x13, [x29, #416]
   1ec50:	orr	x3, x0, x1
   1ec54:	cbz	x3, 1f3f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe08>
   1ec58:	and	w8, w2, #0x1
   1ec5c:	and	w9, w2, #0x2
   1ec60:	and	w10, w2, #0x4
   1ec64:	tbz	w2, #2, 1f2e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd00>
   1ec68:	cbz	w9, 1f488 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xea0>
   1ec6c:	cbnz	w8, 1ff88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19a0>
   1ec70:	mov	x19, #0x0                   	// #0
   1ec74:	mov	x20, #0x0                   	// #0
   1ec78:	mov	x15, #0x1                   	// #1
   1ec7c:	rbit	x2, x1
   1ec80:	rbit	x3, x0
   1ec84:	clz	x2, x2
   1ec88:	cmp	x0, #0x0
   1ec8c:	clz	x3, x3
   1ec90:	add	w2, w2, #0x40
   1ec94:	csel	w2, w2, w3, eq	// eq = none
   1ec98:	subs	x3, x0, #0x1
   1ec9c:	sub	w6, w2, #0x3f
   1eca0:	add	w5, w2, #0x1
   1eca4:	sbc	x14, x1, xzr
   1eca8:	sub	w11, w2, #0x3e
   1ecac:	cmp	w6, #0x0
   1ecb0:	add	w4, w2, #0x2
   1ecb4:	lsl	x7, x15, x6
   1ecb8:	csel	x7, x7, xzr, ge	// ge = tcont
   1ecbc:	lsl	x5, x15, x5
   1ecc0:	csel	x5, xzr, x5, ge	// ge = tcont
   1ecc4:	cmp	w11, #0x0
   1ecc8:	lsl	x6, x15, x11
   1eccc:	lsl	x4, x15, x4
   1ecd0:	csel	x6, x6, xzr, ge	// ge = tcont
   1ecd4:	csel	x4, xzr, x4, ge	// ge = tcont
   1ecd8:	orr	x6, x7, x6
   1ecdc:	orr	x4, x5, x4
   1ece0:	fmov	d1, x6
   1ece4:	fmov	d0, x4
   1ece8:	and	x3, x0, x3
   1ecec:	and	x4, x1, x14
   1ecf0:	mov	x0, x3
   1ecf4:	orr	v4.8b, v0.8b, v1.8b
   1ecf8:	cnt	v2.8b, v1.8b
   1ecfc:	mov	x1, x4
   1ed00:	cnt	v3.8b, v0.8b
   1ed04:	fmov	x5, d4
   1ed08:	cbz	x5, 1ed98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7b0>
   1ed0c:	fmov	x7, d0
   1ed10:	addv	b2, v2.8b
   1ed14:	ldp	x5, x6, [x27, #64]
   1ed18:	addv	b3, v3.8b
   1ed1c:	and	x5, x5, x7
   1ed20:	fmov	x7, d1
   1ed24:	and	x6, x6, x7
   1ed28:	orr	x5, x5, x6
   1ed2c:	cbnz	x5, 1ed98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7b0>
   1ed30:	ldr	d4, [x27, #56]
   1ed34:	umov	w6, v2.b[0]
   1ed38:	umov	w5, v3.b[0]
   1ed3c:	and	v1.8b, v4.8b, v1.8b
   1ed40:	ldr	d4, [x27, #48]
   1ed44:	and	x6, x6, #0xff
   1ed48:	add	w5, w6, w5, uxtb
   1ed4c:	and	v0.8b, v4.8b, v0.8b
   1ed50:	cnt	v1.8b, v1.8b
   1ed54:	cnt	v0.8b, v0.8b
   1ed58:	addv	b1, v1.8b
   1ed5c:	addv	b0, v0.8b
   1ed60:	umov	w7, v1.b[0]
   1ed64:	umov	w6, v0.b[0]
   1ed68:	and	x7, x7, #0xff
   1ed6c:	add	w6, w7, w6, uxtb
   1ed70:	cmp	w5, w6
   1ed74:	b.ne	1ed98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7b0>  // b.any
   1ed78:	sub	w6, w2, #0x40
   1ed7c:	lsl	x2, x15, x2
   1ed80:	cmp	w6, #0x0
   1ed84:	lsl	x5, x15, x6
   1ed88:	csel	x2, xzr, x2, ge	// ge = tcont
   1ed8c:	csel	x5, x5, xzr, ge	// ge = tcont
   1ed90:	orr	x19, x19, x2
   1ed94:	orr	x20, x20, x5
   1ed98:	orr	x3, x3, x4
   1ed9c:	cbnz	x3, 1ec7c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x694>
   1eda0:	orr	x1, x12, x13
   1eda4:	ldr	x0, [x26, #16]
   1eda8:	cbz	x1, 1ee78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x890>
   1edac:	orr	x1, x19, x20
   1edb0:	cbz	x1, 1efb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>
   1edb4:	cbz	w10, 1f458 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe70>
   1edb8:	cbz	w9, 1fd30 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1748>
   1edbc:	cbnz	w8, 20b88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x25a0>
   1edc0:	mov	x14, x19
   1edc4:	mov	x16, x20
   1edc8:	mov	x15, #0x1                   	// #1
   1edcc:	rbit	x2, x16
   1edd0:	rbit	x1, x14
   1edd4:	clz	x2, x2
   1edd8:	cmp	x14, #0x0
   1eddc:	clz	x1, x1
   1ede0:	add	w2, w2, #0x40
   1ede4:	csel	w2, w2, w1, eq	// eq = none
   1ede8:	subs	x3, x14, #0x1
   1edec:	sub	w5, w2, #0x3f
   1edf0:	add	w1, w2, #0x1
   1edf4:	sbc	x6, x16, xzr
   1edf8:	sub	w9, w2, #0x3e
   1edfc:	cmp	w5, #0x0
   1ee00:	lsl	x4, x15, x5
   1ee04:	add	w5, w2, #0x2
   1ee08:	csel	x4, x4, xzr, ge	// ge = tcont
   1ee0c:	lsl	x1, x15, x1
   1ee10:	csel	x1, xzr, x1, ge	// ge = tcont
   1ee14:	cmp	w9, #0x0
   1ee18:	lsl	x7, x15, x9
   1ee1c:	lsl	x5, x15, x5
   1ee20:	csel	x7, x7, xzr, ge	// ge = tcont
   1ee24:	csel	x5, xzr, x5, ge	// ge = tcont
   1ee28:	sub	w8, w2, #0x40
   1ee2c:	orr	x1, x1, x5
   1ee30:	orr	x4, x4, x7
   1ee34:	cmp	w8, #0x0
   1ee38:	and	x3, x14, x3
   1ee3c:	and	x5, x16, x6
   1ee40:	and	x1, x1, x12
   1ee44:	and	x4, x4, x13
   1ee48:	lsl	x10, x15, x8
   1ee4c:	lsl	x2, x15, x2
   1ee50:	csel	x10, x10, xzr, ge	// ge = tcont
   1ee54:	csel	x2, xzr, x2, ge	// ge = tcont
   1ee58:	mov	x14, x3
   1ee5c:	mov	x16, x5
   1ee60:	orr	x1, x1, x4
   1ee64:	cbz	x1, 1ee70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x888>
   1ee68:	bic	x19, x19, x2
   1ee6c:	bic	x20, x20, x10
   1ee70:	orr	x3, x3, x5
   1ee74:	cbnz	x3, 1edcc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7e4>
   1ee78:	orr	x1, x19, x20
   1ee7c:	cbz	x1, 1efb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>
   1ee80:	cbz	x0, 1efb8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9d0>
   1ee84:	mov	x1, x28
   1ee88:	str	x27, [x29, #272]
   1ee8c:	mov	x28, x26
   1ee90:	mov	x27, x24
   1ee94:	mov	x26, x1
   1ee98:	b	1ef50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x968>
   1ee9c:	nop
   1eea0:	ldr	x0, [x25, #48]
   1eea4:	ldr	w1, [x0, x2, lsl #2]
   1eea8:	bfi	x26, x1, #32, #32
   1eeac:	mov	x0, x25
   1eeb0:	mov	x1, x26
   1eeb4:	bl	1aac8 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1eeb8:	rbit	x2, x20
   1eebc:	rbit	x1, x19
   1eec0:	clz	x2, x2
   1eec4:	cmp	x19, #0x0
   1eec8:	clz	x1, x1
   1eecc:	add	w2, w2, #0x40
   1eed0:	csel	w2, w2, w1, eq	// eq = none
   1eed4:	ldr	w6, [x21, #8]
   1eed8:	ldr	w1, [x28, #12]
   1eedc:	subs	x22, x19, #0x1
   1eee0:	ldr	x11, [x25]
   1eee4:	sbc	x10, x20, xzr
   1eee8:	add	w6, w6, w1
   1eeec:	ldr	w1, [x29, #320]
   1eef0:	mov	x3, x0
   1eef4:	strb	wzr, [sp]
   1eef8:	ldr	x0, [x29, #336]
   1eefc:	sbfiz	x7, x23, #5, #32
   1ef00:	and	x24, x20, x10
   1ef04:	mov	w5, #0x0                   	// #0
   1ef08:	add	x7, x0, x7
   1ef0c:	mov	w4, #0x2                   	// #2
   1ef10:	mov	x0, x11
   1ef14:	bl	2a0d8 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1ef18:	ldr	w1, [x28, #12]
   1ef1c:	and	x22, x19, x22
   1ef20:	ldr	w2, [x21, #12]
   1ef24:	mov	x19, x22
   1ef28:	add	w1, w1, #0x1
   1ef2c:	str	w1, [x28, #12]
   1ef30:	mov	x20, x24
   1ef34:	add	w23, w23, w0
   1ef38:	cmp	w1, w2
   1ef3c:	b.eq	1ef90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9a8>  // b.none
   1ef40:	ldr	x0, [x28, #16]
   1ef44:	orr	x22, x22, x24
   1ef48:	cbz	x22, 1efac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9c4>
   1ef4c:	cbz	x0, 1f400 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe18>
   1ef50:	ldr	w1, [x27, #12]
   1ef54:	rbit	x0, x0
   1ef58:	ldr	x2, [x29, #328]
   1ef5c:	clz	x0, x0
   1ef60:	ldr	w4, [x27]
   1ef64:	bfxil	x26, x2, #0, #32
   1ef68:	add	w2, w4, w0
   1ef6c:	cbz	w1, 1eea0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8b8>
   1ef70:	udiv	w2, w0, w1
   1ef74:	ldp	w5, w6, [x27, #4]
   1ef78:	msub	w0, w2, w1, w0
   1ef7c:	mul	w0, w0, w6
   1ef80:	madd	w0, w2, w5, w0
   1ef84:	add	w1, w0, w4
   1ef88:	b	1eea8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8c0>
   1ef8c:	nop
   1ef90:	ldr	x1, [x28, #16]
   1ef94:	orr	x22, x22, x24
   1ef98:	str	wzr, [x28, #12]
   1ef9c:	sub	x0, x1, #0x1
   1efa0:	and	x0, x0, x1
   1efa4:	str	x0, [x28, #16]
   1efa8:	cbnz	x22, 1ef4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x964>
   1efac:	ldr	x27, [x29, #272]
   1efb0:	mov	x28, x26
   1efb4:	cbnz	x0, 1f028 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa40>
   1efb8:	ldr	x1, [x29, #288]
   1efbc:	mov	w2, #0x18                  	// #24
   1efc0:	ldr	x3, [x29, #312]
   1efc4:	ldr	w0, [x1]
   1efc8:	umaddl	x0, w0, w2, x3
   1efcc:	ldr	w0, [x0, #8]
   1efd0:	str	w0, [x1]
   1efd4:	cmn	w0, #0x1
   1efd8:	b.ne	1efe0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9f8>  // b.any
   1efdc:	str	w0, [x1, #4]
   1efe0:	ldr	x0, [x29, #280]
   1efe4:	add	x1, x25, x0
   1efe8:	ldr	w0, [x1, #1960]
   1efec:	add	w0, w0, #0x1
   1eff0:	str	w0, [x1, #1960]
   1eff4:	ldr	x0, [x29, #304]
   1eff8:	ldr	w0, [x0, #16]
   1effc:	cmn	w0, #0x1
   1f000:	ldr	x0, [x29, #256]
   1f004:	str	x0, [x29, #288]
   1f008:	b.ne	1eb94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x5ac>  // b.any
   1f00c:	ldr	x0, [x29, #304]
   1f010:	ldr	w0, [x0, #40]
   1f014:	cmn	w0, #0x1
   1f018:	b.eq	1f028 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa40>  // b.none
   1f01c:	ldr	x0, [x29, #224]
   1f020:	str	x0, [x29, #288]
   1f024:	b	1eb94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x5ac>
   1f028:	str	x28, [x29, #200]
   1f02c:	mov	x26, x25
   1f030:	cbnz	w23, 20dec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2804>
   1f034:	ldrb	w0, [x29, #367]
   1f038:	cmp	w23, #0x0
   1f03c:	cset	w1, ne	// ne = any
   1f040:	orr	w1, w1, w0
   1f044:	ldr	x0, [x29, #304]
   1f048:	strb	w1, [x29, #367]
   1f04c:	ldr	w0, [x0, #24]
   1f050:	cmn	w0, #0x1
   1f054:	b.eq	20c88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26a0>  // b.none
   1f058:	ldr	x0, [x29, #304]
   1f05c:	ldr	w0, [x0]
   1f060:	ldr	x7, [x29, #248]
   1f064:	ldp	x4, x5, [x29, #416]
   1f068:	ldp	x6, x3, [x7, #16]
   1f06c:	ldp	x2, x1, [x7, #64]
   1f070:	and	x1, x1, x3
   1f074:	and	x2, x2, x6
   1f078:	orr	x5, x5, x1
   1f07c:	ldr	x1, [x7, #48]
   1f080:	orr	x4, x4, x2
   1f084:	and	x1, x1, x6
   1f088:	bic	x25, x1, x4
   1f08c:	ldr	x1, [x7, #56]
   1f090:	and	x1, x1, x3
   1f094:	bic	x27, x1, x5
   1f098:	orr	x1, x25, x27
   1f09c:	cbz	x1, 1f6d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10e8>
   1f0a0:	ldr	x1, [x29, #280]
   1f0a4:	mov	x24, x25
   1f0a8:	mov	w20, #0x0                   	// #0
   1f0ac:	mov	x25, x27
   1f0b0:	add	x1, x26, x1
   1f0b4:	str	x1, [x29, #272]
   1f0b8:	ldr	x1, [x29, #304]
   1f0bc:	mov	x27, x26
   1f0c0:	str	x1, [x29, #288]
   1f0c4:	cmn	w0, #0x1
   1f0c8:	ldr	x26, [x29, #184]
   1f0cc:	b.eq	1f270 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc88>  // b.none
   1f0d0:	mov	w1, #0x18                  	// #24
   1f0d4:	ldr	x9, [x27, #32]
   1f0d8:	ldr	w3, [x29, #348]
   1f0dc:	umull	x0, w0, w1
   1f0e0:	ldr	x1, [x27, #8]
   1f0e4:	str	w3, [x29, #328]
   1f0e8:	ldr	w2, [x1, #12]
   1f0ec:	ldr	x1, [x29, #312]
   1f0f0:	add	x28, x1, x0
   1f0f4:	ldr	w0, [x1, x0]
   1f0f8:	ldr	w19, [x28, #4]
   1f0fc:	ldr	x1, [x27, #64]
   1f100:	str	w0, [x29, #320]
   1f104:	mov	w0, #0x24                  	// #36
   1f108:	umaddl	x23, w19, w0, x9
   1f10c:	mov	w0, w3
   1f110:	cbz	x1, 1f124 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xb3c>
   1f114:	ldr	w0, [x23, #28]
   1f118:	cmp	w0, #0x1
   1f11c:	mov	w0, w3
   1f120:	b.eq	1fcf8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1710>  // b.none
   1f124:	madd	w19, w19, w2, w0
   1f128:	ldr	x0, [x27, #56]
   1f12c:	mov	x21, x26
   1f130:	mov	x22, x25
   1f134:	mov	x26, x28
   1f138:	add	x19, x0, x19, lsl #4
   1f13c:	ldr	x0, [x28, #16]
   1f140:	cbz	x0, 1f448 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe60>
   1f144:	ldr	w1, [x23, #12]
   1f148:	rbit	x0, x0
   1f14c:	ldr	x2, [x29, #320]
   1f150:	clz	x0, x0
   1f154:	ldr	w4, [x23]
   1f158:	bfxil	x21, x2, #0, #32
   1f15c:	add	w2, w4, w0
   1f160:	cbnz	w1, 1f290 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xca8>
   1f164:	ldr	x0, [x27, #48]
   1f168:	ldr	w1, [x0, x2, lsl #2]
   1f16c:	bfi	x21, x1, #32, #32
   1f170:	mov	x0, x27
   1f174:	mov	x1, x21
   1f178:	bl	1aac8 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f17c:	rbit	x2, x22
   1f180:	rbit	x1, x24
   1f184:	clz	x2, x2
   1f188:	cmp	x24, #0x0
   1f18c:	clz	x1, x1
   1f190:	add	w2, w2, #0x40
   1f194:	csel	w2, w2, w1, eq	// eq = none
   1f198:	ldr	w6, [x19, #8]
   1f19c:	ldr	w1, [x26, #12]
   1f1a0:	subs	x28, x24, #0x1
   1f1a4:	ldr	x10, [x27]
   1f1a8:	mov	x3, x0
   1f1ac:	add	w6, w6, w1
   1f1b0:	ldr	w1, [x29, #328]
   1f1b4:	ldr	x0, [x29, #336]
   1f1b8:	sbfiz	x7, x20, #5, #32
   1f1bc:	strb	wzr, [sp]
   1f1c0:	sbc	x25, x22, xzr
   1f1c4:	add	x7, x0, x7
   1f1c8:	mov	w5, #0x0                   	// #0
   1f1cc:	mov	w4, #0x0                   	// #0
   1f1d0:	mov	x0, x10
   1f1d4:	bl	2a0d8 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1f1d8:	and	x28, x24, x28
   1f1dc:	ldr	w1, [x26, #12]
   1f1e0:	and	x25, x22, x25
   1f1e4:	ldr	w2, [x19, #12]
   1f1e8:	mov	x24, x28
   1f1ec:	add	w1, w1, #0x1
   1f1f0:	str	w1, [x26, #12]
   1f1f4:	mov	x22, x25
   1f1f8:	add	w20, w20, w0
   1f1fc:	cmp	w1, w2
   1f200:	b.eq	1f2b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xcc8>  // b.none
   1f204:	ldr	x0, [x26, #16]
   1f208:	orr	x28, x28, x25
   1f20c:	cbnz	x28, 1f140 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xb58>
   1f210:	mov	x26, x21
   1f214:	mov	x25, x22
   1f218:	cbnz	x0, 1f6c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10dc>
   1f21c:	ldr	x1, [x29, #288]
   1f220:	mov	w2, #0x18                  	// #24
   1f224:	ldr	x3, [x29, #312]
   1f228:	ldr	w0, [x1]
   1f22c:	umaddl	x0, w0, w2, x3
   1f230:	ldr	w0, [x0, #8]
   1f234:	str	w0, [x1]
   1f238:	cmn	w0, #0x1
   1f23c:	b.eq	1f6a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10c0>  // b.none
   1f240:	ldr	x1, [x29, #272]
   1f244:	ldr	w0, [x1, #1960]
   1f248:	add	w0, w0, #0x1
   1f24c:	str	w0, [x1, #1960]
   1f250:	orr	x0, x24, x25
   1f254:	cbz	x0, 1f6c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10dc>
   1f258:	ldr	x0, [x29, #304]
   1f25c:	ldr	x1, [x29, #304]
   1f260:	str	x1, [x29, #288]
   1f264:	ldr	w0, [x0]
   1f268:	cmn	w0, #0x1
   1f26c:	b.ne	1f0d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xae8>  // b.any
   1f270:	ldr	w0, [x1, #24]
   1f274:	cmn	w0, #0x1
   1f278:	b.eq	1f6c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10dc>  // b.none
   1f27c:	ldr	x1, [x29, #232]
   1f280:	str	x1, [x29, #288]
   1f284:	ldr	w0, [x1]
   1f288:	b	1f0d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xae8>
   1f28c:	nop
   1f290:	udiv	w2, w0, w1
   1f294:	ldp	w5, w6, [x23, #4]
   1f298:	msub	w0, w2, w1, w0
   1f29c:	mul	w0, w0, w6
   1f2a0:	madd	w0, w2, w5, w0
   1f2a4:	add	w1, w0, w4
   1f2a8:	b	1f16c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xb84>
   1f2ac:	nop
   1f2b0:	ldr	x1, [x26, #16]
   1f2b4:	str	wzr, [x26, #12]
   1f2b8:	sub	x0, x1, #0x1
   1f2bc:	and	x0, x0, x1
   1f2c0:	str	x0, [x26, #16]
   1f2c4:	b	1f208 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc20>
   1f2c8:	udiv	w2, w1, w0
   1f2cc:	msub	w0, w2, w0, w1
   1f2d0:	ldr	w1, [x24, #8]
   1f2d4:	mul	w0, w0, w1
   1f2d8:	ldr	w1, [x24, #4]
   1f2dc:	madd	w0, w2, w1, w0
   1f2e0:	add	w0, w0, w3
   1f2e4:	b	1ec30 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   1f2e8:	cbnz	w9, 1f598 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfb0>
   1f2ec:	cbz	w8, 1f3d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xdf0>
   1f2f0:	ldr	x2, [x29, #208]
   1f2f4:	mov	x19, #0x0                   	// #0
   1f2f8:	mov	x20, #0x0                   	// #0
   1f2fc:	mov	x15, #0x1                   	// #1
   1f300:	ldp	x17, x16, [x2, #128]
   1f304:	rbit	x2, x1
   1f308:	rbit	x3, x0
   1f30c:	clz	x2, x2
   1f310:	cmp	x0, #0x0
   1f314:	clz	x3, x3
   1f318:	add	w2, w2, #0x40
   1f31c:	csel	w2, w2, w3, eq	// eq = none
   1f320:	subs	x3, x0, #0x1
   1f324:	sub	w6, w2, #0x40
   1f328:	sbc	x5, x1, xzr
   1f32c:	cmp	w6, #0x0
   1f330:	lsl	x2, x15, x2
   1f334:	lsl	x4, x15, x6
   1f338:	csel	x4, x4, xzr, ge	// ge = tcont
   1f33c:	fmov	d0, x4
   1f340:	csel	x2, xzr, x2, ge	// ge = tcont
   1f344:	and	x3, x0, x3
   1f348:	and	x5, x1, x5
   1f34c:	cnt	v1.8b, v0.8b
   1f350:	fmov	d0, x2
   1f354:	and	x6, x2, x17
   1f358:	and	x7, x4, x16
   1f35c:	mov	x0, x3
   1f360:	cnt	v0.8b, v0.8b
   1f364:	mov	x1, x5
   1f368:	orr	x6, x6, x7
   1f36c:	cbnz	x6, 1f3cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xde4>
   1f370:	ldp	x6, x7, [x27, #48]
   1f374:	addv	b2, v0.8b
   1f378:	addv	b3, v1.8b
   1f37c:	and	x7, x7, x4
   1f380:	fmov	d0, x7
   1f384:	and	x6, x6, x2
   1f388:	cnt	v1.8b, v0.8b
   1f38c:	fmov	d0, x6
   1f390:	umov	w7, v2.b[0]
   1f394:	cnt	v0.8b, v0.8b
   1f398:	umov	w6, v3.b[0]
   1f39c:	addv	b1, v1.8b
   1f3a0:	addv	b0, v0.8b
   1f3a4:	and	x6, x6, #0xff
   1f3a8:	add	w7, w6, w7, uxtb
   1f3ac:	umov	w11, v1.b[0]
   1f3b0:	umov	w6, v0.b[0]
   1f3b4:	and	x11, x11, #0xff
   1f3b8:	add	w6, w11, w6, uxtb
   1f3bc:	cmp	w7, w6
   1f3c0:	b.ne	1f3cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xde4>  // b.any
   1f3c4:	orr	x19, x19, x2
   1f3c8:	orr	x20, x20, x4
   1f3cc:	orr	x3, x3, x5
   1f3d0:	cbnz	x3, 1f304 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd1c>
   1f3d4:	b	1eda0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7b8>
   1f3d8:	subs	x2, x0, #0x1
   1f3dc:	and	x0, x0, x2
   1f3e0:	sbc	x2, x1, xzr
   1f3e4:	and	x1, x1, x2
   1f3e8:	orr	x2, x0, x1
   1f3ec:	cbnz	x2, 1f3d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xdf0>
   1f3f0:	ldr	x0, [x26, #16]
   1f3f4:	cbz	x0, 1efb8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9d0>
   1f3f8:	b	1f028 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa40>
   1f3fc:	nop
   1f400:	mov	x28, x26
   1f404:	ldr	x27, [x29, #272]
   1f408:	b	1efb8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9d0>
   1f40c:	nop
   1f410:	ldrb	w5, [x24, #33]
   1f414:	mov	w6, w1
   1f418:	mov	w1, w6
   1f41c:	cbnz	w5, 1ebf0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x608>
   1f420:	ldr	w1, [x29, #328]
   1f424:	mov	w5, #0x18                  	// #24
   1f428:	umaddl	x3, w1, w5, x3
   1f42c:	ldr	w1, [x3, #20]
   1f430:	add	w3, w6, w4
   1f434:	cmp	w6, w1
   1f438:	sub	w3, w3, w1
   1f43c:	sub	w1, w6, w1
   1f440:	csel	w1, w1, w3, cs	// cs = hs, nlast
   1f444:	b	1ebf0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x608>
   1f448:	mov	x26, x21
   1f44c:	mov	x25, x22
   1f450:	b	1f21c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc34>
   1f454:	nop
   1f458:	cbnz	w9, 1fdd8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x17f0>
   1f45c:	cbnz	w8, 20a58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2470>
   1f460:	mov	x1, x19
   1f464:	mov	x2, x20
   1f468:	subs	x3, x1, #0x1
   1f46c:	and	x1, x1, x3
   1f470:	sbc	x3, x2, xzr
   1f474:	and	x2, x2, x3
   1f478:	orr	x3, x1, x2
   1f47c:	cbnz	x3, 1f468 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe80>
   1f480:	b	1ee80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x898>
   1f484:	nop
   1f488:	cbnz	w8, 200b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ad0>
   1f48c:	mov	x19, #0x0                   	// #0
   1f490:	mov	x20, #0x0                   	// #0
   1f494:	mov	x15, #0x1                   	// #1
   1f498:	rbit	x2, x1
   1f49c:	rbit	x3, x0
   1f4a0:	clz	x2, x2
   1f4a4:	cmp	x0, #0x0
   1f4a8:	clz	x3, x3
   1f4ac:	add	w2, w2, #0x40
   1f4b0:	csel	w2, w2, w3, eq	// eq = none
   1f4b4:	subs	x4, x0, #0x1
   1f4b8:	sub	w6, w2, #0x3e
   1f4bc:	sbc	x5, x1, xzr
   1f4c0:	add	w3, w2, #0x2
   1f4c4:	cmp	w6, #0x0
   1f4c8:	lsl	x11, x15, x6
   1f4cc:	csel	x11, x11, xzr, ge	// ge = tcont
   1f4d0:	fmov	d0, x11
   1f4d4:	and	x4, x0, x4
   1f4d8:	and	x5, x1, x5
   1f4dc:	lsl	x3, x15, x3
   1f4e0:	csel	x3, xzr, x3, ge	// ge = tcont
   1f4e4:	cnt	v1.8b, v0.8b
   1f4e8:	mov	x0, x4
   1f4ec:	mov	x1, x5
   1f4f0:	orr	x6, x3, x11
   1f4f4:	cbz	x6, 1f588 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfa0>
   1f4f8:	ldp	x6, x7, [x27, #64]
   1f4fc:	fmov	d0, x3
   1f500:	addv	b1, v1.8b
   1f504:	and	x6, x6, x3
   1f508:	and	x7, x7, x11
   1f50c:	cnt	v0.8b, v0.8b
   1f510:	orr	x6, x6, x7
   1f514:	cbnz	x6, 1f588 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfa0>
   1f518:	ldp	x6, x7, [x27, #48]
   1f51c:	addv	b2, v0.8b
   1f520:	and	x11, x7, x11
   1f524:	fmov	d0, x11
   1f528:	and	x6, x6, x3
   1f52c:	umov	w3, v1.b[0]
   1f530:	cnt	v1.8b, v0.8b
   1f534:	fmov	d0, x6
   1f538:	umov	w6, v2.b[0]
   1f53c:	cnt	v0.8b, v0.8b
   1f540:	and	x3, x3, #0xff
   1f544:	addv	b1, v1.8b
   1f548:	add	w3, w3, w6, uxtb
   1f54c:	addv	b0, v0.8b
   1f550:	umov	w7, v1.b[0]
   1f554:	umov	w6, v0.b[0]
   1f558:	and	x7, x7, #0xff
   1f55c:	add	w6, w7, w6, uxtb
   1f560:	cmp	w3, w6
   1f564:	b.ne	1f588 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfa0>  // b.any
   1f568:	sub	w6, w2, #0x40
   1f56c:	lsl	x2, x15, x2
   1f570:	cmp	w6, #0x0
   1f574:	lsl	x3, x15, x6
   1f578:	csel	x2, xzr, x2, ge	// ge = tcont
   1f57c:	csel	x3, x3, xzr, ge	// ge = tcont
   1f580:	orr	x19, x19, x2
   1f584:	orr	x20, x20, x3
   1f588:	orr	x4, x4, x5
   1f58c:	cbnz	x4, 1f498 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb0>
   1f590:	b	1eda0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7b8>
   1f594:	nop
   1f598:	cbnz	w8, 1fe80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1898>
   1f59c:	mov	x19, #0x0                   	// #0
   1f5a0:	mov	x20, #0x0                   	// #0
   1f5a4:	mov	x15, #0x1                   	// #1
   1f5a8:	rbit	x2, x1
   1f5ac:	rbit	x3, x0
   1f5b0:	clz	x2, x2
   1f5b4:	cmp	x0, #0x0
   1f5b8:	clz	x3, x3
   1f5bc:	add	w2, w2, #0x40
   1f5c0:	csel	w2, w2, w3, eq	// eq = none
   1f5c4:	subs	x4, x0, #0x1
   1f5c8:	sub	w6, w2, #0x3f
   1f5cc:	sbc	x5, x1, xzr
   1f5d0:	add	w3, w2, #0x1
   1f5d4:	cmp	w6, #0x0
   1f5d8:	lsl	x11, x15, x6
   1f5dc:	csel	x11, x11, xzr, ge	// ge = tcont
   1f5e0:	fmov	d0, x11
   1f5e4:	and	x4, x0, x4
   1f5e8:	and	x5, x1, x5
   1f5ec:	lsl	x3, x15, x3
   1f5f0:	csel	x3, xzr, x3, ge	// ge = tcont
   1f5f4:	cnt	v1.8b, v0.8b
   1f5f8:	mov	x0, x4
   1f5fc:	mov	x1, x5
   1f600:	orr	x6, x3, x11
   1f604:	cbz	x6, 1f698 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10b0>
   1f608:	ldp	x6, x7, [x27, #64]
   1f60c:	fmov	d0, x3
   1f610:	addv	b1, v1.8b
   1f614:	and	x6, x6, x3
   1f618:	and	x7, x7, x11
   1f61c:	cnt	v0.8b, v0.8b
   1f620:	orr	x6, x6, x7
   1f624:	cbnz	x6, 1f698 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10b0>
   1f628:	ldp	x6, x7, [x27, #48]
   1f62c:	addv	b2, v0.8b
   1f630:	and	x11, x7, x11
   1f634:	fmov	d0, x11
   1f638:	and	x6, x6, x3
   1f63c:	umov	w3, v1.b[0]
   1f640:	cnt	v1.8b, v0.8b
   1f644:	fmov	d0, x6
   1f648:	umov	w6, v2.b[0]
   1f64c:	cnt	v0.8b, v0.8b
   1f650:	and	x3, x3, #0xff
   1f654:	addv	b1, v1.8b
   1f658:	add	w3, w3, w6, uxtb
   1f65c:	addv	b0, v0.8b
   1f660:	umov	w7, v1.b[0]
   1f664:	umov	w6, v0.b[0]
   1f668:	and	x7, x7, #0xff
   1f66c:	add	w6, w7, w6, uxtb
   1f670:	cmp	w3, w6
   1f674:	b.ne	1f698 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10b0>  // b.any
   1f678:	sub	w6, w2, #0x40
   1f67c:	lsl	x2, x15, x2
   1f680:	cmp	w6, #0x0
   1f684:	lsl	x3, x15, x6
   1f688:	csel	x2, xzr, x2, ge	// ge = tcont
   1f68c:	csel	x3, x3, xzr, ge	// ge = tcont
   1f690:	orr	x19, x19, x2
   1f694:	orr	x20, x20, x3
   1f698:	orr	x4, x4, x5
   1f69c:	cbnz	x4, 1f5a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfc0>
   1f6a0:	b	1eda0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7b8>
   1f6a4:	nop
   1f6a8:	ldr	x2, [x29, #272]
   1f6ac:	str	w0, [x1, #4]
   1f6b0:	orr	x0, x24, x25
   1f6b4:	ldr	w1, [x2, #1960]
   1f6b8:	add	w1, w1, #0x1
   1f6bc:	str	w1, [x2, #1960]
   1f6c0:	cbnz	x0, 1f258 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc70>
   1f6c4:	str	x26, [x29, #184]
   1f6c8:	mov	x26, x27
   1f6cc:	cbnz	w20, 1f918 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1330>
   1f6d0:	mov	w1, #0x0                   	// #0
   1f6d4:	ldrb	w0, [x29, #367]
   1f6d8:	orr	w0, w1, w0
   1f6dc:	strb	w0, [x29, #367]
   1f6e0:	ldr	x0, [x29, #304]
   1f6e4:	ldr	w0, [x0, #32]
   1f6e8:	cmn	w0, #0x1
   1f6ec:	b.eq	1fa00 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1418>  // b.none
   1f6f0:	ldr	x0, [x29, #304]
   1f6f4:	ldr	w0, [x0, #8]
   1f6f8:	ldr	x3, [x29, #248]
   1f6fc:	ldr	x4, [x3, #32]
   1f700:	ldr	x5, [x3, #40]
   1f704:	ldr	x2, [x3, #48]
   1f708:	ldr	x1, [x3, #56]
   1f70c:	and	x2, x2, x4
   1f710:	and	x1, x1, x5
   1f714:	ldp	x4, x5, [x29, #416]
   1f718:	bic	x25, x2, x4
   1f71c:	bic	x23, x1, x5
   1f720:	orr	x1, x25, x23
   1f724:	cbz	x1, 201cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1be4>
   1f728:	cmn	w0, #0x1
   1f72c:	ldr	x0, [x29, #264]
   1f730:	str	x0, [x29, #288]
   1f734:	mov	x28, x23
   1f738:	mov	w20, #0x0                   	// #0
   1f73c:	mov	x23, x25
   1f740:	mov	x25, x26
   1f744:	ldr	x26, [x29, #176]
   1f748:	b.eq	1f8fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1314>  // b.none
   1f74c:	ldr	w0, [x0]
   1f750:	mov	w1, #0x18                  	// #24
   1f754:	ldr	x9, [x25, #32]
   1f758:	ldr	w3, [x29, #348]
   1f75c:	str	w3, [x29, #328]
   1f760:	umull	x0, w0, w1
   1f764:	ldr	x1, [x25, #8]
   1f768:	ldr	w2, [x1, #12]
   1f76c:	ldr	x1, [x29, #312]
   1f770:	add	x24, x1, x0
   1f774:	ldr	w0, [x1, x0]
   1f778:	ldr	w19, [x24, #4]
   1f77c:	ldr	x1, [x25, #64]
   1f780:	str	w0, [x29, #320]
   1f784:	mov	w0, #0x24                  	// #36
   1f788:	umaddl	x27, w19, w0, x9
   1f78c:	mov	w0, w3
   1f790:	cbz	x1, 1f7a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11bc>
   1f794:	ldr	w0, [x27, #28]
   1f798:	cmp	w0, #0x1
   1f79c:	mov	w0, w3
   1f7a0:	b.eq	1fcc0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x16d8>  // b.none
   1f7a4:	madd	w19, w19, w2, w0
   1f7a8:	ldr	x0, [x25, #56]
   1f7ac:	mov	x22, x28
   1f7b0:	mov	x21, x26
   1f7b4:	mov	x28, x24
   1f7b8:	add	x19, x0, x19, lsl #4
   1f7bc:	ldr	x0, [x24, #16]
   1f7c0:	mov	x24, x27
   1f7c4:	cbz	x0, 1fcb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x16c8>
   1f7c8:	ldr	w1, [x24, #12]
   1f7cc:	rbit	x0, x0
   1f7d0:	ldr	x2, [x29, #320]
   1f7d4:	clz	x0, x0
   1f7d8:	ldr	w4, [x24]
   1f7dc:	bfxil	x21, x2, #0, #32
   1f7e0:	add	w2, w4, w0
   1f7e4:	cbnz	w1, 1fc78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1690>
   1f7e8:	ldr	x0, [x25, #48]
   1f7ec:	ldr	w1, [x0, x2, lsl #2]
   1f7f0:	bfi	x21, x1, #32, #32
   1f7f4:	mov	x0, x25
   1f7f8:	mov	x1, x21
   1f7fc:	bl	1aac8 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f800:	rbit	x2, x22
   1f804:	rbit	x1, x23
   1f808:	clz	x2, x2
   1f80c:	cmp	x23, #0x0
   1f810:	clz	x1, x1
   1f814:	add	w2, w2, #0x40
   1f818:	csel	w2, w2, w1, eq	// eq = none
   1f81c:	ldr	w6, [x19, #8]
   1f820:	ldr	w1, [x28, #12]
   1f824:	subs	x27, x23, #0x1
   1f828:	ldr	x10, [x25]
   1f82c:	mov	x3, x0
   1f830:	add	w6, w6, w1
   1f834:	ldr	w1, [x29, #328]
   1f838:	ldr	x0, [x29, #336]
   1f83c:	sbfiz	x7, x20, #5, #32
   1f840:	strb	wzr, [sp]
   1f844:	sbc	x26, x22, xzr
   1f848:	add	x7, x0, x7
   1f84c:	mov	w5, #0x0                   	// #0
   1f850:	mov	w4, #0x1                   	// #1
   1f854:	mov	x0, x10
   1f858:	bl	2a0d8 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1f85c:	and	x27, x23, x27
   1f860:	ldr	w1, [x28, #12]
   1f864:	and	x26, x22, x26
   1f868:	ldr	w2, [x19, #12]
   1f86c:	mov	x23, x27
   1f870:	add	w1, w1, #0x1
   1f874:	str	w1, [x28, #12]
   1f878:	mov	x22, x26
   1f87c:	add	w20, w20, w0
   1f880:	cmp	w1, w2
   1f884:	b.eq	1fc98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x16b0>  // b.none
   1f888:	ldr	x0, [x28, #16]
   1f88c:	orr	x27, x27, x26
   1f890:	cbnz	x27, 1f7c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11dc>
   1f894:	mov	x26, x21
   1f898:	mov	x28, x22
   1f89c:	cbnz	x0, 201c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1bd8>
   1f8a0:	ldr	x1, [x29, #288]
   1f8a4:	mov	w2, #0x18                  	// #24
   1f8a8:	ldr	x3, [x29, #312]
   1f8ac:	ldr	w0, [x1]
   1f8b0:	umaddl	x0, w0, w2, x3
   1f8b4:	ldr	w0, [x0, #8]
   1f8b8:	str	w0, [x1]
   1f8bc:	cmn	w0, #0x1
   1f8c0:	b.ne	1f8c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12e0>  // b.any
   1f8c4:	str	w0, [x1, #4]
   1f8c8:	ldr	x0, [x29, #280]
   1f8cc:	add	x2, x25, x0
   1f8d0:	orr	x0, x23, x28
   1f8d4:	ldr	w1, [x2, #1960]
   1f8d8:	add	w1, w1, #0x1
   1f8dc:	str	w1, [x2, #1960]
   1f8e0:	cbz	x0, 201c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1bd8>
   1f8e4:	ldr	x0, [x29, #304]
   1f8e8:	ldr	w0, [x0, #8]
   1f8ec:	cmn	w0, #0x1
   1f8f0:	ldr	x0, [x29, #264]
   1f8f4:	str	x0, [x29, #288]
   1f8f8:	b.ne	1f74c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1164>  // b.any
   1f8fc:	ldr	x0, [x29, #304]
   1f900:	ldr	w0, [x0, #32]
   1f904:	cmn	w0, #0x1
   1f908:	b.eq	201c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1bd8>  // b.none
   1f90c:	ldr	x0, [x29, #240]
   1f910:	str	x0, [x29, #288]
   1f914:	b	1f74c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1164>
   1f918:	dsb	st
   1f91c:	ldr	x23, [x29, #392]
   1f920:	mov	x21, #0x0                   	// #0
   1f924:	ldr	x0, [x23, #16]
   1f928:	cbz	x0, 1f934 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x134c>
   1f92c:	bl	bae0 <get_sys_cnt_aicpu()>
   1f930:	mov	x21, x0
   1f934:	cmp	w20, #0x0
   1f938:	b.le	1f9e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13f8>
   1f93c:	ldr	x0, [x29, #408]
   1f940:	sub	w19, w20, #0x1
   1f944:	mov	w1, #0x20                  	// #32
   1f948:	mov	x20, #0x3e0                 	// #992
   1f94c:	ldr	w22, [x0]
   1f950:	add	x0, x23, #0x20
   1f954:	umaddl	x19, w19, w1, x0
   1f958:	lsl	w0, w22, #4
   1f95c:	add	x20, x20, w0, sxtw #4
   1f960:	b	1f980 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1398>
   1f964:	nop
   1f968:	ldr	w1, [x23, #8]
   1f96c:	ldr	x0, [x23], #32
   1f970:	add	x0, x0, #0xa0
   1f974:	bl	abd8 <reg_store_release(unsigned int volatile*, unsigned int)>
   1f978:	cmp	x23, x19
   1f97c:	b.eq	1f9e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13f8>  // b.none
   1f980:	ldr	x0, [x23, #16]
   1f984:	cbz	x0, 1f98c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13a4>
   1f988:	str	x21, [x0]
   1f98c:	ldr	w25, [x23, #24]
   1f990:	cmp	w25, #0xf
   1f994:	b.hi	1f968 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1380>  // b.pmore
   1f998:	bl	15d28 <get_platform_phase_base>
   1f99c:	cmp	x0, #0x0
   1f9a0:	ccmp	w22, #0x5, #0x2, ne	// ne = any
   1f9a4:	b.hi	1f968 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1380>  // b.pmore
   1f9a8:	adds	x27, x0, x20
   1f9ac:	b.eq	1f968 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1380>  // b.none
   1f9b0:	sbfiz	x25, x25, #4, #32
   1f9b4:	bl	bae0 <get_sys_cnt_aicpu()>
   1f9b8:	ldr	x1, [x27, x25]
   1f9bc:	cmp	x0, x1
   1f9c0:	b.cs	1f968 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1380>  // b.hs, b.nlast
   1f9c4:	ldr	w1, [x23, #8]
   1f9c8:	str	x0, [x27, x25]
   1f9cc:	ldr	x0, [x23], #32
   1f9d0:	add	x0, x0, #0xa0
   1f9d4:	bl	abd8 <reg_store_release(unsigned int volatile*, unsigned int)>
   1f9d8:	cmp	x23, x19
   1f9dc:	b.ne	1f980 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1398>  // b.any
   1f9e0:	ldrb	w0, [x29, #367]
   1f9e4:	mov	w1, #0x1                   	// #1
   1f9e8:	orr	w0, w1, w0
   1f9ec:	strb	w0, [x29, #367]
   1f9f0:	ldr	x0, [x29, #304]
   1f9f4:	ldr	w0, [x0, #32]
   1f9f8:	cmn	w0, #0x1
   1f9fc:	b.ne	1f6f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1108>  // b.any
   1fa00:	ldr	w1, [x29, #348]
   1fa04:	mov	w2, #0xc0                  	// #192
   1fa08:	umaddl	x1, w1, w2, x26
   1fa0c:	add	x1, x1, #0x280
   1fa10:	ldr	w2, [x1]
   1fa14:	cmn	w2, #0x1
   1fa18:	b.eq	1fa88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14a0>  // b.none
   1fa1c:	ldaxr	w5, [x1]
   1fa20:	stxr	w2, w0, [x1]
   1fa24:	cbnz	w2, 1fa1c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1434>
   1fa28:	cmn	w5, #0x1
   1fa2c:	b.eq	1fa88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14a0>  // b.none
   1fa30:	mov	w1, w5
   1fa34:	mov	w4, #0x18                  	// #24
   1fa38:	ldr	x6, [x29, #312]
   1fa3c:	b	1fa44 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x145c>
   1fa40:	mov	w1, w3
   1fa44:	umaddl	x2, w1, w4, x6
   1fa48:	ldr	w3, [x2, #8]
   1fa4c:	str	w0, [x2, #8]
   1fa50:	mov	w0, w1
   1fa54:	cmn	w3, #0x1
   1fa58:	b.ne	1fa40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1458>  // b.any
   1fa5c:	ldr	x0, [x29, #304]
   1fa60:	ldr	w0, [x0, #32]
   1fa64:	cmn	w0, #0x1
   1fa68:	ldr	x0, [x29, #304]
   1fa6c:	b.eq	213b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2dc8>  // b.none
   1fa70:	ldr	w0, [x0, #36]
   1fa74:	ldr	x2, [x29, #312]
   1fa78:	umaddl	x4, w0, w4, x2
   1fa7c:	ldr	x0, [x29, #304]
   1fa80:	str	w1, [x4, #8]
   1fa84:	str	w5, [x0, #36]
   1fa88:	ldr	x1, [x29, #304]
   1fa8c:	ldr	w0, [x1, #8]
   1fa90:	cmn	w0, #0x1
   1fa94:	b.ne	1f6f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1110>  // b.any
   1fa98:	ldr	w1, [x1, #32]
   1fa9c:	cmn	w1, #0x1
   1faa0:	mov	w1, #0x0                   	// #0
   1faa4:	b.ne	1f6f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1110>  // b.any
   1faa8:	ldrb	w0, [x29, #367]
   1faac:	orr	w0, w1, w0
   1fab0:	strb	w0, [x29, #367]
   1fab4:	ldr	x0, [x29, #304]
   1fab8:	ldr	w0, [x0, #24]
   1fabc:	cmn	w0, #0x1
   1fac0:	b.ne	201ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c04>  // b.any
   1fac4:	ldr	w1, [x29, #348]
   1fac8:	mov	w2, #0xc0                  	// #192
   1facc:	umaddl	x1, w1, w2, x26
   1fad0:	add	x1, x1, #0x240
   1fad4:	ldr	w2, [x1]
   1fad8:	cmn	w2, #0x1
   1fadc:	b.eq	1fb4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1564>  // b.none
   1fae0:	ldaxr	w5, [x1]
   1fae4:	stxr	w2, w0, [x1]
   1fae8:	cbnz	w2, 1fae0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14f8>
   1faec:	cmn	w5, #0x1
   1faf0:	b.eq	1fb4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1564>  // b.none
   1faf4:	mov	w1, w5
   1faf8:	mov	w4, #0x18                  	// #24
   1fafc:	ldr	x6, [x29, #312]
   1fb00:	b	1fb08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1520>
   1fb04:	mov	w1, w3
   1fb08:	umaddl	x2, w1, w4, x6
   1fb0c:	ldr	w3, [x2, #8]
   1fb10:	str	w0, [x2, #8]
   1fb14:	mov	w0, w1
   1fb18:	cmn	w3, #0x1
   1fb1c:	b.ne	1fb04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x151c>  // b.any
   1fb20:	ldr	x0, [x29, #304]
   1fb24:	ldr	w0, [x0, #24]
   1fb28:	cmn	w0, #0x1
   1fb2c:	ldr	x0, [x29, #304]
   1fb30:	b.eq	213b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2dd0>  // b.none
   1fb34:	ldr	w0, [x0, #28]
   1fb38:	ldr	x2, [x29, #312]
   1fb3c:	umaddl	x4, w0, w4, x2
   1fb40:	ldr	x0, [x29, #304]
   1fb44:	str	w1, [x4, #8]
   1fb48:	str	w5, [x0, #28]
   1fb4c:	ldr	x1, [x29, #304]
   1fb50:	ldr	w0, [x1]
   1fb54:	cmn	w0, #0x1
   1fb58:	b.ne	201f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c0c>  // b.any
   1fb5c:	ldr	w1, [x1, #24]
   1fb60:	cmn	w1, #0x1
   1fb64:	mov	w1, #0x0                   	// #0
   1fb68:	b.ne	201f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c0c>  // b.any
   1fb6c:	ldrb	w0, [x29, #367]
   1fb70:	orr	w0, w1, w0
   1fb74:	strb	w0, [x29, #367]
   1fb78:	ldr	x0, [x29, #304]
   1fb7c:	ldr	w0, [x0, #32]
   1fb80:	cmn	w0, #0x1
   1fb84:	b.ne	20594 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fac>  // b.any
   1fb88:	ldr	w1, [x29, #348]
   1fb8c:	mov	w2, #0xc0                  	// #192
   1fb90:	umaddl	x1, w1, w2, x26
   1fb94:	add	x1, x1, #0x280
   1fb98:	ldr	w2, [x1]
   1fb9c:	cmn	w2, #0x1
   1fba0:	b.eq	1fc10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1628>  // b.none
   1fba4:	ldaxr	w5, [x1]
   1fba8:	stxr	w2, w0, [x1]
   1fbac:	cbnz	w2, 1fba4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x15bc>
   1fbb0:	cmn	w5, #0x1
   1fbb4:	b.eq	1fc10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1628>  // b.none
   1fbb8:	mov	w1, w5
   1fbbc:	mov	w4, #0x18                  	// #24
   1fbc0:	ldr	x6, [x29, #312]
   1fbc4:	b	1fbcc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x15e4>
   1fbc8:	mov	w1, w3
   1fbcc:	umaddl	x2, w1, w4, x6
   1fbd0:	ldr	w3, [x2, #8]
   1fbd4:	str	w0, [x2, #8]
   1fbd8:	mov	w0, w1
   1fbdc:	cmn	w3, #0x1
   1fbe0:	b.ne	1fbc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x15e0>  // b.any
   1fbe4:	ldr	x0, [x29, #304]
   1fbe8:	ldr	w0, [x0, #32]
   1fbec:	cmn	w0, #0x1
   1fbf0:	ldr	x0, [x29, #304]
   1fbf4:	b.eq	21270 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c88>  // b.none
   1fbf8:	ldr	w0, [x0, #36]
   1fbfc:	ldr	x2, [x29, #312]
   1fc00:	umaddl	x4, w0, w4, x2
   1fc04:	ldr	x0, [x29, #304]
   1fc08:	str	w1, [x4, #8]
   1fc0c:	str	w5, [x0, #36]
   1fc10:	ldr	x1, [x29, #304]
   1fc14:	ldr	w0, [x1, #8]
   1fc18:	cmn	w0, #0x1
   1fc1c:	b.ne	2059c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fb4>  // b.any
   1fc20:	ldr	w1, [x1, #32]
   1fc24:	cmn	w1, #0x1
   1fc28:	b.ne	2059c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fb4>  // b.any
   1fc2c:	ldrb	w0, [x29, #367]
   1fc30:	strb	w0, [x29, #367]
   1fc34:	cbz	w0, 20930 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2348>
   1fc38:	ldr	x0, [x26]
   1fc3c:	add	x1, x0, #0x5f, lsl #12
   1fc40:	add	x1, x1, #0xdcc
   1fc44:	ldarb	w1, [x1]
   1fc48:	tst	w1, #0xff
   1fc4c:	b.eq	1e790 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a8>  // b.none
   1fc50:	ldr	w0, [x29, #368]
   1fc54:	ldp	x19, x20, [sp, #32]
   1fc58:	ldp	x21, x22, [sp, #48]
   1fc5c:	ldp	x23, x24, [sp, #64]
   1fc60:	ldp	x25, x26, [sp, #80]
   1fc64:	ldp	x27, x28, [sp, #96]
   1fc68:	ldp	x29, x30, [sp, #16]
   1fc6c:	add	sp, sp, #0xaf0
   1fc70:	ret
   1fc74:	nop
   1fc78:	udiv	w2, w0, w1
   1fc7c:	ldp	w5, w6, [x24, #4]
   1fc80:	msub	w0, w2, w1, w0
   1fc84:	mul	w0, w0, w6
   1fc88:	madd	w0, w2, w5, w0
   1fc8c:	add	w1, w0, w4
   1fc90:	b	1f7f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1208>
   1fc94:	nop
   1fc98:	ldr	x1, [x28, #16]
   1fc9c:	str	wzr, [x28, #12]
   1fca0:	sub	x0, x1, #0x1
   1fca4:	and	x0, x0, x1
   1fca8:	str	x0, [x28, #16]
   1fcac:	b	1f88c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12a4>
   1fcb0:	mov	x26, x21
   1fcb4:	mov	x28, x22
   1fcb8:	b	1f8a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12b8>
   1fcbc:	nop
   1fcc0:	ldrb	w3, [x27, #33]
   1fcc4:	mov	w4, w0
   1fcc8:	mov	w0, w4
   1fccc:	cbnz	w3, 1f7a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11bc>
   1fcd0:	ldr	w0, [x29, #320]
   1fcd4:	mov	w3, #0x18                  	// #24
   1fcd8:	umaddl	x1, w0, w3, x1
   1fcdc:	ldr	w0, [x1, #20]
   1fce0:	add	w1, w4, w2
   1fce4:	cmp	w4, w0
   1fce8:	sub	w1, w1, w0
   1fcec:	sub	w0, w4, w0
   1fcf0:	csel	w0, w0, w1, cs	// cs = hs, nlast
   1fcf4:	b	1f7a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11bc>
   1fcf8:	ldrb	w3, [x23, #33]
   1fcfc:	mov	w4, w0
   1fd00:	mov	w0, w4
   1fd04:	cbnz	w3, 1f124 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xb3c>
   1fd08:	ldr	w0, [x29, #320]
   1fd0c:	mov	w3, #0x18                  	// #24
   1fd10:	umaddl	x1, w0, w3, x1
   1fd14:	ldr	w0, [x1, #20]
   1fd18:	add	w1, w4, w2
   1fd1c:	cmp	w4, w0
   1fd20:	sub	w1, w1, w0
   1fd24:	sub	w0, w4, w0
   1fd28:	csel	w0, w0, w1, cs	// cs = hs, nlast
   1fd2c:	b	1f124 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xb3c>
   1fd30:	cbnz	w8, 20ae0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24f8>
   1fd34:	mov	x6, x19
   1fd38:	mov	x14, x20
   1fd3c:	mov	x7, #0x1                   	// #1
   1fd40:	rbit	x2, x14
   1fd44:	rbit	x1, x6
   1fd48:	clz	x2, x2
   1fd4c:	cmp	x6, #0x0
   1fd50:	clz	x1, x1
   1fd54:	add	w2, w2, #0x40
   1fd58:	csel	w2, w2, w1, eq	// eq = none
   1fd5c:	subs	x3, x6, #0x1
   1fd60:	sub	w9, w2, #0x3e
   1fd64:	add	w1, w2, #0x2
   1fd68:	sbc	x5, x14, xzr
   1fd6c:	cmp	w9, #0x0
   1fd70:	sub	w8, w2, #0x40
   1fd74:	lsl	x4, x7, x9
   1fd78:	lsl	x1, x7, x1
   1fd7c:	csel	x4, x4, xzr, ge	// ge = tcont
   1fd80:	csel	x1, xzr, x1, ge	// ge = tcont
   1fd84:	and	x3, x6, x3
   1fd88:	cmp	w8, #0x0
   1fd8c:	and	x5, x14, x5
   1fd90:	and	x1, x1, x12
   1fd94:	and	x4, x4, x13
   1fd98:	lsl	x10, x7, x8
   1fd9c:	mov	x6, x3
   1fda0:	lsl	x2, x7, x2
   1fda4:	csel	x10, x10, xzr, ge	// ge = tcont
   1fda8:	csel	x2, xzr, x2, ge	// ge = tcont
   1fdac:	mov	x14, x5
   1fdb0:	orr	x1, x1, x4
   1fdb4:	cbz	x1, 1fdc0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x17d8>
   1fdb8:	bic	x19, x19, x2
   1fdbc:	bic	x20, x20, x10
   1fdc0:	orr	x3, x3, x5
   1fdc4:	cbnz	x3, 1fd40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1758>
   1fdc8:	orr	x1, x19, x20
   1fdcc:	cbnz	x1, 1ee80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x898>
   1fdd0:	b	1efb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>
   1fdd4:	nop
   1fdd8:	cbnz	w8, 209b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23c8>
   1fddc:	mov	x6, x19
   1fde0:	mov	x14, x20
   1fde4:	mov	x7, #0x1                   	// #1
   1fde8:	rbit	x2, x14
   1fdec:	rbit	x1, x6
   1fdf0:	clz	x2, x2
   1fdf4:	cmp	x6, #0x0
   1fdf8:	clz	x1, x1
   1fdfc:	add	w2, w2, #0x40
   1fe00:	csel	w2, w2, w1, eq	// eq = none
   1fe04:	subs	x3, x6, #0x1
   1fe08:	sub	w9, w2, #0x3f
   1fe0c:	add	w1, w2, #0x1
   1fe10:	sbc	x5, x14, xzr
   1fe14:	cmp	w9, #0x0
   1fe18:	sub	w8, w2, #0x40
   1fe1c:	lsl	x4, x7, x9
   1fe20:	lsl	x1, x7, x1
   1fe24:	csel	x4, x4, xzr, ge	// ge = tcont
   1fe28:	csel	x1, xzr, x1, ge	// ge = tcont
   1fe2c:	and	x3, x6, x3
   1fe30:	cmp	w8, #0x0
   1fe34:	and	x5, x14, x5
   1fe38:	and	x1, x1, x12
   1fe3c:	and	x4, x4, x13
   1fe40:	lsl	x10, x7, x8
   1fe44:	mov	x6, x3
   1fe48:	lsl	x2, x7, x2
   1fe4c:	csel	x10, x10, xzr, ge	// ge = tcont
   1fe50:	csel	x2, xzr, x2, ge	// ge = tcont
   1fe54:	mov	x14, x5
   1fe58:	orr	x1, x1, x4
   1fe5c:	cbz	x1, 1fe68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1880>
   1fe60:	bic	x19, x19, x2
   1fe64:	bic	x20, x20, x10
   1fe68:	orr	x3, x3, x5
   1fe6c:	cbnz	x3, 1fde8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1800>
   1fe70:	orr	x1, x19, x20
   1fe74:	cbnz	x1, 1ee80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x898>
   1fe78:	b	1efb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>
   1fe7c:	nop
   1fe80:	ldp	x30, x18, [x27, #64]
   1fe84:	mov	x19, #0x0                   	// #0
   1fe88:	mov	x20, #0x0                   	// #0
   1fe8c:	mov	x16, #0x1                   	// #1
   1fe90:	rbit	x2, x1
   1fe94:	rbit	x3, x0
   1fe98:	clz	x2, x2
   1fe9c:	cmp	x0, #0x0
   1fea0:	clz	x3, x3
   1fea4:	add	w2, w2, #0x40
   1fea8:	csel	w2, w2, w3, eq	// eq = none
   1feac:	subs	x7, x0, #0x1
   1feb0:	sub	w3, w2, #0x40
   1feb4:	sbc	x4, x1, xzr
   1feb8:	sub	w11, w2, #0x3f
   1febc:	cmp	w3, #0x0
   1fec0:	lsl	x5, x16, x3
   1fec4:	csel	x5, x5, xzr, ge	// ge = tcont
   1fec8:	lsl	x6, x16, x2
   1fecc:	csel	x6, xzr, x6, ge	// ge = tcont
   1fed0:	cmp	w11, #0x0
   1fed4:	lsl	x3, x16, x11
   1fed8:	add	w2, w2, #0x1
   1fedc:	csel	x3, x3, xzr, ge	// ge = tcont
   1fee0:	orr	x3, x3, x5
   1fee4:	fmov	d0, x3
   1fee8:	lsl	x2, x16, x2
   1feec:	csel	x2, xzr, x2, ge	// ge = tcont
   1fef0:	orr	x2, x2, x6
   1fef4:	cnt	v1.8b, v0.8b
   1fef8:	fmov	d0, x2
   1fefc:	and	x11, x1, x4
   1ff00:	and	x7, x0, x7
   1ff04:	and	x4, x30, x2
   1ff08:	and	x14, x18, x3
   1ff0c:	cnt	v0.8b, v0.8b
   1ff10:	mov	x0, x7
   1ff14:	mov	x1, x11
   1ff18:	orr	x4, x4, x14
   1ff1c:	cbnz	x4, 1ff7c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1994>
   1ff20:	ldp	x4, x14, [x27, #48]
   1ff24:	addv	b2, v0.8b
   1ff28:	addv	b3, v1.8b
   1ff2c:	and	x3, x14, x3
   1ff30:	fmov	d0, x3
   1ff34:	and	x2, x4, x2
   1ff38:	cnt	v1.8b, v0.8b
   1ff3c:	fmov	d0, x2
   1ff40:	umov	w3, v2.b[0]
   1ff44:	cnt	v0.8b, v0.8b
   1ff48:	umov	w2, v3.b[0]
   1ff4c:	addv	b1, v1.8b
   1ff50:	addv	b0, v0.8b
   1ff54:	and	x2, x2, #0xff
   1ff58:	add	w3, w2, w3, uxtb
   1ff5c:	umov	w4, v1.b[0]
   1ff60:	umov	w2, v0.b[0]
   1ff64:	and	x4, x4, #0xff
   1ff68:	add	w2, w4, w2, uxtb
   1ff6c:	cmp	w3, w2
   1ff70:	b.ne	1ff7c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1994>  // b.any
   1ff74:	orr	x19, x19, x6
   1ff78:	orr	x20, x20, x5
   1ff7c:	orr	x2, x7, x11
   1ff80:	cbnz	x2, 1fe90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x18a8>
   1ff84:	b	1eda0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7b8>
   1ff88:	ldp	x30, x18, [x27, #64]
   1ff8c:	mov	x19, #0x0                   	// #0
   1ff90:	mov	x20, #0x0                   	// #0
   1ff94:	mov	x14, #0x1                   	// #1
   1ff98:	rbit	x2, x1
   1ff9c:	rbit	x3, x0
   1ffa0:	clz	x2, x2
   1ffa4:	cmp	x0, #0x0
   1ffa8:	clz	x3, x3
   1ffac:	add	w2, w2, #0x40
   1ffb0:	csel	w2, w2, w3, eq	// eq = none
   1ffb4:	subs	x11, x0, #0x1
   1ffb8:	sub	w3, w2, #0x40
   1ffbc:	sbc	x5, x1, xzr
   1ffc0:	sub	w15, w2, #0x3e
   1ffc4:	cmp	w3, #0x0
   1ffc8:	lsl	x6, x14, x3
   1ffcc:	add	w3, w2, #0x2
   1ffd0:	sub	w16, w2, #0x3f
   1ffd4:	csel	x6, x6, xzr, ge	// ge = tcont
   1ffd8:	lsl	x7, x14, x2
   1ffdc:	csel	x7, xzr, x7, ge	// ge = tcont
   1ffe0:	cmp	w15, #0x0
   1ffe4:	lsl	x4, x14, x15
   1ffe8:	lsl	x3, x14, x3
   1ffec:	csel	x4, x4, xzr, ge	// ge = tcont
   1fff0:	csel	x3, xzr, x3, ge	// ge = tcont
   1fff4:	cmp	w16, #0x0
   1fff8:	add	w2, w2, #0x1
   1fffc:	lsl	x15, x14, x16
   20000:	csel	x15, x15, xzr, ge	// ge = tcont
   20004:	and	x11, x0, x11
   20008:	orr	x4, x4, x15
   2000c:	lsl	x2, x14, x2
   20010:	orr	x4, x4, x6
   20014:	csel	x2, xzr, x2, ge	// ge = tcont
   20018:	fmov	d0, x4
   2001c:	orr	x2, x3, x2
   20020:	orr	x2, x2, x7
   20024:	and	x3, x1, x5
   20028:	cnt	v1.8b, v0.8b
   2002c:	fmov	d0, x2
   20030:	and	x5, x30, x2
   20034:	and	x15, x18, x4
   20038:	cnt	v0.8b, v0.8b
   2003c:	mov	x0, x11
   20040:	mov	x1, x3
   20044:	orr	x5, x5, x15
   20048:	cbnz	x5, 200a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ac0>
   2004c:	ldp	x5, x15, [x27, #48]
   20050:	addv	b2, v0.8b
   20054:	addv	b3, v1.8b
   20058:	and	x4, x15, x4
   2005c:	fmov	d0, x4
   20060:	and	x2, x5, x2
   20064:	cnt	v1.8b, v0.8b
   20068:	fmov	d0, x2
   2006c:	umov	w2, v2.b[0]
   20070:	cnt	v0.8b, v0.8b
   20074:	umov	w4, v3.b[0]
   20078:	addv	b1, v1.8b
   2007c:	addv	b0, v0.8b
   20080:	and	x4, x4, #0xff
   20084:	add	w2, w4, w2, uxtb
   20088:	umov	w5, v1.b[0]
   2008c:	umov	w4, v0.b[0]
   20090:	and	x5, x5, #0xff
   20094:	add	w4, w5, w4, uxtb
   20098:	cmp	w4, w2
   2009c:	b.ne	200a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ac0>  // b.any
   200a0:	orr	x19, x19, x7
   200a4:	orr	x20, x20, x6
   200a8:	orr	x11, x11, x3
   200ac:	cbnz	x11, 1ff98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19b0>
   200b0:	b	1eda0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7b8>
   200b4:	nop
   200b8:	ldp	x30, x18, [x27, #64]
   200bc:	mov	x19, #0x0                   	// #0
   200c0:	mov	x20, #0x0                   	// #0
   200c4:	mov	x16, #0x1                   	// #1
   200c8:	rbit	x2, x1
   200cc:	rbit	x3, x0
   200d0:	clz	x2, x2
   200d4:	cmp	x0, #0x0
   200d8:	clz	x3, x3
   200dc:	add	w2, w2, #0x40
   200e0:	csel	w2, w2, w3, eq	// eq = none
   200e4:	subs	x7, x0, #0x1
   200e8:	sub	w3, w2, #0x40
   200ec:	sbc	x4, x1, xzr
   200f0:	sub	w11, w2, #0x3e
   200f4:	cmp	w3, #0x0
   200f8:	lsl	x5, x16, x3
   200fc:	csel	x5, x5, xzr, ge	// ge = tcont
   20100:	lsl	x6, x16, x2
   20104:	csel	x6, xzr, x6, ge	// ge = tcont
   20108:	cmp	w11, #0x0
   2010c:	lsl	x3, x16, x11
   20110:	add	w2, w2, #0x2
   20114:	csel	x3, x3, xzr, ge	// ge = tcont
   20118:	orr	x3, x3, x5
   2011c:	fmov	d0, x3
   20120:	lsl	x2, x16, x2
   20124:	csel	x2, xzr, x2, ge	// ge = tcont
   20128:	orr	x2, x2, x6
   2012c:	cnt	v1.8b, v0.8b
   20130:	fmov	d0, x2
   20134:	and	x11, x1, x4
   20138:	and	x7, x0, x7
   2013c:	and	x4, x30, x2
   20140:	and	x14, x18, x3
   20144:	cnt	v0.8b, v0.8b
   20148:	mov	x0, x7
   2014c:	mov	x1, x11
   20150:	orr	x4, x4, x14
   20154:	cbnz	x4, 201b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1bcc>
   20158:	ldp	x4, x14, [x27, #48]
   2015c:	addv	b2, v0.8b
   20160:	addv	b3, v1.8b
   20164:	and	x3, x14, x3
   20168:	fmov	d0, x3
   2016c:	and	x2, x4, x2
   20170:	cnt	v1.8b, v0.8b
   20174:	fmov	d0, x2
   20178:	umov	w3, v2.b[0]
   2017c:	cnt	v0.8b, v0.8b
   20180:	umov	w2, v3.b[0]
   20184:	addv	b1, v1.8b
   20188:	addv	b0, v0.8b
   2018c:	and	x2, x2, #0xff
   20190:	add	w3, w2, w3, uxtb
   20194:	umov	w4, v1.b[0]
   20198:	umov	w2, v0.b[0]
   2019c:	and	x4, x4, #0xff
   201a0:	add	w2, w4, w2, uxtb
   201a4:	cmp	w3, w2
   201a8:	b.ne	201b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1bcc>  // b.any
   201ac:	orr	x19, x19, x6
   201b0:	orr	x20, x20, x5
   201b4:	orr	x2, x7, x11
   201b8:	cbnz	x2, 200c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ae0>
   201bc:	b	1eda0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7b8>
   201c0:	str	x26, [x29, #176]
   201c4:	mov	x26, x25
   201c8:	cbnz	w20, 20418 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e30>
   201cc:	mov	w1, #0x0                   	// #0
   201d0:	ldrb	w0, [x29, #367]
   201d4:	orr	w0, w1, w0
   201d8:	strb	w0, [x29, #367]
   201dc:	ldr	x0, [x29, #304]
   201e0:	ldr	w0, [x0, #24]
   201e4:	cmn	w0, #0x1
   201e8:	b.eq	1fac4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14dc>  // b.none
   201ec:	ldr	x0, [x29, #304]
   201f0:	ldr	w0, [x0]
   201f4:	ldr	x5, [x29, #248]
   201f8:	ldp	x6, x3, [x5, #16]
   201fc:	ldp	x2, x1, [x5, #64]
   20200:	ldr	x4, [x5, #48]
   20204:	ldr	x5, [x5, #56]
   20208:	and	x1, x1, x3
   2020c:	and	x2, x2, x6
   20210:	orr	x5, x5, x1
   20214:	ldr	x1, [x29, #416]
   20218:	orr	x4, x4, x2
   2021c:	bic	x1, x6, x1
   20220:	bic	x25, x1, x4
   20224:	ldr	x1, [x29, #424]
   20228:	bic	x1, x3, x1
   2022c:	bic	x23, x1, x5
   20230:	orr	x1, x25, x23
   20234:	cbz	x1, 20574 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f8c>
   20238:	ldr	x1, [x29, #304]
   2023c:	mov	x24, x26
   20240:	str	x1, [x29, #288]
   20244:	mov	w20, #0x0                   	// #0
   20248:	ldr	x26, [x29, #168]
   2024c:	cmn	w0, #0x1
   20250:	b.eq	203fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e14>  // b.none
   20254:	mov	w1, #0x18                  	// #24
   20258:	ldr	x9, [x24, #32]
   2025c:	ldr	w3, [x29, #348]
   20260:	umull	x0, w0, w1
   20264:	ldr	x1, [x24, #8]
   20268:	str	w3, [x29, #328]
   2026c:	ldr	w2, [x1, #12]
   20270:	ldr	x1, [x29, #312]
   20274:	add	x28, x1, x0
   20278:	ldr	w0, [x1, x0]
   2027c:	ldr	w19, [x28, #4]
   20280:	ldr	x1, [x24, #64]
   20284:	str	w0, [x29, #320]
   20288:	mov	w0, #0x24                  	// #36
   2028c:	umaddl	x27, w19, w0, x9
   20290:	mov	w0, w3
   20294:	cbz	x1, 202a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cc0>
   20298:	ldr	w0, [x27, #28]
   2029c:	cmp	w0, #0x1
   202a0:	mov	w0, w3
   202a4:	b.eq	20530 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f48>  // b.none
   202a8:	madd	w19, w19, w2, w0
   202ac:	ldr	x0, [x24, #56]
   202b0:	mov	x21, x26
   202b4:	mov	x22, x23
   202b8:	mov	x26, x28
   202bc:	add	x19, x0, x19, lsl #4
   202c0:	ldr	x0, [x28, #16]
   202c4:	cbz	x0, 20520 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f38>
   202c8:	ldr	w1, [x27, #12]
   202cc:	rbit	x0, x0
   202d0:	ldr	x2, [x29, #320]
   202d4:	clz	x0, x0
   202d8:	ldr	w4, [x27]
   202dc:	bfxil	x21, x2, #0, #32
   202e0:	add	w2, w4, w0
   202e4:	cbnz	w1, 204e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f00>
   202e8:	ldr	x0, [x24, #48]
   202ec:	ldr	w1, [x0, x2, lsl #2]
   202f0:	bfi	x21, x1, #32, #32
   202f4:	mov	x0, x24
   202f8:	mov	x1, x21
   202fc:	bl	1aac8 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   20300:	rbit	x2, x22
   20304:	rbit	x1, x25
   20308:	clz	x2, x2
   2030c:	cmp	x25, #0x0
   20310:	clz	x1, x1
   20314:	add	w2, w2, #0x40
   20318:	csel	w2, w2, w1, eq	// eq = none
   2031c:	ldr	w6, [x19, #8]
   20320:	ldr	w1, [x26, #12]
   20324:	subs	x28, x25, #0x1
   20328:	ldr	x10, [x24]
   2032c:	mov	x3, x0
   20330:	add	w6, w6, w1
   20334:	ldr	w1, [x29, #328]
   20338:	ldr	x0, [x29, #336]
   2033c:	sbfiz	x7, x20, #5, #32
   20340:	strb	wzr, [sp]
   20344:	sbc	x23, x22, xzr
   20348:	add	x7, x0, x7
   2034c:	mov	w5, #0x1                   	// #1
   20350:	mov	w4, #0x0                   	// #0
   20354:	mov	x0, x10
   20358:	bl	2a0d8 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   2035c:	and	x28, x25, x28
   20360:	ldr	w1, [x26, #12]
   20364:	and	x23, x22, x23
   20368:	ldr	w2, [x19, #12]
   2036c:	mov	x25, x28
   20370:	add	w1, w1, #0x1
   20374:	str	w1, [x26, #12]
   20378:	mov	x22, x23
   2037c:	add	w20, w20, w0
   20380:	cmp	w1, w2
   20384:	b.eq	20508 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f20>  // b.none
   20388:	ldr	x0, [x26, #16]
   2038c:	orr	x28, x28, x23
   20390:	cbnz	x28, 202c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cdc>
   20394:	mov	x26, x21
   20398:	mov	x23, x22
   2039c:	cbnz	x0, 20568 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f80>
   203a0:	ldr	x1, [x29, #288]
   203a4:	mov	w2, #0x18                  	// #24
   203a8:	ldr	x3, [x29, #312]
   203ac:	ldr	w0, [x1]
   203b0:	umaddl	x0, w0, w2, x3
   203b4:	ldr	w0, [x0, #8]
   203b8:	str	w0, [x1]
   203bc:	cmn	w0, #0x1
   203c0:	b.ne	203c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1de0>  // b.any
   203c4:	str	w0, [x1, #4]
   203c8:	ldr	x0, [x29, #280]
   203cc:	add	x2, x24, x0
   203d0:	orr	x0, x25, x23
   203d4:	ldr	w1, [x2, #1960]
   203d8:	add	w1, w1, #0x1
   203dc:	str	w1, [x2, #1960]
   203e0:	cbz	x0, 20568 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f80>
   203e4:	ldr	x0, [x29, #304]
   203e8:	ldr	x1, [x29, #304]
   203ec:	str	x1, [x29, #288]
   203f0:	ldr	w0, [x0]
   203f4:	cmn	w0, #0x1
   203f8:	b.ne	20254 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c6c>  // b.any
   203fc:	ldr	w0, [x1, #24]
   20400:	cmn	w0, #0x1
   20404:	b.eq	20568 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f80>  // b.none
   20408:	ldr	x1, [x29, #232]
   2040c:	str	x1, [x29, #288]
   20410:	ldr	w0, [x1]
   20414:	b	20254 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c6c>
   20418:	dsb	st
   2041c:	ldr	x23, [x29, #392]
   20420:	mov	x21, #0x0                   	// #0
   20424:	ldr	x0, [x23, #16]
   20428:	cbz	x0, 20434 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e4c>
   2042c:	bl	bae0 <get_sys_cnt_aicpu()>
   20430:	mov	x21, x0
   20434:	cmp	w20, #0x0
   20438:	b.le	204e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ef8>
   2043c:	ldr	x0, [x29, #408]
   20440:	sub	w19, w20, #0x1
   20444:	mov	w1, #0x20                  	// #32
   20448:	mov	x20, #0x3e0                 	// #992
   2044c:	ldr	w22, [x0]
   20450:	add	x0, x23, #0x20
   20454:	umaddl	x19, w19, w1, x0
   20458:	lsl	w0, w22, #4
   2045c:	add	x20, x20, w0, sxtw #4
   20460:	b	20480 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e98>
   20464:	nop
   20468:	ldr	w1, [x23, #8]
   2046c:	ldr	x0, [x23], #32
   20470:	add	x0, x0, #0xa0
   20474:	bl	abd8 <reg_store_release(unsigned int volatile*, unsigned int)>
   20478:	cmp	x19, x23
   2047c:	b.eq	204e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ef8>  // b.none
   20480:	ldr	x0, [x23, #16]
   20484:	cbz	x0, 2048c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ea4>
   20488:	str	x21, [x0]
   2048c:	ldr	w25, [x23, #24]
   20490:	cmp	w25, #0xf
   20494:	b.hi	20468 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e80>  // b.pmore
   20498:	bl	15d28 <get_platform_phase_base>
   2049c:	cmp	x0, #0x0
   204a0:	ccmp	w22, #0x5, #0x2, ne	// ne = any
   204a4:	b.hi	20468 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e80>  // b.pmore
   204a8:	adds	x27, x0, x20
   204ac:	b.eq	20468 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e80>  // b.none
   204b0:	sbfiz	x25, x25, #4, #32
   204b4:	bl	bae0 <get_sys_cnt_aicpu()>
   204b8:	ldr	x1, [x27, x25]
   204bc:	cmp	x0, x1
   204c0:	b.cs	20468 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e80>  // b.hs, b.nlast
   204c4:	ldr	w1, [x23, #8]
   204c8:	str	x0, [x27, x25]
   204cc:	ldr	x0, [x23], #32
   204d0:	add	x0, x0, #0xa0
   204d4:	bl	abd8 <reg_store_release(unsigned int volatile*, unsigned int)>
   204d8:	cmp	x19, x23
   204dc:	b.ne	20480 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e98>  // b.any
   204e0:	mov	w1, #0x1                   	// #1
   204e4:	b	201d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1be8>
   204e8:	udiv	w2, w0, w1
   204ec:	ldp	w5, w6, [x27, #4]
   204f0:	msub	w0, w2, w1, w0
   204f4:	mul	w0, w0, w6
   204f8:	madd	w0, w2, w5, w0
   204fc:	add	w1, w0, w4
   20500:	b	202f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d08>
   20504:	nop
   20508:	ldr	x1, [x26, #16]
   2050c:	str	wzr, [x26, #12]
   20510:	sub	x0, x1, #0x1
   20514:	and	x0, x0, x1
   20518:	str	x0, [x26, #16]
   2051c:	b	2038c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1da4>
   20520:	mov	x26, x21
   20524:	mov	x23, x22
   20528:	b	203a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1db8>
   2052c:	nop
   20530:	ldrb	w3, [x27, #33]
   20534:	mov	w4, w0
   20538:	mov	w0, w4
   2053c:	cbnz	w3, 202a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cc0>
   20540:	ldr	w0, [x29, #320]
   20544:	mov	w3, #0x18                  	// #24
   20548:	umaddl	x1, w0, w3, x1
   2054c:	ldr	w0, [x1, #20]
   20550:	add	w1, w4, w2
   20554:	cmp	w4, w0
   20558:	sub	w1, w1, w0
   2055c:	sub	w0, w4, w0
   20560:	csel	w0, w0, w1, cs	// cs = hs, nlast
   20564:	b	202a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cc0>
   20568:	str	x26, [x29, #168]
   2056c:	mov	x26, x24
   20570:	cbnz	w20, 207cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21e4>
   20574:	mov	w1, #0x0                   	// #0
   20578:	ldrb	w0, [x29, #367]
   2057c:	orr	w0, w1, w0
   20580:	strb	w0, [x29, #367]
   20584:	ldr	x0, [x29, #304]
   20588:	ldr	w0, [x0, #32]
   2058c:	cmn	w0, #0x1
   20590:	b.eq	1fb88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x15a0>  // b.none
   20594:	ldr	x0, [x29, #304]
   20598:	ldr	w0, [x0, #8]
   2059c:	ldr	x6, [x29, #248]
   205a0:	ldr	x2, [x29, #416]
   205a4:	ldp	x4, x5, [x6, #48]
   205a8:	ldr	x1, [x6, #64]
   205ac:	ldr	x3, [x6, #32]
   205b0:	orr	x4, x4, x1
   205b4:	ldr	x1, [x6, #72]
   205b8:	bic	x2, x3, x2
   205bc:	bic	x25, x2, x4
   205c0:	orr	x5, x5, x1
   205c4:	ldr	x2, [x6, #40]
   205c8:	ldr	x1, [x29, #424]
   205cc:	bic	x1, x2, x1
   205d0:	bic	x23, x1, x5
   205d4:	orr	x1, x25, x23
   205d8:	cbz	x1, 20924 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x233c>
   205dc:	cmn	w0, #0x1
   205e0:	ldr	x0, [x29, #264]
   205e4:	str	x0, [x29, #288]
   205e8:	mov	x28, x23
   205ec:	mov	w20, #0x0                   	// #0
   205f0:	mov	x23, x25
   205f4:	mov	x25, x26
   205f8:	ldr	x26, [x29, #160]
   205fc:	b.eq	207b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21c8>  // b.none
   20600:	ldr	w0, [x0]
   20604:	mov	w1, #0x18                  	// #24
   20608:	ldr	x9, [x25, #32]
   2060c:	ldr	w3, [x29, #348]
   20610:	str	w3, [x29, #328]
   20614:	umull	x0, w0, w1
   20618:	ldr	x1, [x25, #8]
   2061c:	ldr	w2, [x1, #12]
   20620:	ldr	x1, [x29, #312]
   20624:	add	x24, x1, x0
   20628:	ldr	w0, [x1, x0]
   2062c:	ldr	w19, [x24, #4]
   20630:	ldr	x1, [x25, #64]
   20634:	str	w0, [x29, #320]
   20638:	mov	w0, #0x24                  	// #36
   2063c:	umaddl	x27, w19, w0, x9
   20640:	mov	w0, w3
   20644:	cbz	x1, 20658 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2070>
   20648:	ldr	w0, [x27, #28]
   2064c:	cmp	w0, #0x1
   20650:	mov	w0, w3
   20654:	b.eq	208e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x22f8>  // b.none
   20658:	madd	w19, w19, w2, w0
   2065c:	ldr	x0, [x25, #56]
   20660:	mov	x22, x28
   20664:	mov	x21, x26
   20668:	mov	x28, x24
   2066c:	add	x19, x0, x19, lsl #4
   20670:	ldr	x0, [x24, #16]
   20674:	mov	x24, x27
   20678:	cbz	x0, 208d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x22e8>
   2067c:	ldr	w1, [x24, #12]
   20680:	rbit	x0, x0
   20684:	ldr	x2, [x29, #320]
   20688:	clz	x0, x0
   2068c:	ldr	w4, [x24]
   20690:	bfxil	x21, x2, #0, #32
   20694:	add	w2, w4, w0
   20698:	cbnz	w1, 20898 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x22b0>
   2069c:	ldr	x0, [x25, #48]
   206a0:	ldr	w1, [x0, x2, lsl #2]
   206a4:	bfi	x21, x1, #32, #32
   206a8:	mov	x0, x25
   206ac:	mov	x1, x21
   206b0:	bl	1aac8 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   206b4:	rbit	x2, x22
   206b8:	rbit	x1, x23
   206bc:	clz	x2, x2
   206c0:	cmp	x23, #0x0
   206c4:	clz	x1, x1
   206c8:	add	w2, w2, #0x40
   206cc:	csel	w2, w2, w1, eq	// eq = none
   206d0:	ldr	w6, [x19, #8]
   206d4:	ldr	w1, [x28, #12]
   206d8:	subs	x27, x23, #0x1
   206dc:	ldr	x10, [x25]
   206e0:	mov	x3, x0
   206e4:	add	w6, w6, w1
   206e8:	ldr	w1, [x29, #328]
   206ec:	ldr	x0, [x29, #336]
   206f0:	sbfiz	x7, x20, #5, #32
   206f4:	strb	wzr, [sp]
   206f8:	sbc	x26, x22, xzr
   206fc:	mov	w5, #0x1                   	// #1
   20700:	add	x7, x0, x7
   20704:	mov	w4, w5
   20708:	mov	x0, x10
   2070c:	bl	2a0d8 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   20710:	and	x27, x23, x27
   20714:	ldr	w1, [x28, #12]
   20718:	and	x26, x22, x26
   2071c:	ldr	w2, [x19, #12]
   20720:	mov	x23, x27
   20724:	add	w1, w1, #0x1
   20728:	str	w1, [x28, #12]
   2072c:	mov	x22, x26
   20730:	add	w20, w20, w0
   20734:	cmp	w1, w2
   20738:	b.eq	208b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x22d0>  // b.none
   2073c:	ldr	x0, [x28, #16]
   20740:	orr	x27, x27, x26
   20744:	cbnz	x27, 20678 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2090>
   20748:	mov	x26, x21
   2074c:	mov	x28, x22
   20750:	cbnz	x0, 20918 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2330>
   20754:	ldr	x1, [x29, #288]
   20758:	mov	w2, #0x18                  	// #24
   2075c:	ldr	x3, [x29, #312]
   20760:	ldr	w0, [x1]
   20764:	umaddl	x0, w0, w2, x3
   20768:	ldr	w0, [x0, #8]
   2076c:	str	w0, [x1]
   20770:	cmn	w0, #0x1
   20774:	b.ne	2077c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2194>  // b.any
   20778:	str	w0, [x1, #4]
   2077c:	ldr	x0, [x29, #280]
   20780:	add	x2, x25, x0
   20784:	orr	x0, x23, x28
   20788:	ldr	w1, [x2, #1960]
   2078c:	add	w1, w1, #0x1
   20790:	str	w1, [x2, #1960]
   20794:	cbz	x0, 20918 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2330>
   20798:	ldr	x0, [x29, #304]
   2079c:	ldr	w0, [x0, #8]
   207a0:	cmn	w0, #0x1
   207a4:	ldr	x0, [x29, #264]
   207a8:	str	x0, [x29, #288]
   207ac:	b.ne	20600 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2018>  // b.any
   207b0:	ldr	x0, [x29, #304]
   207b4:	ldr	w0, [x0, #32]
   207b8:	cmn	w0, #0x1
   207bc:	b.eq	20918 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2330>  // b.none
   207c0:	ldr	x0, [x29, #240]
   207c4:	str	x0, [x29, #288]
   207c8:	b	20600 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2018>
   207cc:	dsb	st
   207d0:	ldr	x23, [x29, #392]
   207d4:	mov	x21, #0x0                   	// #0
   207d8:	ldr	x0, [x23, #16]
   207dc:	cbz	x0, 207e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2200>
   207e0:	bl	bae0 <get_sys_cnt_aicpu()>
   207e4:	mov	x21, x0
   207e8:	cmp	w20, #0x0
   207ec:	b.le	20890 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x22a8>
   207f0:	ldr	x0, [x29, #408]
   207f4:	sub	w19, w20, #0x1
   207f8:	mov	w1, #0x20                  	// #32
   207fc:	mov	x20, #0x3e0                 	// #992
   20800:	ldr	w22, [x0]
   20804:	add	x0, x23, #0x20
   20808:	umaddl	x19, w19, w1, x0
   2080c:	lsl	w0, w22, #4
   20810:	add	x20, x20, w0, sxtw #4
   20814:	b	20830 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2248>
   20818:	ldr	w1, [x23, #8]
   2081c:	ldr	x0, [x23], #32
   20820:	add	x0, x0, #0xa0
   20824:	bl	abd8 <reg_store_release(unsigned int volatile*, unsigned int)>
   20828:	cmp	x19, x23
   2082c:	b.eq	20890 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x22a8>  // b.none
   20830:	ldr	x0, [x23, #16]
   20834:	cbz	x0, 2083c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2254>
   20838:	str	x21, [x0]
   2083c:	ldr	w25, [x23, #24]
   20840:	cmp	w25, #0xf
   20844:	b.hi	20818 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2230>  // b.pmore
   20848:	bl	15d28 <get_platform_phase_base>
   2084c:	cmp	x0, #0x0
   20850:	ccmp	w22, #0x5, #0x2, ne	// ne = any
   20854:	b.hi	20818 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2230>  // b.pmore
   20858:	adds	x27, x0, x20
   2085c:	b.eq	20818 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2230>  // b.none
   20860:	sbfiz	x25, x25, #4, #32
   20864:	bl	bae0 <get_sys_cnt_aicpu()>
   20868:	ldr	x1, [x27, x25]
   2086c:	cmp	x0, x1
   20870:	b.cs	20818 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2230>  // b.hs, b.nlast
   20874:	ldr	w1, [x23, #8]
   20878:	str	x0, [x27, x25]
   2087c:	ldr	x0, [x23], #32
   20880:	add	x0, x0, #0xa0
   20884:	bl	abd8 <reg_store_release(unsigned int volatile*, unsigned int)>
   20888:	cmp	x19, x23
   2088c:	b.ne	20830 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2248>  // b.any
   20890:	mov	w1, #0x1                   	// #1
   20894:	b	20578 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f90>
   20898:	udiv	w2, w0, w1
   2089c:	ldp	w5, w6, [x24, #4]
   208a0:	msub	w0, w2, w1, w0
   208a4:	mul	w0, w0, w6
   208a8:	madd	w0, w2, w5, w0
   208ac:	add	w1, w0, w4
   208b0:	b	206a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x20bc>
   208b4:	nop
   208b8:	ldr	x1, [x28, #16]
   208bc:	str	wzr, [x28, #12]
   208c0:	sub	x0, x1, #0x1
   208c4:	and	x0, x0, x1
   208c8:	str	x0, [x28, #16]
   208cc:	b	20740 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2158>
   208d0:	mov	x26, x21
   208d4:	mov	x28, x22
   208d8:	b	20754 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x216c>
   208dc:	nop
   208e0:	ldrb	w3, [x27, #33]
   208e4:	mov	w4, w0
   208e8:	mov	w0, w4
   208ec:	cbnz	w3, 20658 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2070>
   208f0:	ldr	w0, [x29, #320]
   208f4:	mov	w3, #0x18                  	// #24
   208f8:	umaddl	x1, w0, w3, x1
   208fc:	ldr	w0, [x1, #20]
   20900:	add	w1, w4, w2
   20904:	cmp	w4, w0
   20908:	sub	w1, w1, w0
   2090c:	sub	w0, w4, w0
   20910:	csel	w0, w0, w1, cs	// cs = hs, nlast
   20914:	b	20658 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2070>
   20918:	str	x26, [x29, #160]
   2091c:	mov	x26, x25
   20920:	cbnz	w20, 20d38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2750>
   20924:	ldrb	w0, [x29, #367]
   20928:	strb	w0, [x29, #367]
   2092c:	cbnz	w0, 1fc38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1650>
   20930:	ldr	w0, [x29, #196]
   20934:	ldr	w1, [x29, #344]
   20938:	cmp	w0, w1
   2093c:	b.ne	1fc38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1650>  // b.any
   20940:	ldr	x0, [x26, #8]
   20944:	ldr	w1, [x26, #172]
   20948:	ldr	w0, [x0, #12]
   2094c:	cmp	w1, w0
   20950:	b.ls	1fc38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1650>  // b.plast
   20954:	ldr	x1, [x29, #248]
   20958:	ldr	x0, [x1, #16]
   2095c:	ldr	x3, [x1, #32]
   20960:	orr	x3, x0, x3
   20964:	mov	x0, x1
   20968:	ldr	x1, [x1, #24]
   2096c:	ldr	x2, [x0, #40]
   20970:	orr	x2, x1, x2
   20974:	ldp	x0, x1, [x0, #48]
   20978:	bic	x0, x3, x0
   2097c:	bic	x1, x2, x1
   20980:	orr	x0, x0, x1
   20984:	cbnz	x0, 1fc38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1650>
   20988:	add	x0, x26, #0x140
   2098c:	ldar	w0, [x0]
   20990:	cbnz	w0, 1fc38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1650>
   20994:	ldr	w3, [x29, #348]
   20998:	add	x2, x29, #0x178
   2099c:	ldr	x1, [x29, #144]
   209a0:	mov	x0, x26
   209a4:	bl	1ab78 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   209a8:	ldr	x0, [x26]
   209ac:	b	1fc3c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1654>
   209b0:	mov	x4, x19
   209b4:	mov	x7, x20
   209b8:	mov	x6, #0x1                   	// #1
   209bc:	rbit	x1, x7
   209c0:	rbit	x2, x4
   209c4:	clz	x1, x1
   209c8:	cmp	x4, #0x0
   209cc:	clz	x2, x2
   209d0:	add	w1, w1, #0x40
   209d4:	csel	w1, w1, w2, eq	// eq = none
   209d8:	subs	x3, x4, #0x1
   209dc:	sub	w2, w1, #0x40
   209e0:	sbc	x5, x7, xzr
   209e4:	sub	w10, w1, #0x3f
   209e8:	cmp	w2, #0x0
   209ec:	lsl	x9, x6, x1
   209f0:	add	w1, w1, #0x1
   209f4:	lsl	x8, x6, x2
   209f8:	csel	x9, xzr, x9, ge	// ge = tcont
   209fc:	csel	x8, x8, xzr, ge	// ge = tcont
   20a00:	cmp	w10, #0x0
   20a04:	lsl	x2, x6, x10
   20a08:	csel	x2, x2, xzr, ge	// ge = tcont
   20a0c:	lsl	x1, x6, x1
   20a10:	csel	x1, xzr, x1, ge	// ge = tcont
   20a14:	orr	x1, x1, x9
   20a18:	orr	x2, x2, x8
   20a1c:	and	x3, x4, x3
   20a20:	and	x5, x7, x5
   20a24:	and	x1, x1, x12
   20a28:	and	x2, x2, x13
   20a2c:	mov	x4, x3
   20a30:	mov	x7, x5
   20a34:	orr	x1, x1, x2
   20a38:	cbz	x1, 20a44 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x245c>
   20a3c:	bic	x19, x19, x9
   20a40:	bic	x20, x20, x8
   20a44:	orr	x3, x3, x5
   20a48:	cbnz	x3, 209bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23d4>
   20a4c:	orr	x1, x19, x20
   20a50:	cbnz	x1, 1ee80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x898>
   20a54:	b	1efb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>
   20a58:	mov	x3, x19
   20a5c:	mov	x5, x20
   20a60:	mov	x6, #0x1                   	// #1
   20a64:	rbit	x1, x5
   20a68:	rbit	x2, x3
   20a6c:	clz	x1, x1
   20a70:	cmp	x3, #0x0
   20a74:	clz	x2, x2
   20a78:	add	w1, w1, #0x40
   20a7c:	csel	w1, w1, w2, eq	// eq = none
   20a80:	subs	x2, x3, #0x1
   20a84:	sub	w8, w1, #0x40
   20a88:	sbc	x4, x5, xzr
   20a8c:	cmp	w8, #0x0
   20a90:	lsl	x1, x6, x1
   20a94:	lsl	x7, x6, x8
   20a98:	csel	x1, xzr, x1, ge	// ge = tcont
   20a9c:	csel	x7, x7, xzr, ge	// ge = tcont
   20aa0:	and	x2, x3, x2
   20aa4:	and	x4, x5, x4
   20aa8:	and	x8, x1, x12
   20aac:	and	x9, x7, x13
   20ab0:	mov	x3, x2
   20ab4:	mov	x5, x4
   20ab8:	orr	x8, x8, x9
   20abc:	cbz	x8, 20ac8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24e0>
   20ac0:	bic	x19, x19, x1
   20ac4:	bic	x20, x20, x7
   20ac8:	orr	x2, x2, x4
   20acc:	cbnz	x2, 20a64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x247c>
   20ad0:	orr	x1, x19, x20
   20ad4:	cbnz	x1, 1ee80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x898>
   20ad8:	b	1efb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>
   20adc:	nop
   20ae0:	mov	x4, x19
   20ae4:	mov	x7, x20
   20ae8:	mov	x6, #0x1                   	// #1
   20aec:	rbit	x1, x7
   20af0:	rbit	x2, x4
   20af4:	clz	x1, x1
   20af8:	cmp	x4, #0x0
   20afc:	clz	x2, x2
   20b00:	add	w1, w1, #0x40
   20b04:	csel	w1, w1, w2, eq	// eq = none
   20b08:	subs	x3, x4, #0x1
   20b0c:	sub	w2, w1, #0x40
   20b10:	sbc	x5, x7, xzr
   20b14:	sub	w10, w1, #0x3e
   20b18:	cmp	w2, #0x0
   20b1c:	lsl	x9, x6, x1
   20b20:	add	w1, w1, #0x2
   20b24:	lsl	x8, x6, x2
   20b28:	csel	x9, xzr, x9, ge	// ge = tcont
   20b2c:	csel	x8, x8, xzr, ge	// ge = tcont
   20b30:	cmp	w10, #0x0
   20b34:	lsl	x2, x6, x10
   20b38:	csel	x2, x2, xzr, ge	// ge = tcont
   20b3c:	lsl	x1, x6, x1
   20b40:	csel	x1, xzr, x1, ge	// ge = tcont
   20b44:	orr	x1, x1, x9
   20b48:	orr	x2, x2, x8
   20b4c:	and	x3, x4, x3
   20b50:	and	x5, x7, x5
   20b54:	and	x1, x1, x12
   20b58:	and	x2, x2, x13
   20b5c:	mov	x4, x3
   20b60:	mov	x7, x5
   20b64:	orr	x1, x1, x2
   20b68:	cbz	x1, 20b74 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x258c>
   20b6c:	bic	x19, x19, x9
   20b70:	bic	x20, x20, x8
   20b74:	orr	x3, x3, x5
   20b78:	cbnz	x3, 20aec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2504>
   20b7c:	orr	x1, x19, x20
   20b80:	cbnz	x1, 1ee80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x898>
   20b84:	b	1efb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>
   20b88:	mov	x7, x19
   20b8c:	mov	x17, x20
   20b90:	mov	x14, #0x1                   	// #1
   20b94:	rbit	x1, x17
   20b98:	rbit	x2, x7
   20b9c:	clz	x1, x1
   20ba0:	cmp	x7, #0x0
   20ba4:	clz	x2, x2
   20ba8:	add	w1, w1, #0x40
   20bac:	csel	w1, w1, w2, eq	// eq = none
   20bb0:	subs	x8, x7, #0x1
   20bb4:	sub	w2, w1, #0x40
   20bb8:	sub	w9, w1, #0x3e
   20bbc:	sbc	x6, x17, xzr
   20bc0:	cmp	w2, #0x0
   20bc4:	lsl	x4, x14, x2
   20bc8:	add	w2, w1, #0x2
   20bcc:	sub	w10, w1, #0x3f
   20bd0:	csel	x4, x4, xzr, ge	// ge = tcont
   20bd4:	lsl	x5, x14, x1
   20bd8:	add	w1, w1, #0x1
   20bdc:	csel	x5, xzr, x5, ge	// ge = tcont
   20be0:	cmp	w9, #0x0
   20be4:	lsl	x3, x14, x9
   20be8:	csel	x3, x3, xzr, ge	// ge = tcont
   20bec:	lsl	x2, x14, x2
   20bf0:	csel	x2, xzr, x2, ge	// ge = tcont
   20bf4:	cmp	w10, #0x0
   20bf8:	lsl	x9, x14, x10
   20bfc:	lsl	x1, x14, x1
   20c00:	csel	x9, x9, xzr, ge	// ge = tcont
   20c04:	csel	x1, xzr, x1, ge	// ge = tcont
   20c08:	and	x6, x17, x6
   20c0c:	orr	x1, x2, x1
   20c10:	orr	x2, x3, x9
   20c14:	orr	x1, x1, x5
   20c18:	orr	x2, x2, x4
   20c1c:	and	x3, x7, x8
   20c20:	and	x1, x1, x12
   20c24:	and	x2, x2, x13
   20c28:	mov	x7, x3
   20c2c:	mov	x17, x6
   20c30:	orr	x1, x1, x2
   20c34:	cbz	x1, 20c40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2658>
   20c38:	bic	x19, x19, x5
   20c3c:	bic	x20, x20, x4
   20c40:	orr	x3, x3, x6
   20c44:	cbnz	x3, 20b94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x25ac>
   20c48:	orr	x1, x19, x20
   20c4c:	cbnz	x1, 1ee80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x898>
   20c50:	b	1efb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>
   20c54:	nop
   20c58:	ldr	x1, [x29, #304]
   20c5c:	ldr	w1, [x1, #40]
   20c60:	cmn	w1, #0x1
   20c64:	mov	w1, #0x0                   	// #0
   20c68:	b.ne	1eb64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x57c>  // b.any
   20c6c:	ldrb	w0, [x29, #367]
   20c70:	orr	w1, w1, w0
   20c74:	ldr	x0, [x29, #304]
   20c78:	strb	w1, [x29, #367]
   20c7c:	ldr	w0, [x0, #24]
   20c80:	cmn	w0, #0x1
   20c84:	b.ne	1f058 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa70>  // b.any
   20c88:	ldr	w1, [x29, #348]
   20c8c:	mov	w2, #0xc0                  	// #192
   20c90:	umaddl	x1, w1, w2, x26
   20c94:	add	x1, x1, #0x240
   20c98:	ldr	w2, [x1]
   20c9c:	cmn	w2, #0x1
   20ca0:	b.eq	20d10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2728>  // b.none
   20ca4:	ldaxr	w5, [x1]
   20ca8:	stxr	w2, w0, [x1]
   20cac:	cbnz	w2, 20ca4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26bc>
   20cb0:	cmn	w5, #0x1
   20cb4:	b.eq	20d10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2728>  // b.none
   20cb8:	mov	w1, w5
   20cbc:	mov	w4, #0x18                  	// #24
   20cc0:	ldr	x6, [x29, #312]
   20cc4:	b	20ccc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26e4>
   20cc8:	mov	w1, w3
   20ccc:	umaddl	x2, w1, w4, x6
   20cd0:	ldr	w3, [x2, #8]
   20cd4:	str	w0, [x2, #8]
   20cd8:	mov	w0, w1
   20cdc:	cmn	w3, #0x1
   20ce0:	b.ne	20cc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26e0>  // b.any
   20ce4:	ldr	x0, [x29, #304]
   20ce8:	ldr	w0, [x0, #24]
   20cec:	cmn	w0, #0x1
   20cf0:	ldr	x0, [x29, #304]
   20cf4:	b.eq	213a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2dc0>  // b.none
   20cf8:	ldr	w0, [x0, #28]
   20cfc:	ldr	x2, [x29, #312]
   20d00:	umaddl	x4, w0, w4, x2
   20d04:	ldr	x0, [x29, #304]
   20d08:	str	w1, [x4, #8]
   20d0c:	str	w5, [x0, #28]
   20d10:	ldr	x1, [x29, #304]
   20d14:	ldr	w0, [x1]
   20d18:	cmn	w0, #0x1
   20d1c:	b.ne	1f060 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa78>  // b.any
   20d20:	ldr	w1, [x1, #24]
   20d24:	cmn	w1, #0x1
   20d28:	mov	w1, #0x0                   	// #0
   20d2c:	b.eq	1f6d4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10ec>  // b.none
   20d30:	b	1f060 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa78>
   20d34:	nop
   20d38:	dsb	st
   20d3c:	ldr	x23, [x29, #392]
   20d40:	mov	x21, #0x0                   	// #0
   20d44:	ldr	x0, [x23, #16]
   20d48:	cbz	x0, 20d54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x276c>
   20d4c:	bl	bae0 <get_sys_cnt_aicpu()>
   20d50:	mov	x21, x0
   20d54:	cmp	w20, #0x0
   20d58:	b.le	1fc38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1650>
   20d5c:	ldr	x0, [x29, #408]
   20d60:	sub	w19, w20, #0x1
   20d64:	mov	w1, #0x20                  	// #32
   20d68:	mov	x20, #0x3e0                 	// #992
   20d6c:	ldr	w22, [x0]
   20d70:	add	x0, x23, #0x20
   20d74:	umaddl	x19, w19, w1, x0
   20d78:	lsl	w0, w22, #4
   20d7c:	add	x20, x20, w0, sxtw #4
   20d80:	b	20da0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27b8>
   20d84:	nop
   20d88:	ldr	w1, [x23, #8]
   20d8c:	ldr	x0, [x23], #32
   20d90:	add	x0, x0, #0xa0
   20d94:	bl	abd8 <reg_store_release(unsigned int volatile*, unsigned int)>
   20d98:	cmp	x23, x19
   20d9c:	b.eq	1fc38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1650>  // b.none
   20da0:	ldr	x0, [x23, #16]
   20da4:	cbz	x0, 20dac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27c4>
   20da8:	str	x21, [x0]
   20dac:	ldr	w25, [x23, #24]
   20db0:	cmp	w25, #0xf
   20db4:	b.hi	20d88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27a0>  // b.pmore
   20db8:	bl	15d28 <get_platform_phase_base>
   20dbc:	cmp	x0, #0x0
   20dc0:	ccmp	w22, #0x5, #0x2, ne	// ne = any
   20dc4:	b.hi	20d88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27a0>  // b.pmore
   20dc8:	adds	x27, x0, x20
   20dcc:	b.eq	20d88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27a0>  // b.none
   20dd0:	sbfiz	x25, x25, #4, #32
   20dd4:	bl	bae0 <get_sys_cnt_aicpu()>
   20dd8:	ldr	x1, [x27, x25]
   20ddc:	cmp	x0, x1
   20de0:	b.cs	20d88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27a0>  // b.hs, b.nlast
   20de4:	str	x0, [x27, x25]
   20de8:	b	20d88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27a0>
   20dec:	dsb	st
   20df0:	ldr	x19, [x29, #392]
   20df4:	mov	x20, #0x0                   	// #0
   20df8:	ldr	x0, [x19, #16]
   20dfc:	cbz	x0, 20e08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2820>
   20e00:	bl	bae0 <get_sys_cnt_aicpu()>
   20e04:	mov	x20, x0
   20e08:	cmp	w23, #0x0
   20e0c:	b.le	1f034 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa4c>
   20e10:	ldr	x0, [x29, #408]
   20e14:	mov	x28, x19
   20e18:	sub	w19, w23, #0x1
   20e1c:	mov	w1, #0x20                  	// #32
   20e20:	mov	x22, #0x3e0                 	// #992
   20e24:	ldr	w21, [x0]
   20e28:	add	x0, x28, #0x20
   20e2c:	umaddl	x19, w19, w1, x0
   20e30:	lsl	w0, w21, #4
   20e34:	add	x22, x22, w0, sxtw #4
   20e38:	b	20e58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2870>
   20e3c:	nop
   20e40:	ldr	w1, [x28, #8]
   20e44:	ldr	x0, [x28], #32
   20e48:	add	x0, x0, #0xa0
   20e4c:	bl	abd8 <reg_store_release(unsigned int volatile*, unsigned int)>
   20e50:	cmp	x19, x28
   20e54:	b.eq	1f034 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa4c>  // b.none
   20e58:	ldr	x0, [x28, #16]
   20e5c:	cbz	x0, 20e64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x287c>
   20e60:	str	x20, [x0]
   20e64:	ldr	w25, [x28, #24]
   20e68:	cmp	w25, #0xf
   20e6c:	b.hi	20e40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2858>  // b.pmore
   20e70:	bl	15d28 <get_platform_phase_base>
   20e74:	cmp	x0, #0x0
   20e78:	ccmp	w21, #0x5, #0x2, ne	// ne = any
   20e7c:	b.hi	20e40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2858>  // b.pmore
   20e80:	adds	x27, x0, x22
   20e84:	b.eq	20e40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2858>  // b.none
   20e88:	sbfiz	x25, x25, #4, #32
   20e8c:	bl	bae0 <get_sys_cnt_aicpu()>
   20e90:	ldr	x1, [x27, x25]
   20e94:	cmp	x0, x1
   20e98:	b.cs	20e40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2858>  // b.hs, b.nlast
   20e9c:	str	x0, [x27, x25]
   20ea0:	b	20e40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2858>
   20ea4:	mov	x4, x0
   20ea8:	ldp	x0, x1, [x0, #48]
   20eac:	cbz	w20, 21248 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c60>
   20eb0:	ldr	x3, [x4, #64]
   20eb4:	and	x0, x6, x0
   20eb8:	and	x1, x5, x1
   20ebc:	mov	w21, #0x0                   	// #0
   20ec0:	and	x3, x3, x6
   20ec4:	bic	x0, x0, x3
   20ec8:	ldr	x3, [x4, #72]
   20ecc:	and	x3, x3, x5
   20ed0:	bic	x1, x1, x3
   20ed4:	bic	x6, x6, x0
   20ed8:	bic	x5, x5, x1
   20edc:	ldp	x15, x10, [x29, #96]
   20ee0:	stp	x6, x5, [x29, #464]
   20ee4:	stp	xzr, xzr, [x29, #416]
   20ee8:	mov	x4, #0x0                   	// #0
   20eec:	stp	xzr, xzr, [x29, #432]
   20ef0:	mov	w9, #0x0                   	// #0
   20ef4:	stp	x0, x1, [x29, #448]
   20ef8:	mov	x7, #0x0                   	// #0
   20efc:	mov	x3, #0x1                   	// #1
   20f00:	mov	x5, #0x0                   	// #0
   20f04:	mov	x6, #0x0                   	// #0
   20f08:	add	x14, x10, #0x10
   20f0c:	cbz	w2, 211bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bd4>
   20f10:	orr	x10, x0, x1
   20f14:	cbz	x10, 211a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bbc>
   20f18:	cmp	w21, #0x2
   20f1c:	b.ne	20f30 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2948>  // b.any
   20f20:	b	211d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bf0>
   20f24:	nop
   20f28:	orr	x9, x0, x1
   20f2c:	cbz	x9, 211a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bb8>
   20f30:	rbit	x9, x1
   20f34:	rbit	x10, x0
   20f38:	clz	x9, x9
   20f3c:	cmp	x0, #0x0
   20f40:	clz	x10, x10
   20f44:	add	w9, w9, #0x40
   20f48:	csel	w9, w9, w10, eq	// eq = none
   20f4c:	subs	x13, x0, #0x1
   20f50:	sub	w11, w9, #0x40
   20f54:	sbc	x12, x1, xzr
   20f58:	cmp	w11, #0x0
   20f5c:	lsl	x9, x3, x9
   20f60:	lsl	x10, x3, x11
   20f64:	csel	x9, xzr, x9, ge	// ge = tcont
   20f68:	csel	x10, x10, xzr, ge	// ge = tcont
   20f6c:	and	x0, x0, x13
   20f70:	and	x1, x1, x12
   20f74:	orr	x5, x5, x9
   20f78:	orr	x4, x4, x10
   20f7c:	orr	x7, x7, x9
   20f80:	orr	x6, x6, x10
   20f84:	subs	w2, w2, #0x1
   20f88:	b.ne	20f28 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2940>  // b.any
   20f8c:	mov	w9, #0x1                   	// #1
   20f90:	cmp	x14, x15
   20f94:	b.ne	211d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2be8>  // b.any
   20f98:	cbnz	w9, 21dd0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x37e8>
   20f9c:	ldr	w0, [x29, #344]
   20fa0:	str	w0, [x29, #192]
   20fa4:	ldr	x1, [x29, #248]
   20fa8:	ldp	x3, x2, [x1, #32]
   20fac:	ldr	x0, [x1, #16]
   20fb0:	orr	x3, x3, x0
   20fb4:	ldr	x0, [x1, #24]
   20fb8:	orr	x2, x2, x0
   20fbc:	ldp	x0, x1, [x1, #48]
   20fc0:	bic	x3, x3, x0
   20fc4:	bic	x2, x2, x1
   20fc8:	ldp	x0, x1, [x29, #416]
   20fcc:	and	x0, x0, x3
   20fd0:	and	x1, x1, x2
   20fd4:	orr	x0, x0, x1
   20fd8:	cbz	x0, 210e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2afc>
   20fdc:	ldr	x0, [x29, #304]
   20fe0:	str	wzr, [x29, #140]
   20fe4:	ldr	w0, [x0, #40]
   20fe8:	cmn	w0, #0x1
   20fec:	b.ne	1eb54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x56c>  // b.any
   20ff0:	ldr	w1, [x29, #348]
   20ff4:	mov	w2, #0xc0                  	// #192
   20ff8:	umaddl	x1, w1, w2, x26
   20ffc:	add	x1, x1, #0x2c0
   21000:	ldr	w2, [x1]
   21004:	cmn	w2, #0x1
   21008:	b.eq	1eb54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x56c>  // b.none
   2100c:	ldaxr	w5, [x1]
   21010:	stxr	w2, w0, [x1]
   21014:	cbnz	w2, 2100c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a24>
   21018:	cmn	w5, #0x1
   2101c:	b.eq	1eb54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x56c>  // b.none
   21020:	mov	w1, w5
   21024:	mov	w4, #0x18                  	// #24
   21028:	ldr	x6, [x29, #312]
   2102c:	b	21034 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a4c>
   21030:	mov	w1, w3
   21034:	umaddl	x2, w1, w4, x6
   21038:	ldr	w3, [x2, #8]
   2103c:	str	w0, [x2, #8]
   21040:	mov	w0, w1
   21044:	cmn	w3, #0x1
   21048:	b.ne	21030 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a48>  // b.any
   2104c:	ldr	x0, [x29, #304]
   21050:	ldr	w0, [x0, #40]
   21054:	cmn	w0, #0x1
   21058:	ldr	x0, [x29, #304]
   2105c:	b.eq	2139c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2db4>  // b.none
   21060:	ldr	w0, [x0, #44]
   21064:	ldr	x2, [x29, #312]
   21068:	umaddl	x4, w0, w4, x2
   2106c:	ldr	x0, [x29, #304]
   21070:	str	w1, [x4, #8]
   21074:	str	w5, [x0, #44]
   21078:	b	1eb54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x56c>
   2107c:	ldrb	w7, [x3, #33]
   21080:	cbnz	w7, 1e850 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x268>
   21084:	mov	w7, #0x18                  	// #24
   21088:	add	w22, w21, w6
   2108c:	umaddl	x2, w5, w7, x2
   21090:	ldr	w2, [x2, #20]
   21094:	cmp	w21, w2
   21098:	sub	w22, w22, w2
   2109c:	sub	w2, w21, w2
   210a0:	csel	w22, w2, w22, cs	// cs = hs, nlast
   210a4:	b	1e850 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x268>
   210a8:	ldr	w21, [x29, #348]
   210ac:	ldr	x0, [x26]
   210b0:	mov	w2, w21
   210b4:	ldr	x1, [x29, #144]
   210b8:	mov	w3, #0x7                   	// #7
   210bc:	bl	a100 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   210c0:	ldp	x29, x30, [sp, #16]
   210c4:	mov	w0, #0xffffffff            	// #-1
   210c8:	ldp	x19, x20, [sp, #32]
   210cc:	ldp	x21, x22, [sp, #48]
   210d0:	ldp	x23, x24, [sp, #64]
   210d4:	ldp	x25, x26, [sp, #80]
   210d8:	ldp	x27, x28, [sp, #96]
   210dc:	add	sp, sp, #0xaf0
   210e0:	ret
   210e4:	ldr	w1, [x29, #344]
   210e8:	ldr	x0, [x29, #112]
   210ec:	stlr	w1, [x0]
   210f0:	b	1ea24 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x43c>
   210f4:	cbz	w23, 21780 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3198>
   210f8:	cbnz	w20, 216cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x30e4>
   210fc:	rbit	x9, x1
   21100:	rbit	x10, x0
   21104:	clz	x9, x9
   21108:	cmp	x0, #0x0
   2110c:	clz	x10, x10
   21110:	add	w9, w9, #0x40
   21114:	csel	w9, w9, w10, eq	// eq = none
   21118:	subs	x17, x0, #0x1
   2111c:	sub	w10, w9, #0x40
   21120:	sub	w18, w9, #0x3f
   21124:	sbc	x16, x1, xzr
   21128:	cmp	w10, #0x0
   2112c:	lsl	x12, x3, x10
   21130:	add	w10, w9, #0x1
   21134:	sub	w25, w9, #0x3e
   21138:	csel	x12, x12, xzr, ge	// ge = tcont
   2113c:	lsl	x13, x3, x9
   21140:	add	w9, w9, #0x2
   21144:	csel	x13, xzr, x13, ge	// ge = tcont
   21148:	cmp	w18, #0x0
   2114c:	lsl	x11, x3, x18
   21150:	csel	x11, x11, xzr, ge	// ge = tcont
   21154:	lsl	x10, x3, x10
   21158:	csel	x10, xzr, x10, ge	// ge = tcont
   2115c:	cmp	w25, #0x0
   21160:	lsl	x18, x3, x25
   21164:	lsl	x9, x3, x9
   21168:	csel	x18, x18, xzr, ge	// ge = tcont
   2116c:	csel	x9, xzr, x9, ge	// ge = tcont
   21170:	and	x0, x0, x17
   21174:	orr	x9, x10, x9
   21178:	orr	x10, x11, x18
   2117c:	and	x1, x1, x16
   21180:	orr	x5, x5, x13
   21184:	orr	x4, x4, x12
   21188:	orr	x7, x7, x9
   2118c:	orr	x6, x6, x10
   21190:	subs	w2, w2, #0x1
   21194:	b.eq	20f8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29a4>  // b.none
   21198:	orr	x9, x0, x1
   2119c:	cbnz	x9, 210fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b14>
   211a0:	mov	w9, #0x1                   	// #1
   211a4:	cmp	x14, x15
   211a8:	b.eq	210a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ac0>  // b.none
   211ac:	mov	x10, x14
   211b0:	ldp	x0, x1, [x14]
   211b4:	add	x14, x10, #0x10
   211b8:	cbnz	w2, 20f10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2928>
   211bc:	cmp	x14, x15
   211c0:	b.eq	20f98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29b0>  // b.none
   211c4:	add	x14, x10, #0x20
   211c8:	cmp	x14, x15
   211cc:	b.eq	20f98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29b0>  // b.none
   211d0:	mov	w2, #0x0                   	// #0
   211d4:	b	211ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bc4>
   211d8:	cbnz	w8, 210f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b0c>
   211dc:	cbnz	w23, 21544 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f5c>
   211e0:	cbnz	w20, 21660 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3078>
   211e4:	rbit	x9, x1
   211e8:	rbit	x10, x0
   211ec:	clz	x9, x9
   211f0:	cmp	x0, #0x0
   211f4:	clz	x10, x10
   211f8:	add	w9, w9, #0x40
   211fc:	csel	w9, w9, w10, eq	// eq = none
   21200:	subs	x13, x0, #0x1
   21204:	sub	w11, w9, #0x40
   21208:	sbc	x12, x1, xzr
   2120c:	cmp	w11, #0x0
   21210:	lsl	x9, x3, x9
   21214:	lsl	x10, x3, x11
   21218:	csel	x9, xzr, x9, ge	// ge = tcont
   2121c:	csel	x10, x10, xzr, ge	// ge = tcont
   21220:	and	x0, x0, x13
   21224:	and	x1, x1, x12
   21228:	orr	x5, x5, x9
   2122c:	orr	x4, x4, x10
   21230:	subs	w2, w2, #0x1
   21234:	b.eq	20f8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29a4>  // b.none
   21238:	orr	x9, x0, x1
   2123c:	cbnz	x9, 211e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bfc>
   21240:	mov	w9, #0x1                   	// #1
   21244:	b	211a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bbc>
   21248:	ldr	x3, [x4, #32]
   2124c:	and	x0, x3, x0
   21250:	ldr	x3, [x4, #40]
   21254:	and	x1, x3, x1
   21258:	extr	x3, x5, x6, #63
   2125c:	extr	x5, x5, x6, #62
   21260:	orr	x5, x3, x5
   21264:	lsl	x3, x6, #2
   21268:	orr	x6, x3, x6, lsl #1
   2126c:	b	20ed4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28ec>
   21270:	str	w1, [x0, #32]
   21274:	b	1fc0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1624>
   21278:	cbnz	w23, 213c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2dd8>
   2127c:	cbnz	w20, 21a60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3478>
   21280:	ldr	x12, [x29, #248]
   21284:	mov	x13, x6
   21288:	mov	x15, x5
   2128c:	mov	x0, #0x0                   	// #0
   21290:	mov	x1, #0x0                   	// #0
   21294:	mov	x14, #0x1                   	// #1
   21298:	rbit	x3, x15
   2129c:	rbit	x4, x13
   212a0:	clz	x3, x3
   212a4:	cmp	x13, #0x0
   212a8:	clz	x4, x4
   212ac:	add	w3, w3, #0x40
   212b0:	csel	w3, w3, w4, eq	// eq = none
   212b4:	subs	x7, x13, #0x1
   212b8:	sub	w10, w3, #0x3e
   212bc:	sbc	x11, x15, xzr
   212c0:	add	w4, w3, #0x2
   212c4:	cmp	w10, #0x0
   212c8:	lsl	x9, x14, x10
   212cc:	csel	x9, x9, xzr, ge	// ge = tcont
   212d0:	fmov	d0, x9
   212d4:	and	x7, x13, x7
   212d8:	and	x11, x15, x11
   212dc:	lsl	x4, x14, x4
   212e0:	csel	x4, xzr, x4, ge	// ge = tcont
   212e4:	cnt	v0.8b, v0.8b
   212e8:	mov	x13, x7
   212ec:	mov	x15, x11
   212f0:	orr	x10, x4, x9
   212f4:	cbz	x10, 21388 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2da0>
   212f8:	ldp	x10, x16, [x12, #64]
   212fc:	fmov	d1, x4
   21300:	addv	b0, v0.8b
   21304:	and	x10, x10, x4
   21308:	and	x16, x16, x9
   2130c:	cnt	v2.8b, v1.8b
   21310:	orr	x10, x10, x16
   21314:	cbnz	x10, 21388 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2da0>
   21318:	ldp	x10, x16, [x12, #48]
   2131c:	addv	b2, v2.8b
   21320:	and	x16, x16, x9
   21324:	and	x9, x10, x4
   21328:	umov	w4, v0.b[0]
   2132c:	fmov	d0, x16
   21330:	cnt	v1.8b, v0.8b
   21334:	fmov	d0, x9
   21338:	umov	w9, v2.b[0]
   2133c:	cnt	v0.8b, v0.8b
   21340:	and	x4, x4, #0xff
   21344:	addv	b1, v1.8b
   21348:	add	w9, w4, w9, uxtb
   2134c:	addv	b0, v0.8b
   21350:	umov	w10, v1.b[0]
   21354:	umov	w4, v0.b[0]
   21358:	and	x10, x10, #0xff
   2135c:	add	w4, w10, w4, uxtb
   21360:	cmp	w9, w4
   21364:	b.ne	21388 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2da0>  // b.any
   21368:	sub	w9, w3, #0x40
   2136c:	lsl	x3, x14, x3
   21370:	cmp	w9, #0x0
   21374:	lsl	x4, x14, x9
   21378:	csel	x3, xzr, x3, ge	// ge = tcont
   2137c:	csel	x4, x4, xzr, ge	// ge = tcont
   21380:	orr	x0, x0, x3
   21384:	orr	x1, x1, x4
   21388:	orr	x7, x7, x11
   2138c:	cbnz	x7, 21298 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cb0>
   21390:	bic	x6, x6, x0
   21394:	bic	x5, x5, x1
   21398:	b	1ea14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x42c>
   2139c:	str	w1, [x0, #40]
   213a0:	str	w5, [x0, #44]
   213a4:	b	1eb54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x56c>
   213a8:	str	w1, [x0, #24]
   213ac:	b	20d0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2724>
   213b0:	str	w1, [x0, #32]
   213b4:	b	1fa84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x149c>
   213b8:	str	w1, [x0, #24]
   213bc:	b	1fb48 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1560>
   213c0:	cbnz	w20, 21c98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x36b0>
   213c4:	ldr	x12, [x29, #248]
   213c8:	mov	x13, x6
   213cc:	mov	x15, x5
   213d0:	mov	x0, #0x0                   	// #0
   213d4:	mov	x1, #0x0                   	// #0
   213d8:	mov	x14, #0x1                   	// #1
   213dc:	rbit	x3, x15
   213e0:	rbit	x4, x13
   213e4:	clz	x3, x3
   213e8:	cmp	x13, #0x0
   213ec:	clz	x4, x4
   213f0:	add	w3, w3, #0x40
   213f4:	csel	w3, w3, w4, eq	// eq = none
   213f8:	subs	x4, x13, #0x1
   213fc:	sub	w7, w3, #0x3f
   21400:	add	w9, w3, #0x1
   21404:	sbc	x11, x15, xzr
   21408:	sub	w17, w3, #0x3e
   2140c:	cmp	w7, #0x0
   21410:	lsl	x16, x14, x7
   21414:	add	w7, w3, #0x2
   21418:	csel	x16, x16, xzr, ge	// ge = tcont
   2141c:	lsl	x9, x14, x9
   21420:	csel	x9, xzr, x9, ge	// ge = tcont
   21424:	cmp	w17, #0x0
   21428:	lsl	x10, x14, x17
   2142c:	lsl	x7, x14, x7
   21430:	csel	x10, x10, xzr, ge	// ge = tcont
   21434:	csel	x7, xzr, x7, ge	// ge = tcont
   21438:	orr	x10, x16, x10
   2143c:	orr	x7, x9, x7
   21440:	fmov	d0, x10
   21444:	fmov	d1, x7
   21448:	and	x4, x13, x4
   2144c:	and	x11, x15, x11
   21450:	mov	x13, x4
   21454:	orr	v4.8b, v1.8b, v0.8b
   21458:	cnt	v2.8b, v0.8b
   2145c:	mov	x15, x11
   21460:	cnt	v3.8b, v1.8b
   21464:	fmov	x7, d4
   21468:	cbz	x7, 214f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f10>
   2146c:	fmov	x10, d1
   21470:	addv	b2, v2.8b
   21474:	ldp	x7, x9, [x12, #64]
   21478:	addv	b3, v3.8b
   2147c:	and	x7, x7, x10
   21480:	fmov	x10, d0
   21484:	and	x9, x9, x10
   21488:	orr	x7, x7, x9
   2148c:	cbnz	x7, 214f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f10>
   21490:	ldr	d4, [x12, #56]
   21494:	umov	w7, v2.b[0]
   21498:	umov	w9, v3.b[0]
   2149c:	and	v0.8b, v4.8b, v0.8b
   214a0:	ldr	d4, [x12, #48]
   214a4:	and	x7, x7, #0xff
   214a8:	add	w9, w7, w9, uxtb
   214ac:	and	v1.8b, v4.8b, v1.8b
   214b0:	cnt	v0.8b, v0.8b
   214b4:	cnt	v1.8b, v1.8b
   214b8:	addv	b0, v0.8b
   214bc:	addv	b1, v1.8b
   214c0:	umov	w10, v0.b[0]
   214c4:	umov	w7, v1.b[0]
   214c8:	and	x10, x10, #0xff
   214cc:	add	w7, w10, w7, uxtb
   214d0:	cmp	w9, w7
   214d4:	b.ne	214f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f10>  // b.any
   214d8:	sub	w9, w3, #0x40
   214dc:	lsl	x3, x14, x3
   214e0:	cmp	w9, #0x0
   214e4:	lsl	x7, x14, x9
   214e8:	csel	x3, xzr, x3, ge	// ge = tcont
   214ec:	csel	x7, x7, xzr, ge	// ge = tcont
   214f0:	orr	x0, x0, x3
   214f4:	orr	x1, x1, x7
   214f8:	orr	x4, x4, x11
   214fc:	cbnz	x4, 213dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2df4>
   21500:	bic	x6, x6, x0
   21504:	bic	x5, x5, x1
   21508:	b	1ea14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x42c>
   2150c:	cbnz	w20, 21960 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3378>
   21510:	mov	x0, x6
   21514:	mov	x1, x5
   21518:	subs	x3, x0, #0x1
   2151c:	and	x0, x0, x3
   21520:	sbc	x3, x1, xzr
   21524:	and	x1, x1, x3
   21528:	orr	x3, x0, x1
   2152c:	cbnz	x3, 21518 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f30>
   21530:	mov	x0, #0x0                   	// #0
   21534:	mov	x1, #0x0                   	// #0
   21538:	bic	x6, x6, x0
   2153c:	bic	x5, x5, x1
   21540:	b	1ea14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x42c>
   21544:	cbnz	w20, 215d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2fe8>
   21548:	rbit	x9, x1
   2154c:	rbit	x10, x0
   21550:	clz	x9, x9
   21554:	cmp	x0, #0x0
   21558:	clz	x10, x10
   2155c:	add	w9, w9, #0x40
   21560:	csel	w9, w9, w10, eq	// eq = none
   21564:	subs	x17, x0, #0x1
   21568:	sub	w10, w9, #0x40
   2156c:	sub	w13, w9, #0x3f
   21570:	sbc	x16, x1, xzr
   21574:	lsl	x12, x3, x9
   21578:	cmp	w10, #0x0
   2157c:	add	w9, w9, #0x1
   21580:	lsl	x11, x3, x10
   21584:	csel	x12, xzr, x12, ge	// ge = tcont
   21588:	csel	x11, x11, xzr, ge	// ge = tcont
   2158c:	cmp	w13, #0x0
   21590:	lsl	x10, x3, x13
   21594:	csel	x10, x10, xzr, ge	// ge = tcont
   21598:	lsl	x9, x3, x9
   2159c:	csel	x9, xzr, x9, ge	// ge = tcont
   215a0:	and	x0, x0, x17
   215a4:	and	x1, x1, x16
   215a8:	orr	x5, x5, x12
   215ac:	orr	x4, x4, x11
   215b0:	orr	x7, x7, x9
   215b4:	orr	x6, x6, x10
   215b8:	subs	w2, w2, #0x1
   215bc:	b.eq	20f8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29a4>  // b.none
   215c0:	orr	x9, x0, x1
   215c4:	cbnz	x9, 21548 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f60>
   215c8:	mov	w9, #0x1                   	// #1
   215cc:	b	211a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bbc>
   215d0:	rbit	x9, x1
   215d4:	rbit	x10, x0
   215d8:	clz	x9, x9
   215dc:	cmp	x0, #0x0
   215e0:	clz	x10, x10
   215e4:	add	w9, w9, #0x40
   215e8:	csel	w9, w9, w10, eq	// eq = none
   215ec:	subs	x17, x0, #0x1
   215f0:	sub	w10, w9, #0x40
   215f4:	sub	w13, w9, #0x3f
   215f8:	sbc	x16, x1, xzr
   215fc:	lsl	x12, x3, x9
   21600:	cmp	w10, #0x0
   21604:	add	w9, w9, #0x1
   21608:	csel	x12, xzr, x12, ge	// ge = tcont
   2160c:	lsl	x11, x3, x10
   21610:	csel	x11, x11, xzr, ge	// ge = tcont
   21614:	cmp	w13, #0x0
   21618:	lsl	x10, x3, x13
   2161c:	csel	x10, x10, xzr, ge	// ge = tcont
   21620:	lsl	x9, x3, x9
   21624:	csel	x9, xzr, x9, ge	// ge = tcont
   21628:	orr	x9, x9, x12
   2162c:	orr	x10, x10, x11
   21630:	and	x0, x0, x17
   21634:	and	x1, x1, x16
   21638:	orr	x5, x5, x12
   2163c:	orr	x4, x4, x11
   21640:	orr	x7, x7, x9
   21644:	orr	x6, x6, x10
   21648:	subs	w2, w2, #0x1
   2164c:	b.eq	20f8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29a4>  // b.none
   21650:	orr	x9, x0, x1
   21654:	cbnz	x9, 215d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2fe8>
   21658:	mov	w9, #0x1                   	// #1
   2165c:	b	211a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bbc>
   21660:	rbit	x9, x1
   21664:	rbit	x10, x0
   21668:	clz	x9, x9
   2166c:	cmp	x0, #0x0
   21670:	clz	x10, x10
   21674:	add	w9, w9, #0x40
   21678:	csel	w9, w9, w10, eq	// eq = none
   2167c:	subs	x13, x0, #0x1
   21680:	sub	w11, w9, #0x40
   21684:	sbc	x12, x1, xzr
   21688:	cmp	w11, #0x0
   2168c:	lsl	x9, x3, x9
   21690:	lsl	x10, x3, x11
   21694:	csel	x9, xzr, x9, ge	// ge = tcont
   21698:	csel	x10, x10, xzr, ge	// ge = tcont
   2169c:	and	x0, x0, x13
   216a0:	and	x1, x1, x12
   216a4:	orr	x5, x5, x9
   216a8:	orr	x4, x4, x10
   216ac:	orr	x7, x7, x9
   216b0:	orr	x6, x6, x10
   216b4:	subs	w2, w2, #0x1
   216b8:	b.eq	20f8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29a4>  // b.none
   216bc:	orr	x9, x0, x1
   216c0:	cbnz	x9, 21660 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3078>
   216c4:	mov	w9, #0x1                   	// #1
   216c8:	b	211a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bbc>
   216cc:	rbit	x9, x1
   216d0:	rbit	x10, x0
   216d4:	clz	x9, x9
   216d8:	cmp	x0, #0x0
   216dc:	clz	x10, x10
   216e0:	add	w9, w9, #0x40
   216e4:	csel	w9, w9, w10, eq	// eq = none
   216e8:	subs	x17, x0, #0x1
   216ec:	sub	w10, w9, #0x40
   216f0:	sub	w18, w9, #0x3f
   216f4:	sbc	x16, x1, xzr
   216f8:	cmp	w10, #0x0
   216fc:	lsl	x12, x3, x10
   21700:	add	w10, w9, #0x1
   21704:	csel	x12, x12, xzr, ge	// ge = tcont
   21708:	sub	w25, w9, #0x3e
   2170c:	lsl	x13, x3, x9
   21710:	add	w9, w9, #0x2
   21714:	csel	x13, xzr, x13, ge	// ge = tcont
   21718:	cmp	w18, #0x0
   2171c:	lsl	x11, x3, x18
   21720:	csel	x11, x11, xzr, ge	// ge = tcont
   21724:	lsl	x10, x3, x10
   21728:	csel	x10, xzr, x10, ge	// ge = tcont
   2172c:	cmp	w25, #0x0
   21730:	lsl	x18, x3, x25
   21734:	lsl	x9, x3, x9
   21738:	csel	x18, x18, xzr, ge	// ge = tcont
   2173c:	csel	x9, xzr, x9, ge	// ge = tcont
   21740:	orr	x7, x7, x13
   21744:	orr	x9, x10, x9
   21748:	orr	x6, x6, x12
   2174c:	orr	x10, x11, x18
   21750:	and	x0, x0, x17
   21754:	and	x1, x1, x16
   21758:	orr	x5, x5, x13
   2175c:	orr	x4, x4, x12
   21760:	orr	x7, x9, x7
   21764:	orr	x6, x10, x6
   21768:	subs	w2, w2, #0x1
   2176c:	b.eq	20f8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29a4>  // b.none
   21770:	orr	x9, x0, x1
   21774:	cbnz	x9, 216cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x30e4>
   21778:	mov	w9, #0x1                   	// #1
   2177c:	b	211a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bbc>
   21780:	cbnz	w20, 2180c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3224>
   21784:	rbit	x9, x1
   21788:	rbit	x10, x0
   2178c:	clz	x9, x9
   21790:	cmp	x0, #0x0
   21794:	clz	x10, x10
   21798:	add	w9, w9, #0x40
   2179c:	csel	w9, w9, w10, eq	// eq = none
   217a0:	subs	x17, x0, #0x1
   217a4:	sub	w10, w9, #0x40
   217a8:	sub	w13, w9, #0x3e
   217ac:	sbc	x16, x1, xzr
   217b0:	lsl	x12, x3, x9
   217b4:	cmp	w10, #0x0
   217b8:	add	w9, w9, #0x2
   217bc:	lsl	x11, x3, x10
   217c0:	csel	x12, xzr, x12, ge	// ge = tcont
   217c4:	csel	x11, x11, xzr, ge	// ge = tcont
   217c8:	cmp	w13, #0x0
   217cc:	lsl	x10, x3, x13
   217d0:	csel	x10, x10, xzr, ge	// ge = tcont
   217d4:	lsl	x9, x3, x9
   217d8:	csel	x9, xzr, x9, ge	// ge = tcont
   217dc:	and	x0, x0, x17
   217e0:	and	x1, x1, x16
   217e4:	orr	x5, x5, x12
   217e8:	orr	x4, x4, x11
   217ec:	orr	x7, x7, x9
   217f0:	orr	x6, x6, x10
   217f4:	subs	w2, w2, #0x1
   217f8:	b.eq	20f8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29a4>  // b.none
   217fc:	orr	x9, x0, x1
   21800:	cbnz	x9, 21784 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x319c>
   21804:	mov	w9, #0x1                   	// #1
   21808:	b	211a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bbc>
   2180c:	rbit	x9, x1
   21810:	rbit	x10, x0
   21814:	clz	x9, x9
   21818:	cmp	x0, #0x0
   2181c:	clz	x10, x10
   21820:	add	w9, w9, #0x40
   21824:	csel	w9, w9, w10, eq	// eq = none
   21828:	subs	x17, x0, #0x1
   2182c:	sub	w10, w9, #0x40
   21830:	sub	w13, w9, #0x3e
   21834:	sbc	x16, x1, xzr
   21838:	lsl	x12, x3, x9
   2183c:	cmp	w10, #0x0
   21840:	add	w9, w9, #0x2
   21844:	csel	x12, xzr, x12, ge	// ge = tcont
   21848:	lsl	x11, x3, x10
   2184c:	csel	x11, x11, xzr, ge	// ge = tcont
   21850:	cmp	w13, #0x0
   21854:	lsl	x10, x3, x13
   21858:	csel	x10, x10, xzr, ge	// ge = tcont
   2185c:	lsl	x9, x3, x9
   21860:	csel	x9, xzr, x9, ge	// ge = tcont
   21864:	orr	x9, x9, x12
   21868:	orr	x10, x10, x11
   2186c:	and	x0, x0, x17
   21870:	and	x1, x1, x16
   21874:	orr	x5, x5, x12
   21878:	orr	x4, x4, x11
   2187c:	orr	x7, x7, x9
   21880:	orr	x6, x6, x10
   21884:	subs	w2, w2, #0x1
   21888:	b.eq	20f8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29a4>  // b.none
   2188c:	orr	x9, x0, x1
   21890:	cbnz	x9, 2180c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3224>
   21894:	mov	w9, #0x1                   	// #1
   21898:	b	211a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bbc>
   2189c:	ldr	x1, [x1, #168]
   218a0:	cbz	x1, 1e688 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa0>
   218a4:	add	x0, x29, #0x1e0
   218a8:	str	x0, [x29, #336]
   218ac:	b	1e698 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xb0>
   218b0:	dsb	st
   218b4:	ldr	x25, [x29, #392]
   218b8:	ldr	x0, [x25, #16]
   218bc:	cbz	x0, 218c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32e0>
   218c0:	bl	bae0 <get_sys_cnt_aicpu()>
   218c4:	mov	x20, x0
   218c8:	cmp	w28, #0x0
   218cc:	b.le	1eb0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x524>
   218d0:	ldr	x0, [x29, #408]
   218d4:	sub	w23, w28, #0x1
   218d8:	mov	w1, #0x20                  	// #32
   218dc:	ldr	w21, [x0]
   218e0:	add	x0, x25, #0x20
   218e4:	umaddl	x23, w23, w1, x0
   218e8:	lsl	w0, w21, #4
   218ec:	mov	x1, #0x3e0                 	// #992
   218f0:	add	x28, x1, w0, sxtw #4
   218f4:	b	21910 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3328>
   218f8:	ldr	w1, [x25, #8]
   218fc:	ldr	x0, [x25], #32
   21900:	add	x0, x0, #0xa0
   21904:	bl	abd8 <reg_store_release(unsigned int volatile*, unsigned int)>
   21908:	cmp	x23, x25
   2190c:	b.eq	1eb0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x524>  // b.none
   21910:	ldr	x0, [x25, #16]
   21914:	cbz	x0, 2191c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3334>
   21918:	str	x20, [x0]
   2191c:	ldr	w27, [x25, #24]
   21920:	cmp	w27, #0xf
   21924:	b.hi	218f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3310>  // b.pmore
   21928:	bl	15d28 <get_platform_phase_base>
   2192c:	cmp	x0, #0x0
   21930:	ccmp	w21, #0x5, #0x2, ne	// ne = any
   21934:	b.hi	218f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3310>  // b.pmore
   21938:	adds	x19, x0, x28
   2193c:	b.eq	218f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3310>  // b.none
   21940:	sbfiz	x27, x27, #4, #32
   21944:	bl	bae0 <get_sys_cnt_aicpu()>
   21948:	ldr	x1, [x19, x27]
   2194c:	cmp	x0, x1
   21950:	b.cs	218f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3310>  // b.hs, b.nlast
   21954:	str	x0, [x19, x27]
   21958:	b	218f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3310>
   2195c:	nop
   21960:	ldr	x0, [x29, #152]
   21964:	mov	x12, x6
   21968:	ldr	x11, [x29, #248]
   2196c:	mov	x14, x5
   21970:	mov	x1, #0x0                   	// #0
   21974:	mov	x15, #0x1                   	// #1
   21978:	ldr	x16, [x0, #4736]
   2197c:	ldr	x17, [x0, #4744]
   21980:	mov	x0, #0x0                   	// #0
   21984:	rbit	x3, x14
   21988:	rbit	x4, x12
   2198c:	clz	x3, x3
   21990:	cmp	x12, #0x0
   21994:	clz	x4, x4
   21998:	add	w3, w3, #0x40
   2199c:	csel	w3, w3, w4, eq	// eq = none
   219a0:	subs	x4, x12, #0x1
   219a4:	sub	w7, w3, #0x40
   219a8:	sbc	x18, x14, xzr
   219ac:	cmp	w7, #0x0
   219b0:	lsl	x3, x15, x3
   219b4:	lsl	x13, x15, x7
   219b8:	csel	x13, x13, xzr, ge	// ge = tcont
   219bc:	fmov	d0, x13
   219c0:	csel	x3, xzr, x3, ge	// ge = tcont
   219c4:	and	x4, x12, x4
   219c8:	and	x18, x14, x18
   219cc:	cnt	v3.8b, v0.8b
   219d0:	fmov	d0, x3
   219d4:	and	x7, x3, x16
   219d8:	and	x9, x13, x17
   219dc:	mov	x12, x4
   219e0:	cnt	v2.8b, v0.8b
   219e4:	mov	x14, x18
   219e8:	orr	x7, x7, x9
   219ec:	cbnz	x7, 21a4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3464>
   219f0:	ldp	x7, x9, [x11, #48]
   219f4:	addv	b3, v3.8b
   219f8:	addv	b2, v2.8b
   219fc:	and	x9, x9, x13
   21a00:	fmov	d0, x9
   21a04:	and	x7, x7, x3
   21a08:	cnt	v1.8b, v0.8b
   21a0c:	fmov	d0, x7
   21a10:	umov	w7, v3.b[0]
   21a14:	cnt	v0.8b, v0.8b
   21a18:	umov	w9, v2.b[0]
   21a1c:	addv	b1, v1.8b
   21a20:	and	x7, x7, #0xff
   21a24:	addv	b0, v0.8b
   21a28:	add	w9, w7, w9, uxtb
   21a2c:	umov	w10, v1.b[0]
   21a30:	umov	w7, v0.b[0]
   21a34:	and	x10, x10, #0xff
   21a38:	add	w7, w10, w7, uxtb
   21a3c:	cmp	w9, w7
   21a40:	b.ne	21a4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3464>  // b.any
   21a44:	orr	x0, x0, x3
   21a48:	orr	x1, x1, x13
   21a4c:	orr	x4, x4, x18
   21a50:	cbnz	x4, 21984 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x339c>
   21a54:	bic	x6, x6, x0
   21a58:	bic	x5, x5, x1
   21a5c:	b	1ea14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x42c>
   21a60:	ldr	x9, [x29, #248]
   21a64:	mov	x10, x6
   21a68:	mov	x16, x5
   21a6c:	mov	x0, #0x0                   	// #0
   21a70:	mov	x1, #0x0                   	// #0
   21a74:	mov	x18, #0x1                   	// #1
   21a78:	ldp	x13, x17, [x9, #64]
   21a7c:	rbit	x3, x16
   21a80:	rbit	x4, x10
   21a84:	clz	x3, x3
   21a88:	cmp	x10, #0x0
   21a8c:	clz	x4, x4
   21a90:	add	w3, w3, #0x40
   21a94:	csel	w3, w3, w4, eq	// eq = none
   21a98:	subs	x7, x10, #0x1
   21a9c:	sub	w4, w3, #0x40
   21aa0:	sub	w14, w3, #0x3e
   21aa4:	sbc	x15, x16, xzr
   21aa8:	cmp	w4, #0x0
   21aac:	lsl	x11, x18, x4
   21ab0:	csel	x11, x11, xzr, ge	// ge = tcont
   21ab4:	lsl	x12, x18, x3
   21ab8:	csel	x12, xzr, x12, ge	// ge = tcont
   21abc:	cmp	w14, #0x0
   21ac0:	lsl	x4, x18, x14
   21ac4:	add	w3, w3, #0x2
   21ac8:	csel	x4, x4, xzr, ge	// ge = tcont
   21acc:	orr	x4, x4, x11
   21ad0:	fmov	d0, x4
   21ad4:	lsl	x3, x18, x3
   21ad8:	csel	x3, xzr, x3, ge	// ge = tcont
   21adc:	orr	x3, x3, x12
   21ae0:	cnt	v3.8b, v0.8b
   21ae4:	fmov	d0, x3
   21ae8:	and	x7, x10, x7
   21aec:	and	x15, x16, x15
   21af0:	and	x14, x13, x3
   21af4:	and	x21, x17, x4
   21af8:	cnt	v2.8b, v0.8b
   21afc:	mov	x10, x7
   21b00:	mov	x16, x15
   21b04:	orr	x14, x14, x21
   21b08:	cbnz	x14, 21b68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3580>
   21b0c:	ldp	x14, x21, [x9, #48]
   21b10:	addv	b3, v3.8b
   21b14:	addv	b2, v2.8b
   21b18:	and	x4, x21, x4
   21b1c:	fmov	d0, x4
   21b20:	and	x3, x14, x3
   21b24:	cnt	v1.8b, v0.8b
   21b28:	fmov	d0, x3
   21b2c:	umov	w3, v3.b[0]
   21b30:	cnt	v0.8b, v0.8b
   21b34:	umov	w4, v2.b[0]
   21b38:	addv	b1, v1.8b
   21b3c:	and	x3, x3, #0xff
   21b40:	addv	b0, v0.8b
   21b44:	add	w4, w3, w4, uxtb
   21b48:	umov	w14, v1.b[0]
   21b4c:	umov	w3, v0.b[0]
   21b50:	and	x14, x14, #0xff
   21b54:	add	w3, w14, w3, uxtb
   21b58:	cmp	w4, w3
   21b5c:	b.ne	21b68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3580>  // b.any
   21b60:	orr	x0, x0, x12
   21b64:	orr	x1, x1, x11
   21b68:	orr	x7, x7, x15
   21b6c:	cbnz	x7, 21a7c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3494>
   21b70:	bic	x6, x6, x0
   21b74:	bic	x5, x5, x1
   21b78:	b	1ea14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x42c>
   21b7c:	ldr	x9, [x29, #248]
   21b80:	mov	x10, x6
   21b84:	mov	x16, x5
   21b88:	mov	x0, #0x0                   	// #0
   21b8c:	mov	x1, #0x0                   	// #0
   21b90:	mov	x18, #0x1                   	// #1
   21b94:	ldp	x13, x17, [x9, #64]
   21b98:	rbit	x3, x16
   21b9c:	rbit	x4, x10
   21ba0:	clz	x3, x3
   21ba4:	cmp	x10, #0x0
   21ba8:	clz	x4, x4
   21bac:	add	w3, w3, #0x40
   21bb0:	csel	w3, w3, w4, eq	// eq = none
   21bb4:	subs	x7, x10, #0x1
   21bb8:	sub	w4, w3, #0x40
   21bbc:	sub	w14, w3, #0x3f
   21bc0:	sbc	x15, x16, xzr
   21bc4:	cmp	w4, #0x0
   21bc8:	lsl	x11, x18, x4
   21bcc:	csel	x11, x11, xzr, ge	// ge = tcont
   21bd0:	lsl	x12, x18, x3
   21bd4:	csel	x12, xzr, x12, ge	// ge = tcont
   21bd8:	cmp	w14, #0x0
   21bdc:	lsl	x4, x18, x14
   21be0:	add	w3, w3, #0x1
   21be4:	csel	x4, x4, xzr, ge	// ge = tcont
   21be8:	orr	x4, x4, x11
   21bec:	fmov	d0, x4
   21bf0:	lsl	x3, x18, x3
   21bf4:	csel	x3, xzr, x3, ge	// ge = tcont
   21bf8:	orr	x3, x3, x12
   21bfc:	cnt	v3.8b, v0.8b
   21c00:	fmov	d0, x3
   21c04:	and	x7, x10, x7
   21c08:	and	x15, x16, x15
   21c0c:	and	x14, x13, x3
   21c10:	and	x21, x17, x4
   21c14:	cnt	v2.8b, v0.8b
   21c18:	mov	x10, x7
   21c1c:	mov	x16, x15
   21c20:	orr	x14, x14, x21
   21c24:	cbnz	x14, 21c84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x369c>
   21c28:	ldp	x14, x21, [x9, #48]
   21c2c:	addv	b3, v3.8b
   21c30:	addv	b2, v2.8b
   21c34:	and	x4, x21, x4
   21c38:	fmov	d0, x4
   21c3c:	and	x3, x14, x3
   21c40:	cnt	v1.8b, v0.8b
   21c44:	fmov	d0, x3
   21c48:	umov	w3, v3.b[0]
   21c4c:	cnt	v0.8b, v0.8b
   21c50:	umov	w4, v2.b[0]
   21c54:	addv	b1, v1.8b
   21c58:	and	x3, x3, #0xff
   21c5c:	addv	b0, v0.8b
   21c60:	add	w4, w3, w4, uxtb
   21c64:	umov	w14, v1.b[0]
   21c68:	umov	w3, v0.b[0]
   21c6c:	and	x14, x14, #0xff
   21c70:	add	w3, w14, w3, uxtb
   21c74:	cmp	w4, w3
   21c78:	b.ne	21c84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x369c>  // b.any
   21c7c:	orr	x0, x0, x12
   21c80:	orr	x1, x1, x11
   21c84:	orr	x7, x7, x15
   21c88:	cbnz	x7, 21b98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x35b0>
   21c8c:	bic	x6, x6, x0
   21c90:	bic	x5, x5, x1
   21c94:	b	1ea14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x42c>
   21c98:	ldr	x10, [x29, #248]
   21c9c:	mov	x18, x6
   21ca0:	mov	x21, x5
   21ca4:	mov	x0, #0x0                   	// #0
   21ca8:	mov	x1, #0x0                   	// #0
   21cac:	mov	x12, #0x1                   	// #1
   21cb0:	ldp	x13, x17, [x10, #64]
   21cb4:	rbit	x3, x21
   21cb8:	rbit	x4, x18
   21cbc:	clz	x3, x3
   21cc0:	cmp	x18, #0x0
   21cc4:	clz	x4, x4
   21cc8:	add	w3, w3, #0x40
   21ccc:	csel	w3, w3, w4, eq	// eq = none
   21cd0:	subs	x14, x18, #0x1
   21cd4:	sub	w4, w3, #0x40
   21cd8:	sub	w16, w3, #0x3e
   21cdc:	sbc	x15, x21, xzr
   21ce0:	cmp	w4, #0x0
   21ce4:	lsl	x7, x12, x4
   21ce8:	add	w4, w3, #0x2
   21cec:	sub	w25, w3, #0x3f
   21cf0:	csel	x7, x7, xzr, ge	// ge = tcont
   21cf4:	lsl	x9, x12, x3
   21cf8:	csel	x9, xzr, x9, ge	// ge = tcont
   21cfc:	cmp	w16, #0x0
   21d00:	lsl	x11, x12, x16
   21d04:	lsl	x4, x12, x4
   21d08:	csel	x11, x11, xzr, ge	// ge = tcont
   21d0c:	csel	x4, xzr, x4, ge	// ge = tcont
   21d10:	cmp	w25, #0x0
   21d14:	add	w3, w3, #0x1
   21d18:	lsl	x16, x12, x25
   21d1c:	csel	x16, x16, xzr, ge	// ge = tcont
   21d20:	and	x15, x21, x15
   21d24:	orr	x11, x11, x16
   21d28:	lsl	x3, x12, x3
   21d2c:	orr	x16, x11, x7
   21d30:	csel	x3, xzr, x3, ge	// ge = tcont
   21d34:	fmov	d0, x16
   21d38:	orr	x3, x4, x3
   21d3c:	orr	x3, x3, x9
   21d40:	and	x4, x18, x14
   21d44:	cnt	v3.8b, v0.8b
   21d48:	fmov	d0, x3
   21d4c:	and	x11, x13, x3
   21d50:	and	x14, x17, x16
   21d54:	cnt	v2.8b, v0.8b
   21d58:	mov	x18, x4
   21d5c:	mov	x21, x15
   21d60:	orr	x11, x11, x14
   21d64:	cbnz	x11, 21dc4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x37dc>
   21d68:	ldp	x11, x14, [x10, #48]
   21d6c:	addv	b3, v3.8b
   21d70:	addv	b2, v2.8b
   21d74:	and	x14, x14, x16
   21d78:	fmov	d0, x14
   21d7c:	and	x3, x11, x3
   21d80:	cnt	v1.8b, v0.8b
   21d84:	fmov	d0, x3
   21d88:	umov	w11, v3.b[0]
   21d8c:	cnt	v0.8b, v0.8b
   21d90:	umov	w3, v2.b[0]
   21d94:	addv	b1, v1.8b
   21d98:	and	x11, x11, #0xff
   21d9c:	addv	b0, v0.8b
   21da0:	add	w3, w11, w3, uxtb
   21da4:	umov	w14, v1.b[0]
   21da8:	umov	w11, v0.b[0]
   21dac:	and	x14, x14, #0xff
   21db0:	add	w11, w14, w11, uxtb
   21db4:	cmp	w11, w3
   21db8:	b.ne	21dc4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x37dc>  // b.any
   21dbc:	orr	x0, x0, x9
   21dc0:	orr	x1, x1, x7
   21dc4:	orr	x4, x4, x15
   21dc8:	cbnz	x4, 21cb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x36cc>
   21dcc:	b	1ea0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x424>
   21dd0:	stp	x7, x6, [x29, #416]
   21dd4:	stp	x5, x4, [x29, #432]
   21dd8:	b	20f9c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29b4>
   21ddc:	nop
