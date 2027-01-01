000000000001a298 <simpler::hbg::prg::Executor::boot()>:
   1a298:	sub	sp, sp, #0x30
   1a29c:	add	x1, x0, #0x700
   1a2a0:	mvni	v0.2s, #0x0
   1a2a4:	mov	w3, #0xffffffff            	// #-1
   1a2a8:	stp	x29, x30, [sp, #32]
   1a2ac:	add	x29, sp, #0x20
   1a2b0:	ldr	x7, [x0, #8]
   1a2b4:	stp	xzr, xzr, [x1]
   1a2b8:	stp	xzr, xzr, [x1, #16]
   1a2bc:	stp	xzr, xzr, [x1, #32]
   1a2c0:	stp	xzr, xzr, [x1, #48]
   1a2c4:	stp	xzr, xzr, [x1, #64]
   1a2c8:	stp	xzr, xzr, [x1, #80]
   1a2cc:	str	w3, [x0, #512]
   1a2d0:	str	d0, [x0, #1832]
   1a2d4:	ldr	w4, [x7, #12]
   1a2d8:	str	w3, [x0, #576]
   1a2dc:	cbz	w4, 1a324 <simpler::hbg::prg::Executor::boot()+0x8c>
   1a2e0:	add	w4, w4, w3
   1a2e4:	add	x5, x0, #0x340
   1a2e8:	mov	w6, #0xc0                  	// #192
   1a2ec:	ldr	x2, [x0, #152]
   1a2f0:	add	x1, x0, #0x280
   1a2f4:	umaddl	x4, w4, w6, x5
   1a2f8:	stp	xzr, xzr, [x2]
   1a2fc:	add	x1, x1, #0xc0
   1a300:	stp	xzr, xzr, [x2, #16]
   1a304:	add	x2, x2, #0x40
   1a308:	stp	xzr, xzr, [x2, #-32]
   1a30c:	stp	xzr, xzr, [x2, #-16]
   1a310:	stur	w3, [x1, #-192]
   1a314:	stur	w3, [x1, #-128]
   1a318:	stur	w3, [x1, #-64]
   1a31c:	cmp	x4, x1
   1a320:	b.ne	1a2f8 <simpler::hbg::prg::Executor::boot()+0x60>  // b.any
   1a324:	add	x1, x0, #0x100
   1a328:	str	wzr, [x1]
   1a32c:	ldr	w3, [x0, #188]
   1a330:	add	x2, x0, #0x140
   1a334:	ldr	w1, [x7, #44]
   1a338:	cmp	w1, w3
   1a33c:	csel	w1, w1, w3, ls	// ls = plast
   1a340:	str	w1, [x2]
   1a344:	add	x1, x0, #0x180
   1a348:	str	wzr, [x1]
   1a34c:	ldr	w1, [x0, #196]
   1a350:	cmp	w1, #0x1
   1a354:	b.ls	1a368 <simpler::hbg::prg::Executor::boot()+0xd0>  // b.plast
   1a358:	ldr	w1, [x0, #184]
   1a35c:	ldr	w2, [x7, #188]
   1a360:	cmp	w2, w1
   1a364:	b.hi	1a36c <simpler::hbg::prg::Executor::boot()+0xd4>  // b.pmore
   1a368:	str	wzr, [x0, #192]
   1a36c:	add	x1, x0, #0x184
   1a370:	strb	wzr, [x1]
   1a374:	add	x1, x0, #0x1c0
   1a378:	str	wzr, [x1]
   1a37c:	add	x1, x0, #0x1c4
   1a380:	str	wzr, [x1]
   1a384:	add	x1, x0, #0x1c8
   1a388:	str	wzr, [x1]
   1a38c:	ldr	w2, [x0, #192]
   1a390:	ldr	w3, [x7, #188]
   1a394:	ldr	x1, [x0, #8]
   1a398:	ldrb	w4, [x7, #28]
   1a39c:	ldp	w5, w6, [x7, #16]
   1a3a0:	str	w2, [sp, #8]
   1a3a4:	str	w3, [sp, #16]
   1a3a8:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1a3ac:	mov	w3, #0x5e                  	// #94
   1a3b0:	add	x2, x2, #0x4e2
   1a3b4:	ldr	w7, [x0, #184]
   1a3b8:	ldr	w0, [x1, #12]
   1a3bc:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1a3c0:	str	w0, [sp]
   1a3c4:	add	x1, x1, #0x4f8
   1a3c8:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x428>
   1a3cc:	add	x0, x0, #0xa40
   1a3d0:	bl	17b38 <unified_log_info>
   1a3d4:	ldp	x29, x30, [sp, #32]
   1a3d8:	add	sp, sp, #0x30
   1a3dc:	ret
000000000001a3e0 <simpler::hbg::prg::Executor::initialize(unsigned int)>:
   1a3e0:	stp	x29, x30, [sp, #-48]!
   1a3e4:	mov	x2, #0x140                 	// #320
   1a3e8:	mov	x29, sp
   1a3ec:	stp	x19, x20, [sp, #16]
   1a3f0:	mov	x19, x0
   1a3f4:	stp	x21, x22, [sp, #32]
   1a3f8:	mov	w21, w1
   1a3fc:	add	x0, x21, x21, lsl #2
   1a400:	adrp	x1, 41000 <aicpu_execute::__FUNCTION__+0x428>
   1a404:	add	x0, x19, x0, lsl #6
   1a408:	add	x1, x1, #0xa40
   1a40c:	add	x1, x1, #0x40
   1a410:	add	x0, x0, #0x780
   1a414:	bl	8ef0 <memcpy@plt>
   1a418:	ldr	x22, [x19, #8]
   1a41c:	mov	x20, x21
   1a420:	ldr	w0, [x22, #12]
   1a424:	cmp	w21, w0
   1a428:	b.cs	1a45c <simpler::hbg::prg::Executor::initialize(unsigned int)+0x7c>  // b.hs, b.nlast
   1a42c:	ldr	w1, [x22, #152]
   1a430:	lsl	x21, x21, #1
   1a434:	ldr	x0, [x19, #112]
   1a438:	mov	w2, w1
   1a43c:	mul	x21, x21, x2
   1a440:	cbz	w1, 1a45c <simpler::hbg::prg::Executor::initialize(unsigned int)+0x7c>
   1a444:	sub	w2, w1, #0x1
   1a448:	add	x0, x0, x21
   1a44c:	add	x2, x2, #0x1
   1a450:	mov	w1, #0x0                   	// #0
   1a454:	lsl	x2, x2, #1
   1a458:	bl	9010 <memset@plt>
   1a45c:	ldr	w3, [x22, #44]
   1a460:	add	w0, w20, #0x1
   1a464:	ldr	w1, [x19, #184]
   1a468:	umull	x2, w3, w20
   1a46c:	umull	x0, w0, w3
   1a470:	udiv	x2, x2, x1
   1a474:	udiv	x0, x0, x1
   1a478:	cmp	w2, w0
   1a47c:	b.cs	1a640 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x260>  // b.hs, b.nlast
   1a480:	and	x1, x2, #0xffffffff
   1a484:	sub	w11, w0, #0x1
   1a488:	sub	w11, w11, w2
   1a48c:	add	x13, x1, #0x1
   1a490:	lsl	x12, x1, #2
   1a494:	add	x11, x11, x13
   1a498:	add	x9, x12, x1
   1a49c:	add	x11, x11, x11, lsl #2
   1a4a0:	lsl	x9, x9, #2
   1a4a4:	lsl	x10, x1, #6
   1a4a8:	lsl	x14, x1, #5
   1a4ac:	lsl	x11, x11, #2
   1a4b0:	mov	w8, #0x2c                  	// #44
   1a4b4:	mov	w15, #0x1                   	// #1
   1a4b8:	ldr	x2, [x19, #24]
   1a4bc:	ldr	x0, [x19, #144]
   1a4c0:	add	x2, x2, x9
   1a4c4:	ldr	x3, [x19, #120]
   1a4c8:	add	x4, x0, x10
   1a4cc:	str	xzr, [x0, x10]
   1a4d0:	ldr	w0, [x2, #16]
   1a4d4:	cmp	w0, #0x0
   1a4d8:	cset	w0, eq	// eq = none
   1a4dc:	str	w0, [x4, #8]
   1a4e0:	strb	wzr, [x3, x1]
   1a4e4:	ldr	x4, [x19, #64]
   1a4e8:	cbz	x4, 1a5e0 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x200>
   1a4ec:	add	x4, x4, x14
   1a4f0:	ldr	w0, [x2, #12]
   1a4f4:	mov	w6, #0xffffffff            	// #-1
   1a4f8:	ldr	w7, [x4, #4]
   1a4fc:	sub	w0, w0, #0x1
   1a500:	add	w5, w7, w0
   1a504:	cmn	w0, #0x1
   1a508:	b.eq	1a53c <simpler::hbg::prg::Executor::initialize(unsigned int)+0x15c>  // b.none
   1a50c:	ldr	x1, [x19, #32]
   1a510:	ldr	w3, [x2, #8]
   1a514:	ldr	x16, [x19, #104]
   1a518:	add	w3, w0, w3
   1a51c:	umaddl	x1, w5, w8, x1
   1a520:	ldr	w1, [x1, #20]
   1a524:	cbz	w1, 1a5c0 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1e0>
   1a528:	str	w1, [x16, x3, lsl #2]
   1a52c:	sub	w0, w0, #0x1
   1a530:	add	w5, w7, w0
   1a534:	cmn	w0, #0x1
   1a538:	b.ne	1a50c <simpler::hbg::prg::Executor::initialize(unsigned int)+0x12c>  // b.any
   1a53c:	ldr	w0, [x4, #16]
   1a540:	cbz	w0, 1a590 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1b0>
   1a544:	ldr	x16, [x19, #88]
   1a548:	mov	w3, #0x0                   	// #0
   1a54c:	ldr	x5, [x19, #104]
   1a550:	ldr	w1, [x4, #12]
   1a554:	ldr	w0, [x2, #8]
   1a558:	add	w1, w3, w1
   1a55c:	add	w3, w3, #0x1
   1a560:	lsl	x1, x1, #3
   1a564:	sub	w0, w0, w7
   1a568:	add	x17, x16, x1
   1a56c:	ldr	w1, [x16, x1]
   1a570:	ldr	w17, [x17, #4]
   1a574:	add	w0, w0, w1
   1a578:	ldr	w1, [x5, x0, lsl #2]
   1a57c:	add	w1, w1, w17
   1a580:	str	w1, [x5, x0, lsl #2]
   1a584:	ldr	w0, [x4, #16]
   1a588:	cmp	w0, w3
   1a58c:	b.hi	1a550 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x170>  // b.pmore
   1a590:	ldr	x0, [x19, #128]
   1a594:	add	x9, x9, #0x14
   1a598:	add	x10, x10, #0x40
   1a59c:	mov	x1, x13
   1a5a0:	add	x14, x14, #0x20
   1a5a4:	cmp	x9, x11
   1a5a8:	str	w6, [x0, x12]
   1a5ac:	add	x12, x12, #0x4
   1a5b0:	b.eq	1a640 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x260>  // b.none
   1a5b4:	add	x13, x13, #0x1
   1a5b8:	b	1a4b8 <simpler::hbg::prg::Executor::initialize(unsigned int)+0xd8>
   1a5bc:	nop
   1a5c0:	str	w15, [x16, x3, lsl #2]
   1a5c4:	ldr	x3, [x19, #136]
   1a5c8:	ldr	w1, [x2, #8]
   1a5cc:	add	w1, w0, w1
   1a5d0:	str	w6, [x3, x1, lsl #2]
   1a5d4:	mov	w6, w5
   1a5d8:	b	1a4fc <simpler::hbg::prg::Executor::initialize(unsigned int)+0x11c>
   1a5dc:	nop
   1a5e0:	ldr	x1, [x19, #24]
   1a5e4:	mov	w6, #0xffffffff            	// #-1
   1a5e8:	ldr	w0, [x2, #12]
   1a5ec:	add	x1, x1, x9
   1a5f0:	ldr	w16, [x1, #8]
   1a5f4:	b	1a62c <simpler::hbg::prg::Executor::initialize(unsigned int)+0x24c>
   1a5f8:	ldr	x3, [x19, #32]
   1a5fc:	ldr	w1, [x2, #8]
   1a600:	ldr	x7, [x19, #104]
   1a604:	add	w1, w0, w1
   1a608:	ldr	x5, [x19, #136]
   1a60c:	umaddl	x3, w4, w8, x3
   1a610:	ldr	w3, [x3, #20]
   1a614:	add	w3, w3, #0x1
   1a618:	str	w3, [x7, x1, lsl #2]
   1a61c:	ldr	w1, [x2, #8]
   1a620:	add	w1, w0, w1
   1a624:	str	w6, [x5, x1, lsl #2]
   1a628:	mov	w6, w4
   1a62c:	sub	w0, w0, #0x1
   1a630:	add	w4, w0, w16
   1a634:	cmn	w0, #0x1
   1a638:	b.ne	1a5f8 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x218>  // b.any
   1a63c:	b	1a590 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1b0>
   1a640:	ldp	x19, x20, [sp, #16]
   1a644:	ldp	x21, x22, [sp, #32]
   1a648:	ldp	x29, x30, [sp], #48
   1a64c:	ret
000000000001a650 <simpler::hbg::prg::Executor::reader() const>:
   1a650:	ldr	x0, [x0, #8]
   1a654:	ldp	w2, w1, [x0, #180]
   1a658:	add	x0, x0, x2
   1a65c:	ret
000000000001a660 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)>:
   1a660:	stp	x29, x30, [sp, #-48]!
   1a664:	mov	x3, x0
   1a668:	movi	v0.4s, #0x0
   1a66c:	mov	x29, sp
   1a670:	stp	x19, x20, [sp, #16]
   1a674:	str	x1, [x3], #8
   1a678:	stp	xzr, xzr, [x0, #8]
   1a67c:	stp	xzr, xzr, [x3, #16]
   1a680:	stp	xzr, xzr, [x3, #32]
   1a684:	stp	xzr, xzr, [x3, #48]
   1a688:	stp	xzr, xzr, [x3, #64]
   1a68c:	stp	xzr, xzr, [x3, #80]
   1a690:	stur	q0, [x0, #104]
   1a694:	stur	q0, [x0, #120]
   1a698:	stur	q0, [x0, #136]
   1a69c:	stur	q0, [x0, #152]
   1a6a0:	ldr	w4, [x2, #196]
   1a6a4:	ldr	x20, [x2, #200]
   1a6a8:	stp	xzr, xzr, [x0, #168]
   1a6ac:	cbz	w4, 1a6d0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x70>
   1a6b0:	tst	x20, #0x3f
   1a6b4:	b.eq	1a6e8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x88>  // b.none
   1a6b8:	mov	w19, #0x0                   	// #0
   1a6bc:	mov	w0, w19
   1a6c0:	ldp	x19, x20, [sp, #16]
   1a6c4:	ldp	x29, x30, [sp], #48
   1a6c8:	ret
   1a6cc:	nop
   1a6d0:	cmp	x20, #0x0
   1a6d4:	cset	w19, eq	// eq = none
   1a6d8:	mov	w0, w19
   1a6dc:	ldp	x19, x20, [sp, #16]
   1a6e0:	ldp	x29, x30, [sp], #48
   1a6e4:	ret
   1a6e8:	cmp	x20, #0x0
   1a6ec:	mov	w6, w4
   1a6f0:	cset	w19, eq	// eq = none
   1a6f4:	cmp	x6, #0xd7
   1a6f8:	cset	w5, ls	// ls = plast
   1a6fc:	orr	w19, w19, w5
   1a700:	cbnz	w19, 1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a704:	ldr	w5, [x20]
   1a708:	cmp	w5, #0x5
   1a70c:	b.ne	1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.any
   1a710:	ldr	w5, [x20, #4]
   1a714:	cmp	w5, #0xd7
   1a718:	b.ls	1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.plast
   1a71c:	cmp	x6, w5, uxtw
   1a720:	b.cc	1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.lo, b.ul, b.last
   1a724:	ldr	w7, [x20, #12]
   1a728:	cbz	w7, 1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a72c:	ldr	w9, [x20, #188]
   1a730:	cbz	w9, 1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a734:	ldr	w8, [x20, #44]
   1a738:	cmp	w9, w8
   1a73c:	b.hi	1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.pmore
   1a740:	ldr	w10, [x20, #52]
   1a744:	ldr	w9, [x20, #76]
   1a748:	mov	w13, w10
   1a74c:	umull	x11, w7, w10
   1a750:	cmp	x11, x9
   1a754:	b.ne	1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.any
   1a758:	ldr	w12, [x20, #184]
   1a75c:	cbz	w12, 1a784 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x124>
   1a760:	ldr	w9, [x20, #180]
   1a764:	cmp	w9, #0xd7
   1a768:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a76c:	b.cc	1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.lo, b.ul, b.last
   1a770:	sub	w14, w5, w9
   1a774:	cmp	w12, w14
   1a778:	b.hi	1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.pmore
   1a77c:	add	x9, x20, w9, uxtw
   1a780:	cbz	x9, 1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a784:	ldp	w9, w12, [x20, #112]
   1a788:	str	x20, [x0, #8]
   1a78c:	cmp	w9, #0xd7
   1a790:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a794:	b.cs	1a9a4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x344>  // b.hs, b.nlast
   1a798:	str	xzr, [x3, #88]
   1a79c:	cbnz	w12, 1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a7a0:	ldr	w18, [x20, #84]
   1a7a4:	str	x21, [x29, #32]
   1a7a8:	ldp	w9, w21, [x20, #32]
   1a7ac:	cmp	w9, #0xd7
   1a7b0:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a7b4:	b.cs	1a8a4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x244>  // b.hs, b.nlast
   1a7b8:	mov	x14, #0x0                   	// #0
   1a7bc:	ldr	w9, [x20, #40]
   1a7c0:	str	x14, [x3, #8]
   1a7c4:	cmp	w9, #0xd7
   1a7c8:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a7cc:	b.cs	1a924 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2c4>  // b.hs, b.nlast
   1a7d0:	mov	x15, #0x0                   	// #0
   1a7d4:	ldr	w9, [x20, #48]
   1a7d8:	str	x15, [x3, #16]
   1a7dc:	cmp	w9, #0xd7
   1a7e0:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a7e4:	b.cs	1a948 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2e8>  // b.hs, b.nlast
   1a7e8:	mov	x16, #0x0                   	// #0
   1a7ec:	ldp	w9, w13, [x20, #56]
   1a7f0:	str	x16, [x3, #24]
   1a7f4:	cmp	w9, #0xd7
   1a7f8:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a7fc:	b.cs	1a8c8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x268>  // b.hs, b.nlast
   1a800:	mov	x17, #0x0                   	// #0
   1a804:	ldp	w9, w13, [x20, #64]
   1a808:	str	x17, [x3, #32]
   1a80c:	cmp	w9, #0xd7
   1a810:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a814:	b.cs	1a8e8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x288>  // b.hs, b.nlast
   1a818:	mov	x13, #0x0                   	// #0
   1a81c:	ldr	w9, [x20, #72]
   1a820:	str	x13, [x3, #40]
   1a824:	cmp	w9, #0xd7
   1a828:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a82c:	b.cs	1a908 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2a8>  // b.hs, b.nlast
   1a830:	mov	x12, #0x0                   	// #0
   1a834:	str	x12, [x3, #48]
   1a838:	cbz	w18, 1a98c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x32c>
   1a83c:	ldr	w9, [x20, #80]
   1a840:	str	x22, [x29, #40]
   1a844:	cmp	w9, #0xd7
   1a848:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a84c:	b.cs	1ac94 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x634>  // b.hs, b.nlast
   1a850:	mov	x21, #0x0                   	// #0
   1a854:	ldp	w9, w11, [x20, #88]
   1a858:	str	x21, [x3, #56]
   1a85c:	cmp	w9, #0xd7
   1a860:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a864:	b.cs	1a96c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x30c>  // b.hs, b.nlast
   1a868:	mov	x10, #0x0                   	// #0
   1a86c:	ldp	w9, w22, [x20, #96]
   1a870:	str	x10, [x3, #64]
   1a874:	cmp	w9, #0xd7
   1a878:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a87c:	b.cs	1ac74 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x614>  // b.hs, b.nlast
   1a880:	mov	x9, #0x0                   	// #0
   1a884:	ldr	w11, [x20, #104]
   1a888:	str	x9, [x3, #72]
   1a88c:	cmp	w11, #0xd7
   1a890:	ccmp	w5, w11, #0x0, hi	// hi = pmore
   1a894:	b.cs	1ac28 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c8>  // b.hs, b.nlast
   1a898:	ldp	x21, x22, [x29, #32]
   1a89c:	str	xzr, [x3, #80]
   1a8a0:	b	1a6bc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c>
   1a8a4:	sub	w12, w5, w9
   1a8a8:	mov	x14, #0x14                  	// #20
   1a8ac:	udiv	x12, x12, x14
   1a8b0:	cmp	x12, w21, uxtw
   1a8b4:	b.cc	1a7b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x158>  // b.lo, b.ul, b.last
   1a8b8:	add	x14, x20, w9, uxtw
   1a8bc:	tst	x9, #0x3
   1a8c0:	csel	x14, x14, xzr, eq	// eq = none
   1a8c4:	b	1a7bc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x15c>
   1a8c8:	sub	w12, w5, w9
   1a8cc:	lsr	x12, x12, #2
   1a8d0:	cmp	x12, w13, uxtw
   1a8d4:	b.cc	1a800 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1a0>  // b.lo, b.ul, b.last
   1a8d8:	add	x17, x20, w9, uxtw
   1a8dc:	tst	x9, #0x3
   1a8e0:	csel	x17, x17, xzr, eq	// eq = none
   1a8e4:	b	1a804 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1a4>
   1a8e8:	sub	w12, w5, w9
   1a8ec:	lsr	x12, x12, #2
   1a8f0:	cmp	x12, w13, uxtw
   1a8f4:	b.cc	1a818 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1b8>  // b.lo, b.ul, b.last
   1a8f8:	tst	x9, #0x3
   1a8fc:	add	x9, x20, w9, uxtw
   1a900:	csel	x13, x9, xzr, eq	// eq = none
   1a904:	b	1a81c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1bc>
   1a908:	sub	w12, w5, w9
   1a90c:	cmp	x11, x12, lsr #4
   1a910:	b.hi	1a830 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1d0>  // b.pmore
   1a914:	tst	x9, #0x7
   1a918:	add	x9, x20, w9, uxtw
   1a91c:	csel	x12, x9, xzr, eq	// eq = none
   1a920:	b	1a834 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1d4>
   1a924:	sub	w12, w5, w9
   1a928:	mov	x15, #0x14                  	// #20
   1a92c:	udiv	x12, x12, x15
   1a930:	cmp	x12, w8, uxtw
   1a934:	b.cc	1a7d0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x170>  // b.lo, b.ul, b.last
   1a938:	add	x15, x20, w9, uxtw
   1a93c:	tst	x9, #0x3
   1a940:	csel	x15, x15, xzr, eq	// eq = none
   1a944:	b	1a7d4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x174>
   1a948:	sub	w12, w5, w9
   1a94c:	mov	x16, #0x2c                  	// #44
   1a950:	udiv	x12, x12, x16
   1a954:	cmp	x13, x12
   1a958:	b.hi	1a7e8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x188>  // b.pmore
   1a95c:	add	x16, x20, w9, uxtw
   1a960:	tst	x9, #0x3
   1a964:	csel	x16, x16, xzr, eq	// eq = none
   1a968:	b	1a7ec <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x18c>
   1a96c:	sub	w10, w5, w9
   1a970:	lsr	x10, x10, #3
   1a974:	cmp	x10, w11, uxtw
   1a978:	b.cc	1a868 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x208>  // b.lo, b.ul, b.last
   1a97c:	tst	x9, #0x3
   1a980:	add	x9, x20, w9, uxtw
   1a984:	csel	x10, x9, xzr, eq	// eq = none
   1a988:	b	1a86c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x20c>
   1a98c:	ldr	w9, [x20, #152]
   1a990:	str	xzr, [x3, #56]
   1a994:	cmp	w21, w9
   1a998:	b.eq	1aa08 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x3a8>  // b.none
   1a99c:	ldr	x21, [x29, #32]
   1a9a0:	b	1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a9a4:	sub	w14, w5, w9
   1a9a8:	mov	x15, #0x18                  	// #24
   1a9ac:	udiv	x14, x14, x15
   1a9b0:	cmp	x14, w12, uxtw
   1a9b4:	b.cc	1a798 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x138>  // b.lo, b.ul, b.last
   1a9b8:	tst	x9, #0x7
   1a9bc:	b.ne	1a798 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x138>  // b.any
   1a9c0:	add	x9, x20, w9, uxtw
   1a9c4:	str	x9, [x3, #88]
   1a9c8:	cbz	w12, 1a7a0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x140>
   1a9cc:	cbz	x9, 1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a9d0:	ldr	w18, [x20, #84]
   1a9d4:	cbz	w18, 1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a9d8:	ldr	w9, [x20, #136]
   1a9dc:	cbz	w9, 1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a9e0:	ldr	w9, [x20, #140]
   1a9e4:	cbz	w9, 1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a9e8:	sub	w12, w9, #0x1
   1a9ec:	tst	w12, w9
   1a9f0:	b.ne	1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.any
   1a9f4:	ldrb	w9, [x20, #28]
   1a9f8:	cmp	w9, #0x2
   1a9fc:	b.ls	1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.plast
   1aa00:	str	x21, [x29, #32]
   1aa04:	b	1a7a8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x148>
   1aa08:	ldr	w3, [x20, #156]
   1aa0c:	cmp	w10, w3
   1aa10:	b.ne	1a99c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.any
   1aa14:	cmp	x17, #0x0
   1aa18:	ccmp	x16, #0x0, #0x4, ne	// ne = any
   1aa1c:	cset	w3, ne	// ne = any
   1aa20:	cmp	x15, #0x0
   1aa24:	ccmp	x14, #0x0, #0x4, ne	// ne = any
   1aa28:	csel	w3, w3, wzr, ne	// ne = any
   1aa2c:	cmp	x13, #0x0
   1aa30:	ccmp	x12, #0x0, #0x4, ne	// ne = any
   1aa34:	csel	w3, w3, wzr, ne	// ne = any
   1aa38:	cbz	w3, 1a99c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>
   1aa3c:	cmp	w4, w5
   1aa40:	b.ne	1a99c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.any
   1aa44:	ldr	w3, [x2, #208]
   1aa48:	ldr	w5, [x20, #8]
   1aa4c:	cmp	w5, w3
   1aa50:	b.ne	1a99c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.any
   1aa54:	ands	w4, w4, #0x3f
   1aa58:	b.ne	1a99c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.any
   1aa5c:	ldr	w2, [x2, #164]
   1aa60:	cmp	w8, w2
   1aa64:	b.ne	1a99c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.any
   1aa68:	add	x2, x1, #0x60, lsl #12
   1aa6c:	add	x1, x1, #0x5c, lsl #12
   1aa70:	ldr	w3, [x2, #5184]
   1aa74:	ldr	w13, [x1, #15912]
   1aa78:	cmp	w3, #0x0
   1aa7c:	ccmp	w13, #0x1, #0x0, ne	// ne = any
   1aa80:	b.ls	1a99c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.plast
   1aa84:	ldp	w5, w1, [x20, #20]
   1aa88:	mov	w14, w3
   1aa8c:	ldr	w12, [x2, #5188]
   1aa90:	lsl	x9, x14, #1
   1aa94:	cmp	w1, w13
   1aa98:	ldr	w1, [x20, #16]
   1aa9c:	mov	w2, w12
   1aaa0:	ccmp	x9, x2, #0x0, eq	// eq = none
   1aaa4:	cset	w19, ne	// ne = any
   1aaa8:	cmp	w5, w12
   1aaac:	ccmp	w1, w3, #0x0, eq	// eq = none
   1aab0:	csinc	w19, w19, wzr, eq	// eq = none
   1aab4:	cbnz	w19, 1a99c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>
   1aab8:	cbz	w12, 1ac20 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c0>
   1aabc:	udiv	w5, w12, w3
   1aac0:	mov	w11, #0x0                   	// #0
   1aac4:	msub	w1, w5, w3, w12
   1aac8:	cbnz	w1, 1ab20 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4c0>
   1aacc:	add	x5, x5, #0x1
   1aad0:	sub	w17, w3, #0x1
   1aad4:	mov	x1, x5
   1aad8:	mov	x15, #0xffffffffffffffff    	// #-1
   1aadc:	mov	w9, #0x1                   	// #1
   1aae0:	udiv	w10, w17, w9
   1aae4:	add	w10, w10, #0x1
   1aae8:	add	x16, x10, x1
   1aaec:	add	x1, x1, x5
   1aaf0:	mul	x10, x5, x10
   1aaf4:	cmp	x10, #0x48
   1aaf8:	b.hi	1ab0c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4ac>  // b.pmore
   1aafc:	cmp	x15, x16
   1ab00:	b.cc	1ab0c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4ac>  // b.lo, b.ul, b.last
   1ab04:	mov	w11, w9
   1ab08:	mov	x15, x16
   1ab0c:	add	w9, w9, #0x1
   1ab10:	cmp	w13, w9
   1ab14:	b.ls	1ab20 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4c0>  // b.plast
   1ab18:	cmp	w3, w9
   1ab1c:	b.cs	1aae0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x480>  // b.hs, b.nlast
   1ab20:	cmp	w7, w11
   1ab24:	b.ne	1a99c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.any
   1ab28:	ldrb	w1, [x20, #28]
   1ab2c:	str	w13, [x0, #184]
   1ab30:	cmp	w1, #0x4
   1ab34:	b.ne	1ab48 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4e8>  // b.any
   1ab38:	ldr	x1, [x0, #8]
   1ab3c:	sub	w4, w13, #0x1
   1ab40:	ldr	w1, [x1, #12]
   1ab44:	sub	w4, w4, w1
   1ab48:	ldp	w5, w1, [x20, #152]
   1ab4c:	str	w1, [x0, #200]
   1ab50:	str	w4, [x0, #192]
   1ab54:	add	x1, x2, x14
   1ab58:	subs	w5, w5, w8
   1ab5c:	b.eq	1a99c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.none
   1ab60:	ldr	w7, [x20, #188]
   1ab64:	mov	w5, w5
   1ab68:	sub	x10, x5, #0x1
   1ab6c:	ldr	x9, [x0, #8]
   1ab70:	str	x22, [x29, #40]
   1ab74:	add	x22, x6, x20
   1ab78:	mov	w4, w13
   1ab7c:	mov	w8, w8
   1ab80:	madd	x1, x7, x1, x10
   1ab84:	mov	x21, x0
   1ab88:	ldr	w6, [x9, #12]
   1ab8c:	udiv	x1, x1, x5
   1ab90:	cmp	x1, x7
   1ab94:	csel	x5, x1, x7, ls	// ls = plast
   1ab98:	str	w5, [x0, #196]
   1ab9c:	cmp	w3, w12
   1aba0:	ldr	w1, [x20, #176]
   1aba4:	csel	w3, w3, w12, cs	// cs = hs, nlast
   1aba8:	cmp	w1, w3
   1abac:	csel	w1, w1, w3, ls	// ls = plast
   1abb0:	cmp	w1, w5
   1abb4:	csel	w1, w1, w5, cs	// cs = hs, nlast
   1abb8:	str	w1, [x0, #196]
   1abbc:	add	x1, x6, w1, uxtw #1
   1abc0:	cmp	x1, x4
   1abc4:	csel	x1, x1, x4, cs	// cs = hs, nlast
   1abc8:	cmp	x1, x8
   1abcc:	csel	x1, x1, x8, ls	// ls = plast
   1abd0:	str	w1, [x0, #188]
   1abd4:	bl	1a650 <simpler::hbg::prg::Executor::reader() const>
   1abd8:	cbz	x0, 1abe4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x584>
   1abdc:	cmp	w1, #0x1f
   1abe0:	b.hi	1abec <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58c>  // b.pmore
   1abe4:	ldp	x21, x22, [x29, #32]
   1abe8:	b	1a6bc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c>
   1abec:	ldr	w3, [x20, #8]
   1abf0:	mov	x2, x22
   1abf4:	mov	x1, x20
   1abf8:	add	x0, x21, #0x68
   1abfc:	bl	1b4a8 <simpler::hbg::prg::Workspace::layout(simpler::hbg::prg::Program const&, char*, unsigned long)>
   1ac00:	tst	w0, #0xff
   1ac04:	b.eq	1abe4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x584>  // b.none
   1ac08:	ldr	x1, [x21, #176]
   1ac0c:	ldr	w0, [x20, #8]
   1ac10:	ldp	x21, x22, [x29, #32]
   1ac14:	cmp	x1, x0
   1ac18:	cset	w19, eq	// eq = none
   1ac1c:	b	1a6bc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c>
   1ac20:	mov	w11, #0x0                   	// #0
   1ac24:	b	1ab20 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4c0>
   1ac28:	ldr	w30, [x20, #108]
   1ac2c:	sub	w22, w5, w11
   1ac30:	cmp	x30, x22, lsr #3
   1ac34:	b.hi	1a898 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x238>  // b.pmore
   1ac38:	tst	x11, #0x3
   1ac3c:	b.ne	1a898 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x238>  // b.any
   1ac40:	cmp	x10, #0x0
   1ac44:	add	x11, x20, w11, uxtw
   1ac48:	ccmp	x21, #0x0, #0x4, ne	// ne = any
   1ac4c:	str	x11, [x3, #80]
   1ac50:	cset	w3, eq	// eq = none
   1ac54:	cmp	x11, #0x0
   1ac58:	ccmp	w8, w18, #0x0, ne	// ne = any
   1ac5c:	csinc	w3, w3, wzr, eq	// eq = none
   1ac60:	cmp	x9, #0x0
   1ac64:	csinc	w3, w3, wzr, ne	// ne = any
   1ac68:	cbz	w3, 1acb4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x654>
   1ac6c:	ldp	x21, x22, [x29, #32]
   1ac70:	b	1a6b8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1ac74:	sub	w11, w5, w9
   1ac78:	lsr	x11, x11, #3
   1ac7c:	cmp	x11, w22, uxtw
   1ac80:	b.cc	1a880 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x220>  // b.lo, b.ul, b.last
   1ac84:	tst	x9, #0x3
   1ac88:	add	x9, x20, w9, uxtw
   1ac8c:	csel	x9, x9, xzr, eq	// eq = none
   1ac90:	b	1a884 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x224>
   1ac94:	sub	w10, w5, w9
   1ac98:	lsr	x10, x10, #5
   1ac9c:	cmp	x10, w18, uxtw
   1aca0:	b.cc	1a850 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1f0>  // b.lo, b.ul, b.last
   1aca4:	add	x21, x20, w9, uxtw
   1aca8:	tst	x9, #0x3
   1acac:	csel	x21, x21, xzr, eq	// eq = none
   1acb0:	b	1a854 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1f4>
   1acb4:	ldr	x22, [x29, #40]
   1acb8:	b	1aa14 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x3b4>
   1acbc:	nop
000000000001acc0 <simpler::hbg::prg::Executor::outer(unsigned int)>:
   1acc0:	ldr	x2, [x0]
   1acc4:	mov	w0, #0x140                 	// #320
   1acc8:	ldr	x2, [x2]
   1accc:	ldr	x2, [x2]
   1acd0:	ldr	x2, [x2]
   1acd4:	smaddl	x0, w1, w0, x2
   1acd8:	add	x0, x0, #0x40
   1acdc:	ret
000000000001ace0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>:
   1ace0:	stp	x29, x30, [sp, #-48]!
   1ace4:	mov	x29, sp
   1ace8:	stp	x21, x22, [sp, #32]
   1acec:	mov	x22, x0
   1acf0:	mov	w21, #0x14                  	// #20
   1acf4:	stp	x19, x20, [sp, #16]
   1acf8:	mov	x19, x1
   1acfc:	ldr	x20, [x0, #24]
   1ad00:	umull	x21, w1, w21
   1ad04:	bl	1acc0 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1ad08:	ldr	x1, [x22, #64]
   1ad0c:	add	x20, x20, x21
   1ad10:	cbz	x1, 1ad78 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x98>
   1ad14:	ubfiz	x2, x19, #5, #32
   1ad18:	ldr	w2, [x1, x2]
   1ad1c:	ldr	w1, [x20, #16]
   1ad20:	cbz	w1, 1ad68 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x88>
   1ad24:	lsr	x19, x19, #32
   1ad28:	ldr	w1, [x20, #4]
   1ad2c:	sub	w19, w19, w2
   1ad30:	add	w2, w19, #0x1
   1ad34:	cmp	w2, w1
   1ad38:	b.eq	1ad68 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x88>  // b.none
   1ad3c:	ldrb	w1, [x0, #59]
   1ad40:	ldr	x0, [x0, #32]
   1ad44:	cmp	w1, #0x2
   1ad48:	b.eq	1ad58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x78>  // b.none
   1ad4c:	mov	x0, #0x0                   	// #0
   1ad50:	ldr	x0, [x0, #48]
   1ad54:	brk	#0x3e8
   1ad58:	ldr	x0, [x0, #48]
   1ad5c:	mov	w1, #0x140                 	// #320
   1ad60:	smaddl	x19, w19, w1, x0
   1ad64:	add	x0, x19, #0x40
   1ad68:	ldp	x19, x20, [sp, #16]
   1ad6c:	ldp	x21, x22, [sp, #32]
   1ad70:	ldp	x29, x30, [sp], #48
   1ad74:	ret
   1ad78:	ldr	x1, [x22, #24]
   1ad7c:	ldr	w2, [x1, x21]
   1ad80:	b	1ad1c <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x3c>
   1ad84:	nop
000000000001ad88 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>:
   1ad88:	stp	x29, x30, [sp, #-96]!
   1ad8c:	add	x4, x0, #0x140
   1ad90:	mov	x29, sp
   1ad94:	str	x19, [sp, #16]
   1ad98:	ldar	w6, [x4]
   1ad9c:	add	x5, x0, #0x100
   1ada0:	ldr	w19, [x5]
   1ada4:	cmp	w19, w6
   1ada8:	b.cs	1ae00 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x78>  // b.hs, b.nlast
   1adac:	mov	w7, #0x14                  	// #20
   1adb0:	str	x23, [x29, #48]
   1adb4:	str	x27, [x29, #80]
   1adb8:	add	w4, w19, #0x1
   1adbc:	ldxr	w27, [x5]
   1adc0:	cmp	w27, w19
   1adc4:	b.ne	1add0 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x48>  // b.any
   1adc8:	stxr	w8, w4, [x5]
   1adcc:	cmp	w8, #0x0
   1add0:	mov	w19, w27
   1add4:	b.ne	1adf0 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x68>  // b.any
   1add8:	umull	x23, w19, w7
   1addc:	ldr	x4, [x0, #24]
   1ade0:	add	x4, x4, x23
   1ade4:	ldr	w4, [x4, #16]
   1ade8:	cbnz	w4, 1ae10 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x88>
   1adec:	add	w19, w19, #0x1
   1adf0:	cmp	w6, w19
   1adf4:	b.hi	1adb8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x30>  // b.pmore
   1adf8:	ldr	x23, [x29, #48]
   1adfc:	ldr	x27, [x29, #80]
   1ae00:	mov	w0, #0x0                   	// #0
   1ae04:	ldr	x19, [sp, #16]
   1ae08:	ldp	x29, x30, [sp], #96
   1ae0c:	ret
   1ae10:	stp	x20, x21, [x29, #24]
   1ae14:	mov	w20, w3
   1ae18:	stp	x24, x25, [x29, #56]
   1ae1c:	mov	x21, x0
   1ae20:	mov	x25, x1
   1ae24:	str	x22, [x29, #40]
   1ae28:	str	x26, [x29, #72]
   1ae2c:	mov	x22, x2
   1ae30:	str	x28, [x29, #88]
   1ae34:	bl	bb90 <get_sys_cnt_aicpu()>
   1ae38:	mov	w1, w19
   1ae3c:	mov	x24, x0
   1ae40:	mov	x0, x21
   1ae44:	bl	1acc0 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1ae48:	mov	w2, #0x1                   	// #1
   1ae4c:	mov	x26, x0
   1ae50:	mov	x1, x22
   1ae54:	bl	35250 <graph_execution_localize(ChipTaskSlotState&, GraphImageView const&, bool)>
   1ae58:	mov	x28, x0
   1ae5c:	cbz	x0, 1b054 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x2cc>
   1ae60:	ldr	w3, [x0, #20]
   1ae64:	ldr	x0, [x21, #24]
   1ae68:	add	w1, w3, #0x1
   1ae6c:	add	x23, x0, x23
   1ae70:	ldr	w0, [x23, #4]
   1ae74:	cmp	w1, w0
   1ae78:	b.ne	1b054 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x2cc>  // b.any
   1ae7c:	mov	x4, #0x0                   	// #0
   1ae80:	mov	x2, x22
   1ae84:	mov	x1, x28
   1ae88:	mov	x0, x26
   1ae8c:	bl	374e8 <graph_execution_materialize_slice(ChipTaskSlotState&, GraphExecution&, GraphImageView const&, int, int*)>
   1ae90:	and	w0, w0, #0xff
   1ae94:	cmp	w0, #0x3
   1ae98:	b.ne	1b054 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x2cc>  // b.any
   1ae9c:	ldr	x0, [x21, #8]
   1aea0:	ldr	w1, [x0, #116]
   1aea4:	cbz	w1, 1afec <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x264>
   1aea8:	ldr	x2, [x21, #168]
   1aeac:	ldr	w3, [x0, #84]
   1aeb0:	cmp	x2, #0x0
   1aeb4:	ccmp	w19, w3, #0x2, ne	// ne = any
   1aeb8:	b.cc	1af00 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x178>  // b.lo, b.ul, b.last
   1aebc:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x428>
   1aec0:	add	x0, x0, #0xa40
   1aec4:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1aec8:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1aecc:	mov	w4, w27
   1aed0:	add	x0, x0, #0x180
   1aed4:	add	x2, x2, #0x4e2
   1aed8:	add	x1, x1, #0x590
   1aedc:	mov	w3, #0xac                  	// #172
   1aee0:	bl	17940 <unified_log_error>
   1aee4:	ldr	x0, [x21]
   1aee8:	mov	w3, #0x5                   	// #5
   1aeec:	mov	w2, w20
   1aef0:	mov	x1, x25
   1aef4:	bl	a190 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1aef8:	mov	w0, #0x0                   	// #0
   1aefc:	b	1b034 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x2ac>
   1af00:	ldr	x3, [x21, #64]
   1af04:	add	x3, x3, x19, lsl #5
   1af08:	ldr	w4, [x3, #24]
   1af0c:	cmp	w1, w4
   1af10:	b.cc	1aebc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.lo, b.ul, b.last
   1af14:	ldr	w6, [x3, #28]
   1af18:	sub	w1, w1, w4
   1af1c:	cmp	w6, w1
   1af20:	b.hi	1aebc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.pmore
   1af24:	ldr	w12, [x0, #140]
   1af28:	sub	w12, w12, #0x1
   1af2c:	add	x2, x2, x12
   1af30:	bic	x12, x2, x12
   1af34:	cbz	w6, 1afec <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x264>
   1af38:	mov	w13, #0x18                  	// #24
   1af3c:	ldr	x8, [x28, #64]
   1af40:	ldr	x7, [x21, #96]
   1af44:	umull	x1, w4, w13
   1af48:	add	x3, x7, x1
   1af4c:	cbz	x8, 1aebc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>
   1af50:	ldr	w1, [x7, x1]
   1af54:	cmp	w1, w27
   1af58:	b.ne	1aebc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.any
   1af5c:	ldr	w1, [x3, #4]
   1af60:	ldr	w14, [x28, #32]
   1af64:	cmp	w14, w1
   1af68:	b.ls	1aebc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.plast
   1af6c:	ldr	w9, [x0, #136]
   1af70:	ldr	w2, [x3, #8]
   1af74:	cmp	w9, w2
   1af78:	b.cc	1aebc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.lo, b.ul, b.last
   1af7c:	add	w0, w4, #0x1
   1af80:	add	w6, w4, w6
   1af84:	b	1afac <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x224>
   1af88:	ldr	w1, [x7, x5]
   1af8c:	cmp	w27, w1
   1af90:	b.ne	1aebc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.any
   1af94:	ldr	w1, [x3, #4]
   1af98:	cmp	w14, w1
   1af9c:	b.ls	1aebc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.plast
   1afa0:	ldr	w2, [x3, #8]
   1afa4:	cmp	w2, w9
   1afa8:	b.hi	1aebc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.pmore
   1afac:	ldr	w4, [x3, #12]
   1afb0:	ubfiz	x1, x1, #7, #32
   1afb4:	add	x11, x12, w2, uxtw
   1afb8:	sub	w2, w9, w2
   1afbc:	umull	x5, w0, w13
   1afc0:	add	x10, x8, x1
   1afc4:	cmp	w4, w2
   1afc8:	b.hi	1aebc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.pmore
   1afcc:	ldr	x2, [x10, #8]
   1afd0:	add	x3, x7, x5
   1afd4:	cmp	x2, w4, uxtw
   1afd8:	b.ne	1aebc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.any
   1afdc:	str	x11, [x8, x1]
   1afe0:	cmp	w6, w0
   1afe4:	add	w0, w0, #0x1
   1afe8:	b.ne	1af88 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x200>  // b.any
   1afec:	ldr	x22, [x21, #144]
   1aff0:	bl	bb90 <get_sys_cnt_aicpu()>
   1aff4:	mov	w3, w20
   1aff8:	lsl	x19, x19, #6
   1affc:	add	x3, x3, x3, lsl #2
   1b000:	sub	x0, x0, x24
   1b004:	add	x1, x21, x3, lsl #6
   1b008:	add	x2, x22, x19
   1b00c:	add	x2, x2, #0x8
   1b010:	ldr	w3, [x1, #2160]
   1b014:	ldr	x4, [x1, #2144]
   1b018:	add	w3, w3, #0x1
   1b01c:	str	w3, [x1, #2160]
   1b020:	add	x4, x4, x0
   1b024:	str	x4, [x1, #2144]
   1b028:	str	x0, [x22, x19]
   1b02c:	mov	w0, #0x1                   	// #1
   1b030:	stlr	w0, [x2]
   1b034:	ldp	x20, x21, [x29, #24]
   1b038:	ldp	x22, x23, [x29, #40]
   1b03c:	ldp	x24, x25, [x29, #56]
   1b040:	ldp	x26, x27, [x29, #72]
   1b044:	ldr	x28, [x29, #88]
   1b048:	ldr	x19, [sp, #16]
   1b04c:	ldp	x29, x30, [sp], #96
   1b050:	ret
   1b054:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x428>
   1b058:	add	x0, x0, #0xa40
   1b05c:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1b060:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1b064:	mov	w4, w27
   1b068:	mov	w3, #0xa6                  	// #166
   1b06c:	add	x0, x0, #0x180
   1b070:	add	x2, x2, #0x4e2
   1b074:	add	x1, x1, #0x558
   1b078:	b	1aee0 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x158>
   1b07c:	nop
000000000001b080 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)>:
   1b080:	ldr	w3, [x0, #192]
   1b084:	cbz	w3, 1b0c0 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x40>
   1b088:	stp	x29, x30, [sp, #-112]!
   1b08c:	mov	w3, #0x0                   	// #0
   1b090:	mov	x29, sp
   1b094:	ldr	x5, [x0, #8]
   1b098:	str	x19, [sp, #16]
   1b09c:	mov	x19, x0
   1b0a0:	ldr	w4, [x0, #184]
   1b0a4:	ldr	w5, [x5, #188]
   1b0a8:	cmp	w5, w4
   1b0ac:	b.hi	1b0d0 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x50>  // b.pmore
   1b0b0:	ldr	x19, [sp, #16]
   1b0b4:	mov	w0, w3
   1b0b8:	ldp	x29, x30, [sp], #112
   1b0bc:	ret
   1b0c0:	mov	w3, #0x0                   	// #0
   1b0c4:	mov	w0, w3
   1b0c8:	ret
   1b0cc:	nop
   1b0d0:	stp	x20, x21, [x29, #24]
   1b0d4:	mov	w20, w2
   1b0d8:	stp	x22, x23, [x29, #40]
   1b0dc:	mov	x21, x1
   1b0e0:	stp	x24, x25, [x29, #56]
   1b0e4:	add	x23, x29, #0x70
   1b0e8:	stp	x26, x27, [x29, #72]
   1b0ec:	bl	1a650 <simpler::hbg::prg::Executor::reader() const>
   1b0f0:	ldr	x2, [x19, #8]
   1b0f4:	add	x26, x19, #0x184
   1b0f8:	add	x27, x19, #0x180
   1b0fc:	add	x22, x19, #0x100
   1b100:	stp	x0, x1, [x23, #-16]!
   1b104:	mov	x24, #0x0                   	// #0
   1b108:	ldr	w25, [x2, #12]
   1b10c:	sub	w25, w20, w25
   1b110:	ldr	x3, [x19]
   1b114:	add	x3, x3, #0x5f, lsl #12
   1b118:	add	x3, x3, #0xdcc
   1b11c:	ldarb	w0, [x3]
   1b120:	tst	w0, #0xff
   1b124:	b.ne	1b190 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x110>  // b.any
   1b128:	ldarb	w0, [x26]
   1b12c:	tst	w0, #0xff
   1b130:	b.ne	1b190 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x110>  // b.any
   1b134:	ldar	w0, [x27]
   1b138:	cmp	w25, w0
   1b13c:	b.cs	1b15c <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xdc>  // b.hs, b.nlast
   1b140:	mov	w3, w20
   1b144:	mov	x2, x23
   1b148:	mov	x1, x21
   1b14c:	mov	x0, x19
   1b150:	bl	1ad88 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1b154:	tst	w0, #0xff
   1b158:	b.ne	1b110 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x90>  // b.any
   1b15c:	ldr	w1, [x22]
   1b160:	ldr	x0, [x19, #8]
   1b164:	ldr	w0, [x0, #44]
   1b168:	cmp	w1, w0
   1b16c:	b.cs	1b190 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x110>  // b.hs, b.nlast
   1b170:	add	x24, x24, #0x1
   1b174:	yield
   1b178:	ldr	x3, [x19]
   1b17c:	add	x3, x3, #0x5f, lsl #12
   1b180:	add	x3, x3, #0xdcc
   1b184:	ldarb	w0, [x3]
   1b188:	tst	w0, #0xff
   1b18c:	b.eq	1b128 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xa8>  // b.none
   1b190:	add	x20, x20, x20, lsl #2
   1b194:	add	x19, x19, x20, lsl #6
   1b198:	ldp	x22, x23, [x29, #40]
   1b19c:	ldp	x20, x21, [x29, #24]
   1b1a0:	ldp	x26, x27, [x29, #72]
   1b1a4:	str	x24, [x19, #2152]
   1b1a8:	ldr	w3, [x19, #2160]
   1b1ac:	ldp	x24, x25, [x29, #56]
   1b1b0:	mov	w0, w3
   1b1b4:	ldr	x19, [sp, #16]
   1b1b8:	ldp	x29, x30, [sp], #112
   1b1bc:	ret
000000000001b1c0 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)>:
   1b1c0:	movi	v0.4s, #0x0
   1b1c4:	sub	sp, sp, #0x80
   1b1c8:	stp	x29, x30, [sp, #32]
   1b1cc:	add	x29, sp, #0x20
   1b1d0:	ldr	x6, [x0, #8]
   1b1d4:	stp	x19, x20, [sp, #48]
   1b1d8:	mov	w19, w2
   1b1dc:	lsl	x2, x19, #7
   1b1e0:	stp	x21, x22, [sp, #64]
   1b1e4:	str	x25, [sp, #96]
   1b1e8:	mov	x22, x0
   1b1ec:	ldr	x25, [x0]
   1b1f0:	add	x0, x2, #0x5f, lsl #12
   1b1f4:	add	x0, x0, #0xac0
   1b1f8:	add	x3, x19, #0xbf6
   1b1fc:	add	x0, x25, x0
   1b200:	stp	x23, x24, [sp, #80]
   1b204:	lsl	x3, x3, #7
   1b208:	add	x4, x25, #0x5c, lsl #12
   1b20c:	add	x5, x25, x3
   1b210:	add	x2, x25, x2
   1b214:	stp	xzr, xzr, [x0, #40]
   1b218:	mov	x24, x1
   1b21c:	str	wzr, [x0, #56]
   1b220:	add	x2, x2, #0x5f, lsl #12
   1b224:	stur	q0, [x0, #8]
   1b228:	mov	x20, x19
   1b22c:	stur	q0, [x0, #24]
   1b230:	add	x0, x1, x19, lsl #2
   1b234:	ldr	w1, [x6, #12]
   1b238:	str	q0, [x25, x3]
   1b23c:	str	q0, [x5, #16]
   1b240:	ldr	w3, [x4, #15808]
   1b244:	cmp	w3, #0x0
   1b248:	cset	w3, ne	// ne = any
   1b24c:	strb	w3, [x2, #2752]
   1b250:	cmp	w19, w1
   1b254:	ldr	w5, [x0, #80]
   1b258:	b.cc	1b3f0 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x230>  // b.lo, b.ul, b.last
   1b25c:	ldr	w1, [x22, #184]
   1b260:	adrp	x0, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1b264:	adrp	x6, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1b268:	add	x0, x0, #0x5e0
   1b26c:	sub	w1, w1, #0x1
   1b270:	add	x6, x6, #0x5d0
   1b274:	cmp	w1, w19
   1b278:	csel	x6, x6, x0, ne	// ne = any
   1b27c:	adrp	x21, 41000 <aicpu_execute::__FUNCTION__+0x428>
   1b280:	add	x0, x21, #0xa40
   1b284:	add	x0, x0, #0x188
   1b288:	adrp	x23, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1b28c:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1b290:	mov	w4, w20
   1b294:	mov	w3, #0xda                  	// #218
   1b298:	add	x2, x23, #0x4e2
   1b29c:	add	x1, x1, #0x5e8
   1b2a0:	bl	17b38 <unified_log_info>
   1b2a4:	ldr	x0, [x22, #8]
   1b2a8:	ldr	w0, [x0, #12]
   1b2ac:	cmp	w20, w0
   1b2b0:	b.cc	1b410 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x250>  // b.lo, b.ul, b.last
   1b2b4:	ldr	w0, [x22, #184]
   1b2b8:	mov	w2, w20
   1b2bc:	mov	x1, x24
   1b2c0:	sub	w0, w0, #0x1
   1b2c4:	cmp	w0, w20
   1b2c8:	mov	x0, x22
   1b2cc:	b.eq	1b400 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x240>  // b.none
   1b2d0:	bl	1b080 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)>
   1b2d4:	mov	w24, w0
   1b2d8:	ldr	x0, [x22, #8]
   1b2dc:	ldr	w0, [x0, #12]
   1b2e0:	cmp	w20, w0
   1b2e4:	b.cs	1b32c <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x16c>  // b.hs, b.nlast
   1b2e8:	add	x25, x25, x19, lsl #7
   1b2ec:	stp	x26, x27, [x29, #72]
   1b2f0:	add	x25, x25, #0x5f, lsl #12
   1b2f4:	mov	w26, #0x180                 	// #384
   1b2f8:	mov	x11, #0x1240                	// #4672
   1b2fc:	ldr	x27, [x22]
   1b300:	umull	x26, w20, w26
   1b304:	ldrb	w0, [x25, #2752]
   1b308:	add	x25, x26, x11
   1b30c:	cbnz	w0, 1b468 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x2a8>
   1b310:	bl	e2a0 <is_dump_args_enabled>
   1b314:	tst	w0, #0xff
   1b318:	b.ne	1b450 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x290>  // b.any
   1b31c:	bl	18100 <is_pmu_enabled>
   1b320:	tst	w0, #0xff
   1b324:	b.ne	1b428 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x268>  // b.any
   1b328:	ldp	x26, x27, [x29, #72]
   1b32c:	add	x19, x19, x19, lsl #2
   1b330:	add	x19, x22, x19, lsl #6
   1b334:	add	x21, x21, #0xa40
   1b338:	add	x21, x21, #0x188
   1b33c:	add	x23, x23, #0x4e2
   1b340:	mov	w4, w20
   1b344:	mov	x2, x23
   1b348:	ldr	w5, [x19, #2128]
   1b34c:	mov	x0, x21
   1b350:	ldr	w6, [x19, #2132]
   1b354:	mov	w3, #0xf0                  	// #240
   1b358:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1b35c:	add	x1, x1, #0x618
   1b360:	bl	17b38 <unified_log_info>
   1b364:	add	x8, x19, #0x800
   1b368:	ldr	w1, [x19, #2164]
   1b36c:	ldr	w2, [x19, #2168]
   1b370:	mov	w4, w20
   1b374:	mov	w3, #0xf2                  	// #242
   1b378:	ldp	w5, w6, [x8, #136]
   1b37c:	ldp	w7, w0, [x8, #144]
   1b380:	str	w0, [sp]
   1b384:	str	w1, [sp, #8]
   1b388:	mov	x0, x21
   1b38c:	str	w2, [sp, #16]
   1b390:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1b394:	mov	x2, x23
   1b398:	add	x1, x1, #0x650
   1b39c:	bl	17b38 <unified_log_info>
   1b3a0:	ldr	w6, [x19, #2160]
   1b3a4:	mov	w5, w24
   1b3a8:	ldr	x7, [x19, #2144]
   1b3ac:	mov	w4, w20
   1b3b0:	ldr	x0, [x19, #2152]
   1b3b4:	mov	x2, x23
   1b3b8:	str	x0, [sp]
   1b3bc:	mov	w3, #0xf4                  	// #244
   1b3c0:	mov	x0, x21
   1b3c4:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1b3c8:	add	x1, x1, #0x6b0
   1b3cc:	bl	17b38 <unified_log_info>
   1b3d0:	mov	w0, w24
   1b3d4:	ldr	x25, [sp, #96]
   1b3d8:	ldp	x19, x20, [sp, #48]
   1b3dc:	ldp	x21, x22, [sp, #64]
   1b3e0:	ldp	x23, x24, [sp, #80]
   1b3e4:	ldp	x29, x30, [sp, #32]
   1b3e8:	add	sp, sp, #0x80
   1b3ec:	ret
   1b3f0:	adrp	x6, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1b3f4:	add	x6, x6, #0x5d8
   1b3f8:	b	1b27c <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0xbc>
   1b3fc:	nop
   1b400:	bl	1d828 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)>
   1b404:	mov	w24, w0
   1b408:	b	1b2d8 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x118>
   1b40c:	nop
   1b410:	mov	x1, x24
   1b414:	mov	w2, w20
   1b418:	mov	x0, x22
   1b41c:	bl	1efc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)>
   1b420:	mov	w24, w0
   1b424:	b	1b2d8 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x118>
   1b428:	ldr	w2, [x27, x25]
   1b42c:	mov	x9, #0x1290                	// #4752
   1b430:	add	x1, x26, x9
   1b434:	mov	w0, w20
   1b438:	add	x1, x27, x1
   1b43c:	add	w2, w2, w2, lsl #1
   1b440:	bl	18b78 <pmu_aicpu_flush_buffers(int, int const*, int)>
   1b444:	ldp	x26, x27, [x29, #72]
   1b448:	b	1b32c <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x16c>
   1b44c:	nop
   1b450:	mov	w0, w20
   1b454:	bl	103b8 <dump_args_flush(int)>
   1b458:	mov	w0, w20
   1b45c:	bl	e780 <dump_args_close_run(int)>
   1b460:	b	1b31c <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x15c>
   1b464:	nop
   1b468:	ldr	w2, [x27, x25]
   1b46c:	mov	x10, #0x1290                	// #4752
   1b470:	add	x1, x26, x10
   1b474:	mov	w0, w20
   1b478:	add	x1, x27, x1
   1b47c:	add	w2, w2, w2, lsl #1
   1b480:	bl	121b0 <chip_swimlane_aicpu_flush(int, int const*, int)>
   1b484:	ldr	x0, [x22]
   1b488:	add	x0, x0, #0x5c, lsl #12
   1b48c:	ldr	w0, [x0, #15808]
   1b490:	cmp	w0, #0x2
   1b494:	b.ls	1b310 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x150>  // b.plast
   1b498:	mov	w0, w20
   1b49c:	bl	140c0 <chip_swimlane_aicpu_flush_sched_phase_buffer(int)>
   1b4a0:	b	1b310 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x150>
   1b4a4:	nop
000000000001b698 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)>:
   1b698:	ldrsh	w10, [x2, #46]
   1b69c:	cmp	w10, #0x1
   1b6a0:	b.eq	1b7d8 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x140>  // b.none
   1b6a4:	ldur	x4, [x2, #-64]
   1b6a8:	mov	w3, #0x0                   	// #0
   1b6ac:	mov	w6, w4
   1b6b0:	lsr	x5, x4, #62
   1b6b4:	cbnz	x5, 1b768 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0xd0>
   1b6b8:	mov	w7, #0x14                  	// #20
   1b6bc:	ldr	x5, [x0, #24]
   1b6c0:	ldp	x12, x11, [x0, #8]
   1b6c4:	umull	x4, w6, w7
   1b6c8:	ldr	x8, [x0, #64]
   1b6cc:	ldr	w13, [x12, #12]
   1b6d0:	ldr	w5, [x5, x4]
   1b6d4:	add	w5, w3, w5
   1b6d8:	cbz	x8, 1b7a0 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x108>
   1b6dc:	ubfiz	x6, x6, #5, #32
   1b6e0:	ldr	x14, [x0, #32]
   1b6e4:	mov	w9, #0x2c                  	// #44
   1b6e8:	add	x15, x8, x6
   1b6ec:	ldr	w4, [x8, x6]
   1b6f0:	add	w3, w3, w4
   1b6f4:	umaddl	x3, w3, w7, x11
   1b6f8:	ldr	w4, [x3, #12]
   1b6fc:	umaddl	x3, w4, w9, x14
   1b700:	ldr	w6, [x3, #28]
   1b704:	cmp	w6, #0x1
   1b708:	b.eq	1b778 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0xe0>  // b.none
   1b70c:	mov	w6, w1
   1b710:	ldrb	w3, [x2, #56]
   1b714:	madd	w4, w4, w13, w6
   1b718:	fmov	d0, x3
   1b71c:	ldr	w7, [x12, #152]
   1b720:	ldr	x6, [x0, #112]
   1b724:	cnt	v0.8b, v0.8b
   1b728:	ldr	x8, [x0, #56]
   1b72c:	mov	w0, #0x0                   	// #0
   1b730:	umaddl	x1, w1, w7, x5
   1b734:	add	x4, x8, x4, lsl #4
   1b738:	addv	b0, v0.8b
   1b73c:	ldrh	w3, [x6, x1, lsl #1]
   1b740:	ldr	w4, [x4, #12]
   1b744:	add	w3, w3, #0x1
   1b748:	and	w3, w3, #0xffff
   1b74c:	strh	w3, [x6, x1, lsl #1]
   1b750:	umov	w1, v0.b[0]
   1b754:	mul	w1, w1, w4
   1b758:	cmp	w3, w1
   1b75c:	b.eq	1b7b0 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x118>  // b.none
   1b760:	ret
   1b764:	nop
   1b768:	mov	w3, w4
   1b76c:	ubfx	x6, x4, #32, #20
   1b770:	b	1b6b8 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x20>
   1b774:	nop
   1b778:	ldrb	w3, [x3, #33]
   1b77c:	mov	w6, w1
   1b780:	cbnz	w3, 1b710 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x78>
   1b784:	ldr	w7, [x15, #20]
   1b788:	add	w6, w1, w13
   1b78c:	sub	w3, w6, w7
   1b790:	cmp	w1, w7
   1b794:	sub	w6, w1, w7
   1b798:	csel	w6, w6, w3, cs	// cs = hs, nlast
   1b79c:	b	1b710 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x78>
   1b7a0:	umaddl	x3, w5, w7, x11
   1b7a4:	mov	w6, w1
   1b7a8:	ldr	w4, [x3, #12]
   1b7ac:	b	1b710 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x78>
   1b7b0:	add	x2, x2, #0x2c
   1b7b4:	ldaxrh	w0, [x2]
   1b7b8:	add	w1, w0, w3
   1b7bc:	stlxrh	w4, w1, [x2]
   1b7c0:	cbnz	w4, 1b7b4 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x11c>
   1b7c4:	add	w3, w3, w0, sxth
   1b7c8:	cmp	w3, w10
   1b7cc:	cset	w0, eq	// eq = none
   1b7d0:	ret
   1b7d4:	nop
   1b7d8:	add	x2, x2, #0x2c
   1b7dc:	mov	w0, #0x1                   	// #1
   1b7e0:	stlrh	w0, [x2]
   1b7e4:	mov	w0, w10
   1b7e8:	ret
   1b7ec:	nop
000000000001b7f0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>:
   1b7f0:	lsr	x4, x2, #32
   1b7f4:	stp	x29, x30, [sp, #-96]!
   1b7f8:	mov	w12, #0x2c                  	// #44
   1b7fc:	mov	w30, w2
   1b800:	mov	x29, sp
   1b804:	umull	x5, w4, w12
   1b808:	ldr	x6, [x0, #32]
   1b80c:	mov	w16, w4
   1b810:	mov	w7, w1
   1b814:	add	x6, x6, x5
   1b818:	cbz	w2, 1b830 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1b81c:	ldr	x8, [x0, #24]
   1b820:	mov	w9, #0x14                  	// #20
   1b824:	umaddl	x10, w2, w9, x8
   1b828:	ldr	w10, [x10, #16]
   1b82c:	cbnz	w10, 1b9e0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x1f0>
   1b830:	ldrb	w8, [x6, #33]
   1b834:	add	x11, x0, #0x8
   1b838:	ldr	x10, [x11, #56]
   1b83c:	cbz	w8, 1b8c0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xd0>
   1b840:	ldr	x5, [x11, #16]
   1b844:	mov	w3, #0x14                  	// #20
   1b848:	ldr	x1, [x0, #8]
   1b84c:	ldr	w6, [x0, #200]
   1b850:	umaddl	x3, w2, w3, x5
   1b854:	ldr	w5, [x1, #12]
   1b858:	ldr	w1, [x3, #8]
   1b85c:	madd	w5, w5, w6, w1
   1b860:	cbz	x10, 1b870 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x80>
   1b864:	ubfiz	x1, x2, #5, #32
   1b868:	add	x10, x10, x1
   1b86c:	ldr	w1, [x10, #4]
   1b870:	sub	w1, w4, w1
   1b874:	mov	w3, #0x18                  	// #24
   1b878:	add	w1, w1, w5
   1b87c:	ldr	x6, [x0, #160]
   1b880:	add	x0, x0, #0x200
   1b884:	umull	x3, w1, w3
   1b888:	add	x5, x6, x3
   1b88c:	str	w2, [x6, x3]
   1b890:	str	w4, [x5, #4]
   1b894:	ldr	w2, [x0]
   1b898:	str	w2, [x5, #8]
   1b89c:	ldaxr	w3, [x0]
   1b8a0:	cmp	w3, w2
   1b8a4:	b.ne	1b8b0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xc0>  // b.any
   1b8a8:	stlxr	w4, w1, [x0]
   1b8ac:	cmp	w4, #0x0
   1b8b0:	mov	w2, w3
   1b8b4:	b.ne	1b898 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xa8>  // b.any
   1b8b8:	ldp	x29, x30, [sp], #96
   1b8bc:	ret
   1b8c0:	ldr	x12, [x11, #24]
   1b8c4:	ldrb	w14, [x6, #32]
   1b8c8:	add	x12, x12, x5
   1b8cc:	sub	w14, w14, #0x1
   1b8d0:	ldr	w6, [x12, #40]
   1b8d4:	cbz	x10, 1ba30 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x240>
   1b8d8:	ldr	x5, [x0, #8]
   1b8dc:	cmn	w6, #0x1
   1b8e0:	ldr	w13, [x5, #12]
   1b8e4:	b.eq	1ba40 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x250>  // b.none
   1b8e8:	ubfiz	x8, x2, #5, #32
   1b8ec:	add	x8, x10, x8
   1b8f0:	ldr	w5, [x8, #20]
   1b8f4:	add	w6, w6, w5
   1b8f8:	cmp	w6, w13
   1b8fc:	sub	w5, w6, w13
   1b900:	csel	w6, w5, w6, cs	// cs = hs, nlast
   1b904:	cmn	w6, #0x1
   1b908:	b.eq	1ba40 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x250>  // b.none
   1b90c:	ldr	x11, [x11, #16]
   1b910:	mov	w10, #0x14                  	// #20
   1b914:	ldr	w5, [x0, #200]
   1b918:	ldr	w9, [x8, #4]
   1b91c:	umaddl	x8, w2, w10, x11
   1b920:	mul	w5, w6, w5
   1b924:	ldr	w8, [x8, #8]
   1b928:	sub	w9, w4, w9
   1b92c:	add	w5, w5, w8
   1b930:	add	w8, w9, w5
   1b934:	mov	w12, #0x18                  	// #24
   1b938:	ldr	x10, [x0, #160]
   1b93c:	mov	w5, #0x28                  	// #40
   1b940:	mov	x13, #0xffffffff            	// #4294967295
   1b944:	mov	w15, w14
   1b948:	umull	x11, w8, w12
   1b94c:	cmp	w1, w6
   1b950:	umull	x5, w1, w5
   1b954:	add	x9, x10, x11
   1b958:	add	x16, x5, #0xf7
   1b95c:	str	w2, [x10, x11]
   1b960:	str	w4, [x9, #4]
   1b964:	stp	x13, x3, [x9, #8]
   1b968:	b.eq	1bc58 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x468>  // b.none
   1b96c:	mov	w2, w6
   1b970:	add	x2, x2, x2, lsl #1
   1b974:	add	x1, x2, x5
   1b978:	add	x2, x2, x16
   1b97c:	add	x1, x1, x15
   1b980:	add	x15, x2, x15
   1b984:	add	x1, x0, x1, lsl #3
   1b988:	lsl	x15, x15, #3
   1b98c:	ldr	w2, [x1, #1976]
   1b990:	str	w2, [x9, #8]
   1b994:	ldr	w2, [x0, x15]
   1b998:	cmn	w2, #0x1
   1b99c:	b.ne	1b9a4 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x1b4>  // b.any
   1b9a0:	str	w8, [x1, #1980]
   1b9a4:	add	x7, x7, x7, lsl #2
   1b9a8:	str	w8, [x1, #1976]
   1b9ac:	add	x0, x0, x7, lsl #6
   1b9b0:	add	w6, w6, w6, lsl #1
   1b9b4:	add	w14, w6, w14
   1b9b8:	mov	x1, #0x1                   	// #1
   1b9bc:	ldr	w2, [x0, #2188]
   1b9c0:	lsl	x1, x1, x14
   1b9c4:	ldr	x3, [x0, #2120]
   1b9c8:	add	w2, w2, #0x1
   1b9cc:	str	w2, [x0, #2188]
   1b9d0:	orr	x1, x1, x3
   1b9d4:	str	x1, [x0, #2120]
   1b9d8:	ldp	x29, x30, [sp], #96
   1b9dc:	ret
   1b9e0:	sub	w11, w2, #0x1
   1b9e4:	umaddl	x8, w11, w9, x8
   1b9e8:	ldr	w8, [x8, #16]
   1b9ec:	cbz	w8, 1b830 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1b9f0:	ldr	x8, [x0, #120]
   1b9f4:	add	x11, x8, x11
   1b9f8:	ldarb	w8, [x11]
   1b9fc:	tst	w8, #0xff
   1ba00:	b.ne	1b830 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>  // b.any
   1ba04:	fmov	d0, x3
   1ba08:	add	x9, x7, x7, lsl #2
   1ba0c:	add	x9, x0, x9, lsl #6
   1ba10:	cnt	v0.8b, v0.8b
   1ba14:	ldr	w10, [x9, #2180]
   1ba18:	addv	b0, v0.8b
   1ba1c:	umov	w8, v0.b[0]
   1ba20:	add	w8, w10, w8, uxtb
   1ba24:	str	w8, [x9, #2180]
   1ba28:	b	1b830 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1ba2c:	nop
   1ba30:	cmn	w6, #0x1
   1ba34:	b.ne	1bcb0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x4c0>  // b.any
   1ba38:	ldr	x5, [x0, #8]
   1ba3c:	ldr	w13, [x5, #12]
   1ba40:	cbz	w13, 1b8b8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xc8>
   1ba44:	mov	w17, #0x28                  	// #40
   1ba48:	stp	x19, x20, [x29, #16]
   1ba4c:	neg	x19, x7, lsl #2
   1ba50:	mov	w15, w14
   1ba54:	umull	x17, w1, w17
   1ba58:	sub	x19, x19, x7
   1ba5c:	mov	w5, #0x14                  	// #20
   1ba60:	add	x7, x7, x7, lsl #2
   1ba64:	stp	x21, x22, [x29, #32]
   1ba68:	add	x20, x17, #0xf0
   1ba6c:	add	x8, x15, x17
   1ba70:	add	x21, x15, x7, lsl #3
   1ba74:	ubfiz	x22, x2, #5, #32
   1ba78:	add	x20, x20, x15
   1ba7c:	add	x8, x0, x8, lsl #3
   1ba80:	add	x21, x21, #0xf0
   1ba84:	umull	x2, w2, w5
   1ba88:	add	x22, x10, x22
   1ba8c:	add	x20, x0, x20, lsl #3
   1ba90:	add	x8, x8, #0x7bc
   1ba94:	lsl	x17, x17, #3
   1ba98:	lsl	x19, x19, #6
   1ba9c:	add	x7, x0, x7, lsl #6
   1baa0:	add	x21, x0, x21, lsl #3
   1baa4:	stp	x23, x24, [x29, #48]
   1baa8:	mul	w9, w13, w4
   1baac:	stp	x25, x26, [x29, #64]
   1bab0:	mov	w4, #0x0                   	// #0
   1bab4:	ldr	x18, [x0, #56]
   1bab8:	mov	w23, #0x18                  	// #24
   1babc:	mov	x24, #0xffffffff            	// #4294967295
   1bac0:	mov	x25, #0x1                   	// #1
   1bac4:	str	x27, [x29, #80]
   1bac8:	cbz	x10, 1bbe8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x3f8>
   1bacc:	ldr	w5, [x12, #28]
   1bad0:	cmp	w5, #0x1
   1bad4:	mov	w5, w4
   1bad8:	b.eq	1bb20 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x330>  // b.none
   1badc:	add	w5, w9, w5
   1bae0:	lsl	x5, x5, #4
   1bae4:	ldr	x5, [x18, x5]
   1bae8:	ands	x6, x3, x5
   1baec:	b.ne	1bb54 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x364>  // b.any
   1baf0:	add	w4, w4, #0x1
   1baf4:	add	x8, x8, #0x18
   1baf8:	cmp	w4, w13
   1bafc:	b.ne	1bac8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2d8>  // b.any
   1bb00:	ldp	x19, x20, [x29, #16]
   1bb04:	ldp	x21, x22, [x29, #32]
   1bb08:	ldp	x23, x24, [x29, #48]
   1bb0c:	ldp	x25, x26, [x29, #64]
   1bb10:	ldr	x27, [x29, #80]
   1bb14:	ldp	x29, x30, [sp], #96
   1bb18:	ret
   1bb1c:	nop
   1bb20:	ldrb	w6, [x12, #33]
   1bb24:	cbnz	w6, 1badc <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2ec>
   1bb28:	ldr	w6, [x22, #20]
   1bb2c:	sub	w5, w13, w6
   1bb30:	cmp	w4, w6
   1bb34:	add	w26, w5, w4
   1bb38:	sub	w5, w4, w6
   1bb3c:	csel	w5, w5, w26, cs	// cs = hs, nlast
   1bb40:	add	w5, w9, w5
   1bb44:	lsl	x5, x5, #4
   1bb48:	ldr	x5, [x18, x5]
   1bb4c:	ands	x6, x3, x5
   1bb50:	b.eq	1baf0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x300>  // b.none
   1bb54:	ldr	x5, [x11, #16]
   1bb58:	ldr	w27, [x22, #4]
   1bb5c:	add	x5, x5, x2
   1bb60:	ldr	w5, [x5, #8]
   1bb64:	add	w26, w16, w5
   1bb68:	ldr	w5, [x0, #200]
   1bb6c:	mul	w5, w4, w5
   1bb70:	sub	w5, w5, w27
   1bb74:	ldr	x27, [x0, #160]
   1bb78:	add	w5, w5, w26
   1bb7c:	cmp	w1, w4
   1bb80:	umull	x26, w5, w23
   1bb84:	str	w30, [x27, x26]
   1bb88:	add	x26, x27, x26
   1bb8c:	str	w16, [x26, #4]
   1bb90:	stp	x24, x6, [x26, #8]
   1bb94:	b.eq	1bc18 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x428>  // b.none
   1bb98:	add	x6, x19, x8
   1bb9c:	ldur	w27, [x8, #-4]
   1bba0:	add	x6, x6, x17
   1bba4:	str	w27, [x26, #8]
   1bba8:	ldur	w6, [x6, #-4]
   1bbac:	cmn	w6, #0x1
   1bbb0:	b.ne	1bbb8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x3c8>  // b.any
   1bbb4:	str	w5, [x8]
   1bbb8:	stur	w5, [x8, #-4]
   1bbbc:	add	w5, w4, w4, lsl #1
   1bbc0:	add	w5, w5, w14
   1bbc4:	ldr	x6, [x7, #2120]
   1bbc8:	lsl	x5, x25, x5
   1bbcc:	orr	x5, x5, x6
   1bbd0:	str	x5, [x7, #2120]
   1bbd4:	ldr	w5, [x7, #2188]
   1bbd8:	add	w5, w5, #0x1
   1bbdc:	str	w5, [x7, #2188]
   1bbe0:	b	1baf0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x300>
   1bbe4:	nop
   1bbe8:	add	w5, w4, w9
   1bbec:	lsl	x5, x5, #4
   1bbf0:	ldr	x5, [x18, x5]
   1bbf4:	ands	x6, x3, x5
   1bbf8:	b.eq	1baf0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x300>  // b.none
   1bbfc:	ldr	x5, [x11, #16]
   1bc00:	add	x5, x5, x2
   1bc04:	ldr	w27, [x5, #8]
   1bc08:	ldr	w5, [x0, #200]
   1bc0c:	add	w26, w16, w27
   1bc10:	mul	w5, w4, w5
   1bc14:	b	1bb70 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x380>
   1bc18:	ldr	w6, [x20]
   1bc1c:	cmn	w6, #0x1
   1bc20:	b.eq	1bcd0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x4e0>  // b.none
   1bc24:	ldr	w6, [x21, #4]
   1bc28:	umaddl	x27, w6, w23, x27
   1bc2c:	str	w5, [x27, #8]
   1bc30:	mov	w6, w4
   1bc34:	add	x6, x6, x6, lsl #2
   1bc38:	add	x26, x15, x6, lsl #3
   1bc3c:	add	x6, x0, x6, lsl #6
   1bc40:	add	x26, x0, x26, lsl #3
   1bc44:	str	w5, [x26, #1924]
   1bc48:	ldr	w5, [x6, #2184]
   1bc4c:	add	w5, w5, #0x1
   1bc50:	str	w5, [x6, #2184]
   1bc54:	b	1baf0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x300>
   1bc58:	add	x5, x15, x5
   1bc5c:	mov	w1, w1
   1bc60:	add	x5, x0, x5, lsl #3
   1bc64:	ldr	w2, [x5, #1920]
   1bc68:	cmn	w2, #0x1
   1bc6c:	add	x2, x1, x1, lsl #2
   1bc70:	add	x2, x15, x2, lsl #3
   1bc74:	add	x2, x0, x2, lsl #3
   1bc78:	b.eq	1bcd8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x4e8>  // b.none
   1bc7c:	ldr	w2, [x2, #1924]
   1bc80:	umaddl	x10, w2, w12, x10
   1bc84:	str	w8, [x10, #8]
   1bc88:	add	x1, x1, x1, lsl #2
   1bc8c:	add	x15, x15, x1, lsl #3
   1bc90:	add	x1, x0, x1, lsl #6
   1bc94:	add	x0, x0, x15, lsl #3
   1bc98:	str	w8, [x0, #1924]
   1bc9c:	ldr	w0, [x1, #2184]
   1bca0:	add	w0, w0, #0x1
   1bca4:	str	w0, [x1, #2184]
   1bca8:	b	1b8b8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xc8>
   1bcac:	nop
   1bcb0:	ldr	x9, [x11, #16]
   1bcb4:	mov	w8, #0x14                  	// #20
   1bcb8:	ldr	w5, [x0, #200]
   1bcbc:	umaddl	x8, w2, w8, x9
   1bcc0:	mul	w5, w6, w5
   1bcc4:	ldr	w9, [x8, #8]
   1bcc8:	mov	w8, w9
   1bccc:	b	1b928 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x138>
   1bcd0:	str	w5, [x21]
   1bcd4:	b	1bc30 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x440>
   1bcd8:	str	w8, [x2, #1920]
   1bcdc:	b	1bc88 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x498>
000000000001bce0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>:
   1bce0:	lsr	x5, x2, #32
   1bce4:	stp	x29, x30, [sp, #-32]!
   1bce8:	mov	w4, #0x2c                  	// #44
   1bcec:	mov	x29, sp
   1bcf0:	umull	x4, w5, w4
   1bcf4:	ldr	x9, [x0, #32]
   1bcf8:	stp	x19, x20, [sp, #16]
   1bcfc:	mov	x19, x0
   1bd00:	add	x6, x9, x4
   1bd04:	ldrb	w3, [x6, #36]
   1bd08:	cbz	w3, 1be00 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x120>
   1bd0c:	mov	w20, w1
   1bd10:	ldrb	w10, [x6, #32]
   1bd14:	add	x3, x20, x20, lsl #2
   1bd18:	ldrb	w0, [x6, #34]
   1bd1c:	add	x3, x19, x3, lsl #6
   1bd20:	ldr	w8, [x3, #2132]
   1bd24:	ldr	w7, [x3, #2168]
   1bd28:	add	w8, w8, #0x1
   1bd2c:	str	w8, [x3, #2132]
   1bd30:	add	w7, w7, #0x1
   1bd34:	str	w7, [x3, #2168]
   1bd38:	cbnz	w10, 1be94 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x1b4>
   1bd3c:	ldrb	w3, [x6, #35]
   1bd40:	cbnz	w3, 1bd48 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x68>
   1bd44:	cbz	w0, 1bf18 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x238>
   1bd48:	add	x8, x19, #0x8
   1bd4c:	ldr	x7, [x8, #16]
   1bd50:	mov	w4, #0x14                  	// #20
   1bd54:	ldr	x8, [x19, #8]
   1bd58:	ldr	w3, [x19, #200]
   1bd5c:	ldr	x6, [x19, #64]
   1bd60:	umaddl	x4, w2, w4, x7
   1bd64:	ldr	w7, [x8, #12]
   1bd68:	ldr	w4, [x4, #8]
   1bd6c:	madd	w7, w3, w7, w4
   1bd70:	cbz	x6, 1bd80 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xa0>
   1bd74:	ubfiz	x3, x2, #5, #32
   1bd78:	add	x6, x6, x3
   1bd7c:	ldr	w4, [x6, #4]
   1bd80:	sub	w3, w5, w4
   1bd84:	mov	w4, #0x18                  	// #24
   1bd88:	add	w3, w3, w7
   1bd8c:	ldr	x6, [x19, #160]
   1bd90:	umull	x4, w3, w4
   1bd94:	add	x7, x6, x4
   1bd98:	str	w2, [x6, x4]
   1bd9c:	str	w5, [x7, #4]
   1bda0:	cbz	w0, 1bdb0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xd0>
   1bda4:	ldrb	w2, [x8, #28]
   1bda8:	cmp	w2, #0x2
   1bdac:	b.eq	1bec8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x1e8>  // b.none
   1bdb0:	mov	w0, #0x140                 	// #320
   1bdb4:	mov	w2, #0xffffffff            	// #-1
   1bdb8:	str	w2, [x7, #8]
   1bdbc:	umaddl	x1, w1, w0, x19
   1bdc0:	ldr	w0, [x1, #1968]
   1bdc4:	cmp	w0, w2
   1bdc8:	b.eq	1bf08 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x228>  // b.none
   1bdcc:	add	x0, x20, x20, lsl #2
   1bdd0:	mov	w1, #0x18                  	// #24
   1bdd4:	add	x0, x19, x0, lsl #6
   1bdd8:	ldr	w0, [x0, #1972]
   1bddc:	umaddl	x6, w0, w1, x6
   1bde0:	str	w3, [x6, #8]
   1bde4:	add	x20, x20, x20, lsl #2
   1bde8:	mov	w0, #0x1                   	// #1
   1bdec:	add	x19, x19, x20, lsl #6
   1bdf0:	str	w3, [x19, #1972]
   1bdf4:	ldp	x19, x20, [sp, #16]
   1bdf8:	ldp	x29, x30, [sp], #32
   1bdfc:	ret
   1be00:	add	x8, x19, #0x8
   1be04:	ldr	x10, [x8, #16]
   1be08:	mov	w7, #0x14                  	// #20
   1be0c:	ldr	x3, [x19, #64]
   1be10:	mov	w0, w5
   1be14:	ldr	x11, [x19, #104]
   1be18:	umaddl	x7, w2, w7, x10
   1be1c:	ldr	w7, [x7, #8]
   1be20:	cbz	x3, 1be38 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x158>
   1be24:	ubfiz	x10, x2, #5, #32
   1be28:	add	w7, w7, w5
   1be2c:	add	x3, x3, x10
   1be30:	ldr	w0, [x3, #4]
   1be34:	sub	w0, w7, w0
   1be38:	add	x0, x11, x0, lsl #2
   1be3c:	ldaxr	w3, [x0]
   1be40:	sub	w7, w3, #0x1
   1be44:	stlxr	w10, w7, [x0]
   1be48:	cbnz	w10, 1be3c <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x15c>
   1be4c:	cmp	w3, #0x1
   1be50:	b.eq	1be68 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x188>  // b.none
   1be54:	cmp	w3, #0x0
   1be58:	cset	w0, ne	// ne = any
   1be5c:	ldp	x19, x20, [sp, #16]
   1be60:	ldp	x29, x30, [sp], #32
   1be64:	ret
   1be68:	mov	w20, w1
   1be6c:	ldrb	w11, [x6, #36]
   1be70:	add	x3, x20, x20, lsl #2
   1be74:	ldrb	w10, [x6, #32]
   1be78:	add	x3, x19, x3, lsl #6
   1be7c:	ldrb	w0, [x6, #34]
   1be80:	ldr	w7, [x3, #2168]
   1be84:	add	w7, w7, #0x1
   1be88:	str	w7, [x3, #2168]
   1be8c:	cbnz	w11, 1bd38 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x58>
   1be90:	cbz	w10, 1bd4c <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x6c>
   1be94:	cbnz	w0, 1bd48 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x68>
   1be98:	ldr	w3, [x6, #24]
   1be9c:	mov	x20, #0x1                   	// #1
   1bea0:	mov	x0, x19
   1bea4:	cmp	w3, #0x40
   1bea8:	lsl	x3, x20, x3
   1beac:	sub	x3, x3, #0x1
   1beb0:	csinv	x3, x3, xzr, cc	// cc = lo, ul, last
   1beb4:	bl	1b7f0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>
   1beb8:	mov	w0, w20
   1bebc:	ldp	x19, x20, [sp, #16]
   1bec0:	ldp	x29, x30, [sp], #32
   1bec4:	ret
   1bec8:	ldr	w2, [x19, #184]
   1becc:	sub	w2, w2, #0x1
   1bed0:	cmp	w1, w2
   1bed4:	b.eq	1bdb0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xd0>  // b.none
   1bed8:	add	x19, x19, #0x240
   1bedc:	ldr	w1, [x19]
   1bee0:	str	w1, [x7, #8]
   1bee4:	ldaxr	w2, [x19]
   1bee8:	cmp	w2, w1
   1beec:	b.ne	1bef8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x218>  // b.any
   1bef0:	stlxr	w4, w3, [x19]
   1bef4:	cmp	w4, #0x0
   1bef8:	mov	w1, w2
   1befc:	b.eq	1be5c <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x17c>  // b.none
   1bf00:	b	1bee0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x200>
   1bf04:	nop
   1bf08:	add	x0, x20, x20, lsl #2
   1bf0c:	add	x0, x19, x0, lsl #6
   1bf10:	str	w3, [x0, #1968]
   1bf14:	b	1bde4 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x104>
   1bf18:	add	x3, x20, x20, lsl #2
   1bf1c:	add	x8, x19, #0x8
   1bf20:	add	x3, x19, x3, lsl #6
   1bf24:	ldrb	w7, [x3, #2136]
   1bf28:	cbnz	w7, 1bd4c <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x6c>
   1bf2c:	ldr	w5, [x6, #12]
   1bf30:	mov	w0, #0x1                   	// #1
   1bf34:	strb	w0, [x3, #2136]
   1bf38:	mov	x0, #0x0                   	// #0
   1bf3c:	bfxil	x0, x2, #0, #32
   1bf40:	ldr	w2, [x9, x4]
   1bf44:	cbnz	w5, 1bf50 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x270>
   1bf48:	ldr	x3, [x19, #48]
   1bf4c:	ldr	w2, [x3, w2, uxtw #2]
   1bf50:	bfi	x0, x2, #32, #32
   1bf54:	add	x20, x20, x20, lsl #2
   1bf58:	mov	x2, x0
   1bf5c:	mov	x0, x19
   1bf60:	add	x19, x19, x20, lsl #6
   1bf64:	bl	1bf78 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1bf68:	and	w0, w0, #0xff
   1bf6c:	strb	wzr, [x19, #2136]
   1bf70:	b	1be5c <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x17c>
   1bf74:	nop
000000000001bf78 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>:
   1bf78:	stp	x29, x30, [sp, #-112]!
   1bf7c:	mov	w3, #0x14                  	// #20
   1bf80:	mov	w8, w2
   1bf84:	mov	x29, sp
   1bf88:	stp	x19, x20, [sp, #16]
   1bf8c:	mov	x20, x0
   1bf90:	mov	w0, w1
   1bf94:	stp	x21, x22, [sp, #32]
   1bf98:	add	x0, x0, x0, lsl #2
   1bf9c:	stp	x23, x24, [sp, #48]
   1bfa0:	add	x0, x20, x0, lsl #6
   1bfa4:	ldr	x5, [x20, #64]
   1bfa8:	ldr	x6, [x20, #24]
   1bfac:	umull	x3, w2, w3
   1bfb0:	mov	w21, w1
   1bfb4:	mov	w22, w2
   1bfb8:	ldr	w4, [x0, #2164]
   1bfbc:	lsr	x1, x2, #32
   1bfc0:	str	x26, [sp, #72]
   1bfc4:	add	x7, x6, x3
   1bfc8:	str	x28, [sp, #88]
   1bfcc:	add	w2, w4, #0x1
   1bfd0:	str	x8, [x29, #104]
   1bfd4:	add	w26, w1, #0x1
   1bfd8:	str	w2, [x0, #2164]
   1bfdc:	cbz	x5, 1c178 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x200>
   1bfe0:	lsl	x0, x8, #5
   1bfe4:	add	x28, x20, #0x8
   1bfe8:	ldr	w24, [x5, x0]
   1bfec:	ldr	w0, [x7, #4]
   1bff0:	add	w24, w24, w0
   1bff4:	cmp	w26, w24
   1bff8:	b.eq	1c190 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x218>  // b.none
   1bffc:	mov	w0, #0x14                  	// #20
   1c000:	ldr	x4, [x28, #8]
   1c004:	umull	x1, w1, w0
   1c008:	add	x23, x4, x1
   1c00c:	ldr	w0, [x23, #8]
   1c010:	cbz	w0, 1c0c8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x150>
   1c014:	str	x25, [x29, #64]
   1c018:	mov	w19, #0x0                   	// #0
   1c01c:	str	x27, [x29, #80]
   1c020:	mov	w25, #0x2c                  	// #44
   1c024:	b	1c050 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xd8>
   1c028:	bfxil	x27, x6, #0, #32
   1c02c:	bfi	x27, x2, #32, #32
   1c030:	mov	x2, x27
   1c034:	bl	1bce0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1c038:	tst	w0, #0xff
   1c03c:	b.eq	1c098 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x120>  // b.none
   1c040:	ldr	w0, [x23, #8]
   1c044:	ldr	x5, [x28, #56]
   1c048:	cmp	w0, w19
   1c04c:	b.ls	1c0c0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x148>  // b.plast
   1c050:	ldr	w3, [x23, #4]
   1c054:	mov	w6, w22
   1c058:	ldr	x2, [x28, #32]
   1c05c:	mov	w1, w21
   1c060:	add	w3, w19, w3
   1c064:	mov	x0, x20
   1c068:	add	w19, w19, #0x1
   1c06c:	ldr	w2, [x2, x3, lsl #2]
   1c070:	cbnz	x5, 1c028 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xb0>
   1c074:	ldr	x3, [x28, #24]
   1c078:	umaddl	x3, w2, w25, x3
   1c07c:	ldr	w6, [x3, #16]
   1c080:	bfxil	x27, x6, #0, #32
   1c084:	bfi	x27, x2, #32, #32
   1c088:	mov	x2, x27
   1c08c:	bl	1bce0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1c090:	tst	w0, #0xff
   1c094:	b.ne	1c040 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xc8>  // b.any
   1c098:	ldr	x25, [x29, #64]
   1c09c:	ldr	x27, [x29, #80]
   1c0a0:	mov	w0, #0x0                   	// #0
   1c0a4:	ldp	x19, x20, [sp, #16]
   1c0a8:	ldp	x21, x22, [sp, #32]
   1c0ac:	ldp	x23, x24, [sp, #48]
   1c0b0:	ldr	x26, [sp, #72]
   1c0b4:	ldr	x28, [sp, #88]
   1c0b8:	ldp	x29, x30, [sp], #112
   1c0bc:	ret
   1c0c0:	ldr	x25, [x29, #64]
   1c0c4:	ldr	x27, [x29, #80]
   1c0c8:	cbz	x5, 1c138 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1c0>
   1c0cc:	ldr	w0, [x23, #16]
   1c0d0:	cmn	w0, #0x1
   1c0d4:	b.eq	1c138 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1c0>  // b.none
   1c0d8:	ldr	x1, [x29, #104]
   1c0dc:	ldr	x22, [x28, #64]
   1c0e0:	add	x5, x5, x1, lsl #5
   1c0e4:	ldr	w1, [x5, #8]
   1c0e8:	add	w0, w0, w1
   1c0ec:	add	x22, x22, x0, lsl #3
   1c0f0:	ldr	w0, [x22, #4]
   1c0f4:	cbz	w0, 1c138 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1c0>
   1c0f8:	mov	w19, #0x0                   	// #0
   1c0fc:	b	1c10c <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x194>
   1c100:	ldr	w0, [x22, #4]
   1c104:	cmp	w0, w19
   1c108:	b.ls	1c138 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1c0>  // b.plast
   1c10c:	ldr	w2, [x22]
   1c110:	mov	w1, w21
   1c114:	ldr	x3, [x28, #72]
   1c118:	mov	x0, x20
   1c11c:	add	w2, w19, w2
   1c120:	add	w19, w19, #0x1
   1c124:	ldr	x2, [x3, x2, lsl #3]
   1c128:	bl	1bce0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1c12c:	tst	w0, #0xff
   1c130:	b.ne	1c100 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x188>  // b.any
   1c134:	b	1c0a0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x128>
   1c138:	mov	w0, #0x1                   	// #1
   1c13c:	cmp	w26, w24
   1c140:	b.ne	1c0a4 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x12c>  // b.any
   1c144:	ldr	x1, [x20, #120]
   1c148:	ldr	x2, [x29, #104]
   1c14c:	add	x23, x1, x2
   1c150:	mov	w1, #0x2                   	// #2
   1c154:	stlrb	w1, [x23]
   1c158:	ldp	x19, x20, [sp, #16]
   1c15c:	ldp	x21, x22, [sp, #32]
   1c160:	ldp	x23, x24, [sp, #48]
   1c164:	ldr	x26, [sp, #72]
   1c168:	ldr	x28, [sp, #88]
   1c16c:	ldp	x29, x30, [sp], #112
   1c170:	ret
   1c174:	nop
   1c178:	ldr	w24, [x6, x3]
   1c17c:	add	x28, x20, #0x8
   1c180:	ldr	w0, [x7, #4]
   1c184:	add	w24, w24, w0
   1c188:	cmp	w26, w24
   1c18c:	b.ne	1bffc <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x84>  // b.any
   1c190:	ldr	x2, [x29, #104]
   1c194:	ldr	x0, [x20, #120]
   1c198:	add	x0, x0, x2
   1c19c:	mov	w2, #0x1                   	// #1
   1c1a0:	stlrb	w2, [x0]
   1c1a4:	ldr	x5, [x28, #56]
   1c1a8:	b	1bffc <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x84>
   1c1ac:	nop
000000000001c1b0 <simpler::hbg::prg::Executor::software(unsigned int)>:
   1c1b0:	stp	x29, x30, [sp, #-160]!
   1c1b4:	mov	x29, sp
   1c1b8:	stp	x19, x20, [sp, #16]
   1c1bc:	mov	w20, w1
   1c1c0:	stp	x23, x24, [sp, #48]
   1c1c4:	mov	x23, x20
   1c1c8:	mov	w24, #0x140                 	// #320
   1c1cc:	add	x20, x20, x20, lsl #2
   1c1d0:	mov	x19, x0
   1c1d4:	add	x20, x0, x20, lsl #6
   1c1d8:	umaddl	x24, w23, w24, x0
   1c1dc:	stp	x21, x22, [sp, #32]
   1c1e0:	stp	x26, x27, [sp, #72]
   1c1e4:	add	x0, x24, #0x7b0
   1c1e8:	str	x28, [sp, #88]
   1c1ec:	str	x0, [x29, #120]
   1c1f0:	ldr	x0, [x29, #120]
   1c1f4:	ldr	w0, [x0]
   1c1f8:	cmn	w0, #0x1
   1c1fc:	b.eq	1c47c <simpler::hbg::prg::Executor::software(unsigned int)+0x2cc>  // b.none
   1c200:	mov	w1, #0x18                  	// #24
   1c204:	ldr	x2, [x19, #160]
   1c208:	umull	x0, w0, w1
   1c20c:	add	x3, x2, x0
   1c210:	ldr	w1, [x3, #8]
   1c214:	str	w1, [x20, #1968]
   1c218:	cmn	w1, #0x1
   1c21c:	b.ne	1c224 <simpler::hbg::prg::Executor::software(unsigned int)+0x74>  // b.any
   1c220:	str	w1, [x20, #1972]
   1c224:	ldr	w4, [x3, #4]
   1c228:	mov	w1, #0x2c                  	// #44
   1c22c:	ldr	x5, [x2, x0]
   1c230:	ldr	w21, [x2, x0]
   1c234:	ldr	x3, [x19, #32]
   1c238:	umull	x0, w4, w1
   1c23c:	str	x5, [x29, #104]
   1c240:	str	w4, [x29, #112]
   1c244:	add	x28, x3, x0
   1c248:	ldrb	w1, [x28, #32]
   1c24c:	cbnz	w1, 1c2a0 <simpler::hbg::prg::Executor::software(unsigned int)+0xf0>
   1c250:	ldr	w1, [x28, #12]
   1c254:	bfxil	x27, x21, #0, #32
   1c258:	ldr	w0, [x3, x0]
   1c25c:	cbnz	w1, 1c268 <simpler::hbg::prg::Executor::software(unsigned int)+0xb8>
   1c260:	ldr	x1, [x19, #48]
   1c264:	ldr	w0, [x1, w0, uxtw #2]
   1c268:	bfi	x27, x0, #32, #32
   1c26c:	mov	w1, w23
   1c270:	mov	x2, x27
   1c274:	mov	x0, x19
   1c278:	bl	1bf78 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1c27c:	ands	w0, w0, #0xff
   1c280:	b.ne	1c1f0 <simpler::hbg::prg::Executor::software(unsigned int)+0x40>  // b.any
   1c284:	ldp	x19, x20, [sp, #16]
   1c288:	ldp	x21, x22, [sp, #32]
   1c28c:	ldp	x23, x24, [sp, #48]
   1c290:	ldp	x26, x27, [sp, #72]
   1c294:	ldr	x28, [sp, #88]
   1c298:	ldp	x29, x30, [sp], #160
   1c29c:	ret
   1c2a0:	dsb	ld
   1c2a4:	ldr	w0, [x28, #24]
   1c2a8:	cmp	w0, #0x3f
   1c2ac:	b.ls	1c4a0 <simpler::hbg::prg::Executor::software(unsigned int)+0x2f0>  // b.plast
   1c2b0:	ldr	w1, [x20, #2176]
   1c2b4:	mov	x22, #0xffffffffffffffff    	// #-1
   1c2b8:	str	x25, [x29, #64]
   1c2bc:	add	w0, w1, w0
   1c2c0:	str	w0, [x20, #2176]
   1c2c4:	add	x0, x29, #0x98
   1c2c8:	mov	w24, #0x0                   	// #0
   1c2cc:	str	x0, [x29, #128]
   1c2d0:	b	1c310 <simpler::hbg::prg::Executor::software(unsigned int)+0x160>
   1c2d4:	nop
   1c2d8:	ldr	x1, [x19, #48]
   1c2dc:	add	w0, w24, w2
   1c2e0:	ldr	w0, [x1, x0, lsl #2]
   1c2e4:	bfi	x26, x0, #32, #32
   1c2e8:	mov	x0, x19
   1c2ec:	mov	x1, x26
   1c2f0:	bl	1ace0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1c2f4:	add	x25, x0, #0xc0
   1c2f8:	ldrb	w6, [x25, #17]
   1c2fc:	cbnz	w6, 1c354 <simpler::hbg::prg::Executor::software(unsigned int)+0x1a4>
   1c300:	ldr	w0, [x28, #24]
   1c304:	add	w24, w24, #0x1
   1c308:	cmp	w0, w24
   1c30c:	b.ls	1c448 <simpler::hbg::prg::Executor::software(unsigned int)+0x298>  // b.plast
   1c310:	ldr	w0, [x28, #12]
   1c314:	bfxil	x26, x21, #0, #32
   1c318:	ldr	w2, [x28]
   1c31c:	cbz	w0, 1c2d8 <simpler::hbg::prg::Executor::software(unsigned int)+0x128>
   1c320:	udiv	w1, w24, w0
   1c324:	ldp	w6, w7, [x28, #4]
   1c328:	msub	w0, w1, w0, w24
   1c32c:	mul	w0, w0, w7
   1c330:	madd	w0, w1, w6, w0
   1c334:	add	w0, w0, w2
   1c338:	bfi	x26, x0, #32, #32
   1c33c:	mov	x0, x19
   1c340:	mov	x1, x26
   1c344:	bl	1ace0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1c348:	add	x25, x0, #0xc0
   1c34c:	ldrb	w6, [x25, #17]
   1c350:	cbz	w6, 1c300 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>
   1c354:	ldrb	w8, [x25, #16]
   1c358:	ldr	x1, [x0, #192]
   1c35c:	ldr	x0, [x29, #128]
   1c360:	and	x2, x8, #0xff
   1c364:	stp	w6, w8, [x29, #136]
   1c368:	str	xzr, [x29, #152]
   1c36c:	bl	8ef0 <memcpy@plt>
   1c370:	ldp	w6, w8, [x29, #136]
   1c374:	lsl	w8, w8, #3
   1c378:	cmp	w8, #0x3f
   1c37c:	b.hi	1c398 <simpler::hbg::prg::Executor::software(unsigned int)+0x1e8>  // b.pmore
   1c380:	ldr	x0, [x29, #152]
   1c384:	mov	w1, #0x40                  	// #64
   1c388:	sub	w1, w1, w8
   1c38c:	lsl	x8, x0, x1
   1c390:	asr	x8, x8, x1
   1c394:	str	x8, [x29, #152]
   1c398:	cmp	w6, #0x3
   1c39c:	b.eq	1c4c8 <simpler::hbg::prg::Executor::software(unsigned int)+0x318>  // b.none
   1c3a0:	b.ls	1c420 <simpler::hbg::prg::Executor::software(unsigned int)+0x270>  // b.plast
   1c3a4:	cmp	w6, #0x5
   1c3a8:	b.eq	1c510 <simpler::hbg::prg::Executor::software(unsigned int)+0x360>  // b.none
   1c3ac:	b.cc	1c4f8 <simpler::hbg::prg::Executor::software(unsigned int)+0x348>  // b.lo, b.ul, b.last
   1c3b0:	cmp	w6, #0x6
   1c3b4:	b.ne	1c300 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1c3b8:	ldr	x0, [x29, #152]
   1c3bc:	ldr	x1, [x25, #8]
   1c3c0:	cmp	x1, x0
   1c3c4:	cset	w0, ge	// ge = tcont
   1c3c8:	cbnz	w0, 1c300 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>
   1c3cc:	ldr	w1, [x20, #2172]
   1c3d0:	mov	x0, #0x1                   	// #1
   1c3d4:	lsl	x0, x0, x24
   1c3d8:	mov	x2, x26
   1c3dc:	add	w1, w1, #0x1
   1c3e0:	str	w1, [x20, #2172]
   1c3e4:	bic	x22, x22, x0
   1c3e8:	mov	w1, w23
   1c3ec:	mov	x0, x19
   1c3f0:	bl	1bf78 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1c3f4:	ands	w0, w0, #0xff
   1c3f8:	b.ne	1c300 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1c3fc:	ldr	x25, [x29, #64]
   1c400:	ldp	x19, x20, [sp, #16]
   1c404:	ldp	x21, x22, [sp, #32]
   1c408:	ldp	x23, x24, [sp, #48]
   1c40c:	ldp	x26, x27, [sp, #72]
   1c410:	ldr	x28, [sp, #88]
   1c414:	ldp	x29, x30, [sp], #160
   1c418:	ret
   1c41c:	nop
   1c420:	cmp	w6, #0x1
   1c424:	b.eq	1c4e0 <simpler::hbg::prg::Executor::software(unsigned int)+0x330>  // b.none
   1c428:	cmp	w6, #0x2
   1c42c:	b.ne	1c300 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1c430:	ldr	x0, [x29, #152]
   1c434:	ldr	x1, [x25, #8]
   1c438:	cmp	x1, x0
   1c43c:	cset	w0, ne	// ne = any
   1c440:	b	1c3c8 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c444:	nop
   1c448:	ldr	x25, [x29, #64]
   1c44c:	cbz	x22, 1c1f0 <simpler::hbg::prg::Executor::software(unsigned int)+0x40>
   1c450:	ldp	x2, x4, [x29, #104]
   1c454:	mov	x0, x19
   1c458:	mov	x3, x22
   1c45c:	mov	w1, w23
   1c460:	bfxil	x2, x21, #0, #32
   1c464:	bfi	x2, x4, #32, #32
   1c468:	bl	1b7f0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>
   1c46c:	ldr	x0, [x29, #120]
   1c470:	ldr	w0, [x0]
   1c474:	cmn	w0, #0x1
   1c478:	b.ne	1c200 <simpler::hbg::prg::Executor::software(unsigned int)+0x50>  // b.any
   1c47c:	ldp	x19, x20, [sp, #16]
   1c480:	mov	w0, #0x1                   	// #1
   1c484:	ldp	x21, x22, [sp, #32]
   1c488:	ldp	x23, x24, [sp, #48]
   1c48c:	ldp	x26, x27, [sp, #72]
   1c490:	ldr	x28, [sp, #88]
   1c494:	ldp	x29, x30, [sp], #160
   1c498:	ret
   1c49c:	nop
   1c4a0:	ldr	w1, [x20, #2176]
   1c4a4:	mov	x22, #0x1                   	// #1
   1c4a8:	lsl	x22, x22, x0
   1c4ac:	sub	x22, x22, #0x1
   1c4b0:	add	w1, w1, w0
   1c4b4:	str	w1, [x20, #2176]
   1c4b8:	cbz	w0, 1c44c <simpler::hbg::prg::Executor::software(unsigned int)+0x29c>
   1c4bc:	str	x25, [x29, #64]
   1c4c0:	b	1c2c4 <simpler::hbg::prg::Executor::software(unsigned int)+0x114>
   1c4c4:	nop
   1c4c8:	ldr	x0, [x29, #152]
   1c4cc:	ldr	x1, [x25, #8]
   1c4d0:	cmp	x1, x0
   1c4d4:	cset	w0, lt	// lt = tstop
   1c4d8:	b	1c3c8 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c4dc:	nop
   1c4e0:	ldr	x0, [x29, #152]
   1c4e4:	ldr	x1, [x25, #8]
   1c4e8:	cmp	x1, x0
   1c4ec:	cset	w0, eq	// eq = none
   1c4f0:	b	1c3c8 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c4f4:	nop
   1c4f8:	ldr	x0, [x29, #152]
   1c4fc:	ldr	x1, [x25, #8]
   1c500:	cmp	x1, x0
   1c504:	cset	w0, gt
   1c508:	b	1c3c8 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c50c:	nop
   1c510:	ldr	x0, [x29, #152]
   1c514:	ldr	x1, [x25, #8]
   1c518:	cmp	x1, x0
   1c51c:	cset	w0, le
   1c520:	b	1c3c8 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c524:	nop
000000000001c528 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)>:
   1c528:	ldr	x4, [x0, #8]
   1c52c:	ldur	x3, [x2, #-64]
   1c530:	ldr	w4, [x4, #44]
   1c534:	lsr	x5, x3, #62
   1c538:	cbnz	x5, 1c578 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x50>
   1c53c:	mov	w5, w3
   1c540:	cmp	w3, w4
   1c544:	b.cs	1c570 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.hs, b.nlast
   1c548:	ldr	x6, [x0, #24]
   1c54c:	and	x7, x3, #0xffffffff
   1c550:	add	x4, x7, x7, lsl #2
   1c554:	mov	w3, #0x0                   	// #0
   1c558:	add	x4, x6, x4, lsl #2
   1c55c:	ldr	w6, [x4, #4]
   1c560:	ldr	w8, [x4, #16]
   1c564:	sub	w6, w6, w8
   1c568:	cmp	w6, w3
   1c56c:	b.hi	1c5a8 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x80>  // b.pmore
   1c570:	mov	w0, #0x0                   	// #0
   1c574:	ret
   1c578:	ubfx	x5, x3, #32, #20
   1c57c:	cmp	w5, w4
   1c580:	b.cs	1c570 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.hs, b.nlast
   1c584:	ldr	x6, [x0, #24]
   1c588:	mov	w4, #0x14                  	// #20
   1c58c:	mov	w7, w5
   1c590:	umaddl	x4, w5, w4, x6
   1c594:	ldr	w6, [x4, #4]
   1c598:	ldr	w8, [x4, #16]
   1c59c:	sub	w6, w6, w8
   1c5a0:	cmp	w6, w3
   1c5a4:	b.ls	1c570 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.plast
   1c5a8:	stp	x29, x30, [sp, #-48]!
   1c5ac:	mov	x29, sp
   1c5b0:	ldr	x6, [x0, #64]
   1c5b4:	stp	x21, x22, [sp, #32]
   1c5b8:	mov	x22, #0x0                   	// #0
   1c5bc:	stp	x19, x20, [sp, #16]
   1c5c0:	bfxil	x22, x5, #0, #32
   1c5c4:	cbz	x6, 1c650 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x128>
   1c5c8:	lsl	x7, x7, #5
   1c5cc:	ldr	w4, [x6, x7]
   1c5d0:	add	w3, w4, w3
   1c5d4:	mov	x20, x2
   1c5d8:	mov	w21, w1
   1c5dc:	mov	x19, x0
   1c5e0:	bfi	x22, x3, #32, #32
   1c5e4:	mov	x1, x22
   1c5e8:	bl	1ace0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1c5ec:	cmp	x20, x0
   1c5f0:	b.eq	1c608 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xe0>  // b.none
   1c5f4:	mov	w0, #0x0                   	// #0
   1c5f8:	ldp	x19, x20, [sp, #16]
   1c5fc:	ldp	x21, x22, [sp, #32]
   1c600:	ldp	x29, x30, [sp], #48
   1c604:	ret
   1c608:	mov	x2, x22
   1c60c:	mov	w1, w21
   1c610:	mov	x0, x19
   1c614:	bl	1bf78 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1c618:	ands	w0, w0, #0xff
   1c61c:	b.eq	1c5f4 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xcc>  // b.none
   1c620:	mov	w1, #0x140                 	// #320
   1c624:	umaddl	x1, w21, w1, x19
   1c628:	ldr	w1, [x1, #1968]
   1c62c:	cmn	w1, #0x1
   1c630:	b.eq	1c5f8 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xd0>  // b.none
   1c634:	mov	w1, w21
   1c638:	mov	x0, x19
   1c63c:	ldp	x21, x22, [sp, #32]
   1c640:	ldp	x19, x20, [sp, #16]
   1c644:	ldp	x29, x30, [sp], #48
   1c648:	b	1c1b0 <simpler::hbg::prg::Executor::software(unsigned int)>
   1c64c:	nop
   1c650:	ldr	w4, [x4]
   1c654:	b	1c5d0 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xa8>
000000000001c658 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)::{lambda(void*, ChipTaskSlotState&)#1}::_FUN(void*, ChipTaskSlotState&)>:
   1c658:	dsb	ld
   1c65c:	ldr	w3, [x0, #184]
   1c660:	mov	x2, x1
   1c664:	sub	w1, w3, #0x1
   1c668:	b	1c528 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)>
   1c66c:	nop
000000000001c670 <simpler::hbg::prg::Executor::flush(unsigned int)>:
   1c670:	mov	w9, w1
   1c674:	add	x8, x9, x9, lsl #2
   1c678:	add	x7, x0, x8, lsl #6
   1c67c:	ldr	x5, [x7, #2120]
   1c680:	cbz	x5, 1c750 <simpler::hbg::prg::Executor::flush(unsigned int)+0xe0>
   1c684:	mov	w3, #0x28                  	// #40
   1c688:	mov	x2, #0xf7                  	// #247
   1c68c:	mvni	v0.2s, #0x0
   1c690:	mov	w10, #0xaaab                	// #43691
   1c694:	umaddl	x1, w1, w3, x2
   1c698:	lsl	x8, x8, #3
   1c69c:	movk	w10, #0xaaaa, lsl #16
   1c6a0:	mov	w11, #0x18                  	// #24
   1c6a4:	rbit	x3, x5
   1c6a8:	clz	x3, x3
   1c6ac:	umull	x2, w3, w10
   1c6b0:	lsr	x2, x2, #32
   1c6b4:	lsr	w2, w2, #1
   1c6b8:	add	w4, w2, w2, lsl #1
   1c6bc:	add	x12, x2, x2, lsl #1
   1c6c0:	sub	w3, w3, w4
   1c6c4:	add	x4, x3, x1
   1c6c8:	add	x4, x4, x12
   1c6cc:	lsl	x4, x4, #3
   1c6d0:	ldr	w13, [x0, x4]
   1c6d4:	cmn	w13, #0x1
   1c6d8:	b.eq	1c738 <simpler::hbg::prg::Executor::flush(unsigned int)+0xc8>  // b.none
   1c6dc:	add	x6, x8, x12
   1c6e0:	add	x4, x3, #0xa
   1c6e4:	add	x6, x6, x3
   1c6e8:	add	x4, x4, x12
   1c6ec:	add	x6, x0, x6, lsl #3
   1c6f0:	add	x4, x0, x4, lsl #6
   1c6f4:	ldr	x14, [x0, #160]
   1c6f8:	ldr	w6, [x6, #1980]
   1c6fc:	ldr	w12, [x4]
   1c700:	umaddl	x6, w6, w11, x14
   1c704:	str	w12, [x6, #8]
   1c708:	ldaxr	w14, [x4]
   1c70c:	cmp	w14, w12
   1c710:	b.ne	1c71c <simpler::hbg::prg::Executor::flush(unsigned int)+0xac>  // b.any
   1c714:	stlxr	w15, w13, [x4]
   1c718:	cmp	w15, #0x0
   1c71c:	mov	w12, w14
   1c720:	b.ne	1c704 <simpler::hbg::prg::Executor::flush(unsigned int)+0x94>  // b.any
   1c724:	add	x2, x2, x2, lsl #1
   1c728:	add	x2, x8, x2
   1c72c:	add	x2, x3, x2
   1c730:	add	x2, x0, x2, lsl #3
   1c734:	str	d0, [x2, #1976]
   1c738:	ldr	w2, [x7, #2128]
   1c73c:	sub	x3, x5, #0x1
   1c740:	ands	x5, x5, x3
   1c744:	add	w2, w2, #0x1
   1c748:	str	w2, [x7, #2128]
   1c74c:	b.ne	1c6a4 <simpler::hbg::prg::Executor::flush(unsigned int)+0x34>  // b.any
   1c750:	add	x9, x9, x9, lsl #2
   1c754:	add	x0, x0, x9, lsl #6
   1c758:	str	xzr, [x0, #2120]
   1c75c:	ret
000000000001c760 <simpler::hbg::prg::Executor::advance()>:
   1c760:	ldrb	w6, [x0, #1828]
   1c764:	cbz	w6, 1c7e8 <simpler::hbg::prg::Executor::advance()+0x88>
   1c768:	cmp	w6, #0x1
   1c76c:	b.eq	1c8d8 <simpler::hbg::prg::Executor::advance()+0x178>  // b.none
   1c770:	ldr	x3, [x0, #8]
   1c774:	ldr	w1, [x3, #12]
   1c778:	cbz	w1, 1c7c8 <simpler::hbg::prg::Executor::advance()+0x68>
   1c77c:	mov	w2, #0x0                   	// #0
   1c780:	ldr	w4, [x0, #1824]
   1c784:	ldr	x5, [x0, #152]
   1c788:	b	1c79c <simpler::hbg::prg::Executor::advance()+0x3c>
   1c78c:	nop
   1c790:	ldr	w1, [x3, #12]
   1c794:	cmp	w1, w2
   1c798:	b.ls	1c7c8 <simpler::hbg::prg::Executor::advance()+0x68>  // b.plast
   1c79c:	ubfiz	x1, x2, #6, #32
   1c7a0:	add	x1, x5, x1
   1c7a4:	add	x1, x1, #0x4
   1c7a8:	ldar	w1, [x1]
   1c7ac:	add	w2, w2, #0x1
   1c7b0:	cmp	w4, w1
   1c7b4:	b.eq	1c790 <simpler::hbg::prg::Executor::advance()+0x30>  // b.none
   1c7b8:	mov	w1, #0x0                   	// #0
   1c7bc:	mov	w0, w1
   1c7c0:	ret
   1c7c4:	nop
   1c7c8:	cmp	w6, #0x1
   1c7cc:	b.eq	1c938 <simpler::hbg::prg::Executor::advance()+0x1d8>  // b.none
   1c7d0:	cmp	w6, #0x2
   1c7d4:	b.ne	1c7b8 <simpler::hbg::prg::Executor::advance()+0x58>  // b.any
   1c7d8:	strb	wzr, [x0, #1828]
   1c7dc:	mov	w1, #0x1                   	// #1
   1c7e0:	b	1c7bc <simpler::hbg::prg::Executor::advance()+0x5c>
   1c7e4:	nop
   1c7e8:	add	x7, x0, #0x200
   1c7ec:	ldr	x5, [x0, #160]
   1c7f0:	ldr	w1, [x7]
   1c7f4:	cmn	w1, #0x1
   1c7f8:	mov	w4, #0xffffffff            	// #-1
   1c7fc:	b.eq	1c930 <simpler::hbg::prg::Executor::advance()+0x1d0>  // b.none
   1c800:	ldaxr	w8, [x7]
   1c804:	stxr	w1, w4, [x7]
   1c808:	cbnz	w1, 1c800 <simpler::hbg::prg::Executor::advance()+0xa0>
   1c80c:	mov	w1, w8
   1c810:	mov	w6, #0x18                  	// #24
   1c814:	cmp	w8, w4
   1c818:	b.ne	1c824 <simpler::hbg::prg::Executor::advance()+0xc4>  // b.any
   1c81c:	b	1c930 <simpler::hbg::prg::Executor::advance()+0x1d0>
   1c820:	mov	w1, w3
   1c824:	umaddl	x2, w1, w6, x5
   1c828:	ldr	w3, [x2, #8]
   1c82c:	str	w4, [x2, #8]
   1c830:	mov	w4, w1
   1c834:	cmn	w3, #0x1
   1c838:	b.ne	1c820 <simpler::hbg::prg::Executor::advance()+0xc0>  // b.any
   1c83c:	ldr	w2, [x0, #1832]
   1c840:	cmn	w2, #0x1
   1c844:	b.eq	1c8d0 <simpler::hbg::prg::Executor::advance()+0x170>  // b.none
   1c848:	ldr	w2, [x0, #1836]
   1c84c:	umaddl	x5, w2, w6, x5
   1c850:	str	w1, [x5, #8]
   1c854:	ldr	w1, [x0, #1832]
   1c858:	str	w8, [x0, #1836]
   1c85c:	cmn	w1, #0x1
   1c860:	b.eq	1c7b8 <simpler::hbg::prg::Executor::advance()+0x58>  // b.none
   1c864:	ldrb	w2, [x0, #1828]
   1c868:	cbnz	w2, 1c7b8 <simpler::hbg::prg::Executor::advance()+0x58>
   1c86c:	ldr	w2, [x0, #1824]
   1c870:	cmn	w2, #0x1
   1c874:	b.eq	1c7b8 <simpler::hbg::prg::Executor::advance()+0x58>  // b.none
   1c878:	mov	w5, #0x18                  	// #24
   1c87c:	ldr	x3, [x0, #160]
   1c880:	add	w2, w2, #0x1
   1c884:	str	w2, [x0, #1824]
   1c888:	umull	x1, w1, w5
   1c88c:	mov	w4, #0x1                   	// #1
   1c890:	strb	w4, [x0, #1828]
   1c894:	add	x2, x3, x1
   1c898:	ldr	w2, [x2, #8]
   1c89c:	str	w2, [x0, #1832]
   1c8a0:	cmn	w2, #0x1
   1c8a4:	b.ne	1c8ac <simpler::hbg::prg::Executor::advance()+0x14c>  // b.any
   1c8a8:	str	w2, [x0, #1836]
   1c8ac:	ldr	x2, [x3, x1]
   1c8b0:	add	x1, x0, #0x1c8
   1c8b4:	stur	x2, [x7, #-52]
   1c8b8:	str	wzr, [x1]
   1c8bc:	add	x1, x0, #0x1c0
   1c8c0:	ldr	w0, [x0, #1824]
   1c8c4:	stlr	w0, [x1]
   1c8c8:	mov	w1, #0x1                   	// #1
   1c8cc:	b	1c7bc <simpler::hbg::prg::Executor::advance()+0x5c>
   1c8d0:	str	w1, [x0, #1832]
   1c8d4:	b	1c858 <simpler::hbg::prg::Executor::advance()+0xf8>
   1c8d8:	add	x1, x0, #0x1c4
   1c8dc:	ldar	w1, [x1]
   1c8e0:	ldr	w4, [x0, #1824]
   1c8e4:	cmp	w4, w1
   1c8e8:	b.ne	1c7b8 <simpler::hbg::prg::Executor::advance()+0x58>  // b.any
   1c8ec:	ldr	x3, [x0, #8]
   1c8f0:	ldr	w1, [x3, #12]
   1c8f4:	cbz	w1, 1c938 <simpler::hbg::prg::Executor::advance()+0x1d8>
   1c8f8:	mov	w2, #0x0                   	// #0
   1c8fc:	ldr	x5, [x0, #152]
   1c900:	b	1c914 <simpler::hbg::prg::Executor::advance()+0x1b4>
   1c904:	nop
   1c908:	ldr	w1, [x3, #12]
   1c90c:	cmp	w2, w1
   1c910:	b.cs	1c938 <simpler::hbg::prg::Executor::advance()+0x1d8>  // b.hs, b.nlast
   1c914:	ubfiz	x1, x2, #6, #32
   1c918:	add	x1, x5, x1
   1c91c:	ldar	w1, [x1]
   1c920:	add	w2, w2, #0x1
   1c924:	cmp	w4, w1
   1c928:	b.eq	1c908 <simpler::hbg::prg::Executor::advance()+0x1a8>  // b.none
   1c92c:	b	1c7b8 <simpler::hbg::prg::Executor::advance()+0x58>
   1c930:	ldr	w1, [x0, #1832]
   1c934:	b	1c85c <simpler::hbg::prg::Executor::advance()+0xfc>
   1c938:	mov	w2, #0x2                   	// #2
   1c93c:	mov	w1, #0x1                   	// #1
   1c940:	strb	w2, [x0, #1828]
   1c944:	b	1c7bc <simpler::hbg::prg::Executor::advance()+0x5c>
000000000001c948 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)>:
   1c948:	stp	x29, x30, [sp, #-176]!
   1c94c:	mov	x29, sp
   1c950:	ldr	x3, [x0]
   1c954:	str	x25, [sp, #64]
   1c958:	ldr	x4, [x3, #8]
   1c95c:	ldr	x25, [x4, #16]
   1c960:	cbz	x25, 1cdc4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x47c>
   1c964:	str	x24, [x29, #56]
   1c968:	str	x26, [x29, #72]
   1c96c:	ldr	x26, [x3]
   1c970:	add	x24, x26, #0x680
   1c974:	add	x3, x24, #0x30, lsl #12
   1c978:	ldr	w3, [x3, #2056]
   1c97c:	cbz	w3, 1cda8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x460>
   1c980:	stp	x21, x22, [x29, #32]
   1c984:	mov	w4, #0x1                   	// #1
   1c988:	adrp	x22, 1c000 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x88>
   1c98c:	str	x0, [x29, #152]
   1c990:	stp	x19, x20, [x29, #16]
   1c994:	add	x0, x22, #0x658
   1c998:	stp	x27, x28, [x29, #80]
   1c99c:	str	x23, [x29, #48]
   1c9a0:	str	x1, [x29, #120]
   1c9a4:	str	w2, [x29, #168]
   1c9a8:	str	x0, [x29, #128]
   1c9ac:	str	d8, [x29, #96]
   1c9b0:	ldaxr	w0, [x24]
   1c9b4:	cmp	w0, #0x0
   1c9b8:	b.ne	1c9c4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x7c>  // b.any
   1c9bc:	stxr	w1, w4, [x24]
   1c9c0:	cbnz	w1, 1c9b0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x68>
   1c9c4:	b.ne	1cf08 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5c0>  // b.any
   1c9c8:	movi	v8.2s, #0x0
   1c9cc:	add	x27, x25, #0x40
   1c9d0:	add	x28, x24, #0x30, lsl #12
   1c9d4:	mov	w22, w4
   1c9d8:	mov	w21, #0xc20                 	// #3104
   1c9dc:	mov	x20, #0x10                  	// #16
   1c9e0:	str	wzr, [x29, #172]
   1c9e4:	ldr	x1, [x27]
   1c9e8:	ldr	x0, [x25]
   1c9ec:	cmp	x1, x0
   1c9f0:	b.cc	1cb60 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x218>  // b.lo, b.ul, b.last
   1c9f4:	add	x0, x24, #0x30, lsl #12
   1c9f8:	ldr	w0, [x0, #2056]
   1c9fc:	subs	w28, w0, #0x1
   1ca00:	b.mi	1cb40 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1f8>  // b.first
   1ca04:	mov	w0, #0xc20                 	// #3104
   1ca08:	adrp	x23, 5a000 <__FRAME_END__+0xff7c>
   1ca0c:	mov	w25, #0x1                   	// #1
   1ca10:	smull	x0, w28, w0
   1ca14:	ldr	x22, [x23, #3912]
   1ca18:	add	x1, x0, #0x69c
   1ca1c:	add	x0, x0, #0x18
   1ca20:	add	x21, x26, x1
   1ca24:	add	x20, x24, x0
   1ca28:	ldr	w1, [x21, #3068]
   1ca2c:	cmp	w1, #0x0
   1ca30:	b.le	1cb18 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1d0>
   1ca34:	ldr	x0, [x23, #3912]
   1ca38:	mov	x8, x20
   1ca3c:	mov	x26, x21
   1ca40:	mov	x9, #0xffffffffffffffff    	// #-1
   1ca44:	mov	w19, #0x0                   	// #0
   1ca48:	str	x0, [x29, #144]
   1ca4c:	ldrb	w0, [x26, #4]
   1ca50:	cbnz	w0, 1cb04 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1bc>
   1ca54:	ldr	w0, [x26]
   1ca58:	cbz	w0, 1cab0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x168>
   1ca5c:	cmp	w0, #0x1
   1ca60:	b.ls	1cac4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x17c>  // b.plast
   1ca64:	mov	w3, #0x65                  	// #101
   1ca68:	stlr	wzr, [x24]
   1ca6c:	cbnz	w3, 1ccf8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1ca70:	ldr	x2, [x29, #152]
   1ca74:	mov	w0, #0x1                   	// #1
   1ca78:	ldr	w3, [x29, #172]
   1ca7c:	ldr	w1, [x2, #1848]
   1ca80:	add	w23, w1, w3
   1ca84:	str	w23, [x2, #1848]
   1ca88:	ldp	x19, x20, [x29, #16]
   1ca8c:	ldp	x21, x22, [x29, #32]
   1ca90:	ldp	x23, x24, [x29, #48]
   1ca94:	ldp	x26, x27, [x29, #72]
   1ca98:	ldr	x28, [x29, #88]
   1ca9c:	ldr	d8, [x29, #96]
   1caa0:	ldr	x25, [sp, #64]
   1caa4:	ldp	x29, x30, [sp], #176
   1caa8:	ret
   1caac:	nop
   1cab0:	ldur	x1, [x26, #12]
   1cab4:	cbz	x1, 1cac4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x17c>
   1cab8:	and	x27, x1, #0xffffffffffffffc0
   1cabc:	cmp	x27, x9
   1cac0:	b.ne	1cd50 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x408>  // b.any
   1cac4:	ldr	x1, [x29, #144]
   1cac8:	sbfiz	x0, x0, #4, #32
   1cacc:	str	x9, [x29, #160]
   1cad0:	ldr	x1, [x1, x0]
   1cad4:	cbz	x1, 1ca64 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x11c>
   1cad8:	mov	x0, x8
   1cadc:	str	x8, [x29, #136]
   1cae0:	blr	x1
   1cae4:	and	w1, w0, #0xff
   1cae8:	cmp	w1, #0x2
   1caec:	ldr	x8, [x29, #136]
   1caf0:	ldr	x9, [x29, #160]
   1caf4:	b.eq	1cf10 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5c8>  // b.none
   1caf8:	cmp	w1, #0x1
   1cafc:	b.eq	1ced0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x588>  // b.none
   1cb00:	ldr	w1, [x21, #3068]
   1cb04:	add	w19, w19, #0x1
   1cb08:	add	x26, x26, #0x30
   1cb0c:	add	x8, x8, #0x30
   1cb10:	cmp	w19, w1
   1cb14:	b.lt	1ca4c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x104>  // b.tstop
   1cb18:	ldrb	w0, [x21, #3076]
   1cb1c:	cbz	w0, 1cb2c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1e4>
   1cb20:	ldr	w0, [x21, #3072]
   1cb24:	cmp	w0, #0x0
   1cb28:	b.le	1ce70 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x528>
   1cb2c:	sub	w28, w28, #0x1
   1cb30:	sub	x21, x21, #0xc20
   1cb34:	sub	x20, x20, #0xc20
   1cb38:	cmn	w28, #0x1
   1cb3c:	b.ne	1ca28 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xe0>  // b.any
   1cb40:	stlr	wzr, [x24]
   1cb44:	ldr	x2, [x29, #152]
   1cb48:	mov	w0, #0x1                   	// #1
   1cb4c:	ldr	w3, [x29, #172]
   1cb50:	ldr	w1, [x2, #1848]
   1cb54:	add	w23, w1, w3
   1cb58:	str	w23, [x2, #1848]
   1cb5c:	b	1ca88 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x140>
   1cb60:	and	x0, x1, #0xfff
   1cb64:	add	x2, x0, #0x2
   1cb68:	add	x2, x25, x2, lsl #6
   1cb6c:	ldar	x3, [x2]
   1cb70:	add	x1, x1, #0x1
   1cb74:	cmp	x3, x1
   1cb78:	b.ne	1c9f4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xac>  // b.any
   1cb7c:	add	x0, x25, x0, lsl #6
   1cb80:	ldr	x2, [x2, #8]
   1cb84:	ldp	w11, w12, [x0, #160]
   1cb88:	ldr	w9, [x0, #168]
   1cb8c:	ldp	x1, x10, [x0, #144]
   1cb90:	ldr	w0, [x0, #172]
   1cb94:	stlr	x3, [x27]
   1cb98:	cbnz	w0, 1cc88 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x340>
   1cb9c:	ldr	w8, [x28, #2056]
   1cba0:	cmp	w8, #0x0
   1cba4:	b.le	1cbf0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2a8>
   1cba8:	ldr	x0, [x24, #16]
   1cbac:	cmp	x2, x0
   1cbb0:	b.eq	1ced8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x590>  // b.none
   1cbb4:	mov	x3, #0x12b0                	// #4784
   1cbb8:	add	x0, x26, x3
   1cbbc:	mov	w3, #0x0                   	// #0
   1cbc0:	b	1cbd4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x28c>
   1cbc4:	nop
   1cbc8:	ldr	x7, [x7]
   1cbcc:	cmp	x7, x2
   1cbd0:	b.eq	1cd40 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3f8>  // b.none
   1cbd4:	add	x0, x0, #0xc20
   1cbd8:	add	w3, w3, #0x1
   1cbdc:	sub	x7, x0, #0xc20
   1cbe0:	cmp	w3, w8
   1cbe4:	b.ne	1cbc8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x280>  // b.any
   1cbe8:	cmp	w8, #0x3f
   1cbec:	b.gt	1cef0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5a8>
   1cbf0:	sxtw	x7, w8
   1cbf4:	smull	x3, w8, w21
   1cbf8:	add	x0, x7, x7, lsl #1
   1cbfc:	add	w8, w8, #0x1
   1cc00:	add	x0, x7, x0, lsl #5
   1cc04:	add	x7, x24, x3
   1cc08:	str	w8, [x28, #2056]
   1cc0c:	lsl	x0, x0, #5
   1cc10:	add	x3, x3, #0x8
   1cc14:	str	x2, [x7, #16]
   1cc18:	add	x2, x24, x0
   1cc1c:	add	x3, x24, x3
   1cc20:	str	xzr, [x2, #8]
   1cc24:	strb	wzr, [x2, #3104]
   1cc28:	str	d8, [x2, #3096]
   1cc2c:	ldr	w2, [x3, #3088]
   1cc30:	cmp	w2, #0x3f
   1cc34:	b.gt	1cee4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x59c>
   1cc38:	sxtw	x0, w2
   1cc3c:	mov	w8, #0x30                  	// #48
   1cc40:	add	x0, x0, x0, lsl #1
   1cc44:	add	w7, w2, #0x1
   1cc48:	add	x0, x3, x0, lsl #4
   1cc4c:	smaddl	x2, w2, w8, x3
   1cc50:	str	w7, [x3, #3088]
   1cc54:	cmp	w9, #0x0
   1cc58:	str	x1, [x0, #40]
   1cc5c:	csel	x1, x1, xzr, eq	// eq = none
   1cc60:	strb	wzr, [x0, #24]
   1cc64:	strb	wzr, [x0, #25]
   1cc68:	stp	w12, w9, [x0, #16]
   1cc6c:	str	x10, [x2, #48]
   1cc70:	str	x1, [x0, #32]
   1cc74:	str	w11, [x2, #56]
   1cc78:	ldr	w0, [x3, #3092]
   1cc7c:	add	w0, w0, #0x1
   1cc80:	str	w0, [x3, #3092]
   1cc84:	b	1c9e4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1cc88:	cmp	w0, #0x1
   1cc8c:	b.ne	1cee4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x59c>  // b.any
   1cc90:	ldr	w8, [x28, #2056]
   1cc94:	cmp	w8, #0x0
   1cc98:	b.le	1ccd8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x390>
   1cc9c:	ldr	x0, [x24, #16]
   1cca0:	cmp	x2, x0
   1cca4:	b.eq	1cd18 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3d0>  // b.none
   1cca8:	mov	x0, #0x12b0                	// #4784
   1ccac:	mov	w3, #0x0                   	// #0
   1ccb0:	add	x0, x26, x0
   1ccb4:	b	1ccc4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x37c>
   1ccb8:	ldr	x7, [x7]
   1ccbc:	cmp	x7, x2
   1ccc0:	b.eq	1cd1c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3d4>  // b.none
   1ccc4:	add	x0, x0, #0xc20
   1ccc8:	add	w3, w3, #0x1
   1cccc:	sub	x7, x0, #0xc20
   1ccd0:	cmp	w3, w8
   1ccd4:	b.ne	1ccb8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x370>  // b.any
   1ccd8:	cbz	x26, 1cdf8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4b0>
   1ccdc:	ldr	x2, [x29, #128]
   1cce0:	ldr	x0, [x29, #152]
   1cce4:	blr	x2
   1cce8:	tst	w0, #0xff
   1ccec:	b.ne	1ce60 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x518>  // b.any
   1ccf0:	stlr	wzr, [x24]
   1ccf4:	mov	w3, #0x65                  	// #101
   1ccf8:	ldr	x0, [x29, #152]
   1ccfc:	ldr	w2, [x29, #168]
   1cd00:	ldr	x1, [x29, #120]
   1cd04:	ldr	x0, [x0]
   1cd08:	bl	a190 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1cd0c:	mov	w0, #0x0                   	// #0
   1cd10:	b	1ca88 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x140>
   1cd14:	nop
   1cd18:	mov	w3, #0x0                   	// #0
   1cd1c:	smaddl	x0, w3, w21, x26
   1cd20:	ldr	x2, [x0, #1672]
   1cd24:	cbz	x2, 1cdf0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4a8>
   1cd28:	sxtw	x3, w3
   1cd2c:	add	x0, x3, x3, lsl #1
   1cd30:	add	x3, x3, x0, lsl #5
   1cd34:	add	x3, x24, x3, lsl #5
   1cd38:	strb	w22, [x3, #3104]
   1cd3c:	b	1c9e4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1cd40:	mov	x0, #0x8                   	// #8
   1cd44:	smaddl	x3, w3, w21, x0
   1cd48:	add	x3, x24, x3
   1cd4c:	b	1cc2c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2e4>
   1cd50:	mov	x0, x27
   1cd54:	str	x8, [x29, #160]
   1cd58:	mov	x1, #0x4                   	// #4
   1cd5c:	bl	ac10 <aicpu_cache_maintenance::invalidate_range_impl(void const*, unsigned long)>
   1cd60:	ldrb	w0, [x26, #4]
   1cd64:	ldr	x8, [x29, #160]
   1cd68:	cbz	w0, 1cefc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5b4>
   1cd6c:	ldrb	w0, [x26, #5]
   1cd70:	strb	w25, [x26, #4]
   1cd74:	cbz	w0, 1cdd8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x490>
   1cd78:	ldr	w0, [x21, #3072]
   1cd7c:	add	w19, w19, #0x1
   1cd80:	ldr	w1, [x21, #3068]
   1cd84:	mov	x9, x27
   1cd88:	sub	w0, w0, #0x1
   1cd8c:	str	w0, [x21, #3072]
   1cd90:	add	x26, x26, #0x30
   1cd94:	add	x8, x8, #0x30
   1cd98:	cmp	w19, w1
   1cd9c:	b.lt	1ca4c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x104>  // b.tstop
   1cda0:	b	1cb18 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1d0>
   1cda4:	nop
   1cda8:	add	x3, x25, #0x40
   1cdac:	ldar	x4, [x3]
   1cdb0:	ldar	x3, [x25]
   1cdb4:	cmp	x4, x3
   1cdb8:	b.cc	1c980 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x38>  // b.lo, b.ul, b.last
   1cdbc:	ldr	x24, [x29, #56]
   1cdc0:	ldr	x26, [x29, #72]
   1cdc4:	ldr	x25, [sp, #64]
   1cdc8:	mov	w0, #0x1                   	// #1
   1cdcc:	ldp	x29, x30, [sp], #176
   1cdd0:	ret
   1cdd4:	nop
   1cdd8:	ldr	w0, [x26]
   1cddc:	cmp	w0, #0x1
   1cde0:	b.ls	1ce38 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4f0>  // b.plast
   1cde4:	strb	w25, [x26, #5]
   1cde8:	b	1cd78 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x430>
   1cdec:	nop
   1cdf0:	str	x1, [x0, #1672]
   1cdf4:	b	1cd28 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3e0>
   1cdf8:	cmp	w8, #0x3f
   1cdfc:	b.gt	1cef0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5a8>
   1ce00:	sxtw	x3, w8
   1ce04:	smaddl	x7, w8, w21, x20
   1ce08:	add	x0, x3, x3, lsl #1
   1ce0c:	add	w8, w8, #0x1
   1ce10:	add	x0, x3, x0, lsl #5
   1ce14:	str	w8, [x28, #2056]
   1ce18:	lsl	x0, x0, #5
   1ce1c:	add	x3, x24, x0
   1ce20:	str	x2, [x24, x7]
   1ce24:	str	x1, [x3, #8]
   1ce28:	str	d8, [x3, #3096]
   1ce2c:	strb	w22, [x3, #3104]
   1ce30:	b	1c9e4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1ce34:	nop
   1ce38:	add	x0, x22, w0, sxtw #4
   1ce3c:	ldr	x1, [x0, #8]
   1ce40:	cbz	x1, 1cde4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x49c>
   1ce44:	mov	x0, x8
   1ce48:	str	x8, [x29, #160]
   1ce4c:	blr	x1
   1ce50:	strb	w25, [x26, #5]
   1ce54:	ldr	x8, [x29, #160]
   1ce58:	b	1cd78 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x430>
   1ce5c:	nop
   1ce60:	ldr	w0, [x29, #172]
   1ce64:	add	w0, w0, #0x1
   1ce68:	str	w0, [x29, #172]
   1ce6c:	b	1c9e4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1ce70:	ldur	x1, [x21, #-20]
   1ce74:	ldr	x2, [x29, #128]
   1ce78:	ldr	x0, [x29, #152]
   1ce7c:	blr	x2
   1ce80:	tst	w0, #0xff
   1ce84:	b.eq	1ccf0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3a8>  // b.none
   1ce88:	add	x0, x24, #0x30, lsl #12
   1ce8c:	ldr	w1, [x29, #172]
   1ce90:	add	w1, w1, #0x1
   1ce94:	str	w1, [x29, #172]
   1ce98:	ldr	w0, [x0, #2056]
   1ce9c:	sub	w19, w0, #0x1
   1cea0:	cmp	w19, w28
   1cea4:	b.eq	1cec0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x578>  // b.none
   1cea8:	mov	w1, #0xc20                 	// #3104
   1ceac:	mov	x2, #0xc19                 	// #3097
   1ceb0:	sub	x0, x20, #0x10
   1ceb4:	smaddl	x1, w19, w1, x24
   1ceb8:	add	x1, x1, #0x8
   1cebc:	bl	8ef0 <memcpy@plt>
   1cec0:	add	x0, x24, #0x30, lsl #12
   1cec4:	str	w19, [x0, #2056]
   1cec8:	b	1cb2c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1e4>
   1cecc:	nop
   1ced0:	mov	x27, x9
   1ced4:	b	1cd6c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x424>
   1ced8:	mov	x3, #0x8                   	// #8
   1cedc:	add	x3, x24, x3
   1cee0:	b	1cc2c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2e4>
   1cee4:	stlr	wzr, [x24]
   1cee8:	mov	w3, #0x67                  	// #103
   1ceec:	b	1ccf8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1cef0:	stlr	wzr, [x24]
   1cef4:	mov	w3, #0x66                  	// #102
   1cef8:	b	1ccf8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1cefc:	mov	x9, x27
   1cf00:	ldr	w0, [x26]
   1cf04:	b	1ca5c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x114>
   1cf08:	str	wzr, [x29, #172]
   1cf0c:	b	1cb44 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1fc>
   1cf10:	lsr	x3, x0, #32
   1cf14:	b	1ca68 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x120>
000000000001cf18 <simpler::hbg::prg::Executor::observe(unsigned long)>:
   1cf18:	stp	x29, x30, [sp, #-112]!
   1cf1c:	mov	x29, sp
   1cf20:	stp	x21, x22, [sp, #32]
   1cf24:	add	x21, x0, #0x700
   1cf28:	stp	x23, x24, [sp, #48]
   1cf2c:	mov	x24, x1
   1cf30:	ldr	x1, [x0, #8]
   1cf34:	stp	x19, x20, [sp, #16]
   1cf38:	stp	x25, x26, [sp, #64]
   1cf3c:	stp	x27, x28, [sp, #80]
   1cf40:	mov	x28, x0
   1cf44:	ldp	w19, w2, [x21, #48]
   1cf48:	ldr	w22, [x0, #184]
   1cf4c:	ldr	w26, [x1, #44]
   1cf50:	cmp	w19, w2
   1cf54:	ldr	x0, [x21, #80]
   1cf58:	sub	w22, w22, #0x1
   1cf5c:	str	x24, [x21, #80]
   1cf60:	sub	x0, x24, x0
   1cf64:	b.ls	1d180 <simpler::hbg::prg::Executor::observe(unsigned long)+0x268>  // b.plast
   1cf68:	ldr	x2, [x21, #72]
   1cf6c:	cmp	w26, w19
   1cf70:	add	x0, x2, x0
   1cf74:	str	x0, [x21, #72]
   1cf78:	b.ls	1d188 <simpler::hbg::prg::Executor::observe(unsigned long)+0x270>  // b.plast
   1cf7c:	str	xzr, [x29, #96]
   1cf80:	str	wzr, [x29, #108]
   1cf84:	mov	w20, w19
   1cf88:	ldr	x2, [x28, #144]
   1cf8c:	lsl	x1, x20, #6
   1cf90:	add	x0, x2, x1
   1cf94:	add	x0, x0, #0x8
   1cf98:	ldar	w0, [x0]
   1cf9c:	cbz	w0, 1d088 <simpler::hbg::prg::Executor::observe(unsigned long)+0x170>
   1cfa0:	mov	w3, #0x14                  	// #20
   1cfa4:	ldr	x0, [x28, #24]
   1cfa8:	umull	x23, w19, w3
   1cfac:	add	x0, x0, x23
   1cfb0:	ldr	w5, [x0, #16]
   1cfb4:	cbz	w5, 1cfd4 <simpler::hbg::prg::Executor::observe(unsigned long)+0xbc>
   1cfb8:	ldr	x1, [x2, x1]
   1cfbc:	ldr	w2, [x29, #108]
   1cfc0:	add	w2, w2, #0x1
   1cfc4:	str	w2, [x29, #108]
   1cfc8:	ldr	x2, [x29, #96]
   1cfcc:	add	x1, x2, x1
   1cfd0:	str	x1, [x29, #96]
   1cfd4:	ldr	w1, [x21, #48]
   1cfd8:	ldr	x2, [x28, #128]
   1cfdc:	add	w1, w1, #0x1
   1cfe0:	str	w1, [x21, #48]
   1cfe4:	ldr	w2, [x2, x20, lsl #2]
   1cfe8:	cmn	w2, #0x1
   1cfec:	b.eq	1d2e0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x3c8>  // b.none
   1cff0:	lsl	x20, x20, #5
   1cff4:	b	1d00c <simpler::hbg::prg::Executor::observe(unsigned long)+0xf4>
   1cff8:	cmn	w25, #0x1
   1cffc:	b.eq	1d078 <simpler::hbg::prg::Executor::observe(unsigned long)+0x160>  // b.none
   1d000:	ldr	x0, [x28, #24]
   1d004:	mov	w2, w25
   1d008:	add	x0, x0, x23
   1d00c:	ldr	x1, [x28, #64]
   1d010:	mov	w5, w2
   1d014:	ldr	w0, [x0, #8]
   1d018:	ldr	x6, [x28, #136]
   1d01c:	cbz	x1, 1d030 <simpler::hbg::prg::Executor::observe(unsigned long)+0x118>
   1d020:	add	x1, x1, x20
   1d024:	ldr	w1, [x1, #4]
   1d028:	sub	w0, w0, w1
   1d02c:	add	w5, w0, w2
   1d030:	bfxil	x27, x19, #0, #32
   1d034:	ldr	w25, [x6, w5, uxtw #2]
   1d038:	mov	w1, w22
   1d03c:	mov	x0, x28
   1d040:	bfi	x27, x2, #32, #32
   1d044:	mov	x2, x27
   1d048:	bl	1bce0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1d04c:	tst	w0, #0xff
   1d050:	b.ne	1cff8 <simpler::hbg::prg::Executor::observe(unsigned long)+0xe0>  // b.any
   1d054:	ldp	x19, x20, [sp, #16]
   1d058:	mov	w0, #0x0                   	// #0
   1d05c:	ldp	x21, x22, [sp, #32]
   1d060:	ldp	x23, x24, [sp, #48]
   1d064:	ldp	x25, x26, [sp, #64]
   1d068:	ldp	x27, x28, [sp, #80]
   1d06c:	ldp	x29, x30, [sp], #112
   1d070:	ret
   1d074:	nop
   1d078:	ldr	w19, [x21, #48]
   1d07c:	str	x24, [x21, #88]
   1d080:	cmp	w26, w19
   1d084:	b.hi	1cf84 <simpler::hbg::prg::Executor::observe(unsigned long)+0x6c>  // b.pmore
   1d088:	ldr	x1, [x28, #8]
   1d08c:	mov	w0, #0x140                 	// #320
   1d090:	mov	x2, #0x7b0                 	// #1968
   1d094:	umaddl	x0, w22, w0, x2
   1d098:	ldrb	w1, [x1, #28]
   1d09c:	cmp	w1, #0x2
   1d0a0:	b.eq	1d1a8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x290>  // b.none
   1d0a4:	ldr	w0, [x28, x0]
   1d0a8:	cmn	w0, #0x1
   1d0ac:	b.eq	1d0c4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1ac>  // b.none
   1d0b0:	mov	w1, w22
   1d0b4:	mov	x0, x28
   1d0b8:	bl	1c1b0 <simpler::hbg::prg::Executor::software(unsigned int)>
   1d0bc:	tst	w0, #0xff
   1d0c0:	b.eq	1d054 <simpler::hbg::prg::Executor::observe(unsigned long)+0x13c>  // b.none
   1d0c4:	mov	w0, w22
   1d0c8:	add	x0, x0, x0, lsl #2
   1d0cc:	add	x0, x28, x0, lsl #6
   1d0d0:	ldr	x0, [x0, #2120]
   1d0d4:	cbnz	x0, 1d3e4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4cc>
   1d0d8:	ldp	w1, w22, [x21, #48]
   1d0dc:	mov	w20, #0x14                  	// #20
   1d0e0:	mov	w0, w22
   1d0e4:	cmp	w22, w1
   1d0e8:	b.cc	1d118 <simpler::hbg::prg::Executor::observe(unsigned long)+0x200>  // b.lo, b.ul, b.last
   1d0ec:	b	1d2b0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x398>
   1d0f0:	ldr	x0, [x28]
   1d0f4:	ldr	x0, [x0]
   1d0f8:	ldr	x0, [x0]
   1d0fc:	ldr	x0, [x0, #8]
   1d100:	add	x19, x0, w19, sxtw
   1d104:	mov	w0, #0x2                   	// #2
   1d108:	stlrb	w0, [x19]
   1d10c:	ldp	w1, w0, [x21, #48]
   1d110:	cmp	w0, w1
   1d114:	b.cs	1d28c <simpler::hbg::prg::Executor::observe(unsigned long)+0x374>  // b.hs, b.nlast
   1d118:	ldr	x1, [x28, #120]
   1d11c:	add	x0, x1, w0, uxtw
   1d120:	ldarb	w0, [x0]
   1d124:	and	w0, w0, #0xff
   1d128:	cmp	w0, #0x2
   1d12c:	b.ne	1d288 <simpler::hbg::prg::Executor::observe(unsigned long)+0x370>  // b.any
   1d130:	ldr	w19, [x21, #52]
   1d134:	ldr	x0, [x28, #24]
   1d138:	add	w1, w19, #0x1
   1d13c:	umaddl	x0, w19, w20, x0
   1d140:	ldr	w0, [x0, #16]
   1d144:	str	w1, [x21, #52]
   1d148:	cbz	w0, 1d0f0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1d8>
   1d14c:	mov	w1, w19
   1d150:	mov	x0, x28
   1d154:	bl	1acc0 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1d158:	ldrb	w2, [x0, #59]
   1d15c:	ldr	x1, [x0, #32]
   1d160:	cmp	w2, #0x2
   1d164:	b.eq	1d240 <simpler::hbg::prg::Executor::observe(unsigned long)+0x328>  // b.none
   1d168:	mov	x0, #0x4                   	// #4
   1d16c:	str	wzr, [x0]
   1d170:	mov	x0, #0x0                   	// #0
   1d174:	ldr	w0, [x0, #20]
   1d178:	brk	#0x3e8
   1d17c:	nop
   1d180:	cmp	w26, w19
   1d184:	b.hi	1d230 <simpler::hbg::prg::Executor::observe(unsigned long)+0x318>  // b.pmore
   1d188:	mov	w0, #0x140                 	// #320
   1d18c:	mov	x2, #0x7b0                 	// #1968
   1d190:	ldrb	w1, [x1, #28]
   1d194:	str	xzr, [x29, #96]
   1d198:	umaddl	x0, w22, w0, x2
   1d19c:	str	wzr, [x29, #108]
   1d1a0:	cmp	w1, #0x2
   1d1a4:	b.ne	1d0a4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x18c>  // b.any
   1d1a8:	add	x1, x28, #0x240
   1d1ac:	ldr	x6, [x28, #160]
   1d1b0:	ldr	w2, [x1]
   1d1b4:	cmn	w2, #0x1
   1d1b8:	b.eq	1d0a4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x18c>  // b.none
   1d1bc:	mov	w5, #0xffffffff            	// #-1
   1d1c0:	ldaxr	w8, [x1]
   1d1c4:	stxr	w2, w5, [x1]
   1d1c8:	cbnz	w2, 1d1c0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2a8>
   1d1cc:	cmp	w8, w5
   1d1d0:	b.eq	1d0a4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x18c>  // b.none
   1d1d4:	mov	w1, w8
   1d1d8:	mov	w7, #0x18                  	// #24
   1d1dc:	b	1d1e4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2cc>
   1d1e0:	mov	w1, w4
   1d1e4:	umaddl	x2, w1, w7, x6
   1d1e8:	ldr	w4, [x2, #8]
   1d1ec:	str	w5, [x2, #8]
   1d1f0:	mov	w5, w1
   1d1f4:	cmn	w4, #0x1
   1d1f8:	b.ne	1d1e0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2c8>  // b.any
   1d1fc:	ldr	w2, [x28, x0]
   1d200:	cmn	w2, #0x1
   1d204:	mov	w2, w22
   1d208:	add	x4, x2, x2, lsl #2
   1d20c:	add	x4, x28, x4, lsl #6
   1d210:	b.eq	1d3f4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4dc>  // b.none
   1d214:	ldr	w4, [x4, #1972]
   1d218:	umaddl	x6, w4, w7, x6
   1d21c:	str	w1, [x6, #8]
   1d220:	add	x2, x2, x2, lsl #2
   1d224:	add	x1, x28, x2, lsl #6
   1d228:	str	w8, [x1, #1972]
   1d22c:	b	1d0a4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x18c>
   1d230:	ldr	x1, [x21, #64]
   1d234:	add	x0, x1, x0
   1d238:	str	x0, [x21, #64]
   1d23c:	b	1cf7c <simpler::hbg::prg::Executor::observe(unsigned long)+0x64>
   1d240:	add	x0, x1, #0x4
   1d244:	str	wzr, [x0]
   1d248:	add	x0, x1, #0x8
   1d24c:	ldr	w2, [x1, #20]
   1d250:	str	w2, [x0]
   1d254:	ldrb	w0, [x1]
   1d258:	and	w0, w0, #0xff
   1d25c:	and	w2, w0, #0xfffffff8
   1d260:	and	w0, w0, #0xff
   1d264:	orr	w2, w2, #0x2
   1d268:	ldxrb	w4, [x1]
   1d26c:	cmp	w4, w0
   1d270:	b.ne	1d27c <simpler::hbg::prg::Executor::observe(unsigned long)+0x364>  // b.any
   1d274:	stlxrb	w3, w2, [x1]
   1d278:	cmp	w3, #0x0
   1d27c:	and	w0, w4, #0xff
   1d280:	b.eq	1d0f0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1d8>  // b.none
   1d284:	b	1d25c <simpler::hbg::prg::Executor::observe(unsigned long)+0x344>
   1d288:	ldr	w0, [x21, #52]
   1d28c:	cmp	w22, w0
   1d290:	b.eq	1d2b0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x398>  // b.none
   1d294:	ldr	w2, [x28, #188]
   1d298:	add	x1, x28, #0x140
   1d29c:	str	x24, [x21, #88]
   1d2a0:	add	w0, w0, w2
   1d2a4:	cmp	w0, w26
   1d2a8:	csel	w0, w0, w26, ls	// ls = plast
   1d2ac:	stlr	w0, [x1]
   1d2b0:	ldr	w0, [x29, #108]
   1d2b4:	cbz	w0, 1d2c0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x3a8>
   1d2b8:	ldr	w0, [x28, #192]
   1d2bc:	cbnz	w0, 1d2e8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x3d0>
   1d2c0:	mov	w0, #0x1                   	// #1
   1d2c4:	ldp	x19, x20, [sp, #16]
   1d2c8:	ldp	x21, x22, [sp, #32]
   1d2cc:	ldp	x23, x24, [sp, #48]
   1d2d0:	ldp	x25, x26, [sp, #64]
   1d2d4:	ldp	x27, x28, [sp, #80]
   1d2d8:	ldp	x29, x30, [sp], #112
   1d2dc:	ret
   1d2e0:	mov	w19, w1
   1d2e4:	b	1d07c <simpler::hbg::prg::Executor::observe(unsigned long)+0x164>
   1d2e8:	add	x5, x28, #0x184
   1d2ec:	ldrb	w1, [x5]
   1d2f0:	tst	w1, #0xff
   1d2f4:	b.ne	1d2c0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x3a8>  // b.any
   1d2f8:	add	x1, x28, #0x140
   1d2fc:	ldr	w9, [x1]
   1d300:	add	x1, x28, #0x100
   1d304:	ldr	w6, [x1]
   1d308:	ldr	w25, [x29, #108]
   1d30c:	ldp	w4, w1, [x21, #48]
   1d310:	ldr	x7, [x21, #72]
   1d314:	ldr	x3, [x29, #96]
   1d318:	sub	w1, w4, w1
   1d31c:	ldr	w2, [x28, #196]
   1d320:	cmp	w1, w2
   1d324:	udiv	x27, x3, x25
   1d328:	udiv	x25, x7, x25
   1d32c:	b.cs	1d33c <simpler::hbg::prg::Executor::observe(unsigned long)+0x424>  // b.hs, b.nlast
   1d330:	cmp	x27, x25
   1d334:	csel	x1, x27, x25, ls	// ls = plast
   1d338:	sub	x25, x25, x1
   1d33c:	ldrb	w1, [x21, #29]
   1d340:	cbz	w1, 1d3fc <simpler::hbg::prg::Executor::observe(unsigned long)+0x4e4>
   1d344:	ldr	x2, [x28, #1792]
   1d348:	ldr	x7, [x21, #8]
   1d34c:	eor	x1, x27, x2
   1d350:	and	x8, x27, x2
   1d354:	eor	x2, x25, x7
   1d358:	and	x7, x25, x7
   1d35c:	add	x1, x8, x1, lsr #1
   1d360:	add	x2, x7, x2, lsr #1
   1d364:	str	x1, [x28, #1792]
   1d368:	cmp	w4, w6
   1d36c:	mov	w7, #0x1                   	// #1
   1d370:	csel	w6, w4, w6, cs	// cs = hs, nlast
   1d374:	strb	w7, [x21, #29]
   1d378:	cmp	w9, w6
   1d37c:	strb	w7, [x21, #28]
   1d380:	ccmp	x2, x1, #0x2, hi	// hi = pmore
   1d384:	str	x2, [x21, #8]
   1d388:	b.cc	1d460 <simpler::hbg::prg::Executor::observe(unsigned long)+0x548>  // b.lo, b.ul, b.last
   1d38c:	cmp	w4, w9
   1d390:	b.cc	1d408 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4f0>  // b.lo, b.ul, b.last
   1d394:	ldr	w0, [x21, #24]
   1d398:	tbnz	w0, #31, 1d434 <simpler::hbg::prg::Executor::observe(unsigned long)+0x51c>
   1d39c:	mov	w0, #0xffffffff            	// #-1
   1d3a0:	str	w0, [x21, #24]
   1d3a4:	str	xzr, [x21, #72]
   1d3a8:	cmp	w26, w4
   1d3ac:	b.eq	1d424 <simpler::hbg::prg::Executor::observe(unsigned long)+0x50c>  // b.none
   1d3b0:	cmp	w4, w9
   1d3b4:	ldr	w0, [x21, #20]
   1d3b8:	b.cc	1d3c8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4b0>  // b.lo, b.ul, b.last
   1d3bc:	cmp	w0, #0x0
   1d3c0:	ccmp	x27, x25, #0x2, eq	// eq = none
   1d3c4:	b.ls	1d424 <simpler::hbg::prg::Executor::observe(unsigned long)+0x50c>  // b.plast
   1d3c8:	add	x3, x28, #0x180
   1d3cc:	ldr	w1, [x3]
   1d3d0:	cmp	w1, w0
   1d3d4:	b.eq	1d2c0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x3a8>  // b.none
   1d3d8:	stlr	w0, [x3]
   1d3dc:	mov	w0, #0x1                   	// #1
   1d3e0:	b	1d2c4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x3ac>
   1d3e4:	mov	w1, w22
   1d3e8:	mov	x0, x28
   1d3ec:	bl	1c670 <simpler::hbg::prg::Executor::flush(unsigned int)>
   1d3f0:	b	1d0d8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1c0>
   1d3f4:	str	w1, [x4, #1968]
   1d3f8:	b	1d220 <simpler::hbg::prg::Executor::observe(unsigned long)+0x308>
   1d3fc:	mov	x1, x27
   1d400:	mov	x2, x25
   1d404:	b	1d364 <simpler::hbg::prg::Executor::observe(unsigned long)+0x44c>
   1d408:	cmp	x2, x1
   1d40c:	b.ls	1d41c <simpler::hbg::prg::Executor::observe(unsigned long)+0x504>  // b.plast
   1d410:	sub	x1, x2, x1
   1d414:	cmp	x1, x2, lsr #2
   1d418:	b.hi	1d394 <simpler::hbg::prg::Executor::observe(unsigned long)+0x47c>  // b.pmore
   1d41c:	str	wzr, [x21, #24]
   1d420:	b	1d3a4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x48c>
   1d424:	mov	w0, #0x1                   	// #1
   1d428:	stlrb	w0, [x5]
   1d42c:	mov	w0, #0x0                   	// #0
   1d430:	b	1d3c8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4b0>
   1d434:	ldr	w0, [x21, #20]
   1d438:	mov	w1, #0xfffffffe            	// #-2
   1d43c:	str	w1, [x21, #24]
   1d440:	cbz	w0, 1d41c <simpler::hbg::prg::Executor::observe(unsigned long)+0x504>
   1d444:	ldr	w1, [x21, #16]
   1d448:	sub	w0, w0, #0x1
   1d44c:	str	wzr, [x21, #24]
   1d450:	str	w0, [x21, #20]
   1d454:	add	w0, w1, #0x1
   1d458:	str	w0, [x21, #16]
   1d45c:	b	1d3a4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x48c>
   1d460:	sub	x6, x1, x2
   1d464:	cmp	x6, x1, lsr #2
   1d468:	b.ls	1d38c <simpler::hbg::prg::Executor::observe(unsigned long)+0x474>  // b.plast
   1d46c:	ldr	w1, [x21, #24]
   1d470:	cmp	w1, #0x0
   1d474:	b.le	1d4a4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x58c>
   1d478:	mov	w2, #0x2                   	// #2
   1d47c:	ldr	w1, [x21, #20]
   1d480:	str	w2, [x21, #24]
   1d484:	cmp	w0, w1
   1d488:	b.ls	1d41c <simpler::hbg::prg::Executor::observe(unsigned long)+0x504>  // b.plast
   1d48c:	ldr	w0, [x21, #16]
   1d490:	add	w1, w1, #0x1
   1d494:	str	wzr, [x21, #24]
   1d498:	add	w0, w0, #0x1
   1d49c:	stp	w0, w1, [x21, #16]
   1d4a0:	b	1d3a4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x48c>
   1d4a4:	mov	w0, #0x1                   	// #1
   1d4a8:	str	w0, [x21, #24]
   1d4ac:	b	1d3a4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x48c>
000000000001d4b0 <simpler::hbg::prg::Executor::reconcile()>:
   1d4b0:	sub	sp, sp, #0x90
   1d4b4:	stp	x29, x30, [sp, #64]
   1d4b8:	add	x29, sp, #0x40
   1d4bc:	ldr	w5, [x0, #184]
   1d4c0:	ldr	x12, [x0, #8]
   1d4c4:	stp	x20, x21, [sp, #88]
   1d4c8:	stp	x22, x23, [sp, #104]
   1d4cc:	str	x24, [sp, #120]
   1d4d0:	cbz	w5, 1d758 <simpler::hbg::prg::Executor::reconcile()+0x2a8>
   1d4d4:	ldr	w3, [x12, #12]
   1d4d8:	cbnz	w3, 1d5e0 <simpler::hbg::prg::Executor::reconcile()+0x130>
   1d4dc:	mov	w1, #0x0                   	// #0
   1d4e0:	mov	w22, #0x0                   	// #0
   1d4e4:	mov	w21, #0x0                   	// #0
   1d4e8:	mov	w20, #0x0                   	// #0
   1d4ec:	mov	w4, #0x0                   	// #0
   1d4f0:	sub	w6, w5, #0x1
   1d4f4:	mov	w23, #0x0                   	// #0
   1d4f8:	mov	w2, w1
   1d4fc:	cmp	w1, w6
   1d500:	add	x2, x2, x2, lsl #2
   1d504:	b.eq	1d570 <simpler::hbg::prg::Executor::reconcile()+0xc0>  // b.none
   1d508:	add	x2, x0, x2, lsl #6
   1d50c:	add	w1, w1, #0x1
   1d510:	add	x13, x2, #0x800
   1d514:	cmp	w5, w1
   1d518:	ldr	w7, [x2, #2176]
   1d51c:	ldp	w11, w10, [x13, #112]
   1d520:	add	w21, w21, w7
   1d524:	ldp	w9, w8, [x13, #120]
   1d528:	add	w23, w23, w11
   1d52c:	ldr	w2, [x2, #2180]
   1d530:	add	w3, w3, w10
   1d534:	add	w4, w4, w9
   1d538:	add	w20, w20, w8
   1d53c:	add	w22, w22, w2
   1d540:	b.hi	1d4f8 <simpler::hbg::prg::Executor::reconcile()+0x48>  // b.pmore
   1d544:	ldr	w24, [x12, #152]
   1d548:	mov	w1, #0x0                   	// #0
   1d54c:	cmp	w24, w3
   1d550:	b.eq	1d5b0 <simpler::hbg::prg::Executor::reconcile()+0x100>  // b.none
   1d554:	mov	w0, w1
   1d558:	ldr	x24, [sp, #120]
   1d55c:	ldp	x20, x21, [sp, #88]
   1d560:	ldp	x22, x23, [sp, #104]
   1d564:	ldp	x29, x30, [sp, #64]
   1d568:	add	sp, sp, #0x90
   1d56c:	ret
   1d570:	mov	w1, w1
   1d574:	ldr	w24, [x12, #152]
   1d578:	add	x1, x1, x1, lsl #2
   1d57c:	add	x1, x0, x1, lsl #6
   1d580:	add	x8, x1, #0x800
   1d584:	ldr	w1, [x1, #2180]
   1d588:	ldp	w7, w6, [x8, #116]
   1d58c:	add	w22, w22, w1
   1d590:	ldp	w5, w2, [x8, #124]
   1d594:	add	w3, w3, w7
   1d598:	add	w4, w4, w6
   1d59c:	mov	w1, #0x0                   	// #0
   1d5a0:	add	w20, w20, w5
   1d5a4:	add	w21, w21, w2
   1d5a8:	cmp	w24, w3
   1d5ac:	b.ne	1d554 <simpler::hbg::prg::Executor::reconcile()+0xa4>  // b.any
   1d5b0:	str	x25, [x29, #64]
   1d5b4:	ldr	w25, [x12, #156]
   1d5b8:	cmp	w25, w4
   1d5bc:	b.eq	1d778 <simpler::hbg::prg::Executor::reconcile()+0x2c8>  // b.none
   1d5c0:	ldr	x25, [x29, #64]
   1d5c4:	mov	w0, w1
   1d5c8:	ldp	x20, x21, [sp, #88]
   1d5cc:	ldp	x22, x23, [sp, #104]
   1d5d0:	ldp	x29, x30, [sp, #64]
   1d5d4:	ldr	x24, [sp, #120]
   1d5d8:	add	sp, sp, #0x90
   1d5dc:	ret
   1d5e0:	add	x30, x0, #0x800
   1d5e4:	cmp	w3, w5
   1d5e8:	csel	w1, w3, w5, ls	// ls = plast
   1d5ec:	ldr	w22, [x0, #2180]
   1d5f0:	cmp	w1, #0x1
   1d5f4:	ldp	w3, w4, [x30, #116]
   1d5f8:	ldp	w20, w21, [x30, #124]
   1d5fc:	b.eq	1d744 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d600:	add	x24, x0, #0x900
   1d604:	ldr	w2, [x0, #2500]
   1d608:	cmp	w1, #0x2
   1d60c:	add	w22, w22, w2
   1d610:	ldp	w9, w8, [x24, #180]
   1d614:	ldp	w7, w6, [x24, #188]
   1d618:	add	w3, w3, w9
   1d61c:	add	w4, w4, w8
   1d620:	add	w20, w20, w7
   1d624:	add	w21, w21, w6
   1d628:	b.eq	1d744 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d62c:	add	x23, x0, #0xa00
   1d630:	ldr	w2, [x0, #2820]
   1d634:	cmp	w1, #0x3
   1d638:	add	w22, w22, w2
   1d63c:	ldp	w9, w8, [x23, #244]
   1d640:	ldp	w7, w6, [x23, #252]
   1d644:	add	w3, w3, w9
   1d648:	add	w4, w4, w8
   1d64c:	add	w20, w20, w7
   1d650:	add	w21, w21, w6
   1d654:	b.eq	1d744 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d658:	add	x18, x0, #0xc00
   1d65c:	ldr	w2, [x0, #3140]
   1d660:	cmp	w1, #0x4
   1d664:	add	w22, w22, w2
   1d668:	ldp	w9, w8, [x18, #52]
   1d66c:	ldp	w7, w6, [x18, #60]
   1d670:	add	w3, w3, w9
   1d674:	add	w4, w4, w8
   1d678:	add	w20, w20, w7
   1d67c:	add	w21, w21, w6
   1d680:	b.eq	1d744 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d684:	add	x17, x0, #0xd00
   1d688:	ldr	w2, [x0, #3460]
   1d68c:	cmp	w1, #0x5
   1d690:	add	w22, w22, w2
   1d694:	ldp	w9, w8, [x17, #116]
   1d698:	ldp	w7, w6, [x17, #124]
   1d69c:	add	w3, w3, w9
   1d6a0:	add	w4, w4, w8
   1d6a4:	add	w20, w20, w7
   1d6a8:	add	w21, w21, w6
   1d6ac:	b.eq	1d744 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d6b0:	add	x16, x0, #0xe00
   1d6b4:	ldr	w2, [x0, #3780]
   1d6b8:	cmp	w1, #0x6
   1d6bc:	add	w22, w22, w2
   1d6c0:	ldp	w9, w8, [x16, #180]
   1d6c4:	ldp	w7, w6, [x16, #188]
   1d6c8:	add	w3, w3, w9
   1d6cc:	add	w4, w4, w8
   1d6d0:	add	w20, w20, w7
   1d6d4:	add	w21, w21, w6
   1d6d8:	b.eq	1d744 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d6dc:	add	x15, x0, #0xf00
   1d6e0:	ldr	w2, [x0, #4100]
   1d6e4:	cmp	w1, #0x7
   1d6e8:	add	w22, w22, w2
   1d6ec:	ldp	w9, w8, [x15, #244]
   1d6f0:	ldp	w7, w6, [x15, #252]
   1d6f4:	add	w3, w3, w9
   1d6f8:	add	w4, w4, w8
   1d6fc:	add	w20, w20, w7
   1d700:	add	w21, w21, w6
   1d704:	b.eq	1d744 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d708:	mov	x14, #0x1134                	// #4404
   1d70c:	add	x2, x0, x14
   1d710:	mov	w6, #0x7                   	// #7
   1d714:	ldp	w11, w10, [x2]
   1d718:	add	w6, w6, #0x1
   1d71c:	ldp	w9, w8, [x2, #8]
   1d720:	cmp	w6, w1
   1d724:	ldr	w7, [x2, #16]
   1d728:	add	w3, w3, w11
   1d72c:	add	w4, w4, w10
   1d730:	add	w20, w20, w9
   1d734:	add	w21, w21, w8
   1d738:	add	w22, w22, w7
   1d73c:	add	x2, x2, #0x140
   1d740:	b.ne	1d714 <simpler::hbg::prg::Executor::reconcile()+0x264>  // b.any
   1d744:	cmp	w5, w1
   1d748:	b.hi	1d4f0 <simpler::hbg::prg::Executor::reconcile()+0x40>  // b.pmore
   1d74c:	mov	w23, #0x0                   	// #0
   1d750:	b	1d544 <simpler::hbg::prg::Executor::reconcile()+0x94>
   1d754:	nop
   1d758:	mov	w22, #0x0                   	// #0
   1d75c:	mov	w21, #0x0                   	// #0
   1d760:	mov	w20, #0x0                   	// #0
   1d764:	mov	w4, #0x0                   	// #0
   1d768:	mov	w3, #0x0                   	// #0
   1d76c:	mov	w23, #0x0                   	// #0
   1d770:	b	1d544 <simpler::hbg::prg::Executor::reconcile()+0x94>
   1d774:	nop
   1d778:	str	x19, [x29, #16]
   1d77c:	mov	x19, x0
   1d780:	bl	15dd8 <get_platform_phase_base>
   1d784:	add	x1, x19, #0x700
   1d788:	cbnz	x0, 1d7f8 <simpler::hbg::prg::Executor::reconcile()+0x348>
   1d78c:	ldr	w3, [x1, #16]
   1d790:	ldp	w4, w0, [x1, #52]
   1d794:	ldr	w7, [x1, #32]
   1d798:	ldr	x6, [x1, #8]
   1d79c:	ldr	x2, [x1, #64]
   1d7a0:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1d7a4:	ldr	x5, [x19, #1792]
   1d7a8:	add	x1, x1, #0x800
   1d7ac:	stp	x2, x5, [sp, #40]
   1d7b0:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1d7b4:	str	w0, [sp, #16]
   1d7b8:	mov	w5, w24
   1d7bc:	str	w3, [sp, #32]
   1d7c0:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x428>
   1d7c4:	str	x6, [sp, #56]
   1d7c8:	mov	w3, #0x151                 	// #337
   1d7cc:	str	w21, [sp]
   1d7d0:	mov	w6, w25
   1d7d4:	str	w20, [sp, #8]
   1d7d8:	add	x2, x2, #0x7ea
   1d7dc:	str	w22, [sp, #24]
   1d7e0:	add	x0, x0, #0xc38
   1d7e4:	bl	17b38 <unified_log_info>
   1d7e8:	ldr	x19, [x29, #16]
   1d7ec:	mov	w1, #0x1                   	// #1
   1d7f0:	ldr	x25, [x29, #64]
   1d7f4:	b	1d554 <simpler::hbg::prg::Executor::reconcile()+0xa4>
   1d7f8:	mov	w2, #0xffff                	// #65535
   1d7fc:	ldr	w3, [x19, #1808]
   1d800:	cmp	w23, w2
   1d804:	csel	w23, w23, w2, ls	// ls = plast
   1d808:	cmp	w20, w2
   1d80c:	csel	w4, w20, w2, ls	// ls = plast
   1d810:	cmp	w3, w2
   1d814:	csel	w2, w3, w2, ls	// ls = plast
   1d818:	strh	w23, [x0, #10]
   1d81c:	strh	w4, [x0, #12]
   1d820:	strh	w2, [x0, #14]
   1d824:	b	1d790 <simpler::hbg::prg::Executor::reconcile()+0x2e0>
000000000001d828 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)>:
   1d828:	stp	x29, x30, [sp, #-96]!
   1d82c:	mov	x29, sp
   1d830:	stp	x19, x20, [sp, #16]
   1d834:	mov	x19, x0
   1d838:	stp	x21, x22, [sp, #32]
   1d83c:	mov	x22, x1
   1d840:	stp	x23, x24, [sp, #48]
   1d844:	mov	w23, w2
   1d848:	str	x25, [sp, #64]
   1d84c:	bl	1a650 <simpler::hbg::prg::Executor::reader() const>
   1d850:	stp	x0, x1, [x29, #80]
   1d854:	bl	d860 <get_scheduler_timeout_ms>
   1d858:	cmp	w0, #0x0
   1d85c:	b.le	1da40 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x218>
   1d860:	mov	w24, #0xf080                	// #61568
   1d864:	mov	x1, #0xf7cf                	// #63439
   1d868:	movk	w24, #0x2fa, lsl #16
   1d86c:	movk	x1, #0xe353, lsl #16
   1d870:	movk	x1, #0x9ba5, lsl #32
   1d874:	smull	x24, w0, w24
   1d878:	movk	x1, #0x20c4, lsl #48
   1d87c:	lsr	x24, x24, #3
   1d880:	umulh	x24, x24, x1
   1d884:	lsr	x24, x24, #4
   1d888:	add	x21, x19, #0x700
   1d88c:	add	x25, x29, #0x50
   1d890:	bl	bb90 <get_sys_cnt_aicpu()>
   1d894:	stp	x0, x0, [x21, #80]
   1d898:	ldr	x0, [x19]
   1d89c:	b	1d8d4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0xac>
   1d8a0:	ldr	w0, [x0, #44]
   1d8a4:	ldr	w1, [x21, #52]
   1d8a8:	str	x20, [x21, #88]
   1d8ac:	cmp	w1, w0
   1d8b0:	b.eq	1d9f8 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1d0>  // b.none
   1d8b4:	ldr	x0, [x19]
   1d8b8:	ldr	x1, [x0]
   1d8bc:	ldr	x1, [x1]
   1d8c0:	add	x1, x1, #0x44
   1d8c4:	ldar	w1, [x1]
   1d8c8:	cbnz	w1, 1da68 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x240>
   1d8cc:	ldrb	w1, [x21, #36]
   1d8d0:	cbz	w1, 1da28 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x200>
   1d8d4:	add	x0, x0, #0x5f, lsl #12
   1d8d8:	add	x0, x0, #0xdcc
   1d8dc:	ldarb	w0, [x0]
   1d8e0:	tst	w0, #0xff
   1d8e4:	b.ne	1da08 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e0>  // b.any
   1d8e8:	bl	bb90 <get_sys_cnt_aicpu()>
   1d8ec:	mov	x20, x0
   1d8f0:	mov	w2, w23
   1d8f4:	mov	x1, x22
   1d8f8:	mov	x0, x19
   1d8fc:	bl	1c948 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)>
   1d900:	tst	w0, #0xff
   1d904:	b.eq	1da4c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x224>  // b.none
   1d908:	mov	x1, x20
   1d90c:	mov	x0, x19
   1d910:	bl	1cf18 <simpler::hbg::prg::Executor::observe(unsigned long)>
   1d914:	tst	w0, #0xff
   1d918:	b.eq	1da4c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x224>  // b.none
   1d91c:	mov	x0, x19
   1d920:	bl	1c760 <simpler::hbg::prg::Executor::advance()>
   1d924:	tst	w0, #0xff
   1d928:	ldr	x0, [x19, #8]
   1d92c:	b.ne	1d8a0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x78>  // b.any
   1d930:	ldr	w0, [x0, #44]
   1d934:	ldr	w5, [x21, #52]
   1d938:	cmp	w5, w0
   1d93c:	b.eq	1d998 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x170>  // b.none
   1d940:	ldr	x0, [x21, #88]
   1d944:	sub	x20, x20, x0
   1d948:	cmp	x20, x24
   1d94c:	b.ls	1d8b4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x8c>  // b.plast
   1d950:	ldrb	w6, [x21, #36]
   1d954:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x428>
   1d958:	ldr	w4, [x21, #48]
   1d95c:	add	x0, x0, #0xc38
   1d960:	mov	w3, #0x16e                 	// #366
   1d964:	add	x0, x0, #0x10
   1d968:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1d96c:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2610>
   1d970:	add	x2, x2, #0x7ea
   1d974:	add	x1, x1, #0x8b0
   1d978:	bl	17940 <unified_log_error>
   1d97c:	ldr	x0, [x19]
   1d980:	mov	w3, #0x64                  	// #100
   1d984:	mov	w2, w23
   1d988:	mov	x1, x22
   1d98c:	bl	a190 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1d990:	mov	w0, #0xffffffff            	// #-1
   1d994:	b	1da0c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e4>
   1d998:	ldrb	w0, [x21, #36]
   1d99c:	cbnz	w0, 1d940 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x118>
   1d9a0:	mov	x0, x19
   1d9a4:	bl	1d4b0 <simpler::hbg::prg::Executor::reconcile()>
   1d9a8:	tst	w0, #0xff
   1d9ac:	ldr	x0, [x19]
   1d9b0:	b.eq	1da68 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x240>  // b.none
   1d9b4:	add	x0, x0, #0x5f, lsl #12
   1d9b8:	ldr	w1, [x21, #52]
   1d9bc:	add	x0, x0, #0xdc4
   1d9c0:	str	w1, [x0]
   1d9c4:	ldr	x0, [x19]
   1d9c8:	mov	w1, #0x1                   	// #1
   1d9cc:	add	x0, x0, #0x5f, lsl #12
   1d9d0:	add	x0, x0, #0xdcc
   1d9d4:	stlrb	w1, [x0]
   1d9d8:	ldr	w0, [x21, #52]
   1d9dc:	ldp	x19, x20, [sp, #16]
   1d9e0:	ldp	x21, x22, [sp, #32]
   1d9e4:	ldp	x23, x24, [sp, #48]
   1d9e8:	ldr	x25, [sp, #64]
   1d9ec:	ldp	x29, x30, [sp], #96
   1d9f0:	ret
   1d9f4:	nop
   1d9f8:	ldrb	w0, [x21, #36]
   1d9fc:	cbnz	w0, 1d8b4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x8c>
   1da00:	b	1d9a0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x178>
   1da04:	nop
   1da08:	mov	w0, #0xffffffff            	// #-1
   1da0c:	ldp	x19, x20, [sp, #16]
   1da10:	ldp	x21, x22, [sp, #32]
   1da14:	ldp	x23, x24, [sp, #48]
   1da18:	ldr	x25, [sp, #64]
   1da1c:	ldp	x29, x30, [sp], #96
   1da20:	ret
   1da24:	nop
   1da28:	mov	w3, w23
   1da2c:	mov	x2, x25
   1da30:	mov	x1, x22
   1da34:	mov	x0, x19
   1da38:	bl	1ad88 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1da3c:	b	1d898 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x70>
   1da40:	mov	x24, #0xca00                	// #51712
   1da44:	movk	x24, #0x3b9a, lsl #16
   1da48:	b	1d888 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x60>
   1da4c:	ldr	x0, [x19]
   1da50:	mov	w3, #0x65                  	// #101
   1da54:	mov	w2, w23
   1da58:	mov	x1, x22
   1da5c:	bl	a190 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1da60:	mov	w0, #0xffffffff            	// #-1
   1da64:	b	1da0c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e4>
   1da68:	mov	w3, #0x5                   	// #5
   1da6c:	mov	w2, w23
   1da70:	mov	x1, x22
   1da74:	bl	a190 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1da78:	mov	w0, #0xffffffff            	// #-1
   1da7c:	b	1da0c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e4>
000000000001efc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)>:
   1efc8:	mov	x16, #0x13d0                	// #5072
   1efcc:	sub	sp, sp, x16
   1efd0:	stp	x29, x30, [sp, #16]
   1efd4:	add	x29, sp, #0x10
   1efd8:	stp	x19, x20, [sp, #32]
   1efdc:	mov	x20, x0
   1efe0:	stp	x21, x22, [sp, #48]
   1efe4:	mov	w21, #0x180                 	// #384
   1efe8:	stp	x25, x26, [sp, #80]
   1efec:	mov	w19, #0x140                 	// #320
   1eff0:	str	w2, [x29, #316]
   1eff4:	stp	x23, x24, [sp, #64]
   1eff8:	stp	x27, x28, [sp, #96]
   1effc:	str	x1, [x29, #120]
   1f000:	bl	1a650 <simpler::hbg::prg::Executor::reader() const>
   1f004:	ldr	w2, [x29, #316]
   1f008:	add	x4, x29, #0x200
   1f00c:	ldr	x25, [x20]
   1f010:	stp	xzr, xzr, [x29, #384]
   1f014:	stp	x0, x1, [x4, #-168]
   1f018:	mov	x0, #0x1240                	// #4672
   1f01c:	umull	x21, w2, w21
   1f020:	mov	w22, w2
   1f024:	umull	x19, w2, w19
   1f028:	stp	xzr, xzr, [x29, #400]
   1f02c:	add	x1, x21, x0
   1f030:	str	wzr, [x29, #336]
   1f034:	ldp	x3, x0, [x20, #152]
   1f038:	str	x0, [x29, #280]
   1f03c:	add	x1, x25, x1
   1f040:	str	x1, [x29, #216]
   1f044:	add	x0, x3, x22, lsl #6
   1f048:	str	x0, [x29, #104]
   1f04c:	add	x0, x19, #0x780
   1f050:	add	x0, x20, x0
   1f054:	str	x0, [x29, #272]
   1f058:	bl	18100 <is_pmu_enabled>
   1f05c:	and	w0, w0, #0xff
   1f060:	add	x5, x19, #0x790
   1f064:	add	x4, x19, #0x7a8
   1f068:	stp	w0, wzr, [x29, #128]
   1f06c:	add	x0, x20, x5
   1f070:	add	x3, x19, #0x798
   1f074:	str	x0, [x29, #232]
   1f078:	add	x0, x20, x4
   1f07c:	add	x2, x19, #0x788
   1f080:	str	x0, [x29, #192]
   1f084:	add	x0, x20, x3
   1f088:	add	x19, x19, #0x7a0
   1f08c:	str	x0, [x29, #176]
   1f090:	add	x0, x20, x2
   1f094:	str	x0, [x29, #224]
   1f098:	add	x0, x20, x19
   1f09c:	add	x1, x22, x22, lsl #2
   1f0a0:	str	x0, [x29, #184]
   1f0a4:	add	x0, x25, x21
   1f0a8:	str	x0, [x29, #152]
   1f0ac:	add	x0, x20, x1, lsl #6
   1f0b0:	str	x0, [x29, #248]
   1f0b4:	add	x0, x29, #0x1c0
   1f0b8:	mov	x1, x0
   1f0bc:	str	wzr, [x29, #116]
   1f0c0:	add	x0, x29, #0x13c
   1f0c4:	stp	wzr, wzr, [x29, #160]
   1f0c8:	stp	x26, x23, [x29, #200]
   1f0cc:	str	x24, [x29, #240]
   1f0d0:	str	x1, [x29, #304]
   1f0d4:	str	x1, [x29, #360]
   1f0d8:	str	x0, [x29, #376]
   1f0dc:	ldr	x0, [x20]
   1f0e0:	add	x1, x0, #0x5f, lsl #12
   1f0e4:	add	x1, x1, #0xdcc
   1f0e8:	ldarb	w1, [x1]
   1f0ec:	tst	w1, #0xff
   1f0f0:	b.ne	1ffa4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfdc>  // b.any
   1f0f4:	ldr	x3, [x29, #216]
   1f0f8:	strb	wzr, [x29, #335]
   1f0fc:	ldp	x1, x2, [x3, #16]
   1f100:	ldr	x4, [x3, #32]
   1f104:	orr	x4, x1, x4
   1f108:	mov	x1, x3
   1f10c:	ldr	x3, [x3, #40]
   1f110:	orr	x3, x2, x3
   1f114:	ldp	x1, x2, [x1, #48]
   1f118:	bic	x1, x4, x1
   1f11c:	bic	x2, x3, x2
   1f120:	orr	x1, x1, x2
   1f124:	cbz	x1, 1f18c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c4>
   1f128:	ldr	w3, [x29, #160]
   1f12c:	mov	x6, #0x0                   	// #0
   1f130:	ldr	x2, [x29, #120]
   1f134:	mov	x7, #0x0                   	// #0
   1f138:	str	wzr, [x29, #340]
   1f13c:	ldr	w1, [x29, #316]
   1f140:	add	x2, x2, #0x140
   1f144:	cbz	w3, 1f14c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x184>
   1f148:	ldp	x6, x7, [x29, #384]
   1f14c:	add	x5, x29, #0x14f
   1f150:	add	x4, x29, #0x150
   1f154:	add	x3, x29, #0x154
   1f158:	bl	27768 <SchedulerContext::check_running_cores_for_completion(int, Handshake*, int&, int&, bool&, CoreTracker::BitStates)>
   1f15c:	ldr	x0, [x20]
   1f160:	add	x0, x0, #0x5f, lsl #12
   1f164:	add	x0, x0, #0xdcc
   1f168:	ldarb	w0, [x0]
   1f16c:	tst	w0, #0xff
   1f170:	b.ne	1ffa4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfdc>  // b.any
   1f174:	ldr	x0, [x29, #248]
   1f178:	ldr	x0, [x0, #2120]
   1f17c:	cbz	x0, 1f18c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c4>
   1f180:	ldr	w1, [x29, #316]
   1f184:	mov	x0, x20
   1f188:	bl	1c670 <simpler::hbg::prg::Executor::flush(unsigned int)>
   1f18c:	add	x0, x20, #0x1c0
   1f190:	ldar	w0, [x0]
   1f194:	ldr	w1, [x29, #164]
   1f198:	str	w0, [x29, #312]
   1f19c:	cmp	w0, w1
   1f1a0:	b.eq	1f3c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3f8>  // b.none
   1f1a4:	ldr	x2, [x20, #8]
   1f1a8:	mov	w1, #0x2c                  	// #44
   1f1ac:	ldr	w0, [x20, #464]
   1f1b0:	ldr	w22, [x29, #316]
   1f1b4:	ldr	x4, [x20, #32]
   1f1b8:	ldr	w5, [x2, #12]
   1f1bc:	mov	w8, w22
   1f1c0:	ldr	x2, [x20, #64]
   1f1c4:	umull	x1, w0, w1
   1f1c8:	ldr	w6, [x20, #460]
   1f1cc:	add	x3, x4, x1
   1f1d0:	cbz	x2, 1f1e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x218>
   1f1d4:	ldr	w7, [x3, #28]
   1f1d8:	cmp	w7, #0x1
   1f1dc:	b.eq	218dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2914>  // b.none
   1f1e0:	ldr	x2, [x29, #168]
   1f1e4:	madd	w0, w0, w5, w8
   1f1e8:	ldr	w1, [x4, x1]
   1f1ec:	bfxil	x2, x6, #0, #32
   1f1f0:	str	x2, [x29, #168]
   1f1f4:	ldr	w2, [x3, #12]
   1f1f8:	ldr	x3, [x20, #56]
   1f1fc:	add	x0, x3, x0, lsl #4
   1f200:	str	x0, [x29, #296]
   1f204:	cbnz	w2, 1f210 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x248>
   1f208:	ldr	x0, [x20, #48]
   1f20c:	ldr	w1, [x0, w1, uxtw #2]
   1f210:	ldr	x0, [x29, #168]
   1f214:	bfi	x0, x1, #32, #32
   1f218:	mov	x1, x0
   1f21c:	mov	x0, x20
   1f220:	str	x1, [x29, #168]
   1f224:	bl	1ace0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f228:	ldr	w1, [x29, #132]
   1f22c:	mov	x19, x0
   1f230:	ldr	w0, [x29, #312]
   1f234:	cmp	w0, w1
   1f238:	b.eq	214c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24f8>  // b.none
   1f23c:	ldrb	w24, [x19, #56]
   1f240:	cbz	w24, 219f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a28>
   1f244:	mov	w0, w24
   1f248:	fmov	d0, x0
   1f24c:	ldr	x0, [x29, #296]
   1f250:	and	w21, w24, #0x1
   1f254:	cnt	v0.8b, v0.8b
   1f258:	and	w26, w24, #0x4
   1f25c:	and	w24, w24, #0x2
   1f260:	ldr	w2, [x0, #12]
   1f264:	ldr	x0, [x29, #216]
   1f268:	addv	b0, v0.8b
   1f26c:	ldp	x6, x5, [x0, #16]
   1f270:	umov	w22, v0.b[0]
   1f274:	cmp	w22, #0x1
   1f278:	b.eq	2168c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26c4>  // b.none
   1f27c:	orr	x0, x6, x5
   1f280:	mov	x1, #0x0                   	// #0
   1f284:	cbz	x0, 1f3ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   1f288:	cbnz	w26, 21d54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d8c>
   1f28c:	cbz	w24, 21ec0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ef8>
   1f290:	cbnz	w21, 22748 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3780>
   1f294:	ldr	x11, [x29, #216]
   1f298:	mov	x13, x6
   1f29c:	mov	x15, x5
   1f2a0:	mov	x0, #0x0                   	// #0
   1f2a4:	mov	x1, #0x0                   	// #0
   1f2a8:	mov	x14, #0x1                   	// #1
   1f2ac:	rbit	x3, x15
   1f2b0:	rbit	x4, x13
   1f2b4:	clz	x3, x3
   1f2b8:	cmp	x13, #0x0
   1f2bc:	clz	x4, x4
   1f2c0:	add	w3, w3, #0x40
   1f2c4:	csel	w3, w3, w4, eq	// eq = none
   1f2c8:	subs	x7, x13, #0x1
   1f2cc:	sub	w9, w3, #0x3f
   1f2d0:	sbc	x10, x15, xzr
   1f2d4:	add	w4, w3, #0x1
   1f2d8:	cmp	w9, #0x0
   1f2dc:	lsl	x8, x14, x9
   1f2e0:	csel	x8, x8, xzr, ge	// ge = tcont
   1f2e4:	fmov	d0, x8
   1f2e8:	and	x7, x13, x7
   1f2ec:	and	x10, x15, x10
   1f2f0:	lsl	x4, x14, x4
   1f2f4:	csel	x4, xzr, x4, ge	// ge = tcont
   1f2f8:	cnt	v0.8b, v0.8b
   1f2fc:	mov	x13, x7
   1f300:	mov	x15, x10
   1f304:	orr	x9, x4, x8
   1f308:	cbz	x9, 1f39c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3d4>
   1f30c:	ldp	x9, x12, [x11, #64]
   1f310:	fmov	d1, x4
   1f314:	addv	b0, v0.8b
   1f318:	and	x9, x9, x4
   1f31c:	and	x12, x12, x8
   1f320:	cnt	v2.8b, v1.8b
   1f324:	orr	x9, x9, x12
   1f328:	cbnz	x9, 1f39c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3d4>
   1f32c:	ldp	x9, x12, [x11, #48]
   1f330:	addv	b2, v2.8b
   1f334:	and	x12, x12, x8
   1f338:	and	x8, x9, x4
   1f33c:	umov	w4, v0.b[0]
   1f340:	fmov	d0, x12
   1f344:	cnt	v1.8b, v0.8b
   1f348:	fmov	d0, x8
   1f34c:	umov	w8, v2.b[0]
   1f350:	cnt	v0.8b, v0.8b
   1f354:	and	x4, x4, #0xff
   1f358:	addv	b1, v1.8b
   1f35c:	add	w8, w4, w8, uxtb
   1f360:	addv	b0, v0.8b
   1f364:	umov	w9, v1.b[0]
   1f368:	umov	w4, v0.b[0]
   1f36c:	and	x9, x9, #0xff
   1f370:	add	w4, w9, w4, uxtb
   1f374:	cmp	w8, w4
   1f378:	b.ne	1f39c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3d4>  // b.any
   1f37c:	sub	w8, w3, #0x40
   1f380:	lsl	x3, x14, x3
   1f384:	cmp	w8, #0x0
   1f388:	lsl	x4, x14, x8
   1f38c:	csel	x3, xzr, x3, ge	// ge = tcont
   1f390:	csel	x4, x4, xzr, ge	// ge = tcont
   1f394:	orr	x0, x0, x3
   1f398:	orr	x1, x1, x4
   1f39c:	orr	x7, x7, x10
   1f3a0:	cbnz	x7, 1f2ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e4>
   1f3a4:	bic	x6, x6, x0
   1f3a8:	bic	x5, x5, x1
   1f3ac:	mov	w22, #0x2                   	// #2
   1f3b0:	b	216c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26fc>
   1f3b4:	ldr	w0, [x29, #312]
   1f3b8:	str	w0, [x29, #132]
   1f3bc:	str	wzr, [x29, #160]
   1f3c0:	ldr	x0, [x29, #272]
   1f3c4:	ldr	w0, [x0, #40]
   1f3c8:	cmn	w0, #0x1
   1f3cc:	b.eq	21600 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2638>  // b.none
   1f3d0:	ldr	x0, [x29, #272]
   1f3d4:	ldr	w0, [x0, #16]
   1f3d8:	cmn	w0, #0x1
   1f3dc:	b.eq	213e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2418>  // b.none
   1f3e0:	ldr	x1, [x29, #232]
   1f3e4:	mov	w25, #0x0                   	// #0
   1f3e8:	str	x1, [x29, #256]
   1f3ec:	mov	x26, x20
   1f3f0:	ldr	x27, [x29, #216]
   1f3f4:	cmn	w0, #0x1
   1f3f8:	ldr	x28, [x29, #240]
   1f3fc:	b.eq	1f878 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8b0>  // b.none
   1f400:	ldr	x0, [x29, #256]
   1f404:	ldr	x2, [x26, #8]
   1f408:	ldr	x3, [x26, #64]
   1f40c:	ldr	w5, [x29, #316]
   1f410:	ldr	w1, [x0]
   1f414:	mov	w0, #0x18                  	// #24
   1f418:	ldr	w4, [x2, #12]
   1f41c:	ldr	x2, [x29, #280]
   1f420:	str	w5, [x29, #288]
   1f424:	umull	x1, w1, w0
   1f428:	mov	w0, #0x2c                  	// #44
   1f42c:	add	x23, x2, x1
   1f430:	ldr	w1, [x2, x1]
   1f434:	ldr	w22, [x23, #4]
   1f438:	ldr	x2, [x26, #32]
   1f43c:	str	w1, [x29, #296]
   1f440:	mov	w1, w5
   1f444:	umull	x0, w22, w0
   1f448:	add	x20, x2, x0
   1f44c:	cbz	x3, 1f460 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x498>
   1f450:	ldr	w1, [x20, #28]
   1f454:	cmp	w1, #0x1
   1f458:	mov	w1, w5
   1f45c:	b.eq	20100 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1138>  // b.none
   1f460:	madd	w22, w22, w4, w1
   1f464:	ldr	w3, [x2, x0]
   1f468:	ldr	x1, [x29, #296]
   1f46c:	ldr	x0, [x29, #264]
   1f470:	bfxil	x0, x1, #0, #32
   1f474:	ldr	x1, [x26, #56]
   1f478:	str	x0, [x29, #264]
   1f47c:	ldr	w0, [x20, #12]
   1f480:	add	x22, x1, x22, lsl #4
   1f484:	ldr	x1, [x23, #16]
   1f488:	rbit	x1, x1
   1f48c:	clz	x1, x1
   1f490:	cbnz	w0, 1ffb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfe8>
   1f494:	add	w0, w3, w1
   1f498:	ldr	x1, [x26, #48]
   1f49c:	ldr	w0, [x1, x0, lsl #2]
   1f4a0:	ldr	x1, [x29, #264]
   1f4a4:	bfi	x1, x0, #32, #32
   1f4a8:	mov	x0, x26
   1f4ac:	str	x1, [x29, #264]
   1f4b0:	bl	1ace0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f4b4:	ldrb	w2, [x0, #56]
   1f4b8:	ldp	x0, x1, [x27, #16]
   1f4bc:	ldp	x12, x13, [x29, #384]
   1f4c0:	orr	x3, x0, x1
   1f4c4:	cbz	x3, 200e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1118>
   1f4c8:	and	w8, w2, #0x1
   1f4cc:	and	w9, w2, #0x2
   1f4d0:	and	w10, w2, #0x4
   1f4d4:	tbz	w2, #2, 1ffd0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1008>
   1f4d8:	cbz	w9, 20168 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11a0>
   1f4dc:	cbnz	w8, 205e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1618>
   1f4e0:	mov	x19, #0x0                   	// #0
   1f4e4:	mov	x21, #0x0                   	// #0
   1f4e8:	mov	x15, #0x1                   	// #1
   1f4ec:	rbit	x2, x1
   1f4f0:	rbit	x3, x0
   1f4f4:	clz	x2, x2
   1f4f8:	cmp	x0, #0x0
   1f4fc:	clz	x3, x3
   1f500:	add	w2, w2, #0x40
   1f504:	csel	w2, w2, w3, eq	// eq = none
   1f508:	subs	x3, x0, #0x1
   1f50c:	sub	w6, w2, #0x3f
   1f510:	add	w5, w2, #0x1
   1f514:	sbc	x14, x1, xzr
   1f518:	sub	w11, w2, #0x3e
   1f51c:	cmp	w6, #0x0
   1f520:	add	w4, w2, #0x2
   1f524:	lsl	x7, x15, x6
   1f528:	csel	x7, x7, xzr, ge	// ge = tcont
   1f52c:	lsl	x5, x15, x5
   1f530:	csel	x5, xzr, x5, ge	// ge = tcont
   1f534:	cmp	w11, #0x0
   1f538:	lsl	x6, x15, x11
   1f53c:	lsl	x4, x15, x4
   1f540:	csel	x6, x6, xzr, ge	// ge = tcont
   1f544:	csel	x4, xzr, x4, ge	// ge = tcont
   1f548:	orr	x6, x7, x6
   1f54c:	orr	x4, x5, x4
   1f550:	fmov	d1, x6
   1f554:	fmov	d0, x4
   1f558:	and	x3, x0, x3
   1f55c:	and	x4, x1, x14
   1f560:	mov	x0, x3
   1f564:	orr	v4.8b, v0.8b, v1.8b
   1f568:	cnt	v2.8b, v1.8b
   1f56c:	mov	x1, x4
   1f570:	cnt	v3.8b, v0.8b
   1f574:	fmov	x5, d4
   1f578:	cbz	x5, 1f608 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x640>
   1f57c:	fmov	x7, d0
   1f580:	addv	b2, v2.8b
   1f584:	ldp	x5, x6, [x27, #64]
   1f588:	addv	b3, v3.8b
   1f58c:	and	x5, x5, x7
   1f590:	fmov	x7, d1
   1f594:	and	x6, x6, x7
   1f598:	orr	x5, x5, x6
   1f59c:	cbnz	x5, 1f608 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x640>
   1f5a0:	ldr	d4, [x27, #56]
   1f5a4:	umov	w6, v2.b[0]
   1f5a8:	umov	w5, v3.b[0]
   1f5ac:	and	v1.8b, v4.8b, v1.8b
   1f5b0:	ldr	d4, [x27, #48]
   1f5b4:	and	x6, x6, #0xff
   1f5b8:	add	w5, w6, w5, uxtb
   1f5bc:	and	v0.8b, v4.8b, v0.8b
   1f5c0:	cnt	v1.8b, v1.8b
   1f5c4:	cnt	v0.8b, v0.8b
   1f5c8:	addv	b1, v1.8b
   1f5cc:	addv	b0, v0.8b
   1f5d0:	umov	w7, v1.b[0]
   1f5d4:	umov	w6, v0.b[0]
   1f5d8:	and	x7, x7, #0xff
   1f5dc:	add	w6, w7, w6, uxtb
   1f5e0:	cmp	w5, w6
   1f5e4:	b.ne	1f608 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x640>  // b.any
   1f5e8:	sub	w6, w2, #0x40
   1f5ec:	lsl	x2, x15, x2
   1f5f0:	cmp	w6, #0x0
   1f5f4:	lsl	x5, x15, x6
   1f5f8:	csel	x2, xzr, x2, ge	// ge = tcont
   1f5fc:	csel	x5, x5, xzr, ge	// ge = tcont
   1f600:	orr	x19, x19, x2
   1f604:	orr	x21, x21, x5
   1f608:	orr	x3, x3, x4
   1f60c:	cbnz	x3, 1f4ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x524>
   1f610:	orr	x1, x12, x13
   1f614:	ldr	x0, [x23, #16]
   1f618:	cbz	x1, 1f6e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x720>
   1f61c:	orr	x1, x19, x21
   1f620:	cbz	x1, 1f824 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   1f624:	cbz	w10, 20138 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1170>
   1f628:	cbz	w9, 20388 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13c0>
   1f62c:	cbnz	w8, 20ad8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b10>
   1f630:	mov	x14, x19
   1f634:	mov	x16, x21
   1f638:	mov	x15, #0x1                   	// #1
   1f63c:	rbit	x2, x16
   1f640:	rbit	x1, x14
   1f644:	clz	x2, x2
   1f648:	cmp	x14, #0x0
   1f64c:	clz	x1, x1
   1f650:	add	w2, w2, #0x40
   1f654:	csel	w2, w2, w1, eq	// eq = none
   1f658:	subs	x3, x14, #0x1
   1f65c:	sub	w5, w2, #0x3f
   1f660:	add	w1, w2, #0x1
   1f664:	sbc	x6, x16, xzr
   1f668:	sub	w9, w2, #0x3e
   1f66c:	cmp	w5, #0x0
   1f670:	lsl	x4, x15, x5
   1f674:	add	w5, w2, #0x2
   1f678:	csel	x4, x4, xzr, ge	// ge = tcont
   1f67c:	lsl	x1, x15, x1
   1f680:	csel	x1, xzr, x1, ge	// ge = tcont
   1f684:	cmp	w9, #0x0
   1f688:	lsl	x7, x15, x9
   1f68c:	lsl	x5, x15, x5
   1f690:	csel	x7, x7, xzr, ge	// ge = tcont
   1f694:	csel	x5, xzr, x5, ge	// ge = tcont
   1f698:	sub	w8, w2, #0x40
   1f69c:	orr	x1, x1, x5
   1f6a0:	orr	x4, x4, x7
   1f6a4:	cmp	w8, #0x0
   1f6a8:	and	x3, x14, x3
   1f6ac:	and	x5, x16, x6
   1f6b0:	and	x1, x1, x12
   1f6b4:	and	x4, x4, x13
   1f6b8:	lsl	x10, x15, x8
   1f6bc:	lsl	x2, x15, x2
   1f6c0:	csel	x10, x10, xzr, ge	// ge = tcont
   1f6c4:	csel	x2, xzr, x2, ge	// ge = tcont
   1f6c8:	mov	x14, x3
   1f6cc:	mov	x16, x5
   1f6d0:	orr	x1, x1, x4
   1f6d4:	cbz	x1, 1f6e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x718>
   1f6d8:	bic	x19, x19, x2
   1f6dc:	bic	x21, x21, x10
   1f6e0:	orr	x3, x3, x5
   1f6e4:	cbnz	x3, 1f63c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x674>
   1f6e8:	orr	x1, x19, x21
   1f6ec:	cbz	x1, 1f824 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   1f6f0:	cbz	x0, 1f828 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x860>
   1f6f4:	mov	x1, x28
   1f6f8:	str	x27, [x29, #240]
   1f6fc:	mov	x28, x23
   1f700:	mov	x27, x20
   1f704:	mov	x23, x1
   1f708:	mov	x20, x21
   1f70c:	b	1f7c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7f8>
   1f710:	ldr	x0, [x26, #48]
   1f714:	ldr	w1, [x0, x2, lsl #2]
   1f718:	bfi	x23, x1, #32, #32
   1f71c:	mov	x0, x26
   1f720:	mov	x1, x23
   1f724:	bl	1ace0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f728:	rbit	x2, x20
   1f72c:	rbit	x1, x19
   1f730:	clz	x2, x2
   1f734:	cmp	x19, #0x0
   1f738:	clz	x1, x1
   1f73c:	add	w2, w2, #0x40
   1f740:	csel	w2, w2, w1, eq	// eq = none
   1f744:	ldr	w6, [x22, #8]
   1f748:	ldr	w1, [x28, #12]
   1f74c:	subs	x24, x19, #0x1
   1f750:	ldr	x11, [x26]
   1f754:	sbc	x10, x20, xzr
   1f758:	add	w6, w6, w1
   1f75c:	ldr	w1, [x29, #288]
   1f760:	mov	x3, x0
   1f764:	strb	wzr, [sp]
   1f768:	ldr	x0, [x29, #304]
   1f76c:	sbfiz	x7, x25, #5, #32
   1f770:	and	x21, x20, x10
   1f774:	mov	w5, #0x0                   	// #0
   1f778:	add	x7, x0, x7
   1f77c:	mov	w4, #0x2                   	// #2
   1f780:	mov	x0, x11
   1f784:	bl	2ad10 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1f788:	ldr	w1, [x28, #12]
   1f78c:	and	x24, x19, x24
   1f790:	ldr	w2, [x22, #12]
   1f794:	mov	x19, x24
   1f798:	add	w1, w1, #0x1
   1f79c:	str	w1, [x28, #12]
   1f7a0:	mov	x20, x21
   1f7a4:	add	w25, w25, w0
   1f7a8:	cmp	w1, w2
   1f7ac:	b.eq	1f800 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x838>  // b.none
   1f7b0:	ldr	x0, [x28, #16]
   1f7b4:	orr	x24, x24, x21
   1f7b8:	cbz	x24, 1f81c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x854>
   1f7bc:	cbz	x0, 200f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1128>
   1f7c0:	ldr	w1, [x27, #12]
   1f7c4:	rbit	x0, x0
   1f7c8:	ldr	x2, [x29, #296]
   1f7cc:	clz	x0, x0
   1f7d0:	ldr	w4, [x27]
   1f7d4:	bfxil	x23, x2, #0, #32
   1f7d8:	add	w2, w4, w0
   1f7dc:	cbz	w1, 1f710 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x748>
   1f7e0:	udiv	w2, w0, w1
   1f7e4:	ldp	w5, w6, [x27, #4]
   1f7e8:	msub	w0, w2, w1, w0
   1f7ec:	mul	w0, w0, w6
   1f7f0:	madd	w0, w2, w5, w0
   1f7f4:	add	w1, w0, w4
   1f7f8:	b	1f718 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x750>
   1f7fc:	nop
   1f800:	ldr	x1, [x28, #16]
   1f804:	orr	x24, x24, x21
   1f808:	str	wzr, [x28, #12]
   1f80c:	sub	x0, x1, #0x1
   1f810:	and	x0, x0, x1
   1f814:	str	x0, [x28, #16]
   1f818:	cbnz	x24, 1f7bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7f4>
   1f81c:	ldr	x27, [x29, #240]
   1f820:	mov	x28, x23
   1f824:	cbnz	x0, 1f898 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8d0>
   1f828:	ldr	x2, [x29, #256]
   1f82c:	mov	w1, #0x18                  	// #24
   1f830:	ldr	x3, [x29, #280]
   1f834:	ldr	w0, [x2]
   1f838:	umaddl	x0, w0, w1, x3
   1f83c:	ldr	w0, [x0, #8]
   1f840:	str	w0, [x2]
   1f844:	cmn	w0, #0x1
   1f848:	b.ne	1f850 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x888>  // b.any
   1f84c:	str	w0, [x2, #4]
   1f850:	ldr	x1, [x29, #248]
   1f854:	ldr	w0, [x1, #2192]
   1f858:	add	w0, w0, #0x1
   1f85c:	str	w0, [x1, #2192]
   1f860:	ldr	x0, [x29, #272]
   1f864:	ldr	x1, [x29, #232]
   1f868:	str	x1, [x29, #256]
   1f86c:	ldr	w0, [x0, #16]
   1f870:	cmn	w0, #0x1
   1f874:	b.ne	1f400 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x438>  // b.any
   1f878:	ldr	x0, [x29, #272]
   1f87c:	ldr	w0, [x0, #40]
   1f880:	cmn	w0, #0x1
   1f884:	b.eq	1f898 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8d0>  // b.none
   1f888:	ldr	x0, [x29, #192]
   1f88c:	str	x0, [x29, #256]
   1f890:	b	1f400 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x438>
   1f894:	nop
   1f898:	str	x28, [x29, #240]
   1f89c:	mov	x20, x26
   1f8a0:	cbz	w25, 1f968 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9a0>
   1f8a4:	dsb	st
   1f8a8:	ldr	x24, [x29, #360]
   1f8ac:	mov	x22, #0x0                   	// #0
   1f8b0:	ldr	x0, [x24, #16]
   1f8b4:	cbz	x0, 1f8c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8f8>
   1f8b8:	bl	bb90 <get_sys_cnt_aicpu()>
   1f8bc:	mov	x22, x0
   1f8c0:	cmp	w25, #0x0
   1f8c4:	b.le	1f968 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9a0>
   1f8c8:	ldr	x0, [x29, #376]
   1f8cc:	sub	w19, w25, #0x1
   1f8d0:	mov	w1, #0x20                  	// #32
   1f8d4:	ldr	w21, [x0]
   1f8d8:	add	x0, x24, #0x20
   1f8dc:	umaddl	x19, w19, w1, x0
   1f8e0:	lsl	w0, w21, #4
   1f8e4:	mov	x1, #0x3e0                 	// #992
   1f8e8:	add	x28, x1, w0, sxtw #4
   1f8ec:	b	1f908 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x940>
   1f8f0:	ldr	w1, [x24, #8]
   1f8f4:	ldr	x0, [x24], #32
   1f8f8:	add	x0, x0, #0xa0
   1f8fc:	bl	ac88 <reg_store_release(unsigned int volatile*, unsigned int)>
   1f900:	cmp	x19, x24
   1f904:	b.eq	1f968 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9a0>  // b.none
   1f908:	ldr	x0, [x24, #16]
   1f90c:	cbz	x0, 1f914 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x94c>
   1f910:	str	x22, [x0]
   1f914:	ldr	w26, [x24, #24]
   1f918:	cmp	w26, #0xf
   1f91c:	b.hi	1f8f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x928>  // b.pmore
   1f920:	bl	15dd8 <get_platform_phase_base>
   1f924:	cmp	x0, #0x0
   1f928:	ccmp	w21, #0x5, #0x2, ne	// ne = any
   1f92c:	b.hi	1f8f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x928>  // b.pmore
   1f930:	adds	x27, x0, x28
   1f934:	b.eq	1f8f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x928>  // b.none
   1f938:	sbfiz	x26, x26, #4, #32
   1f93c:	bl	bb90 <get_sys_cnt_aicpu()>
   1f940:	ldr	x1, [x27, x26]
   1f944:	cmp	x0, x1
   1f948:	b.cs	1f8f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x928>  // b.hs, b.nlast
   1f94c:	ldr	w1, [x24, #8]
   1f950:	str	x0, [x27, x26]
   1f954:	ldr	x0, [x24], #32
   1f958:	add	x0, x0, #0xa0
   1f95c:	bl	ac88 <reg_store_release(unsigned int volatile*, unsigned int)>
   1f960:	cmp	x19, x24
   1f964:	b.ne	1f908 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x940>  // b.any
   1f968:	ldr	x0, [x29, #272]
   1f96c:	cmp	w25, #0x0
   1f970:	ldrb	w2, [x29, #335]
   1f974:	cset	w1, ne	// ne = any
   1f978:	orr	w1, w1, w2
   1f97c:	strb	w1, [x29, #335]
   1f980:	ldr	w0, [x0, #24]
   1f984:	cmn	w0, #0x1
   1f988:	b.eq	21410 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2448>  // b.none
   1f98c:	ldr	x0, [x29, #272]
   1f990:	ldr	w0, [x0]
   1f994:	ldr	x6, [x29, #216]
   1f998:	ldp	x27, x4, [x29, #384]
   1f99c:	ldp	x5, x3, [x6, #16]
   1f9a0:	ldp	x2, x1, [x6, #64]
   1f9a4:	and	x1, x1, x3
   1f9a8:	and	x2, x2, x5
   1f9ac:	orr	x4, x4, x1
   1f9b0:	ldr	x1, [x6, #48]
   1f9b4:	orr	x27, x27, x2
   1f9b8:	and	x1, x1, x5
   1f9bc:	bic	x27, x1, x27
   1f9c0:	ldr	x1, [x6, #56]
   1f9c4:	and	x1, x1, x3
   1f9c8:	bic	x24, x1, x4
   1f9cc:	orr	x1, x27, x24
   1f9d0:	cbz	x1, 2130c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2344>
   1f9d4:	mov	x1, x24
   1f9d8:	mov	x24, x27
   1f9dc:	mov	x27, x1
   1f9e0:	ldr	x1, [x29, #272]
   1f9e4:	str	x1, [x29, #256]
   1f9e8:	mov	w21, #0x0                   	// #0
   1f9ec:	ldr	x23, [x29, #208]
   1f9f0:	cmn	w0, #0x1
   1f9f4:	b.eq	208a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x18e0>  // b.none
   1f9f8:	mov	w1, #0x18                  	// #24
   1f9fc:	ldr	x3, [x20, #32]
   1fa00:	mov	w9, #0x2c                  	// #44
   1fa04:	umull	x0, w0, w1
   1fa08:	ldr	x1, [x20, #8]
   1fa0c:	ldr	w2, [x1, #12]
   1fa10:	ldr	x1, [x29, #280]
   1fa14:	add	x28, x1, x0
   1fa18:	ldr	w0, [x1, x0]
   1fa1c:	ldr	w19, [x28, #4]
   1fa20:	ldr	x1, [x20, #64]
   1fa24:	str	w0, [x29, #288]
   1fa28:	ldr	w0, [x29, #316]
   1fa2c:	str	w0, [x29, #296]
   1fa30:	umaddl	x26, w19, w9, x3
   1fa34:	mov	w3, w0
   1fa38:	cbz	x1, 1fa4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa84>
   1fa3c:	ldr	w0, [x26, #28]
   1fa40:	cmp	w0, #0x1
   1fa44:	mov	w0, w3
   1fa48:	b.eq	208c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1900>  // b.none
   1fa4c:	madd	w19, w19, w2, w0
   1fa50:	ldr	x0, [x20, #56]
   1fa54:	mov	x22, x23
   1fa58:	mov	x25, x27
   1fa5c:	mov	x23, x28
   1fa60:	add	x19, x0, x19, lsl #4
   1fa64:	ldr	x0, [x28, #16]
   1fa68:	cbz	x0, 20850 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1888>
   1fa6c:	ldr	w1, [x26, #12]
   1fa70:	rbit	x0, x0
   1fa74:	ldr	x2, [x29, #288]
   1fa78:	clz	x0, x0
   1fa7c:	ldr	w4, [x26]
   1fa80:	bfxil	x22, x2, #0, #32
   1fa84:	add	w2, w4, w0
   1fa88:	cbnz	w1, 20818 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1850>
   1fa8c:	ldr	x0, [x20, #48]
   1fa90:	ldr	w1, [x0, x2, lsl #2]
   1fa94:	bfi	x22, x1, #32, #32
   1fa98:	mov	x0, x20
   1fa9c:	mov	x1, x22
   1faa0:	bl	1ace0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1faa4:	rbit	x2, x25
   1faa8:	rbit	x1, x24
   1faac:	clz	x2, x2
   1fab0:	cmp	x24, #0x0
   1fab4:	clz	x1, x1
   1fab8:	add	w2, w2, #0x40
   1fabc:	csel	w2, w2, w1, eq	// eq = none
   1fac0:	ldr	w6, [x19, #8]
   1fac4:	ldr	w1, [x23, #12]
   1fac8:	subs	x28, x24, #0x1
   1facc:	ldr	x10, [x20]
   1fad0:	mov	x3, x0
   1fad4:	add	w6, w6, w1
   1fad8:	ldr	w1, [x29, #296]
   1fadc:	ldr	x0, [x29, #304]
   1fae0:	sbfiz	x7, x21, #5, #32
   1fae4:	strb	wzr, [sp]
   1fae8:	sbc	x27, x25, xzr
   1faec:	add	x7, x0, x7
   1faf0:	mov	w5, #0x0                   	// #0
   1faf4:	mov	w4, #0x0                   	// #0
   1faf8:	mov	x0, x10
   1fafc:	bl	2ad10 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1fb00:	and	x28, x24, x28
   1fb04:	ldr	w1, [x23, #12]
   1fb08:	and	x27, x25, x27
   1fb0c:	ldr	w2, [x19, #12]
   1fb10:	mov	x24, x28
   1fb14:	add	w1, w1, #0x1
   1fb18:	str	w1, [x23, #12]
   1fb1c:	mov	x25, x27
   1fb20:	add	w21, w21, w0
   1fb24:	cmp	w1, w2
   1fb28:	b.eq	20838 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1870>  // b.none
   1fb2c:	ldr	x0, [x23, #16]
   1fb30:	orr	x28, x28, x27
   1fb34:	cbnz	x28, 1fa68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xaa0>
   1fb38:	str	x22, [x29, #208]
   1fb3c:	cbnz	x0, 1fb74 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbac>
   1fb40:	ldr	x2, [x29, #256]
   1fb44:	mov	w1, #0x18                  	// #24
   1fb48:	ldr	x3, [x29, #280]
   1fb4c:	ldr	w0, [x2]
   1fb50:	umaddl	x0, w0, w1, x3
   1fb54:	ldr	w0, [x0, #8]
   1fb58:	str	w0, [x2]
   1fb5c:	cmn	w0, #0x1
   1fb60:	b.eq	21b10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b48>  // b.none
   1fb64:	ldr	x1, [x29, #248]
   1fb68:	ldr	w0, [x1, #2192]
   1fb6c:	add	w0, w0, #0x1
   1fb70:	str	w0, [x1, #2192]
   1fb74:	cbz	w21, 2130c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2344>
   1fb78:	dsb	st
   1fb7c:	ldr	x24, [x29, #360]
   1fb80:	mov	x22, #0x0                   	// #0
   1fb84:	ldr	x0, [x24, #16]
   1fb88:	cbz	x0, 1fb94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbcc>
   1fb8c:	bl	bb90 <get_sys_cnt_aicpu()>
   1fb90:	mov	x22, x0
   1fb94:	cmp	w21, #0x0
   1fb98:	b.le	1fc40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc78>
   1fb9c:	ldr	x0, [x29, #376]
   1fba0:	sub	w19, w21, #0x1
   1fba4:	mov	w1, #0x20                  	// #32
   1fba8:	mov	x21, #0x3e0                 	// #992
   1fbac:	ldr	w27, [x0]
   1fbb0:	add	x0, x24, #0x20
   1fbb4:	umaddl	x19, w19, w1, x0
   1fbb8:	lsl	w0, w27, #4
   1fbbc:	add	x21, x21, w0, sxtw #4
   1fbc0:	b	1fbe0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc18>
   1fbc4:	nop
   1fbc8:	ldr	w1, [x24, #8]
   1fbcc:	ldr	x0, [x24], #32
   1fbd0:	add	x0, x0, #0xa0
   1fbd4:	bl	ac88 <reg_store_release(unsigned int volatile*, unsigned int)>
   1fbd8:	cmp	x24, x19
   1fbdc:	b.eq	1fc40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc78>  // b.none
   1fbe0:	ldr	x0, [x24, #16]
   1fbe4:	cbz	x0, 1fbec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc24>
   1fbe8:	str	x22, [x0]
   1fbec:	ldr	w25, [x24, #24]
   1fbf0:	cmp	w25, #0xf
   1fbf4:	b.hi	1fbc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.pmore
   1fbf8:	bl	15dd8 <get_platform_phase_base>
   1fbfc:	cmp	x0, #0x0
   1fc00:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   1fc04:	b.hi	1fbc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.pmore
   1fc08:	adds	x26, x0, x21
   1fc0c:	b.eq	1fbc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.none
   1fc10:	sbfiz	x25, x25, #4, #32
   1fc14:	bl	bb90 <get_sys_cnt_aicpu()>
   1fc18:	ldr	x1, [x26, x25]
   1fc1c:	cmp	x0, x1
   1fc20:	b.cs	1fbc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.hs, b.nlast
   1fc24:	ldr	w1, [x24, #8]
   1fc28:	str	x0, [x26, x25]
   1fc2c:	ldr	x0, [x24], #32
   1fc30:	add	x0, x0, #0xa0
   1fc34:	bl	ac88 <reg_store_release(unsigned int volatile*, unsigned int)>
   1fc38:	cmp	x24, x19
   1fc3c:	b.ne	1fbe0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc18>  // b.any
   1fc40:	mov	w1, #0x1                   	// #1
   1fc44:	ldr	x2, [x29, #272]
   1fc48:	ldrb	w0, [x29, #335]
   1fc4c:	orr	w0, w1, w0
   1fc50:	strb	w0, [x29, #335]
   1fc54:	ldr	w2, [x2, #32]
   1fc58:	cmn	w2, #0x1
   1fc5c:	b.eq	2132c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2364>  // b.none
   1fc60:	ldr	x0, [x29, #272]
   1fc64:	ldr	w0, [x0, #8]
   1fc68:	ldr	x3, [x29, #216]
   1fc6c:	ldr	x27, [x3, #32]
   1fc70:	ldr	x4, [x3, #40]
   1fc74:	ldr	x2, [x3, #48]
   1fc78:	ldr	x1, [x3, #56]
   1fc7c:	and	x2, x2, x27
   1fc80:	and	x1, x1, x4
   1fc84:	ldp	x27, x4, [x29, #384]
   1fc88:	bic	x27, x2, x27
   1fc8c:	bic	x24, x1, x4
   1fc90:	orr	x1, x27, x24
   1fc94:	cbz	x1, 213d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2410>
   1fc98:	cmn	w0, #0x1
   1fc9c:	ldr	x0, [x29, #224]
   1fca0:	str	x0, [x29, #256]
   1fca4:	mov	w21, #0x0                   	// #0
   1fca8:	ldr	x23, [x29, #200]
   1fcac:	b.eq	20c38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c70>  // b.none
   1fcb0:	ldr	w0, [x0]
   1fcb4:	mov	w1, #0x18                  	// #24
   1fcb8:	ldr	x3, [x20, #32]
   1fcbc:	mov	w9, #0x2c                  	// #44
   1fcc0:	umull	x0, w0, w1
   1fcc4:	ldr	x1, [x20, #8]
   1fcc8:	ldr	w2, [x1, #12]
   1fccc:	ldr	x1, [x29, #280]
   1fcd0:	add	x28, x1, x0
   1fcd4:	ldr	w0, [x1, x0]
   1fcd8:	ldr	w19, [x28, #4]
   1fcdc:	ldr	x1, [x20, #64]
   1fce0:	str	w0, [x29, #288]
   1fce4:	ldr	w0, [x29, #316]
   1fce8:	str	w0, [x29, #296]
   1fcec:	umaddl	x26, w19, w9, x3
   1fcf0:	mov	w3, w0
   1fcf4:	cbz	x1, 1fd08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd40>
   1fcf8:	ldr	w0, [x26, #28]
   1fcfc:	cmp	w0, #0x1
   1fd00:	mov	w0, w3
   1fd04:	b.eq	20c58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c90>  // b.none
   1fd08:	madd	w19, w19, w2, w0
   1fd0c:	ldr	x0, [x20, #56]
   1fd10:	mov	x22, x23
   1fd14:	mov	x25, x24
   1fd18:	mov	x23, x28
   1fd1c:	add	x19, x0, x19, lsl #4
   1fd20:	ldr	x0, [x28, #16]
   1fd24:	cbz	x0, 20be0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c18>
   1fd28:	ldr	w1, [x26, #12]
   1fd2c:	rbit	x0, x0
   1fd30:	ldr	x2, [x29, #288]
   1fd34:	clz	x0, x0
   1fd38:	ldr	w4, [x26]
   1fd3c:	bfxil	x22, x2, #0, #32
   1fd40:	add	w2, w4, w0
   1fd44:	cbnz	w1, 20ba8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1be0>
   1fd48:	ldr	x0, [x20, #48]
   1fd4c:	ldr	w1, [x0, x2, lsl #2]
   1fd50:	bfi	x22, x1, #32, #32
   1fd54:	mov	x0, x20
   1fd58:	mov	x1, x22
   1fd5c:	bl	1ace0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1fd60:	rbit	x2, x25
   1fd64:	rbit	x1, x27
   1fd68:	clz	x2, x2
   1fd6c:	cmp	x27, #0x0
   1fd70:	clz	x1, x1
   1fd74:	add	w2, w2, #0x40
   1fd78:	csel	w2, w2, w1, eq	// eq = none
   1fd7c:	ldr	w6, [x19, #8]
   1fd80:	ldr	w1, [x23, #12]
   1fd84:	subs	x28, x27, #0x1
   1fd88:	ldr	x10, [x20]
   1fd8c:	mov	x3, x0
   1fd90:	add	w6, w6, w1
   1fd94:	ldr	w1, [x29, #296]
   1fd98:	ldr	x0, [x29, #304]
   1fd9c:	sbfiz	x7, x21, #5, #32
   1fda0:	strb	wzr, [sp]
   1fda4:	sbc	x24, x25, xzr
   1fda8:	add	x7, x0, x7
   1fdac:	mov	w5, #0x0                   	// #0
   1fdb0:	mov	w4, #0x1                   	// #1
   1fdb4:	mov	x0, x10
   1fdb8:	bl	2ad10 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1fdbc:	and	x28, x27, x28
   1fdc0:	ldr	w1, [x23, #12]
   1fdc4:	and	x24, x25, x24
   1fdc8:	ldr	w2, [x19, #12]
   1fdcc:	mov	x27, x28
   1fdd0:	add	w1, w1, #0x1
   1fdd4:	str	w1, [x23, #12]
   1fdd8:	mov	x25, x24
   1fddc:	add	w21, w21, w0
   1fde0:	cmp	w1, w2
   1fde4:	b.eq	20bc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c00>  // b.none
   1fde8:	ldr	x0, [x23, #16]
   1fdec:	orr	x28, x28, x24
   1fdf0:	cbnz	x28, 1fd24 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd5c>
   1fdf4:	str	x22, [x29, #200]
   1fdf8:	cbnz	x0, 1fe30 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe68>
   1fdfc:	ldr	x2, [x29, #256]
   1fe00:	mov	w1, #0x18                  	// #24
   1fe04:	ldr	x3, [x29, #280]
   1fe08:	ldr	w0, [x2]
   1fe0c:	umaddl	x0, w0, w1, x3
   1fe10:	ldr	w0, [x0, #8]
   1fe14:	str	w0, [x2]
   1fe18:	cmn	w0, #0x1
   1fe1c:	b.eq	21b28 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b60>  // b.none
   1fe20:	ldr	x1, [x29, #248]
   1fe24:	ldr	w0, [x1, #2192]
   1fe28:	add	w0, w0, #0x1
   1fe2c:	str	w0, [x1, #2192]
   1fe30:	cbz	w21, 213d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2410>
   1fe34:	dsb	st
   1fe38:	ldr	x24, [x29, #360]
   1fe3c:	mov	x22, #0x0                   	// #0
   1fe40:	ldr	x0, [x24, #16]
   1fe44:	cbz	x0, 1fe50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe88>
   1fe48:	bl	bb90 <get_sys_cnt_aicpu()>
   1fe4c:	mov	x22, x0
   1fe50:	cmp	w21, #0x0
   1fe54:	b.le	1fef8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf30>
   1fe58:	ldr	x0, [x29, #376]
   1fe5c:	sub	w19, w21, #0x1
   1fe60:	mov	w1, #0x20                  	// #32
   1fe64:	mov	x21, #0x3e0                 	// #992
   1fe68:	ldr	w27, [x0]
   1fe6c:	add	x0, x24, #0x20
   1fe70:	umaddl	x19, w19, w1, x0
   1fe74:	lsl	w0, w27, #4
   1fe78:	add	x21, x21, w0, sxtw #4
   1fe7c:	b	1fe98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xed0>
   1fe80:	ldr	w1, [x24, #8]
   1fe84:	ldr	x0, [x24], #32
   1fe88:	add	x0, x0, #0xa0
   1fe8c:	bl	ac88 <reg_store_release(unsigned int volatile*, unsigned int)>
   1fe90:	cmp	x19, x24
   1fe94:	b.eq	1fef8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf30>  // b.none
   1fe98:	ldr	x0, [x24, #16]
   1fe9c:	cbz	x0, 1fea4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xedc>
   1fea0:	str	x22, [x0]
   1fea4:	ldr	w25, [x24, #24]
   1fea8:	cmp	w25, #0xf
   1feac:	b.hi	1fe80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb8>  // b.pmore
   1feb0:	bl	15dd8 <get_platform_phase_base>
   1feb4:	cmp	x0, #0x0
   1feb8:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   1febc:	b.hi	1fe80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb8>  // b.pmore
   1fec0:	adds	x26, x0, x21
   1fec4:	b.eq	1fe80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb8>  // b.none
   1fec8:	sbfiz	x25, x25, #4, #32
   1fecc:	bl	bb90 <get_sys_cnt_aicpu()>
   1fed0:	ldr	x1, [x26, x25]
   1fed4:	cmp	x0, x1
   1fed8:	b.cs	1fe80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb8>  // b.hs, b.nlast
   1fedc:	ldr	w1, [x24, #8]
   1fee0:	str	x0, [x26, x25]
   1fee4:	ldr	x0, [x24], #32
   1fee8:	add	x0, x0, #0xa0
   1feec:	bl	ac88 <reg_store_release(unsigned int volatile*, unsigned int)>
   1fef0:	cmp	x19, x24
   1fef4:	b.ne	1fe98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xed0>  // b.any
   1fef8:	mov	w1, #0x1                   	// #1
   1fefc:	ldrb	w0, [x29, #335]
   1ff00:	orr	w0, w0, w1
   1ff04:	ldr	w1, [x29, #128]
   1ff08:	strb	w0, [x29, #335]
   1ff0c:	cbz	w1, 20c90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cc8>
   1ff10:	cbnz	w0, 1f0dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>
   1ff14:	ldr	w1, [x29, #164]
   1ff18:	ldr	w0, [x29, #312]
   1ff1c:	cmp	w0, w1
   1ff20:	b.ne	1f0dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>  // b.any
   1ff24:	ldr	x0, [x20, #8]
   1ff28:	ldr	w1, [x20, #196]
   1ff2c:	ldr	w0, [x0, #12]
   1ff30:	cmp	w1, w0
   1ff34:	b.ls	1f0dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>  // b.plast
   1ff38:	ldr	x1, [x29, #216]
   1ff3c:	ldr	x0, [x1, #16]
   1ff40:	ldr	x3, [x1, #32]
   1ff44:	orr	x3, x0, x3
   1ff48:	mov	x0, x1
   1ff4c:	ldr	x1, [x1, #24]
   1ff50:	ldr	x2, [x0, #40]
   1ff54:	orr	x2, x1, x2
   1ff58:	ldp	x0, x1, [x0, #48]
   1ff5c:	bic	x0, x3, x0
   1ff60:	bic	x1, x2, x1
   1ff64:	orr	x0, x0, x1
   1ff68:	cbnz	x0, 1f0dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>
   1ff6c:	add	x0, x20, #0x180
   1ff70:	ldar	w0, [x0]
   1ff74:	cbnz	w0, 1f0dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>
   1ff78:	ldr	x1, [x29, #120]
   1ff7c:	add	x2, x29, #0x158
   1ff80:	ldr	w3, [x29, #316]
   1ff84:	mov	x0, x20
   1ff88:	bl	1ad88 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1ff8c:	ldr	x0, [x20]
   1ff90:	add	x1, x0, #0x5f, lsl #12
   1ff94:	add	x1, x1, #0xdcc
   1ff98:	ldarb	w1, [x1]
   1ff9c:	tst	w1, #0xff
   1ffa0:	b.eq	1f0f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12c>  // b.none
   1ffa4:	ldr	w0, [x29, #336]
   1ffa8:	b	21a08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a40>
   1ffac:	nop
   1ffb0:	udiv	w2, w1, w0
   1ffb4:	msub	w0, w2, w0, w1
   1ffb8:	ldr	w1, [x20, #8]
   1ffbc:	mul	w0, w0, w1
   1ffc0:	ldr	w1, [x20, #4]
   1ffc4:	madd	w0, w2, w1, w0
   1ffc8:	add	w0, w0, w3
   1ffcc:	b	1f4a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4d8>
   1ffd0:	cbnz	w9, 20278 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12b0>
   1ffd4:	cbz	w8, 200c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1100>
   1ffd8:	ldr	x2, [x29, #152]
   1ffdc:	mov	x19, #0x0                   	// #0
   1ffe0:	mov	x21, #0x0                   	// #0
   1ffe4:	mov	x15, #0x1                   	// #1
   1ffe8:	ldr	x17, [x2, #4736]
   1ffec:	ldr	x16, [x2, #4744]
   1fff0:	rbit	x2, x1
   1fff4:	rbit	x3, x0
   1fff8:	clz	x2, x2
   1fffc:	cmp	x0, #0x0
   20000:	clz	x3, x3
   20004:	add	w2, w2, #0x40
   20008:	csel	w2, w2, w3, eq	// eq = none
   2000c:	subs	x3, x0, #0x1
   20010:	sub	w6, w2, #0x40
   20014:	sbc	x5, x1, xzr
   20018:	cmp	w6, #0x0
   2001c:	lsl	x2, x15, x2
   20020:	lsl	x4, x15, x6
   20024:	csel	x4, x4, xzr, ge	// ge = tcont
   20028:	fmov	d0, x4
   2002c:	csel	x2, xzr, x2, ge	// ge = tcont
   20030:	and	x3, x0, x3
   20034:	and	x5, x1, x5
   20038:	cnt	v1.8b, v0.8b
   2003c:	fmov	d0, x2
   20040:	and	x6, x2, x17
   20044:	and	x7, x4, x16
   20048:	mov	x0, x3
   2004c:	cnt	v0.8b, v0.8b
   20050:	mov	x1, x5
   20054:	orr	x6, x6, x7
   20058:	cbnz	x6, 200b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10f0>
   2005c:	ldp	x6, x7, [x27, #48]
   20060:	addv	b2, v0.8b
   20064:	addv	b3, v1.8b
   20068:	and	x7, x7, x4
   2006c:	fmov	d0, x7
   20070:	and	x6, x6, x2
   20074:	cnt	v1.8b, v0.8b
   20078:	fmov	d0, x6
   2007c:	umov	w7, v2.b[0]
   20080:	cnt	v0.8b, v0.8b
   20084:	umov	w6, v3.b[0]
   20088:	addv	b1, v1.8b
   2008c:	addv	b0, v0.8b
   20090:	and	x6, x6, #0xff
   20094:	add	w7, w6, w7, uxtb
   20098:	umov	w11, v1.b[0]
   2009c:	umov	w6, v0.b[0]
   200a0:	and	x11, x11, #0xff
   200a4:	add	w6, w11, w6, uxtb
   200a8:	cmp	w7, w6
   200ac:	b.ne	200b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10f0>  // b.any
   200b0:	orr	x19, x19, x2
   200b4:	orr	x21, x21, x4
   200b8:	orr	x3, x3, x5
   200bc:	cbnz	x3, 1fff0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1028>
   200c0:	b	1f610 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   200c4:	nop
   200c8:	subs	x2, x0, #0x1
   200cc:	and	x0, x0, x2
   200d0:	sbc	x2, x1, xzr
   200d4:	and	x1, x1, x2
   200d8:	orr	x2, x0, x1
   200dc:	cbnz	x2, 200c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1100>
   200e0:	ldr	x0, [x23, #16]
   200e4:	cbz	x0, 1f828 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x860>
   200e8:	b	1f898 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8d0>
   200ec:	nop
   200f0:	mov	x28, x23
   200f4:	ldr	x27, [x29, #240]
   200f8:	b	1f828 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x860>
   200fc:	nop
   20100:	ldrb	w5, [x20, #33]
   20104:	mov	w6, w1
   20108:	mov	w1, w6
   2010c:	cbnz	w5, 1f460 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x498>
   20110:	ldr	x1, [x29, #296]
   20114:	ubfiz	x1, x1, #5, #32
   20118:	add	x3, x3, x1
   2011c:	ldr	w1, [x3, #20]
   20120:	add	w3, w6, w4
   20124:	cmp	w6, w1
   20128:	sub	w3, w3, w1
   2012c:	sub	w1, w6, w1
   20130:	csel	w1, w1, w3, cs	// cs = hs, nlast
   20134:	b	1f460 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x498>
   20138:	cbnz	w9, 20430 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1468>
   2013c:	cbnz	w8, 20a50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a88>
   20140:	mov	x1, x19
   20144:	mov	x2, x21
   20148:	subs	x3, x1, #0x1
   2014c:	and	x1, x1, x3
   20150:	sbc	x3, x2, xzr
   20154:	and	x2, x2, x3
   20158:	orr	x3, x1, x2
   2015c:	cbnz	x3, 20148 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1180>
   20160:	b	1f6f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   20164:	nop
   20168:	cbnz	w8, 20710 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1748>
   2016c:	mov	x19, #0x0                   	// #0
   20170:	mov	x21, #0x0                   	// #0
   20174:	mov	x15, #0x1                   	// #1
   20178:	rbit	x2, x1
   2017c:	rbit	x3, x0
   20180:	clz	x2, x2
   20184:	cmp	x0, #0x0
   20188:	clz	x3, x3
   2018c:	add	w2, w2, #0x40
   20190:	csel	w2, w2, w3, eq	// eq = none
   20194:	subs	x4, x0, #0x1
   20198:	sub	w6, w2, #0x3e
   2019c:	sbc	x5, x1, xzr
   201a0:	add	w3, w2, #0x2
   201a4:	cmp	w6, #0x0
   201a8:	lsl	x11, x15, x6
   201ac:	csel	x11, x11, xzr, ge	// ge = tcont
   201b0:	fmov	d0, x11
   201b4:	and	x4, x0, x4
   201b8:	and	x5, x1, x5
   201bc:	lsl	x3, x15, x3
   201c0:	csel	x3, xzr, x3, ge	// ge = tcont
   201c4:	cnt	v1.8b, v0.8b
   201c8:	mov	x0, x4
   201cc:	mov	x1, x5
   201d0:	orr	x6, x3, x11
   201d4:	cbz	x6, 20268 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12a0>
   201d8:	ldp	x6, x7, [x27, #64]
   201dc:	fmov	d0, x3
   201e0:	addv	b1, v1.8b
   201e4:	and	x6, x6, x3
   201e8:	and	x7, x7, x11
   201ec:	cnt	v0.8b, v0.8b
   201f0:	orr	x6, x6, x7
   201f4:	cbnz	x6, 20268 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12a0>
   201f8:	ldp	x6, x7, [x27, #48]
   201fc:	addv	b2, v0.8b
   20200:	and	x11, x7, x11
   20204:	fmov	d0, x11
   20208:	and	x6, x6, x3
   2020c:	umov	w3, v1.b[0]
   20210:	cnt	v1.8b, v0.8b
   20214:	fmov	d0, x6
   20218:	umov	w6, v2.b[0]
   2021c:	cnt	v0.8b, v0.8b
   20220:	and	x3, x3, #0xff
   20224:	addv	b1, v1.8b
   20228:	add	w3, w3, w6, uxtb
   2022c:	addv	b0, v0.8b
   20230:	umov	w7, v1.b[0]
   20234:	umov	w6, v0.b[0]
   20238:	and	x7, x7, #0xff
   2023c:	add	w6, w7, w6, uxtb
   20240:	cmp	w3, w6
   20244:	b.ne	20268 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12a0>  // b.any
   20248:	sub	w6, w2, #0x40
   2024c:	lsl	x2, x15, x2
   20250:	cmp	w6, #0x0
   20254:	lsl	x3, x15, x6
   20258:	csel	x2, xzr, x2, ge	// ge = tcont
   2025c:	csel	x3, x3, xzr, ge	// ge = tcont
   20260:	orr	x19, x19, x2
   20264:	orr	x21, x21, x3
   20268:	orr	x4, x4, x5
   2026c:	cbnz	x4, 20178 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11b0>
   20270:	b	1f610 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   20274:	nop
   20278:	cbnz	w8, 204d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1510>
   2027c:	mov	x19, #0x0                   	// #0
   20280:	mov	x21, #0x0                   	// #0
   20284:	mov	x15, #0x1                   	// #1
   20288:	rbit	x2, x1
   2028c:	rbit	x3, x0
   20290:	clz	x2, x2
   20294:	cmp	x0, #0x0
   20298:	clz	x3, x3
   2029c:	add	w2, w2, #0x40
   202a0:	csel	w2, w2, w3, eq	// eq = none
   202a4:	subs	x4, x0, #0x1
   202a8:	sub	w6, w2, #0x3f
   202ac:	sbc	x5, x1, xzr
   202b0:	add	w3, w2, #0x1
   202b4:	cmp	w6, #0x0
   202b8:	lsl	x11, x15, x6
   202bc:	csel	x11, x11, xzr, ge	// ge = tcont
   202c0:	fmov	d0, x11
   202c4:	and	x4, x0, x4
   202c8:	and	x5, x1, x5
   202cc:	lsl	x3, x15, x3
   202d0:	csel	x3, xzr, x3, ge	// ge = tcont
   202d4:	cnt	v1.8b, v0.8b
   202d8:	mov	x0, x4
   202dc:	mov	x1, x5
   202e0:	orr	x6, x3, x11
   202e4:	cbz	x6, 20378 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13b0>
   202e8:	ldp	x6, x7, [x27, #64]
   202ec:	fmov	d0, x3
   202f0:	addv	b1, v1.8b
   202f4:	and	x6, x6, x3
   202f8:	and	x7, x7, x11
   202fc:	cnt	v0.8b, v0.8b
   20300:	orr	x6, x6, x7
   20304:	cbnz	x6, 20378 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13b0>
   20308:	ldp	x6, x7, [x27, #48]
   2030c:	addv	b2, v0.8b
   20310:	and	x11, x7, x11
   20314:	fmov	d0, x11
   20318:	and	x6, x6, x3
   2031c:	umov	w3, v1.b[0]
   20320:	cnt	v1.8b, v0.8b
   20324:	fmov	d0, x6
   20328:	umov	w6, v2.b[0]
   2032c:	cnt	v0.8b, v0.8b
   20330:	and	x3, x3, #0xff
   20334:	addv	b1, v1.8b
   20338:	add	w3, w3, w6, uxtb
   2033c:	addv	b0, v0.8b
   20340:	umov	w7, v1.b[0]
   20344:	umov	w6, v0.b[0]
   20348:	and	x7, x7, #0xff
   2034c:	add	w6, w7, w6, uxtb
   20350:	cmp	w3, w6
   20354:	b.ne	20378 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13b0>  // b.any
   20358:	sub	w6, w2, #0x40
   2035c:	lsl	x2, x15, x2
   20360:	cmp	w6, #0x0
   20364:	lsl	x3, x15, x6
   20368:	csel	x2, xzr, x2, ge	// ge = tcont
   2036c:	csel	x3, x3, xzr, ge	// ge = tcont
   20370:	orr	x19, x19, x2
   20374:	orr	x21, x21, x3
   20378:	orr	x4, x4, x5
   2037c:	cbnz	x4, 20288 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12c0>
   20380:	b	1f610 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   20384:	nop
   20388:	cbnz	w8, 209a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19e0>
   2038c:	mov	x6, x19
   20390:	mov	x14, x21
   20394:	mov	x7, #0x1                   	// #1
   20398:	rbit	x2, x14
   2039c:	rbit	x1, x6
   203a0:	clz	x2, x2
   203a4:	cmp	x6, #0x0
   203a8:	clz	x1, x1
   203ac:	add	w2, w2, #0x40
   203b0:	csel	w2, w2, w1, eq	// eq = none
   203b4:	subs	x3, x6, #0x1
   203b8:	sub	w9, w2, #0x3e
   203bc:	add	w1, w2, #0x2
   203c0:	sbc	x5, x14, xzr
   203c4:	cmp	w9, #0x0
   203c8:	sub	w8, w2, #0x40
   203cc:	lsl	x4, x7, x9
   203d0:	lsl	x1, x7, x1
   203d4:	csel	x4, x4, xzr, ge	// ge = tcont
   203d8:	csel	x1, xzr, x1, ge	// ge = tcont
   203dc:	and	x3, x6, x3
   203e0:	cmp	w8, #0x0
   203e4:	and	x5, x14, x5
   203e8:	and	x1, x1, x12
   203ec:	and	x4, x4, x13
   203f0:	lsl	x10, x7, x8
   203f4:	mov	x6, x3
   203f8:	lsl	x2, x7, x2
   203fc:	csel	x10, x10, xzr, ge	// ge = tcont
   20400:	csel	x2, xzr, x2, ge	// ge = tcont
   20404:	mov	x14, x5
   20408:	orr	x1, x1, x4
   2040c:	cbz	x1, 20418 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1450>
   20410:	bic	x19, x19, x2
   20414:	bic	x21, x21, x10
   20418:	orr	x3, x3, x5
   2041c:	cbnz	x3, 20398 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13d0>
   20420:	orr	x1, x19, x21
   20424:	cbnz	x1, 1f6f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   20428:	b	1f824 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   2042c:	nop
   20430:	cbnz	w8, 20900 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1938>
   20434:	mov	x6, x19
   20438:	mov	x14, x21
   2043c:	mov	x7, #0x1                   	// #1
   20440:	rbit	x2, x14
   20444:	rbit	x1, x6
   20448:	clz	x2, x2
   2044c:	cmp	x6, #0x0
   20450:	clz	x1, x1
   20454:	add	w2, w2, #0x40
   20458:	csel	w2, w2, w1, eq	// eq = none
   2045c:	subs	x3, x6, #0x1
   20460:	sub	w9, w2, #0x3f
   20464:	add	w1, w2, #0x1
   20468:	sbc	x5, x14, xzr
   2046c:	cmp	w9, #0x0
   20470:	sub	w8, w2, #0x40
   20474:	lsl	x4, x7, x9
   20478:	lsl	x1, x7, x1
   2047c:	csel	x4, x4, xzr, ge	// ge = tcont
   20480:	csel	x1, xzr, x1, ge	// ge = tcont
   20484:	and	x3, x6, x3
   20488:	cmp	w8, #0x0
   2048c:	and	x5, x14, x5
   20490:	and	x1, x1, x12
   20494:	and	x4, x4, x13
   20498:	lsl	x10, x7, x8
   2049c:	mov	x6, x3
   204a0:	lsl	x2, x7, x2
   204a4:	csel	x10, x10, xzr, ge	// ge = tcont
   204a8:	csel	x2, xzr, x2, ge	// ge = tcont
   204ac:	mov	x14, x5
   204b0:	orr	x1, x1, x4
   204b4:	cbz	x1, 204c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14f8>
   204b8:	bic	x19, x19, x2
   204bc:	bic	x21, x21, x10
   204c0:	orr	x3, x3, x5
   204c4:	cbnz	x3, 20440 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1478>
   204c8:	orr	x1, x19, x21
   204cc:	cbnz	x1, 1f6f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   204d0:	b	1f824 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   204d4:	nop
   204d8:	ldp	x30, x18, [x27, #64]
   204dc:	mov	x19, #0x0                   	// #0
   204e0:	mov	x21, #0x0                   	// #0
   204e4:	mov	x16, #0x1                   	// #1
   204e8:	rbit	x2, x1
   204ec:	rbit	x3, x0
   204f0:	clz	x2, x2
   204f4:	cmp	x0, #0x0
   204f8:	clz	x3, x3
   204fc:	add	w2, w2, #0x40
   20500:	csel	w2, w2, w3, eq	// eq = none
   20504:	subs	x7, x0, #0x1
   20508:	sub	w3, w2, #0x40
   2050c:	sbc	x4, x1, xzr
   20510:	sub	w11, w2, #0x3f
   20514:	cmp	w3, #0x0
   20518:	lsl	x5, x16, x3
   2051c:	csel	x5, x5, xzr, ge	// ge = tcont
   20520:	lsl	x6, x16, x2
   20524:	csel	x6, xzr, x6, ge	// ge = tcont
   20528:	cmp	w11, #0x0
   2052c:	lsl	x3, x16, x11
   20530:	add	w2, w2, #0x1
   20534:	csel	x3, x3, xzr, ge	// ge = tcont
   20538:	orr	x3, x3, x5
   2053c:	fmov	d0, x3
   20540:	lsl	x2, x16, x2
   20544:	csel	x2, xzr, x2, ge	// ge = tcont
   20548:	orr	x2, x2, x6
   2054c:	cnt	v1.8b, v0.8b
   20550:	fmov	d0, x2
   20554:	and	x11, x1, x4
   20558:	and	x7, x0, x7
   2055c:	and	x4, x30, x2
   20560:	and	x14, x18, x3
   20564:	cnt	v0.8b, v0.8b
   20568:	mov	x0, x7
   2056c:	mov	x1, x11
   20570:	orr	x4, x4, x14
   20574:	cbnz	x4, 205d4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x160c>
   20578:	ldp	x4, x14, [x27, #48]
   2057c:	addv	b2, v0.8b
   20580:	addv	b3, v1.8b
   20584:	and	x3, x14, x3
   20588:	fmov	d0, x3
   2058c:	and	x2, x4, x2
   20590:	cnt	v1.8b, v0.8b
   20594:	fmov	d0, x2
   20598:	umov	w3, v2.b[0]
   2059c:	cnt	v0.8b, v0.8b
   205a0:	umov	w2, v3.b[0]
   205a4:	addv	b1, v1.8b
   205a8:	addv	b0, v0.8b
   205ac:	and	x2, x2, #0xff
   205b0:	add	w3, w2, w3, uxtb
   205b4:	umov	w4, v1.b[0]
   205b8:	umov	w2, v0.b[0]
   205bc:	and	x4, x4, #0xff
   205c0:	add	w2, w4, w2, uxtb
   205c4:	cmp	w3, w2
   205c8:	b.ne	205d4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x160c>  // b.any
   205cc:	orr	x19, x19, x6
   205d0:	orr	x21, x21, x5
   205d4:	orr	x2, x7, x11
   205d8:	cbnz	x2, 204e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1520>
   205dc:	b	1f610 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   205e0:	ldp	x30, x18, [x27, #64]
   205e4:	mov	x19, #0x0                   	// #0
   205e8:	mov	x21, #0x0                   	// #0
   205ec:	mov	x14, #0x1                   	// #1
   205f0:	rbit	x2, x1
   205f4:	rbit	x3, x0
   205f8:	clz	x2, x2
   205fc:	cmp	x0, #0x0
   20600:	clz	x3, x3
   20604:	add	w2, w2, #0x40
   20608:	csel	w2, w2, w3, eq	// eq = none
   2060c:	subs	x11, x0, #0x1
   20610:	sub	w3, w2, #0x40
   20614:	sbc	x5, x1, xzr
   20618:	sub	w15, w2, #0x3e
   2061c:	cmp	w3, #0x0
   20620:	lsl	x6, x14, x3
   20624:	add	w3, w2, #0x2
   20628:	sub	w16, w2, #0x3f
   2062c:	csel	x6, x6, xzr, ge	// ge = tcont
   20630:	lsl	x7, x14, x2
   20634:	csel	x7, xzr, x7, ge	// ge = tcont
   20638:	cmp	w15, #0x0
   2063c:	lsl	x4, x14, x15
   20640:	lsl	x3, x14, x3
   20644:	csel	x4, x4, xzr, ge	// ge = tcont
   20648:	csel	x3, xzr, x3, ge	// ge = tcont
   2064c:	cmp	w16, #0x0
   20650:	add	w2, w2, #0x1
   20654:	lsl	x15, x14, x16
   20658:	csel	x15, x15, xzr, ge	// ge = tcont
   2065c:	and	x11, x0, x11
   20660:	orr	x4, x4, x15
   20664:	lsl	x2, x14, x2
   20668:	orr	x4, x4, x6
   2066c:	csel	x2, xzr, x2, ge	// ge = tcont
   20670:	fmov	d0, x4
   20674:	orr	x2, x3, x2
   20678:	orr	x2, x2, x7
   2067c:	and	x3, x1, x5
   20680:	cnt	v1.8b, v0.8b
   20684:	fmov	d0, x2
   20688:	and	x5, x30, x2
   2068c:	and	x15, x18, x4
   20690:	cnt	v0.8b, v0.8b
   20694:	mov	x0, x11
   20698:	mov	x1, x3
   2069c:	orr	x5, x5, x15
   206a0:	cbnz	x5, 20700 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1738>
   206a4:	ldp	x5, x15, [x27, #48]
   206a8:	addv	b2, v0.8b
   206ac:	addv	b3, v1.8b
   206b0:	and	x4, x15, x4
   206b4:	fmov	d0, x4
   206b8:	and	x2, x5, x2
   206bc:	cnt	v1.8b, v0.8b
   206c0:	fmov	d0, x2
   206c4:	umov	w2, v2.b[0]
   206c8:	cnt	v0.8b, v0.8b
   206cc:	umov	w4, v3.b[0]
   206d0:	addv	b1, v1.8b
   206d4:	addv	b0, v0.8b
   206d8:	and	x4, x4, #0xff
   206dc:	add	w2, w4, w2, uxtb
   206e0:	umov	w5, v1.b[0]
   206e4:	umov	w4, v0.b[0]
   206e8:	and	x5, x5, #0xff
   206ec:	add	w4, w5, w4, uxtb
   206f0:	cmp	w4, w2
   206f4:	b.ne	20700 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1738>  // b.any
   206f8:	orr	x19, x19, x7
   206fc:	orr	x21, x21, x6
   20700:	orr	x11, x11, x3
   20704:	cbnz	x11, 205f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1628>
   20708:	b	1f610 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   2070c:	nop
   20710:	ldp	x30, x18, [x27, #64]
   20714:	mov	x19, #0x0                   	// #0
   20718:	mov	x21, #0x0                   	// #0
   2071c:	mov	x16, #0x1                   	// #1
   20720:	rbit	x2, x1
   20724:	rbit	x3, x0
   20728:	clz	x2, x2
   2072c:	cmp	x0, #0x0
   20730:	clz	x3, x3
   20734:	add	w2, w2, #0x40
   20738:	csel	w2, w2, w3, eq	// eq = none
   2073c:	subs	x7, x0, #0x1
   20740:	sub	w3, w2, #0x40
   20744:	sbc	x4, x1, xzr
   20748:	sub	w11, w2, #0x3e
   2074c:	cmp	w3, #0x0
   20750:	lsl	x5, x16, x3
   20754:	csel	x5, x5, xzr, ge	// ge = tcont
   20758:	lsl	x6, x16, x2
   2075c:	csel	x6, xzr, x6, ge	// ge = tcont
   20760:	cmp	w11, #0x0
   20764:	lsl	x3, x16, x11
   20768:	add	w2, w2, #0x2
   2076c:	csel	x3, x3, xzr, ge	// ge = tcont
   20770:	orr	x3, x3, x5
   20774:	fmov	d0, x3
   20778:	lsl	x2, x16, x2
   2077c:	csel	x2, xzr, x2, ge	// ge = tcont
   20780:	orr	x2, x2, x6
   20784:	cnt	v1.8b, v0.8b
   20788:	fmov	d0, x2
   2078c:	and	x11, x1, x4
   20790:	and	x7, x0, x7
   20794:	and	x4, x30, x2
   20798:	and	x14, x18, x3
   2079c:	cnt	v0.8b, v0.8b
   207a0:	mov	x0, x7
   207a4:	mov	x1, x11
   207a8:	orr	x4, x4, x14
   207ac:	cbnz	x4, 2080c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1844>
   207b0:	ldp	x4, x14, [x27, #48]
   207b4:	addv	b2, v0.8b
   207b8:	addv	b3, v1.8b
   207bc:	and	x3, x14, x3
   207c0:	fmov	d0, x3
   207c4:	and	x2, x4, x2
   207c8:	cnt	v1.8b, v0.8b
   207cc:	fmov	d0, x2
   207d0:	umov	w3, v2.b[0]
   207d4:	cnt	v0.8b, v0.8b
   207d8:	umov	w2, v3.b[0]
   207dc:	addv	b1, v1.8b
   207e0:	addv	b0, v0.8b
   207e4:	and	x2, x2, #0xff
   207e8:	add	w3, w2, w3, uxtb
   207ec:	umov	w4, v1.b[0]
   207f0:	umov	w2, v0.b[0]
   207f4:	and	x4, x4, #0xff
   207f8:	add	w2, w4, w2, uxtb
   207fc:	cmp	w3, w2
   20800:	b.ne	2080c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1844>  // b.any
   20804:	orr	x19, x19, x6
   20808:	orr	x21, x21, x5
   2080c:	orr	x2, x7, x11
   20810:	cbnz	x2, 20720 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1758>
   20814:	b	1f610 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   20818:	udiv	w2, w0, w1
   2081c:	ldp	w5, w6, [x26, #4]
   20820:	msub	w0, w2, w1, w0
   20824:	mul	w0, w0, w6
   20828:	madd	w0, w2, w5, w0
   2082c:	add	w1, w0, w4
   20830:	b	1fa94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xacc>
   20834:	nop
   20838:	ldr	x1, [x23, #16]
   2083c:	str	wzr, [x23, #12]
   20840:	sub	x0, x1, #0x1
   20844:	and	x0, x0, x1
   20848:	str	x0, [x23, #16]
   2084c:	b	1fb30 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xb68>
   20850:	ldr	x2, [x29, #256]
   20854:	mov	w1, #0x18                  	// #24
   20858:	ldr	x3, [x29, #280]
   2085c:	mov	x23, x22
   20860:	mov	x27, x25
   20864:	ldr	w0, [x2]
   20868:	umaddl	x0, w0, w1, x3
   2086c:	ldr	w0, [x0, #8]
   20870:	str	w0, [x2]
   20874:	cmn	w0, #0x1
   20878:	b.ne	20880 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x18b8>  // b.any
   2087c:	str	w0, [x2, #4]
   20880:	ldr	x1, [x29, #248]
   20884:	ldr	w0, [x1, #2192]
   20888:	add	w0, w0, #0x1
   2088c:	str	w0, [x1, #2192]
   20890:	ldr	x0, [x29, #272]
   20894:	ldr	x1, [x29, #272]
   20898:	str	x1, [x29, #256]
   2089c:	ldr	w0, [x0]
   208a0:	cmn	w0, #0x1
   208a4:	b.ne	1f9f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa30>  // b.any
   208a8:	ldr	w0, [x1, #24]
   208ac:	cmn	w0, #0x1
   208b0:	b.eq	21b08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b40>  // b.none
   208b4:	ldr	x1, [x29, #176]
   208b8:	str	x1, [x29, #256]
   208bc:	ldr	w0, [x1]
   208c0:	b	1f9f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa30>
   208c4:	nop
   208c8:	ldrb	w3, [x26, #33]
   208cc:	mov	w4, w0
   208d0:	mov	w0, w4
   208d4:	cbnz	w3, 1fa4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa84>
   208d8:	ldr	x0, [x29, #288]
   208dc:	ubfiz	x0, x0, #5, #32
   208e0:	add	x1, x1, x0
   208e4:	ldr	w0, [x1, #20]
   208e8:	add	w1, w4, w2
   208ec:	cmp	w4, w0
   208f0:	sub	w1, w1, w0
   208f4:	sub	w0, w4, w0
   208f8:	csel	w0, w0, w1, cs	// cs = hs, nlast
   208fc:	b	1fa4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa84>
   20900:	mov	x4, x19
   20904:	mov	x7, x21
   20908:	mov	x6, #0x1                   	// #1
   2090c:	rbit	x1, x7
   20910:	rbit	x2, x4
   20914:	clz	x1, x1
   20918:	cmp	x4, #0x0
   2091c:	clz	x2, x2
   20920:	add	w1, w1, #0x40
   20924:	csel	w1, w1, w2, eq	// eq = none
   20928:	subs	x3, x4, #0x1
   2092c:	sub	w2, w1, #0x40
   20930:	sbc	x5, x7, xzr
   20934:	sub	w10, w1, #0x3f
   20938:	cmp	w2, #0x0
   2093c:	lsl	x9, x6, x1
   20940:	add	w1, w1, #0x1
   20944:	lsl	x8, x6, x2
   20948:	csel	x9, xzr, x9, ge	// ge = tcont
   2094c:	csel	x8, x8, xzr, ge	// ge = tcont
   20950:	cmp	w10, #0x0
   20954:	lsl	x2, x6, x10
   20958:	csel	x2, x2, xzr, ge	// ge = tcont
   2095c:	lsl	x1, x6, x1
   20960:	csel	x1, xzr, x1, ge	// ge = tcont
   20964:	orr	x1, x1, x9
   20968:	orr	x2, x2, x8
   2096c:	and	x3, x4, x3
   20970:	and	x5, x7, x5
   20974:	and	x1, x1, x12
   20978:	and	x2, x2, x13
   2097c:	mov	x4, x3
   20980:	mov	x7, x5
   20984:	orr	x1, x1, x2
   20988:	cbz	x1, 20994 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19cc>
   2098c:	bic	x19, x19, x9
   20990:	bic	x21, x21, x8
   20994:	orr	x3, x3, x5
   20998:	cbnz	x3, 2090c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1944>
   2099c:	orr	x1, x19, x21
   209a0:	cbnz	x1, 1f6f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   209a4:	b	1f824 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   209a8:	mov	x4, x19
   209ac:	mov	x7, x21
   209b0:	mov	x6, #0x1                   	// #1
   209b4:	rbit	x1, x7
   209b8:	rbit	x2, x4
   209bc:	clz	x1, x1
   209c0:	cmp	x4, #0x0
   209c4:	clz	x2, x2
   209c8:	add	w1, w1, #0x40
   209cc:	csel	w1, w1, w2, eq	// eq = none
   209d0:	subs	x3, x4, #0x1
   209d4:	sub	w2, w1, #0x40
   209d8:	sbc	x5, x7, xzr
   209dc:	sub	w10, w1, #0x3e
   209e0:	cmp	w2, #0x0
   209e4:	lsl	x9, x6, x1
   209e8:	add	w1, w1, #0x2
   209ec:	lsl	x8, x6, x2
   209f0:	csel	x9, xzr, x9, ge	// ge = tcont
   209f4:	csel	x8, x8, xzr, ge	// ge = tcont
   209f8:	cmp	w10, #0x0
   209fc:	lsl	x2, x6, x10
   20a00:	csel	x2, x2, xzr, ge	// ge = tcont
   20a04:	lsl	x1, x6, x1
   20a08:	csel	x1, xzr, x1, ge	// ge = tcont
   20a0c:	orr	x1, x1, x9
   20a10:	orr	x2, x2, x8
   20a14:	and	x3, x4, x3
   20a18:	and	x5, x7, x5
   20a1c:	and	x1, x1, x12
   20a20:	and	x2, x2, x13
   20a24:	mov	x4, x3
   20a28:	mov	x7, x5
   20a2c:	orr	x1, x1, x2
   20a30:	cbz	x1, 20a3c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a74>
   20a34:	bic	x19, x19, x9
   20a38:	bic	x21, x21, x8
   20a3c:	orr	x3, x3, x5
   20a40:	cbnz	x3, 209b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19ec>
   20a44:	orr	x1, x19, x21
   20a48:	cbnz	x1, 1f6f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   20a4c:	b	1f824 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   20a50:	mov	x3, x19
   20a54:	mov	x5, x21
   20a58:	mov	x6, #0x1                   	// #1
   20a5c:	rbit	x1, x5
   20a60:	rbit	x2, x3
   20a64:	clz	x1, x1
   20a68:	cmp	x3, #0x0
   20a6c:	clz	x2, x2
   20a70:	add	w1, w1, #0x40
   20a74:	csel	w1, w1, w2, eq	// eq = none
   20a78:	subs	x2, x3, #0x1
   20a7c:	sub	w8, w1, #0x40
   20a80:	sbc	x4, x5, xzr
   20a84:	cmp	w8, #0x0
   20a88:	lsl	x1, x6, x1
   20a8c:	lsl	x7, x6, x8
   20a90:	csel	x1, xzr, x1, ge	// ge = tcont
   20a94:	csel	x7, x7, xzr, ge	// ge = tcont
   20a98:	and	x2, x3, x2
   20a9c:	and	x4, x5, x4
   20aa0:	and	x8, x1, x12
   20aa4:	and	x9, x7, x13
   20aa8:	mov	x3, x2
   20aac:	mov	x5, x4
   20ab0:	orr	x8, x8, x9
   20ab4:	cbz	x8, 20ac0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1af8>
   20ab8:	bic	x19, x19, x1
   20abc:	bic	x21, x21, x7
   20ac0:	orr	x2, x2, x4
   20ac4:	cbnz	x2, 20a5c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a94>
   20ac8:	orr	x1, x19, x21
   20acc:	cbnz	x1, 1f6f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   20ad0:	b	1f824 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   20ad4:	nop
   20ad8:	mov	x7, x19
   20adc:	mov	x17, x21
   20ae0:	mov	x14, #0x1                   	// #1
   20ae4:	rbit	x1, x17
   20ae8:	rbit	x2, x7
   20aec:	clz	x1, x1
   20af0:	cmp	x7, #0x0
   20af4:	clz	x2, x2
   20af8:	add	w1, w1, #0x40
   20afc:	csel	w1, w1, w2, eq	// eq = none
   20b00:	subs	x8, x7, #0x1
   20b04:	sub	w2, w1, #0x40
   20b08:	sub	w9, w1, #0x3e
   20b0c:	sbc	x6, x17, xzr
   20b10:	cmp	w2, #0x0
   20b14:	lsl	x4, x14, x2
   20b18:	add	w2, w1, #0x2
   20b1c:	sub	w10, w1, #0x3f
   20b20:	csel	x4, x4, xzr, ge	// ge = tcont
   20b24:	lsl	x5, x14, x1
   20b28:	add	w1, w1, #0x1
   20b2c:	csel	x5, xzr, x5, ge	// ge = tcont
   20b30:	cmp	w9, #0x0
   20b34:	lsl	x3, x14, x9
   20b38:	csel	x3, x3, xzr, ge	// ge = tcont
   20b3c:	lsl	x2, x14, x2
   20b40:	csel	x2, xzr, x2, ge	// ge = tcont
   20b44:	cmp	w10, #0x0
   20b48:	lsl	x9, x14, x10
   20b4c:	lsl	x1, x14, x1
   20b50:	csel	x9, x9, xzr, ge	// ge = tcont
   20b54:	csel	x1, xzr, x1, ge	// ge = tcont
   20b58:	and	x6, x17, x6
   20b5c:	orr	x1, x2, x1
   20b60:	orr	x2, x3, x9
   20b64:	orr	x1, x1, x5
   20b68:	orr	x2, x2, x4
   20b6c:	and	x3, x7, x8
   20b70:	and	x1, x1, x12
   20b74:	and	x2, x2, x13
   20b78:	mov	x7, x3
   20b7c:	mov	x17, x6
   20b80:	orr	x1, x1, x2
   20b84:	cbz	x1, 20b90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1bc8>
   20b88:	bic	x19, x19, x5
   20b8c:	bic	x21, x21, x4
   20b90:	orr	x3, x3, x6
   20b94:	cbnz	x3, 20ae4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b1c>
   20b98:	orr	x1, x19, x21
   20b9c:	cbnz	x1, 1f6f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   20ba0:	b	1f824 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   20ba4:	nop
   20ba8:	udiv	w2, w0, w1
   20bac:	ldp	w5, w6, [x26, #4]
   20bb0:	msub	w0, w2, w1, w0
   20bb4:	mul	w0, w0, w6
   20bb8:	madd	w0, w2, w5, w0
   20bbc:	add	w1, w0, w4
   20bc0:	b	1fd50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd88>
   20bc4:	nop
   20bc8:	ldr	x1, [x23, #16]
   20bcc:	str	wzr, [x23, #12]
   20bd0:	sub	x0, x1, #0x1
   20bd4:	and	x0, x0, x1
   20bd8:	str	x0, [x23, #16]
   20bdc:	b	1fdec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe24>
   20be0:	ldr	x2, [x29, #256]
   20be4:	mov	w1, #0x18                  	// #24
   20be8:	ldr	x3, [x29, #280]
   20bec:	mov	x23, x22
   20bf0:	mov	x24, x25
   20bf4:	ldr	w0, [x2]
   20bf8:	umaddl	x0, w0, w1, x3
   20bfc:	ldr	w0, [x0, #8]
   20c00:	str	w0, [x2]
   20c04:	cmn	w0, #0x1
   20c08:	b.ne	20c10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c48>  // b.any
   20c0c:	str	w0, [x2, #4]
   20c10:	ldr	x1, [x29, #248]
   20c14:	ldr	w0, [x1, #2192]
   20c18:	add	w0, w0, #0x1
   20c1c:	str	w0, [x1, #2192]
   20c20:	ldr	x0, [x29, #272]
   20c24:	ldr	w0, [x0, #8]
   20c28:	cmn	w0, #0x1
   20c2c:	ldr	x0, [x29, #224]
   20c30:	str	x0, [x29, #256]
   20c34:	b.ne	1fcb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xce8>  // b.any
   20c38:	ldr	x0, [x29, #272]
   20c3c:	ldr	w0, [x0, #32]
   20c40:	cmn	w0, #0x1
   20c44:	b.eq	21b00 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b38>  // b.none
   20c48:	ldr	x0, [x29, #184]
   20c4c:	str	x0, [x29, #256]
   20c50:	b	1fcb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xce8>
   20c54:	nop
   20c58:	ldrb	w3, [x26, #33]
   20c5c:	mov	w4, w0
   20c60:	mov	w0, w4
   20c64:	cbnz	w3, 1fd08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd40>
   20c68:	ldr	x0, [x29, #288]
   20c6c:	ubfiz	x0, x0, #5, #32
   20c70:	add	x1, x1, x0
   20c74:	ldr	w0, [x1, #20]
   20c78:	add	w1, w4, w2
   20c7c:	cmp	w4, w0
   20c80:	sub	w1, w1, w0
   20c84:	sub	w0, w4, w0
   20c88:	csel	w0, w0, w1, cs	// cs = hs, nlast
   20c8c:	b	1fd08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd40>
   20c90:	ldr	x0, [x29, #272]
   20c94:	ldr	w0, [x0, #24]
   20c98:	cmn	w0, #0x1
   20c9c:	b.eq	21b40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b78>  // b.none
   20ca0:	ldr	x0, [x29, #272]
   20ca4:	ldr	w0, [x0]
   20ca8:	ldr	x4, [x29, #216]
   20cac:	ldp	x5, x3, [x4, #16]
   20cb0:	ldp	x2, x1, [x4, #64]
   20cb4:	ldr	x27, [x4, #48]
   20cb8:	ldr	x4, [x4, #56]
   20cbc:	and	x1, x1, x3
   20cc0:	and	x2, x2, x5
   20cc4:	orr	x4, x4, x1
   20cc8:	ldr	x1, [x29, #384]
   20ccc:	orr	x27, x27, x2
   20cd0:	bic	x1, x5, x1
   20cd4:	bic	x27, x1, x27
   20cd8:	ldr	x1, [x29, #392]
   20cdc:	bic	x1, x3, x1
   20ce0:	bic	x24, x1, x4
   20ce4:	orr	x1, x27, x24
   20ce8:	cbz	x1, 21a34 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a6c>
   20cec:	mov	x1, x24
   20cf0:	mov	x24, x27
   20cf4:	mov	x27, x1
   20cf8:	ldr	x1, [x29, #272]
   20cfc:	str	x1, [x29, #256]
   20d00:	mov	w21, #0x0                   	// #0
   20d04:	ldr	x23, [x29, #144]
   20d08:	cmn	w0, #0x1
   20d0c:	b.eq	212b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x22f0>  // b.none
   20d10:	mov	w1, #0x18                  	// #24
   20d14:	ldr	x3, [x20, #32]
   20d18:	ldr	w4, [x29, #316]
   20d1c:	mov	w9, #0x2c                  	// #44
   20d20:	umull	x0, w0, w1
   20d24:	ldr	x1, [x20, #8]
   20d28:	str	w4, [x29, #296]
   20d2c:	mov	w19, w4
   20d30:	ldr	w2, [x1, #12]
   20d34:	ldr	x1, [x29, #280]
   20d38:	add	x28, x1, x0
   20d3c:	ldr	w0, [x1, x0]
   20d40:	str	w0, [x29, #288]
   20d44:	ldr	x1, [x20, #64]
   20d48:	ldr	w0, [x28, #4]
   20d4c:	umaddl	x26, w0, w9, x3
   20d50:	cbz	x1, 20d60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d98>
   20d54:	ldr	w3, [x26, #28]
   20d58:	cmp	w3, #0x1
   20d5c:	b.eq	212d4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x230c>  // b.none
   20d60:	madd	w0, w0, w2, w19
   20d64:	ldr	x19, [x20, #56]
   20d68:	mov	x22, x23
   20d6c:	mov	x25, x27
   20d70:	mov	x23, x28
   20d74:	add	x19, x19, x0, lsl #4
   20d78:	ldr	x0, [x28, #16]
   20d7c:	cbz	x0, 21260 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2298>
   20d80:	ldr	w1, [x26, #12]
   20d84:	rbit	x0, x0
   20d88:	ldr	x2, [x29, #288]
   20d8c:	clz	x0, x0
   20d90:	ldr	w4, [x26]
   20d94:	bfxil	x22, x2, #0, #32
   20d98:	add	w2, w4, w0
   20d9c:	cbnz	w1, 21228 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2260>
   20da0:	ldr	x0, [x20, #48]
   20da4:	ldr	w1, [x0, x2, lsl #2]
   20da8:	bfi	x22, x1, #32, #32
   20dac:	mov	x0, x20
   20db0:	mov	x1, x22
   20db4:	bl	1ace0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   20db8:	rbit	x2, x25
   20dbc:	rbit	x1, x24
   20dc0:	clz	x2, x2
   20dc4:	cmp	x24, #0x0
   20dc8:	clz	x1, x1
   20dcc:	add	w2, w2, #0x40
   20dd0:	csel	w2, w2, w1, eq	// eq = none
   20dd4:	ldr	w6, [x19, #8]
   20dd8:	ldr	w1, [x23, #12]
   20ddc:	subs	x28, x24, #0x1
   20de0:	ldr	x10, [x20]
   20de4:	mov	x3, x0
   20de8:	add	w6, w6, w1
   20dec:	ldr	w1, [x29, #296]
   20df0:	ldr	x0, [x29, #304]
   20df4:	sbfiz	x7, x21, #5, #32
   20df8:	strb	wzr, [sp]
   20dfc:	sbc	x27, x25, xzr
   20e00:	add	x7, x0, x7
   20e04:	mov	w5, #0x1                   	// #1
   20e08:	mov	w4, #0x0                   	// #0
   20e0c:	mov	x0, x10
   20e10:	bl	2ad10 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   20e14:	and	x28, x24, x28
   20e18:	ldr	w1, [x23, #12]
   20e1c:	and	x27, x25, x27
   20e20:	ldr	w2, [x19, #12]
   20e24:	mov	x24, x28
   20e28:	add	w1, w1, #0x1
   20e2c:	str	w1, [x23, #12]
   20e30:	mov	x25, x27
   20e34:	add	w21, w21, w0
   20e38:	cmp	w1, w2
   20e3c:	b.eq	21248 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2280>  // b.none
   20e40:	ldr	x0, [x23, #16]
   20e44:	orr	x28, x28, x27
   20e48:	cbnz	x28, 20d7c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1db4>
   20e4c:	str	x22, [x29, #144]
   20e50:	cbnz	x0, 20e88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ec0>
   20e54:	ldr	x2, [x29, #256]
   20e58:	mov	w1, #0x18                  	// #24
   20e5c:	ldr	x3, [x29, #280]
   20e60:	ldr	w0, [x2]
   20e64:	umaddl	x0, w0, w1, x3
   20e68:	ldr	w0, [x0, #8]
   20e6c:	str	w0, [x2]
   20e70:	cmn	w0, #0x1
   20e74:	b.eq	223cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3404>  // b.none
   20e78:	ldr	x1, [x29, #248]
   20e7c:	ldr	w0, [x1, #2192]
   20e80:	add	w0, w0, #0x1
   20e84:	str	w0, [x1, #2192]
   20e88:	cbz	w21, 21a34 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a6c>
   20e8c:	dsb	st
   20e90:	ldr	x24, [x29, #360]
   20e94:	mov	x22, #0x0                   	// #0
   20e98:	ldr	x0, [x24, #16]
   20e9c:	cbz	x0, 20ea8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ee0>
   20ea0:	bl	bb90 <get_sys_cnt_aicpu()>
   20ea4:	mov	x22, x0
   20ea8:	cmp	w21, #0x0
   20eac:	b.le	20f50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f88>
   20eb0:	ldr	x0, [x29, #376]
   20eb4:	sub	w21, w21, #0x1
   20eb8:	add	x19, x24, #0x20
   20ebc:	ldr	w27, [x0]
   20ec0:	mov	w0, #0x20                  	// #32
   20ec4:	umaddl	x19, w21, w0, x19
   20ec8:	mov	x21, #0x3e0                 	// #992
   20ecc:	lsl	w0, w27, #4
   20ed0:	add	x21, x21, w0, sxtw #4
   20ed4:	b	20ef0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f28>
   20ed8:	ldr	w1, [x24, #8]
   20edc:	ldr	x0, [x24], #32
   20ee0:	add	x0, x0, #0xa0
   20ee4:	bl	ac88 <reg_store_release(unsigned int volatile*, unsigned int)>
   20ee8:	cmp	x19, x24
   20eec:	b.eq	20f50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f88>  // b.none
   20ef0:	ldr	x0, [x24, #16]
   20ef4:	cbz	x0, 20efc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f34>
   20ef8:	str	x22, [x0]
   20efc:	ldr	w25, [x24, #24]
   20f00:	cmp	w25, #0xf
   20f04:	b.hi	20ed8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f10>  // b.pmore
   20f08:	bl	15dd8 <get_platform_phase_base>
   20f0c:	cmp	x0, #0x0
   20f10:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   20f14:	b.hi	20ed8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f10>  // b.pmore
   20f18:	adds	x26, x0, x21
   20f1c:	b.eq	20ed8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f10>  // b.none
   20f20:	sbfiz	x25, x25, #4, #32
   20f24:	bl	bb90 <get_sys_cnt_aicpu()>
   20f28:	ldr	x1, [x26, x25]
   20f2c:	cmp	x0, x1
   20f30:	b.cs	20ed8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f10>  // b.hs, b.nlast
   20f34:	ldr	w1, [x24, #8]
   20f38:	str	x0, [x26, x25]
   20f3c:	ldr	x0, [x24], #32
   20f40:	add	x0, x0, #0xa0
   20f44:	bl	ac88 <reg_store_release(unsigned int volatile*, unsigned int)>
   20f48:	cmp	x19, x24
   20f4c:	b.ne	20ef0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f28>  // b.any
   20f50:	mov	w1, #0x1                   	// #1
   20f54:	ldrb	w0, [x29, #335]
   20f58:	orr	w1, w1, w0
   20f5c:	ldr	x0, [x29, #272]
   20f60:	strb	w1, [x29, #335]
   20f64:	ldr	w0, [x0, #32]
   20f68:	cmn	w0, #0x1
   20f6c:	b.eq	21a54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a8c>  // b.none
   20f70:	ldr	x0, [x29, #272]
   20f74:	ldr	w0, [x0, #8]
   20f78:	ldr	x5, [x29, #216]
   20f7c:	ldr	x2, [x29, #384]
   20f80:	ldp	x27, x4, [x5, #48]
   20f84:	ldr	x1, [x5, #64]
   20f88:	ldr	x3, [x5, #32]
   20f8c:	orr	x27, x27, x1
   20f90:	ldr	x1, [x5, #72]
   20f94:	bic	x2, x3, x2
   20f98:	bic	x27, x2, x27
   20f9c:	orr	x4, x4, x1
   20fa0:	ldr	x2, [x5, #40]
   20fa4:	ldr	x1, [x29, #392]
   20fa8:	bic	x1, x2, x1
   20fac:	bic	x24, x1, x4
   20fb0:	orr	x1, x27, x24
   20fb4:	cbz	x1, 21a2c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a64>
   20fb8:	cmn	w0, #0x1
   20fbc:	ldr	x0, [x29, #224]
   20fc0:	str	x0, [x29, #256]
   20fc4:	mov	w21, #0x0                   	// #0
   20fc8:	ldr	x23, [x29, #136]
   20fcc:	b.eq	21998 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29d0>  // b.none
   20fd0:	ldr	w0, [x0]
   20fd4:	mov	w1, #0x18                  	// #24
   20fd8:	ldr	x3, [x20, #32]
   20fdc:	mov	w9, #0x2c                  	// #44
   20fe0:	ldr	w4, [x29, #316]
   20fe4:	str	w4, [x29, #296]
   20fe8:	umull	x0, w0, w1
   20fec:	ldr	x1, [x20, #8]
   20ff0:	mov	w19, w4
   20ff4:	ldr	w2, [x1, #12]
   20ff8:	ldr	x1, [x29, #280]
   20ffc:	add	x28, x1, x0
   21000:	ldr	w0, [x1, x0]
   21004:	str	w0, [x29, #288]
   21008:	ldr	x1, [x20, #64]
   2100c:	ldr	w0, [x28, #4]
   21010:	umaddl	x26, w0, w9, x3
   21014:	cbz	x1, 21024 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x205c>
   21018:	ldr	w3, [x26, #28]
   2101c:	cmp	w3, #0x1
   21020:	b.eq	219b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29ec>  // b.none
   21024:	madd	w0, w0, w2, w19
   21028:	ldr	x19, [x20, #56]
   2102c:	mov	x22, x23
   21030:	mov	x25, x24
   21034:	mov	x23, x28
   21038:	add	x19, x19, x0, lsl #4
   2103c:	ldr	x0, [x28, #16]
   21040:	cbz	x0, 21940 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2978>
   21044:	ldr	w1, [x26, #12]
   21048:	rbit	x0, x0
   2104c:	ldr	x2, [x29, #288]
   21050:	clz	x0, x0
   21054:	ldr	w4, [x26]
   21058:	bfxil	x22, x2, #0, #32
   2105c:	add	w2, w4, w0
   21060:	cbnz	w1, 21908 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2940>
   21064:	ldr	x0, [x20, #48]
   21068:	ldr	w1, [x0, x2, lsl #2]
   2106c:	bfi	x22, x1, #32, #32
   21070:	mov	x0, x20
   21074:	mov	x1, x22
   21078:	bl	1ace0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   2107c:	rbit	x2, x25
   21080:	rbit	x1, x27
   21084:	clz	x2, x2
   21088:	cmp	x27, #0x0
   2108c:	clz	x1, x1
   21090:	add	w2, w2, #0x40
   21094:	csel	w2, w2, w1, eq	// eq = none
   21098:	ldr	w6, [x19, #8]
   2109c:	ldr	w1, [x23, #12]
   210a0:	subs	x28, x27, #0x1
   210a4:	ldr	x10, [x20]
   210a8:	mov	x3, x0
   210ac:	add	w6, w6, w1
   210b0:	ldr	w1, [x29, #296]
   210b4:	ldr	x0, [x29, #304]
   210b8:	sbfiz	x7, x21, #5, #32
   210bc:	strb	wzr, [sp]
   210c0:	sbc	x24, x25, xzr
   210c4:	mov	w5, #0x1                   	// #1
   210c8:	add	x7, x0, x7
   210cc:	mov	w4, w5
   210d0:	mov	x0, x10
   210d4:	bl	2ad10 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   210d8:	and	x28, x27, x28
   210dc:	ldr	w1, [x23, #12]
   210e0:	and	x24, x25, x24
   210e4:	ldr	w2, [x19, #12]
   210e8:	mov	x27, x28
   210ec:	add	w1, w1, #0x1
   210f0:	str	w1, [x23, #12]
   210f4:	mov	x25, x24
   210f8:	add	w21, w21, w0
   210fc:	cmp	w1, w2
   21100:	b.eq	21928 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2960>  // b.none
   21104:	ldr	x0, [x23, #16]
   21108:	orr	x28, x28, x24
   2110c:	cbnz	x28, 21040 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2078>
   21110:	str	x22, [x29, #136]
   21114:	cbnz	x0, 2114c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2184>
   21118:	ldr	x2, [x29, #256]
   2111c:	mov	w1, #0x18                  	// #24
   21120:	ldr	x3, [x29, #280]
   21124:	ldr	w0, [x2]
   21128:	umaddl	x0, w0, w1, x3
   2112c:	ldr	w0, [x0, #8]
   21130:	str	w0, [x2]
   21134:	cmn	w0, #0x1
   21138:	b.eq	223b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x33ec>  // b.none
   2113c:	ldr	x1, [x29, #248]
   21140:	ldr	w0, [x1, #2192]
   21144:	add	w0, w0, #0x1
   21148:	str	w0, [x1, #2192]
   2114c:	cbz	w21, 21a2c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a64>
   21150:	dsb	st
   21154:	ldr	x24, [x29, #360]
   21158:	mov	x22, #0x0                   	// #0
   2115c:	ldr	x0, [x24, #16]
   21160:	cbz	x0, 2116c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21a4>
   21164:	bl	bb90 <get_sys_cnt_aicpu()>
   21168:	mov	x22, x0
   2116c:	cmp	w21, #0x0
   21170:	b.le	21214 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x224c>
   21174:	ldr	x0, [x29, #376]
   21178:	sub	w21, w21, #0x1
   2117c:	add	x19, x24, #0x20
   21180:	ldr	w27, [x0]
   21184:	mov	w0, #0x20                  	// #32
   21188:	umaddl	x19, w21, w0, x19
   2118c:	mov	x21, #0x3e0                 	// #992
   21190:	lsl	w0, w27, #4
   21194:	add	x21, x21, w0, sxtw #4
   21198:	b	211b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21ec>
   2119c:	ldr	w1, [x24, #8]
   211a0:	ldr	x0, [x24], #32
   211a4:	add	x0, x0, #0xa0
   211a8:	bl	ac88 <reg_store_release(unsigned int volatile*, unsigned int)>
   211ac:	cmp	x24, x19
   211b0:	b.eq	21214 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x224c>  // b.none
   211b4:	ldr	x0, [x24, #16]
   211b8:	cbz	x0, 211c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21f8>
   211bc:	str	x22, [x0]
   211c0:	ldr	w25, [x24, #24]
   211c4:	cmp	w25, #0xf
   211c8:	b.hi	2119c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21d4>  // b.pmore
   211cc:	bl	15dd8 <get_platform_phase_base>
   211d0:	cmp	x0, #0x0
   211d4:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   211d8:	b.hi	2119c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21d4>  // b.pmore
   211dc:	adds	x26, x0, x21
   211e0:	b.eq	2119c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21d4>  // b.none
   211e4:	sbfiz	x25, x25, #4, #32
   211e8:	bl	bb90 <get_sys_cnt_aicpu()>
   211ec:	ldr	x1, [x26, x25]
   211f0:	cmp	x0, x1
   211f4:	b.cs	2119c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21d4>  // b.hs, b.nlast
   211f8:	ldr	w1, [x24, #8]
   211fc:	str	x0, [x26, x25]
   21200:	ldr	x0, [x24], #32
   21204:	add	x0, x0, #0xa0
   21208:	bl	ac88 <reg_store_release(unsigned int volatile*, unsigned int)>
   2120c:	cmp	x24, x19
   21210:	b.ne	211b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21ec>  // b.any
   21214:	mov	w1, #0x1                   	// #1
   21218:	ldrb	w0, [x29, #335]
   2121c:	orr	w0, w0, w1
   21220:	strb	w0, [x29, #335]
   21224:	b	1ff10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf48>
   21228:	udiv	w2, w0, w1
   2122c:	ldp	w5, w6, [x26, #4]
   21230:	msub	w0, w2, w1, w0
   21234:	mul	w0, w0, w6
   21238:	madd	w0, w2, w5, w0
   2123c:	add	w1, w0, w4
   21240:	b	20da8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1de0>
   21244:	nop
   21248:	ldr	x1, [x23, #16]
   2124c:	str	wzr, [x23, #12]
   21250:	sub	x0, x1, #0x1
   21254:	and	x0, x0, x1
   21258:	str	x0, [x23, #16]
   2125c:	b	20e44 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e7c>
   21260:	ldr	x2, [x29, #256]
   21264:	mov	w1, #0x18                  	// #24
   21268:	ldr	x3, [x29, #280]
   2126c:	mov	x23, x22
   21270:	mov	x27, x25
   21274:	ldr	w0, [x2]
   21278:	umaddl	x0, w0, w1, x3
   2127c:	ldr	w0, [x0, #8]
   21280:	str	w0, [x2]
   21284:	cmn	w0, #0x1
   21288:	b.ne	21290 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x22c8>  // b.any
   2128c:	str	w0, [x2, #4]
   21290:	ldr	x1, [x29, #248]
   21294:	ldr	w0, [x1, #2192]
   21298:	add	w0, w0, #0x1
   2129c:	str	w0, [x1, #2192]
   212a0:	ldr	x0, [x29, #272]
   212a4:	ldr	x1, [x29, #272]
   212a8:	str	x1, [x29, #256]
   212ac:	ldr	w0, [x0]
   212b0:	cmn	w0, #0x1
   212b4:	b.ne	20d10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d48>  // b.any
   212b8:	ldr	w0, [x1, #24]
   212bc:	cmn	w0, #0x1
   212c0:	b.eq	21d44 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d7c>  // b.none
   212c4:	ldr	x1, [x29, #176]
   212c8:	str	x1, [x29, #256]
   212cc:	ldr	w0, [x1]
   212d0:	b	20d10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d48>
   212d4:	ldrb	w3, [x26, #33]
   212d8:	mov	w4, w4
   212dc:	mov	w19, w4
   212e0:	cbnz	w3, 20d60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d98>
   212e4:	ldr	x3, [x29, #288]
   212e8:	add	w19, w4, w2
   212ec:	ubfiz	x3, x3, #5, #32
   212f0:	add	x1, x1, x3
   212f4:	ldr	w1, [x1, #20]
   212f8:	cmp	w4, w1
   212fc:	sub	w19, w19, w1
   21300:	sub	w1, w4, w1
   21304:	csel	w19, w1, w19, cs	// cs = hs, nlast
   21308:	b	20d60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d98>
   2130c:	ldr	x2, [x29, #272]
   21310:	mov	w1, #0x0                   	// #0
   21314:	ldrb	w0, [x29, #335]
   21318:	orr	w0, w1, w0
   2131c:	strb	w0, [x29, #335]
   21320:	ldr	w2, [x2, #32]
   21324:	cmn	w2, #0x1
   21328:	b.ne	1fc60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc98>  // b.any
   2132c:	ldr	w0, [x29, #316]
   21330:	mov	w1, #0xc0                  	// #192
   21334:	umaddl	x0, w0, w1, x20
   21338:	add	x0, x0, #0x2c0
   2133c:	ldr	w1, [x0]
   21340:	cmn	w1, #0x1
   21344:	b.eq	213b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23ec>  // b.none
   21348:	ldaxr	w5, [x0]
   2134c:	stxr	w1, w2, [x0]
   21350:	cbnz	w1, 21348 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2380>
   21354:	cmn	w5, #0x1
   21358:	b.eq	213b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23ec>  // b.none
   2135c:	mov	w0, w5
   21360:	mov	w4, #0x18                  	// #24
   21364:	ldr	x6, [x29, #280]
   21368:	b	21370 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23a8>
   2136c:	mov	w0, w3
   21370:	umaddl	x1, w0, w4, x6
   21374:	ldr	w3, [x1, #8]
   21378:	str	w2, [x1, #8]
   2137c:	mov	w2, w0
   21380:	cmn	w3, #0x1
   21384:	b.ne	2136c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23a4>  // b.any
   21388:	ldr	x1, [x29, #272]
   2138c:	ldr	w1, [x1, #32]
   21390:	cmn	w1, #0x1
   21394:	ldr	x1, [x29, #272]
   21398:	b.eq	21e8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ec4>  // b.none
   2139c:	ldr	w1, [x1, #36]
   213a0:	ldr	x2, [x29, #280]
   213a4:	umaddl	x4, w1, w4, x2
   213a8:	str	w0, [x4, #8]
   213ac:	ldr	x0, [x29, #272]
   213b0:	str	w5, [x0, #36]
   213b4:	ldr	x1, [x29, #272]
   213b8:	ldr	w0, [x1, #8]
   213bc:	cmn	w0, #0x1
   213c0:	b.ne	1fc68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xca0>  // b.any
   213c4:	ldr	w1, [x1, #32]
   213c8:	cmn	w1, #0x1
   213cc:	mov	w1, #0x0                   	// #0
   213d0:	b.eq	1fefc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf34>  // b.none
   213d4:	b	1fc68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xca0>
   213d8:	mov	w1, #0x0                   	// #0
   213dc:	b	1fefc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf34>
   213e0:	ldr	x1, [x29, #272]
   213e4:	ldr	w1, [x1, #40]
   213e8:	cmn	w1, #0x1
   213ec:	mov	w1, #0x0                   	// #0
   213f0:	b.ne	1f3e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x418>  // b.any
   213f4:	ldr	x0, [x29, #272]
   213f8:	ldrb	w2, [x29, #335]
   213fc:	orr	w1, w1, w2
   21400:	strb	w1, [x29, #335]
   21404:	ldr	w0, [x0, #24]
   21408:	cmn	w0, #0x1
   2140c:	b.ne	1f98c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9c4>  // b.any
   21410:	ldr	w1, [x29, #316]
   21414:	mov	w2, #0xc0                  	// #192
   21418:	umaddl	x1, w1, w2, x20
   2141c:	add	x1, x1, #0x280
   21420:	ldr	w2, [x1]
   21424:	cmn	w2, #0x1
   21428:	b.eq	21498 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24d0>  // b.none
   2142c:	ldaxr	w5, [x1]
   21430:	stxr	w2, w0, [x1]
   21434:	cbnz	w2, 2142c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2464>
   21438:	cmn	w5, #0x1
   2143c:	b.eq	21498 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24d0>  // b.none
   21440:	mov	w1, w5
   21444:	mov	w4, #0x18                  	// #24
   21448:	ldr	x6, [x29, #280]
   2144c:	b	21454 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x248c>
   21450:	mov	w1, w3
   21454:	umaddl	x2, w1, w4, x6
   21458:	ldr	w3, [x2, #8]
   2145c:	str	w0, [x2, #8]
   21460:	mov	w0, w1
   21464:	cmn	w3, #0x1
   21468:	b.ne	21450 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2488>  // b.any
   2146c:	ldr	x0, [x29, #272]
   21470:	ldr	w0, [x0, #24]
   21474:	cmn	w0, #0x1
   21478:	ldr	x0, [x29, #272]
   2147c:	b.eq	21e78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2eb0>  // b.none
   21480:	ldr	w0, [x0, #28]
   21484:	ldr	x2, [x29, #280]
   21488:	umaddl	x4, w0, w4, x2
   2148c:	ldr	x0, [x29, #272]
   21490:	str	w1, [x4, #8]
   21494:	str	w5, [x0, #28]
   21498:	ldr	x1, [x29, #272]
   2149c:	ldr	w0, [x1]
   214a0:	cmn	w0, #0x1
   214a4:	b.ne	1f994 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>  // b.any
   214a8:	ldr	w1, [x1, #24]
   214ac:	cmn	w1, #0x1
   214b0:	mov	w1, #0x0                   	// #0
   214b4:	b.eq	1fc44 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc7c>  // b.none
   214b8:	b	1f994 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>
   214bc:	nop
   214c0:	ldr	w1, [x29, #160]
   214c4:	add	x0, x20, #0x1c4
   214c8:	cbz	w1, 2178c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27c4>
   214cc:	ldar	w0, [x0]
   214d0:	ldr	w1, [x29, #312]
   214d4:	str	w1, [x29, #132]
   214d8:	cmp	w1, w0
   214dc:	mov	w0, #0x1                   	// #1
   214e0:	str	w0, [x29, #160]
   214e4:	b.ne	1f3c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3f8>  // b.any
   214e8:	ldr	w0, [x29, #116]
   214ec:	cbz	w0, 215bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x25f4>
   214f0:	ldr	x0, [x29, #2768]
   214f4:	mov	x19, #0x0                   	// #0
   214f8:	cbz	x0, 21504 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x253c>
   214fc:	bl	bb90 <get_sys_cnt_aicpu()>
   21500:	mov	x19, x0
   21504:	ldr	w0, [x29, #116]
   21508:	cmp	w0, #0x0
   2150c:	b.le	215bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x25f4>
   21510:	add	x25, x29, #0xac0
   21514:	sub	w0, w0, #0x1
   21518:	add	x26, x25, #0x20
   2151c:	ldr	w22, [x29, #316]
   21520:	mov	w21, #0x20                  	// #32
   21524:	mov	x24, #0x3e0                 	// #992
   21528:	umaddl	x21, w0, w21, x26
   2152c:	lsl	w0, w22, #4
   21530:	add	x24, x24, w0, sxtw #4
   21534:	b	21558 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2590>
   21538:	ldr	w1, [x25, #8]
   2153c:	ldr	x0, [x25]
   21540:	mov	x25, x26
   21544:	add	x0, x0, #0xa0
   21548:	bl	ac88 <reg_store_release(unsigned int volatile*, unsigned int)>
   2154c:	cmp	x21, x26
   21550:	b.eq	215bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x25f4>  // b.none
   21554:	add	x26, x26, #0x20
   21558:	ldr	x0, [x25, #16]
   2155c:	cbz	x0, 21564 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x259c>
   21560:	str	x19, [x0]
   21564:	ldr	w27, [x25, #24]
   21568:	cmp	w27, #0xf
   2156c:	b.hi	21538 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2570>  // b.pmore
   21570:	bl	15dd8 <get_platform_phase_base>
   21574:	cmp	x0, #0x0
   21578:	ccmp	w22, #0x5, #0x2, ne	// ne = any
   2157c:	b.hi	21538 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2570>  // b.pmore
   21580:	adds	x28, x0, x24
   21584:	b.eq	21538 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2570>  // b.none
   21588:	sbfiz	x27, x27, #4, #32
   2158c:	bl	bb90 <get_sys_cnt_aicpu()>
   21590:	ldr	x1, [x28, x27]
   21594:	cmp	x0, x1
   21598:	b.cs	21538 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2570>  // b.hs, b.nlast
   2159c:	ldr	w1, [x25, #8]
   215a0:	str	x0, [x28, x27]
   215a4:	ldr	x0, [x25]
   215a8:	mov	x25, x26
   215ac:	add	x0, x0, #0xa0
   215b0:	bl	ac88 <reg_store_release(unsigned int volatile*, unsigned int)>
   215b4:	cmp	x21, x26
   215b8:	b.ne	21554 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x258c>  // b.any
   215bc:	ldr	x2, [x29, #248]
   215c0:	ldr	x0, [x29, #296]
   215c4:	stp	xzr, xzr, [x29, #384]
   215c8:	ldr	w1, [x0, #12]
   215cc:	ldr	w0, [x2, #2196]
   215d0:	add	w0, w0, w1
   215d4:	str	w0, [x2, #2196]
   215d8:	ldr	x0, [x29, #104]
   215dc:	ldr	w1, [x29, #312]
   215e0:	add	x0, x0, #0x4
   215e4:	stlr	w1, [x0]
   215e8:	ldr	x0, [x29, #272]
   215ec:	str	w1, [x29, #132]
   215f0:	stp	wzr, w1, [x29, #160]
   215f4:	ldr	w0, [x0, #40]
   215f8:	cmn	w0, #0x1
   215fc:	b.ne	1f3d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>  // b.any
   21600:	ldr	w1, [x29, #316]
   21604:	mov	w2, #0xc0                  	// #192
   21608:	umaddl	x1, w1, w2, x20
   2160c:	add	x1, x1, #0x300
   21610:	ldr	w2, [x1]
   21614:	cmn	w2, #0x1
   21618:	b.eq	1f3d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>  // b.none
   2161c:	ldaxr	w5, [x1]
   21620:	stxr	w2, w0, [x1]
   21624:	cbnz	w2, 2161c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2654>
   21628:	cmn	w5, #0x1
   2162c:	b.eq	1f3d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>  // b.none
   21630:	mov	w1, w5
   21634:	mov	w4, #0x18                  	// #24
   21638:	ldr	x6, [x29, #280]
   2163c:	b	21644 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x267c>
   21640:	mov	w1, w3
   21644:	umaddl	x2, w1, w4, x6
   21648:	ldr	w3, [x2, #8]
   2164c:	str	w0, [x2, #8]
   21650:	mov	w0, w1
   21654:	cmn	w3, #0x1
   21658:	b.ne	21640 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2678>  // b.any
   2165c:	ldr	x0, [x29, #272]
   21660:	ldr	w0, [x0, #40]
   21664:	cmn	w0, #0x1
   21668:	ldr	x0, [x29, #272]
   2166c:	b.eq	21e80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2eb8>  // b.none
   21670:	ldr	w0, [x0, #44]
   21674:	ldr	x2, [x29, #280]
   21678:	umaddl	x4, w0, w4, x2
   2167c:	ldr	x0, [x29, #272]
   21680:	str	w1, [x4, #8]
   21684:	str	w5, [x0, #44]
   21688:	b	1f3d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>
   2168c:	mov	x4, x0
   21690:	ldp	x0, x1, [x0, #48]
   21694:	cbnz	w21, 21e98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ed0>
   21698:	ldr	x3, [x4, #32]
   2169c:	and	x0, x3, x0
   216a0:	ldr	x3, [x4, #40]
   216a4:	and	x1, x3, x1
   216a8:	extr	x3, x5, x6, #63
   216ac:	extr	x5, x5, x6, #62
   216b0:	orr	x5, x3, x5
   216b4:	lsl	x3, x6, #2
   216b8:	orr	x6, x3, x6, lsl #1
   216bc:	bic	x6, x6, x0
   216c0:	bic	x5, x5, x1
   216c4:	stp	x6, x5, [x29, #432]
   216c8:	add	x10, x29, #0x1a0
   216cc:	stp	xzr, xzr, [x29, #384]
   216d0:	mov	x4, #0x0                   	// #0
   216d4:	stp	xzr, xzr, [x29, #400]
   216d8:	mov	w9, #0x0                   	// #0
   216dc:	stp	x0, x1, [x29, #416]
   216e0:	mov	x7, #0x0                   	// #0
   216e4:	add	x25, x10, #0x20
   216e8:	mov	x3, #0x1                   	// #1
   216ec:	mov	x5, #0x0                   	// #0
   216f0:	mov	x6, #0x0                   	// #0
   216f4:	add	x13, x10, #0x10
   216f8:	cbz	w2, 21cb8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cf0>
   216fc:	orr	x8, x0, x1
   21700:	cbz	x8, 21ca0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   21704:	cmp	w22, #0x2
   21708:	b.ne	21718 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2750>  // b.any
   2170c:	b	21cd4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d0c>
   21710:	orr	x8, x0, x1
   21714:	cbz	x8, 21c9c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd4>
   21718:	rbit	x8, x1
   2171c:	rbit	x9, x0
   21720:	clz	x8, x8
   21724:	cmp	x0, #0x0
   21728:	clz	x9, x9
   2172c:	add	w8, w8, #0x40
   21730:	csel	w8, w8, w9, eq	// eq = none
   21734:	subs	x12, x0, #0x1
   21738:	sub	w10, w8, #0x40
   2173c:	sbc	x11, x1, xzr
   21740:	cmp	w10, #0x0
   21744:	lsl	x8, x3, x8
   21748:	lsl	x9, x3, x10
   2174c:	csel	x8, xzr, x8, ge	// ge = tcont
   21750:	csel	x9, x9, xzr, ge	// ge = tcont
   21754:	and	x0, x0, x12
   21758:	and	x1, x1, x11
   2175c:	orr	x5, x5, x8
   21760:	orr	x4, x4, x9
   21764:	orr	x7, x7, x8
   21768:	orr	x6, x6, x9
   2176c:	subs	w2, w2, #0x1
   21770:	b.ne	21710 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2748>  // b.any
   21774:	mov	w9, #0x1                   	// #1
   21778:	cmp	x13, x25
   2177c:	b.ne	21ccc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d04>  // b.any
   21780:	cbz	w9, 2178c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27c4>
   21784:	stp	x7, x6, [x29, #384]
   21788:	stp	x5, x4, [x29, #400]
   2178c:	ldr	x1, [x29, #216]
   21790:	ldp	x3, x2, [x1, #16]
   21794:	ldr	x0, [x1, #32]
   21798:	orr	x3, x3, x0
   2179c:	ldr	x0, [x1, #40]
   217a0:	orr	x2, x2, x0
   217a4:	ldp	x0, x1, [x1, #48]
   217a8:	bic	x3, x3, x0
   217ac:	bic	x2, x2, x1
   217b0:	ldp	x0, x1, [x29, #384]
   217b4:	and	x0, x0, x3
   217b8:	and	x1, x1, x2
   217bc:	orr	x0, x0, x1
   217c0:	cbnz	x0, 1f3b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3ec>
   217c4:	ldr	x0, [x29, #296]
   217c8:	ldp	x27, x28, [x29, #400]
   217cc:	ldr	w24, [x0, #8]
   217d0:	orr	x0, x27, x28
   217d4:	cbz	x0, 22600 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3638>
   217d8:	ldr	w21, [x29, #316]
   217dc:	mov	w0, #0x0                   	// #0
   217e0:	mov	x23, x19
   217e4:	add	x22, x29, #0xac0
   217e8:	mov	w19, w0
   217ec:	rbit	x2, x28
   217f0:	rbit	x0, x27
   217f4:	clz	x2, x2
   217f8:	cmp	x27, #0x0
   217fc:	clz	x0, x0
   21800:	add	w2, w2, #0x40
   21804:	csel	w2, w2, w0, eq	// eq = none
   21808:	subs	x25, x27, #0x1
   2180c:	ldrb	w4, [x23, #56]
   21810:	sbc	x26, x28, xzr
   21814:	and	x25, x27, x25
   21818:	and	x26, x28, x26
   2181c:	fmov	d0, x4
   21820:	stp	x25, x26, [x29, #400]
   21824:	mvn	w0, w4
   21828:	mov	x1, x4
   2182c:	and	w3, w0, #0x1
   21830:	mov	x27, x25
   21834:	mov	x28, x26
   21838:	sbfiz	x7, x19, #5, #32
   2183c:	cnt	v0.8b, v0.8b
   21840:	mov	w4, #0x3                   	// #3
   21844:	ldr	x0, [x20]
   21848:	cbz	w1, 21860 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2898>
   2184c:	addv	b0, v0.8b
   21850:	umov	w1, v0.b[0]
   21854:	cmp	w1, #0x1
   21858:	mov	w1, #0x2                   	// #2
   2185c:	csel	w4, w3, w1, eq	// eq = none
   21860:	strb	wzr, [sp]
   21864:	mov	w6, w24
   21868:	add	x7, x22, x7
   2186c:	mov	w5, #0x0                   	// #0
   21870:	mov	x3, x23
   21874:	mov	w1, w21
   21878:	add	w24, w24, #0x1
   2187c:	bl	2ad10 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   21880:	orr	x25, x25, x26
   21884:	add	w19, w19, w0
   21888:	cbnz	x25, 217ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2824>
   2188c:	str	w19, [x29, #116]
   21890:	cbz	w19, 21898 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28d0>
   21894:	dsb	st
   21898:	ldr	w1, [x29, #312]
   2189c:	ldr	x0, [x29, #104]
   218a0:	stlr	w1, [x0]
   218a4:	ldr	x0, [x20, #8]
   218a8:	add	x1, x20, #0x1c8
   218ac:	ldr	w2, [x0, #12]
   218b0:	ldaxr	w0, [x1]
   218b4:	add	w3, w0, #0x1
   218b8:	stlxr	w4, w3, [x1]
   218bc:	cbnz	w4, 218b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28e8>
   218c0:	add	w0, w0, #0x1
   218c4:	cmp	w2, w0
   218c8:	add	x0, x20, #0x1c4
   218cc:	b.ne	214cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2504>  // b.any
   218d0:	ldr	w1, [x29, #312]
   218d4:	stlr	w1, [x0]
   218d8:	b	214cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2504>
   218dc:	ldrb	w7, [x3, #33]
   218e0:	cbnz	w7, 1f1e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x218>
   218e4:	ubfiz	x7, x6, #5, #32
   218e8:	add	x2, x2, x7
   218ec:	add	w7, w22, w5
   218f0:	ldr	w2, [x2, #20]
   218f4:	cmp	w22, w2
   218f8:	sub	w7, w7, w2
   218fc:	sub	w2, w22, w2
   21900:	csel	w8, w2, w7, cs	// cs = hs, nlast
   21904:	b	1f1e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x218>
   21908:	udiv	w2, w0, w1
   2190c:	ldp	w5, w6, [x26, #4]
   21910:	msub	w0, w2, w1, w0
   21914:	mul	w0, w0, w6
   21918:	madd	w0, w2, w5, w0
   2191c:	add	w1, w0, w4
   21920:	b	2106c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x20a4>
   21924:	nop
   21928:	ldr	x1, [x23, #16]
   2192c:	str	wzr, [x23, #12]
   21930:	sub	x0, x1, #0x1
   21934:	and	x0, x0, x1
   21938:	str	x0, [x23, #16]
   2193c:	b	21108 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2140>
   21940:	ldr	x2, [x29, #256]
   21944:	mov	w1, #0x18                  	// #24
   21948:	ldr	x3, [x29, #280]
   2194c:	mov	x23, x22
   21950:	mov	x24, x25
   21954:	ldr	w0, [x2]
   21958:	umaddl	x0, w0, w1, x3
   2195c:	ldr	w0, [x0, #8]
   21960:	str	w0, [x2]
   21964:	cmn	w0, #0x1
   21968:	b.ne	21970 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29a8>  // b.any
   2196c:	str	w0, [x2, #4]
   21970:	ldr	x1, [x29, #248]
   21974:	ldr	w0, [x1, #2192]
   21978:	add	w0, w0, #0x1
   2197c:	str	w0, [x1, #2192]
   21980:	ldr	x0, [x29, #272]
   21984:	ldr	w0, [x0, #8]
   21988:	cmn	w0, #0x1
   2198c:	ldr	x0, [x29, #224]
   21990:	str	x0, [x29, #256]
   21994:	b.ne	20fd0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2008>  // b.any
   21998:	ldr	x0, [x29, #272]
   2199c:	ldr	w0, [x0, #32]
   219a0:	cmn	w0, #0x1
   219a4:	b.eq	21d4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d84>  // b.none
   219a8:	ldr	x0, [x29, #184]
   219ac:	str	x0, [x29, #256]
   219b0:	b	20fd0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2008>
   219b4:	ldrb	w3, [x26, #33]
   219b8:	mov	w4, w4
   219bc:	mov	w19, w4
   219c0:	cbnz	w3, 21024 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x205c>
   219c4:	ldr	x3, [x29, #288]
   219c8:	add	w19, w4, w2
   219cc:	ubfiz	x3, x3, #5, #32
   219d0:	add	x1, x1, x3
   219d4:	ldr	w1, [x1, #20]
   219d8:	cmp	w4, w1
   219dc:	sub	w19, w19, w1
   219e0:	sub	w1, w4, w1
   219e4:	csel	w19, w1, w19, cs	// cs = hs, nlast
   219e8:	b	21024 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x205c>
   219ec:	ldr	w22, [x29, #316]
   219f0:	ldr	x0, [x20]
   219f4:	mov	w3, #0x7                   	// #7
   219f8:	ldr	x1, [x29, #120]
   219fc:	mov	w2, w22
   21a00:	bl	a190 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   21a04:	mov	w0, #0xffffffff            	// #-1
   21a08:	ldp	x19, x20, [sp, #32]
   21a0c:	mov	x16, #0x13d0                	// #5072
   21a10:	ldp	x21, x22, [sp, #48]
   21a14:	ldp	x23, x24, [sp, #64]
   21a18:	ldp	x25, x26, [sp, #80]
   21a1c:	ldp	x27, x28, [sp, #96]
   21a20:	ldp	x29, x30, [sp, #16]
   21a24:	add	sp, sp, x16
   21a28:	ret
   21a2c:	mov	w1, #0x0                   	// #0
   21a30:	b	21218 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2250>
   21a34:	ldrb	w0, [x29, #335]
   21a38:	mov	w1, #0x0                   	// #0
   21a3c:	orr	w1, w1, w0
   21a40:	ldr	x0, [x29, #272]
   21a44:	strb	w1, [x29, #335]
   21a48:	ldr	w0, [x0, #32]
   21a4c:	cmn	w0, #0x1
   21a50:	b.ne	20f70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fa8>  // b.any
   21a54:	ldr	w1, [x29, #316]
   21a58:	mov	w2, #0xc0                  	// #192
   21a5c:	umaddl	x1, w1, w2, x20
   21a60:	add	x1, x1, #0x2c0
   21a64:	ldr	w2, [x1]
   21a68:	cmn	w2, #0x1
   21a6c:	b.eq	21adc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b14>  // b.none
   21a70:	ldaxr	w4, [x1]
   21a74:	stxr	w2, w0, [x1]
   21a78:	cbnz	w2, 21a70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2aa8>
   21a7c:	cmn	w4, #0x1
   21a80:	b.eq	21adc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b14>  // b.none
   21a84:	mov	w1, w4
   21a88:	mov	w5, #0x18                  	// #24
   21a8c:	ldr	x6, [x29, #280]
   21a90:	b	21a98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ad0>
   21a94:	mov	w1, w2
   21a98:	umaddl	x3, w1, w5, x6
   21a9c:	ldr	w2, [x3, #8]
   21aa0:	str	w0, [x3, #8]
   21aa4:	mov	w0, w1
   21aa8:	cmn	w2, #0x1
   21aac:	b.ne	21a94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2acc>  // b.any
   21ab0:	ldr	x0, [x29, #272]
   21ab4:	ldr	w0, [x0, #32]
   21ab8:	cmn	w0, #0x1
   21abc:	ldr	x0, [x29, #272]
   21ac0:	b.eq	2239c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x33d4>  // b.none
   21ac4:	ldr	w0, [x0, #36]
   21ac8:	ldr	x2, [x29, #280]
   21acc:	umaddl	x0, w0, w5, x2
   21ad0:	str	w1, [x0, #8]
   21ad4:	ldr	x0, [x29, #272]
   21ad8:	str	w4, [x0, #36]
   21adc:	ldr	x1, [x29, #272]
   21ae0:	ldr	w0, [x1, #8]
   21ae4:	cmn	w0, #0x1
   21ae8:	b.ne	20f78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fb0>  // b.any
   21aec:	ldr	w1, [x1, #32]
   21af0:	cmn	w1, #0x1
   21af4:	mov	w1, #0x0                   	// #0
   21af8:	b.eq	21218 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2250>  // b.none
   21afc:	b	20f78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fb0>
   21b00:	str	x23, [x29, #200]
   21b04:	b	1fe30 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe68>
   21b08:	str	x23, [x29, #208]
   21b0c:	b	1fb74 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbac>
   21b10:	ldr	x1, [x29, #248]
   21b14:	str	w0, [x2, #4]
   21b18:	ldr	w0, [x1, #2192]
   21b1c:	add	w0, w0, #0x1
   21b20:	str	w0, [x1, #2192]
   21b24:	b	1fb74 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbac>
   21b28:	ldr	x1, [x29, #248]
   21b2c:	str	w0, [x2, #4]
   21b30:	ldr	w0, [x1, #2192]
   21b34:	add	w0, w0, #0x1
   21b38:	str	w0, [x1, #2192]
   21b3c:	b	1fe30 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe68>
   21b40:	ldr	w1, [x29, #316]
   21b44:	mov	w2, #0xc0                  	// #192
   21b48:	umaddl	x1, w1, w2, x20
   21b4c:	add	x1, x1, #0x280
   21b50:	ldr	w2, [x1]
   21b54:	cmn	w2, #0x1
   21b58:	b.eq	21bc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c00>  // b.none
   21b5c:	ldaxr	w4, [x1]
   21b60:	stxr	w2, w0, [x1]
   21b64:	cbnz	w2, 21b5c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b94>
   21b68:	cmn	w4, #0x1
   21b6c:	b.eq	21bc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c00>  // b.none
   21b70:	mov	w1, w4
   21b74:	mov	w5, #0x18                  	// #24
   21b78:	ldr	x6, [x29, #280]
   21b7c:	b	21b84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bbc>
   21b80:	mov	w1, w2
   21b84:	umaddl	x3, w1, w5, x6
   21b88:	ldr	w2, [x3, #8]
   21b8c:	str	w0, [x3, #8]
   21b90:	mov	w0, w1
   21b94:	cmn	w2, #0x1
   21b98:	b.ne	21b80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bb8>  // b.any
   21b9c:	ldr	x0, [x29, #272]
   21ba0:	ldr	w0, [x0, #24]
   21ba4:	cmn	w0, #0x1
   21ba8:	ldr	x0, [x29, #272]
   21bac:	b.eq	223a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x33e0>  // b.none
   21bb0:	ldr	w0, [x0, #28]
   21bb4:	ldr	x2, [x29, #280]
   21bb8:	umaddl	x0, w0, w5, x2
   21bbc:	str	w1, [x0, #8]
   21bc0:	ldr	x0, [x29, #272]
   21bc4:	str	w4, [x0, #28]
   21bc8:	ldr	x1, [x29, #272]
   21bcc:	ldr	w0, [x1]
   21bd0:	cmn	w0, #0x1
   21bd4:	b.ne	20ca8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ce0>  // b.any
   21bd8:	ldr	w1, [x1, #24]
   21bdc:	cmn	w1, #0x1
   21be0:	mov	w1, #0x0                   	// #0
   21be4:	b.eq	20f54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f8c>  // b.none
   21be8:	b	20ca8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ce0>
   21bec:	nop
   21bf0:	cbz	w24, 22280 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32b8>
   21bf4:	cbnz	w21, 21ef8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f30>
   21bf8:	rbit	x8, x1
   21bfc:	rbit	x9, x0
   21c00:	clz	x8, x8
   21c04:	cmp	x0, #0x0
   21c08:	clz	x9, x9
   21c0c:	add	w8, w8, #0x40
   21c10:	csel	w8, w8, w9, eq	// eq = none
   21c14:	subs	x16, x0, #0x1
   21c18:	sub	w9, w8, #0x40
   21c1c:	sub	w14, w8, #0x3f
   21c20:	sbc	x15, x1, xzr
   21c24:	cmp	w9, #0x0
   21c28:	lsl	x11, x3, x9
   21c2c:	add	w9, w8, #0x1
   21c30:	sub	w17, w8, #0x3e
   21c34:	csel	x11, x11, xzr, ge	// ge = tcont
   21c38:	lsl	x12, x3, x8
   21c3c:	add	w8, w8, #0x2
   21c40:	csel	x12, xzr, x12, ge	// ge = tcont
   21c44:	cmp	w14, #0x0
   21c48:	lsl	x10, x3, x14
   21c4c:	csel	x10, x10, xzr, ge	// ge = tcont
   21c50:	lsl	x9, x3, x9
   21c54:	csel	x9, xzr, x9, ge	// ge = tcont
   21c58:	cmp	w17, #0x0
   21c5c:	lsl	x14, x3, x17
   21c60:	lsl	x8, x3, x8
   21c64:	csel	x14, x14, xzr, ge	// ge = tcont
   21c68:	csel	x8, xzr, x8, ge	// ge = tcont
   21c6c:	and	x0, x0, x16
   21c70:	orr	x8, x9, x8
   21c74:	orr	x9, x10, x14
   21c78:	and	x1, x1, x15
   21c7c:	orr	x5, x5, x12
   21c80:	orr	x4, x4, x11
   21c84:	orr	x7, x7, x8
   21c88:	orr	x6, x6, x9
   21c8c:	subs	w2, w2, #0x1
   21c90:	b.eq	21774 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   21c94:	orr	x8, x0, x1
   21c98:	cbnz	x8, 21bf8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c30>
   21c9c:	mov	w9, #0x1                   	// #1
   21ca0:	cmp	x13, x25
   21ca4:	b.eq	219ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a24>  // b.none
   21ca8:	mov	x10, x13
   21cac:	ldp	x0, x1, [x13]
   21cb0:	add	x13, x10, #0x10
   21cb4:	cbnz	w2, 216fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2734>
   21cb8:	cmp	x13, x25
   21cbc:	b.eq	21780 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27b8>  // b.none
   21cc0:	add	x13, x10, #0x20
   21cc4:	cmp	x13, x25
   21cc8:	b.eq	21780 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27b8>  // b.none
   21ccc:	mov	w2, #0x0                   	// #0
   21cd0:	b	21ca8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ce0>
   21cd4:	cbnz	w26, 21bf0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c28>
   21cd8:	cbnz	w24, 220f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3130>
   21cdc:	cbnz	w21, 22214 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x324c>
   21ce0:	rbit	x8, x1
   21ce4:	rbit	x9, x0
   21ce8:	clz	x8, x8
   21cec:	cmp	x0, #0x0
   21cf0:	clz	x9, x9
   21cf4:	add	w8, w8, #0x40
   21cf8:	csel	w8, w8, w9, eq	// eq = none
   21cfc:	subs	x12, x0, #0x1
   21d00:	sub	w10, w8, #0x40
   21d04:	sbc	x11, x1, xzr
   21d08:	cmp	w10, #0x0
   21d0c:	lsl	x8, x3, x8
   21d10:	lsl	x9, x3, x10
   21d14:	csel	x8, xzr, x8, ge	// ge = tcont
   21d18:	csel	x9, x9, xzr, ge	// ge = tcont
   21d1c:	and	x0, x0, x12
   21d20:	and	x1, x1, x11
   21d24:	orr	x5, x5, x8
   21d28:	orr	x4, x4, x9
   21d2c:	subs	w2, w2, #0x1
   21d30:	b.eq	21774 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   21d34:	orr	x8, x0, x1
   21d38:	cbnz	x8, 21ce0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d18>
   21d3c:	mov	w9, #0x1                   	// #1
   21d40:	b	21ca0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   21d44:	str	x23, [x29, #144]
   21d48:	b	20e88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ec0>
   21d4c:	str	x23, [x29, #136]
   21d50:	b	2114c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2184>
   21d54:	cbnz	w24, 21fac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2fe4>
   21d58:	cbnz	w21, 223e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x341c>
   21d5c:	ldr	x11, [x29, #216]
   21d60:	mov	x13, x6
   21d64:	mov	x15, x5
   21d68:	mov	x0, #0x0                   	// #0
   21d6c:	mov	x1, #0x0                   	// #0
   21d70:	mov	x14, #0x1                   	// #1
   21d74:	rbit	x3, x15
   21d78:	rbit	x4, x13
   21d7c:	clz	x3, x3
   21d80:	cmp	x13, #0x0
   21d84:	clz	x4, x4
   21d88:	add	w3, w3, #0x40
   21d8c:	csel	w3, w3, w4, eq	// eq = none
   21d90:	subs	x7, x13, #0x1
   21d94:	sub	w9, w3, #0x3e
   21d98:	sbc	x10, x15, xzr
   21d9c:	add	w4, w3, #0x2
   21da0:	cmp	w9, #0x0
   21da4:	lsl	x8, x14, x9
   21da8:	csel	x8, x8, xzr, ge	// ge = tcont
   21dac:	fmov	d0, x8
   21db0:	and	x7, x13, x7
   21db4:	and	x10, x15, x10
   21db8:	lsl	x4, x14, x4
   21dbc:	csel	x4, xzr, x4, ge	// ge = tcont
   21dc0:	cnt	v0.8b, v0.8b
   21dc4:	mov	x13, x7
   21dc8:	mov	x15, x10
   21dcc:	orr	x9, x4, x8
   21dd0:	cbz	x9, 21e64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e9c>
   21dd4:	ldp	x9, x12, [x11, #64]
   21dd8:	fmov	d1, x4
   21ddc:	addv	b0, v0.8b
   21de0:	and	x9, x9, x4
   21de4:	and	x12, x12, x8
   21de8:	cnt	v2.8b, v1.8b
   21dec:	orr	x9, x9, x12
   21df0:	cbnz	x9, 21e64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e9c>
   21df4:	ldp	x9, x12, [x11, #48]
   21df8:	addv	b2, v2.8b
   21dfc:	and	x12, x12, x8
   21e00:	and	x8, x9, x4
   21e04:	umov	w4, v0.b[0]
   21e08:	fmov	d0, x12
   21e0c:	cnt	v1.8b, v0.8b
   21e10:	fmov	d0, x8
   21e14:	umov	w8, v2.b[0]
   21e18:	cnt	v0.8b, v0.8b
   21e1c:	and	x4, x4, #0xff
   21e20:	addv	b1, v1.8b
   21e24:	add	w8, w4, w8, uxtb
   21e28:	addv	b0, v0.8b
   21e2c:	umov	w9, v1.b[0]
   21e30:	umov	w4, v0.b[0]
   21e34:	and	x9, x9, #0xff
   21e38:	add	w4, w9, w4, uxtb
   21e3c:	cmp	w8, w4
   21e40:	b.ne	21e64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e9c>  // b.any
   21e44:	sub	w8, w3, #0x40
   21e48:	lsl	x3, x14, x3
   21e4c:	cmp	w8, #0x0
   21e50:	lsl	x4, x14, x8
   21e54:	csel	x3, xzr, x3, ge	// ge = tcont
   21e58:	csel	x4, x4, xzr, ge	// ge = tcont
   21e5c:	orr	x0, x0, x3
   21e60:	orr	x1, x1, x4
   21e64:	orr	x7, x7, x10
   21e68:	cbnz	x7, 21d74 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2dac>
   21e6c:	bic	x6, x6, x0
   21e70:	bic	x5, x5, x1
   21e74:	b	1f3ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   21e78:	str	w1, [x0, #24]
   21e7c:	b	21494 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24cc>
   21e80:	str	w1, [x0, #40]
   21e84:	str	w5, [x0, #44]
   21e88:	b	1f3d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>
   21e8c:	str	w0, [x1, #32]
   21e90:	mov	x0, x1
   21e94:	b	213b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23e8>
   21e98:	ldr	x3, [x4, #64]
   21e9c:	and	x0, x6, x0
   21ea0:	and	x1, x5, x1
   21ea4:	mov	w22, #0x0                   	// #0
   21ea8:	and	x3, x3, x6
   21eac:	bic	x0, x0, x3
   21eb0:	ldr	x3, [x4, #72]
   21eb4:	and	x3, x3, x5
   21eb8:	bic	x1, x1, x3
   21ebc:	b	216bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26f4>
   21ec0:	cbnz	w21, 22500 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3538>
   21ec4:	mov	x0, x6
   21ec8:	mov	x1, x5
   21ecc:	subs	x3, x0, #0x1
   21ed0:	and	x0, x0, x3
   21ed4:	sbc	x3, x1, xzr
   21ed8:	and	x1, x1, x3
   21edc:	orr	x3, x0, x1
   21ee0:	cbnz	x3, 21ecc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f04>
   21ee4:	mov	x0, #0x0                   	// #0
   21ee8:	mov	x1, #0x0                   	// #0
   21eec:	bic	x6, x6, x0
   21ef0:	bic	x5, x5, x1
   21ef4:	b	1f3ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   21ef8:	rbit	x8, x1
   21efc:	rbit	x9, x0
   21f00:	clz	x8, x8
   21f04:	cmp	x0, #0x0
   21f08:	clz	x9, x9
   21f0c:	add	w8, w8, #0x40
   21f10:	csel	w8, w8, w9, eq	// eq = none
   21f14:	subs	x16, x0, #0x1
   21f18:	sub	w9, w8, #0x40
   21f1c:	sub	w14, w8, #0x3f
   21f20:	sbc	x15, x1, xzr
   21f24:	cmp	w9, #0x0
   21f28:	lsl	x11, x3, x9
   21f2c:	add	w9, w8, #0x1
   21f30:	csel	x11, x11, xzr, ge	// ge = tcont
   21f34:	sub	w17, w8, #0x3e
   21f38:	lsl	x12, x3, x8
   21f3c:	add	w8, w8, #0x2
   21f40:	csel	x12, xzr, x12, ge	// ge = tcont
   21f44:	cmp	w14, #0x0
   21f48:	lsl	x10, x3, x14
   21f4c:	csel	x10, x10, xzr, ge	// ge = tcont
   21f50:	lsl	x9, x3, x9
   21f54:	csel	x9, xzr, x9, ge	// ge = tcont
   21f58:	cmp	w17, #0x0
   21f5c:	lsl	x14, x3, x17
   21f60:	lsl	x8, x3, x8
   21f64:	csel	x14, x14, xzr, ge	// ge = tcont
   21f68:	csel	x8, xzr, x8, ge	// ge = tcont
   21f6c:	orr	x7, x12, x7
   21f70:	orr	x8, x9, x8
   21f74:	orr	x6, x11, x6
   21f78:	orr	x9, x10, x14
   21f7c:	and	x0, x0, x16
   21f80:	and	x1, x1, x15
   21f84:	orr	x5, x5, x12
   21f88:	orr	x4, x4, x11
   21f8c:	orr	x7, x8, x7
   21f90:	orr	x6, x9, x6
   21f94:	subs	w2, w2, #0x1
   21f98:	b.eq	21774 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   21f9c:	orr	x8, x0, x1
   21fa0:	cbnz	x8, 21ef8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f30>
   21fa4:	mov	w9, #0x1                   	// #1
   21fa8:	b	21ca0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   21fac:	cbnz	w21, 22608 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3640>
   21fb0:	ldr	x10, [x29, #216]
   21fb4:	mov	x13, x6
   21fb8:	mov	x15, x5
   21fbc:	mov	x0, #0x0                   	// #0
   21fc0:	mov	x1, #0x0                   	// #0
   21fc4:	mov	x14, #0x1                   	// #1
   21fc8:	rbit	x3, x15
   21fcc:	rbit	x4, x13
   21fd0:	clz	x3, x3
   21fd4:	cmp	x13, #0x0
   21fd8:	clz	x4, x4
   21fdc:	add	w3, w3, #0x40
   21fe0:	csel	w3, w3, w4, eq	// eq = none
   21fe4:	subs	x4, x13, #0x1
   21fe8:	sub	w7, w3, #0x3f
   21fec:	add	w8, w3, #0x1
   21ff0:	sbc	x11, x15, xzr
   21ff4:	sub	w16, w3, #0x3e
   21ff8:	cmp	w7, #0x0
   21ffc:	lsl	x12, x14, x7
   22000:	add	w7, w3, #0x2
   22004:	csel	x12, x12, xzr, ge	// ge = tcont
   22008:	lsl	x8, x14, x8
   2200c:	csel	x8, xzr, x8, ge	// ge = tcont
   22010:	cmp	w16, #0x0
   22014:	lsl	x9, x14, x16
   22018:	lsl	x7, x14, x7
   2201c:	csel	x9, x9, xzr, ge	// ge = tcont
   22020:	csel	x7, xzr, x7, ge	// ge = tcont
   22024:	orr	x9, x12, x9
   22028:	orr	x7, x8, x7
   2202c:	fmov	d0, x9
   22030:	fmov	d1, x7
   22034:	and	x4, x13, x4
   22038:	and	x11, x15, x11
   2203c:	mov	x13, x4
   22040:	orr	v4.8b, v1.8b, v0.8b
   22044:	cnt	v2.8b, v0.8b
   22048:	mov	x15, x11
   2204c:	cnt	v3.8b, v1.8b
   22050:	fmov	x7, d4
   22054:	cbz	x7, 220e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x311c>
   22058:	fmov	x9, d1
   2205c:	addv	b2, v2.8b
   22060:	ldp	x7, x8, [x10, #64]
   22064:	addv	b3, v3.8b
   22068:	and	x7, x7, x9
   2206c:	fmov	x9, d0
   22070:	and	x8, x8, x9
   22074:	orr	x7, x7, x8
   22078:	cbnz	x7, 220e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x311c>
   2207c:	ldr	d4, [x10, #56]
   22080:	umov	w7, v2.b[0]
   22084:	umov	w8, v3.b[0]
   22088:	and	v0.8b, v4.8b, v0.8b
   2208c:	ldr	d4, [x10, #48]
   22090:	and	x7, x7, #0xff
   22094:	add	w8, w7, w8, uxtb
   22098:	and	v1.8b, v4.8b, v1.8b
   2209c:	cnt	v0.8b, v0.8b
   220a0:	cnt	v1.8b, v1.8b
   220a4:	addv	b0, v0.8b
   220a8:	addv	b1, v1.8b
   220ac:	umov	w9, v0.b[0]
   220b0:	umov	w7, v1.b[0]
   220b4:	and	x9, x9, #0xff
   220b8:	add	w7, w9, w7, uxtb
   220bc:	cmp	w8, w7
   220c0:	b.ne	220e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x311c>  // b.any
   220c4:	sub	w8, w3, #0x40
   220c8:	lsl	x3, x14, x3
   220cc:	cmp	w8, #0x0
   220d0:	lsl	x7, x14, x8
   220d4:	csel	x3, xzr, x3, ge	// ge = tcont
   220d8:	csel	x7, x7, xzr, ge	// ge = tcont
   220dc:	orr	x0, x0, x3
   220e0:	orr	x1, x1, x7
   220e4:	orr	x4, x4, x11
   220e8:	cbnz	x4, 21fc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3000>
   220ec:	bic	x6, x6, x0
   220f0:	bic	x5, x5, x1
   220f4:	b	1f3ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   220f8:	cbnz	w21, 22184 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x31bc>
   220fc:	rbit	x8, x1
   22100:	rbit	x9, x0
   22104:	clz	x8, x8
   22108:	cmp	x0, #0x0
   2210c:	clz	x9, x9
   22110:	add	w8, w8, #0x40
   22114:	csel	w8, w8, w9, eq	// eq = none
   22118:	subs	x15, x0, #0x1
   2211c:	sub	w9, w8, #0x40
   22120:	sub	w12, w8, #0x3f
   22124:	sbc	x14, x1, xzr
   22128:	lsl	x11, x3, x8
   2212c:	cmp	w9, #0x0
   22130:	add	w8, w8, #0x1
   22134:	lsl	x10, x3, x9
   22138:	csel	x11, xzr, x11, ge	// ge = tcont
   2213c:	csel	x10, x10, xzr, ge	// ge = tcont
   22140:	cmp	w12, #0x0
   22144:	lsl	x9, x3, x12
   22148:	csel	x9, x9, xzr, ge	// ge = tcont
   2214c:	lsl	x8, x3, x8
   22150:	csel	x8, xzr, x8, ge	// ge = tcont
   22154:	and	x0, x0, x15
   22158:	and	x1, x1, x14
   2215c:	orr	x5, x5, x11
   22160:	orr	x4, x4, x10
   22164:	orr	x7, x7, x8
   22168:	orr	x6, x6, x9
   2216c:	subs	w2, w2, #0x1
   22170:	b.eq	21774 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   22174:	orr	x8, x0, x1
   22178:	cbnz	x8, 220fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3134>
   2217c:	mov	w9, #0x1                   	// #1
   22180:	b	21ca0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   22184:	rbit	x8, x1
   22188:	rbit	x9, x0
   2218c:	clz	x8, x8
   22190:	cmp	x0, #0x0
   22194:	clz	x9, x9
   22198:	add	w8, w8, #0x40
   2219c:	csel	w8, w8, w9, eq	// eq = none
   221a0:	subs	x15, x0, #0x1
   221a4:	sub	w9, w8, #0x40
   221a8:	sub	w12, w8, #0x3f
   221ac:	sbc	x14, x1, xzr
   221b0:	lsl	x11, x3, x8
   221b4:	cmp	w9, #0x0
   221b8:	add	w8, w8, #0x1
   221bc:	csel	x11, xzr, x11, ge	// ge = tcont
   221c0:	lsl	x10, x3, x9
   221c4:	csel	x10, x10, xzr, ge	// ge = tcont
   221c8:	cmp	w12, #0x0
   221cc:	lsl	x9, x3, x12
   221d0:	csel	x9, x9, xzr, ge	// ge = tcont
   221d4:	lsl	x8, x3, x8
   221d8:	csel	x8, xzr, x8, ge	// ge = tcont
   221dc:	orr	x8, x8, x11
   221e0:	orr	x9, x9, x10
   221e4:	and	x0, x0, x15
   221e8:	and	x1, x1, x14
   221ec:	orr	x5, x5, x11
   221f0:	orr	x4, x4, x10
   221f4:	orr	x7, x7, x8
   221f8:	orr	x6, x6, x9
   221fc:	subs	w2, w2, #0x1
   22200:	b.eq	21774 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   22204:	orr	x8, x0, x1
   22208:	cbnz	x8, 22184 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x31bc>
   2220c:	mov	w9, #0x1                   	// #1
   22210:	b	21ca0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   22214:	rbit	x8, x1
   22218:	rbit	x9, x0
   2221c:	clz	x8, x8
   22220:	cmp	x0, #0x0
   22224:	clz	x9, x9
   22228:	add	w8, w8, #0x40
   2222c:	csel	w8, w8, w9, eq	// eq = none
   22230:	subs	x12, x0, #0x1
   22234:	sub	w10, w8, #0x40
   22238:	sbc	x11, x1, xzr
   2223c:	cmp	w10, #0x0
   22240:	lsl	x8, x3, x8
   22244:	lsl	x9, x3, x10
   22248:	csel	x8, xzr, x8, ge	// ge = tcont
   2224c:	csel	x9, x9, xzr, ge	// ge = tcont
   22250:	and	x0, x0, x12
   22254:	and	x1, x1, x11
   22258:	orr	x5, x5, x8
   2225c:	orr	x4, x4, x9
   22260:	orr	x7, x7, x8
   22264:	orr	x6, x6, x9
   22268:	subs	w2, w2, #0x1
   2226c:	b.eq	21774 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   22270:	orr	x8, x0, x1
   22274:	cbnz	x8, 22214 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x324c>
   22278:	mov	w9, #0x1                   	// #1
   2227c:	b	21ca0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   22280:	cbnz	w21, 2230c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3344>
   22284:	rbit	x8, x1
   22288:	rbit	x9, x0
   2228c:	clz	x8, x8
   22290:	cmp	x0, #0x0
   22294:	clz	x9, x9
   22298:	add	w8, w8, #0x40
   2229c:	csel	w8, w8, w9, eq	// eq = none
   222a0:	subs	x15, x0, #0x1
   222a4:	sub	w9, w8, #0x40
   222a8:	sub	w12, w8, #0x3e
   222ac:	sbc	x14, x1, xzr
   222b0:	lsl	x11, x3, x8
   222b4:	cmp	w9, #0x0
   222b8:	add	w8, w8, #0x2
   222bc:	lsl	x10, x3, x9
   222c0:	csel	x11, xzr, x11, ge	// ge = tcont
   222c4:	csel	x10, x10, xzr, ge	// ge = tcont
   222c8:	cmp	w12, #0x0
   222cc:	lsl	x9, x3, x12
   222d0:	csel	x9, x9, xzr, ge	// ge = tcont
   222d4:	lsl	x8, x3, x8
   222d8:	csel	x8, xzr, x8, ge	// ge = tcont
   222dc:	and	x0, x0, x15
   222e0:	and	x1, x1, x14
   222e4:	orr	x5, x5, x11
   222e8:	orr	x4, x4, x10
   222ec:	orr	x7, x7, x8
   222f0:	orr	x6, x6, x9
   222f4:	subs	w2, w2, #0x1
   222f8:	b.eq	21774 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   222fc:	orr	x8, x0, x1
   22300:	cbnz	x8, 22284 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32bc>
   22304:	mov	w9, #0x1                   	// #1
   22308:	b	21ca0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   2230c:	rbit	x8, x1
   22310:	rbit	x9, x0
   22314:	clz	x8, x8
   22318:	cmp	x0, #0x0
   2231c:	clz	x9, x9
   22320:	add	w8, w8, #0x40
   22324:	csel	w8, w8, w9, eq	// eq = none
   22328:	subs	x15, x0, #0x1
   2232c:	sub	w9, w8, #0x40
   22330:	sub	w12, w8, #0x3e
   22334:	sbc	x14, x1, xzr
   22338:	lsl	x11, x3, x8
   2233c:	cmp	w9, #0x0
   22340:	add	w8, w8, #0x2
   22344:	csel	x11, xzr, x11, ge	// ge = tcont
   22348:	lsl	x10, x3, x9
   2234c:	csel	x10, x10, xzr, ge	// ge = tcont
   22350:	cmp	w12, #0x0
   22354:	lsl	x9, x3, x12
   22358:	csel	x9, x9, xzr, ge	// ge = tcont
   2235c:	lsl	x8, x3, x8
   22360:	csel	x8, xzr, x8, ge	// ge = tcont
   22364:	orr	x8, x8, x11
   22368:	orr	x9, x9, x10
   2236c:	and	x0, x0, x15
   22370:	and	x1, x1, x14
   22374:	orr	x5, x5, x11
   22378:	orr	x4, x4, x10
   2237c:	orr	x7, x7, x8
   22380:	orr	x6, x6, x9
   22384:	subs	w2, w2, #0x1
   22388:	b.eq	21774 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   2238c:	orr	x8, x0, x1
   22390:	cbnz	x8, 2230c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3344>
   22394:	mov	w9, #0x1                   	// #1
   22398:	b	21ca0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   2239c:	str	w1, [x0, #32]
   223a0:	str	w4, [x0, #36]
   223a4:	b	21adc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b14>
   223a8:	str	w1, [x0, #24]
   223ac:	str	w4, [x0, #28]
   223b0:	b	21bc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c00>
   223b4:	ldr	x1, [x29, #248]
   223b8:	str	w0, [x2, #4]
   223bc:	ldr	w0, [x1, #2192]
   223c0:	add	w0, w0, #0x1
   223c4:	str	w0, [x1, #2192]
   223c8:	b	2114c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2184>
   223cc:	ldr	x1, [x29, #248]
   223d0:	str	w0, [x2, #4]
   223d4:	ldr	w0, [x1, #2192]
   223d8:	add	w0, w0, #0x1
   223dc:	str	w0, [x1, #2192]
   223e0:	b	20e88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ec0>
   223e4:	ldr	x8, [x29, #216]
   223e8:	mov	x10, x6
   223ec:	mov	x16, x5
   223f0:	mov	x0, #0x0                   	// #0
   223f4:	mov	x1, #0x0                   	// #0
   223f8:	mov	x18, #0x1                   	// #1
   223fc:	ldp	x13, x17, [x8, #64]
   22400:	rbit	x3, x16
   22404:	rbit	x4, x10
   22408:	clz	x3, x3
   2240c:	cmp	x10, #0x0
   22410:	clz	x4, x4
   22414:	add	w3, w3, #0x40
   22418:	csel	w3, w3, w4, eq	// eq = none
   2241c:	subs	x7, x10, #0x1
   22420:	sub	w4, w3, #0x40
   22424:	sub	w12, w3, #0x3e
   22428:	sbc	x14, x16, xzr
   2242c:	cmp	w4, #0x0
   22430:	lsl	x9, x18, x4
   22434:	csel	x9, x9, xzr, ge	// ge = tcont
   22438:	lsl	x11, x18, x3
   2243c:	csel	x11, xzr, x11, ge	// ge = tcont
   22440:	cmp	w12, #0x0
   22444:	lsl	x4, x18, x12
   22448:	add	w3, w3, #0x2
   2244c:	csel	x4, x4, xzr, ge	// ge = tcont
   22450:	orr	x4, x4, x9
   22454:	fmov	d0, x4
   22458:	lsl	x3, x18, x3
   2245c:	csel	x3, xzr, x3, ge	// ge = tcont
   22460:	orr	x3, x3, x11
   22464:	cnt	v3.8b, v0.8b
   22468:	fmov	d0, x3
   2246c:	and	x7, x10, x7
   22470:	and	x14, x16, x14
   22474:	and	x12, x13, x3
   22478:	and	x15, x17, x4
   2247c:	cnt	v2.8b, v0.8b
   22480:	mov	x10, x7
   22484:	mov	x16, x14
   22488:	orr	x12, x12, x15
   2248c:	cbnz	x12, 224ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3524>
   22490:	ldp	x12, x15, [x8, #48]
   22494:	addv	b3, v3.8b
   22498:	addv	b2, v2.8b
   2249c:	and	x4, x15, x4
   224a0:	fmov	d0, x4
   224a4:	and	x3, x12, x3
   224a8:	cnt	v1.8b, v0.8b
   224ac:	fmov	d0, x3
   224b0:	umov	w3, v3.b[0]
   224b4:	cnt	v0.8b, v0.8b
   224b8:	umov	w4, v2.b[0]
   224bc:	addv	b1, v1.8b
   224c0:	and	x3, x3, #0xff
   224c4:	addv	b0, v0.8b
   224c8:	add	w4, w3, w4, uxtb
   224cc:	umov	w12, v1.b[0]
   224d0:	umov	w3, v0.b[0]
   224d4:	and	x12, x12, #0xff
   224d8:	add	w3, w12, w3, uxtb
   224dc:	cmp	w4, w3
   224e0:	b.ne	224ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3524>  // b.any
   224e4:	orr	x0, x0, x11
   224e8:	orr	x1, x1, x9
   224ec:	orr	x7, x7, x14
   224f0:	cbnz	x7, 22400 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3438>
   224f4:	bic	x6, x6, x0
   224f8:	bic	x5, x5, x1
   224fc:	b	1f3ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   22500:	ldr	x0, [x29, #152]
   22504:	mov	x12, x6
   22508:	ldr	x10, [x29, #216]
   2250c:	mov	x14, x5
   22510:	mov	x1, #0x0                   	// #0
   22514:	mov	x15, #0x1                   	// #1
   22518:	ldr	x16, [x0, #4736]
   2251c:	ldr	x17, [x0, #4744]
   22520:	mov	x0, #0x0                   	// #0
   22524:	rbit	x3, x14
   22528:	rbit	x4, x12
   2252c:	clz	x3, x3
   22530:	cmp	x12, #0x0
   22534:	clz	x4, x4
   22538:	add	w3, w3, #0x40
   2253c:	csel	w3, w3, w4, eq	// eq = none
   22540:	subs	x4, x12, #0x1
   22544:	sub	w7, w3, #0x40
   22548:	sbc	x13, x14, xzr
   2254c:	cmp	w7, #0x0
   22550:	lsl	x3, x15, x3
   22554:	lsl	x11, x15, x7
   22558:	csel	x11, x11, xzr, ge	// ge = tcont
   2255c:	fmov	d0, x11
   22560:	csel	x3, xzr, x3, ge	// ge = tcont
   22564:	and	x4, x12, x4
   22568:	and	x13, x14, x13
   2256c:	cnt	v3.8b, v0.8b
   22570:	fmov	d0, x3
   22574:	and	x7, x3, x16
   22578:	and	x8, x11, x17
   2257c:	mov	x12, x4
   22580:	cnt	v2.8b, v0.8b
   22584:	mov	x14, x13
   22588:	orr	x7, x7, x8
   2258c:	cbnz	x7, 225ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3624>
   22590:	ldp	x7, x8, [x10, #48]
   22594:	addv	b3, v3.8b
   22598:	addv	b2, v2.8b
   2259c:	and	x8, x8, x11
   225a0:	fmov	d0, x8
   225a4:	and	x7, x7, x3
   225a8:	cnt	v1.8b, v0.8b
   225ac:	fmov	d0, x7
   225b0:	umov	w7, v3.b[0]
   225b4:	cnt	v0.8b, v0.8b
   225b8:	umov	w8, v2.b[0]
   225bc:	addv	b1, v1.8b
   225c0:	and	x7, x7, #0xff
   225c4:	addv	b0, v0.8b
   225c8:	add	w8, w7, w8, uxtb
   225cc:	umov	w9, v1.b[0]
   225d0:	umov	w7, v0.b[0]
   225d4:	and	x9, x9, #0xff
   225d8:	add	w7, w9, w7, uxtb
   225dc:	cmp	w8, w7
   225e0:	b.ne	225ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3624>  // b.any
   225e4:	orr	x0, x0, x3
   225e8:	orr	x1, x1, x11
   225ec:	orr	x4, x4, x13
   225f0:	cbnz	x4, 22524 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x355c>
   225f4:	bic	x6, x6, x0
   225f8:	bic	x5, x5, x1
   225fc:	b	1f3ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   22600:	str	wzr, [x29, #116]
   22604:	b	21898 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28d0>
   22608:	ldr	x10, [x29, #216]
   2260c:	mov	x18, x6
   22610:	mov	x22, x5
   22614:	mov	x0, #0x0                   	// #0
   22618:	mov	x1, #0x0                   	// #0
   2261c:	mov	x12, #0x1                   	// #1
   22620:	ldp	x13, x17, [x10, #64]
   22624:	rbit	x3, x22
   22628:	rbit	x4, x18
   2262c:	clz	x3, x3
   22630:	cmp	x18, #0x0
   22634:	clz	x4, x4
   22638:	add	w3, w3, #0x40
   2263c:	csel	w3, w3, w4, eq	// eq = none
   22640:	subs	x14, x18, #0x1
   22644:	sub	w4, w3, #0x40
   22648:	sub	w15, w3, #0x3e
   2264c:	sbc	x8, x22, xzr
   22650:	add	w7, w3, #0x2
   22654:	cmp	w4, #0x0
   22658:	sub	w16, w3, #0x3f
   2265c:	lsl	x9, x12, x4
   22660:	csel	x9, x9, xzr, ge	// ge = tcont
   22664:	lsl	x11, x12, x3
   22668:	csel	x11, xzr, x11, ge	// ge = tcont
   2266c:	cmp	w15, #0x0
   22670:	lsl	x4, x12, x15
   22674:	lsl	x7, x12, x7
   22678:	csel	x4, x4, xzr, ge	// ge = tcont
   2267c:	csel	x7, xzr, x7, ge	// ge = tcont
   22680:	cmp	w16, #0x0
   22684:	add	w3, w3, #0x1
   22688:	lsl	x15, x12, x16
   2268c:	csel	x15, x15, xzr, ge	// ge = tcont
   22690:	and	x14, x18, x14
   22694:	orr	x4, x4, x15
   22698:	lsl	x3, x12, x3
   2269c:	orr	x4, x4, x9
   226a0:	csel	x3, xzr, x3, ge	// ge = tcont
   226a4:	fmov	d0, x4
   226a8:	orr	x3, x7, x3
   226ac:	orr	x3, x3, x11
   226b0:	and	x8, x22, x8
   226b4:	cnt	v3.8b, v0.8b
   226b8:	fmov	d0, x3
   226bc:	and	x7, x13, x3
   226c0:	and	x15, x17, x4
   226c4:	cnt	v2.8b, v0.8b
   226c8:	mov	x18, x14
   226cc:	mov	x22, x8
   226d0:	orr	x7, x7, x15
   226d4:	cbnz	x7, 22734 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x376c>
   226d8:	ldp	x7, x15, [x10, #48]
   226dc:	addv	b3, v3.8b
   226e0:	addv	b2, v2.8b
   226e4:	and	x4, x15, x4
   226e8:	fmov	d0, x4
   226ec:	and	x3, x7, x3
   226f0:	cnt	v1.8b, v0.8b
   226f4:	fmov	d0, x3
   226f8:	umov	w4, v3.b[0]
   226fc:	cnt	v0.8b, v0.8b
   22700:	umov	w3, v2.b[0]
   22704:	addv	b1, v1.8b
   22708:	and	x4, x4, #0xff
   2270c:	addv	b0, v0.8b
   22710:	add	w3, w4, w3, uxtb
   22714:	umov	w7, v1.b[0]
   22718:	umov	w4, v0.b[0]
   2271c:	and	x7, x7, #0xff
   22720:	add	w4, w7, w4, uxtb
   22724:	cmp	w4, w3
   22728:	b.ne	22734 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x376c>  // b.any
   2272c:	orr	x0, x0, x11
   22730:	orr	x1, x1, x9
   22734:	orr	x8, x14, x8
   22738:	cbnz	x8, 22624 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x365c>
   2273c:	bic	x6, x6, x0
   22740:	bic	x5, x5, x1
   22744:	b	1f3ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   22748:	ldr	x8, [x29, #216]
   2274c:	mov	x10, x6
   22750:	mov	x16, x5
   22754:	mov	x0, #0x0                   	// #0
   22758:	mov	x1, #0x0                   	// #0
   2275c:	mov	x18, #0x1                   	// #1
   22760:	ldp	x13, x17, [x8, #64]
   22764:	rbit	x3, x16
   22768:	rbit	x4, x10
   2276c:	clz	x3, x3
   22770:	cmp	x10, #0x0
   22774:	clz	x4, x4
   22778:	add	w3, w3, #0x40
   2277c:	csel	w3, w3, w4, eq	// eq = none
   22780:	subs	x7, x10, #0x1
   22784:	sub	w4, w3, #0x40
   22788:	sub	w12, w3, #0x3f
   2278c:	sbc	x14, x16, xzr
   22790:	cmp	w4, #0x0
   22794:	lsl	x9, x18, x4
   22798:	csel	x9, x9, xzr, ge	// ge = tcont
   2279c:	lsl	x11, x18, x3
   227a0:	csel	x11, xzr, x11, ge	// ge = tcont
   227a4:	cmp	w12, #0x0
   227a8:	lsl	x4, x18, x12
   227ac:	add	w3, w3, #0x1
   227b0:	csel	x4, x4, xzr, ge	// ge = tcont
   227b4:	orr	x4, x4, x9
   227b8:	fmov	d0, x4
   227bc:	lsl	x3, x18, x3
   227c0:	csel	x3, xzr, x3, ge	// ge = tcont
   227c4:	orr	x3, x3, x11
   227c8:	cnt	v3.8b, v0.8b
   227cc:	fmov	d0, x3
   227d0:	and	x7, x10, x7
   227d4:	and	x14, x16, x14
   227d8:	and	x12, x13, x3
   227dc:	and	x15, x17, x4
   227e0:	cnt	v2.8b, v0.8b
   227e4:	mov	x10, x7
   227e8:	mov	x16, x14
   227ec:	orr	x12, x12, x15
   227f0:	cbnz	x12, 22850 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3888>
   227f4:	ldp	x12, x15, [x8, #48]
   227f8:	addv	b3, v3.8b
   227fc:	addv	b2, v2.8b
   22800:	and	x4, x15, x4
   22804:	fmov	d0, x4
   22808:	and	x3, x12, x3
   2280c:	cnt	v1.8b, v0.8b
   22810:	fmov	d0, x3
   22814:	umov	w3, v3.b[0]
   22818:	cnt	v0.8b, v0.8b
   2281c:	umov	w4, v2.b[0]
   22820:	addv	b1, v1.8b
   22824:	and	x3, x3, #0xff
   22828:	addv	b0, v0.8b
   2282c:	add	w4, w3, w4, uxtb
   22830:	umov	w12, v1.b[0]
   22834:	umov	w3, v0.b[0]
   22838:	and	x12, x12, #0xff
   2283c:	add	w3, w12, w3, uxtb
   22840:	cmp	w4, w3
   22844:	b.ne	22850 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3888>  // b.any
   22848:	orr	x0, x0, x11
   2284c:	orr	x1, x1, x9
   22850:	orr	x7, x7, x14
   22854:	cbnz	x7, 22764 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x379c>
   22858:	b	1f3a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3dc>
   2285c:	nop
