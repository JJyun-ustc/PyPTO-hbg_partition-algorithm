000000000001a310 <simpler::hbg::prg::Executor::boot()>:
   1a310:	sub	sp, sp, #0x30
   1a314:	add	x1, x0, #0x700
   1a318:	mvni	v0.2s, #0x0
   1a31c:	mov	w3, #0xffffffff            	// #-1
   1a320:	stp	x29, x30, [sp, #32]
   1a324:	add	x29, sp, #0x20
   1a328:	ldr	x7, [x0, #8]
   1a32c:	stp	xzr, xzr, [x1]
   1a330:	stp	xzr, xzr, [x1, #16]
   1a334:	stp	xzr, xzr, [x1, #32]
   1a338:	stp	xzr, xzr, [x1, #48]
   1a33c:	stp	xzr, xzr, [x1, #64]
   1a340:	stp	xzr, xzr, [x1, #80]
   1a344:	str	w3, [x0, #512]
   1a348:	str	d0, [x0, #1832]
   1a34c:	ldr	w4, [x7, #12]
   1a350:	str	w3, [x0, #576]
   1a354:	cbz	w4, 1a39c <simpler::hbg::prg::Executor::boot()+0x8c>
   1a358:	add	w4, w4, w3
   1a35c:	add	x5, x0, #0x340
   1a360:	mov	w6, #0xc0                  	// #192
   1a364:	ldr	x2, [x0, #152]
   1a368:	add	x1, x0, #0x280
   1a36c:	umaddl	x4, w4, w6, x5
   1a370:	stp	xzr, xzr, [x2]
   1a374:	add	x1, x1, #0xc0
   1a378:	stp	xzr, xzr, [x2, #16]
   1a37c:	add	x2, x2, #0x40
   1a380:	stp	xzr, xzr, [x2, #-32]
   1a384:	stp	xzr, xzr, [x2, #-16]
   1a388:	stur	w3, [x1, #-192]
   1a38c:	stur	w3, [x1, #-128]
   1a390:	stur	w3, [x1, #-64]
   1a394:	cmp	x4, x1
   1a398:	b.ne	1a370 <simpler::hbg::prg::Executor::boot()+0x60>  // b.any
   1a39c:	add	x1, x0, #0x100
   1a3a0:	str	wzr, [x1]
   1a3a4:	ldr	w3, [x0, #188]
   1a3a8:	add	x2, x0, #0x140
   1a3ac:	ldr	w1, [x7, #44]
   1a3b0:	cmp	w1, w3
   1a3b4:	csel	w1, w1, w3, ls	// ls = plast
   1a3b8:	str	w1, [x2]
   1a3bc:	add	x1, x0, #0x180
   1a3c0:	str	wzr, [x1]
   1a3c4:	ldr	w1, [x0, #196]
   1a3c8:	cmp	w1, #0x1
   1a3cc:	b.ls	1a3e0 <simpler::hbg::prg::Executor::boot()+0xd0>  // b.plast
   1a3d0:	ldr	w1, [x0, #184]
   1a3d4:	ldr	w2, [x7, #188]
   1a3d8:	cmp	w2, w1
   1a3dc:	b.hi	1a3e4 <simpler::hbg::prg::Executor::boot()+0xd4>  // b.pmore
   1a3e0:	str	wzr, [x0, #192]
   1a3e4:	add	x1, x0, #0x184
   1a3e8:	strb	wzr, [x1]
   1a3ec:	add	x1, x0, #0x1c0
   1a3f0:	str	wzr, [x1]
   1a3f4:	add	x1, x0, #0x1c4
   1a3f8:	str	wzr, [x1]
   1a3fc:	add	x1, x0, #0x1c8
   1a400:	str	wzr, [x1]
   1a404:	ldr	w2, [x0, #192]
   1a408:	ldr	w3, [x7, #188]
   1a40c:	ldr	x1, [x0, #8]
   1a410:	ldrb	w4, [x7, #28]
   1a414:	ldp	w5, w6, [x7, #16]
   1a418:	str	w2, [sp, #8]
   1a41c:	str	w3, [sp, #16]
   1a420:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1a424:	mov	w3, #0x5e                  	// #94
   1a428:	add	x2, x2, #0x4a2
   1a42c:	ldr	w7, [x0, #184]
   1a430:	ldr	w0, [x1, #12]
   1a434:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1a438:	str	w0, [sp]
   1a43c:	add	x1, x1, #0x4b8
   1a440:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x528>
   1a444:	add	x0, x0, #0x940
   1a448:	bl	17bb0 <unified_log_info>
   1a44c:	ldp	x29, x30, [sp, #32]
   1a450:	add	sp, sp, #0x30
   1a454:	ret
000000000001a458 <simpler::hbg::prg::Executor::initialize(unsigned int)>:
   1a458:	stp	x29, x30, [sp, #-48]!
   1a45c:	mov	x2, #0x140                 	// #320
   1a460:	mov	x29, sp
   1a464:	stp	x19, x20, [sp, #16]
   1a468:	mov	x19, x0
   1a46c:	stp	x21, x22, [sp, #32]
   1a470:	mov	w21, w1
   1a474:	add	x0, x21, x21, lsl #2
   1a478:	adrp	x1, 41000 <aicpu_execute::__FUNCTION__+0x528>
   1a47c:	add	x0, x19, x0, lsl #6
   1a480:	add	x1, x1, #0x940
   1a484:	add	x1, x1, #0x40
   1a488:	add	x0, x0, #0x780
   1a48c:	bl	8f60 <memcpy@plt>
   1a490:	ldr	x22, [x19, #8]
   1a494:	mov	x20, x21
   1a498:	ldr	w0, [x22, #12]
   1a49c:	cmp	w21, w0
   1a4a0:	b.cs	1a4d4 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x7c>  // b.hs, b.nlast
   1a4a4:	ldr	w1, [x22, #152]
   1a4a8:	lsl	x21, x21, #1
   1a4ac:	ldr	x0, [x19, #112]
   1a4b0:	mov	w2, w1
   1a4b4:	mul	x21, x21, x2
   1a4b8:	cbz	w1, 1a4d4 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x7c>
   1a4bc:	sub	w2, w1, #0x1
   1a4c0:	add	x0, x0, x21
   1a4c4:	add	x2, x2, #0x1
   1a4c8:	mov	w1, #0x0                   	// #0
   1a4cc:	lsl	x2, x2, #1
   1a4d0:	bl	9080 <memset@plt>
   1a4d4:	ldr	w3, [x22, #44]
   1a4d8:	add	w0, w20, #0x1
   1a4dc:	ldr	w1, [x19, #184]
   1a4e0:	umull	x2, w3, w20
   1a4e4:	umull	x0, w0, w3
   1a4e8:	udiv	x2, x2, x1
   1a4ec:	udiv	x0, x0, x1
   1a4f0:	cmp	w2, w0
   1a4f4:	b.cs	1a6b8 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x260>  // b.hs, b.nlast
   1a4f8:	and	x1, x2, #0xffffffff
   1a4fc:	sub	w11, w0, #0x1
   1a500:	sub	w11, w11, w2
   1a504:	add	x13, x1, #0x1
   1a508:	lsl	x12, x1, #2
   1a50c:	add	x11, x11, x13
   1a510:	add	x9, x12, x1
   1a514:	add	x11, x11, x11, lsl #2
   1a518:	lsl	x9, x9, #2
   1a51c:	lsl	x10, x1, #6
   1a520:	lsl	x14, x1, #5
   1a524:	lsl	x11, x11, #2
   1a528:	mov	w8, #0x2c                  	// #44
   1a52c:	mov	w15, #0x1                   	// #1
   1a530:	ldr	x2, [x19, #24]
   1a534:	ldr	x0, [x19, #144]
   1a538:	add	x2, x2, x9
   1a53c:	ldr	x3, [x19, #120]
   1a540:	add	x4, x0, x10
   1a544:	str	xzr, [x0, x10]
   1a548:	ldr	w0, [x2, #16]
   1a54c:	cmp	w0, #0x0
   1a550:	cset	w0, eq	// eq = none
   1a554:	str	w0, [x4, #8]
   1a558:	strb	wzr, [x3, x1]
   1a55c:	ldr	x4, [x19, #64]
   1a560:	cbz	x4, 1a658 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x200>
   1a564:	add	x4, x4, x14
   1a568:	ldr	w0, [x2, #12]
   1a56c:	mov	w6, #0xffffffff            	// #-1
   1a570:	ldr	w7, [x4, #4]
   1a574:	sub	w0, w0, #0x1
   1a578:	add	w5, w7, w0
   1a57c:	cmn	w0, #0x1
   1a580:	b.eq	1a5b4 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x15c>  // b.none
   1a584:	ldr	x1, [x19, #32]
   1a588:	ldr	w3, [x2, #8]
   1a58c:	ldr	x16, [x19, #104]
   1a590:	add	w3, w0, w3
   1a594:	umaddl	x1, w5, w8, x1
   1a598:	ldr	w1, [x1, #20]
   1a59c:	cbz	w1, 1a638 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1e0>
   1a5a0:	str	w1, [x16, x3, lsl #2]
   1a5a4:	sub	w0, w0, #0x1
   1a5a8:	add	w5, w7, w0
   1a5ac:	cmn	w0, #0x1
   1a5b0:	b.ne	1a584 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x12c>  // b.any
   1a5b4:	ldr	w0, [x4, #16]
   1a5b8:	cbz	w0, 1a608 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1b0>
   1a5bc:	ldr	x16, [x19, #88]
   1a5c0:	mov	w3, #0x0                   	// #0
   1a5c4:	ldr	x5, [x19, #104]
   1a5c8:	ldr	w1, [x4, #12]
   1a5cc:	ldr	w0, [x2, #8]
   1a5d0:	add	w1, w3, w1
   1a5d4:	add	w3, w3, #0x1
   1a5d8:	lsl	x1, x1, #3
   1a5dc:	sub	w0, w0, w7
   1a5e0:	add	x17, x16, x1
   1a5e4:	ldr	w1, [x16, x1]
   1a5e8:	ldr	w17, [x17, #4]
   1a5ec:	add	w0, w0, w1
   1a5f0:	ldr	w1, [x5, x0, lsl #2]
   1a5f4:	add	w1, w1, w17
   1a5f8:	str	w1, [x5, x0, lsl #2]
   1a5fc:	ldr	w0, [x4, #16]
   1a600:	cmp	w0, w3
   1a604:	b.hi	1a5c8 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x170>  // b.pmore
   1a608:	ldr	x0, [x19, #128]
   1a60c:	add	x9, x9, #0x14
   1a610:	add	x10, x10, #0x40
   1a614:	mov	x1, x13
   1a618:	add	x14, x14, #0x20
   1a61c:	cmp	x9, x11
   1a620:	str	w6, [x0, x12]
   1a624:	add	x12, x12, #0x4
   1a628:	b.eq	1a6b8 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x260>  // b.none
   1a62c:	add	x13, x13, #0x1
   1a630:	b	1a530 <simpler::hbg::prg::Executor::initialize(unsigned int)+0xd8>
   1a634:	nop
   1a638:	str	w15, [x16, x3, lsl #2]
   1a63c:	ldr	x3, [x19, #136]
   1a640:	ldr	w1, [x2, #8]
   1a644:	add	w1, w0, w1
   1a648:	str	w6, [x3, x1, lsl #2]
   1a64c:	mov	w6, w5
   1a650:	b	1a574 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x11c>
   1a654:	nop
   1a658:	ldr	x1, [x19, #24]
   1a65c:	mov	w6, #0xffffffff            	// #-1
   1a660:	ldr	w0, [x2, #12]
   1a664:	add	x1, x1, x9
   1a668:	ldr	w16, [x1, #8]
   1a66c:	b	1a6a4 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x24c>
   1a670:	ldr	x3, [x19, #32]
   1a674:	ldr	w1, [x2, #8]
   1a678:	ldr	x7, [x19, #104]
   1a67c:	add	w1, w0, w1
   1a680:	ldr	x5, [x19, #136]
   1a684:	umaddl	x3, w4, w8, x3
   1a688:	ldr	w3, [x3, #20]
   1a68c:	add	w3, w3, #0x1
   1a690:	str	w3, [x7, x1, lsl #2]
   1a694:	ldr	w1, [x2, #8]
   1a698:	add	w1, w0, w1
   1a69c:	str	w6, [x5, x1, lsl #2]
   1a6a0:	mov	w6, w4
   1a6a4:	sub	w0, w0, #0x1
   1a6a8:	add	w4, w0, w16
   1a6ac:	cmn	w0, #0x1
   1a6b0:	b.ne	1a670 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x218>  // b.any
   1a6b4:	b	1a608 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1b0>
   1a6b8:	ldp	x19, x20, [sp, #16]
   1a6bc:	ldp	x21, x22, [sp, #32]
   1a6c0:	ldp	x29, x30, [sp], #48
   1a6c4:	ret
000000000001a6c8 <simpler::hbg::prg::Executor::reader() const>:
   1a6c8:	ldr	x0, [x0, #8]
   1a6cc:	ldp	w2, w1, [x0, #180]
   1a6d0:	add	x0, x0, x2
   1a6d4:	ret
000000000001a6d8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)>:
   1a6d8:	stp	x29, x30, [sp, #-48]!
   1a6dc:	mov	x3, x0
   1a6e0:	movi	v0.4s, #0x0
   1a6e4:	mov	x29, sp
   1a6e8:	stp	x19, x20, [sp, #16]
   1a6ec:	str	x1, [x3], #8
   1a6f0:	stp	xzr, xzr, [x0, #8]
   1a6f4:	stp	xzr, xzr, [x3, #16]
   1a6f8:	stp	xzr, xzr, [x3, #32]
   1a6fc:	stp	xzr, xzr, [x3, #48]
   1a700:	stp	xzr, xzr, [x3, #64]
   1a704:	stp	xzr, xzr, [x3, #80]
   1a708:	stur	q0, [x0, #104]
   1a70c:	stur	q0, [x0, #120]
   1a710:	stur	q0, [x0, #136]
   1a714:	stur	q0, [x0, #152]
   1a718:	ldr	w4, [x2, #196]
   1a71c:	ldr	x20, [x2, #200]
   1a720:	stp	xzr, xzr, [x0, #168]
   1a724:	cbz	w4, 1a748 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x70>
   1a728:	tst	x20, #0x3f
   1a72c:	b.eq	1a760 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x88>  // b.none
   1a730:	mov	w19, #0x0                   	// #0
   1a734:	mov	w0, w19
   1a738:	ldp	x19, x20, [sp, #16]
   1a73c:	ldp	x29, x30, [sp], #48
   1a740:	ret
   1a744:	nop
   1a748:	cmp	x20, #0x0
   1a74c:	cset	w19, eq	// eq = none
   1a750:	mov	w0, w19
   1a754:	ldp	x19, x20, [sp, #16]
   1a758:	ldp	x29, x30, [sp], #48
   1a75c:	ret
   1a760:	cmp	x20, #0x0
   1a764:	mov	w6, w4
   1a768:	cset	w19, eq	// eq = none
   1a76c:	cmp	x6, #0xd7
   1a770:	cset	w5, ls	// ls = plast
   1a774:	orr	w19, w19, w5
   1a778:	cbnz	w19, 1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a77c:	ldr	w5, [x20]
   1a780:	cmp	w5, #0x5
   1a784:	b.ne	1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.any
   1a788:	ldr	w5, [x20, #4]
   1a78c:	cmp	w5, #0xd7
   1a790:	b.ls	1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.plast
   1a794:	cmp	x6, w5, uxtw
   1a798:	b.cc	1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.lo, b.ul, b.last
   1a79c:	ldr	w7, [x20, #12]
   1a7a0:	cbz	w7, 1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a7a4:	ldr	w9, [x20, #188]
   1a7a8:	cbz	w9, 1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a7ac:	ldr	w8, [x20, #44]
   1a7b0:	cmp	w9, w8
   1a7b4:	b.hi	1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.pmore
   1a7b8:	ldr	w10, [x20, #52]
   1a7bc:	ldr	w9, [x20, #76]
   1a7c0:	mov	w13, w10
   1a7c4:	umull	x11, w7, w10
   1a7c8:	cmp	x11, x9
   1a7cc:	b.ne	1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.any
   1a7d0:	ldr	w12, [x20, #184]
   1a7d4:	cbz	w12, 1a7fc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x124>
   1a7d8:	ldr	w9, [x20, #180]
   1a7dc:	cmp	w9, #0xd7
   1a7e0:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a7e4:	b.cc	1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.lo, b.ul, b.last
   1a7e8:	sub	w14, w5, w9
   1a7ec:	cmp	w12, w14
   1a7f0:	b.hi	1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.pmore
   1a7f4:	add	x9, x20, w9, uxtw
   1a7f8:	cbz	x9, 1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a7fc:	ldp	w9, w12, [x20, #112]
   1a800:	str	x20, [x0, #8]
   1a804:	cmp	w9, #0xd7
   1a808:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a80c:	b.cs	1aa1c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x344>  // b.hs, b.nlast
   1a810:	str	xzr, [x3, #88]
   1a814:	cbnz	w12, 1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a818:	ldr	w18, [x20, #84]
   1a81c:	str	x21, [x29, #32]
   1a820:	ldp	w9, w21, [x20, #32]
   1a824:	cmp	w9, #0xd7
   1a828:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a82c:	b.cs	1a91c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x244>  // b.hs, b.nlast
   1a830:	mov	x14, #0x0                   	// #0
   1a834:	ldr	w9, [x20, #40]
   1a838:	str	x14, [x3, #8]
   1a83c:	cmp	w9, #0xd7
   1a840:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a844:	b.cs	1a99c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2c4>  // b.hs, b.nlast
   1a848:	mov	x15, #0x0                   	// #0
   1a84c:	ldr	w9, [x20, #48]
   1a850:	str	x15, [x3, #16]
   1a854:	cmp	w9, #0xd7
   1a858:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a85c:	b.cs	1a9c0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2e8>  // b.hs, b.nlast
   1a860:	mov	x16, #0x0                   	// #0
   1a864:	ldp	w9, w13, [x20, #56]
   1a868:	str	x16, [x3, #24]
   1a86c:	cmp	w9, #0xd7
   1a870:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a874:	b.cs	1a940 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x268>  // b.hs, b.nlast
   1a878:	mov	x17, #0x0                   	// #0
   1a87c:	ldp	w9, w13, [x20, #64]
   1a880:	str	x17, [x3, #32]
   1a884:	cmp	w9, #0xd7
   1a888:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a88c:	b.cs	1a960 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x288>  // b.hs, b.nlast
   1a890:	mov	x13, #0x0                   	// #0
   1a894:	ldr	w9, [x20, #72]
   1a898:	str	x13, [x3, #40]
   1a89c:	cmp	w9, #0xd7
   1a8a0:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a8a4:	b.cs	1a980 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2a8>  // b.hs, b.nlast
   1a8a8:	mov	x12, #0x0                   	// #0
   1a8ac:	str	x12, [x3, #48]
   1a8b0:	cbz	w18, 1aa04 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x32c>
   1a8b4:	ldr	w9, [x20, #80]
   1a8b8:	str	x22, [x29, #40]
   1a8bc:	cmp	w9, #0xd7
   1a8c0:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a8c4:	b.cs	1ad0c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x634>  // b.hs, b.nlast
   1a8c8:	mov	x21, #0x0                   	// #0
   1a8cc:	ldp	w9, w11, [x20, #88]
   1a8d0:	str	x21, [x3, #56]
   1a8d4:	cmp	w9, #0xd7
   1a8d8:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a8dc:	b.cs	1a9e4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x30c>  // b.hs, b.nlast
   1a8e0:	mov	x10, #0x0                   	// #0
   1a8e4:	ldp	w9, w22, [x20, #96]
   1a8e8:	str	x10, [x3, #64]
   1a8ec:	cmp	w9, #0xd7
   1a8f0:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a8f4:	b.cs	1acec <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x614>  // b.hs, b.nlast
   1a8f8:	mov	x9, #0x0                   	// #0
   1a8fc:	ldr	w11, [x20, #104]
   1a900:	str	x9, [x3, #72]
   1a904:	cmp	w11, #0xd7
   1a908:	ccmp	w5, w11, #0x0, hi	// hi = pmore
   1a90c:	b.cs	1aca0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c8>  // b.hs, b.nlast
   1a910:	ldp	x21, x22, [x29, #32]
   1a914:	str	xzr, [x3, #80]
   1a918:	b	1a734 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c>
   1a91c:	sub	w12, w5, w9
   1a920:	mov	x14, #0x14                  	// #20
   1a924:	udiv	x12, x12, x14
   1a928:	cmp	x12, w21, uxtw
   1a92c:	b.cc	1a830 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x158>  // b.lo, b.ul, b.last
   1a930:	add	x14, x20, w9, uxtw
   1a934:	tst	x9, #0x3
   1a938:	csel	x14, x14, xzr, eq	// eq = none
   1a93c:	b	1a834 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x15c>
   1a940:	sub	w12, w5, w9
   1a944:	lsr	x12, x12, #2
   1a948:	cmp	x12, w13, uxtw
   1a94c:	b.cc	1a878 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1a0>  // b.lo, b.ul, b.last
   1a950:	add	x17, x20, w9, uxtw
   1a954:	tst	x9, #0x3
   1a958:	csel	x17, x17, xzr, eq	// eq = none
   1a95c:	b	1a87c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1a4>
   1a960:	sub	w12, w5, w9
   1a964:	lsr	x12, x12, #2
   1a968:	cmp	x12, w13, uxtw
   1a96c:	b.cc	1a890 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1b8>  // b.lo, b.ul, b.last
   1a970:	tst	x9, #0x3
   1a974:	add	x9, x20, w9, uxtw
   1a978:	csel	x13, x9, xzr, eq	// eq = none
   1a97c:	b	1a894 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1bc>
   1a980:	sub	w12, w5, w9
   1a984:	cmp	x11, x12, lsr #4
   1a988:	b.hi	1a8a8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1d0>  // b.pmore
   1a98c:	tst	x9, #0x7
   1a990:	add	x9, x20, w9, uxtw
   1a994:	csel	x12, x9, xzr, eq	// eq = none
   1a998:	b	1a8ac <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1d4>
   1a99c:	sub	w12, w5, w9
   1a9a0:	mov	x15, #0x14                  	// #20
   1a9a4:	udiv	x12, x12, x15
   1a9a8:	cmp	x12, w8, uxtw
   1a9ac:	b.cc	1a848 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x170>  // b.lo, b.ul, b.last
   1a9b0:	add	x15, x20, w9, uxtw
   1a9b4:	tst	x9, #0x3
   1a9b8:	csel	x15, x15, xzr, eq	// eq = none
   1a9bc:	b	1a84c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x174>
   1a9c0:	sub	w12, w5, w9
   1a9c4:	mov	x16, #0x2c                  	// #44
   1a9c8:	udiv	x12, x12, x16
   1a9cc:	cmp	x13, x12
   1a9d0:	b.hi	1a860 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x188>  // b.pmore
   1a9d4:	add	x16, x20, w9, uxtw
   1a9d8:	tst	x9, #0x3
   1a9dc:	csel	x16, x16, xzr, eq	// eq = none
   1a9e0:	b	1a864 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x18c>
   1a9e4:	sub	w10, w5, w9
   1a9e8:	lsr	x10, x10, #3
   1a9ec:	cmp	x10, w11, uxtw
   1a9f0:	b.cc	1a8e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x208>  // b.lo, b.ul, b.last
   1a9f4:	tst	x9, #0x3
   1a9f8:	add	x9, x20, w9, uxtw
   1a9fc:	csel	x10, x9, xzr, eq	// eq = none
   1aa00:	b	1a8e4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x20c>
   1aa04:	ldr	w9, [x20, #152]
   1aa08:	str	xzr, [x3, #56]
   1aa0c:	cmp	w21, w9
   1aa10:	b.eq	1aa80 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x3a8>  // b.none
   1aa14:	ldr	x21, [x29, #32]
   1aa18:	b	1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1aa1c:	sub	w14, w5, w9
   1aa20:	mov	x15, #0x18                  	// #24
   1aa24:	udiv	x14, x14, x15
   1aa28:	cmp	x14, w12, uxtw
   1aa2c:	b.cc	1a810 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x138>  // b.lo, b.ul, b.last
   1aa30:	tst	x9, #0x7
   1aa34:	b.ne	1a810 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x138>  // b.any
   1aa38:	add	x9, x20, w9, uxtw
   1aa3c:	str	x9, [x3, #88]
   1aa40:	cbz	w12, 1a818 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x140>
   1aa44:	cbz	x9, 1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1aa48:	ldr	w18, [x20, #84]
   1aa4c:	cbz	w18, 1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1aa50:	ldr	w9, [x20, #136]
   1aa54:	cbz	w9, 1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1aa58:	ldr	w9, [x20, #140]
   1aa5c:	cbz	w9, 1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1aa60:	sub	w12, w9, #0x1
   1aa64:	tst	w12, w9
   1aa68:	b.ne	1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.any
   1aa6c:	ldrb	w9, [x20, #28]
   1aa70:	cmp	w9, #0x2
   1aa74:	b.ls	1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.plast
   1aa78:	str	x21, [x29, #32]
   1aa7c:	b	1a820 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x148>
   1aa80:	ldr	w3, [x20, #156]
   1aa84:	cmp	w10, w3
   1aa88:	b.ne	1aa14 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.any
   1aa8c:	cmp	x17, #0x0
   1aa90:	ccmp	x16, #0x0, #0x4, ne	// ne = any
   1aa94:	cset	w3, ne	// ne = any
   1aa98:	cmp	x15, #0x0
   1aa9c:	ccmp	x14, #0x0, #0x4, ne	// ne = any
   1aaa0:	csel	w3, w3, wzr, ne	// ne = any
   1aaa4:	cmp	x13, #0x0
   1aaa8:	ccmp	x12, #0x0, #0x4, ne	// ne = any
   1aaac:	csel	w3, w3, wzr, ne	// ne = any
   1aab0:	cbz	w3, 1aa14 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>
   1aab4:	cmp	w4, w5
   1aab8:	b.ne	1aa14 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.any
   1aabc:	ldr	w3, [x2, #208]
   1aac0:	ldr	w5, [x20, #8]
   1aac4:	cmp	w5, w3
   1aac8:	b.ne	1aa14 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.any
   1aacc:	ands	w4, w4, #0x3f
   1aad0:	b.ne	1aa14 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.any
   1aad4:	ldr	w2, [x2, #164]
   1aad8:	cmp	w8, w2
   1aadc:	b.ne	1aa14 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.any
   1aae0:	add	x2, x1, #0x60, lsl #12
   1aae4:	add	x1, x1, #0x5c, lsl #12
   1aae8:	ldr	w3, [x2, #5120]
   1aaec:	ldr	w13, [x1, #15912]
   1aaf0:	cmp	w3, #0x0
   1aaf4:	ccmp	w13, #0x1, #0x0, ne	// ne = any
   1aaf8:	b.ls	1aa14 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.plast
   1aafc:	ldp	w5, w1, [x20, #20]
   1ab00:	mov	w14, w3
   1ab04:	ldr	w12, [x2, #5124]
   1ab08:	lsl	x9, x14, #1
   1ab0c:	cmp	w1, w13
   1ab10:	ldr	w1, [x20, #16]
   1ab14:	mov	w2, w12
   1ab18:	ccmp	x9, x2, #0x0, eq	// eq = none
   1ab1c:	cset	w19, ne	// ne = any
   1ab20:	cmp	w5, w12
   1ab24:	ccmp	w1, w3, #0x0, eq	// eq = none
   1ab28:	csinc	w19, w19, wzr, eq	// eq = none
   1ab2c:	cbnz	w19, 1aa14 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>
   1ab30:	cbz	w12, 1ac98 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c0>
   1ab34:	udiv	w5, w12, w3
   1ab38:	mov	w11, #0x0                   	// #0
   1ab3c:	msub	w1, w5, w3, w12
   1ab40:	cbnz	w1, 1ab98 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4c0>
   1ab44:	add	x5, x5, #0x1
   1ab48:	sub	w17, w3, #0x1
   1ab4c:	mov	x1, x5
   1ab50:	mov	x15, #0xffffffffffffffff    	// #-1
   1ab54:	mov	w9, #0x1                   	// #1
   1ab58:	udiv	w10, w17, w9
   1ab5c:	add	w10, w10, #0x1
   1ab60:	add	x16, x10, x1
   1ab64:	add	x1, x1, x5
   1ab68:	mul	x10, x5, x10
   1ab6c:	cmp	x10, #0x48
   1ab70:	b.hi	1ab84 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4ac>  // b.pmore
   1ab74:	cmp	x15, x16
   1ab78:	b.cc	1ab84 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4ac>  // b.lo, b.ul, b.last
   1ab7c:	mov	w11, w9
   1ab80:	mov	x15, x16
   1ab84:	add	w9, w9, #0x1
   1ab88:	cmp	w13, w9
   1ab8c:	b.ls	1ab98 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4c0>  // b.plast
   1ab90:	cmp	w3, w9
   1ab94:	b.cs	1ab58 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x480>  // b.hs, b.nlast
   1ab98:	cmp	w7, w11
   1ab9c:	b.ne	1aa14 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.any
   1aba0:	ldrb	w1, [x20, #28]
   1aba4:	str	w13, [x0, #184]
   1aba8:	cmp	w1, #0x4
   1abac:	b.ne	1abc0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4e8>  // b.any
   1abb0:	ldr	x1, [x0, #8]
   1abb4:	sub	w4, w13, #0x1
   1abb8:	ldr	w1, [x1, #12]
   1abbc:	sub	w4, w4, w1
   1abc0:	ldp	w5, w1, [x20, #152]
   1abc4:	str	w1, [x0, #200]
   1abc8:	str	w4, [x0, #192]
   1abcc:	add	x1, x2, x14
   1abd0:	subs	w5, w5, w8
   1abd4:	b.eq	1aa14 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x33c>  // b.none
   1abd8:	ldr	w7, [x20, #188]
   1abdc:	mov	w5, w5
   1abe0:	sub	x10, x5, #0x1
   1abe4:	ldr	x9, [x0, #8]
   1abe8:	str	x22, [x29, #40]
   1abec:	add	x22, x6, x20
   1abf0:	mov	w4, w13
   1abf4:	mov	w8, w8
   1abf8:	madd	x1, x7, x1, x10
   1abfc:	mov	x21, x0
   1ac00:	ldr	w6, [x9, #12]
   1ac04:	udiv	x1, x1, x5
   1ac08:	cmp	x1, x7
   1ac0c:	csel	x5, x1, x7, ls	// ls = plast
   1ac10:	str	w5, [x0, #196]
   1ac14:	cmp	w3, w12
   1ac18:	ldr	w1, [x20, #176]
   1ac1c:	csel	w3, w3, w12, cs	// cs = hs, nlast
   1ac20:	cmp	w1, w3
   1ac24:	csel	w1, w1, w3, ls	// ls = plast
   1ac28:	cmp	w1, w5
   1ac2c:	csel	w1, w1, w5, cs	// cs = hs, nlast
   1ac30:	str	w1, [x0, #196]
   1ac34:	add	x1, x6, w1, uxtw #1
   1ac38:	cmp	x1, x4
   1ac3c:	csel	x1, x1, x4, cs	// cs = hs, nlast
   1ac40:	cmp	x1, x8
   1ac44:	csel	x1, x1, x8, ls	// ls = plast
   1ac48:	str	w1, [x0, #188]
   1ac4c:	bl	1a6c8 <simpler::hbg::prg::Executor::reader() const>
   1ac50:	cbz	x0, 1ac5c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x584>
   1ac54:	cmp	w1, #0x1f
   1ac58:	b.hi	1ac64 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58c>  // b.pmore
   1ac5c:	ldp	x21, x22, [x29, #32]
   1ac60:	b	1a734 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c>
   1ac64:	ldr	w3, [x20, #8]
   1ac68:	mov	x2, x22
   1ac6c:	mov	x1, x20
   1ac70:	add	x0, x21, #0x68
   1ac74:	bl	1b520 <simpler::hbg::prg::Workspace::layout(simpler::hbg::prg::Program const&, char*, unsigned long)>
   1ac78:	tst	w0, #0xff
   1ac7c:	b.eq	1ac5c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x584>  // b.none
   1ac80:	ldr	x1, [x21, #176]
   1ac84:	ldr	w0, [x20, #8]
   1ac88:	ldp	x21, x22, [x29, #32]
   1ac8c:	cmp	x1, x0
   1ac90:	cset	w19, eq	// eq = none
   1ac94:	b	1a734 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c>
   1ac98:	mov	w11, #0x0                   	// #0
   1ac9c:	b	1ab98 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4c0>
   1aca0:	ldr	w30, [x20, #108]
   1aca4:	sub	w22, w5, w11
   1aca8:	cmp	x30, x22, lsr #3
   1acac:	b.hi	1a910 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x238>  // b.pmore
   1acb0:	tst	x11, #0x3
   1acb4:	b.ne	1a910 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x238>  // b.any
   1acb8:	cmp	x10, #0x0
   1acbc:	add	x11, x20, w11, uxtw
   1acc0:	ccmp	x21, #0x0, #0x4, ne	// ne = any
   1acc4:	str	x11, [x3, #80]
   1acc8:	cset	w3, eq	// eq = none
   1accc:	cmp	x11, #0x0
   1acd0:	ccmp	w8, w18, #0x0, ne	// ne = any
   1acd4:	csinc	w3, w3, wzr, eq	// eq = none
   1acd8:	cmp	x9, #0x0
   1acdc:	csinc	w3, w3, wzr, ne	// ne = any
   1ace0:	cbz	w3, 1ad2c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x654>
   1ace4:	ldp	x21, x22, [x29, #32]
   1ace8:	b	1a730 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1acec:	sub	w11, w5, w9
   1acf0:	lsr	x11, x11, #3
   1acf4:	cmp	x11, w22, uxtw
   1acf8:	b.cc	1a8f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x220>  // b.lo, b.ul, b.last
   1acfc:	tst	x9, #0x3
   1ad00:	add	x9, x20, w9, uxtw
   1ad04:	csel	x9, x9, xzr, eq	// eq = none
   1ad08:	b	1a8fc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x224>
   1ad0c:	sub	w10, w5, w9
   1ad10:	lsr	x10, x10, #5
   1ad14:	cmp	x10, w18, uxtw
   1ad18:	b.cc	1a8c8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1f0>  // b.lo, b.ul, b.last
   1ad1c:	add	x21, x20, w9, uxtw
   1ad20:	tst	x9, #0x3
   1ad24:	csel	x21, x21, xzr, eq	// eq = none
   1ad28:	b	1a8cc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1f4>
   1ad2c:	ldr	x22, [x29, #40]
   1ad30:	b	1aa8c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x3b4>
   1ad34:	nop
000000000001ad38 <simpler::hbg::prg::Executor::outer(unsigned int)>:
   1ad38:	ldr	x2, [x0]
   1ad3c:	mov	w0, #0x140                 	// #320
   1ad40:	ldr	x2, [x2]
   1ad44:	ldr	x2, [x2]
   1ad48:	ldr	x2, [x2]
   1ad4c:	smaddl	x0, w1, w0, x2
   1ad50:	add	x0, x0, #0x40
   1ad54:	ret
000000000001ad58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>:
   1ad58:	stp	x29, x30, [sp, #-48]!
   1ad5c:	mov	x29, sp
   1ad60:	stp	x21, x22, [sp, #32]
   1ad64:	mov	x22, x0
   1ad68:	mov	w21, #0x14                  	// #20
   1ad6c:	stp	x19, x20, [sp, #16]
   1ad70:	mov	x19, x1
   1ad74:	ldr	x20, [x0, #24]
   1ad78:	umull	x21, w1, w21
   1ad7c:	bl	1ad38 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1ad80:	ldr	x1, [x22, #64]
   1ad84:	add	x20, x20, x21
   1ad88:	cbz	x1, 1adf0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x98>
   1ad8c:	ubfiz	x2, x19, #5, #32
   1ad90:	ldr	w2, [x1, x2]
   1ad94:	ldr	w1, [x20, #16]
   1ad98:	cbz	w1, 1ade0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x88>
   1ad9c:	lsr	x19, x19, #32
   1ada0:	ldr	w1, [x20, #4]
   1ada4:	sub	w19, w19, w2
   1ada8:	add	w2, w19, #0x1
   1adac:	cmp	w2, w1
   1adb0:	b.eq	1ade0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x88>  // b.none
   1adb4:	ldrb	w1, [x0, #59]
   1adb8:	ldr	x0, [x0, #32]
   1adbc:	cmp	w1, #0x2
   1adc0:	b.eq	1add0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x78>  // b.none
   1adc4:	mov	x0, #0x0                   	// #0
   1adc8:	ldr	x0, [x0, #48]
   1adcc:	brk	#0x3e8
   1add0:	ldr	x0, [x0, #48]
   1add4:	mov	w1, #0x140                 	// #320
   1add8:	smaddl	x19, w19, w1, x0
   1addc:	add	x0, x19, #0x40
   1ade0:	ldp	x19, x20, [sp, #16]
   1ade4:	ldp	x21, x22, [sp, #32]
   1ade8:	ldp	x29, x30, [sp], #48
   1adec:	ret
   1adf0:	ldr	x1, [x22, #24]
   1adf4:	ldr	w2, [x1, x21]
   1adf8:	b	1ad94 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x3c>
   1adfc:	nop
000000000001ae00 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>:
   1ae00:	stp	x29, x30, [sp, #-96]!
   1ae04:	add	x4, x0, #0x140
   1ae08:	mov	x29, sp
   1ae0c:	str	x19, [sp, #16]
   1ae10:	ldar	w6, [x4]
   1ae14:	add	x5, x0, #0x100
   1ae18:	ldr	w19, [x5]
   1ae1c:	cmp	w19, w6
   1ae20:	b.cs	1ae78 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x78>  // b.hs, b.nlast
   1ae24:	mov	w7, #0x14                  	// #20
   1ae28:	str	x23, [x29, #48]
   1ae2c:	str	x27, [x29, #80]
   1ae30:	add	w4, w19, #0x1
   1ae34:	ldxr	w27, [x5]
   1ae38:	cmp	w27, w19
   1ae3c:	b.ne	1ae48 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x48>  // b.any
   1ae40:	stxr	w8, w4, [x5]
   1ae44:	cmp	w8, #0x0
   1ae48:	mov	w19, w27
   1ae4c:	b.ne	1ae68 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x68>  // b.any
   1ae50:	umull	x23, w19, w7
   1ae54:	ldr	x4, [x0, #24]
   1ae58:	add	x4, x4, x23
   1ae5c:	ldr	w4, [x4, #16]
   1ae60:	cbnz	w4, 1ae88 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x88>
   1ae64:	add	w19, w19, #0x1
   1ae68:	cmp	w6, w19
   1ae6c:	b.hi	1ae30 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x30>  // b.pmore
   1ae70:	ldr	x23, [x29, #48]
   1ae74:	ldr	x27, [x29, #80]
   1ae78:	mov	w0, #0x0                   	// #0
   1ae7c:	ldr	x19, [sp, #16]
   1ae80:	ldp	x29, x30, [sp], #96
   1ae84:	ret
   1ae88:	stp	x20, x21, [x29, #24]
   1ae8c:	mov	w20, w3
   1ae90:	stp	x24, x25, [x29, #56]
   1ae94:	mov	x21, x0
   1ae98:	mov	x25, x1
   1ae9c:	str	x22, [x29, #40]
   1aea0:	str	x26, [x29, #72]
   1aea4:	mov	x22, x2
   1aea8:	str	x28, [x29, #88]
   1aeac:	bl	bc08 <get_sys_cnt_aicpu()>
   1aeb0:	mov	w1, w19
   1aeb4:	mov	x24, x0
   1aeb8:	mov	x0, x21
   1aebc:	bl	1ad38 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1aec0:	mov	w2, #0x1                   	// #1
   1aec4:	mov	x26, x0
   1aec8:	mov	x1, x22
   1aecc:	bl	35208 <graph_execution_localize(ChipTaskSlotState&, GraphImageView const&, bool)>
   1aed0:	mov	x28, x0
   1aed4:	cbz	x0, 1b0cc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x2cc>
   1aed8:	ldr	w3, [x0, #20]
   1aedc:	ldr	x0, [x21, #24]
   1aee0:	add	w1, w3, #0x1
   1aee4:	add	x23, x0, x23
   1aee8:	ldr	w0, [x23, #4]
   1aeec:	cmp	w1, w0
   1aef0:	b.ne	1b0cc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x2cc>  // b.any
   1aef4:	mov	x4, #0x0                   	// #0
   1aef8:	mov	x2, x22
   1aefc:	mov	x1, x28
   1af00:	mov	x0, x26
   1af04:	bl	374a0 <graph_execution_materialize_slice(ChipTaskSlotState&, GraphExecution&, GraphImageView const&, int, int*)>
   1af08:	and	w0, w0, #0xff
   1af0c:	cmp	w0, #0x3
   1af10:	b.ne	1b0cc <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x2cc>  // b.any
   1af14:	ldr	x0, [x21, #8]
   1af18:	ldr	w1, [x0, #116]
   1af1c:	cbz	w1, 1b064 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x264>
   1af20:	ldr	x2, [x21, #168]
   1af24:	ldr	w3, [x0, #84]
   1af28:	cmp	x2, #0x0
   1af2c:	ccmp	w19, w3, #0x2, ne	// ne = any
   1af30:	b.cc	1af78 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x178>  // b.lo, b.ul, b.last
   1af34:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x528>
   1af38:	add	x0, x0, #0x940
   1af3c:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1af40:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1af44:	mov	w4, w27
   1af48:	add	x0, x0, #0x180
   1af4c:	add	x2, x2, #0x4a2
   1af50:	add	x1, x1, #0x550
   1af54:	mov	w3, #0xac                  	// #172
   1af58:	bl	179b8 <unified_log_error>
   1af5c:	ldr	x0, [x21]
   1af60:	mov	w3, #0x5                   	// #5
   1af64:	mov	w2, w20
   1af68:	mov	x1, x25
   1af6c:	bl	a210 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1af70:	mov	w0, #0x0                   	// #0
   1af74:	b	1b0ac <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x2ac>
   1af78:	ldr	x3, [x21, #64]
   1af7c:	add	x3, x3, x19, lsl #5
   1af80:	ldr	w4, [x3, #24]
   1af84:	cmp	w1, w4
   1af88:	b.cc	1af34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.lo, b.ul, b.last
   1af8c:	ldr	w6, [x3, #28]
   1af90:	sub	w1, w1, w4
   1af94:	cmp	w6, w1
   1af98:	b.hi	1af34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.pmore
   1af9c:	ldr	w12, [x0, #140]
   1afa0:	sub	w12, w12, #0x1
   1afa4:	add	x2, x2, x12
   1afa8:	bic	x12, x2, x12
   1afac:	cbz	w6, 1b064 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x264>
   1afb0:	mov	w13, #0x18                  	// #24
   1afb4:	ldr	x8, [x28, #64]
   1afb8:	ldr	x7, [x21, #96]
   1afbc:	umull	x1, w4, w13
   1afc0:	add	x3, x7, x1
   1afc4:	cbz	x8, 1af34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>
   1afc8:	ldr	w1, [x7, x1]
   1afcc:	cmp	w1, w27
   1afd0:	b.ne	1af34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.any
   1afd4:	ldr	w1, [x3, #4]
   1afd8:	ldr	w14, [x28, #32]
   1afdc:	cmp	w14, w1
   1afe0:	b.ls	1af34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.plast
   1afe4:	ldr	w9, [x0, #136]
   1afe8:	ldr	w2, [x3, #8]
   1afec:	cmp	w9, w2
   1aff0:	b.cc	1af34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.lo, b.ul, b.last
   1aff4:	add	w0, w4, #0x1
   1aff8:	add	w6, w4, w6
   1affc:	b	1b024 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x224>
   1b000:	ldr	w1, [x7, x5]
   1b004:	cmp	w27, w1
   1b008:	b.ne	1af34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.any
   1b00c:	ldr	w1, [x3, #4]
   1b010:	cmp	w14, w1
   1b014:	b.ls	1af34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.plast
   1b018:	ldr	w2, [x3, #8]
   1b01c:	cmp	w2, w9
   1b020:	b.hi	1af34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.pmore
   1b024:	ldr	w4, [x3, #12]
   1b028:	ubfiz	x1, x1, #7, #32
   1b02c:	add	x11, x12, w2, uxtw
   1b030:	sub	w2, w9, w2
   1b034:	umull	x5, w0, w13
   1b038:	add	x10, x8, x1
   1b03c:	cmp	w4, w2
   1b040:	b.hi	1af34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.pmore
   1b044:	ldr	x2, [x10, #8]
   1b048:	add	x3, x7, x5
   1b04c:	cmp	x2, w4, uxtw
   1b050:	b.ne	1af34 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x134>  // b.any
   1b054:	str	x11, [x8, x1]
   1b058:	cmp	w6, w0
   1b05c:	add	w0, w0, #0x1
   1b060:	b.ne	1b000 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x200>  // b.any
   1b064:	ldr	x22, [x21, #144]
   1b068:	bl	bc08 <get_sys_cnt_aicpu()>
   1b06c:	mov	w3, w20
   1b070:	lsl	x19, x19, #6
   1b074:	add	x3, x3, x3, lsl #2
   1b078:	sub	x0, x0, x24
   1b07c:	add	x1, x21, x3, lsl #6
   1b080:	add	x2, x22, x19
   1b084:	add	x2, x2, #0x8
   1b088:	ldr	w3, [x1, #2160]
   1b08c:	ldr	x4, [x1, #2144]
   1b090:	add	w3, w3, #0x1
   1b094:	str	w3, [x1, #2160]
   1b098:	add	x4, x4, x0
   1b09c:	str	x4, [x1, #2144]
   1b0a0:	str	x0, [x22, x19]
   1b0a4:	mov	w0, #0x1                   	// #1
   1b0a8:	stlr	w0, [x2]
   1b0ac:	ldp	x20, x21, [x29, #24]
   1b0b0:	ldp	x22, x23, [x29, #40]
   1b0b4:	ldp	x24, x25, [x29, #56]
   1b0b8:	ldp	x26, x27, [x29, #72]
   1b0bc:	ldr	x28, [x29, #88]
   1b0c0:	ldr	x19, [sp, #16]
   1b0c4:	ldp	x29, x30, [sp], #96
   1b0c8:	ret
   1b0cc:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x528>
   1b0d0:	add	x0, x0, #0x940
   1b0d4:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1b0d8:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1b0dc:	mov	w4, w27
   1b0e0:	mov	w3, #0xa6                  	// #166
   1b0e4:	add	x0, x0, #0x180
   1b0e8:	add	x2, x2, #0x4a2
   1b0ec:	add	x1, x1, #0x518
   1b0f0:	b	1af58 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x158>
   1b0f4:	nop
000000000001b0f8 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)>:
   1b0f8:	ldr	w3, [x0, #192]
   1b0fc:	cbz	w3, 1b138 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x40>
   1b100:	stp	x29, x30, [sp, #-112]!
   1b104:	mov	w3, #0x0                   	// #0
   1b108:	mov	x29, sp
   1b10c:	ldr	x5, [x0, #8]
   1b110:	str	x19, [sp, #16]
   1b114:	mov	x19, x0
   1b118:	ldr	w4, [x0, #184]
   1b11c:	ldr	w5, [x5, #188]
   1b120:	cmp	w5, w4
   1b124:	b.hi	1b148 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x50>  // b.pmore
   1b128:	ldr	x19, [sp, #16]
   1b12c:	mov	w0, w3
   1b130:	ldp	x29, x30, [sp], #112
   1b134:	ret
   1b138:	mov	w3, #0x0                   	// #0
   1b13c:	mov	w0, w3
   1b140:	ret
   1b144:	nop
   1b148:	stp	x20, x21, [x29, #24]
   1b14c:	mov	w20, w2
   1b150:	stp	x22, x23, [x29, #40]
   1b154:	mov	x21, x1
   1b158:	stp	x24, x25, [x29, #56]
   1b15c:	add	x23, x29, #0x70
   1b160:	stp	x26, x27, [x29, #72]
   1b164:	bl	1a6c8 <simpler::hbg::prg::Executor::reader() const>
   1b168:	ldr	x2, [x19, #8]
   1b16c:	add	x26, x19, #0x184
   1b170:	add	x27, x19, #0x180
   1b174:	add	x22, x19, #0x100
   1b178:	stp	x0, x1, [x23, #-16]!
   1b17c:	mov	x24, #0x0                   	// #0
   1b180:	ldr	w25, [x2, #12]
   1b184:	sub	w25, w20, w25
   1b188:	ldr	x3, [x19]
   1b18c:	add	x3, x3, #0x5f, lsl #12
   1b190:	add	x3, x3, #0xdcc
   1b194:	ldarb	w0, [x3]
   1b198:	tst	w0, #0xff
   1b19c:	b.ne	1b208 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x110>  // b.any
   1b1a0:	ldarb	w0, [x26]
   1b1a4:	tst	w0, #0xff
   1b1a8:	b.ne	1b208 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x110>  // b.any
   1b1ac:	ldar	w0, [x27]
   1b1b0:	cmp	w25, w0
   1b1b4:	b.cs	1b1d4 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xdc>  // b.hs, b.nlast
   1b1b8:	mov	w3, w20
   1b1bc:	mov	x2, x23
   1b1c0:	mov	x1, x21
   1b1c4:	mov	x0, x19
   1b1c8:	bl	1ae00 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1b1cc:	tst	w0, #0xff
   1b1d0:	b.ne	1b188 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x90>  // b.any
   1b1d4:	ldr	w1, [x22]
   1b1d8:	ldr	x0, [x19, #8]
   1b1dc:	ldr	w0, [x0, #44]
   1b1e0:	cmp	w1, w0
   1b1e4:	b.cs	1b208 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x110>  // b.hs, b.nlast
   1b1e8:	add	x24, x24, #0x1
   1b1ec:	yield
   1b1f0:	ldr	x3, [x19]
   1b1f4:	add	x3, x3, #0x5f, lsl #12
   1b1f8:	add	x3, x3, #0xdcc
   1b1fc:	ldarb	w0, [x3]
   1b200:	tst	w0, #0xff
   1b204:	b.eq	1b1a0 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xa8>  // b.none
   1b208:	add	x20, x20, x20, lsl #2
   1b20c:	add	x19, x19, x20, lsl #6
   1b210:	ldp	x22, x23, [x29, #40]
   1b214:	ldp	x20, x21, [x29, #24]
   1b218:	ldp	x26, x27, [x29, #72]
   1b21c:	str	x24, [x19, #2152]
   1b220:	ldr	w3, [x19, #2160]
   1b224:	ldp	x24, x25, [x29, #56]
   1b228:	mov	w0, w3
   1b22c:	ldr	x19, [sp, #16]
   1b230:	ldp	x29, x30, [sp], #112
   1b234:	ret
000000000001b238 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)>:
   1b238:	movi	v0.4s, #0x0
   1b23c:	sub	sp, sp, #0x80
   1b240:	stp	x29, x30, [sp, #32]
   1b244:	add	x29, sp, #0x20
   1b248:	ldr	x6, [x0, #8]
   1b24c:	stp	x19, x20, [sp, #48]
   1b250:	mov	w19, w2
   1b254:	lsl	x2, x19, #7
   1b258:	stp	x21, x22, [sp, #64]
   1b25c:	str	x25, [sp, #96]
   1b260:	mov	x22, x0
   1b264:	ldr	x25, [x0]
   1b268:	add	x0, x2, #0x5f, lsl #12
   1b26c:	add	x0, x0, #0xac0
   1b270:	add	x3, x19, #0xbf6
   1b274:	add	x0, x25, x0
   1b278:	stp	x23, x24, [sp, #80]
   1b27c:	lsl	x3, x3, #7
   1b280:	add	x4, x25, #0x5c, lsl #12
   1b284:	add	x5, x25, x3
   1b288:	add	x2, x25, x2
   1b28c:	stp	xzr, xzr, [x0, #40]
   1b290:	mov	x24, x1
   1b294:	str	wzr, [x0, #56]
   1b298:	add	x2, x2, #0x5f, lsl #12
   1b29c:	stur	q0, [x0, #8]
   1b2a0:	mov	x20, x19
   1b2a4:	stur	q0, [x0, #24]
   1b2a8:	add	x0, x1, x19, lsl #2
   1b2ac:	ldr	w1, [x6, #12]
   1b2b0:	str	q0, [x25, x3]
   1b2b4:	str	q0, [x5, #16]
   1b2b8:	ldr	w3, [x4, #15808]
   1b2bc:	cmp	w3, #0x0
   1b2c0:	cset	w3, ne	// ne = any
   1b2c4:	strb	w3, [x2, #2752]
   1b2c8:	cmp	w19, w1
   1b2cc:	ldr	w5, [x0, #80]
   1b2d0:	b.cc	1b468 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x230>  // b.lo, b.ul, b.last
   1b2d4:	ldr	w1, [x22, #184]
   1b2d8:	adrp	x0, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1b2dc:	adrp	x6, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1b2e0:	add	x0, x0, #0x5a0
   1b2e4:	sub	w1, w1, #0x1
   1b2e8:	add	x6, x6, #0x590
   1b2ec:	cmp	w1, w19
   1b2f0:	csel	x6, x6, x0, ne	// ne = any
   1b2f4:	adrp	x21, 41000 <aicpu_execute::__FUNCTION__+0x528>
   1b2f8:	add	x0, x21, #0x940
   1b2fc:	add	x0, x0, #0x188
   1b300:	adrp	x23, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1b304:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1b308:	mov	w4, w20
   1b30c:	mov	w3, #0xda                  	// #218
   1b310:	add	x2, x23, #0x4a2
   1b314:	add	x1, x1, #0x5a8
   1b318:	bl	17bb0 <unified_log_info>
   1b31c:	ldr	x0, [x22, #8]
   1b320:	ldr	w0, [x0, #12]
   1b324:	cmp	w20, w0
   1b328:	b.cc	1b488 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x250>  // b.lo, b.ul, b.last
   1b32c:	ldr	w0, [x22, #184]
   1b330:	mov	w2, w20
   1b334:	mov	x1, x24
   1b338:	sub	w0, w0, #0x1
   1b33c:	cmp	w0, w20
   1b340:	mov	x0, x22
   1b344:	b.eq	1b478 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x240>  // b.none
   1b348:	bl	1b0f8 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)>
   1b34c:	mov	w24, w0
   1b350:	ldr	x0, [x22, #8]
   1b354:	ldr	w0, [x0, #12]
   1b358:	cmp	w20, w0
   1b35c:	b.cs	1b3a4 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x16c>  // b.hs, b.nlast
   1b360:	add	x25, x25, x19, lsl #7
   1b364:	stp	x26, x27, [x29, #72]
   1b368:	add	x25, x25, #0x5f, lsl #12
   1b36c:	mov	w26, #0x180                 	// #384
   1b370:	mov	x11, #0x1240                	// #4672
   1b374:	ldr	x27, [x22]
   1b378:	umull	x26, w20, w26
   1b37c:	ldrb	w0, [x25, #2752]
   1b380:	add	x25, x26, x11
   1b384:	cbnz	w0, 1b4e0 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x2a8>
   1b388:	bl	e318 <is_dump_args_enabled>
   1b38c:	tst	w0, #0xff
   1b390:	b.ne	1b4c8 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x290>  // b.any
   1b394:	bl	18178 <is_pmu_enabled>
   1b398:	tst	w0, #0xff
   1b39c:	b.ne	1b4a0 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x268>  // b.any
   1b3a0:	ldp	x26, x27, [x29, #72]
   1b3a4:	add	x19, x19, x19, lsl #2
   1b3a8:	add	x19, x22, x19, lsl #6
   1b3ac:	add	x21, x21, #0x940
   1b3b0:	add	x21, x21, #0x188
   1b3b4:	add	x23, x23, #0x4a2
   1b3b8:	mov	w4, w20
   1b3bc:	mov	x2, x23
   1b3c0:	ldr	w5, [x19, #2128]
   1b3c4:	mov	x0, x21
   1b3c8:	ldr	w6, [x19, #2132]
   1b3cc:	mov	w3, #0xf0                  	// #240
   1b3d0:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1b3d4:	add	x1, x1, #0x5d8
   1b3d8:	bl	17bb0 <unified_log_info>
   1b3dc:	add	x8, x19, #0x800
   1b3e0:	ldr	w1, [x19, #2164]
   1b3e4:	ldr	w2, [x19, #2168]
   1b3e8:	mov	w4, w20
   1b3ec:	mov	w3, #0xf2                  	// #242
   1b3f0:	ldp	w5, w6, [x8, #136]
   1b3f4:	ldp	w7, w0, [x8, #144]
   1b3f8:	str	w0, [sp]
   1b3fc:	str	w1, [sp, #8]
   1b400:	mov	x0, x21
   1b404:	str	w2, [sp, #16]
   1b408:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1b40c:	mov	x2, x23
   1b410:	add	x1, x1, #0x610
   1b414:	bl	17bb0 <unified_log_info>
   1b418:	ldr	w6, [x19, #2160]
   1b41c:	mov	w5, w24
   1b420:	ldr	x7, [x19, #2144]
   1b424:	mov	w4, w20
   1b428:	ldr	x0, [x19, #2152]
   1b42c:	mov	x2, x23
   1b430:	str	x0, [sp]
   1b434:	mov	w3, #0xf4                  	// #244
   1b438:	mov	x0, x21
   1b43c:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1b440:	add	x1, x1, #0x670
   1b444:	bl	17bb0 <unified_log_info>
   1b448:	mov	w0, w24
   1b44c:	ldr	x25, [sp, #96]
   1b450:	ldp	x19, x20, [sp, #48]
   1b454:	ldp	x21, x22, [sp, #64]
   1b458:	ldp	x23, x24, [sp, #80]
   1b45c:	ldp	x29, x30, [sp, #32]
   1b460:	add	sp, sp, #0x80
   1b464:	ret
   1b468:	adrp	x6, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1b46c:	add	x6, x6, #0x598
   1b470:	b	1b2f4 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0xbc>
   1b474:	nop
   1b478:	bl	1d8a0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)>
   1b47c:	mov	w24, w0
   1b480:	b	1b350 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x118>
   1b484:	nop
   1b488:	mov	x1, x24
   1b48c:	mov	w2, w20
   1b490:	mov	x0, x22
   1b494:	bl	1f040 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)>
   1b498:	mov	w24, w0
   1b49c:	b	1b350 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x118>
   1b4a0:	ldr	w2, [x27, x25]
   1b4a4:	mov	x9, #0x1290                	// #4752
   1b4a8:	add	x1, x26, x9
   1b4ac:	mov	w0, w20
   1b4b0:	add	x1, x27, x1
   1b4b4:	add	w2, w2, w2, lsl #1
   1b4b8:	bl	18bf0 <pmu_aicpu_flush_buffers(int, int const*, int)>
   1b4bc:	ldp	x26, x27, [x29, #72]
   1b4c0:	b	1b3a4 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x16c>
   1b4c4:	nop
   1b4c8:	mov	w0, w20
   1b4cc:	bl	10430 <dump_args_flush(int)>
   1b4d0:	mov	w0, w20
   1b4d4:	bl	e7f8 <dump_args_close_run(int)>
   1b4d8:	b	1b394 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x15c>
   1b4dc:	nop
   1b4e0:	ldr	w2, [x27, x25]
   1b4e4:	mov	x10, #0x1290                	// #4752
   1b4e8:	add	x1, x26, x10
   1b4ec:	mov	w0, w20
   1b4f0:	add	x1, x27, x1
   1b4f4:	add	w2, w2, w2, lsl #1
   1b4f8:	bl	12228 <chip_swimlane_aicpu_flush(int, int const*, int)>
   1b4fc:	ldr	x0, [x22]
   1b500:	add	x0, x0, #0x5c, lsl #12
   1b504:	ldr	w0, [x0, #15808]
   1b508:	cmp	w0, #0x2
   1b50c:	b.ls	1b388 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x150>  // b.plast
   1b510:	mov	w0, w20
   1b514:	bl	14138 <chip_swimlane_aicpu_flush_sched_phase_buffer(int)>
   1b518:	b	1b388 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x150>
   1b51c:	nop
000000000001b710 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)>:
   1b710:	ldrsh	w10, [x2, #46]
   1b714:	cmp	w10, #0x1
   1b718:	b.eq	1b850 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x140>  // b.none
   1b71c:	ldur	x4, [x2, #-64]
   1b720:	mov	w3, #0x0                   	// #0
   1b724:	mov	w6, w4
   1b728:	lsr	x5, x4, #62
   1b72c:	cbnz	x5, 1b7e0 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0xd0>
   1b730:	mov	w7, #0x14                  	// #20
   1b734:	ldr	x5, [x0, #24]
   1b738:	ldp	x12, x11, [x0, #8]
   1b73c:	umull	x4, w6, w7
   1b740:	ldr	x8, [x0, #64]
   1b744:	ldr	w13, [x12, #12]
   1b748:	ldr	w5, [x5, x4]
   1b74c:	add	w5, w3, w5
   1b750:	cbz	x8, 1b818 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x108>
   1b754:	ubfiz	x6, x6, #5, #32
   1b758:	ldr	x14, [x0, #32]
   1b75c:	mov	w9, #0x2c                  	// #44
   1b760:	add	x15, x8, x6
   1b764:	ldr	w4, [x8, x6]
   1b768:	add	w3, w3, w4
   1b76c:	umaddl	x3, w3, w7, x11
   1b770:	ldr	w4, [x3, #12]
   1b774:	umaddl	x3, w4, w9, x14
   1b778:	ldr	w6, [x3, #28]
   1b77c:	cmp	w6, #0x1
   1b780:	b.eq	1b7f0 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0xe0>  // b.none
   1b784:	mov	w6, w1
   1b788:	ldrb	w3, [x2, #56]
   1b78c:	madd	w4, w4, w13, w6
   1b790:	fmov	d0, x3
   1b794:	ldr	w7, [x12, #152]
   1b798:	ldr	x6, [x0, #112]
   1b79c:	cnt	v0.8b, v0.8b
   1b7a0:	ldr	x8, [x0, #56]
   1b7a4:	mov	w0, #0x0                   	// #0
   1b7a8:	umaddl	x1, w1, w7, x5
   1b7ac:	add	x4, x8, x4, lsl #4
   1b7b0:	addv	b0, v0.8b
   1b7b4:	ldrh	w3, [x6, x1, lsl #1]
   1b7b8:	ldr	w4, [x4, #12]
   1b7bc:	add	w3, w3, #0x1
   1b7c0:	and	w3, w3, #0xffff
   1b7c4:	strh	w3, [x6, x1, lsl #1]
   1b7c8:	umov	w1, v0.b[0]
   1b7cc:	mul	w1, w1, w4
   1b7d0:	cmp	w3, w1
   1b7d4:	b.eq	1b828 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x118>  // b.none
   1b7d8:	ret
   1b7dc:	nop
   1b7e0:	mov	w3, w4
   1b7e4:	ubfx	x6, x4, #32, #20
   1b7e8:	b	1b730 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x20>
   1b7ec:	nop
   1b7f0:	ldrb	w3, [x3, #33]
   1b7f4:	mov	w6, w1
   1b7f8:	cbnz	w3, 1b788 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x78>
   1b7fc:	ldr	w7, [x15, #20]
   1b800:	add	w6, w1, w13
   1b804:	sub	w3, w6, w7
   1b808:	cmp	w1, w7
   1b80c:	sub	w6, w1, w7
   1b810:	csel	w6, w6, w3, cs	// cs = hs, nlast
   1b814:	b	1b788 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x78>
   1b818:	umaddl	x3, w5, w7, x11
   1b81c:	mov	w6, w1
   1b820:	ldr	w4, [x3, #12]
   1b824:	b	1b788 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x78>
   1b828:	add	x2, x2, #0x2c
   1b82c:	ldaxrh	w0, [x2]
   1b830:	add	w1, w0, w3
   1b834:	stlxrh	w4, w1, [x2]
   1b838:	cbnz	w4, 1b82c <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x11c>
   1b83c:	add	w3, w3, w0, sxth
   1b840:	cmp	w3, w10
   1b844:	cset	w0, eq	// eq = none
   1b848:	ret
   1b84c:	nop
   1b850:	add	x2, x2, #0x2c
   1b854:	mov	w0, #0x1                   	// #1
   1b858:	stlrh	w0, [x2]
   1b85c:	mov	w0, w10
   1b860:	ret
   1b864:	nop
000000000001b868 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>:
   1b868:	lsr	x4, x2, #32
   1b86c:	stp	x29, x30, [sp, #-96]!
   1b870:	mov	w12, #0x2c                  	// #44
   1b874:	mov	w30, w2
   1b878:	mov	x29, sp
   1b87c:	umull	x5, w4, w12
   1b880:	ldr	x6, [x0, #32]
   1b884:	mov	w16, w4
   1b888:	mov	w7, w1
   1b88c:	add	x6, x6, x5
   1b890:	cbz	w2, 1b8a8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1b894:	ldr	x8, [x0, #24]
   1b898:	mov	w9, #0x14                  	// #20
   1b89c:	umaddl	x10, w2, w9, x8
   1b8a0:	ldr	w10, [x10, #16]
   1b8a4:	cbnz	w10, 1ba58 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x1f0>
   1b8a8:	ldrb	w8, [x6, #33]
   1b8ac:	add	x11, x0, #0x8
   1b8b0:	ldr	x10, [x11, #56]
   1b8b4:	cbz	w8, 1b938 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xd0>
   1b8b8:	ldr	x5, [x11, #16]
   1b8bc:	mov	w3, #0x14                  	// #20
   1b8c0:	ldr	x1, [x0, #8]
   1b8c4:	ldr	w6, [x0, #200]
   1b8c8:	umaddl	x3, w2, w3, x5
   1b8cc:	ldr	w5, [x1, #12]
   1b8d0:	ldr	w1, [x3, #8]
   1b8d4:	madd	w5, w5, w6, w1
   1b8d8:	cbz	x10, 1b8e8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x80>
   1b8dc:	ubfiz	x1, x2, #5, #32
   1b8e0:	add	x10, x10, x1
   1b8e4:	ldr	w1, [x10, #4]
   1b8e8:	sub	w1, w4, w1
   1b8ec:	mov	w3, #0x18                  	// #24
   1b8f0:	add	w1, w1, w5
   1b8f4:	ldr	x6, [x0, #160]
   1b8f8:	add	x0, x0, #0x200
   1b8fc:	umull	x3, w1, w3
   1b900:	add	x5, x6, x3
   1b904:	str	w2, [x6, x3]
   1b908:	str	w4, [x5, #4]
   1b90c:	ldr	w2, [x0]
   1b910:	str	w2, [x5, #8]
   1b914:	ldaxr	w3, [x0]
   1b918:	cmp	w3, w2
   1b91c:	b.ne	1b928 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xc0>  // b.any
   1b920:	stlxr	w4, w1, [x0]
   1b924:	cmp	w4, #0x0
   1b928:	mov	w2, w3
   1b92c:	b.ne	1b910 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xa8>  // b.any
   1b930:	ldp	x29, x30, [sp], #96
   1b934:	ret
   1b938:	ldr	x12, [x11, #24]
   1b93c:	ldrb	w14, [x6, #32]
   1b940:	add	x12, x12, x5
   1b944:	sub	w14, w14, #0x1
   1b948:	ldr	w6, [x12, #40]
   1b94c:	cbz	x10, 1baa8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x240>
   1b950:	ldr	x5, [x0, #8]
   1b954:	cmn	w6, #0x1
   1b958:	ldr	w13, [x5, #12]
   1b95c:	b.eq	1bab8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x250>  // b.none
   1b960:	ubfiz	x8, x2, #5, #32
   1b964:	add	x8, x10, x8
   1b968:	ldr	w5, [x8, #20]
   1b96c:	add	w6, w6, w5
   1b970:	cmp	w6, w13
   1b974:	sub	w5, w6, w13
   1b978:	csel	w6, w5, w6, cs	// cs = hs, nlast
   1b97c:	cmn	w6, #0x1
   1b980:	b.eq	1bab8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x250>  // b.none
   1b984:	ldr	x11, [x11, #16]
   1b988:	mov	w10, #0x14                  	// #20
   1b98c:	ldr	w5, [x0, #200]
   1b990:	ldr	w9, [x8, #4]
   1b994:	umaddl	x8, w2, w10, x11
   1b998:	mul	w5, w6, w5
   1b99c:	ldr	w8, [x8, #8]
   1b9a0:	sub	w9, w4, w9
   1b9a4:	add	w5, w5, w8
   1b9a8:	add	w8, w9, w5
   1b9ac:	mov	w12, #0x18                  	// #24
   1b9b0:	ldr	x10, [x0, #160]
   1b9b4:	mov	w5, #0x28                  	// #40
   1b9b8:	mov	x13, #0xffffffff            	// #4294967295
   1b9bc:	mov	w15, w14
   1b9c0:	umull	x11, w8, w12
   1b9c4:	cmp	w1, w6
   1b9c8:	umull	x5, w1, w5
   1b9cc:	add	x9, x10, x11
   1b9d0:	add	x16, x5, #0xf7
   1b9d4:	str	w2, [x10, x11]
   1b9d8:	str	w4, [x9, #4]
   1b9dc:	stp	x13, x3, [x9, #8]
   1b9e0:	b.eq	1bcd0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x468>  // b.none
   1b9e4:	mov	w2, w6
   1b9e8:	add	x2, x2, x2, lsl #1
   1b9ec:	add	x1, x2, x5
   1b9f0:	add	x2, x2, x16
   1b9f4:	add	x1, x1, x15
   1b9f8:	add	x15, x2, x15
   1b9fc:	add	x1, x0, x1, lsl #3
   1ba00:	lsl	x15, x15, #3
   1ba04:	ldr	w2, [x1, #1976]
   1ba08:	str	w2, [x9, #8]
   1ba0c:	ldr	w2, [x0, x15]
   1ba10:	cmn	w2, #0x1
   1ba14:	b.ne	1ba1c <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x1b4>  // b.any
   1ba18:	str	w8, [x1, #1980]
   1ba1c:	add	x7, x7, x7, lsl #2
   1ba20:	str	w8, [x1, #1976]
   1ba24:	add	x0, x0, x7, lsl #6
   1ba28:	add	w6, w6, w6, lsl #1
   1ba2c:	add	w14, w6, w14
   1ba30:	mov	x1, #0x1                   	// #1
   1ba34:	ldr	w2, [x0, #2188]
   1ba38:	lsl	x1, x1, x14
   1ba3c:	ldr	x3, [x0, #2120]
   1ba40:	add	w2, w2, #0x1
   1ba44:	str	w2, [x0, #2188]
   1ba48:	orr	x1, x1, x3
   1ba4c:	str	x1, [x0, #2120]
   1ba50:	ldp	x29, x30, [sp], #96
   1ba54:	ret
   1ba58:	sub	w11, w2, #0x1
   1ba5c:	umaddl	x8, w11, w9, x8
   1ba60:	ldr	w8, [x8, #16]
   1ba64:	cbz	w8, 1b8a8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1ba68:	ldr	x8, [x0, #120]
   1ba6c:	add	x11, x8, x11
   1ba70:	ldarb	w8, [x11]
   1ba74:	tst	w8, #0xff
   1ba78:	b.ne	1b8a8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>  // b.any
   1ba7c:	fmov	d0, x3
   1ba80:	add	x9, x7, x7, lsl #2
   1ba84:	add	x9, x0, x9, lsl #6
   1ba88:	cnt	v0.8b, v0.8b
   1ba8c:	ldr	w10, [x9, #2180]
   1ba90:	addv	b0, v0.8b
   1ba94:	umov	w8, v0.b[0]
   1ba98:	add	w8, w10, w8, uxtb
   1ba9c:	str	w8, [x9, #2180]
   1baa0:	b	1b8a8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1baa4:	nop
   1baa8:	cmn	w6, #0x1
   1baac:	b.ne	1bd28 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x4c0>  // b.any
   1bab0:	ldr	x5, [x0, #8]
   1bab4:	ldr	w13, [x5, #12]
   1bab8:	cbz	w13, 1b930 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xc8>
   1babc:	mov	w17, #0x28                  	// #40
   1bac0:	stp	x19, x20, [x29, #16]
   1bac4:	neg	x19, x7, lsl #2
   1bac8:	mov	w15, w14
   1bacc:	umull	x17, w1, w17
   1bad0:	sub	x19, x19, x7
   1bad4:	mov	w5, #0x14                  	// #20
   1bad8:	add	x7, x7, x7, lsl #2
   1badc:	stp	x21, x22, [x29, #32]
   1bae0:	add	x20, x17, #0xf0
   1bae4:	add	x8, x15, x17
   1bae8:	add	x21, x15, x7, lsl #3
   1baec:	ubfiz	x22, x2, #5, #32
   1baf0:	add	x20, x20, x15
   1baf4:	add	x8, x0, x8, lsl #3
   1baf8:	add	x21, x21, #0xf0
   1bafc:	umull	x2, w2, w5
   1bb00:	add	x22, x10, x22
   1bb04:	add	x20, x0, x20, lsl #3
   1bb08:	add	x8, x8, #0x7bc
   1bb0c:	lsl	x17, x17, #3
   1bb10:	lsl	x19, x19, #6
   1bb14:	add	x7, x0, x7, lsl #6
   1bb18:	add	x21, x0, x21, lsl #3
   1bb1c:	stp	x23, x24, [x29, #48]
   1bb20:	mul	w9, w13, w4
   1bb24:	stp	x25, x26, [x29, #64]
   1bb28:	mov	w4, #0x0                   	// #0
   1bb2c:	ldr	x18, [x0, #56]
   1bb30:	mov	w23, #0x18                  	// #24
   1bb34:	mov	x24, #0xffffffff            	// #4294967295
   1bb38:	mov	x25, #0x1                   	// #1
   1bb3c:	str	x27, [x29, #80]
   1bb40:	cbz	x10, 1bc60 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x3f8>
   1bb44:	ldr	w5, [x12, #28]
   1bb48:	cmp	w5, #0x1
   1bb4c:	mov	w5, w4
   1bb50:	b.eq	1bb98 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x330>  // b.none
   1bb54:	add	w5, w9, w5
   1bb58:	lsl	x5, x5, #4
   1bb5c:	ldr	x5, [x18, x5]
   1bb60:	ands	x6, x3, x5
   1bb64:	b.ne	1bbcc <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x364>  // b.any
   1bb68:	add	w4, w4, #0x1
   1bb6c:	add	x8, x8, #0x18
   1bb70:	cmp	w4, w13
   1bb74:	b.ne	1bb40 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2d8>  // b.any
   1bb78:	ldp	x19, x20, [x29, #16]
   1bb7c:	ldp	x21, x22, [x29, #32]
   1bb80:	ldp	x23, x24, [x29, #48]
   1bb84:	ldp	x25, x26, [x29, #64]
   1bb88:	ldr	x27, [x29, #80]
   1bb8c:	ldp	x29, x30, [sp], #96
   1bb90:	ret
   1bb94:	nop
   1bb98:	ldrb	w6, [x12, #33]
   1bb9c:	cbnz	w6, 1bb54 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2ec>
   1bba0:	ldr	w6, [x22, #20]
   1bba4:	sub	w5, w13, w6
   1bba8:	cmp	w4, w6
   1bbac:	add	w26, w5, w4
   1bbb0:	sub	w5, w4, w6
   1bbb4:	csel	w5, w5, w26, cs	// cs = hs, nlast
   1bbb8:	add	w5, w9, w5
   1bbbc:	lsl	x5, x5, #4
   1bbc0:	ldr	x5, [x18, x5]
   1bbc4:	ands	x6, x3, x5
   1bbc8:	b.eq	1bb68 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x300>  // b.none
   1bbcc:	ldr	x5, [x11, #16]
   1bbd0:	ldr	w27, [x22, #4]
   1bbd4:	add	x5, x5, x2
   1bbd8:	ldr	w5, [x5, #8]
   1bbdc:	add	w26, w16, w5
   1bbe0:	ldr	w5, [x0, #200]
   1bbe4:	mul	w5, w4, w5
   1bbe8:	sub	w5, w5, w27
   1bbec:	ldr	x27, [x0, #160]
   1bbf0:	add	w5, w5, w26
   1bbf4:	cmp	w1, w4
   1bbf8:	umull	x26, w5, w23
   1bbfc:	str	w30, [x27, x26]
   1bc00:	add	x26, x27, x26
   1bc04:	str	w16, [x26, #4]
   1bc08:	stp	x24, x6, [x26, #8]
   1bc0c:	b.eq	1bc90 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x428>  // b.none
   1bc10:	add	x6, x19, x8
   1bc14:	ldur	w27, [x8, #-4]
   1bc18:	add	x6, x6, x17
   1bc1c:	str	w27, [x26, #8]
   1bc20:	ldur	w6, [x6, #-4]
   1bc24:	cmn	w6, #0x1
   1bc28:	b.ne	1bc30 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x3c8>  // b.any
   1bc2c:	str	w5, [x8]
   1bc30:	stur	w5, [x8, #-4]
   1bc34:	add	w5, w4, w4, lsl #1
   1bc38:	add	w5, w5, w14
   1bc3c:	ldr	x6, [x7, #2120]
   1bc40:	lsl	x5, x25, x5
   1bc44:	orr	x5, x5, x6
   1bc48:	str	x5, [x7, #2120]
   1bc4c:	ldr	w5, [x7, #2188]
   1bc50:	add	w5, w5, #0x1
   1bc54:	str	w5, [x7, #2188]
   1bc58:	b	1bb68 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x300>
   1bc5c:	nop
   1bc60:	add	w5, w4, w9
   1bc64:	lsl	x5, x5, #4
   1bc68:	ldr	x5, [x18, x5]
   1bc6c:	ands	x6, x3, x5
   1bc70:	b.eq	1bb68 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x300>  // b.none
   1bc74:	ldr	x5, [x11, #16]
   1bc78:	add	x5, x5, x2
   1bc7c:	ldr	w27, [x5, #8]
   1bc80:	ldr	w5, [x0, #200]
   1bc84:	add	w26, w16, w27
   1bc88:	mul	w5, w4, w5
   1bc8c:	b	1bbe8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x380>
   1bc90:	ldr	w6, [x20]
   1bc94:	cmn	w6, #0x1
   1bc98:	b.eq	1bd48 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x4e0>  // b.none
   1bc9c:	ldr	w6, [x21, #4]
   1bca0:	umaddl	x27, w6, w23, x27
   1bca4:	str	w5, [x27, #8]
   1bca8:	mov	w6, w4
   1bcac:	add	x6, x6, x6, lsl #2
   1bcb0:	add	x26, x15, x6, lsl #3
   1bcb4:	add	x6, x0, x6, lsl #6
   1bcb8:	add	x26, x0, x26, lsl #3
   1bcbc:	str	w5, [x26, #1924]
   1bcc0:	ldr	w5, [x6, #2184]
   1bcc4:	add	w5, w5, #0x1
   1bcc8:	str	w5, [x6, #2184]
   1bccc:	b	1bb68 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x300>
   1bcd0:	add	x5, x15, x5
   1bcd4:	mov	w1, w1
   1bcd8:	add	x5, x0, x5, lsl #3
   1bcdc:	ldr	w2, [x5, #1920]
   1bce0:	cmn	w2, #0x1
   1bce4:	add	x2, x1, x1, lsl #2
   1bce8:	add	x2, x15, x2, lsl #3
   1bcec:	add	x2, x0, x2, lsl #3
   1bcf0:	b.eq	1bd50 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x4e8>  // b.none
   1bcf4:	ldr	w2, [x2, #1924]
   1bcf8:	umaddl	x10, w2, w12, x10
   1bcfc:	str	w8, [x10, #8]
   1bd00:	add	x1, x1, x1, lsl #2
   1bd04:	add	x15, x15, x1, lsl #3
   1bd08:	add	x1, x0, x1, lsl #6
   1bd0c:	add	x0, x0, x15, lsl #3
   1bd10:	str	w8, [x0, #1924]
   1bd14:	ldr	w0, [x1, #2184]
   1bd18:	add	w0, w0, #0x1
   1bd1c:	str	w0, [x1, #2184]
   1bd20:	b	1b930 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xc8>
   1bd24:	nop
   1bd28:	ldr	x9, [x11, #16]
   1bd2c:	mov	w8, #0x14                  	// #20
   1bd30:	ldr	w5, [x0, #200]
   1bd34:	umaddl	x8, w2, w8, x9
   1bd38:	mul	w5, w6, w5
   1bd3c:	ldr	w9, [x8, #8]
   1bd40:	mov	w8, w9
   1bd44:	b	1b9a0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x138>
   1bd48:	str	w5, [x21]
   1bd4c:	b	1bca8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x440>
   1bd50:	str	w8, [x2, #1920]
   1bd54:	b	1bd00 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x498>
000000000001bd58 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>:
   1bd58:	lsr	x5, x2, #32
   1bd5c:	stp	x29, x30, [sp, #-32]!
   1bd60:	mov	w4, #0x2c                  	// #44
   1bd64:	mov	x29, sp
   1bd68:	umull	x4, w5, w4
   1bd6c:	ldr	x9, [x0, #32]
   1bd70:	stp	x19, x20, [sp, #16]
   1bd74:	mov	x19, x0
   1bd78:	add	x6, x9, x4
   1bd7c:	ldrb	w3, [x6, #36]
   1bd80:	cbz	w3, 1be78 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x120>
   1bd84:	mov	w20, w1
   1bd88:	ldrb	w10, [x6, #32]
   1bd8c:	add	x3, x20, x20, lsl #2
   1bd90:	ldrb	w0, [x6, #34]
   1bd94:	add	x3, x19, x3, lsl #6
   1bd98:	ldr	w8, [x3, #2132]
   1bd9c:	ldr	w7, [x3, #2168]
   1bda0:	add	w8, w8, #0x1
   1bda4:	str	w8, [x3, #2132]
   1bda8:	add	w7, w7, #0x1
   1bdac:	str	w7, [x3, #2168]
   1bdb0:	cbnz	w10, 1bf0c <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x1b4>
   1bdb4:	ldrb	w3, [x6, #35]
   1bdb8:	cbnz	w3, 1bdc0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x68>
   1bdbc:	cbz	w0, 1bf90 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x238>
   1bdc0:	add	x8, x19, #0x8
   1bdc4:	ldr	x7, [x8, #16]
   1bdc8:	mov	w4, #0x14                  	// #20
   1bdcc:	ldr	x8, [x19, #8]
   1bdd0:	ldr	w3, [x19, #200]
   1bdd4:	ldr	x6, [x19, #64]
   1bdd8:	umaddl	x4, w2, w4, x7
   1bddc:	ldr	w7, [x8, #12]
   1bde0:	ldr	w4, [x4, #8]
   1bde4:	madd	w7, w3, w7, w4
   1bde8:	cbz	x6, 1bdf8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xa0>
   1bdec:	ubfiz	x3, x2, #5, #32
   1bdf0:	add	x6, x6, x3
   1bdf4:	ldr	w4, [x6, #4]
   1bdf8:	sub	w3, w5, w4
   1bdfc:	mov	w4, #0x18                  	// #24
   1be00:	add	w3, w3, w7
   1be04:	ldr	x6, [x19, #160]
   1be08:	umull	x4, w3, w4
   1be0c:	add	x7, x6, x4
   1be10:	str	w2, [x6, x4]
   1be14:	str	w5, [x7, #4]
   1be18:	cbz	w0, 1be28 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xd0>
   1be1c:	ldrb	w2, [x8, #28]
   1be20:	cmp	w2, #0x2
   1be24:	b.eq	1bf40 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x1e8>  // b.none
   1be28:	mov	w0, #0x140                 	// #320
   1be2c:	mov	w2, #0xffffffff            	// #-1
   1be30:	str	w2, [x7, #8]
   1be34:	umaddl	x1, w1, w0, x19
   1be38:	ldr	w0, [x1, #1968]
   1be3c:	cmp	w0, w2
   1be40:	b.eq	1bf80 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x228>  // b.none
   1be44:	add	x0, x20, x20, lsl #2
   1be48:	mov	w1, #0x18                  	// #24
   1be4c:	add	x0, x19, x0, lsl #6
   1be50:	ldr	w0, [x0, #1972]
   1be54:	umaddl	x6, w0, w1, x6
   1be58:	str	w3, [x6, #8]
   1be5c:	add	x20, x20, x20, lsl #2
   1be60:	mov	w0, #0x1                   	// #1
   1be64:	add	x19, x19, x20, lsl #6
   1be68:	str	w3, [x19, #1972]
   1be6c:	ldp	x19, x20, [sp, #16]
   1be70:	ldp	x29, x30, [sp], #32
   1be74:	ret
   1be78:	add	x8, x19, #0x8
   1be7c:	ldr	x10, [x8, #16]
   1be80:	mov	w7, #0x14                  	// #20
   1be84:	ldr	x3, [x19, #64]
   1be88:	mov	w0, w5
   1be8c:	ldr	x11, [x19, #104]
   1be90:	umaddl	x7, w2, w7, x10
   1be94:	ldr	w7, [x7, #8]
   1be98:	cbz	x3, 1beb0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x158>
   1be9c:	ubfiz	x10, x2, #5, #32
   1bea0:	add	w7, w7, w5
   1bea4:	add	x3, x3, x10
   1bea8:	ldr	w0, [x3, #4]
   1beac:	sub	w0, w7, w0
   1beb0:	add	x0, x11, x0, lsl #2
   1beb4:	ldaxr	w3, [x0]
   1beb8:	sub	w7, w3, #0x1
   1bebc:	stlxr	w10, w7, [x0]
   1bec0:	cbnz	w10, 1beb4 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x15c>
   1bec4:	cmp	w3, #0x1
   1bec8:	b.eq	1bee0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x188>  // b.none
   1becc:	cmp	w3, #0x0
   1bed0:	cset	w0, ne	// ne = any
   1bed4:	ldp	x19, x20, [sp, #16]
   1bed8:	ldp	x29, x30, [sp], #32
   1bedc:	ret
   1bee0:	mov	w20, w1
   1bee4:	ldrb	w11, [x6, #36]
   1bee8:	add	x3, x20, x20, lsl #2
   1beec:	ldrb	w10, [x6, #32]
   1bef0:	add	x3, x19, x3, lsl #6
   1bef4:	ldrb	w0, [x6, #34]
   1bef8:	ldr	w7, [x3, #2168]
   1befc:	add	w7, w7, #0x1
   1bf00:	str	w7, [x3, #2168]
   1bf04:	cbnz	w11, 1bdb0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x58>
   1bf08:	cbz	w10, 1bdc4 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x6c>
   1bf0c:	cbnz	w0, 1bdc0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x68>
   1bf10:	ldr	w3, [x6, #24]
   1bf14:	mov	x20, #0x1                   	// #1
   1bf18:	mov	x0, x19
   1bf1c:	cmp	w3, #0x40
   1bf20:	lsl	x3, x20, x3
   1bf24:	sub	x3, x3, #0x1
   1bf28:	csinv	x3, x3, xzr, cc	// cc = lo, ul, last
   1bf2c:	bl	1b868 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>
   1bf30:	mov	w0, w20
   1bf34:	ldp	x19, x20, [sp, #16]
   1bf38:	ldp	x29, x30, [sp], #32
   1bf3c:	ret
   1bf40:	ldr	w2, [x19, #184]
   1bf44:	sub	w2, w2, #0x1
   1bf48:	cmp	w1, w2
   1bf4c:	b.eq	1be28 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xd0>  // b.none
   1bf50:	add	x19, x19, #0x240
   1bf54:	ldr	w1, [x19]
   1bf58:	str	w1, [x7, #8]
   1bf5c:	ldaxr	w2, [x19]
   1bf60:	cmp	w2, w1
   1bf64:	b.ne	1bf70 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x218>  // b.any
   1bf68:	stlxr	w4, w3, [x19]
   1bf6c:	cmp	w4, #0x0
   1bf70:	mov	w1, w2
   1bf74:	b.eq	1bed4 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x17c>  // b.none
   1bf78:	b	1bf58 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x200>
   1bf7c:	nop
   1bf80:	add	x0, x20, x20, lsl #2
   1bf84:	add	x0, x19, x0, lsl #6
   1bf88:	str	w3, [x0, #1968]
   1bf8c:	b	1be5c <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x104>
   1bf90:	add	x3, x20, x20, lsl #2
   1bf94:	add	x8, x19, #0x8
   1bf98:	add	x3, x19, x3, lsl #6
   1bf9c:	ldrb	w7, [x3, #2136]
   1bfa0:	cbnz	w7, 1bdc4 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x6c>
   1bfa4:	ldr	w5, [x6, #12]
   1bfa8:	mov	w0, #0x1                   	// #1
   1bfac:	strb	w0, [x3, #2136]
   1bfb0:	mov	x0, #0x0                   	// #0
   1bfb4:	bfxil	x0, x2, #0, #32
   1bfb8:	ldr	w2, [x9, x4]
   1bfbc:	cbnz	w5, 1bfc8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x270>
   1bfc0:	ldr	x3, [x19, #48]
   1bfc4:	ldr	w2, [x3, w2, uxtw #2]
   1bfc8:	bfi	x0, x2, #32, #32
   1bfcc:	add	x20, x20, x20, lsl #2
   1bfd0:	mov	x2, x0
   1bfd4:	mov	x0, x19
   1bfd8:	add	x19, x19, x20, lsl #6
   1bfdc:	bl	1bff0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1bfe0:	and	w0, w0, #0xff
   1bfe4:	strb	wzr, [x19, #2136]
   1bfe8:	b	1bed4 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x17c>
   1bfec:	nop
000000000001bff0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>:
   1bff0:	stp	x29, x30, [sp, #-112]!
   1bff4:	mov	w3, #0x14                  	// #20
   1bff8:	mov	w8, w2
   1bffc:	mov	x29, sp
   1c000:	stp	x19, x20, [sp, #16]
   1c004:	mov	x20, x0
   1c008:	mov	w0, w1
   1c00c:	stp	x21, x22, [sp, #32]
   1c010:	add	x0, x0, x0, lsl #2
   1c014:	stp	x23, x24, [sp, #48]
   1c018:	add	x0, x20, x0, lsl #6
   1c01c:	ldr	x5, [x20, #64]
   1c020:	ldr	x6, [x20, #24]
   1c024:	umull	x3, w2, w3
   1c028:	mov	w21, w1
   1c02c:	mov	w22, w2
   1c030:	ldr	w4, [x0, #2164]
   1c034:	lsr	x1, x2, #32
   1c038:	str	x26, [sp, #72]
   1c03c:	add	x7, x6, x3
   1c040:	str	x28, [sp, #88]
   1c044:	add	w2, w4, #0x1
   1c048:	str	x8, [x29, #104]
   1c04c:	add	w26, w1, #0x1
   1c050:	str	w2, [x0, #2164]
   1c054:	cbz	x5, 1c1f0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x200>
   1c058:	lsl	x0, x8, #5
   1c05c:	add	x28, x20, #0x8
   1c060:	ldr	w24, [x5, x0]
   1c064:	ldr	w0, [x7, #4]
   1c068:	add	w24, w24, w0
   1c06c:	cmp	w26, w24
   1c070:	b.eq	1c208 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x218>  // b.none
   1c074:	mov	w0, #0x14                  	// #20
   1c078:	ldr	x4, [x28, #8]
   1c07c:	umull	x1, w1, w0
   1c080:	add	x23, x4, x1
   1c084:	ldr	w0, [x23, #8]
   1c088:	cbz	w0, 1c140 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x150>
   1c08c:	str	x25, [x29, #64]
   1c090:	mov	w19, #0x0                   	// #0
   1c094:	str	x27, [x29, #80]
   1c098:	mov	w25, #0x2c                  	// #44
   1c09c:	b	1c0c8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xd8>
   1c0a0:	bfxil	x27, x6, #0, #32
   1c0a4:	bfi	x27, x2, #32, #32
   1c0a8:	mov	x2, x27
   1c0ac:	bl	1bd58 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1c0b0:	tst	w0, #0xff
   1c0b4:	b.eq	1c110 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x120>  // b.none
   1c0b8:	ldr	w0, [x23, #8]
   1c0bc:	ldr	x5, [x28, #56]
   1c0c0:	cmp	w0, w19
   1c0c4:	b.ls	1c138 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x148>  // b.plast
   1c0c8:	ldr	w3, [x23, #4]
   1c0cc:	mov	w6, w22
   1c0d0:	ldr	x2, [x28, #32]
   1c0d4:	mov	w1, w21
   1c0d8:	add	w3, w19, w3
   1c0dc:	mov	x0, x20
   1c0e0:	add	w19, w19, #0x1
   1c0e4:	ldr	w2, [x2, x3, lsl #2]
   1c0e8:	cbnz	x5, 1c0a0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xb0>
   1c0ec:	ldr	x3, [x28, #24]
   1c0f0:	umaddl	x3, w2, w25, x3
   1c0f4:	ldr	w6, [x3, #16]
   1c0f8:	bfxil	x27, x6, #0, #32
   1c0fc:	bfi	x27, x2, #32, #32
   1c100:	mov	x2, x27
   1c104:	bl	1bd58 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1c108:	tst	w0, #0xff
   1c10c:	b.ne	1c0b8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xc8>  // b.any
   1c110:	ldr	x25, [x29, #64]
   1c114:	ldr	x27, [x29, #80]
   1c118:	mov	w0, #0x0                   	// #0
   1c11c:	ldp	x19, x20, [sp, #16]
   1c120:	ldp	x21, x22, [sp, #32]
   1c124:	ldp	x23, x24, [sp, #48]
   1c128:	ldr	x26, [sp, #72]
   1c12c:	ldr	x28, [sp, #88]
   1c130:	ldp	x29, x30, [sp], #112
   1c134:	ret
   1c138:	ldr	x25, [x29, #64]
   1c13c:	ldr	x27, [x29, #80]
   1c140:	cbz	x5, 1c1b0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1c0>
   1c144:	ldr	w0, [x23, #16]
   1c148:	cmn	w0, #0x1
   1c14c:	b.eq	1c1b0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1c0>  // b.none
   1c150:	ldr	x1, [x29, #104]
   1c154:	ldr	x22, [x28, #64]
   1c158:	add	x5, x5, x1, lsl #5
   1c15c:	ldr	w1, [x5, #8]
   1c160:	add	w0, w0, w1
   1c164:	add	x22, x22, x0, lsl #3
   1c168:	ldr	w0, [x22, #4]
   1c16c:	cbz	w0, 1c1b0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1c0>
   1c170:	mov	w19, #0x0                   	// #0
   1c174:	b	1c184 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x194>
   1c178:	ldr	w0, [x22, #4]
   1c17c:	cmp	w0, w19
   1c180:	b.ls	1c1b0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1c0>  // b.plast
   1c184:	ldr	w2, [x22]
   1c188:	mov	w1, w21
   1c18c:	ldr	x3, [x28, #72]
   1c190:	mov	x0, x20
   1c194:	add	w2, w19, w2
   1c198:	add	w19, w19, #0x1
   1c19c:	ldr	x2, [x3, x2, lsl #3]
   1c1a0:	bl	1bd58 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1c1a4:	tst	w0, #0xff
   1c1a8:	b.ne	1c178 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x188>  // b.any
   1c1ac:	b	1c118 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x128>
   1c1b0:	mov	w0, #0x1                   	// #1
   1c1b4:	cmp	w26, w24
   1c1b8:	b.ne	1c11c <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x12c>  // b.any
   1c1bc:	ldr	x1, [x20, #120]
   1c1c0:	ldr	x2, [x29, #104]
   1c1c4:	add	x23, x1, x2
   1c1c8:	mov	w1, #0x2                   	// #2
   1c1cc:	stlrb	w1, [x23]
   1c1d0:	ldp	x19, x20, [sp, #16]
   1c1d4:	ldp	x21, x22, [sp, #32]
   1c1d8:	ldp	x23, x24, [sp, #48]
   1c1dc:	ldr	x26, [sp, #72]
   1c1e0:	ldr	x28, [sp, #88]
   1c1e4:	ldp	x29, x30, [sp], #112
   1c1e8:	ret
   1c1ec:	nop
   1c1f0:	ldr	w24, [x6, x3]
   1c1f4:	add	x28, x20, #0x8
   1c1f8:	ldr	w0, [x7, #4]
   1c1fc:	add	w24, w24, w0
   1c200:	cmp	w26, w24
   1c204:	b.ne	1c074 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x84>  // b.any
   1c208:	ldr	x2, [x29, #104]
   1c20c:	ldr	x0, [x20, #120]
   1c210:	add	x0, x0, x2
   1c214:	mov	w2, #0x1                   	// #1
   1c218:	stlrb	w2, [x0]
   1c21c:	ldr	x5, [x28, #56]
   1c220:	b	1c074 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x84>
   1c224:	nop
000000000001c228 <simpler::hbg::prg::Executor::software(unsigned int)>:
   1c228:	stp	x29, x30, [sp, #-160]!
   1c22c:	mov	x29, sp
   1c230:	stp	x19, x20, [sp, #16]
   1c234:	mov	w20, w1
   1c238:	stp	x23, x24, [sp, #48]
   1c23c:	mov	x23, x20
   1c240:	mov	w24, #0x140                 	// #320
   1c244:	add	x20, x20, x20, lsl #2
   1c248:	mov	x19, x0
   1c24c:	add	x20, x0, x20, lsl #6
   1c250:	umaddl	x24, w23, w24, x0
   1c254:	stp	x21, x22, [sp, #32]
   1c258:	stp	x26, x27, [sp, #72]
   1c25c:	add	x0, x24, #0x7b0
   1c260:	str	x28, [sp, #88]
   1c264:	str	x0, [x29, #120]
   1c268:	ldr	x0, [x29, #120]
   1c26c:	ldr	w0, [x0]
   1c270:	cmn	w0, #0x1
   1c274:	b.eq	1c4f4 <simpler::hbg::prg::Executor::software(unsigned int)+0x2cc>  // b.none
   1c278:	mov	w1, #0x18                  	// #24
   1c27c:	ldr	x2, [x19, #160]
   1c280:	umull	x0, w0, w1
   1c284:	add	x3, x2, x0
   1c288:	ldr	w1, [x3, #8]
   1c28c:	str	w1, [x20, #1968]
   1c290:	cmn	w1, #0x1
   1c294:	b.ne	1c29c <simpler::hbg::prg::Executor::software(unsigned int)+0x74>  // b.any
   1c298:	str	w1, [x20, #1972]
   1c29c:	ldr	w4, [x3, #4]
   1c2a0:	mov	w1, #0x2c                  	// #44
   1c2a4:	ldr	x5, [x2, x0]
   1c2a8:	ldr	w21, [x2, x0]
   1c2ac:	ldr	x3, [x19, #32]
   1c2b0:	umull	x0, w4, w1
   1c2b4:	str	x5, [x29, #104]
   1c2b8:	str	w4, [x29, #112]
   1c2bc:	add	x28, x3, x0
   1c2c0:	ldrb	w1, [x28, #32]
   1c2c4:	cbnz	w1, 1c318 <simpler::hbg::prg::Executor::software(unsigned int)+0xf0>
   1c2c8:	ldr	w1, [x28, #12]
   1c2cc:	bfxil	x27, x21, #0, #32
   1c2d0:	ldr	w0, [x3, x0]
   1c2d4:	cbnz	w1, 1c2e0 <simpler::hbg::prg::Executor::software(unsigned int)+0xb8>
   1c2d8:	ldr	x1, [x19, #48]
   1c2dc:	ldr	w0, [x1, w0, uxtw #2]
   1c2e0:	bfi	x27, x0, #32, #32
   1c2e4:	mov	w1, w23
   1c2e8:	mov	x2, x27
   1c2ec:	mov	x0, x19
   1c2f0:	bl	1bff0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1c2f4:	ands	w0, w0, #0xff
   1c2f8:	b.ne	1c268 <simpler::hbg::prg::Executor::software(unsigned int)+0x40>  // b.any
   1c2fc:	ldp	x19, x20, [sp, #16]
   1c300:	ldp	x21, x22, [sp, #32]
   1c304:	ldp	x23, x24, [sp, #48]
   1c308:	ldp	x26, x27, [sp, #72]
   1c30c:	ldr	x28, [sp, #88]
   1c310:	ldp	x29, x30, [sp], #160
   1c314:	ret
   1c318:	dsb	ld
   1c31c:	ldr	w0, [x28, #24]
   1c320:	cmp	w0, #0x3f
   1c324:	b.ls	1c518 <simpler::hbg::prg::Executor::software(unsigned int)+0x2f0>  // b.plast
   1c328:	ldr	w1, [x20, #2176]
   1c32c:	mov	x22, #0xffffffffffffffff    	// #-1
   1c330:	str	x25, [x29, #64]
   1c334:	add	w0, w1, w0
   1c338:	str	w0, [x20, #2176]
   1c33c:	add	x0, x29, #0x98
   1c340:	mov	w24, #0x0                   	// #0
   1c344:	str	x0, [x29, #128]
   1c348:	b	1c388 <simpler::hbg::prg::Executor::software(unsigned int)+0x160>
   1c34c:	nop
   1c350:	ldr	x1, [x19, #48]
   1c354:	add	w0, w24, w2
   1c358:	ldr	w0, [x1, x0, lsl #2]
   1c35c:	bfi	x26, x0, #32, #32
   1c360:	mov	x0, x19
   1c364:	mov	x1, x26
   1c368:	bl	1ad58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1c36c:	add	x25, x0, #0xc0
   1c370:	ldrb	w6, [x25, #17]
   1c374:	cbnz	w6, 1c3cc <simpler::hbg::prg::Executor::software(unsigned int)+0x1a4>
   1c378:	ldr	w0, [x28, #24]
   1c37c:	add	w24, w24, #0x1
   1c380:	cmp	w0, w24
   1c384:	b.ls	1c4c0 <simpler::hbg::prg::Executor::software(unsigned int)+0x298>  // b.plast
   1c388:	ldr	w0, [x28, #12]
   1c38c:	bfxil	x26, x21, #0, #32
   1c390:	ldr	w2, [x28]
   1c394:	cbz	w0, 1c350 <simpler::hbg::prg::Executor::software(unsigned int)+0x128>
   1c398:	udiv	w1, w24, w0
   1c39c:	ldp	w6, w7, [x28, #4]
   1c3a0:	msub	w0, w1, w0, w24
   1c3a4:	mul	w0, w0, w7
   1c3a8:	madd	w0, w1, w6, w0
   1c3ac:	add	w0, w0, w2
   1c3b0:	bfi	x26, x0, #32, #32
   1c3b4:	mov	x0, x19
   1c3b8:	mov	x1, x26
   1c3bc:	bl	1ad58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1c3c0:	add	x25, x0, #0xc0
   1c3c4:	ldrb	w6, [x25, #17]
   1c3c8:	cbz	w6, 1c378 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>
   1c3cc:	ldrb	w8, [x25, #16]
   1c3d0:	ldr	x1, [x0, #192]
   1c3d4:	ldr	x0, [x29, #128]
   1c3d8:	and	x2, x8, #0xff
   1c3dc:	stp	w6, w8, [x29, #136]
   1c3e0:	str	xzr, [x29, #152]
   1c3e4:	bl	8f60 <memcpy@plt>
   1c3e8:	ldp	w6, w8, [x29, #136]
   1c3ec:	lsl	w8, w8, #3
   1c3f0:	cmp	w8, #0x3f
   1c3f4:	b.hi	1c410 <simpler::hbg::prg::Executor::software(unsigned int)+0x1e8>  // b.pmore
   1c3f8:	ldr	x0, [x29, #152]
   1c3fc:	mov	w1, #0x40                  	// #64
   1c400:	sub	w1, w1, w8
   1c404:	lsl	x8, x0, x1
   1c408:	asr	x8, x8, x1
   1c40c:	str	x8, [x29, #152]
   1c410:	cmp	w6, #0x3
   1c414:	b.eq	1c540 <simpler::hbg::prg::Executor::software(unsigned int)+0x318>  // b.none
   1c418:	b.ls	1c498 <simpler::hbg::prg::Executor::software(unsigned int)+0x270>  // b.plast
   1c41c:	cmp	w6, #0x5
   1c420:	b.eq	1c588 <simpler::hbg::prg::Executor::software(unsigned int)+0x360>  // b.none
   1c424:	b.cc	1c570 <simpler::hbg::prg::Executor::software(unsigned int)+0x348>  // b.lo, b.ul, b.last
   1c428:	cmp	w6, #0x6
   1c42c:	b.ne	1c378 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1c430:	ldr	x0, [x29, #152]
   1c434:	ldr	x1, [x25, #8]
   1c438:	cmp	x1, x0
   1c43c:	cset	w0, ge	// ge = tcont
   1c440:	cbnz	w0, 1c378 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>
   1c444:	ldr	w1, [x20, #2172]
   1c448:	mov	x0, #0x1                   	// #1
   1c44c:	lsl	x0, x0, x24
   1c450:	mov	x2, x26
   1c454:	add	w1, w1, #0x1
   1c458:	str	w1, [x20, #2172]
   1c45c:	bic	x22, x22, x0
   1c460:	mov	w1, w23
   1c464:	mov	x0, x19
   1c468:	bl	1bff0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1c46c:	ands	w0, w0, #0xff
   1c470:	b.ne	1c378 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1c474:	ldr	x25, [x29, #64]
   1c478:	ldp	x19, x20, [sp, #16]
   1c47c:	ldp	x21, x22, [sp, #32]
   1c480:	ldp	x23, x24, [sp, #48]
   1c484:	ldp	x26, x27, [sp, #72]
   1c488:	ldr	x28, [sp, #88]
   1c48c:	ldp	x29, x30, [sp], #160
   1c490:	ret
   1c494:	nop
   1c498:	cmp	w6, #0x1
   1c49c:	b.eq	1c558 <simpler::hbg::prg::Executor::software(unsigned int)+0x330>  // b.none
   1c4a0:	cmp	w6, #0x2
   1c4a4:	b.ne	1c378 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1c4a8:	ldr	x0, [x29, #152]
   1c4ac:	ldr	x1, [x25, #8]
   1c4b0:	cmp	x1, x0
   1c4b4:	cset	w0, ne	// ne = any
   1c4b8:	b	1c440 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c4bc:	nop
   1c4c0:	ldr	x25, [x29, #64]
   1c4c4:	cbz	x22, 1c268 <simpler::hbg::prg::Executor::software(unsigned int)+0x40>
   1c4c8:	ldp	x2, x4, [x29, #104]
   1c4cc:	mov	x0, x19
   1c4d0:	mov	x3, x22
   1c4d4:	mov	w1, w23
   1c4d8:	bfxil	x2, x21, #0, #32
   1c4dc:	bfi	x2, x4, #32, #32
   1c4e0:	bl	1b868 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>
   1c4e4:	ldr	x0, [x29, #120]
   1c4e8:	ldr	w0, [x0]
   1c4ec:	cmn	w0, #0x1
   1c4f0:	b.ne	1c278 <simpler::hbg::prg::Executor::software(unsigned int)+0x50>  // b.any
   1c4f4:	ldp	x19, x20, [sp, #16]
   1c4f8:	mov	w0, #0x1                   	// #1
   1c4fc:	ldp	x21, x22, [sp, #32]
   1c500:	ldp	x23, x24, [sp, #48]
   1c504:	ldp	x26, x27, [sp, #72]
   1c508:	ldr	x28, [sp, #88]
   1c50c:	ldp	x29, x30, [sp], #160
   1c510:	ret
   1c514:	nop
   1c518:	ldr	w1, [x20, #2176]
   1c51c:	mov	x22, #0x1                   	// #1
   1c520:	lsl	x22, x22, x0
   1c524:	sub	x22, x22, #0x1
   1c528:	add	w1, w1, w0
   1c52c:	str	w1, [x20, #2176]
   1c530:	cbz	w0, 1c4c4 <simpler::hbg::prg::Executor::software(unsigned int)+0x29c>
   1c534:	str	x25, [x29, #64]
   1c538:	b	1c33c <simpler::hbg::prg::Executor::software(unsigned int)+0x114>
   1c53c:	nop
   1c540:	ldr	x0, [x29, #152]
   1c544:	ldr	x1, [x25, #8]
   1c548:	cmp	x1, x0
   1c54c:	cset	w0, lt	// lt = tstop
   1c550:	b	1c440 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c554:	nop
   1c558:	ldr	x0, [x29, #152]
   1c55c:	ldr	x1, [x25, #8]
   1c560:	cmp	x1, x0
   1c564:	cset	w0, eq	// eq = none
   1c568:	b	1c440 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c56c:	nop
   1c570:	ldr	x0, [x29, #152]
   1c574:	ldr	x1, [x25, #8]
   1c578:	cmp	x1, x0
   1c57c:	cset	w0, gt
   1c580:	b	1c440 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c584:	nop
   1c588:	ldr	x0, [x29, #152]
   1c58c:	ldr	x1, [x25, #8]
   1c590:	cmp	x1, x0
   1c594:	cset	w0, le
   1c598:	b	1c440 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c59c:	nop
000000000001c5a0 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)>:
   1c5a0:	ldr	x4, [x0, #8]
   1c5a4:	ldur	x3, [x2, #-64]
   1c5a8:	ldr	w4, [x4, #44]
   1c5ac:	lsr	x5, x3, #62
   1c5b0:	cbnz	x5, 1c5f0 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x50>
   1c5b4:	mov	w5, w3
   1c5b8:	cmp	w3, w4
   1c5bc:	b.cs	1c5e8 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.hs, b.nlast
   1c5c0:	ldr	x6, [x0, #24]
   1c5c4:	and	x7, x3, #0xffffffff
   1c5c8:	add	x4, x7, x7, lsl #2
   1c5cc:	mov	w3, #0x0                   	// #0
   1c5d0:	add	x4, x6, x4, lsl #2
   1c5d4:	ldr	w6, [x4, #4]
   1c5d8:	ldr	w8, [x4, #16]
   1c5dc:	sub	w6, w6, w8
   1c5e0:	cmp	w6, w3
   1c5e4:	b.hi	1c620 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x80>  // b.pmore
   1c5e8:	mov	w0, #0x0                   	// #0
   1c5ec:	ret
   1c5f0:	ubfx	x5, x3, #32, #20
   1c5f4:	cmp	w5, w4
   1c5f8:	b.cs	1c5e8 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.hs, b.nlast
   1c5fc:	ldr	x6, [x0, #24]
   1c600:	mov	w4, #0x14                  	// #20
   1c604:	mov	w7, w5
   1c608:	umaddl	x4, w5, w4, x6
   1c60c:	ldr	w6, [x4, #4]
   1c610:	ldr	w8, [x4, #16]
   1c614:	sub	w6, w6, w8
   1c618:	cmp	w6, w3
   1c61c:	b.ls	1c5e8 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.plast
   1c620:	stp	x29, x30, [sp, #-48]!
   1c624:	mov	x29, sp
   1c628:	ldr	x6, [x0, #64]
   1c62c:	stp	x21, x22, [sp, #32]
   1c630:	mov	x22, #0x0                   	// #0
   1c634:	stp	x19, x20, [sp, #16]
   1c638:	bfxil	x22, x5, #0, #32
   1c63c:	cbz	x6, 1c6c8 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x128>
   1c640:	lsl	x7, x7, #5
   1c644:	ldr	w4, [x6, x7]
   1c648:	add	w3, w4, w3
   1c64c:	mov	x20, x2
   1c650:	mov	w21, w1
   1c654:	mov	x19, x0
   1c658:	bfi	x22, x3, #32, #32
   1c65c:	mov	x1, x22
   1c660:	bl	1ad58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1c664:	cmp	x20, x0
   1c668:	b.eq	1c680 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xe0>  // b.none
   1c66c:	mov	w0, #0x0                   	// #0
   1c670:	ldp	x19, x20, [sp, #16]
   1c674:	ldp	x21, x22, [sp, #32]
   1c678:	ldp	x29, x30, [sp], #48
   1c67c:	ret
   1c680:	mov	x2, x22
   1c684:	mov	w1, w21
   1c688:	mov	x0, x19
   1c68c:	bl	1bff0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1c690:	ands	w0, w0, #0xff
   1c694:	b.eq	1c66c <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xcc>  // b.none
   1c698:	mov	w1, #0x140                 	// #320
   1c69c:	umaddl	x1, w21, w1, x19
   1c6a0:	ldr	w1, [x1, #1968]
   1c6a4:	cmn	w1, #0x1
   1c6a8:	b.eq	1c670 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xd0>  // b.none
   1c6ac:	mov	w1, w21
   1c6b0:	mov	x0, x19
   1c6b4:	ldp	x21, x22, [sp, #32]
   1c6b8:	ldp	x19, x20, [sp, #16]
   1c6bc:	ldp	x29, x30, [sp], #48
   1c6c0:	b	1c228 <simpler::hbg::prg::Executor::software(unsigned int)>
   1c6c4:	nop
   1c6c8:	ldr	w4, [x4]
   1c6cc:	b	1c648 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xa8>
000000000001c6d0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)::{lambda(void*, ChipTaskSlotState&)#1}::_FUN(void*, ChipTaskSlotState&)>:
   1c6d0:	dsb	ld
   1c6d4:	ldr	w3, [x0, #184]
   1c6d8:	mov	x2, x1
   1c6dc:	sub	w1, w3, #0x1
   1c6e0:	b	1c5a0 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)>
   1c6e4:	nop
000000000001c6e8 <simpler::hbg::prg::Executor::flush(unsigned int)>:
   1c6e8:	mov	w9, w1
   1c6ec:	add	x8, x9, x9, lsl #2
   1c6f0:	add	x7, x0, x8, lsl #6
   1c6f4:	ldr	x5, [x7, #2120]
   1c6f8:	cbz	x5, 1c7c8 <simpler::hbg::prg::Executor::flush(unsigned int)+0xe0>
   1c6fc:	mov	w3, #0x28                  	// #40
   1c700:	mov	x2, #0xf7                  	// #247
   1c704:	mvni	v0.2s, #0x0
   1c708:	mov	w10, #0xaaab                	// #43691
   1c70c:	umaddl	x1, w1, w3, x2
   1c710:	lsl	x8, x8, #3
   1c714:	movk	w10, #0xaaaa, lsl #16
   1c718:	mov	w11, #0x18                  	// #24
   1c71c:	rbit	x3, x5
   1c720:	clz	x3, x3
   1c724:	umull	x2, w3, w10
   1c728:	lsr	x2, x2, #32
   1c72c:	lsr	w2, w2, #1
   1c730:	add	w4, w2, w2, lsl #1
   1c734:	add	x12, x2, x2, lsl #1
   1c738:	sub	w3, w3, w4
   1c73c:	add	x4, x3, x1
   1c740:	add	x4, x4, x12
   1c744:	lsl	x4, x4, #3
   1c748:	ldr	w13, [x0, x4]
   1c74c:	cmn	w13, #0x1
   1c750:	b.eq	1c7b0 <simpler::hbg::prg::Executor::flush(unsigned int)+0xc8>  // b.none
   1c754:	add	x6, x8, x12
   1c758:	add	x4, x3, #0xa
   1c75c:	add	x6, x6, x3
   1c760:	add	x4, x4, x12
   1c764:	add	x6, x0, x6, lsl #3
   1c768:	add	x4, x0, x4, lsl #6
   1c76c:	ldr	x14, [x0, #160]
   1c770:	ldr	w6, [x6, #1980]
   1c774:	ldr	w12, [x4]
   1c778:	umaddl	x6, w6, w11, x14
   1c77c:	str	w12, [x6, #8]
   1c780:	ldaxr	w14, [x4]
   1c784:	cmp	w14, w12
   1c788:	b.ne	1c794 <simpler::hbg::prg::Executor::flush(unsigned int)+0xac>  // b.any
   1c78c:	stlxr	w15, w13, [x4]
   1c790:	cmp	w15, #0x0
   1c794:	mov	w12, w14
   1c798:	b.ne	1c77c <simpler::hbg::prg::Executor::flush(unsigned int)+0x94>  // b.any
   1c79c:	add	x2, x2, x2, lsl #1
   1c7a0:	add	x2, x8, x2
   1c7a4:	add	x2, x3, x2
   1c7a8:	add	x2, x0, x2, lsl #3
   1c7ac:	str	d0, [x2, #1976]
   1c7b0:	ldr	w2, [x7, #2128]
   1c7b4:	sub	x3, x5, #0x1
   1c7b8:	ands	x5, x5, x3
   1c7bc:	add	w2, w2, #0x1
   1c7c0:	str	w2, [x7, #2128]
   1c7c4:	b.ne	1c71c <simpler::hbg::prg::Executor::flush(unsigned int)+0x34>  // b.any
   1c7c8:	add	x9, x9, x9, lsl #2
   1c7cc:	add	x0, x0, x9, lsl #6
   1c7d0:	str	xzr, [x0, #2120]
   1c7d4:	ret
000000000001c7d8 <simpler::hbg::prg::Executor::advance()>:
   1c7d8:	ldrb	w6, [x0, #1828]
   1c7dc:	cbz	w6, 1c860 <simpler::hbg::prg::Executor::advance()+0x88>
   1c7e0:	cmp	w6, #0x1
   1c7e4:	b.eq	1c950 <simpler::hbg::prg::Executor::advance()+0x178>  // b.none
   1c7e8:	ldr	x3, [x0, #8]
   1c7ec:	ldr	w1, [x3, #12]
   1c7f0:	cbz	w1, 1c840 <simpler::hbg::prg::Executor::advance()+0x68>
   1c7f4:	mov	w2, #0x0                   	// #0
   1c7f8:	ldr	w4, [x0, #1824]
   1c7fc:	ldr	x5, [x0, #152]
   1c800:	b	1c814 <simpler::hbg::prg::Executor::advance()+0x3c>
   1c804:	nop
   1c808:	ldr	w1, [x3, #12]
   1c80c:	cmp	w1, w2
   1c810:	b.ls	1c840 <simpler::hbg::prg::Executor::advance()+0x68>  // b.plast
   1c814:	ubfiz	x1, x2, #6, #32
   1c818:	add	x1, x5, x1
   1c81c:	add	x1, x1, #0x4
   1c820:	ldar	w1, [x1]
   1c824:	add	w2, w2, #0x1
   1c828:	cmp	w4, w1
   1c82c:	b.eq	1c808 <simpler::hbg::prg::Executor::advance()+0x30>  // b.none
   1c830:	mov	w1, #0x0                   	// #0
   1c834:	mov	w0, w1
   1c838:	ret
   1c83c:	nop
   1c840:	cmp	w6, #0x1
   1c844:	b.eq	1c9b0 <simpler::hbg::prg::Executor::advance()+0x1d8>  // b.none
   1c848:	cmp	w6, #0x2
   1c84c:	b.ne	1c830 <simpler::hbg::prg::Executor::advance()+0x58>  // b.any
   1c850:	strb	wzr, [x0, #1828]
   1c854:	mov	w1, #0x1                   	// #1
   1c858:	b	1c834 <simpler::hbg::prg::Executor::advance()+0x5c>
   1c85c:	nop
   1c860:	add	x7, x0, #0x200
   1c864:	ldr	x5, [x0, #160]
   1c868:	ldr	w1, [x7]
   1c86c:	cmn	w1, #0x1
   1c870:	mov	w4, #0xffffffff            	// #-1
   1c874:	b.eq	1c9a8 <simpler::hbg::prg::Executor::advance()+0x1d0>  // b.none
   1c878:	ldaxr	w8, [x7]
   1c87c:	stxr	w1, w4, [x7]
   1c880:	cbnz	w1, 1c878 <simpler::hbg::prg::Executor::advance()+0xa0>
   1c884:	mov	w1, w8
   1c888:	mov	w6, #0x18                  	// #24
   1c88c:	cmp	w8, w4
   1c890:	b.ne	1c89c <simpler::hbg::prg::Executor::advance()+0xc4>  // b.any
   1c894:	b	1c9a8 <simpler::hbg::prg::Executor::advance()+0x1d0>
   1c898:	mov	w1, w3
   1c89c:	umaddl	x2, w1, w6, x5
   1c8a0:	ldr	w3, [x2, #8]
   1c8a4:	str	w4, [x2, #8]
   1c8a8:	mov	w4, w1
   1c8ac:	cmn	w3, #0x1
   1c8b0:	b.ne	1c898 <simpler::hbg::prg::Executor::advance()+0xc0>  // b.any
   1c8b4:	ldr	w2, [x0, #1832]
   1c8b8:	cmn	w2, #0x1
   1c8bc:	b.eq	1c948 <simpler::hbg::prg::Executor::advance()+0x170>  // b.none
   1c8c0:	ldr	w2, [x0, #1836]
   1c8c4:	umaddl	x5, w2, w6, x5
   1c8c8:	str	w1, [x5, #8]
   1c8cc:	ldr	w1, [x0, #1832]
   1c8d0:	str	w8, [x0, #1836]
   1c8d4:	cmn	w1, #0x1
   1c8d8:	b.eq	1c830 <simpler::hbg::prg::Executor::advance()+0x58>  // b.none
   1c8dc:	ldrb	w2, [x0, #1828]
   1c8e0:	cbnz	w2, 1c830 <simpler::hbg::prg::Executor::advance()+0x58>
   1c8e4:	ldr	w2, [x0, #1824]
   1c8e8:	cmn	w2, #0x1
   1c8ec:	b.eq	1c830 <simpler::hbg::prg::Executor::advance()+0x58>  // b.none
   1c8f0:	mov	w5, #0x18                  	// #24
   1c8f4:	ldr	x3, [x0, #160]
   1c8f8:	add	w2, w2, #0x1
   1c8fc:	str	w2, [x0, #1824]
   1c900:	umull	x1, w1, w5
   1c904:	mov	w4, #0x1                   	// #1
   1c908:	strb	w4, [x0, #1828]
   1c90c:	add	x2, x3, x1
   1c910:	ldr	w2, [x2, #8]
   1c914:	str	w2, [x0, #1832]
   1c918:	cmn	w2, #0x1
   1c91c:	b.ne	1c924 <simpler::hbg::prg::Executor::advance()+0x14c>  // b.any
   1c920:	str	w2, [x0, #1836]
   1c924:	ldr	x2, [x3, x1]
   1c928:	add	x1, x0, #0x1c8
   1c92c:	stur	x2, [x7, #-52]
   1c930:	str	wzr, [x1]
   1c934:	add	x1, x0, #0x1c0
   1c938:	ldr	w0, [x0, #1824]
   1c93c:	stlr	w0, [x1]
   1c940:	mov	w1, #0x1                   	// #1
   1c944:	b	1c834 <simpler::hbg::prg::Executor::advance()+0x5c>
   1c948:	str	w1, [x0, #1832]
   1c94c:	b	1c8d0 <simpler::hbg::prg::Executor::advance()+0xf8>
   1c950:	add	x1, x0, #0x1c4
   1c954:	ldar	w1, [x1]
   1c958:	ldr	w4, [x0, #1824]
   1c95c:	cmp	w4, w1
   1c960:	b.ne	1c830 <simpler::hbg::prg::Executor::advance()+0x58>  // b.any
   1c964:	ldr	x3, [x0, #8]
   1c968:	ldr	w1, [x3, #12]
   1c96c:	cbz	w1, 1c9b0 <simpler::hbg::prg::Executor::advance()+0x1d8>
   1c970:	mov	w2, #0x0                   	// #0
   1c974:	ldr	x5, [x0, #152]
   1c978:	b	1c98c <simpler::hbg::prg::Executor::advance()+0x1b4>
   1c97c:	nop
   1c980:	ldr	w1, [x3, #12]
   1c984:	cmp	w2, w1
   1c988:	b.cs	1c9b0 <simpler::hbg::prg::Executor::advance()+0x1d8>  // b.hs, b.nlast
   1c98c:	ubfiz	x1, x2, #6, #32
   1c990:	add	x1, x5, x1
   1c994:	ldar	w1, [x1]
   1c998:	add	w2, w2, #0x1
   1c99c:	cmp	w4, w1
   1c9a0:	b.eq	1c980 <simpler::hbg::prg::Executor::advance()+0x1a8>  // b.none
   1c9a4:	b	1c830 <simpler::hbg::prg::Executor::advance()+0x58>
   1c9a8:	ldr	w1, [x0, #1832]
   1c9ac:	b	1c8d4 <simpler::hbg::prg::Executor::advance()+0xfc>
   1c9b0:	mov	w2, #0x2                   	// #2
   1c9b4:	mov	w1, #0x1                   	// #1
   1c9b8:	strb	w2, [x0, #1828]
   1c9bc:	b	1c834 <simpler::hbg::prg::Executor::advance()+0x5c>
000000000001c9c0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)>:
   1c9c0:	stp	x29, x30, [sp, #-176]!
   1c9c4:	mov	x29, sp
   1c9c8:	ldr	x3, [x0]
   1c9cc:	str	x25, [sp, #64]
   1c9d0:	ldr	x4, [x3, #8]
   1c9d4:	ldr	x25, [x4, #16]
   1c9d8:	cbz	x25, 1ce3c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x47c>
   1c9dc:	str	x24, [x29, #56]
   1c9e0:	str	x26, [x29, #72]
   1c9e4:	ldr	x26, [x3]
   1c9e8:	add	x24, x26, #0x680
   1c9ec:	add	x3, x24, #0x30, lsl #12
   1c9f0:	ldr	w3, [x3, #2056]
   1c9f4:	cbz	w3, 1ce20 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x460>
   1c9f8:	stp	x21, x22, [x29, #32]
   1c9fc:	mov	w4, #0x1                   	// #1
   1ca00:	adrp	x22, 1c000 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x10>
   1ca04:	str	x0, [x29, #152]
   1ca08:	stp	x19, x20, [x29, #16]
   1ca0c:	add	x0, x22, #0x6d0
   1ca10:	stp	x27, x28, [x29, #80]
   1ca14:	str	x23, [x29, #48]
   1ca18:	str	x1, [x29, #120]
   1ca1c:	str	w2, [x29, #168]
   1ca20:	str	x0, [x29, #128]
   1ca24:	str	d8, [x29, #96]
   1ca28:	ldaxr	w0, [x24]
   1ca2c:	cmp	w0, #0x0
   1ca30:	b.ne	1ca3c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x7c>  // b.any
   1ca34:	stxr	w1, w4, [x24]
   1ca38:	cbnz	w1, 1ca28 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x68>
   1ca3c:	b.ne	1cf80 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5c0>  // b.any
   1ca40:	movi	v8.2s, #0x0
   1ca44:	add	x27, x25, #0x40
   1ca48:	add	x28, x24, #0x30, lsl #12
   1ca4c:	mov	w22, w4
   1ca50:	mov	w21, #0xc20                 	// #3104
   1ca54:	mov	x20, #0x10                  	// #16
   1ca58:	str	wzr, [x29, #172]
   1ca5c:	ldr	x1, [x27]
   1ca60:	ldr	x0, [x25]
   1ca64:	cmp	x1, x0
   1ca68:	b.cc	1cbd8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x218>  // b.lo, b.ul, b.last
   1ca6c:	add	x0, x24, #0x30, lsl #12
   1ca70:	ldr	w0, [x0, #2056]
   1ca74:	subs	w28, w0, #0x1
   1ca78:	b.mi	1cbb8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1f8>  // b.first
   1ca7c:	mov	w0, #0xc20                 	// #3104
   1ca80:	adrp	x23, 5a000 <__FRAME_END__+0x1009c>
   1ca84:	mov	w25, #0x1                   	// #1
   1ca88:	smull	x0, w28, w0
   1ca8c:	ldr	x22, [x23, #3912]
   1ca90:	add	x1, x0, #0x69c
   1ca94:	add	x0, x0, #0x18
   1ca98:	add	x21, x26, x1
   1ca9c:	add	x20, x24, x0
   1caa0:	ldr	w1, [x21, #3068]
   1caa4:	cmp	w1, #0x0
   1caa8:	b.le	1cb90 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1d0>
   1caac:	ldr	x0, [x23, #3912]
   1cab0:	mov	x8, x20
   1cab4:	mov	x26, x21
   1cab8:	mov	x9, #0xffffffffffffffff    	// #-1
   1cabc:	mov	w19, #0x0                   	// #0
   1cac0:	str	x0, [x29, #144]
   1cac4:	ldrb	w0, [x26, #4]
   1cac8:	cbnz	w0, 1cb7c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1bc>
   1cacc:	ldr	w0, [x26]
   1cad0:	cbz	w0, 1cb28 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x168>
   1cad4:	cmp	w0, #0x1
   1cad8:	b.ls	1cb3c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x17c>  // b.plast
   1cadc:	mov	w3, #0x65                  	// #101
   1cae0:	stlr	wzr, [x24]
   1cae4:	cbnz	w3, 1cd70 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1cae8:	ldr	x2, [x29, #152]
   1caec:	mov	w0, #0x1                   	// #1
   1caf0:	ldr	w3, [x29, #172]
   1caf4:	ldr	w1, [x2, #1848]
   1caf8:	add	w23, w1, w3
   1cafc:	str	w23, [x2, #1848]
   1cb00:	ldp	x19, x20, [x29, #16]
   1cb04:	ldp	x21, x22, [x29, #32]
   1cb08:	ldp	x23, x24, [x29, #48]
   1cb0c:	ldp	x26, x27, [x29, #72]
   1cb10:	ldr	x28, [x29, #88]
   1cb14:	ldr	d8, [x29, #96]
   1cb18:	ldr	x25, [sp, #64]
   1cb1c:	ldp	x29, x30, [sp], #176
   1cb20:	ret
   1cb24:	nop
   1cb28:	ldur	x1, [x26, #12]
   1cb2c:	cbz	x1, 1cb3c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x17c>
   1cb30:	and	x27, x1, #0xffffffffffffffc0
   1cb34:	cmp	x27, x9
   1cb38:	b.ne	1cdc8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x408>  // b.any
   1cb3c:	ldr	x1, [x29, #144]
   1cb40:	sbfiz	x0, x0, #4, #32
   1cb44:	str	x9, [x29, #160]
   1cb48:	ldr	x1, [x1, x0]
   1cb4c:	cbz	x1, 1cadc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x11c>
   1cb50:	mov	x0, x8
   1cb54:	str	x8, [x29, #136]
   1cb58:	blr	x1
   1cb5c:	and	w1, w0, #0xff
   1cb60:	cmp	w1, #0x2
   1cb64:	ldr	x8, [x29, #136]
   1cb68:	ldr	x9, [x29, #160]
   1cb6c:	b.eq	1cf88 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5c8>  // b.none
   1cb70:	cmp	w1, #0x1
   1cb74:	b.eq	1cf48 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x588>  // b.none
   1cb78:	ldr	w1, [x21, #3068]
   1cb7c:	add	w19, w19, #0x1
   1cb80:	add	x26, x26, #0x30
   1cb84:	add	x8, x8, #0x30
   1cb88:	cmp	w19, w1
   1cb8c:	b.lt	1cac4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x104>  // b.tstop
   1cb90:	ldrb	w0, [x21, #3076]
   1cb94:	cbz	w0, 1cba4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1e4>
   1cb98:	ldr	w0, [x21, #3072]
   1cb9c:	cmp	w0, #0x0
   1cba0:	b.le	1cee8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x528>
   1cba4:	sub	w28, w28, #0x1
   1cba8:	sub	x21, x21, #0xc20
   1cbac:	sub	x20, x20, #0xc20
   1cbb0:	cmn	w28, #0x1
   1cbb4:	b.ne	1caa0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xe0>  // b.any
   1cbb8:	stlr	wzr, [x24]
   1cbbc:	ldr	x2, [x29, #152]
   1cbc0:	mov	w0, #0x1                   	// #1
   1cbc4:	ldr	w3, [x29, #172]
   1cbc8:	ldr	w1, [x2, #1848]
   1cbcc:	add	w23, w1, w3
   1cbd0:	str	w23, [x2, #1848]
   1cbd4:	b	1cb00 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x140>
   1cbd8:	and	x0, x1, #0xfff
   1cbdc:	add	x2, x0, #0x2
   1cbe0:	add	x2, x25, x2, lsl #6
   1cbe4:	ldar	x3, [x2]
   1cbe8:	add	x1, x1, #0x1
   1cbec:	cmp	x3, x1
   1cbf0:	b.ne	1ca6c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xac>  // b.any
   1cbf4:	add	x0, x25, x0, lsl #6
   1cbf8:	ldr	x2, [x2, #8]
   1cbfc:	ldp	w11, w12, [x0, #160]
   1cc00:	ldr	w9, [x0, #168]
   1cc04:	ldp	x1, x10, [x0, #144]
   1cc08:	ldr	w0, [x0, #172]
   1cc0c:	stlr	x3, [x27]
   1cc10:	cbnz	w0, 1cd00 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x340>
   1cc14:	ldr	w8, [x28, #2056]
   1cc18:	cmp	w8, #0x0
   1cc1c:	b.le	1cc68 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2a8>
   1cc20:	ldr	x0, [x24, #16]
   1cc24:	cmp	x2, x0
   1cc28:	b.eq	1cf50 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x590>  // b.none
   1cc2c:	mov	x3, #0x12b0                	// #4784
   1cc30:	add	x0, x26, x3
   1cc34:	mov	w3, #0x0                   	// #0
   1cc38:	b	1cc4c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x28c>
   1cc3c:	nop
   1cc40:	ldr	x7, [x7]
   1cc44:	cmp	x7, x2
   1cc48:	b.eq	1cdb8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3f8>  // b.none
   1cc4c:	add	x0, x0, #0xc20
   1cc50:	add	w3, w3, #0x1
   1cc54:	sub	x7, x0, #0xc20
   1cc58:	cmp	w3, w8
   1cc5c:	b.ne	1cc40 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x280>  // b.any
   1cc60:	cmp	w8, #0x3f
   1cc64:	b.gt	1cf68 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5a8>
   1cc68:	sxtw	x7, w8
   1cc6c:	smull	x3, w8, w21
   1cc70:	add	x0, x7, x7, lsl #1
   1cc74:	add	w8, w8, #0x1
   1cc78:	add	x0, x7, x0, lsl #5
   1cc7c:	add	x7, x24, x3
   1cc80:	str	w8, [x28, #2056]
   1cc84:	lsl	x0, x0, #5
   1cc88:	add	x3, x3, #0x8
   1cc8c:	str	x2, [x7, #16]
   1cc90:	add	x2, x24, x0
   1cc94:	add	x3, x24, x3
   1cc98:	str	xzr, [x2, #8]
   1cc9c:	strb	wzr, [x2, #3104]
   1cca0:	str	d8, [x2, #3096]
   1cca4:	ldr	w2, [x3, #3088]
   1cca8:	cmp	w2, #0x3f
   1ccac:	b.gt	1cf5c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x59c>
   1ccb0:	sxtw	x0, w2
   1ccb4:	mov	w8, #0x30                  	// #48
   1ccb8:	add	x0, x0, x0, lsl #1
   1ccbc:	add	w7, w2, #0x1
   1ccc0:	add	x0, x3, x0, lsl #4
   1ccc4:	smaddl	x2, w2, w8, x3
   1ccc8:	str	w7, [x3, #3088]
   1cccc:	cmp	w9, #0x0
   1ccd0:	str	x1, [x0, #40]
   1ccd4:	csel	x1, x1, xzr, eq	// eq = none
   1ccd8:	strb	wzr, [x0, #24]
   1ccdc:	strb	wzr, [x0, #25]
   1cce0:	stp	w12, w9, [x0, #16]
   1cce4:	str	x10, [x2, #48]
   1cce8:	str	x1, [x0, #32]
   1ccec:	str	w11, [x2, #56]
   1ccf0:	ldr	w0, [x3, #3092]
   1ccf4:	add	w0, w0, #0x1
   1ccf8:	str	w0, [x3, #3092]
   1ccfc:	b	1ca5c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1cd00:	cmp	w0, #0x1
   1cd04:	b.ne	1cf5c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x59c>  // b.any
   1cd08:	ldr	w8, [x28, #2056]
   1cd0c:	cmp	w8, #0x0
   1cd10:	b.le	1cd50 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x390>
   1cd14:	ldr	x0, [x24, #16]
   1cd18:	cmp	x2, x0
   1cd1c:	b.eq	1cd90 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3d0>  // b.none
   1cd20:	mov	x0, #0x12b0                	// #4784
   1cd24:	mov	w3, #0x0                   	// #0
   1cd28:	add	x0, x26, x0
   1cd2c:	b	1cd3c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x37c>
   1cd30:	ldr	x7, [x7]
   1cd34:	cmp	x7, x2
   1cd38:	b.eq	1cd94 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3d4>  // b.none
   1cd3c:	add	x0, x0, #0xc20
   1cd40:	add	w3, w3, #0x1
   1cd44:	sub	x7, x0, #0xc20
   1cd48:	cmp	w3, w8
   1cd4c:	b.ne	1cd30 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x370>  // b.any
   1cd50:	cbz	x26, 1ce70 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4b0>
   1cd54:	ldr	x2, [x29, #128]
   1cd58:	ldr	x0, [x29, #152]
   1cd5c:	blr	x2
   1cd60:	tst	w0, #0xff
   1cd64:	b.ne	1ced8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x518>  // b.any
   1cd68:	stlr	wzr, [x24]
   1cd6c:	mov	w3, #0x65                  	// #101
   1cd70:	ldr	x0, [x29, #152]
   1cd74:	ldr	w2, [x29, #168]
   1cd78:	ldr	x1, [x29, #120]
   1cd7c:	ldr	x0, [x0]
   1cd80:	bl	a210 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1cd84:	mov	w0, #0x0                   	// #0
   1cd88:	b	1cb00 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x140>
   1cd8c:	nop
   1cd90:	mov	w3, #0x0                   	// #0
   1cd94:	smaddl	x0, w3, w21, x26
   1cd98:	ldr	x2, [x0, #1672]
   1cd9c:	cbz	x2, 1ce68 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4a8>
   1cda0:	sxtw	x3, w3
   1cda4:	add	x0, x3, x3, lsl #1
   1cda8:	add	x3, x3, x0, lsl #5
   1cdac:	add	x3, x24, x3, lsl #5
   1cdb0:	strb	w22, [x3, #3104]
   1cdb4:	b	1ca5c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1cdb8:	mov	x0, #0x8                   	// #8
   1cdbc:	smaddl	x3, w3, w21, x0
   1cdc0:	add	x3, x24, x3
   1cdc4:	b	1cca4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2e4>
   1cdc8:	mov	x0, x27
   1cdcc:	str	x8, [x29, #160]
   1cdd0:	mov	x1, #0x4                   	// #4
   1cdd4:	bl	ac88 <aicpu_cache_maintenance::invalidate_range_impl(void const*, unsigned long)>
   1cdd8:	ldrb	w0, [x26, #4]
   1cddc:	ldr	x8, [x29, #160]
   1cde0:	cbz	w0, 1cf74 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5b4>
   1cde4:	ldrb	w0, [x26, #5]
   1cde8:	strb	w25, [x26, #4]
   1cdec:	cbz	w0, 1ce50 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x490>
   1cdf0:	ldr	w0, [x21, #3072]
   1cdf4:	add	w19, w19, #0x1
   1cdf8:	ldr	w1, [x21, #3068]
   1cdfc:	mov	x9, x27
   1ce00:	sub	w0, w0, #0x1
   1ce04:	str	w0, [x21, #3072]
   1ce08:	add	x26, x26, #0x30
   1ce0c:	add	x8, x8, #0x30
   1ce10:	cmp	w19, w1
   1ce14:	b.lt	1cac4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x104>  // b.tstop
   1ce18:	b	1cb90 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1d0>
   1ce1c:	nop
   1ce20:	add	x3, x25, #0x40
   1ce24:	ldar	x4, [x3]
   1ce28:	ldar	x3, [x25]
   1ce2c:	cmp	x4, x3
   1ce30:	b.cc	1c9f8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x38>  // b.lo, b.ul, b.last
   1ce34:	ldr	x24, [x29, #56]
   1ce38:	ldr	x26, [x29, #72]
   1ce3c:	ldr	x25, [sp, #64]
   1ce40:	mov	w0, #0x1                   	// #1
   1ce44:	ldp	x29, x30, [sp], #176
   1ce48:	ret
   1ce4c:	nop
   1ce50:	ldr	w0, [x26]
   1ce54:	cmp	w0, #0x1
   1ce58:	b.ls	1ceb0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4f0>  // b.plast
   1ce5c:	strb	w25, [x26, #5]
   1ce60:	b	1cdf0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x430>
   1ce64:	nop
   1ce68:	str	x1, [x0, #1672]
   1ce6c:	b	1cda0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3e0>
   1ce70:	cmp	w8, #0x3f
   1ce74:	b.gt	1cf68 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5a8>
   1ce78:	sxtw	x3, w8
   1ce7c:	smaddl	x7, w8, w21, x20
   1ce80:	add	x0, x3, x3, lsl #1
   1ce84:	add	w8, w8, #0x1
   1ce88:	add	x0, x3, x0, lsl #5
   1ce8c:	str	w8, [x28, #2056]
   1ce90:	lsl	x0, x0, #5
   1ce94:	add	x3, x24, x0
   1ce98:	str	x2, [x24, x7]
   1ce9c:	str	x1, [x3, #8]
   1cea0:	str	d8, [x3, #3096]
   1cea4:	strb	w22, [x3, #3104]
   1cea8:	b	1ca5c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1ceac:	nop
   1ceb0:	add	x0, x22, w0, sxtw #4
   1ceb4:	ldr	x1, [x0, #8]
   1ceb8:	cbz	x1, 1ce5c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x49c>
   1cebc:	mov	x0, x8
   1cec0:	str	x8, [x29, #160]
   1cec4:	blr	x1
   1cec8:	strb	w25, [x26, #5]
   1cecc:	ldr	x8, [x29, #160]
   1ced0:	b	1cdf0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x430>
   1ced4:	nop
   1ced8:	ldr	w0, [x29, #172]
   1cedc:	add	w0, w0, #0x1
   1cee0:	str	w0, [x29, #172]
   1cee4:	b	1ca5c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1cee8:	ldur	x1, [x21, #-20]
   1ceec:	ldr	x2, [x29, #128]
   1cef0:	ldr	x0, [x29, #152]
   1cef4:	blr	x2
   1cef8:	tst	w0, #0xff
   1cefc:	b.eq	1cd68 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3a8>  // b.none
   1cf00:	add	x0, x24, #0x30, lsl #12
   1cf04:	ldr	w1, [x29, #172]
   1cf08:	add	w1, w1, #0x1
   1cf0c:	str	w1, [x29, #172]
   1cf10:	ldr	w0, [x0, #2056]
   1cf14:	sub	w19, w0, #0x1
   1cf18:	cmp	w19, w28
   1cf1c:	b.eq	1cf38 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x578>  // b.none
   1cf20:	mov	w1, #0xc20                 	// #3104
   1cf24:	mov	x2, #0xc19                 	// #3097
   1cf28:	sub	x0, x20, #0x10
   1cf2c:	smaddl	x1, w19, w1, x24
   1cf30:	add	x1, x1, #0x8
   1cf34:	bl	8f60 <memcpy@plt>
   1cf38:	add	x0, x24, #0x30, lsl #12
   1cf3c:	str	w19, [x0, #2056]
   1cf40:	b	1cba4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1e4>
   1cf44:	nop
   1cf48:	mov	x27, x9
   1cf4c:	b	1cde4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x424>
   1cf50:	mov	x3, #0x8                   	// #8
   1cf54:	add	x3, x24, x3
   1cf58:	b	1cca4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2e4>
   1cf5c:	stlr	wzr, [x24]
   1cf60:	mov	w3, #0x67                  	// #103
   1cf64:	b	1cd70 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1cf68:	stlr	wzr, [x24]
   1cf6c:	mov	w3, #0x66                  	// #102
   1cf70:	b	1cd70 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1cf74:	mov	x9, x27
   1cf78:	ldr	w0, [x26]
   1cf7c:	b	1cad4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x114>
   1cf80:	str	wzr, [x29, #172]
   1cf84:	b	1cbbc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1fc>
   1cf88:	lsr	x3, x0, #32
   1cf8c:	b	1cae0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x120>
000000000001cf90 <simpler::hbg::prg::Executor::observe(unsigned long)>:
   1cf90:	stp	x29, x30, [sp, #-112]!
   1cf94:	mov	x29, sp
   1cf98:	stp	x21, x22, [sp, #32]
   1cf9c:	add	x21, x0, #0x700
   1cfa0:	stp	x23, x24, [sp, #48]
   1cfa4:	mov	x24, x1
   1cfa8:	ldr	x1, [x0, #8]
   1cfac:	stp	x19, x20, [sp, #16]
   1cfb0:	stp	x25, x26, [sp, #64]
   1cfb4:	stp	x27, x28, [sp, #80]
   1cfb8:	mov	x28, x0
   1cfbc:	ldp	w19, w2, [x21, #48]
   1cfc0:	ldr	w22, [x0, #184]
   1cfc4:	ldr	w26, [x1, #44]
   1cfc8:	cmp	w19, w2
   1cfcc:	ldr	x0, [x21, #80]
   1cfd0:	sub	w22, w22, #0x1
   1cfd4:	str	x24, [x21, #80]
   1cfd8:	sub	x0, x24, x0
   1cfdc:	b.ls	1d1f8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x268>  // b.plast
   1cfe0:	ldr	x2, [x21, #72]
   1cfe4:	cmp	w26, w19
   1cfe8:	add	x0, x2, x0
   1cfec:	str	x0, [x21, #72]
   1cff0:	b.ls	1d200 <simpler::hbg::prg::Executor::observe(unsigned long)+0x270>  // b.plast
   1cff4:	str	xzr, [x29, #96]
   1cff8:	str	wzr, [x29, #108]
   1cffc:	mov	w20, w19
   1d000:	ldr	x2, [x28, #144]
   1d004:	lsl	x1, x20, #6
   1d008:	add	x0, x2, x1
   1d00c:	add	x0, x0, #0x8
   1d010:	ldar	w0, [x0]
   1d014:	cbz	w0, 1d100 <simpler::hbg::prg::Executor::observe(unsigned long)+0x170>
   1d018:	mov	w3, #0x14                  	// #20
   1d01c:	ldr	x0, [x28, #24]
   1d020:	umull	x23, w19, w3
   1d024:	add	x0, x0, x23
   1d028:	ldr	w5, [x0, #16]
   1d02c:	cbz	w5, 1d04c <simpler::hbg::prg::Executor::observe(unsigned long)+0xbc>
   1d030:	ldr	x1, [x2, x1]
   1d034:	ldr	w2, [x29, #108]
   1d038:	add	w2, w2, #0x1
   1d03c:	str	w2, [x29, #108]
   1d040:	ldr	x2, [x29, #96]
   1d044:	add	x1, x2, x1
   1d048:	str	x1, [x29, #96]
   1d04c:	ldr	w1, [x21, #48]
   1d050:	ldr	x2, [x28, #128]
   1d054:	add	w1, w1, #0x1
   1d058:	str	w1, [x21, #48]
   1d05c:	ldr	w2, [x2, x20, lsl #2]
   1d060:	cmn	w2, #0x1
   1d064:	b.eq	1d358 <simpler::hbg::prg::Executor::observe(unsigned long)+0x3c8>  // b.none
   1d068:	lsl	x20, x20, #5
   1d06c:	b	1d084 <simpler::hbg::prg::Executor::observe(unsigned long)+0xf4>
   1d070:	cmn	w25, #0x1
   1d074:	b.eq	1d0f0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x160>  // b.none
   1d078:	ldr	x0, [x28, #24]
   1d07c:	mov	w2, w25
   1d080:	add	x0, x0, x23
   1d084:	ldr	x1, [x28, #64]
   1d088:	mov	w5, w2
   1d08c:	ldr	w0, [x0, #8]
   1d090:	ldr	x6, [x28, #136]
   1d094:	cbz	x1, 1d0a8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x118>
   1d098:	add	x1, x1, x20
   1d09c:	ldr	w1, [x1, #4]
   1d0a0:	sub	w0, w0, w1
   1d0a4:	add	w5, w0, w2
   1d0a8:	bfxil	x27, x19, #0, #32
   1d0ac:	ldr	w25, [x6, w5, uxtw #2]
   1d0b0:	mov	w1, w22
   1d0b4:	mov	x0, x28
   1d0b8:	bfi	x27, x2, #32, #32
   1d0bc:	mov	x2, x27
   1d0c0:	bl	1bd58 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1d0c4:	tst	w0, #0xff
   1d0c8:	b.ne	1d070 <simpler::hbg::prg::Executor::observe(unsigned long)+0xe0>  // b.any
   1d0cc:	ldp	x19, x20, [sp, #16]
   1d0d0:	mov	w0, #0x0                   	// #0
   1d0d4:	ldp	x21, x22, [sp, #32]
   1d0d8:	ldp	x23, x24, [sp, #48]
   1d0dc:	ldp	x25, x26, [sp, #64]
   1d0e0:	ldp	x27, x28, [sp, #80]
   1d0e4:	ldp	x29, x30, [sp], #112
   1d0e8:	ret
   1d0ec:	nop
   1d0f0:	ldr	w19, [x21, #48]
   1d0f4:	str	x24, [x21, #88]
   1d0f8:	cmp	w26, w19
   1d0fc:	b.hi	1cffc <simpler::hbg::prg::Executor::observe(unsigned long)+0x6c>  // b.pmore
   1d100:	ldr	x1, [x28, #8]
   1d104:	mov	w0, #0x140                 	// #320
   1d108:	mov	x2, #0x7b0                 	// #1968
   1d10c:	umaddl	x0, w22, w0, x2
   1d110:	ldrb	w1, [x1, #28]
   1d114:	cmp	w1, #0x2
   1d118:	b.eq	1d220 <simpler::hbg::prg::Executor::observe(unsigned long)+0x290>  // b.none
   1d11c:	ldr	w0, [x28, x0]
   1d120:	cmn	w0, #0x1
   1d124:	b.eq	1d13c <simpler::hbg::prg::Executor::observe(unsigned long)+0x1ac>  // b.none
   1d128:	mov	w1, w22
   1d12c:	mov	x0, x28
   1d130:	bl	1c228 <simpler::hbg::prg::Executor::software(unsigned int)>
   1d134:	tst	w0, #0xff
   1d138:	b.eq	1d0cc <simpler::hbg::prg::Executor::observe(unsigned long)+0x13c>  // b.none
   1d13c:	mov	w0, w22
   1d140:	add	x0, x0, x0, lsl #2
   1d144:	add	x0, x28, x0, lsl #6
   1d148:	ldr	x0, [x0, #2120]
   1d14c:	cbnz	x0, 1d45c <simpler::hbg::prg::Executor::observe(unsigned long)+0x4cc>
   1d150:	ldp	w1, w22, [x21, #48]
   1d154:	mov	w20, #0x14                  	// #20
   1d158:	mov	w0, w22
   1d15c:	cmp	w22, w1
   1d160:	b.cc	1d190 <simpler::hbg::prg::Executor::observe(unsigned long)+0x200>  // b.lo, b.ul, b.last
   1d164:	b	1d328 <simpler::hbg::prg::Executor::observe(unsigned long)+0x398>
   1d168:	ldr	x0, [x28]
   1d16c:	ldr	x0, [x0]
   1d170:	ldr	x0, [x0]
   1d174:	ldr	x0, [x0, #8]
   1d178:	add	x19, x0, w19, sxtw
   1d17c:	mov	w0, #0x2                   	// #2
   1d180:	stlrb	w0, [x19]
   1d184:	ldp	w1, w0, [x21, #48]
   1d188:	cmp	w0, w1
   1d18c:	b.cs	1d304 <simpler::hbg::prg::Executor::observe(unsigned long)+0x374>  // b.hs, b.nlast
   1d190:	ldr	x1, [x28, #120]
   1d194:	add	x0, x1, w0, uxtw
   1d198:	ldarb	w0, [x0]
   1d19c:	and	w0, w0, #0xff
   1d1a0:	cmp	w0, #0x2
   1d1a4:	b.ne	1d300 <simpler::hbg::prg::Executor::observe(unsigned long)+0x370>  // b.any
   1d1a8:	ldr	w19, [x21, #52]
   1d1ac:	ldr	x0, [x28, #24]
   1d1b0:	add	w1, w19, #0x1
   1d1b4:	umaddl	x0, w19, w20, x0
   1d1b8:	ldr	w0, [x0, #16]
   1d1bc:	str	w1, [x21, #52]
   1d1c0:	cbz	w0, 1d168 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1d8>
   1d1c4:	mov	w1, w19
   1d1c8:	mov	x0, x28
   1d1cc:	bl	1ad38 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1d1d0:	ldrb	w2, [x0, #59]
   1d1d4:	ldr	x1, [x0, #32]
   1d1d8:	cmp	w2, #0x2
   1d1dc:	b.eq	1d2b8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x328>  // b.none
   1d1e0:	mov	x0, #0x4                   	// #4
   1d1e4:	str	wzr, [x0]
   1d1e8:	mov	x0, #0x0                   	// #0
   1d1ec:	ldr	w0, [x0, #20]
   1d1f0:	brk	#0x3e8
   1d1f4:	nop
   1d1f8:	cmp	w26, w19
   1d1fc:	b.hi	1d2a8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x318>  // b.pmore
   1d200:	mov	w0, #0x140                 	// #320
   1d204:	mov	x2, #0x7b0                 	// #1968
   1d208:	ldrb	w1, [x1, #28]
   1d20c:	str	xzr, [x29, #96]
   1d210:	umaddl	x0, w22, w0, x2
   1d214:	str	wzr, [x29, #108]
   1d218:	cmp	w1, #0x2
   1d21c:	b.ne	1d11c <simpler::hbg::prg::Executor::observe(unsigned long)+0x18c>  // b.any
   1d220:	add	x1, x28, #0x240
   1d224:	ldr	x6, [x28, #160]
   1d228:	ldr	w2, [x1]
   1d22c:	cmn	w2, #0x1
   1d230:	b.eq	1d11c <simpler::hbg::prg::Executor::observe(unsigned long)+0x18c>  // b.none
   1d234:	mov	w5, #0xffffffff            	// #-1
   1d238:	ldaxr	w8, [x1]
   1d23c:	stxr	w2, w5, [x1]
   1d240:	cbnz	w2, 1d238 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2a8>
   1d244:	cmp	w8, w5
   1d248:	b.eq	1d11c <simpler::hbg::prg::Executor::observe(unsigned long)+0x18c>  // b.none
   1d24c:	mov	w1, w8
   1d250:	mov	w7, #0x18                  	// #24
   1d254:	b	1d25c <simpler::hbg::prg::Executor::observe(unsigned long)+0x2cc>
   1d258:	mov	w1, w4
   1d25c:	umaddl	x2, w1, w7, x6
   1d260:	ldr	w4, [x2, #8]
   1d264:	str	w5, [x2, #8]
   1d268:	mov	w5, w1
   1d26c:	cmn	w4, #0x1
   1d270:	b.ne	1d258 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2c8>  // b.any
   1d274:	ldr	w2, [x28, x0]
   1d278:	cmn	w2, #0x1
   1d27c:	mov	w2, w22
   1d280:	add	x4, x2, x2, lsl #2
   1d284:	add	x4, x28, x4, lsl #6
   1d288:	b.eq	1d46c <simpler::hbg::prg::Executor::observe(unsigned long)+0x4dc>  // b.none
   1d28c:	ldr	w4, [x4, #1972]
   1d290:	umaddl	x6, w4, w7, x6
   1d294:	str	w1, [x6, #8]
   1d298:	add	x2, x2, x2, lsl #2
   1d29c:	add	x1, x28, x2, lsl #6
   1d2a0:	str	w8, [x1, #1972]
   1d2a4:	b	1d11c <simpler::hbg::prg::Executor::observe(unsigned long)+0x18c>
   1d2a8:	ldr	x1, [x21, #64]
   1d2ac:	add	x0, x1, x0
   1d2b0:	str	x0, [x21, #64]
   1d2b4:	b	1cff4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x64>
   1d2b8:	add	x0, x1, #0x4
   1d2bc:	str	wzr, [x0]
   1d2c0:	add	x0, x1, #0x8
   1d2c4:	ldr	w2, [x1, #20]
   1d2c8:	str	w2, [x0]
   1d2cc:	ldrb	w0, [x1]
   1d2d0:	and	w0, w0, #0xff
   1d2d4:	and	w2, w0, #0xfffffff8
   1d2d8:	and	w0, w0, #0xff
   1d2dc:	orr	w2, w2, #0x2
   1d2e0:	ldxrb	w4, [x1]
   1d2e4:	cmp	w4, w0
   1d2e8:	b.ne	1d2f4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x364>  // b.any
   1d2ec:	stlxrb	w3, w2, [x1]
   1d2f0:	cmp	w3, #0x0
   1d2f4:	and	w0, w4, #0xff
   1d2f8:	b.eq	1d168 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1d8>  // b.none
   1d2fc:	b	1d2d4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x344>
   1d300:	ldr	w0, [x21, #52]
   1d304:	cmp	w22, w0
   1d308:	b.eq	1d328 <simpler::hbg::prg::Executor::observe(unsigned long)+0x398>  // b.none
   1d30c:	ldr	w2, [x28, #188]
   1d310:	add	x1, x28, #0x140
   1d314:	str	x24, [x21, #88]
   1d318:	add	w0, w0, w2
   1d31c:	cmp	w0, w26
   1d320:	csel	w0, w0, w26, ls	// ls = plast
   1d324:	stlr	w0, [x1]
   1d328:	ldr	w0, [x29, #108]
   1d32c:	cbz	w0, 1d338 <simpler::hbg::prg::Executor::observe(unsigned long)+0x3a8>
   1d330:	ldr	w0, [x28, #192]
   1d334:	cbnz	w0, 1d360 <simpler::hbg::prg::Executor::observe(unsigned long)+0x3d0>
   1d338:	mov	w0, #0x1                   	// #1
   1d33c:	ldp	x19, x20, [sp, #16]
   1d340:	ldp	x21, x22, [sp, #32]
   1d344:	ldp	x23, x24, [sp, #48]
   1d348:	ldp	x25, x26, [sp, #64]
   1d34c:	ldp	x27, x28, [sp, #80]
   1d350:	ldp	x29, x30, [sp], #112
   1d354:	ret
   1d358:	mov	w19, w1
   1d35c:	b	1d0f4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x164>
   1d360:	add	x5, x28, #0x184
   1d364:	ldrb	w1, [x5]
   1d368:	tst	w1, #0xff
   1d36c:	b.ne	1d338 <simpler::hbg::prg::Executor::observe(unsigned long)+0x3a8>  // b.any
   1d370:	add	x1, x28, #0x140
   1d374:	ldr	w9, [x1]
   1d378:	add	x1, x28, #0x100
   1d37c:	ldr	w6, [x1]
   1d380:	ldr	w25, [x29, #108]
   1d384:	ldp	w4, w1, [x21, #48]
   1d388:	ldr	x7, [x21, #72]
   1d38c:	ldr	x3, [x29, #96]
   1d390:	sub	w1, w4, w1
   1d394:	ldr	w2, [x28, #196]
   1d398:	cmp	w1, w2
   1d39c:	udiv	x27, x3, x25
   1d3a0:	udiv	x25, x7, x25
   1d3a4:	b.cs	1d3b4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x424>  // b.hs, b.nlast
   1d3a8:	cmp	x27, x25
   1d3ac:	csel	x1, x27, x25, ls	// ls = plast
   1d3b0:	sub	x25, x25, x1
   1d3b4:	ldrb	w1, [x21, #29]
   1d3b8:	cbz	w1, 1d474 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4e4>
   1d3bc:	ldr	x2, [x28, #1792]
   1d3c0:	ldr	x7, [x21, #8]
   1d3c4:	eor	x1, x27, x2
   1d3c8:	and	x8, x27, x2
   1d3cc:	eor	x2, x25, x7
   1d3d0:	and	x7, x25, x7
   1d3d4:	add	x1, x8, x1, lsr #1
   1d3d8:	add	x2, x7, x2, lsr #1
   1d3dc:	str	x1, [x28, #1792]
   1d3e0:	cmp	w4, w6
   1d3e4:	mov	w7, #0x1                   	// #1
   1d3e8:	csel	w6, w4, w6, cs	// cs = hs, nlast
   1d3ec:	strb	w7, [x21, #29]
   1d3f0:	cmp	w9, w6
   1d3f4:	strb	w7, [x21, #28]
   1d3f8:	ccmp	x2, x1, #0x2, hi	// hi = pmore
   1d3fc:	str	x2, [x21, #8]
   1d400:	b.cc	1d4d8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x548>  // b.lo, b.ul, b.last
   1d404:	cmp	w4, w9
   1d408:	b.cc	1d480 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4f0>  // b.lo, b.ul, b.last
   1d40c:	ldr	w0, [x21, #24]
   1d410:	tbnz	w0, #31, 1d4ac <simpler::hbg::prg::Executor::observe(unsigned long)+0x51c>
   1d414:	mov	w0, #0xffffffff            	// #-1
   1d418:	str	w0, [x21, #24]
   1d41c:	str	xzr, [x21, #72]
   1d420:	cmp	w26, w4
   1d424:	b.eq	1d49c <simpler::hbg::prg::Executor::observe(unsigned long)+0x50c>  // b.none
   1d428:	cmp	w4, w9
   1d42c:	ldr	w0, [x21, #20]
   1d430:	b.cc	1d440 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4b0>  // b.lo, b.ul, b.last
   1d434:	cmp	w0, #0x0
   1d438:	ccmp	x27, x25, #0x2, eq	// eq = none
   1d43c:	b.ls	1d49c <simpler::hbg::prg::Executor::observe(unsigned long)+0x50c>  // b.plast
   1d440:	add	x3, x28, #0x180
   1d444:	ldr	w1, [x3]
   1d448:	cmp	w1, w0
   1d44c:	b.eq	1d338 <simpler::hbg::prg::Executor::observe(unsigned long)+0x3a8>  // b.none
   1d450:	stlr	w0, [x3]
   1d454:	mov	w0, #0x1                   	// #1
   1d458:	b	1d33c <simpler::hbg::prg::Executor::observe(unsigned long)+0x3ac>
   1d45c:	mov	w1, w22
   1d460:	mov	x0, x28
   1d464:	bl	1c6e8 <simpler::hbg::prg::Executor::flush(unsigned int)>
   1d468:	b	1d150 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1c0>
   1d46c:	str	w1, [x4, #1968]
   1d470:	b	1d298 <simpler::hbg::prg::Executor::observe(unsigned long)+0x308>
   1d474:	mov	x1, x27
   1d478:	mov	x2, x25
   1d47c:	b	1d3dc <simpler::hbg::prg::Executor::observe(unsigned long)+0x44c>
   1d480:	cmp	x2, x1
   1d484:	b.ls	1d494 <simpler::hbg::prg::Executor::observe(unsigned long)+0x504>  // b.plast
   1d488:	sub	x1, x2, x1
   1d48c:	cmp	x1, x2, lsr #2
   1d490:	b.hi	1d40c <simpler::hbg::prg::Executor::observe(unsigned long)+0x47c>  // b.pmore
   1d494:	str	wzr, [x21, #24]
   1d498:	b	1d41c <simpler::hbg::prg::Executor::observe(unsigned long)+0x48c>
   1d49c:	mov	w0, #0x1                   	// #1
   1d4a0:	stlrb	w0, [x5]
   1d4a4:	mov	w0, #0x0                   	// #0
   1d4a8:	b	1d440 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4b0>
   1d4ac:	ldr	w0, [x21, #20]
   1d4b0:	mov	w1, #0xfffffffe            	// #-2
   1d4b4:	str	w1, [x21, #24]
   1d4b8:	cbz	w0, 1d494 <simpler::hbg::prg::Executor::observe(unsigned long)+0x504>
   1d4bc:	ldr	w1, [x21, #16]
   1d4c0:	sub	w0, w0, #0x1
   1d4c4:	str	wzr, [x21, #24]
   1d4c8:	str	w0, [x21, #20]
   1d4cc:	add	w0, w1, #0x1
   1d4d0:	str	w0, [x21, #16]
   1d4d4:	b	1d41c <simpler::hbg::prg::Executor::observe(unsigned long)+0x48c>
   1d4d8:	sub	x6, x1, x2
   1d4dc:	cmp	x6, x1, lsr #2
   1d4e0:	b.ls	1d404 <simpler::hbg::prg::Executor::observe(unsigned long)+0x474>  // b.plast
   1d4e4:	ldr	w1, [x21, #24]
   1d4e8:	cmp	w1, #0x0
   1d4ec:	b.le	1d51c <simpler::hbg::prg::Executor::observe(unsigned long)+0x58c>
   1d4f0:	mov	w2, #0x2                   	// #2
   1d4f4:	ldr	w1, [x21, #20]
   1d4f8:	str	w2, [x21, #24]
   1d4fc:	cmp	w0, w1
   1d500:	b.ls	1d494 <simpler::hbg::prg::Executor::observe(unsigned long)+0x504>  // b.plast
   1d504:	ldr	w0, [x21, #16]
   1d508:	add	w1, w1, #0x1
   1d50c:	str	wzr, [x21, #24]
   1d510:	add	w0, w0, #0x1
   1d514:	stp	w0, w1, [x21, #16]
   1d518:	b	1d41c <simpler::hbg::prg::Executor::observe(unsigned long)+0x48c>
   1d51c:	mov	w0, #0x1                   	// #1
   1d520:	str	w0, [x21, #24]
   1d524:	b	1d41c <simpler::hbg::prg::Executor::observe(unsigned long)+0x48c>
000000000001d528 <simpler::hbg::prg::Executor::reconcile()>:
   1d528:	sub	sp, sp, #0x90
   1d52c:	stp	x29, x30, [sp, #64]
   1d530:	add	x29, sp, #0x40
   1d534:	ldr	w5, [x0, #184]
   1d538:	ldr	x12, [x0, #8]
   1d53c:	stp	x20, x21, [sp, #88]
   1d540:	stp	x22, x23, [sp, #104]
   1d544:	str	x24, [sp, #120]
   1d548:	cbz	w5, 1d7d0 <simpler::hbg::prg::Executor::reconcile()+0x2a8>
   1d54c:	ldr	w3, [x12, #12]
   1d550:	cbnz	w3, 1d658 <simpler::hbg::prg::Executor::reconcile()+0x130>
   1d554:	mov	w1, #0x0                   	// #0
   1d558:	mov	w22, #0x0                   	// #0
   1d55c:	mov	w21, #0x0                   	// #0
   1d560:	mov	w20, #0x0                   	// #0
   1d564:	mov	w4, #0x0                   	// #0
   1d568:	sub	w6, w5, #0x1
   1d56c:	mov	w23, #0x0                   	// #0
   1d570:	mov	w2, w1
   1d574:	cmp	w1, w6
   1d578:	add	x2, x2, x2, lsl #2
   1d57c:	b.eq	1d5e8 <simpler::hbg::prg::Executor::reconcile()+0xc0>  // b.none
   1d580:	add	x2, x0, x2, lsl #6
   1d584:	add	w1, w1, #0x1
   1d588:	add	x13, x2, #0x800
   1d58c:	cmp	w5, w1
   1d590:	ldr	w7, [x2, #2176]
   1d594:	ldp	w11, w10, [x13, #112]
   1d598:	add	w21, w21, w7
   1d59c:	ldp	w9, w8, [x13, #120]
   1d5a0:	add	w23, w23, w11
   1d5a4:	ldr	w2, [x2, #2180]
   1d5a8:	add	w3, w3, w10
   1d5ac:	add	w4, w4, w9
   1d5b0:	add	w20, w20, w8
   1d5b4:	add	w22, w22, w2
   1d5b8:	b.hi	1d570 <simpler::hbg::prg::Executor::reconcile()+0x48>  // b.pmore
   1d5bc:	ldr	w24, [x12, #152]
   1d5c0:	mov	w1, #0x0                   	// #0
   1d5c4:	cmp	w24, w3
   1d5c8:	b.eq	1d628 <simpler::hbg::prg::Executor::reconcile()+0x100>  // b.none
   1d5cc:	mov	w0, w1
   1d5d0:	ldr	x24, [sp, #120]
   1d5d4:	ldp	x20, x21, [sp, #88]
   1d5d8:	ldp	x22, x23, [sp, #104]
   1d5dc:	ldp	x29, x30, [sp, #64]
   1d5e0:	add	sp, sp, #0x90
   1d5e4:	ret
   1d5e8:	mov	w1, w1
   1d5ec:	ldr	w24, [x12, #152]
   1d5f0:	add	x1, x1, x1, lsl #2
   1d5f4:	add	x1, x0, x1, lsl #6
   1d5f8:	add	x8, x1, #0x800
   1d5fc:	ldr	w1, [x1, #2180]
   1d600:	ldp	w7, w6, [x8, #116]
   1d604:	add	w22, w22, w1
   1d608:	ldp	w5, w2, [x8, #124]
   1d60c:	add	w3, w3, w7
   1d610:	add	w4, w4, w6
   1d614:	mov	w1, #0x0                   	// #0
   1d618:	add	w20, w20, w5
   1d61c:	add	w21, w21, w2
   1d620:	cmp	w24, w3
   1d624:	b.ne	1d5cc <simpler::hbg::prg::Executor::reconcile()+0xa4>  // b.any
   1d628:	str	x25, [x29, #64]
   1d62c:	ldr	w25, [x12, #156]
   1d630:	cmp	w25, w4
   1d634:	b.eq	1d7f0 <simpler::hbg::prg::Executor::reconcile()+0x2c8>  // b.none
   1d638:	ldr	x25, [x29, #64]
   1d63c:	mov	w0, w1
   1d640:	ldp	x20, x21, [sp, #88]
   1d644:	ldp	x22, x23, [sp, #104]
   1d648:	ldp	x29, x30, [sp, #64]
   1d64c:	ldr	x24, [sp, #120]
   1d650:	add	sp, sp, #0x90
   1d654:	ret
   1d658:	add	x30, x0, #0x800
   1d65c:	cmp	w3, w5
   1d660:	csel	w1, w3, w5, ls	// ls = plast
   1d664:	ldr	w22, [x0, #2180]
   1d668:	cmp	w1, #0x1
   1d66c:	ldp	w3, w4, [x30, #116]
   1d670:	ldp	w20, w21, [x30, #124]
   1d674:	b.eq	1d7bc <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d678:	add	x24, x0, #0x900
   1d67c:	ldr	w2, [x0, #2500]
   1d680:	cmp	w1, #0x2
   1d684:	add	w22, w22, w2
   1d688:	ldp	w9, w8, [x24, #180]
   1d68c:	ldp	w7, w6, [x24, #188]
   1d690:	add	w3, w3, w9
   1d694:	add	w4, w4, w8
   1d698:	add	w20, w20, w7
   1d69c:	add	w21, w21, w6
   1d6a0:	b.eq	1d7bc <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d6a4:	add	x23, x0, #0xa00
   1d6a8:	ldr	w2, [x0, #2820]
   1d6ac:	cmp	w1, #0x3
   1d6b0:	add	w22, w22, w2
   1d6b4:	ldp	w9, w8, [x23, #244]
   1d6b8:	ldp	w7, w6, [x23, #252]
   1d6bc:	add	w3, w3, w9
   1d6c0:	add	w4, w4, w8
   1d6c4:	add	w20, w20, w7
   1d6c8:	add	w21, w21, w6
   1d6cc:	b.eq	1d7bc <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d6d0:	add	x18, x0, #0xc00
   1d6d4:	ldr	w2, [x0, #3140]
   1d6d8:	cmp	w1, #0x4
   1d6dc:	add	w22, w22, w2
   1d6e0:	ldp	w9, w8, [x18, #52]
   1d6e4:	ldp	w7, w6, [x18, #60]
   1d6e8:	add	w3, w3, w9
   1d6ec:	add	w4, w4, w8
   1d6f0:	add	w20, w20, w7
   1d6f4:	add	w21, w21, w6
   1d6f8:	b.eq	1d7bc <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d6fc:	add	x17, x0, #0xd00
   1d700:	ldr	w2, [x0, #3460]
   1d704:	cmp	w1, #0x5
   1d708:	add	w22, w22, w2
   1d70c:	ldp	w9, w8, [x17, #116]
   1d710:	ldp	w7, w6, [x17, #124]
   1d714:	add	w3, w3, w9
   1d718:	add	w4, w4, w8
   1d71c:	add	w20, w20, w7
   1d720:	add	w21, w21, w6
   1d724:	b.eq	1d7bc <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d728:	add	x16, x0, #0xe00
   1d72c:	ldr	w2, [x0, #3780]
   1d730:	cmp	w1, #0x6
   1d734:	add	w22, w22, w2
   1d738:	ldp	w9, w8, [x16, #180]
   1d73c:	ldp	w7, w6, [x16, #188]
   1d740:	add	w3, w3, w9
   1d744:	add	w4, w4, w8
   1d748:	add	w20, w20, w7
   1d74c:	add	w21, w21, w6
   1d750:	b.eq	1d7bc <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d754:	add	x15, x0, #0xf00
   1d758:	ldr	w2, [x0, #4100]
   1d75c:	cmp	w1, #0x7
   1d760:	add	w22, w22, w2
   1d764:	ldp	w9, w8, [x15, #244]
   1d768:	ldp	w7, w6, [x15, #252]
   1d76c:	add	w3, w3, w9
   1d770:	add	w4, w4, w8
   1d774:	add	w20, w20, w7
   1d778:	add	w21, w21, w6
   1d77c:	b.eq	1d7bc <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d780:	mov	x14, #0x1134                	// #4404
   1d784:	add	x2, x0, x14
   1d788:	mov	w6, #0x7                   	// #7
   1d78c:	ldp	w11, w10, [x2]
   1d790:	add	w6, w6, #0x1
   1d794:	ldp	w9, w8, [x2, #8]
   1d798:	cmp	w6, w1
   1d79c:	ldr	w7, [x2, #16]
   1d7a0:	add	w3, w3, w11
   1d7a4:	add	w4, w4, w10
   1d7a8:	add	w20, w20, w9
   1d7ac:	add	w21, w21, w8
   1d7b0:	add	w22, w22, w7
   1d7b4:	add	x2, x2, #0x140
   1d7b8:	b.ne	1d78c <simpler::hbg::prg::Executor::reconcile()+0x264>  // b.any
   1d7bc:	cmp	w5, w1
   1d7c0:	b.hi	1d568 <simpler::hbg::prg::Executor::reconcile()+0x40>  // b.pmore
   1d7c4:	mov	w23, #0x0                   	// #0
   1d7c8:	b	1d5bc <simpler::hbg::prg::Executor::reconcile()+0x94>
   1d7cc:	nop
   1d7d0:	mov	w22, #0x0                   	// #0
   1d7d4:	mov	w21, #0x0                   	// #0
   1d7d8:	mov	w20, #0x0                   	// #0
   1d7dc:	mov	w4, #0x0                   	// #0
   1d7e0:	mov	w3, #0x0                   	// #0
   1d7e4:	mov	w23, #0x0                   	// #0
   1d7e8:	b	1d5bc <simpler::hbg::prg::Executor::reconcile()+0x94>
   1d7ec:	nop
   1d7f0:	str	x19, [x29, #16]
   1d7f4:	mov	x19, x0
   1d7f8:	bl	15e50 <get_platform_phase_base>
   1d7fc:	add	x1, x19, #0x700
   1d800:	cbnz	x0, 1d870 <simpler::hbg::prg::Executor::reconcile()+0x348>
   1d804:	ldr	w3, [x1, #16]
   1d808:	ldp	w4, w0, [x1, #52]
   1d80c:	ldr	w7, [x1, #32]
   1d810:	ldr	x6, [x1, #8]
   1d814:	ldr	x2, [x1, #64]
   1d818:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1d81c:	ldr	x5, [x19, #1792]
   1d820:	add	x1, x1, #0x7c0
   1d824:	stp	x2, x5, [sp, #40]
   1d828:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1d82c:	str	w0, [sp, #16]
   1d830:	mov	w5, w24
   1d834:	str	w3, [sp, #32]
   1d838:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x528>
   1d83c:	str	x6, [sp, #56]
   1d840:	mov	w3, #0x151                 	// #337
   1d844:	str	w21, [sp]
   1d848:	mov	w6, w25
   1d84c:	str	w20, [sp, #8]
   1d850:	add	x2, x2, #0x7aa
   1d854:	str	w22, [sp, #24]
   1d858:	add	x0, x0, #0xb38
   1d85c:	bl	17bb0 <unified_log_info>
   1d860:	ldr	x19, [x29, #16]
   1d864:	mov	w1, #0x1                   	// #1
   1d868:	ldr	x25, [x29, #64]
   1d86c:	b	1d5cc <simpler::hbg::prg::Executor::reconcile()+0xa4>
   1d870:	mov	w2, #0xffff                	// #65535
   1d874:	ldr	w3, [x19, #1808]
   1d878:	cmp	w23, w2
   1d87c:	csel	w23, w23, w2, ls	// ls = plast
   1d880:	cmp	w20, w2
   1d884:	csel	w4, w20, w2, ls	// ls = plast
   1d888:	cmp	w3, w2
   1d88c:	csel	w2, w3, w2, ls	// ls = plast
   1d890:	strh	w23, [x0, #10]
   1d894:	strh	w4, [x0, #12]
   1d898:	strh	w2, [x0, #14]
   1d89c:	b	1d808 <simpler::hbg::prg::Executor::reconcile()+0x2e0>
000000000001d8a0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)>:
   1d8a0:	stp	x29, x30, [sp, #-96]!
   1d8a4:	mov	x29, sp
   1d8a8:	stp	x19, x20, [sp, #16]
   1d8ac:	mov	x19, x0
   1d8b0:	stp	x21, x22, [sp, #32]
   1d8b4:	mov	x22, x1
   1d8b8:	stp	x23, x24, [sp, #48]
   1d8bc:	mov	w23, w2
   1d8c0:	str	x25, [sp, #64]
   1d8c4:	bl	1a6c8 <simpler::hbg::prg::Executor::reader() const>
   1d8c8:	stp	x0, x1, [x29, #80]
   1d8cc:	bl	d8d8 <get_scheduler_timeout_ms>
   1d8d0:	cmp	w0, #0x0
   1d8d4:	b.le	1dab8 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x218>
   1d8d8:	mov	w24, #0xf080                	// #61568
   1d8dc:	mov	x1, #0xf7cf                	// #63439
   1d8e0:	movk	w24, #0x2fa, lsl #16
   1d8e4:	movk	x1, #0xe353, lsl #16
   1d8e8:	movk	x1, #0x9ba5, lsl #32
   1d8ec:	smull	x24, w0, w24
   1d8f0:	movk	x1, #0x20c4, lsl #48
   1d8f4:	lsr	x24, x24, #3
   1d8f8:	umulh	x24, x24, x1
   1d8fc:	lsr	x24, x24, #4
   1d900:	add	x21, x19, #0x700
   1d904:	add	x25, x29, #0x50
   1d908:	bl	bc08 <get_sys_cnt_aicpu()>
   1d90c:	stp	x0, x0, [x21, #80]
   1d910:	ldr	x0, [x19]
   1d914:	b	1d94c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0xac>
   1d918:	ldr	w0, [x0, #44]
   1d91c:	ldr	w1, [x21, #52]
   1d920:	str	x20, [x21, #88]
   1d924:	cmp	w1, w0
   1d928:	b.eq	1da70 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1d0>  // b.none
   1d92c:	ldr	x0, [x19]
   1d930:	ldr	x1, [x0]
   1d934:	ldr	x1, [x1]
   1d938:	add	x1, x1, #0x44
   1d93c:	ldar	w1, [x1]
   1d940:	cbnz	w1, 1dae0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x240>
   1d944:	ldrb	w1, [x21, #36]
   1d948:	cbz	w1, 1daa0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x200>
   1d94c:	add	x0, x0, #0x5f, lsl #12
   1d950:	add	x0, x0, #0xdcc
   1d954:	ldarb	w0, [x0]
   1d958:	tst	w0, #0xff
   1d95c:	b.ne	1da80 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e0>  // b.any
   1d960:	bl	bc08 <get_sys_cnt_aicpu()>
   1d964:	mov	x20, x0
   1d968:	mov	w2, w23
   1d96c:	mov	x1, x22
   1d970:	mov	x0, x19
   1d974:	bl	1c9c0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)>
   1d978:	tst	w0, #0xff
   1d97c:	b.eq	1dac4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x224>  // b.none
   1d980:	mov	x1, x20
   1d984:	mov	x0, x19
   1d988:	bl	1cf90 <simpler::hbg::prg::Executor::observe(unsigned long)>
   1d98c:	tst	w0, #0xff
   1d990:	b.eq	1dac4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x224>  // b.none
   1d994:	mov	x0, x19
   1d998:	bl	1c7d8 <simpler::hbg::prg::Executor::advance()>
   1d99c:	tst	w0, #0xff
   1d9a0:	ldr	x0, [x19, #8]
   1d9a4:	b.ne	1d918 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x78>  // b.any
   1d9a8:	ldr	w0, [x0, #44]
   1d9ac:	ldr	w5, [x21, #52]
   1d9b0:	cmp	w5, w0
   1d9b4:	b.eq	1da10 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x170>  // b.none
   1d9b8:	ldr	x0, [x21, #88]
   1d9bc:	sub	x20, x20, x0
   1d9c0:	cmp	x20, x24
   1d9c4:	b.ls	1d92c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x8c>  // b.plast
   1d9c8:	ldrb	w6, [x21, #36]
   1d9cc:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x528>
   1d9d0:	ldr	w4, [x21, #48]
   1d9d4:	add	x0, x0, #0xb38
   1d9d8:	mov	w3, #0x16e                 	// #366
   1d9dc:	add	x0, x0, #0x10
   1d9e0:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1d9e4:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2650>
   1d9e8:	add	x2, x2, #0x7aa
   1d9ec:	add	x1, x1, #0x870
   1d9f0:	bl	179b8 <unified_log_error>
   1d9f4:	ldr	x0, [x19]
   1d9f8:	mov	w3, #0x64                  	// #100
   1d9fc:	mov	w2, w23
   1da00:	mov	x1, x22
   1da04:	bl	a210 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1da08:	mov	w0, #0xffffffff            	// #-1
   1da0c:	b	1da84 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e4>
   1da10:	ldrb	w0, [x21, #36]
   1da14:	cbnz	w0, 1d9b8 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x118>
   1da18:	mov	x0, x19
   1da1c:	bl	1d528 <simpler::hbg::prg::Executor::reconcile()>
   1da20:	tst	w0, #0xff
   1da24:	ldr	x0, [x19]
   1da28:	b.eq	1dae0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x240>  // b.none
   1da2c:	add	x0, x0, #0x5f, lsl #12
   1da30:	ldr	w1, [x21, #52]
   1da34:	add	x0, x0, #0xdc4
   1da38:	str	w1, [x0]
   1da3c:	ldr	x0, [x19]
   1da40:	mov	w1, #0x1                   	// #1
   1da44:	add	x0, x0, #0x5f, lsl #12
   1da48:	add	x0, x0, #0xdcc
   1da4c:	stlrb	w1, [x0]
   1da50:	ldr	w0, [x21, #52]
   1da54:	ldp	x19, x20, [sp, #16]
   1da58:	ldp	x21, x22, [sp, #32]
   1da5c:	ldp	x23, x24, [sp, #48]
   1da60:	ldr	x25, [sp, #64]
   1da64:	ldp	x29, x30, [sp], #96
   1da68:	ret
   1da6c:	nop
   1da70:	ldrb	w0, [x21, #36]
   1da74:	cbnz	w0, 1d92c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x8c>
   1da78:	b	1da18 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x178>
   1da7c:	nop
   1da80:	mov	w0, #0xffffffff            	// #-1
   1da84:	ldp	x19, x20, [sp, #16]
   1da88:	ldp	x21, x22, [sp, #32]
   1da8c:	ldp	x23, x24, [sp, #48]
   1da90:	ldr	x25, [sp, #64]
   1da94:	ldp	x29, x30, [sp], #96
   1da98:	ret
   1da9c:	nop
   1daa0:	mov	w3, w23
   1daa4:	mov	x2, x25
   1daa8:	mov	x1, x22
   1daac:	mov	x0, x19
   1dab0:	bl	1ae00 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1dab4:	b	1d910 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x70>
   1dab8:	mov	x24, #0xca00                	// #51712
   1dabc:	movk	x24, #0x3b9a, lsl #16
   1dac0:	b	1d900 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x60>
   1dac4:	ldr	x0, [x19]
   1dac8:	mov	w3, #0x65                  	// #101
   1dacc:	mov	w2, w23
   1dad0:	mov	x1, x22
   1dad4:	bl	a210 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1dad8:	mov	w0, #0xffffffff            	// #-1
   1dadc:	b	1da84 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e4>
   1dae0:	mov	w3, #0x5                   	// #5
   1dae4:	mov	w2, w23
   1dae8:	mov	x1, x22
   1daec:	bl	a210 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1daf0:	mov	w0, #0xffffffff            	// #-1
   1daf4:	b	1da84 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e4>
000000000001f040 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)>:
   1f040:	mov	x16, #0x13d0                	// #5072
   1f044:	sub	sp, sp, x16
   1f048:	stp	x29, x30, [sp, #16]
   1f04c:	add	x29, sp, #0x10
   1f050:	stp	x19, x20, [sp, #32]
   1f054:	mov	x20, x0
   1f058:	stp	x21, x22, [sp, #48]
   1f05c:	mov	w21, #0x180                 	// #384
   1f060:	stp	x25, x26, [sp, #80]
   1f064:	mov	w19, #0x140                 	// #320
   1f068:	str	w2, [x29, #316]
   1f06c:	stp	x23, x24, [sp, #64]
   1f070:	stp	x27, x28, [sp, #96]
   1f074:	str	x1, [x29, #120]
   1f078:	bl	1a6c8 <simpler::hbg::prg::Executor::reader() const>
   1f07c:	ldr	w2, [x29, #316]
   1f080:	add	x4, x29, #0x200
   1f084:	ldr	x25, [x20]
   1f088:	stp	xzr, xzr, [x29, #384]
   1f08c:	stp	x0, x1, [x4, #-168]
   1f090:	mov	x0, #0x1240                	// #4672
   1f094:	umull	x21, w2, w21
   1f098:	mov	w22, w2
   1f09c:	umull	x19, w2, w19
   1f0a0:	stp	xzr, xzr, [x29, #400]
   1f0a4:	add	x1, x21, x0
   1f0a8:	str	wzr, [x29, #336]
   1f0ac:	ldp	x3, x0, [x20, #152]
   1f0b0:	str	x0, [x29, #280]
   1f0b4:	add	x1, x25, x1
   1f0b8:	str	x1, [x29, #216]
   1f0bc:	add	x0, x3, x22, lsl #6
   1f0c0:	str	x0, [x29, #104]
   1f0c4:	add	x0, x19, #0x780
   1f0c8:	add	x0, x20, x0
   1f0cc:	str	x0, [x29, #272]
   1f0d0:	bl	18178 <is_pmu_enabled>
   1f0d4:	and	w0, w0, #0xff
   1f0d8:	add	x5, x19, #0x790
   1f0dc:	add	x4, x19, #0x7a8
   1f0e0:	stp	w0, wzr, [x29, #128]
   1f0e4:	add	x0, x20, x5
   1f0e8:	add	x3, x19, #0x798
   1f0ec:	str	x0, [x29, #232]
   1f0f0:	add	x0, x20, x4
   1f0f4:	add	x2, x19, #0x788
   1f0f8:	str	x0, [x29, #192]
   1f0fc:	add	x0, x20, x3
   1f100:	add	x19, x19, #0x7a0
   1f104:	str	x0, [x29, #176]
   1f108:	add	x0, x20, x2
   1f10c:	str	x0, [x29, #224]
   1f110:	add	x0, x20, x19
   1f114:	add	x1, x22, x22, lsl #2
   1f118:	str	x0, [x29, #184]
   1f11c:	add	x0, x25, x21
   1f120:	str	x0, [x29, #152]
   1f124:	add	x0, x20, x1, lsl #6
   1f128:	str	x0, [x29, #248]
   1f12c:	add	x0, x29, #0x1c0
   1f130:	mov	x1, x0
   1f134:	str	wzr, [x29, #116]
   1f138:	add	x0, x29, #0x13c
   1f13c:	stp	wzr, wzr, [x29, #160]
   1f140:	stp	x26, x23, [x29, #200]
   1f144:	str	x24, [x29, #240]
   1f148:	str	x1, [x29, #304]
   1f14c:	str	x1, [x29, #360]
   1f150:	str	x0, [x29, #376]
   1f154:	ldr	x0, [x20]
   1f158:	add	x1, x0, #0x5f, lsl #12
   1f15c:	add	x1, x1, #0xdcc
   1f160:	ldarb	w1, [x1]
   1f164:	tst	w1, #0xff
   1f168:	b.ne	2001c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfdc>  // b.any
   1f16c:	ldr	x3, [x29, #216]
   1f170:	strb	wzr, [x29, #335]
   1f174:	ldp	x1, x2, [x3, #16]
   1f178:	ldr	x4, [x3, #32]
   1f17c:	orr	x4, x1, x4
   1f180:	mov	x1, x3
   1f184:	ldr	x3, [x3, #40]
   1f188:	orr	x3, x2, x3
   1f18c:	ldp	x1, x2, [x1, #48]
   1f190:	bic	x1, x4, x1
   1f194:	bic	x2, x3, x2
   1f198:	orr	x1, x1, x2
   1f19c:	cbz	x1, 1f204 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c4>
   1f1a0:	ldr	w3, [x29, #160]
   1f1a4:	mov	x6, #0x0                   	// #0
   1f1a8:	ldr	x2, [x29, #120]
   1f1ac:	mov	x7, #0x0                   	// #0
   1f1b0:	str	wzr, [x29, #340]
   1f1b4:	ldr	w1, [x29, #316]
   1f1b8:	add	x2, x2, #0x140
   1f1bc:	cbz	w3, 1f1c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x184>
   1f1c0:	ldp	x6, x7, [x29, #384]
   1f1c4:	add	x5, x29, #0x14f
   1f1c8:	add	x4, x29, #0x150
   1f1cc:	add	x3, x29, #0x154
   1f1d0:	bl	27720 <SchedulerContext::check_running_cores_for_completion(int, Handshake*, int&, int&, bool&, CoreTracker::BitStates)>
   1f1d4:	ldr	x0, [x20]
   1f1d8:	add	x0, x0, #0x5f, lsl #12
   1f1dc:	add	x0, x0, #0xdcc
   1f1e0:	ldarb	w0, [x0]
   1f1e4:	tst	w0, #0xff
   1f1e8:	b.ne	2001c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfdc>  // b.any
   1f1ec:	ldr	x0, [x29, #248]
   1f1f0:	ldr	x0, [x0, #2120]
   1f1f4:	cbz	x0, 1f204 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c4>
   1f1f8:	ldr	w1, [x29, #316]
   1f1fc:	mov	x0, x20
   1f200:	bl	1c6e8 <simpler::hbg::prg::Executor::flush(unsigned int)>
   1f204:	add	x0, x20, #0x1c0
   1f208:	ldar	w0, [x0]
   1f20c:	ldr	w1, [x29, #164]
   1f210:	str	w0, [x29, #312]
   1f214:	cmp	w0, w1
   1f218:	b.eq	1f438 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3f8>  // b.none
   1f21c:	ldr	x2, [x20, #8]
   1f220:	mov	w1, #0x2c                  	// #44
   1f224:	ldr	w0, [x20, #464]
   1f228:	ldr	w22, [x29, #316]
   1f22c:	ldr	x4, [x20, #32]
   1f230:	ldr	w5, [x2, #12]
   1f234:	mov	w8, w22
   1f238:	ldr	x2, [x20, #64]
   1f23c:	umull	x1, w0, w1
   1f240:	ldr	w6, [x20, #460]
   1f244:	add	x3, x4, x1
   1f248:	cbz	x2, 1f258 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x218>
   1f24c:	ldr	w7, [x3, #28]
   1f250:	cmp	w7, #0x1
   1f254:	b.eq	21954 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2914>  // b.none
   1f258:	ldr	x2, [x29, #168]
   1f25c:	madd	w0, w0, w5, w8
   1f260:	ldr	w1, [x4, x1]
   1f264:	bfxil	x2, x6, #0, #32
   1f268:	str	x2, [x29, #168]
   1f26c:	ldr	w2, [x3, #12]
   1f270:	ldr	x3, [x20, #56]
   1f274:	add	x0, x3, x0, lsl #4
   1f278:	str	x0, [x29, #296]
   1f27c:	cbnz	w2, 1f288 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x248>
   1f280:	ldr	x0, [x20, #48]
   1f284:	ldr	w1, [x0, w1, uxtw #2]
   1f288:	ldr	x0, [x29, #168]
   1f28c:	bfi	x0, x1, #32, #32
   1f290:	mov	x1, x0
   1f294:	mov	x0, x20
   1f298:	str	x1, [x29, #168]
   1f29c:	bl	1ad58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f2a0:	ldr	w1, [x29, #132]
   1f2a4:	mov	x19, x0
   1f2a8:	ldr	w0, [x29, #312]
   1f2ac:	cmp	w0, w1
   1f2b0:	b.eq	21538 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24f8>  // b.none
   1f2b4:	ldrb	w24, [x19, #56]
   1f2b8:	cbz	w24, 21a68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a28>
   1f2bc:	mov	w0, w24
   1f2c0:	fmov	d0, x0
   1f2c4:	ldr	x0, [x29, #296]
   1f2c8:	and	w21, w24, #0x1
   1f2cc:	cnt	v0.8b, v0.8b
   1f2d0:	and	w26, w24, #0x4
   1f2d4:	and	w24, w24, #0x2
   1f2d8:	ldr	w2, [x0, #12]
   1f2dc:	ldr	x0, [x29, #216]
   1f2e0:	addv	b0, v0.8b
   1f2e4:	ldp	x6, x5, [x0, #16]
   1f2e8:	umov	w22, v0.b[0]
   1f2ec:	cmp	w22, #0x1
   1f2f0:	b.eq	21704 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26c4>  // b.none
   1f2f4:	orr	x0, x6, x5
   1f2f8:	mov	x1, #0x0                   	// #0
   1f2fc:	cbz	x0, 1f424 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   1f300:	cbnz	w26, 21dcc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d8c>
   1f304:	cbz	w24, 21f38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ef8>
   1f308:	cbnz	w21, 227c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3780>
   1f30c:	ldr	x11, [x29, #216]
   1f310:	mov	x13, x6
   1f314:	mov	x15, x5
   1f318:	mov	x0, #0x0                   	// #0
   1f31c:	mov	x1, #0x0                   	// #0
   1f320:	mov	x14, #0x1                   	// #1
   1f324:	rbit	x3, x15
   1f328:	rbit	x4, x13
   1f32c:	clz	x3, x3
   1f330:	cmp	x13, #0x0
   1f334:	clz	x4, x4
   1f338:	add	w3, w3, #0x40
   1f33c:	csel	w3, w3, w4, eq	// eq = none
   1f340:	subs	x7, x13, #0x1
   1f344:	sub	w9, w3, #0x3f
   1f348:	sbc	x10, x15, xzr
   1f34c:	add	w4, w3, #0x1
   1f350:	cmp	w9, #0x0
   1f354:	lsl	x8, x14, x9
   1f358:	csel	x8, x8, xzr, ge	// ge = tcont
   1f35c:	fmov	d0, x8
   1f360:	and	x7, x13, x7
   1f364:	and	x10, x15, x10
   1f368:	lsl	x4, x14, x4
   1f36c:	csel	x4, xzr, x4, ge	// ge = tcont
   1f370:	cnt	v0.8b, v0.8b
   1f374:	mov	x13, x7
   1f378:	mov	x15, x10
   1f37c:	orr	x9, x4, x8
   1f380:	cbz	x9, 1f414 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3d4>
   1f384:	ldp	x9, x12, [x11, #64]
   1f388:	fmov	d1, x4
   1f38c:	addv	b0, v0.8b
   1f390:	and	x9, x9, x4
   1f394:	and	x12, x12, x8
   1f398:	cnt	v2.8b, v1.8b
   1f39c:	orr	x9, x9, x12
   1f3a0:	cbnz	x9, 1f414 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3d4>
   1f3a4:	ldp	x9, x12, [x11, #48]
   1f3a8:	addv	b2, v2.8b
   1f3ac:	and	x12, x12, x8
   1f3b0:	and	x8, x9, x4
   1f3b4:	umov	w4, v0.b[0]
   1f3b8:	fmov	d0, x12
   1f3bc:	cnt	v1.8b, v0.8b
   1f3c0:	fmov	d0, x8
   1f3c4:	umov	w8, v2.b[0]
   1f3c8:	cnt	v0.8b, v0.8b
   1f3cc:	and	x4, x4, #0xff
   1f3d0:	addv	b1, v1.8b
   1f3d4:	add	w8, w4, w8, uxtb
   1f3d8:	addv	b0, v0.8b
   1f3dc:	umov	w9, v1.b[0]
   1f3e0:	umov	w4, v0.b[0]
   1f3e4:	and	x9, x9, #0xff
   1f3e8:	add	w4, w9, w4, uxtb
   1f3ec:	cmp	w8, w4
   1f3f0:	b.ne	1f414 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3d4>  // b.any
   1f3f4:	sub	w8, w3, #0x40
   1f3f8:	lsl	x3, x14, x3
   1f3fc:	cmp	w8, #0x0
   1f400:	lsl	x4, x14, x8
   1f404:	csel	x3, xzr, x3, ge	// ge = tcont
   1f408:	csel	x4, x4, xzr, ge	// ge = tcont
   1f40c:	orr	x0, x0, x3
   1f410:	orr	x1, x1, x4
   1f414:	orr	x7, x7, x10
   1f418:	cbnz	x7, 1f324 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e4>
   1f41c:	bic	x6, x6, x0
   1f420:	bic	x5, x5, x1
   1f424:	mov	w22, #0x2                   	// #2
   1f428:	b	2173c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26fc>
   1f42c:	ldr	w0, [x29, #312]
   1f430:	str	w0, [x29, #132]
   1f434:	str	wzr, [x29, #160]
   1f438:	ldr	x0, [x29, #272]
   1f43c:	ldr	w0, [x0, #40]
   1f440:	cmn	w0, #0x1
   1f444:	b.eq	21678 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2638>  // b.none
   1f448:	ldr	x0, [x29, #272]
   1f44c:	ldr	w0, [x0, #16]
   1f450:	cmn	w0, #0x1
   1f454:	b.eq	21458 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2418>  // b.none
   1f458:	ldr	x1, [x29, #232]
   1f45c:	mov	w25, #0x0                   	// #0
   1f460:	str	x1, [x29, #256]
   1f464:	mov	x26, x20
   1f468:	ldr	x27, [x29, #216]
   1f46c:	cmn	w0, #0x1
   1f470:	ldr	x28, [x29, #240]
   1f474:	b.eq	1f8f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8b0>  // b.none
   1f478:	ldr	x0, [x29, #256]
   1f47c:	ldr	x2, [x26, #8]
   1f480:	ldr	x3, [x26, #64]
   1f484:	ldr	w5, [x29, #316]
   1f488:	ldr	w1, [x0]
   1f48c:	mov	w0, #0x18                  	// #24
   1f490:	ldr	w4, [x2, #12]
   1f494:	ldr	x2, [x29, #280]
   1f498:	str	w5, [x29, #288]
   1f49c:	umull	x1, w1, w0
   1f4a0:	mov	w0, #0x2c                  	// #44
   1f4a4:	add	x23, x2, x1
   1f4a8:	ldr	w1, [x2, x1]
   1f4ac:	ldr	w22, [x23, #4]
   1f4b0:	ldr	x2, [x26, #32]
   1f4b4:	str	w1, [x29, #296]
   1f4b8:	mov	w1, w5
   1f4bc:	umull	x0, w22, w0
   1f4c0:	add	x20, x2, x0
   1f4c4:	cbz	x3, 1f4d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x498>
   1f4c8:	ldr	w1, [x20, #28]
   1f4cc:	cmp	w1, #0x1
   1f4d0:	mov	w1, w5
   1f4d4:	b.eq	20178 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1138>  // b.none
   1f4d8:	madd	w22, w22, w4, w1
   1f4dc:	ldr	w3, [x2, x0]
   1f4e0:	ldr	x1, [x29, #296]
   1f4e4:	ldr	x0, [x29, #264]
   1f4e8:	bfxil	x0, x1, #0, #32
   1f4ec:	ldr	x1, [x26, #56]
   1f4f0:	str	x0, [x29, #264]
   1f4f4:	ldr	w0, [x20, #12]
   1f4f8:	add	x22, x1, x22, lsl #4
   1f4fc:	ldr	x1, [x23, #16]
   1f500:	rbit	x1, x1
   1f504:	clz	x1, x1
   1f508:	cbnz	w0, 20028 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfe8>
   1f50c:	add	w0, w3, w1
   1f510:	ldr	x1, [x26, #48]
   1f514:	ldr	w0, [x1, x0, lsl #2]
   1f518:	ldr	x1, [x29, #264]
   1f51c:	bfi	x1, x0, #32, #32
   1f520:	mov	x0, x26
   1f524:	str	x1, [x29, #264]
   1f528:	bl	1ad58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f52c:	ldrb	w2, [x0, #56]
   1f530:	ldp	x0, x1, [x27, #16]
   1f534:	ldp	x12, x13, [x29, #384]
   1f538:	orr	x3, x0, x1
   1f53c:	cbz	x3, 20158 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1118>
   1f540:	and	w8, w2, #0x1
   1f544:	and	w9, w2, #0x2
   1f548:	and	w10, w2, #0x4
   1f54c:	tbz	w2, #2, 20048 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1008>
   1f550:	cbz	w9, 201e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11a0>
   1f554:	cbnz	w8, 20658 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1618>
   1f558:	mov	x19, #0x0                   	// #0
   1f55c:	mov	x21, #0x0                   	// #0
   1f560:	mov	x15, #0x1                   	// #1
   1f564:	rbit	x2, x1
   1f568:	rbit	x3, x0
   1f56c:	clz	x2, x2
   1f570:	cmp	x0, #0x0
   1f574:	clz	x3, x3
   1f578:	add	w2, w2, #0x40
   1f57c:	csel	w2, w2, w3, eq	// eq = none
   1f580:	subs	x3, x0, #0x1
   1f584:	sub	w6, w2, #0x3f
   1f588:	add	w5, w2, #0x1
   1f58c:	sbc	x14, x1, xzr
   1f590:	sub	w11, w2, #0x3e
   1f594:	cmp	w6, #0x0
   1f598:	add	w4, w2, #0x2
   1f59c:	lsl	x7, x15, x6
   1f5a0:	csel	x7, x7, xzr, ge	// ge = tcont
   1f5a4:	lsl	x5, x15, x5
   1f5a8:	csel	x5, xzr, x5, ge	// ge = tcont
   1f5ac:	cmp	w11, #0x0
   1f5b0:	lsl	x6, x15, x11
   1f5b4:	lsl	x4, x15, x4
   1f5b8:	csel	x6, x6, xzr, ge	// ge = tcont
   1f5bc:	csel	x4, xzr, x4, ge	// ge = tcont
   1f5c0:	orr	x6, x7, x6
   1f5c4:	orr	x4, x5, x4
   1f5c8:	fmov	d1, x6
   1f5cc:	fmov	d0, x4
   1f5d0:	and	x3, x0, x3
   1f5d4:	and	x4, x1, x14
   1f5d8:	mov	x0, x3
   1f5dc:	orr	v4.8b, v0.8b, v1.8b
   1f5e0:	cnt	v2.8b, v1.8b
   1f5e4:	mov	x1, x4
   1f5e8:	cnt	v3.8b, v0.8b
   1f5ec:	fmov	x5, d4
   1f5f0:	cbz	x5, 1f680 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x640>
   1f5f4:	fmov	x7, d0
   1f5f8:	addv	b2, v2.8b
   1f5fc:	ldp	x5, x6, [x27, #64]
   1f600:	addv	b3, v3.8b
   1f604:	and	x5, x5, x7
   1f608:	fmov	x7, d1
   1f60c:	and	x6, x6, x7
   1f610:	orr	x5, x5, x6
   1f614:	cbnz	x5, 1f680 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x640>
   1f618:	ldr	d4, [x27, #56]
   1f61c:	umov	w6, v2.b[0]
   1f620:	umov	w5, v3.b[0]
   1f624:	and	v1.8b, v4.8b, v1.8b
   1f628:	ldr	d4, [x27, #48]
   1f62c:	and	x6, x6, #0xff
   1f630:	add	w5, w6, w5, uxtb
   1f634:	and	v0.8b, v4.8b, v0.8b
   1f638:	cnt	v1.8b, v1.8b
   1f63c:	cnt	v0.8b, v0.8b
   1f640:	addv	b1, v1.8b
   1f644:	addv	b0, v0.8b
   1f648:	umov	w7, v1.b[0]
   1f64c:	umov	w6, v0.b[0]
   1f650:	and	x7, x7, #0xff
   1f654:	add	w6, w7, w6, uxtb
   1f658:	cmp	w5, w6
   1f65c:	b.ne	1f680 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x640>  // b.any
   1f660:	sub	w6, w2, #0x40
   1f664:	lsl	x2, x15, x2
   1f668:	cmp	w6, #0x0
   1f66c:	lsl	x5, x15, x6
   1f670:	csel	x2, xzr, x2, ge	// ge = tcont
   1f674:	csel	x5, x5, xzr, ge	// ge = tcont
   1f678:	orr	x19, x19, x2
   1f67c:	orr	x21, x21, x5
   1f680:	orr	x3, x3, x4
   1f684:	cbnz	x3, 1f564 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x524>
   1f688:	orr	x1, x12, x13
   1f68c:	ldr	x0, [x23, #16]
   1f690:	cbz	x1, 1f760 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x720>
   1f694:	orr	x1, x19, x21
   1f698:	cbz	x1, 1f89c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   1f69c:	cbz	w10, 201b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1170>
   1f6a0:	cbz	w9, 20400 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13c0>
   1f6a4:	cbnz	w8, 20b50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b10>
   1f6a8:	mov	x14, x19
   1f6ac:	mov	x16, x21
   1f6b0:	mov	x15, #0x1                   	// #1
   1f6b4:	rbit	x2, x16
   1f6b8:	rbit	x1, x14
   1f6bc:	clz	x2, x2
   1f6c0:	cmp	x14, #0x0
   1f6c4:	clz	x1, x1
   1f6c8:	add	w2, w2, #0x40
   1f6cc:	csel	w2, w2, w1, eq	// eq = none
   1f6d0:	subs	x3, x14, #0x1
   1f6d4:	sub	w5, w2, #0x3f
   1f6d8:	add	w1, w2, #0x1
   1f6dc:	sbc	x6, x16, xzr
   1f6e0:	sub	w9, w2, #0x3e
   1f6e4:	cmp	w5, #0x0
   1f6e8:	lsl	x4, x15, x5
   1f6ec:	add	w5, w2, #0x2
   1f6f0:	csel	x4, x4, xzr, ge	// ge = tcont
   1f6f4:	lsl	x1, x15, x1
   1f6f8:	csel	x1, xzr, x1, ge	// ge = tcont
   1f6fc:	cmp	w9, #0x0
   1f700:	lsl	x7, x15, x9
   1f704:	lsl	x5, x15, x5
   1f708:	csel	x7, x7, xzr, ge	// ge = tcont
   1f70c:	csel	x5, xzr, x5, ge	// ge = tcont
   1f710:	sub	w8, w2, #0x40
   1f714:	orr	x1, x1, x5
   1f718:	orr	x4, x4, x7
   1f71c:	cmp	w8, #0x0
   1f720:	and	x3, x14, x3
   1f724:	and	x5, x16, x6
   1f728:	and	x1, x1, x12
   1f72c:	and	x4, x4, x13
   1f730:	lsl	x10, x15, x8
   1f734:	lsl	x2, x15, x2
   1f738:	csel	x10, x10, xzr, ge	// ge = tcont
   1f73c:	csel	x2, xzr, x2, ge	// ge = tcont
   1f740:	mov	x14, x3
   1f744:	mov	x16, x5
   1f748:	orr	x1, x1, x4
   1f74c:	cbz	x1, 1f758 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x718>
   1f750:	bic	x19, x19, x2
   1f754:	bic	x21, x21, x10
   1f758:	orr	x3, x3, x5
   1f75c:	cbnz	x3, 1f6b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x674>
   1f760:	orr	x1, x19, x21
   1f764:	cbz	x1, 1f89c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   1f768:	cbz	x0, 1f8a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x860>
   1f76c:	mov	x1, x28
   1f770:	str	x27, [x29, #240]
   1f774:	mov	x28, x23
   1f778:	mov	x27, x20
   1f77c:	mov	x23, x1
   1f780:	mov	x20, x21
   1f784:	b	1f838 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7f8>
   1f788:	ldr	x0, [x26, #48]
   1f78c:	ldr	w1, [x0, x2, lsl #2]
   1f790:	bfi	x23, x1, #32, #32
   1f794:	mov	x0, x26
   1f798:	mov	x1, x23
   1f79c:	bl	1ad58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f7a0:	rbit	x2, x20
   1f7a4:	rbit	x1, x19
   1f7a8:	clz	x2, x2
   1f7ac:	cmp	x19, #0x0
   1f7b0:	clz	x1, x1
   1f7b4:	add	w2, w2, #0x40
   1f7b8:	csel	w2, w2, w1, eq	// eq = none
   1f7bc:	ldr	w6, [x22, #8]
   1f7c0:	ldr	w1, [x28, #12]
   1f7c4:	subs	x24, x19, #0x1
   1f7c8:	ldr	x11, [x26]
   1f7cc:	sbc	x10, x20, xzr
   1f7d0:	add	w6, w6, w1
   1f7d4:	ldr	w1, [x29, #288]
   1f7d8:	mov	x3, x0
   1f7dc:	strb	wzr, [sp]
   1f7e0:	ldr	x0, [x29, #304]
   1f7e4:	sbfiz	x7, x25, #5, #32
   1f7e8:	and	x21, x20, x10
   1f7ec:	mov	w5, #0x0                   	// #0
   1f7f0:	add	x7, x0, x7
   1f7f4:	mov	w4, #0x2                   	// #2
   1f7f8:	mov	x0, x11
   1f7fc:	bl	2acc8 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1f800:	ldr	w1, [x28, #12]
   1f804:	and	x24, x19, x24
   1f808:	ldr	w2, [x22, #12]
   1f80c:	mov	x19, x24
   1f810:	add	w1, w1, #0x1
   1f814:	str	w1, [x28, #12]
   1f818:	mov	x20, x21
   1f81c:	add	w25, w25, w0
   1f820:	cmp	w1, w2
   1f824:	b.eq	1f878 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x838>  // b.none
   1f828:	ldr	x0, [x28, #16]
   1f82c:	orr	x24, x24, x21
   1f830:	cbz	x24, 1f894 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x854>
   1f834:	cbz	x0, 20168 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1128>
   1f838:	ldr	w1, [x27, #12]
   1f83c:	rbit	x0, x0
   1f840:	ldr	x2, [x29, #296]
   1f844:	clz	x0, x0
   1f848:	ldr	w4, [x27]
   1f84c:	bfxil	x23, x2, #0, #32
   1f850:	add	w2, w4, w0
   1f854:	cbz	w1, 1f788 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x748>
   1f858:	udiv	w2, w0, w1
   1f85c:	ldp	w5, w6, [x27, #4]
   1f860:	msub	w0, w2, w1, w0
   1f864:	mul	w0, w0, w6
   1f868:	madd	w0, w2, w5, w0
   1f86c:	add	w1, w0, w4
   1f870:	b	1f790 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x750>
   1f874:	nop
   1f878:	ldr	x1, [x28, #16]
   1f87c:	orr	x24, x24, x21
   1f880:	str	wzr, [x28, #12]
   1f884:	sub	x0, x1, #0x1
   1f888:	and	x0, x0, x1
   1f88c:	str	x0, [x28, #16]
   1f890:	cbnz	x24, 1f834 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7f4>
   1f894:	ldr	x27, [x29, #240]
   1f898:	mov	x28, x23
   1f89c:	cbnz	x0, 1f910 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8d0>
   1f8a0:	ldr	x2, [x29, #256]
   1f8a4:	mov	w1, #0x18                  	// #24
   1f8a8:	ldr	x3, [x29, #280]
   1f8ac:	ldr	w0, [x2]
   1f8b0:	umaddl	x0, w0, w1, x3
   1f8b4:	ldr	w0, [x0, #8]
   1f8b8:	str	w0, [x2]
   1f8bc:	cmn	w0, #0x1
   1f8c0:	b.ne	1f8c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x888>  // b.any
   1f8c4:	str	w0, [x2, #4]
   1f8c8:	ldr	x1, [x29, #248]
   1f8cc:	ldr	w0, [x1, #2192]
   1f8d0:	add	w0, w0, #0x1
   1f8d4:	str	w0, [x1, #2192]
   1f8d8:	ldr	x0, [x29, #272]
   1f8dc:	ldr	x1, [x29, #232]
   1f8e0:	str	x1, [x29, #256]
   1f8e4:	ldr	w0, [x0, #16]
   1f8e8:	cmn	w0, #0x1
   1f8ec:	b.ne	1f478 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x438>  // b.any
   1f8f0:	ldr	x0, [x29, #272]
   1f8f4:	ldr	w0, [x0, #40]
   1f8f8:	cmn	w0, #0x1
   1f8fc:	b.eq	1f910 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8d0>  // b.none
   1f900:	ldr	x0, [x29, #192]
   1f904:	str	x0, [x29, #256]
   1f908:	b	1f478 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x438>
   1f90c:	nop
   1f910:	str	x28, [x29, #240]
   1f914:	mov	x20, x26
   1f918:	cbz	w25, 1f9e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9a0>
   1f91c:	dsb	st
   1f920:	ldr	x24, [x29, #360]
   1f924:	mov	x22, #0x0                   	// #0
   1f928:	ldr	x0, [x24, #16]
   1f92c:	cbz	x0, 1f938 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8f8>
   1f930:	bl	bc08 <get_sys_cnt_aicpu()>
   1f934:	mov	x22, x0
   1f938:	cmp	w25, #0x0
   1f93c:	b.le	1f9e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9a0>
   1f940:	ldr	x0, [x29, #376]
   1f944:	sub	w19, w25, #0x1
   1f948:	mov	w1, #0x20                  	// #32
   1f94c:	ldr	w21, [x0]
   1f950:	add	x0, x24, #0x20
   1f954:	umaddl	x19, w19, w1, x0
   1f958:	lsl	w0, w21, #4
   1f95c:	mov	x1, #0x3e0                 	// #992
   1f960:	add	x28, x1, w0, sxtw #4
   1f964:	b	1f980 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x940>
   1f968:	ldr	w1, [x24, #8]
   1f96c:	ldr	x0, [x24], #32
   1f970:	add	x0, x0, #0xa0
   1f974:	bl	ad00 <reg_store_release(unsigned int volatile*, unsigned int)>
   1f978:	cmp	x19, x24
   1f97c:	b.eq	1f9e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9a0>  // b.none
   1f980:	ldr	x0, [x24, #16]
   1f984:	cbz	x0, 1f98c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x94c>
   1f988:	str	x22, [x0]
   1f98c:	ldr	w26, [x24, #24]
   1f990:	cmp	w26, #0xf
   1f994:	b.hi	1f968 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x928>  // b.pmore
   1f998:	bl	15e50 <get_platform_phase_base>
   1f99c:	cmp	x0, #0x0
   1f9a0:	ccmp	w21, #0x5, #0x2, ne	// ne = any
   1f9a4:	b.hi	1f968 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x928>  // b.pmore
   1f9a8:	adds	x27, x0, x28
   1f9ac:	b.eq	1f968 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x928>  // b.none
   1f9b0:	sbfiz	x26, x26, #4, #32
   1f9b4:	bl	bc08 <get_sys_cnt_aicpu()>
   1f9b8:	ldr	x1, [x27, x26]
   1f9bc:	cmp	x0, x1
   1f9c0:	b.cs	1f968 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x928>  // b.hs, b.nlast
   1f9c4:	ldr	w1, [x24, #8]
   1f9c8:	str	x0, [x27, x26]
   1f9cc:	ldr	x0, [x24], #32
   1f9d0:	add	x0, x0, #0xa0
   1f9d4:	bl	ad00 <reg_store_release(unsigned int volatile*, unsigned int)>
   1f9d8:	cmp	x19, x24
   1f9dc:	b.ne	1f980 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x940>  // b.any
   1f9e0:	ldr	x0, [x29, #272]
   1f9e4:	cmp	w25, #0x0
   1f9e8:	ldrb	w2, [x29, #335]
   1f9ec:	cset	w1, ne	// ne = any
   1f9f0:	orr	w1, w1, w2
   1f9f4:	strb	w1, [x29, #335]
   1f9f8:	ldr	w0, [x0, #24]
   1f9fc:	cmn	w0, #0x1
   1fa00:	b.eq	21488 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2448>  // b.none
   1fa04:	ldr	x0, [x29, #272]
   1fa08:	ldr	w0, [x0]
   1fa0c:	ldr	x6, [x29, #216]
   1fa10:	ldp	x27, x4, [x29, #384]
   1fa14:	ldp	x5, x3, [x6, #16]
   1fa18:	ldp	x2, x1, [x6, #64]
   1fa1c:	and	x1, x1, x3
   1fa20:	and	x2, x2, x5
   1fa24:	orr	x4, x4, x1
   1fa28:	ldr	x1, [x6, #48]
   1fa2c:	orr	x27, x27, x2
   1fa30:	and	x1, x1, x5
   1fa34:	bic	x27, x1, x27
   1fa38:	ldr	x1, [x6, #56]
   1fa3c:	and	x1, x1, x3
   1fa40:	bic	x24, x1, x4
   1fa44:	orr	x1, x27, x24
   1fa48:	cbz	x1, 21384 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2344>
   1fa4c:	mov	x1, x24
   1fa50:	mov	x24, x27
   1fa54:	mov	x27, x1
   1fa58:	ldr	x1, [x29, #272]
   1fa5c:	str	x1, [x29, #256]
   1fa60:	mov	w21, #0x0                   	// #0
   1fa64:	ldr	x23, [x29, #208]
   1fa68:	cmn	w0, #0x1
   1fa6c:	b.eq	20920 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x18e0>  // b.none
   1fa70:	mov	w1, #0x18                  	// #24
   1fa74:	ldr	x3, [x20, #32]
   1fa78:	mov	w9, #0x2c                  	// #44
   1fa7c:	umull	x0, w0, w1
   1fa80:	ldr	x1, [x20, #8]
   1fa84:	ldr	w2, [x1, #12]
   1fa88:	ldr	x1, [x29, #280]
   1fa8c:	add	x28, x1, x0
   1fa90:	ldr	w0, [x1, x0]
   1fa94:	ldr	w19, [x28, #4]
   1fa98:	ldr	x1, [x20, #64]
   1fa9c:	str	w0, [x29, #288]
   1faa0:	ldr	w0, [x29, #316]
   1faa4:	str	w0, [x29, #296]
   1faa8:	umaddl	x26, w19, w9, x3
   1faac:	mov	w3, w0
   1fab0:	cbz	x1, 1fac4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa84>
   1fab4:	ldr	w0, [x26, #28]
   1fab8:	cmp	w0, #0x1
   1fabc:	mov	w0, w3
   1fac0:	b.eq	20940 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1900>  // b.none
   1fac4:	madd	w19, w19, w2, w0
   1fac8:	ldr	x0, [x20, #56]
   1facc:	mov	x22, x23
   1fad0:	mov	x25, x27
   1fad4:	mov	x23, x28
   1fad8:	add	x19, x0, x19, lsl #4
   1fadc:	ldr	x0, [x28, #16]
   1fae0:	cbz	x0, 208c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1888>
   1fae4:	ldr	w1, [x26, #12]
   1fae8:	rbit	x0, x0
   1faec:	ldr	x2, [x29, #288]
   1faf0:	clz	x0, x0
   1faf4:	ldr	w4, [x26]
   1faf8:	bfxil	x22, x2, #0, #32
   1fafc:	add	w2, w4, w0
   1fb00:	cbnz	w1, 20890 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1850>
   1fb04:	ldr	x0, [x20, #48]
   1fb08:	ldr	w1, [x0, x2, lsl #2]
   1fb0c:	bfi	x22, x1, #32, #32
   1fb10:	mov	x0, x20
   1fb14:	mov	x1, x22
   1fb18:	bl	1ad58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1fb1c:	rbit	x2, x25
   1fb20:	rbit	x1, x24
   1fb24:	clz	x2, x2
   1fb28:	cmp	x24, #0x0
   1fb2c:	clz	x1, x1
   1fb30:	add	w2, w2, #0x40
   1fb34:	csel	w2, w2, w1, eq	// eq = none
   1fb38:	ldr	w6, [x19, #8]
   1fb3c:	ldr	w1, [x23, #12]
   1fb40:	subs	x28, x24, #0x1
   1fb44:	ldr	x10, [x20]
   1fb48:	mov	x3, x0
   1fb4c:	add	w6, w6, w1
   1fb50:	ldr	w1, [x29, #296]
   1fb54:	ldr	x0, [x29, #304]
   1fb58:	sbfiz	x7, x21, #5, #32
   1fb5c:	strb	wzr, [sp]
   1fb60:	sbc	x27, x25, xzr
   1fb64:	add	x7, x0, x7
   1fb68:	mov	w5, #0x0                   	// #0
   1fb6c:	mov	w4, #0x0                   	// #0
   1fb70:	mov	x0, x10
   1fb74:	bl	2acc8 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1fb78:	and	x28, x24, x28
   1fb7c:	ldr	w1, [x23, #12]
   1fb80:	and	x27, x25, x27
   1fb84:	ldr	w2, [x19, #12]
   1fb88:	mov	x24, x28
   1fb8c:	add	w1, w1, #0x1
   1fb90:	str	w1, [x23, #12]
   1fb94:	mov	x25, x27
   1fb98:	add	w21, w21, w0
   1fb9c:	cmp	w1, w2
   1fba0:	b.eq	208b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1870>  // b.none
   1fba4:	ldr	x0, [x23, #16]
   1fba8:	orr	x28, x28, x27
   1fbac:	cbnz	x28, 1fae0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xaa0>
   1fbb0:	str	x22, [x29, #208]
   1fbb4:	cbnz	x0, 1fbec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbac>
   1fbb8:	ldr	x2, [x29, #256]
   1fbbc:	mov	w1, #0x18                  	// #24
   1fbc0:	ldr	x3, [x29, #280]
   1fbc4:	ldr	w0, [x2]
   1fbc8:	umaddl	x0, w0, w1, x3
   1fbcc:	ldr	w0, [x0, #8]
   1fbd0:	str	w0, [x2]
   1fbd4:	cmn	w0, #0x1
   1fbd8:	b.eq	21b88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b48>  // b.none
   1fbdc:	ldr	x1, [x29, #248]
   1fbe0:	ldr	w0, [x1, #2192]
   1fbe4:	add	w0, w0, #0x1
   1fbe8:	str	w0, [x1, #2192]
   1fbec:	cbz	w21, 21384 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2344>
   1fbf0:	dsb	st
   1fbf4:	ldr	x24, [x29, #360]
   1fbf8:	mov	x22, #0x0                   	// #0
   1fbfc:	ldr	x0, [x24, #16]
   1fc00:	cbz	x0, 1fc0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbcc>
   1fc04:	bl	bc08 <get_sys_cnt_aicpu()>
   1fc08:	mov	x22, x0
   1fc0c:	cmp	w21, #0x0
   1fc10:	b.le	1fcb8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc78>
   1fc14:	ldr	x0, [x29, #376]
   1fc18:	sub	w19, w21, #0x1
   1fc1c:	mov	w1, #0x20                  	// #32
   1fc20:	mov	x21, #0x3e0                 	// #992
   1fc24:	ldr	w27, [x0]
   1fc28:	add	x0, x24, #0x20
   1fc2c:	umaddl	x19, w19, w1, x0
   1fc30:	lsl	w0, w27, #4
   1fc34:	add	x21, x21, w0, sxtw #4
   1fc38:	b	1fc58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc18>
   1fc3c:	nop
   1fc40:	ldr	w1, [x24, #8]
   1fc44:	ldr	x0, [x24], #32
   1fc48:	add	x0, x0, #0xa0
   1fc4c:	bl	ad00 <reg_store_release(unsigned int volatile*, unsigned int)>
   1fc50:	cmp	x24, x19
   1fc54:	b.eq	1fcb8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc78>  // b.none
   1fc58:	ldr	x0, [x24, #16]
   1fc5c:	cbz	x0, 1fc64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc24>
   1fc60:	str	x22, [x0]
   1fc64:	ldr	w25, [x24, #24]
   1fc68:	cmp	w25, #0xf
   1fc6c:	b.hi	1fc40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.pmore
   1fc70:	bl	15e50 <get_platform_phase_base>
   1fc74:	cmp	x0, #0x0
   1fc78:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   1fc7c:	b.hi	1fc40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.pmore
   1fc80:	adds	x26, x0, x21
   1fc84:	b.eq	1fc40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.none
   1fc88:	sbfiz	x25, x25, #4, #32
   1fc8c:	bl	bc08 <get_sys_cnt_aicpu()>
   1fc90:	ldr	x1, [x26, x25]
   1fc94:	cmp	x0, x1
   1fc98:	b.cs	1fc40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.hs, b.nlast
   1fc9c:	ldr	w1, [x24, #8]
   1fca0:	str	x0, [x26, x25]
   1fca4:	ldr	x0, [x24], #32
   1fca8:	add	x0, x0, #0xa0
   1fcac:	bl	ad00 <reg_store_release(unsigned int volatile*, unsigned int)>
   1fcb0:	cmp	x24, x19
   1fcb4:	b.ne	1fc58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc18>  // b.any
   1fcb8:	mov	w1, #0x1                   	// #1
   1fcbc:	ldr	x2, [x29, #272]
   1fcc0:	ldrb	w0, [x29, #335]
   1fcc4:	orr	w0, w1, w0
   1fcc8:	strb	w0, [x29, #335]
   1fccc:	ldr	w2, [x2, #32]
   1fcd0:	cmn	w2, #0x1
   1fcd4:	b.eq	213a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2364>  // b.none
   1fcd8:	ldr	x0, [x29, #272]
   1fcdc:	ldr	w0, [x0, #8]
   1fce0:	ldr	x3, [x29, #216]
   1fce4:	ldr	x27, [x3, #32]
   1fce8:	ldr	x4, [x3, #40]
   1fcec:	ldr	x2, [x3, #48]
   1fcf0:	ldr	x1, [x3, #56]
   1fcf4:	and	x2, x2, x27
   1fcf8:	and	x1, x1, x4
   1fcfc:	ldp	x27, x4, [x29, #384]
   1fd00:	bic	x27, x2, x27
   1fd04:	bic	x24, x1, x4
   1fd08:	orr	x1, x27, x24
   1fd0c:	cbz	x1, 21450 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2410>
   1fd10:	cmn	w0, #0x1
   1fd14:	ldr	x0, [x29, #224]
   1fd18:	str	x0, [x29, #256]
   1fd1c:	mov	w21, #0x0                   	// #0
   1fd20:	ldr	x23, [x29, #200]
   1fd24:	b.eq	20cb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c70>  // b.none
   1fd28:	ldr	w0, [x0]
   1fd2c:	mov	w1, #0x18                  	// #24
   1fd30:	ldr	x3, [x20, #32]
   1fd34:	mov	w9, #0x2c                  	// #44
   1fd38:	umull	x0, w0, w1
   1fd3c:	ldr	x1, [x20, #8]
   1fd40:	ldr	w2, [x1, #12]
   1fd44:	ldr	x1, [x29, #280]
   1fd48:	add	x28, x1, x0
   1fd4c:	ldr	w0, [x1, x0]
   1fd50:	ldr	w19, [x28, #4]
   1fd54:	ldr	x1, [x20, #64]
   1fd58:	str	w0, [x29, #288]
   1fd5c:	ldr	w0, [x29, #316]
   1fd60:	str	w0, [x29, #296]
   1fd64:	umaddl	x26, w19, w9, x3
   1fd68:	mov	w3, w0
   1fd6c:	cbz	x1, 1fd80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd40>
   1fd70:	ldr	w0, [x26, #28]
   1fd74:	cmp	w0, #0x1
   1fd78:	mov	w0, w3
   1fd7c:	b.eq	20cd0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c90>  // b.none
   1fd80:	madd	w19, w19, w2, w0
   1fd84:	ldr	x0, [x20, #56]
   1fd88:	mov	x22, x23
   1fd8c:	mov	x25, x24
   1fd90:	mov	x23, x28
   1fd94:	add	x19, x0, x19, lsl #4
   1fd98:	ldr	x0, [x28, #16]
   1fd9c:	cbz	x0, 20c58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c18>
   1fda0:	ldr	w1, [x26, #12]
   1fda4:	rbit	x0, x0
   1fda8:	ldr	x2, [x29, #288]
   1fdac:	clz	x0, x0
   1fdb0:	ldr	w4, [x26]
   1fdb4:	bfxil	x22, x2, #0, #32
   1fdb8:	add	w2, w4, w0
   1fdbc:	cbnz	w1, 20c20 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1be0>
   1fdc0:	ldr	x0, [x20, #48]
   1fdc4:	ldr	w1, [x0, x2, lsl #2]
   1fdc8:	bfi	x22, x1, #32, #32
   1fdcc:	mov	x0, x20
   1fdd0:	mov	x1, x22
   1fdd4:	bl	1ad58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1fdd8:	rbit	x2, x25
   1fddc:	rbit	x1, x27
   1fde0:	clz	x2, x2
   1fde4:	cmp	x27, #0x0
   1fde8:	clz	x1, x1
   1fdec:	add	w2, w2, #0x40
   1fdf0:	csel	w2, w2, w1, eq	// eq = none
   1fdf4:	ldr	w6, [x19, #8]
   1fdf8:	ldr	w1, [x23, #12]
   1fdfc:	subs	x28, x27, #0x1
   1fe00:	ldr	x10, [x20]
   1fe04:	mov	x3, x0
   1fe08:	add	w6, w6, w1
   1fe0c:	ldr	w1, [x29, #296]
   1fe10:	ldr	x0, [x29, #304]
   1fe14:	sbfiz	x7, x21, #5, #32
   1fe18:	strb	wzr, [sp]
   1fe1c:	sbc	x24, x25, xzr
   1fe20:	add	x7, x0, x7
   1fe24:	mov	w5, #0x0                   	// #0
   1fe28:	mov	w4, #0x1                   	// #1
   1fe2c:	mov	x0, x10
   1fe30:	bl	2acc8 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1fe34:	and	x28, x27, x28
   1fe38:	ldr	w1, [x23, #12]
   1fe3c:	and	x24, x25, x24
   1fe40:	ldr	w2, [x19, #12]
   1fe44:	mov	x27, x28
   1fe48:	add	w1, w1, #0x1
   1fe4c:	str	w1, [x23, #12]
   1fe50:	mov	x25, x24
   1fe54:	add	w21, w21, w0
   1fe58:	cmp	w1, w2
   1fe5c:	b.eq	20c40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c00>  // b.none
   1fe60:	ldr	x0, [x23, #16]
   1fe64:	orr	x28, x28, x24
   1fe68:	cbnz	x28, 1fd9c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd5c>
   1fe6c:	str	x22, [x29, #200]
   1fe70:	cbnz	x0, 1fea8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe68>
   1fe74:	ldr	x2, [x29, #256]
   1fe78:	mov	w1, #0x18                  	// #24
   1fe7c:	ldr	x3, [x29, #280]
   1fe80:	ldr	w0, [x2]
   1fe84:	umaddl	x0, w0, w1, x3
   1fe88:	ldr	w0, [x0, #8]
   1fe8c:	str	w0, [x2]
   1fe90:	cmn	w0, #0x1
   1fe94:	b.eq	21ba0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b60>  // b.none
   1fe98:	ldr	x1, [x29, #248]
   1fe9c:	ldr	w0, [x1, #2192]
   1fea0:	add	w0, w0, #0x1
   1fea4:	str	w0, [x1, #2192]
   1fea8:	cbz	w21, 21450 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2410>
   1feac:	dsb	st
   1feb0:	ldr	x24, [x29, #360]
   1feb4:	mov	x22, #0x0                   	// #0
   1feb8:	ldr	x0, [x24, #16]
   1febc:	cbz	x0, 1fec8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe88>
   1fec0:	bl	bc08 <get_sys_cnt_aicpu()>
   1fec4:	mov	x22, x0
   1fec8:	cmp	w21, #0x0
   1fecc:	b.le	1ff70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf30>
   1fed0:	ldr	x0, [x29, #376]
   1fed4:	sub	w19, w21, #0x1
   1fed8:	mov	w1, #0x20                  	// #32
   1fedc:	mov	x21, #0x3e0                 	// #992
   1fee0:	ldr	w27, [x0]
   1fee4:	add	x0, x24, #0x20
   1fee8:	umaddl	x19, w19, w1, x0
   1feec:	lsl	w0, w27, #4
   1fef0:	add	x21, x21, w0, sxtw #4
   1fef4:	b	1ff10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xed0>
   1fef8:	ldr	w1, [x24, #8]
   1fefc:	ldr	x0, [x24], #32
   1ff00:	add	x0, x0, #0xa0
   1ff04:	bl	ad00 <reg_store_release(unsigned int volatile*, unsigned int)>
   1ff08:	cmp	x19, x24
   1ff0c:	b.eq	1ff70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf30>  // b.none
   1ff10:	ldr	x0, [x24, #16]
   1ff14:	cbz	x0, 1ff1c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xedc>
   1ff18:	str	x22, [x0]
   1ff1c:	ldr	w25, [x24, #24]
   1ff20:	cmp	w25, #0xf
   1ff24:	b.hi	1fef8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb8>  // b.pmore
   1ff28:	bl	15e50 <get_platform_phase_base>
   1ff2c:	cmp	x0, #0x0
   1ff30:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   1ff34:	b.hi	1fef8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb8>  // b.pmore
   1ff38:	adds	x26, x0, x21
   1ff3c:	b.eq	1fef8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb8>  // b.none
   1ff40:	sbfiz	x25, x25, #4, #32
   1ff44:	bl	bc08 <get_sys_cnt_aicpu()>
   1ff48:	ldr	x1, [x26, x25]
   1ff4c:	cmp	x0, x1
   1ff50:	b.cs	1fef8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb8>  // b.hs, b.nlast
   1ff54:	ldr	w1, [x24, #8]
   1ff58:	str	x0, [x26, x25]
   1ff5c:	ldr	x0, [x24], #32
   1ff60:	add	x0, x0, #0xa0
   1ff64:	bl	ad00 <reg_store_release(unsigned int volatile*, unsigned int)>
   1ff68:	cmp	x19, x24
   1ff6c:	b.ne	1ff10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xed0>  // b.any
   1ff70:	mov	w1, #0x1                   	// #1
   1ff74:	ldrb	w0, [x29, #335]
   1ff78:	orr	w0, w0, w1
   1ff7c:	ldr	w1, [x29, #128]
   1ff80:	strb	w0, [x29, #335]
   1ff84:	cbz	w1, 20d08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cc8>
   1ff88:	cbnz	w0, 1f154 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>
   1ff8c:	ldr	w1, [x29, #164]
   1ff90:	ldr	w0, [x29, #312]
   1ff94:	cmp	w0, w1
   1ff98:	b.ne	1f154 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>  // b.any
   1ff9c:	ldr	x0, [x20, #8]
   1ffa0:	ldr	w1, [x20, #196]
   1ffa4:	ldr	w0, [x0, #12]
   1ffa8:	cmp	w1, w0
   1ffac:	b.ls	1f154 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>  // b.plast
   1ffb0:	ldr	x1, [x29, #216]
   1ffb4:	ldr	x0, [x1, #16]
   1ffb8:	ldr	x3, [x1, #32]
   1ffbc:	orr	x3, x0, x3
   1ffc0:	mov	x0, x1
   1ffc4:	ldr	x1, [x1, #24]
   1ffc8:	ldr	x2, [x0, #40]
   1ffcc:	orr	x2, x1, x2
   1ffd0:	ldp	x0, x1, [x0, #48]
   1ffd4:	bic	x0, x3, x0
   1ffd8:	bic	x1, x2, x1
   1ffdc:	orr	x0, x0, x1
   1ffe0:	cbnz	x0, 1f154 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>
   1ffe4:	add	x0, x20, #0x180
   1ffe8:	ldar	w0, [x0]
   1ffec:	cbnz	w0, 1f154 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>
   1fff0:	ldr	x1, [x29, #120]
   1fff4:	add	x2, x29, #0x158
   1fff8:	ldr	w3, [x29, #316]
   1fffc:	mov	x0, x20
   20000:	bl	1ae00 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   20004:	ldr	x0, [x20]
   20008:	add	x1, x0, #0x5f, lsl #12
   2000c:	add	x1, x1, #0xdcc
   20010:	ldarb	w1, [x1]
   20014:	tst	w1, #0xff
   20018:	b.eq	1f16c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12c>  // b.none
   2001c:	ldr	w0, [x29, #336]
   20020:	b	21a80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a40>
   20024:	nop
   20028:	udiv	w2, w1, w0
   2002c:	msub	w0, w2, w0, w1
   20030:	ldr	w1, [x20, #8]
   20034:	mul	w0, w0, w1
   20038:	ldr	w1, [x20, #4]
   2003c:	madd	w0, w2, w1, w0
   20040:	add	w0, w0, w3
   20044:	b	1f518 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4d8>
   20048:	cbnz	w9, 202f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12b0>
   2004c:	cbz	w8, 20140 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1100>
   20050:	ldr	x2, [x29, #152]
   20054:	mov	x19, #0x0                   	// #0
   20058:	mov	x21, #0x0                   	// #0
   2005c:	mov	x15, #0x1                   	// #1
   20060:	ldr	x17, [x2, #4736]
   20064:	ldr	x16, [x2, #4744]
   20068:	rbit	x2, x1
   2006c:	rbit	x3, x0
   20070:	clz	x2, x2
   20074:	cmp	x0, #0x0
   20078:	clz	x3, x3
   2007c:	add	w2, w2, #0x40
   20080:	csel	w2, w2, w3, eq	// eq = none
   20084:	subs	x3, x0, #0x1
   20088:	sub	w6, w2, #0x40
   2008c:	sbc	x5, x1, xzr
   20090:	cmp	w6, #0x0
   20094:	lsl	x2, x15, x2
   20098:	lsl	x4, x15, x6
   2009c:	csel	x4, x4, xzr, ge	// ge = tcont
   200a0:	fmov	d0, x4
   200a4:	csel	x2, xzr, x2, ge	// ge = tcont
   200a8:	and	x3, x0, x3
   200ac:	and	x5, x1, x5
   200b0:	cnt	v1.8b, v0.8b
   200b4:	fmov	d0, x2
   200b8:	and	x6, x2, x17
   200bc:	and	x7, x4, x16
   200c0:	mov	x0, x3
   200c4:	cnt	v0.8b, v0.8b
   200c8:	mov	x1, x5
   200cc:	orr	x6, x6, x7
   200d0:	cbnz	x6, 20130 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10f0>
   200d4:	ldp	x6, x7, [x27, #48]
   200d8:	addv	b2, v0.8b
   200dc:	addv	b3, v1.8b
   200e0:	and	x7, x7, x4
   200e4:	fmov	d0, x7
   200e8:	and	x6, x6, x2
   200ec:	cnt	v1.8b, v0.8b
   200f0:	fmov	d0, x6
   200f4:	umov	w7, v2.b[0]
   200f8:	cnt	v0.8b, v0.8b
   200fc:	umov	w6, v3.b[0]
   20100:	addv	b1, v1.8b
   20104:	addv	b0, v0.8b
   20108:	and	x6, x6, #0xff
   2010c:	add	w7, w6, w7, uxtb
   20110:	umov	w11, v1.b[0]
   20114:	umov	w6, v0.b[0]
   20118:	and	x11, x11, #0xff
   2011c:	add	w6, w11, w6, uxtb
   20120:	cmp	w7, w6
   20124:	b.ne	20130 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10f0>  // b.any
   20128:	orr	x19, x19, x2
   2012c:	orr	x21, x21, x4
   20130:	orr	x3, x3, x5
   20134:	cbnz	x3, 20068 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1028>
   20138:	b	1f688 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   2013c:	nop
   20140:	subs	x2, x0, #0x1
   20144:	and	x0, x0, x2
   20148:	sbc	x2, x1, xzr
   2014c:	and	x1, x1, x2
   20150:	orr	x2, x0, x1
   20154:	cbnz	x2, 20140 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1100>
   20158:	ldr	x0, [x23, #16]
   2015c:	cbz	x0, 1f8a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x860>
   20160:	b	1f910 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8d0>
   20164:	nop
   20168:	mov	x28, x23
   2016c:	ldr	x27, [x29, #240]
   20170:	b	1f8a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x860>
   20174:	nop
   20178:	ldrb	w5, [x20, #33]
   2017c:	mov	w6, w1
   20180:	mov	w1, w6
   20184:	cbnz	w5, 1f4d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x498>
   20188:	ldr	x1, [x29, #296]
   2018c:	ubfiz	x1, x1, #5, #32
   20190:	add	x3, x3, x1
   20194:	ldr	w1, [x3, #20]
   20198:	add	w3, w6, w4
   2019c:	cmp	w6, w1
   201a0:	sub	w3, w3, w1
   201a4:	sub	w1, w6, w1
   201a8:	csel	w1, w1, w3, cs	// cs = hs, nlast
   201ac:	b	1f4d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x498>
   201b0:	cbnz	w9, 204a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1468>
   201b4:	cbnz	w8, 20ac8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a88>
   201b8:	mov	x1, x19
   201bc:	mov	x2, x21
   201c0:	subs	x3, x1, #0x1
   201c4:	and	x1, x1, x3
   201c8:	sbc	x3, x2, xzr
   201cc:	and	x2, x2, x3
   201d0:	orr	x3, x1, x2
   201d4:	cbnz	x3, 201c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1180>
   201d8:	b	1f768 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   201dc:	nop
   201e0:	cbnz	w8, 20788 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1748>
   201e4:	mov	x19, #0x0                   	// #0
   201e8:	mov	x21, #0x0                   	// #0
   201ec:	mov	x15, #0x1                   	// #1
   201f0:	rbit	x2, x1
   201f4:	rbit	x3, x0
   201f8:	clz	x2, x2
   201fc:	cmp	x0, #0x0
   20200:	clz	x3, x3
   20204:	add	w2, w2, #0x40
   20208:	csel	w2, w2, w3, eq	// eq = none
   2020c:	subs	x4, x0, #0x1
   20210:	sub	w6, w2, #0x3e
   20214:	sbc	x5, x1, xzr
   20218:	add	w3, w2, #0x2
   2021c:	cmp	w6, #0x0
   20220:	lsl	x11, x15, x6
   20224:	csel	x11, x11, xzr, ge	// ge = tcont
   20228:	fmov	d0, x11
   2022c:	and	x4, x0, x4
   20230:	and	x5, x1, x5
   20234:	lsl	x3, x15, x3
   20238:	csel	x3, xzr, x3, ge	// ge = tcont
   2023c:	cnt	v1.8b, v0.8b
   20240:	mov	x0, x4
   20244:	mov	x1, x5
   20248:	orr	x6, x3, x11
   2024c:	cbz	x6, 202e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12a0>
   20250:	ldp	x6, x7, [x27, #64]
   20254:	fmov	d0, x3
   20258:	addv	b1, v1.8b
   2025c:	and	x6, x6, x3
   20260:	and	x7, x7, x11
   20264:	cnt	v0.8b, v0.8b
   20268:	orr	x6, x6, x7
   2026c:	cbnz	x6, 202e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12a0>
   20270:	ldp	x6, x7, [x27, #48]
   20274:	addv	b2, v0.8b
   20278:	and	x11, x7, x11
   2027c:	fmov	d0, x11
   20280:	and	x6, x6, x3
   20284:	umov	w3, v1.b[0]
   20288:	cnt	v1.8b, v0.8b
   2028c:	fmov	d0, x6
   20290:	umov	w6, v2.b[0]
   20294:	cnt	v0.8b, v0.8b
   20298:	and	x3, x3, #0xff
   2029c:	addv	b1, v1.8b
   202a0:	add	w3, w3, w6, uxtb
   202a4:	addv	b0, v0.8b
   202a8:	umov	w7, v1.b[0]
   202ac:	umov	w6, v0.b[0]
   202b0:	and	x7, x7, #0xff
   202b4:	add	w6, w7, w6, uxtb
   202b8:	cmp	w3, w6
   202bc:	b.ne	202e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12a0>  // b.any
   202c0:	sub	w6, w2, #0x40
   202c4:	lsl	x2, x15, x2
   202c8:	cmp	w6, #0x0
   202cc:	lsl	x3, x15, x6
   202d0:	csel	x2, xzr, x2, ge	// ge = tcont
   202d4:	csel	x3, x3, xzr, ge	// ge = tcont
   202d8:	orr	x19, x19, x2
   202dc:	orr	x21, x21, x3
   202e0:	orr	x4, x4, x5
   202e4:	cbnz	x4, 201f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11b0>
   202e8:	b	1f688 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   202ec:	nop
   202f0:	cbnz	w8, 20550 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1510>
   202f4:	mov	x19, #0x0                   	// #0
   202f8:	mov	x21, #0x0                   	// #0
   202fc:	mov	x15, #0x1                   	// #1
   20300:	rbit	x2, x1
   20304:	rbit	x3, x0
   20308:	clz	x2, x2
   2030c:	cmp	x0, #0x0
   20310:	clz	x3, x3
   20314:	add	w2, w2, #0x40
   20318:	csel	w2, w2, w3, eq	// eq = none
   2031c:	subs	x4, x0, #0x1
   20320:	sub	w6, w2, #0x3f
   20324:	sbc	x5, x1, xzr
   20328:	add	w3, w2, #0x1
   2032c:	cmp	w6, #0x0
   20330:	lsl	x11, x15, x6
   20334:	csel	x11, x11, xzr, ge	// ge = tcont
   20338:	fmov	d0, x11
   2033c:	and	x4, x0, x4
   20340:	and	x5, x1, x5
   20344:	lsl	x3, x15, x3
   20348:	csel	x3, xzr, x3, ge	// ge = tcont
   2034c:	cnt	v1.8b, v0.8b
   20350:	mov	x0, x4
   20354:	mov	x1, x5
   20358:	orr	x6, x3, x11
   2035c:	cbz	x6, 203f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13b0>
   20360:	ldp	x6, x7, [x27, #64]
   20364:	fmov	d0, x3
   20368:	addv	b1, v1.8b
   2036c:	and	x6, x6, x3
   20370:	and	x7, x7, x11
   20374:	cnt	v0.8b, v0.8b
   20378:	orr	x6, x6, x7
   2037c:	cbnz	x6, 203f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13b0>
   20380:	ldp	x6, x7, [x27, #48]
   20384:	addv	b2, v0.8b
   20388:	and	x11, x7, x11
   2038c:	fmov	d0, x11
   20390:	and	x6, x6, x3
   20394:	umov	w3, v1.b[0]
   20398:	cnt	v1.8b, v0.8b
   2039c:	fmov	d0, x6
   203a0:	umov	w6, v2.b[0]
   203a4:	cnt	v0.8b, v0.8b
   203a8:	and	x3, x3, #0xff
   203ac:	addv	b1, v1.8b
   203b0:	add	w3, w3, w6, uxtb
   203b4:	addv	b0, v0.8b
   203b8:	umov	w7, v1.b[0]
   203bc:	umov	w6, v0.b[0]
   203c0:	and	x7, x7, #0xff
   203c4:	add	w6, w7, w6, uxtb
   203c8:	cmp	w3, w6
   203cc:	b.ne	203f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13b0>  // b.any
   203d0:	sub	w6, w2, #0x40
   203d4:	lsl	x2, x15, x2
   203d8:	cmp	w6, #0x0
   203dc:	lsl	x3, x15, x6
   203e0:	csel	x2, xzr, x2, ge	// ge = tcont
   203e4:	csel	x3, x3, xzr, ge	// ge = tcont
   203e8:	orr	x19, x19, x2
   203ec:	orr	x21, x21, x3
   203f0:	orr	x4, x4, x5
   203f4:	cbnz	x4, 20300 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12c0>
   203f8:	b	1f688 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   203fc:	nop
   20400:	cbnz	w8, 20a20 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19e0>
   20404:	mov	x6, x19
   20408:	mov	x14, x21
   2040c:	mov	x7, #0x1                   	// #1
   20410:	rbit	x2, x14
   20414:	rbit	x1, x6
   20418:	clz	x2, x2
   2041c:	cmp	x6, #0x0
   20420:	clz	x1, x1
   20424:	add	w2, w2, #0x40
   20428:	csel	w2, w2, w1, eq	// eq = none
   2042c:	subs	x3, x6, #0x1
   20430:	sub	w9, w2, #0x3e
   20434:	add	w1, w2, #0x2
   20438:	sbc	x5, x14, xzr
   2043c:	cmp	w9, #0x0
   20440:	sub	w8, w2, #0x40
   20444:	lsl	x4, x7, x9
   20448:	lsl	x1, x7, x1
   2044c:	csel	x4, x4, xzr, ge	// ge = tcont
   20450:	csel	x1, xzr, x1, ge	// ge = tcont
   20454:	and	x3, x6, x3
   20458:	cmp	w8, #0x0
   2045c:	and	x5, x14, x5
   20460:	and	x1, x1, x12
   20464:	and	x4, x4, x13
   20468:	lsl	x10, x7, x8
   2046c:	mov	x6, x3
   20470:	lsl	x2, x7, x2
   20474:	csel	x10, x10, xzr, ge	// ge = tcont
   20478:	csel	x2, xzr, x2, ge	// ge = tcont
   2047c:	mov	x14, x5
   20480:	orr	x1, x1, x4
   20484:	cbz	x1, 20490 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1450>
   20488:	bic	x19, x19, x2
   2048c:	bic	x21, x21, x10
   20490:	orr	x3, x3, x5
   20494:	cbnz	x3, 20410 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13d0>
   20498:	orr	x1, x19, x21
   2049c:	cbnz	x1, 1f768 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   204a0:	b	1f89c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   204a4:	nop
   204a8:	cbnz	w8, 20978 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1938>
   204ac:	mov	x6, x19
   204b0:	mov	x14, x21
   204b4:	mov	x7, #0x1                   	// #1
   204b8:	rbit	x2, x14
   204bc:	rbit	x1, x6
   204c0:	clz	x2, x2
   204c4:	cmp	x6, #0x0
   204c8:	clz	x1, x1
   204cc:	add	w2, w2, #0x40
   204d0:	csel	w2, w2, w1, eq	// eq = none
   204d4:	subs	x3, x6, #0x1
   204d8:	sub	w9, w2, #0x3f
   204dc:	add	w1, w2, #0x1
   204e0:	sbc	x5, x14, xzr
   204e4:	cmp	w9, #0x0
   204e8:	sub	w8, w2, #0x40
   204ec:	lsl	x4, x7, x9
   204f0:	lsl	x1, x7, x1
   204f4:	csel	x4, x4, xzr, ge	// ge = tcont
   204f8:	csel	x1, xzr, x1, ge	// ge = tcont
   204fc:	and	x3, x6, x3
   20500:	cmp	w8, #0x0
   20504:	and	x5, x14, x5
   20508:	and	x1, x1, x12
   2050c:	and	x4, x4, x13
   20510:	lsl	x10, x7, x8
   20514:	mov	x6, x3
   20518:	lsl	x2, x7, x2
   2051c:	csel	x10, x10, xzr, ge	// ge = tcont
   20520:	csel	x2, xzr, x2, ge	// ge = tcont
   20524:	mov	x14, x5
   20528:	orr	x1, x1, x4
   2052c:	cbz	x1, 20538 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14f8>
   20530:	bic	x19, x19, x2
   20534:	bic	x21, x21, x10
   20538:	orr	x3, x3, x5
   2053c:	cbnz	x3, 204b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1478>
   20540:	orr	x1, x19, x21
   20544:	cbnz	x1, 1f768 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   20548:	b	1f89c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   2054c:	nop
   20550:	ldp	x30, x18, [x27, #64]
   20554:	mov	x19, #0x0                   	// #0
   20558:	mov	x21, #0x0                   	// #0
   2055c:	mov	x16, #0x1                   	// #1
   20560:	rbit	x2, x1
   20564:	rbit	x3, x0
   20568:	clz	x2, x2
   2056c:	cmp	x0, #0x0
   20570:	clz	x3, x3
   20574:	add	w2, w2, #0x40
   20578:	csel	w2, w2, w3, eq	// eq = none
   2057c:	subs	x7, x0, #0x1
   20580:	sub	w3, w2, #0x40
   20584:	sbc	x4, x1, xzr
   20588:	sub	w11, w2, #0x3f
   2058c:	cmp	w3, #0x0
   20590:	lsl	x5, x16, x3
   20594:	csel	x5, x5, xzr, ge	// ge = tcont
   20598:	lsl	x6, x16, x2
   2059c:	csel	x6, xzr, x6, ge	// ge = tcont
   205a0:	cmp	w11, #0x0
   205a4:	lsl	x3, x16, x11
   205a8:	add	w2, w2, #0x1
   205ac:	csel	x3, x3, xzr, ge	// ge = tcont
   205b0:	orr	x3, x3, x5
   205b4:	fmov	d0, x3
   205b8:	lsl	x2, x16, x2
   205bc:	csel	x2, xzr, x2, ge	// ge = tcont
   205c0:	orr	x2, x2, x6
   205c4:	cnt	v1.8b, v0.8b
   205c8:	fmov	d0, x2
   205cc:	and	x11, x1, x4
   205d0:	and	x7, x0, x7
   205d4:	and	x4, x30, x2
   205d8:	and	x14, x18, x3
   205dc:	cnt	v0.8b, v0.8b
   205e0:	mov	x0, x7
   205e4:	mov	x1, x11
   205e8:	orr	x4, x4, x14
   205ec:	cbnz	x4, 2064c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x160c>
   205f0:	ldp	x4, x14, [x27, #48]
   205f4:	addv	b2, v0.8b
   205f8:	addv	b3, v1.8b
   205fc:	and	x3, x14, x3
   20600:	fmov	d0, x3
   20604:	and	x2, x4, x2
   20608:	cnt	v1.8b, v0.8b
   2060c:	fmov	d0, x2
   20610:	umov	w3, v2.b[0]
   20614:	cnt	v0.8b, v0.8b
   20618:	umov	w2, v3.b[0]
   2061c:	addv	b1, v1.8b
   20620:	addv	b0, v0.8b
   20624:	and	x2, x2, #0xff
   20628:	add	w3, w2, w3, uxtb
   2062c:	umov	w4, v1.b[0]
   20630:	umov	w2, v0.b[0]
   20634:	and	x4, x4, #0xff
   20638:	add	w2, w4, w2, uxtb
   2063c:	cmp	w3, w2
   20640:	b.ne	2064c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x160c>  // b.any
   20644:	orr	x19, x19, x6
   20648:	orr	x21, x21, x5
   2064c:	orr	x2, x7, x11
   20650:	cbnz	x2, 20560 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1520>
   20654:	b	1f688 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   20658:	ldp	x30, x18, [x27, #64]
   2065c:	mov	x19, #0x0                   	// #0
   20660:	mov	x21, #0x0                   	// #0
   20664:	mov	x14, #0x1                   	// #1
   20668:	rbit	x2, x1
   2066c:	rbit	x3, x0
   20670:	clz	x2, x2
   20674:	cmp	x0, #0x0
   20678:	clz	x3, x3
   2067c:	add	w2, w2, #0x40
   20680:	csel	w2, w2, w3, eq	// eq = none
   20684:	subs	x11, x0, #0x1
   20688:	sub	w3, w2, #0x40
   2068c:	sbc	x5, x1, xzr
   20690:	sub	w15, w2, #0x3e
   20694:	cmp	w3, #0x0
   20698:	lsl	x6, x14, x3
   2069c:	add	w3, w2, #0x2
   206a0:	sub	w16, w2, #0x3f
   206a4:	csel	x6, x6, xzr, ge	// ge = tcont
   206a8:	lsl	x7, x14, x2
   206ac:	csel	x7, xzr, x7, ge	// ge = tcont
   206b0:	cmp	w15, #0x0
   206b4:	lsl	x4, x14, x15
   206b8:	lsl	x3, x14, x3
   206bc:	csel	x4, x4, xzr, ge	// ge = tcont
   206c0:	csel	x3, xzr, x3, ge	// ge = tcont
   206c4:	cmp	w16, #0x0
   206c8:	add	w2, w2, #0x1
   206cc:	lsl	x15, x14, x16
   206d0:	csel	x15, x15, xzr, ge	// ge = tcont
   206d4:	and	x11, x0, x11
   206d8:	orr	x4, x4, x15
   206dc:	lsl	x2, x14, x2
   206e0:	orr	x4, x4, x6
   206e4:	csel	x2, xzr, x2, ge	// ge = tcont
   206e8:	fmov	d0, x4
   206ec:	orr	x2, x3, x2
   206f0:	orr	x2, x2, x7
   206f4:	and	x3, x1, x5
   206f8:	cnt	v1.8b, v0.8b
   206fc:	fmov	d0, x2
   20700:	and	x5, x30, x2
   20704:	and	x15, x18, x4
   20708:	cnt	v0.8b, v0.8b
   2070c:	mov	x0, x11
   20710:	mov	x1, x3
   20714:	orr	x5, x5, x15
   20718:	cbnz	x5, 20778 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1738>
   2071c:	ldp	x5, x15, [x27, #48]
   20720:	addv	b2, v0.8b
   20724:	addv	b3, v1.8b
   20728:	and	x4, x15, x4
   2072c:	fmov	d0, x4
   20730:	and	x2, x5, x2
   20734:	cnt	v1.8b, v0.8b
   20738:	fmov	d0, x2
   2073c:	umov	w2, v2.b[0]
   20740:	cnt	v0.8b, v0.8b
   20744:	umov	w4, v3.b[0]
   20748:	addv	b1, v1.8b
   2074c:	addv	b0, v0.8b
   20750:	and	x4, x4, #0xff
   20754:	add	w2, w4, w2, uxtb
   20758:	umov	w5, v1.b[0]
   2075c:	umov	w4, v0.b[0]
   20760:	and	x5, x5, #0xff
   20764:	add	w4, w5, w4, uxtb
   20768:	cmp	w4, w2
   2076c:	b.ne	20778 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1738>  // b.any
   20770:	orr	x19, x19, x7
   20774:	orr	x21, x21, x6
   20778:	orr	x11, x11, x3
   2077c:	cbnz	x11, 20668 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1628>
   20780:	b	1f688 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   20784:	nop
   20788:	ldp	x30, x18, [x27, #64]
   2078c:	mov	x19, #0x0                   	// #0
   20790:	mov	x21, #0x0                   	// #0
   20794:	mov	x16, #0x1                   	// #1
   20798:	rbit	x2, x1
   2079c:	rbit	x3, x0
   207a0:	clz	x2, x2
   207a4:	cmp	x0, #0x0
   207a8:	clz	x3, x3
   207ac:	add	w2, w2, #0x40
   207b0:	csel	w2, w2, w3, eq	// eq = none
   207b4:	subs	x7, x0, #0x1
   207b8:	sub	w3, w2, #0x40
   207bc:	sbc	x4, x1, xzr
   207c0:	sub	w11, w2, #0x3e
   207c4:	cmp	w3, #0x0
   207c8:	lsl	x5, x16, x3
   207cc:	csel	x5, x5, xzr, ge	// ge = tcont
   207d0:	lsl	x6, x16, x2
   207d4:	csel	x6, xzr, x6, ge	// ge = tcont
   207d8:	cmp	w11, #0x0
   207dc:	lsl	x3, x16, x11
   207e0:	add	w2, w2, #0x2
   207e4:	csel	x3, x3, xzr, ge	// ge = tcont
   207e8:	orr	x3, x3, x5
   207ec:	fmov	d0, x3
   207f0:	lsl	x2, x16, x2
   207f4:	csel	x2, xzr, x2, ge	// ge = tcont
   207f8:	orr	x2, x2, x6
   207fc:	cnt	v1.8b, v0.8b
   20800:	fmov	d0, x2
   20804:	and	x11, x1, x4
   20808:	and	x7, x0, x7
   2080c:	and	x4, x30, x2
   20810:	and	x14, x18, x3
   20814:	cnt	v0.8b, v0.8b
   20818:	mov	x0, x7
   2081c:	mov	x1, x11
   20820:	orr	x4, x4, x14
   20824:	cbnz	x4, 20884 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1844>
   20828:	ldp	x4, x14, [x27, #48]
   2082c:	addv	b2, v0.8b
   20830:	addv	b3, v1.8b
   20834:	and	x3, x14, x3
   20838:	fmov	d0, x3
   2083c:	and	x2, x4, x2
   20840:	cnt	v1.8b, v0.8b
   20844:	fmov	d0, x2
   20848:	umov	w3, v2.b[0]
   2084c:	cnt	v0.8b, v0.8b
   20850:	umov	w2, v3.b[0]
   20854:	addv	b1, v1.8b
   20858:	addv	b0, v0.8b
   2085c:	and	x2, x2, #0xff
   20860:	add	w3, w2, w3, uxtb
   20864:	umov	w4, v1.b[0]
   20868:	umov	w2, v0.b[0]
   2086c:	and	x4, x4, #0xff
   20870:	add	w2, w4, w2, uxtb
   20874:	cmp	w3, w2
   20878:	b.ne	20884 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1844>  // b.any
   2087c:	orr	x19, x19, x6
   20880:	orr	x21, x21, x5
   20884:	orr	x2, x7, x11
   20888:	cbnz	x2, 20798 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1758>
   2088c:	b	1f688 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   20890:	udiv	w2, w0, w1
   20894:	ldp	w5, w6, [x26, #4]
   20898:	msub	w0, w2, w1, w0
   2089c:	mul	w0, w0, w6
   208a0:	madd	w0, w2, w5, w0
   208a4:	add	w1, w0, w4
   208a8:	b	1fb0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xacc>
   208ac:	nop
   208b0:	ldr	x1, [x23, #16]
   208b4:	str	wzr, [x23, #12]
   208b8:	sub	x0, x1, #0x1
   208bc:	and	x0, x0, x1
   208c0:	str	x0, [x23, #16]
   208c4:	b	1fba8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xb68>
   208c8:	ldr	x2, [x29, #256]
   208cc:	mov	w1, #0x18                  	// #24
   208d0:	ldr	x3, [x29, #280]
   208d4:	mov	x23, x22
   208d8:	mov	x27, x25
   208dc:	ldr	w0, [x2]
   208e0:	umaddl	x0, w0, w1, x3
   208e4:	ldr	w0, [x0, #8]
   208e8:	str	w0, [x2]
   208ec:	cmn	w0, #0x1
   208f0:	b.ne	208f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x18b8>  // b.any
   208f4:	str	w0, [x2, #4]
   208f8:	ldr	x1, [x29, #248]
   208fc:	ldr	w0, [x1, #2192]
   20900:	add	w0, w0, #0x1
   20904:	str	w0, [x1, #2192]
   20908:	ldr	x0, [x29, #272]
   2090c:	ldr	x1, [x29, #272]
   20910:	str	x1, [x29, #256]
   20914:	ldr	w0, [x0]
   20918:	cmn	w0, #0x1
   2091c:	b.ne	1fa70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa30>  // b.any
   20920:	ldr	w0, [x1, #24]
   20924:	cmn	w0, #0x1
   20928:	b.eq	21b80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b40>  // b.none
   2092c:	ldr	x1, [x29, #176]
   20930:	str	x1, [x29, #256]
   20934:	ldr	w0, [x1]
   20938:	b	1fa70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa30>
   2093c:	nop
   20940:	ldrb	w3, [x26, #33]
   20944:	mov	w4, w0
   20948:	mov	w0, w4
   2094c:	cbnz	w3, 1fac4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa84>
   20950:	ldr	x0, [x29, #288]
   20954:	ubfiz	x0, x0, #5, #32
   20958:	add	x1, x1, x0
   2095c:	ldr	w0, [x1, #20]
   20960:	add	w1, w4, w2
   20964:	cmp	w4, w0
   20968:	sub	w1, w1, w0
   2096c:	sub	w0, w4, w0
   20970:	csel	w0, w0, w1, cs	// cs = hs, nlast
   20974:	b	1fac4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa84>
   20978:	mov	x4, x19
   2097c:	mov	x7, x21
   20980:	mov	x6, #0x1                   	// #1
   20984:	rbit	x1, x7
   20988:	rbit	x2, x4
   2098c:	clz	x1, x1
   20990:	cmp	x4, #0x0
   20994:	clz	x2, x2
   20998:	add	w1, w1, #0x40
   2099c:	csel	w1, w1, w2, eq	// eq = none
   209a0:	subs	x3, x4, #0x1
   209a4:	sub	w2, w1, #0x40
   209a8:	sbc	x5, x7, xzr
   209ac:	sub	w10, w1, #0x3f
   209b0:	cmp	w2, #0x0
   209b4:	lsl	x9, x6, x1
   209b8:	add	w1, w1, #0x1
   209bc:	lsl	x8, x6, x2
   209c0:	csel	x9, xzr, x9, ge	// ge = tcont
   209c4:	csel	x8, x8, xzr, ge	// ge = tcont
   209c8:	cmp	w10, #0x0
   209cc:	lsl	x2, x6, x10
   209d0:	csel	x2, x2, xzr, ge	// ge = tcont
   209d4:	lsl	x1, x6, x1
   209d8:	csel	x1, xzr, x1, ge	// ge = tcont
   209dc:	orr	x1, x1, x9
   209e0:	orr	x2, x2, x8
   209e4:	and	x3, x4, x3
   209e8:	and	x5, x7, x5
   209ec:	and	x1, x1, x12
   209f0:	and	x2, x2, x13
   209f4:	mov	x4, x3
   209f8:	mov	x7, x5
   209fc:	orr	x1, x1, x2
   20a00:	cbz	x1, 20a0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19cc>
   20a04:	bic	x19, x19, x9
   20a08:	bic	x21, x21, x8
   20a0c:	orr	x3, x3, x5
   20a10:	cbnz	x3, 20984 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1944>
   20a14:	orr	x1, x19, x21
   20a18:	cbnz	x1, 1f768 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   20a1c:	b	1f89c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   20a20:	mov	x4, x19
   20a24:	mov	x7, x21
   20a28:	mov	x6, #0x1                   	// #1
   20a2c:	rbit	x1, x7
   20a30:	rbit	x2, x4
   20a34:	clz	x1, x1
   20a38:	cmp	x4, #0x0
   20a3c:	clz	x2, x2
   20a40:	add	w1, w1, #0x40
   20a44:	csel	w1, w1, w2, eq	// eq = none
   20a48:	subs	x3, x4, #0x1
   20a4c:	sub	w2, w1, #0x40
   20a50:	sbc	x5, x7, xzr
   20a54:	sub	w10, w1, #0x3e
   20a58:	cmp	w2, #0x0
   20a5c:	lsl	x9, x6, x1
   20a60:	add	w1, w1, #0x2
   20a64:	lsl	x8, x6, x2
   20a68:	csel	x9, xzr, x9, ge	// ge = tcont
   20a6c:	csel	x8, x8, xzr, ge	// ge = tcont
   20a70:	cmp	w10, #0x0
   20a74:	lsl	x2, x6, x10
   20a78:	csel	x2, x2, xzr, ge	// ge = tcont
   20a7c:	lsl	x1, x6, x1
   20a80:	csel	x1, xzr, x1, ge	// ge = tcont
   20a84:	orr	x1, x1, x9
   20a88:	orr	x2, x2, x8
   20a8c:	and	x3, x4, x3
   20a90:	and	x5, x7, x5
   20a94:	and	x1, x1, x12
   20a98:	and	x2, x2, x13
   20a9c:	mov	x4, x3
   20aa0:	mov	x7, x5
   20aa4:	orr	x1, x1, x2
   20aa8:	cbz	x1, 20ab4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a74>
   20aac:	bic	x19, x19, x9
   20ab0:	bic	x21, x21, x8
   20ab4:	orr	x3, x3, x5
   20ab8:	cbnz	x3, 20a2c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19ec>
   20abc:	orr	x1, x19, x21
   20ac0:	cbnz	x1, 1f768 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   20ac4:	b	1f89c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   20ac8:	mov	x3, x19
   20acc:	mov	x5, x21
   20ad0:	mov	x6, #0x1                   	// #1
   20ad4:	rbit	x1, x5
   20ad8:	rbit	x2, x3
   20adc:	clz	x1, x1
   20ae0:	cmp	x3, #0x0
   20ae4:	clz	x2, x2
   20ae8:	add	w1, w1, #0x40
   20aec:	csel	w1, w1, w2, eq	// eq = none
   20af0:	subs	x2, x3, #0x1
   20af4:	sub	w8, w1, #0x40
   20af8:	sbc	x4, x5, xzr
   20afc:	cmp	w8, #0x0
   20b00:	lsl	x1, x6, x1
   20b04:	lsl	x7, x6, x8
   20b08:	csel	x1, xzr, x1, ge	// ge = tcont
   20b0c:	csel	x7, x7, xzr, ge	// ge = tcont
   20b10:	and	x2, x3, x2
   20b14:	and	x4, x5, x4
   20b18:	and	x8, x1, x12
   20b1c:	and	x9, x7, x13
   20b20:	mov	x3, x2
   20b24:	mov	x5, x4
   20b28:	orr	x8, x8, x9
   20b2c:	cbz	x8, 20b38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1af8>
   20b30:	bic	x19, x19, x1
   20b34:	bic	x21, x21, x7
   20b38:	orr	x2, x2, x4
   20b3c:	cbnz	x2, 20ad4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a94>
   20b40:	orr	x1, x19, x21
   20b44:	cbnz	x1, 1f768 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   20b48:	b	1f89c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   20b4c:	nop
   20b50:	mov	x7, x19
   20b54:	mov	x17, x21
   20b58:	mov	x14, #0x1                   	// #1
   20b5c:	rbit	x1, x17
   20b60:	rbit	x2, x7
   20b64:	clz	x1, x1
   20b68:	cmp	x7, #0x0
   20b6c:	clz	x2, x2
   20b70:	add	w1, w1, #0x40
   20b74:	csel	w1, w1, w2, eq	// eq = none
   20b78:	subs	x8, x7, #0x1
   20b7c:	sub	w2, w1, #0x40
   20b80:	sub	w9, w1, #0x3e
   20b84:	sbc	x6, x17, xzr
   20b88:	cmp	w2, #0x0
   20b8c:	lsl	x4, x14, x2
   20b90:	add	w2, w1, #0x2
   20b94:	sub	w10, w1, #0x3f
   20b98:	csel	x4, x4, xzr, ge	// ge = tcont
   20b9c:	lsl	x5, x14, x1
   20ba0:	add	w1, w1, #0x1
   20ba4:	csel	x5, xzr, x5, ge	// ge = tcont
   20ba8:	cmp	w9, #0x0
   20bac:	lsl	x3, x14, x9
   20bb0:	csel	x3, x3, xzr, ge	// ge = tcont
   20bb4:	lsl	x2, x14, x2
   20bb8:	csel	x2, xzr, x2, ge	// ge = tcont
   20bbc:	cmp	w10, #0x0
   20bc0:	lsl	x9, x14, x10
   20bc4:	lsl	x1, x14, x1
   20bc8:	csel	x9, x9, xzr, ge	// ge = tcont
   20bcc:	csel	x1, xzr, x1, ge	// ge = tcont
   20bd0:	and	x6, x17, x6
   20bd4:	orr	x1, x2, x1
   20bd8:	orr	x2, x3, x9
   20bdc:	orr	x1, x1, x5
   20be0:	orr	x2, x2, x4
   20be4:	and	x3, x7, x8
   20be8:	and	x1, x1, x12
   20bec:	and	x2, x2, x13
   20bf0:	mov	x7, x3
   20bf4:	mov	x17, x6
   20bf8:	orr	x1, x1, x2
   20bfc:	cbz	x1, 20c08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1bc8>
   20c00:	bic	x19, x19, x5
   20c04:	bic	x21, x21, x4
   20c08:	orr	x3, x3, x6
   20c0c:	cbnz	x3, 20b5c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b1c>
   20c10:	orr	x1, x19, x21
   20c14:	cbnz	x1, 1f768 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   20c18:	b	1f89c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   20c1c:	nop
   20c20:	udiv	w2, w0, w1
   20c24:	ldp	w5, w6, [x26, #4]
   20c28:	msub	w0, w2, w1, w0
   20c2c:	mul	w0, w0, w6
   20c30:	madd	w0, w2, w5, w0
   20c34:	add	w1, w0, w4
   20c38:	b	1fdc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd88>
   20c3c:	nop
   20c40:	ldr	x1, [x23, #16]
   20c44:	str	wzr, [x23, #12]
   20c48:	sub	x0, x1, #0x1
   20c4c:	and	x0, x0, x1
   20c50:	str	x0, [x23, #16]
   20c54:	b	1fe64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe24>
   20c58:	ldr	x2, [x29, #256]
   20c5c:	mov	w1, #0x18                  	// #24
   20c60:	ldr	x3, [x29, #280]
   20c64:	mov	x23, x22
   20c68:	mov	x24, x25
   20c6c:	ldr	w0, [x2]
   20c70:	umaddl	x0, w0, w1, x3
   20c74:	ldr	w0, [x0, #8]
   20c78:	str	w0, [x2]
   20c7c:	cmn	w0, #0x1
   20c80:	b.ne	20c88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c48>  // b.any
   20c84:	str	w0, [x2, #4]
   20c88:	ldr	x1, [x29, #248]
   20c8c:	ldr	w0, [x1, #2192]
   20c90:	add	w0, w0, #0x1
   20c94:	str	w0, [x1, #2192]
   20c98:	ldr	x0, [x29, #272]
   20c9c:	ldr	w0, [x0, #8]
   20ca0:	cmn	w0, #0x1
   20ca4:	ldr	x0, [x29, #224]
   20ca8:	str	x0, [x29, #256]
   20cac:	b.ne	1fd28 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xce8>  // b.any
   20cb0:	ldr	x0, [x29, #272]
   20cb4:	ldr	w0, [x0, #32]
   20cb8:	cmn	w0, #0x1
   20cbc:	b.eq	21b78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b38>  // b.none
   20cc0:	ldr	x0, [x29, #184]
   20cc4:	str	x0, [x29, #256]
   20cc8:	b	1fd28 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xce8>
   20ccc:	nop
   20cd0:	ldrb	w3, [x26, #33]
   20cd4:	mov	w4, w0
   20cd8:	mov	w0, w4
   20cdc:	cbnz	w3, 1fd80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd40>
   20ce0:	ldr	x0, [x29, #288]
   20ce4:	ubfiz	x0, x0, #5, #32
   20ce8:	add	x1, x1, x0
   20cec:	ldr	w0, [x1, #20]
   20cf0:	add	w1, w4, w2
   20cf4:	cmp	w4, w0
   20cf8:	sub	w1, w1, w0
   20cfc:	sub	w0, w4, w0
   20d00:	csel	w0, w0, w1, cs	// cs = hs, nlast
   20d04:	b	1fd80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd40>
   20d08:	ldr	x0, [x29, #272]
   20d0c:	ldr	w0, [x0, #24]
   20d10:	cmn	w0, #0x1
   20d14:	b.eq	21bb8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b78>  // b.none
   20d18:	ldr	x0, [x29, #272]
   20d1c:	ldr	w0, [x0]
   20d20:	ldr	x4, [x29, #216]
   20d24:	ldp	x5, x3, [x4, #16]
   20d28:	ldp	x2, x1, [x4, #64]
   20d2c:	ldr	x27, [x4, #48]
   20d30:	ldr	x4, [x4, #56]
   20d34:	and	x1, x1, x3
   20d38:	and	x2, x2, x5
   20d3c:	orr	x4, x4, x1
   20d40:	ldr	x1, [x29, #384]
   20d44:	orr	x27, x27, x2
   20d48:	bic	x1, x5, x1
   20d4c:	bic	x27, x1, x27
   20d50:	ldr	x1, [x29, #392]
   20d54:	bic	x1, x3, x1
   20d58:	bic	x24, x1, x4
   20d5c:	orr	x1, x27, x24
   20d60:	cbz	x1, 21aac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a6c>
   20d64:	mov	x1, x24
   20d68:	mov	x24, x27
   20d6c:	mov	x27, x1
   20d70:	ldr	x1, [x29, #272]
   20d74:	str	x1, [x29, #256]
   20d78:	mov	w21, #0x0                   	// #0
   20d7c:	ldr	x23, [x29, #144]
   20d80:	cmn	w0, #0x1
   20d84:	b.eq	21330 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x22f0>  // b.none
   20d88:	mov	w1, #0x18                  	// #24
   20d8c:	ldr	x3, [x20, #32]
   20d90:	ldr	w4, [x29, #316]
   20d94:	mov	w9, #0x2c                  	// #44
   20d98:	umull	x0, w0, w1
   20d9c:	ldr	x1, [x20, #8]
   20da0:	str	w4, [x29, #296]
   20da4:	mov	w19, w4
   20da8:	ldr	w2, [x1, #12]
   20dac:	ldr	x1, [x29, #280]
   20db0:	add	x28, x1, x0
   20db4:	ldr	w0, [x1, x0]
   20db8:	str	w0, [x29, #288]
   20dbc:	ldr	x1, [x20, #64]
   20dc0:	ldr	w0, [x28, #4]
   20dc4:	umaddl	x26, w0, w9, x3
   20dc8:	cbz	x1, 20dd8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d98>
   20dcc:	ldr	w3, [x26, #28]
   20dd0:	cmp	w3, #0x1
   20dd4:	b.eq	2134c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x230c>  // b.none
   20dd8:	madd	w0, w0, w2, w19
   20ddc:	ldr	x19, [x20, #56]
   20de0:	mov	x22, x23
   20de4:	mov	x25, x27
   20de8:	mov	x23, x28
   20dec:	add	x19, x19, x0, lsl #4
   20df0:	ldr	x0, [x28, #16]
   20df4:	cbz	x0, 212d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2298>
   20df8:	ldr	w1, [x26, #12]
   20dfc:	rbit	x0, x0
   20e00:	ldr	x2, [x29, #288]
   20e04:	clz	x0, x0
   20e08:	ldr	w4, [x26]
   20e0c:	bfxil	x22, x2, #0, #32
   20e10:	add	w2, w4, w0
   20e14:	cbnz	w1, 212a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2260>
   20e18:	ldr	x0, [x20, #48]
   20e1c:	ldr	w1, [x0, x2, lsl #2]
   20e20:	bfi	x22, x1, #32, #32
   20e24:	mov	x0, x20
   20e28:	mov	x1, x22
   20e2c:	bl	1ad58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   20e30:	rbit	x2, x25
   20e34:	rbit	x1, x24
   20e38:	clz	x2, x2
   20e3c:	cmp	x24, #0x0
   20e40:	clz	x1, x1
   20e44:	add	w2, w2, #0x40
   20e48:	csel	w2, w2, w1, eq	// eq = none
   20e4c:	ldr	w6, [x19, #8]
   20e50:	ldr	w1, [x23, #12]
   20e54:	subs	x28, x24, #0x1
   20e58:	ldr	x10, [x20]
   20e5c:	mov	x3, x0
   20e60:	add	w6, w6, w1
   20e64:	ldr	w1, [x29, #296]
   20e68:	ldr	x0, [x29, #304]
   20e6c:	sbfiz	x7, x21, #5, #32
   20e70:	strb	wzr, [sp]
   20e74:	sbc	x27, x25, xzr
   20e78:	add	x7, x0, x7
   20e7c:	mov	w5, #0x1                   	// #1
   20e80:	mov	w4, #0x0                   	// #0
   20e84:	mov	x0, x10
   20e88:	bl	2acc8 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   20e8c:	and	x28, x24, x28
   20e90:	ldr	w1, [x23, #12]
   20e94:	and	x27, x25, x27
   20e98:	ldr	w2, [x19, #12]
   20e9c:	mov	x24, x28
   20ea0:	add	w1, w1, #0x1
   20ea4:	str	w1, [x23, #12]
   20ea8:	mov	x25, x27
   20eac:	add	w21, w21, w0
   20eb0:	cmp	w1, w2
   20eb4:	b.eq	212c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2280>  // b.none
   20eb8:	ldr	x0, [x23, #16]
   20ebc:	orr	x28, x28, x27
   20ec0:	cbnz	x28, 20df4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1db4>
   20ec4:	str	x22, [x29, #144]
   20ec8:	cbnz	x0, 20f00 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ec0>
   20ecc:	ldr	x2, [x29, #256]
   20ed0:	mov	w1, #0x18                  	// #24
   20ed4:	ldr	x3, [x29, #280]
   20ed8:	ldr	w0, [x2]
   20edc:	umaddl	x0, w0, w1, x3
   20ee0:	ldr	w0, [x0, #8]
   20ee4:	str	w0, [x2]
   20ee8:	cmn	w0, #0x1
   20eec:	b.eq	22444 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3404>  // b.none
   20ef0:	ldr	x1, [x29, #248]
   20ef4:	ldr	w0, [x1, #2192]
   20ef8:	add	w0, w0, #0x1
   20efc:	str	w0, [x1, #2192]
   20f00:	cbz	w21, 21aac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a6c>
   20f04:	dsb	st
   20f08:	ldr	x24, [x29, #360]
   20f0c:	mov	x22, #0x0                   	// #0
   20f10:	ldr	x0, [x24, #16]
   20f14:	cbz	x0, 20f20 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ee0>
   20f18:	bl	bc08 <get_sys_cnt_aicpu()>
   20f1c:	mov	x22, x0
   20f20:	cmp	w21, #0x0
   20f24:	b.le	20fc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f88>
   20f28:	ldr	x0, [x29, #376]
   20f2c:	sub	w21, w21, #0x1
   20f30:	add	x19, x24, #0x20
   20f34:	ldr	w27, [x0]
   20f38:	mov	w0, #0x20                  	// #32
   20f3c:	umaddl	x19, w21, w0, x19
   20f40:	mov	x21, #0x3e0                 	// #992
   20f44:	lsl	w0, w27, #4
   20f48:	add	x21, x21, w0, sxtw #4
   20f4c:	b	20f68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f28>
   20f50:	ldr	w1, [x24, #8]
   20f54:	ldr	x0, [x24], #32
   20f58:	add	x0, x0, #0xa0
   20f5c:	bl	ad00 <reg_store_release(unsigned int volatile*, unsigned int)>
   20f60:	cmp	x19, x24
   20f64:	b.eq	20fc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f88>  // b.none
   20f68:	ldr	x0, [x24, #16]
   20f6c:	cbz	x0, 20f74 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f34>
   20f70:	str	x22, [x0]
   20f74:	ldr	w25, [x24, #24]
   20f78:	cmp	w25, #0xf
   20f7c:	b.hi	20f50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f10>  // b.pmore
   20f80:	bl	15e50 <get_platform_phase_base>
   20f84:	cmp	x0, #0x0
   20f88:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   20f8c:	b.hi	20f50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f10>  // b.pmore
   20f90:	adds	x26, x0, x21
   20f94:	b.eq	20f50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f10>  // b.none
   20f98:	sbfiz	x25, x25, #4, #32
   20f9c:	bl	bc08 <get_sys_cnt_aicpu()>
   20fa0:	ldr	x1, [x26, x25]
   20fa4:	cmp	x0, x1
   20fa8:	b.cs	20f50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f10>  // b.hs, b.nlast
   20fac:	ldr	w1, [x24, #8]
   20fb0:	str	x0, [x26, x25]
   20fb4:	ldr	x0, [x24], #32
   20fb8:	add	x0, x0, #0xa0
   20fbc:	bl	ad00 <reg_store_release(unsigned int volatile*, unsigned int)>
   20fc0:	cmp	x19, x24
   20fc4:	b.ne	20f68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f28>  // b.any
   20fc8:	mov	w1, #0x1                   	// #1
   20fcc:	ldrb	w0, [x29, #335]
   20fd0:	orr	w1, w1, w0
   20fd4:	ldr	x0, [x29, #272]
   20fd8:	strb	w1, [x29, #335]
   20fdc:	ldr	w0, [x0, #32]
   20fe0:	cmn	w0, #0x1
   20fe4:	b.eq	21acc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a8c>  // b.none
   20fe8:	ldr	x0, [x29, #272]
   20fec:	ldr	w0, [x0, #8]
   20ff0:	ldr	x5, [x29, #216]
   20ff4:	ldr	x2, [x29, #384]
   20ff8:	ldp	x27, x4, [x5, #48]
   20ffc:	ldr	x1, [x5, #64]
   21000:	ldr	x3, [x5, #32]
   21004:	orr	x27, x27, x1
   21008:	ldr	x1, [x5, #72]
   2100c:	bic	x2, x3, x2
   21010:	bic	x27, x2, x27
   21014:	orr	x4, x4, x1
   21018:	ldr	x2, [x5, #40]
   2101c:	ldr	x1, [x29, #392]
   21020:	bic	x1, x2, x1
   21024:	bic	x24, x1, x4
   21028:	orr	x1, x27, x24
   2102c:	cbz	x1, 21aa4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a64>
   21030:	cmn	w0, #0x1
   21034:	ldr	x0, [x29, #224]
   21038:	str	x0, [x29, #256]
   2103c:	mov	w21, #0x0                   	// #0
   21040:	ldr	x23, [x29, #136]
   21044:	b.eq	21a10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29d0>  // b.none
   21048:	ldr	w0, [x0]
   2104c:	mov	w1, #0x18                  	// #24
   21050:	ldr	x3, [x20, #32]
   21054:	mov	w9, #0x2c                  	// #44
   21058:	ldr	w4, [x29, #316]
   2105c:	str	w4, [x29, #296]
   21060:	umull	x0, w0, w1
   21064:	ldr	x1, [x20, #8]
   21068:	mov	w19, w4
   2106c:	ldr	w2, [x1, #12]
   21070:	ldr	x1, [x29, #280]
   21074:	add	x28, x1, x0
   21078:	ldr	w0, [x1, x0]
   2107c:	str	w0, [x29, #288]
   21080:	ldr	x1, [x20, #64]
   21084:	ldr	w0, [x28, #4]
   21088:	umaddl	x26, w0, w9, x3
   2108c:	cbz	x1, 2109c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x205c>
   21090:	ldr	w3, [x26, #28]
   21094:	cmp	w3, #0x1
   21098:	b.eq	21a2c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29ec>  // b.none
   2109c:	madd	w0, w0, w2, w19
   210a0:	ldr	x19, [x20, #56]
   210a4:	mov	x22, x23
   210a8:	mov	x25, x24
   210ac:	mov	x23, x28
   210b0:	add	x19, x19, x0, lsl #4
   210b4:	ldr	x0, [x28, #16]
   210b8:	cbz	x0, 219b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2978>
   210bc:	ldr	w1, [x26, #12]
   210c0:	rbit	x0, x0
   210c4:	ldr	x2, [x29, #288]
   210c8:	clz	x0, x0
   210cc:	ldr	w4, [x26]
   210d0:	bfxil	x22, x2, #0, #32
   210d4:	add	w2, w4, w0
   210d8:	cbnz	w1, 21980 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2940>
   210dc:	ldr	x0, [x20, #48]
   210e0:	ldr	w1, [x0, x2, lsl #2]
   210e4:	bfi	x22, x1, #32, #32
   210e8:	mov	x0, x20
   210ec:	mov	x1, x22
   210f0:	bl	1ad58 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   210f4:	rbit	x2, x25
   210f8:	rbit	x1, x27
   210fc:	clz	x2, x2
   21100:	cmp	x27, #0x0
   21104:	clz	x1, x1
   21108:	add	w2, w2, #0x40
   2110c:	csel	w2, w2, w1, eq	// eq = none
   21110:	ldr	w6, [x19, #8]
   21114:	ldr	w1, [x23, #12]
   21118:	subs	x28, x27, #0x1
   2111c:	ldr	x10, [x20]
   21120:	mov	x3, x0
   21124:	add	w6, w6, w1
   21128:	ldr	w1, [x29, #296]
   2112c:	ldr	x0, [x29, #304]
   21130:	sbfiz	x7, x21, #5, #32
   21134:	strb	wzr, [sp]
   21138:	sbc	x24, x25, xzr
   2113c:	mov	w5, #0x1                   	// #1
   21140:	add	x7, x0, x7
   21144:	mov	w4, w5
   21148:	mov	x0, x10
   2114c:	bl	2acc8 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   21150:	and	x28, x27, x28
   21154:	ldr	w1, [x23, #12]
   21158:	and	x24, x25, x24
   2115c:	ldr	w2, [x19, #12]
   21160:	mov	x27, x28
   21164:	add	w1, w1, #0x1
   21168:	str	w1, [x23, #12]
   2116c:	mov	x25, x24
   21170:	add	w21, w21, w0
   21174:	cmp	w1, w2
   21178:	b.eq	219a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2960>  // b.none
   2117c:	ldr	x0, [x23, #16]
   21180:	orr	x28, x28, x24
   21184:	cbnz	x28, 210b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2078>
   21188:	str	x22, [x29, #136]
   2118c:	cbnz	x0, 211c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2184>
   21190:	ldr	x2, [x29, #256]
   21194:	mov	w1, #0x18                  	// #24
   21198:	ldr	x3, [x29, #280]
   2119c:	ldr	w0, [x2]
   211a0:	umaddl	x0, w0, w1, x3
   211a4:	ldr	w0, [x0, #8]
   211a8:	str	w0, [x2]
   211ac:	cmn	w0, #0x1
   211b0:	b.eq	2242c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x33ec>  // b.none
   211b4:	ldr	x1, [x29, #248]
   211b8:	ldr	w0, [x1, #2192]
   211bc:	add	w0, w0, #0x1
   211c0:	str	w0, [x1, #2192]
   211c4:	cbz	w21, 21aa4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a64>
   211c8:	dsb	st
   211cc:	ldr	x24, [x29, #360]
   211d0:	mov	x22, #0x0                   	// #0
   211d4:	ldr	x0, [x24, #16]
   211d8:	cbz	x0, 211e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21a4>
   211dc:	bl	bc08 <get_sys_cnt_aicpu()>
   211e0:	mov	x22, x0
   211e4:	cmp	w21, #0x0
   211e8:	b.le	2128c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x224c>
   211ec:	ldr	x0, [x29, #376]
   211f0:	sub	w21, w21, #0x1
   211f4:	add	x19, x24, #0x20
   211f8:	ldr	w27, [x0]
   211fc:	mov	w0, #0x20                  	// #32
   21200:	umaddl	x19, w21, w0, x19
   21204:	mov	x21, #0x3e0                 	// #992
   21208:	lsl	w0, w27, #4
   2120c:	add	x21, x21, w0, sxtw #4
   21210:	b	2122c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21ec>
   21214:	ldr	w1, [x24, #8]
   21218:	ldr	x0, [x24], #32
   2121c:	add	x0, x0, #0xa0
   21220:	bl	ad00 <reg_store_release(unsigned int volatile*, unsigned int)>
   21224:	cmp	x24, x19
   21228:	b.eq	2128c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x224c>  // b.none
   2122c:	ldr	x0, [x24, #16]
   21230:	cbz	x0, 21238 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21f8>
   21234:	str	x22, [x0]
   21238:	ldr	w25, [x24, #24]
   2123c:	cmp	w25, #0xf
   21240:	b.hi	21214 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21d4>  // b.pmore
   21244:	bl	15e50 <get_platform_phase_base>
   21248:	cmp	x0, #0x0
   2124c:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   21250:	b.hi	21214 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21d4>  // b.pmore
   21254:	adds	x26, x0, x21
   21258:	b.eq	21214 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21d4>  // b.none
   2125c:	sbfiz	x25, x25, #4, #32
   21260:	bl	bc08 <get_sys_cnt_aicpu()>
   21264:	ldr	x1, [x26, x25]
   21268:	cmp	x0, x1
   2126c:	b.cs	21214 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21d4>  // b.hs, b.nlast
   21270:	ldr	w1, [x24, #8]
   21274:	str	x0, [x26, x25]
   21278:	ldr	x0, [x24], #32
   2127c:	add	x0, x0, #0xa0
   21280:	bl	ad00 <reg_store_release(unsigned int volatile*, unsigned int)>
   21284:	cmp	x24, x19
   21288:	b.ne	2122c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21ec>  // b.any
   2128c:	mov	w1, #0x1                   	// #1
   21290:	ldrb	w0, [x29, #335]
   21294:	orr	w0, w0, w1
   21298:	strb	w0, [x29, #335]
   2129c:	b	1ff88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf48>
   212a0:	udiv	w2, w0, w1
   212a4:	ldp	w5, w6, [x26, #4]
   212a8:	msub	w0, w2, w1, w0
   212ac:	mul	w0, w0, w6
   212b0:	madd	w0, w2, w5, w0
   212b4:	add	w1, w0, w4
   212b8:	b	20e20 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1de0>
   212bc:	nop
   212c0:	ldr	x1, [x23, #16]
   212c4:	str	wzr, [x23, #12]
   212c8:	sub	x0, x1, #0x1
   212cc:	and	x0, x0, x1
   212d0:	str	x0, [x23, #16]
   212d4:	b	20ebc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e7c>
   212d8:	ldr	x2, [x29, #256]
   212dc:	mov	w1, #0x18                  	// #24
   212e0:	ldr	x3, [x29, #280]
   212e4:	mov	x23, x22
   212e8:	mov	x27, x25
   212ec:	ldr	w0, [x2]
   212f0:	umaddl	x0, w0, w1, x3
   212f4:	ldr	w0, [x0, #8]
   212f8:	str	w0, [x2]
   212fc:	cmn	w0, #0x1
   21300:	b.ne	21308 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x22c8>  // b.any
   21304:	str	w0, [x2, #4]
   21308:	ldr	x1, [x29, #248]
   2130c:	ldr	w0, [x1, #2192]
   21310:	add	w0, w0, #0x1
   21314:	str	w0, [x1, #2192]
   21318:	ldr	x0, [x29, #272]
   2131c:	ldr	x1, [x29, #272]
   21320:	str	x1, [x29, #256]
   21324:	ldr	w0, [x0]
   21328:	cmn	w0, #0x1
   2132c:	b.ne	20d88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d48>  // b.any
   21330:	ldr	w0, [x1, #24]
   21334:	cmn	w0, #0x1
   21338:	b.eq	21dbc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d7c>  // b.none
   2133c:	ldr	x1, [x29, #176]
   21340:	str	x1, [x29, #256]
   21344:	ldr	w0, [x1]
   21348:	b	20d88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d48>
   2134c:	ldrb	w3, [x26, #33]
   21350:	mov	w4, w4
   21354:	mov	w19, w4
   21358:	cbnz	w3, 20dd8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d98>
   2135c:	ldr	x3, [x29, #288]
   21360:	add	w19, w4, w2
   21364:	ubfiz	x3, x3, #5, #32
   21368:	add	x1, x1, x3
   2136c:	ldr	w1, [x1, #20]
   21370:	cmp	w4, w1
   21374:	sub	w19, w19, w1
   21378:	sub	w1, w4, w1
   2137c:	csel	w19, w1, w19, cs	// cs = hs, nlast
   21380:	b	20dd8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d98>
   21384:	ldr	x2, [x29, #272]
   21388:	mov	w1, #0x0                   	// #0
   2138c:	ldrb	w0, [x29, #335]
   21390:	orr	w0, w1, w0
   21394:	strb	w0, [x29, #335]
   21398:	ldr	w2, [x2, #32]
   2139c:	cmn	w2, #0x1
   213a0:	b.ne	1fcd8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc98>  // b.any
   213a4:	ldr	w0, [x29, #316]
   213a8:	mov	w1, #0xc0                  	// #192
   213ac:	umaddl	x0, w0, w1, x20
   213b0:	add	x0, x0, #0x2c0
   213b4:	ldr	w1, [x0]
   213b8:	cmn	w1, #0x1
   213bc:	b.eq	2142c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23ec>  // b.none
   213c0:	ldaxr	w5, [x0]
   213c4:	stxr	w1, w2, [x0]
   213c8:	cbnz	w1, 213c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2380>
   213cc:	cmn	w5, #0x1
   213d0:	b.eq	2142c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23ec>  // b.none
   213d4:	mov	w0, w5
   213d8:	mov	w4, #0x18                  	// #24
   213dc:	ldr	x6, [x29, #280]
   213e0:	b	213e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23a8>
   213e4:	mov	w0, w3
   213e8:	umaddl	x1, w0, w4, x6
   213ec:	ldr	w3, [x1, #8]
   213f0:	str	w2, [x1, #8]
   213f4:	mov	w2, w0
   213f8:	cmn	w3, #0x1
   213fc:	b.ne	213e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23a4>  // b.any
   21400:	ldr	x1, [x29, #272]
   21404:	ldr	w1, [x1, #32]
   21408:	cmn	w1, #0x1
   2140c:	ldr	x1, [x29, #272]
   21410:	b.eq	21f04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ec4>  // b.none
   21414:	ldr	w1, [x1, #36]
   21418:	ldr	x2, [x29, #280]
   2141c:	umaddl	x4, w1, w4, x2
   21420:	str	w0, [x4, #8]
   21424:	ldr	x0, [x29, #272]
   21428:	str	w5, [x0, #36]
   2142c:	ldr	x1, [x29, #272]
   21430:	ldr	w0, [x1, #8]
   21434:	cmn	w0, #0x1
   21438:	b.ne	1fce0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xca0>  // b.any
   2143c:	ldr	w1, [x1, #32]
   21440:	cmn	w1, #0x1
   21444:	mov	w1, #0x0                   	// #0
   21448:	b.eq	1ff74 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf34>  // b.none
   2144c:	b	1fce0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xca0>
   21450:	mov	w1, #0x0                   	// #0
   21454:	b	1ff74 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf34>
   21458:	ldr	x1, [x29, #272]
   2145c:	ldr	w1, [x1, #40]
   21460:	cmn	w1, #0x1
   21464:	mov	w1, #0x0                   	// #0
   21468:	b.ne	1f458 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x418>  // b.any
   2146c:	ldr	x0, [x29, #272]
   21470:	ldrb	w2, [x29, #335]
   21474:	orr	w1, w1, w2
   21478:	strb	w1, [x29, #335]
   2147c:	ldr	w0, [x0, #24]
   21480:	cmn	w0, #0x1
   21484:	b.ne	1fa04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9c4>  // b.any
   21488:	ldr	w1, [x29, #316]
   2148c:	mov	w2, #0xc0                  	// #192
   21490:	umaddl	x1, w1, w2, x20
   21494:	add	x1, x1, #0x280
   21498:	ldr	w2, [x1]
   2149c:	cmn	w2, #0x1
   214a0:	b.eq	21510 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24d0>  // b.none
   214a4:	ldaxr	w5, [x1]
   214a8:	stxr	w2, w0, [x1]
   214ac:	cbnz	w2, 214a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2464>
   214b0:	cmn	w5, #0x1
   214b4:	b.eq	21510 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24d0>  // b.none
   214b8:	mov	w1, w5
   214bc:	mov	w4, #0x18                  	// #24
   214c0:	ldr	x6, [x29, #280]
   214c4:	b	214cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x248c>
   214c8:	mov	w1, w3
   214cc:	umaddl	x2, w1, w4, x6
   214d0:	ldr	w3, [x2, #8]
   214d4:	str	w0, [x2, #8]
   214d8:	mov	w0, w1
   214dc:	cmn	w3, #0x1
   214e0:	b.ne	214c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2488>  // b.any
   214e4:	ldr	x0, [x29, #272]
   214e8:	ldr	w0, [x0, #24]
   214ec:	cmn	w0, #0x1
   214f0:	ldr	x0, [x29, #272]
   214f4:	b.eq	21ef0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2eb0>  // b.none
   214f8:	ldr	w0, [x0, #28]
   214fc:	ldr	x2, [x29, #280]
   21500:	umaddl	x4, w0, w4, x2
   21504:	ldr	x0, [x29, #272]
   21508:	str	w1, [x4, #8]
   2150c:	str	w5, [x0, #28]
   21510:	ldr	x1, [x29, #272]
   21514:	ldr	w0, [x1]
   21518:	cmn	w0, #0x1
   2151c:	b.ne	1fa0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>  // b.any
   21520:	ldr	w1, [x1, #24]
   21524:	cmn	w1, #0x1
   21528:	mov	w1, #0x0                   	// #0
   2152c:	b.eq	1fcbc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc7c>  // b.none
   21530:	b	1fa0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>
   21534:	nop
   21538:	ldr	w1, [x29, #160]
   2153c:	add	x0, x20, #0x1c4
   21540:	cbz	w1, 21804 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27c4>
   21544:	ldar	w0, [x0]
   21548:	ldr	w1, [x29, #312]
   2154c:	str	w1, [x29, #132]
   21550:	cmp	w1, w0
   21554:	mov	w0, #0x1                   	// #1
   21558:	str	w0, [x29, #160]
   2155c:	b.ne	1f438 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3f8>  // b.any
   21560:	ldr	w0, [x29, #116]
   21564:	cbz	w0, 21634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x25f4>
   21568:	ldr	x0, [x29, #2768]
   2156c:	mov	x19, #0x0                   	// #0
   21570:	cbz	x0, 2157c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x253c>
   21574:	bl	bc08 <get_sys_cnt_aicpu()>
   21578:	mov	x19, x0
   2157c:	ldr	w0, [x29, #116]
   21580:	cmp	w0, #0x0
   21584:	b.le	21634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x25f4>
   21588:	add	x25, x29, #0xac0
   2158c:	sub	w0, w0, #0x1
   21590:	add	x26, x25, #0x20
   21594:	ldr	w22, [x29, #316]
   21598:	mov	w21, #0x20                  	// #32
   2159c:	mov	x24, #0x3e0                 	// #992
   215a0:	umaddl	x21, w0, w21, x26
   215a4:	lsl	w0, w22, #4
   215a8:	add	x24, x24, w0, sxtw #4
   215ac:	b	215d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2590>
   215b0:	ldr	w1, [x25, #8]
   215b4:	ldr	x0, [x25]
   215b8:	mov	x25, x26
   215bc:	add	x0, x0, #0xa0
   215c0:	bl	ad00 <reg_store_release(unsigned int volatile*, unsigned int)>
   215c4:	cmp	x21, x26
   215c8:	b.eq	21634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x25f4>  // b.none
   215cc:	add	x26, x26, #0x20
   215d0:	ldr	x0, [x25, #16]
   215d4:	cbz	x0, 215dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x259c>
   215d8:	str	x19, [x0]
   215dc:	ldr	w27, [x25, #24]
   215e0:	cmp	w27, #0xf
   215e4:	b.hi	215b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2570>  // b.pmore
   215e8:	bl	15e50 <get_platform_phase_base>
   215ec:	cmp	x0, #0x0
   215f0:	ccmp	w22, #0x5, #0x2, ne	// ne = any
   215f4:	b.hi	215b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2570>  // b.pmore
   215f8:	adds	x28, x0, x24
   215fc:	b.eq	215b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2570>  // b.none
   21600:	sbfiz	x27, x27, #4, #32
   21604:	bl	bc08 <get_sys_cnt_aicpu()>
   21608:	ldr	x1, [x28, x27]
   2160c:	cmp	x0, x1
   21610:	b.cs	215b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2570>  // b.hs, b.nlast
   21614:	ldr	w1, [x25, #8]
   21618:	str	x0, [x28, x27]
   2161c:	ldr	x0, [x25]
   21620:	mov	x25, x26
   21624:	add	x0, x0, #0xa0
   21628:	bl	ad00 <reg_store_release(unsigned int volatile*, unsigned int)>
   2162c:	cmp	x21, x26
   21630:	b.ne	215cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x258c>  // b.any
   21634:	ldr	x2, [x29, #248]
   21638:	ldr	x0, [x29, #296]
   2163c:	stp	xzr, xzr, [x29, #384]
   21640:	ldr	w1, [x0, #12]
   21644:	ldr	w0, [x2, #2196]
   21648:	add	w0, w0, w1
   2164c:	str	w0, [x2, #2196]
   21650:	ldr	x0, [x29, #104]
   21654:	ldr	w1, [x29, #312]
   21658:	add	x0, x0, #0x4
   2165c:	stlr	w1, [x0]
   21660:	ldr	x0, [x29, #272]
   21664:	str	w1, [x29, #132]
   21668:	stp	wzr, w1, [x29, #160]
   2166c:	ldr	w0, [x0, #40]
   21670:	cmn	w0, #0x1
   21674:	b.ne	1f448 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>  // b.any
   21678:	ldr	w1, [x29, #316]
   2167c:	mov	w2, #0xc0                  	// #192
   21680:	umaddl	x1, w1, w2, x20
   21684:	add	x1, x1, #0x300
   21688:	ldr	w2, [x1]
   2168c:	cmn	w2, #0x1
   21690:	b.eq	1f448 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>  // b.none
   21694:	ldaxr	w5, [x1]
   21698:	stxr	w2, w0, [x1]
   2169c:	cbnz	w2, 21694 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2654>
   216a0:	cmn	w5, #0x1
   216a4:	b.eq	1f448 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>  // b.none
   216a8:	mov	w1, w5
   216ac:	mov	w4, #0x18                  	// #24
   216b0:	ldr	x6, [x29, #280]
   216b4:	b	216bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x267c>
   216b8:	mov	w1, w3
   216bc:	umaddl	x2, w1, w4, x6
   216c0:	ldr	w3, [x2, #8]
   216c4:	str	w0, [x2, #8]
   216c8:	mov	w0, w1
   216cc:	cmn	w3, #0x1
   216d0:	b.ne	216b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2678>  // b.any
   216d4:	ldr	x0, [x29, #272]
   216d8:	ldr	w0, [x0, #40]
   216dc:	cmn	w0, #0x1
   216e0:	ldr	x0, [x29, #272]
   216e4:	b.eq	21ef8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2eb8>  // b.none
   216e8:	ldr	w0, [x0, #44]
   216ec:	ldr	x2, [x29, #280]
   216f0:	umaddl	x4, w0, w4, x2
   216f4:	ldr	x0, [x29, #272]
   216f8:	str	w1, [x4, #8]
   216fc:	str	w5, [x0, #44]
   21700:	b	1f448 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>
   21704:	mov	x4, x0
   21708:	ldp	x0, x1, [x0, #48]
   2170c:	cbnz	w21, 21f10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ed0>
   21710:	ldr	x3, [x4, #32]
   21714:	and	x0, x3, x0
   21718:	ldr	x3, [x4, #40]
   2171c:	and	x1, x3, x1
   21720:	extr	x3, x5, x6, #63
   21724:	extr	x5, x5, x6, #62
   21728:	orr	x5, x3, x5
   2172c:	lsl	x3, x6, #2
   21730:	orr	x6, x3, x6, lsl #1
   21734:	bic	x6, x6, x0
   21738:	bic	x5, x5, x1
   2173c:	stp	x6, x5, [x29, #432]
   21740:	add	x10, x29, #0x1a0
   21744:	stp	xzr, xzr, [x29, #384]
   21748:	mov	x4, #0x0                   	// #0
   2174c:	stp	xzr, xzr, [x29, #400]
   21750:	mov	w9, #0x0                   	// #0
   21754:	stp	x0, x1, [x29, #416]
   21758:	mov	x7, #0x0                   	// #0
   2175c:	add	x25, x10, #0x20
   21760:	mov	x3, #0x1                   	// #1
   21764:	mov	x5, #0x0                   	// #0
   21768:	mov	x6, #0x0                   	// #0
   2176c:	add	x13, x10, #0x10
   21770:	cbz	w2, 21d30 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cf0>
   21774:	orr	x8, x0, x1
   21778:	cbz	x8, 21d18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   2177c:	cmp	w22, #0x2
   21780:	b.ne	21790 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2750>  // b.any
   21784:	b	21d4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d0c>
   21788:	orr	x8, x0, x1
   2178c:	cbz	x8, 21d14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd4>
   21790:	rbit	x8, x1
   21794:	rbit	x9, x0
   21798:	clz	x8, x8
   2179c:	cmp	x0, #0x0
   217a0:	clz	x9, x9
   217a4:	add	w8, w8, #0x40
   217a8:	csel	w8, w8, w9, eq	// eq = none
   217ac:	subs	x12, x0, #0x1
   217b0:	sub	w10, w8, #0x40
   217b4:	sbc	x11, x1, xzr
   217b8:	cmp	w10, #0x0
   217bc:	lsl	x8, x3, x8
   217c0:	lsl	x9, x3, x10
   217c4:	csel	x8, xzr, x8, ge	// ge = tcont
   217c8:	csel	x9, x9, xzr, ge	// ge = tcont
   217cc:	and	x0, x0, x12
   217d0:	and	x1, x1, x11
   217d4:	orr	x5, x5, x8
   217d8:	orr	x4, x4, x9
   217dc:	orr	x7, x7, x8
   217e0:	orr	x6, x6, x9
   217e4:	subs	w2, w2, #0x1
   217e8:	b.ne	21788 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2748>  // b.any
   217ec:	mov	w9, #0x1                   	// #1
   217f0:	cmp	x13, x25
   217f4:	b.ne	21d44 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d04>  // b.any
   217f8:	cbz	w9, 21804 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27c4>
   217fc:	stp	x7, x6, [x29, #384]
   21800:	stp	x5, x4, [x29, #400]
   21804:	ldr	x1, [x29, #216]
   21808:	ldp	x3, x2, [x1, #16]
   2180c:	ldr	x0, [x1, #32]
   21810:	orr	x3, x3, x0
   21814:	ldr	x0, [x1, #40]
   21818:	orr	x2, x2, x0
   2181c:	ldp	x0, x1, [x1, #48]
   21820:	bic	x3, x3, x0
   21824:	bic	x2, x2, x1
   21828:	ldp	x0, x1, [x29, #384]
   2182c:	and	x0, x0, x3
   21830:	and	x1, x1, x2
   21834:	orr	x0, x0, x1
   21838:	cbnz	x0, 1f42c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3ec>
   2183c:	ldr	x0, [x29, #296]
   21840:	ldp	x27, x28, [x29, #400]
   21844:	ldr	w24, [x0, #8]
   21848:	orr	x0, x27, x28
   2184c:	cbz	x0, 22678 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3638>
   21850:	ldr	w21, [x29, #316]
   21854:	mov	w0, #0x0                   	// #0
   21858:	mov	x23, x19
   2185c:	add	x22, x29, #0xac0
   21860:	mov	w19, w0
   21864:	rbit	x2, x28
   21868:	rbit	x0, x27
   2186c:	clz	x2, x2
   21870:	cmp	x27, #0x0
   21874:	clz	x0, x0
   21878:	add	w2, w2, #0x40
   2187c:	csel	w2, w2, w0, eq	// eq = none
   21880:	subs	x25, x27, #0x1
   21884:	ldrb	w4, [x23, #56]
   21888:	sbc	x26, x28, xzr
   2188c:	and	x25, x27, x25
   21890:	and	x26, x28, x26
   21894:	fmov	d0, x4
   21898:	stp	x25, x26, [x29, #400]
   2189c:	mvn	w0, w4
   218a0:	mov	x1, x4
   218a4:	and	w3, w0, #0x1
   218a8:	mov	x27, x25
   218ac:	mov	x28, x26
   218b0:	sbfiz	x7, x19, #5, #32
   218b4:	cnt	v0.8b, v0.8b
   218b8:	mov	w4, #0x3                   	// #3
   218bc:	ldr	x0, [x20]
   218c0:	cbz	w1, 218d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2898>
   218c4:	addv	b0, v0.8b
   218c8:	umov	w1, v0.b[0]
   218cc:	cmp	w1, #0x1
   218d0:	mov	w1, #0x2                   	// #2
   218d4:	csel	w4, w3, w1, eq	// eq = none
   218d8:	strb	wzr, [sp]
   218dc:	mov	w6, w24
   218e0:	add	x7, x22, x7
   218e4:	mov	w5, #0x0                   	// #0
   218e8:	mov	x3, x23
   218ec:	mov	w1, w21
   218f0:	add	w24, w24, #0x1
   218f4:	bl	2acc8 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   218f8:	orr	x25, x25, x26
   218fc:	add	w19, w19, w0
   21900:	cbnz	x25, 21864 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2824>
   21904:	str	w19, [x29, #116]
   21908:	cbz	w19, 21910 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28d0>
   2190c:	dsb	st
   21910:	ldr	w1, [x29, #312]
   21914:	ldr	x0, [x29, #104]
   21918:	stlr	w1, [x0]
   2191c:	ldr	x0, [x20, #8]
   21920:	add	x1, x20, #0x1c8
   21924:	ldr	w2, [x0, #12]
   21928:	ldaxr	w0, [x1]
   2192c:	add	w3, w0, #0x1
   21930:	stlxr	w4, w3, [x1]
   21934:	cbnz	w4, 21928 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28e8>
   21938:	add	w0, w0, #0x1
   2193c:	cmp	w2, w0
   21940:	add	x0, x20, #0x1c4
   21944:	b.ne	21544 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2504>  // b.any
   21948:	ldr	w1, [x29, #312]
   2194c:	stlr	w1, [x0]
   21950:	b	21544 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2504>
   21954:	ldrb	w7, [x3, #33]
   21958:	cbnz	w7, 1f258 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x218>
   2195c:	ubfiz	x7, x6, #5, #32
   21960:	add	x2, x2, x7
   21964:	add	w7, w22, w5
   21968:	ldr	w2, [x2, #20]
   2196c:	cmp	w22, w2
   21970:	sub	w7, w7, w2
   21974:	sub	w2, w22, w2
   21978:	csel	w8, w2, w7, cs	// cs = hs, nlast
   2197c:	b	1f258 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x218>
   21980:	udiv	w2, w0, w1
   21984:	ldp	w5, w6, [x26, #4]
   21988:	msub	w0, w2, w1, w0
   2198c:	mul	w0, w0, w6
   21990:	madd	w0, w2, w5, w0
   21994:	add	w1, w0, w4
   21998:	b	210e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x20a4>
   2199c:	nop
   219a0:	ldr	x1, [x23, #16]
   219a4:	str	wzr, [x23, #12]
   219a8:	sub	x0, x1, #0x1
   219ac:	and	x0, x0, x1
   219b0:	str	x0, [x23, #16]
   219b4:	b	21180 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2140>
   219b8:	ldr	x2, [x29, #256]
   219bc:	mov	w1, #0x18                  	// #24
   219c0:	ldr	x3, [x29, #280]
   219c4:	mov	x23, x22
   219c8:	mov	x24, x25
   219cc:	ldr	w0, [x2]
   219d0:	umaddl	x0, w0, w1, x3
   219d4:	ldr	w0, [x0, #8]
   219d8:	str	w0, [x2]
   219dc:	cmn	w0, #0x1
   219e0:	b.ne	219e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29a8>  // b.any
   219e4:	str	w0, [x2, #4]
   219e8:	ldr	x1, [x29, #248]
   219ec:	ldr	w0, [x1, #2192]
   219f0:	add	w0, w0, #0x1
   219f4:	str	w0, [x1, #2192]
   219f8:	ldr	x0, [x29, #272]
   219fc:	ldr	w0, [x0, #8]
   21a00:	cmn	w0, #0x1
   21a04:	ldr	x0, [x29, #224]
   21a08:	str	x0, [x29, #256]
   21a0c:	b.ne	21048 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2008>  // b.any
   21a10:	ldr	x0, [x29, #272]
   21a14:	ldr	w0, [x0, #32]
   21a18:	cmn	w0, #0x1
   21a1c:	b.eq	21dc4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d84>  // b.none
   21a20:	ldr	x0, [x29, #184]
   21a24:	str	x0, [x29, #256]
   21a28:	b	21048 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2008>
   21a2c:	ldrb	w3, [x26, #33]
   21a30:	mov	w4, w4
   21a34:	mov	w19, w4
   21a38:	cbnz	w3, 2109c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x205c>
   21a3c:	ldr	x3, [x29, #288]
   21a40:	add	w19, w4, w2
   21a44:	ubfiz	x3, x3, #5, #32
   21a48:	add	x1, x1, x3
   21a4c:	ldr	w1, [x1, #20]
   21a50:	cmp	w4, w1
   21a54:	sub	w19, w19, w1
   21a58:	sub	w1, w4, w1
   21a5c:	csel	w19, w1, w19, cs	// cs = hs, nlast
   21a60:	b	2109c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x205c>
   21a64:	ldr	w22, [x29, #316]
   21a68:	ldr	x0, [x20]
   21a6c:	mov	w3, #0x7                   	// #7
   21a70:	ldr	x1, [x29, #120]
   21a74:	mov	w2, w22
   21a78:	bl	a210 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   21a7c:	mov	w0, #0xffffffff            	// #-1
   21a80:	ldp	x19, x20, [sp, #32]
   21a84:	mov	x16, #0x13d0                	// #5072
   21a88:	ldp	x21, x22, [sp, #48]
   21a8c:	ldp	x23, x24, [sp, #64]
   21a90:	ldp	x25, x26, [sp, #80]
   21a94:	ldp	x27, x28, [sp, #96]
   21a98:	ldp	x29, x30, [sp, #16]
   21a9c:	add	sp, sp, x16
   21aa0:	ret
   21aa4:	mov	w1, #0x0                   	// #0
   21aa8:	b	21290 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2250>
   21aac:	ldrb	w0, [x29, #335]
   21ab0:	mov	w1, #0x0                   	// #0
   21ab4:	orr	w1, w1, w0
   21ab8:	ldr	x0, [x29, #272]
   21abc:	strb	w1, [x29, #335]
   21ac0:	ldr	w0, [x0, #32]
   21ac4:	cmn	w0, #0x1
   21ac8:	b.ne	20fe8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fa8>  // b.any
   21acc:	ldr	w1, [x29, #316]
   21ad0:	mov	w2, #0xc0                  	// #192
   21ad4:	umaddl	x1, w1, w2, x20
   21ad8:	add	x1, x1, #0x2c0
   21adc:	ldr	w2, [x1]
   21ae0:	cmn	w2, #0x1
   21ae4:	b.eq	21b54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b14>  // b.none
   21ae8:	ldaxr	w4, [x1]
   21aec:	stxr	w2, w0, [x1]
   21af0:	cbnz	w2, 21ae8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2aa8>
   21af4:	cmn	w4, #0x1
   21af8:	b.eq	21b54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b14>  // b.none
   21afc:	mov	w1, w4
   21b00:	mov	w5, #0x18                  	// #24
   21b04:	ldr	x6, [x29, #280]
   21b08:	b	21b10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ad0>
   21b0c:	mov	w1, w2
   21b10:	umaddl	x3, w1, w5, x6
   21b14:	ldr	w2, [x3, #8]
   21b18:	str	w0, [x3, #8]
   21b1c:	mov	w0, w1
   21b20:	cmn	w2, #0x1
   21b24:	b.ne	21b0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2acc>  // b.any
   21b28:	ldr	x0, [x29, #272]
   21b2c:	ldr	w0, [x0, #32]
   21b30:	cmn	w0, #0x1
   21b34:	ldr	x0, [x29, #272]
   21b38:	b.eq	22414 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x33d4>  // b.none
   21b3c:	ldr	w0, [x0, #36]
   21b40:	ldr	x2, [x29, #280]
   21b44:	umaddl	x0, w0, w5, x2
   21b48:	str	w1, [x0, #8]
   21b4c:	ldr	x0, [x29, #272]
   21b50:	str	w4, [x0, #36]
   21b54:	ldr	x1, [x29, #272]
   21b58:	ldr	w0, [x1, #8]
   21b5c:	cmn	w0, #0x1
   21b60:	b.ne	20ff0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fb0>  // b.any
   21b64:	ldr	w1, [x1, #32]
   21b68:	cmn	w1, #0x1
   21b6c:	mov	w1, #0x0                   	// #0
   21b70:	b.eq	21290 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2250>  // b.none
   21b74:	b	20ff0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fb0>
   21b78:	str	x23, [x29, #200]
   21b7c:	b	1fea8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe68>
   21b80:	str	x23, [x29, #208]
   21b84:	b	1fbec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbac>
   21b88:	ldr	x1, [x29, #248]
   21b8c:	str	w0, [x2, #4]
   21b90:	ldr	w0, [x1, #2192]
   21b94:	add	w0, w0, #0x1
   21b98:	str	w0, [x1, #2192]
   21b9c:	b	1fbec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbac>
   21ba0:	ldr	x1, [x29, #248]
   21ba4:	str	w0, [x2, #4]
   21ba8:	ldr	w0, [x1, #2192]
   21bac:	add	w0, w0, #0x1
   21bb0:	str	w0, [x1, #2192]
   21bb4:	b	1fea8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe68>
   21bb8:	ldr	w1, [x29, #316]
   21bbc:	mov	w2, #0xc0                  	// #192
   21bc0:	umaddl	x1, w1, w2, x20
   21bc4:	add	x1, x1, #0x280
   21bc8:	ldr	w2, [x1]
   21bcc:	cmn	w2, #0x1
   21bd0:	b.eq	21c40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c00>  // b.none
   21bd4:	ldaxr	w4, [x1]
   21bd8:	stxr	w2, w0, [x1]
   21bdc:	cbnz	w2, 21bd4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b94>
   21be0:	cmn	w4, #0x1
   21be4:	b.eq	21c40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c00>  // b.none
   21be8:	mov	w1, w4
   21bec:	mov	w5, #0x18                  	// #24
   21bf0:	ldr	x6, [x29, #280]
   21bf4:	b	21bfc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bbc>
   21bf8:	mov	w1, w2
   21bfc:	umaddl	x3, w1, w5, x6
   21c00:	ldr	w2, [x3, #8]
   21c04:	str	w0, [x3, #8]
   21c08:	mov	w0, w1
   21c0c:	cmn	w2, #0x1
   21c10:	b.ne	21bf8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bb8>  // b.any
   21c14:	ldr	x0, [x29, #272]
   21c18:	ldr	w0, [x0, #24]
   21c1c:	cmn	w0, #0x1
   21c20:	ldr	x0, [x29, #272]
   21c24:	b.eq	22420 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x33e0>  // b.none
   21c28:	ldr	w0, [x0, #28]
   21c2c:	ldr	x2, [x29, #280]
   21c30:	umaddl	x0, w0, w5, x2
   21c34:	str	w1, [x0, #8]
   21c38:	ldr	x0, [x29, #272]
   21c3c:	str	w4, [x0, #28]
   21c40:	ldr	x1, [x29, #272]
   21c44:	ldr	w0, [x1]
   21c48:	cmn	w0, #0x1
   21c4c:	b.ne	20d20 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ce0>  // b.any
   21c50:	ldr	w1, [x1, #24]
   21c54:	cmn	w1, #0x1
   21c58:	mov	w1, #0x0                   	// #0
   21c5c:	b.eq	20fcc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f8c>  // b.none
   21c60:	b	20d20 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ce0>
   21c64:	nop
   21c68:	cbz	w24, 222f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32b8>
   21c6c:	cbnz	w21, 21f70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f30>
   21c70:	rbit	x8, x1
   21c74:	rbit	x9, x0
   21c78:	clz	x8, x8
   21c7c:	cmp	x0, #0x0
   21c80:	clz	x9, x9
   21c84:	add	w8, w8, #0x40
   21c88:	csel	w8, w8, w9, eq	// eq = none
   21c8c:	subs	x16, x0, #0x1
   21c90:	sub	w9, w8, #0x40
   21c94:	sub	w14, w8, #0x3f
   21c98:	sbc	x15, x1, xzr
   21c9c:	cmp	w9, #0x0
   21ca0:	lsl	x11, x3, x9
   21ca4:	add	w9, w8, #0x1
   21ca8:	sub	w17, w8, #0x3e
   21cac:	csel	x11, x11, xzr, ge	// ge = tcont
   21cb0:	lsl	x12, x3, x8
   21cb4:	add	w8, w8, #0x2
   21cb8:	csel	x12, xzr, x12, ge	// ge = tcont
   21cbc:	cmp	w14, #0x0
   21cc0:	lsl	x10, x3, x14
   21cc4:	csel	x10, x10, xzr, ge	// ge = tcont
   21cc8:	lsl	x9, x3, x9
   21ccc:	csel	x9, xzr, x9, ge	// ge = tcont
   21cd0:	cmp	w17, #0x0
   21cd4:	lsl	x14, x3, x17
   21cd8:	lsl	x8, x3, x8
   21cdc:	csel	x14, x14, xzr, ge	// ge = tcont
   21ce0:	csel	x8, xzr, x8, ge	// ge = tcont
   21ce4:	and	x0, x0, x16
   21ce8:	orr	x8, x9, x8
   21cec:	orr	x9, x10, x14
   21cf0:	and	x1, x1, x15
   21cf4:	orr	x5, x5, x12
   21cf8:	orr	x4, x4, x11
   21cfc:	orr	x7, x7, x8
   21d00:	orr	x6, x6, x9
   21d04:	subs	w2, w2, #0x1
   21d08:	b.eq	217ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   21d0c:	orr	x8, x0, x1
   21d10:	cbnz	x8, 21c70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c30>
   21d14:	mov	w9, #0x1                   	// #1
   21d18:	cmp	x13, x25
   21d1c:	b.eq	21a64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a24>  // b.none
   21d20:	mov	x10, x13
   21d24:	ldp	x0, x1, [x13]
   21d28:	add	x13, x10, #0x10
   21d2c:	cbnz	w2, 21774 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2734>
   21d30:	cmp	x13, x25
   21d34:	b.eq	217f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27b8>  // b.none
   21d38:	add	x13, x10, #0x20
   21d3c:	cmp	x13, x25
   21d40:	b.eq	217f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27b8>  // b.none
   21d44:	mov	w2, #0x0                   	// #0
   21d48:	b	21d20 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ce0>
   21d4c:	cbnz	w26, 21c68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c28>
   21d50:	cbnz	w24, 22170 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3130>
   21d54:	cbnz	w21, 2228c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x324c>
   21d58:	rbit	x8, x1
   21d5c:	rbit	x9, x0
   21d60:	clz	x8, x8
   21d64:	cmp	x0, #0x0
   21d68:	clz	x9, x9
   21d6c:	add	w8, w8, #0x40
   21d70:	csel	w8, w8, w9, eq	// eq = none
   21d74:	subs	x12, x0, #0x1
   21d78:	sub	w10, w8, #0x40
   21d7c:	sbc	x11, x1, xzr
   21d80:	cmp	w10, #0x0
   21d84:	lsl	x8, x3, x8
   21d88:	lsl	x9, x3, x10
   21d8c:	csel	x8, xzr, x8, ge	// ge = tcont
   21d90:	csel	x9, x9, xzr, ge	// ge = tcont
   21d94:	and	x0, x0, x12
   21d98:	and	x1, x1, x11
   21d9c:	orr	x5, x5, x8
   21da0:	orr	x4, x4, x9
   21da4:	subs	w2, w2, #0x1
   21da8:	b.eq	217ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   21dac:	orr	x8, x0, x1
   21db0:	cbnz	x8, 21d58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d18>
   21db4:	mov	w9, #0x1                   	// #1
   21db8:	b	21d18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   21dbc:	str	x23, [x29, #144]
   21dc0:	b	20f00 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ec0>
   21dc4:	str	x23, [x29, #136]
   21dc8:	b	211c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2184>
   21dcc:	cbnz	w24, 22024 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2fe4>
   21dd0:	cbnz	w21, 2245c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x341c>
   21dd4:	ldr	x11, [x29, #216]
   21dd8:	mov	x13, x6
   21ddc:	mov	x15, x5
   21de0:	mov	x0, #0x0                   	// #0
   21de4:	mov	x1, #0x0                   	// #0
   21de8:	mov	x14, #0x1                   	// #1
   21dec:	rbit	x3, x15
   21df0:	rbit	x4, x13
   21df4:	clz	x3, x3
   21df8:	cmp	x13, #0x0
   21dfc:	clz	x4, x4
   21e00:	add	w3, w3, #0x40
   21e04:	csel	w3, w3, w4, eq	// eq = none
   21e08:	subs	x7, x13, #0x1
   21e0c:	sub	w9, w3, #0x3e
   21e10:	sbc	x10, x15, xzr
   21e14:	add	w4, w3, #0x2
   21e18:	cmp	w9, #0x0
   21e1c:	lsl	x8, x14, x9
   21e20:	csel	x8, x8, xzr, ge	// ge = tcont
   21e24:	fmov	d0, x8
   21e28:	and	x7, x13, x7
   21e2c:	and	x10, x15, x10
   21e30:	lsl	x4, x14, x4
   21e34:	csel	x4, xzr, x4, ge	// ge = tcont
   21e38:	cnt	v0.8b, v0.8b
   21e3c:	mov	x13, x7
   21e40:	mov	x15, x10
   21e44:	orr	x9, x4, x8
   21e48:	cbz	x9, 21edc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e9c>
   21e4c:	ldp	x9, x12, [x11, #64]
   21e50:	fmov	d1, x4
   21e54:	addv	b0, v0.8b
   21e58:	and	x9, x9, x4
   21e5c:	and	x12, x12, x8
   21e60:	cnt	v2.8b, v1.8b
   21e64:	orr	x9, x9, x12
   21e68:	cbnz	x9, 21edc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e9c>
   21e6c:	ldp	x9, x12, [x11, #48]
   21e70:	addv	b2, v2.8b
   21e74:	and	x12, x12, x8
   21e78:	and	x8, x9, x4
   21e7c:	umov	w4, v0.b[0]
   21e80:	fmov	d0, x12
   21e84:	cnt	v1.8b, v0.8b
   21e88:	fmov	d0, x8
   21e8c:	umov	w8, v2.b[0]
   21e90:	cnt	v0.8b, v0.8b
   21e94:	and	x4, x4, #0xff
   21e98:	addv	b1, v1.8b
   21e9c:	add	w8, w4, w8, uxtb
   21ea0:	addv	b0, v0.8b
   21ea4:	umov	w9, v1.b[0]
   21ea8:	umov	w4, v0.b[0]
   21eac:	and	x9, x9, #0xff
   21eb0:	add	w4, w9, w4, uxtb
   21eb4:	cmp	w8, w4
   21eb8:	b.ne	21edc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e9c>  // b.any
   21ebc:	sub	w8, w3, #0x40
   21ec0:	lsl	x3, x14, x3
   21ec4:	cmp	w8, #0x0
   21ec8:	lsl	x4, x14, x8
   21ecc:	csel	x3, xzr, x3, ge	// ge = tcont
   21ed0:	csel	x4, x4, xzr, ge	// ge = tcont
   21ed4:	orr	x0, x0, x3
   21ed8:	orr	x1, x1, x4
   21edc:	orr	x7, x7, x10
   21ee0:	cbnz	x7, 21dec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2dac>
   21ee4:	bic	x6, x6, x0
   21ee8:	bic	x5, x5, x1
   21eec:	b	1f424 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   21ef0:	str	w1, [x0, #24]
   21ef4:	b	2150c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24cc>
   21ef8:	str	w1, [x0, #40]
   21efc:	str	w5, [x0, #44]
   21f00:	b	1f448 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>
   21f04:	str	w0, [x1, #32]
   21f08:	mov	x0, x1
   21f0c:	b	21428 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23e8>
   21f10:	ldr	x3, [x4, #64]
   21f14:	and	x0, x6, x0
   21f18:	and	x1, x5, x1
   21f1c:	mov	w22, #0x0                   	// #0
   21f20:	and	x3, x3, x6
   21f24:	bic	x0, x0, x3
   21f28:	ldr	x3, [x4, #72]
   21f2c:	and	x3, x3, x5
   21f30:	bic	x1, x1, x3
   21f34:	b	21734 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26f4>
   21f38:	cbnz	w21, 22578 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3538>
   21f3c:	mov	x0, x6
   21f40:	mov	x1, x5
   21f44:	subs	x3, x0, #0x1
   21f48:	and	x0, x0, x3
   21f4c:	sbc	x3, x1, xzr
   21f50:	and	x1, x1, x3
   21f54:	orr	x3, x0, x1
   21f58:	cbnz	x3, 21f44 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f04>
   21f5c:	mov	x0, #0x0                   	// #0
   21f60:	mov	x1, #0x0                   	// #0
   21f64:	bic	x6, x6, x0
   21f68:	bic	x5, x5, x1
   21f6c:	b	1f424 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   21f70:	rbit	x8, x1
   21f74:	rbit	x9, x0
   21f78:	clz	x8, x8
   21f7c:	cmp	x0, #0x0
   21f80:	clz	x9, x9
   21f84:	add	w8, w8, #0x40
   21f88:	csel	w8, w8, w9, eq	// eq = none
   21f8c:	subs	x16, x0, #0x1
   21f90:	sub	w9, w8, #0x40
   21f94:	sub	w14, w8, #0x3f
   21f98:	sbc	x15, x1, xzr
   21f9c:	cmp	w9, #0x0
   21fa0:	lsl	x11, x3, x9
   21fa4:	add	w9, w8, #0x1
   21fa8:	csel	x11, x11, xzr, ge	// ge = tcont
   21fac:	sub	w17, w8, #0x3e
   21fb0:	lsl	x12, x3, x8
   21fb4:	add	w8, w8, #0x2
   21fb8:	csel	x12, xzr, x12, ge	// ge = tcont
   21fbc:	cmp	w14, #0x0
   21fc0:	lsl	x10, x3, x14
   21fc4:	csel	x10, x10, xzr, ge	// ge = tcont
   21fc8:	lsl	x9, x3, x9
   21fcc:	csel	x9, xzr, x9, ge	// ge = tcont
   21fd0:	cmp	w17, #0x0
   21fd4:	lsl	x14, x3, x17
   21fd8:	lsl	x8, x3, x8
   21fdc:	csel	x14, x14, xzr, ge	// ge = tcont
   21fe0:	csel	x8, xzr, x8, ge	// ge = tcont
   21fe4:	orr	x7, x12, x7
   21fe8:	orr	x8, x9, x8
   21fec:	orr	x6, x11, x6
   21ff0:	orr	x9, x10, x14
   21ff4:	and	x0, x0, x16
   21ff8:	and	x1, x1, x15
   21ffc:	orr	x5, x5, x12
   22000:	orr	x4, x4, x11
   22004:	orr	x7, x8, x7
   22008:	orr	x6, x9, x6
   2200c:	subs	w2, w2, #0x1
   22010:	b.eq	217ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   22014:	orr	x8, x0, x1
   22018:	cbnz	x8, 21f70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f30>
   2201c:	mov	w9, #0x1                   	// #1
   22020:	b	21d18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   22024:	cbnz	w21, 22680 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3640>
   22028:	ldr	x10, [x29, #216]
   2202c:	mov	x13, x6
   22030:	mov	x15, x5
   22034:	mov	x0, #0x0                   	// #0
   22038:	mov	x1, #0x0                   	// #0
   2203c:	mov	x14, #0x1                   	// #1
   22040:	rbit	x3, x15
   22044:	rbit	x4, x13
   22048:	clz	x3, x3
   2204c:	cmp	x13, #0x0
   22050:	clz	x4, x4
   22054:	add	w3, w3, #0x40
   22058:	csel	w3, w3, w4, eq	// eq = none
   2205c:	subs	x4, x13, #0x1
   22060:	sub	w7, w3, #0x3f
   22064:	add	w8, w3, #0x1
   22068:	sbc	x11, x15, xzr
   2206c:	sub	w16, w3, #0x3e
   22070:	cmp	w7, #0x0
   22074:	lsl	x12, x14, x7
   22078:	add	w7, w3, #0x2
   2207c:	csel	x12, x12, xzr, ge	// ge = tcont
   22080:	lsl	x8, x14, x8
   22084:	csel	x8, xzr, x8, ge	// ge = tcont
   22088:	cmp	w16, #0x0
   2208c:	lsl	x9, x14, x16
   22090:	lsl	x7, x14, x7
   22094:	csel	x9, x9, xzr, ge	// ge = tcont
   22098:	csel	x7, xzr, x7, ge	// ge = tcont
   2209c:	orr	x9, x12, x9
   220a0:	orr	x7, x8, x7
   220a4:	fmov	d0, x9
   220a8:	fmov	d1, x7
   220ac:	and	x4, x13, x4
   220b0:	and	x11, x15, x11
   220b4:	mov	x13, x4
   220b8:	orr	v4.8b, v1.8b, v0.8b
   220bc:	cnt	v2.8b, v0.8b
   220c0:	mov	x15, x11
   220c4:	cnt	v3.8b, v1.8b
   220c8:	fmov	x7, d4
   220cc:	cbz	x7, 2215c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x311c>
   220d0:	fmov	x9, d1
   220d4:	addv	b2, v2.8b
   220d8:	ldp	x7, x8, [x10, #64]
   220dc:	addv	b3, v3.8b
   220e0:	and	x7, x7, x9
   220e4:	fmov	x9, d0
   220e8:	and	x8, x8, x9
   220ec:	orr	x7, x7, x8
   220f0:	cbnz	x7, 2215c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x311c>
   220f4:	ldr	d4, [x10, #56]
   220f8:	umov	w7, v2.b[0]
   220fc:	umov	w8, v3.b[0]
   22100:	and	v0.8b, v4.8b, v0.8b
   22104:	ldr	d4, [x10, #48]
   22108:	and	x7, x7, #0xff
   2210c:	add	w8, w7, w8, uxtb
   22110:	and	v1.8b, v4.8b, v1.8b
   22114:	cnt	v0.8b, v0.8b
   22118:	cnt	v1.8b, v1.8b
   2211c:	addv	b0, v0.8b
   22120:	addv	b1, v1.8b
   22124:	umov	w9, v0.b[0]
   22128:	umov	w7, v1.b[0]
   2212c:	and	x9, x9, #0xff
   22130:	add	w7, w9, w7, uxtb
   22134:	cmp	w8, w7
   22138:	b.ne	2215c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x311c>  // b.any
   2213c:	sub	w8, w3, #0x40
   22140:	lsl	x3, x14, x3
   22144:	cmp	w8, #0x0
   22148:	lsl	x7, x14, x8
   2214c:	csel	x3, xzr, x3, ge	// ge = tcont
   22150:	csel	x7, x7, xzr, ge	// ge = tcont
   22154:	orr	x0, x0, x3
   22158:	orr	x1, x1, x7
   2215c:	orr	x4, x4, x11
   22160:	cbnz	x4, 22040 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3000>
   22164:	bic	x6, x6, x0
   22168:	bic	x5, x5, x1
   2216c:	b	1f424 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   22170:	cbnz	w21, 221fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x31bc>
   22174:	rbit	x8, x1
   22178:	rbit	x9, x0
   2217c:	clz	x8, x8
   22180:	cmp	x0, #0x0
   22184:	clz	x9, x9
   22188:	add	w8, w8, #0x40
   2218c:	csel	w8, w8, w9, eq	// eq = none
   22190:	subs	x15, x0, #0x1
   22194:	sub	w9, w8, #0x40
   22198:	sub	w12, w8, #0x3f
   2219c:	sbc	x14, x1, xzr
   221a0:	lsl	x11, x3, x8
   221a4:	cmp	w9, #0x0
   221a8:	add	w8, w8, #0x1
   221ac:	lsl	x10, x3, x9
   221b0:	csel	x11, xzr, x11, ge	// ge = tcont
   221b4:	csel	x10, x10, xzr, ge	// ge = tcont
   221b8:	cmp	w12, #0x0
   221bc:	lsl	x9, x3, x12
   221c0:	csel	x9, x9, xzr, ge	// ge = tcont
   221c4:	lsl	x8, x3, x8
   221c8:	csel	x8, xzr, x8, ge	// ge = tcont
   221cc:	and	x0, x0, x15
   221d0:	and	x1, x1, x14
   221d4:	orr	x5, x5, x11
   221d8:	orr	x4, x4, x10
   221dc:	orr	x7, x7, x8
   221e0:	orr	x6, x6, x9
   221e4:	subs	w2, w2, #0x1
   221e8:	b.eq	217ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   221ec:	orr	x8, x0, x1
   221f0:	cbnz	x8, 22174 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3134>
   221f4:	mov	w9, #0x1                   	// #1
   221f8:	b	21d18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   221fc:	rbit	x8, x1
   22200:	rbit	x9, x0
   22204:	clz	x8, x8
   22208:	cmp	x0, #0x0
   2220c:	clz	x9, x9
   22210:	add	w8, w8, #0x40
   22214:	csel	w8, w8, w9, eq	// eq = none
   22218:	subs	x15, x0, #0x1
   2221c:	sub	w9, w8, #0x40
   22220:	sub	w12, w8, #0x3f
   22224:	sbc	x14, x1, xzr
   22228:	lsl	x11, x3, x8
   2222c:	cmp	w9, #0x0
   22230:	add	w8, w8, #0x1
   22234:	csel	x11, xzr, x11, ge	// ge = tcont
   22238:	lsl	x10, x3, x9
   2223c:	csel	x10, x10, xzr, ge	// ge = tcont
   22240:	cmp	w12, #0x0
   22244:	lsl	x9, x3, x12
   22248:	csel	x9, x9, xzr, ge	// ge = tcont
   2224c:	lsl	x8, x3, x8
   22250:	csel	x8, xzr, x8, ge	// ge = tcont
   22254:	orr	x8, x8, x11
   22258:	orr	x9, x9, x10
   2225c:	and	x0, x0, x15
   22260:	and	x1, x1, x14
   22264:	orr	x5, x5, x11
   22268:	orr	x4, x4, x10
   2226c:	orr	x7, x7, x8
   22270:	orr	x6, x6, x9
   22274:	subs	w2, w2, #0x1
   22278:	b.eq	217ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   2227c:	orr	x8, x0, x1
   22280:	cbnz	x8, 221fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x31bc>
   22284:	mov	w9, #0x1                   	// #1
   22288:	b	21d18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   2228c:	rbit	x8, x1
   22290:	rbit	x9, x0
   22294:	clz	x8, x8
   22298:	cmp	x0, #0x0
   2229c:	clz	x9, x9
   222a0:	add	w8, w8, #0x40
   222a4:	csel	w8, w8, w9, eq	// eq = none
   222a8:	subs	x12, x0, #0x1
   222ac:	sub	w10, w8, #0x40
   222b0:	sbc	x11, x1, xzr
   222b4:	cmp	w10, #0x0
   222b8:	lsl	x8, x3, x8
   222bc:	lsl	x9, x3, x10
   222c0:	csel	x8, xzr, x8, ge	// ge = tcont
   222c4:	csel	x9, x9, xzr, ge	// ge = tcont
   222c8:	and	x0, x0, x12
   222cc:	and	x1, x1, x11
   222d0:	orr	x5, x5, x8
   222d4:	orr	x4, x4, x9
   222d8:	orr	x7, x7, x8
   222dc:	orr	x6, x6, x9
   222e0:	subs	w2, w2, #0x1
   222e4:	b.eq	217ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   222e8:	orr	x8, x0, x1
   222ec:	cbnz	x8, 2228c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x324c>
   222f0:	mov	w9, #0x1                   	// #1
   222f4:	b	21d18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   222f8:	cbnz	w21, 22384 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3344>
   222fc:	rbit	x8, x1
   22300:	rbit	x9, x0
   22304:	clz	x8, x8
   22308:	cmp	x0, #0x0
   2230c:	clz	x9, x9
   22310:	add	w8, w8, #0x40
   22314:	csel	w8, w8, w9, eq	// eq = none
   22318:	subs	x15, x0, #0x1
   2231c:	sub	w9, w8, #0x40
   22320:	sub	w12, w8, #0x3e
   22324:	sbc	x14, x1, xzr
   22328:	lsl	x11, x3, x8
   2232c:	cmp	w9, #0x0
   22330:	add	w8, w8, #0x2
   22334:	lsl	x10, x3, x9
   22338:	csel	x11, xzr, x11, ge	// ge = tcont
   2233c:	csel	x10, x10, xzr, ge	// ge = tcont
   22340:	cmp	w12, #0x0
   22344:	lsl	x9, x3, x12
   22348:	csel	x9, x9, xzr, ge	// ge = tcont
   2234c:	lsl	x8, x3, x8
   22350:	csel	x8, xzr, x8, ge	// ge = tcont
   22354:	and	x0, x0, x15
   22358:	and	x1, x1, x14
   2235c:	orr	x5, x5, x11
   22360:	orr	x4, x4, x10
   22364:	orr	x7, x7, x8
   22368:	orr	x6, x6, x9
   2236c:	subs	w2, w2, #0x1
   22370:	b.eq	217ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   22374:	orr	x8, x0, x1
   22378:	cbnz	x8, 222fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32bc>
   2237c:	mov	w9, #0x1                   	// #1
   22380:	b	21d18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   22384:	rbit	x8, x1
   22388:	rbit	x9, x0
   2238c:	clz	x8, x8
   22390:	cmp	x0, #0x0
   22394:	clz	x9, x9
   22398:	add	w8, w8, #0x40
   2239c:	csel	w8, w8, w9, eq	// eq = none
   223a0:	subs	x15, x0, #0x1
   223a4:	sub	w9, w8, #0x40
   223a8:	sub	w12, w8, #0x3e
   223ac:	sbc	x14, x1, xzr
   223b0:	lsl	x11, x3, x8
   223b4:	cmp	w9, #0x0
   223b8:	add	w8, w8, #0x2
   223bc:	csel	x11, xzr, x11, ge	// ge = tcont
   223c0:	lsl	x10, x3, x9
   223c4:	csel	x10, x10, xzr, ge	// ge = tcont
   223c8:	cmp	w12, #0x0
   223cc:	lsl	x9, x3, x12
   223d0:	csel	x9, x9, xzr, ge	// ge = tcont
   223d4:	lsl	x8, x3, x8
   223d8:	csel	x8, xzr, x8, ge	// ge = tcont
   223dc:	orr	x8, x8, x11
   223e0:	orr	x9, x9, x10
   223e4:	and	x0, x0, x15
   223e8:	and	x1, x1, x14
   223ec:	orr	x5, x5, x11
   223f0:	orr	x4, x4, x10
   223f4:	orr	x7, x7, x8
   223f8:	orr	x6, x6, x9
   223fc:	subs	w2, w2, #0x1
   22400:	b.eq	217ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   22404:	orr	x8, x0, x1
   22408:	cbnz	x8, 22384 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3344>
   2240c:	mov	w9, #0x1                   	// #1
   22410:	b	21d18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   22414:	str	w1, [x0, #32]
   22418:	str	w4, [x0, #36]
   2241c:	b	21b54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b14>
   22420:	str	w1, [x0, #24]
   22424:	str	w4, [x0, #28]
   22428:	b	21c40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c00>
   2242c:	ldr	x1, [x29, #248]
   22430:	str	w0, [x2, #4]
   22434:	ldr	w0, [x1, #2192]
   22438:	add	w0, w0, #0x1
   2243c:	str	w0, [x1, #2192]
   22440:	b	211c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2184>
   22444:	ldr	x1, [x29, #248]
   22448:	str	w0, [x2, #4]
   2244c:	ldr	w0, [x1, #2192]
   22450:	add	w0, w0, #0x1
   22454:	str	w0, [x1, #2192]
   22458:	b	20f00 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ec0>
   2245c:	ldr	x8, [x29, #216]
   22460:	mov	x10, x6
   22464:	mov	x16, x5
   22468:	mov	x0, #0x0                   	// #0
   2246c:	mov	x1, #0x0                   	// #0
   22470:	mov	x18, #0x1                   	// #1
   22474:	ldp	x13, x17, [x8, #64]
   22478:	rbit	x3, x16
   2247c:	rbit	x4, x10
   22480:	clz	x3, x3
   22484:	cmp	x10, #0x0
   22488:	clz	x4, x4
   2248c:	add	w3, w3, #0x40
   22490:	csel	w3, w3, w4, eq	// eq = none
   22494:	subs	x7, x10, #0x1
   22498:	sub	w4, w3, #0x40
   2249c:	sub	w12, w3, #0x3e
   224a0:	sbc	x14, x16, xzr
   224a4:	cmp	w4, #0x0
   224a8:	lsl	x9, x18, x4
   224ac:	csel	x9, x9, xzr, ge	// ge = tcont
   224b0:	lsl	x11, x18, x3
   224b4:	csel	x11, xzr, x11, ge	// ge = tcont
   224b8:	cmp	w12, #0x0
   224bc:	lsl	x4, x18, x12
   224c0:	add	w3, w3, #0x2
   224c4:	csel	x4, x4, xzr, ge	// ge = tcont
   224c8:	orr	x4, x4, x9
   224cc:	fmov	d0, x4
   224d0:	lsl	x3, x18, x3
   224d4:	csel	x3, xzr, x3, ge	// ge = tcont
   224d8:	orr	x3, x3, x11
   224dc:	cnt	v3.8b, v0.8b
   224e0:	fmov	d0, x3
   224e4:	and	x7, x10, x7
   224e8:	and	x14, x16, x14
   224ec:	and	x12, x13, x3
   224f0:	and	x15, x17, x4
   224f4:	cnt	v2.8b, v0.8b
   224f8:	mov	x10, x7
   224fc:	mov	x16, x14
   22500:	orr	x12, x12, x15
   22504:	cbnz	x12, 22564 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3524>
   22508:	ldp	x12, x15, [x8, #48]
   2250c:	addv	b3, v3.8b
   22510:	addv	b2, v2.8b
   22514:	and	x4, x15, x4
   22518:	fmov	d0, x4
   2251c:	and	x3, x12, x3
   22520:	cnt	v1.8b, v0.8b
   22524:	fmov	d0, x3
   22528:	umov	w3, v3.b[0]
   2252c:	cnt	v0.8b, v0.8b
   22530:	umov	w4, v2.b[0]
   22534:	addv	b1, v1.8b
   22538:	and	x3, x3, #0xff
   2253c:	addv	b0, v0.8b
   22540:	add	w4, w3, w4, uxtb
   22544:	umov	w12, v1.b[0]
   22548:	umov	w3, v0.b[0]
   2254c:	and	x12, x12, #0xff
   22550:	add	w3, w12, w3, uxtb
   22554:	cmp	w4, w3
   22558:	b.ne	22564 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3524>  // b.any
   2255c:	orr	x0, x0, x11
   22560:	orr	x1, x1, x9
   22564:	orr	x7, x7, x14
   22568:	cbnz	x7, 22478 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3438>
   2256c:	bic	x6, x6, x0
   22570:	bic	x5, x5, x1
   22574:	b	1f424 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   22578:	ldr	x0, [x29, #152]
   2257c:	mov	x12, x6
   22580:	ldr	x10, [x29, #216]
   22584:	mov	x14, x5
   22588:	mov	x1, #0x0                   	// #0
   2258c:	mov	x15, #0x1                   	// #1
   22590:	ldr	x16, [x0, #4736]
   22594:	ldr	x17, [x0, #4744]
   22598:	mov	x0, #0x0                   	// #0
   2259c:	rbit	x3, x14
   225a0:	rbit	x4, x12
   225a4:	clz	x3, x3
   225a8:	cmp	x12, #0x0
   225ac:	clz	x4, x4
   225b0:	add	w3, w3, #0x40
   225b4:	csel	w3, w3, w4, eq	// eq = none
   225b8:	subs	x4, x12, #0x1
   225bc:	sub	w7, w3, #0x40
   225c0:	sbc	x13, x14, xzr
   225c4:	cmp	w7, #0x0
   225c8:	lsl	x3, x15, x3
   225cc:	lsl	x11, x15, x7
   225d0:	csel	x11, x11, xzr, ge	// ge = tcont
   225d4:	fmov	d0, x11
   225d8:	csel	x3, xzr, x3, ge	// ge = tcont
   225dc:	and	x4, x12, x4
   225e0:	and	x13, x14, x13
   225e4:	cnt	v3.8b, v0.8b
   225e8:	fmov	d0, x3
   225ec:	and	x7, x3, x16
   225f0:	and	x8, x11, x17
   225f4:	mov	x12, x4
   225f8:	cnt	v2.8b, v0.8b
   225fc:	mov	x14, x13
   22600:	orr	x7, x7, x8
   22604:	cbnz	x7, 22664 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3624>
   22608:	ldp	x7, x8, [x10, #48]
   2260c:	addv	b3, v3.8b
   22610:	addv	b2, v2.8b
   22614:	and	x8, x8, x11
   22618:	fmov	d0, x8
   2261c:	and	x7, x7, x3
   22620:	cnt	v1.8b, v0.8b
   22624:	fmov	d0, x7
   22628:	umov	w7, v3.b[0]
   2262c:	cnt	v0.8b, v0.8b
   22630:	umov	w8, v2.b[0]
   22634:	addv	b1, v1.8b
   22638:	and	x7, x7, #0xff
   2263c:	addv	b0, v0.8b
   22640:	add	w8, w7, w8, uxtb
   22644:	umov	w9, v1.b[0]
   22648:	umov	w7, v0.b[0]
   2264c:	and	x9, x9, #0xff
   22650:	add	w7, w9, w7, uxtb
   22654:	cmp	w8, w7
   22658:	b.ne	22664 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3624>  // b.any
   2265c:	orr	x0, x0, x3
   22660:	orr	x1, x1, x11
   22664:	orr	x4, x4, x13
   22668:	cbnz	x4, 2259c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x355c>
   2266c:	bic	x6, x6, x0
   22670:	bic	x5, x5, x1
   22674:	b	1f424 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   22678:	str	wzr, [x29, #116]
   2267c:	b	21910 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28d0>
   22680:	ldr	x10, [x29, #216]
   22684:	mov	x18, x6
   22688:	mov	x22, x5
   2268c:	mov	x0, #0x0                   	// #0
   22690:	mov	x1, #0x0                   	// #0
   22694:	mov	x12, #0x1                   	// #1
   22698:	ldp	x13, x17, [x10, #64]
   2269c:	rbit	x3, x22
   226a0:	rbit	x4, x18
   226a4:	clz	x3, x3
   226a8:	cmp	x18, #0x0
   226ac:	clz	x4, x4
   226b0:	add	w3, w3, #0x40
   226b4:	csel	w3, w3, w4, eq	// eq = none
   226b8:	subs	x14, x18, #0x1
   226bc:	sub	w4, w3, #0x40
   226c0:	sub	w15, w3, #0x3e
   226c4:	sbc	x8, x22, xzr
   226c8:	add	w7, w3, #0x2
   226cc:	cmp	w4, #0x0
   226d0:	sub	w16, w3, #0x3f
   226d4:	lsl	x9, x12, x4
   226d8:	csel	x9, x9, xzr, ge	// ge = tcont
   226dc:	lsl	x11, x12, x3
   226e0:	csel	x11, xzr, x11, ge	// ge = tcont
   226e4:	cmp	w15, #0x0
   226e8:	lsl	x4, x12, x15
   226ec:	lsl	x7, x12, x7
   226f0:	csel	x4, x4, xzr, ge	// ge = tcont
   226f4:	csel	x7, xzr, x7, ge	// ge = tcont
   226f8:	cmp	w16, #0x0
   226fc:	add	w3, w3, #0x1
   22700:	lsl	x15, x12, x16
   22704:	csel	x15, x15, xzr, ge	// ge = tcont
   22708:	and	x14, x18, x14
   2270c:	orr	x4, x4, x15
   22710:	lsl	x3, x12, x3
   22714:	orr	x4, x4, x9
   22718:	csel	x3, xzr, x3, ge	// ge = tcont
   2271c:	fmov	d0, x4
   22720:	orr	x3, x7, x3
   22724:	orr	x3, x3, x11
   22728:	and	x8, x22, x8
   2272c:	cnt	v3.8b, v0.8b
   22730:	fmov	d0, x3
   22734:	and	x7, x13, x3
   22738:	and	x15, x17, x4
   2273c:	cnt	v2.8b, v0.8b
   22740:	mov	x18, x14
   22744:	mov	x22, x8
   22748:	orr	x7, x7, x15
   2274c:	cbnz	x7, 227ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x376c>
   22750:	ldp	x7, x15, [x10, #48]
   22754:	addv	b3, v3.8b
   22758:	addv	b2, v2.8b
   2275c:	and	x4, x15, x4
   22760:	fmov	d0, x4
   22764:	and	x3, x7, x3
   22768:	cnt	v1.8b, v0.8b
   2276c:	fmov	d0, x3
   22770:	umov	w4, v3.b[0]
   22774:	cnt	v0.8b, v0.8b
   22778:	umov	w3, v2.b[0]
   2277c:	addv	b1, v1.8b
   22780:	and	x4, x4, #0xff
   22784:	addv	b0, v0.8b
   22788:	add	w3, w4, w3, uxtb
   2278c:	umov	w7, v1.b[0]
   22790:	umov	w4, v0.b[0]
   22794:	and	x7, x7, #0xff
   22798:	add	w4, w7, w4, uxtb
   2279c:	cmp	w4, w3
   227a0:	b.ne	227ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x376c>  // b.any
   227a4:	orr	x0, x0, x11
   227a8:	orr	x1, x1, x9
   227ac:	orr	x8, x14, x8
   227b0:	cbnz	x8, 2269c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x365c>
   227b4:	bic	x6, x6, x0
   227b8:	bic	x5, x5, x1
   227bc:	b	1f424 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   227c0:	ldr	x8, [x29, #216]
   227c4:	mov	x10, x6
   227c8:	mov	x16, x5
   227cc:	mov	x0, #0x0                   	// #0
   227d0:	mov	x1, #0x0                   	// #0
   227d4:	mov	x18, #0x1                   	// #1
   227d8:	ldp	x13, x17, [x8, #64]
   227dc:	rbit	x3, x16
   227e0:	rbit	x4, x10
   227e4:	clz	x3, x3
   227e8:	cmp	x10, #0x0
   227ec:	clz	x4, x4
   227f0:	add	w3, w3, #0x40
   227f4:	csel	w3, w3, w4, eq	// eq = none
   227f8:	subs	x7, x10, #0x1
   227fc:	sub	w4, w3, #0x40
   22800:	sub	w12, w3, #0x3f
   22804:	sbc	x14, x16, xzr
   22808:	cmp	w4, #0x0
   2280c:	lsl	x9, x18, x4
   22810:	csel	x9, x9, xzr, ge	// ge = tcont
   22814:	lsl	x11, x18, x3
   22818:	csel	x11, xzr, x11, ge	// ge = tcont
   2281c:	cmp	w12, #0x0
   22820:	lsl	x4, x18, x12
   22824:	add	w3, w3, #0x1
   22828:	csel	x4, x4, xzr, ge	// ge = tcont
   2282c:	orr	x4, x4, x9
   22830:	fmov	d0, x4
   22834:	lsl	x3, x18, x3
   22838:	csel	x3, xzr, x3, ge	// ge = tcont
   2283c:	orr	x3, x3, x11
   22840:	cnt	v3.8b, v0.8b
   22844:	fmov	d0, x3
   22848:	and	x7, x10, x7
   2284c:	and	x14, x16, x14
   22850:	and	x12, x13, x3
   22854:	and	x15, x17, x4
   22858:	cnt	v2.8b, v0.8b
   2285c:	mov	x10, x7
   22860:	mov	x16, x14
   22864:	orr	x12, x12, x15
   22868:	cbnz	x12, 228c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3888>
   2286c:	ldp	x12, x15, [x8, #48]
   22870:	addv	b3, v3.8b
   22874:	addv	b2, v2.8b
   22878:	and	x4, x15, x4
   2287c:	fmov	d0, x4
   22880:	and	x3, x12, x3
   22884:	cnt	v1.8b, v0.8b
   22888:	fmov	d0, x3
   2288c:	umov	w3, v3.b[0]
   22890:	cnt	v0.8b, v0.8b
   22894:	umov	w4, v2.b[0]
   22898:	addv	b1, v1.8b
   2289c:	and	x3, x3, #0xff
   228a0:	addv	b0, v0.8b
   228a4:	add	w4, w3, w4, uxtb
   228a8:	umov	w12, v1.b[0]
   228ac:	umov	w3, v0.b[0]
   228b0:	and	x12, x12, #0xff
   228b4:	add	w3, w12, w3, uxtb
   228b8:	cmp	w4, w3
   228bc:	b.ne	228c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3888>  // b.any
   228c0:	orr	x0, x0, x11
   228c4:	orr	x1, x1, x9
   228c8:	orr	x7, x7, x14
   228cc:	cbnz	x7, 227dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x379c>
   228d0:	b	1f41c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3dc>
   228d4:	nop
