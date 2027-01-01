000000000001a300 <simpler::hbg::prg::Executor::boot()>:
   1a300:	sub	sp, sp, #0x30
   1a304:	add	x1, x0, #0x6c0
   1a308:	mvni	v0.2s, #0x0
   1a30c:	mov	w3, #0xffffffff            	// #-1
   1a310:	stp	x29, x30, [sp, #32]
   1a314:	add	x29, sp, #0x20
   1a318:	ldr	x7, [x0, #8]
   1a31c:	stp	xzr, xzr, [x1]
   1a320:	stp	xzr, xzr, [x1, #16]
   1a324:	stp	xzr, xzr, [x1, #32]
   1a328:	stp	xzr, xzr, [x1, #48]
   1a32c:	stp	xzr, xzr, [x1, #64]
   1a330:	stp	xzr, xzr, [x1, #80]
   1a334:	str	w3, [x0, #448]
   1a338:	str	d0, [x0, #1768]
   1a33c:	ldr	w4, [x7, #12]
   1a340:	str	w3, [x0, #512]
   1a344:	cbz	w4, 1a38c <simpler::hbg::prg::Executor::boot()+0x8c>
   1a348:	add	w4, w4, w3
   1a34c:	add	x5, x0, #0x300
   1a350:	mov	w6, #0xc0                  	// #192
   1a354:	ldr	x2, [x0, #144]
   1a358:	add	x1, x0, #0x240
   1a35c:	umaddl	x4, w4, w6, x5
   1a360:	stp	xzr, xzr, [x2]
   1a364:	add	x1, x1, #0xc0
   1a368:	stp	xzr, xzr, [x2, #16]
   1a36c:	add	x2, x2, #0x40
   1a370:	stp	xzr, xzr, [x2, #-32]
   1a374:	stp	xzr, xzr, [x2, #-16]
   1a378:	stur	w3, [x1, #-192]
   1a37c:	stur	w3, [x1, #-128]
   1a380:	stur	w3, [x1, #-64]
   1a384:	cmp	x4, x1
   1a388:	b.ne	1a360 <simpler::hbg::prg::Executor::boot()+0x60>  // b.any
   1a38c:	add	x1, x0, #0xc0
   1a390:	str	wzr, [x1]
   1a394:	ldr	w2, [x0, #172]
   1a398:	add	x3, x0, #0x100
   1a39c:	ldr	w1, [x7, #44]
   1a3a0:	cmp	w1, w2
   1a3a4:	csel	w1, w1, w2, ls	// ls = plast
   1a3a8:	str	w1, [x3]
   1a3ac:	add	x1, x0, #0x140
   1a3b0:	str	wzr, [x1]
   1a3b4:	add	x1, x0, #0x180
   1a3b8:	str	wzr, [x1]
   1a3bc:	add	x1, x0, #0x184
   1a3c0:	str	wzr, [x1]
   1a3c4:	add	x1, x0, #0x188
   1a3c8:	str	wzr, [x1]
   1a3cc:	ldr	w2, [x0, #176]
   1a3d0:	ldr	w3, [x7, #148]
   1a3d4:	ldr	x1, [x0, #8]
   1a3d8:	ldrb	w4, [x7, #28]
   1a3dc:	ldp	w5, w6, [x7, #16]
   1a3e0:	str	w2, [sp, #8]
   1a3e4:	str	w3, [sp, #16]
   1a3e8:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1a3ec:	mov	w3, #0x5a                  	// #90
   1a3f0:	add	x2, x2, #0x222
   1a3f4:	ldr	w7, [x0, #168]
   1a3f8:	ldr	w0, [x1, #12]
   1a3fc:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1a400:	str	w0, [sp]
   1a404:	add	x1, x1, #0x238
   1a408:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x7e8>
   1a40c:	add	x0, x0, #0x680
   1a410:	bl	17ba0 <unified_log_info>
   1a414:	ldp	x29, x30, [sp, #32]
   1a418:	add	sp, sp, #0x30
   1a41c:	ret
000000000001a420 <simpler::hbg::prg::Executor::initialize(unsigned int)>:
   1a420:	stp	x29, x30, [sp, #-48]!
   1a424:	mov	x2, #0x140                 	// #320
   1a428:	mov	x29, sp
   1a42c:	stp	x19, x20, [sp, #16]
   1a430:	mov	x19, x0
   1a434:	stp	x21, x22, [sp, #32]
   1a438:	mov	w21, w1
   1a43c:	add	x0, x21, x21, lsl #2
   1a440:	adrp	x1, 41000 <aicpu_execute::__FUNCTION__+0x7e8>
   1a444:	add	x0, x19, x0, lsl #6
   1a448:	add	x1, x1, #0x680
   1a44c:	add	x1, x1, #0x40
   1a450:	add	x0, x0, #0x740
   1a454:	bl	8f60 <memcpy@plt>
   1a458:	ldr	x22, [x19, #8]
   1a45c:	mov	x20, x21
   1a460:	ldr	w0, [x22, #12]
   1a464:	cmp	w21, w0
   1a468:	b.cs	1a49c <simpler::hbg::prg::Executor::initialize(unsigned int)+0x7c>  // b.hs, b.nlast
   1a46c:	ldr	w1, [x22, #112]
   1a470:	lsl	x21, x21, #1
   1a474:	ldr	x0, [x19, #104]
   1a478:	mov	w2, w1
   1a47c:	mul	x21, x21, x2
   1a480:	cbz	w1, 1a49c <simpler::hbg::prg::Executor::initialize(unsigned int)+0x7c>
   1a484:	sub	w2, w1, #0x1
   1a488:	add	x0, x0, x21
   1a48c:	add	x2, x2, #0x1
   1a490:	mov	w1, #0x0                   	// #0
   1a494:	lsl	x2, x2, #1
   1a498:	bl	9080 <memset@plt>
   1a49c:	ldr	w3, [x22, #44]
   1a4a0:	add	w1, w20, #0x1
   1a4a4:	ldr	w0, [x19, #168]
   1a4a8:	umull	x2, w3, w20
   1a4ac:	umull	x1, w1, w3
   1a4b0:	udiv	x2, x2, x0
   1a4b4:	udiv	x1, x1, x0
   1a4b8:	cmp	w2, w1
   1a4bc:	b.cs	1a680 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x260>  // b.hs, b.nlast
   1a4c0:	and	x0, x2, #0xffffffff
   1a4c4:	sub	w11, w1, #0x1
   1a4c8:	sub	w11, w11, w2
   1a4cc:	add	x14, x0, #0x1
   1a4d0:	lsl	x12, x0, #2
   1a4d4:	add	x11, x11, x14
   1a4d8:	add	x9, x12, x0
   1a4dc:	add	x13, x0, x0, lsl #1
   1a4e0:	add	x11, x11, x11, lsl #2
   1a4e4:	lsl	x9, x9, #2
   1a4e8:	lsl	x10, x0, #6
   1a4ec:	lsl	x13, x13, #3
   1a4f0:	lsl	x11, x11, #2
   1a4f4:	mov	w8, #0x2c                  	// #44
   1a4f8:	mov	w15, #0x1                   	// #1
   1a4fc:	ldr	x2, [x19, #24]
   1a500:	ldr	x1, [x19, #136]
   1a504:	add	x2, x2, x9
   1a508:	ldr	x3, [x19, #112]
   1a50c:	add	x4, x1, x10
   1a510:	str	xzr, [x1, x10]
   1a514:	ldr	w1, [x2, #16]
   1a518:	cmp	w1, #0x0
   1a51c:	cset	w1, eq	// eq = none
   1a520:	str	w1, [x4, #8]
   1a524:	strb	wzr, [x3, x0]
   1a528:	ldr	x4, [x19, #64]
   1a52c:	cbz	x4, 1a620 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x200>
   1a530:	add	x4, x4, x13
   1a534:	ldr	w0, [x2, #12]
   1a538:	mov	w6, #0xffffffff            	// #-1
   1a53c:	ldr	w7, [x4, #4]
   1a540:	sub	w0, w0, #0x1
   1a544:	add	w5, w7, w0
   1a548:	cmn	w0, #0x1
   1a54c:	b.eq	1a580 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x160>  // b.none
   1a550:	ldr	x1, [x19, #32]
   1a554:	ldr	w3, [x2, #8]
   1a558:	ldr	x16, [x19, #96]
   1a55c:	add	w3, w0, w3
   1a560:	umaddl	x1, w5, w8, x1
   1a564:	ldr	w1, [x1, #20]
   1a568:	cbz	w1, 1a600 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1e0>
   1a56c:	str	w1, [x16, x3, lsl #2]
   1a570:	sub	w0, w0, #0x1
   1a574:	add	w5, w7, w0
   1a578:	cmn	w0, #0x1
   1a57c:	b.ne	1a550 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x130>  // b.any
   1a580:	ldr	w0, [x4, #16]
   1a584:	cbz	w0, 1a5d0 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1b0>
   1a588:	ldp	x16, x5, [x19, #88]
   1a58c:	mov	w3, #0x0                   	// #0
   1a590:	ldr	w1, [x4, #12]
   1a594:	ldr	w0, [x2, #8]
   1a598:	add	w1, w3, w1
   1a59c:	add	w3, w3, #0x1
   1a5a0:	lsl	x1, x1, #3
   1a5a4:	sub	w0, w0, w7
   1a5a8:	add	x17, x16, x1
   1a5ac:	ldr	w1, [x16, x1]
   1a5b0:	ldr	w17, [x17, #4]
   1a5b4:	add	w0, w0, w1
   1a5b8:	ldr	w1, [x5, x0, lsl #2]
   1a5bc:	add	w1, w1, w17
   1a5c0:	str	w1, [x5, x0, lsl #2]
   1a5c4:	ldr	w0, [x4, #16]
   1a5c8:	cmp	w0, w3
   1a5cc:	b.hi	1a590 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x170>  // b.pmore
   1a5d0:	ldr	x1, [x19, #120]
   1a5d4:	add	x9, x9, #0x14
   1a5d8:	add	x10, x10, #0x40
   1a5dc:	mov	x0, x14
   1a5e0:	add	x13, x13, #0x18
   1a5e4:	cmp	x9, x11
   1a5e8:	str	w6, [x1, x12]
   1a5ec:	add	x12, x12, #0x4
   1a5f0:	b.eq	1a680 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x260>  // b.none
   1a5f4:	add	x14, x14, #0x1
   1a5f8:	b	1a4fc <simpler::hbg::prg::Executor::initialize(unsigned int)+0xdc>
   1a5fc:	nop
   1a600:	str	w15, [x16, x3, lsl #2]
   1a604:	ldr	x3, [x19, #128]
   1a608:	ldr	w1, [x2, #8]
   1a60c:	add	w1, w0, w1
   1a610:	str	w6, [x3, x1, lsl #2]
   1a614:	mov	w6, w5
   1a618:	b	1a540 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x120>
   1a61c:	nop
   1a620:	ldr	x1, [x19, #24]
   1a624:	mov	w6, #0xffffffff            	// #-1
   1a628:	ldr	w0, [x2, #12]
   1a62c:	add	x1, x1, x9
   1a630:	ldr	w16, [x1, #8]
   1a634:	b	1a66c <simpler::hbg::prg::Executor::initialize(unsigned int)+0x24c>
   1a638:	ldr	x3, [x19, #32]
   1a63c:	ldr	w1, [x2, #8]
   1a640:	ldr	x7, [x19, #96]
   1a644:	add	w1, w0, w1
   1a648:	ldr	x5, [x19, #128]
   1a64c:	umaddl	x3, w4, w8, x3
   1a650:	ldr	w3, [x3, #20]
   1a654:	add	w3, w3, #0x1
   1a658:	str	w3, [x7, x1, lsl #2]
   1a65c:	ldr	w1, [x2, #8]
   1a660:	add	w1, w0, w1
   1a664:	str	w6, [x5, x1, lsl #2]
   1a668:	mov	w6, w4
   1a66c:	sub	w0, w0, #0x1
   1a670:	add	w4, w0, w16
   1a674:	cmn	w0, #0x1
   1a678:	b.ne	1a638 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x218>  // b.any
   1a67c:	b	1a5d0 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1b0>
   1a680:	ldp	x19, x20, [sp, #16]
   1a684:	ldp	x21, x22, [sp, #32]
   1a688:	ldp	x29, x30, [sp], #48
   1a68c:	ret
000000000001a690 <simpler::hbg::prg::Executor::reader() const>:
   1a690:	ldr	x0, [x0, #8]
   1a694:	ldp	w2, w1, [x0, #140]
   1a698:	add	x0, x0, x2
   1a69c:	ret
000000000001a6a0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)>:
   1a6a0:	stp	x29, x30, [sp, #-48]!
   1a6a4:	mov	x3, x0
   1a6a8:	movi	v0.4s, #0x0
   1a6ac:	mov	x29, sp
   1a6b0:	stp	x19, x20, [sp, #16]
   1a6b4:	str	x1, [x3], #8
   1a6b8:	stp	xzr, xzr, [x0, #8]
   1a6bc:	stp	xzr, xzr, [x3, #16]
   1a6c0:	stp	xzr, xzr, [x3, #32]
   1a6c4:	stp	xzr, xzr, [x3, #48]
   1a6c8:	stp	xzr, xzr, [x3, #64]
   1a6cc:	str	xzr, [x3, #80]
   1a6d0:	str	q0, [x0, #96]
   1a6d4:	str	q0, [x0, #112]
   1a6d8:	str	q0, [x0, #128]
   1a6dc:	str	q0, [x0, #144]
   1a6e0:	ldr	w4, [x2, #196]
   1a6e4:	ldr	x20, [x2, #200]
   1a6e8:	str	xzr, [x0, #160]
   1a6ec:	cbz	w4, 1a710 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x70>
   1a6f0:	tst	x20, #0x3f
   1a6f4:	b.eq	1a728 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x88>  // b.none
   1a6f8:	mov	w19, #0x0                   	// #0
   1a6fc:	mov	w0, w19
   1a700:	ldp	x19, x20, [sp, #16]
   1a704:	ldp	x29, x30, [sp], #48
   1a708:	ret
   1a70c:	nop
   1a710:	cmp	x20, #0x0
   1a714:	cset	w19, eq	// eq = none
   1a718:	mov	w0, w19
   1a71c:	ldp	x19, x20, [sp, #16]
   1a720:	ldp	x29, x30, [sp], #48
   1a724:	ret
   1a728:	cmp	x20, #0x0
   1a72c:	mov	w6, w4
   1a730:	cset	w19, eq	// eq = none
   1a734:	cmp	x6, #0xab
   1a738:	cset	w5, ls	// ls = plast
   1a73c:	orr	w19, w19, w5
   1a740:	cbnz	w19, 1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a744:	ldr	w5, [x20]
   1a748:	cmp	w5, #0x4
   1a74c:	b.ne	1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.any
   1a750:	ldr	w5, [x20, #4]
   1a754:	cmp	w5, #0xab
   1a758:	b.ls	1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.plast
   1a75c:	cmp	x6, w5, uxtw
   1a760:	b.cc	1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.lo, b.ul, b.last
   1a764:	ldr	w7, [x20, #12]
   1a768:	cbz	w7, 1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a76c:	ldr	w9, [x20, #148]
   1a770:	cbz	w9, 1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a774:	ldr	w8, [x20, #44]
   1a778:	cmp	w9, w8
   1a77c:	b.hi	1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.pmore
   1a780:	ldr	w10, [x20, #52]
   1a784:	ldr	w9, [x20, #76]
   1a788:	mov	w14, w10
   1a78c:	umull	x17, w7, w10
   1a790:	cmp	x17, x9
   1a794:	b.ne	1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.any
   1a798:	ldr	w11, [x20, #144]
   1a79c:	cbz	w11, 1a7c4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x124>
   1a7a0:	ldr	w9, [x20, #140]
   1a7a4:	cmp	w9, #0xab
   1a7a8:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a7ac:	b.cc	1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.lo, b.ul, b.last
   1a7b0:	sub	w12, w5, w9
   1a7b4:	cmp	w11, w12
   1a7b8:	b.hi	1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.pmore
   1a7bc:	add	x9, x20, w9, uxtw
   1a7c0:	cbz	x9, 1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a7c4:	ldp	w9, w18, [x20, #32]
   1a7c8:	str	x21, [x29, #32]
   1a7cc:	str	x20, [x0, #8]
   1a7d0:	cmp	w9, #0xab
   1a7d4:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a7d8:	b.cs	1a8ec <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x24c>  // b.hs, b.nlast
   1a7dc:	mov	x12, #0x0                   	// #0
   1a7e0:	ldr	w9, [x20, #40]
   1a7e4:	str	x12, [x3, #8]
   1a7e8:	cmp	w9, #0xab
   1a7ec:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a7f0:	b.cs	1a910 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x270>  // b.hs, b.nlast
   1a7f4:	mov	x13, #0x0                   	// #0
   1a7f8:	ldr	w9, [x20, #48]
   1a7fc:	str	x13, [x3, #16]
   1a800:	cmp	w9, #0xab
   1a804:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a808:	b.cs	1a934 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x294>  // b.hs, b.nlast
   1a80c:	mov	x14, #0x0                   	// #0
   1a810:	ldp	w9, w15, [x20, #56]
   1a814:	str	x14, [x3, #24]
   1a818:	cmp	w9, #0xab
   1a81c:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a820:	b.cs	1a958 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2b8>  // b.hs, b.nlast
   1a824:	mov	x15, #0x0                   	// #0
   1a828:	ldp	w9, w16, [x20, #64]
   1a82c:	str	x15, [x3, #32]
   1a830:	cmp	w9, #0xab
   1a834:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a838:	b.cs	1a8cc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x22c>  // b.hs, b.nlast
   1a83c:	mov	x16, #0x0                   	// #0
   1a840:	ldr	w9, [x20, #72]
   1a844:	str	x16, [x3, #40]
   1a848:	cmp	w9, #0xab
   1a84c:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a850:	b.cs	1a978 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2d8>  // b.hs, b.nlast
   1a854:	mov	x17, #0x0                   	// #0
   1a858:	ldr	w21, [x20, #84]
   1a85c:	str	x17, [x3, #48]
   1a860:	cbz	w21, 1a9f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x358>
   1a864:	ldr	w9, [x20, #80]
   1a868:	str	x22, [x29, #40]
   1a86c:	cmp	w9, #0xab
   1a870:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a874:	b.cs	1a9d4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x334>  // b.hs, b.nlast
   1a878:	mov	x18, #0x0                   	// #0
   1a87c:	ldp	w9, w11, [x20, #88]
   1a880:	str	x18, [x3, #56]
   1a884:	cmp	w9, #0xab
   1a888:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a88c:	b.cs	1a994 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2f4>  // b.hs, b.nlast
   1a890:	mov	x10, #0x0                   	// #0
   1a894:	ldp	w9, w22, [x20, #96]
   1a898:	str	x10, [x3, #64]
   1a89c:	cmp	w9, #0xab
   1a8a0:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a8a4:	b.cs	1a9b4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x314>  // b.hs, b.nlast
   1a8a8:	mov	x9, #0x0                   	// #0
   1a8ac:	ldr	w11, [x20, #104]
   1a8b0:	str	x9, [x3, #72]
   1a8b4:	cmp	w11, #0xab
   1a8b8:	ccmp	w5, w11, #0x0, hi	// hi = pmore
   1a8bc:	b.cs	1ac2c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58c>  // b.hs, b.nlast
   1a8c0:	ldp	x21, x22, [x29, #32]
   1a8c4:	str	xzr, [x3, #80]
   1a8c8:	b	1a6fc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c>
   1a8cc:	sub	w11, w5, w9
   1a8d0:	lsr	x11, x11, #2
   1a8d4:	cmp	x11, w16, uxtw
   1a8d8:	b.cc	1a83c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x19c>  // b.lo, b.ul, b.last
   1a8dc:	add	x16, x20, w9, uxtw
   1a8e0:	tst	x9, #0x3
   1a8e4:	csel	x16, x16, xzr, eq	// eq = none
   1a8e8:	b	1a840 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1a0>
   1a8ec:	sub	w11, w5, w9
   1a8f0:	mov	x12, #0x14                  	// #20
   1a8f4:	udiv	x11, x11, x12
   1a8f8:	cmp	x11, w18, uxtw
   1a8fc:	b.cc	1a7dc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x13c>  // b.lo, b.ul, b.last
   1a900:	add	x12, x20, w9, uxtw
   1a904:	tst	x9, #0x3
   1a908:	csel	x12, x12, xzr, eq	// eq = none
   1a90c:	b	1a7e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x140>
   1a910:	sub	w11, w5, w9
   1a914:	mov	x13, #0x14                  	// #20
   1a918:	udiv	x11, x11, x13
   1a91c:	cmp	x11, w8, uxtw
   1a920:	b.cc	1a7f4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x154>  // b.lo, b.ul, b.last
   1a924:	add	x13, x20, w9, uxtw
   1a928:	tst	x9, #0x3
   1a92c:	csel	x13, x13, xzr, eq	// eq = none
   1a930:	b	1a7f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x158>
   1a934:	sub	w11, w5, w9
   1a938:	mov	x15, #0x2c                  	// #44
   1a93c:	udiv	x11, x11, x15
   1a940:	cmp	x14, x11
   1a944:	b.hi	1a80c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x16c>  // b.pmore
   1a948:	add	x14, x20, w9, uxtw
   1a94c:	tst	x9, #0x3
   1a950:	csel	x14, x14, xzr, eq	// eq = none
   1a954:	b	1a810 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x170>
   1a958:	sub	w11, w5, w9
   1a95c:	lsr	x11, x11, #2
   1a960:	cmp	x11, w15, uxtw
   1a964:	b.cc	1a824 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x184>  // b.lo, b.ul, b.last
   1a968:	add	x15, x20, w9, uxtw
   1a96c:	tst	x9, #0x3
   1a970:	csel	x15, x15, xzr, eq	// eq = none
   1a974:	b	1a828 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x188>
   1a978:	sub	w11, w5, w9
   1a97c:	cmp	x17, x11, lsr #4
   1a980:	b.hi	1a854 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1b4>  // b.pmore
   1a984:	add	x17, x20, w9, uxtw
   1a988:	tst	x9, #0x7
   1a98c:	csel	x17, x17, xzr, eq	// eq = none
   1a990:	b	1a858 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1b8>
   1a994:	sub	w10, w5, w9
   1a998:	lsr	x10, x10, #3
   1a99c:	cmp	x10, w11, uxtw
   1a9a0:	b.cc	1a890 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1f0>  // b.lo, b.ul, b.last
   1a9a4:	tst	x9, #0x3
   1a9a8:	add	x9, x20, w9, uxtw
   1a9ac:	csel	x10, x9, xzr, eq	// eq = none
   1a9b0:	b	1a894 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1f4>
   1a9b4:	sub	w11, w5, w9
   1a9b8:	lsr	x11, x11, #3
   1a9bc:	cmp	x11, w22, uxtw
   1a9c0:	b.cc	1a8a8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x208>  // b.lo, b.ul, b.last
   1a9c4:	tst	x9, #0x3
   1a9c8:	add	x9, x20, w9, uxtw
   1a9cc:	csel	x9, x9, xzr, eq	// eq = none
   1a9d0:	b	1a8ac <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x20c>
   1a9d4:	sub	w10, w5, w9
   1a9d8:	mov	x11, #0x18                  	// #24
   1a9dc:	udiv	x10, x10, x11
   1a9e0:	cmp	x10, w21, uxtw
   1a9e4:	b.cc	1a878 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1d8>  // b.lo, b.ul, b.last
   1a9e8:	add	x18, x20, w9, uxtw
   1a9ec:	tst	x9, #0x3
   1a9f0:	csel	x18, x18, xzr, eq	// eq = none
   1a9f4:	b	1a87c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1dc>
   1a9f8:	ldr	w9, [x20, #112]
   1a9fc:	str	xzr, [x3, #56]
   1aa00:	cmp	w18, w9
   1aa04:	b.eq	1aa10 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x370>  // b.none
   1aa08:	ldr	x21, [x29, #32]
   1aa0c:	b	1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1aa10:	ldr	w3, [x20, #116]
   1aa14:	cmp	w10, w3
   1aa18:	b.ne	1aa08 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.any
   1aa1c:	cmp	x14, #0x0
   1aa20:	ccmp	x15, #0x0, #0x4, ne	// ne = any
   1aa24:	cset	w3, ne	// ne = any
   1aa28:	cmp	x13, #0x0
   1aa2c:	ccmp	x12, #0x0, #0x4, ne	// ne = any
   1aa30:	csel	w3, w3, wzr, ne	// ne = any
   1aa34:	cmp	x16, #0x0
   1aa38:	ccmp	x17, #0x0, #0x4, ne	// ne = any
   1aa3c:	csel	w3, w3, wzr, ne	// ne = any
   1aa40:	cbz	w3, 1aa08 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>
   1aa44:	cmp	w4, w5
   1aa48:	b.ne	1aa08 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.any
   1aa4c:	ldr	w3, [x2, #208]
   1aa50:	ldr	w5, [x20, #8]
   1aa54:	cmp	w5, w3
   1aa58:	b.ne	1aa08 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.any
   1aa5c:	ands	w4, w4, #0x3f
   1aa60:	b.ne	1aa08 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.any
   1aa64:	ldr	w2, [x2, #164]
   1aa68:	cmp	w8, w2
   1aa6c:	b.ne	1aa08 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.any
   1aa70:	add	x2, x1, #0x60, lsl #12
   1aa74:	add	x1, x1, #0x5c, lsl #12
   1aa78:	ldr	w3, [x2, #5056]
   1aa7c:	ldr	w13, [x1, #15912]
   1aa80:	cmp	w3, #0x0
   1aa84:	ccmp	w13, #0x1, #0x0, ne	// ne = any
   1aa88:	b.ls	1aa08 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.plast
   1aa8c:	ldr	w12, [x2, #5060]
   1aa90:	mov	w14, w3
   1aa94:	ldp	w5, w1, [x20, #16]
   1aa98:	mov	w2, w12
   1aa9c:	ldr	w9, [x20, #24]
   1aaa0:	cmp	x2, x14, lsl #1
   1aaa4:	ccmp	w9, w13, #0x0, eq	// eq = none
   1aaa8:	cset	w19, ne	// ne = any
   1aaac:	cmp	w5, w3
   1aab0:	ccmp	w1, w12, #0x0, eq	// eq = none
   1aab4:	csinc	w19, w19, wzr, eq	// eq = none
   1aab8:	cbnz	w19, 1aa08 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>
   1aabc:	cbz	w12, 1ac24 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x584>
   1aac0:	udiv	w5, w12, w3
   1aac4:	mov	w11, #0x0                   	// #0
   1aac8:	msub	w1, w5, w3, w12
   1aacc:	cbnz	w1, 1ab24 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x484>
   1aad0:	add	x5, x5, #0x1
   1aad4:	sub	w17, w3, #0x1
   1aad8:	mov	x1, x5
   1aadc:	mov	x15, #0xffffffffffffffff    	// #-1
   1aae0:	mov	w9, #0x1                   	// #1
   1aae4:	udiv	w10, w17, w9
   1aae8:	add	w10, w10, #0x1
   1aaec:	add	x16, x10, x1
   1aaf0:	add	x1, x1, x5
   1aaf4:	mul	x10, x5, x10
   1aaf8:	cmp	x10, #0x48
   1aafc:	b.hi	1ab10 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x470>  // b.pmore
   1ab00:	cmp	x16, x15
   1ab04:	b.hi	1ab10 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x470>  // b.pmore
   1ab08:	mov	w11, w9
   1ab0c:	mov	x15, x16
   1ab10:	add	w9, w9, #0x1
   1ab14:	cmp	w13, w9
   1ab18:	b.ls	1ab24 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x484>  // b.plast
   1ab1c:	cmp	w3, w9
   1ab20:	b.cs	1aae4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x444>  // b.hs, b.nlast
   1ab24:	cmp	w7, w11
   1ab28:	b.ne	1aa08 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.any
   1ab2c:	ldrb	w1, [x20, #28]
   1ab30:	str	w13, [x0, #168]
   1ab34:	cmp	w1, #0x3
   1ab38:	b.ne	1ab4c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4ac>  // b.any
   1ab3c:	ldr	x1, [x0, #8]
   1ab40:	sub	w4, w13, #0x1
   1ab44:	ldr	w1, [x1, #12]
   1ab48:	sub	w4, w4, w1
   1ab4c:	ldp	w5, w1, [x20, #112]
   1ab50:	str	w1, [x0, #184]
   1ab54:	str	w4, [x0, #176]
   1ab58:	add	x1, x2, x14
   1ab5c:	subs	w5, w5, w8
   1ab60:	b.eq	1aa08 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.none
   1ab64:	ldr	w7, [x20, #148]
   1ab68:	mov	w5, w5
   1ab6c:	sub	x10, x5, #0x1
   1ab70:	ldr	x9, [x0, #8]
   1ab74:	str	x22, [x29, #40]
   1ab78:	add	x22, x6, x20
   1ab7c:	mov	w4, w13
   1ab80:	mov	w8, w8
   1ab84:	madd	x1, x7, x1, x10
   1ab88:	mov	x21, x0
   1ab8c:	ldr	w6, [x9, #12]
   1ab90:	udiv	x1, x1, x5
   1ab94:	cmp	x1, x7
   1ab98:	csel	x5, x1, x7, ls	// ls = plast
   1ab9c:	str	w5, [x0, #180]
   1aba0:	cmp	w3, w12
   1aba4:	ldr	w1, [x20, #136]
   1aba8:	csel	w3, w3, w12, cs	// cs = hs, nlast
   1abac:	cmp	w1, w3
   1abb0:	csel	w1, w1, w3, ls	// ls = plast
   1abb4:	cmp	w1, w5
   1abb8:	csel	w1, w1, w5, cs	// cs = hs, nlast
   1abbc:	str	w1, [x0, #180]
   1abc0:	add	x1, x6, w1, uxtw #1
   1abc4:	cmp	x1, x4
   1abc8:	csel	x1, x1, x4, cs	// cs = hs, nlast
   1abcc:	cmp	x1, x8
   1abd0:	csel	x1, x1, x8, ls	// ls = plast
   1abd4:	str	w1, [x0, #172]
   1abd8:	bl	1a690 <simpler::hbg::prg::Executor::reader() const>
   1abdc:	cbz	x0, 1abe8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x548>
   1abe0:	cmp	w1, #0x1f
   1abe4:	b.hi	1abf0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x550>  // b.pmore
   1abe8:	ldp	x21, x22, [x29, #32]
   1abec:	b	1a6fc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c>
   1abf0:	ldr	w3, [x20, #8]
   1abf4:	mov	x2, x22
   1abf8:	mov	x1, x20
   1abfc:	add	x0, x21, #0x60
   1ac00:	bl	1b330 <simpler::hbg::prg::Workspace::layout(simpler::hbg::prg::Program const&, char*, unsigned long)>
   1ac04:	tst	w0, #0xff
   1ac08:	b.eq	1abe8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x548>  // b.none
   1ac0c:	ldr	x1, [x21, #160]
   1ac10:	ldr	w0, [x20, #8]
   1ac14:	ldp	x21, x22, [x29, #32]
   1ac18:	cmp	x1, x0
   1ac1c:	cset	w19, eq	// eq = none
   1ac20:	b	1a6fc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c>
   1ac24:	mov	w11, #0x0                   	// #0
   1ac28:	b	1ab24 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x484>
   1ac2c:	ldr	w30, [x20, #108]
   1ac30:	sub	w22, w5, w11
   1ac34:	cmp	x30, x22, lsr #3
   1ac38:	b.hi	1a8c0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x220>  // b.pmore
   1ac3c:	tst	x11, #0x3
   1ac40:	b.ne	1a8c0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x220>  // b.any
   1ac44:	cmp	x18, #0x0
   1ac48:	add	x11, x20, w11, uxtw
   1ac4c:	ccmp	x10, #0x0, #0x4, ne	// ne = any
   1ac50:	str	x11, [x3, #80]
   1ac54:	cset	w3, eq	// eq = none
   1ac58:	cmp	x11, #0x0
   1ac5c:	ccmp	w8, w21, #0x0, ne	// ne = any
   1ac60:	csinc	w3, w3, wzr, eq	// eq = none
   1ac64:	cmp	x9, #0x0
   1ac68:	csinc	w3, w3, wzr, ne	// ne = any
   1ac6c:	cbz	w3, 1ac78 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5d8>
   1ac70:	ldp	x21, x22, [x29, #32]
   1ac74:	b	1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1ac78:	ldr	x22, [x29, #40]
   1ac7c:	b	1aa1c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x37c>
000000000001ac80 <simpler::hbg::prg::Executor::outer(unsigned int)>:
   1ac80:	ldr	x2, [x0]
   1ac84:	mov	w0, #0x140                 	// #320
   1ac88:	ldr	x2, [x2]
   1ac8c:	ldr	x2, [x2]
   1ac90:	ldr	x2, [x2]
   1ac94:	smaddl	x0, w1, w0, x2
   1ac98:	add	x0, x0, #0x40
   1ac9c:	ret
000000000001aca0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>:
   1aca0:	stp	x29, x30, [sp, #-48]!
   1aca4:	mov	x29, sp
   1aca8:	stp	x21, x22, [sp, #32]
   1acac:	mov	x22, x0
   1acb0:	mov	w21, #0x14                  	// #20
   1acb4:	stp	x19, x20, [sp, #16]
   1acb8:	ldr	x20, [x0, #24]
   1acbc:	mov	x19, x1
   1acc0:	umull	x21, w1, w21
   1acc4:	bl	1ac80 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1acc8:	ldr	x2, [x22, #64]
   1accc:	add	x20, x20, x21
   1acd0:	cbz	x2, 1ad40 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0xa0>
   1acd4:	mov	w1, #0x18                  	// #24
   1acd8:	umull	x1, w19, w1
   1acdc:	ldr	w2, [x2, x1]
   1ace0:	ldr	w1, [x20, #16]
   1ace4:	cbz	w1, 1ad30 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x90>
   1ace8:	lsr	x19, x19, #32
   1acec:	ldr	w1, [x20, #4]
   1acf0:	sub	w19, w19, w2
   1acf4:	add	w2, w19, #0x1
   1acf8:	cmp	w2, w1
   1acfc:	b.eq	1ad30 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x90>  // b.none
   1ad00:	ldrb	w1, [x0, #59]
   1ad04:	ldr	x0, [x0, #32]
   1ad08:	cmp	w1, #0x2
   1ad0c:	b.eq	1ad20 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x80>  // b.none
   1ad10:	mov	x0, #0x0                   	// #0
   1ad14:	ldr	x0, [x0, #48]
   1ad18:	brk	#0x3e8
   1ad1c:	nop
   1ad20:	ldr	x0, [x0, #48]
   1ad24:	mov	w1, #0x140                 	// #320
   1ad28:	smaddl	x19, w19, w1, x0
   1ad2c:	add	x0, x19, #0x40
   1ad30:	ldp	x19, x20, [sp, #16]
   1ad34:	ldp	x21, x22, [sp, #32]
   1ad38:	ldp	x29, x30, [sp], #48
   1ad3c:	ret
   1ad40:	ldr	x1, [x22, #24]
   1ad44:	ldr	w2, [x1, x21]
   1ad48:	b	1ace0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x40>
   1ad4c:	nop
000000000001ad50 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>:
   1ad50:	stp	x29, x30, [sp, #-96]!
   1ad54:	add	x4, x0, #0x100
   1ad58:	mov	x29, sp
   1ad5c:	str	x19, [sp, #16]
   1ad60:	ldar	w6, [x4]
   1ad64:	add	x5, x0, #0xc0
   1ad68:	ldr	w19, [x5]
   1ad6c:	cmp	w19, w6
   1ad70:	b.cs	1adc8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x78>  // b.hs, b.nlast
   1ad74:	mov	w7, #0x14                  	// #20
   1ad78:	str	x23, [x29, #48]
   1ad7c:	str	x25, [x29, #64]
   1ad80:	add	w4, w19, #0x1
   1ad84:	ldxr	w25, [x5]
   1ad88:	cmp	w25, w19
   1ad8c:	b.ne	1ad98 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x48>  // b.any
   1ad90:	stxr	w8, w4, [x5]
   1ad94:	cmp	w8, #0x0
   1ad98:	mov	w19, w25
   1ad9c:	b.ne	1adb8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x68>  // b.any
   1ada0:	umull	x23, w25, w7
   1ada4:	ldr	x4, [x0, #24]
   1ada8:	add	x4, x4, x23
   1adac:	ldr	w4, [x4, #16]
   1adb0:	cbnz	w4, 1add8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x88>
   1adb4:	add	w19, w25, #0x1
   1adb8:	cmp	w6, w19
   1adbc:	b.hi	1ad80 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x30>  // b.pmore
   1adc0:	ldr	x23, [x29, #48]
   1adc4:	ldr	x25, [x29, #64]
   1adc8:	mov	w0, #0x0                   	// #0
   1adcc:	ldr	x19, [sp, #16]
   1add0:	ldp	x29, x30, [sp], #96
   1add4:	ret
   1add8:	stp	x20, x21, [x29, #24]
   1addc:	mov	w20, w3
   1ade0:	stp	x26, x27, [x29, #72]
   1ade4:	mov	x21, x0
   1ade8:	str	x22, [x29, #40]
   1adec:	mov	x26, x1
   1adf0:	mov	x22, x2
   1adf4:	str	x24, [x29, #56]
   1adf8:	bl	bbf8 <get_sys_cnt_aicpu()>
   1adfc:	mov	x24, x0
   1ae00:	mov	w1, w25
   1ae04:	mov	x0, x21
   1ae08:	bl	1ac80 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1ae0c:	mov	x27, x0
   1ae10:	mov	w2, #0x1                   	// #1
   1ae14:	mov	x1, x22
   1ae18:	bl	34fa0 <graph_execution_localize(ChipTaskSlotState&, GraphImageView const&, bool)>
   1ae1c:	cbz	x0, 1aec0 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x170>
   1ae20:	ldr	x2, [x21, #24]
   1ae24:	ldr	w3, [x0, #20]
   1ae28:	add	x23, x2, x23
   1ae2c:	add	w2, w3, #0x1
   1ae30:	ldr	w1, [x23, #4]
   1ae34:	cmp	w2, w1
   1ae38:	b.ne	1aec0 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x170>  // b.any
   1ae3c:	mov	x1, x0
   1ae40:	mov	x4, #0x0                   	// #0
   1ae44:	mov	x2, x22
   1ae48:	mov	x0, x27
   1ae4c:	bl	37238 <graph_execution_materialize_slice(ChipTaskSlotState&, GraphExecution&, GraphImageView const&, int, int*)>
   1ae50:	and	w0, w0, #0xff
   1ae54:	cmp	w0, #0x3
   1ae58:	b.ne	1aec0 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x170>  // b.any
   1ae5c:	ldr	x22, [x21, #136]
   1ae60:	bl	bbf8 <get_sys_cnt_aicpu()>
   1ae64:	mov	w1, w20
   1ae68:	ubfiz	x19, x19, #6, #32
   1ae6c:	add	x1, x1, x1, lsl #2
   1ae70:	sub	x0, x0, x24
   1ae74:	add	x1, x21, x1, lsl #6
   1ae78:	add	x2, x22, x19
   1ae7c:	add	x2, x2, #0x8
   1ae80:	ldr	w3, [x1, #2096]
   1ae84:	ldr	x4, [x1, #2080]
   1ae88:	add	w3, w3, #0x1
   1ae8c:	str	w3, [x1, #2096]
   1ae90:	add	x4, x4, x0
   1ae94:	str	x4, [x1, #2080]
   1ae98:	str	x0, [x22, x19]
   1ae9c:	mov	w0, #0x1                   	// #1
   1aea0:	stlr	w0, [x2]
   1aea4:	ldp	x20, x21, [x29, #24]
   1aea8:	ldp	x22, x23, [x29, #40]
   1aeac:	ldp	x24, x25, [x29, #56]
   1aeb0:	ldp	x26, x27, [x29, #72]
   1aeb4:	ldr	x19, [sp, #16]
   1aeb8:	ldp	x29, x30, [sp], #96
   1aebc:	ret
   1aec0:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x7e8>
   1aec4:	add	x0, x0, #0x680
   1aec8:	mov	w4, w25
   1aecc:	mov	w3, #0xa2                  	// #162
   1aed0:	add	x0, x0, #0x180
   1aed4:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1aed8:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1aedc:	add	x2, x2, #0x222
   1aee0:	add	x1, x1, #0x298
   1aee4:	bl	179a8 <unified_log_error>
   1aee8:	ldr	x0, [x21]
   1aeec:	mov	w2, w20
   1aef0:	mov	x1, x26
   1aef4:	mov	w3, #0x5                   	// #5
   1aef8:	bl	a210 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1aefc:	mov	w0, #0x0                   	// #0
   1af00:	ldp	x20, x21, [x29, #24]
   1af04:	ldp	x22, x23, [x29, #40]
   1af08:	ldp	x24, x25, [x29, #56]
   1af0c:	ldp	x26, x27, [x29, #72]
   1af10:	b	1aeb4 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x164>
   1af14:	nop
000000000001af18 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)>:
   1af18:	ldr	w3, [x0, #176]
   1af1c:	cbz	w3, 1af58 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x40>
   1af20:	stp	x29, x30, [sp, #-96]!
   1af24:	mov	w3, #0x0                   	// #0
   1af28:	mov	x29, sp
   1af2c:	ldr	x5, [x0, #8]
   1af30:	str	x19, [sp, #16]
   1af34:	mov	x19, x0
   1af38:	ldr	w4, [x0, #168]
   1af3c:	ldr	w5, [x5, #148]
   1af40:	cmp	w5, w4
   1af44:	b.hi	1af68 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x50>  // b.pmore
   1af48:	ldr	x19, [sp, #16]
   1af4c:	mov	w0, w3
   1af50:	ldp	x29, x30, [sp], #96
   1af54:	ret
   1af58:	mov	w3, #0x0                   	// #0
   1af5c:	mov	w0, w3
   1af60:	ret
   1af64:	nop
   1af68:	stp	x20, x21, [x29, #24]
   1af6c:	mov	w20, w2
   1af70:	stp	x22, x23, [x29, #40]
   1af74:	mov	x21, x1
   1af78:	stp	x24, x25, [x29, #56]
   1af7c:	add	x22, x0, #0xc0
   1af80:	str	x26, [x29, #72]
   1af84:	bl	1a690 <simpler::hbg::prg::Executor::reader() const>
   1af88:	ldr	x2, [x19, #8]
   1af8c:	add	x23, x29, #0x60
   1af90:	add	x26, x19, #0x140
   1af94:	mov	x24, #0x0                   	// #0
   1af98:	stp	x0, x1, [x23, #-16]!
   1af9c:	ldr	w25, [x2, #12]
   1afa0:	sub	w25, w20, w25
   1afa4:	ldr	x3, [x19]
   1afa8:	add	x3, x3, #0x5f, lsl #12
   1afac:	add	x3, x3, #0xdcc
   1afb0:	ldarb	w0, [x3]
   1afb4:	tst	w0, #0xff
   1afb8:	b.ne	1b018 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x100>  // b.any
   1afbc:	ldar	w0, [x26]
   1afc0:	cmp	w25, w0
   1afc4:	b.cs	1afe4 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xcc>  // b.hs, b.nlast
   1afc8:	mov	w3, w20
   1afcc:	mov	x2, x23
   1afd0:	mov	x1, x21
   1afd4:	mov	x0, x19
   1afd8:	bl	1ad50 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1afdc:	tst	w0, #0xff
   1afe0:	b.ne	1afa4 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x8c>  // b.any
   1afe4:	ldr	w1, [x22]
   1afe8:	ldr	x0, [x19, #8]
   1afec:	ldr	w0, [x0, #44]
   1aff0:	cmp	w1, w0
   1aff4:	b.cs	1b018 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x100>  // b.hs, b.nlast
   1aff8:	add	x24, x24, #0x1
   1affc:	yield
   1b000:	ldr	x3, [x19]
   1b004:	add	x3, x3, #0x5f, lsl #12
   1b008:	add	x3, x3, #0xdcc
   1b00c:	ldarb	w0, [x3]
   1b010:	tst	w0, #0xff
   1b014:	b.eq	1afbc <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xa4>  // b.none
   1b018:	add	x20, x20, x20, lsl #2
   1b01c:	ldr	x26, [x29, #72]
   1b020:	add	x19, x19, x20, lsl #6
   1b024:	ldp	x22, x23, [x29, #40]
   1b028:	ldp	x20, x21, [x29, #24]
   1b02c:	str	x24, [x19, #2088]
   1b030:	ldr	w3, [x19, #2096]
   1b034:	ldp	x24, x25, [x29, #56]
   1b038:	mov	w0, w3
   1b03c:	ldr	x19, [sp, #16]
   1b040:	ldp	x29, x30, [sp], #96
   1b044:	ret
000000000001b048 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)>:
   1b048:	movi	v0.4s, #0x0
   1b04c:	sub	sp, sp, #0x80
   1b050:	stp	x29, x30, [sp, #32]
   1b054:	add	x29, sp, #0x20
   1b058:	ldr	x6, [x0, #8]
   1b05c:	stp	x19, x20, [sp, #48]
   1b060:	mov	w19, w2
   1b064:	lsl	x2, x19, #7
   1b068:	stp	x21, x22, [sp, #64]
   1b06c:	str	x25, [sp, #96]
   1b070:	mov	x22, x0
   1b074:	ldr	x25, [x0]
   1b078:	add	x0, x2, #0x5f, lsl #12
   1b07c:	add	x0, x0, #0xac0
   1b080:	add	x3, x19, #0xbf6
   1b084:	add	x0, x25, x0
   1b088:	stp	x23, x24, [sp, #80]
   1b08c:	lsl	x3, x3, #7
   1b090:	add	x4, x25, #0x5c, lsl #12
   1b094:	add	x5, x25, x3
   1b098:	add	x2, x25, x2
   1b09c:	stp	xzr, xzr, [x0, #40]
   1b0a0:	mov	x24, x1
   1b0a4:	str	wzr, [x0, #56]
   1b0a8:	add	x2, x2, #0x5f, lsl #12
   1b0ac:	stur	q0, [x0, #8]
   1b0b0:	mov	x20, x19
   1b0b4:	stur	q0, [x0, #24]
   1b0b8:	add	x0, x1, x19, lsl #2
   1b0bc:	ldr	w1, [x6, #12]
   1b0c0:	str	q0, [x25, x3]
   1b0c4:	str	q0, [x5, #16]
   1b0c8:	ldr	w3, [x4, #15808]
   1b0cc:	cmp	w3, #0x0
   1b0d0:	cset	w3, ne	// ne = any
   1b0d4:	strb	w3, [x2, #2752]
   1b0d8:	cmp	w19, w1
   1b0dc:	ldr	w5, [x0, #80]
   1b0e0:	b.cc	1b278 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x230>  // b.lo, b.ul, b.last
   1b0e4:	ldr	w1, [x22, #168]
   1b0e8:	adrp	x0, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1b0ec:	adrp	x6, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1b0f0:	add	x0, x0, #0x2e0
   1b0f4:	sub	w1, w1, #0x1
   1b0f8:	add	x6, x6, #0x2d0
   1b0fc:	cmp	w1, w19
   1b100:	csel	x6, x6, x0, ne	// ne = any
   1b104:	adrp	x21, 41000 <aicpu_execute::__FUNCTION__+0x7e8>
   1b108:	add	x0, x21, #0x680
   1b10c:	add	x0, x0, #0x188
   1b110:	adrp	x23, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1b114:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1b118:	mov	w4, w20
   1b11c:	mov	w3, #0xcf                  	// #207
   1b120:	add	x2, x23, #0x222
   1b124:	add	x1, x1, #0x2e8
   1b128:	bl	17ba0 <unified_log_info>
   1b12c:	ldr	x0, [x22, #8]
   1b130:	ldr	w0, [x0, #12]
   1b134:	cmp	w20, w0
   1b138:	b.cc	1b298 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x250>  // b.lo, b.ul, b.last
   1b13c:	ldr	w0, [x22, #168]
   1b140:	mov	w2, w20
   1b144:	mov	x1, x24
   1b148:	sub	w0, w0, #0x1
   1b14c:	cmp	w0, w20
   1b150:	mov	x0, x22
   1b154:	b.eq	1b288 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x240>  // b.none
   1b158:	bl	1af18 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)>
   1b15c:	mov	w24, w0
   1b160:	ldr	x0, [x22, #8]
   1b164:	ldr	w0, [x0, #12]
   1b168:	cmp	w20, w0
   1b16c:	b.cs	1b1b4 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x16c>  // b.hs, b.nlast
   1b170:	add	x25, x25, x19, lsl #7
   1b174:	stp	x26, x27, [x29, #72]
   1b178:	add	x25, x25, #0x5f, lsl #12
   1b17c:	mov	w26, #0x180                 	// #384
   1b180:	mov	x11, #0x1240                	// #4672
   1b184:	ldr	x27, [x22]
   1b188:	umull	x26, w20, w26
   1b18c:	ldrb	w0, [x25, #2752]
   1b190:	add	x25, x26, x11
   1b194:	cbnz	w0, 1b2f0 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x2a8>
   1b198:	bl	e308 <is_dump_args_enabled>
   1b19c:	tst	w0, #0xff
   1b1a0:	b.ne	1b2d8 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x290>  // b.any
   1b1a4:	bl	18168 <is_pmu_enabled>
   1b1a8:	tst	w0, #0xff
   1b1ac:	b.ne	1b2b0 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x268>  // b.any
   1b1b0:	ldp	x26, x27, [x29, #72]
   1b1b4:	add	x19, x19, x19, lsl #2
   1b1b8:	add	x19, x22, x19, lsl #6
   1b1bc:	add	x21, x21, #0x680
   1b1c0:	add	x21, x21, #0x188
   1b1c4:	add	x23, x23, #0x222
   1b1c8:	mov	w4, w20
   1b1cc:	mov	x2, x23
   1b1d0:	ldr	w5, [x19, #2064]
   1b1d4:	mov	x0, x21
   1b1d8:	ldr	w6, [x19, #2068]
   1b1dc:	mov	w3, #0xe5                  	// #229
   1b1e0:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1b1e4:	add	x1, x1, #0x318
   1b1e8:	bl	17ba0 <unified_log_info>
   1b1ec:	add	x8, x19, #0x800
   1b1f0:	ldr	w1, [x19, #2100]
   1b1f4:	ldr	w2, [x19, #2104]
   1b1f8:	mov	w4, w20
   1b1fc:	mov	w3, #0xe7                  	// #231
   1b200:	ldp	w5, w6, [x8, #72]
   1b204:	ldp	w7, w0, [x8, #80]
   1b208:	str	w0, [sp]
   1b20c:	str	w1, [sp, #8]
   1b210:	mov	x0, x21
   1b214:	str	w2, [sp, #16]
   1b218:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1b21c:	mov	x2, x23
   1b220:	add	x1, x1, #0x350
   1b224:	bl	17ba0 <unified_log_info>
   1b228:	ldr	w6, [x19, #2096]
   1b22c:	mov	w5, w24
   1b230:	ldr	x7, [x19, #2080]
   1b234:	mov	w4, w20
   1b238:	ldr	x0, [x19, #2088]
   1b23c:	mov	x2, x23
   1b240:	str	x0, [sp]
   1b244:	mov	w3, #0xe9                  	// #233
   1b248:	mov	x0, x21
   1b24c:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1b250:	add	x1, x1, #0x3b0
   1b254:	bl	17ba0 <unified_log_info>
   1b258:	mov	w0, w24
   1b25c:	ldr	x25, [sp, #96]
   1b260:	ldp	x19, x20, [sp, #48]
   1b264:	ldp	x21, x22, [sp, #64]
   1b268:	ldp	x23, x24, [sp, #80]
   1b26c:	ldp	x29, x30, [sp, #32]
   1b270:	add	sp, sp, #0x80
   1b274:	ret
   1b278:	adrp	x6, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1b27c:	add	x6, x6, #0x2d8
   1b280:	b	1b104 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0xbc>
   1b284:	nop
   1b288:	bl	1d638 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)>
   1b28c:	mov	w24, w0
   1b290:	b	1b160 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x118>
   1b294:	nop
   1b298:	mov	x1, x24
   1b29c:	mov	w2, w20
   1b2a0:	mov	x0, x22
   1b2a4:	bl	1edd8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)>
   1b2a8:	mov	w24, w0
   1b2ac:	b	1b160 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x118>
   1b2b0:	ldr	w2, [x27, x25]
   1b2b4:	mov	x9, #0x1290                	// #4752
   1b2b8:	add	x1, x26, x9
   1b2bc:	mov	w0, w20
   1b2c0:	add	x1, x27, x1
   1b2c4:	add	w2, w2, w2, lsl #1
   1b2c8:	bl	18be0 <pmu_aicpu_flush_buffers(int, int const*, int)>
   1b2cc:	ldp	x26, x27, [x29, #72]
   1b2d0:	b	1b1b4 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x16c>
   1b2d4:	nop
   1b2d8:	mov	w0, w20
   1b2dc:	bl	10420 <dump_args_flush(int)>
   1b2e0:	mov	w0, w20
   1b2e4:	bl	e7e8 <dump_args_close_run(int)>
   1b2e8:	b	1b1a4 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x15c>
   1b2ec:	nop
   1b2f0:	ldr	w2, [x27, x25]
   1b2f4:	mov	x10, #0x1290                	// #4752
   1b2f8:	add	x1, x26, x10
   1b2fc:	mov	w0, w20
   1b300:	add	x1, x27, x1
   1b304:	add	w2, w2, w2, lsl #1
   1b308:	bl	12218 <chip_swimlane_aicpu_flush(int, int const*, int)>
   1b30c:	ldr	x0, [x22]
   1b310:	add	x0, x0, #0x5c, lsl #12
   1b314:	ldr	w0, [x0, #15808]
   1b318:	cmp	w0, #0x2
   1b31c:	b.ls	1b198 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x150>  // b.plast
   1b320:	mov	w0, w20
   1b324:	bl	14128 <chip_swimlane_aicpu_flush_sched_phase_buffer(int)>
   1b328:	b	1b198 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x150>
   1b32c:	nop
000000000001b4d8 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)>:
   1b4d8:	ldrsh	w10, [x2, #46]
   1b4dc:	cmp	w10, #0x1
   1b4e0:	b.eq	1b618 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x140>  // b.none
   1b4e4:	ldur	x4, [x2, #-64]
   1b4e8:	mov	w3, #0x0                   	// #0
   1b4ec:	mov	w6, w4
   1b4f0:	lsr	x5, x4, #62
   1b4f4:	cbnz	x5, 1b5a8 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0xd0>
   1b4f8:	mov	w7, #0x14                  	// #20
   1b4fc:	ldr	x5, [x0, #24]
   1b500:	ldp	x12, x11, [x0, #8]
   1b504:	umull	x4, w6, w7
   1b508:	ldr	x8, [x0, #64]
   1b50c:	ldr	w13, [x12, #12]
   1b510:	ldr	w5, [x5, x4]
   1b514:	add	w5, w3, w5
   1b518:	cbz	x8, 1b5e0 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x108>
   1b51c:	mov	w4, #0x18                  	// #24
   1b520:	ldr	x14, [x0, #32]
   1b524:	mov	w9, #0x2c                  	// #44
   1b528:	umull	x6, w6, w4
   1b52c:	add	x15, x8, x6
   1b530:	ldr	w4, [x8, x6]
   1b534:	add	w3, w3, w4
   1b538:	umaddl	x3, w3, w7, x11
   1b53c:	ldr	w4, [x3, #12]
   1b540:	umaddl	x3, w4, w9, x14
   1b544:	ldr	w6, [x3, #28]
   1b548:	cmp	w6, #0x1
   1b54c:	b.eq	1b5b8 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0xe0>  // b.none
   1b550:	mov	w6, w1
   1b554:	ldrb	w3, [x2, #56]
   1b558:	madd	w4, w4, w13, w6
   1b55c:	fmov	d0, x3
   1b560:	ldr	w7, [x12, #112]
   1b564:	ldr	x6, [x0, #104]
   1b568:	cnt	v0.8b, v0.8b
   1b56c:	ldr	x8, [x0, #56]
   1b570:	mov	w0, #0x0                   	// #0
   1b574:	umaddl	x1, w1, w7, x5
   1b578:	add	x4, x8, x4, lsl #4
   1b57c:	addv	b0, v0.8b
   1b580:	ldrh	w3, [x6, x1, lsl #1]
   1b584:	ldr	w4, [x4, #12]
   1b588:	add	w3, w3, #0x1
   1b58c:	and	w3, w3, #0xffff
   1b590:	strh	w3, [x6, x1, lsl #1]
   1b594:	umov	w1, v0.b[0]
   1b598:	mul	w1, w1, w4
   1b59c:	cmp	w3, w1
   1b5a0:	b.eq	1b5f0 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x118>  // b.none
   1b5a4:	ret
   1b5a8:	mov	w3, w4
   1b5ac:	ubfx	x6, x4, #32, #20
   1b5b0:	b	1b4f8 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x20>
   1b5b4:	nop
   1b5b8:	ldrb	w3, [x3, #33]
   1b5bc:	mov	w6, w1
   1b5c0:	cbnz	w3, 1b554 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x7c>
   1b5c4:	ldr	w7, [x15, #20]
   1b5c8:	add	w6, w1, w13
   1b5cc:	sub	w3, w6, w7
   1b5d0:	cmp	w1, w7
   1b5d4:	sub	w6, w1, w7
   1b5d8:	csel	w6, w6, w3, cs	// cs = hs, nlast
   1b5dc:	b	1b554 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x7c>
   1b5e0:	umaddl	x3, w5, w7, x11
   1b5e4:	mov	w6, w1
   1b5e8:	ldr	w4, [x3, #12]
   1b5ec:	b	1b554 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x7c>
   1b5f0:	add	x2, x2, #0x2c
   1b5f4:	ldaxrh	w0, [x2]
   1b5f8:	add	w1, w0, w3
   1b5fc:	stlxrh	w4, w1, [x2]
   1b600:	cbnz	w4, 1b5f4 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x11c>
   1b604:	add	w3, w3, w0, sxth
   1b608:	cmp	w3, w10
   1b60c:	cset	w0, eq	// eq = none
   1b610:	ret
   1b614:	nop
   1b618:	add	x2, x2, #0x2c
   1b61c:	mov	w0, #0x1                   	// #1
   1b620:	stlrh	w0, [x2]
   1b624:	mov	w0, w10
   1b628:	ret
   1b62c:	nop
000000000001b630 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>:
   1b630:	lsr	x4, x2, #32
   1b634:	stp	x29, x30, [sp, #-96]!
   1b638:	mov	w12, #0x2c                  	// #44
   1b63c:	mov	w30, w2
   1b640:	mov	x29, sp
   1b644:	umull	x5, w4, w12
   1b648:	ldr	x6, [x0, #32]
   1b64c:	mov	w16, w4
   1b650:	mov	w7, w1
   1b654:	add	x6, x6, x5
   1b658:	cbz	w2, 1b670 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1b65c:	ldr	x8, [x0, #24]
   1b660:	mov	w9, #0x14                  	// #20
   1b664:	umaddl	x10, w2, w9, x8
   1b668:	ldr	w10, [x10, #16]
   1b66c:	cbnz	w10, 1b820 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x1f0>
   1b670:	ldrb	w8, [x6, #33]
   1b674:	add	x11, x0, #0x8
   1b678:	ldr	x10, [x11, #56]
   1b67c:	cbz	w8, 1b700 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xd0>
   1b680:	ldr	x5, [x11, #16]
   1b684:	mov	w3, #0x14                  	// #20
   1b688:	ldr	x1, [x0, #8]
   1b68c:	ldr	w6, [x0, #184]
   1b690:	umaddl	x3, w2, w3, x5
   1b694:	ldr	w5, [x1, #12]
   1b698:	ldr	w1, [x3, #8]
   1b69c:	madd	w5, w5, w6, w1
   1b6a0:	cbz	x10, 1b6b0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x80>
   1b6a4:	mov	w1, #0x18                  	// #24
   1b6a8:	umaddl	x10, w2, w1, x10
   1b6ac:	ldr	w1, [x10, #4]
   1b6b0:	sub	w1, w4, w1
   1b6b4:	mov	w3, #0x18                  	// #24
   1b6b8:	add	w1, w1, w5
   1b6bc:	ldr	x6, [x0, #152]
   1b6c0:	add	x0, x0, #0x1c0
   1b6c4:	umull	x3, w1, w3
   1b6c8:	add	x5, x6, x3
   1b6cc:	str	w2, [x6, x3]
   1b6d0:	str	w4, [x5, #4]
   1b6d4:	ldr	w2, [x0]
   1b6d8:	str	w2, [x5, #8]
   1b6dc:	ldaxr	w3, [x0]
   1b6e0:	cmp	w3, w2
   1b6e4:	b.ne	1b6f0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xc0>  // b.any
   1b6e8:	stlxr	w4, w1, [x0]
   1b6ec:	cmp	w4, #0x0
   1b6f0:	mov	w2, w3
   1b6f4:	b.ne	1b6d8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xa8>  // b.any
   1b6f8:	ldp	x29, x30, [sp], #96
   1b6fc:	ret
   1b700:	ldr	x12, [x11, #24]
   1b704:	ldrb	w14, [x6, #32]
   1b708:	add	x12, x12, x5
   1b70c:	sub	w14, w14, #0x1
   1b710:	ldr	w6, [x12, #40]
   1b714:	cbz	x10, 1b870 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x240>
   1b718:	ldr	x5, [x0, #8]
   1b71c:	cmn	w6, #0x1
   1b720:	ldr	w13, [x5, #12]
   1b724:	b.eq	1b880 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x250>  // b.none
   1b728:	mov	w8, #0x18                  	// #24
   1b72c:	umaddl	x8, w2, w8, x10
   1b730:	ldr	w5, [x8, #20]
   1b734:	add	w6, w6, w5
   1b738:	cmp	w6, w13
   1b73c:	sub	w5, w6, w13
   1b740:	csel	w6, w5, w6, cs	// cs = hs, nlast
   1b744:	cmn	w6, #0x1
   1b748:	b.eq	1b880 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x250>  // b.none
   1b74c:	ldr	x11, [x11, #16]
   1b750:	mov	w10, #0x14                  	// #20
   1b754:	ldr	w5, [x0, #184]
   1b758:	ldr	w9, [x8, #4]
   1b75c:	umaddl	x8, w2, w10, x11
   1b760:	mul	w5, w6, w5
   1b764:	ldr	w8, [x8, #8]
   1b768:	sub	w9, w4, w9
   1b76c:	add	w5, w5, w8
   1b770:	add	w8, w9, w5
   1b774:	mov	w12, #0x18                  	// #24
   1b778:	ldr	x10, [x0, #152]
   1b77c:	mov	w5, #0x28                  	// #40
   1b780:	mov	x13, #0xffffffff            	// #4294967295
   1b784:	mov	w15, w14
   1b788:	umull	x11, w8, w12
   1b78c:	cmp	w1, w6
   1b790:	umull	x5, w1, w5
   1b794:	add	x9, x10, x11
   1b798:	add	x16, x5, #0xef
   1b79c:	str	w2, [x10, x11]
   1b7a0:	str	w4, [x9, #4]
   1b7a4:	stp	x13, x3, [x9, #8]
   1b7a8:	b.eq	1ba90 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x460>  // b.none
   1b7ac:	mov	w2, w6
   1b7b0:	add	x2, x2, x2, lsl #1
   1b7b4:	add	x1, x2, x5
   1b7b8:	add	x2, x2, x16
   1b7bc:	add	x1, x1, x15
   1b7c0:	add	x15, x2, x15
   1b7c4:	add	x1, x0, x1, lsl #3
   1b7c8:	lsl	x15, x15, #3
   1b7cc:	ldr	w2, [x1, #1912]
   1b7d0:	str	w2, [x9, #8]
   1b7d4:	ldr	w2, [x0, x15]
   1b7d8:	cmn	w2, #0x1
   1b7dc:	b.ne	1b7e4 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x1b4>  // b.any
   1b7e0:	str	w8, [x1, #1916]
   1b7e4:	add	x7, x7, x7, lsl #2
   1b7e8:	str	w8, [x1, #1912]
   1b7ec:	add	x0, x0, x7, lsl #6
   1b7f0:	add	w6, w6, w6, lsl #1
   1b7f4:	add	w14, w6, w14
   1b7f8:	mov	x1, #0x1                   	// #1
   1b7fc:	ldr	w2, [x0, #2124]
   1b800:	lsl	x1, x1, x14
   1b804:	ldr	x3, [x0, #2056]
   1b808:	add	w2, w2, #0x1
   1b80c:	str	w2, [x0, #2124]
   1b810:	orr	x1, x1, x3
   1b814:	str	x1, [x0, #2056]
   1b818:	ldp	x29, x30, [sp], #96
   1b81c:	ret
   1b820:	sub	w11, w2, #0x1
   1b824:	umaddl	x8, w11, w9, x8
   1b828:	ldr	w8, [x8, #16]
   1b82c:	cbz	w8, 1b670 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1b830:	ldr	x8, [x0, #112]
   1b834:	add	x11, x8, x11
   1b838:	ldarb	w8, [x11]
   1b83c:	tst	w8, #0xff
   1b840:	b.ne	1b670 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>  // b.any
   1b844:	fmov	d0, x3
   1b848:	add	x9, x7, x7, lsl #2
   1b84c:	add	x9, x0, x9, lsl #6
   1b850:	cnt	v0.8b, v0.8b
   1b854:	ldr	w10, [x9, #2116]
   1b858:	addv	b0, v0.8b
   1b85c:	umov	w8, v0.b[0]
   1b860:	add	w8, w10, w8, uxtb
   1b864:	str	w8, [x9, #2116]
   1b868:	b	1b670 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1b86c:	nop
   1b870:	cmn	w6, #0x1
   1b874:	b.ne	1bae8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x4b8>  // b.any
   1b878:	ldr	x5, [x0, #8]
   1b87c:	ldr	w13, [x5, #12]
   1b880:	cbz	w13, 1b6f8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xc8>
   1b884:	mov	w17, #0x28                  	// #40
   1b888:	stp	x19, x20, [x29, #16]
   1b88c:	neg	x20, x7, lsl #2
   1b890:	mov	w15, w14
   1b894:	umull	x17, w1, w17
   1b898:	sub	x20, x20, x7
   1b89c:	mov	w19, #0x18                  	// #24
   1b8a0:	add	x7, x7, x7, lsl #2
   1b8a4:	mov	w5, #0x14                  	// #20
   1b8a8:	stp	x21, x22, [x29, #32]
   1b8ac:	add	x8, x15, x17
   1b8b0:	add	x21, x17, #0xe8
   1b8b4:	add	x22, x15, x7, lsl #3
   1b8b8:	stp	x23, x24, [x29, #48]
   1b8bc:	add	x21, x21, x15
   1b8c0:	add	x8, x0, x8, lsl #3
   1b8c4:	umaddl	x23, w2, w19, x10
   1b8c8:	add	x22, x22, #0xe8
   1b8cc:	umull	x2, w2, w5
   1b8d0:	add	x21, x0, x21, lsl #3
   1b8d4:	add	x8, x8, #0x77c
   1b8d8:	lsl	x17, x17, #3
   1b8dc:	lsl	x20, x20, #6
   1b8e0:	add	x7, x0, x7, lsl #6
   1b8e4:	add	x22, x0, x22, lsl #3
   1b8e8:	stp	x25, x26, [x29, #64]
   1b8ec:	mul	w9, w13, w4
   1b8f0:	ldr	x18, [x0, #56]
   1b8f4:	mov	w4, #0x0                   	// #0
   1b8f8:	mov	x24, #0xffffffff            	// #4294967295
   1b8fc:	mov	x25, #0x1                   	// #1
   1b900:	str	x27, [x29, #80]
   1b904:	cbz	x10, 1ba20 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x3f0>
   1b908:	ldr	w5, [x12, #28]
   1b90c:	cmp	w5, #0x1
   1b910:	mov	w5, w4
   1b914:	b.eq	1b958 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x328>  // b.none
   1b918:	add	w5, w9, w5
   1b91c:	lsl	x5, x5, #4
   1b920:	ldr	x5, [x18, x5]
   1b924:	ands	x6, x3, x5
   1b928:	b.ne	1b98c <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x35c>  // b.any
   1b92c:	add	w4, w4, #0x1
   1b930:	add	x8, x8, #0x18
   1b934:	cmp	w4, w13
   1b938:	b.ne	1b904 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2d4>  // b.any
   1b93c:	ldp	x19, x20, [x29, #16]
   1b940:	ldp	x21, x22, [x29, #32]
   1b944:	ldp	x23, x24, [x29, #48]
   1b948:	ldp	x25, x26, [x29, #64]
   1b94c:	ldr	x27, [x29, #80]
   1b950:	ldp	x29, x30, [sp], #96
   1b954:	ret
   1b958:	ldrb	w6, [x12, #33]
   1b95c:	cbnz	w6, 1b918 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2e8>
   1b960:	ldr	w6, [x23, #20]
   1b964:	sub	w5, w13, w6
   1b968:	cmp	w4, w6
   1b96c:	add	w26, w5, w4
   1b970:	sub	w5, w4, w6
   1b974:	csel	w5, w5, w26, cs	// cs = hs, nlast
   1b978:	add	w5, w9, w5
   1b97c:	lsl	x5, x5, #4
   1b980:	ldr	x5, [x18, x5]
   1b984:	ands	x6, x3, x5
   1b988:	b.eq	1b92c <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2fc>  // b.none
   1b98c:	ldr	x5, [x11, #16]
   1b990:	ldr	w27, [x23, #4]
   1b994:	add	x5, x5, x2
   1b998:	ldr	w5, [x5, #8]
   1b99c:	add	w26, w16, w5
   1b9a0:	ldr	w5, [x0, #184]
   1b9a4:	mul	w5, w4, w5
   1b9a8:	sub	w5, w5, w27
   1b9ac:	ldr	x27, [x0, #152]
   1b9b0:	add	w5, w5, w26
   1b9b4:	cmp	w1, w4
   1b9b8:	umull	x26, w5, w19
   1b9bc:	str	w30, [x27, x26]
   1b9c0:	add	x26, x27, x26
   1b9c4:	str	w16, [x26, #4]
   1b9c8:	stp	x24, x6, [x26, #8]
   1b9cc:	b.eq	1ba50 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x420>  // b.none
   1b9d0:	add	x6, x20, x8
   1b9d4:	ldur	w27, [x8, #-4]
   1b9d8:	add	x6, x6, x17
   1b9dc:	str	w27, [x26, #8]
   1b9e0:	ldur	w6, [x6, #-4]
   1b9e4:	cmn	w6, #0x1
   1b9e8:	b.ne	1b9f0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x3c0>  // b.any
   1b9ec:	str	w5, [x8]
   1b9f0:	stur	w5, [x8, #-4]
   1b9f4:	add	w5, w4, w4, lsl #1
   1b9f8:	add	w5, w5, w14
   1b9fc:	ldr	x6, [x7, #2056]
   1ba00:	lsl	x5, x25, x5
   1ba04:	orr	x5, x5, x6
   1ba08:	str	x5, [x7, #2056]
   1ba0c:	ldr	w5, [x7, #2124]
   1ba10:	add	w5, w5, #0x1
   1ba14:	str	w5, [x7, #2124]
   1ba18:	b	1b92c <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2fc>
   1ba1c:	nop
   1ba20:	add	w5, w4, w9
   1ba24:	lsl	x5, x5, #4
   1ba28:	ldr	x5, [x18, x5]
   1ba2c:	ands	x6, x3, x5
   1ba30:	b.eq	1b92c <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2fc>  // b.none
   1ba34:	ldr	x5, [x11, #16]
   1ba38:	add	x5, x5, x2
   1ba3c:	ldr	w27, [x5, #8]
   1ba40:	ldr	w5, [x0, #184]
   1ba44:	add	w26, w16, w27
   1ba48:	mul	w5, w4, w5
   1ba4c:	b	1b9a8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x378>
   1ba50:	ldr	w6, [x21]
   1ba54:	cmn	w6, #0x1
   1ba58:	b.eq	1bb08 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x4d8>  // b.none
   1ba5c:	ldr	w6, [x22, #4]
   1ba60:	umaddl	x27, w6, w19, x27
   1ba64:	str	w5, [x27, #8]
   1ba68:	mov	w6, w4
   1ba6c:	add	x6, x6, x6, lsl #2
   1ba70:	add	x26, x15, x6, lsl #3
   1ba74:	add	x6, x0, x6, lsl #6
   1ba78:	add	x26, x0, x26, lsl #3
   1ba7c:	str	w5, [x26, #1860]
   1ba80:	ldr	w5, [x6, #2120]
   1ba84:	add	w5, w5, #0x1
   1ba88:	str	w5, [x6, #2120]
   1ba8c:	b	1b92c <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2fc>
   1ba90:	add	x5, x15, x5
   1ba94:	mov	w1, w1
   1ba98:	add	x5, x0, x5, lsl #3
   1ba9c:	ldr	w2, [x5, #1856]
   1baa0:	cmn	w2, #0x1
   1baa4:	add	x2, x1, x1, lsl #2
   1baa8:	add	x2, x15, x2, lsl #3
   1baac:	add	x2, x0, x2, lsl #3
   1bab0:	b.eq	1bb10 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x4e0>  // b.none
   1bab4:	ldr	w2, [x2, #1860]
   1bab8:	umaddl	x10, w2, w12, x10
   1babc:	str	w8, [x10, #8]
   1bac0:	add	x1, x1, x1, lsl #2
   1bac4:	add	x15, x15, x1, lsl #3
   1bac8:	add	x1, x0, x1, lsl #6
   1bacc:	add	x0, x0, x15, lsl #3
   1bad0:	str	w8, [x0, #1860]
   1bad4:	ldr	w0, [x1, #2120]
   1bad8:	add	w0, w0, #0x1
   1badc:	str	w0, [x1, #2120]
   1bae0:	b	1b6f8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xc8>
   1bae4:	nop
   1bae8:	ldr	x9, [x11, #16]
   1baec:	mov	w8, #0x14                  	// #20
   1baf0:	ldr	w5, [x0, #184]
   1baf4:	umaddl	x8, w2, w8, x9
   1baf8:	mul	w5, w6, w5
   1bafc:	ldr	w9, [x8, #8]
   1bb00:	mov	w8, w9
   1bb04:	b	1b768 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x138>
   1bb08:	str	w5, [x22]
   1bb0c:	b	1ba68 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x438>
   1bb10:	str	w8, [x2, #1856]
   1bb14:	b	1bac0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x490>
000000000001bb18 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>:
   1bb18:	lsr	x5, x2, #32
   1bb1c:	stp	x29, x30, [sp, #-32]!
   1bb20:	mov	w4, #0x2c                  	// #44
   1bb24:	mov	x29, sp
   1bb28:	umull	x4, w5, w4
   1bb2c:	ldr	x9, [x0, #32]
   1bb30:	stp	x19, x20, [sp, #16]
   1bb34:	mov	x19, x0
   1bb38:	add	x6, x9, x4
   1bb3c:	ldrb	w3, [x6, #36]
   1bb40:	cbz	w3, 1bc38 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x120>
   1bb44:	mov	w20, w1
   1bb48:	ldrb	w10, [x6, #32]
   1bb4c:	add	x3, x20, x20, lsl #2
   1bb50:	ldrb	w0, [x6, #34]
   1bb54:	add	x3, x19, x3, lsl #6
   1bb58:	ldr	w8, [x3, #2068]
   1bb5c:	ldr	w7, [x3, #2104]
   1bb60:	add	w8, w8, #0x1
   1bb64:	str	w8, [x3, #2068]
   1bb68:	add	w7, w7, #0x1
   1bb6c:	str	w7, [x3, #2104]
   1bb70:	cbnz	w10, 1bccc <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x1b4>
   1bb74:	ldrb	w3, [x6, #35]
   1bb78:	cbnz	w3, 1bb80 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x68>
   1bb7c:	cbz	w0, 1bd50 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x238>
   1bb80:	add	x7, x19, #0x8
   1bb84:	ldr	x6, [x7, #16]
   1bb88:	mov	w4, #0x14                  	// #20
   1bb8c:	ldr	x8, [x19, #8]
   1bb90:	ldr	w3, [x19, #184]
   1bb94:	ldr	x7, [x19, #64]
   1bb98:	umaddl	x4, w2, w4, x6
   1bb9c:	ldr	w6, [x8, #12]
   1bba0:	ldr	w4, [x4, #8]
   1bba4:	madd	w6, w3, w6, w4
   1bba8:	cbz	x7, 1bbb8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xa0>
   1bbac:	mov	w3, #0x18                  	// #24
   1bbb0:	umaddl	x3, w2, w3, x7
   1bbb4:	ldr	w4, [x3, #4]
   1bbb8:	sub	w3, w5, w4
   1bbbc:	mov	w4, #0x18                  	// #24
   1bbc0:	add	w3, w3, w6
   1bbc4:	ldr	x6, [x19, #152]
   1bbc8:	umull	x4, w3, w4
   1bbcc:	add	x7, x6, x4
   1bbd0:	str	w2, [x6, x4]
   1bbd4:	str	w5, [x7, #4]
   1bbd8:	cbz	w0, 1bbe8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xd0>
   1bbdc:	ldrb	w2, [x8, #28]
   1bbe0:	cmp	w2, #0x1
   1bbe4:	b.eq	1bd00 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x1e8>  // b.none
   1bbe8:	mov	w0, #0x140                 	// #320
   1bbec:	mov	w2, #0xffffffff            	// #-1
   1bbf0:	str	w2, [x7, #8]
   1bbf4:	umaddl	x1, w1, w0, x19
   1bbf8:	ldr	w0, [x1, #1904]
   1bbfc:	cmp	w0, w2
   1bc00:	b.eq	1bd40 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x228>  // b.none
   1bc04:	add	x0, x20, x20, lsl #2
   1bc08:	mov	w1, #0x18                  	// #24
   1bc0c:	add	x0, x19, x0, lsl #6
   1bc10:	ldr	w0, [x0, #1908]
   1bc14:	umaddl	x6, w0, w1, x6
   1bc18:	str	w3, [x6, #8]
   1bc1c:	add	x20, x20, x20, lsl #2
   1bc20:	mov	w0, #0x1                   	// #1
   1bc24:	add	x19, x19, x20, lsl #6
   1bc28:	str	w3, [x19, #1908]
   1bc2c:	ldp	x19, x20, [sp, #16]
   1bc30:	ldp	x29, x30, [sp], #32
   1bc34:	ret
   1bc38:	add	x7, x19, #0x8
   1bc3c:	ldr	x8, [x7, #16]
   1bc40:	mov	w3, #0x14                  	// #20
   1bc44:	ldr	x10, [x19, #64]
   1bc48:	mov	w0, w5
   1bc4c:	ldr	x11, [x19, #96]
   1bc50:	umaddl	x3, w2, w3, x8
   1bc54:	ldr	w3, [x3, #8]
   1bc58:	cbz	x10, 1bc70 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x158>
   1bc5c:	mov	w8, #0x18                  	// #24
   1bc60:	add	w3, w3, w5
   1bc64:	umaddl	x8, w2, w8, x10
   1bc68:	ldr	w0, [x8, #4]
   1bc6c:	sub	w0, w3, w0
   1bc70:	add	x0, x11, x0, lsl #2
   1bc74:	ldaxr	w3, [x0]
   1bc78:	sub	w8, w3, #0x1
   1bc7c:	stlxr	w10, w8, [x0]
   1bc80:	cbnz	w10, 1bc74 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x15c>
   1bc84:	cmp	w3, #0x1
   1bc88:	b.eq	1bca0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x188>  // b.none
   1bc8c:	cmp	w3, #0x0
   1bc90:	cset	w0, ne	// ne = any
   1bc94:	ldp	x19, x20, [sp, #16]
   1bc98:	ldp	x29, x30, [sp], #32
   1bc9c:	ret
   1bca0:	mov	w20, w1
   1bca4:	ldrb	w11, [x6, #36]
   1bca8:	add	x3, x20, x20, lsl #2
   1bcac:	ldrb	w10, [x6, #32]
   1bcb0:	add	x3, x19, x3, lsl #6
   1bcb4:	ldrb	w0, [x6, #34]
   1bcb8:	ldr	w8, [x3, #2104]
   1bcbc:	add	w8, w8, #0x1
   1bcc0:	str	w8, [x3, #2104]
   1bcc4:	cbnz	w11, 1bb70 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x58>
   1bcc8:	cbz	w10, 1bb84 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x6c>
   1bccc:	cbnz	w0, 1bb80 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x68>
   1bcd0:	ldr	w3, [x6, #24]
   1bcd4:	mov	x20, #0x1                   	// #1
   1bcd8:	mov	x0, x19
   1bcdc:	cmp	w3, #0x40
   1bce0:	lsl	x3, x20, x3
   1bce4:	sub	x3, x3, #0x1
   1bce8:	csinv	x3, x3, xzr, cc	// cc = lo, ul, last
   1bcec:	bl	1b630 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>
   1bcf0:	mov	w0, w20
   1bcf4:	ldp	x19, x20, [sp, #16]
   1bcf8:	ldp	x29, x30, [sp], #32
   1bcfc:	ret
   1bd00:	ldr	w2, [x19, #168]
   1bd04:	sub	w2, w2, #0x1
   1bd08:	cmp	w1, w2
   1bd0c:	b.eq	1bbe8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xd0>  // b.none
   1bd10:	add	x19, x19, #0x200
   1bd14:	ldr	w1, [x19]
   1bd18:	str	w1, [x7, #8]
   1bd1c:	ldaxr	w2, [x19]
   1bd20:	cmp	w2, w1
   1bd24:	b.ne	1bd30 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x218>  // b.any
   1bd28:	stlxr	w4, w3, [x19]
   1bd2c:	cmp	w4, #0x0
   1bd30:	mov	w1, w2
   1bd34:	b.eq	1bc94 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x17c>  // b.none
   1bd38:	b	1bd18 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x200>
   1bd3c:	nop
   1bd40:	add	x0, x20, x20, lsl #2
   1bd44:	add	x0, x19, x0, lsl #6
   1bd48:	str	w3, [x0, #1904]
   1bd4c:	b	1bc1c <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x104>
   1bd50:	add	x3, x20, x20, lsl #2
   1bd54:	add	x7, x19, #0x8
   1bd58:	add	x3, x19, x3, lsl #6
   1bd5c:	ldrb	w8, [x3, #2072]
   1bd60:	cbnz	w8, 1bb84 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x6c>
   1bd64:	ldr	w5, [x6, #12]
   1bd68:	mov	w0, #0x1                   	// #1
   1bd6c:	strb	w0, [x3, #2072]
   1bd70:	mov	x0, #0x0                   	// #0
   1bd74:	bfxil	x0, x2, #0, #32
   1bd78:	ldr	w2, [x9, x4]
   1bd7c:	cbnz	w5, 1bd88 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x270>
   1bd80:	ldr	x3, [x19, #48]
   1bd84:	ldr	w2, [x3, w2, uxtw #2]
   1bd88:	bfi	x0, x2, #32, #32
   1bd8c:	add	x20, x20, x20, lsl #2
   1bd90:	mov	x2, x0
   1bd94:	mov	x0, x19
   1bd98:	add	x19, x19, x20, lsl #6
   1bd9c:	bl	1bdb0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1bda0:	and	w0, w0, #0xff
   1bda4:	strb	wzr, [x19, #2072]
   1bda8:	b	1bc94 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x17c>
   1bdac:	nop
000000000001bdb0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>:
   1bdb0:	stp	x29, x30, [sp, #-96]!
   1bdb4:	mov	x29, sp
   1bdb8:	stp	x21, x22, [sp, #32]
   1bdbc:	mov	x21, x0
   1bdc0:	stp	x27, x28, [sp, #80]
   1bdc4:	add	x27, x0, #0x8
   1bdc8:	mov	w0, w1
   1bdcc:	stp	x23, x24, [sp, #48]
   1bdd0:	mov	x22, x0
   1bdd4:	add	x0, x0, x0, lsl #2
   1bdd8:	add	x0, x21, x0, lsl #6
   1bddc:	ldr	x28, [x27, #8]
   1bde0:	mov	x24, x2
   1bde4:	stp	x19, x20, [sp, #16]
   1bde8:	ldr	w1, [x0, #2100]
   1bdec:	str	x25, [sp, #64]
   1bdf0:	lsr	x25, x2, #32
   1bdf4:	mov	w2, #0x14                  	// #20
   1bdf8:	add	w1, w1, #0x1
   1bdfc:	umull	x2, w25, w2
   1be00:	add	x28, x28, x2
   1be04:	ldr	w2, [x28, #8]
   1be08:	str	w1, [x0, #2100]
   1be0c:	cbz	w2, 1bec4 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x114>
   1be10:	str	x26, [x29, #72]
   1be14:	mov	w23, w24
   1be18:	mov	w19, #0x0                   	// #0
   1be1c:	mov	w26, #0x2c                  	// #44
   1be20:	b	1be4c <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x9c>
   1be24:	nop
   1be28:	bfxil	x20, x3, #0, #32
   1be2c:	bfi	x20, x2, #32, #32
   1be30:	mov	x2, x20
   1be34:	bl	1bb18 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1be38:	tst	w0, #0xff
   1be3c:	b.eq	1be98 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xe8>  // b.none
   1be40:	ldr	w0, [x28, #8]
   1be44:	cmp	w0, w19
   1be48:	b.ls	1bec0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x110>  // b.plast
   1be4c:	ldr	w2, [x28, #4]
   1be50:	mov	w3, w23
   1be54:	ldr	x5, [x27, #32]
   1be58:	mov	w1, w22
   1be5c:	ldr	x4, [x27, #56]
   1be60:	add	w2, w19, w2
   1be64:	mov	x0, x21
   1be68:	add	w19, w19, #0x1
   1be6c:	ldr	w2, [x5, x2, lsl #2]
   1be70:	cbnz	x4, 1be28 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x78>
   1be74:	ldr	x3, [x27, #24]
   1be78:	umaddl	x3, w2, w26, x3
   1be7c:	ldr	w3, [x3, #16]
   1be80:	bfxil	x20, x3, #0, #32
   1be84:	bfi	x20, x2, #32, #32
   1be88:	mov	x2, x20
   1be8c:	bl	1bb18 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1be90:	tst	w0, #0xff
   1be94:	b.ne	1be40 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x90>  // b.any
   1be98:	ldr	x26, [x29, #72]
   1be9c:	mov	w0, #0x0                   	// #0
   1bea0:	ldp	x19, x20, [sp, #16]
   1bea4:	ldp	x21, x22, [sp, #32]
   1bea8:	ldp	x23, x24, [sp, #48]
   1beac:	ldp	x27, x28, [sp, #80]
   1beb0:	ldr	x25, [sp, #64]
   1beb4:	ldp	x29, x30, [sp], #96
   1beb8:	ret
   1bebc:	nop
   1bec0:	ldr	x26, [x29, #72]
   1bec4:	ldr	x1, [x27, #56]
   1bec8:	mov	w20, w24
   1becc:	cbz	x1, 1bfa8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1f8>
   1bed0:	ldr	w0, [x28, #16]
   1bed4:	cmn	w0, #0x1
   1bed8:	b.eq	1bfc0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x210>  // b.none
   1bedc:	mov	w2, #0x18                  	// #24
   1bee0:	ldr	x23, [x27, #64]
   1bee4:	umaddl	x2, w24, w2, x1
   1bee8:	ldr	w2, [x2, #8]
   1beec:	add	w0, w0, w2
   1bef0:	add	x23, x23, x0, lsl #3
   1bef4:	ldr	w0, [x23, #4]
   1bef8:	cbz	w0, 1bfc0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x210>
   1befc:	mov	w19, #0x0                   	// #0
   1bf00:	b	1bf14 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x164>
   1bf04:	nop
   1bf08:	ldr	w0, [x23, #4]
   1bf0c:	cmp	w0, w19
   1bf10:	b.ls	1bf40 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x190>  // b.plast
   1bf14:	ldr	w2, [x23]
   1bf18:	mov	w1, w22
   1bf1c:	ldr	x3, [x27, #72]
   1bf20:	mov	x0, x21
   1bf24:	add	w2, w19, w2
   1bf28:	add	w19, w19, #0x1
   1bf2c:	ldr	x2, [x3, x2, lsl #3]
   1bf30:	bl	1bb18 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1bf34:	tst	w0, #0xff
   1bf38:	b.ne	1bf08 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x158>  // b.any
   1bf3c:	b	1be9c <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xec>
   1bf40:	ldr	x2, [x21, #24]
   1bf44:	mov	w0, #0x14                  	// #20
   1bf48:	ldr	x1, [x21, #64]
   1bf4c:	add	w25, w25, #0x1
   1bf50:	umaddl	x0, w24, w0, x2
   1bf54:	cbz	x1, 1bfb8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x208>
   1bf58:	mov	w2, #0x18                  	// #24
   1bf5c:	umull	x24, w24, w2
   1bf60:	ldr	w1, [x1, x24]
   1bf64:	ldr	w2, [x0, #4]
   1bf68:	mov	w0, #0x1                   	// #1
   1bf6c:	add	w1, w1, w2
   1bf70:	cmp	w1, w25
   1bf74:	b.ne	1bea0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xf0>  // b.any
   1bf78:	ldr	x1, [x21, #112]
   1bf7c:	add	x20, x1, x20
   1bf80:	mov	w1, #0x1                   	// #1
   1bf84:	stlrb	w1, [x20]
   1bf88:	ldp	x19, x20, [sp, #16]
   1bf8c:	ldp	x21, x22, [sp, #32]
   1bf90:	ldp	x23, x24, [sp, #48]
   1bf94:	ldp	x27, x28, [sp, #80]
   1bf98:	ldr	x25, [sp, #64]
   1bf9c:	ldp	x29, x30, [sp], #96
   1bfa0:	ret
   1bfa4:	nop
   1bfa8:	ldr	x1, [x21, #24]
   1bfac:	mov	w0, #0x14                  	// #20
   1bfb0:	add	w25, w25, #0x1
   1bfb4:	umaddl	x0, w24, w0, x1
   1bfb8:	ldr	w1, [x0]
   1bfbc:	b	1bf64 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1b4>
   1bfc0:	ldr	x2, [x21, #24]
   1bfc4:	mov	w0, #0x14                  	// #20
   1bfc8:	add	w25, w25, #0x1
   1bfcc:	umaddl	x0, w24, w0, x2
   1bfd0:	b	1bf58 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1a8>
   1bfd4:	nop
000000000001bfd8 <simpler::hbg::prg::Executor::software(unsigned int)>:
   1bfd8:	stp	x29, x30, [sp, #-160]!
   1bfdc:	mov	x29, sp
   1bfe0:	stp	x19, x20, [sp, #16]
   1bfe4:	mov	w20, w1
   1bfe8:	stp	x23, x24, [sp, #48]
   1bfec:	mov	x23, x20
   1bff0:	mov	w24, #0x140                 	// #320
   1bff4:	add	x20, x20, x20, lsl #2
   1bff8:	mov	x19, x0
   1bffc:	add	x20, x0, x20, lsl #6
   1c000:	umaddl	x24, w23, w24, x0
   1c004:	stp	x21, x22, [sp, #32]
   1c008:	stp	x26, x27, [sp, #72]
   1c00c:	add	x0, x24, #0x770
   1c010:	str	x28, [sp, #88]
   1c014:	str	x0, [x29, #120]
   1c018:	ldr	x0, [x29, #120]
   1c01c:	ldr	w0, [x0]
   1c020:	cmn	w0, #0x1
   1c024:	b.eq	1c2a4 <simpler::hbg::prg::Executor::software(unsigned int)+0x2cc>  // b.none
   1c028:	mov	w1, #0x18                  	// #24
   1c02c:	ldr	x2, [x19, #152]
   1c030:	umull	x0, w0, w1
   1c034:	add	x3, x2, x0
   1c038:	ldr	w1, [x3, #8]
   1c03c:	str	w1, [x20, #1904]
   1c040:	cmn	w1, #0x1
   1c044:	b.ne	1c04c <simpler::hbg::prg::Executor::software(unsigned int)+0x74>  // b.any
   1c048:	str	w1, [x20, #1908]
   1c04c:	ldr	w4, [x3, #4]
   1c050:	mov	w1, #0x2c                  	// #44
   1c054:	ldr	x5, [x2, x0]
   1c058:	ldr	w21, [x2, x0]
   1c05c:	ldr	x3, [x19, #32]
   1c060:	umull	x0, w4, w1
   1c064:	str	x5, [x29, #104]
   1c068:	str	w4, [x29, #112]
   1c06c:	add	x28, x3, x0
   1c070:	ldrb	w1, [x28, #32]
   1c074:	cbnz	w1, 1c0c8 <simpler::hbg::prg::Executor::software(unsigned int)+0xf0>
   1c078:	ldr	w1, [x28, #12]
   1c07c:	bfxil	x27, x21, #0, #32
   1c080:	ldr	w0, [x3, x0]
   1c084:	cbnz	w1, 1c090 <simpler::hbg::prg::Executor::software(unsigned int)+0xb8>
   1c088:	ldr	x1, [x19, #48]
   1c08c:	ldr	w0, [x1, w0, uxtw #2]
   1c090:	bfi	x27, x0, #32, #32
   1c094:	mov	w1, w23
   1c098:	mov	x2, x27
   1c09c:	mov	x0, x19
   1c0a0:	bl	1bdb0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1c0a4:	ands	w0, w0, #0xff
   1c0a8:	b.ne	1c018 <simpler::hbg::prg::Executor::software(unsigned int)+0x40>  // b.any
   1c0ac:	ldp	x19, x20, [sp, #16]
   1c0b0:	ldp	x21, x22, [sp, #32]
   1c0b4:	ldp	x23, x24, [sp, #48]
   1c0b8:	ldp	x26, x27, [sp, #72]
   1c0bc:	ldr	x28, [sp, #88]
   1c0c0:	ldp	x29, x30, [sp], #160
   1c0c4:	ret
   1c0c8:	dsb	ld
   1c0cc:	ldr	w0, [x28, #24]
   1c0d0:	cmp	w0, #0x3f
   1c0d4:	b.ls	1c2c8 <simpler::hbg::prg::Executor::software(unsigned int)+0x2f0>  // b.plast
   1c0d8:	ldr	w1, [x20, #2112]
   1c0dc:	mov	x22, #0xffffffffffffffff    	// #-1
   1c0e0:	str	x25, [x29, #64]
   1c0e4:	add	w0, w1, w0
   1c0e8:	str	w0, [x20, #2112]
   1c0ec:	add	x0, x29, #0x98
   1c0f0:	mov	w24, #0x0                   	// #0
   1c0f4:	str	x0, [x29, #128]
   1c0f8:	b	1c138 <simpler::hbg::prg::Executor::software(unsigned int)+0x160>
   1c0fc:	nop
   1c100:	ldr	x1, [x19, #48]
   1c104:	add	w0, w24, w2
   1c108:	ldr	w0, [x1, x0, lsl #2]
   1c10c:	bfi	x26, x0, #32, #32
   1c110:	mov	x0, x19
   1c114:	mov	x1, x26
   1c118:	bl	1aca0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1c11c:	add	x25, x0, #0xc0
   1c120:	ldrb	w6, [x25, #17]
   1c124:	cbnz	w6, 1c17c <simpler::hbg::prg::Executor::software(unsigned int)+0x1a4>
   1c128:	ldr	w0, [x28, #24]
   1c12c:	add	w24, w24, #0x1
   1c130:	cmp	w0, w24
   1c134:	b.ls	1c270 <simpler::hbg::prg::Executor::software(unsigned int)+0x298>  // b.plast
   1c138:	ldr	w0, [x28, #12]
   1c13c:	bfxil	x26, x21, #0, #32
   1c140:	ldr	w2, [x28]
   1c144:	cbz	w0, 1c100 <simpler::hbg::prg::Executor::software(unsigned int)+0x128>
   1c148:	udiv	w1, w24, w0
   1c14c:	ldp	w6, w7, [x28, #4]
   1c150:	msub	w0, w1, w0, w24
   1c154:	mul	w0, w0, w7
   1c158:	madd	w0, w1, w6, w0
   1c15c:	add	w0, w0, w2
   1c160:	bfi	x26, x0, #32, #32
   1c164:	mov	x0, x19
   1c168:	mov	x1, x26
   1c16c:	bl	1aca0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1c170:	add	x25, x0, #0xc0
   1c174:	ldrb	w6, [x25, #17]
   1c178:	cbz	w6, 1c128 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>
   1c17c:	ldrb	w8, [x25, #16]
   1c180:	ldr	x1, [x0, #192]
   1c184:	ldr	x0, [x29, #128]
   1c188:	and	x2, x8, #0xff
   1c18c:	stp	w6, w8, [x29, #136]
   1c190:	str	xzr, [x29, #152]
   1c194:	bl	8f60 <memcpy@plt>
   1c198:	ldp	w6, w8, [x29, #136]
   1c19c:	lsl	w8, w8, #3
   1c1a0:	cmp	w8, #0x3f
   1c1a4:	b.hi	1c1c0 <simpler::hbg::prg::Executor::software(unsigned int)+0x1e8>  // b.pmore
   1c1a8:	ldr	x0, [x29, #152]
   1c1ac:	mov	w1, #0x40                  	// #64
   1c1b0:	sub	w1, w1, w8
   1c1b4:	lsl	x8, x0, x1
   1c1b8:	asr	x8, x8, x1
   1c1bc:	str	x8, [x29, #152]
   1c1c0:	cmp	w6, #0x3
   1c1c4:	b.eq	1c2f0 <simpler::hbg::prg::Executor::software(unsigned int)+0x318>  // b.none
   1c1c8:	b.ls	1c248 <simpler::hbg::prg::Executor::software(unsigned int)+0x270>  // b.plast
   1c1cc:	cmp	w6, #0x5
   1c1d0:	b.eq	1c338 <simpler::hbg::prg::Executor::software(unsigned int)+0x360>  // b.none
   1c1d4:	b.cc	1c320 <simpler::hbg::prg::Executor::software(unsigned int)+0x348>  // b.lo, b.ul, b.last
   1c1d8:	cmp	w6, #0x6
   1c1dc:	b.ne	1c128 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1c1e0:	ldr	x0, [x29, #152]
   1c1e4:	ldr	x1, [x25, #8]
   1c1e8:	cmp	x1, x0
   1c1ec:	cset	w0, ge	// ge = tcont
   1c1f0:	cbnz	w0, 1c128 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>
   1c1f4:	ldr	w1, [x20, #2108]
   1c1f8:	mov	x0, #0x1                   	// #1
   1c1fc:	lsl	x0, x0, x24
   1c200:	mov	x2, x26
   1c204:	add	w1, w1, #0x1
   1c208:	str	w1, [x20, #2108]
   1c20c:	bic	x22, x22, x0
   1c210:	mov	w1, w23
   1c214:	mov	x0, x19
   1c218:	bl	1bdb0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1c21c:	ands	w0, w0, #0xff
   1c220:	b.ne	1c128 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1c224:	ldr	x25, [x29, #64]
   1c228:	ldp	x19, x20, [sp, #16]
   1c22c:	ldp	x21, x22, [sp, #32]
   1c230:	ldp	x23, x24, [sp, #48]
   1c234:	ldp	x26, x27, [sp, #72]
   1c238:	ldr	x28, [sp, #88]
   1c23c:	ldp	x29, x30, [sp], #160
   1c240:	ret
   1c244:	nop
   1c248:	cmp	w6, #0x1
   1c24c:	b.eq	1c308 <simpler::hbg::prg::Executor::software(unsigned int)+0x330>  // b.none
   1c250:	cmp	w6, #0x2
   1c254:	b.ne	1c128 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1c258:	ldr	x0, [x29, #152]
   1c25c:	ldr	x1, [x25, #8]
   1c260:	cmp	x1, x0
   1c264:	cset	w0, ne	// ne = any
   1c268:	b	1c1f0 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c26c:	nop
   1c270:	ldr	x25, [x29, #64]
   1c274:	cbz	x22, 1c018 <simpler::hbg::prg::Executor::software(unsigned int)+0x40>
   1c278:	ldp	x2, x4, [x29, #104]
   1c27c:	mov	x0, x19
   1c280:	mov	x3, x22
   1c284:	mov	w1, w23
   1c288:	bfxil	x2, x21, #0, #32
   1c28c:	bfi	x2, x4, #32, #32
   1c290:	bl	1b630 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>
   1c294:	ldr	x0, [x29, #120]
   1c298:	ldr	w0, [x0]
   1c29c:	cmn	w0, #0x1
   1c2a0:	b.ne	1c028 <simpler::hbg::prg::Executor::software(unsigned int)+0x50>  // b.any
   1c2a4:	ldp	x19, x20, [sp, #16]
   1c2a8:	mov	w0, #0x1                   	// #1
   1c2ac:	ldp	x21, x22, [sp, #32]
   1c2b0:	ldp	x23, x24, [sp, #48]
   1c2b4:	ldp	x26, x27, [sp, #72]
   1c2b8:	ldr	x28, [sp, #88]
   1c2bc:	ldp	x29, x30, [sp], #160
   1c2c0:	ret
   1c2c4:	nop
   1c2c8:	ldr	w1, [x20, #2112]
   1c2cc:	mov	x22, #0x1                   	// #1
   1c2d0:	lsl	x22, x22, x0
   1c2d4:	sub	x22, x22, #0x1
   1c2d8:	add	w1, w1, w0
   1c2dc:	str	w1, [x20, #2112]
   1c2e0:	cbz	w0, 1c274 <simpler::hbg::prg::Executor::software(unsigned int)+0x29c>
   1c2e4:	str	x25, [x29, #64]
   1c2e8:	b	1c0ec <simpler::hbg::prg::Executor::software(unsigned int)+0x114>
   1c2ec:	nop
   1c2f0:	ldr	x0, [x29, #152]
   1c2f4:	ldr	x1, [x25, #8]
   1c2f8:	cmp	x1, x0
   1c2fc:	cset	w0, lt	// lt = tstop
   1c300:	b	1c1f0 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c304:	nop
   1c308:	ldr	x0, [x29, #152]
   1c30c:	ldr	x1, [x25, #8]
   1c310:	cmp	x1, x0
   1c314:	cset	w0, eq	// eq = none
   1c318:	b	1c1f0 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c31c:	nop
   1c320:	ldr	x0, [x29, #152]
   1c324:	ldr	x1, [x25, #8]
   1c328:	cmp	x1, x0
   1c32c:	cset	w0, gt
   1c330:	b	1c1f0 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c334:	nop
   1c338:	ldr	x0, [x29, #152]
   1c33c:	ldr	x1, [x25, #8]
   1c340:	cmp	x1, x0
   1c344:	cset	w0, le
   1c348:	b	1c1f0 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1c34c:	nop
000000000001c350 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)>:
   1c350:	ldr	x4, [x0, #8]
   1c354:	ldur	x3, [x2, #-64]
   1c358:	ldr	w4, [x4, #44]
   1c35c:	lsr	x5, x3, #62
   1c360:	cbnz	x5, 1c3a0 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x50>
   1c364:	mov	w5, w3
   1c368:	cmp	w3, w4
   1c36c:	b.cs	1c398 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.hs, b.nlast
   1c370:	ldr	x7, [x0, #24]
   1c374:	and	x6, x3, #0xffffffff
   1c378:	add	x4, x6, x6, lsl #2
   1c37c:	mov	w3, #0x0                   	// #0
   1c380:	add	x4, x7, x4, lsl #2
   1c384:	ldr	w7, [x4, #4]
   1c388:	ldr	w8, [x4, #16]
   1c38c:	sub	w7, w7, w8
   1c390:	cmp	w7, w3
   1c394:	b.hi	1c3d0 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x80>  // b.pmore
   1c398:	mov	w0, #0x0                   	// #0
   1c39c:	ret
   1c3a0:	ubfx	x5, x3, #32, #20
   1c3a4:	cmp	w5, w4
   1c3a8:	b.cs	1c398 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.hs, b.nlast
   1c3ac:	ldr	x7, [x0, #24]
   1c3b0:	mov	w4, #0x14                  	// #20
   1c3b4:	mov	w6, w5
   1c3b8:	umaddl	x4, w5, w4, x7
   1c3bc:	ldr	w7, [x4, #4]
   1c3c0:	ldr	w8, [x4, #16]
   1c3c4:	sub	w7, w7, w8
   1c3c8:	cmp	w7, w3
   1c3cc:	b.ls	1c398 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.plast
   1c3d0:	stp	x29, x30, [sp, #-48]!
   1c3d4:	mov	x29, sp
   1c3d8:	ldr	x7, [x0, #64]
   1c3dc:	stp	x21, x22, [sp, #32]
   1c3e0:	mov	x22, #0x0                   	// #0
   1c3e4:	stp	x19, x20, [sp, #16]
   1c3e8:	bfxil	x22, x5, #0, #32
   1c3ec:	cbz	x7, 1c480 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x130>
   1c3f0:	add	x6, x6, x6, lsl #1
   1c3f4:	lsl	x6, x6, #3
   1c3f8:	ldr	w4, [x7, x6]
   1c3fc:	add	w3, w4, w3
   1c400:	mov	x20, x2
   1c404:	mov	w21, w1
   1c408:	mov	x19, x0
   1c40c:	bfi	x22, x3, #32, #32
   1c410:	mov	x1, x22
   1c414:	bl	1aca0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1c418:	cmp	x20, x0
   1c41c:	b.eq	1c438 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xe8>  // b.none
   1c420:	mov	w0, #0x0                   	// #0
   1c424:	ldp	x19, x20, [sp, #16]
   1c428:	ldp	x21, x22, [sp, #32]
   1c42c:	ldp	x29, x30, [sp], #48
   1c430:	ret
   1c434:	nop
   1c438:	mov	x2, x22
   1c43c:	mov	w1, w21
   1c440:	mov	x0, x19
   1c444:	bl	1bdb0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1c448:	ands	w0, w0, #0xff
   1c44c:	b.eq	1c420 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xd0>  // b.none
   1c450:	mov	w1, #0x140                 	// #320
   1c454:	umaddl	x1, w21, w1, x19
   1c458:	ldr	w1, [x1, #1904]
   1c45c:	cmn	w1, #0x1
   1c460:	b.eq	1c424 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xd4>  // b.none
   1c464:	mov	w1, w21
   1c468:	mov	x0, x19
   1c46c:	ldp	x21, x22, [sp, #32]
   1c470:	ldp	x19, x20, [sp, #16]
   1c474:	ldp	x29, x30, [sp], #48
   1c478:	b	1bfd8 <simpler::hbg::prg::Executor::software(unsigned int)>
   1c47c:	nop
   1c480:	ldr	w4, [x4]
   1c484:	b	1c3fc <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xac>
000000000001c488 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)::{lambda(void*, ChipTaskSlotState&)#1}::_FUN(void*, ChipTaskSlotState&)>:
   1c488:	dsb	ld
   1c48c:	ldr	w3, [x0, #168]
   1c490:	mov	x2, x1
   1c494:	sub	w1, w3, #0x1
   1c498:	b	1c350 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)>
   1c49c:	nop
000000000001c4a0 <simpler::hbg::prg::Executor::flush(unsigned int)>:
   1c4a0:	mov	w9, w1
   1c4a4:	add	x8, x9, x9, lsl #2
   1c4a8:	add	x7, x0, x8, lsl #6
   1c4ac:	ldr	x5, [x7, #2056]
   1c4b0:	cbz	x5, 1c580 <simpler::hbg::prg::Executor::flush(unsigned int)+0xe0>
   1c4b4:	mov	w3, #0x28                  	// #40
   1c4b8:	mov	x2, #0xef                  	// #239
   1c4bc:	mvni	v0.2s, #0x0
   1c4c0:	mov	w10, #0xaaab                	// #43691
   1c4c4:	umaddl	x1, w1, w3, x2
   1c4c8:	lsl	x8, x8, #3
   1c4cc:	movk	w10, #0xaaaa, lsl #16
   1c4d0:	mov	w11, #0x18                  	// #24
   1c4d4:	rbit	x3, x5
   1c4d8:	clz	x3, x3
   1c4dc:	umull	x2, w3, w10
   1c4e0:	lsr	x2, x2, #32
   1c4e4:	lsr	w2, w2, #1
   1c4e8:	add	w4, w2, w2, lsl #1
   1c4ec:	add	x12, x2, x2, lsl #1
   1c4f0:	sub	w3, w3, w4
   1c4f4:	add	x4, x3, x1
   1c4f8:	add	x4, x4, x12
   1c4fc:	lsl	x4, x4, #3
   1c500:	ldr	w13, [x0, x4]
   1c504:	cmn	w13, #0x1
   1c508:	b.eq	1c568 <simpler::hbg::prg::Executor::flush(unsigned int)+0xc8>  // b.none
   1c50c:	add	x6, x8, x12
   1c510:	add	x4, x3, #0x9
   1c514:	add	x6, x6, x3
   1c518:	add	x4, x4, x12
   1c51c:	add	x6, x0, x6, lsl #3
   1c520:	add	x4, x0, x4, lsl #6
   1c524:	ldr	x14, [x0, #152]
   1c528:	ldr	w6, [x6, #1916]
   1c52c:	ldr	w12, [x4]
   1c530:	umaddl	x6, w6, w11, x14
   1c534:	str	w12, [x6, #8]
   1c538:	ldaxr	w14, [x4]
   1c53c:	cmp	w14, w12
   1c540:	b.ne	1c54c <simpler::hbg::prg::Executor::flush(unsigned int)+0xac>  // b.any
   1c544:	stlxr	w15, w13, [x4]
   1c548:	cmp	w15, #0x0
   1c54c:	mov	w12, w14
   1c550:	b.ne	1c534 <simpler::hbg::prg::Executor::flush(unsigned int)+0x94>  // b.any
   1c554:	add	x2, x2, x2, lsl #1
   1c558:	add	x2, x8, x2
   1c55c:	add	x2, x3, x2
   1c560:	add	x2, x0, x2, lsl #3
   1c564:	str	d0, [x2, #1912]
   1c568:	ldr	w2, [x7, #2064]
   1c56c:	sub	x3, x5, #0x1
   1c570:	ands	x5, x5, x3
   1c574:	add	w2, w2, #0x1
   1c578:	str	w2, [x7, #2064]
   1c57c:	b.ne	1c4d4 <simpler::hbg::prg::Executor::flush(unsigned int)+0x34>  // b.any
   1c580:	add	x9, x9, x9, lsl #2
   1c584:	add	x0, x0, x9, lsl #6
   1c588:	str	xzr, [x0, #2056]
   1c58c:	ret
000000000001c590 <simpler::hbg::prg::Executor::advance()>:
   1c590:	ldrb	w6, [x0, #1764]
   1c594:	cbz	w6, 1c618 <simpler::hbg::prg::Executor::advance()+0x88>
   1c598:	cmp	w6, #0x1
   1c59c:	b.eq	1c710 <simpler::hbg::prg::Executor::advance()+0x180>  // b.none
   1c5a0:	ldr	x3, [x0, #8]
   1c5a4:	ldr	w1, [x3, #12]
   1c5a8:	cbz	w1, 1c5f8 <simpler::hbg::prg::Executor::advance()+0x68>
   1c5ac:	mov	w2, #0x0                   	// #0
   1c5b0:	ldr	w4, [x0, #1760]
   1c5b4:	ldr	x5, [x0, #144]
   1c5b8:	b	1c5cc <simpler::hbg::prg::Executor::advance()+0x3c>
   1c5bc:	nop
   1c5c0:	ldr	w1, [x3, #12]
   1c5c4:	cmp	w1, w2
   1c5c8:	b.ls	1c5f8 <simpler::hbg::prg::Executor::advance()+0x68>  // b.plast
   1c5cc:	ubfiz	x1, x2, #6, #32
   1c5d0:	add	x1, x5, x1
   1c5d4:	add	x1, x1, #0x4
   1c5d8:	ldar	w1, [x1]
   1c5dc:	add	w2, w2, #0x1
   1c5e0:	cmp	w4, w1
   1c5e4:	b.eq	1c5c0 <simpler::hbg::prg::Executor::advance()+0x30>  // b.none
   1c5e8:	mov	w1, #0x0                   	// #0
   1c5ec:	mov	w0, w1
   1c5f0:	ret
   1c5f4:	nop
   1c5f8:	cmp	w6, #0x1
   1c5fc:	b.eq	1c770 <simpler::hbg::prg::Executor::advance()+0x1e0>  // b.none
   1c600:	cmp	w6, #0x2
   1c604:	b.ne	1c5e8 <simpler::hbg::prg::Executor::advance()+0x58>  // b.any
   1c608:	strb	wzr, [x0, #1764]
   1c60c:	mov	w1, #0x1                   	// #1
   1c610:	b	1c5ec <simpler::hbg::prg::Executor::advance()+0x5c>
   1c614:	nop
   1c618:	add	x1, x0, #0x1c0
   1c61c:	ldr	x5, [x0, #152]
   1c620:	ldr	w2, [x1]
   1c624:	cmn	w2, #0x1
   1c628:	mov	w4, #0xffffffff            	// #-1
   1c62c:	b.eq	1c768 <simpler::hbg::prg::Executor::advance()+0x1d8>  // b.none
   1c630:	ldaxr	w7, [x1]
   1c634:	stxr	w2, w4, [x1]
   1c638:	cbnz	w2, 1c630 <simpler::hbg::prg::Executor::advance()+0xa0>
   1c63c:	mov	w1, w7
   1c640:	mov	w6, #0x18                  	// #24
   1c644:	cmp	w7, w4
   1c648:	b.ne	1c654 <simpler::hbg::prg::Executor::advance()+0xc4>  // b.any
   1c64c:	b	1c768 <simpler::hbg::prg::Executor::advance()+0x1d8>
   1c650:	mov	w1, w3
   1c654:	umaddl	x2, w1, w6, x5
   1c658:	ldr	w3, [x2, #8]
   1c65c:	str	w4, [x2, #8]
   1c660:	mov	w4, w1
   1c664:	cmn	w3, #0x1
   1c668:	b.ne	1c650 <simpler::hbg::prg::Executor::advance()+0xc0>  // b.any
   1c66c:	ldr	w2, [x0, #1768]
   1c670:	cmn	w2, #0x1
   1c674:	b.eq	1c708 <simpler::hbg::prg::Executor::advance()+0x178>  // b.none
   1c678:	ldr	w2, [x0, #1772]
   1c67c:	umaddl	x5, w2, w6, x5
   1c680:	str	w1, [x5, #8]
   1c684:	ldr	w1, [x0, #1768]
   1c688:	str	w7, [x0, #1772]
   1c68c:	cmn	w1, #0x1
   1c690:	b.eq	1c5e8 <simpler::hbg::prg::Executor::advance()+0x58>  // b.none
   1c694:	ldrb	w2, [x0, #1764]
   1c698:	cbnz	w2, 1c5e8 <simpler::hbg::prg::Executor::advance()+0x58>
   1c69c:	ldr	w2, [x0, #1760]
   1c6a0:	cmn	w2, #0x1
   1c6a4:	b.eq	1c5e8 <simpler::hbg::prg::Executor::advance()+0x58>  // b.none
   1c6a8:	mov	w5, #0x18                  	// #24
   1c6ac:	ldr	x3, [x0, #152]
   1c6b0:	add	w2, w2, #0x1
   1c6b4:	str	w2, [x0, #1760]
   1c6b8:	umull	x1, w1, w5
   1c6bc:	mov	w4, #0x1                   	// #1
   1c6c0:	strb	w4, [x0, #1764]
   1c6c4:	add	x2, x3, x1
   1c6c8:	ldr	w2, [x2, #8]
   1c6cc:	str	w2, [x0, #1768]
   1c6d0:	cmn	w2, #0x1
   1c6d4:	b.ne	1c6dc <simpler::hbg::prg::Executor::advance()+0x14c>  // b.any
   1c6d8:	str	w2, [x0, #1772]
   1c6dc:	add	x2, x0, #0x200
   1c6e0:	ldr	x3, [x3, x1]
   1c6e4:	add	x1, x0, #0x188
   1c6e8:	stur	x3, [x2, #-116]
   1c6ec:	str	wzr, [x1]
   1c6f0:	add	x1, x0, #0x180
   1c6f4:	ldr	w0, [x0, #1760]
   1c6f8:	stlr	w0, [x1]
   1c6fc:	mov	w1, #0x1                   	// #1
   1c700:	b	1c5ec <simpler::hbg::prg::Executor::advance()+0x5c>
   1c704:	nop
   1c708:	str	w1, [x0, #1768]
   1c70c:	b	1c688 <simpler::hbg::prg::Executor::advance()+0xf8>
   1c710:	add	x1, x0, #0x184
   1c714:	ldar	w1, [x1]
   1c718:	ldr	w4, [x0, #1760]
   1c71c:	cmp	w4, w1
   1c720:	b.ne	1c5e8 <simpler::hbg::prg::Executor::advance()+0x58>  // b.any
   1c724:	ldr	x3, [x0, #8]
   1c728:	ldr	w1, [x3, #12]
   1c72c:	cbz	w1, 1c770 <simpler::hbg::prg::Executor::advance()+0x1e0>
   1c730:	mov	w2, #0x0                   	// #0
   1c734:	ldr	x5, [x0, #144]
   1c738:	b	1c74c <simpler::hbg::prg::Executor::advance()+0x1bc>
   1c73c:	nop
   1c740:	ldr	w1, [x3, #12]
   1c744:	cmp	w2, w1
   1c748:	b.cs	1c770 <simpler::hbg::prg::Executor::advance()+0x1e0>  // b.hs, b.nlast
   1c74c:	ubfiz	x1, x2, #6, #32
   1c750:	add	x1, x5, x1
   1c754:	ldar	w1, [x1]
   1c758:	add	w2, w2, #0x1
   1c75c:	cmp	w4, w1
   1c760:	b.eq	1c740 <simpler::hbg::prg::Executor::advance()+0x1b0>  // b.none
   1c764:	b	1c5e8 <simpler::hbg::prg::Executor::advance()+0x58>
   1c768:	ldr	w1, [x0, #1768]
   1c76c:	b	1c68c <simpler::hbg::prg::Executor::advance()+0xfc>
   1c770:	mov	w2, #0x2                   	// #2
   1c774:	mov	w1, #0x1                   	// #1
   1c778:	strb	w2, [x0, #1764]
   1c77c:	b	1c5ec <simpler::hbg::prg::Executor::advance()+0x5c>
000000000001c780 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)>:
   1c780:	stp	x29, x30, [sp, #-176]!
   1c784:	mov	x29, sp
   1c788:	ldr	x3, [x0]
   1c78c:	str	x25, [sp, #64]
   1c790:	ldr	x4, [x3, #8]
   1c794:	ldr	x25, [x4, #16]
   1c798:	cbz	x25, 1cbfc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x47c>
   1c79c:	str	x24, [x29, #56]
   1c7a0:	str	x26, [x29, #72]
   1c7a4:	ldr	x26, [x3]
   1c7a8:	add	x24, x26, #0x680
   1c7ac:	add	x3, x24, #0x30, lsl #12
   1c7b0:	ldr	w3, [x3, #2056]
   1c7b4:	cbz	w3, 1cbe0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x460>
   1c7b8:	stp	x21, x22, [x29, #32]
   1c7bc:	mov	w4, #0x1                   	// #1
   1c7c0:	adrp	x22, 1c000 <simpler::hbg::prg::Executor::software(unsigned int)+0x28>
   1c7c4:	str	x0, [x29, #152]
   1c7c8:	stp	x19, x20, [x29, #16]
   1c7cc:	add	x0, x22, #0x488
   1c7d0:	stp	x27, x28, [x29, #80]
   1c7d4:	str	x23, [x29, #48]
   1c7d8:	str	x1, [x29, #120]
   1c7dc:	str	w2, [x29, #168]
   1c7e0:	str	x0, [x29, #128]
   1c7e4:	str	d8, [x29, #96]
   1c7e8:	ldaxr	w0, [x24]
   1c7ec:	cmp	w0, #0x0
   1c7f0:	b.ne	1c7fc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x7c>  // b.any
   1c7f4:	stxr	w1, w4, [x24]
   1c7f8:	cbnz	w1, 1c7e8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x68>
   1c7fc:	b.ne	1cd40 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5c0>  // b.any
   1c800:	movi	v8.2s, #0x0
   1c804:	add	x27, x25, #0x40
   1c808:	add	x28, x24, #0x30, lsl #12
   1c80c:	mov	w22, w4
   1c810:	mov	w21, #0xc20                 	// #3104
   1c814:	mov	x20, #0x10                  	// #16
   1c818:	str	wzr, [x29, #172]
   1c81c:	ldr	x1, [x27]
   1c820:	ldr	x0, [x25]
   1c824:	cmp	x1, x0
   1c828:	b.cc	1c998 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x218>  // b.lo, b.ul, b.last
   1c82c:	add	x0, x24, #0x30, lsl #12
   1c830:	ldr	w0, [x0, #2056]
   1c834:	subs	w28, w0, #0x1
   1c838:	b.mi	1c978 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1f8>  // b.first
   1c83c:	mov	w0, #0xc20                 	// #3104
   1c840:	adrp	x23, 5a000 <__FRAME_END__+0x10344>
   1c844:	mov	w25, #0x1                   	// #1
   1c848:	smull	x0, w28, w0
   1c84c:	ldr	x22, [x23, #3912]
   1c850:	add	x1, x0, #0x69c
   1c854:	add	x0, x0, #0x18
   1c858:	add	x21, x26, x1
   1c85c:	add	x20, x24, x0
   1c860:	ldr	w1, [x21, #3068]
   1c864:	cmp	w1, #0x0
   1c868:	b.le	1c950 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1d0>
   1c86c:	ldr	x0, [x23, #3912]
   1c870:	mov	x8, x20
   1c874:	mov	x26, x21
   1c878:	mov	x9, #0xffffffffffffffff    	// #-1
   1c87c:	mov	w19, #0x0                   	// #0
   1c880:	str	x0, [x29, #144]
   1c884:	ldrb	w0, [x26, #4]
   1c888:	cbnz	w0, 1c93c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1bc>
   1c88c:	ldr	w0, [x26]
   1c890:	cbz	w0, 1c8e8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x168>
   1c894:	cmp	w0, #0x1
   1c898:	b.ls	1c8fc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x17c>  // b.plast
   1c89c:	mov	w3, #0x65                  	// #101
   1c8a0:	stlr	wzr, [x24]
   1c8a4:	cbnz	w3, 1cb30 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1c8a8:	ldr	x2, [x29, #152]
   1c8ac:	mov	w0, #0x1                   	// #1
   1c8b0:	ldr	w3, [x29, #172]
   1c8b4:	ldr	w1, [x2, #1784]
   1c8b8:	add	w23, w1, w3
   1c8bc:	str	w23, [x2, #1784]
   1c8c0:	ldp	x19, x20, [x29, #16]
   1c8c4:	ldp	x21, x22, [x29, #32]
   1c8c8:	ldp	x23, x24, [x29, #48]
   1c8cc:	ldp	x26, x27, [x29, #72]
   1c8d0:	ldr	x28, [x29, #88]
   1c8d4:	ldr	d8, [x29, #96]
   1c8d8:	ldr	x25, [sp, #64]
   1c8dc:	ldp	x29, x30, [sp], #176
   1c8e0:	ret
   1c8e4:	nop
   1c8e8:	ldur	x1, [x26, #12]
   1c8ec:	cbz	x1, 1c8fc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x17c>
   1c8f0:	and	x27, x1, #0xffffffffffffffc0
   1c8f4:	cmp	x27, x9
   1c8f8:	b.ne	1cb88 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x408>  // b.any
   1c8fc:	ldr	x1, [x29, #144]
   1c900:	sbfiz	x0, x0, #4, #32
   1c904:	str	x9, [x29, #160]
   1c908:	ldr	x1, [x1, x0]
   1c90c:	cbz	x1, 1c89c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x11c>
   1c910:	mov	x0, x8
   1c914:	str	x8, [x29, #136]
   1c918:	blr	x1
   1c91c:	and	w1, w0, #0xff
   1c920:	cmp	w1, #0x2
   1c924:	ldr	x8, [x29, #136]
   1c928:	ldr	x9, [x29, #160]
   1c92c:	b.eq	1cd48 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5c8>  // b.none
   1c930:	cmp	w1, #0x1
   1c934:	b.eq	1cd08 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x588>  // b.none
   1c938:	ldr	w1, [x21, #3068]
   1c93c:	add	w19, w19, #0x1
   1c940:	add	x26, x26, #0x30
   1c944:	add	x8, x8, #0x30
   1c948:	cmp	w19, w1
   1c94c:	b.lt	1c884 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x104>  // b.tstop
   1c950:	ldrb	w0, [x21, #3076]
   1c954:	cbz	w0, 1c964 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1e4>
   1c958:	ldr	w0, [x21, #3072]
   1c95c:	cmp	w0, #0x0
   1c960:	b.le	1cca8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x528>
   1c964:	sub	w28, w28, #0x1
   1c968:	sub	x21, x21, #0xc20
   1c96c:	sub	x20, x20, #0xc20
   1c970:	cmn	w28, #0x1
   1c974:	b.ne	1c860 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xe0>  // b.any
   1c978:	stlr	wzr, [x24]
   1c97c:	ldr	x2, [x29, #152]
   1c980:	mov	w0, #0x1                   	// #1
   1c984:	ldr	w3, [x29, #172]
   1c988:	ldr	w1, [x2, #1784]
   1c98c:	add	w23, w1, w3
   1c990:	str	w23, [x2, #1784]
   1c994:	b	1c8c0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x140>
   1c998:	and	x0, x1, #0xfff
   1c99c:	add	x2, x0, #0x2
   1c9a0:	add	x2, x25, x2, lsl #6
   1c9a4:	ldar	x3, [x2]
   1c9a8:	add	x1, x1, #0x1
   1c9ac:	cmp	x3, x1
   1c9b0:	b.ne	1c82c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xac>  // b.any
   1c9b4:	add	x0, x25, x0, lsl #6
   1c9b8:	ldr	x2, [x2, #8]
   1c9bc:	ldp	w11, w12, [x0, #160]
   1c9c0:	ldr	w9, [x0, #168]
   1c9c4:	ldp	x1, x10, [x0, #144]
   1c9c8:	ldr	w0, [x0, #172]
   1c9cc:	stlr	x3, [x27]
   1c9d0:	cbnz	w0, 1cac0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x340>
   1c9d4:	ldr	w8, [x28, #2056]
   1c9d8:	cmp	w8, #0x0
   1c9dc:	b.le	1ca28 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2a8>
   1c9e0:	ldr	x0, [x24, #16]
   1c9e4:	cmp	x2, x0
   1c9e8:	b.eq	1cd10 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x590>  // b.none
   1c9ec:	mov	x3, #0x12b0                	// #4784
   1c9f0:	add	x0, x26, x3
   1c9f4:	mov	w3, #0x0                   	// #0
   1c9f8:	b	1ca0c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x28c>
   1c9fc:	nop
   1ca00:	ldr	x7, [x7]
   1ca04:	cmp	x7, x2
   1ca08:	b.eq	1cb78 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3f8>  // b.none
   1ca0c:	add	x0, x0, #0xc20
   1ca10:	add	w3, w3, #0x1
   1ca14:	sub	x7, x0, #0xc20
   1ca18:	cmp	w3, w8
   1ca1c:	b.ne	1ca00 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x280>  // b.any
   1ca20:	cmp	w8, #0x3f
   1ca24:	b.gt	1cd28 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5a8>
   1ca28:	sxtw	x7, w8
   1ca2c:	smull	x3, w8, w21
   1ca30:	add	x0, x7, x7, lsl #1
   1ca34:	add	w8, w8, #0x1
   1ca38:	add	x0, x7, x0, lsl #5
   1ca3c:	add	x7, x24, x3
   1ca40:	str	w8, [x28, #2056]
   1ca44:	lsl	x0, x0, #5
   1ca48:	add	x3, x3, #0x8
   1ca4c:	str	x2, [x7, #16]
   1ca50:	add	x2, x24, x0
   1ca54:	add	x3, x24, x3
   1ca58:	str	xzr, [x2, #8]
   1ca5c:	strb	wzr, [x2, #3104]
   1ca60:	str	d8, [x2, #3096]
   1ca64:	ldr	w2, [x3, #3088]
   1ca68:	cmp	w2, #0x3f
   1ca6c:	b.gt	1cd1c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x59c>
   1ca70:	sxtw	x0, w2
   1ca74:	mov	w8, #0x30                  	// #48
   1ca78:	add	x0, x0, x0, lsl #1
   1ca7c:	add	w7, w2, #0x1
   1ca80:	add	x0, x3, x0, lsl #4
   1ca84:	smaddl	x2, w2, w8, x3
   1ca88:	str	w7, [x3, #3088]
   1ca8c:	cmp	w9, #0x0
   1ca90:	str	x1, [x0, #40]
   1ca94:	csel	x1, x1, xzr, eq	// eq = none
   1ca98:	strb	wzr, [x0, #24]
   1ca9c:	strb	wzr, [x0, #25]
   1caa0:	stp	w12, w9, [x0, #16]
   1caa4:	str	x10, [x2, #48]
   1caa8:	str	x1, [x0, #32]
   1caac:	str	w11, [x2, #56]
   1cab0:	ldr	w0, [x3, #3092]
   1cab4:	add	w0, w0, #0x1
   1cab8:	str	w0, [x3, #3092]
   1cabc:	b	1c81c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1cac0:	cmp	w0, #0x1
   1cac4:	b.ne	1cd1c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x59c>  // b.any
   1cac8:	ldr	w8, [x28, #2056]
   1cacc:	cmp	w8, #0x0
   1cad0:	b.le	1cb10 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x390>
   1cad4:	ldr	x0, [x24, #16]
   1cad8:	cmp	x2, x0
   1cadc:	b.eq	1cb50 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3d0>  // b.none
   1cae0:	mov	x0, #0x12b0                	// #4784
   1cae4:	mov	w3, #0x0                   	// #0
   1cae8:	add	x0, x26, x0
   1caec:	b	1cafc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x37c>
   1caf0:	ldr	x7, [x7]
   1caf4:	cmp	x7, x2
   1caf8:	b.eq	1cb54 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3d4>  // b.none
   1cafc:	add	x0, x0, #0xc20
   1cb00:	add	w3, w3, #0x1
   1cb04:	sub	x7, x0, #0xc20
   1cb08:	cmp	w3, w8
   1cb0c:	b.ne	1caf0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x370>  // b.any
   1cb10:	cbz	x26, 1cc30 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4b0>
   1cb14:	ldr	x2, [x29, #128]
   1cb18:	ldr	x0, [x29, #152]
   1cb1c:	blr	x2
   1cb20:	tst	w0, #0xff
   1cb24:	b.ne	1cc98 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x518>  // b.any
   1cb28:	stlr	wzr, [x24]
   1cb2c:	mov	w3, #0x65                  	// #101
   1cb30:	ldr	x0, [x29, #152]
   1cb34:	ldr	w2, [x29, #168]
   1cb38:	ldr	x1, [x29, #120]
   1cb3c:	ldr	x0, [x0]
   1cb40:	bl	a210 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1cb44:	mov	w0, #0x0                   	// #0
   1cb48:	b	1c8c0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x140>
   1cb4c:	nop
   1cb50:	mov	w3, #0x0                   	// #0
   1cb54:	smaddl	x0, w3, w21, x26
   1cb58:	ldr	x2, [x0, #1672]
   1cb5c:	cbz	x2, 1cc28 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4a8>
   1cb60:	sxtw	x3, w3
   1cb64:	add	x0, x3, x3, lsl #1
   1cb68:	add	x3, x3, x0, lsl #5
   1cb6c:	add	x3, x24, x3, lsl #5
   1cb70:	strb	w22, [x3, #3104]
   1cb74:	b	1c81c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1cb78:	mov	x0, #0x8                   	// #8
   1cb7c:	smaddl	x3, w3, w21, x0
   1cb80:	add	x3, x24, x3
   1cb84:	b	1ca64 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2e4>
   1cb88:	mov	x0, x27
   1cb8c:	str	x8, [x29, #160]
   1cb90:	mov	x1, #0x4                   	// #4
   1cb94:	bl	ac78 <aicpu_cache_maintenance::invalidate_range_impl(void const*, unsigned long)>
   1cb98:	ldrb	w0, [x26, #4]
   1cb9c:	ldr	x8, [x29, #160]
   1cba0:	cbz	w0, 1cd34 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5b4>
   1cba4:	ldrb	w0, [x26, #5]
   1cba8:	strb	w25, [x26, #4]
   1cbac:	cbz	w0, 1cc10 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x490>
   1cbb0:	ldr	w0, [x21, #3072]
   1cbb4:	add	w19, w19, #0x1
   1cbb8:	ldr	w1, [x21, #3068]
   1cbbc:	mov	x9, x27
   1cbc0:	sub	w0, w0, #0x1
   1cbc4:	str	w0, [x21, #3072]
   1cbc8:	add	x26, x26, #0x30
   1cbcc:	add	x8, x8, #0x30
   1cbd0:	cmp	w19, w1
   1cbd4:	b.lt	1c884 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x104>  // b.tstop
   1cbd8:	b	1c950 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1d0>
   1cbdc:	nop
   1cbe0:	add	x3, x25, #0x40
   1cbe4:	ldar	x4, [x3]
   1cbe8:	ldar	x3, [x25]
   1cbec:	cmp	x4, x3
   1cbf0:	b.cc	1c7b8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x38>  // b.lo, b.ul, b.last
   1cbf4:	ldr	x24, [x29, #56]
   1cbf8:	ldr	x26, [x29, #72]
   1cbfc:	ldr	x25, [sp, #64]
   1cc00:	mov	w0, #0x1                   	// #1
   1cc04:	ldp	x29, x30, [sp], #176
   1cc08:	ret
   1cc0c:	nop
   1cc10:	ldr	w0, [x26]
   1cc14:	cmp	w0, #0x1
   1cc18:	b.ls	1cc70 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4f0>  // b.plast
   1cc1c:	strb	w25, [x26, #5]
   1cc20:	b	1cbb0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x430>
   1cc24:	nop
   1cc28:	str	x1, [x0, #1672]
   1cc2c:	b	1cb60 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3e0>
   1cc30:	cmp	w8, #0x3f
   1cc34:	b.gt	1cd28 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5a8>
   1cc38:	sxtw	x3, w8
   1cc3c:	smaddl	x7, w8, w21, x20
   1cc40:	add	x0, x3, x3, lsl #1
   1cc44:	add	w8, w8, #0x1
   1cc48:	add	x0, x3, x0, lsl #5
   1cc4c:	str	w8, [x28, #2056]
   1cc50:	lsl	x0, x0, #5
   1cc54:	add	x3, x24, x0
   1cc58:	str	x2, [x24, x7]
   1cc5c:	str	x1, [x3, #8]
   1cc60:	str	d8, [x3, #3096]
   1cc64:	strb	w22, [x3, #3104]
   1cc68:	b	1c81c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1cc6c:	nop
   1cc70:	add	x0, x22, w0, sxtw #4
   1cc74:	ldr	x1, [x0, #8]
   1cc78:	cbz	x1, 1cc1c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x49c>
   1cc7c:	mov	x0, x8
   1cc80:	str	x8, [x29, #160]
   1cc84:	blr	x1
   1cc88:	strb	w25, [x26, #5]
   1cc8c:	ldr	x8, [x29, #160]
   1cc90:	b	1cbb0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x430>
   1cc94:	nop
   1cc98:	ldr	w0, [x29, #172]
   1cc9c:	add	w0, w0, #0x1
   1cca0:	str	w0, [x29, #172]
   1cca4:	b	1c81c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1cca8:	ldur	x1, [x21, #-20]
   1ccac:	ldr	x2, [x29, #128]
   1ccb0:	ldr	x0, [x29, #152]
   1ccb4:	blr	x2
   1ccb8:	tst	w0, #0xff
   1ccbc:	b.eq	1cb28 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3a8>  // b.none
   1ccc0:	add	x0, x24, #0x30, lsl #12
   1ccc4:	ldr	w1, [x29, #172]
   1ccc8:	add	w1, w1, #0x1
   1cccc:	str	w1, [x29, #172]
   1ccd0:	ldr	w0, [x0, #2056]
   1ccd4:	sub	w19, w0, #0x1
   1ccd8:	cmp	w19, w28
   1ccdc:	b.eq	1ccf8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x578>  // b.none
   1cce0:	mov	w1, #0xc20                 	// #3104
   1cce4:	mov	x2, #0xc19                 	// #3097
   1cce8:	sub	x0, x20, #0x10
   1ccec:	smaddl	x1, w19, w1, x24
   1ccf0:	add	x1, x1, #0x8
   1ccf4:	bl	8f60 <memcpy@plt>
   1ccf8:	add	x0, x24, #0x30, lsl #12
   1ccfc:	str	w19, [x0, #2056]
   1cd00:	b	1c964 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1e4>
   1cd04:	nop
   1cd08:	mov	x27, x9
   1cd0c:	b	1cba4 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x424>
   1cd10:	mov	x3, #0x8                   	// #8
   1cd14:	add	x3, x24, x3
   1cd18:	b	1ca64 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2e4>
   1cd1c:	stlr	wzr, [x24]
   1cd20:	mov	w3, #0x67                  	// #103
   1cd24:	b	1cb30 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1cd28:	stlr	wzr, [x24]
   1cd2c:	mov	w3, #0x66                  	// #102
   1cd30:	b	1cb30 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1cd34:	mov	x9, x27
   1cd38:	ldr	w0, [x26]
   1cd3c:	b	1c894 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x114>
   1cd40:	str	wzr, [x29, #172]
   1cd44:	b	1c97c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1fc>
   1cd48:	lsr	x3, x0, #32
   1cd4c:	b	1c8a0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x120>
000000000001cd50 <simpler::hbg::prg::Executor::observe(unsigned long)>:
   1cd50:	stp	x29, x30, [sp, #-112]!
   1cd54:	mov	x29, sp
   1cd58:	stp	x19, x20, [sp, #16]
   1cd5c:	add	x20, x0, #0x6c0
   1cd60:	stp	x23, x24, [sp, #48]
   1cd64:	mov	x24, x1
   1cd68:	ldr	x1, [x0, #8]
   1cd6c:	stp	x27, x28, [sp, #80]
   1cd70:	mov	x28, x0
   1cd74:	stp	x21, x22, [sp, #32]
   1cd78:	stp	x25, x26, [sp, #64]
   1cd7c:	ldp	w19, w2, [x20, #48]
   1cd80:	ldr	w21, [x0, #168]
   1cd84:	ldr	w27, [x1, #44]
   1cd88:	cmp	w19, w2
   1cd8c:	ldr	x0, [x20, #80]
   1cd90:	sub	w21, w21, #0x1
   1cd94:	str	x24, [x20, #80]
   1cd98:	sub	x0, x24, x0
   1cd9c:	b.ls	1cfb8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x268>  // b.plast
   1cda0:	ldr	x2, [x20, #72]
   1cda4:	cmp	w27, w19
   1cda8:	add	x0, x2, x0
   1cdac:	str	x0, [x20, #72]
   1cdb0:	b.ls	1cfc0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x270>  // b.plast
   1cdb4:	str	xzr, [x29, #96]
   1cdb8:	str	wzr, [x29, #108]
   1cdbc:	mov	w2, w19
   1cdc0:	ldr	x5, [x28, #136]
   1cdc4:	lsl	x1, x2, #6
   1cdc8:	add	x0, x5, x1
   1cdcc:	add	x0, x0, #0x8
   1cdd0:	ldar	w0, [x0]
   1cdd4:	cbz	w0, 1cec8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x178>
   1cdd8:	mov	w3, #0x14                  	// #20
   1cddc:	ldr	x0, [x28, #24]
   1cde0:	umull	x22, w19, w3
   1cde4:	add	x0, x0, x22
   1cde8:	ldr	w6, [x0, #16]
   1cdec:	cbz	w6, 1ce0c <simpler::hbg::prg::Executor::observe(unsigned long)+0xbc>
   1cdf0:	ldr	w3, [x29, #108]
   1cdf4:	ldr	x1, [x5, x1]
   1cdf8:	add	w3, w3, #0x1
   1cdfc:	str	w3, [x29, #108]
   1ce00:	ldr	x3, [x29, #96]
   1ce04:	add	x1, x3, x1
   1ce08:	str	x1, [x29, #96]
   1ce0c:	ldr	w1, [x20, #48]
   1ce10:	ldr	x5, [x28, #120]
   1ce14:	add	w1, w1, #0x1
   1ce18:	str	w1, [x20, #48]
   1ce1c:	ldr	w2, [x5, x2, lsl #2]
   1ce20:	cmn	w2, #0x1
   1ce24:	b.eq	1d200 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4b0>  // b.none
   1ce28:	mov	w1, #0x18                  	// #24
   1ce2c:	umull	x23, w19, w1
   1ce30:	b	1ce4c <simpler::hbg::prg::Executor::observe(unsigned long)+0xfc>
   1ce34:	nop
   1ce38:	cmn	w26, #0x1
   1ce3c:	b.eq	1ceb8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x168>  // b.none
   1ce40:	ldr	x0, [x28, #24]
   1ce44:	mov	w2, w26
   1ce48:	add	x0, x0, x22
   1ce4c:	ldr	x1, [x28, #64]
   1ce50:	mov	w5, w2
   1ce54:	ldr	w0, [x0, #8]
   1ce58:	ldr	x6, [x28, #128]
   1ce5c:	cbz	x1, 1ce70 <simpler::hbg::prg::Executor::observe(unsigned long)+0x120>
   1ce60:	add	x1, x1, x23
   1ce64:	ldr	w1, [x1, #4]
   1ce68:	sub	w0, w0, w1
   1ce6c:	add	w5, w0, w2
   1ce70:	bfxil	x25, x19, #0, #32
   1ce74:	ldr	w26, [x6, w5, uxtw #2]
   1ce78:	mov	w1, w21
   1ce7c:	mov	x0, x28
   1ce80:	bfi	x25, x2, #32, #32
   1ce84:	mov	x2, x25
   1ce88:	bl	1bb18 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1ce8c:	tst	w0, #0xff
   1ce90:	b.ne	1ce38 <simpler::hbg::prg::Executor::observe(unsigned long)+0xe8>  // b.any
   1ce94:	ldp	x19, x20, [sp, #16]
   1ce98:	mov	w0, #0x0                   	// #0
   1ce9c:	ldp	x21, x22, [sp, #32]
   1cea0:	ldp	x23, x24, [sp, #48]
   1cea4:	ldp	x25, x26, [sp, #64]
   1cea8:	ldp	x27, x28, [sp, #80]
   1ceac:	ldp	x29, x30, [sp], #112
   1ceb0:	ret
   1ceb4:	nop
   1ceb8:	ldr	w19, [x20, #48]
   1cebc:	str	x24, [x20, #88]
   1cec0:	cmp	w27, w19
   1cec4:	b.hi	1cdbc <simpler::hbg::prg::Executor::observe(unsigned long)+0x6c>  // b.pmore
   1cec8:	ldr	x1, [x28, #8]
   1cecc:	mov	w0, #0x140                 	// #320
   1ced0:	mov	x2, #0x770                 	// #1904
   1ced4:	umaddl	x0, w21, w0, x2
   1ced8:	ldrb	w1, [x1, #28]
   1cedc:	cmp	w1, #0x1
   1cee0:	b.eq	1cfe0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x290>  // b.none
   1cee4:	ldr	w0, [x28, x0]
   1cee8:	cmn	w0, #0x1
   1ceec:	b.eq	1cf04 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1b4>  // b.none
   1cef0:	mov	w1, w21
   1cef4:	mov	x0, x28
   1cef8:	bl	1bfd8 <simpler::hbg::prg::Executor::software(unsigned int)>
   1cefc:	tst	w0, #0xff
   1cf00:	b.eq	1ce94 <simpler::hbg::prg::Executor::observe(unsigned long)+0x144>  // b.none
   1cf04:	mov	w0, w21
   1cf08:	add	x0, x0, x0, lsl #2
   1cf0c:	add	x0, x28, x0, lsl #6
   1cf10:	ldr	x0, [x0, #2056]
   1cf14:	cbnz	x0, 1d208 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4b8>
   1cf18:	ldp	w1, w22, [x20, #48]
   1cf1c:	mov	w21, #0x14                  	// #20
   1cf20:	mov	w0, w22
   1cf24:	cmp	w22, w1
   1cf28:	b.cc	1cf58 <simpler::hbg::prg::Executor::observe(unsigned long)+0x208>  // b.lo, b.ul, b.last
   1cf2c:	b	1d0e8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x398>
   1cf30:	ldr	x0, [x28]
   1cf34:	ldr	x0, [x0]
   1cf38:	ldr	x0, [x0]
   1cf3c:	ldr	x0, [x0, #8]
   1cf40:	add	x19, x0, w19, sxtw
   1cf44:	mov	w0, #0x2                   	// #2
   1cf48:	stlrb	w0, [x19]
   1cf4c:	ldp	w1, w0, [x20, #48]
   1cf50:	cmp	w0, w1
   1cf54:	b.cs	1d0c4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x374>  // b.hs, b.nlast
   1cf58:	ldr	x1, [x28, #112]
   1cf5c:	add	x0, x1, w0, uxtw
   1cf60:	ldarb	w0, [x0]
   1cf64:	tst	w0, #0xff
   1cf68:	b.eq	1d0c0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x370>  // b.none
   1cf6c:	ldr	w19, [x20, #52]
   1cf70:	ldr	x0, [x28, #24]
   1cf74:	add	w1, w19, #0x1
   1cf78:	umaddl	x0, w19, w21, x0
   1cf7c:	ldr	w0, [x0, #16]
   1cf80:	str	w1, [x20, #52]
   1cf84:	cbz	w0, 1cf30 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1e0>
   1cf88:	mov	w1, w19
   1cf8c:	mov	x0, x28
   1cf90:	bl	1ac80 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1cf94:	ldrb	w2, [x0, #59]
   1cf98:	ldr	x1, [x0, #32]
   1cf9c:	cmp	w2, #0x2
   1cfa0:	b.eq	1d078 <simpler::hbg::prg::Executor::observe(unsigned long)+0x328>  // b.none
   1cfa4:	mov	x0, #0x4                   	// #4
   1cfa8:	str	wzr, [x0]
   1cfac:	mov	x0, #0x0                   	// #0
   1cfb0:	ldr	w0, [x0, #20]
   1cfb4:	brk	#0x3e8
   1cfb8:	cmp	w27, w19
   1cfbc:	b.hi	1d068 <simpler::hbg::prg::Executor::observe(unsigned long)+0x318>  // b.pmore
   1cfc0:	mov	w0, #0x140                 	// #320
   1cfc4:	mov	x2, #0x770                 	// #1904
   1cfc8:	ldrb	w1, [x1, #28]
   1cfcc:	str	xzr, [x29, #96]
   1cfd0:	umaddl	x0, w21, w0, x2
   1cfd4:	str	wzr, [x29, #108]
   1cfd8:	cmp	w1, #0x1
   1cfdc:	b.ne	1cee4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x194>  // b.any
   1cfe0:	add	x1, x28, #0x200
   1cfe4:	ldr	x6, [x28, #152]
   1cfe8:	ldr	w2, [x1]
   1cfec:	cmn	w2, #0x1
   1cff0:	b.eq	1cee4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x194>  // b.none
   1cff4:	mov	w5, #0xffffffff            	// #-1
   1cff8:	ldaxr	w8, [x1]
   1cffc:	stxr	w2, w5, [x1]
   1d000:	cbnz	w2, 1cff8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2a8>
   1d004:	cmp	w8, w5
   1d008:	b.eq	1cee4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x194>  // b.none
   1d00c:	mov	w1, w8
   1d010:	mov	w7, #0x18                  	// #24
   1d014:	b	1d01c <simpler::hbg::prg::Executor::observe(unsigned long)+0x2cc>
   1d018:	mov	w1, w4
   1d01c:	umaddl	x2, w1, w7, x6
   1d020:	ldr	w4, [x2, #8]
   1d024:	str	w5, [x2, #8]
   1d028:	mov	w5, w1
   1d02c:	cmn	w4, #0x1
   1d030:	b.ne	1d018 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2c8>  // b.any
   1d034:	ldr	w2, [x28, x0]
   1d038:	cmn	w2, #0x1
   1d03c:	mov	w2, w21
   1d040:	add	x4, x2, x2, lsl #2
   1d044:	add	x4, x28, x4, lsl #6
   1d048:	b.eq	1d218 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4c8>  // b.none
   1d04c:	ldr	w4, [x4, #1908]
   1d050:	umaddl	x6, w4, w7, x6
   1d054:	str	w1, [x6, #8]
   1d058:	add	x2, x2, x2, lsl #2
   1d05c:	add	x1, x28, x2, lsl #6
   1d060:	str	w8, [x1, #1908]
   1d064:	b	1cee4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x194>
   1d068:	ldr	x1, [x20, #64]
   1d06c:	add	x0, x1, x0
   1d070:	str	x0, [x20, #64]
   1d074:	b	1cdb4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x64>
   1d078:	add	x0, x1, #0x4
   1d07c:	str	wzr, [x0]
   1d080:	add	x0, x1, #0x8
   1d084:	ldr	w2, [x1, #20]
   1d088:	str	w2, [x0]
   1d08c:	ldrb	w0, [x1]
   1d090:	and	w0, w0, #0xff
   1d094:	and	w2, w0, #0xfffffff8
   1d098:	and	w0, w0, #0xff
   1d09c:	orr	w2, w2, #0x2
   1d0a0:	ldxrb	w4, [x1]
   1d0a4:	cmp	w4, w0
   1d0a8:	b.ne	1d0b4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x364>  // b.any
   1d0ac:	stlxrb	w3, w2, [x1]
   1d0b0:	cmp	w3, #0x0
   1d0b4:	and	w0, w4, #0xff
   1d0b8:	b.eq	1cf30 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1e0>  // b.none
   1d0bc:	b	1d094 <simpler::hbg::prg::Executor::observe(unsigned long)+0x344>
   1d0c0:	ldr	w0, [x20, #52]
   1d0c4:	cmp	w22, w0
   1d0c8:	b.eq	1d0e8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x398>  // b.none
   1d0cc:	ldr	w2, [x28, #172]
   1d0d0:	add	x1, x28, #0x100
   1d0d4:	str	x24, [x20, #88]
   1d0d8:	add	w0, w0, w2
   1d0dc:	cmp	w0, w27
   1d0e0:	csel	w0, w0, w27, ls	// ls = plast
   1d0e4:	stlr	w0, [x1]
   1d0e8:	ldr	w0, [x29, #108]
   1d0ec:	cbz	w0, 1d1e0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x490>
   1d0f0:	ldr	w1, [x28, #176]
   1d0f4:	cbz	w1, 1d1e0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x490>
   1d0f8:	ldr	x2, [x28, #8]
   1d0fc:	ldr	w0, [x28, #168]
   1d100:	ldr	w2, [x2, #148]
   1d104:	cmp	w2, w0
   1d108:	b.ls	1d1e0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x490>  // b.plast
   1d10c:	add	x0, x28, #0x100
   1d110:	ldr	w6, [x0]
   1d114:	add	x0, x28, #0xc0
   1d118:	ldr	w4, [x0]
   1d11c:	ldr	w26, [x29, #108]
   1d120:	ldp	w2, w5, [x20, #48]
   1d124:	ldr	x0, [x20, #72]
   1d128:	ldr	x3, [x29, #96]
   1d12c:	sub	w5, w2, w5
   1d130:	ldr	w7, [x28, #180]
   1d134:	cmp	w5, w7
   1d138:	udiv	x25, x3, x26
   1d13c:	udiv	x26, x0, x26
   1d140:	b.cs	1d150 <simpler::hbg::prg::Executor::observe(unsigned long)+0x400>  // b.hs, b.nlast
   1d144:	cmp	x25, x26
   1d148:	csel	x0, x25, x26, ls	// ls = plast
   1d14c:	sub	x26, x26, x0
   1d150:	ldrb	w0, [x20, #29]
   1d154:	cbz	w0, 1d178 <simpler::hbg::prg::Executor::observe(unsigned long)+0x428>
   1d158:	ldr	x5, [x28, #1728]
   1d15c:	ldr	x0, [x20, #8]
   1d160:	eor	x7, x25, x5
   1d164:	and	x25, x25, x5
   1d168:	eor	x5, x26, x0
   1d16c:	and	x26, x26, x0
   1d170:	add	x25, x25, x7, lsr #1
   1d174:	add	x26, x26, x5, lsr #1
   1d178:	str	x25, [x28, #1728]
   1d17c:	cmp	w2, w4
   1d180:	mov	w0, #0x1                   	// #1
   1d184:	csel	w4, w2, w4, cs	// cs = hs, nlast
   1d188:	strb	w0, [x20, #29]
   1d18c:	cmp	w6, w4
   1d190:	strb	w0, [x20, #28]
   1d194:	ccmp	x26, x25, #0x2, hi	// hi = pmore
   1d198:	str	x26, [x20, #8]
   1d19c:	b.cc	1d23c <simpler::hbg::prg::Executor::observe(unsigned long)+0x4ec>  // b.lo, b.ul, b.last
   1d1a0:	cmp	w2, w6
   1d1a4:	b.cc	1d220 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4d0>  // b.lo, b.ul, b.last
   1d1a8:	ldr	w0, [x20, #24]
   1d1ac:	tbnz	w0, #31, 1d284 <simpler::hbg::prg::Executor::observe(unsigned long)+0x534>
   1d1b0:	mov	w0, #0xffffffff            	// #-1
   1d1b4:	str	w0, [x20, #24]
   1d1b8:	str	xzr, [x20, #72]
   1d1bc:	mov	w0, #0x0                   	// #0
   1d1c0:	cmp	w27, w2
   1d1c4:	b.eq	1d1cc <simpler::hbg::prg::Executor::observe(unsigned long)+0x47c>  // b.none
   1d1c8:	ldr	w0, [x20, #20]
   1d1cc:	add	x3, x28, #0x140
   1d1d0:	ldr	w1, [x3]
   1d1d4:	cmp	w0, w1
   1d1d8:	b.eq	1d1e0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x490>  // b.none
   1d1dc:	stlr	w0, [x3]
   1d1e0:	ldp	x19, x20, [sp, #16]
   1d1e4:	mov	w0, #0x1                   	// #1
   1d1e8:	ldp	x21, x22, [sp, #32]
   1d1ec:	ldp	x23, x24, [sp, #48]
   1d1f0:	ldp	x25, x26, [sp, #64]
   1d1f4:	ldp	x27, x28, [sp, #80]
   1d1f8:	ldp	x29, x30, [sp], #112
   1d1fc:	ret
   1d200:	mov	w19, w1
   1d204:	b	1cebc <simpler::hbg::prg::Executor::observe(unsigned long)+0x16c>
   1d208:	mov	w1, w21
   1d20c:	mov	x0, x28
   1d210:	bl	1c4a0 <simpler::hbg::prg::Executor::flush(unsigned int)>
   1d214:	b	1cf18 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1c8>
   1d218:	str	w1, [x4, #1904]
   1d21c:	b	1d058 <simpler::hbg::prg::Executor::observe(unsigned long)+0x308>
   1d220:	cmp	x26, x25
   1d224:	b.ls	1d234 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4e4>  // b.plast
   1d228:	sub	x25, x26, x25
   1d22c:	cmp	x25, x26, lsr #2
   1d230:	b.hi	1d1a8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x458>  // b.pmore
   1d234:	str	wzr, [x20, #24]
   1d238:	b	1d1b8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x468>
   1d23c:	sub	x0, x25, x26
   1d240:	cmp	x0, x25, lsr #2
   1d244:	b.ls	1d1a0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x450>  // b.plast
   1d248:	ldr	w0, [x20, #24]
   1d24c:	cmp	w0, #0x0
   1d250:	b.le	1d2b0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x560>
   1d254:	mov	w4, #0x2                   	// #2
   1d258:	ldr	w0, [x20, #20]
   1d25c:	str	w4, [x20, #24]
   1d260:	cmp	w1, w0
   1d264:	b.ls	1d234 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4e4>  // b.plast
   1d268:	ldr	w1, [x20, #16]
   1d26c:	add	w0, w0, #0x1
   1d270:	str	wzr, [x20, #24]
   1d274:	str	w0, [x20, #20]
   1d278:	add	w0, w1, #0x1
   1d27c:	str	w0, [x20, #16]
   1d280:	b	1d1b8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x468>
   1d284:	ldr	w0, [x20, #20]
   1d288:	mov	w1, #0xfffffffe            	// #-2
   1d28c:	str	w1, [x20, #24]
   1d290:	cbz	w0, 1d234 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4e4>
   1d294:	ldr	w1, [x20, #16]
   1d298:	sub	w0, w0, #0x1
   1d29c:	str	wzr, [x20, #24]
   1d2a0:	str	w0, [x20, #20]
   1d2a4:	add	w0, w1, #0x1
   1d2a8:	str	w0, [x20, #16]
   1d2ac:	b	1d1b8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x468>
   1d2b0:	mov	w0, #0x1                   	// #1
   1d2b4:	str	w0, [x20, #24]
   1d2b8:	b	1d1b8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x468>
   1d2bc:	nop
000000000001d2c0 <simpler::hbg::prg::Executor::reconcile()>:
   1d2c0:	sub	sp, sp, #0x90
   1d2c4:	stp	x29, x30, [sp, #64]
   1d2c8:	add	x29, sp, #0x40
   1d2cc:	ldr	w5, [x0, #168]
   1d2d0:	ldr	x12, [x0, #8]
   1d2d4:	stp	x20, x21, [sp, #88]
   1d2d8:	stp	x22, x23, [sp, #104]
   1d2dc:	str	x24, [sp, #120]
   1d2e0:	cbz	w5, 1d568 <simpler::hbg::prg::Executor::reconcile()+0x2a8>
   1d2e4:	ldr	w3, [x12, #12]
   1d2e8:	cbnz	w3, 1d3f0 <simpler::hbg::prg::Executor::reconcile()+0x130>
   1d2ec:	mov	w1, #0x0                   	// #0
   1d2f0:	mov	w22, #0x0                   	// #0
   1d2f4:	mov	w21, #0x0                   	// #0
   1d2f8:	mov	w20, #0x0                   	// #0
   1d2fc:	mov	w4, #0x0                   	// #0
   1d300:	sub	w6, w5, #0x1
   1d304:	mov	w23, #0x0                   	// #0
   1d308:	mov	w2, w1
   1d30c:	cmp	w1, w6
   1d310:	add	x2, x2, x2, lsl #2
   1d314:	b.eq	1d380 <simpler::hbg::prg::Executor::reconcile()+0xc0>  // b.none
   1d318:	add	x2, x0, x2, lsl #6
   1d31c:	add	w1, w1, #0x1
   1d320:	add	x13, x2, #0x800
   1d324:	cmp	w5, w1
   1d328:	ldr	w7, [x2, #2112]
   1d32c:	ldp	w11, w10, [x13, #48]
   1d330:	add	w21, w21, w7
   1d334:	ldp	w9, w8, [x13, #56]
   1d338:	add	w23, w23, w11
   1d33c:	ldr	w2, [x2, #2116]
   1d340:	add	w3, w3, w10
   1d344:	add	w4, w4, w9
   1d348:	add	w20, w20, w8
   1d34c:	add	w22, w22, w2
   1d350:	b.hi	1d308 <simpler::hbg::prg::Executor::reconcile()+0x48>  // b.pmore
   1d354:	ldr	w24, [x12, #112]
   1d358:	mov	w1, #0x0                   	// #0
   1d35c:	cmp	w24, w3
   1d360:	b.eq	1d3c0 <simpler::hbg::prg::Executor::reconcile()+0x100>  // b.none
   1d364:	mov	w0, w1
   1d368:	ldr	x24, [sp, #120]
   1d36c:	ldp	x20, x21, [sp, #88]
   1d370:	ldp	x22, x23, [sp, #104]
   1d374:	ldp	x29, x30, [sp, #64]
   1d378:	add	sp, sp, #0x90
   1d37c:	ret
   1d380:	mov	w1, w1
   1d384:	ldr	w24, [x12, #112]
   1d388:	add	x1, x1, x1, lsl #2
   1d38c:	add	x1, x0, x1, lsl #6
   1d390:	add	x8, x1, #0x800
   1d394:	ldr	w1, [x1, #2116]
   1d398:	ldp	w7, w6, [x8, #52]
   1d39c:	add	w22, w22, w1
   1d3a0:	ldp	w5, w2, [x8, #60]
   1d3a4:	add	w3, w3, w7
   1d3a8:	add	w4, w4, w6
   1d3ac:	mov	w1, #0x0                   	// #0
   1d3b0:	add	w20, w20, w5
   1d3b4:	add	w21, w21, w2
   1d3b8:	cmp	w24, w3
   1d3bc:	b.ne	1d364 <simpler::hbg::prg::Executor::reconcile()+0xa4>  // b.any
   1d3c0:	str	x25, [x29, #64]
   1d3c4:	ldr	w25, [x12, #116]
   1d3c8:	cmp	w25, w4
   1d3cc:	b.eq	1d588 <simpler::hbg::prg::Executor::reconcile()+0x2c8>  // b.none
   1d3d0:	ldr	x25, [x29, #64]
   1d3d4:	mov	w0, w1
   1d3d8:	ldp	x20, x21, [sp, #88]
   1d3dc:	ldp	x22, x23, [sp, #104]
   1d3e0:	ldp	x29, x30, [sp, #64]
   1d3e4:	ldr	x24, [sp, #120]
   1d3e8:	add	sp, sp, #0x90
   1d3ec:	ret
   1d3f0:	add	x30, x0, #0x800
   1d3f4:	cmp	w3, w5
   1d3f8:	csel	w1, w3, w5, ls	// ls = plast
   1d3fc:	ldr	w22, [x0, #2116]
   1d400:	cmp	w1, #0x1
   1d404:	ldp	w3, w4, [x30, #52]
   1d408:	ldp	w20, w21, [x30, #60]
   1d40c:	b.eq	1d554 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d410:	add	x24, x0, #0x900
   1d414:	ldr	w2, [x0, #2436]
   1d418:	cmp	w1, #0x2
   1d41c:	add	w22, w22, w2
   1d420:	ldp	w9, w8, [x24, #116]
   1d424:	ldp	w7, w6, [x24, #124]
   1d428:	add	w3, w3, w9
   1d42c:	add	w4, w4, w8
   1d430:	add	w20, w20, w7
   1d434:	add	w21, w21, w6
   1d438:	b.eq	1d554 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d43c:	add	x23, x0, #0xa00
   1d440:	ldr	w2, [x0, #2756]
   1d444:	cmp	w1, #0x3
   1d448:	add	w22, w22, w2
   1d44c:	ldp	w9, w8, [x23, #180]
   1d450:	ldp	w7, w6, [x23, #188]
   1d454:	add	w3, w3, w9
   1d458:	add	w4, w4, w8
   1d45c:	add	w20, w20, w7
   1d460:	add	w21, w21, w6
   1d464:	b.eq	1d554 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d468:	add	x18, x0, #0xb00
   1d46c:	ldr	w2, [x0, #3076]
   1d470:	cmp	w1, #0x4
   1d474:	add	w22, w22, w2
   1d478:	ldp	w9, w8, [x18, #244]
   1d47c:	ldp	w7, w6, [x18, #252]
   1d480:	add	w3, w3, w9
   1d484:	add	w4, w4, w8
   1d488:	add	w20, w20, w7
   1d48c:	add	w21, w21, w6
   1d490:	b.eq	1d554 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d494:	add	x17, x0, #0xd00
   1d498:	ldr	w2, [x0, #3396]
   1d49c:	cmp	w1, #0x5
   1d4a0:	add	w22, w22, w2
   1d4a4:	ldp	w9, w8, [x17, #52]
   1d4a8:	ldp	w7, w6, [x17, #60]
   1d4ac:	add	w3, w3, w9
   1d4b0:	add	w4, w4, w8
   1d4b4:	add	w20, w20, w7
   1d4b8:	add	w21, w21, w6
   1d4bc:	b.eq	1d554 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d4c0:	add	x16, x0, #0xe00
   1d4c4:	ldr	w2, [x0, #3716]
   1d4c8:	cmp	w1, #0x6
   1d4cc:	add	w22, w22, w2
   1d4d0:	ldp	w9, w8, [x16, #116]
   1d4d4:	ldp	w7, w6, [x16, #124]
   1d4d8:	add	w3, w3, w9
   1d4dc:	add	w4, w4, w8
   1d4e0:	add	w20, w20, w7
   1d4e4:	add	w21, w21, w6
   1d4e8:	b.eq	1d554 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d4ec:	add	x15, x0, #0xf00
   1d4f0:	ldr	w2, [x0, #4036]
   1d4f4:	cmp	w1, #0x7
   1d4f8:	add	w22, w22, w2
   1d4fc:	ldp	w9, w8, [x15, #180]
   1d500:	ldp	w7, w6, [x15, #188]
   1d504:	add	w3, w3, w9
   1d508:	add	w4, w4, w8
   1d50c:	add	w20, w20, w7
   1d510:	add	w21, w21, w6
   1d514:	b.eq	1d554 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d518:	mov	x14, #0x10f4                	// #4340
   1d51c:	add	x2, x0, x14
   1d520:	mov	w6, #0x7                   	// #7
   1d524:	ldp	w11, w10, [x2]
   1d528:	add	w6, w6, #0x1
   1d52c:	ldp	w9, w8, [x2, #8]
   1d530:	cmp	w6, w1
   1d534:	ldr	w7, [x2, #16]
   1d538:	add	w3, w3, w11
   1d53c:	add	w4, w4, w10
   1d540:	add	w20, w20, w9
   1d544:	add	w21, w21, w8
   1d548:	add	w22, w22, w7
   1d54c:	add	x2, x2, #0x140
   1d550:	b.ne	1d524 <simpler::hbg::prg::Executor::reconcile()+0x264>  // b.any
   1d554:	cmp	w5, w1
   1d558:	b.hi	1d300 <simpler::hbg::prg::Executor::reconcile()+0x40>  // b.pmore
   1d55c:	mov	w23, #0x0                   	// #0
   1d560:	b	1d354 <simpler::hbg::prg::Executor::reconcile()+0x94>
   1d564:	nop
   1d568:	mov	w22, #0x0                   	// #0
   1d56c:	mov	w21, #0x0                   	// #0
   1d570:	mov	w20, #0x0                   	// #0
   1d574:	mov	w4, #0x0                   	// #0
   1d578:	mov	w3, #0x0                   	// #0
   1d57c:	mov	w23, #0x0                   	// #0
   1d580:	b	1d354 <simpler::hbg::prg::Executor::reconcile()+0x94>
   1d584:	nop
   1d588:	str	x19, [x29, #16]
   1d58c:	mov	x19, x0
   1d590:	bl	15e40 <get_platform_phase_base>
   1d594:	add	x1, x19, #0x6c0
   1d598:	cbnz	x0, 1d608 <simpler::hbg::prg::Executor::reconcile()+0x348>
   1d59c:	ldr	w3, [x1, #16]
   1d5a0:	ldp	w4, w0, [x1, #52]
   1d5a4:	ldr	w7, [x1, #32]
   1d5a8:	ldr	x6, [x1, #8]
   1d5ac:	ldr	x2, [x1, #64]
   1d5b0:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1d5b4:	ldr	x5, [x19, #1728]
   1d5b8:	add	x1, x1, #0x500
   1d5bc:	stp	x2, x5, [sp, #40]
   1d5c0:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1d5c4:	str	w0, [sp, #16]
   1d5c8:	mov	w5, w24
   1d5cc:	str	w3, [sp, #32]
   1d5d0:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x7e8>
   1d5d4:	str	x6, [sp, #56]
   1d5d8:	mov	w3, #0x149                 	// #329
   1d5dc:	str	w21, [sp]
   1d5e0:	mov	w6, w25
   1d5e4:	str	w20, [sp, #8]
   1d5e8:	add	x2, x2, #0x4ea
   1d5ec:	str	w22, [sp, #24]
   1d5f0:	add	x0, x0, #0x878
   1d5f4:	bl	17ba0 <unified_log_info>
   1d5f8:	ldr	x19, [x29, #16]
   1d5fc:	mov	w1, #0x1                   	// #1
   1d600:	ldr	x25, [x29, #64]
   1d604:	b	1d364 <simpler::hbg::prg::Executor::reconcile()+0xa4>
   1d608:	mov	w2, #0xffff                	// #65535
   1d60c:	ldr	w3, [x19, #1744]
   1d610:	cmp	w23, w2
   1d614:	csel	w23, w23, w2, ls	// ls = plast
   1d618:	cmp	w20, w2
   1d61c:	csel	w4, w20, w2, ls	// ls = plast
   1d620:	cmp	w3, w2
   1d624:	csel	w2, w3, w2, ls	// ls = plast
   1d628:	strh	w23, [x0, #10]
   1d62c:	strh	w4, [x0, #12]
   1d630:	strh	w2, [x0, #14]
   1d634:	b	1d5a0 <simpler::hbg::prg::Executor::reconcile()+0x2e0>
000000000001d638 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)>:
   1d638:	stp	x29, x30, [sp, #-96]!
   1d63c:	mov	x29, sp
   1d640:	stp	x19, x20, [sp, #16]
   1d644:	mov	x19, x0
   1d648:	stp	x21, x22, [sp, #32]
   1d64c:	mov	x22, x1
   1d650:	stp	x23, x24, [sp, #48]
   1d654:	mov	w23, w2
   1d658:	str	x25, [sp, #64]
   1d65c:	bl	1a690 <simpler::hbg::prg::Executor::reader() const>
   1d660:	stp	x0, x1, [x29, #80]
   1d664:	bl	d8c8 <get_scheduler_timeout_ms>
   1d668:	cmp	w0, #0x0
   1d66c:	b.le	1d850 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x218>
   1d670:	mov	w24, #0xf080                	// #61568
   1d674:	mov	x1, #0xf7cf                	// #63439
   1d678:	movk	w24, #0x2fa, lsl #16
   1d67c:	movk	x1, #0xe353, lsl #16
   1d680:	movk	x1, #0x9ba5, lsl #32
   1d684:	smull	x24, w0, w24
   1d688:	movk	x1, #0x20c4, lsl #48
   1d68c:	lsr	x24, x24, #3
   1d690:	umulh	x24, x24, x1
   1d694:	lsr	x24, x24, #4
   1d698:	add	x21, x19, #0x6c0
   1d69c:	add	x25, x29, #0x50
   1d6a0:	bl	bbf8 <get_sys_cnt_aicpu()>
   1d6a4:	stp	x0, x0, [x21, #80]
   1d6a8:	ldr	x0, [x19]
   1d6ac:	b	1d6e4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0xac>
   1d6b0:	ldr	w0, [x0, #44]
   1d6b4:	ldr	w1, [x21, #52]
   1d6b8:	str	x20, [x21, #88]
   1d6bc:	cmp	w1, w0
   1d6c0:	b.eq	1d808 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1d0>  // b.none
   1d6c4:	ldr	x0, [x19]
   1d6c8:	ldr	x1, [x0]
   1d6cc:	ldr	x1, [x1]
   1d6d0:	add	x1, x1, #0x44
   1d6d4:	ldar	w1, [x1]
   1d6d8:	cbnz	w1, 1d878 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x240>
   1d6dc:	ldrb	w1, [x21, #36]
   1d6e0:	cbz	w1, 1d838 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x200>
   1d6e4:	add	x0, x0, #0x5f, lsl #12
   1d6e8:	add	x0, x0, #0xdcc
   1d6ec:	ldarb	w0, [x0]
   1d6f0:	tst	w0, #0xff
   1d6f4:	b.ne	1d818 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e0>  // b.any
   1d6f8:	bl	bbf8 <get_sys_cnt_aicpu()>
   1d6fc:	mov	x20, x0
   1d700:	mov	w2, w23
   1d704:	mov	x1, x22
   1d708:	mov	x0, x19
   1d70c:	bl	1c780 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)>
   1d710:	tst	w0, #0xff
   1d714:	b.eq	1d85c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x224>  // b.none
   1d718:	mov	x1, x20
   1d71c:	mov	x0, x19
   1d720:	bl	1cd50 <simpler::hbg::prg::Executor::observe(unsigned long)>
   1d724:	tst	w0, #0xff
   1d728:	b.eq	1d85c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x224>  // b.none
   1d72c:	mov	x0, x19
   1d730:	bl	1c590 <simpler::hbg::prg::Executor::advance()>
   1d734:	tst	w0, #0xff
   1d738:	ldr	x0, [x19, #8]
   1d73c:	b.ne	1d6b0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x78>  // b.any
   1d740:	ldr	w0, [x0, #44]
   1d744:	ldr	w5, [x21, #52]
   1d748:	cmp	w5, w0
   1d74c:	b.eq	1d7a8 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x170>  // b.none
   1d750:	ldr	x0, [x21, #88]
   1d754:	sub	x20, x20, x0
   1d758:	cmp	x20, x24
   1d75c:	b.ls	1d6c4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x8c>  // b.plast
   1d760:	ldrb	w6, [x21, #36]
   1d764:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0x7e8>
   1d768:	ldr	w4, [x21, #48]
   1d76c:	add	x0, x0, #0x878
   1d770:	mov	w3, #0x166                 	// #358
   1d774:	add	x0, x0, #0x10
   1d778:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1d77c:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x28d0>
   1d780:	add	x2, x2, #0x4ea
   1d784:	add	x1, x1, #0x5b0
   1d788:	bl	179a8 <unified_log_error>
   1d78c:	ldr	x0, [x19]
   1d790:	mov	w3, #0x64                  	// #100
   1d794:	mov	w2, w23
   1d798:	mov	x1, x22
   1d79c:	bl	a210 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1d7a0:	mov	w0, #0xffffffff            	// #-1
   1d7a4:	b	1d81c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e4>
   1d7a8:	ldrb	w0, [x21, #36]
   1d7ac:	cbnz	w0, 1d750 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x118>
   1d7b0:	mov	x0, x19
   1d7b4:	bl	1d2c0 <simpler::hbg::prg::Executor::reconcile()>
   1d7b8:	tst	w0, #0xff
   1d7bc:	ldr	x0, [x19]
   1d7c0:	b.eq	1d878 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x240>  // b.none
   1d7c4:	add	x0, x0, #0x5f, lsl #12
   1d7c8:	ldr	w1, [x21, #52]
   1d7cc:	add	x0, x0, #0xdc4
   1d7d0:	str	w1, [x0]
   1d7d4:	ldr	x0, [x19]
   1d7d8:	mov	w1, #0x1                   	// #1
   1d7dc:	add	x0, x0, #0x5f, lsl #12
   1d7e0:	add	x0, x0, #0xdcc
   1d7e4:	stlrb	w1, [x0]
   1d7e8:	ldr	w0, [x21, #52]
   1d7ec:	ldp	x19, x20, [sp, #16]
   1d7f0:	ldp	x21, x22, [sp, #32]
   1d7f4:	ldp	x23, x24, [sp, #48]
   1d7f8:	ldr	x25, [sp, #64]
   1d7fc:	ldp	x29, x30, [sp], #96
   1d800:	ret
   1d804:	nop
   1d808:	ldrb	w0, [x21, #36]
   1d80c:	cbnz	w0, 1d6c4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x8c>
   1d810:	b	1d7b0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x178>
   1d814:	nop
   1d818:	mov	w0, #0xffffffff            	// #-1
   1d81c:	ldp	x19, x20, [sp, #16]
   1d820:	ldp	x21, x22, [sp, #32]
   1d824:	ldp	x23, x24, [sp, #48]
   1d828:	ldr	x25, [sp, #64]
   1d82c:	ldp	x29, x30, [sp], #96
   1d830:	ret
   1d834:	nop
   1d838:	mov	w3, w23
   1d83c:	mov	x2, x25
   1d840:	mov	x1, x22
   1d844:	mov	x0, x19
   1d848:	bl	1ad50 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1d84c:	b	1d6a8 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x70>
   1d850:	mov	x24, #0xca00                	// #51712
   1d854:	movk	x24, #0x3b9a, lsl #16
   1d858:	b	1d698 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x60>
   1d85c:	ldr	x0, [x19]
   1d860:	mov	w3, #0x65                  	// #101
   1d864:	mov	w2, w23
   1d868:	mov	x1, x22
   1d86c:	bl	a210 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1d870:	mov	w0, #0xffffffff            	// #-1
   1d874:	b	1d81c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e4>
   1d878:	mov	w3, #0x5                   	// #5
   1d87c:	mov	w2, w23
   1d880:	mov	x1, x22
   1d884:	bl	a210 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1d888:	mov	w0, #0xffffffff            	// #-1
   1d88c:	b	1d81c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e4>
000000000001edd8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)>:
   1edd8:	mov	x16, #0x13d0                	// #5072
   1eddc:	sub	sp, sp, x16
   1ede0:	stp	x29, x30, [sp, #16]
   1ede4:	add	x29, sp, #0x10
   1ede8:	stp	x19, x20, [sp, #32]
   1edec:	mov	x20, x0
   1edf0:	stp	x21, x22, [sp, #48]
   1edf4:	mov	w21, #0x180                 	// #384
   1edf8:	stp	x25, x26, [sp, #80]
   1edfc:	mov	w19, #0x140                 	// #320
   1ee00:	str	w2, [x29, #316]
   1ee04:	stp	x23, x24, [sp, #64]
   1ee08:	stp	x27, x28, [sp, #96]
   1ee0c:	str	x1, [x29, #120]
   1ee10:	bl	1a690 <simpler::hbg::prg::Executor::reader() const>
   1ee14:	ldr	w2, [x29, #316]
   1ee18:	add	x4, x29, #0x200
   1ee1c:	ldr	x25, [x20]
   1ee20:	stp	xzr, xzr, [x29, #384]
   1ee24:	stp	x0, x1, [x4, #-168]
   1ee28:	mov	x0, #0x1240                	// #4672
   1ee2c:	umull	x21, w2, w21
   1ee30:	mov	w22, w2
   1ee34:	umull	x19, w2, w19
   1ee38:	stp	xzr, xzr, [x29, #400]
   1ee3c:	add	x1, x21, x0
   1ee40:	str	wzr, [x29, #336]
   1ee44:	ldp	x3, x0, [x20, #144]
   1ee48:	str	x0, [x29, #280]
   1ee4c:	add	x1, x25, x1
   1ee50:	str	x1, [x29, #216]
   1ee54:	add	x0, x3, x22, lsl #6
   1ee58:	str	x0, [x29, #104]
   1ee5c:	add	x0, x19, #0x740
   1ee60:	add	x0, x20, x0
   1ee64:	str	x0, [x29, #272]
   1ee68:	bl	18168 <is_pmu_enabled>
   1ee6c:	and	w0, w0, #0xff
   1ee70:	add	x5, x19, #0x750
   1ee74:	add	x4, x19, #0x768
   1ee78:	stp	w0, wzr, [x29, #128]
   1ee7c:	add	x0, x20, x5
   1ee80:	add	x3, x19, #0x758
   1ee84:	str	x0, [x29, #232]
   1ee88:	add	x0, x20, x4
   1ee8c:	add	x2, x19, #0x748
   1ee90:	str	x0, [x29, #192]
   1ee94:	add	x0, x20, x3
   1ee98:	add	x19, x19, #0x760
   1ee9c:	str	x0, [x29, #176]
   1eea0:	add	x0, x20, x2
   1eea4:	str	x0, [x29, #224]
   1eea8:	add	x0, x20, x19
   1eeac:	add	x1, x22, x22, lsl #2
   1eeb0:	str	x0, [x29, #184]
   1eeb4:	add	x0, x25, x21
   1eeb8:	str	x0, [x29, #152]
   1eebc:	add	x0, x20, x1, lsl #6
   1eec0:	str	x0, [x29, #248]
   1eec4:	add	x0, x29, #0x1c0
   1eec8:	mov	x1, x0
   1eecc:	str	wzr, [x29, #116]
   1eed0:	add	x0, x29, #0x13c
   1eed4:	stp	wzr, wzr, [x29, #160]
   1eed8:	stp	x26, x23, [x29, #200]
   1eedc:	str	x24, [x29, #240]
   1eee0:	str	x1, [x29, #304]
   1eee4:	str	x1, [x29, #360]
   1eee8:	str	x0, [x29, #376]
   1eeec:	ldr	x0, [x20]
   1eef0:	add	x1, x0, #0x5f, lsl #12
   1eef4:	add	x1, x1, #0xdcc
   1eef8:	ldarb	w1, [x1]
   1eefc:	tst	w1, #0xff
   1ef00:	b.ne	1fdb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfdc>  // b.any
   1ef04:	ldr	x3, [x29, #216]
   1ef08:	strb	wzr, [x29, #335]
   1ef0c:	ldp	x1, x2, [x3, #16]
   1ef10:	ldr	x4, [x3, #32]
   1ef14:	orr	x4, x1, x4
   1ef18:	mov	x1, x3
   1ef1c:	ldr	x3, [x3, #40]
   1ef20:	orr	x3, x2, x3
   1ef24:	ldp	x1, x2, [x1, #48]
   1ef28:	bic	x1, x4, x1
   1ef2c:	bic	x2, x3, x2
   1ef30:	orr	x1, x1, x2
   1ef34:	cbz	x1, 1ef9c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c4>
   1ef38:	ldr	w3, [x29, #160]
   1ef3c:	mov	x6, #0x0                   	// #0
   1ef40:	ldr	x2, [x29, #120]
   1ef44:	mov	x7, #0x0                   	// #0
   1ef48:	str	wzr, [x29, #340]
   1ef4c:	ldr	w1, [x29, #316]
   1ef50:	add	x2, x2, #0x140
   1ef54:	cbz	w3, 1ef5c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x184>
   1ef58:	ldp	x6, x7, [x29, #384]
   1ef5c:	add	x5, x29, #0x14f
   1ef60:	add	x4, x29, #0x150
   1ef64:	add	x3, x29, #0x154
   1ef68:	bl	274b8 <SchedulerContext::check_running_cores_for_completion(int, Handshake*, int&, int&, bool&, CoreTracker::BitStates)>
   1ef6c:	ldr	x0, [x20]
   1ef70:	add	x0, x0, #0x5f, lsl #12
   1ef74:	add	x0, x0, #0xdcc
   1ef78:	ldarb	w0, [x0]
   1ef7c:	tst	w0, #0xff
   1ef80:	b.ne	1fdb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfdc>  // b.any
   1ef84:	ldr	x0, [x29, #248]
   1ef88:	ldr	x0, [x0, #2056]
   1ef8c:	cbz	x0, 1ef9c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c4>
   1ef90:	ldr	w1, [x29, #316]
   1ef94:	mov	x0, x20
   1ef98:	bl	1c4a0 <simpler::hbg::prg::Executor::flush(unsigned int)>
   1ef9c:	add	x0, x20, #0x180
   1efa0:	ldar	w0, [x0]
   1efa4:	ldr	w1, [x29, #164]
   1efa8:	str	w0, [x29, #312]
   1efac:	cmp	w0, w1
   1efb0:	b.eq	1f1d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3f8>  // b.none
   1efb4:	ldr	x2, [x20, #8]
   1efb8:	mov	w1, #0x2c                  	// #44
   1efbc:	ldr	w0, [x20, #400]
   1efc0:	ldr	w22, [x29, #316]
   1efc4:	ldr	x4, [x20, #32]
   1efc8:	ldr	w5, [x2, #12]
   1efcc:	mov	w8, w22
   1efd0:	ldr	x2, [x20, #64]
   1efd4:	umull	x1, w0, w1
   1efd8:	ldr	w6, [x20, #396]
   1efdc:	add	x3, x4, x1
   1efe0:	cbz	x2, 1eff0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x218>
   1efe4:	ldr	w7, [x3, #28]
   1efe8:	cmp	w7, #0x1
   1efec:	b.eq	216ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2914>  // b.none
   1eff0:	ldr	x2, [x29, #168]
   1eff4:	madd	w0, w0, w5, w8
   1eff8:	ldr	w1, [x4, x1]
   1effc:	bfxil	x2, x6, #0, #32
   1f000:	str	x2, [x29, #168]
   1f004:	ldr	w2, [x3, #12]
   1f008:	ldr	x3, [x20, #56]
   1f00c:	add	x0, x3, x0, lsl #4
   1f010:	str	x0, [x29, #296]
   1f014:	cbnz	w2, 1f020 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x248>
   1f018:	ldr	x0, [x20, #48]
   1f01c:	ldr	w1, [x0, w1, uxtw #2]
   1f020:	ldr	x0, [x29, #168]
   1f024:	bfi	x0, x1, #32, #32
   1f028:	mov	x1, x0
   1f02c:	mov	x0, x20
   1f030:	str	x1, [x29, #168]
   1f034:	bl	1aca0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f038:	ldr	w1, [x29, #132]
   1f03c:	mov	x19, x0
   1f040:	ldr	w0, [x29, #312]
   1f044:	cmp	w0, w1
   1f048:	b.eq	212d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24f8>  // b.none
   1f04c:	ldrb	w24, [x19, #56]
   1f050:	cbz	w24, 217fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a24>
   1f054:	mov	w0, w24
   1f058:	fmov	d0, x0
   1f05c:	ldr	x0, [x29, #296]
   1f060:	and	w21, w24, #0x1
   1f064:	cnt	v0.8b, v0.8b
   1f068:	and	w26, w24, #0x4
   1f06c:	and	w24, w24, #0x2
   1f070:	ldr	w2, [x0, #12]
   1f074:	ldr	x0, [x29, #216]
   1f078:	addv	b0, v0.8b
   1f07c:	ldp	x6, x5, [x0, #16]
   1f080:	umov	w22, v0.b[0]
   1f084:	cmp	w22, #0x1
   1f088:	b.eq	2149c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26c4>  // b.none
   1f08c:	orr	x0, x6, x5
   1f090:	mov	x1, #0x0                   	// #0
   1f094:	cbz	x0, 1f1bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   1f098:	cbnz	w26, 21b64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d8c>
   1f09c:	cbz	w24, 21cd0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ef8>
   1f0a0:	cbnz	w21, 22558 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3780>
   1f0a4:	ldr	x11, [x29, #216]
   1f0a8:	mov	x13, x6
   1f0ac:	mov	x15, x5
   1f0b0:	mov	x0, #0x0                   	// #0
   1f0b4:	mov	x1, #0x0                   	// #0
   1f0b8:	mov	x14, #0x1                   	// #1
   1f0bc:	rbit	x3, x15
   1f0c0:	rbit	x4, x13
   1f0c4:	clz	x3, x3
   1f0c8:	cmp	x13, #0x0
   1f0cc:	clz	x4, x4
   1f0d0:	add	w3, w3, #0x40
   1f0d4:	csel	w3, w3, w4, eq	// eq = none
   1f0d8:	subs	x7, x13, #0x1
   1f0dc:	sub	w9, w3, #0x3f
   1f0e0:	sbc	x10, x15, xzr
   1f0e4:	add	w4, w3, #0x1
   1f0e8:	cmp	w9, #0x0
   1f0ec:	lsl	x8, x14, x9
   1f0f0:	csel	x8, x8, xzr, ge	// ge = tcont
   1f0f4:	fmov	d0, x8
   1f0f8:	and	x7, x13, x7
   1f0fc:	and	x10, x15, x10
   1f100:	lsl	x4, x14, x4
   1f104:	csel	x4, xzr, x4, ge	// ge = tcont
   1f108:	cnt	v0.8b, v0.8b
   1f10c:	mov	x13, x7
   1f110:	mov	x15, x10
   1f114:	orr	x9, x4, x8
   1f118:	cbz	x9, 1f1ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3d4>
   1f11c:	ldp	x9, x12, [x11, #64]
   1f120:	fmov	d1, x4
   1f124:	addv	b0, v0.8b
   1f128:	and	x9, x9, x4
   1f12c:	and	x12, x12, x8
   1f130:	cnt	v2.8b, v1.8b
   1f134:	orr	x9, x9, x12
   1f138:	cbnz	x9, 1f1ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3d4>
   1f13c:	ldp	x9, x12, [x11, #48]
   1f140:	addv	b2, v2.8b
   1f144:	and	x12, x12, x8
   1f148:	and	x8, x9, x4
   1f14c:	umov	w4, v0.b[0]
   1f150:	fmov	d0, x12
   1f154:	cnt	v1.8b, v0.8b
   1f158:	fmov	d0, x8
   1f15c:	umov	w8, v2.b[0]
   1f160:	cnt	v0.8b, v0.8b
   1f164:	and	x4, x4, #0xff
   1f168:	addv	b1, v1.8b
   1f16c:	add	w8, w4, w8, uxtb
   1f170:	addv	b0, v0.8b
   1f174:	umov	w9, v1.b[0]
   1f178:	umov	w4, v0.b[0]
   1f17c:	and	x9, x9, #0xff
   1f180:	add	w4, w9, w4, uxtb
   1f184:	cmp	w8, w4
   1f188:	b.ne	1f1ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3d4>  // b.any
   1f18c:	sub	w8, w3, #0x40
   1f190:	lsl	x3, x14, x3
   1f194:	cmp	w8, #0x0
   1f198:	lsl	x4, x14, x8
   1f19c:	csel	x3, xzr, x3, ge	// ge = tcont
   1f1a0:	csel	x4, x4, xzr, ge	// ge = tcont
   1f1a4:	orr	x0, x0, x3
   1f1a8:	orr	x1, x1, x4
   1f1ac:	orr	x7, x7, x10
   1f1b0:	cbnz	x7, 1f0bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e4>
   1f1b4:	bic	x6, x6, x0
   1f1b8:	bic	x5, x5, x1
   1f1bc:	mov	w22, #0x2                   	// #2
   1f1c0:	b	214d4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26fc>
   1f1c4:	ldr	w0, [x29, #312]
   1f1c8:	str	w0, [x29, #132]
   1f1cc:	str	wzr, [x29, #160]
   1f1d0:	ldr	x0, [x29, #272]
   1f1d4:	ldr	w0, [x0, #40]
   1f1d8:	cmn	w0, #0x1
   1f1dc:	b.eq	21410 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2638>  // b.none
   1f1e0:	ldr	x0, [x29, #272]
   1f1e4:	ldr	w0, [x0, #16]
   1f1e8:	cmn	w0, #0x1
   1f1ec:	b.eq	211f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2418>  // b.none
   1f1f0:	ldr	x1, [x29, #232]
   1f1f4:	mov	w25, #0x0                   	// #0
   1f1f8:	str	x1, [x29, #256]
   1f1fc:	mov	x26, x20
   1f200:	ldr	x27, [x29, #216]
   1f204:	cmn	w0, #0x1
   1f208:	ldr	x28, [x29, #240]
   1f20c:	b.eq	1f688 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8b0>  // b.none
   1f210:	ldr	x0, [x29, #256]
   1f214:	mov	w3, #0x18                  	// #24
   1f218:	ldr	x2, [x26, #8]
   1f21c:	ldr	x5, [x26, #64]
   1f220:	ldr	w6, [x29, #316]
   1f224:	ldr	w1, [x0]
   1f228:	mov	w0, #0x2c                  	// #44
   1f22c:	ldr	w4, [x2, #12]
   1f230:	ldr	x2, [x29, #280]
   1f234:	str	w6, [x29, #288]
   1f238:	umull	x1, w1, w3
   1f23c:	add	x23, x2, x1
   1f240:	ldr	w1, [x2, x1]
   1f244:	ldr	w22, [x23, #4]
   1f248:	ldr	x2, [x26, #32]
   1f24c:	str	w1, [x29, #296]
   1f250:	mov	w1, w6
   1f254:	umull	x0, w22, w0
   1f258:	add	x20, x2, x0
   1f25c:	cbz	x5, 1f270 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x498>
   1f260:	ldr	w1, [x20, #28]
   1f264:	cmp	w1, #0x1
   1f268:	mov	w1, w6
   1f26c:	b.eq	1ff10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1138>  // b.none
   1f270:	madd	w22, w22, w4, w1
   1f274:	ldr	w3, [x2, x0]
   1f278:	ldr	x1, [x29, #296]
   1f27c:	ldr	x0, [x29, #264]
   1f280:	bfxil	x0, x1, #0, #32
   1f284:	ldr	x1, [x26, #56]
   1f288:	str	x0, [x29, #264]
   1f28c:	ldr	w0, [x20, #12]
   1f290:	add	x22, x1, x22, lsl #4
   1f294:	ldr	x1, [x23, #16]
   1f298:	rbit	x1, x1
   1f29c:	clz	x1, x1
   1f2a0:	cbnz	w0, 1fdc0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfe8>
   1f2a4:	add	w0, w3, w1
   1f2a8:	ldr	x1, [x26, #48]
   1f2ac:	ldr	w0, [x1, x0, lsl #2]
   1f2b0:	ldr	x1, [x29, #264]
   1f2b4:	bfi	x1, x0, #32, #32
   1f2b8:	mov	x0, x26
   1f2bc:	str	x1, [x29, #264]
   1f2c0:	bl	1aca0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f2c4:	ldrb	w2, [x0, #56]
   1f2c8:	ldp	x0, x1, [x27, #16]
   1f2cc:	ldp	x12, x13, [x29, #384]
   1f2d0:	orr	x3, x0, x1
   1f2d4:	cbz	x3, 1fef0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1118>
   1f2d8:	and	w8, w2, #0x1
   1f2dc:	and	w9, w2, #0x2
   1f2e0:	and	w10, w2, #0x4
   1f2e4:	tbz	w2, #2, 1fde0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1008>
   1f2e8:	cbz	w9, 1ff78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11a0>
   1f2ec:	cbnz	w8, 203f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1618>
   1f2f0:	mov	x19, #0x0                   	// #0
   1f2f4:	mov	x21, #0x0                   	// #0
   1f2f8:	mov	x15, #0x1                   	// #1
   1f2fc:	rbit	x2, x1
   1f300:	rbit	x3, x0
   1f304:	clz	x2, x2
   1f308:	cmp	x0, #0x0
   1f30c:	clz	x3, x3
   1f310:	add	w2, w2, #0x40
   1f314:	csel	w2, w2, w3, eq	// eq = none
   1f318:	subs	x3, x0, #0x1
   1f31c:	sub	w6, w2, #0x3f
   1f320:	add	w5, w2, #0x1
   1f324:	sbc	x14, x1, xzr
   1f328:	sub	w11, w2, #0x3e
   1f32c:	cmp	w6, #0x0
   1f330:	add	w4, w2, #0x2
   1f334:	lsl	x7, x15, x6
   1f338:	csel	x7, x7, xzr, ge	// ge = tcont
   1f33c:	lsl	x5, x15, x5
   1f340:	csel	x5, xzr, x5, ge	// ge = tcont
   1f344:	cmp	w11, #0x0
   1f348:	lsl	x6, x15, x11
   1f34c:	lsl	x4, x15, x4
   1f350:	csel	x6, x6, xzr, ge	// ge = tcont
   1f354:	csel	x4, xzr, x4, ge	// ge = tcont
   1f358:	orr	x6, x7, x6
   1f35c:	orr	x4, x5, x4
   1f360:	fmov	d1, x6
   1f364:	fmov	d0, x4
   1f368:	and	x3, x0, x3
   1f36c:	and	x4, x1, x14
   1f370:	mov	x0, x3
   1f374:	orr	v4.8b, v0.8b, v1.8b
   1f378:	cnt	v2.8b, v1.8b
   1f37c:	mov	x1, x4
   1f380:	cnt	v3.8b, v0.8b
   1f384:	fmov	x5, d4
   1f388:	cbz	x5, 1f418 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x640>
   1f38c:	fmov	x7, d0
   1f390:	addv	b2, v2.8b
   1f394:	ldp	x5, x6, [x27, #64]
   1f398:	addv	b3, v3.8b
   1f39c:	and	x5, x5, x7
   1f3a0:	fmov	x7, d1
   1f3a4:	and	x6, x6, x7
   1f3a8:	orr	x5, x5, x6
   1f3ac:	cbnz	x5, 1f418 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x640>
   1f3b0:	ldr	d4, [x27, #56]
   1f3b4:	umov	w6, v2.b[0]
   1f3b8:	umov	w5, v3.b[0]
   1f3bc:	and	v1.8b, v4.8b, v1.8b
   1f3c0:	ldr	d4, [x27, #48]
   1f3c4:	and	x6, x6, #0xff
   1f3c8:	add	w5, w6, w5, uxtb
   1f3cc:	and	v0.8b, v4.8b, v0.8b
   1f3d0:	cnt	v1.8b, v1.8b
   1f3d4:	cnt	v0.8b, v0.8b
   1f3d8:	addv	b1, v1.8b
   1f3dc:	addv	b0, v0.8b
   1f3e0:	umov	w7, v1.b[0]
   1f3e4:	umov	w6, v0.b[0]
   1f3e8:	and	x7, x7, #0xff
   1f3ec:	add	w6, w7, w6, uxtb
   1f3f0:	cmp	w5, w6
   1f3f4:	b.ne	1f418 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x640>  // b.any
   1f3f8:	sub	w6, w2, #0x40
   1f3fc:	lsl	x2, x15, x2
   1f400:	cmp	w6, #0x0
   1f404:	lsl	x5, x15, x6
   1f408:	csel	x2, xzr, x2, ge	// ge = tcont
   1f40c:	csel	x5, x5, xzr, ge	// ge = tcont
   1f410:	orr	x19, x19, x2
   1f414:	orr	x21, x21, x5
   1f418:	orr	x3, x3, x4
   1f41c:	cbnz	x3, 1f2fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x524>
   1f420:	orr	x1, x12, x13
   1f424:	ldr	x0, [x23, #16]
   1f428:	cbz	x1, 1f4f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x720>
   1f42c:	orr	x1, x19, x21
   1f430:	cbz	x1, 1f634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   1f434:	cbz	w10, 1ff48 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1170>
   1f438:	cbz	w9, 20198 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13c0>
   1f43c:	cbnz	w8, 208e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b10>
   1f440:	mov	x14, x19
   1f444:	mov	x16, x21
   1f448:	mov	x15, #0x1                   	// #1
   1f44c:	rbit	x2, x16
   1f450:	rbit	x1, x14
   1f454:	clz	x2, x2
   1f458:	cmp	x14, #0x0
   1f45c:	clz	x1, x1
   1f460:	add	w2, w2, #0x40
   1f464:	csel	w2, w2, w1, eq	// eq = none
   1f468:	subs	x3, x14, #0x1
   1f46c:	sub	w5, w2, #0x3f
   1f470:	add	w1, w2, #0x1
   1f474:	sbc	x6, x16, xzr
   1f478:	sub	w9, w2, #0x3e
   1f47c:	cmp	w5, #0x0
   1f480:	lsl	x4, x15, x5
   1f484:	add	w5, w2, #0x2
   1f488:	csel	x4, x4, xzr, ge	// ge = tcont
   1f48c:	lsl	x1, x15, x1
   1f490:	csel	x1, xzr, x1, ge	// ge = tcont
   1f494:	cmp	w9, #0x0
   1f498:	lsl	x7, x15, x9
   1f49c:	lsl	x5, x15, x5
   1f4a0:	csel	x7, x7, xzr, ge	// ge = tcont
   1f4a4:	csel	x5, xzr, x5, ge	// ge = tcont
   1f4a8:	sub	w8, w2, #0x40
   1f4ac:	orr	x1, x1, x5
   1f4b0:	orr	x4, x4, x7
   1f4b4:	cmp	w8, #0x0
   1f4b8:	and	x3, x14, x3
   1f4bc:	and	x5, x16, x6
   1f4c0:	and	x1, x1, x12
   1f4c4:	and	x4, x4, x13
   1f4c8:	lsl	x10, x15, x8
   1f4cc:	lsl	x2, x15, x2
   1f4d0:	csel	x10, x10, xzr, ge	// ge = tcont
   1f4d4:	csel	x2, xzr, x2, ge	// ge = tcont
   1f4d8:	mov	x14, x3
   1f4dc:	mov	x16, x5
   1f4e0:	orr	x1, x1, x4
   1f4e4:	cbz	x1, 1f4f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x718>
   1f4e8:	bic	x19, x19, x2
   1f4ec:	bic	x21, x21, x10
   1f4f0:	orr	x3, x3, x5
   1f4f4:	cbnz	x3, 1f44c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x674>
   1f4f8:	orr	x1, x19, x21
   1f4fc:	cbz	x1, 1f634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   1f500:	cbz	x0, 1f638 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x860>
   1f504:	mov	x1, x28
   1f508:	str	x27, [x29, #240]
   1f50c:	mov	x28, x23
   1f510:	mov	x27, x20
   1f514:	mov	x23, x1
   1f518:	mov	x20, x21
   1f51c:	b	1f5d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7f8>
   1f520:	ldr	x0, [x26, #48]
   1f524:	ldr	w1, [x0, x2, lsl #2]
   1f528:	bfi	x23, x1, #32, #32
   1f52c:	mov	x0, x26
   1f530:	mov	x1, x23
   1f534:	bl	1aca0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f538:	rbit	x2, x20
   1f53c:	rbit	x1, x19
   1f540:	clz	x2, x2
   1f544:	cmp	x19, #0x0
   1f548:	clz	x1, x1
   1f54c:	add	w2, w2, #0x40
   1f550:	csel	w2, w2, w1, eq	// eq = none
   1f554:	ldr	w6, [x22, #8]
   1f558:	ldr	w1, [x28, #12]
   1f55c:	subs	x24, x19, #0x1
   1f560:	ldr	x11, [x26]
   1f564:	sbc	x10, x20, xzr
   1f568:	add	w6, w6, w1
   1f56c:	ldr	w1, [x29, #288]
   1f570:	mov	x3, x0
   1f574:	strb	wzr, [sp]
   1f578:	ldr	x0, [x29, #304]
   1f57c:	sbfiz	x7, x25, #5, #32
   1f580:	and	x21, x20, x10
   1f584:	mov	w5, #0x0                   	// #0
   1f588:	add	x7, x0, x7
   1f58c:	mov	w4, #0x2                   	// #2
   1f590:	mov	x0, x11
   1f594:	bl	2aa60 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1f598:	ldr	w1, [x28, #12]
   1f59c:	and	x24, x19, x24
   1f5a0:	ldr	w2, [x22, #12]
   1f5a4:	mov	x19, x24
   1f5a8:	add	w1, w1, #0x1
   1f5ac:	str	w1, [x28, #12]
   1f5b0:	mov	x20, x21
   1f5b4:	add	w25, w25, w0
   1f5b8:	cmp	w1, w2
   1f5bc:	b.eq	1f610 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x838>  // b.none
   1f5c0:	ldr	x0, [x28, #16]
   1f5c4:	orr	x24, x24, x21
   1f5c8:	cbz	x24, 1f62c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x854>
   1f5cc:	cbz	x0, 1ff00 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1128>
   1f5d0:	ldr	w1, [x27, #12]
   1f5d4:	rbit	x0, x0
   1f5d8:	ldr	x2, [x29, #296]
   1f5dc:	clz	x0, x0
   1f5e0:	ldr	w4, [x27]
   1f5e4:	bfxil	x23, x2, #0, #32
   1f5e8:	add	w2, w4, w0
   1f5ec:	cbz	w1, 1f520 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x748>
   1f5f0:	udiv	w2, w0, w1
   1f5f4:	ldp	w5, w6, [x27, #4]
   1f5f8:	msub	w0, w2, w1, w0
   1f5fc:	mul	w0, w0, w6
   1f600:	madd	w0, w2, w5, w0
   1f604:	add	w1, w0, w4
   1f608:	b	1f528 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x750>
   1f60c:	nop
   1f610:	ldr	x1, [x28, #16]
   1f614:	orr	x24, x24, x21
   1f618:	str	wzr, [x28, #12]
   1f61c:	sub	x0, x1, #0x1
   1f620:	and	x0, x0, x1
   1f624:	str	x0, [x28, #16]
   1f628:	cbnz	x24, 1f5cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7f4>
   1f62c:	ldr	x27, [x29, #240]
   1f630:	mov	x28, x23
   1f634:	cbnz	x0, 1f6a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8d0>
   1f638:	ldr	x2, [x29, #256]
   1f63c:	mov	w1, #0x18                  	// #24
   1f640:	ldr	x3, [x29, #280]
   1f644:	ldr	w0, [x2]
   1f648:	umaddl	x0, w0, w1, x3
   1f64c:	ldr	w0, [x0, #8]
   1f650:	str	w0, [x2]
   1f654:	cmn	w0, #0x1
   1f658:	b.ne	1f660 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x888>  // b.any
   1f65c:	str	w0, [x2, #4]
   1f660:	ldr	x1, [x29, #248]
   1f664:	ldr	w0, [x1, #2128]
   1f668:	add	w0, w0, #0x1
   1f66c:	str	w0, [x1, #2128]
   1f670:	ldr	x0, [x29, #272]
   1f674:	ldr	x1, [x29, #232]
   1f678:	str	x1, [x29, #256]
   1f67c:	ldr	w0, [x0, #16]
   1f680:	cmn	w0, #0x1
   1f684:	b.ne	1f210 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x438>  // b.any
   1f688:	ldr	x0, [x29, #272]
   1f68c:	ldr	w0, [x0, #40]
   1f690:	cmn	w0, #0x1
   1f694:	b.eq	1f6a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8d0>  // b.none
   1f698:	ldr	x0, [x29, #192]
   1f69c:	str	x0, [x29, #256]
   1f6a0:	b	1f210 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x438>
   1f6a4:	nop
   1f6a8:	str	x28, [x29, #240]
   1f6ac:	mov	x20, x26
   1f6b0:	cbz	w25, 1f778 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9a0>
   1f6b4:	dsb	st
   1f6b8:	ldr	x24, [x29, #360]
   1f6bc:	mov	x22, #0x0                   	// #0
   1f6c0:	ldr	x0, [x24, #16]
   1f6c4:	cbz	x0, 1f6d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8f8>
   1f6c8:	bl	bbf8 <get_sys_cnt_aicpu()>
   1f6cc:	mov	x22, x0
   1f6d0:	cmp	w25, #0x0
   1f6d4:	b.le	1f778 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9a0>
   1f6d8:	ldr	x0, [x29, #376]
   1f6dc:	sub	w19, w25, #0x1
   1f6e0:	mov	w1, #0x20                  	// #32
   1f6e4:	ldr	w21, [x0]
   1f6e8:	add	x0, x24, #0x20
   1f6ec:	umaddl	x19, w19, w1, x0
   1f6f0:	lsl	w0, w21, #4
   1f6f4:	mov	x1, #0x3e0                 	// #992
   1f6f8:	add	x28, x1, w0, sxtw #4
   1f6fc:	b	1f718 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x940>
   1f700:	ldr	w1, [x24, #8]
   1f704:	ldr	x0, [x24], #32
   1f708:	add	x0, x0, #0xa0
   1f70c:	bl	acf0 <reg_store_release(unsigned int volatile*, unsigned int)>
   1f710:	cmp	x19, x24
   1f714:	b.eq	1f778 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9a0>  // b.none
   1f718:	ldr	x0, [x24, #16]
   1f71c:	cbz	x0, 1f724 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x94c>
   1f720:	str	x22, [x0]
   1f724:	ldr	w26, [x24, #24]
   1f728:	cmp	w26, #0xf
   1f72c:	b.hi	1f700 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x928>  // b.pmore
   1f730:	bl	15e40 <get_platform_phase_base>
   1f734:	cmp	x0, #0x0
   1f738:	ccmp	w21, #0x5, #0x2, ne	// ne = any
   1f73c:	b.hi	1f700 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x928>  // b.pmore
   1f740:	adds	x27, x0, x28
   1f744:	b.eq	1f700 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x928>  // b.none
   1f748:	sbfiz	x26, x26, #4, #32
   1f74c:	bl	bbf8 <get_sys_cnt_aicpu()>
   1f750:	ldr	x1, [x27, x26]
   1f754:	cmp	x0, x1
   1f758:	b.cs	1f700 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x928>  // b.hs, b.nlast
   1f75c:	ldr	w1, [x24, #8]
   1f760:	str	x0, [x27, x26]
   1f764:	ldr	x0, [x24], #32
   1f768:	add	x0, x0, #0xa0
   1f76c:	bl	acf0 <reg_store_release(unsigned int volatile*, unsigned int)>
   1f770:	cmp	x19, x24
   1f774:	b.ne	1f718 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x940>  // b.any
   1f778:	ldr	x0, [x29, #272]
   1f77c:	cmp	w25, #0x0
   1f780:	ldrb	w2, [x29, #335]
   1f784:	cset	w1, ne	// ne = any
   1f788:	orr	w1, w1, w2
   1f78c:	strb	w1, [x29, #335]
   1f790:	ldr	w0, [x0, #24]
   1f794:	cmn	w0, #0x1
   1f798:	b.eq	21220 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2448>  // b.none
   1f79c:	ldr	x0, [x29, #272]
   1f7a0:	ldr	w0, [x0]
   1f7a4:	ldr	x6, [x29, #216]
   1f7a8:	ldp	x27, x4, [x29, #384]
   1f7ac:	ldp	x5, x3, [x6, #16]
   1f7b0:	ldp	x2, x1, [x6, #64]
   1f7b4:	and	x1, x1, x3
   1f7b8:	and	x2, x2, x5
   1f7bc:	orr	x4, x4, x1
   1f7c0:	ldr	x1, [x6, #48]
   1f7c4:	orr	x27, x27, x2
   1f7c8:	and	x1, x1, x5
   1f7cc:	bic	x27, x1, x27
   1f7d0:	ldr	x1, [x6, #56]
   1f7d4:	and	x1, x1, x3
   1f7d8:	bic	x24, x1, x4
   1f7dc:	orr	x1, x27, x24
   1f7e0:	cbz	x1, 21118 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2340>
   1f7e4:	mov	x1, x24
   1f7e8:	mov	x24, x27
   1f7ec:	mov	x27, x1
   1f7f0:	ldr	x1, [x29, #272]
   1f7f4:	str	x1, [x29, #256]
   1f7f8:	mov	w21, #0x0                   	// #0
   1f7fc:	ldr	x23, [x29, #208]
   1f800:	cmn	w0, #0x1
   1f804:	b.eq	206b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x18e0>  // b.none
   1f808:	mov	w1, #0x18                  	// #24
   1f80c:	ldr	x3, [x29, #280]
   1f810:	ldr	x2, [x20, #8]
   1f814:	mov	w9, #0x2c                  	// #44
   1f818:	umull	x0, w0, w1
   1f81c:	ldr	x6, [x20, #32]
   1f820:	ldr	w4, [x29, #316]
   1f824:	add	x28, x3, x0
   1f828:	str	w4, [x29, #296]
   1f82c:	ldr	w2, [x2, #12]
   1f830:	ldr	w0, [x3, x0]
   1f834:	ldr	w19, [x28, #4]
   1f838:	ldr	x3, [x20, #64]
   1f83c:	str	w0, [x29, #288]
   1f840:	mov	w0, w4
   1f844:	umaddl	x26, w19, w9, x6
   1f848:	cbz	x3, 1f85c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa84>
   1f84c:	ldr	w0, [x26, #28]
   1f850:	cmp	w0, #0x1
   1f854:	mov	w0, w4
   1f858:	b.eq	206d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1900>  // b.none
   1f85c:	madd	w19, w19, w2, w0
   1f860:	ldr	x0, [x20, #56]
   1f864:	mov	x22, x23
   1f868:	mov	x25, x27
   1f86c:	mov	x23, x28
   1f870:	add	x19, x0, x19, lsl #4
   1f874:	ldr	x0, [x28, #16]
   1f878:	cbz	x0, 20660 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1888>
   1f87c:	ldr	w1, [x26, #12]
   1f880:	rbit	x0, x0
   1f884:	ldr	x2, [x29, #288]
   1f888:	clz	x0, x0
   1f88c:	ldr	w4, [x26]
   1f890:	bfxil	x22, x2, #0, #32
   1f894:	add	w2, w4, w0
   1f898:	cbnz	w1, 20628 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1850>
   1f89c:	ldr	x0, [x20, #48]
   1f8a0:	ldr	w1, [x0, x2, lsl #2]
   1f8a4:	bfi	x22, x1, #32, #32
   1f8a8:	mov	x0, x20
   1f8ac:	mov	x1, x22
   1f8b0:	bl	1aca0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f8b4:	rbit	x2, x25
   1f8b8:	rbit	x1, x24
   1f8bc:	clz	x2, x2
   1f8c0:	cmp	x24, #0x0
   1f8c4:	clz	x1, x1
   1f8c8:	add	w2, w2, #0x40
   1f8cc:	csel	w2, w2, w1, eq	// eq = none
   1f8d0:	ldr	w6, [x19, #8]
   1f8d4:	ldr	w1, [x23, #12]
   1f8d8:	subs	x28, x24, #0x1
   1f8dc:	ldr	x10, [x20]
   1f8e0:	mov	x3, x0
   1f8e4:	add	w6, w6, w1
   1f8e8:	ldr	w1, [x29, #296]
   1f8ec:	ldr	x0, [x29, #304]
   1f8f0:	sbfiz	x7, x21, #5, #32
   1f8f4:	strb	wzr, [sp]
   1f8f8:	sbc	x27, x25, xzr
   1f8fc:	add	x7, x0, x7
   1f900:	mov	w5, #0x0                   	// #0
   1f904:	mov	w4, #0x0                   	// #0
   1f908:	mov	x0, x10
   1f90c:	bl	2aa60 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1f910:	and	x28, x24, x28
   1f914:	ldr	w1, [x23, #12]
   1f918:	and	x27, x25, x27
   1f91c:	ldr	w2, [x19, #12]
   1f920:	mov	x24, x28
   1f924:	add	w1, w1, #0x1
   1f928:	str	w1, [x23, #12]
   1f92c:	mov	x25, x27
   1f930:	add	w21, w21, w0
   1f934:	cmp	w1, w2
   1f938:	b.eq	20648 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1870>  // b.none
   1f93c:	ldr	x0, [x23, #16]
   1f940:	orr	x28, x28, x27
   1f944:	cbnz	x28, 1f878 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xaa0>
   1f948:	str	x22, [x29, #208]
   1f94c:	cbnz	x0, 1f984 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbac>
   1f950:	ldr	x2, [x29, #256]
   1f954:	mov	w1, #0x18                  	// #24
   1f958:	ldr	x3, [x29, #280]
   1f95c:	ldr	w0, [x2]
   1f960:	umaddl	x0, w0, w1, x3
   1f964:	ldr	w0, [x0, #8]
   1f968:	str	w0, [x2]
   1f96c:	cmn	w0, #0x1
   1f970:	b.eq	21920 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b48>  // b.none
   1f974:	ldr	x1, [x29, #248]
   1f978:	ldr	w0, [x1, #2128]
   1f97c:	add	w0, w0, #0x1
   1f980:	str	w0, [x1, #2128]
   1f984:	cbz	w21, 21118 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2340>
   1f988:	dsb	st
   1f98c:	ldr	x24, [x29, #360]
   1f990:	mov	x22, #0x0                   	// #0
   1f994:	ldr	x0, [x24, #16]
   1f998:	cbz	x0, 1f9a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbcc>
   1f99c:	bl	bbf8 <get_sys_cnt_aicpu()>
   1f9a0:	mov	x22, x0
   1f9a4:	cmp	w21, #0x0
   1f9a8:	b.le	1fa50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc78>
   1f9ac:	ldr	x0, [x29, #376]
   1f9b0:	sub	w19, w21, #0x1
   1f9b4:	mov	w1, #0x20                  	// #32
   1f9b8:	mov	x21, #0x3e0                 	// #992
   1f9bc:	ldr	w27, [x0]
   1f9c0:	add	x0, x24, #0x20
   1f9c4:	umaddl	x19, w19, w1, x0
   1f9c8:	lsl	w0, w27, #4
   1f9cc:	add	x21, x21, w0, sxtw #4
   1f9d0:	b	1f9f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc18>
   1f9d4:	nop
   1f9d8:	ldr	w1, [x24, #8]
   1f9dc:	ldr	x0, [x24], #32
   1f9e0:	add	x0, x0, #0xa0
   1f9e4:	bl	acf0 <reg_store_release(unsigned int volatile*, unsigned int)>
   1f9e8:	cmp	x24, x19
   1f9ec:	b.eq	1fa50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc78>  // b.none
   1f9f0:	ldr	x0, [x24, #16]
   1f9f4:	cbz	x0, 1f9fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc24>
   1f9f8:	str	x22, [x0]
   1f9fc:	ldr	w25, [x24, #24]
   1fa00:	cmp	w25, #0xf
   1fa04:	b.hi	1f9d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.pmore
   1fa08:	bl	15e40 <get_platform_phase_base>
   1fa0c:	cmp	x0, #0x0
   1fa10:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   1fa14:	b.hi	1f9d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.pmore
   1fa18:	adds	x26, x0, x21
   1fa1c:	b.eq	1f9d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.none
   1fa20:	sbfiz	x25, x25, #4, #32
   1fa24:	bl	bbf8 <get_sys_cnt_aicpu()>
   1fa28:	ldr	x1, [x26, x25]
   1fa2c:	cmp	x0, x1
   1fa30:	b.cs	1f9d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc00>  // b.hs, b.nlast
   1fa34:	ldr	w1, [x24, #8]
   1fa38:	str	x0, [x26, x25]
   1fa3c:	ldr	x0, [x24], #32
   1fa40:	add	x0, x0, #0xa0
   1fa44:	bl	acf0 <reg_store_release(unsigned int volatile*, unsigned int)>
   1fa48:	cmp	x24, x19
   1fa4c:	b.ne	1f9f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc18>  // b.any
   1fa50:	mov	w1, #0x1                   	// #1
   1fa54:	ldr	x2, [x29, #272]
   1fa58:	ldrb	w0, [x29, #335]
   1fa5c:	orr	w0, w1, w0
   1fa60:	strb	w0, [x29, #335]
   1fa64:	ldr	w2, [x2, #32]
   1fa68:	cmn	w2, #0x1
   1fa6c:	b.eq	21138 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2360>  // b.none
   1fa70:	ldr	x0, [x29, #272]
   1fa74:	ldr	w0, [x0, #8]
   1fa78:	ldr	x3, [x29, #216]
   1fa7c:	ldr	x27, [x3, #32]
   1fa80:	ldr	x4, [x3, #40]
   1fa84:	ldr	x2, [x3, #48]
   1fa88:	ldr	x1, [x3, #56]
   1fa8c:	and	x2, x2, x27
   1fa90:	and	x1, x1, x4
   1fa94:	ldp	x27, x4, [x29, #384]
   1fa98:	bic	x27, x2, x27
   1fa9c:	bic	x24, x1, x4
   1faa0:	orr	x1, x27, x24
   1faa4:	cbz	x1, 211e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2410>
   1faa8:	cmn	w0, #0x1
   1faac:	ldr	x0, [x29, #224]
   1fab0:	str	x0, [x29, #256]
   1fab4:	mov	w21, #0x0                   	// #0
   1fab8:	ldr	x23, [x29, #200]
   1fabc:	b.eq	20a48 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c70>  // b.none
   1fac0:	ldr	w0, [x0]
   1fac4:	mov	w1, #0x18                  	// #24
   1fac8:	ldr	x3, [x29, #280]
   1facc:	mov	w9, #0x2c                  	// #44
   1fad0:	ldr	x2, [x20, #8]
   1fad4:	ldr	x6, [x20, #32]
   1fad8:	umull	x0, w0, w1
   1fadc:	ldr	w4, [x29, #316]
   1fae0:	str	w4, [x29, #296]
   1fae4:	add	x28, x3, x0
   1fae8:	ldr	w2, [x2, #12]
   1faec:	ldr	w0, [x3, x0]
   1faf0:	ldr	w19, [x28, #4]
   1faf4:	ldr	x3, [x20, #64]
   1faf8:	str	w0, [x29, #288]
   1fafc:	mov	w0, w4
   1fb00:	umaddl	x26, w19, w9, x6
   1fb04:	cbz	x3, 1fb18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd40>
   1fb08:	ldr	w0, [x26, #28]
   1fb0c:	cmp	w0, #0x1
   1fb10:	mov	w0, w4
   1fb14:	b.eq	20a68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c90>  // b.none
   1fb18:	madd	w19, w19, w2, w0
   1fb1c:	ldr	x0, [x20, #56]
   1fb20:	mov	x22, x23
   1fb24:	mov	x25, x24
   1fb28:	mov	x23, x28
   1fb2c:	add	x19, x0, x19, lsl #4
   1fb30:	ldr	x0, [x28, #16]
   1fb34:	cbz	x0, 209f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c18>
   1fb38:	ldr	w1, [x26, #12]
   1fb3c:	rbit	x0, x0
   1fb40:	ldr	x2, [x29, #288]
   1fb44:	clz	x0, x0
   1fb48:	ldr	w4, [x26]
   1fb4c:	bfxil	x22, x2, #0, #32
   1fb50:	add	w2, w4, w0
   1fb54:	cbnz	w1, 209b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1be0>
   1fb58:	ldr	x0, [x20, #48]
   1fb5c:	ldr	w1, [x0, x2, lsl #2]
   1fb60:	bfi	x22, x1, #32, #32
   1fb64:	mov	x0, x20
   1fb68:	mov	x1, x22
   1fb6c:	bl	1aca0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1fb70:	rbit	x2, x25
   1fb74:	rbit	x1, x27
   1fb78:	clz	x2, x2
   1fb7c:	cmp	x27, #0x0
   1fb80:	clz	x1, x1
   1fb84:	add	w2, w2, #0x40
   1fb88:	csel	w2, w2, w1, eq	// eq = none
   1fb8c:	ldr	w6, [x19, #8]
   1fb90:	ldr	w1, [x23, #12]
   1fb94:	subs	x28, x27, #0x1
   1fb98:	ldr	x10, [x20]
   1fb9c:	mov	x3, x0
   1fba0:	add	w6, w6, w1
   1fba4:	ldr	w1, [x29, #296]
   1fba8:	ldr	x0, [x29, #304]
   1fbac:	sbfiz	x7, x21, #5, #32
   1fbb0:	strb	wzr, [sp]
   1fbb4:	sbc	x24, x25, xzr
   1fbb8:	add	x7, x0, x7
   1fbbc:	mov	w5, #0x0                   	// #0
   1fbc0:	mov	w4, #0x1                   	// #1
   1fbc4:	mov	x0, x10
   1fbc8:	bl	2aa60 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1fbcc:	and	x28, x27, x28
   1fbd0:	ldr	w1, [x23, #12]
   1fbd4:	and	x24, x25, x24
   1fbd8:	ldr	w2, [x19, #12]
   1fbdc:	mov	x27, x28
   1fbe0:	add	w1, w1, #0x1
   1fbe4:	str	w1, [x23, #12]
   1fbe8:	mov	x25, x24
   1fbec:	add	w21, w21, w0
   1fbf0:	cmp	w1, w2
   1fbf4:	b.eq	209d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c00>  // b.none
   1fbf8:	ldr	x0, [x23, #16]
   1fbfc:	orr	x28, x28, x24
   1fc00:	cbnz	x28, 1fb34 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd5c>
   1fc04:	str	x22, [x29, #200]
   1fc08:	cbnz	x0, 1fc40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe68>
   1fc0c:	ldr	x2, [x29, #256]
   1fc10:	mov	w1, #0x18                  	// #24
   1fc14:	ldr	x3, [x29, #280]
   1fc18:	ldr	w0, [x2]
   1fc1c:	umaddl	x0, w0, w1, x3
   1fc20:	ldr	w0, [x0, #8]
   1fc24:	str	w0, [x2]
   1fc28:	cmn	w0, #0x1
   1fc2c:	b.eq	21938 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b60>  // b.none
   1fc30:	ldr	x1, [x29, #248]
   1fc34:	ldr	w0, [x1, #2128]
   1fc38:	add	w0, w0, #0x1
   1fc3c:	str	w0, [x1, #2128]
   1fc40:	cbz	w21, 211e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2410>
   1fc44:	dsb	st
   1fc48:	ldr	x24, [x29, #360]
   1fc4c:	mov	x22, #0x0                   	// #0
   1fc50:	ldr	x0, [x24, #16]
   1fc54:	cbz	x0, 1fc60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe88>
   1fc58:	bl	bbf8 <get_sys_cnt_aicpu()>
   1fc5c:	mov	x22, x0
   1fc60:	cmp	w21, #0x0
   1fc64:	b.le	1fd08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf30>
   1fc68:	ldr	x0, [x29, #376]
   1fc6c:	sub	w19, w21, #0x1
   1fc70:	mov	w1, #0x20                  	// #32
   1fc74:	mov	x21, #0x3e0                 	// #992
   1fc78:	ldr	w27, [x0]
   1fc7c:	add	x0, x24, #0x20
   1fc80:	umaddl	x19, w19, w1, x0
   1fc84:	lsl	w0, w27, #4
   1fc88:	add	x21, x21, w0, sxtw #4
   1fc8c:	b	1fca8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xed0>
   1fc90:	ldr	w1, [x24, #8]
   1fc94:	ldr	x0, [x24], #32
   1fc98:	add	x0, x0, #0xa0
   1fc9c:	bl	acf0 <reg_store_release(unsigned int volatile*, unsigned int)>
   1fca0:	cmp	x19, x24
   1fca4:	b.eq	1fd08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf30>  // b.none
   1fca8:	ldr	x0, [x24, #16]
   1fcac:	cbz	x0, 1fcb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xedc>
   1fcb0:	str	x22, [x0]
   1fcb4:	ldr	w25, [x24, #24]
   1fcb8:	cmp	w25, #0xf
   1fcbc:	b.hi	1fc90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb8>  // b.pmore
   1fcc0:	bl	15e40 <get_platform_phase_base>
   1fcc4:	cmp	x0, #0x0
   1fcc8:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   1fccc:	b.hi	1fc90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb8>  // b.pmore
   1fcd0:	adds	x26, x0, x21
   1fcd4:	b.eq	1fc90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb8>  // b.none
   1fcd8:	sbfiz	x25, x25, #4, #32
   1fcdc:	bl	bbf8 <get_sys_cnt_aicpu()>
   1fce0:	ldr	x1, [x26, x25]
   1fce4:	cmp	x0, x1
   1fce8:	b.cs	1fc90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xeb8>  // b.hs, b.nlast
   1fcec:	ldr	w1, [x24, #8]
   1fcf0:	str	x0, [x26, x25]
   1fcf4:	ldr	x0, [x24], #32
   1fcf8:	add	x0, x0, #0xa0
   1fcfc:	bl	acf0 <reg_store_release(unsigned int volatile*, unsigned int)>
   1fd00:	cmp	x19, x24
   1fd04:	b.ne	1fca8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xed0>  // b.any
   1fd08:	mov	w1, #0x1                   	// #1
   1fd0c:	ldrb	w0, [x29, #335]
   1fd10:	orr	w0, w0, w1
   1fd14:	ldr	w1, [x29, #128]
   1fd18:	strb	w0, [x29, #335]
   1fd1c:	cbz	w1, 20a9c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cc4>
   1fd20:	cbnz	w0, 1eeec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>
   1fd24:	ldr	w1, [x29, #164]
   1fd28:	ldr	w0, [x29, #312]
   1fd2c:	cmp	w0, w1
   1fd30:	b.ne	1eeec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>  // b.any
   1fd34:	ldr	x0, [x20, #8]
   1fd38:	ldr	w1, [x20, #180]
   1fd3c:	ldr	w0, [x0, #12]
   1fd40:	cmp	w1, w0
   1fd44:	b.ls	1eeec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>  // b.plast
   1fd48:	ldr	x1, [x29, #216]
   1fd4c:	ldr	x0, [x1, #16]
   1fd50:	ldr	x3, [x1, #32]
   1fd54:	orr	x3, x0, x3
   1fd58:	mov	x0, x1
   1fd5c:	ldr	x1, [x1, #24]
   1fd60:	ldr	x2, [x0, #40]
   1fd64:	orr	x2, x1, x2
   1fd68:	ldp	x0, x1, [x0, #48]
   1fd6c:	bic	x0, x3, x0
   1fd70:	bic	x1, x2, x1
   1fd74:	orr	x0, x0, x1
   1fd78:	cbnz	x0, 1eeec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>
   1fd7c:	add	x0, x20, #0x140
   1fd80:	ldar	w0, [x0]
   1fd84:	cbnz	w0, 1eeec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>
   1fd88:	ldr	x1, [x29, #120]
   1fd8c:	add	x2, x29, #0x158
   1fd90:	ldr	w3, [x29, #316]
   1fd94:	mov	x0, x20
   1fd98:	bl	1ad50 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1fd9c:	ldr	x0, [x20]
   1fda0:	add	x1, x0, #0x5f, lsl #12
   1fda4:	add	x1, x1, #0xdcc
   1fda8:	ldarb	w1, [x1]
   1fdac:	tst	w1, #0xff
   1fdb0:	b.eq	1ef04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12c>  // b.none
   1fdb4:	ldr	w0, [x29, #336]
   1fdb8:	b	21814 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a3c>
   1fdbc:	nop
   1fdc0:	udiv	w2, w1, w0
   1fdc4:	msub	w0, w2, w0, w1
   1fdc8:	ldr	w1, [x20, #8]
   1fdcc:	mul	w0, w0, w1
   1fdd0:	ldr	w1, [x20, #4]
   1fdd4:	madd	w0, w2, w1, w0
   1fdd8:	add	w0, w0, w3
   1fddc:	b	1f2b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4d8>
   1fde0:	cbnz	w9, 20088 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12b0>
   1fde4:	cbz	w8, 1fed8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1100>
   1fde8:	ldr	x2, [x29, #152]
   1fdec:	mov	x19, #0x0                   	// #0
   1fdf0:	mov	x21, #0x0                   	// #0
   1fdf4:	mov	x15, #0x1                   	// #1
   1fdf8:	ldr	x17, [x2, #4736]
   1fdfc:	ldr	x16, [x2, #4744]
   1fe00:	rbit	x2, x1
   1fe04:	rbit	x3, x0
   1fe08:	clz	x2, x2
   1fe0c:	cmp	x0, #0x0
   1fe10:	clz	x3, x3
   1fe14:	add	w2, w2, #0x40
   1fe18:	csel	w2, w2, w3, eq	// eq = none
   1fe1c:	subs	x3, x0, #0x1
   1fe20:	sub	w6, w2, #0x40
   1fe24:	sbc	x5, x1, xzr
   1fe28:	cmp	w6, #0x0
   1fe2c:	lsl	x2, x15, x2
   1fe30:	lsl	x4, x15, x6
   1fe34:	csel	x4, x4, xzr, ge	// ge = tcont
   1fe38:	fmov	d0, x4
   1fe3c:	csel	x2, xzr, x2, ge	// ge = tcont
   1fe40:	and	x3, x0, x3
   1fe44:	and	x5, x1, x5
   1fe48:	cnt	v1.8b, v0.8b
   1fe4c:	fmov	d0, x2
   1fe50:	and	x6, x2, x17
   1fe54:	and	x7, x4, x16
   1fe58:	mov	x0, x3
   1fe5c:	cnt	v0.8b, v0.8b
   1fe60:	mov	x1, x5
   1fe64:	orr	x6, x6, x7
   1fe68:	cbnz	x6, 1fec8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10f0>
   1fe6c:	ldp	x6, x7, [x27, #48]
   1fe70:	addv	b2, v0.8b
   1fe74:	addv	b3, v1.8b
   1fe78:	and	x7, x7, x4
   1fe7c:	fmov	d0, x7
   1fe80:	and	x6, x6, x2
   1fe84:	cnt	v1.8b, v0.8b
   1fe88:	fmov	d0, x6
   1fe8c:	umov	w7, v2.b[0]
   1fe90:	cnt	v0.8b, v0.8b
   1fe94:	umov	w6, v3.b[0]
   1fe98:	addv	b1, v1.8b
   1fe9c:	addv	b0, v0.8b
   1fea0:	and	x6, x6, #0xff
   1fea4:	add	w7, w6, w7, uxtb
   1fea8:	umov	w11, v1.b[0]
   1feac:	umov	w6, v0.b[0]
   1feb0:	and	x11, x11, #0xff
   1feb4:	add	w6, w11, w6, uxtb
   1feb8:	cmp	w7, w6
   1febc:	b.ne	1fec8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10f0>  // b.any
   1fec0:	orr	x19, x19, x2
   1fec4:	orr	x21, x21, x4
   1fec8:	orr	x3, x3, x5
   1fecc:	cbnz	x3, 1fe00 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1028>
   1fed0:	b	1f420 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   1fed4:	nop
   1fed8:	subs	x2, x0, #0x1
   1fedc:	and	x0, x0, x2
   1fee0:	sbc	x2, x1, xzr
   1fee4:	and	x1, x1, x2
   1fee8:	orr	x2, x0, x1
   1feec:	cbnz	x2, 1fed8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1100>
   1fef0:	ldr	x0, [x23, #16]
   1fef4:	cbz	x0, 1f638 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x860>
   1fef8:	b	1f6a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8d0>
   1fefc:	nop
   1ff00:	mov	x28, x23
   1ff04:	ldr	x27, [x29, #240]
   1ff08:	b	1f638 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x860>
   1ff0c:	nop
   1ff10:	ldrb	w6, [x20, #33]
   1ff14:	mov	w7, w1
   1ff18:	mov	w1, w7
   1ff1c:	cbnz	w6, 1f270 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x498>
   1ff20:	ldr	w1, [x29, #296]
   1ff24:	umaddl	x3, w1, w3, x5
   1ff28:	ldr	w1, [x3, #20]
   1ff2c:	add	w3, w7, w4
   1ff30:	cmp	w7, w1
   1ff34:	sub	w3, w3, w1
   1ff38:	sub	w1, w7, w1
   1ff3c:	csel	w1, w1, w3, cs	// cs = hs, nlast
   1ff40:	b	1f270 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x498>
   1ff44:	nop
   1ff48:	cbnz	w9, 20240 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1468>
   1ff4c:	cbnz	w8, 20860 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a88>
   1ff50:	mov	x1, x19
   1ff54:	mov	x2, x21
   1ff58:	subs	x3, x1, #0x1
   1ff5c:	and	x1, x1, x3
   1ff60:	sbc	x3, x2, xzr
   1ff64:	and	x2, x2, x3
   1ff68:	orr	x3, x1, x2
   1ff6c:	cbnz	x3, 1ff58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1180>
   1ff70:	b	1f500 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   1ff74:	nop
   1ff78:	cbnz	w8, 20520 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1748>
   1ff7c:	mov	x19, #0x0                   	// #0
   1ff80:	mov	x21, #0x0                   	// #0
   1ff84:	mov	x15, #0x1                   	// #1
   1ff88:	rbit	x2, x1
   1ff8c:	rbit	x3, x0
   1ff90:	clz	x2, x2
   1ff94:	cmp	x0, #0x0
   1ff98:	clz	x3, x3
   1ff9c:	add	w2, w2, #0x40
   1ffa0:	csel	w2, w2, w3, eq	// eq = none
   1ffa4:	subs	x4, x0, #0x1
   1ffa8:	sub	w6, w2, #0x3e
   1ffac:	sbc	x5, x1, xzr
   1ffb0:	add	w3, w2, #0x2
   1ffb4:	cmp	w6, #0x0
   1ffb8:	lsl	x11, x15, x6
   1ffbc:	csel	x11, x11, xzr, ge	// ge = tcont
   1ffc0:	fmov	d0, x11
   1ffc4:	and	x4, x0, x4
   1ffc8:	and	x5, x1, x5
   1ffcc:	lsl	x3, x15, x3
   1ffd0:	csel	x3, xzr, x3, ge	// ge = tcont
   1ffd4:	cnt	v1.8b, v0.8b
   1ffd8:	mov	x0, x4
   1ffdc:	mov	x1, x5
   1ffe0:	orr	x6, x3, x11
   1ffe4:	cbz	x6, 20078 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12a0>
   1ffe8:	ldp	x6, x7, [x27, #64]
   1ffec:	fmov	d0, x3
   1fff0:	addv	b1, v1.8b
   1fff4:	and	x6, x6, x3
   1fff8:	and	x7, x7, x11
   1fffc:	cnt	v0.8b, v0.8b
   20000:	orr	x6, x6, x7
   20004:	cbnz	x6, 20078 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12a0>
   20008:	ldp	x6, x7, [x27, #48]
   2000c:	addv	b2, v0.8b
   20010:	and	x11, x7, x11
   20014:	fmov	d0, x11
   20018:	and	x6, x6, x3
   2001c:	umov	w3, v1.b[0]
   20020:	cnt	v1.8b, v0.8b
   20024:	fmov	d0, x6
   20028:	umov	w6, v2.b[0]
   2002c:	cnt	v0.8b, v0.8b
   20030:	and	x3, x3, #0xff
   20034:	addv	b1, v1.8b
   20038:	add	w3, w3, w6, uxtb
   2003c:	addv	b0, v0.8b
   20040:	umov	w7, v1.b[0]
   20044:	umov	w6, v0.b[0]
   20048:	and	x7, x7, #0xff
   2004c:	add	w6, w7, w6, uxtb
   20050:	cmp	w3, w6
   20054:	b.ne	20078 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12a0>  // b.any
   20058:	sub	w6, w2, #0x40
   2005c:	lsl	x2, x15, x2
   20060:	cmp	w6, #0x0
   20064:	lsl	x3, x15, x6
   20068:	csel	x2, xzr, x2, ge	// ge = tcont
   2006c:	csel	x3, x3, xzr, ge	// ge = tcont
   20070:	orr	x19, x19, x2
   20074:	orr	x21, x21, x3
   20078:	orr	x4, x4, x5
   2007c:	cbnz	x4, 1ff88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11b0>
   20080:	b	1f420 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   20084:	nop
   20088:	cbnz	w8, 202e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1510>
   2008c:	mov	x19, #0x0                   	// #0
   20090:	mov	x21, #0x0                   	// #0
   20094:	mov	x15, #0x1                   	// #1
   20098:	rbit	x2, x1
   2009c:	rbit	x3, x0
   200a0:	clz	x2, x2
   200a4:	cmp	x0, #0x0
   200a8:	clz	x3, x3
   200ac:	add	w2, w2, #0x40
   200b0:	csel	w2, w2, w3, eq	// eq = none
   200b4:	subs	x4, x0, #0x1
   200b8:	sub	w6, w2, #0x3f
   200bc:	sbc	x5, x1, xzr
   200c0:	add	w3, w2, #0x1
   200c4:	cmp	w6, #0x0
   200c8:	lsl	x11, x15, x6
   200cc:	csel	x11, x11, xzr, ge	// ge = tcont
   200d0:	fmov	d0, x11
   200d4:	and	x4, x0, x4
   200d8:	and	x5, x1, x5
   200dc:	lsl	x3, x15, x3
   200e0:	csel	x3, xzr, x3, ge	// ge = tcont
   200e4:	cnt	v1.8b, v0.8b
   200e8:	mov	x0, x4
   200ec:	mov	x1, x5
   200f0:	orr	x6, x3, x11
   200f4:	cbz	x6, 20188 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13b0>
   200f8:	ldp	x6, x7, [x27, #64]
   200fc:	fmov	d0, x3
   20100:	addv	b1, v1.8b
   20104:	and	x6, x6, x3
   20108:	and	x7, x7, x11
   2010c:	cnt	v0.8b, v0.8b
   20110:	orr	x6, x6, x7
   20114:	cbnz	x6, 20188 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13b0>
   20118:	ldp	x6, x7, [x27, #48]
   2011c:	addv	b2, v0.8b
   20120:	and	x11, x7, x11
   20124:	fmov	d0, x11
   20128:	and	x6, x6, x3
   2012c:	umov	w3, v1.b[0]
   20130:	cnt	v1.8b, v0.8b
   20134:	fmov	d0, x6
   20138:	umov	w6, v2.b[0]
   2013c:	cnt	v0.8b, v0.8b
   20140:	and	x3, x3, #0xff
   20144:	addv	b1, v1.8b
   20148:	add	w3, w3, w6, uxtb
   2014c:	addv	b0, v0.8b
   20150:	umov	w7, v1.b[0]
   20154:	umov	w6, v0.b[0]
   20158:	and	x7, x7, #0xff
   2015c:	add	w6, w7, w6, uxtb
   20160:	cmp	w3, w6
   20164:	b.ne	20188 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13b0>  // b.any
   20168:	sub	w6, w2, #0x40
   2016c:	lsl	x2, x15, x2
   20170:	cmp	w6, #0x0
   20174:	lsl	x3, x15, x6
   20178:	csel	x2, xzr, x2, ge	// ge = tcont
   2017c:	csel	x3, x3, xzr, ge	// ge = tcont
   20180:	orr	x19, x19, x2
   20184:	orr	x21, x21, x3
   20188:	orr	x4, x4, x5
   2018c:	cbnz	x4, 20098 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12c0>
   20190:	b	1f420 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   20194:	nop
   20198:	cbnz	w8, 207b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19e0>
   2019c:	mov	x6, x19
   201a0:	mov	x14, x21
   201a4:	mov	x7, #0x1                   	// #1
   201a8:	rbit	x2, x14
   201ac:	rbit	x1, x6
   201b0:	clz	x2, x2
   201b4:	cmp	x6, #0x0
   201b8:	clz	x1, x1
   201bc:	add	w2, w2, #0x40
   201c0:	csel	w2, w2, w1, eq	// eq = none
   201c4:	subs	x3, x6, #0x1
   201c8:	sub	w9, w2, #0x3e
   201cc:	add	w1, w2, #0x2
   201d0:	sbc	x5, x14, xzr
   201d4:	cmp	w9, #0x0
   201d8:	sub	w8, w2, #0x40
   201dc:	lsl	x4, x7, x9
   201e0:	lsl	x1, x7, x1
   201e4:	csel	x4, x4, xzr, ge	// ge = tcont
   201e8:	csel	x1, xzr, x1, ge	// ge = tcont
   201ec:	and	x3, x6, x3
   201f0:	cmp	w8, #0x0
   201f4:	and	x5, x14, x5
   201f8:	and	x1, x1, x12
   201fc:	and	x4, x4, x13
   20200:	lsl	x10, x7, x8
   20204:	mov	x6, x3
   20208:	lsl	x2, x7, x2
   2020c:	csel	x10, x10, xzr, ge	// ge = tcont
   20210:	csel	x2, xzr, x2, ge	// ge = tcont
   20214:	mov	x14, x5
   20218:	orr	x1, x1, x4
   2021c:	cbz	x1, 20228 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1450>
   20220:	bic	x19, x19, x2
   20224:	bic	x21, x21, x10
   20228:	orr	x3, x3, x5
   2022c:	cbnz	x3, 201a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13d0>
   20230:	orr	x1, x19, x21
   20234:	cbnz	x1, 1f500 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   20238:	b	1f634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   2023c:	nop
   20240:	cbnz	w8, 2070c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1934>
   20244:	mov	x6, x19
   20248:	mov	x14, x21
   2024c:	mov	x7, #0x1                   	// #1
   20250:	rbit	x2, x14
   20254:	rbit	x1, x6
   20258:	clz	x2, x2
   2025c:	cmp	x6, #0x0
   20260:	clz	x1, x1
   20264:	add	w2, w2, #0x40
   20268:	csel	w2, w2, w1, eq	// eq = none
   2026c:	subs	x3, x6, #0x1
   20270:	sub	w9, w2, #0x3f
   20274:	add	w1, w2, #0x1
   20278:	sbc	x5, x14, xzr
   2027c:	cmp	w9, #0x0
   20280:	sub	w8, w2, #0x40
   20284:	lsl	x4, x7, x9
   20288:	lsl	x1, x7, x1
   2028c:	csel	x4, x4, xzr, ge	// ge = tcont
   20290:	csel	x1, xzr, x1, ge	// ge = tcont
   20294:	and	x3, x6, x3
   20298:	cmp	w8, #0x0
   2029c:	and	x5, x14, x5
   202a0:	and	x1, x1, x12
   202a4:	and	x4, x4, x13
   202a8:	lsl	x10, x7, x8
   202ac:	mov	x6, x3
   202b0:	lsl	x2, x7, x2
   202b4:	csel	x10, x10, xzr, ge	// ge = tcont
   202b8:	csel	x2, xzr, x2, ge	// ge = tcont
   202bc:	mov	x14, x5
   202c0:	orr	x1, x1, x4
   202c4:	cbz	x1, 202d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14f8>
   202c8:	bic	x19, x19, x2
   202cc:	bic	x21, x21, x10
   202d0:	orr	x3, x3, x5
   202d4:	cbnz	x3, 20250 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1478>
   202d8:	orr	x1, x19, x21
   202dc:	cbnz	x1, 1f500 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   202e0:	b	1f634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   202e4:	nop
   202e8:	ldp	x30, x18, [x27, #64]
   202ec:	mov	x19, #0x0                   	// #0
   202f0:	mov	x21, #0x0                   	// #0
   202f4:	mov	x16, #0x1                   	// #1
   202f8:	rbit	x2, x1
   202fc:	rbit	x3, x0
   20300:	clz	x2, x2
   20304:	cmp	x0, #0x0
   20308:	clz	x3, x3
   2030c:	add	w2, w2, #0x40
   20310:	csel	w2, w2, w3, eq	// eq = none
   20314:	subs	x7, x0, #0x1
   20318:	sub	w3, w2, #0x40
   2031c:	sbc	x4, x1, xzr
   20320:	sub	w11, w2, #0x3f
   20324:	cmp	w3, #0x0
   20328:	lsl	x5, x16, x3
   2032c:	csel	x5, x5, xzr, ge	// ge = tcont
   20330:	lsl	x6, x16, x2
   20334:	csel	x6, xzr, x6, ge	// ge = tcont
   20338:	cmp	w11, #0x0
   2033c:	lsl	x3, x16, x11
   20340:	add	w2, w2, #0x1
   20344:	csel	x3, x3, xzr, ge	// ge = tcont
   20348:	orr	x3, x3, x5
   2034c:	fmov	d0, x3
   20350:	lsl	x2, x16, x2
   20354:	csel	x2, xzr, x2, ge	// ge = tcont
   20358:	orr	x2, x2, x6
   2035c:	cnt	v1.8b, v0.8b
   20360:	fmov	d0, x2
   20364:	and	x11, x1, x4
   20368:	and	x7, x0, x7
   2036c:	and	x4, x30, x2
   20370:	and	x14, x18, x3
   20374:	cnt	v0.8b, v0.8b
   20378:	mov	x0, x7
   2037c:	mov	x1, x11
   20380:	orr	x4, x4, x14
   20384:	cbnz	x4, 203e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x160c>
   20388:	ldp	x4, x14, [x27, #48]
   2038c:	addv	b2, v0.8b
   20390:	addv	b3, v1.8b
   20394:	and	x3, x14, x3
   20398:	fmov	d0, x3
   2039c:	and	x2, x4, x2
   203a0:	cnt	v1.8b, v0.8b
   203a4:	fmov	d0, x2
   203a8:	umov	w3, v2.b[0]
   203ac:	cnt	v0.8b, v0.8b
   203b0:	umov	w2, v3.b[0]
   203b4:	addv	b1, v1.8b
   203b8:	addv	b0, v0.8b
   203bc:	and	x2, x2, #0xff
   203c0:	add	w3, w2, w3, uxtb
   203c4:	umov	w4, v1.b[0]
   203c8:	umov	w2, v0.b[0]
   203cc:	and	x4, x4, #0xff
   203d0:	add	w2, w4, w2, uxtb
   203d4:	cmp	w3, w2
   203d8:	b.ne	203e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x160c>  // b.any
   203dc:	orr	x19, x19, x6
   203e0:	orr	x21, x21, x5
   203e4:	orr	x2, x7, x11
   203e8:	cbnz	x2, 202f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1520>
   203ec:	b	1f420 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   203f0:	ldp	x30, x18, [x27, #64]
   203f4:	mov	x19, #0x0                   	// #0
   203f8:	mov	x21, #0x0                   	// #0
   203fc:	mov	x14, #0x1                   	// #1
   20400:	rbit	x2, x1
   20404:	rbit	x3, x0
   20408:	clz	x2, x2
   2040c:	cmp	x0, #0x0
   20410:	clz	x3, x3
   20414:	add	w2, w2, #0x40
   20418:	csel	w2, w2, w3, eq	// eq = none
   2041c:	subs	x11, x0, #0x1
   20420:	sub	w3, w2, #0x40
   20424:	sbc	x5, x1, xzr
   20428:	sub	w15, w2, #0x3e
   2042c:	cmp	w3, #0x0
   20430:	lsl	x6, x14, x3
   20434:	add	w3, w2, #0x2
   20438:	sub	w16, w2, #0x3f
   2043c:	csel	x6, x6, xzr, ge	// ge = tcont
   20440:	lsl	x7, x14, x2
   20444:	csel	x7, xzr, x7, ge	// ge = tcont
   20448:	cmp	w15, #0x0
   2044c:	lsl	x4, x14, x15
   20450:	lsl	x3, x14, x3
   20454:	csel	x4, x4, xzr, ge	// ge = tcont
   20458:	csel	x3, xzr, x3, ge	// ge = tcont
   2045c:	cmp	w16, #0x0
   20460:	add	w2, w2, #0x1
   20464:	lsl	x15, x14, x16
   20468:	csel	x15, x15, xzr, ge	// ge = tcont
   2046c:	and	x11, x0, x11
   20470:	orr	x4, x4, x15
   20474:	lsl	x2, x14, x2
   20478:	orr	x4, x4, x6
   2047c:	csel	x2, xzr, x2, ge	// ge = tcont
   20480:	fmov	d0, x4
   20484:	orr	x2, x3, x2
   20488:	orr	x2, x2, x7
   2048c:	and	x3, x1, x5
   20490:	cnt	v1.8b, v0.8b
   20494:	fmov	d0, x2
   20498:	and	x5, x30, x2
   2049c:	and	x15, x18, x4
   204a0:	cnt	v0.8b, v0.8b
   204a4:	mov	x0, x11
   204a8:	mov	x1, x3
   204ac:	orr	x5, x5, x15
   204b0:	cbnz	x5, 20510 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1738>
   204b4:	ldp	x5, x15, [x27, #48]
   204b8:	addv	b2, v0.8b
   204bc:	addv	b3, v1.8b
   204c0:	and	x4, x15, x4
   204c4:	fmov	d0, x4
   204c8:	and	x2, x5, x2
   204cc:	cnt	v1.8b, v0.8b
   204d0:	fmov	d0, x2
   204d4:	umov	w2, v2.b[0]
   204d8:	cnt	v0.8b, v0.8b
   204dc:	umov	w4, v3.b[0]
   204e0:	addv	b1, v1.8b
   204e4:	addv	b0, v0.8b
   204e8:	and	x4, x4, #0xff
   204ec:	add	w2, w4, w2, uxtb
   204f0:	umov	w5, v1.b[0]
   204f4:	umov	w4, v0.b[0]
   204f8:	and	x5, x5, #0xff
   204fc:	add	w4, w5, w4, uxtb
   20500:	cmp	w4, w2
   20504:	b.ne	20510 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1738>  // b.any
   20508:	orr	x19, x19, x7
   2050c:	orr	x21, x21, x6
   20510:	orr	x11, x11, x3
   20514:	cbnz	x11, 20400 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1628>
   20518:	b	1f420 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   2051c:	nop
   20520:	ldp	x30, x18, [x27, #64]
   20524:	mov	x19, #0x0                   	// #0
   20528:	mov	x21, #0x0                   	// #0
   2052c:	mov	x16, #0x1                   	// #1
   20530:	rbit	x2, x1
   20534:	rbit	x3, x0
   20538:	clz	x2, x2
   2053c:	cmp	x0, #0x0
   20540:	clz	x3, x3
   20544:	add	w2, w2, #0x40
   20548:	csel	w2, w2, w3, eq	// eq = none
   2054c:	subs	x7, x0, #0x1
   20550:	sub	w3, w2, #0x40
   20554:	sbc	x4, x1, xzr
   20558:	sub	w11, w2, #0x3e
   2055c:	cmp	w3, #0x0
   20560:	lsl	x5, x16, x3
   20564:	csel	x5, x5, xzr, ge	// ge = tcont
   20568:	lsl	x6, x16, x2
   2056c:	csel	x6, xzr, x6, ge	// ge = tcont
   20570:	cmp	w11, #0x0
   20574:	lsl	x3, x16, x11
   20578:	add	w2, w2, #0x2
   2057c:	csel	x3, x3, xzr, ge	// ge = tcont
   20580:	orr	x3, x3, x5
   20584:	fmov	d0, x3
   20588:	lsl	x2, x16, x2
   2058c:	csel	x2, xzr, x2, ge	// ge = tcont
   20590:	orr	x2, x2, x6
   20594:	cnt	v1.8b, v0.8b
   20598:	fmov	d0, x2
   2059c:	and	x11, x1, x4
   205a0:	and	x7, x0, x7
   205a4:	and	x4, x30, x2
   205a8:	and	x14, x18, x3
   205ac:	cnt	v0.8b, v0.8b
   205b0:	mov	x0, x7
   205b4:	mov	x1, x11
   205b8:	orr	x4, x4, x14
   205bc:	cbnz	x4, 2061c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1844>
   205c0:	ldp	x4, x14, [x27, #48]
   205c4:	addv	b2, v0.8b
   205c8:	addv	b3, v1.8b
   205cc:	and	x3, x14, x3
   205d0:	fmov	d0, x3
   205d4:	and	x2, x4, x2
   205d8:	cnt	v1.8b, v0.8b
   205dc:	fmov	d0, x2
   205e0:	umov	w3, v2.b[0]
   205e4:	cnt	v0.8b, v0.8b
   205e8:	umov	w2, v3.b[0]
   205ec:	addv	b1, v1.8b
   205f0:	addv	b0, v0.8b
   205f4:	and	x2, x2, #0xff
   205f8:	add	w3, w2, w3, uxtb
   205fc:	umov	w4, v1.b[0]
   20600:	umov	w2, v0.b[0]
   20604:	and	x4, x4, #0xff
   20608:	add	w2, w4, w2, uxtb
   2060c:	cmp	w3, w2
   20610:	b.ne	2061c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1844>  // b.any
   20614:	orr	x19, x19, x6
   20618:	orr	x21, x21, x5
   2061c:	orr	x2, x7, x11
   20620:	cbnz	x2, 20530 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1758>
   20624:	b	1f420 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x648>
   20628:	udiv	w2, w0, w1
   2062c:	ldp	w5, w6, [x26, #4]
   20630:	msub	w0, w2, w1, w0
   20634:	mul	w0, w0, w6
   20638:	madd	w0, w2, w5, w0
   2063c:	add	w1, w0, w4
   20640:	b	1f8a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xacc>
   20644:	nop
   20648:	ldr	x1, [x23, #16]
   2064c:	str	wzr, [x23, #12]
   20650:	sub	x0, x1, #0x1
   20654:	and	x0, x0, x1
   20658:	str	x0, [x23, #16]
   2065c:	b	1f940 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xb68>
   20660:	ldr	x2, [x29, #256]
   20664:	mov	w1, #0x18                  	// #24
   20668:	ldr	x3, [x29, #280]
   2066c:	mov	x23, x22
   20670:	mov	x27, x25
   20674:	ldr	w0, [x2]
   20678:	umaddl	x0, w0, w1, x3
   2067c:	ldr	w0, [x0, #8]
   20680:	str	w0, [x2]
   20684:	cmn	w0, #0x1
   20688:	b.ne	20690 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x18b8>  // b.any
   2068c:	str	w0, [x2, #4]
   20690:	ldr	x1, [x29, #248]
   20694:	ldr	w0, [x1, #2128]
   20698:	add	w0, w0, #0x1
   2069c:	str	w0, [x1, #2128]
   206a0:	ldr	x0, [x29, #272]
   206a4:	ldr	x1, [x29, #272]
   206a8:	str	x1, [x29, #256]
   206ac:	ldr	w0, [x0]
   206b0:	cmn	w0, #0x1
   206b4:	b.ne	1f808 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa30>  // b.any
   206b8:	ldr	w0, [x1, #24]
   206bc:	cmn	w0, #0x1
   206c0:	b.eq	21918 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b40>  // b.none
   206c4:	ldr	x1, [x29, #176]
   206c8:	str	x1, [x29, #256]
   206cc:	ldr	w0, [x1]
   206d0:	b	1f808 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa30>
   206d4:	nop
   206d8:	ldrb	w6, [x26, #33]
   206dc:	mov	w4, w4
   206e0:	mov	w0, w4
   206e4:	cbnz	w6, 1f85c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa84>
   206e8:	ldr	w0, [x29, #288]
   206ec:	umaddl	x1, w0, w1, x3
   206f0:	ldr	w0, [x1, #20]
   206f4:	add	w1, w4, w2
   206f8:	cmp	w4, w0
   206fc:	sub	w1, w1, w0
   20700:	sub	w0, w4, w0
   20704:	csel	w0, w0, w1, cs	// cs = hs, nlast
   20708:	b	1f85c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa84>
   2070c:	mov	x4, x19
   20710:	mov	x7, x21
   20714:	mov	x6, #0x1                   	// #1
   20718:	rbit	x1, x7
   2071c:	rbit	x2, x4
   20720:	clz	x1, x1
   20724:	cmp	x4, #0x0
   20728:	clz	x2, x2
   2072c:	add	w1, w1, #0x40
   20730:	csel	w1, w1, w2, eq	// eq = none
   20734:	subs	x3, x4, #0x1
   20738:	sub	w2, w1, #0x40
   2073c:	sbc	x5, x7, xzr
   20740:	sub	w10, w1, #0x3f
   20744:	cmp	w2, #0x0
   20748:	lsl	x9, x6, x1
   2074c:	add	w1, w1, #0x1
   20750:	lsl	x8, x6, x2
   20754:	csel	x9, xzr, x9, ge	// ge = tcont
   20758:	csel	x8, x8, xzr, ge	// ge = tcont
   2075c:	cmp	w10, #0x0
   20760:	lsl	x2, x6, x10
   20764:	csel	x2, x2, xzr, ge	// ge = tcont
   20768:	lsl	x1, x6, x1
   2076c:	csel	x1, xzr, x1, ge	// ge = tcont
   20770:	orr	x1, x1, x9
   20774:	orr	x2, x2, x8
   20778:	and	x3, x4, x3
   2077c:	and	x5, x7, x5
   20780:	and	x1, x1, x12
   20784:	and	x2, x2, x13
   20788:	mov	x4, x3
   2078c:	mov	x7, x5
   20790:	orr	x1, x1, x2
   20794:	cbz	x1, 207a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19c8>
   20798:	bic	x19, x19, x9
   2079c:	bic	x21, x21, x8
   207a0:	orr	x3, x3, x5
   207a4:	cbnz	x3, 20718 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1940>
   207a8:	orr	x1, x19, x21
   207ac:	cbnz	x1, 1f500 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   207b0:	b	1f634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   207b4:	nop
   207b8:	mov	x4, x19
   207bc:	mov	x7, x21
   207c0:	mov	x6, #0x1                   	// #1
   207c4:	rbit	x1, x7
   207c8:	rbit	x2, x4
   207cc:	clz	x1, x1
   207d0:	cmp	x4, #0x0
   207d4:	clz	x2, x2
   207d8:	add	w1, w1, #0x40
   207dc:	csel	w1, w1, w2, eq	// eq = none
   207e0:	subs	x3, x4, #0x1
   207e4:	sub	w2, w1, #0x40
   207e8:	sbc	x5, x7, xzr
   207ec:	sub	w10, w1, #0x3e
   207f0:	cmp	w2, #0x0
   207f4:	lsl	x9, x6, x1
   207f8:	add	w1, w1, #0x2
   207fc:	lsl	x8, x6, x2
   20800:	csel	x9, xzr, x9, ge	// ge = tcont
   20804:	csel	x8, x8, xzr, ge	// ge = tcont
   20808:	cmp	w10, #0x0
   2080c:	lsl	x2, x6, x10
   20810:	csel	x2, x2, xzr, ge	// ge = tcont
   20814:	lsl	x1, x6, x1
   20818:	csel	x1, xzr, x1, ge	// ge = tcont
   2081c:	orr	x1, x1, x9
   20820:	orr	x2, x2, x8
   20824:	and	x3, x4, x3
   20828:	and	x5, x7, x5
   2082c:	and	x1, x1, x12
   20830:	and	x2, x2, x13
   20834:	mov	x4, x3
   20838:	mov	x7, x5
   2083c:	orr	x1, x1, x2
   20840:	cbz	x1, 2084c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a74>
   20844:	bic	x19, x19, x9
   20848:	bic	x21, x21, x8
   2084c:	orr	x3, x3, x5
   20850:	cbnz	x3, 207c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19ec>
   20854:	orr	x1, x19, x21
   20858:	cbnz	x1, 1f500 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   2085c:	b	1f634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   20860:	mov	x3, x19
   20864:	mov	x5, x21
   20868:	mov	x6, #0x1                   	// #1
   2086c:	rbit	x1, x5
   20870:	rbit	x2, x3
   20874:	clz	x1, x1
   20878:	cmp	x3, #0x0
   2087c:	clz	x2, x2
   20880:	add	w1, w1, #0x40
   20884:	csel	w1, w1, w2, eq	// eq = none
   20888:	subs	x2, x3, #0x1
   2088c:	sub	w8, w1, #0x40
   20890:	sbc	x4, x5, xzr
   20894:	cmp	w8, #0x0
   20898:	lsl	x1, x6, x1
   2089c:	lsl	x7, x6, x8
   208a0:	csel	x1, xzr, x1, ge	// ge = tcont
   208a4:	csel	x7, x7, xzr, ge	// ge = tcont
   208a8:	and	x2, x3, x2
   208ac:	and	x4, x5, x4
   208b0:	and	x8, x1, x12
   208b4:	and	x9, x7, x13
   208b8:	mov	x3, x2
   208bc:	mov	x5, x4
   208c0:	orr	x8, x8, x9
   208c4:	cbz	x8, 208d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1af8>
   208c8:	bic	x19, x19, x1
   208cc:	bic	x21, x21, x7
   208d0:	orr	x2, x2, x4
   208d4:	cbnz	x2, 2086c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a94>
   208d8:	orr	x1, x19, x21
   208dc:	cbnz	x1, 1f500 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   208e0:	b	1f634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   208e4:	nop
   208e8:	mov	x7, x19
   208ec:	mov	x17, x21
   208f0:	mov	x14, #0x1                   	// #1
   208f4:	rbit	x1, x17
   208f8:	rbit	x2, x7
   208fc:	clz	x1, x1
   20900:	cmp	x7, #0x0
   20904:	clz	x2, x2
   20908:	add	w1, w1, #0x40
   2090c:	csel	w1, w1, w2, eq	// eq = none
   20910:	subs	x8, x7, #0x1
   20914:	sub	w2, w1, #0x40
   20918:	sub	w9, w1, #0x3e
   2091c:	sbc	x6, x17, xzr
   20920:	cmp	w2, #0x0
   20924:	lsl	x4, x14, x2
   20928:	add	w2, w1, #0x2
   2092c:	sub	w10, w1, #0x3f
   20930:	csel	x4, x4, xzr, ge	// ge = tcont
   20934:	lsl	x5, x14, x1
   20938:	add	w1, w1, #0x1
   2093c:	csel	x5, xzr, x5, ge	// ge = tcont
   20940:	cmp	w9, #0x0
   20944:	lsl	x3, x14, x9
   20948:	csel	x3, x3, xzr, ge	// ge = tcont
   2094c:	lsl	x2, x14, x2
   20950:	csel	x2, xzr, x2, ge	// ge = tcont
   20954:	cmp	w10, #0x0
   20958:	lsl	x9, x14, x10
   2095c:	lsl	x1, x14, x1
   20960:	csel	x9, x9, xzr, ge	// ge = tcont
   20964:	csel	x1, xzr, x1, ge	// ge = tcont
   20968:	and	x6, x17, x6
   2096c:	orr	x1, x2, x1
   20970:	orr	x2, x3, x9
   20974:	orr	x1, x1, x5
   20978:	orr	x2, x2, x4
   2097c:	and	x3, x7, x8
   20980:	and	x1, x1, x12
   20984:	and	x2, x2, x13
   20988:	mov	x7, x3
   2098c:	mov	x17, x6
   20990:	orr	x1, x1, x2
   20994:	cbz	x1, 209a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1bc8>
   20998:	bic	x19, x19, x5
   2099c:	bic	x21, x21, x4
   209a0:	orr	x3, x3, x6
   209a4:	cbnz	x3, 208f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b1c>
   209a8:	orr	x1, x19, x21
   209ac:	cbnz	x1, 1f500 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x728>
   209b0:	b	1f634 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x85c>
   209b4:	nop
   209b8:	udiv	w2, w0, w1
   209bc:	ldp	w5, w6, [x26, #4]
   209c0:	msub	w0, w2, w1, w0
   209c4:	mul	w0, w0, w6
   209c8:	madd	w0, w2, w5, w0
   209cc:	add	w1, w0, w4
   209d0:	b	1fb60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd88>
   209d4:	nop
   209d8:	ldr	x1, [x23, #16]
   209dc:	str	wzr, [x23, #12]
   209e0:	sub	x0, x1, #0x1
   209e4:	and	x0, x0, x1
   209e8:	str	x0, [x23, #16]
   209ec:	b	1fbfc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe24>
   209f0:	ldr	x2, [x29, #256]
   209f4:	mov	w1, #0x18                  	// #24
   209f8:	ldr	x3, [x29, #280]
   209fc:	mov	x23, x22
   20a00:	mov	x24, x25
   20a04:	ldr	w0, [x2]
   20a08:	umaddl	x0, w0, w1, x3
   20a0c:	ldr	w0, [x0, #8]
   20a10:	str	w0, [x2]
   20a14:	cmn	w0, #0x1
   20a18:	b.ne	20a20 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1c48>  // b.any
   20a1c:	str	w0, [x2, #4]
   20a20:	ldr	x1, [x29, #248]
   20a24:	ldr	w0, [x1, #2128]
   20a28:	add	w0, w0, #0x1
   20a2c:	str	w0, [x1, #2128]
   20a30:	ldr	x0, [x29, #272]
   20a34:	ldr	w0, [x0, #8]
   20a38:	cmn	w0, #0x1
   20a3c:	ldr	x0, [x29, #224]
   20a40:	str	x0, [x29, #256]
   20a44:	b.ne	1fac0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xce8>  // b.any
   20a48:	ldr	x0, [x29, #272]
   20a4c:	ldr	w0, [x0, #32]
   20a50:	cmn	w0, #0x1
   20a54:	b.eq	21910 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b38>  // b.none
   20a58:	ldr	x0, [x29, #184]
   20a5c:	str	x0, [x29, #256]
   20a60:	b	1fac0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xce8>
   20a64:	nop
   20a68:	ldrb	w6, [x26, #33]
   20a6c:	mov	w4, w4
   20a70:	mov	w0, w4
   20a74:	cbnz	w6, 1fb18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd40>
   20a78:	ldr	w0, [x29, #288]
   20a7c:	umaddl	x1, w0, w1, x3
   20a80:	ldr	w0, [x1, #20]
   20a84:	add	w1, w4, w2
   20a88:	cmp	w4, w0
   20a8c:	sub	w1, w1, w0
   20a90:	sub	w0, w4, w0
   20a94:	csel	w0, w0, w1, cs	// cs = hs, nlast
   20a98:	b	1fb18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd40>
   20a9c:	ldr	x0, [x29, #272]
   20aa0:	ldr	w0, [x0, #24]
   20aa4:	cmn	w0, #0x1
   20aa8:	b.eq	21950 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b78>  // b.none
   20aac:	ldr	x0, [x29, #272]
   20ab0:	ldr	w0, [x0]
   20ab4:	ldr	x4, [x29, #216]
   20ab8:	ldp	x5, x3, [x4, #16]
   20abc:	ldp	x2, x1, [x4, #64]
   20ac0:	ldr	x27, [x4, #48]
   20ac4:	ldr	x4, [x4, #56]
   20ac8:	and	x1, x1, x3
   20acc:	and	x2, x2, x5
   20ad0:	orr	x4, x4, x1
   20ad4:	ldr	x1, [x29, #384]
   20ad8:	orr	x27, x27, x2
   20adc:	bic	x1, x5, x1
   20ae0:	bic	x27, x1, x27
   20ae4:	ldr	x1, [x29, #392]
   20ae8:	bic	x1, x3, x1
   20aec:	bic	x24, x1, x4
   20af0:	orr	x1, x27, x24
   20af4:	cbz	x1, 21840 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a68>
   20af8:	mov	x1, x24
   20afc:	mov	x24, x27
   20b00:	mov	x27, x1
   20b04:	ldr	x1, [x29, #272]
   20b08:	str	x1, [x29, #256]
   20b0c:	mov	w21, #0x0                   	// #0
   20b10:	ldr	x23, [x29, #144]
   20b14:	cmn	w0, #0x1
   20b18:	b.eq	210c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x22f0>  // b.none
   20b1c:	mov	w1, #0x18                  	// #24
   20b20:	ldr	x3, [x29, #280]
   20b24:	ldr	x2, [x20, #8]
   20b28:	mov	w9, #0x2c                  	// #44
   20b2c:	umull	x0, w0, w1
   20b30:	ldr	x6, [x20, #32]
   20b34:	ldr	w4, [x29, #316]
   20b38:	add	x28, x3, x0
   20b3c:	str	w4, [x29, #296]
   20b40:	mov	w19, w4
   20b44:	ldr	w2, [x2, #12]
   20b48:	ldr	w0, [x3, x0]
   20b4c:	str	w0, [x29, #288]
   20b50:	ldr	x3, [x20, #64]
   20b54:	ldr	w0, [x28, #4]
   20b58:	umaddl	x26, w0, w9, x6
   20b5c:	cbz	x3, 20b6c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d94>
   20b60:	ldr	w6, [x26, #28]
   20b64:	cmp	w6, #0x1
   20b68:	b.eq	210e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x230c>  // b.none
   20b6c:	madd	w0, w0, w2, w19
   20b70:	ldr	x19, [x20, #56]
   20b74:	mov	x22, x23
   20b78:	mov	x25, x27
   20b7c:	mov	x23, x28
   20b80:	add	x19, x19, x0, lsl #4
   20b84:	ldr	x0, [x28, #16]
   20b88:	cbz	x0, 21070 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2298>
   20b8c:	ldr	w1, [x26, #12]
   20b90:	rbit	x0, x0
   20b94:	ldr	x2, [x29, #288]
   20b98:	clz	x0, x0
   20b9c:	ldr	w4, [x26]
   20ba0:	bfxil	x22, x2, #0, #32
   20ba4:	add	w2, w4, w0
   20ba8:	cbnz	w1, 21038 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2260>
   20bac:	ldr	x0, [x20, #48]
   20bb0:	ldr	w1, [x0, x2, lsl #2]
   20bb4:	bfi	x22, x1, #32, #32
   20bb8:	mov	x0, x20
   20bbc:	mov	x1, x22
   20bc0:	bl	1aca0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   20bc4:	rbit	x2, x25
   20bc8:	rbit	x1, x24
   20bcc:	clz	x2, x2
   20bd0:	cmp	x24, #0x0
   20bd4:	clz	x1, x1
   20bd8:	add	w2, w2, #0x40
   20bdc:	csel	w2, w2, w1, eq	// eq = none
   20be0:	ldr	w6, [x19, #8]
   20be4:	ldr	w1, [x23, #12]
   20be8:	subs	x28, x24, #0x1
   20bec:	ldr	x10, [x20]
   20bf0:	mov	x3, x0
   20bf4:	add	w6, w6, w1
   20bf8:	ldr	w1, [x29, #296]
   20bfc:	ldr	x0, [x29, #304]
   20c00:	sbfiz	x7, x21, #5, #32
   20c04:	strb	wzr, [sp]
   20c08:	sbc	x27, x25, xzr
   20c0c:	add	x7, x0, x7
   20c10:	mov	w5, #0x1                   	// #1
   20c14:	mov	w4, #0x0                   	// #0
   20c18:	mov	x0, x10
   20c1c:	bl	2aa60 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   20c20:	and	x28, x24, x28
   20c24:	ldr	w1, [x23, #12]
   20c28:	and	x27, x25, x27
   20c2c:	ldr	w2, [x19, #12]
   20c30:	mov	x24, x28
   20c34:	add	w1, w1, #0x1
   20c38:	str	w1, [x23, #12]
   20c3c:	mov	x25, x27
   20c40:	add	w21, w21, w0
   20c44:	cmp	w1, w2
   20c48:	b.eq	21058 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2280>  // b.none
   20c4c:	ldr	x0, [x23, #16]
   20c50:	orr	x28, x28, x27
   20c54:	cbnz	x28, 20b88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1db0>
   20c58:	str	x22, [x29, #144]
   20c5c:	cbnz	x0, 20c94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ebc>
   20c60:	ldr	x2, [x29, #256]
   20c64:	mov	w1, #0x18                  	// #24
   20c68:	ldr	x3, [x29, #280]
   20c6c:	ldr	w0, [x2]
   20c70:	umaddl	x0, w0, w1, x3
   20c74:	ldr	w0, [x0, #8]
   20c78:	str	w0, [x2]
   20c7c:	cmn	w0, #0x1
   20c80:	b.eq	221dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3404>  // b.none
   20c84:	ldr	x1, [x29, #248]
   20c88:	ldr	w0, [x1, #2128]
   20c8c:	add	w0, w0, #0x1
   20c90:	str	w0, [x1, #2128]
   20c94:	cbz	w21, 21840 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a68>
   20c98:	dsb	st
   20c9c:	ldr	x24, [x29, #360]
   20ca0:	mov	x22, #0x0                   	// #0
   20ca4:	ldr	x0, [x24, #16]
   20ca8:	cbz	x0, 20cb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1edc>
   20cac:	bl	bbf8 <get_sys_cnt_aicpu()>
   20cb0:	mov	x22, x0
   20cb4:	cmp	w21, #0x0
   20cb8:	b.le	20d5c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f84>
   20cbc:	ldr	x0, [x29, #376]
   20cc0:	sub	w21, w21, #0x1
   20cc4:	add	x19, x24, #0x20
   20cc8:	ldr	w27, [x0]
   20ccc:	mov	w0, #0x20                  	// #32
   20cd0:	umaddl	x19, w21, w0, x19
   20cd4:	mov	x21, #0x3e0                 	// #992
   20cd8:	lsl	w0, w27, #4
   20cdc:	add	x21, x21, w0, sxtw #4
   20ce0:	b	20cfc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f24>
   20ce4:	ldr	w1, [x24, #8]
   20ce8:	ldr	x0, [x24], #32
   20cec:	add	x0, x0, #0xa0
   20cf0:	bl	acf0 <reg_store_release(unsigned int volatile*, unsigned int)>
   20cf4:	cmp	x19, x24
   20cf8:	b.eq	20d5c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f84>  // b.none
   20cfc:	ldr	x0, [x24, #16]
   20d00:	cbz	x0, 20d08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f30>
   20d04:	str	x22, [x0]
   20d08:	ldr	w25, [x24, #24]
   20d0c:	cmp	w25, #0xf
   20d10:	b.hi	20ce4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f0c>  // b.pmore
   20d14:	bl	15e40 <get_platform_phase_base>
   20d18:	cmp	x0, #0x0
   20d1c:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   20d20:	b.hi	20ce4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f0c>  // b.pmore
   20d24:	adds	x26, x0, x21
   20d28:	b.eq	20ce4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f0c>  // b.none
   20d2c:	sbfiz	x25, x25, #4, #32
   20d30:	bl	bbf8 <get_sys_cnt_aicpu()>
   20d34:	ldr	x1, [x26, x25]
   20d38:	cmp	x0, x1
   20d3c:	b.cs	20ce4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f0c>  // b.hs, b.nlast
   20d40:	ldr	w1, [x24, #8]
   20d44:	str	x0, [x26, x25]
   20d48:	ldr	x0, [x24], #32
   20d4c:	add	x0, x0, #0xa0
   20d50:	bl	acf0 <reg_store_release(unsigned int volatile*, unsigned int)>
   20d54:	cmp	x19, x24
   20d58:	b.ne	20cfc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f24>  // b.any
   20d5c:	mov	w1, #0x1                   	// #1
   20d60:	ldrb	w0, [x29, #335]
   20d64:	orr	w1, w1, w0
   20d68:	ldr	x0, [x29, #272]
   20d6c:	strb	w1, [x29, #335]
   20d70:	ldr	w0, [x0, #32]
   20d74:	cmn	w0, #0x1
   20d78:	b.eq	21860 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a88>  // b.none
   20d7c:	ldr	x0, [x29, #272]
   20d80:	ldr	w0, [x0, #8]
   20d84:	ldr	x5, [x29, #216]
   20d88:	ldr	x2, [x29, #384]
   20d8c:	ldp	x27, x4, [x5, #48]
   20d90:	ldr	x1, [x5, #64]
   20d94:	ldr	x3, [x5, #32]
   20d98:	orr	x27, x27, x1
   20d9c:	ldr	x1, [x5, #72]
   20da0:	bic	x2, x3, x2
   20da4:	bic	x27, x2, x27
   20da8:	orr	x4, x4, x1
   20dac:	ldr	x2, [x5, #40]
   20db0:	ldr	x1, [x29, #392]
   20db4:	bic	x1, x2, x1
   20db8:	bic	x24, x1, x4
   20dbc:	orr	x1, x27, x24
   20dc0:	cbz	x1, 21838 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a60>
   20dc4:	cmn	w0, #0x1
   20dc8:	ldr	x0, [x29, #224]
   20dcc:	str	x0, [x29, #256]
   20dd0:	mov	w21, #0x0                   	// #0
   20dd4:	ldr	x23, [x29, #136]
   20dd8:	b.eq	217a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29d0>  // b.none
   20ddc:	ldr	w0, [x0]
   20de0:	mov	w1, #0x18                  	// #24
   20de4:	ldr	x3, [x29, #280]
   20de8:	mov	w9, #0x2c                  	// #44
   20dec:	ldr	x2, [x20, #8]
   20df0:	ldr	x6, [x20, #32]
   20df4:	umull	x0, w0, w1
   20df8:	ldr	w4, [x29, #316]
   20dfc:	str	w4, [x29, #296]
   20e00:	add	x28, x3, x0
   20e04:	mov	w19, w4
   20e08:	ldr	w2, [x2, #12]
   20e0c:	ldr	w0, [x3, x0]
   20e10:	str	w0, [x29, #288]
   20e14:	ldr	x3, [x20, #64]
   20e18:	ldr	w0, [x28, #4]
   20e1c:	umaddl	x26, w0, w9, x6
   20e20:	cbz	x3, 20e30 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2058>
   20e24:	ldr	w6, [x26, #28]
   20e28:	cmp	w6, #0x1
   20e2c:	b.eq	217c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29ec>  // b.none
   20e30:	madd	w0, w0, w2, w19
   20e34:	ldr	x19, [x20, #56]
   20e38:	mov	x22, x23
   20e3c:	mov	x25, x24
   20e40:	mov	x23, x28
   20e44:	add	x19, x19, x0, lsl #4
   20e48:	ldr	x0, [x28, #16]
   20e4c:	cbz	x0, 21750 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2978>
   20e50:	ldr	w1, [x26, #12]
   20e54:	rbit	x0, x0
   20e58:	ldr	x2, [x29, #288]
   20e5c:	clz	x0, x0
   20e60:	ldr	w4, [x26]
   20e64:	bfxil	x22, x2, #0, #32
   20e68:	add	w2, w4, w0
   20e6c:	cbnz	w1, 21718 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2940>
   20e70:	ldr	x0, [x20, #48]
   20e74:	ldr	w1, [x0, x2, lsl #2]
   20e78:	bfi	x22, x1, #32, #32
   20e7c:	mov	x0, x20
   20e80:	mov	x1, x22
   20e84:	bl	1aca0 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   20e88:	rbit	x2, x25
   20e8c:	rbit	x1, x27
   20e90:	clz	x2, x2
   20e94:	cmp	x27, #0x0
   20e98:	clz	x1, x1
   20e9c:	add	w2, w2, #0x40
   20ea0:	csel	w2, w2, w1, eq	// eq = none
   20ea4:	ldr	w6, [x19, #8]
   20ea8:	ldr	w1, [x23, #12]
   20eac:	subs	x28, x27, #0x1
   20eb0:	ldr	x10, [x20]
   20eb4:	mov	x3, x0
   20eb8:	add	w6, w6, w1
   20ebc:	ldr	w1, [x29, #296]
   20ec0:	ldr	x0, [x29, #304]
   20ec4:	sbfiz	x7, x21, #5, #32
   20ec8:	strb	wzr, [sp]
   20ecc:	sbc	x24, x25, xzr
   20ed0:	mov	w5, #0x1                   	// #1
   20ed4:	add	x7, x0, x7
   20ed8:	mov	w4, w5
   20edc:	mov	x0, x10
   20ee0:	bl	2aa60 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   20ee4:	and	x28, x27, x28
   20ee8:	ldr	w1, [x23, #12]
   20eec:	and	x24, x25, x24
   20ef0:	ldr	w2, [x19, #12]
   20ef4:	mov	x27, x28
   20ef8:	add	w1, w1, #0x1
   20efc:	str	w1, [x23, #12]
   20f00:	mov	x25, x24
   20f04:	add	w21, w21, w0
   20f08:	cmp	w1, w2
   20f0c:	b.eq	21738 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2960>  // b.none
   20f10:	ldr	x0, [x23, #16]
   20f14:	orr	x28, x28, x24
   20f18:	cbnz	x28, 20e4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2074>
   20f1c:	str	x22, [x29, #136]
   20f20:	cbnz	x0, 20f58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2180>
   20f24:	ldr	x2, [x29, #256]
   20f28:	mov	w1, #0x18                  	// #24
   20f2c:	ldr	x3, [x29, #280]
   20f30:	ldr	w0, [x2]
   20f34:	umaddl	x0, w0, w1, x3
   20f38:	ldr	w0, [x0, #8]
   20f3c:	str	w0, [x2]
   20f40:	cmn	w0, #0x1
   20f44:	b.eq	221c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x33ec>  // b.none
   20f48:	ldr	x1, [x29, #248]
   20f4c:	ldr	w0, [x1, #2128]
   20f50:	add	w0, w0, #0x1
   20f54:	str	w0, [x1, #2128]
   20f58:	cbz	w21, 21838 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a60>
   20f5c:	dsb	st
   20f60:	ldr	x24, [x29, #360]
   20f64:	mov	x22, #0x0                   	// #0
   20f68:	ldr	x0, [x24, #16]
   20f6c:	cbz	x0, 20f78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21a0>
   20f70:	bl	bbf8 <get_sys_cnt_aicpu()>
   20f74:	mov	x22, x0
   20f78:	cmp	w21, #0x0
   20f7c:	b.le	21020 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2248>
   20f80:	ldr	x0, [x29, #376]
   20f84:	sub	w21, w21, #0x1
   20f88:	add	x19, x24, #0x20
   20f8c:	ldr	w27, [x0]
   20f90:	mov	w0, #0x20                  	// #32
   20f94:	umaddl	x19, w21, w0, x19
   20f98:	mov	x21, #0x3e0                 	// #992
   20f9c:	lsl	w0, w27, #4
   20fa0:	add	x21, x21, w0, sxtw #4
   20fa4:	b	20fc0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21e8>
   20fa8:	ldr	w1, [x24, #8]
   20fac:	ldr	x0, [x24], #32
   20fb0:	add	x0, x0, #0xa0
   20fb4:	bl	acf0 <reg_store_release(unsigned int volatile*, unsigned int)>
   20fb8:	cmp	x24, x19
   20fbc:	b.eq	21020 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2248>  // b.none
   20fc0:	ldr	x0, [x24, #16]
   20fc4:	cbz	x0, 20fcc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21f4>
   20fc8:	str	x22, [x0]
   20fcc:	ldr	w25, [x24, #24]
   20fd0:	cmp	w25, #0xf
   20fd4:	b.hi	20fa8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21d0>  // b.pmore
   20fd8:	bl	15e40 <get_platform_phase_base>
   20fdc:	cmp	x0, #0x0
   20fe0:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   20fe4:	b.hi	20fa8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21d0>  // b.pmore
   20fe8:	adds	x26, x0, x21
   20fec:	b.eq	20fa8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21d0>  // b.none
   20ff0:	sbfiz	x25, x25, #4, #32
   20ff4:	bl	bbf8 <get_sys_cnt_aicpu()>
   20ff8:	ldr	x1, [x26, x25]
   20ffc:	cmp	x0, x1
   21000:	b.cs	20fa8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21d0>  // b.hs, b.nlast
   21004:	ldr	w1, [x24, #8]
   21008:	str	x0, [x26, x25]
   2100c:	ldr	x0, [x24], #32
   21010:	add	x0, x0, #0xa0
   21014:	bl	acf0 <reg_store_release(unsigned int volatile*, unsigned int)>
   21018:	cmp	x24, x19
   2101c:	b.ne	20fc0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x21e8>  // b.any
   21020:	mov	w1, #0x1                   	// #1
   21024:	ldrb	w0, [x29, #335]
   21028:	orr	w0, w0, w1
   2102c:	strb	w0, [x29, #335]
   21030:	b	1fd20 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf48>
   21034:	nop
   21038:	udiv	w2, w0, w1
   2103c:	ldp	w5, w6, [x26, #4]
   21040:	msub	w0, w2, w1, w0
   21044:	mul	w0, w0, w6
   21048:	madd	w0, w2, w5, w0
   2104c:	add	w1, w0, w4
   21050:	b	20bb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ddc>
   21054:	nop
   21058:	ldr	x1, [x23, #16]
   2105c:	str	wzr, [x23, #12]
   21060:	sub	x0, x1, #0x1
   21064:	and	x0, x0, x1
   21068:	str	x0, [x23, #16]
   2106c:	b	20c50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e78>
   21070:	ldr	x2, [x29, #256]
   21074:	mov	w1, #0x18                  	// #24
   21078:	ldr	x3, [x29, #280]
   2107c:	mov	x23, x22
   21080:	mov	x27, x25
   21084:	ldr	w0, [x2]
   21088:	umaddl	x0, w0, w1, x3
   2108c:	ldr	w0, [x0, #8]
   21090:	str	w0, [x2]
   21094:	cmn	w0, #0x1
   21098:	b.ne	210a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x22c8>  // b.any
   2109c:	str	w0, [x2, #4]
   210a0:	ldr	x1, [x29, #248]
   210a4:	ldr	w0, [x1, #2128]
   210a8:	add	w0, w0, #0x1
   210ac:	str	w0, [x1, #2128]
   210b0:	ldr	x0, [x29, #272]
   210b4:	ldr	x1, [x29, #272]
   210b8:	str	x1, [x29, #256]
   210bc:	ldr	w0, [x0]
   210c0:	cmn	w0, #0x1
   210c4:	b.ne	20b1c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d44>  // b.any
   210c8:	ldr	w0, [x1, #24]
   210cc:	cmn	w0, #0x1
   210d0:	b.eq	21b54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d7c>  // b.none
   210d4:	ldr	x1, [x29, #176]
   210d8:	str	x1, [x29, #256]
   210dc:	ldr	w0, [x1]
   210e0:	b	20b1c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d44>
   210e4:	ldrb	w6, [x26, #33]
   210e8:	mov	w4, w4
   210ec:	mov	w19, w4
   210f0:	cbnz	w6, 20b6c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d94>
   210f4:	ldr	w5, [x29, #288]
   210f8:	add	w19, w4, w2
   210fc:	umaddl	x1, w5, w1, x3
   21100:	ldr	w1, [x1, #20]
   21104:	cmp	w4, w1
   21108:	sub	w19, w19, w1
   2110c:	sub	w1, w4, w1
   21110:	csel	w19, w1, w19, cs	// cs = hs, nlast
   21114:	b	20b6c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1d94>
   21118:	ldr	x2, [x29, #272]
   2111c:	mov	w1, #0x0                   	// #0
   21120:	ldrb	w0, [x29, #335]
   21124:	orr	w0, w1, w0
   21128:	strb	w0, [x29, #335]
   2112c:	ldr	w2, [x2, #32]
   21130:	cmn	w2, #0x1
   21134:	b.ne	1fa70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc98>  // b.any
   21138:	ldr	w0, [x29, #316]
   2113c:	mov	w1, #0xc0                  	// #192
   21140:	umaddl	x0, w0, w1, x20
   21144:	add	x0, x0, #0x280
   21148:	ldr	w1, [x0]
   2114c:	cmn	w1, #0x1
   21150:	b.eq	211c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23e8>  // b.none
   21154:	ldaxr	w5, [x0]
   21158:	stxr	w1, w2, [x0]
   2115c:	cbnz	w1, 21154 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x237c>
   21160:	cmn	w5, #0x1
   21164:	b.eq	211c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23e8>  // b.none
   21168:	mov	w0, w5
   2116c:	mov	w4, #0x18                  	// #24
   21170:	ldr	x6, [x29, #280]
   21174:	b	2117c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23a4>
   21178:	mov	w0, w3
   2117c:	umaddl	x1, w0, w4, x6
   21180:	ldr	w3, [x1, #8]
   21184:	str	w2, [x1, #8]
   21188:	mov	w2, w0
   2118c:	cmn	w3, #0x1
   21190:	b.ne	21178 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23a0>  // b.any
   21194:	ldr	x1, [x29, #272]
   21198:	ldr	w1, [x1, #32]
   2119c:	cmn	w1, #0x1
   211a0:	ldr	x1, [x29, #272]
   211a4:	b.eq	21c9c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ec4>  // b.none
   211a8:	ldr	w1, [x1, #36]
   211ac:	ldr	x2, [x29, #280]
   211b0:	umaddl	x4, w1, w4, x2
   211b4:	str	w0, [x4, #8]
   211b8:	ldr	x0, [x29, #272]
   211bc:	str	w5, [x0, #36]
   211c0:	ldr	x1, [x29, #272]
   211c4:	ldr	w0, [x1, #8]
   211c8:	cmn	w0, #0x1
   211cc:	b.ne	1fa78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xca0>  // b.any
   211d0:	ldr	w1, [x1, #32]
   211d4:	cmn	w1, #0x1
   211d8:	mov	w1, #0x0                   	// #0
   211dc:	b.eq	1fd0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf34>  // b.none
   211e0:	b	1fa78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xca0>
   211e4:	nop
   211e8:	mov	w1, #0x0                   	// #0
   211ec:	b	1fd0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf34>
   211f0:	ldr	x1, [x29, #272]
   211f4:	ldr	w1, [x1, #40]
   211f8:	cmn	w1, #0x1
   211fc:	mov	w1, #0x0                   	// #0
   21200:	b.ne	1f1f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x418>  // b.any
   21204:	ldr	x0, [x29, #272]
   21208:	ldrb	w2, [x29, #335]
   2120c:	orr	w1, w1, w2
   21210:	strb	w1, [x29, #335]
   21214:	ldr	w0, [x0, #24]
   21218:	cmn	w0, #0x1
   2121c:	b.ne	1f79c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9c4>  // b.any
   21220:	ldr	w1, [x29, #316]
   21224:	mov	w2, #0xc0                  	// #192
   21228:	umaddl	x1, w1, w2, x20
   2122c:	add	x1, x1, #0x240
   21230:	ldr	w2, [x1]
   21234:	cmn	w2, #0x1
   21238:	b.eq	212a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24d0>  // b.none
   2123c:	ldaxr	w5, [x1]
   21240:	stxr	w2, w0, [x1]
   21244:	cbnz	w2, 2123c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2464>
   21248:	cmn	w5, #0x1
   2124c:	b.eq	212a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24d0>  // b.none
   21250:	mov	w1, w5
   21254:	mov	w4, #0x18                  	// #24
   21258:	ldr	x6, [x29, #280]
   2125c:	b	21264 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x248c>
   21260:	mov	w1, w3
   21264:	umaddl	x2, w1, w4, x6
   21268:	ldr	w3, [x2, #8]
   2126c:	str	w0, [x2, #8]
   21270:	mov	w0, w1
   21274:	cmn	w3, #0x1
   21278:	b.ne	21260 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2488>  // b.any
   2127c:	ldr	x0, [x29, #272]
   21280:	ldr	w0, [x0, #24]
   21284:	cmn	w0, #0x1
   21288:	ldr	x0, [x29, #272]
   2128c:	b.eq	21c88 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2eb0>  // b.none
   21290:	ldr	w0, [x0, #28]
   21294:	ldr	x2, [x29, #280]
   21298:	umaddl	x4, w0, w4, x2
   2129c:	ldr	x0, [x29, #272]
   212a0:	str	w1, [x4, #8]
   212a4:	str	w5, [x0, #28]
   212a8:	ldr	x1, [x29, #272]
   212ac:	ldr	w0, [x1]
   212b0:	cmn	w0, #0x1
   212b4:	b.ne	1f7a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>  // b.any
   212b8:	ldr	w1, [x1, #24]
   212bc:	cmn	w1, #0x1
   212c0:	mov	w1, #0x0                   	// #0
   212c4:	b.eq	1fa54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc7c>  // b.none
   212c8:	b	1f7a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9cc>
   212cc:	nop
   212d0:	ldr	w1, [x29, #160]
   212d4:	add	x0, x20, #0x184
   212d8:	cbz	w1, 2159c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27c4>
   212dc:	ldar	w0, [x0]
   212e0:	ldr	w1, [x29, #312]
   212e4:	str	w1, [x29, #132]
   212e8:	cmp	w1, w0
   212ec:	mov	w0, #0x1                   	// #1
   212f0:	str	w0, [x29, #160]
   212f4:	b.ne	1f1d0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3f8>  // b.any
   212f8:	ldr	w0, [x29, #116]
   212fc:	cbz	w0, 213cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x25f4>
   21300:	ldr	x0, [x29, #2768]
   21304:	mov	x19, #0x0                   	// #0
   21308:	cbz	x0, 21314 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x253c>
   2130c:	bl	bbf8 <get_sys_cnt_aicpu()>
   21310:	mov	x19, x0
   21314:	ldr	w0, [x29, #116]
   21318:	cmp	w0, #0x0
   2131c:	b.le	213cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x25f4>
   21320:	add	x25, x29, #0xac0
   21324:	sub	w0, w0, #0x1
   21328:	add	x26, x25, #0x20
   2132c:	ldr	w22, [x29, #316]
   21330:	mov	w21, #0x20                  	// #32
   21334:	mov	x24, #0x3e0                 	// #992
   21338:	umaddl	x21, w0, w21, x26
   2133c:	lsl	w0, w22, #4
   21340:	add	x24, x24, w0, sxtw #4
   21344:	b	21368 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2590>
   21348:	ldr	w1, [x25, #8]
   2134c:	ldr	x0, [x25]
   21350:	mov	x25, x26
   21354:	add	x0, x0, #0xa0
   21358:	bl	acf0 <reg_store_release(unsigned int volatile*, unsigned int)>
   2135c:	cmp	x21, x26
   21360:	b.eq	213cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x25f4>  // b.none
   21364:	add	x26, x26, #0x20
   21368:	ldr	x0, [x25, #16]
   2136c:	cbz	x0, 21374 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x259c>
   21370:	str	x19, [x0]
   21374:	ldr	w27, [x25, #24]
   21378:	cmp	w27, #0xf
   2137c:	b.hi	21348 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2570>  // b.pmore
   21380:	bl	15e40 <get_platform_phase_base>
   21384:	cmp	x0, #0x0
   21388:	ccmp	w22, #0x5, #0x2, ne	// ne = any
   2138c:	b.hi	21348 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2570>  // b.pmore
   21390:	adds	x28, x0, x24
   21394:	b.eq	21348 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2570>  // b.none
   21398:	sbfiz	x27, x27, #4, #32
   2139c:	bl	bbf8 <get_sys_cnt_aicpu()>
   213a0:	ldr	x1, [x28, x27]
   213a4:	cmp	x0, x1
   213a8:	b.cs	21348 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2570>  // b.hs, b.nlast
   213ac:	ldr	w1, [x25, #8]
   213b0:	str	x0, [x28, x27]
   213b4:	ldr	x0, [x25]
   213b8:	mov	x25, x26
   213bc:	add	x0, x0, #0xa0
   213c0:	bl	acf0 <reg_store_release(unsigned int volatile*, unsigned int)>
   213c4:	cmp	x21, x26
   213c8:	b.ne	21364 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x258c>  // b.any
   213cc:	ldr	x2, [x29, #248]
   213d0:	ldr	x0, [x29, #296]
   213d4:	stp	xzr, xzr, [x29, #384]
   213d8:	ldr	w1, [x0, #12]
   213dc:	ldr	w0, [x2, #2132]
   213e0:	add	w0, w0, w1
   213e4:	str	w0, [x2, #2132]
   213e8:	ldr	x0, [x29, #104]
   213ec:	ldr	w1, [x29, #312]
   213f0:	add	x0, x0, #0x4
   213f4:	stlr	w1, [x0]
   213f8:	ldr	x0, [x29, #272]
   213fc:	str	w1, [x29, #132]
   21400:	stp	wzr, w1, [x29, #160]
   21404:	ldr	w0, [x0, #40]
   21408:	cmn	w0, #0x1
   2140c:	b.ne	1f1e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>  // b.any
   21410:	ldr	w1, [x29, #316]
   21414:	mov	w2, #0xc0                  	// #192
   21418:	umaddl	x1, w1, w2, x20
   2141c:	add	x1, x1, #0x2c0
   21420:	ldr	w2, [x1]
   21424:	cmn	w2, #0x1
   21428:	b.eq	1f1e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>  // b.none
   2142c:	ldaxr	w5, [x1]
   21430:	stxr	w2, w0, [x1]
   21434:	cbnz	w2, 2142c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2654>
   21438:	cmn	w5, #0x1
   2143c:	b.eq	1f1e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>  // b.none
   21440:	mov	w1, w5
   21444:	mov	w4, #0x18                  	// #24
   21448:	ldr	x6, [x29, #280]
   2144c:	b	21454 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x267c>
   21450:	mov	w1, w3
   21454:	umaddl	x2, w1, w4, x6
   21458:	ldr	w3, [x2, #8]
   2145c:	str	w0, [x2, #8]
   21460:	mov	w0, w1
   21464:	cmn	w3, #0x1
   21468:	b.ne	21450 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2678>  // b.any
   2146c:	ldr	x0, [x29, #272]
   21470:	ldr	w0, [x0, #40]
   21474:	cmn	w0, #0x1
   21478:	ldr	x0, [x29, #272]
   2147c:	b.eq	21c90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2eb8>  // b.none
   21480:	ldr	w0, [x0, #44]
   21484:	ldr	x2, [x29, #280]
   21488:	umaddl	x4, w0, w4, x2
   2148c:	ldr	x0, [x29, #272]
   21490:	str	w1, [x4, #8]
   21494:	str	w5, [x0, #44]
   21498:	b	1f1e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>
   2149c:	mov	x4, x0
   214a0:	ldp	x0, x1, [x0, #48]
   214a4:	cbnz	w21, 21ca8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ed0>
   214a8:	ldr	x3, [x4, #32]
   214ac:	and	x0, x3, x0
   214b0:	ldr	x3, [x4, #40]
   214b4:	and	x1, x3, x1
   214b8:	extr	x3, x5, x6, #63
   214bc:	extr	x5, x5, x6, #62
   214c0:	orr	x5, x3, x5
   214c4:	lsl	x3, x6, #2
   214c8:	orr	x6, x3, x6, lsl #1
   214cc:	bic	x6, x6, x0
   214d0:	bic	x5, x5, x1
   214d4:	stp	x6, x5, [x29, #432]
   214d8:	add	x10, x29, #0x1a0
   214dc:	stp	xzr, xzr, [x29, #384]
   214e0:	mov	x4, #0x0                   	// #0
   214e4:	stp	xzr, xzr, [x29, #400]
   214e8:	mov	w9, #0x0                   	// #0
   214ec:	stp	x0, x1, [x29, #416]
   214f0:	mov	x7, #0x0                   	// #0
   214f4:	add	x25, x10, #0x20
   214f8:	mov	x3, #0x1                   	// #1
   214fc:	mov	x5, #0x0                   	// #0
   21500:	mov	x6, #0x0                   	// #0
   21504:	add	x13, x10, #0x10
   21508:	cbz	w2, 21ac8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cf0>
   2150c:	orr	x8, x0, x1
   21510:	cbz	x8, 21ab0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   21514:	cmp	w22, #0x2
   21518:	b.ne	21528 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2750>  // b.any
   2151c:	b	21ae4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d0c>
   21520:	orr	x8, x0, x1
   21524:	cbz	x8, 21aac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd4>
   21528:	rbit	x8, x1
   2152c:	rbit	x9, x0
   21530:	clz	x8, x8
   21534:	cmp	x0, #0x0
   21538:	clz	x9, x9
   2153c:	add	w8, w8, #0x40
   21540:	csel	w8, w8, w9, eq	// eq = none
   21544:	subs	x12, x0, #0x1
   21548:	sub	w10, w8, #0x40
   2154c:	sbc	x11, x1, xzr
   21550:	cmp	w10, #0x0
   21554:	lsl	x8, x3, x8
   21558:	lsl	x9, x3, x10
   2155c:	csel	x8, xzr, x8, ge	// ge = tcont
   21560:	csel	x9, x9, xzr, ge	// ge = tcont
   21564:	and	x0, x0, x12
   21568:	and	x1, x1, x11
   2156c:	orr	x5, x5, x8
   21570:	orr	x4, x4, x9
   21574:	orr	x7, x7, x8
   21578:	orr	x6, x6, x9
   2157c:	subs	w2, w2, #0x1
   21580:	b.ne	21520 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2748>  // b.any
   21584:	mov	w9, #0x1                   	// #1
   21588:	cmp	x13, x25
   2158c:	b.ne	21adc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d04>  // b.any
   21590:	cbz	w9, 2159c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27c4>
   21594:	stp	x7, x6, [x29, #384]
   21598:	stp	x5, x4, [x29, #400]
   2159c:	ldr	x1, [x29, #216]
   215a0:	ldp	x3, x2, [x1, #16]
   215a4:	ldr	x0, [x1, #32]
   215a8:	orr	x3, x3, x0
   215ac:	ldr	x0, [x1, #40]
   215b0:	orr	x2, x2, x0
   215b4:	ldp	x0, x1, [x1, #48]
   215b8:	bic	x3, x3, x0
   215bc:	bic	x2, x2, x1
   215c0:	ldp	x0, x1, [x29, #384]
   215c4:	and	x0, x0, x3
   215c8:	and	x1, x1, x2
   215cc:	orr	x0, x0, x1
   215d0:	cbnz	x0, 1f1c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3ec>
   215d4:	ldr	x0, [x29, #296]
   215d8:	ldp	x27, x28, [x29, #400]
   215dc:	ldr	w24, [x0, #8]
   215e0:	orr	x0, x27, x28
   215e4:	cbz	x0, 22410 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3638>
   215e8:	ldr	w21, [x29, #316]
   215ec:	mov	w0, #0x0                   	// #0
   215f0:	mov	x23, x19
   215f4:	add	x22, x29, #0xac0
   215f8:	mov	w19, w0
   215fc:	rbit	x2, x28
   21600:	rbit	x0, x27
   21604:	clz	x2, x2
   21608:	cmp	x27, #0x0
   2160c:	clz	x0, x0
   21610:	add	w2, w2, #0x40
   21614:	csel	w2, w2, w0, eq	// eq = none
   21618:	subs	x25, x27, #0x1
   2161c:	ldrb	w4, [x23, #56]
   21620:	sbc	x26, x28, xzr
   21624:	and	x25, x27, x25
   21628:	and	x26, x28, x26
   2162c:	fmov	d0, x4
   21630:	stp	x25, x26, [x29, #400]
   21634:	mvn	w0, w4
   21638:	mov	x1, x4
   2163c:	and	w3, w0, #0x1
   21640:	mov	x27, x25
   21644:	mov	x28, x26
   21648:	sbfiz	x7, x19, #5, #32
   2164c:	cnt	v0.8b, v0.8b
   21650:	mov	w4, #0x3                   	// #3
   21654:	ldr	x0, [x20]
   21658:	cbz	w1, 21670 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2898>
   2165c:	addv	b0, v0.8b
   21660:	umov	w1, v0.b[0]
   21664:	cmp	w1, #0x1
   21668:	mov	w1, #0x2                   	// #2
   2166c:	csel	w4, w3, w1, eq	// eq = none
   21670:	strb	wzr, [sp]
   21674:	mov	w6, w24
   21678:	add	x7, x22, x7
   2167c:	mov	w5, #0x0                   	// #0
   21680:	mov	x3, x23
   21684:	mov	w1, w21
   21688:	add	w24, w24, #0x1
   2168c:	bl	2aa60 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   21690:	orr	x25, x25, x26
   21694:	add	w19, w19, w0
   21698:	cbnz	x25, 215fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2824>
   2169c:	str	w19, [x29, #116]
   216a0:	cbz	w19, 216a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28d0>
   216a4:	dsb	st
   216a8:	ldr	w1, [x29, #312]
   216ac:	ldr	x0, [x29, #104]
   216b0:	stlr	w1, [x0]
   216b4:	ldr	x0, [x20, #8]
   216b8:	add	x1, x20, #0x188
   216bc:	ldr	w2, [x0, #12]
   216c0:	ldaxr	w0, [x1]
   216c4:	add	w3, w0, #0x1
   216c8:	stlxr	w4, w3, [x1]
   216cc:	cbnz	w4, 216c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28e8>
   216d0:	add	w0, w0, #0x1
   216d4:	cmp	w2, w0
   216d8:	add	x0, x20, #0x184
   216dc:	b.ne	212dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2504>  // b.any
   216e0:	ldr	w1, [x29, #312]
   216e4:	stlr	w1, [x0]
   216e8:	b	212dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2504>
   216ec:	ldrb	w7, [x3, #33]
   216f0:	cbnz	w7, 1eff0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x218>
   216f4:	mov	w7, #0x18                  	// #24
   216f8:	umaddl	x2, w6, w7, x2
   216fc:	add	w7, w22, w5
   21700:	ldr	w2, [x2, #20]
   21704:	cmp	w22, w2
   21708:	sub	w7, w7, w2
   2170c:	sub	w2, w22, w2
   21710:	csel	w8, w2, w7, cs	// cs = hs, nlast
   21714:	b	1eff0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x218>
   21718:	udiv	w2, w0, w1
   2171c:	ldp	w5, w6, [x26, #4]
   21720:	msub	w0, w2, w1, w0
   21724:	mul	w0, w0, w6
   21728:	madd	w0, w2, w5, w0
   2172c:	add	w1, w0, w4
   21730:	b	20e78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x20a0>
   21734:	nop
   21738:	ldr	x1, [x23, #16]
   2173c:	str	wzr, [x23, #12]
   21740:	sub	x0, x1, #0x1
   21744:	and	x0, x0, x1
   21748:	str	x0, [x23, #16]
   2174c:	b	20f14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x213c>
   21750:	ldr	x2, [x29, #256]
   21754:	mov	w1, #0x18                  	// #24
   21758:	ldr	x3, [x29, #280]
   2175c:	mov	x23, x22
   21760:	mov	x24, x25
   21764:	ldr	w0, [x2]
   21768:	umaddl	x0, w0, w1, x3
   2176c:	ldr	w0, [x0, #8]
   21770:	str	w0, [x2]
   21774:	cmn	w0, #0x1
   21778:	b.ne	21780 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29a8>  // b.any
   2177c:	str	w0, [x2, #4]
   21780:	ldr	x1, [x29, #248]
   21784:	ldr	w0, [x1, #2128]
   21788:	add	w0, w0, #0x1
   2178c:	str	w0, [x1, #2128]
   21790:	ldr	x0, [x29, #272]
   21794:	ldr	w0, [x0, #8]
   21798:	cmn	w0, #0x1
   2179c:	ldr	x0, [x29, #224]
   217a0:	str	x0, [x29, #256]
   217a4:	b.ne	20ddc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2004>  // b.any
   217a8:	ldr	x0, [x29, #272]
   217ac:	ldr	w0, [x0, #32]
   217b0:	cmn	w0, #0x1
   217b4:	b.eq	21b5c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d84>  // b.none
   217b8:	ldr	x0, [x29, #184]
   217bc:	str	x0, [x29, #256]
   217c0:	b	20ddc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2004>
   217c4:	ldrb	w6, [x26, #33]
   217c8:	mov	w4, w4
   217cc:	mov	w19, w4
   217d0:	cbnz	w6, 20e30 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2058>
   217d4:	ldr	w5, [x29, #288]
   217d8:	add	w19, w4, w2
   217dc:	umaddl	x1, w5, w1, x3
   217e0:	ldr	w1, [x1, #20]
   217e4:	cmp	w4, w1
   217e8:	sub	w19, w19, w1
   217ec:	sub	w1, w4, w1
   217f0:	csel	w19, w1, w19, cs	// cs = hs, nlast
   217f4:	b	20e30 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2058>
   217f8:	ldr	w22, [x29, #316]
   217fc:	ldr	x0, [x20]
   21800:	mov	w3, #0x7                   	// #7
   21804:	ldr	x1, [x29, #120]
   21808:	mov	w2, w22
   2180c:	bl	a210 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   21810:	mov	w0, #0xffffffff            	// #-1
   21814:	ldp	x19, x20, [sp, #32]
   21818:	mov	x16, #0x13d0                	// #5072
   2181c:	ldp	x21, x22, [sp, #48]
   21820:	ldp	x23, x24, [sp, #64]
   21824:	ldp	x25, x26, [sp, #80]
   21828:	ldp	x27, x28, [sp, #96]
   2182c:	ldp	x29, x30, [sp, #16]
   21830:	add	sp, sp, x16
   21834:	ret
   21838:	mov	w1, #0x0                   	// #0
   2183c:	b	21024 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x224c>
   21840:	ldrb	w0, [x29, #335]
   21844:	mov	w1, #0x0                   	// #0
   21848:	orr	w1, w1, w0
   2184c:	ldr	x0, [x29, #272]
   21850:	strb	w1, [x29, #335]
   21854:	ldr	w0, [x0, #32]
   21858:	cmn	w0, #0x1
   2185c:	b.ne	20d7c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fa4>  // b.any
   21860:	ldr	w1, [x29, #316]
   21864:	mov	w2, #0xc0                  	// #192
   21868:	umaddl	x1, w1, w2, x20
   2186c:	add	x1, x1, #0x280
   21870:	ldr	w2, [x1]
   21874:	cmn	w2, #0x1
   21878:	b.eq	218e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b10>  // b.none
   2187c:	ldaxr	w4, [x1]
   21880:	stxr	w2, w0, [x1]
   21884:	cbnz	w2, 2187c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2aa4>
   21888:	cmn	w4, #0x1
   2188c:	b.eq	218e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b10>  // b.none
   21890:	mov	w1, w4
   21894:	mov	w5, #0x18                  	// #24
   21898:	ldr	x6, [x29, #280]
   2189c:	b	218a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2acc>
   218a0:	mov	w1, w2
   218a4:	umaddl	x3, w1, w5, x6
   218a8:	ldr	w2, [x3, #8]
   218ac:	str	w0, [x3, #8]
   218b0:	mov	w0, w1
   218b4:	cmn	w2, #0x1
   218b8:	b.ne	218a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ac8>  // b.any
   218bc:	ldr	x0, [x29, #272]
   218c0:	ldr	w0, [x0, #32]
   218c4:	cmn	w0, #0x1
   218c8:	ldr	x0, [x29, #272]
   218cc:	b.eq	221ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x33d4>  // b.none
   218d0:	ldr	w0, [x0, #36]
   218d4:	ldr	x2, [x29, #280]
   218d8:	umaddl	x0, w0, w5, x2
   218dc:	str	w1, [x0, #8]
   218e0:	ldr	x0, [x29, #272]
   218e4:	str	w4, [x0, #36]
   218e8:	ldr	x1, [x29, #272]
   218ec:	ldr	w0, [x1, #8]
   218f0:	cmn	w0, #0x1
   218f4:	b.ne	20d84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fac>  // b.any
   218f8:	ldr	w1, [x1, #32]
   218fc:	cmn	w1, #0x1
   21900:	mov	w1, #0x0                   	// #0
   21904:	b.eq	21024 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x224c>  // b.none
   21908:	b	20d84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1fac>
   2190c:	nop
   21910:	str	x23, [x29, #200]
   21914:	b	1fc40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe68>
   21918:	str	x23, [x29, #208]
   2191c:	b	1f984 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbac>
   21920:	ldr	x1, [x29, #248]
   21924:	str	w0, [x2, #4]
   21928:	ldr	w0, [x1, #2128]
   2192c:	add	w0, w0, #0x1
   21930:	str	w0, [x1, #2128]
   21934:	b	1f984 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbac>
   21938:	ldr	x1, [x29, #248]
   2193c:	str	w0, [x2, #4]
   21940:	ldr	w0, [x1, #2128]
   21944:	add	w0, w0, #0x1
   21948:	str	w0, [x1, #2128]
   2194c:	b	1fc40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe68>
   21950:	ldr	w1, [x29, #316]
   21954:	mov	w2, #0xc0                  	// #192
   21958:	umaddl	x1, w1, w2, x20
   2195c:	add	x1, x1, #0x240
   21960:	ldr	w2, [x1]
   21964:	cmn	w2, #0x1
   21968:	b.eq	219d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c00>  // b.none
   2196c:	ldaxr	w4, [x1]
   21970:	stxr	w2, w0, [x1]
   21974:	cbnz	w2, 2196c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b94>
   21978:	cmn	w4, #0x1
   2197c:	b.eq	219d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c00>  // b.none
   21980:	mov	w1, w4
   21984:	mov	w5, #0x18                  	// #24
   21988:	ldr	x6, [x29, #280]
   2198c:	b	21994 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bbc>
   21990:	mov	w1, w2
   21994:	umaddl	x3, w1, w5, x6
   21998:	ldr	w2, [x3, #8]
   2199c:	str	w0, [x3, #8]
   219a0:	mov	w0, w1
   219a4:	cmn	w2, #0x1
   219a8:	b.ne	21990 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bb8>  // b.any
   219ac:	ldr	x0, [x29, #272]
   219b0:	ldr	w0, [x0, #24]
   219b4:	cmn	w0, #0x1
   219b8:	ldr	x0, [x29, #272]
   219bc:	b.eq	221b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x33e0>  // b.none
   219c0:	ldr	w0, [x0, #28]
   219c4:	ldr	x2, [x29, #280]
   219c8:	umaddl	x0, w0, w5, x2
   219cc:	str	w1, [x0, #8]
   219d0:	ldr	x0, [x29, #272]
   219d4:	str	w4, [x0, #28]
   219d8:	ldr	x1, [x29, #272]
   219dc:	ldr	w0, [x1]
   219e0:	cmn	w0, #0x1
   219e4:	b.ne	20ab4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cdc>  // b.any
   219e8:	ldr	w1, [x1, #24]
   219ec:	cmn	w1, #0x1
   219f0:	mov	w1, #0x0                   	// #0
   219f4:	b.eq	20d60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f88>  // b.none
   219f8:	b	20ab4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cdc>
   219fc:	nop
   21a00:	cbz	w24, 22090 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32b8>
   21a04:	cbnz	w21, 21d08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f30>
   21a08:	rbit	x8, x1
   21a0c:	rbit	x9, x0
   21a10:	clz	x8, x8
   21a14:	cmp	x0, #0x0
   21a18:	clz	x9, x9
   21a1c:	add	w8, w8, #0x40
   21a20:	csel	w8, w8, w9, eq	// eq = none
   21a24:	subs	x16, x0, #0x1
   21a28:	sub	w9, w8, #0x40
   21a2c:	sub	w14, w8, #0x3f
   21a30:	sbc	x15, x1, xzr
   21a34:	cmp	w9, #0x0
   21a38:	lsl	x11, x3, x9
   21a3c:	add	w9, w8, #0x1
   21a40:	sub	w17, w8, #0x3e
   21a44:	csel	x11, x11, xzr, ge	// ge = tcont
   21a48:	lsl	x12, x3, x8
   21a4c:	add	w8, w8, #0x2
   21a50:	csel	x12, xzr, x12, ge	// ge = tcont
   21a54:	cmp	w14, #0x0
   21a58:	lsl	x10, x3, x14
   21a5c:	csel	x10, x10, xzr, ge	// ge = tcont
   21a60:	lsl	x9, x3, x9
   21a64:	csel	x9, xzr, x9, ge	// ge = tcont
   21a68:	cmp	w17, #0x0
   21a6c:	lsl	x14, x3, x17
   21a70:	lsl	x8, x3, x8
   21a74:	csel	x14, x14, xzr, ge	// ge = tcont
   21a78:	csel	x8, xzr, x8, ge	// ge = tcont
   21a7c:	and	x0, x0, x16
   21a80:	orr	x8, x9, x8
   21a84:	orr	x9, x10, x14
   21a88:	and	x1, x1, x15
   21a8c:	orr	x5, x5, x12
   21a90:	orr	x4, x4, x11
   21a94:	orr	x7, x7, x8
   21a98:	orr	x6, x6, x9
   21a9c:	subs	w2, w2, #0x1
   21aa0:	b.eq	21584 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   21aa4:	orr	x8, x0, x1
   21aa8:	cbnz	x8, 21a08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c30>
   21aac:	mov	w9, #0x1                   	// #1
   21ab0:	cmp	x13, x25
   21ab4:	b.eq	217f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a20>  // b.none
   21ab8:	mov	x10, x13
   21abc:	ldp	x0, x1, [x13]
   21ac0:	add	x13, x10, #0x10
   21ac4:	cbnz	w2, 2150c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2734>
   21ac8:	cmp	x13, x25
   21acc:	b.eq	21590 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27b8>  // b.none
   21ad0:	add	x13, x10, #0x20
   21ad4:	cmp	x13, x25
   21ad8:	b.eq	21590 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27b8>  // b.none
   21adc:	mov	w2, #0x0                   	// #0
   21ae0:	b	21ab8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ce0>
   21ae4:	cbnz	w26, 21a00 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c28>
   21ae8:	cbnz	w24, 21f08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3130>
   21aec:	cbnz	w21, 22024 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x324c>
   21af0:	rbit	x8, x1
   21af4:	rbit	x9, x0
   21af8:	clz	x8, x8
   21afc:	cmp	x0, #0x0
   21b00:	clz	x9, x9
   21b04:	add	w8, w8, #0x40
   21b08:	csel	w8, w8, w9, eq	// eq = none
   21b0c:	subs	x12, x0, #0x1
   21b10:	sub	w10, w8, #0x40
   21b14:	sbc	x11, x1, xzr
   21b18:	cmp	w10, #0x0
   21b1c:	lsl	x8, x3, x8
   21b20:	lsl	x9, x3, x10
   21b24:	csel	x8, xzr, x8, ge	// ge = tcont
   21b28:	csel	x9, x9, xzr, ge	// ge = tcont
   21b2c:	and	x0, x0, x12
   21b30:	and	x1, x1, x11
   21b34:	orr	x5, x5, x8
   21b38:	orr	x4, x4, x9
   21b3c:	subs	w2, w2, #0x1
   21b40:	b.eq	21584 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   21b44:	orr	x8, x0, x1
   21b48:	cbnz	x8, 21af0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d18>
   21b4c:	mov	w9, #0x1                   	// #1
   21b50:	b	21ab0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   21b54:	str	x23, [x29, #144]
   21b58:	b	20c94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ebc>
   21b5c:	str	x23, [x29, #136]
   21b60:	b	20f58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2180>
   21b64:	cbnz	w24, 21dbc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2fe4>
   21b68:	cbnz	w21, 221f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x341c>
   21b6c:	ldr	x11, [x29, #216]
   21b70:	mov	x13, x6
   21b74:	mov	x15, x5
   21b78:	mov	x0, #0x0                   	// #0
   21b7c:	mov	x1, #0x0                   	// #0
   21b80:	mov	x14, #0x1                   	// #1
   21b84:	rbit	x3, x15
   21b88:	rbit	x4, x13
   21b8c:	clz	x3, x3
   21b90:	cmp	x13, #0x0
   21b94:	clz	x4, x4
   21b98:	add	w3, w3, #0x40
   21b9c:	csel	w3, w3, w4, eq	// eq = none
   21ba0:	subs	x7, x13, #0x1
   21ba4:	sub	w9, w3, #0x3e
   21ba8:	sbc	x10, x15, xzr
   21bac:	add	w4, w3, #0x2
   21bb0:	cmp	w9, #0x0
   21bb4:	lsl	x8, x14, x9
   21bb8:	csel	x8, x8, xzr, ge	// ge = tcont
   21bbc:	fmov	d0, x8
   21bc0:	and	x7, x13, x7
   21bc4:	and	x10, x15, x10
   21bc8:	lsl	x4, x14, x4
   21bcc:	csel	x4, xzr, x4, ge	// ge = tcont
   21bd0:	cnt	v0.8b, v0.8b
   21bd4:	mov	x13, x7
   21bd8:	mov	x15, x10
   21bdc:	orr	x9, x4, x8
   21be0:	cbz	x9, 21c74 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e9c>
   21be4:	ldp	x9, x12, [x11, #64]
   21be8:	fmov	d1, x4
   21bec:	addv	b0, v0.8b
   21bf0:	and	x9, x9, x4
   21bf4:	and	x12, x12, x8
   21bf8:	cnt	v2.8b, v1.8b
   21bfc:	orr	x9, x9, x12
   21c00:	cbnz	x9, 21c74 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e9c>
   21c04:	ldp	x9, x12, [x11, #48]
   21c08:	addv	b2, v2.8b
   21c0c:	and	x12, x12, x8
   21c10:	and	x8, x9, x4
   21c14:	umov	w4, v0.b[0]
   21c18:	fmov	d0, x12
   21c1c:	cnt	v1.8b, v0.8b
   21c20:	fmov	d0, x8
   21c24:	umov	w8, v2.b[0]
   21c28:	cnt	v0.8b, v0.8b
   21c2c:	and	x4, x4, #0xff
   21c30:	addv	b1, v1.8b
   21c34:	add	w8, w4, w8, uxtb
   21c38:	addv	b0, v0.8b
   21c3c:	umov	w9, v1.b[0]
   21c40:	umov	w4, v0.b[0]
   21c44:	and	x9, x9, #0xff
   21c48:	add	w4, w9, w4, uxtb
   21c4c:	cmp	w8, w4
   21c50:	b.ne	21c74 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e9c>  // b.any
   21c54:	sub	w8, w3, #0x40
   21c58:	lsl	x3, x14, x3
   21c5c:	cmp	w8, #0x0
   21c60:	lsl	x4, x14, x8
   21c64:	csel	x3, xzr, x3, ge	// ge = tcont
   21c68:	csel	x4, x4, xzr, ge	// ge = tcont
   21c6c:	orr	x0, x0, x3
   21c70:	orr	x1, x1, x4
   21c74:	orr	x7, x7, x10
   21c78:	cbnz	x7, 21b84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2dac>
   21c7c:	bic	x6, x6, x0
   21c80:	bic	x5, x5, x1
   21c84:	b	1f1bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   21c88:	str	w1, [x0, #24]
   21c8c:	b	212a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24cc>
   21c90:	str	w1, [x0, #40]
   21c94:	str	w5, [x0, #44]
   21c98:	b	1f1e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x408>
   21c9c:	str	w0, [x1, #32]
   21ca0:	mov	x0, x1
   21ca4:	b	211bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23e4>
   21ca8:	ldr	x3, [x4, #64]
   21cac:	and	x0, x6, x0
   21cb0:	and	x1, x5, x1
   21cb4:	mov	w22, #0x0                   	// #0
   21cb8:	and	x3, x3, x6
   21cbc:	bic	x0, x0, x3
   21cc0:	ldr	x3, [x4, #72]
   21cc4:	and	x3, x3, x5
   21cc8:	bic	x1, x1, x3
   21ccc:	b	214cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26f4>
   21cd0:	cbnz	w21, 22310 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3538>
   21cd4:	mov	x0, x6
   21cd8:	mov	x1, x5
   21cdc:	subs	x3, x0, #0x1
   21ce0:	and	x0, x0, x3
   21ce4:	sbc	x3, x1, xzr
   21ce8:	and	x1, x1, x3
   21cec:	orr	x3, x0, x1
   21cf0:	cbnz	x3, 21cdc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f04>
   21cf4:	mov	x0, #0x0                   	// #0
   21cf8:	mov	x1, #0x0                   	// #0
   21cfc:	bic	x6, x6, x0
   21d00:	bic	x5, x5, x1
   21d04:	b	1f1bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   21d08:	rbit	x8, x1
   21d0c:	rbit	x9, x0
   21d10:	clz	x8, x8
   21d14:	cmp	x0, #0x0
   21d18:	clz	x9, x9
   21d1c:	add	w8, w8, #0x40
   21d20:	csel	w8, w8, w9, eq	// eq = none
   21d24:	subs	x16, x0, #0x1
   21d28:	sub	w9, w8, #0x40
   21d2c:	sub	w14, w8, #0x3f
   21d30:	sbc	x15, x1, xzr
   21d34:	cmp	w9, #0x0
   21d38:	lsl	x11, x3, x9
   21d3c:	add	w9, w8, #0x1
   21d40:	csel	x11, x11, xzr, ge	// ge = tcont
   21d44:	sub	w17, w8, #0x3e
   21d48:	lsl	x12, x3, x8
   21d4c:	add	w8, w8, #0x2
   21d50:	csel	x12, xzr, x12, ge	// ge = tcont
   21d54:	cmp	w14, #0x0
   21d58:	lsl	x10, x3, x14
   21d5c:	csel	x10, x10, xzr, ge	// ge = tcont
   21d60:	lsl	x9, x3, x9
   21d64:	csel	x9, xzr, x9, ge	// ge = tcont
   21d68:	cmp	w17, #0x0
   21d6c:	lsl	x14, x3, x17
   21d70:	lsl	x8, x3, x8
   21d74:	csel	x14, x14, xzr, ge	// ge = tcont
   21d78:	csel	x8, xzr, x8, ge	// ge = tcont
   21d7c:	orr	x7, x12, x7
   21d80:	orr	x8, x9, x8
   21d84:	orr	x6, x11, x6
   21d88:	orr	x9, x10, x14
   21d8c:	and	x0, x0, x16
   21d90:	and	x1, x1, x15
   21d94:	orr	x5, x5, x12
   21d98:	orr	x4, x4, x11
   21d9c:	orr	x7, x8, x7
   21da0:	orr	x6, x9, x6
   21da4:	subs	w2, w2, #0x1
   21da8:	b.eq	21584 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   21dac:	orr	x8, x0, x1
   21db0:	cbnz	x8, 21d08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f30>
   21db4:	mov	w9, #0x1                   	// #1
   21db8:	b	21ab0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   21dbc:	cbnz	w21, 22418 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3640>
   21dc0:	ldr	x10, [x29, #216]
   21dc4:	mov	x13, x6
   21dc8:	mov	x15, x5
   21dcc:	mov	x0, #0x0                   	// #0
   21dd0:	mov	x1, #0x0                   	// #0
   21dd4:	mov	x14, #0x1                   	// #1
   21dd8:	rbit	x3, x15
   21ddc:	rbit	x4, x13
   21de0:	clz	x3, x3
   21de4:	cmp	x13, #0x0
   21de8:	clz	x4, x4
   21dec:	add	w3, w3, #0x40
   21df0:	csel	w3, w3, w4, eq	// eq = none
   21df4:	subs	x4, x13, #0x1
   21df8:	sub	w7, w3, #0x3f
   21dfc:	add	w8, w3, #0x1
   21e00:	sbc	x11, x15, xzr
   21e04:	sub	w16, w3, #0x3e
   21e08:	cmp	w7, #0x0
   21e0c:	lsl	x12, x14, x7
   21e10:	add	w7, w3, #0x2
   21e14:	csel	x12, x12, xzr, ge	// ge = tcont
   21e18:	lsl	x8, x14, x8
   21e1c:	csel	x8, xzr, x8, ge	// ge = tcont
   21e20:	cmp	w16, #0x0
   21e24:	lsl	x9, x14, x16
   21e28:	lsl	x7, x14, x7
   21e2c:	csel	x9, x9, xzr, ge	// ge = tcont
   21e30:	csel	x7, xzr, x7, ge	// ge = tcont
   21e34:	orr	x9, x12, x9
   21e38:	orr	x7, x8, x7
   21e3c:	fmov	d0, x9
   21e40:	fmov	d1, x7
   21e44:	and	x4, x13, x4
   21e48:	and	x11, x15, x11
   21e4c:	mov	x13, x4
   21e50:	orr	v4.8b, v1.8b, v0.8b
   21e54:	cnt	v2.8b, v0.8b
   21e58:	mov	x15, x11
   21e5c:	cnt	v3.8b, v1.8b
   21e60:	fmov	x7, d4
   21e64:	cbz	x7, 21ef4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x311c>
   21e68:	fmov	x9, d1
   21e6c:	addv	b2, v2.8b
   21e70:	ldp	x7, x8, [x10, #64]
   21e74:	addv	b3, v3.8b
   21e78:	and	x7, x7, x9
   21e7c:	fmov	x9, d0
   21e80:	and	x8, x8, x9
   21e84:	orr	x7, x7, x8
   21e88:	cbnz	x7, 21ef4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x311c>
   21e8c:	ldr	d4, [x10, #56]
   21e90:	umov	w7, v2.b[0]
   21e94:	umov	w8, v3.b[0]
   21e98:	and	v0.8b, v4.8b, v0.8b
   21e9c:	ldr	d4, [x10, #48]
   21ea0:	and	x7, x7, #0xff
   21ea4:	add	w8, w7, w8, uxtb
   21ea8:	and	v1.8b, v4.8b, v1.8b
   21eac:	cnt	v0.8b, v0.8b
   21eb0:	cnt	v1.8b, v1.8b
   21eb4:	addv	b0, v0.8b
   21eb8:	addv	b1, v1.8b
   21ebc:	umov	w9, v0.b[0]
   21ec0:	umov	w7, v1.b[0]
   21ec4:	and	x9, x9, #0xff
   21ec8:	add	w7, w9, w7, uxtb
   21ecc:	cmp	w8, w7
   21ed0:	b.ne	21ef4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x311c>  // b.any
   21ed4:	sub	w8, w3, #0x40
   21ed8:	lsl	x3, x14, x3
   21edc:	cmp	w8, #0x0
   21ee0:	lsl	x7, x14, x8
   21ee4:	csel	x3, xzr, x3, ge	// ge = tcont
   21ee8:	csel	x7, x7, xzr, ge	// ge = tcont
   21eec:	orr	x0, x0, x3
   21ef0:	orr	x1, x1, x7
   21ef4:	orr	x4, x4, x11
   21ef8:	cbnz	x4, 21dd8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3000>
   21efc:	bic	x6, x6, x0
   21f00:	bic	x5, x5, x1
   21f04:	b	1f1bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   21f08:	cbnz	w21, 21f94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x31bc>
   21f0c:	rbit	x8, x1
   21f10:	rbit	x9, x0
   21f14:	clz	x8, x8
   21f18:	cmp	x0, #0x0
   21f1c:	clz	x9, x9
   21f20:	add	w8, w8, #0x40
   21f24:	csel	w8, w8, w9, eq	// eq = none
   21f28:	subs	x15, x0, #0x1
   21f2c:	sub	w9, w8, #0x40
   21f30:	sub	w12, w8, #0x3f
   21f34:	sbc	x14, x1, xzr
   21f38:	lsl	x11, x3, x8
   21f3c:	cmp	w9, #0x0
   21f40:	add	w8, w8, #0x1
   21f44:	lsl	x10, x3, x9
   21f48:	csel	x11, xzr, x11, ge	// ge = tcont
   21f4c:	csel	x10, x10, xzr, ge	// ge = tcont
   21f50:	cmp	w12, #0x0
   21f54:	lsl	x9, x3, x12
   21f58:	csel	x9, x9, xzr, ge	// ge = tcont
   21f5c:	lsl	x8, x3, x8
   21f60:	csel	x8, xzr, x8, ge	// ge = tcont
   21f64:	and	x0, x0, x15
   21f68:	and	x1, x1, x14
   21f6c:	orr	x5, x5, x11
   21f70:	orr	x4, x4, x10
   21f74:	orr	x7, x7, x8
   21f78:	orr	x6, x6, x9
   21f7c:	subs	w2, w2, #0x1
   21f80:	b.eq	21584 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   21f84:	orr	x8, x0, x1
   21f88:	cbnz	x8, 21f0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3134>
   21f8c:	mov	w9, #0x1                   	// #1
   21f90:	b	21ab0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   21f94:	rbit	x8, x1
   21f98:	rbit	x9, x0
   21f9c:	clz	x8, x8
   21fa0:	cmp	x0, #0x0
   21fa4:	clz	x9, x9
   21fa8:	add	w8, w8, #0x40
   21fac:	csel	w8, w8, w9, eq	// eq = none
   21fb0:	subs	x15, x0, #0x1
   21fb4:	sub	w9, w8, #0x40
   21fb8:	sub	w12, w8, #0x3f
   21fbc:	sbc	x14, x1, xzr
   21fc0:	lsl	x11, x3, x8
   21fc4:	cmp	w9, #0x0
   21fc8:	add	w8, w8, #0x1
   21fcc:	csel	x11, xzr, x11, ge	// ge = tcont
   21fd0:	lsl	x10, x3, x9
   21fd4:	csel	x10, x10, xzr, ge	// ge = tcont
   21fd8:	cmp	w12, #0x0
   21fdc:	lsl	x9, x3, x12
   21fe0:	csel	x9, x9, xzr, ge	// ge = tcont
   21fe4:	lsl	x8, x3, x8
   21fe8:	csel	x8, xzr, x8, ge	// ge = tcont
   21fec:	orr	x8, x8, x11
   21ff0:	orr	x9, x9, x10
   21ff4:	and	x0, x0, x15
   21ff8:	and	x1, x1, x14
   21ffc:	orr	x5, x5, x11
   22000:	orr	x4, x4, x10
   22004:	orr	x7, x7, x8
   22008:	orr	x6, x6, x9
   2200c:	subs	w2, w2, #0x1
   22010:	b.eq	21584 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   22014:	orr	x8, x0, x1
   22018:	cbnz	x8, 21f94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x31bc>
   2201c:	mov	w9, #0x1                   	// #1
   22020:	b	21ab0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   22024:	rbit	x8, x1
   22028:	rbit	x9, x0
   2202c:	clz	x8, x8
   22030:	cmp	x0, #0x0
   22034:	clz	x9, x9
   22038:	add	w8, w8, #0x40
   2203c:	csel	w8, w8, w9, eq	// eq = none
   22040:	subs	x12, x0, #0x1
   22044:	sub	w10, w8, #0x40
   22048:	sbc	x11, x1, xzr
   2204c:	cmp	w10, #0x0
   22050:	lsl	x8, x3, x8
   22054:	lsl	x9, x3, x10
   22058:	csel	x8, xzr, x8, ge	// ge = tcont
   2205c:	csel	x9, x9, xzr, ge	// ge = tcont
   22060:	and	x0, x0, x12
   22064:	and	x1, x1, x11
   22068:	orr	x5, x5, x8
   2206c:	orr	x4, x4, x9
   22070:	orr	x7, x7, x8
   22074:	orr	x6, x6, x9
   22078:	subs	w2, w2, #0x1
   2207c:	b.eq	21584 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   22080:	orr	x8, x0, x1
   22084:	cbnz	x8, 22024 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x324c>
   22088:	mov	w9, #0x1                   	// #1
   2208c:	b	21ab0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   22090:	cbnz	w21, 2211c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3344>
   22094:	rbit	x8, x1
   22098:	rbit	x9, x0
   2209c:	clz	x8, x8
   220a0:	cmp	x0, #0x0
   220a4:	clz	x9, x9
   220a8:	add	w8, w8, #0x40
   220ac:	csel	w8, w8, w9, eq	// eq = none
   220b0:	subs	x15, x0, #0x1
   220b4:	sub	w9, w8, #0x40
   220b8:	sub	w12, w8, #0x3e
   220bc:	sbc	x14, x1, xzr
   220c0:	lsl	x11, x3, x8
   220c4:	cmp	w9, #0x0
   220c8:	add	w8, w8, #0x2
   220cc:	lsl	x10, x3, x9
   220d0:	csel	x11, xzr, x11, ge	// ge = tcont
   220d4:	csel	x10, x10, xzr, ge	// ge = tcont
   220d8:	cmp	w12, #0x0
   220dc:	lsl	x9, x3, x12
   220e0:	csel	x9, x9, xzr, ge	// ge = tcont
   220e4:	lsl	x8, x3, x8
   220e8:	csel	x8, xzr, x8, ge	// ge = tcont
   220ec:	and	x0, x0, x15
   220f0:	and	x1, x1, x14
   220f4:	orr	x5, x5, x11
   220f8:	orr	x4, x4, x10
   220fc:	orr	x7, x7, x8
   22100:	orr	x6, x6, x9
   22104:	subs	w2, w2, #0x1
   22108:	b.eq	21584 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   2210c:	orr	x8, x0, x1
   22110:	cbnz	x8, 22094 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32bc>
   22114:	mov	w9, #0x1                   	// #1
   22118:	b	21ab0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   2211c:	rbit	x8, x1
   22120:	rbit	x9, x0
   22124:	clz	x8, x8
   22128:	cmp	x0, #0x0
   2212c:	clz	x9, x9
   22130:	add	w8, w8, #0x40
   22134:	csel	w8, w8, w9, eq	// eq = none
   22138:	subs	x15, x0, #0x1
   2213c:	sub	w9, w8, #0x40
   22140:	sub	w12, w8, #0x3e
   22144:	sbc	x14, x1, xzr
   22148:	lsl	x11, x3, x8
   2214c:	cmp	w9, #0x0
   22150:	add	w8, w8, #0x2
   22154:	csel	x11, xzr, x11, ge	// ge = tcont
   22158:	lsl	x10, x3, x9
   2215c:	csel	x10, x10, xzr, ge	// ge = tcont
   22160:	cmp	w12, #0x0
   22164:	lsl	x9, x3, x12
   22168:	csel	x9, x9, xzr, ge	// ge = tcont
   2216c:	lsl	x8, x3, x8
   22170:	csel	x8, xzr, x8, ge	// ge = tcont
   22174:	orr	x8, x8, x11
   22178:	orr	x9, x9, x10
   2217c:	and	x0, x0, x15
   22180:	and	x1, x1, x14
   22184:	orr	x5, x5, x11
   22188:	orr	x4, x4, x10
   2218c:	orr	x7, x7, x8
   22190:	orr	x6, x6, x9
   22194:	subs	w2, w2, #0x1
   22198:	b.eq	21584 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27ac>  // b.none
   2219c:	orr	x8, x0, x1
   221a0:	cbnz	x8, 2211c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3344>
   221a4:	mov	w9, #0x1                   	// #1
   221a8:	b	21ab0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>
   221ac:	str	w1, [x0, #32]
   221b0:	str	w4, [x0, #36]
   221b4:	b	218e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b10>
   221b8:	str	w1, [x0, #24]
   221bc:	str	w4, [x0, #28]
   221c0:	b	219d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c00>
   221c4:	ldr	x1, [x29, #248]
   221c8:	str	w0, [x2, #4]
   221cc:	ldr	w0, [x1, #2128]
   221d0:	add	w0, w0, #0x1
   221d4:	str	w0, [x1, #2128]
   221d8:	b	20f58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2180>
   221dc:	ldr	x1, [x29, #248]
   221e0:	str	w0, [x2, #4]
   221e4:	ldr	w0, [x1, #2128]
   221e8:	add	w0, w0, #0x1
   221ec:	str	w0, [x1, #2128]
   221f0:	b	20c94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ebc>
   221f4:	ldr	x8, [x29, #216]
   221f8:	mov	x10, x6
   221fc:	mov	x16, x5
   22200:	mov	x0, #0x0                   	// #0
   22204:	mov	x1, #0x0                   	// #0
   22208:	mov	x18, #0x1                   	// #1
   2220c:	ldp	x13, x17, [x8, #64]
   22210:	rbit	x3, x16
   22214:	rbit	x4, x10
   22218:	clz	x3, x3
   2221c:	cmp	x10, #0x0
   22220:	clz	x4, x4
   22224:	add	w3, w3, #0x40
   22228:	csel	w3, w3, w4, eq	// eq = none
   2222c:	subs	x7, x10, #0x1
   22230:	sub	w4, w3, #0x40
   22234:	sub	w12, w3, #0x3e
   22238:	sbc	x14, x16, xzr
   2223c:	cmp	w4, #0x0
   22240:	lsl	x9, x18, x4
   22244:	csel	x9, x9, xzr, ge	// ge = tcont
   22248:	lsl	x11, x18, x3
   2224c:	csel	x11, xzr, x11, ge	// ge = tcont
   22250:	cmp	w12, #0x0
   22254:	lsl	x4, x18, x12
   22258:	add	w3, w3, #0x2
   2225c:	csel	x4, x4, xzr, ge	// ge = tcont
   22260:	orr	x4, x4, x9
   22264:	fmov	d0, x4
   22268:	lsl	x3, x18, x3
   2226c:	csel	x3, xzr, x3, ge	// ge = tcont
   22270:	orr	x3, x3, x11
   22274:	cnt	v3.8b, v0.8b
   22278:	fmov	d0, x3
   2227c:	and	x7, x10, x7
   22280:	and	x14, x16, x14
   22284:	and	x12, x13, x3
   22288:	and	x15, x17, x4
   2228c:	cnt	v2.8b, v0.8b
   22290:	mov	x10, x7
   22294:	mov	x16, x14
   22298:	orr	x12, x12, x15
   2229c:	cbnz	x12, 222fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3524>
   222a0:	ldp	x12, x15, [x8, #48]
   222a4:	addv	b3, v3.8b
   222a8:	addv	b2, v2.8b
   222ac:	and	x4, x15, x4
   222b0:	fmov	d0, x4
   222b4:	and	x3, x12, x3
   222b8:	cnt	v1.8b, v0.8b
   222bc:	fmov	d0, x3
   222c0:	umov	w3, v3.b[0]
   222c4:	cnt	v0.8b, v0.8b
   222c8:	umov	w4, v2.b[0]
   222cc:	addv	b1, v1.8b
   222d0:	and	x3, x3, #0xff
   222d4:	addv	b0, v0.8b
   222d8:	add	w4, w3, w4, uxtb
   222dc:	umov	w12, v1.b[0]
   222e0:	umov	w3, v0.b[0]
   222e4:	and	x12, x12, #0xff
   222e8:	add	w3, w12, w3, uxtb
   222ec:	cmp	w4, w3
   222f0:	b.ne	222fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3524>  // b.any
   222f4:	orr	x0, x0, x11
   222f8:	orr	x1, x1, x9
   222fc:	orr	x7, x7, x14
   22300:	cbnz	x7, 22210 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3438>
   22304:	bic	x6, x6, x0
   22308:	bic	x5, x5, x1
   2230c:	b	1f1bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   22310:	ldr	x0, [x29, #152]
   22314:	mov	x12, x6
   22318:	ldr	x10, [x29, #216]
   2231c:	mov	x14, x5
   22320:	mov	x1, #0x0                   	// #0
   22324:	mov	x15, #0x1                   	// #1
   22328:	ldr	x16, [x0, #4736]
   2232c:	ldr	x17, [x0, #4744]
   22330:	mov	x0, #0x0                   	// #0
   22334:	rbit	x3, x14
   22338:	rbit	x4, x12
   2233c:	clz	x3, x3
   22340:	cmp	x12, #0x0
   22344:	clz	x4, x4
   22348:	add	w3, w3, #0x40
   2234c:	csel	w3, w3, w4, eq	// eq = none
   22350:	subs	x4, x12, #0x1
   22354:	sub	w7, w3, #0x40
   22358:	sbc	x13, x14, xzr
   2235c:	cmp	w7, #0x0
   22360:	lsl	x3, x15, x3
   22364:	lsl	x11, x15, x7
   22368:	csel	x11, x11, xzr, ge	// ge = tcont
   2236c:	fmov	d0, x11
   22370:	csel	x3, xzr, x3, ge	// ge = tcont
   22374:	and	x4, x12, x4
   22378:	and	x13, x14, x13
   2237c:	cnt	v3.8b, v0.8b
   22380:	fmov	d0, x3
   22384:	and	x7, x3, x16
   22388:	and	x8, x11, x17
   2238c:	mov	x12, x4
   22390:	cnt	v2.8b, v0.8b
   22394:	mov	x14, x13
   22398:	orr	x7, x7, x8
   2239c:	cbnz	x7, 223fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3624>
   223a0:	ldp	x7, x8, [x10, #48]
   223a4:	addv	b3, v3.8b
   223a8:	addv	b2, v2.8b
   223ac:	and	x8, x8, x11
   223b0:	fmov	d0, x8
   223b4:	and	x7, x7, x3
   223b8:	cnt	v1.8b, v0.8b
   223bc:	fmov	d0, x7
   223c0:	umov	w7, v3.b[0]
   223c4:	cnt	v0.8b, v0.8b
   223c8:	umov	w8, v2.b[0]
   223cc:	addv	b1, v1.8b
   223d0:	and	x7, x7, #0xff
   223d4:	addv	b0, v0.8b
   223d8:	add	w8, w7, w8, uxtb
   223dc:	umov	w9, v1.b[0]
   223e0:	umov	w7, v0.b[0]
   223e4:	and	x9, x9, #0xff
   223e8:	add	w7, w9, w7, uxtb
   223ec:	cmp	w8, w7
   223f0:	b.ne	223fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3624>  // b.any
   223f4:	orr	x0, x0, x3
   223f8:	orr	x1, x1, x11
   223fc:	orr	x4, x4, x13
   22400:	cbnz	x4, 22334 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x355c>
   22404:	bic	x6, x6, x0
   22408:	bic	x5, x5, x1
   2240c:	b	1f1bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   22410:	str	wzr, [x29, #116]
   22414:	b	216a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28d0>
   22418:	ldr	x10, [x29, #216]
   2241c:	mov	x18, x6
   22420:	mov	x22, x5
   22424:	mov	x0, #0x0                   	// #0
   22428:	mov	x1, #0x0                   	// #0
   2242c:	mov	x12, #0x1                   	// #1
   22430:	ldp	x13, x17, [x10, #64]
   22434:	rbit	x3, x22
   22438:	rbit	x4, x18
   2243c:	clz	x3, x3
   22440:	cmp	x18, #0x0
   22444:	clz	x4, x4
   22448:	add	w3, w3, #0x40
   2244c:	csel	w3, w3, w4, eq	// eq = none
   22450:	subs	x14, x18, #0x1
   22454:	sub	w4, w3, #0x40
   22458:	sub	w15, w3, #0x3e
   2245c:	sbc	x8, x22, xzr
   22460:	add	w7, w3, #0x2
   22464:	cmp	w4, #0x0
   22468:	sub	w16, w3, #0x3f
   2246c:	lsl	x9, x12, x4
   22470:	csel	x9, x9, xzr, ge	// ge = tcont
   22474:	lsl	x11, x12, x3
   22478:	csel	x11, xzr, x11, ge	// ge = tcont
   2247c:	cmp	w15, #0x0
   22480:	lsl	x4, x12, x15
   22484:	lsl	x7, x12, x7
   22488:	csel	x4, x4, xzr, ge	// ge = tcont
   2248c:	csel	x7, xzr, x7, ge	// ge = tcont
   22490:	cmp	w16, #0x0
   22494:	add	w3, w3, #0x1
   22498:	lsl	x15, x12, x16
   2249c:	csel	x15, x15, xzr, ge	// ge = tcont
   224a0:	and	x14, x18, x14
   224a4:	orr	x4, x4, x15
   224a8:	lsl	x3, x12, x3
   224ac:	orr	x4, x4, x9
   224b0:	csel	x3, xzr, x3, ge	// ge = tcont
   224b4:	fmov	d0, x4
   224b8:	orr	x3, x7, x3
   224bc:	orr	x3, x3, x11
   224c0:	and	x8, x22, x8
   224c4:	cnt	v3.8b, v0.8b
   224c8:	fmov	d0, x3
   224cc:	and	x7, x13, x3
   224d0:	and	x15, x17, x4
   224d4:	cnt	v2.8b, v0.8b
   224d8:	mov	x18, x14
   224dc:	mov	x22, x8
   224e0:	orr	x7, x7, x15
   224e4:	cbnz	x7, 22544 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x376c>
   224e8:	ldp	x7, x15, [x10, #48]
   224ec:	addv	b3, v3.8b
   224f0:	addv	b2, v2.8b
   224f4:	and	x4, x15, x4
   224f8:	fmov	d0, x4
   224fc:	and	x3, x7, x3
   22500:	cnt	v1.8b, v0.8b
   22504:	fmov	d0, x3
   22508:	umov	w4, v3.b[0]
   2250c:	cnt	v0.8b, v0.8b
   22510:	umov	w3, v2.b[0]
   22514:	addv	b1, v1.8b
   22518:	and	x4, x4, #0xff
   2251c:	addv	b0, v0.8b
   22520:	add	w3, w4, w3, uxtb
   22524:	umov	w7, v1.b[0]
   22528:	umov	w4, v0.b[0]
   2252c:	and	x7, x7, #0xff
   22530:	add	w4, w7, w4, uxtb
   22534:	cmp	w4, w3
   22538:	b.ne	22544 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x376c>  // b.any
   2253c:	orr	x0, x0, x11
   22540:	orr	x1, x1, x9
   22544:	orr	x8, x14, x8
   22548:	cbnz	x8, 22434 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x365c>
   2254c:	bic	x6, x6, x0
   22550:	bic	x5, x5, x1
   22554:	b	1f1bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3e4>
   22558:	ldr	x8, [x29, #216]
   2255c:	mov	x10, x6
   22560:	mov	x16, x5
   22564:	mov	x0, #0x0                   	// #0
   22568:	mov	x1, #0x0                   	// #0
   2256c:	mov	x18, #0x1                   	// #1
   22570:	ldp	x13, x17, [x8, #64]
   22574:	rbit	x3, x16
   22578:	rbit	x4, x10
   2257c:	clz	x3, x3
   22580:	cmp	x10, #0x0
   22584:	clz	x4, x4
   22588:	add	w3, w3, #0x40
   2258c:	csel	w3, w3, w4, eq	// eq = none
   22590:	subs	x7, x10, #0x1
   22594:	sub	w4, w3, #0x40
   22598:	sub	w12, w3, #0x3f
   2259c:	sbc	x14, x16, xzr
   225a0:	cmp	w4, #0x0
   225a4:	lsl	x9, x18, x4
   225a8:	csel	x9, x9, xzr, ge	// ge = tcont
   225ac:	lsl	x11, x18, x3
   225b0:	csel	x11, xzr, x11, ge	// ge = tcont
   225b4:	cmp	w12, #0x0
   225b8:	lsl	x4, x18, x12
   225bc:	add	w3, w3, #0x1
   225c0:	csel	x4, x4, xzr, ge	// ge = tcont
   225c4:	orr	x4, x4, x9
   225c8:	fmov	d0, x4
   225cc:	lsl	x3, x18, x3
   225d0:	csel	x3, xzr, x3, ge	// ge = tcont
   225d4:	orr	x3, x3, x11
   225d8:	cnt	v3.8b, v0.8b
   225dc:	fmov	d0, x3
   225e0:	and	x7, x10, x7
   225e4:	and	x14, x16, x14
   225e8:	and	x12, x13, x3
   225ec:	and	x15, x17, x4
   225f0:	cnt	v2.8b, v0.8b
   225f4:	mov	x10, x7
   225f8:	mov	x16, x14
   225fc:	orr	x12, x12, x15
   22600:	cbnz	x12, 22660 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3888>
   22604:	ldp	x12, x15, [x8, #48]
   22608:	addv	b3, v3.8b
   2260c:	addv	b2, v2.8b
   22610:	and	x4, x15, x4
   22614:	fmov	d0, x4
   22618:	and	x3, x12, x3
   2261c:	cnt	v1.8b, v0.8b
   22620:	fmov	d0, x3
   22624:	umov	w3, v3.b[0]
   22628:	cnt	v0.8b, v0.8b
   2262c:	umov	w4, v2.b[0]
   22630:	addv	b1, v1.8b
   22634:	and	x3, x3, #0xff
   22638:	addv	b0, v0.8b
   2263c:	add	w4, w3, w4, uxtb
   22640:	umov	w12, v1.b[0]
   22644:	umov	w3, v0.b[0]
   22648:	and	x12, x12, #0xff
   2264c:	add	w3, w12, w3, uxtb
   22650:	cmp	w4, w3
   22654:	b.ne	22660 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3888>  // b.any
   22658:	orr	x0, x0, x11
   2265c:	orr	x1, x1, x9
   22660:	orr	x7, x7, x14
   22664:	cbnz	x7, 22574 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x379c>
   22668:	b	1f1b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3dc>
   2266c:	nop
