000000000001a2f0 <simpler::hbg::prg::Executor::boot()>:
   1a2f0:	sub	sp, sp, #0x30
   1a2f4:	add	x1, x0, #0x6c0
   1a2f8:	mvni	v0.2s, #0x0
   1a2fc:	mov	w3, #0xffffffff            	// #-1
   1a300:	stp	x29, x30, [sp, #32]
   1a304:	add	x29, sp, #0x20
   1a308:	ldr	x7, [x0, #8]
   1a30c:	stp	xzr, xzr, [x1]
   1a310:	stp	xzr, xzr, [x1, #16]
   1a314:	stp	xzr, xzr, [x1, #32]
   1a318:	stp	xzr, xzr, [x1, #48]
   1a31c:	stp	xzr, xzr, [x1, #64]
   1a320:	stp	xzr, xzr, [x1, #80]
   1a324:	str	w3, [x0, #448]
   1a328:	str	d0, [x0, #1768]
   1a32c:	ldr	w4, [x7, #12]
   1a330:	str	w3, [x0, #512]
   1a334:	cbz	w4, 1a37c <simpler::hbg::prg::Executor::boot()+0x8c>
   1a338:	add	w4, w4, w3
   1a33c:	add	x5, x0, #0x300
   1a340:	mov	w6, #0xc0                  	// #192
   1a344:	ldr	x2, [x0, #144]
   1a348:	add	x1, x0, #0x240
   1a34c:	umaddl	x4, w4, w6, x5
   1a350:	stp	xzr, xzr, [x2]
   1a354:	add	x1, x1, #0xc0
   1a358:	stp	xzr, xzr, [x2, #16]
   1a35c:	add	x2, x2, #0x40
   1a360:	stp	xzr, xzr, [x2, #-32]
   1a364:	stp	xzr, xzr, [x2, #-16]
   1a368:	stur	w3, [x1, #-192]
   1a36c:	stur	w3, [x1, #-128]
   1a370:	stur	w3, [x1, #-64]
   1a374:	cmp	x4, x1
   1a378:	b.ne	1a350 <simpler::hbg::prg::Executor::boot()+0x60>  // b.any
   1a37c:	add	x1, x0, #0xc0
   1a380:	str	wzr, [x1]
   1a384:	ldr	w2, [x0, #172]
   1a388:	add	x3, x0, #0x100
   1a38c:	ldr	w1, [x7, #44]
   1a390:	cmp	w1, w2
   1a394:	csel	w1, w1, w2, ls	// ls = plast
   1a398:	str	w1, [x3]
   1a39c:	add	x1, x0, #0x140
   1a3a0:	str	wzr, [x1]
   1a3a4:	add	x1, x0, #0x180
   1a3a8:	str	wzr, [x1]
   1a3ac:	add	x1, x0, #0x184
   1a3b0:	str	wzr, [x1]
   1a3b4:	ldr	w2, [x0, #176]
   1a3b8:	ldr	w3, [x7, #148]
   1a3bc:	ldr	x1, [x0, #8]
   1a3c0:	ldrb	w4, [x7, #28]
   1a3c4:	ldp	w5, w6, [x7, #16]
   1a3c8:	str	w2, [sp, #8]
   1a3cc:	str	w3, [sp, #16]
   1a3d0:	adrp	x2, 3d000 <simpler_aicpu_init::__FUNCTION__+0x1d90>
   1a3d4:	mov	w3, #0x54                  	// #84
   1a3d8:	add	x2, x2, #0xd62
   1a3dc:	ldr	w7, [x0, #168]
   1a3e0:	ldr	w0, [x1, #12]
   1a3e4:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x1d90>
   1a3e8:	str	w0, [sp]
   1a3ec:	add	x1, x1, #0xd78
   1a3f0:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0xca8>
   1a3f4:	add	x0, x0, #0x1c0
   1a3f8:	bl	17b90 <unified_log_info>
   1a3fc:	ldp	x29, x30, [sp, #32]
   1a400:	add	sp, sp, #0x30
   1a404:	ret
000000000001a408 <simpler::hbg::prg::Executor::initialize(unsigned int)>:
   1a408:	stp	x29, x30, [sp, #-48]!
   1a40c:	mov	x2, #0x140                 	// #320
   1a410:	mov	x29, sp
   1a414:	stp	x19, x20, [sp, #16]
   1a418:	mov	x19, x0
   1a41c:	stp	x21, x22, [sp, #32]
   1a420:	mov	w21, w1
   1a424:	add	x0, x21, x21, lsl #2
   1a428:	adrp	x1, 41000 <aicpu_execute::__FUNCTION__+0xca8>
   1a42c:	add	x0, x19, x0, lsl #6
   1a430:	add	x1, x1, #0x1c0
   1a434:	add	x1, x1, #0x40
   1a438:	add	x0, x0, #0x740
   1a43c:	bl	8f50 <memcpy@plt>
   1a440:	ldr	x22, [x19, #8]
   1a444:	mov	x20, x21
   1a448:	ldr	w0, [x22, #12]
   1a44c:	cmp	w21, w0
   1a450:	b.cs	1a484 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x7c>  // b.hs, b.nlast
   1a454:	ldr	w1, [x22, #112]
   1a458:	lsl	x21, x21, #1
   1a45c:	ldr	x0, [x19, #104]
   1a460:	mov	w2, w1
   1a464:	mul	x21, x21, x2
   1a468:	cbz	w1, 1a484 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x7c>
   1a46c:	sub	w2, w1, #0x1
   1a470:	add	x0, x0, x21
   1a474:	add	x2, x2, #0x1
   1a478:	mov	w1, #0x0                   	// #0
   1a47c:	lsl	x2, x2, #1
   1a480:	bl	9070 <memset@plt>
   1a484:	ldr	w3, [x22, #44]
   1a488:	add	w1, w20, #0x1
   1a48c:	ldr	w0, [x19, #168]
   1a490:	umull	x2, w3, w20
   1a494:	umull	x1, w1, w3
   1a498:	udiv	x2, x2, x0
   1a49c:	udiv	x1, x1, x0
   1a4a0:	cmp	w2, w1
   1a4a4:	b.cs	1a668 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x260>  // b.hs, b.nlast
   1a4a8:	and	x0, x2, #0xffffffff
   1a4ac:	sub	w11, w1, #0x1
   1a4b0:	sub	w11, w11, w2
   1a4b4:	add	x14, x0, #0x1
   1a4b8:	lsl	x12, x0, #2
   1a4bc:	add	x11, x11, x14
   1a4c0:	add	x9, x12, x0
   1a4c4:	add	x13, x0, x0, lsl #1
   1a4c8:	add	x11, x11, x11, lsl #2
   1a4cc:	lsl	x9, x9, #2
   1a4d0:	lsl	x10, x0, #6
   1a4d4:	lsl	x13, x13, #3
   1a4d8:	lsl	x11, x11, #2
   1a4dc:	mov	w8, #0x24                  	// #36
   1a4e0:	mov	w15, #0x1                   	// #1
   1a4e4:	ldr	x2, [x19, #24]
   1a4e8:	ldr	x1, [x19, #136]
   1a4ec:	add	x2, x2, x9
   1a4f0:	ldr	x3, [x19, #112]
   1a4f4:	add	x4, x1, x10
   1a4f8:	str	xzr, [x1, x10]
   1a4fc:	ldr	w1, [x2, #16]
   1a500:	cmp	w1, #0x0
   1a504:	cset	w1, eq	// eq = none
   1a508:	str	w1, [x4, #8]
   1a50c:	strb	wzr, [x3, x0]
   1a510:	ldr	x4, [x19, #64]
   1a514:	cbz	x4, 1a608 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x200>
   1a518:	add	x4, x4, x13
   1a51c:	ldr	w0, [x2, #12]
   1a520:	mov	w6, #0xffffffff            	// #-1
   1a524:	ldr	w7, [x4, #4]
   1a528:	sub	w0, w0, #0x1
   1a52c:	add	w5, w7, w0
   1a530:	cmn	w0, #0x1
   1a534:	b.eq	1a568 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x160>  // b.none
   1a538:	ldr	x1, [x19, #32]
   1a53c:	ldr	w3, [x2, #8]
   1a540:	ldr	x16, [x19, #96]
   1a544:	add	w3, w0, w3
   1a548:	umaddl	x1, w5, w8, x1
   1a54c:	ldr	w1, [x1, #20]
   1a550:	cbz	w1, 1a5e8 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1e0>
   1a554:	str	w1, [x16, x3, lsl #2]
   1a558:	sub	w0, w0, #0x1
   1a55c:	add	w5, w7, w0
   1a560:	cmn	w0, #0x1
   1a564:	b.ne	1a538 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x130>  // b.any
   1a568:	ldr	w0, [x4, #16]
   1a56c:	cbz	w0, 1a5b8 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1b0>
   1a570:	ldp	x16, x5, [x19, #88]
   1a574:	mov	w3, #0x0                   	// #0
   1a578:	ldr	w1, [x4, #12]
   1a57c:	ldr	w0, [x2, #8]
   1a580:	add	w1, w3, w1
   1a584:	add	w3, w3, #0x1
   1a588:	lsl	x1, x1, #3
   1a58c:	sub	w0, w0, w7
   1a590:	add	x17, x16, x1
   1a594:	ldr	w1, [x16, x1]
   1a598:	ldr	w17, [x17, #4]
   1a59c:	add	w0, w0, w1
   1a5a0:	ldr	w1, [x5, x0, lsl #2]
   1a5a4:	add	w1, w1, w17
   1a5a8:	str	w1, [x5, x0, lsl #2]
   1a5ac:	ldr	w0, [x4, #16]
   1a5b0:	cmp	w0, w3
   1a5b4:	b.hi	1a578 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x170>  // b.pmore
   1a5b8:	ldr	x1, [x19, #120]
   1a5bc:	add	x9, x9, #0x14
   1a5c0:	add	x10, x10, #0x40
   1a5c4:	mov	x0, x14
   1a5c8:	add	x13, x13, #0x18
   1a5cc:	cmp	x9, x11
   1a5d0:	str	w6, [x1, x12]
   1a5d4:	add	x12, x12, #0x4
   1a5d8:	b.eq	1a668 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x260>  // b.none
   1a5dc:	add	x14, x14, #0x1
   1a5e0:	b	1a4e4 <simpler::hbg::prg::Executor::initialize(unsigned int)+0xdc>
   1a5e4:	nop
   1a5e8:	str	w15, [x16, x3, lsl #2]
   1a5ec:	ldr	x3, [x19, #128]
   1a5f0:	ldr	w1, [x2, #8]
   1a5f4:	add	w1, w0, w1
   1a5f8:	str	w6, [x3, x1, lsl #2]
   1a5fc:	mov	w6, w5
   1a600:	b	1a528 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x120>
   1a604:	nop
   1a608:	ldr	x1, [x19, #24]
   1a60c:	mov	w6, #0xffffffff            	// #-1
   1a610:	ldr	w0, [x2, #12]
   1a614:	add	x1, x1, x9
   1a618:	ldr	w16, [x1, #8]
   1a61c:	b	1a654 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x24c>
   1a620:	ldr	x3, [x19, #32]
   1a624:	ldr	w1, [x2, #8]
   1a628:	ldr	x7, [x19, #96]
   1a62c:	add	w1, w0, w1
   1a630:	ldr	x5, [x19, #128]
   1a634:	umaddl	x3, w4, w8, x3
   1a638:	ldr	w3, [x3, #20]
   1a63c:	add	w3, w3, #0x1
   1a640:	str	w3, [x7, x1, lsl #2]
   1a644:	ldr	w1, [x2, #8]
   1a648:	add	w1, w0, w1
   1a64c:	str	w6, [x5, x1, lsl #2]
   1a650:	mov	w6, w4
   1a654:	sub	w0, w0, #0x1
   1a658:	add	w4, w0, w16
   1a65c:	cmn	w0, #0x1
   1a660:	b.ne	1a620 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x218>  // b.any
   1a664:	b	1a5b8 <simpler::hbg::prg::Executor::initialize(unsigned int)+0x1b0>
   1a668:	ldp	x19, x20, [sp, #16]
   1a66c:	ldp	x21, x22, [sp, #32]
   1a670:	ldp	x29, x30, [sp], #48
   1a674:	ret
000000000001a678 <simpler::hbg::prg::Executor::reader() const>:
   1a678:	ldr	x0, [x0, #8]
   1a67c:	ldp	w2, w1, [x0, #140]
   1a680:	add	x0, x0, x2
   1a684:	ret
000000000001a688 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)>:
   1a688:	stp	x29, x30, [sp, #-48]!
   1a68c:	mov	x3, x0
   1a690:	movi	v0.4s, #0x0
   1a694:	mov	x29, sp
   1a698:	stp	x19, x20, [sp, #16]
   1a69c:	str	x1, [x3], #8
   1a6a0:	stp	xzr, xzr, [x0, #8]
   1a6a4:	stp	xzr, xzr, [x3, #16]
   1a6a8:	stp	xzr, xzr, [x3, #32]
   1a6ac:	stp	xzr, xzr, [x3, #48]
   1a6b0:	stp	xzr, xzr, [x3, #64]
   1a6b4:	str	xzr, [x3, #80]
   1a6b8:	str	q0, [x0, #96]
   1a6bc:	str	q0, [x0, #112]
   1a6c0:	str	q0, [x0, #128]
   1a6c4:	str	q0, [x0, #144]
   1a6c8:	ldr	w4, [x2, #196]
   1a6cc:	ldr	x20, [x2, #200]
   1a6d0:	str	xzr, [x0, #160]
   1a6d4:	cbz	w4, 1a6f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x70>
   1a6d8:	tst	x20, #0x3f
   1a6dc:	b.eq	1a710 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x88>  // b.none
   1a6e0:	mov	w19, #0x0                   	// #0
   1a6e4:	mov	w0, w19
   1a6e8:	ldp	x19, x20, [sp, #16]
   1a6ec:	ldp	x29, x30, [sp], #48
   1a6f0:	ret
   1a6f4:	nop
   1a6f8:	cmp	x20, #0x0
   1a6fc:	cset	w19, eq	// eq = none
   1a700:	mov	w0, w19
   1a704:	ldp	x19, x20, [sp, #16]
   1a708:	ldp	x29, x30, [sp], #48
   1a70c:	ret
   1a710:	cmp	x20, #0x0
   1a714:	mov	w6, w4
   1a718:	cset	w19, eq	// eq = none
   1a71c:	cmp	x6, #0xab
   1a720:	cset	w5, ls	// ls = plast
   1a724:	orr	w19, w19, w5
   1a728:	cbnz	w19, 1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a72c:	ldr	w5, [x20]
   1a730:	cmp	w5, #0x3
   1a734:	b.ne	1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.any
   1a738:	ldr	w5, [x20, #4]
   1a73c:	cmp	w5, #0xab
   1a740:	b.ls	1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.plast
   1a744:	cmp	x6, w5, uxtw
   1a748:	b.cc	1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.lo, b.ul, b.last
   1a74c:	ldr	w7, [x20, #12]
   1a750:	cbz	w7, 1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a754:	ldr	w9, [x20, #148]
   1a758:	cbz	w9, 1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a75c:	ldr	w8, [x20, #44]
   1a760:	cmp	w9, w8
   1a764:	b.hi	1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.pmore
   1a768:	ldr	w10, [x20, #52]
   1a76c:	ldr	w9, [x20, #76]
   1a770:	mov	w14, w10
   1a774:	umull	x17, w7, w10
   1a778:	cmp	x17, x9
   1a77c:	b.ne	1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.any
   1a780:	ldr	w11, [x20, #144]
   1a784:	cbz	w11, 1a7ac <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x124>
   1a788:	ldr	w9, [x20, #140]
   1a78c:	cmp	w9, #0xab
   1a790:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a794:	b.cc	1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.lo, b.ul, b.last
   1a798:	sub	w12, w5, w9
   1a79c:	cmp	w11, w12
   1a7a0:	b.hi	1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>  // b.pmore
   1a7a4:	add	x9, x20, w9, uxtw
   1a7a8:	cbz	x9, 1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a7ac:	ldp	w9, w18, [x20, #32]
   1a7b0:	str	x21, [x29, #32]
   1a7b4:	str	x20, [x0, #8]
   1a7b8:	cmp	w9, #0xab
   1a7bc:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a7c0:	b.cs	1a8d4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x24c>  // b.hs, b.nlast
   1a7c4:	mov	x12, #0x0                   	// #0
   1a7c8:	ldr	w9, [x20, #40]
   1a7cc:	str	x12, [x3, #8]
   1a7d0:	cmp	w9, #0xab
   1a7d4:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a7d8:	b.cs	1a8f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x270>  // b.hs, b.nlast
   1a7dc:	mov	x13, #0x0                   	// #0
   1a7e0:	ldr	w9, [x20, #48]
   1a7e4:	str	x13, [x3, #16]
   1a7e8:	cmp	w9, #0xab
   1a7ec:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a7f0:	b.cs	1a91c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x294>  // b.hs, b.nlast
   1a7f4:	mov	x14, #0x0                   	// #0
   1a7f8:	ldp	w9, w15, [x20, #56]
   1a7fc:	str	x14, [x3, #24]
   1a800:	cmp	w9, #0xab
   1a804:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a808:	b.cs	1a940 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2b8>  // b.hs, b.nlast
   1a80c:	mov	x15, #0x0                   	// #0
   1a810:	ldp	w9, w16, [x20, #64]
   1a814:	str	x15, [x3, #32]
   1a818:	cmp	w9, #0xab
   1a81c:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a820:	b.cs	1a8b4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x22c>  // b.hs, b.nlast
   1a824:	mov	x16, #0x0                   	// #0
   1a828:	ldr	w9, [x20, #72]
   1a82c:	str	x16, [x3, #40]
   1a830:	cmp	w9, #0xab
   1a834:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a838:	b.cs	1a960 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2d8>  // b.hs, b.nlast
   1a83c:	mov	x17, #0x0                   	// #0
   1a840:	ldr	w21, [x20, #84]
   1a844:	str	x17, [x3, #48]
   1a848:	cbz	w21, 1a9e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x358>
   1a84c:	ldr	w9, [x20, #80]
   1a850:	str	x22, [x29, #40]
   1a854:	cmp	w9, #0xab
   1a858:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a85c:	b.cs	1a9bc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x334>  // b.hs, b.nlast
   1a860:	mov	x18, #0x0                   	// #0
   1a864:	ldp	w9, w11, [x20, #88]
   1a868:	str	x18, [x3, #56]
   1a86c:	cmp	w9, #0xab
   1a870:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a874:	b.cs	1a97c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x2f4>  // b.hs, b.nlast
   1a878:	mov	x10, #0x0                   	// #0
   1a87c:	ldp	w9, w22, [x20, #96]
   1a880:	str	x10, [x3, #64]
   1a884:	cmp	w9, #0xab
   1a888:	ccmp	w5, w9, #0x0, hi	// hi = pmore
   1a88c:	b.cs	1a99c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x314>  // b.hs, b.nlast
   1a890:	mov	x9, #0x0                   	// #0
   1a894:	ldr	w11, [x20, #104]
   1a898:	str	x9, [x3, #72]
   1a89c:	cmp	w11, #0xab
   1a8a0:	ccmp	w5, w11, #0x0, hi	// hi = pmore
   1a8a4:	b.cs	1ac14 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58c>  // b.hs, b.nlast
   1a8a8:	ldp	x21, x22, [x29, #32]
   1a8ac:	str	xzr, [x3, #80]
   1a8b0:	b	1a6e4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c>
   1a8b4:	sub	w11, w5, w9
   1a8b8:	lsr	x11, x11, #2
   1a8bc:	cmp	x11, w16, uxtw
   1a8c0:	b.cc	1a824 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x19c>  // b.lo, b.ul, b.last
   1a8c4:	add	x16, x20, w9, uxtw
   1a8c8:	tst	x9, #0x3
   1a8cc:	csel	x16, x16, xzr, eq	// eq = none
   1a8d0:	b	1a828 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1a0>
   1a8d4:	sub	w11, w5, w9
   1a8d8:	mov	x12, #0x14                  	// #20
   1a8dc:	udiv	x11, x11, x12
   1a8e0:	cmp	x11, w18, uxtw
   1a8e4:	b.cc	1a7c4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x13c>  // b.lo, b.ul, b.last
   1a8e8:	add	x12, x20, w9, uxtw
   1a8ec:	tst	x9, #0x3
   1a8f0:	csel	x12, x12, xzr, eq	// eq = none
   1a8f4:	b	1a7c8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x140>
   1a8f8:	sub	w11, w5, w9
   1a8fc:	mov	x13, #0x14                  	// #20
   1a900:	udiv	x11, x11, x13
   1a904:	cmp	x11, w8, uxtw
   1a908:	b.cc	1a7dc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x154>  // b.lo, b.ul, b.last
   1a90c:	add	x13, x20, w9, uxtw
   1a910:	tst	x9, #0x3
   1a914:	csel	x13, x13, xzr, eq	// eq = none
   1a918:	b	1a7e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x158>
   1a91c:	sub	w11, w5, w9
   1a920:	mov	x15, #0x24                  	// #36
   1a924:	udiv	x11, x11, x15
   1a928:	cmp	x14, x11
   1a92c:	b.hi	1a7f4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x16c>  // b.pmore
   1a930:	add	x14, x20, w9, uxtw
   1a934:	tst	x9, #0x3
   1a938:	csel	x14, x14, xzr, eq	// eq = none
   1a93c:	b	1a7f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x170>
   1a940:	sub	w11, w5, w9
   1a944:	lsr	x11, x11, #2
   1a948:	cmp	x11, w15, uxtw
   1a94c:	b.cc	1a80c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x184>  // b.lo, b.ul, b.last
   1a950:	add	x15, x20, w9, uxtw
   1a954:	tst	x9, #0x3
   1a958:	csel	x15, x15, xzr, eq	// eq = none
   1a95c:	b	1a810 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x188>
   1a960:	sub	w11, w5, w9
   1a964:	cmp	x17, x11, lsr #4
   1a968:	b.hi	1a83c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1b4>  // b.pmore
   1a96c:	add	x17, x20, w9, uxtw
   1a970:	tst	x9, #0x7
   1a974:	csel	x17, x17, xzr, eq	// eq = none
   1a978:	b	1a840 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1b8>
   1a97c:	sub	w10, w5, w9
   1a980:	lsr	x10, x10, #3
   1a984:	cmp	x10, w11, uxtw
   1a988:	b.cc	1a878 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1f0>  // b.lo, b.ul, b.last
   1a98c:	tst	x9, #0x3
   1a990:	add	x9, x20, w9, uxtw
   1a994:	csel	x10, x9, xzr, eq	// eq = none
   1a998:	b	1a87c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1f4>
   1a99c:	sub	w11, w5, w9
   1a9a0:	lsr	x11, x11, #3
   1a9a4:	cmp	x11, w22, uxtw
   1a9a8:	b.cc	1a890 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x208>  // b.lo, b.ul, b.last
   1a9ac:	tst	x9, #0x3
   1a9b0:	add	x9, x20, w9, uxtw
   1a9b4:	csel	x9, x9, xzr, eq	// eq = none
   1a9b8:	b	1a894 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x20c>
   1a9bc:	sub	w10, w5, w9
   1a9c0:	mov	x11, #0x18                  	// #24
   1a9c4:	udiv	x10, x10, x11
   1a9c8:	cmp	x10, w21, uxtw
   1a9cc:	b.cc	1a860 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1d8>  // b.lo, b.ul, b.last
   1a9d0:	add	x18, x20, w9, uxtw
   1a9d4:	tst	x9, #0x3
   1a9d8:	csel	x18, x18, xzr, eq	// eq = none
   1a9dc:	b	1a864 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x1dc>
   1a9e0:	ldr	w9, [x20, #112]
   1a9e4:	str	xzr, [x3, #56]
   1a9e8:	cmp	w18, w9
   1a9ec:	b.eq	1a9f8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x370>  // b.none
   1a9f0:	ldr	x21, [x29, #32]
   1a9f4:	b	1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1a9f8:	ldr	w3, [x20, #116]
   1a9fc:	cmp	w10, w3
   1aa00:	b.ne	1a9f0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.any
   1aa04:	cmp	x14, #0x0
   1aa08:	ccmp	x15, #0x0, #0x4, ne	// ne = any
   1aa0c:	cset	w3, ne	// ne = any
   1aa10:	cmp	x13, #0x0
   1aa14:	ccmp	x12, #0x0, #0x4, ne	// ne = any
   1aa18:	csel	w3, w3, wzr, ne	// ne = any
   1aa1c:	cmp	x16, #0x0
   1aa20:	ccmp	x17, #0x0, #0x4, ne	// ne = any
   1aa24:	csel	w3, w3, wzr, ne	// ne = any
   1aa28:	cbz	w3, 1a9f0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>
   1aa2c:	cmp	w4, w5
   1aa30:	b.ne	1a9f0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.any
   1aa34:	ldr	w3, [x2, #208]
   1aa38:	ldr	w5, [x20, #8]
   1aa3c:	cmp	w5, w3
   1aa40:	b.ne	1a9f0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.any
   1aa44:	ands	w4, w4, #0x3f
   1aa48:	b.ne	1a9f0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.any
   1aa4c:	ldr	w2, [x2, #164]
   1aa50:	cmp	w8, w2
   1aa54:	b.ne	1a9f0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.any
   1aa58:	add	x2, x1, #0x60, lsl #12
   1aa5c:	add	x1, x1, #0x5c, lsl #12
   1aa60:	ldr	w3, [x2, #5056]
   1aa64:	ldr	w13, [x1, #15912]
   1aa68:	cmp	w3, #0x0
   1aa6c:	ccmp	w13, #0x1, #0x0, ne	// ne = any
   1aa70:	b.ls	1a9f0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.plast
   1aa74:	ldr	w12, [x2, #5060]
   1aa78:	mov	w14, w3
   1aa7c:	ldp	w5, w1, [x20, #16]
   1aa80:	mov	w2, w12
   1aa84:	ldr	w9, [x20, #24]
   1aa88:	cmp	x2, x14, lsl #1
   1aa8c:	ccmp	w9, w13, #0x0, eq	// eq = none
   1aa90:	cset	w19, ne	// ne = any
   1aa94:	cmp	w5, w3
   1aa98:	ccmp	w1, w12, #0x0, eq	// eq = none
   1aa9c:	csinc	w19, w19, wzr, eq	// eq = none
   1aaa0:	cbnz	w19, 1a9f0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>
   1aaa4:	cbz	w12, 1ac0c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x584>
   1aaa8:	udiv	w5, w12, w3
   1aaac:	mov	w11, #0x0                   	// #0
   1aab0:	msub	w1, w5, w3, w12
   1aab4:	cbnz	w1, 1ab0c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x484>
   1aab8:	add	x5, x5, #0x1
   1aabc:	sub	w17, w3, #0x1
   1aac0:	mov	x1, x5
   1aac4:	mov	x15, #0xffffffffffffffff    	// #-1
   1aac8:	mov	w9, #0x1                   	// #1
   1aacc:	udiv	w10, w17, w9
   1aad0:	add	w10, w10, #0x1
   1aad4:	add	x16, x10, x1
   1aad8:	add	x1, x1, x5
   1aadc:	mul	x10, x5, x10
   1aae0:	cmp	x10, #0x48
   1aae4:	b.hi	1aaf8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x470>  // b.pmore
   1aae8:	cmp	x16, x15
   1aaec:	b.hi	1aaf8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x470>  // b.pmore
   1aaf0:	mov	w11, w9
   1aaf4:	mov	x15, x16
   1aaf8:	add	w9, w9, #0x1
   1aafc:	cmp	w13, w9
   1ab00:	b.ls	1ab0c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x484>  // b.plast
   1ab04:	cmp	w3, w9
   1ab08:	b.cs	1aacc <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x444>  // b.hs, b.nlast
   1ab0c:	cmp	w7, w11
   1ab10:	b.ne	1a9f0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.any
   1ab14:	ldrb	w1, [x20, #28]
   1ab18:	str	w13, [x0, #168]
   1ab1c:	cmp	w1, #0x3
   1ab20:	b.ne	1ab34 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x4ac>  // b.any
   1ab24:	ldr	x1, [x0, #8]
   1ab28:	sub	w4, w13, #0x1
   1ab2c:	ldr	w1, [x1, #12]
   1ab30:	sub	w4, w4, w1
   1ab34:	ldp	w5, w1, [x20, #112]
   1ab38:	str	w1, [x0, #184]
   1ab3c:	str	w4, [x0, #176]
   1ab40:	add	x1, x2, x14
   1ab44:	subs	w5, w5, w8
   1ab48:	b.eq	1a9f0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x368>  // b.none
   1ab4c:	ldr	w7, [x20, #148]
   1ab50:	mov	w5, w5
   1ab54:	sub	x10, x5, #0x1
   1ab58:	ldr	x9, [x0, #8]
   1ab5c:	str	x22, [x29, #40]
   1ab60:	add	x22, x6, x20
   1ab64:	mov	w4, w13
   1ab68:	mov	w8, w8
   1ab6c:	madd	x1, x7, x1, x10
   1ab70:	mov	x21, x0
   1ab74:	ldr	w6, [x9, #12]
   1ab78:	udiv	x1, x1, x5
   1ab7c:	cmp	x1, x7
   1ab80:	csel	x5, x1, x7, ls	// ls = plast
   1ab84:	str	w5, [x0, #180]
   1ab88:	cmp	w3, w12
   1ab8c:	ldr	w1, [x20, #136]
   1ab90:	csel	w3, w3, w12, cs	// cs = hs, nlast
   1ab94:	cmp	w1, w3
   1ab98:	csel	w1, w1, w3, ls	// ls = plast
   1ab9c:	cmp	w1, w5
   1aba0:	csel	w1, w1, w5, cs	// cs = hs, nlast
   1aba4:	str	w1, [x0, #180]
   1aba8:	add	x1, x6, w1, uxtw #1
   1abac:	cmp	x1, x4
   1abb0:	csel	x1, x1, x4, cs	// cs = hs, nlast
   1abb4:	cmp	x1, x8
   1abb8:	csel	x1, x1, x8, ls	// ls = plast
   1abbc:	str	w1, [x0, #172]
   1abc0:	bl	1a678 <simpler::hbg::prg::Executor::reader() const>
   1abc4:	cbz	x0, 1abd0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x548>
   1abc8:	cmp	w1, #0x1f
   1abcc:	b.hi	1abd8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x550>  // b.pmore
   1abd0:	ldp	x21, x22, [x29, #32]
   1abd4:	b	1a6e4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c>
   1abd8:	ldr	w3, [x20, #8]
   1abdc:	mov	x2, x22
   1abe0:	mov	x1, x20
   1abe4:	add	x0, x21, #0x60
   1abe8:	bl	1b1e0 <simpler::hbg::prg::Workspace::layout(simpler::hbg::prg::Program const&, char*, unsigned long)>
   1abec:	tst	w0, #0xff
   1abf0:	b.eq	1abd0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x548>  // b.none
   1abf4:	ldr	x1, [x21, #160]
   1abf8:	ldr	w0, [x20, #8]
   1abfc:	ldp	x21, x22, [x29, #32]
   1ac00:	cmp	x1, x0
   1ac04:	cset	w19, eq	// eq = none
   1ac08:	b	1a6e4 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5c>
   1ac0c:	mov	w11, #0x0                   	// #0
   1ac10:	b	1ab0c <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x484>
   1ac14:	ldr	w30, [x20, #108]
   1ac18:	sub	w22, w5, w11
   1ac1c:	cmp	x30, x22, lsr #3
   1ac20:	b.hi	1a8a8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x220>  // b.pmore
   1ac24:	tst	x11, #0x3
   1ac28:	b.ne	1a8a8 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x220>  // b.any
   1ac2c:	cmp	x18, #0x0
   1ac30:	add	x11, x20, w11, uxtw
   1ac34:	ccmp	x10, #0x0, #0x4, ne	// ne = any
   1ac38:	str	x11, [x3, #80]
   1ac3c:	cset	w3, eq	// eq = none
   1ac40:	cmp	x11, #0x0
   1ac44:	ccmp	w8, w21, #0x0, ne	// ne = any
   1ac48:	csinc	w3, w3, wzr, eq	// eq = none
   1ac4c:	cmp	x9, #0x0
   1ac50:	csinc	w3, w3, wzr, ne	// ne = any
   1ac54:	cbz	w3, 1ac60 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x5d8>
   1ac58:	ldp	x21, x22, [x29, #32]
   1ac5c:	b	1a6e0 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x58>
   1ac60:	ldr	x22, [x29, #40]
   1ac64:	b	1aa04 <simpler::hbg::prg::Executor::attach(SchedulerContext&, Runtime&)+0x37c>
000000000001ac68 <simpler::hbg::prg::Executor::outer(unsigned int)>:
   1ac68:	ldr	x2, [x0]
   1ac6c:	mov	w0, #0x140                 	// #320
   1ac70:	ldr	x2, [x2]
   1ac74:	ldr	x2, [x2]
   1ac78:	ldr	x2, [x2]
   1ac7c:	smaddl	x0, w1, w0, x2
   1ac80:	add	x0, x0, #0x40
   1ac84:	ret
000000000001ac88 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>:
   1ac88:	stp	x29, x30, [sp, #-48]!
   1ac8c:	mov	x29, sp
   1ac90:	stp	x21, x22, [sp, #32]
   1ac94:	mov	x22, x0
   1ac98:	mov	w21, #0x14                  	// #20
   1ac9c:	stp	x19, x20, [sp, #16]
   1aca0:	ldr	x20, [x0, #24]
   1aca4:	mov	x19, x1
   1aca8:	umull	x21, w1, w21
   1acac:	bl	1ac68 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1acb0:	ldr	x2, [x22, #64]
   1acb4:	add	x20, x20, x21
   1acb8:	cbz	x2, 1ad28 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0xa0>
   1acbc:	mov	w1, #0x18                  	// #24
   1acc0:	umull	x1, w19, w1
   1acc4:	ldr	w2, [x2, x1]
   1acc8:	ldr	w1, [x20, #16]
   1accc:	cbz	w1, 1ad18 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x90>
   1acd0:	lsr	x19, x19, #32
   1acd4:	ldr	w1, [x20, #4]
   1acd8:	sub	w19, w19, w2
   1acdc:	add	w2, w19, #0x1
   1ace0:	cmp	w2, w1
   1ace4:	b.eq	1ad18 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x90>  // b.none
   1ace8:	ldrb	w1, [x0, #59]
   1acec:	ldr	x0, [x0, #32]
   1acf0:	cmp	w1, #0x2
   1acf4:	b.eq	1ad08 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x80>  // b.none
   1acf8:	mov	x0, #0x0                   	// #0
   1acfc:	ldr	x0, [x0, #48]
   1ad00:	brk	#0x3e8
   1ad04:	nop
   1ad08:	ldr	x0, [x0, #48]
   1ad0c:	mov	w1, #0x140                 	// #320
   1ad10:	smaddl	x19, w19, w1, x0
   1ad14:	add	x0, x19, #0x40
   1ad18:	ldp	x19, x20, [sp, #16]
   1ad1c:	ldp	x21, x22, [sp, #32]
   1ad20:	ldp	x29, x30, [sp], #48
   1ad24:	ret
   1ad28:	ldr	x1, [x22, #24]
   1ad2c:	ldr	w2, [x1, x21]
   1ad30:	b	1acc8 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)+0x40>
   1ad34:	nop
000000000001ad38 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>:
   1ad38:	stp	x29, x30, [sp, #-96]!
   1ad3c:	add	x4, x0, #0x100
   1ad40:	mov	x29, sp
   1ad44:	str	x19, [sp, #16]
   1ad48:	ldar	w6, [x4]
   1ad4c:	add	x5, x0, #0xc0
   1ad50:	ldr	w19, [x5]
   1ad54:	cmp	w19, w6
   1ad58:	b.cs	1adb0 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x78>  // b.hs, b.nlast
   1ad5c:	mov	w7, #0x14                  	// #20
   1ad60:	str	x23, [x29, #48]
   1ad64:	str	x25, [x29, #64]
   1ad68:	add	w4, w19, #0x1
   1ad6c:	ldxr	w25, [x5]
   1ad70:	cmp	w25, w19
   1ad74:	b.ne	1ad80 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x48>  // b.any
   1ad78:	stxr	w8, w4, [x5]
   1ad7c:	cmp	w8, #0x0
   1ad80:	mov	w19, w25
   1ad84:	b.ne	1ada0 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x68>  // b.any
   1ad88:	umull	x23, w25, w7
   1ad8c:	ldr	x4, [x0, #24]
   1ad90:	add	x4, x4, x23
   1ad94:	ldr	w4, [x4, #16]
   1ad98:	cbnz	w4, 1adc0 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x88>
   1ad9c:	add	w19, w25, #0x1
   1ada0:	cmp	w6, w19
   1ada4:	b.hi	1ad68 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x30>  // b.pmore
   1ada8:	ldr	x23, [x29, #48]
   1adac:	ldr	x25, [x29, #64]
   1adb0:	mov	w0, #0x0                   	// #0
   1adb4:	ldr	x19, [sp, #16]
   1adb8:	ldp	x29, x30, [sp], #96
   1adbc:	ret
   1adc0:	stp	x20, x21, [x29, #24]
   1adc4:	mov	w20, w3
   1adc8:	stp	x26, x27, [x29, #72]
   1adcc:	mov	x21, x0
   1add0:	str	x22, [x29, #40]
   1add4:	mov	x26, x1
   1add8:	mov	x22, x2
   1addc:	str	x24, [x29, #56]
   1ade0:	bl	bbe8 <get_sys_cnt_aicpu()>
   1ade4:	mov	x24, x0
   1ade8:	mov	w1, w25
   1adec:	mov	x0, x21
   1adf0:	bl	1ac68 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1adf4:	mov	x27, x0
   1adf8:	mov	w2, #0x1                   	// #1
   1adfc:	mov	x1, x22
   1ae00:	bl	34ab0 <graph_execution_localize(ChipTaskSlotState&, GraphImageView const&, bool)>
   1ae04:	cbz	x0, 1aea8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x170>
   1ae08:	ldr	x2, [x21, #24]
   1ae0c:	ldr	w3, [x0, #20]
   1ae10:	add	x23, x2, x23
   1ae14:	add	w2, w3, #0x1
   1ae18:	ldr	w1, [x23, #4]
   1ae1c:	cmp	w2, w1
   1ae20:	b.ne	1aea8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x170>  // b.any
   1ae24:	mov	x1, x0
   1ae28:	mov	x4, #0x0                   	// #0
   1ae2c:	mov	x2, x22
   1ae30:	mov	x0, x27
   1ae34:	bl	36d48 <graph_execution_materialize_slice(ChipTaskSlotState&, GraphExecution&, GraphImageView const&, int, int*)>
   1ae38:	and	w0, w0, #0xff
   1ae3c:	cmp	w0, #0x3
   1ae40:	b.ne	1aea8 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x170>  // b.any
   1ae44:	ldr	x22, [x21, #136]
   1ae48:	bl	bbe8 <get_sys_cnt_aicpu()>
   1ae4c:	mov	w1, w20
   1ae50:	ubfiz	x19, x19, #6, #32
   1ae54:	add	x1, x1, x1, lsl #2
   1ae58:	sub	x0, x0, x24
   1ae5c:	add	x1, x21, x1, lsl #6
   1ae60:	add	x2, x22, x19
   1ae64:	add	x2, x2, #0x8
   1ae68:	ldr	w3, [x1, #2088]
   1ae6c:	ldr	x4, [x1, #2072]
   1ae70:	add	w3, w3, #0x1
   1ae74:	str	w3, [x1, #2088]
   1ae78:	add	x4, x4, x0
   1ae7c:	str	x4, [x1, #2072]
   1ae80:	str	x0, [x22, x19]
   1ae84:	mov	w0, #0x1                   	// #1
   1ae88:	stlr	w0, [x2]
   1ae8c:	ldp	x20, x21, [x29, #24]
   1ae90:	ldp	x22, x23, [x29, #40]
   1ae94:	ldp	x24, x25, [x29, #56]
   1ae98:	ldp	x26, x27, [x29, #72]
   1ae9c:	ldr	x19, [sp, #16]
   1aea0:	ldp	x29, x30, [sp], #96
   1aea4:	ret
   1aea8:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0xca8>
   1aeac:	add	x0, x0, #0x1c0
   1aeb0:	mov	w4, w25
   1aeb4:	mov	w3, #0x9c                  	// #156
   1aeb8:	add	x0, x0, #0x180
   1aebc:	adrp	x2, 3d000 <simpler_aicpu_init::__FUNCTION__+0x1d90>
   1aec0:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x1d90>
   1aec4:	add	x2, x2, #0xd62
   1aec8:	add	x1, x1, #0xdd8
   1aecc:	bl	17998 <unified_log_error>
   1aed0:	ldr	x0, [x21]
   1aed4:	mov	w2, w20
   1aed8:	mov	x1, x26
   1aedc:	mov	w3, #0x5                   	// #5
   1aee0:	bl	a200 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1aee4:	mov	w0, #0x0                   	// #0
   1aee8:	ldp	x20, x21, [x29, #24]
   1aeec:	ldp	x22, x23, [x29, #40]
   1aef0:	ldp	x24, x25, [x29, #56]
   1aef4:	ldp	x26, x27, [x29, #72]
   1aef8:	b	1ae9c <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)+0x164>
   1aefc:	nop
000000000001af00 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)>:
   1af00:	ldr	w3, [x0, #176]
   1af04:	cbz	w3, 1af40 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x40>
   1af08:	stp	x29, x30, [sp, #-96]!
   1af0c:	mov	w3, #0x0                   	// #0
   1af10:	mov	x29, sp
   1af14:	ldr	x5, [x0, #8]
   1af18:	str	x19, [sp, #16]
   1af1c:	mov	x19, x0
   1af20:	ldr	w4, [x0, #168]
   1af24:	ldr	w5, [x5, #148]
   1af28:	cmp	w5, w4
   1af2c:	b.hi	1af50 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x50>  // b.pmore
   1af30:	ldr	x19, [sp, #16]
   1af34:	mov	w0, w3
   1af38:	ldp	x29, x30, [sp], #96
   1af3c:	ret
   1af40:	mov	w3, #0x0                   	// #0
   1af44:	mov	w0, w3
   1af48:	ret
   1af4c:	nop
   1af50:	stp	x20, x21, [x29, #24]
   1af54:	mov	w20, w2
   1af58:	stp	x22, x23, [x29, #40]
   1af5c:	mov	x21, x1
   1af60:	stp	x24, x25, [x29, #56]
   1af64:	add	x22, x0, #0xc0
   1af68:	str	x26, [x29, #72]
   1af6c:	bl	1a678 <simpler::hbg::prg::Executor::reader() const>
   1af70:	ldr	x2, [x19, #8]
   1af74:	add	x23, x29, #0x60
   1af78:	add	x26, x19, #0x140
   1af7c:	mov	x24, #0x0                   	// #0
   1af80:	stp	x0, x1, [x23, #-16]!
   1af84:	ldr	w25, [x2, #12]
   1af88:	sub	w25, w20, w25
   1af8c:	ldr	x3, [x19]
   1af90:	add	x3, x3, #0x5f, lsl #12
   1af94:	add	x3, x3, #0xdcc
   1af98:	ldarb	w0, [x3]
   1af9c:	tst	w0, #0xff
   1afa0:	b.ne	1b000 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x100>  // b.any
   1afa4:	ldar	w0, [x26]
   1afa8:	cmp	w25, w0
   1afac:	b.cs	1afcc <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xcc>  // b.hs, b.nlast
   1afb0:	mov	w3, w20
   1afb4:	mov	x2, x23
   1afb8:	mov	x1, x21
   1afbc:	mov	x0, x19
   1afc0:	bl	1ad38 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1afc4:	tst	w0, #0xff
   1afc8:	b.ne	1af8c <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x8c>  // b.any
   1afcc:	ldr	w1, [x22]
   1afd0:	ldr	x0, [x19, #8]
   1afd4:	ldr	w0, [x0, #44]
   1afd8:	cmp	w1, w0
   1afdc:	b.cs	1b000 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0x100>  // b.hs, b.nlast
   1afe0:	add	x24, x24, #0x1
   1afe4:	yield
   1afe8:	ldr	x3, [x19]
   1afec:	add	x3, x3, #0x5f, lsl #12
   1aff0:	add	x3, x3, #0xdcc
   1aff4:	ldarb	w0, [x3]
   1aff8:	tst	w0, #0xff
   1affc:	b.eq	1afa4 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)+0xa4>  // b.none
   1b000:	add	x20, x20, x20, lsl #2
   1b004:	ldr	x26, [x29, #72]
   1b008:	add	x19, x19, x20, lsl #6
   1b00c:	ldp	x22, x23, [x29, #40]
   1b010:	ldp	x20, x21, [x29, #24]
   1b014:	str	x24, [x19, #2080]
   1b018:	ldr	w3, [x19, #2088]
   1b01c:	ldp	x24, x25, [x29, #56]
   1b020:	mov	w0, w3
   1b024:	ldr	x19, [sp, #16]
   1b028:	ldp	x29, x30, [sp], #96
   1b02c:	ret
000000000001b030 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)>:
   1b030:	sub	sp, sp, #0x60
   1b034:	stp	x29, x30, [sp, #32]
   1b038:	add	x29, sp, #0x20
   1b03c:	stp	x23, x24, [sp, #80]
   1b040:	mov	x24, x0
   1b044:	ldr	x0, [x0, #8]
   1b048:	mov	x23, x1
   1b04c:	stp	x19, x20, [sp, #48]
   1b050:	mov	w19, w2
   1b054:	add	x1, x1, x19, lsl #2
   1b058:	stp	x21, x22, [sp, #64]
   1b05c:	mov	x20, x19
   1b060:	ldr	w0, [x0, #12]
   1b064:	ldr	w5, [x1, #80]
   1b068:	cmp	w19, w0
   1b06c:	b.cc	1b1a8 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x178>  // b.lo, b.ul, b.last
   1b070:	ldr	w1, [x24, #168]
   1b074:	adrp	x0, 3d000 <simpler_aicpu_init::__FUNCTION__+0x1d90>
   1b078:	adrp	x6, 3d000 <simpler_aicpu_init::__FUNCTION__+0x1d90>
   1b07c:	add	x0, x0, #0xe10
   1b080:	sub	w1, w1, #0x1
   1b084:	add	x6, x6, #0xe20
   1b088:	cmp	w1, w19
   1b08c:	csel	x6, x6, x0, eq	// eq = none
   1b090:	adrp	x21, 41000 <aicpu_execute::__FUNCTION__+0xca8>
   1b094:	add	x0, x21, #0x1c0
   1b098:	add	x0, x0, #0x188
   1b09c:	adrp	x22, 3d000 <simpler_aicpu_init::__FUNCTION__+0x1d90>
   1b0a0:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x1d90>
   1b0a4:	mov	w4, w20
   1b0a8:	mov	w3, #0xc4                  	// #196
   1b0ac:	add	x2, x22, #0xd62
   1b0b0:	add	x1, x1, #0xe28
   1b0b4:	bl	17b90 <unified_log_info>
   1b0b8:	ldr	x0, [x24, #8]
   1b0bc:	ldr	w0, [x0, #12]
   1b0c0:	cmp	w20, w0
   1b0c4:	b.cc	1b1c8 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x198>  // b.lo, b.ul, b.last
   1b0c8:	ldr	w0, [x24, #168]
   1b0cc:	mov	w2, w20
   1b0d0:	mov	x1, x23
   1b0d4:	sub	w0, w0, #0x1
   1b0d8:	cmp	w0, w20
   1b0dc:	mov	x0, x24
   1b0e0:	b.eq	1b1b8 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x188>  // b.none
   1b0e4:	bl	1af00 <simpler::hbg::prg::Executor::materialize(Runtime&, unsigned int)>
   1b0e8:	mov	w23, w0
   1b0ec:	add	x19, x19, x19, lsl #2
   1b0f0:	add	x21, x21, #0x1c0
   1b0f4:	add	x19, x24, x19, lsl #6
   1b0f8:	add	x21, x21, #0x188
   1b0fc:	add	x22, x22, #0xd62
   1b100:	mov	w4, w20
   1b104:	mov	x2, x22
   1b108:	mov	x0, x21
   1b10c:	ldr	w5, [x19, #2064]
   1b110:	mov	w3, #0xc8                  	// #200
   1b114:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x1d90>
   1b118:	add	x1, x1, #0xe58
   1b11c:	bl	17b90 <unified_log_info>
   1b120:	add	x8, x19, #0x800
   1b124:	ldr	w1, [x19, #2092]
   1b128:	ldr	w2, [x19, #2096]
   1b12c:	mov	w4, w20
   1b130:	mov	w3, #0xca                  	// #202
   1b134:	ldp	w5, w6, [x8, #64]
   1b138:	ldp	w7, w0, [x8, #72]
   1b13c:	str	w0, [sp]
   1b140:	str	w1, [sp, #8]
   1b144:	mov	x0, x21
   1b148:	str	w2, [sp, #16]
   1b14c:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x1d90>
   1b150:	mov	x2, x22
   1b154:	add	x1, x1, #0xe80
   1b158:	bl	17b90 <unified_log_info>
   1b15c:	ldr	w6, [x19, #2088]
   1b160:	mov	w5, w23
   1b164:	ldr	x7, [x19, #2072]
   1b168:	mov	w4, w20
   1b16c:	ldr	x0, [x19, #2080]
   1b170:	mov	x2, x22
   1b174:	str	x0, [sp]
   1b178:	mov	w3, #0xcc                  	// #204
   1b17c:	mov	x0, x21
   1b180:	adrp	x1, 3d000 <simpler_aicpu_init::__FUNCTION__+0x1d90>
   1b184:	add	x1, x1, #0xee0
   1b188:	bl	17b90 <unified_log_info>
   1b18c:	mov	w0, w23
   1b190:	ldp	x19, x20, [sp, #48]
   1b194:	ldp	x21, x22, [sp, #64]
   1b198:	ldp	x23, x24, [sp, #80]
   1b19c:	ldp	x29, x30, [sp, #32]
   1b1a0:	add	sp, sp, #0x60
   1b1a4:	ret
   1b1a8:	adrp	x6, 3d000 <simpler_aicpu_init::__FUNCTION__+0x1d90>
   1b1ac:	add	x6, x6, #0xe18
   1b1b0:	b	1b090 <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0x60>
   1b1b4:	nop
   1b1b8:	bl	1d228 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)>
   1b1bc:	mov	w23, w0
   1b1c0:	b	1b0ec <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0xbc>
   1b1c4:	nop
   1b1c8:	mov	x1, x23
   1b1cc:	mov	w2, w20
   1b1d0:	mov	x0, x24
   1b1d4:	bl	1e9c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)>
   1b1d8:	mov	w23, w0
   1b1dc:	b	1b0ec <simpler::hbg::prg::Executor::run(Runtime&, unsigned int)+0xbc>
000000000001b388 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)>:
   1b388:	ldrsh	w10, [x2, #46]
   1b38c:	cmp	w10, #0x1
   1b390:	b.eq	1b4c8 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x140>  // b.none
   1b394:	ldur	x4, [x2, #-64]
   1b398:	mov	w3, #0x0                   	// #0
   1b39c:	mov	w6, w4
   1b3a0:	lsr	x5, x4, #62
   1b3a4:	cbnz	x5, 1b458 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0xd0>
   1b3a8:	mov	w7, #0x14                  	// #20
   1b3ac:	ldr	x5, [x0, #24]
   1b3b0:	ldp	x12, x11, [x0, #8]
   1b3b4:	umull	x4, w6, w7
   1b3b8:	ldr	x8, [x0, #64]
   1b3bc:	ldr	w13, [x12, #12]
   1b3c0:	ldr	w5, [x5, x4]
   1b3c4:	add	w5, w3, w5
   1b3c8:	cbz	x8, 1b490 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x108>
   1b3cc:	mov	w4, #0x18                  	// #24
   1b3d0:	ldr	x14, [x0, #32]
   1b3d4:	mov	w9, #0x24                  	// #36
   1b3d8:	umull	x6, w6, w4
   1b3dc:	add	x15, x8, x6
   1b3e0:	ldr	w4, [x8, x6]
   1b3e4:	add	w3, w3, w4
   1b3e8:	umaddl	x3, w3, w7, x11
   1b3ec:	ldr	w4, [x3, #12]
   1b3f0:	umaddl	x3, w4, w9, x14
   1b3f4:	ldr	w6, [x3, #28]
   1b3f8:	cmp	w6, #0x1
   1b3fc:	b.eq	1b468 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0xe0>  // b.none
   1b400:	mov	w6, w1
   1b404:	ldrb	w3, [x2, #56]
   1b408:	madd	w4, w4, w13, w6
   1b40c:	fmov	d0, x3
   1b410:	ldr	w7, [x12, #112]
   1b414:	ldr	x6, [x0, #104]
   1b418:	cnt	v0.8b, v0.8b
   1b41c:	ldr	x8, [x0, #56]
   1b420:	mov	w0, #0x0                   	// #0
   1b424:	umaddl	x1, w1, w7, x5
   1b428:	add	x4, x8, x4, lsl #4
   1b42c:	addv	b0, v0.8b
   1b430:	ldrh	w3, [x6, x1, lsl #1]
   1b434:	ldr	w4, [x4, #12]
   1b438:	add	w3, w3, #0x1
   1b43c:	and	w3, w3, #0xffff
   1b440:	strh	w3, [x6, x1, lsl #1]
   1b444:	umov	w1, v0.b[0]
   1b448:	mul	w1, w1, w4
   1b44c:	cmp	w3, w1
   1b450:	b.eq	1b4a0 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x118>  // b.none
   1b454:	ret
   1b458:	mov	w3, w4
   1b45c:	ubfx	x6, x4, #32, #20
   1b460:	b	1b3a8 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x20>
   1b464:	nop
   1b468:	ldrb	w3, [x3, #33]
   1b46c:	mov	w6, w1
   1b470:	cbnz	w3, 1b404 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x7c>
   1b474:	ldr	w7, [x15, #20]
   1b478:	add	w6, w1, w13
   1b47c:	sub	w3, w6, w7
   1b480:	cmp	w1, w7
   1b484:	sub	w6, w1, w7
   1b488:	csel	w6, w6, w3, cs	// cs = hs, nlast
   1b48c:	b	1b404 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x7c>
   1b490:	umaddl	x3, w5, w7, x11
   1b494:	mov	w6, w1
   1b498:	ldr	w4, [x3, #12]
   1b49c:	b	1b404 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x7c>
   1b4a0:	add	x2, x2, #0x2c
   1b4a4:	ldaxrh	w0, [x2]
   1b4a8:	add	w1, w0, w3
   1b4ac:	stlxrh	w4, w1, [x2]
   1b4b0:	cbnz	w4, 1b4a4 <simpler::hbg::prg::Executor::credit(unsigned int, ChipTaskSlotState&)+0x11c>
   1b4b4:	add	w3, w3, w0, sxth
   1b4b8:	cmp	w3, w10
   1b4bc:	cset	w0, eq	// eq = none
   1b4c0:	ret
   1b4c4:	nop
   1b4c8:	add	x2, x2, #0x2c
   1b4cc:	mov	w0, #0x1                   	// #1
   1b4d0:	stlrh	w0, [x2]
   1b4d4:	mov	w0, w10
   1b4d8:	ret
   1b4dc:	nop
000000000001b4e0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>:
   1b4e0:	stp	x29, x30, [sp, #-80]!
   1b4e4:	lsr	x10, x2, #32
   1b4e8:	mov	w11, #0x24                  	// #36
   1b4ec:	mov	w15, w10
   1b4f0:	mov	x29, sp
   1b4f4:	umull	x11, w10, w11
   1b4f8:	ldr	x4, [x0, #32]
   1b4fc:	str	x20, [sp, #24]
   1b500:	mov	w20, w2
   1b504:	add	x4, x4, x11
   1b508:	cbz	w2, 1b520 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1b50c:	ldr	x6, [x0, #24]
   1b510:	mov	w7, #0x14                  	// #20
   1b514:	umaddl	x5, w2, w7, x6
   1b518:	ldr	w5, [x5, #16]
   1b51c:	cbnz	w5, 1b730 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x250>
   1b520:	ldr	x6, [x0, #8]
   1b524:	ldrb	w5, [x4, #33]
   1b528:	ldr	w12, [x6, #12]
   1b52c:	cbz	w5, 1b5b0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xd0>
   1b530:	ldr	x5, [x0, #24]
   1b534:	mov	w1, #0x14                  	// #20
   1b538:	ldr	w3, [x0, #184]
   1b53c:	ldr	x4, [x0, #64]
   1b540:	umaddl	x1, w2, w1, x5
   1b544:	ldr	w1, [x1, #8]
   1b548:	madd	w12, w12, w3, w1
   1b54c:	cbz	x4, 1b55c <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x7c>
   1b550:	mov	w1, #0x18                  	// #24
   1b554:	umaddl	x1, w2, w1, x4
   1b558:	ldr	w1, [x1, #4]
   1b55c:	sub	w1, w10, w1
   1b560:	mov	w3, #0x18                  	// #24
   1b564:	add	w1, w1, w12
   1b568:	ldr	x5, [x0, #152]
   1b56c:	add	x0, x0, #0x1c0
   1b570:	umull	x3, w1, w3
   1b574:	add	x4, x5, x3
   1b578:	str	w2, [x5, x3]
   1b57c:	str	w10, [x4, #4]
   1b580:	ldr	w2, [x0]
   1b584:	str	w2, [x4, #8]
   1b588:	ldaxr	w3, [x0]
   1b58c:	cmp	w3, w2
   1b590:	b.ne	1b59c <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xbc>  // b.any
   1b594:	stlxr	w5, w1, [x0]
   1b598:	cmp	w5, #0x0
   1b59c:	mov	w2, w3
   1b5a0:	b.ne	1b584 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xa4>  // b.any
   1b5a4:	ldr	x20, [sp, #24]
   1b5a8:	ldp	x29, x30, [sp], #80
   1b5ac:	ret
   1b5b0:	str	x19, [x29, #16]
   1b5b4:	ldrb	w19, [x4, #32]
   1b5b8:	sub	w19, w19, #0x1
   1b5bc:	cbz	w12, 1b7e8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x308>
   1b5c0:	add	x14, x0, #0x8
   1b5c4:	mov	w30, w19
   1b5c8:	mov	w7, #0x28                  	// #40
   1b5cc:	ldr	x13, [x14, #56]
   1b5d0:	mov	w8, w1
   1b5d4:	stp	x21, x22, [x29, #32]
   1b5d8:	umaddl	x7, w1, w7, x30
   1b5dc:	neg	x17, x8, lsl #2
   1b5e0:	mov	w16, #0x18                  	// #24
   1b5e4:	mov	w4, #0x14                  	// #20
   1b5e8:	mov	w21, #0x140                 	// #320
   1b5ec:	sub	x17, x17, x8
   1b5f0:	add	x7, x7, #0xef
   1b5f4:	add	x8, x8, x8, lsl #2
   1b5f8:	stp	x23, x24, [x29, #48]
   1b5fc:	mul	w10, w12, w10
   1b600:	umaddl	x23, w2, w16, x13
   1b604:	stp	x25, x26, [x29, #64]
   1b608:	umull	x21, w1, w21
   1b60c:	add	x9, x0, #0x840
   1b610:	add	x7, x0, x7, lsl #3
   1b614:	lsl	x30, x30, #3
   1b618:	lsl	x17, x17, #6
   1b61c:	add	x8, x0, x8, lsl #6
   1b620:	mov	w6, #0x0                   	// #0
   1b624:	mov	x22, #0xffffffff            	// #4294967295
   1b628:	mov	x24, #0x1                   	// #1
   1b62c:	ldr	x18, [x0, #56]
   1b630:	umull	x2, w2, w4
   1b634:	b	1b6ec <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x20c>
   1b638:	add	w4, w10, w4
   1b63c:	lsl	x4, x4, #4
   1b640:	ldr	x25, [x18, x4]
   1b644:	ands	x25, x3, x25
   1b648:	b.eq	1b6d8 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x1f8>  // b.none
   1b64c:	ldr	x4, [x14, #16]
   1b650:	add	x4, x4, x2
   1b654:	ldr	w5, [x4, #8]
   1b658:	ldr	w4, [x0, #184]
   1b65c:	add	w26, w15, w5
   1b660:	mul	w4, w6, w4
   1b664:	cbz	x13, 1b66c <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x18c>
   1b668:	ldr	w5, [x23, #4]
   1b66c:	sub	w4, w4, w5
   1b670:	cmp	w1, w6
   1b674:	add	w4, w4, w26
   1b678:	ldr	x26, [x0, #152]
   1b67c:	umull	x5, w4, w16
   1b680:	str	w20, [x26, x5]
   1b684:	add	x5, x26, x5
   1b688:	str	w15, [x5, #4]
   1b68c:	stp	x22, x25, [x5, #8]
   1b690:	b.eq	1b780 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2a0>  // b.none
   1b694:	ldr	w25, [x7]
   1b698:	str	w25, [x5, #8]
   1b69c:	add	x5, x17, x7
   1b6a0:	ldr	w5, [x5, x21]
   1b6a4:	cmn	w5, #0x1
   1b6a8:	b.ne	1b6b0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x1d0>  // b.any
   1b6ac:	str	w4, [x7, #4]
   1b6b0:	str	w4, [x7]
   1b6b4:	add	w4, w6, w6, lsl #1
   1b6b8:	add	w4, w4, w19
   1b6bc:	ldr	x5, [x8, #2056]
   1b6c0:	lsl	x4, x24, x4
   1b6c4:	orr	x4, x4, x5
   1b6c8:	str	x4, [x8, #2056]
   1b6cc:	ldr	w4, [x8, #2116]
   1b6d0:	add	w4, w4, #0x1
   1b6d4:	str	w4, [x8, #2116]
   1b6d8:	add	w6, w6, #0x1
   1b6dc:	add	x9, x9, #0x140
   1b6e0:	add	x7, x7, #0x18
   1b6e4:	cmp	w6, w12
   1b6e8:	b.eq	1b7c0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2e0>  // b.none
   1b6ec:	mov	w4, w6
   1b6f0:	cbz	x13, 1b638 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x158>
   1b6f4:	ldr	x5, [x14, #24]
   1b6f8:	add	x5, x5, x11
   1b6fc:	ldr	w4, [x5, #28]
   1b700:	cmp	w4, #0x1
   1b704:	mov	w4, w6
   1b708:	b.ne	1b638 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x158>  // b.any
   1b70c:	ldrb	w5, [x5, #33]
   1b710:	cbnz	w5, 1b638 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x158>
   1b714:	ldr	w5, [x23, #20]
   1b718:	sub	w4, w12, w5
   1b71c:	cmp	w5, w6
   1b720:	add	w25, w4, w6
   1b724:	sub	w4, w6, w5
   1b728:	csel	w4, w4, w25, ls	// ls = plast
   1b72c:	b	1b638 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x158>
   1b730:	sub	w8, w2, #0x1
   1b734:	umaddl	x5, w8, w7, x6
   1b738:	ldr	w5, [x5, #16]
   1b73c:	cbz	w5, 1b520 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1b740:	ldr	x5, [x0, #112]
   1b744:	add	x8, x5, x8
   1b748:	ldarb	w5, [x8]
   1b74c:	tst	w5, #0xff
   1b750:	b.ne	1b520 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>  // b.any
   1b754:	fmov	d0, x3
   1b758:	mov	w5, w1
   1b75c:	add	x5, x5, x5, lsl #2
   1b760:	cnt	v0.8b, v0.8b
   1b764:	add	x6, x0, x5, lsl #6
   1b768:	ldr	w7, [x6, #2108]
   1b76c:	addv	b0, v0.8b
   1b770:	umov	w5, v0.b[0]
   1b774:	add	w5, w7, w5, uxtb
   1b778:	str	w5, [x6, #2108]
   1b77c:	b	1b520 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x40>
   1b780:	add	x5, x9, x30
   1b784:	ldur	w25, [x5, #-256]
   1b788:	cmn	w25, #0x1
   1b78c:	b.eq	1b7e0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x300>  // b.none
   1b790:	ldur	w25, [x5, #-252]
   1b794:	umaddl	x26, w25, w16, x26
   1b798:	str	w4, [x26, #8]
   1b79c:	stur	w4, [x5, #-252]
   1b7a0:	add	w6, w6, #0x1
   1b7a4:	add	x7, x7, #0x18
   1b7a8:	cmp	w6, w12
   1b7ac:	ldr	w4, [x9]
   1b7b0:	add	w4, w4, #0x1
   1b7b4:	str	w4, [x9]
   1b7b8:	add	x9, x9, #0x140
   1b7bc:	b.ne	1b6ec <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x20c>  // b.any
   1b7c0:	ldp	x21, x22, [x29, #32]
   1b7c4:	ldp	x23, x24, [x29, #48]
   1b7c8:	ldp	x25, x26, [x29, #64]
   1b7cc:	ldr	x19, [x29, #16]
   1b7d0:	ldr	x20, [sp, #24]
   1b7d4:	ldp	x29, x30, [sp], #80
   1b7d8:	ret
   1b7dc:	nop
   1b7e0:	stur	w4, [x5, #-256]
   1b7e4:	b	1b79c <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0x2bc>
   1b7e8:	ldr	x19, [x29, #16]
   1b7ec:	b	1b5a4 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)+0xc4>
000000000001b7f0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>:
   1b7f0:	add	x9, x0, #0x8
   1b7f4:	stp	x29, x30, [sp, #-32]!
   1b7f8:	mov	w6, #0x14                  	// #20
   1b7fc:	lsr	x4, x2, #32
   1b800:	mov	x29, sp
   1b804:	umull	x6, w2, w6
   1b808:	ldr	x5, [x9, #16]
   1b80c:	ldr	x8, [x0, #64]
   1b810:	mov	w3, w4
   1b814:	add	x5, x5, x6
   1b818:	ldr	x10, [x0, #96]
   1b81c:	ldr	w5, [x5, #8]
   1b820:	str	x19, [sp, #16]
   1b824:	cbz	x8, 1b83c <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x4c>
   1b828:	mov	w7, #0x18                  	// #24
   1b82c:	add	w5, w5, w4
   1b830:	umaddl	x7, w2, w7, x8
   1b834:	ldr	w3, [x7, #4]
   1b838:	sub	w3, w5, w3
   1b83c:	add	x3, x10, w3, uxtw #2
   1b840:	ldaxr	w5, [x3]
   1b844:	sub	w7, w5, #0x1
   1b848:	stlxr	w8, w7, [x3]
   1b84c:	cbnz	w8, 1b840 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x50>
   1b850:	cmp	w5, #0x1
   1b854:	b.eq	1b870 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x80>  // b.none
   1b858:	cmp	w5, #0x0
   1b85c:	cset	w19, ne	// ne = any
   1b860:	mov	w0, w19
   1b864:	ldr	x19, [sp, #16]
   1b868:	ldp	x29, x30, [sp], #32
   1b86c:	ret
   1b870:	mov	w3, #0x24                  	// #36
   1b874:	ldr	x7, [x0, #32]
   1b878:	mov	w5, w1
   1b87c:	umull	x3, w4, w3
   1b880:	add	x8, x5, x5, lsl #2
   1b884:	add	x8, x0, x8, lsl #6
   1b888:	add	x7, x7, x3
   1b88c:	ldr	w10, [x8, #2096]
   1b890:	ldrb	w11, [x7, #32]
   1b894:	add	w10, w10, #0x1
   1b898:	ldrb	w19, [x7, #34]
   1b89c:	str	w10, [x8, #2096]
   1b8a0:	cbz	w11, 1b8c8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xd8>
   1b8a4:	cbnz	w19, 1b8c8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0xd8>
   1b8a8:	ldr	w3, [x7, #24]
   1b8ac:	mov	x19, #0x1                   	// #1
   1b8b0:	cmp	w3, #0x40
   1b8b4:	lsl	x3, x19, x3
   1b8b8:	sub	x3, x3, #0x1
   1b8bc:	csinv	x3, x3, xzr, cc	// cc = lo, ul, last
   1b8c0:	bl	1b4e0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>
   1b8c4:	b	1b860 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x70>
   1b8c8:	ldr	x8, [x9, #16]
   1b8cc:	ldr	x10, [x0, #8]
   1b8d0:	add	x6, x8, x6
   1b8d4:	ldr	w7, [x0, #184]
   1b8d8:	ldr	x9, [x0, #64]
   1b8dc:	ldr	w6, [x6, #8]
   1b8e0:	ldr	w8, [x10, #12]
   1b8e4:	madd	w7, w7, w8, w6
   1b8e8:	cbz	x9, 1b8f8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x108>
   1b8ec:	mov	w6, #0x18                  	// #24
   1b8f0:	umaddl	x6, w2, w6, x9
   1b8f4:	ldr	w6, [x6, #4]
   1b8f8:	sub	w4, w4, w6
   1b8fc:	mov	w6, #0x18                  	// #24
   1b900:	add	w4, w4, w7
   1b904:	ldr	x7, [x0, #152]
   1b908:	umull	x6, w4, w6
   1b90c:	add	x8, x7, x6
   1b910:	str	x2, [x7, x6]
   1b914:	cbz	w19, 1b924 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x134>
   1b918:	ldrb	w2, [x10, #28]
   1b91c:	cmp	w2, #0x1
   1b920:	b.eq	1b988 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x198>  // b.none
   1b924:	mov	w2, #0x140                 	// #320
   1b928:	mov	w3, #0xffffffff            	// #-1
   1b92c:	str	w3, [x8, #8]
   1b930:	umaddl	x1, w1, w2, x0
   1b934:	ldr	w1, [x1, #1904]
   1b938:	cmp	w1, w3
   1b93c:	b.eq	1b978 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x188>  // b.none
   1b940:	add	x1, x5, x5, lsl #2
   1b944:	mov	w2, #0x18                  	// #24
   1b948:	add	x1, x0, x1, lsl #6
   1b94c:	ldr	w1, [x1, #1908]
   1b950:	umaddl	x7, w1, w2, x7
   1b954:	str	w4, [x7, #8]
   1b958:	add	x1, x5, x5, lsl #2
   1b95c:	mov	w19, #0x1                   	// #1
   1b960:	add	x1, x0, x1, lsl #6
   1b964:	mov	w0, w19
   1b968:	ldr	x19, [sp, #16]
   1b96c:	str	w4, [x1, #1908]
   1b970:	ldp	x29, x30, [sp], #32
   1b974:	ret
   1b978:	add	x1, x5, x5, lsl #2
   1b97c:	add	x1, x0, x1, lsl #6
   1b980:	str	w4, [x1, #1904]
   1b984:	b	1b958 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x168>
   1b988:	ldr	w2, [x0, #168]
   1b98c:	sub	w2, w2, #0x1
   1b990:	cmp	w1, w2
   1b994:	b.eq	1b924 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x134>  // b.none
   1b998:	add	x0, x0, #0x200
   1b99c:	ldr	w1, [x0]
   1b9a0:	str	w1, [x8, #8]
   1b9a4:	ldaxr	w2, [x0]
   1b9a8:	cmp	w2, w1
   1b9ac:	b.ne	1b9b8 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x1c8>  // b.any
   1b9b0:	stlxr	w3, w4, [x0]
   1b9b4:	cmp	w3, #0x0
   1b9b8:	mov	w1, w2
   1b9bc:	b.eq	1b860 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x70>  // b.none
   1b9c0:	b	1b9a0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)+0x1b0>
   1b9c4:	nop
000000000001b9c8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>:
   1b9c8:	stp	x29, x30, [sp, #-96]!
   1b9cc:	mov	x29, sp
   1b9d0:	stp	x21, x22, [sp, #32]
   1b9d4:	mov	x21, x0
   1b9d8:	stp	x27, x28, [sp, #80]
   1b9dc:	add	x27, x0, #0x8
   1b9e0:	mov	w0, w1
   1b9e4:	stp	x23, x24, [sp, #48]
   1b9e8:	mov	x22, x0
   1b9ec:	add	x0, x0, x0, lsl #2
   1b9f0:	add	x0, x21, x0, lsl #6
   1b9f4:	ldr	x28, [x27, #8]
   1b9f8:	mov	x24, x2
   1b9fc:	stp	x19, x20, [sp, #16]
   1ba00:	ldr	w1, [x0, #2092]
   1ba04:	str	x25, [sp, #64]
   1ba08:	lsr	x25, x2, #32
   1ba0c:	mov	w2, #0x14                  	// #20
   1ba10:	add	w1, w1, #0x1
   1ba14:	umull	x2, w25, w2
   1ba18:	add	x28, x28, x2
   1ba1c:	ldr	w2, [x28, #8]
   1ba20:	str	w1, [x0, #2092]
   1ba24:	cbz	w2, 1badc <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x114>
   1ba28:	str	x26, [x29, #72]
   1ba2c:	mov	w23, w24
   1ba30:	mov	w19, #0x0                   	// #0
   1ba34:	mov	w26, #0x24                  	// #36
   1ba38:	b	1ba64 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x9c>
   1ba3c:	nop
   1ba40:	bfxil	x20, x3, #0, #32
   1ba44:	bfi	x20, x2, #32, #32
   1ba48:	mov	x2, x20
   1ba4c:	bl	1b7f0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1ba50:	tst	w0, #0xff
   1ba54:	b.eq	1bab0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xe8>  // b.none
   1ba58:	ldr	w0, [x28, #8]
   1ba5c:	cmp	w0, w19
   1ba60:	b.ls	1bad8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x110>  // b.plast
   1ba64:	ldr	w2, [x28, #4]
   1ba68:	mov	w3, w23
   1ba6c:	ldr	x5, [x27, #32]
   1ba70:	mov	w1, w22
   1ba74:	ldr	x4, [x27, #56]
   1ba78:	add	w2, w19, w2
   1ba7c:	mov	x0, x21
   1ba80:	add	w19, w19, #0x1
   1ba84:	ldr	w2, [x5, x2, lsl #2]
   1ba88:	cbnz	x4, 1ba40 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x78>
   1ba8c:	ldr	x3, [x27, #24]
   1ba90:	umaddl	x3, w2, w26, x3
   1ba94:	ldr	w3, [x3, #16]
   1ba98:	bfxil	x20, x3, #0, #32
   1ba9c:	bfi	x20, x2, #32, #32
   1baa0:	mov	x2, x20
   1baa4:	bl	1b7f0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1baa8:	tst	w0, #0xff
   1baac:	b.ne	1ba58 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x90>  // b.any
   1bab0:	ldr	x26, [x29, #72]
   1bab4:	mov	w0, #0x0                   	// #0
   1bab8:	ldp	x19, x20, [sp, #16]
   1babc:	ldp	x21, x22, [sp, #32]
   1bac0:	ldp	x23, x24, [sp, #48]
   1bac4:	ldp	x27, x28, [sp, #80]
   1bac8:	ldr	x25, [sp, #64]
   1bacc:	ldp	x29, x30, [sp], #96
   1bad0:	ret
   1bad4:	nop
   1bad8:	ldr	x26, [x29, #72]
   1badc:	ldr	x1, [x27, #56]
   1bae0:	mov	w20, w24
   1bae4:	cbz	x1, 1bbc0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1f8>
   1bae8:	ldr	w0, [x28, #16]
   1baec:	cmn	w0, #0x1
   1baf0:	b.eq	1bbd8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x210>  // b.none
   1baf4:	mov	w2, #0x18                  	// #24
   1baf8:	ldr	x23, [x27, #64]
   1bafc:	umaddl	x2, w24, w2, x1
   1bb00:	ldr	w2, [x2, #8]
   1bb04:	add	w0, w0, w2
   1bb08:	add	x23, x23, x0, lsl #3
   1bb0c:	ldr	w0, [x23, #4]
   1bb10:	cbz	w0, 1bbd8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x210>
   1bb14:	mov	w19, #0x0                   	// #0
   1bb18:	b	1bb2c <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x164>
   1bb1c:	nop
   1bb20:	ldr	w0, [x23, #4]
   1bb24:	cmp	w0, w19
   1bb28:	b.ls	1bb58 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x190>  // b.plast
   1bb2c:	ldr	w2, [x23]
   1bb30:	mov	w1, w22
   1bb34:	ldr	x3, [x27, #72]
   1bb38:	mov	x0, x21
   1bb3c:	add	w2, w19, w2
   1bb40:	add	w19, w19, #0x1
   1bb44:	ldr	x2, [x3, x2, lsl #3]
   1bb48:	bl	1b7f0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1bb4c:	tst	w0, #0xff
   1bb50:	b.ne	1bb20 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x158>  // b.any
   1bb54:	b	1bab4 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xec>
   1bb58:	ldr	x2, [x21, #24]
   1bb5c:	mov	w0, #0x14                  	// #20
   1bb60:	ldr	x1, [x21, #64]
   1bb64:	add	w25, w25, #0x1
   1bb68:	umaddl	x0, w24, w0, x2
   1bb6c:	cbz	x1, 1bbd0 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x208>
   1bb70:	mov	w2, #0x18                  	// #24
   1bb74:	umull	x24, w24, w2
   1bb78:	ldr	w1, [x1, x24]
   1bb7c:	ldr	w2, [x0, #4]
   1bb80:	mov	w0, #0x1                   	// #1
   1bb84:	add	w1, w1, w2
   1bb88:	cmp	w1, w25
   1bb8c:	b.ne	1bab8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0xf0>  // b.any
   1bb90:	ldr	x1, [x21, #112]
   1bb94:	add	x20, x1, x20
   1bb98:	mov	w1, #0x1                   	// #1
   1bb9c:	stlrb	w1, [x20]
   1bba0:	ldp	x19, x20, [sp, #16]
   1bba4:	ldp	x21, x22, [sp, #32]
   1bba8:	ldp	x23, x24, [sp, #48]
   1bbac:	ldp	x27, x28, [sp, #80]
   1bbb0:	ldr	x25, [sp, #64]
   1bbb4:	ldp	x29, x30, [sp], #96
   1bbb8:	ret
   1bbbc:	nop
   1bbc0:	ldr	x1, [x21, #24]
   1bbc4:	mov	w0, #0x14                  	// #20
   1bbc8:	add	w25, w25, #0x1
   1bbcc:	umaddl	x0, w24, w0, x1
   1bbd0:	ldr	w1, [x0]
   1bbd4:	b	1bb7c <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1b4>
   1bbd8:	ldr	x2, [x21, #24]
   1bbdc:	mov	w0, #0x14                  	// #20
   1bbe0:	add	w25, w25, #0x1
   1bbe4:	umaddl	x0, w24, w0, x2
   1bbe8:	b	1bb70 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)+0x1a8>
   1bbec:	nop
000000000001bbf0 <simpler::hbg::prg::Executor::software(unsigned int)>:
   1bbf0:	stp	x29, x30, [sp, #-160]!
   1bbf4:	mov	x29, sp
   1bbf8:	stp	x19, x20, [sp, #16]
   1bbfc:	mov	w20, w1
   1bc00:	stp	x23, x24, [sp, #48]
   1bc04:	mov	x23, x20
   1bc08:	mov	w24, #0x140                 	// #320
   1bc0c:	add	x20, x20, x20, lsl #2
   1bc10:	mov	x19, x0
   1bc14:	add	x20, x0, x20, lsl #6
   1bc18:	umaddl	x24, w23, w24, x0
   1bc1c:	stp	x21, x22, [sp, #32]
   1bc20:	stp	x26, x27, [sp, #72]
   1bc24:	add	x0, x24, #0x770
   1bc28:	str	x28, [sp, #88]
   1bc2c:	str	x0, [x29, #120]
   1bc30:	ldr	x0, [x29, #120]
   1bc34:	ldr	w0, [x0]
   1bc38:	cmn	w0, #0x1
   1bc3c:	b.eq	1bebc <simpler::hbg::prg::Executor::software(unsigned int)+0x2cc>  // b.none
   1bc40:	mov	w1, #0x18                  	// #24
   1bc44:	ldr	x2, [x19, #152]
   1bc48:	umull	x0, w0, w1
   1bc4c:	add	x3, x2, x0
   1bc50:	ldr	w1, [x3, #8]
   1bc54:	str	w1, [x20, #1904]
   1bc58:	cmn	w1, #0x1
   1bc5c:	b.ne	1bc64 <simpler::hbg::prg::Executor::software(unsigned int)+0x74>  // b.any
   1bc60:	str	w1, [x20, #1908]
   1bc64:	ldr	w4, [x3, #4]
   1bc68:	mov	w1, #0x24                  	// #36
   1bc6c:	ldr	x5, [x2, x0]
   1bc70:	ldr	w21, [x2, x0]
   1bc74:	ldr	x3, [x19, #32]
   1bc78:	umull	x0, w4, w1
   1bc7c:	str	x5, [x29, #104]
   1bc80:	str	w4, [x29, #112]
   1bc84:	add	x28, x3, x0
   1bc88:	ldrb	w1, [x28, #32]
   1bc8c:	cbnz	w1, 1bce0 <simpler::hbg::prg::Executor::software(unsigned int)+0xf0>
   1bc90:	ldr	w1, [x28, #12]
   1bc94:	bfxil	x27, x21, #0, #32
   1bc98:	ldr	w0, [x3, x0]
   1bc9c:	cbnz	w1, 1bca8 <simpler::hbg::prg::Executor::software(unsigned int)+0xb8>
   1bca0:	ldr	x1, [x19, #48]
   1bca4:	ldr	w0, [x1, w0, uxtw #2]
   1bca8:	bfi	x27, x0, #32, #32
   1bcac:	mov	w1, w23
   1bcb0:	mov	x2, x27
   1bcb4:	mov	x0, x19
   1bcb8:	bl	1b9c8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1bcbc:	ands	w0, w0, #0xff
   1bcc0:	b.ne	1bc30 <simpler::hbg::prg::Executor::software(unsigned int)+0x40>  // b.any
   1bcc4:	ldp	x19, x20, [sp, #16]
   1bcc8:	ldp	x21, x22, [sp, #32]
   1bccc:	ldp	x23, x24, [sp, #48]
   1bcd0:	ldp	x26, x27, [sp, #72]
   1bcd4:	ldr	x28, [sp, #88]
   1bcd8:	ldp	x29, x30, [sp], #160
   1bcdc:	ret
   1bce0:	dsb	ld
   1bce4:	ldr	w0, [x28, #24]
   1bce8:	cmp	w0, #0x3f
   1bcec:	b.ls	1bee0 <simpler::hbg::prg::Executor::software(unsigned int)+0x2f0>  // b.plast
   1bcf0:	ldr	w1, [x20, #2104]
   1bcf4:	mov	x22, #0xffffffffffffffff    	// #-1
   1bcf8:	str	x25, [x29, #64]
   1bcfc:	add	w0, w1, w0
   1bd00:	str	w0, [x20, #2104]
   1bd04:	add	x0, x29, #0x98
   1bd08:	mov	w24, #0x0                   	// #0
   1bd0c:	str	x0, [x29, #128]
   1bd10:	b	1bd50 <simpler::hbg::prg::Executor::software(unsigned int)+0x160>
   1bd14:	nop
   1bd18:	ldr	x1, [x19, #48]
   1bd1c:	add	w0, w24, w2
   1bd20:	ldr	w0, [x1, x0, lsl #2]
   1bd24:	bfi	x26, x0, #32, #32
   1bd28:	mov	x0, x19
   1bd2c:	mov	x1, x26
   1bd30:	bl	1ac88 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1bd34:	add	x25, x0, #0xc0
   1bd38:	ldrb	w6, [x25, #17]
   1bd3c:	cbnz	w6, 1bd94 <simpler::hbg::prg::Executor::software(unsigned int)+0x1a4>
   1bd40:	ldr	w0, [x28, #24]
   1bd44:	add	w24, w24, #0x1
   1bd48:	cmp	w0, w24
   1bd4c:	b.ls	1be88 <simpler::hbg::prg::Executor::software(unsigned int)+0x298>  // b.plast
   1bd50:	ldr	w0, [x28, #12]
   1bd54:	bfxil	x26, x21, #0, #32
   1bd58:	ldr	w2, [x28]
   1bd5c:	cbz	w0, 1bd18 <simpler::hbg::prg::Executor::software(unsigned int)+0x128>
   1bd60:	udiv	w1, w24, w0
   1bd64:	ldp	w6, w7, [x28, #4]
   1bd68:	msub	w0, w1, w0, w24
   1bd6c:	mul	w0, w0, w7
   1bd70:	madd	w0, w1, w6, w0
   1bd74:	add	w0, w0, w2
   1bd78:	bfi	x26, x0, #32, #32
   1bd7c:	mov	x0, x19
   1bd80:	mov	x1, x26
   1bd84:	bl	1ac88 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1bd88:	add	x25, x0, #0xc0
   1bd8c:	ldrb	w6, [x25, #17]
   1bd90:	cbz	w6, 1bd40 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>
   1bd94:	ldrb	w8, [x25, #16]
   1bd98:	ldr	x1, [x0, #192]
   1bd9c:	ldr	x0, [x29, #128]
   1bda0:	and	x2, x8, #0xff
   1bda4:	stp	w6, w8, [x29, #136]
   1bda8:	str	xzr, [x29, #152]
   1bdac:	bl	8f50 <memcpy@plt>
   1bdb0:	ldp	w6, w8, [x29, #136]
   1bdb4:	lsl	w8, w8, #3
   1bdb8:	cmp	w8, #0x3f
   1bdbc:	b.hi	1bdd8 <simpler::hbg::prg::Executor::software(unsigned int)+0x1e8>  // b.pmore
   1bdc0:	ldr	x0, [x29, #152]
   1bdc4:	mov	w1, #0x40                  	// #64
   1bdc8:	sub	w1, w1, w8
   1bdcc:	lsl	x8, x0, x1
   1bdd0:	asr	x8, x8, x1
   1bdd4:	str	x8, [x29, #152]
   1bdd8:	cmp	w6, #0x3
   1bddc:	b.eq	1bf08 <simpler::hbg::prg::Executor::software(unsigned int)+0x318>  // b.none
   1bde0:	b.ls	1be60 <simpler::hbg::prg::Executor::software(unsigned int)+0x270>  // b.plast
   1bde4:	cmp	w6, #0x5
   1bde8:	b.eq	1bf50 <simpler::hbg::prg::Executor::software(unsigned int)+0x360>  // b.none
   1bdec:	b.cc	1bf38 <simpler::hbg::prg::Executor::software(unsigned int)+0x348>  // b.lo, b.ul, b.last
   1bdf0:	cmp	w6, #0x6
   1bdf4:	b.ne	1bd40 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1bdf8:	ldr	x0, [x29, #152]
   1bdfc:	ldr	x1, [x25, #8]
   1be00:	cmp	x1, x0
   1be04:	cset	w0, ge	// ge = tcont
   1be08:	cbnz	w0, 1bd40 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>
   1be0c:	ldr	w1, [x20, #2100]
   1be10:	mov	x0, #0x1                   	// #1
   1be14:	lsl	x0, x0, x24
   1be18:	mov	x2, x26
   1be1c:	add	w1, w1, #0x1
   1be20:	str	w1, [x20, #2100]
   1be24:	bic	x22, x22, x0
   1be28:	mov	w1, w23
   1be2c:	mov	x0, x19
   1be30:	bl	1b9c8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1be34:	ands	w0, w0, #0xff
   1be38:	b.ne	1bd40 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1be3c:	ldr	x25, [x29, #64]
   1be40:	ldp	x19, x20, [sp, #16]
   1be44:	ldp	x21, x22, [sp, #32]
   1be48:	ldp	x23, x24, [sp, #48]
   1be4c:	ldp	x26, x27, [sp, #72]
   1be50:	ldr	x28, [sp, #88]
   1be54:	ldp	x29, x30, [sp], #160
   1be58:	ret
   1be5c:	nop
   1be60:	cmp	w6, #0x1
   1be64:	b.eq	1bf20 <simpler::hbg::prg::Executor::software(unsigned int)+0x330>  // b.none
   1be68:	cmp	w6, #0x2
   1be6c:	b.ne	1bd40 <simpler::hbg::prg::Executor::software(unsigned int)+0x150>  // b.any
   1be70:	ldr	x0, [x29, #152]
   1be74:	ldr	x1, [x25, #8]
   1be78:	cmp	x1, x0
   1be7c:	cset	w0, ne	// ne = any
   1be80:	b	1be08 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1be84:	nop
   1be88:	ldr	x25, [x29, #64]
   1be8c:	cbz	x22, 1bc30 <simpler::hbg::prg::Executor::software(unsigned int)+0x40>
   1be90:	ldp	x2, x4, [x29, #104]
   1be94:	mov	x0, x19
   1be98:	mov	x3, x22
   1be9c:	mov	w1, w23
   1bea0:	bfxil	x2, x21, #0, #32
   1bea4:	bfi	x2, x4, #32, #32
   1bea8:	bl	1b4e0 <simpler::hbg::prg::Executor::issue(unsigned int, simpler::hbg::prg::Ticket, unsigned long)>
   1beac:	ldr	x0, [x29, #120]
   1beb0:	ldr	w0, [x0]
   1beb4:	cmn	w0, #0x1
   1beb8:	b.ne	1bc40 <simpler::hbg::prg::Executor::software(unsigned int)+0x50>  // b.any
   1bebc:	ldp	x19, x20, [sp, #16]
   1bec0:	mov	w0, #0x1                   	// #1
   1bec4:	ldp	x21, x22, [sp, #32]
   1bec8:	ldp	x23, x24, [sp, #48]
   1becc:	ldp	x26, x27, [sp, #72]
   1bed0:	ldr	x28, [sp, #88]
   1bed4:	ldp	x29, x30, [sp], #160
   1bed8:	ret
   1bedc:	nop
   1bee0:	ldr	w1, [x20, #2104]
   1bee4:	mov	x22, #0x1                   	// #1
   1bee8:	lsl	x22, x22, x0
   1beec:	sub	x22, x22, #0x1
   1bef0:	add	w1, w1, w0
   1bef4:	str	w1, [x20, #2104]
   1bef8:	cbz	w0, 1be8c <simpler::hbg::prg::Executor::software(unsigned int)+0x29c>
   1befc:	str	x25, [x29, #64]
   1bf00:	b	1bd04 <simpler::hbg::prg::Executor::software(unsigned int)+0x114>
   1bf04:	nop
   1bf08:	ldr	x0, [x29, #152]
   1bf0c:	ldr	x1, [x25, #8]
   1bf10:	cmp	x1, x0
   1bf14:	cset	w0, lt	// lt = tstop
   1bf18:	b	1be08 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1bf1c:	nop
   1bf20:	ldr	x0, [x29, #152]
   1bf24:	ldr	x1, [x25, #8]
   1bf28:	cmp	x1, x0
   1bf2c:	cset	w0, eq	// eq = none
   1bf30:	b	1be08 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1bf34:	nop
   1bf38:	ldr	x0, [x29, #152]
   1bf3c:	ldr	x1, [x25, #8]
   1bf40:	cmp	x1, x0
   1bf44:	cset	w0, gt
   1bf48:	b	1be08 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1bf4c:	nop
   1bf50:	ldr	x0, [x29, #152]
   1bf54:	ldr	x1, [x25, #8]
   1bf58:	cmp	x1, x0
   1bf5c:	cset	w0, le
   1bf60:	b	1be08 <simpler::hbg::prg::Executor::software(unsigned int)+0x218>
   1bf64:	nop
000000000001bf68 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)>:
   1bf68:	ldr	x4, [x0, #8]
   1bf6c:	ldur	x3, [x2, #-64]
   1bf70:	ldr	w4, [x4, #44]
   1bf74:	lsr	x5, x3, #62
   1bf78:	cbnz	x5, 1bfb8 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x50>
   1bf7c:	mov	w5, w3
   1bf80:	cmp	w3, w4
   1bf84:	b.cs	1bfb0 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.hs, b.nlast
   1bf88:	ldr	x7, [x0, #24]
   1bf8c:	and	x6, x3, #0xffffffff
   1bf90:	add	x4, x6, x6, lsl #2
   1bf94:	mov	w3, #0x0                   	// #0
   1bf98:	add	x4, x7, x4, lsl #2
   1bf9c:	ldr	w7, [x4, #4]
   1bfa0:	ldr	w8, [x4, #16]
   1bfa4:	sub	w7, w7, w8
   1bfa8:	cmp	w7, w3
   1bfac:	b.hi	1bfe8 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x80>  // b.pmore
   1bfb0:	mov	w0, #0x0                   	// #0
   1bfb4:	ret
   1bfb8:	ubfx	x5, x3, #32, #20
   1bfbc:	cmp	w5, w4
   1bfc0:	b.cs	1bfb0 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.hs, b.nlast
   1bfc4:	ldr	x7, [x0, #24]
   1bfc8:	mov	w4, #0x14                  	// #20
   1bfcc:	mov	w6, w5
   1bfd0:	umaddl	x4, w5, w4, x7
   1bfd4:	ldr	w7, [x4, #4]
   1bfd8:	ldr	w8, [x4, #16]
   1bfdc:	sub	w7, w7, w8
   1bfe0:	cmp	w7, w3
   1bfe4:	b.ls	1bfb0 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x48>  // b.plast
   1bfe8:	stp	x29, x30, [sp, #-48]!
   1bfec:	mov	x29, sp
   1bff0:	ldr	x7, [x0, #64]
   1bff4:	stp	x21, x22, [sp, #32]
   1bff8:	mov	x22, #0x0                   	// #0
   1bffc:	stp	x19, x20, [sp, #16]
   1c000:	bfxil	x22, x5, #0, #32
   1c004:	cbz	x7, 1c098 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x130>
   1c008:	add	x6, x6, x6, lsl #1
   1c00c:	lsl	x6, x6, #3
   1c010:	ldr	w4, [x7, x6]
   1c014:	add	w3, w4, w3
   1c018:	mov	x20, x2
   1c01c:	mov	w21, w1
   1c020:	mov	x19, x0
   1c024:	bfi	x22, x3, #32, #32
   1c028:	mov	x1, x22
   1c02c:	bl	1ac88 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1c030:	cmp	x20, x0
   1c034:	b.eq	1c050 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xe8>  // b.none
   1c038:	mov	w0, #0x0                   	// #0
   1c03c:	ldp	x19, x20, [sp, #16]
   1c040:	ldp	x21, x22, [sp, #32]
   1c044:	ldp	x29, x30, [sp], #48
   1c048:	ret
   1c04c:	nop
   1c050:	mov	x2, x22
   1c054:	mov	w1, w21
   1c058:	mov	x0, x19
   1c05c:	bl	1b9c8 <simpler::hbg::prg::Executor::finish(unsigned int, simpler::hbg::prg::Ticket)>
   1c060:	ands	w0, w0, #0xff
   1c064:	b.eq	1c038 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xd0>  // b.none
   1c068:	mov	w1, #0x140                 	// #320
   1c06c:	umaddl	x1, w21, w1, x19
   1c070:	ldr	w1, [x1, #1904]
   1c074:	cmn	w1, #0x1
   1c078:	b.eq	1c03c <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xd4>  // b.none
   1c07c:	mov	w1, w21
   1c080:	mov	x0, x19
   1c084:	ldp	x21, x22, [sp, #32]
   1c088:	ldp	x19, x20, [sp, #16]
   1c08c:	ldp	x29, x30, [sp], #48
   1c090:	b	1bbf0 <simpler::hbg::prg::Executor::software(unsigned int)>
   1c094:	nop
   1c098:	ldr	w4, [x4]
   1c09c:	b	1c014 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0xac>
000000000001c0a0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)::{lambda(void*, ChipTaskSlotState&)#1}::_FUN(void*, ChipTaskSlotState&)>:
   1c0a0:	dsb	ld
   1c0a4:	ldr	w3, [x0, #168]
   1c0a8:	mov	x2, x1
   1c0ac:	sub	w1, w3, #0x1
   1c0b0:	b	1bf68 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)>
   1c0b4:	nop
000000000001c0b8 <simpler::hbg::prg::Executor::flush(unsigned int)>:
   1c0b8:	mov	w9, w1
   1c0bc:	add	x8, x9, x9, lsl #2
   1c0c0:	add	x7, x0, x8, lsl #6
   1c0c4:	ldr	x5, [x7, #2056]
   1c0c8:	cbz	x5, 1c198 <simpler::hbg::prg::Executor::flush(unsigned int)+0xe0>
   1c0cc:	mov	w3, #0x28                  	// #40
   1c0d0:	mov	x2, #0xef                  	// #239
   1c0d4:	mvni	v0.2s, #0x0
   1c0d8:	mov	w10, #0xaaab                	// #43691
   1c0dc:	umaddl	x1, w1, w3, x2
   1c0e0:	lsl	x8, x8, #3
   1c0e4:	movk	w10, #0xaaaa, lsl #16
   1c0e8:	mov	w11, #0x18                  	// #24
   1c0ec:	rbit	x3, x5
   1c0f0:	clz	x3, x3
   1c0f4:	umull	x2, w3, w10
   1c0f8:	lsr	x2, x2, #32
   1c0fc:	lsr	w2, w2, #1
   1c100:	add	w4, w2, w2, lsl #1
   1c104:	add	x12, x2, x2, lsl #1
   1c108:	sub	w3, w3, w4
   1c10c:	add	x4, x3, x1
   1c110:	add	x4, x4, x12
   1c114:	lsl	x4, x4, #3
   1c118:	ldr	w13, [x0, x4]
   1c11c:	cmn	w13, #0x1
   1c120:	b.eq	1c180 <simpler::hbg::prg::Executor::flush(unsigned int)+0xc8>  // b.none
   1c124:	add	x6, x8, x12
   1c128:	add	x4, x3, #0x9
   1c12c:	add	x6, x6, x3
   1c130:	add	x4, x4, x12
   1c134:	add	x6, x0, x6, lsl #3
   1c138:	add	x4, x0, x4, lsl #6
   1c13c:	ldr	x14, [x0, #152]
   1c140:	ldr	w6, [x6, #1916]
   1c144:	ldr	w12, [x4]
   1c148:	umaddl	x6, w6, w11, x14
   1c14c:	str	w12, [x6, #8]
   1c150:	ldaxr	w14, [x4]
   1c154:	cmp	w14, w12
   1c158:	b.ne	1c164 <simpler::hbg::prg::Executor::flush(unsigned int)+0xac>  // b.any
   1c15c:	stlxr	w15, w13, [x4]
   1c160:	cmp	w15, #0x0
   1c164:	mov	w12, w14
   1c168:	b.ne	1c14c <simpler::hbg::prg::Executor::flush(unsigned int)+0x94>  // b.any
   1c16c:	add	x2, x2, x2, lsl #1
   1c170:	add	x2, x8, x2
   1c174:	add	x2, x3, x2
   1c178:	add	x2, x0, x2, lsl #3
   1c17c:	str	d0, [x2, #1912]
   1c180:	ldr	w2, [x7, #2064]
   1c184:	sub	x3, x5, #0x1
   1c188:	ands	x5, x5, x3
   1c18c:	add	w2, w2, #0x1
   1c190:	str	w2, [x7, #2064]
   1c194:	b.ne	1c0ec <simpler::hbg::prg::Executor::flush(unsigned int)+0x34>  // b.any
   1c198:	add	x9, x9, x9, lsl #2
   1c19c:	add	x0, x0, x9, lsl #6
   1c1a0:	str	xzr, [x0, #2056]
   1c1a4:	ret
000000000001c1a8 <simpler::hbg::prg::Executor::advance()>:
   1c1a8:	ldrb	w6, [x0, #1764]
   1c1ac:	cbz	w6, 1c270 <simpler::hbg::prg::Executor::advance()+0xc8>
   1c1b0:	ldr	x3, [x0, #8]
   1c1b4:	ldr	w1, [x3, #12]
   1c1b8:	cbz	w1, 1c240 <simpler::hbg::prg::Executor::advance()+0x98>
   1c1bc:	cmp	w6, #0x1
   1c1c0:	ldr	w5, [x0, #1760]
   1c1c4:	ldr	x4, [x0, #144]
   1c1c8:	b.eq	1c210 <simpler::hbg::prg::Executor::advance()+0x68>  // b.none
   1c1cc:	mov	w2, #0x0                   	// #0
   1c1d0:	b	1c1e4 <simpler::hbg::prg::Executor::advance()+0x3c>
   1c1d4:	nop
   1c1d8:	ldr	w1, [x3, #12]
   1c1dc:	cmp	w1, w2
   1c1e0:	b.ls	1c240 <simpler::hbg::prg::Executor::advance()+0x98>  // b.plast
   1c1e4:	ubfiz	x1, x2, #6, #32
   1c1e8:	add	x1, x4, x1
   1c1ec:	add	x1, x1, #0x4
   1c1f0:	ldar	w1, [x1]
   1c1f4:	add	w2, w2, #0x1
   1c1f8:	cmp	w5, w1
   1c1fc:	b.eq	1c1d8 <simpler::hbg::prg::Executor::advance()+0x30>  // b.none
   1c200:	mov	w1, #0x0                   	// #0
   1c204:	mov	w0, w1
   1c208:	ret
   1c20c:	nop
   1c210:	mov	w1, #0x0                   	// #0
   1c214:	b	1c224 <simpler::hbg::prg::Executor::advance()+0x7c>
   1c218:	ldr	w2, [x3, #12]
   1c21c:	cmp	w1, w2
   1c220:	b.cs	1c240 <simpler::hbg::prg::Executor::advance()+0x98>  // b.hs, b.nlast
   1c224:	ubfiz	x2, x1, #6, #32
   1c228:	add	x2, x4, x2
   1c22c:	ldar	w2, [x2]
   1c230:	add	w1, w1, #0x1
   1c234:	cmp	w5, w2
   1c238:	b.eq	1c218 <simpler::hbg::prg::Executor::advance()+0x70>  // b.none
   1c23c:	b	1c200 <simpler::hbg::prg::Executor::advance()+0x58>
   1c240:	cmp	w6, #0x1
   1c244:	b.eq	1c360 <simpler::hbg::prg::Executor::advance()+0x1b8>  // b.none
   1c248:	cmp	w6, #0x2
   1c24c:	b.ne	1c200 <simpler::hbg::prg::Executor::advance()+0x58>  // b.any
   1c250:	strb	wzr, [x0, #1764]
   1c254:	mov	w1, #0x1                   	// #1
   1c258:	cmp	w6, w1
   1c25c:	b.ne	1c204 <simpler::hbg::prg::Executor::advance()+0x5c>  // b.any
   1c260:	add	x2, x0, #0x184
   1c264:	ldr	w0, [x0, #1760]
   1c268:	stlr	w0, [x2]
   1c26c:	b	1c204 <simpler::hbg::prg::Executor::advance()+0x5c>
   1c270:	add	x1, x0, #0x1c0
   1c274:	ldr	x5, [x0, #152]
   1c278:	ldr	w2, [x1]
   1c27c:	cmn	w2, #0x1
   1c280:	mov	w4, #0xffffffff            	// #-1
   1c284:	b.eq	1c358 <simpler::hbg::prg::Executor::advance()+0x1b0>  // b.none
   1c288:	ldaxr	w7, [x1]
   1c28c:	stxr	w2, w4, [x1]
   1c290:	cbnz	w2, 1c288 <simpler::hbg::prg::Executor::advance()+0xe0>
   1c294:	mov	w1, w7
   1c298:	mov	w6, #0x18                  	// #24
   1c29c:	cmp	w7, w4
   1c2a0:	b.ne	1c2ac <simpler::hbg::prg::Executor::advance()+0x104>  // b.any
   1c2a4:	b	1c358 <simpler::hbg::prg::Executor::advance()+0x1b0>
   1c2a8:	mov	w1, w3
   1c2ac:	umaddl	x2, w1, w6, x5
   1c2b0:	ldr	w3, [x2, #8]
   1c2b4:	str	w4, [x2, #8]
   1c2b8:	mov	w4, w1
   1c2bc:	cmn	w3, #0x1
   1c2c0:	b.ne	1c2a8 <simpler::hbg::prg::Executor::advance()+0x100>  // b.any
   1c2c4:	ldr	w2, [x0, #1768]
   1c2c8:	cmn	w2, #0x1
   1c2cc:	b.eq	1c350 <simpler::hbg::prg::Executor::advance()+0x1a8>  // b.none
   1c2d0:	ldr	w2, [x0, #1772]
   1c2d4:	umaddl	x5, w2, w6, x5
   1c2d8:	str	w1, [x5, #8]
   1c2dc:	ldr	w1, [x0, #1768]
   1c2e0:	str	w7, [x0, #1772]
   1c2e4:	cmn	w1, #0x1
   1c2e8:	b.eq	1c200 <simpler::hbg::prg::Executor::advance()+0x58>  // b.none
   1c2ec:	ldrb	w2, [x0, #1764]
   1c2f0:	cbnz	w2, 1c200 <simpler::hbg::prg::Executor::advance()+0x58>
   1c2f4:	ldr	w2, [x0, #1760]
   1c2f8:	cmn	w2, #0x1
   1c2fc:	b.eq	1c200 <simpler::hbg::prg::Executor::advance()+0x58>  // b.none
   1c300:	mov	w5, #0x18                  	// #24
   1c304:	ldr	x4, [x0, #152]
   1c308:	mov	w3, #0x1                   	// #1
   1c30c:	strb	w3, [x0, #1764]
   1c310:	umull	x1, w1, w5
   1c314:	add	w2, w2, #0x1
   1c318:	add	x3, x4, x1
   1c31c:	ldr	w3, [x3, #8]
   1c320:	str	w3, [x0, #1768]
   1c324:	str	w2, [x0, #1760]
   1c328:	cmn	w3, #0x1
   1c32c:	b.ne	1c334 <simpler::hbg::prg::Executor::advance()+0x18c>  // b.any
   1c330:	str	w3, [x0, #1772]
   1c334:	ldr	x3, [x4, x1]
   1c338:	add	x1, x0, #0x180
   1c33c:	str	x3, [x0, #392]
   1c340:	stlr	w2, [x1]
   1c344:	mov	w1, #0x1                   	// #1
   1c348:	b	1c204 <simpler::hbg::prg::Executor::advance()+0x5c>
   1c34c:	nop
   1c350:	str	w1, [x0, #1768]
   1c354:	b	1c2e0 <simpler::hbg::prg::Executor::advance()+0x138>
   1c358:	ldr	w1, [x0, #1768]
   1c35c:	b	1c2e4 <simpler::hbg::prg::Executor::advance()+0x13c>
   1c360:	mov	w1, #0x2                   	// #2
   1c364:	strb	w1, [x0, #1764]
   1c368:	b	1c254 <simpler::hbg::prg::Executor::advance()+0xac>
   1c36c:	nop
000000000001c370 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)>:
   1c370:	stp	x29, x30, [sp, #-176]!
   1c374:	mov	x29, sp
   1c378:	ldr	x3, [x0]
   1c37c:	str	x25, [sp, #64]
   1c380:	ldr	x4, [x3, #8]
   1c384:	ldr	x25, [x4, #16]
   1c388:	cbz	x25, 1c7ec <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x47c>
   1c38c:	str	x24, [x29, #56]
   1c390:	str	x26, [x29, #72]
   1c394:	ldr	x26, [x3]
   1c398:	add	x24, x26, #0x680
   1c39c:	add	x3, x24, #0x30, lsl #12
   1c3a0:	ldr	w3, [x3, #2056]
   1c3a4:	cbz	w3, 1c7d0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x460>
   1c3a8:	stp	x21, x22, [x29, #32]
   1c3ac:	mov	w4, #0x1                   	// #1
   1c3b0:	adrp	x22, 1c000 <simpler::hbg::prg::Executor::complete(unsigned int, ChipTaskSlotState&)+0x98>
   1c3b4:	str	x0, [x29, #152]
   1c3b8:	stp	x19, x20, [x29, #16]
   1c3bc:	add	x0, x22, #0xa0
   1c3c0:	stp	x27, x28, [x29, #80]
   1c3c4:	str	x23, [x29, #48]
   1c3c8:	str	x1, [x29, #120]
   1c3cc:	str	w2, [x29, #168]
   1c3d0:	str	x0, [x29, #128]
   1c3d4:	str	d8, [x29, #96]
   1c3d8:	ldaxr	w0, [x24]
   1c3dc:	cmp	w0, #0x0
   1c3e0:	b.ne	1c3ec <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x7c>  // b.any
   1c3e4:	stxr	w1, w4, [x24]
   1c3e8:	cbnz	w1, 1c3d8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x68>
   1c3ec:	b.ne	1c930 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5c0>  // b.any
   1c3f0:	movi	v8.2s, #0x0
   1c3f4:	add	x27, x25, #0x40
   1c3f8:	add	x28, x24, #0x30, lsl #12
   1c3fc:	mov	w22, w4
   1c400:	mov	w21, #0xc20                 	// #3104
   1c404:	mov	x20, #0x10                  	// #16
   1c408:	str	wzr, [x29, #172]
   1c40c:	ldr	x1, [x27]
   1c410:	ldr	x0, [x25]
   1c414:	cmp	x1, x0
   1c418:	b.cc	1c588 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x218>  // b.lo, b.ul, b.last
   1c41c:	add	x0, x24, #0x30, lsl #12
   1c420:	ldr	w0, [x0, #2056]
   1c424:	subs	w28, w0, #0x1
   1c428:	b.mi	1c568 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1f8>  // b.first
   1c42c:	mov	w0, #0xc20                 	// #3104
   1c430:	adrp	x23, 5a000 <__FRAME_END__+0x1081c>
   1c434:	mov	w25, #0x1                   	// #1
   1c438:	smull	x0, w28, w0
   1c43c:	ldr	x22, [x23, #3912]
   1c440:	add	x1, x0, #0x69c
   1c444:	add	x0, x0, #0x18
   1c448:	add	x21, x26, x1
   1c44c:	add	x20, x24, x0
   1c450:	ldr	w1, [x21, #3068]
   1c454:	cmp	w1, #0x0
   1c458:	b.le	1c540 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1d0>
   1c45c:	ldr	x0, [x23, #3912]
   1c460:	mov	x8, x20
   1c464:	mov	x26, x21
   1c468:	mov	x9, #0xffffffffffffffff    	// #-1
   1c46c:	mov	w19, #0x0                   	// #0
   1c470:	str	x0, [x29, #144]
   1c474:	ldrb	w0, [x26, #4]
   1c478:	cbnz	w0, 1c52c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1bc>
   1c47c:	ldr	w0, [x26]
   1c480:	cbz	w0, 1c4d8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x168>
   1c484:	cmp	w0, #0x1
   1c488:	b.ls	1c4ec <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x17c>  // b.plast
   1c48c:	mov	w3, #0x65                  	// #101
   1c490:	stlr	wzr, [x24]
   1c494:	cbnz	w3, 1c720 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1c498:	ldr	x2, [x29, #152]
   1c49c:	mov	w0, #0x1                   	// #1
   1c4a0:	ldr	w3, [x29, #172]
   1c4a4:	ldr	w1, [x2, #1784]
   1c4a8:	add	w23, w1, w3
   1c4ac:	str	w23, [x2, #1784]
   1c4b0:	ldp	x19, x20, [x29, #16]
   1c4b4:	ldp	x21, x22, [x29, #32]
   1c4b8:	ldp	x23, x24, [x29, #48]
   1c4bc:	ldp	x26, x27, [x29, #72]
   1c4c0:	ldr	x28, [x29, #88]
   1c4c4:	ldr	d8, [x29, #96]
   1c4c8:	ldr	x25, [sp, #64]
   1c4cc:	ldp	x29, x30, [sp], #176
   1c4d0:	ret
   1c4d4:	nop
   1c4d8:	ldur	x1, [x26, #12]
   1c4dc:	cbz	x1, 1c4ec <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x17c>
   1c4e0:	and	x27, x1, #0xffffffffffffffc0
   1c4e4:	cmp	x27, x9
   1c4e8:	b.ne	1c778 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x408>  // b.any
   1c4ec:	ldr	x1, [x29, #144]
   1c4f0:	sbfiz	x0, x0, #4, #32
   1c4f4:	str	x9, [x29, #160]
   1c4f8:	ldr	x1, [x1, x0]
   1c4fc:	cbz	x1, 1c48c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x11c>
   1c500:	mov	x0, x8
   1c504:	str	x8, [x29, #136]
   1c508:	blr	x1
   1c50c:	and	w1, w0, #0xff
   1c510:	cmp	w1, #0x2
   1c514:	ldr	x8, [x29, #136]
   1c518:	ldr	x9, [x29, #160]
   1c51c:	b.eq	1c938 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5c8>  // b.none
   1c520:	cmp	w1, #0x1
   1c524:	b.eq	1c8f8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x588>  // b.none
   1c528:	ldr	w1, [x21, #3068]
   1c52c:	add	w19, w19, #0x1
   1c530:	add	x26, x26, #0x30
   1c534:	add	x8, x8, #0x30
   1c538:	cmp	w19, w1
   1c53c:	b.lt	1c474 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x104>  // b.tstop
   1c540:	ldrb	w0, [x21, #3076]
   1c544:	cbz	w0, 1c554 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1e4>
   1c548:	ldr	w0, [x21, #3072]
   1c54c:	cmp	w0, #0x0
   1c550:	b.le	1c898 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x528>
   1c554:	sub	w28, w28, #0x1
   1c558:	sub	x21, x21, #0xc20
   1c55c:	sub	x20, x20, #0xc20
   1c560:	cmn	w28, #0x1
   1c564:	b.ne	1c450 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xe0>  // b.any
   1c568:	stlr	wzr, [x24]
   1c56c:	ldr	x2, [x29, #152]
   1c570:	mov	w0, #0x1                   	// #1
   1c574:	ldr	w3, [x29, #172]
   1c578:	ldr	w1, [x2, #1784]
   1c57c:	add	w23, w1, w3
   1c580:	str	w23, [x2, #1784]
   1c584:	b	1c4b0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x140>
   1c588:	and	x0, x1, #0xfff
   1c58c:	add	x2, x0, #0x2
   1c590:	add	x2, x25, x2, lsl #6
   1c594:	ldar	x3, [x2]
   1c598:	add	x1, x1, #0x1
   1c59c:	cmp	x3, x1
   1c5a0:	b.ne	1c41c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0xac>  // b.any
   1c5a4:	add	x0, x25, x0, lsl #6
   1c5a8:	ldr	x2, [x2, #8]
   1c5ac:	ldp	w11, w12, [x0, #160]
   1c5b0:	ldr	w9, [x0, #168]
   1c5b4:	ldp	x1, x10, [x0, #144]
   1c5b8:	ldr	w0, [x0, #172]
   1c5bc:	stlr	x3, [x27]
   1c5c0:	cbnz	w0, 1c6b0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x340>
   1c5c4:	ldr	w8, [x28, #2056]
   1c5c8:	cmp	w8, #0x0
   1c5cc:	b.le	1c618 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2a8>
   1c5d0:	ldr	x0, [x24, #16]
   1c5d4:	cmp	x2, x0
   1c5d8:	b.eq	1c900 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x590>  // b.none
   1c5dc:	mov	x3, #0x12b0                	// #4784
   1c5e0:	add	x0, x26, x3
   1c5e4:	mov	w3, #0x0                   	// #0
   1c5e8:	b	1c5fc <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x28c>
   1c5ec:	nop
   1c5f0:	ldr	x7, [x7]
   1c5f4:	cmp	x7, x2
   1c5f8:	b.eq	1c768 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3f8>  // b.none
   1c5fc:	add	x0, x0, #0xc20
   1c600:	add	w3, w3, #0x1
   1c604:	sub	x7, x0, #0xc20
   1c608:	cmp	w3, w8
   1c60c:	b.ne	1c5f0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x280>  // b.any
   1c610:	cmp	w8, #0x3f
   1c614:	b.gt	1c918 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5a8>
   1c618:	sxtw	x7, w8
   1c61c:	smull	x3, w8, w21
   1c620:	add	x0, x7, x7, lsl #1
   1c624:	add	w8, w8, #0x1
   1c628:	add	x0, x7, x0, lsl #5
   1c62c:	add	x7, x24, x3
   1c630:	str	w8, [x28, #2056]
   1c634:	lsl	x0, x0, #5
   1c638:	add	x3, x3, #0x8
   1c63c:	str	x2, [x7, #16]
   1c640:	add	x2, x24, x0
   1c644:	add	x3, x24, x3
   1c648:	str	xzr, [x2, #8]
   1c64c:	strb	wzr, [x2, #3104]
   1c650:	str	d8, [x2, #3096]
   1c654:	ldr	w2, [x3, #3088]
   1c658:	cmp	w2, #0x3f
   1c65c:	b.gt	1c90c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x59c>
   1c660:	sxtw	x0, w2
   1c664:	mov	w8, #0x30                  	// #48
   1c668:	add	x0, x0, x0, lsl #1
   1c66c:	add	w7, w2, #0x1
   1c670:	add	x0, x3, x0, lsl #4
   1c674:	smaddl	x2, w2, w8, x3
   1c678:	str	w7, [x3, #3088]
   1c67c:	cmp	w9, #0x0
   1c680:	str	x1, [x0, #40]
   1c684:	csel	x1, x1, xzr, eq	// eq = none
   1c688:	strb	wzr, [x0, #24]
   1c68c:	strb	wzr, [x0, #25]
   1c690:	stp	w12, w9, [x0, #16]
   1c694:	str	x10, [x2, #48]
   1c698:	str	x1, [x0, #32]
   1c69c:	str	w11, [x2, #56]
   1c6a0:	ldr	w0, [x3, #3092]
   1c6a4:	add	w0, w0, #0x1
   1c6a8:	str	w0, [x3, #3092]
   1c6ac:	b	1c40c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1c6b0:	cmp	w0, #0x1
   1c6b4:	b.ne	1c90c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x59c>  // b.any
   1c6b8:	ldr	w8, [x28, #2056]
   1c6bc:	cmp	w8, #0x0
   1c6c0:	b.le	1c700 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x390>
   1c6c4:	ldr	x0, [x24, #16]
   1c6c8:	cmp	x2, x0
   1c6cc:	b.eq	1c740 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3d0>  // b.none
   1c6d0:	mov	x0, #0x12b0                	// #4784
   1c6d4:	mov	w3, #0x0                   	// #0
   1c6d8:	add	x0, x26, x0
   1c6dc:	b	1c6ec <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x37c>
   1c6e0:	ldr	x7, [x7]
   1c6e4:	cmp	x7, x2
   1c6e8:	b.eq	1c744 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3d4>  // b.none
   1c6ec:	add	x0, x0, #0xc20
   1c6f0:	add	w3, w3, #0x1
   1c6f4:	sub	x7, x0, #0xc20
   1c6f8:	cmp	w3, w8
   1c6fc:	b.ne	1c6e0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x370>  // b.any
   1c700:	cbz	x26, 1c820 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4b0>
   1c704:	ldr	x2, [x29, #128]
   1c708:	ldr	x0, [x29, #152]
   1c70c:	blr	x2
   1c710:	tst	w0, #0xff
   1c714:	b.ne	1c888 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x518>  // b.any
   1c718:	stlr	wzr, [x24]
   1c71c:	mov	w3, #0x65                  	// #101
   1c720:	ldr	x0, [x29, #152]
   1c724:	ldr	w2, [x29, #168]
   1c728:	ldr	x1, [x29, #120]
   1c72c:	ldr	x0, [x0]
   1c730:	bl	a200 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1c734:	mov	w0, #0x0                   	// #0
   1c738:	b	1c4b0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x140>
   1c73c:	nop
   1c740:	mov	w3, #0x0                   	// #0
   1c744:	smaddl	x0, w3, w21, x26
   1c748:	ldr	x2, [x0, #1672]
   1c74c:	cbz	x2, 1c818 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4a8>
   1c750:	sxtw	x3, w3
   1c754:	add	x0, x3, x3, lsl #1
   1c758:	add	x3, x3, x0, lsl #5
   1c75c:	add	x3, x24, x3, lsl #5
   1c760:	strb	w22, [x3, #3104]
   1c764:	b	1c40c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1c768:	mov	x0, #0x8                   	// #8
   1c76c:	smaddl	x3, w3, w21, x0
   1c770:	add	x3, x24, x3
   1c774:	b	1c654 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2e4>
   1c778:	mov	x0, x27
   1c77c:	str	x8, [x29, #160]
   1c780:	mov	x1, #0x4                   	// #4
   1c784:	bl	ac68 <aicpu_cache_maintenance::invalidate_range_impl(void const*, unsigned long)>
   1c788:	ldrb	w0, [x26, #4]
   1c78c:	ldr	x8, [x29, #160]
   1c790:	cbz	w0, 1c924 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5b4>
   1c794:	ldrb	w0, [x26, #5]
   1c798:	strb	w25, [x26, #4]
   1c79c:	cbz	w0, 1c800 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x490>
   1c7a0:	ldr	w0, [x21, #3072]
   1c7a4:	add	w19, w19, #0x1
   1c7a8:	ldr	w1, [x21, #3068]
   1c7ac:	mov	x9, x27
   1c7b0:	sub	w0, w0, #0x1
   1c7b4:	str	w0, [x21, #3072]
   1c7b8:	add	x26, x26, #0x30
   1c7bc:	add	x8, x8, #0x30
   1c7c0:	cmp	w19, w1
   1c7c4:	b.lt	1c474 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x104>  // b.tstop
   1c7c8:	b	1c540 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1d0>
   1c7cc:	nop
   1c7d0:	add	x3, x25, #0x40
   1c7d4:	ldar	x4, [x3]
   1c7d8:	ldar	x3, [x25]
   1c7dc:	cmp	x4, x3
   1c7e0:	b.cc	1c3a8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x38>  // b.lo, b.ul, b.last
   1c7e4:	ldr	x24, [x29, #56]
   1c7e8:	ldr	x26, [x29, #72]
   1c7ec:	ldr	x25, [sp, #64]
   1c7f0:	mov	w0, #0x1                   	// #1
   1c7f4:	ldp	x29, x30, [sp], #176
   1c7f8:	ret
   1c7fc:	nop
   1c800:	ldr	w0, [x26]
   1c804:	cmp	w0, #0x1
   1c808:	b.ls	1c860 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x4f0>  // b.plast
   1c80c:	strb	w25, [x26, #5]
   1c810:	b	1c7a0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x430>
   1c814:	nop
   1c818:	str	x1, [x0, #1672]
   1c81c:	b	1c750 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3e0>
   1c820:	cmp	w8, #0x3f
   1c824:	b.gt	1c918 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x5a8>
   1c828:	sxtw	x3, w8
   1c82c:	smaddl	x7, w8, w21, x20
   1c830:	add	x0, x3, x3, lsl #1
   1c834:	add	w8, w8, #0x1
   1c838:	add	x0, x3, x0, lsl #5
   1c83c:	str	w8, [x28, #2056]
   1c840:	lsl	x0, x0, #5
   1c844:	add	x3, x24, x0
   1c848:	str	x2, [x24, x7]
   1c84c:	str	x1, [x3, #8]
   1c850:	str	d8, [x3, #3096]
   1c854:	strb	w22, [x3, #3104]
   1c858:	b	1c40c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1c85c:	nop
   1c860:	add	x0, x22, w0, sxtw #4
   1c864:	ldr	x1, [x0, #8]
   1c868:	cbz	x1, 1c80c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x49c>
   1c86c:	mov	x0, x8
   1c870:	str	x8, [x29, #160]
   1c874:	blr	x1
   1c878:	strb	w25, [x26, #5]
   1c87c:	ldr	x8, [x29, #160]
   1c880:	b	1c7a0 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x430>
   1c884:	nop
   1c888:	ldr	w0, [x29, #172]
   1c88c:	add	w0, w0, #0x1
   1c890:	str	w0, [x29, #172]
   1c894:	b	1c40c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x9c>
   1c898:	ldur	x1, [x21, #-20]
   1c89c:	ldr	x2, [x29, #128]
   1c8a0:	ldr	x0, [x29, #152]
   1c8a4:	blr	x2
   1c8a8:	tst	w0, #0xff
   1c8ac:	b.eq	1c718 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3a8>  // b.none
   1c8b0:	add	x0, x24, #0x30, lsl #12
   1c8b4:	ldr	w1, [x29, #172]
   1c8b8:	add	w1, w1, #0x1
   1c8bc:	str	w1, [x29, #172]
   1c8c0:	ldr	w0, [x0, #2056]
   1c8c4:	sub	w19, w0, #0x1
   1c8c8:	cmp	w19, w28
   1c8cc:	b.eq	1c8e8 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x578>  // b.none
   1c8d0:	mov	w1, #0xc20                 	// #3104
   1c8d4:	mov	x2, #0xc19                 	// #3097
   1c8d8:	sub	x0, x20, #0x10
   1c8dc:	smaddl	x1, w19, w1, x24
   1c8e0:	add	x1, x1, #0x8
   1c8e4:	bl	8f50 <memcpy@plt>
   1c8e8:	add	x0, x24, #0x30, lsl #12
   1c8ec:	str	w19, [x0, #2056]
   1c8f0:	b	1c554 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1e4>
   1c8f4:	nop
   1c8f8:	mov	x27, x9
   1c8fc:	b	1c794 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x424>
   1c900:	mov	x3, #0x8                   	// #8
   1c904:	add	x3, x24, x3
   1c908:	b	1c654 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x2e4>
   1c90c:	stlr	wzr, [x24]
   1c910:	mov	w3, #0x67                  	// #103
   1c914:	b	1c720 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1c918:	stlr	wzr, [x24]
   1c91c:	mov	w3, #0x66                  	// #102
   1c920:	b	1c720 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x3b0>
   1c924:	mov	x9, x27
   1c928:	ldr	w0, [x26]
   1c92c:	b	1c484 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x114>
   1c930:	str	wzr, [x29, #172]
   1c934:	b	1c56c <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x1fc>
   1c938:	lsr	x3, x0, #32
   1c93c:	b	1c490 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)+0x120>
000000000001c940 <simpler::hbg::prg::Executor::observe(unsigned long)>:
   1c940:	stp	x29, x30, [sp, #-112]!
   1c944:	mov	x29, sp
   1c948:	stp	x19, x20, [sp, #16]
   1c94c:	add	x20, x0, #0x6c0
   1c950:	stp	x23, x24, [sp, #48]
   1c954:	mov	x24, x1
   1c958:	ldr	x1, [x0, #8]
   1c95c:	stp	x27, x28, [sp, #80]
   1c960:	mov	x28, x0
   1c964:	stp	x21, x22, [sp, #32]
   1c968:	stp	x25, x26, [sp, #64]
   1c96c:	ldp	w19, w2, [x20, #48]
   1c970:	ldr	w21, [x0, #168]
   1c974:	ldr	w27, [x1, #44]
   1c978:	cmp	w19, w2
   1c97c:	ldr	x0, [x20, #80]
   1c980:	sub	w21, w21, #0x1
   1c984:	str	x24, [x20, #80]
   1c988:	sub	x0, x24, x0
   1c98c:	b.ls	1cba8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x268>  // b.plast
   1c990:	ldr	x2, [x20, #72]
   1c994:	cmp	w27, w19
   1c998:	add	x0, x2, x0
   1c99c:	str	x0, [x20, #72]
   1c9a0:	b.ls	1cbb0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x270>  // b.plast
   1c9a4:	str	xzr, [x29, #96]
   1c9a8:	str	wzr, [x29, #108]
   1c9ac:	mov	w2, w19
   1c9b0:	ldr	x5, [x28, #136]
   1c9b4:	lsl	x1, x2, #6
   1c9b8:	add	x0, x5, x1
   1c9bc:	add	x0, x0, #0x8
   1c9c0:	ldar	w0, [x0]
   1c9c4:	cbz	w0, 1cab8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x178>
   1c9c8:	mov	w3, #0x14                  	// #20
   1c9cc:	ldr	x0, [x28, #24]
   1c9d0:	umull	x22, w19, w3
   1c9d4:	add	x0, x0, x22
   1c9d8:	ldr	w6, [x0, #16]
   1c9dc:	cbz	w6, 1c9fc <simpler::hbg::prg::Executor::observe(unsigned long)+0xbc>
   1c9e0:	ldr	w3, [x29, #108]
   1c9e4:	ldr	x1, [x5, x1]
   1c9e8:	add	w3, w3, #0x1
   1c9ec:	str	w3, [x29, #108]
   1c9f0:	ldr	x3, [x29, #96]
   1c9f4:	add	x1, x3, x1
   1c9f8:	str	x1, [x29, #96]
   1c9fc:	ldr	w1, [x20, #48]
   1ca00:	ldr	x5, [x28, #120]
   1ca04:	add	w1, w1, #0x1
   1ca08:	str	w1, [x20, #48]
   1ca0c:	ldr	w2, [x5, x2, lsl #2]
   1ca10:	cmn	w2, #0x1
   1ca14:	b.eq	1cdf0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4b0>  // b.none
   1ca18:	mov	w1, #0x18                  	// #24
   1ca1c:	umull	x23, w19, w1
   1ca20:	b	1ca3c <simpler::hbg::prg::Executor::observe(unsigned long)+0xfc>
   1ca24:	nop
   1ca28:	cmn	w26, #0x1
   1ca2c:	b.eq	1caa8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x168>  // b.none
   1ca30:	ldr	x0, [x28, #24]
   1ca34:	mov	w2, w26
   1ca38:	add	x0, x0, x22
   1ca3c:	ldr	x1, [x28, #64]
   1ca40:	mov	w5, w2
   1ca44:	ldr	w0, [x0, #8]
   1ca48:	ldr	x6, [x28, #128]
   1ca4c:	cbz	x1, 1ca60 <simpler::hbg::prg::Executor::observe(unsigned long)+0x120>
   1ca50:	add	x1, x1, x23
   1ca54:	ldr	w1, [x1, #4]
   1ca58:	sub	w0, w0, w1
   1ca5c:	add	w5, w0, w2
   1ca60:	bfxil	x25, x19, #0, #32
   1ca64:	ldr	w26, [x6, w5, uxtw #2]
   1ca68:	mov	w1, w21
   1ca6c:	mov	x0, x28
   1ca70:	bfi	x25, x2, #32, #32
   1ca74:	mov	x2, x25
   1ca78:	bl	1b7f0 <simpler::hbg::prg::Executor::wake(unsigned int, simpler::hbg::prg::Ticket)>
   1ca7c:	tst	w0, #0xff
   1ca80:	b.ne	1ca28 <simpler::hbg::prg::Executor::observe(unsigned long)+0xe8>  // b.any
   1ca84:	ldp	x19, x20, [sp, #16]
   1ca88:	mov	w0, #0x0                   	// #0
   1ca8c:	ldp	x21, x22, [sp, #32]
   1ca90:	ldp	x23, x24, [sp, #48]
   1ca94:	ldp	x25, x26, [sp, #64]
   1ca98:	ldp	x27, x28, [sp, #80]
   1ca9c:	ldp	x29, x30, [sp], #112
   1caa0:	ret
   1caa4:	nop
   1caa8:	ldr	w19, [x20, #48]
   1caac:	str	x24, [x20, #88]
   1cab0:	cmp	w27, w19
   1cab4:	b.hi	1c9ac <simpler::hbg::prg::Executor::observe(unsigned long)+0x6c>  // b.pmore
   1cab8:	ldr	x1, [x28, #8]
   1cabc:	mov	w0, #0x140                 	// #320
   1cac0:	mov	x2, #0x770                 	// #1904
   1cac4:	umaddl	x0, w21, w0, x2
   1cac8:	ldrb	w1, [x1, #28]
   1cacc:	cmp	w1, #0x1
   1cad0:	b.eq	1cbd0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x290>  // b.none
   1cad4:	ldr	w0, [x28, x0]
   1cad8:	cmn	w0, #0x1
   1cadc:	b.eq	1caf4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1b4>  // b.none
   1cae0:	mov	w1, w21
   1cae4:	mov	x0, x28
   1cae8:	bl	1bbf0 <simpler::hbg::prg::Executor::software(unsigned int)>
   1caec:	tst	w0, #0xff
   1caf0:	b.eq	1ca84 <simpler::hbg::prg::Executor::observe(unsigned long)+0x144>  // b.none
   1caf4:	mov	w0, w21
   1caf8:	add	x0, x0, x0, lsl #2
   1cafc:	add	x0, x28, x0, lsl #6
   1cb00:	ldr	x0, [x0, #2056]
   1cb04:	cbnz	x0, 1cdf8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4b8>
   1cb08:	ldp	w1, w22, [x20, #48]
   1cb0c:	mov	w21, #0x14                  	// #20
   1cb10:	mov	w0, w22
   1cb14:	cmp	w22, w1
   1cb18:	b.cc	1cb48 <simpler::hbg::prg::Executor::observe(unsigned long)+0x208>  // b.lo, b.ul, b.last
   1cb1c:	b	1ccd8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x398>
   1cb20:	ldr	x0, [x28]
   1cb24:	ldr	x0, [x0]
   1cb28:	ldr	x0, [x0]
   1cb2c:	ldr	x0, [x0, #8]
   1cb30:	add	x19, x0, w19, sxtw
   1cb34:	mov	w0, #0x2                   	// #2
   1cb38:	stlrb	w0, [x19]
   1cb3c:	ldp	w1, w0, [x20, #48]
   1cb40:	cmp	w0, w1
   1cb44:	b.cs	1ccb4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x374>  // b.hs, b.nlast
   1cb48:	ldr	x1, [x28, #112]
   1cb4c:	add	x0, x1, w0, uxtw
   1cb50:	ldarb	w0, [x0]
   1cb54:	tst	w0, #0xff
   1cb58:	b.eq	1ccb0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x370>  // b.none
   1cb5c:	ldr	w19, [x20, #52]
   1cb60:	ldr	x0, [x28, #24]
   1cb64:	add	w1, w19, #0x1
   1cb68:	umaddl	x0, w19, w21, x0
   1cb6c:	ldr	w0, [x0, #16]
   1cb70:	str	w1, [x20, #52]
   1cb74:	cbz	w0, 1cb20 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1e0>
   1cb78:	mov	w1, w19
   1cb7c:	mov	x0, x28
   1cb80:	bl	1ac68 <simpler::hbg::prg::Executor::outer(unsigned int)>
   1cb84:	ldrb	w2, [x0, #59]
   1cb88:	ldr	x1, [x0, #32]
   1cb8c:	cmp	w2, #0x2
   1cb90:	b.eq	1cc68 <simpler::hbg::prg::Executor::observe(unsigned long)+0x328>  // b.none
   1cb94:	mov	x0, #0x4                   	// #4
   1cb98:	str	wzr, [x0]
   1cb9c:	mov	x0, #0x0                   	// #0
   1cba0:	ldr	w0, [x0, #20]
   1cba4:	brk	#0x3e8
   1cba8:	cmp	w27, w19
   1cbac:	b.hi	1cc58 <simpler::hbg::prg::Executor::observe(unsigned long)+0x318>  // b.pmore
   1cbb0:	mov	w0, #0x140                 	// #320
   1cbb4:	mov	x2, #0x770                 	// #1904
   1cbb8:	ldrb	w1, [x1, #28]
   1cbbc:	str	xzr, [x29, #96]
   1cbc0:	umaddl	x0, w21, w0, x2
   1cbc4:	str	wzr, [x29, #108]
   1cbc8:	cmp	w1, #0x1
   1cbcc:	b.ne	1cad4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x194>  // b.any
   1cbd0:	add	x1, x28, #0x200
   1cbd4:	ldr	x6, [x28, #152]
   1cbd8:	ldr	w2, [x1]
   1cbdc:	cmn	w2, #0x1
   1cbe0:	b.eq	1cad4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x194>  // b.none
   1cbe4:	mov	w5, #0xffffffff            	// #-1
   1cbe8:	ldaxr	w8, [x1]
   1cbec:	stxr	w2, w5, [x1]
   1cbf0:	cbnz	w2, 1cbe8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2a8>
   1cbf4:	cmp	w8, w5
   1cbf8:	b.eq	1cad4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x194>  // b.none
   1cbfc:	mov	w1, w8
   1cc00:	mov	w7, #0x18                  	// #24
   1cc04:	b	1cc0c <simpler::hbg::prg::Executor::observe(unsigned long)+0x2cc>
   1cc08:	mov	w1, w4
   1cc0c:	umaddl	x2, w1, w7, x6
   1cc10:	ldr	w4, [x2, #8]
   1cc14:	str	w5, [x2, #8]
   1cc18:	mov	w5, w1
   1cc1c:	cmn	w4, #0x1
   1cc20:	b.ne	1cc08 <simpler::hbg::prg::Executor::observe(unsigned long)+0x2c8>  // b.any
   1cc24:	ldr	w2, [x28, x0]
   1cc28:	cmn	w2, #0x1
   1cc2c:	mov	w2, w21
   1cc30:	add	x4, x2, x2, lsl #2
   1cc34:	add	x4, x28, x4, lsl #6
   1cc38:	b.eq	1ce08 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4c8>  // b.none
   1cc3c:	ldr	w4, [x4, #1908]
   1cc40:	umaddl	x6, w4, w7, x6
   1cc44:	str	w1, [x6, #8]
   1cc48:	add	x2, x2, x2, lsl #2
   1cc4c:	add	x1, x28, x2, lsl #6
   1cc50:	str	w8, [x1, #1908]
   1cc54:	b	1cad4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x194>
   1cc58:	ldr	x1, [x20, #64]
   1cc5c:	add	x0, x1, x0
   1cc60:	str	x0, [x20, #64]
   1cc64:	b	1c9a4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x64>
   1cc68:	add	x0, x1, #0x4
   1cc6c:	str	wzr, [x0]
   1cc70:	add	x0, x1, #0x8
   1cc74:	ldr	w2, [x1, #20]
   1cc78:	str	w2, [x0]
   1cc7c:	ldrb	w0, [x1]
   1cc80:	and	w0, w0, #0xff
   1cc84:	and	w2, w0, #0xfffffff8
   1cc88:	and	w0, w0, #0xff
   1cc8c:	orr	w2, w2, #0x2
   1cc90:	ldxrb	w4, [x1]
   1cc94:	cmp	w4, w0
   1cc98:	b.ne	1cca4 <simpler::hbg::prg::Executor::observe(unsigned long)+0x364>  // b.any
   1cc9c:	stlxrb	w3, w2, [x1]
   1cca0:	cmp	w3, #0x0
   1cca4:	and	w0, w4, #0xff
   1cca8:	b.eq	1cb20 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1e0>  // b.none
   1ccac:	b	1cc84 <simpler::hbg::prg::Executor::observe(unsigned long)+0x344>
   1ccb0:	ldr	w0, [x20, #52]
   1ccb4:	cmp	w22, w0
   1ccb8:	b.eq	1ccd8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x398>  // b.none
   1ccbc:	ldr	w2, [x28, #172]
   1ccc0:	add	x1, x28, #0x100
   1ccc4:	str	x24, [x20, #88]
   1ccc8:	add	w0, w0, w2
   1cccc:	cmp	w0, w27
   1ccd0:	csel	w0, w0, w27, ls	// ls = plast
   1ccd4:	stlr	w0, [x1]
   1ccd8:	ldr	w0, [x29, #108]
   1ccdc:	cbz	w0, 1cdd0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x490>
   1cce0:	ldr	w1, [x28, #176]
   1cce4:	cbz	w1, 1cdd0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x490>
   1cce8:	ldr	x2, [x28, #8]
   1ccec:	ldr	w0, [x28, #168]
   1ccf0:	ldr	w2, [x2, #148]
   1ccf4:	cmp	w2, w0
   1ccf8:	b.ls	1cdd0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x490>  // b.plast
   1ccfc:	add	x0, x28, #0x100
   1cd00:	ldr	w6, [x0]
   1cd04:	add	x0, x28, #0xc0
   1cd08:	ldr	w4, [x0]
   1cd0c:	ldr	w26, [x29, #108]
   1cd10:	ldp	w2, w5, [x20, #48]
   1cd14:	ldr	x0, [x20, #72]
   1cd18:	ldr	x3, [x29, #96]
   1cd1c:	sub	w5, w2, w5
   1cd20:	ldr	w7, [x28, #180]
   1cd24:	cmp	w5, w7
   1cd28:	udiv	x25, x3, x26
   1cd2c:	udiv	x26, x0, x26
   1cd30:	b.cs	1cd40 <simpler::hbg::prg::Executor::observe(unsigned long)+0x400>  // b.hs, b.nlast
   1cd34:	cmp	x25, x26
   1cd38:	csel	x0, x25, x26, ls	// ls = plast
   1cd3c:	sub	x26, x26, x0
   1cd40:	ldrb	w0, [x20, #29]
   1cd44:	cbz	w0, 1cd68 <simpler::hbg::prg::Executor::observe(unsigned long)+0x428>
   1cd48:	ldr	x5, [x28, #1728]
   1cd4c:	ldr	x0, [x20, #8]
   1cd50:	eor	x7, x25, x5
   1cd54:	and	x25, x25, x5
   1cd58:	eor	x5, x26, x0
   1cd5c:	and	x26, x26, x0
   1cd60:	add	x25, x25, x7, lsr #1
   1cd64:	add	x26, x26, x5, lsr #1
   1cd68:	str	x25, [x28, #1728]
   1cd6c:	cmp	w2, w4
   1cd70:	mov	w0, #0x1                   	// #1
   1cd74:	csel	w4, w2, w4, cs	// cs = hs, nlast
   1cd78:	strb	w0, [x20, #29]
   1cd7c:	cmp	w6, w4
   1cd80:	strb	w0, [x20, #28]
   1cd84:	ccmp	x26, x25, #0x2, hi	// hi = pmore
   1cd88:	str	x26, [x20, #8]
   1cd8c:	b.cc	1ce2c <simpler::hbg::prg::Executor::observe(unsigned long)+0x4ec>  // b.lo, b.ul, b.last
   1cd90:	cmp	w2, w6
   1cd94:	b.cc	1ce10 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4d0>  // b.lo, b.ul, b.last
   1cd98:	ldr	w0, [x20, #24]
   1cd9c:	tbnz	w0, #31, 1ce74 <simpler::hbg::prg::Executor::observe(unsigned long)+0x534>
   1cda0:	mov	w0, #0xffffffff            	// #-1
   1cda4:	str	w0, [x20, #24]
   1cda8:	str	xzr, [x20, #72]
   1cdac:	mov	w0, #0x0                   	// #0
   1cdb0:	cmp	w27, w2
   1cdb4:	b.eq	1cdbc <simpler::hbg::prg::Executor::observe(unsigned long)+0x47c>  // b.none
   1cdb8:	ldr	w0, [x20, #20]
   1cdbc:	add	x3, x28, #0x140
   1cdc0:	ldr	w1, [x3]
   1cdc4:	cmp	w0, w1
   1cdc8:	b.eq	1cdd0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x490>  // b.none
   1cdcc:	stlr	w0, [x3]
   1cdd0:	ldp	x19, x20, [sp, #16]
   1cdd4:	mov	w0, #0x1                   	// #1
   1cdd8:	ldp	x21, x22, [sp, #32]
   1cddc:	ldp	x23, x24, [sp, #48]
   1cde0:	ldp	x25, x26, [sp, #64]
   1cde4:	ldp	x27, x28, [sp, #80]
   1cde8:	ldp	x29, x30, [sp], #112
   1cdec:	ret
   1cdf0:	mov	w19, w1
   1cdf4:	b	1caac <simpler::hbg::prg::Executor::observe(unsigned long)+0x16c>
   1cdf8:	mov	w1, w21
   1cdfc:	mov	x0, x28
   1ce00:	bl	1c0b8 <simpler::hbg::prg::Executor::flush(unsigned int)>
   1ce04:	b	1cb08 <simpler::hbg::prg::Executor::observe(unsigned long)+0x1c8>
   1ce08:	str	w1, [x4, #1904]
   1ce0c:	b	1cc48 <simpler::hbg::prg::Executor::observe(unsigned long)+0x308>
   1ce10:	cmp	x26, x25
   1ce14:	b.ls	1ce24 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4e4>  // b.plast
   1ce18:	sub	x25, x26, x25
   1ce1c:	cmp	x25, x26, lsr #2
   1ce20:	b.hi	1cd98 <simpler::hbg::prg::Executor::observe(unsigned long)+0x458>  // b.pmore
   1ce24:	str	wzr, [x20, #24]
   1ce28:	b	1cda8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x468>
   1ce2c:	sub	x0, x25, x26
   1ce30:	cmp	x0, x25, lsr #2
   1ce34:	b.ls	1cd90 <simpler::hbg::prg::Executor::observe(unsigned long)+0x450>  // b.plast
   1ce38:	ldr	w0, [x20, #24]
   1ce3c:	cmp	w0, #0x0
   1ce40:	b.le	1cea0 <simpler::hbg::prg::Executor::observe(unsigned long)+0x560>
   1ce44:	mov	w4, #0x2                   	// #2
   1ce48:	ldr	w0, [x20, #20]
   1ce4c:	str	w4, [x20, #24]
   1ce50:	cmp	w1, w0
   1ce54:	b.ls	1ce24 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4e4>  // b.plast
   1ce58:	ldr	w1, [x20, #16]
   1ce5c:	add	w0, w0, #0x1
   1ce60:	str	wzr, [x20, #24]
   1ce64:	str	w0, [x20, #20]
   1ce68:	add	w0, w1, #0x1
   1ce6c:	str	w0, [x20, #16]
   1ce70:	b	1cda8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x468>
   1ce74:	ldr	w0, [x20, #20]
   1ce78:	mov	w1, #0xfffffffe            	// #-2
   1ce7c:	str	w1, [x20, #24]
   1ce80:	cbz	w0, 1ce24 <simpler::hbg::prg::Executor::observe(unsigned long)+0x4e4>
   1ce84:	ldr	w1, [x20, #16]
   1ce88:	sub	w0, w0, #0x1
   1ce8c:	str	wzr, [x20, #24]
   1ce90:	str	w0, [x20, #20]
   1ce94:	add	w0, w1, #0x1
   1ce98:	str	w0, [x20, #16]
   1ce9c:	b	1cda8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x468>
   1cea0:	mov	w0, #0x1                   	// #1
   1cea4:	str	w0, [x20, #24]
   1cea8:	b	1cda8 <simpler::hbg::prg::Executor::observe(unsigned long)+0x468>
   1ceac:	nop
000000000001ceb0 <simpler::hbg::prg::Executor::reconcile()>:
   1ceb0:	sub	sp, sp, #0x90
   1ceb4:	stp	x29, x30, [sp, #64]
   1ceb8:	add	x29, sp, #0x40
   1cebc:	ldr	w5, [x0, #168]
   1cec0:	ldr	x12, [x0, #8]
   1cec4:	stp	x20, x21, [sp, #88]
   1cec8:	stp	x22, x23, [sp, #104]
   1cecc:	str	x24, [sp, #120]
   1ced0:	cbz	w5, 1d158 <simpler::hbg::prg::Executor::reconcile()+0x2a8>
   1ced4:	ldr	w3, [x12, #12]
   1ced8:	cbnz	w3, 1cfe0 <simpler::hbg::prg::Executor::reconcile()+0x130>
   1cedc:	mov	w1, #0x0                   	// #0
   1cee0:	mov	w22, #0x0                   	// #0
   1cee4:	mov	w21, #0x0                   	// #0
   1cee8:	mov	w20, #0x0                   	// #0
   1ceec:	mov	w4, #0x0                   	// #0
   1cef0:	sub	w6, w5, #0x1
   1cef4:	mov	w23, #0x0                   	// #0
   1cef8:	mov	w2, w1
   1cefc:	cmp	w1, w6
   1cf00:	add	x2, x2, x2, lsl #2
   1cf04:	b.eq	1cf70 <simpler::hbg::prg::Executor::reconcile()+0xc0>  // b.none
   1cf08:	add	x2, x0, x2, lsl #6
   1cf0c:	add	w1, w1, #0x1
   1cf10:	add	x13, x2, #0x800
   1cf14:	cmp	w5, w1
   1cf18:	ldr	w7, [x2, #2104]
   1cf1c:	ldp	w11, w10, [x13, #40]
   1cf20:	add	w21, w21, w7
   1cf24:	ldp	w9, w8, [x13, #48]
   1cf28:	add	w23, w23, w11
   1cf2c:	ldr	w2, [x2, #2108]
   1cf30:	add	w3, w3, w10
   1cf34:	add	w4, w4, w9
   1cf38:	add	w20, w20, w8
   1cf3c:	add	w22, w22, w2
   1cf40:	b.hi	1cef8 <simpler::hbg::prg::Executor::reconcile()+0x48>  // b.pmore
   1cf44:	ldr	w24, [x12, #112]
   1cf48:	mov	w1, #0x0                   	// #0
   1cf4c:	cmp	w24, w3
   1cf50:	b.eq	1cfb0 <simpler::hbg::prg::Executor::reconcile()+0x100>  // b.none
   1cf54:	mov	w0, w1
   1cf58:	ldr	x24, [sp, #120]
   1cf5c:	ldp	x20, x21, [sp, #88]
   1cf60:	ldp	x22, x23, [sp, #104]
   1cf64:	ldp	x29, x30, [sp, #64]
   1cf68:	add	sp, sp, #0x90
   1cf6c:	ret
   1cf70:	mov	w1, w1
   1cf74:	ldr	w24, [x12, #112]
   1cf78:	add	x1, x1, x1, lsl #2
   1cf7c:	add	x1, x0, x1, lsl #6
   1cf80:	add	x8, x1, #0x800
   1cf84:	ldr	w1, [x1, #2108]
   1cf88:	ldp	w7, w6, [x8, #44]
   1cf8c:	add	w22, w22, w1
   1cf90:	ldp	w5, w2, [x8, #52]
   1cf94:	add	w3, w3, w7
   1cf98:	add	w4, w4, w6
   1cf9c:	mov	w1, #0x0                   	// #0
   1cfa0:	add	w20, w20, w5
   1cfa4:	add	w21, w21, w2
   1cfa8:	cmp	w24, w3
   1cfac:	b.ne	1cf54 <simpler::hbg::prg::Executor::reconcile()+0xa4>  // b.any
   1cfb0:	str	x25, [x29, #64]
   1cfb4:	ldr	w25, [x12, #116]
   1cfb8:	cmp	w25, w4
   1cfbc:	b.eq	1d178 <simpler::hbg::prg::Executor::reconcile()+0x2c8>  // b.none
   1cfc0:	ldr	x25, [x29, #64]
   1cfc4:	mov	w0, w1
   1cfc8:	ldp	x20, x21, [sp, #88]
   1cfcc:	ldp	x22, x23, [sp, #104]
   1cfd0:	ldp	x29, x30, [sp, #64]
   1cfd4:	ldr	x24, [sp, #120]
   1cfd8:	add	sp, sp, #0x90
   1cfdc:	ret
   1cfe0:	add	x30, x0, #0x800
   1cfe4:	cmp	w3, w5
   1cfe8:	csel	w1, w3, w5, ls	// ls = plast
   1cfec:	ldr	w22, [x0, #2108]
   1cff0:	cmp	w1, #0x1
   1cff4:	ldp	w3, w4, [x30, #44]
   1cff8:	ldp	w20, w21, [x30, #52]
   1cffc:	b.eq	1d144 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d000:	add	x24, x0, #0x900
   1d004:	ldr	w2, [x0, #2428]
   1d008:	cmp	w1, #0x2
   1d00c:	add	w22, w22, w2
   1d010:	ldp	w9, w8, [x24, #108]
   1d014:	ldp	w7, w6, [x24, #116]
   1d018:	add	w3, w3, w9
   1d01c:	add	w4, w4, w8
   1d020:	add	w20, w20, w7
   1d024:	add	w21, w21, w6
   1d028:	b.eq	1d144 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d02c:	add	x23, x0, #0xa00
   1d030:	ldr	w2, [x0, #2748]
   1d034:	cmp	w1, #0x3
   1d038:	add	w22, w22, w2
   1d03c:	ldp	w9, w8, [x23, #172]
   1d040:	ldp	w7, w6, [x23, #180]
   1d044:	add	w3, w3, w9
   1d048:	add	w4, w4, w8
   1d04c:	add	w20, w20, w7
   1d050:	add	w21, w21, w6
   1d054:	b.eq	1d144 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d058:	add	x18, x0, #0xb00
   1d05c:	ldr	w2, [x0, #3068]
   1d060:	cmp	w1, #0x4
   1d064:	add	w22, w22, w2
   1d068:	ldp	w9, w8, [x18, #236]
   1d06c:	ldp	w7, w6, [x18, #244]
   1d070:	add	w3, w3, w9
   1d074:	add	w4, w4, w8
   1d078:	add	w20, w20, w7
   1d07c:	add	w21, w21, w6
   1d080:	b.eq	1d144 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d084:	add	x17, x0, #0xd00
   1d088:	ldr	w2, [x0, #3388]
   1d08c:	cmp	w1, #0x5
   1d090:	add	w22, w22, w2
   1d094:	ldp	w9, w8, [x17, #44]
   1d098:	ldp	w7, w6, [x17, #52]
   1d09c:	add	w3, w3, w9
   1d0a0:	add	w4, w4, w8
   1d0a4:	add	w20, w20, w7
   1d0a8:	add	w21, w21, w6
   1d0ac:	b.eq	1d144 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d0b0:	add	x16, x0, #0xe00
   1d0b4:	ldr	w2, [x0, #3708]
   1d0b8:	cmp	w1, #0x6
   1d0bc:	add	w22, w22, w2
   1d0c0:	ldp	w9, w8, [x16, #108]
   1d0c4:	ldp	w7, w6, [x16, #116]
   1d0c8:	add	w3, w3, w9
   1d0cc:	add	w4, w4, w8
   1d0d0:	add	w20, w20, w7
   1d0d4:	add	w21, w21, w6
   1d0d8:	b.eq	1d144 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d0dc:	add	x15, x0, #0xf00
   1d0e0:	ldr	w2, [x0, #4028]
   1d0e4:	cmp	w1, #0x7
   1d0e8:	add	w22, w22, w2
   1d0ec:	ldp	w9, w8, [x15, #172]
   1d0f0:	ldp	w7, w6, [x15, #180]
   1d0f4:	add	w3, w3, w9
   1d0f8:	add	w4, w4, w8
   1d0fc:	add	w20, w20, w7
   1d100:	add	w21, w21, w6
   1d104:	b.eq	1d144 <simpler::hbg::prg::Executor::reconcile()+0x294>  // b.none
   1d108:	mov	x14, #0x10ec                	// #4332
   1d10c:	add	x2, x0, x14
   1d110:	mov	w6, #0x7                   	// #7
   1d114:	ldp	w11, w10, [x2]
   1d118:	add	w6, w6, #0x1
   1d11c:	ldp	w9, w8, [x2, #8]
   1d120:	cmp	w6, w1
   1d124:	ldr	w7, [x2, #16]
   1d128:	add	w3, w3, w11
   1d12c:	add	w4, w4, w10
   1d130:	add	w20, w20, w9
   1d134:	add	w21, w21, w8
   1d138:	add	w22, w22, w7
   1d13c:	add	x2, x2, #0x140
   1d140:	b.ne	1d114 <simpler::hbg::prg::Executor::reconcile()+0x264>  // b.any
   1d144:	cmp	w5, w1
   1d148:	b.hi	1cef0 <simpler::hbg::prg::Executor::reconcile()+0x40>  // b.pmore
   1d14c:	mov	w23, #0x0                   	// #0
   1d150:	b	1cf44 <simpler::hbg::prg::Executor::reconcile()+0x94>
   1d154:	nop
   1d158:	mov	w22, #0x0                   	// #0
   1d15c:	mov	w21, #0x0                   	// #0
   1d160:	mov	w20, #0x0                   	// #0
   1d164:	mov	w4, #0x0                   	// #0
   1d168:	mov	w3, #0x0                   	// #0
   1d16c:	mov	w23, #0x0                   	// #0
   1d170:	b	1cf44 <simpler::hbg::prg::Executor::reconcile()+0x94>
   1d174:	nop
   1d178:	str	x19, [x29, #16]
   1d17c:	mov	x19, x0
   1d180:	bl	15e30 <get_platform_phase_base>
   1d184:	add	x1, x19, #0x6c0
   1d188:	cbnz	x0, 1d1f8 <simpler::hbg::prg::Executor::reconcile()+0x348>
   1d18c:	ldr	w3, [x1, #16]
   1d190:	ldp	w4, w0, [x1, #52]
   1d194:	ldr	w7, [x1, #32]
   1d198:	ldr	x6, [x1, #8]
   1d19c:	ldr	x2, [x1, #64]
   1d1a0:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2d90>
   1d1a4:	ldr	x5, [x19, #1728]
   1d1a8:	add	x1, x1, #0x30
   1d1ac:	stp	x2, x5, [sp, #40]
   1d1b0:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2d90>
   1d1b4:	str	w0, [sp, #16]
   1d1b8:	mov	w5, w24
   1d1bc:	str	w3, [sp, #32]
   1d1c0:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0xca8>
   1d1c4:	str	x6, [sp, #56]
   1d1c8:	mov	w3, #0x135                 	// #309
   1d1cc:	str	w21, [sp]
   1d1d0:	mov	w6, w25
   1d1d4:	str	w20, [sp, #8]
   1d1d8:	add	x2, x2, #0x1a
   1d1dc:	str	w22, [sp, #24]
   1d1e0:	add	x0, x0, #0x3b8
   1d1e4:	bl	17b90 <unified_log_info>
   1d1e8:	ldr	x19, [x29, #16]
   1d1ec:	mov	w1, #0x1                   	// #1
   1d1f0:	ldr	x25, [x29, #64]
   1d1f4:	b	1cf54 <simpler::hbg::prg::Executor::reconcile()+0xa4>
   1d1f8:	mov	w2, #0xffff                	// #65535
   1d1fc:	ldr	w3, [x19, #1744]
   1d200:	cmp	w23, w2
   1d204:	csel	w23, w23, w2, ls	// ls = plast
   1d208:	cmp	w20, w2
   1d20c:	csel	w4, w20, w2, ls	// ls = plast
   1d210:	cmp	w3, w2
   1d214:	csel	w2, w3, w2, ls	// ls = plast
   1d218:	strh	w23, [x0, #10]
   1d21c:	strh	w4, [x0, #12]
   1d220:	strh	w2, [x0, #14]
   1d224:	b	1d190 <simpler::hbg::prg::Executor::reconcile()+0x2e0>
000000000001d228 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)>:
   1d228:	stp	x29, x30, [sp, #-96]!
   1d22c:	mov	x29, sp
   1d230:	stp	x19, x20, [sp, #16]
   1d234:	mov	x19, x0
   1d238:	stp	x21, x22, [sp, #32]
   1d23c:	mov	x22, x1
   1d240:	stp	x23, x24, [sp, #48]
   1d244:	mov	w23, w2
   1d248:	str	x25, [sp, #64]
   1d24c:	bl	1a678 <simpler::hbg::prg::Executor::reader() const>
   1d250:	stp	x0, x1, [x29, #80]
   1d254:	bl	d8b8 <get_scheduler_timeout_ms>
   1d258:	cmp	w0, #0x0
   1d25c:	b.le	1d440 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x218>
   1d260:	mov	w24, #0xf080                	// #61568
   1d264:	mov	x1, #0xf7cf                	// #63439
   1d268:	movk	w24, #0x2fa, lsl #16
   1d26c:	movk	x1, #0xe353, lsl #16
   1d270:	movk	x1, #0x9ba5, lsl #32
   1d274:	smull	x24, w0, w24
   1d278:	movk	x1, #0x20c4, lsl #48
   1d27c:	lsr	x24, x24, #3
   1d280:	umulh	x24, x24, x1
   1d284:	lsr	x24, x24, #4
   1d288:	add	x21, x19, #0x6c0
   1d28c:	add	x25, x29, #0x50
   1d290:	bl	bbe8 <get_sys_cnt_aicpu()>
   1d294:	stp	x0, x0, [x21, #80]
   1d298:	ldr	x0, [x19]
   1d29c:	b	1d2d4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0xac>
   1d2a0:	ldr	w0, [x0, #44]
   1d2a4:	ldr	w1, [x21, #52]
   1d2a8:	str	x20, [x21, #88]
   1d2ac:	cmp	w1, w0
   1d2b0:	b.eq	1d3f8 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1d0>  // b.none
   1d2b4:	ldr	x0, [x19]
   1d2b8:	ldr	x1, [x0]
   1d2bc:	ldr	x1, [x1]
   1d2c0:	add	x1, x1, #0x44
   1d2c4:	ldar	w1, [x1]
   1d2c8:	cbnz	w1, 1d468 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x240>
   1d2cc:	ldrb	w1, [x21, #36]
   1d2d0:	cbz	w1, 1d428 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x200>
   1d2d4:	add	x0, x0, #0x5f, lsl #12
   1d2d8:	add	x0, x0, #0xdcc
   1d2dc:	ldarb	w0, [x0]
   1d2e0:	tst	w0, #0xff
   1d2e4:	b.ne	1d408 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e0>  // b.any
   1d2e8:	bl	bbe8 <get_sys_cnt_aicpu()>
   1d2ec:	mov	x20, x0
   1d2f0:	mov	w2, w23
   1d2f4:	mov	x1, x22
   1d2f8:	mov	x0, x19
   1d2fc:	bl	1c370 <simpler::hbg::prg::Executor::harvest(Runtime&, unsigned int)>
   1d300:	tst	w0, #0xff
   1d304:	b.eq	1d44c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x224>  // b.none
   1d308:	mov	x1, x20
   1d30c:	mov	x0, x19
   1d310:	bl	1c940 <simpler::hbg::prg::Executor::observe(unsigned long)>
   1d314:	tst	w0, #0xff
   1d318:	b.eq	1d44c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x224>  // b.none
   1d31c:	mov	x0, x19
   1d320:	bl	1c1a8 <simpler::hbg::prg::Executor::advance()>
   1d324:	tst	w0, #0xff
   1d328:	ldr	x0, [x19, #8]
   1d32c:	b.ne	1d2a0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x78>  // b.any
   1d330:	ldr	w0, [x0, #44]
   1d334:	ldr	w5, [x21, #52]
   1d338:	cmp	w5, w0
   1d33c:	b.eq	1d398 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x170>  // b.none
   1d340:	ldr	x0, [x21, #88]
   1d344:	sub	x20, x20, x0
   1d348:	cmp	x20, x24
   1d34c:	b.ls	1d2b4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x8c>  // b.plast
   1d350:	ldrb	w6, [x21, #36]
   1d354:	adrp	x0, 41000 <aicpu_execute::__FUNCTION__+0xca8>
   1d358:	ldr	w4, [x21, #48]
   1d35c:	add	x0, x0, #0x3b8
   1d360:	mov	w3, #0x152                 	// #338
   1d364:	add	x0, x0, #0x10
   1d368:	adrp	x2, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2d90>
   1d36c:	adrp	x1, 3e000 <simpler_aicpu_init::__FUNCTION__+0x2d90>
   1d370:	add	x2, x2, #0x1a
   1d374:	add	x1, x1, #0xe0
   1d378:	bl	17998 <unified_log_error>
   1d37c:	ldr	x0, [x19]
   1d380:	mov	w3, #0x64                  	// #100
   1d384:	mov	w2, w23
   1d388:	mov	x1, x22
   1d38c:	bl	a200 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1d390:	mov	w0, #0xffffffff            	// #-1
   1d394:	b	1d40c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e4>
   1d398:	ldrb	w0, [x21, #36]
   1d39c:	cbnz	w0, 1d340 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x118>
   1d3a0:	mov	x0, x19
   1d3a4:	bl	1ceb0 <simpler::hbg::prg::Executor::reconcile()>
   1d3a8:	tst	w0, #0xff
   1d3ac:	ldr	x0, [x19]
   1d3b0:	b.eq	1d468 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x240>  // b.none
   1d3b4:	add	x0, x0, #0x5f, lsl #12
   1d3b8:	ldr	w1, [x21, #52]
   1d3bc:	add	x0, x0, #0xdc4
   1d3c0:	str	w1, [x0]
   1d3c4:	ldr	x0, [x19]
   1d3c8:	mov	w1, #0x1                   	// #1
   1d3cc:	add	x0, x0, #0x5f, lsl #12
   1d3d0:	add	x0, x0, #0xdcc
   1d3d4:	stlrb	w1, [x0]
   1d3d8:	ldr	w0, [x21, #52]
   1d3dc:	ldp	x19, x20, [sp, #16]
   1d3e0:	ldp	x21, x22, [sp, #32]
   1d3e4:	ldp	x23, x24, [sp, #48]
   1d3e8:	ldr	x25, [sp, #64]
   1d3ec:	ldp	x29, x30, [sp], #96
   1d3f0:	ret
   1d3f4:	nop
   1d3f8:	ldrb	w0, [x21, #36]
   1d3fc:	cbnz	w0, 1d2b4 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x8c>
   1d400:	b	1d3a0 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x178>
   1d404:	nop
   1d408:	mov	w0, #0xffffffff            	// #-1
   1d40c:	ldp	x19, x20, [sp, #16]
   1d410:	ldp	x21, x22, [sp, #32]
   1d414:	ldp	x23, x24, [sp, #48]
   1d418:	ldr	x25, [sp, #64]
   1d41c:	ldp	x29, x30, [sp], #96
   1d420:	ret
   1d424:	nop
   1d428:	mov	w3, w23
   1d42c:	mov	x2, x25
   1d430:	mov	x1, x22
   1d434:	mov	x0, x19
   1d438:	bl	1ad38 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   1d43c:	b	1d298 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x70>
   1d440:	mov	x24, #0xca00                	// #51712
   1d444:	movk	x24, #0x3b9a, lsl #16
   1d448:	b	1d288 <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x60>
   1d44c:	ldr	x0, [x19]
   1d450:	mov	w3, #0x65                  	// #101
   1d454:	mov	w2, w23
   1d458:	mov	x1, x22
   1d45c:	bl	a200 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1d460:	mov	w0, #0xffffffff            	// #-1
   1d464:	b	1d40c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e4>
   1d468:	mov	w3, #0x5                   	// #5
   1d46c:	mov	w2, w23
   1d470:	mov	x1, x22
   1d474:	bl	a200 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   1d478:	mov	w0, #0xffffffff            	// #-1
   1d47c:	b	1d40c <simpler::hbg::prg::Executor::resolve(Runtime&, unsigned int)+0x1e4>
000000000001e9c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)>:
   1e9c8:	sub	sp, sp, #0xac0
   1e9cc:	stp	x29, x30, [sp, #16]
   1e9d0:	add	x29, sp, #0x10
   1e9d4:	stp	x19, x20, [sp, #32]
   1e9d8:	mov	x19, x0
   1e9dc:	str	w2, [x29, #300]
   1e9e0:	stp	x21, x22, [sp, #48]
   1e9e4:	stp	x23, x24, [sp, #64]
   1e9e8:	stp	x25, x26, [sp, #80]
   1e9ec:	stp	x27, x28, [sp, #96]
   1e9f0:	str	x1, [x29, #104]
   1e9f4:	bl	1a678 <simpler::hbg::prg::Executor::reader() const>
   1e9f8:	ldr	w3, [x29, #300]
   1e9fc:	mov	w2, #0x140                 	// #320
   1ea00:	ldp	x5, x4, [x19, #144]
   1ea04:	mov	w7, #0x180                 	// #384
   1ea08:	ldr	x6, [x19]
   1ea0c:	add	x12, x29, #0x1b0
   1ea10:	umull	x2, w3, w2
   1ea14:	stp	xzr, xzr, [x29, #368]
   1ea18:	stp	xzr, xzr, [x29, #384]
   1ea1c:	add	x10, x2, #0x740
   1ea20:	add	x9, x2, #0x750
   1ea24:	add	x10, x19, x10
   1ea28:	stp	x10, x4, [x29, #256]
   1ea2c:	mov	w4, w3
   1ea30:	umull	x3, w3, w7
   1ea34:	add	x5, x5, x4, lsl #6
   1ea38:	mov	x7, #0x1240                	// #4672
   1ea3c:	add	x8, x2, #0x768
   1ea40:	add	x11, x3, x7
   1ea44:	str	x5, [x29, #96]
   1ea48:	add	x7, x2, #0x758
   1ea4c:	add	x5, x2, #0x748
   1ea50:	add	x2, x2, #0x760
   1ea54:	add	x2, x19, x2
   1ea58:	str	x2, [x29, #192]
   1ea5c:	add	x2, x6, x3
   1ea60:	add	x3, x29, #0x200
   1ea64:	add	x4, x4, x4, lsl #2
   1ea68:	str	x2, [x29, #120]
   1ea6c:	add	x2, x19, x4, lsl #6
   1ea70:	add	x9, x19, x9
   1ea74:	stp	x0, x1, [x3, #-184]
   1ea78:	mov	x0, x6
   1ea7c:	add	x1, x0, #0x5f, lsl #12
   1ea80:	add	x8, x19, x8
   1ea84:	add	x11, x6, x11
   1ea88:	add	x7, x19, x7
   1ea8c:	add	x5, x19, x5
   1ea90:	str	x2, [x29, #232]
   1ea94:	str	wzr, [x29, #116]
   1ea98:	add	x2, x29, #0x12c
   1ea9c:	stp	wzr, wzr, [x29, #128]
   1eaa0:	add	x1, x1, #0xdcc
   1eaa4:	str	x8, [x29, #144]
   1eaa8:	stp	x23, x24, [x29, #168]
   1eaac:	str	x9, [x29, #208]
   1eab0:	str	x26, [x29, #224]
   1eab4:	str	x12, [x29, #288]
   1eab8:	str	wzr, [x29, #320]
   1eabc:	str	x12, [x29, #344]
   1eac0:	str	x7, [x29, #184]
   1eac4:	str	x11, [x29, #200]
   1eac8:	str	x5, [x29, #216]
   1eacc:	str	x2, [x29, #360]
   1ead0:	ldarb	w1, [x1]
   1ead4:	tst	w1, #0xff
   1ead8:	b.ne	1fbc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1200>  // b.any
   1eadc:	ldr	x6, [x29, #200]
   1eae0:	strb	wzr, [x29, #319]
   1eae4:	ldp	x3, x2, [x6, #16]
   1eae8:	ldp	x5, x4, [x6, #32]
   1eaec:	ldr	x1, [x6, #48]
   1eaf0:	orr	x3, x3, x5
   1eaf4:	bic	x1, x3, x1
   1eaf8:	orr	x3, x2, x4
   1eafc:	ldr	x2, [x6, #56]
   1eb00:	bic	x2, x3, x2
   1eb04:	orr	x1, x1, x2
   1eb08:	cbz	x1, 1eb50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x188>
   1eb0c:	ldr	x1, [x29, #104]
   1eb10:	add	x5, x29, #0x13f
   1eb14:	add	x4, x29, #0x140
   1eb18:	add	x3, x29, #0x144
   1eb1c:	add	x2, x1, #0x140
   1eb20:	ldr	w1, [x29, #300]
   1eb24:	str	wzr, [x29, #324]
   1eb28:	bl	26fd8 <SchedulerContext::check_running_cores_for_completion(int, Handshake*, int&, int&, bool&)>
   1eb2c:	ldr	x0, [x19]
   1eb30:	add	x0, x0, #0x5f, lsl #12
   1eb34:	add	x0, x0, #0xdcc
   1eb38:	ldarb	w0, [x0]
   1eb3c:	tst	w0, #0xff
   1eb40:	b.ne	1fbc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1200>  // b.any
   1eb44:	ldr	x0, [x29, #232]
   1eb48:	ldr	x0, [x0, #2056]
   1eb4c:	cbnz	x0, 21410 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a48>
   1eb50:	add	x0, x19, #0x180
   1eb54:	ldar	w0, [x0]
   1eb58:	ldr	w1, [x29, #132]
   1eb5c:	str	w0, [x29, #296]
   1eb60:	cmp	w1, w0
   1eb64:	b.eq	1ee9c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4d4>  // b.none
   1eb68:	ldr	w0, [x19, #396]
   1eb6c:	mov	w1, #0x24                  	// #36
   1eb70:	ldr	x3, [x19, #8]
   1eb74:	ldr	x2, [x19, #64]
   1eb78:	ldr	w22, [x29, #300]
   1eb7c:	umull	x1, w0, w1
   1eb80:	ldr	x4, [x19, #32]
   1eb84:	ldr	w5, [x3, #12]
   1eb88:	mov	w8, w22
   1eb8c:	ldr	w6, [x19, #392]
   1eb90:	add	x3, x4, x1
   1eb94:	cbz	x2, 1eba4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1dc>
   1eb98:	ldr	w7, [x3, #28]
   1eb9c:	cmp	w7, #0x1
   1eba0:	b.eq	213e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a1c>  // b.none
   1eba4:	ldr	x2, [x29, #136]
   1eba8:	madd	w0, w0, w5, w8
   1ebac:	ldr	w1, [x4, x1]
   1ebb0:	bfxil	x2, x6, #0, #32
   1ebb4:	str	x2, [x29, #136]
   1ebb8:	ldr	w2, [x3, #12]
   1ebbc:	ldr	x3, [x19, #56]
   1ebc0:	add	x0, x3, x0, lsl #4
   1ebc4:	str	x0, [x29, #280]
   1ebc8:	cbnz	w2, 1ebd4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x20c>
   1ebcc:	ldr	x0, [x19, #48]
   1ebd0:	ldr	w1, [x0, w1, uxtw #2]
   1ebd4:	ldr	x0, [x29, #136]
   1ebd8:	bfi	x0, x1, #32, #32
   1ebdc:	mov	x1, x0
   1ebe0:	mov	x0, x19
   1ebe4:	str	x1, [x29, #136]
   1ebe8:	bl	1ac88 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1ebec:	ldr	w1, [x29, #296]
   1ebf0:	mov	x20, x0
   1ebf4:	ldr	w0, [x29, #128]
   1ebf8:	cmp	w0, w1
   1ebfc:	b.eq	1ed78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3b0>  // b.none
   1ec00:	ldrb	w26, [x20, #56]
   1ec04:	cbz	w26, 21424 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a5c>
   1ec08:	mov	w0, w26
   1ec0c:	fmov	d0, x0
   1ec10:	ldr	x0, [x29, #280]
   1ec14:	and	w21, w26, #0x1
   1ec18:	cnt	v0.8b, v0.8b
   1ec1c:	and	w24, w26, #0x2
   1ec20:	and	w26, w26, #0x4
   1ec24:	ldr	w2, [x0, #12]
   1ec28:	ldr	x0, [x29, #200]
   1ec2c:	addv	b0, v0.8b
   1ec30:	ldp	x6, x5, [x0, #16]
   1ec34:	umov	w22, v0.b[0]
   1ec38:	cmp	w22, #0x1
   1ec3c:	b.eq	2120c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2844>  // b.none
   1ec40:	orr	x0, x6, x5
   1ec44:	mov	x1, #0x0                   	// #0
   1ec48:	cbz	x0, 1ed70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3a8>
   1ec4c:	cbnz	w26, 216b8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cf0>
   1ec50:	cbz	w24, 21c80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32b8>
   1ec54:	cbnz	w21, 21e84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x34bc>
   1ec58:	ldr	x11, [x29, #200]
   1ec5c:	mov	x13, x6
   1ec60:	mov	x15, x5
   1ec64:	mov	x0, #0x0                   	// #0
   1ec68:	mov	x1, #0x0                   	// #0
   1ec6c:	mov	x14, #0x1                   	// #1
   1ec70:	rbit	x3, x15
   1ec74:	rbit	x4, x13
   1ec78:	clz	x3, x3
   1ec7c:	cmp	x13, #0x0
   1ec80:	clz	x4, x4
   1ec84:	add	w3, w3, #0x40
   1ec88:	csel	w3, w3, w4, eq	// eq = none
   1ec8c:	subs	x7, x13, #0x1
   1ec90:	sub	w9, w3, #0x3f
   1ec94:	sbc	x10, x15, xzr
   1ec98:	add	w4, w3, #0x1
   1ec9c:	cmp	w9, #0x0
   1eca0:	lsl	x8, x14, x9
   1eca4:	csel	x8, x8, xzr, ge	// ge = tcont
   1eca8:	fmov	d0, x8
   1ecac:	and	x7, x13, x7
   1ecb0:	and	x10, x15, x10
   1ecb4:	lsl	x4, x14, x4
   1ecb8:	csel	x4, xzr, x4, ge	// ge = tcont
   1ecbc:	cnt	v0.8b, v0.8b
   1ecc0:	mov	x13, x7
   1ecc4:	mov	x15, x10
   1ecc8:	orr	x9, x4, x8
   1eccc:	cbz	x9, 1ed60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x398>
   1ecd0:	ldp	x9, x12, [x11, #64]
   1ecd4:	fmov	d1, x4
   1ecd8:	addv	b0, v0.8b
   1ecdc:	and	x9, x9, x4
   1ece0:	and	x12, x12, x8
   1ece4:	cnt	v2.8b, v1.8b
   1ece8:	orr	x9, x9, x12
   1ecec:	cbnz	x9, 1ed60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x398>
   1ecf0:	ldp	x9, x12, [x11, #48]
   1ecf4:	addv	b2, v2.8b
   1ecf8:	and	x12, x12, x8
   1ecfc:	and	x8, x9, x4
   1ed00:	umov	w4, v0.b[0]
   1ed04:	fmov	d0, x12
   1ed08:	cnt	v1.8b, v0.8b
   1ed0c:	fmov	d0, x8
   1ed10:	umov	w8, v2.b[0]
   1ed14:	cnt	v0.8b, v0.8b
   1ed18:	and	x4, x4, #0xff
   1ed1c:	addv	b1, v1.8b
   1ed20:	add	w8, w4, w8, uxtb
   1ed24:	addv	b0, v0.8b
   1ed28:	umov	w9, v1.b[0]
   1ed2c:	umov	w4, v0.b[0]
   1ed30:	and	x9, x9, #0xff
   1ed34:	add	w4, w9, w4, uxtb
   1ed38:	cmp	w8, w4
   1ed3c:	b.ne	1ed60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x398>  // b.any
   1ed40:	sub	w8, w3, #0x40
   1ed44:	lsl	x3, x14, x3
   1ed48:	cmp	w8, #0x0
   1ed4c:	lsl	x4, x14, x8
   1ed50:	csel	x3, xzr, x3, ge	// ge = tcont
   1ed54:	csel	x4, x4, xzr, ge	// ge = tcont
   1ed58:	orr	x0, x0, x3
   1ed5c:	orr	x1, x1, x4
   1ed60:	orr	x7, x7, x10
   1ed64:	cbnz	x7, 1ec70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a8>
   1ed68:	bic	x6, x6, x0
   1ed6c:	bic	x5, x5, x1
   1ed70:	mov	w22, #0x2                   	// #2
   1ed74:	b	21244 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x287c>
   1ed78:	ldr	w0, [x29, #116]
   1ed7c:	cbz	w0, 2130c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2944>
   1ed80:	add	x0, x19, #0x184
   1ed84:	ldar	w0, [x0]
   1ed88:	ldr	w1, [x29, #296]
   1ed8c:	cmp	w1, w0
   1ed90:	mov	w0, #0x1                   	// #1
   1ed94:	str	w0, [x29, #116]
   1ed98:	b.ne	1ee9c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4d4>  // b.any
   1ed9c:	ldr	x0, [x29, #280]
   1eda0:	ldp	x26, x27, [x29, #384]
   1eda4:	ldr	w22, [x0, #8]
   1eda8:	orr	x0, x26, x27
   1edac:	cbz	x0, 1ee64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x49c>
   1edb0:	ldr	w21, [x29, #300]
   1edb4:	mov	x23, x20
   1edb8:	ldr	x25, [x29, #288]
   1edbc:	mov	w28, #0x0                   	// #0
   1edc0:	rbit	x2, x27
   1edc4:	rbit	x0, x26
   1edc8:	clz	x2, x2
   1edcc:	cmp	x26, #0x0
   1edd0:	clz	x0, x0
   1edd4:	add	w2, w2, #0x40
   1edd8:	csel	w2, w2, w0, eq	// eq = none
   1eddc:	subs	x24, x26, #0x1
   1ede0:	ldrb	w4, [x23, #56]
   1ede4:	sbc	x20, x27, xzr
   1ede8:	and	x24, x26, x24
   1edec:	and	x20, x27, x20
   1edf0:	fmov	d0, x4
   1edf4:	stp	x24, x20, [x29, #384]
   1edf8:	mvn	w0, w4
   1edfc:	mov	x1, x4
   1ee00:	and	w3, w0, #0x1
   1ee04:	mov	x26, x24
   1ee08:	mov	x27, x20
   1ee0c:	sbfiz	x7, x28, #5, #32
   1ee10:	cnt	v0.8b, v0.8b
   1ee14:	mov	w4, #0x3                   	// #3
   1ee18:	ldr	x0, [x19]
   1ee1c:	cbz	w1, 1ee34 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x46c>
   1ee20:	addv	b0, v0.8b
   1ee24:	umov	w1, v0.b[0]
   1ee28:	cmp	w1, #0x1
   1ee2c:	mov	w1, #0x2                   	// #2
   1ee30:	csel	w4, w3, w1, eq	// eq = none
   1ee34:	strb	wzr, [sp]
   1ee38:	mov	w6, w22
   1ee3c:	add	x7, x25, x7
   1ee40:	mov	w5, #0x0                   	// #0
   1ee44:	mov	x3, x23
   1ee48:	mov	w1, w21
   1ee4c:	add	w22, w22, #0x1
   1ee50:	bl	2a578 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1ee54:	orr	x24, x24, x20
   1ee58:	add	w28, w28, w0
   1ee5c:	cbnz	x24, 1edc0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3f8>
   1ee60:	cbnz	w28, 21cb8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32f0>
   1ee64:	ldr	x2, [x29, #232]
   1ee68:	ldr	x0, [x29, #280]
   1ee6c:	stp	xzr, xzr, [x29, #368]
   1ee70:	ldr	w1, [x0, #12]
   1ee74:	ldr	w0, [x2, #2124]
   1ee78:	add	w0, w0, w1
   1ee7c:	str	w0, [x2, #2124]
   1ee80:	ldr	x0, [x29, #96]
   1ee84:	ldr	w1, [x29, #296]
   1ee88:	add	x0, x0, #0x4
   1ee8c:	stlr	w1, [x0]
   1ee90:	mov	w0, #0x1                   	// #1
   1ee94:	str	w1, [x29, #132]
   1ee98:	str	w0, [x29, #116]
   1ee9c:	ldr	x0, [x29, #256]
   1eea0:	ldr	w0, [x0, #40]
   1eea4:	cmn	w0, #0x1
   1eea8:	b.eq	21358 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2990>  // b.none
   1eeac:	ldr	x0, [x29, #256]
   1eeb0:	ldr	w0, [x0, #16]
   1eeb4:	cmn	w0, #0x1
   1eeb8:	b.eq	20fc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2600>  // b.none
   1eebc:	ldr	x1, [x29, #208]
   1eec0:	mov	w24, #0x0                   	// #0
   1eec4:	str	x1, [x29, #240]
   1eec8:	mov	x26, x19
   1eecc:	ldr	x27, [x29, #200]
   1eed0:	cmn	w0, #0x1
   1eed4:	ldr	x28, [x29, #224]
   1eed8:	b.eq	1f358 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x990>  // b.none
   1eedc:	ldr	x0, [x29, #240]
   1eee0:	mov	w3, #0x18                  	// #24
   1eee4:	ldr	x1, [x29, #264]
   1eee8:	ldr	x5, [x26, #64]
   1eeec:	ldr	w6, [x29, #300]
   1eef0:	ldr	w0, [x0]
   1eef4:	ldr	x2, [x26, #32]
   1eef8:	str	w6, [x29, #272]
   1eefc:	umull	x0, w0, w3
   1ef00:	add	x23, x1, x0
   1ef04:	ldr	w0, [x1, x0]
   1ef08:	ldr	w22, [x23, #4]
   1ef0c:	ldr	x1, [x26, #8]
   1ef10:	str	w0, [x29, #280]
   1ef14:	mov	w0, #0x24                  	// #36
   1ef18:	umull	x0, w22, w0
   1ef1c:	ldr	w4, [x1, #12]
   1ef20:	mov	w1, w6
   1ef24:	add	x19, x2, x0
   1ef28:	cbz	x5, 1ef3c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x574>
   1ef2c:	ldr	w1, [x19, #28]
   1ef30:	cmp	w1, #0x1
   1ef34:	mov	w1, w6
   1ef38:	b.eq	20348 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1980>  // b.none
   1ef3c:	madd	w22, w22, w4, w1
   1ef40:	ldr	w3, [x2, x0]
   1ef44:	ldr	x1, [x29, #280]
   1ef48:	ldr	x0, [x29, #248]
   1ef4c:	bfxil	x0, x1, #0, #32
   1ef50:	ldr	x1, [x26, #56]
   1ef54:	str	x0, [x29, #248]
   1ef58:	ldr	w0, [x19, #12]
   1ef5c:	add	x22, x1, x22, lsl #4
   1ef60:	ldr	x1, [x23, #16]
   1ef64:	rbit	x1, x1
   1ef68:	clz	x1, x1
   1ef6c:	cbnz	w0, 201f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1830>
   1ef70:	add	w0, w3, w1
   1ef74:	ldr	x1, [x26, #48]
   1ef78:	ldr	w0, [x1, x0, lsl #2]
   1ef7c:	ldr	x1, [x29, #248]
   1ef80:	bfi	x1, x0, #32, #32
   1ef84:	mov	x0, x26
   1ef88:	str	x1, [x29, #248]
   1ef8c:	bl	1ac88 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1ef90:	ldrb	w2, [x0, #56]
   1ef94:	ldp	x0, x1, [x27, #16]
   1ef98:	ldp	x12, x13, [x29, #368]
   1ef9c:	orr	x3, x0, x1
   1efa0:	cbz	x3, 20328 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1960>
   1efa4:	and	w8, w2, #0x1
   1efa8:	and	w9, w2, #0x2
   1efac:	and	w10, w2, #0x4
   1efb0:	tbz	w2, #2, 20218 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1850>
   1efb4:	cbz	w9, 20590 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1bc8>
   1efb8:	cbnz	w8, 209e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2018>
   1efbc:	mov	x20, #0x0                   	// #0
   1efc0:	mov	x21, #0x0                   	// #0
   1efc4:	mov	x15, #0x1                   	// #1
   1efc8:	rbit	x2, x1
   1efcc:	rbit	x3, x0
   1efd0:	clz	x2, x2
   1efd4:	cmp	x0, #0x0
   1efd8:	clz	x3, x3
   1efdc:	add	w2, w2, #0x40
   1efe0:	csel	w2, w2, w3, eq	// eq = none
   1efe4:	subs	x3, x0, #0x1
   1efe8:	sub	w6, w2, #0x3f
   1efec:	add	w5, w2, #0x1
   1eff0:	sbc	x14, x1, xzr
   1eff4:	sub	w11, w2, #0x3e
   1eff8:	cmp	w6, #0x0
   1effc:	add	w4, w2, #0x2
   1f000:	lsl	x7, x15, x6
   1f004:	csel	x7, x7, xzr, ge	// ge = tcont
   1f008:	lsl	x5, x15, x5
   1f00c:	csel	x5, xzr, x5, ge	// ge = tcont
   1f010:	cmp	w11, #0x0
   1f014:	lsl	x6, x15, x11
   1f018:	lsl	x4, x15, x4
   1f01c:	csel	x6, x6, xzr, ge	// ge = tcont
   1f020:	csel	x4, xzr, x4, ge	// ge = tcont
   1f024:	orr	x6, x7, x6
   1f028:	orr	x4, x5, x4
   1f02c:	fmov	d1, x6
   1f030:	fmov	d0, x4
   1f034:	and	x3, x0, x3
   1f038:	and	x4, x1, x14
   1f03c:	mov	x0, x3
   1f040:	orr	v4.8b, v0.8b, v1.8b
   1f044:	cnt	v2.8b, v1.8b
   1f048:	mov	x1, x4
   1f04c:	cnt	v3.8b, v0.8b
   1f050:	fmov	x5, d4
   1f054:	cbz	x5, 1f0e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x71c>
   1f058:	fmov	x7, d0
   1f05c:	addv	b2, v2.8b
   1f060:	ldp	x5, x6, [x27, #64]
   1f064:	addv	b3, v3.8b
   1f068:	and	x5, x5, x7
   1f06c:	fmov	x7, d1
   1f070:	and	x6, x6, x7
   1f074:	orr	x5, x5, x6
   1f078:	cbnz	x5, 1f0e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x71c>
   1f07c:	ldr	d4, [x27, #56]
   1f080:	umov	w6, v2.b[0]
   1f084:	umov	w5, v3.b[0]
   1f088:	and	v1.8b, v4.8b, v1.8b
   1f08c:	ldr	d4, [x27, #48]
   1f090:	and	x6, x6, #0xff
   1f094:	add	w5, w6, w5, uxtb
   1f098:	and	v0.8b, v4.8b, v0.8b
   1f09c:	cnt	v1.8b, v1.8b
   1f0a0:	cnt	v0.8b, v0.8b
   1f0a4:	addv	b1, v1.8b
   1f0a8:	addv	b0, v0.8b
   1f0ac:	umov	w7, v1.b[0]
   1f0b0:	umov	w6, v0.b[0]
   1f0b4:	and	x7, x7, #0xff
   1f0b8:	add	w6, w7, w6, uxtb
   1f0bc:	cmp	w5, w6
   1f0c0:	b.ne	1f0e4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x71c>  // b.any
   1f0c4:	sub	w6, w2, #0x40
   1f0c8:	lsl	x2, x15, x2
   1f0cc:	cmp	w6, #0x0
   1f0d0:	lsl	x5, x15, x6
   1f0d4:	csel	x2, xzr, x2, ge	// ge = tcont
   1f0d8:	csel	x5, x5, xzr, ge	// ge = tcont
   1f0dc:	orr	x20, x20, x2
   1f0e0:	orr	x21, x21, x5
   1f0e4:	orr	x3, x3, x4
   1f0e8:	cbnz	x3, 1efc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x600>
   1f0ec:	orr	x1, x12, x13
   1f0f0:	ldr	x0, [x23, #16]
   1f0f4:	cbz	x1, 1f1c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7fc>
   1f0f8:	orr	x1, x20, x21
   1f0fc:	cbz	x1, 1f304 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x93c>
   1f100:	cbz	w10, 20560 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b98>
   1f104:	cbz	w9, 20938 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f70>
   1f108:	cbnz	w8, 20dc8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2400>
   1f10c:	mov	x14, x20
   1f110:	mov	x16, x21
   1f114:	mov	x15, #0x1                   	// #1
   1f118:	rbit	x2, x16
   1f11c:	rbit	x1, x14
   1f120:	clz	x2, x2
   1f124:	cmp	x14, #0x0
   1f128:	clz	x1, x1
   1f12c:	add	w2, w2, #0x40
   1f130:	csel	w2, w2, w1, eq	// eq = none
   1f134:	subs	x3, x14, #0x1
   1f138:	sub	w5, w2, #0x3f
   1f13c:	add	w1, w2, #0x1
   1f140:	sbc	x6, x16, xzr
   1f144:	sub	w9, w2, #0x3e
   1f148:	cmp	w5, #0x0
   1f14c:	lsl	x4, x15, x5
   1f150:	add	w5, w2, #0x2
   1f154:	csel	x4, x4, xzr, ge	// ge = tcont
   1f158:	lsl	x1, x15, x1
   1f15c:	csel	x1, xzr, x1, ge	// ge = tcont
   1f160:	cmp	w9, #0x0
   1f164:	lsl	x7, x15, x9
   1f168:	lsl	x5, x15, x5
   1f16c:	csel	x7, x7, xzr, ge	// ge = tcont
   1f170:	csel	x5, xzr, x5, ge	// ge = tcont
   1f174:	sub	w8, w2, #0x40
   1f178:	orr	x1, x1, x5
   1f17c:	orr	x4, x4, x7
   1f180:	cmp	w8, #0x0
   1f184:	and	x3, x14, x3
   1f188:	and	x5, x16, x6
   1f18c:	and	x1, x1, x12
   1f190:	and	x4, x4, x13
   1f194:	lsl	x10, x15, x8
   1f198:	lsl	x2, x15, x2
   1f19c:	csel	x10, x10, xzr, ge	// ge = tcont
   1f1a0:	csel	x2, xzr, x2, ge	// ge = tcont
   1f1a4:	mov	x14, x3
   1f1a8:	mov	x16, x5
   1f1ac:	orr	x1, x1, x4
   1f1b0:	cbz	x1, 1f1bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x7f4>
   1f1b4:	bic	x20, x20, x2
   1f1b8:	bic	x21, x21, x10
   1f1bc:	orr	x3, x3, x5
   1f1c0:	cbnz	x3, 1f118 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x750>
   1f1c4:	orr	x1, x20, x21
   1f1c8:	cbz	x1, 1f304 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x93c>
   1f1cc:	cbz	x0, 1f308 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x940>
   1f1d0:	mov	x1, x28
   1f1d4:	str	x27, [x29, #224]
   1f1d8:	mov	x28, x23
   1f1dc:	mov	x27, x19
   1f1e0:	mov	x23, x1
   1f1e4:	mov	x19, x21
   1f1e8:	b	1f2a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8d8>
   1f1ec:	nop
   1f1f0:	ldr	x0, [x26, #48]
   1f1f4:	ldr	w1, [x0, x2, lsl #2]
   1f1f8:	bfi	x23, x1, #32, #32
   1f1fc:	mov	x0, x26
   1f200:	mov	x1, x23
   1f204:	bl	1ac88 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f208:	rbit	x2, x19
   1f20c:	rbit	x1, x20
   1f210:	clz	x2, x2
   1f214:	cmp	x20, #0x0
   1f218:	clz	x1, x1
   1f21c:	add	w2, w2, #0x40
   1f220:	csel	w2, w2, w1, eq	// eq = none
   1f224:	ldr	w6, [x22, #8]
   1f228:	ldr	w1, [x28, #12]
   1f22c:	subs	x25, x20, #0x1
   1f230:	ldr	x11, [x26]
   1f234:	sbc	x10, x19, xzr
   1f238:	add	w6, w6, w1
   1f23c:	ldr	w1, [x29, #272]
   1f240:	mov	x3, x0
   1f244:	strb	wzr, [sp]
   1f248:	ldr	x0, [x29, #288]
   1f24c:	sbfiz	x7, x24, #5, #32
   1f250:	and	x21, x19, x10
   1f254:	mov	w5, #0x0                   	// #0
   1f258:	add	x7, x0, x7
   1f25c:	mov	w4, #0x2                   	// #2
   1f260:	mov	x0, x11
   1f264:	bl	2a578 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1f268:	ldr	w1, [x28, #12]
   1f26c:	and	x25, x20, x25
   1f270:	ldr	w2, [x22, #12]
   1f274:	mov	x20, x25
   1f278:	add	w1, w1, #0x1
   1f27c:	str	w1, [x28, #12]
   1f280:	mov	x19, x21
   1f284:	add	w24, w24, w0
   1f288:	cmp	w1, w2
   1f28c:	b.eq	1f2e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x918>  // b.none
   1f290:	ldr	x0, [x28, #16]
   1f294:	orr	x25, x25, x21
   1f298:	cbz	x25, 1f2fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x934>
   1f29c:	cbz	x0, 20338 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1970>
   1f2a0:	ldr	w1, [x27, #12]
   1f2a4:	rbit	x0, x0
   1f2a8:	ldr	x2, [x29, #280]
   1f2ac:	clz	x0, x0
   1f2b0:	ldr	w4, [x27]
   1f2b4:	bfxil	x23, x2, #0, #32
   1f2b8:	add	w2, w4, w0
   1f2bc:	cbz	w1, 1f1f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x828>
   1f2c0:	udiv	w2, w0, w1
   1f2c4:	ldp	w5, w6, [x27, #4]
   1f2c8:	msub	w0, w2, w1, w0
   1f2cc:	mul	w0, w0, w6
   1f2d0:	madd	w0, w2, w5, w0
   1f2d4:	add	w1, w0, w4
   1f2d8:	b	1f1f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x830>
   1f2dc:	nop
   1f2e0:	ldr	x1, [x28, #16]
   1f2e4:	orr	x25, x25, x21
   1f2e8:	str	wzr, [x28, #12]
   1f2ec:	sub	x0, x1, #0x1
   1f2f0:	and	x0, x0, x1
   1f2f4:	str	x0, [x28, #16]
   1f2f8:	cbnz	x25, 1f29c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x8d4>
   1f2fc:	ldr	x27, [x29, #224]
   1f300:	mov	x28, x23
   1f304:	cbnz	x0, 1f378 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9b0>
   1f308:	ldr	x2, [x29, #240]
   1f30c:	mov	w1, #0x18                  	// #24
   1f310:	ldr	x3, [x29, #264]
   1f314:	ldr	w0, [x2]
   1f318:	umaddl	x0, w0, w1, x3
   1f31c:	ldr	w0, [x0, #8]
   1f320:	str	w0, [x2]
   1f324:	cmn	w0, #0x1
   1f328:	b.ne	1f330 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x968>  // b.any
   1f32c:	str	w0, [x2, #4]
   1f330:	ldr	x1, [x29, #232]
   1f334:	ldr	w0, [x1, #2120]
   1f338:	add	w0, w0, #0x1
   1f33c:	str	w0, [x1, #2120]
   1f340:	ldr	x0, [x29, #256]
   1f344:	ldr	x1, [x29, #208]
   1f348:	str	x1, [x29, #240]
   1f34c:	ldr	w0, [x0, #16]
   1f350:	cmn	w0, #0x1
   1f354:	b.ne	1eedc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x514>  // b.any
   1f358:	ldr	x0, [x29, #256]
   1f35c:	ldr	w0, [x0, #40]
   1f360:	cmn	w0, #0x1
   1f364:	b.eq	1f378 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9b0>  // b.none
   1f368:	ldr	x0, [x29, #144]
   1f36c:	str	x0, [x29, #240]
   1f370:	b	1eedc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x514>
   1f374:	nop
   1f378:	str	x28, [x29, #224]
   1f37c:	mov	x19, x26
   1f380:	cbnz	w24, 2115c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2794>
   1f384:	ldr	x0, [x29, #256]
   1f388:	cmp	w24, #0x0
   1f38c:	ldrb	w2, [x29, #319]
   1f390:	cset	w1, ne	// ne = any
   1f394:	orr	w1, w1, w2
   1f398:	strb	w1, [x29, #319]
   1f39c:	ldr	w0, [x0, #24]
   1f3a0:	cmn	w0, #0x1
   1f3a4:	b.eq	20ff8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2630>  // b.none
   1f3a8:	ldr	x0, [x29, #256]
   1f3ac:	ldr	w0, [x0]
   1f3b0:	ldr	x6, [x29, #200]
   1f3b4:	ldp	x27, x4, [x29, #368]
   1f3b8:	ldp	x5, x3, [x6, #16]
   1f3bc:	ldp	x2, x1, [x6, #64]
   1f3c0:	and	x1, x1, x3
   1f3c4:	and	x2, x2, x5
   1f3c8:	orr	x4, x4, x1
   1f3cc:	ldr	x1, [x6, #48]
   1f3d0:	orr	x27, x27, x2
   1f3d4:	and	x1, x1, x5
   1f3d8:	bic	x27, x1, x27
   1f3dc:	ldr	x1, [x6, #56]
   1f3e0:	and	x1, x1, x3
   1f3e4:	bic	x24, x1, x4
   1f3e8:	orr	x1, x27, x24
   1f3ec:	cbz	x1, 1f594 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbcc>
   1f3f0:	mov	x1, x24
   1f3f4:	mov	x24, x27
   1f3f8:	mov	x27, x1
   1f3fc:	ldr	x1, [x29, #256]
   1f400:	str	x1, [x29, #240]
   1f404:	mov	w21, #0x0                   	// #0
   1f408:	ldr	x23, [x29, #176]
   1f40c:	cmn	w0, #0x1
   1f410:	b.eq	20540 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b78>  // b.none
   1f414:	mov	w1, #0x18                  	// #24
   1f418:	ldr	x3, [x29, #264]
   1f41c:	ldr	x2, [x19, #8]
   1f420:	mov	w9, #0x24                  	// #36
   1f424:	umull	x0, w0, w1
   1f428:	ldr	x6, [x19, #32]
   1f42c:	ldr	w4, [x29, #300]
   1f430:	add	x28, x3, x0
   1f434:	str	w4, [x29, #280]
   1f438:	ldr	w2, [x2, #12]
   1f43c:	ldr	w0, [x3, x0]
   1f440:	ldr	w20, [x28, #4]
   1f444:	ldr	x3, [x19, #64]
   1f448:	str	w0, [x29, #272]
   1f44c:	mov	w0, w4
   1f450:	umaddl	x26, w20, w9, x6
   1f454:	cbz	x3, 1f468 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xaa0>
   1f458:	ldr	w0, [x26, #28]
   1f45c:	cmp	w0, #0x1
   1f460:	mov	w0, w4
   1f464:	b.eq	207b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1de8>  // b.none
   1f468:	madd	w20, w20, w2, w0
   1f46c:	ldr	x0, [x19, #56]
   1f470:	mov	x22, x23
   1f474:	mov	x25, x27
   1f478:	mov	x23, x28
   1f47c:	add	x20, x0, x20, lsl #4
   1f480:	ldr	x0, [x28, #16]
   1f484:	cbz	x0, 204e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b20>
   1f488:	ldr	w1, [x26, #12]
   1f48c:	rbit	x0, x0
   1f490:	ldr	x2, [x29, #272]
   1f494:	clz	x0, x0
   1f498:	ldr	w4, [x26]
   1f49c:	bfxil	x22, x2, #0, #32
   1f4a0:	add	w2, w4, w0
   1f4a4:	cbnz	w1, 20138 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1770>
   1f4a8:	ldr	x0, [x19, #48]
   1f4ac:	ldr	w1, [x0, x2, lsl #2]
   1f4b0:	bfi	x22, x1, #32, #32
   1f4b4:	mov	x0, x19
   1f4b8:	mov	x1, x22
   1f4bc:	bl	1ac88 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f4c0:	rbit	x2, x25
   1f4c4:	rbit	x1, x24
   1f4c8:	clz	x2, x2
   1f4cc:	cmp	x24, #0x0
   1f4d0:	clz	x1, x1
   1f4d4:	add	w2, w2, #0x40
   1f4d8:	csel	w2, w2, w1, eq	// eq = none
   1f4dc:	ldr	w6, [x20, #8]
   1f4e0:	ldr	w1, [x23, #12]
   1f4e4:	subs	x28, x24, #0x1
   1f4e8:	ldr	x10, [x19]
   1f4ec:	mov	x3, x0
   1f4f0:	add	w6, w6, w1
   1f4f4:	ldr	w1, [x29, #280]
   1f4f8:	ldr	x0, [x29, #288]
   1f4fc:	sbfiz	x7, x21, #5, #32
   1f500:	strb	wzr, [sp]
   1f504:	sbc	x27, x25, xzr
   1f508:	add	x7, x0, x7
   1f50c:	mov	w5, #0x0                   	// #0
   1f510:	mov	w4, #0x0                   	// #0
   1f514:	mov	x0, x10
   1f518:	bl	2a578 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1f51c:	and	x28, x24, x28
   1f520:	ldr	w1, [x23, #12]
   1f524:	and	x27, x25, x27
   1f528:	ldr	w2, [x20, #12]
   1f52c:	mov	x24, x28
   1f530:	add	w1, w1, #0x1
   1f534:	str	w1, [x23, #12]
   1f538:	mov	x25, x27
   1f53c:	add	w21, w21, w0
   1f540:	cmp	w1, w2
   1f544:	b.eq	201b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x17e8>  // b.none
   1f548:	ldr	x0, [x23, #16]
   1f54c:	orr	x28, x28, x27
   1f550:	cbnz	x28, 1f484 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xabc>
   1f554:	str	x22, [x29, #176]
   1f558:	cbnz	x0, 1f590 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbc8>
   1f55c:	ldr	x2, [x29, #240]
   1f560:	mov	w1, #0x18                  	// #24
   1f564:	ldr	x3, [x29, #264]
   1f568:	ldr	w0, [x2]
   1f56c:	umaddl	x0, w0, w1, x3
   1f570:	ldr	w0, [x0, #8]
   1f574:	str	w0, [x2]
   1f578:	cmn	w0, #0x1
   1f57c:	b.eq	21488 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ac0>  // b.none
   1f580:	ldr	x1, [x29, #232]
   1f584:	ldr	w0, [x1, #2120]
   1f588:	add	w0, w0, #0x1
   1f58c:	str	w0, [x1, #2120]
   1f590:	cbnz	w21, 1ff10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1548>
   1f594:	mov	w1, #0x0                   	// #0
   1f598:	ldr	x2, [x29, #256]
   1f59c:	ldrb	w0, [x29, #319]
   1f5a0:	orr	w0, w1, w0
   1f5a4:	strb	w0, [x29, #319]
   1f5a8:	ldr	w2, [x2, #32]
   1f5ac:	cmn	w2, #0x1
   1f5b0:	b.eq	1fff8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1630>  // b.none
   1f5b4:	ldr	x0, [x29, #256]
   1f5b8:	ldr	w0, [x0, #8]
   1f5bc:	ldr	x3, [x29, #200]
   1f5c0:	ldp	x27, x4, [x3, #32]
   1f5c4:	ldp	x2, x1, [x3, #48]
   1f5c8:	and	x1, x1, x4
   1f5cc:	and	x2, x2, x27
   1f5d0:	ldp	x27, x4, [x29, #368]
   1f5d4:	bic	x27, x2, x27
   1f5d8:	bic	x24, x1, x4
   1f5dc:	orr	x1, x27, x24
   1f5e0:	cbz	x1, 1f784 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xdbc>
   1f5e4:	ldr	x1, [x29, #216]
   1f5e8:	mov	w21, #0x0                   	// #0
   1f5ec:	str	x1, [x29, #240]
   1f5f0:	cmn	w0, #0x1
   1f5f4:	ldr	x23, [x29, #168]
   1f5f8:	b.eq	20450 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a88>  // b.none
   1f5fc:	ldr	x0, [x29, #240]
   1f600:	mov	w1, #0x18                  	// #24
   1f604:	ldr	x3, [x29, #264]
   1f608:	mov	w9, #0x24                  	// #36
   1f60c:	ldr	x2, [x19, #8]
   1f610:	ldr	x6, [x19, #32]
   1f614:	ldr	w0, [x0]
   1f618:	ldr	w4, [x29, #300]
   1f61c:	str	w4, [x29, #280]
   1f620:	ldr	w2, [x2, #12]
   1f624:	umull	x0, w0, w1
   1f628:	add	x28, x3, x0
   1f62c:	ldr	w0, [x3, x0]
   1f630:	ldr	w20, [x28, #4]
   1f634:	ldr	x3, [x19, #64]
   1f638:	str	w0, [x29, #272]
   1f63c:	mov	w0, w4
   1f640:	umaddl	x26, w20, w9, x6
   1f644:	cbz	x3, 1f658 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc90>
   1f648:	ldr	w0, [x26, #28]
   1f64c:	cmp	w0, #0x1
   1f650:	mov	w0, w4
   1f654:	b.eq	20858 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e90>  // b.none
   1f658:	madd	w20, w20, w2, w0
   1f65c:	ldr	x0, [x19, #56]
   1f660:	mov	x22, x23
   1f664:	mov	x25, x24
   1f668:	mov	x23, x28
   1f66c:	add	x20, x0, x20, lsl #4
   1f670:	ldr	x0, [x28, #16]
   1f674:	cbz	x0, 203f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a30>
   1f678:	ldr	w1, [x26, #12]
   1f67c:	rbit	x0, x0
   1f680:	ldr	x2, [x29, #272]
   1f684:	clz	x0, x0
   1f688:	ldr	w4, [x26]
   1f68c:	bfxil	x22, x2, #0, #32
   1f690:	add	w2, w4, w0
   1f694:	cbnz	w1, 20158 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1790>
   1f698:	ldr	x0, [x19, #48]
   1f69c:	ldr	w1, [x0, x2, lsl #2]
   1f6a0:	bfi	x22, x1, #32, #32
   1f6a4:	mov	x0, x19
   1f6a8:	mov	x1, x22
   1f6ac:	bl	1ac88 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f6b0:	rbit	x2, x25
   1f6b4:	rbit	x1, x27
   1f6b8:	clz	x2, x2
   1f6bc:	cmp	x27, #0x0
   1f6c0:	clz	x1, x1
   1f6c4:	add	w2, w2, #0x40
   1f6c8:	csel	w2, w2, w1, eq	// eq = none
   1f6cc:	ldr	w6, [x20, #8]
   1f6d0:	ldr	w1, [x23, #12]
   1f6d4:	subs	x28, x27, #0x1
   1f6d8:	ldr	x10, [x19]
   1f6dc:	mov	x3, x0
   1f6e0:	add	w6, w6, w1
   1f6e4:	ldr	w1, [x29, #280]
   1f6e8:	ldr	x0, [x29, #288]
   1f6ec:	sbfiz	x7, x21, #5, #32
   1f6f0:	strb	wzr, [sp]
   1f6f4:	sbc	x24, x25, xzr
   1f6f8:	add	x7, x0, x7
   1f6fc:	mov	w5, #0x0                   	// #0
   1f700:	mov	w4, #0x1                   	// #1
   1f704:	mov	x0, x10
   1f708:	bl	2a578 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1f70c:	and	x28, x27, x28
   1f710:	ldr	w1, [x23, #12]
   1f714:	and	x24, x25, x24
   1f718:	ldr	w2, [x20, #12]
   1f71c:	mov	x27, x28
   1f720:	add	w1, w1, #0x1
   1f724:	str	w1, [x23, #12]
   1f728:	mov	x25, x24
   1f72c:	add	w21, w21, w0
   1f730:	cmp	w1, w2
   1f734:	b.eq	201c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1800>  // b.none
   1f738:	ldr	x0, [x23, #16]
   1f73c:	orr	x28, x28, x24
   1f740:	cbnz	x28, 1f674 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xcac>
   1f744:	str	x22, [x29, #168]
   1f748:	cbnz	x0, 1f780 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xdb8>
   1f74c:	ldr	x2, [x29, #240]
   1f750:	mov	w1, #0x18                  	// #24
   1f754:	ldr	x3, [x29, #264]
   1f758:	ldr	w0, [x2]
   1f75c:	umaddl	x0, w0, w1, x3
   1f760:	ldr	w0, [x0, #8]
   1f764:	str	w0, [x2]
   1f768:	cmn	w0, #0x1
   1f76c:	b.eq	214a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2adc>  // b.none
   1f770:	ldr	x1, [x29, #232]
   1f774:	ldr	w0, [x1, #2120]
   1f778:	add	w0, w0, #0x1
   1f77c:	str	w0, [x1, #2120]
   1f780:	cbnz	w21, 1fbec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1224>
   1f784:	mov	w1, #0x0                   	// #0
   1f788:	ldr	x2, [x29, #256]
   1f78c:	ldrb	w0, [x29, #319]
   1f790:	orr	w0, w1, w0
   1f794:	strb	w0, [x29, #319]
   1f798:	ldr	w2, [x2, #24]
   1f79c:	cmn	w2, #0x1
   1f7a0:	b.eq	1fcd0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1308>  // b.none
   1f7a4:	ldr	x0, [x29, #256]
   1f7a8:	ldr	w0, [x0]
   1f7ac:	ldr	x4, [x29, #200]
   1f7b0:	ldp	x5, x3, [x4, #16]
   1f7b4:	ldp	x2, x1, [x4, #64]
   1f7b8:	ldr	x27, [x4, #48]
   1f7bc:	ldr	x4, [x4, #56]
   1f7c0:	and	x1, x1, x3
   1f7c4:	and	x2, x2, x5
   1f7c8:	orr	x4, x4, x1
   1f7cc:	ldr	x1, [x29, #368]
   1f7d0:	orr	x27, x27, x2
   1f7d4:	bic	x1, x5, x1
   1f7d8:	bic	x27, x1, x27
   1f7dc:	ldr	x1, [x29, #376]
   1f7e0:	bic	x1, x3, x1
   1f7e4:	bic	x24, x1, x4
   1f7e8:	orr	x1, x27, x24
   1f7ec:	cbz	x1, 1f994 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfcc>
   1f7f0:	mov	x1, x24
   1f7f4:	mov	x24, x27
   1f7f8:	mov	x27, x1
   1f7fc:	ldr	x1, [x29, #256]
   1f800:	str	x1, [x29, #240]
   1f804:	mov	w21, #0x0                   	// #0
   1f808:	ldr	x23, [x29, #160]
   1f80c:	cmn	w0, #0x1
   1f810:	b.eq	203d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a10>  // b.none
   1f814:	mov	w1, #0x18                  	// #24
   1f818:	ldr	x3, [x29, #264]
   1f81c:	ldr	x2, [x19, #8]
   1f820:	mov	w9, #0x24                  	// #36
   1f824:	umull	x0, w0, w1
   1f828:	ldr	x6, [x19, #32]
   1f82c:	ldr	w4, [x29, #300]
   1f830:	add	x28, x3, x0
   1f834:	str	w4, [x29, #280]
   1f838:	ldr	w2, [x2, #12]
   1f83c:	ldr	w0, [x3, x0]
   1f840:	ldr	w20, [x28, #4]
   1f844:	ldr	x3, [x19, #64]
   1f848:	str	w0, [x29, #272]
   1f84c:	mov	w0, w4
   1f850:	umaddl	x26, w20, w9, x6
   1f854:	cbz	x3, 1f868 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xea0>
   1f858:	ldr	w0, [x26, #28]
   1f85c:	cmp	w0, #0x1
   1f860:	mov	w0, w4
   1f864:	b.eq	20820 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e58>  // b.none
   1f868:	madd	w20, w20, w2, w0
   1f86c:	ldr	x0, [x19, #56]
   1f870:	mov	x22, x23
   1f874:	mov	x25, x27
   1f878:	mov	x23, x28
   1f87c:	add	x20, x0, x20, lsl #4
   1f880:	ldr	x0, [x28, #16]
   1f884:	cbz	x0, 20380 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19b8>
   1f888:	ldr	w1, [x26, #12]
   1f88c:	rbit	x0, x0
   1f890:	ldr	x2, [x29, #272]
   1f894:	clz	x0, x0
   1f898:	ldr	w4, [x26]
   1f89c:	bfxil	x22, x2, #0, #32
   1f8a0:	add	w2, w4, w0
   1f8a4:	cbnz	w1, 20178 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x17b0>
   1f8a8:	ldr	x0, [x19, #48]
   1f8ac:	ldr	w1, [x0, x2, lsl #2]
   1f8b0:	bfi	x22, x1, #32, #32
   1f8b4:	mov	x0, x19
   1f8b8:	mov	x1, x22
   1f8bc:	bl	1ac88 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1f8c0:	rbit	x2, x25
   1f8c4:	rbit	x1, x24
   1f8c8:	clz	x2, x2
   1f8cc:	cmp	x24, #0x0
   1f8d0:	clz	x1, x1
   1f8d4:	add	w2, w2, #0x40
   1f8d8:	csel	w2, w2, w1, eq	// eq = none
   1f8dc:	ldr	w6, [x20, #8]
   1f8e0:	ldr	w1, [x23, #12]
   1f8e4:	subs	x28, x24, #0x1
   1f8e8:	ldr	x10, [x19]
   1f8ec:	mov	x3, x0
   1f8f0:	add	w6, w6, w1
   1f8f4:	ldr	w1, [x29, #280]
   1f8f8:	ldr	x0, [x29, #288]
   1f8fc:	sbfiz	x7, x21, #5, #32
   1f900:	strb	wzr, [sp]
   1f904:	sbc	x27, x25, xzr
   1f908:	add	x7, x0, x7
   1f90c:	mov	w5, #0x1                   	// #1
   1f910:	mov	w4, #0x0                   	// #0
   1f914:	mov	x0, x10
   1f918:	bl	2a578 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1f91c:	and	x28, x24, x28
   1f920:	ldr	w1, [x23, #12]
   1f924:	and	x27, x25, x27
   1f928:	ldr	w2, [x20, #12]
   1f92c:	mov	x24, x28
   1f930:	add	w1, w1, #0x1
   1f934:	str	w1, [x23, #12]
   1f938:	mov	x25, x27
   1f93c:	add	w21, w21, w0
   1f940:	cmp	w1, w2
   1f944:	b.eq	20198 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x17d0>  // b.none
   1f948:	ldr	x0, [x23, #16]
   1f94c:	orr	x28, x28, x27
   1f950:	cbnz	x28, 1f884 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xebc>
   1f954:	str	x22, [x29, #160]
   1f958:	cbnz	x0, 1f990 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfc8>
   1f95c:	ldr	x2, [x29, #240]
   1f960:	mov	w1, #0x18                  	// #24
   1f964:	ldr	x3, [x29, #264]
   1f968:	ldr	w0, [x2]
   1f96c:	umaddl	x0, w0, w1, x3
   1f970:	ldr	w0, [x0, #8]
   1f974:	str	w0, [x2]
   1f978:	cmn	w0, #0x1
   1f97c:	b.eq	214c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2af8>  // b.none
   1f980:	ldr	x1, [x29, #232]
   1f984:	ldr	w0, [x1, #2120]
   1f988:	add	w0, w0, #0x1
   1f98c:	str	w0, [x1, #2120]
   1f990:	cbnz	w21, 1fe40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1478>
   1f994:	mov	w1, #0x0                   	// #0
   1f998:	ldr	x2, [x29, #256]
   1f99c:	ldrb	w0, [x29, #319]
   1f9a0:	orr	w0, w1, w0
   1f9a4:	strb	w0, [x29, #319]
   1f9a8:	ldr	w2, [x2, #32]
   1f9ac:	cmn	w2, #0x1
   1f9b0:	b.eq	1fd94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13cc>  // b.none
   1f9b4:	ldr	x0, [x29, #256]
   1f9b8:	ldr	w0, [x0, #8]
   1f9bc:	ldr	x5, [x29, #200]
   1f9c0:	ldp	x2, x1, [x5, #64]
   1f9c4:	ldp	x27, x4, [x5, #48]
   1f9c8:	ldr	x3, [x5, #32]
   1f9cc:	orr	x27, x27, x2
   1f9d0:	orr	x4, x4, x1
   1f9d4:	ldp	x2, x1, [x29, #368]
   1f9d8:	bic	x2, x3, x2
   1f9dc:	bic	x27, x2, x27
   1f9e0:	ldr	x2, [x5, #40]
   1f9e4:	bic	x1, x2, x1
   1f9e8:	bic	x24, x1, x4
   1f9ec:	orr	x1, x27, x24
   1f9f0:	cbz	x1, 1fb94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11cc>
   1f9f4:	ldr	x1, [x29, #216]
   1f9f8:	mov	w21, #0x0                   	// #0
   1f9fc:	str	x1, [x29, #240]
   1fa00:	cmn	w0, #0x1
   1fa04:	ldr	x23, [x29, #152]
   1fa08:	b.eq	204c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b00>  // b.none
   1fa0c:	ldr	x0, [x29, #240]
   1fa10:	mov	w1, #0x18                  	// #24
   1fa14:	ldr	x3, [x29, #264]
   1fa18:	mov	w9, #0x24                  	// #36
   1fa1c:	ldr	x2, [x19, #8]
   1fa20:	ldr	x6, [x19, #32]
   1fa24:	ldr	w0, [x0]
   1fa28:	ldr	w4, [x29, #300]
   1fa2c:	str	w4, [x29, #280]
   1fa30:	ldr	w2, [x2, #12]
   1fa34:	umull	x0, w0, w1
   1fa38:	add	x28, x3, x0
   1fa3c:	ldr	w0, [x3, x0]
   1fa40:	ldr	w20, [x28, #4]
   1fa44:	ldr	x3, [x19, #64]
   1fa48:	str	w0, [x29, #272]
   1fa4c:	mov	w0, w4
   1fa50:	umaddl	x26, w20, w9, x6
   1fa54:	cbz	x3, 1fa68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10a0>
   1fa58:	ldr	w0, [x26, #28]
   1fa5c:	cmp	w0, #0x1
   1fa60:	mov	w0, w4
   1fa64:	b.eq	207e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1e20>  // b.none
   1fa68:	madd	w20, w20, w2, w0
   1fa6c:	ldr	x0, [x19, #56]
   1fa70:	mov	x22, x23
   1fa74:	mov	x25, x24
   1fa78:	mov	x23, x28
   1fa7c:	add	x20, x0, x20, lsl #4
   1fa80:	ldr	x0, [x28, #16]
   1fa84:	cbz	x0, 20470 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1aa8>
   1fa88:	ldr	w1, [x26, #12]
   1fa8c:	rbit	x0, x0
   1fa90:	ldr	x2, [x29, #272]
   1fa94:	clz	x0, x0
   1fa98:	ldr	w4, [x26]
   1fa9c:	bfxil	x22, x2, #0, #32
   1faa0:	add	w2, w4, w0
   1faa4:	cbnz	w1, 20118 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1750>
   1faa8:	ldr	x0, [x19, #48]
   1faac:	ldr	w1, [x0, x2, lsl #2]
   1fab0:	bfi	x22, x1, #32, #32
   1fab4:	mov	x0, x19
   1fab8:	mov	x1, x22
   1fabc:	bl	1ac88 <simpler::hbg::prg::Executor::task(simpler::hbg::prg::Ticket)>
   1fac0:	rbit	x2, x25
   1fac4:	rbit	x1, x27
   1fac8:	clz	x2, x2
   1facc:	cmp	x27, #0x0
   1fad0:	clz	x1, x1
   1fad4:	add	w2, w2, #0x40
   1fad8:	csel	w2, w2, w1, eq	// eq = none
   1fadc:	ldr	w6, [x20, #8]
   1fae0:	ldr	w1, [x23, #12]
   1fae4:	subs	x28, x27, #0x1
   1fae8:	ldr	x10, [x19]
   1faec:	mov	x3, x0
   1faf0:	add	w6, w6, w1
   1faf4:	ldr	w1, [x29, #280]
   1faf8:	ldr	x0, [x29, #288]
   1fafc:	sbfiz	x7, x21, #5, #32
   1fb00:	strb	wzr, [sp]
   1fb04:	sbc	x24, x25, xzr
   1fb08:	mov	w5, #0x1                   	// #1
   1fb0c:	add	x7, x0, x7
   1fb10:	mov	w4, w5
   1fb14:	mov	x0, x10
   1fb18:	bl	2a578 <SchedulerContext::prepare_block_for_dispatch(int, int, ChipTaskSlotState&, ResourceShape, bool, int, SchedulerContext::PublishHandle*, bool)>
   1fb1c:	and	x28, x27, x28
   1fb20:	ldr	w1, [x23, #12]
   1fb24:	and	x24, x25, x24
   1fb28:	ldr	w2, [x20, #12]
   1fb2c:	mov	x27, x28
   1fb30:	add	w1, w1, #0x1
   1fb34:	str	w1, [x23, #12]
   1fb38:	mov	x25, x24
   1fb3c:	add	w21, w21, w0
   1fb40:	cmp	w1, w2
   1fb44:	b.eq	201e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1818>  // b.none
   1fb48:	ldr	x0, [x23, #16]
   1fb4c:	orr	x28, x28, x24
   1fb50:	cbnz	x28, 1fa84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10bc>
   1fb54:	str	x22, [x29, #152]
   1fb58:	cbnz	x0, 1fb90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11c8>
   1fb5c:	ldr	x2, [x29, #240]
   1fb60:	mov	w1, #0x18                  	// #24
   1fb64:	ldr	x3, [x29, #264]
   1fb68:	ldr	w0, [x2]
   1fb6c:	umaddl	x0, w0, w1, x3
   1fb70:	ldr	w0, [x0, #8]
   1fb74:	str	w0, [x2]
   1fb78:	cmn	w0, #0x1
   1fb7c:	b.eq	214dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b14>  // b.none
   1fb80:	ldr	x1, [x29, #232]
   1fb84:	ldr	w0, [x1, #2120]
   1fb88:	add	w0, w0, #0x1
   1fb8c:	str	w0, [x1, #2120]
   1fb90:	cbnz	w21, 210a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26e0>
   1fb94:	ldrb	w0, [x29, #319]
   1fb98:	strb	w0, [x29, #319]
   1fb9c:	cbnz	w0, 1fbb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11e8>
   1fba0:	ldr	w0, [x29, #132]
   1fba4:	ldr	w1, [x29, #296]
   1fba8:	cmp	w0, w1
   1fbac:	b.eq	200a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x16e0>  // b.none
   1fbb0:	ldr	x0, [x19]
   1fbb4:	add	x1, x0, #0x5f, lsl #12
   1fbb8:	add	x1, x1, #0xdcc
   1fbbc:	ldarb	w1, [x1]
   1fbc0:	tst	w1, #0xff
   1fbc4:	b.eq	1eadc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x114>  // b.none
   1fbc8:	ldr	w0, [x29, #320]
   1fbcc:	ldp	x19, x20, [sp, #32]
   1fbd0:	ldp	x21, x22, [sp, #48]
   1fbd4:	ldp	x23, x24, [sp, #64]
   1fbd8:	ldp	x25, x26, [sp, #80]
   1fbdc:	ldp	x27, x28, [sp, #96]
   1fbe0:	ldp	x29, x30, [sp, #16]
   1fbe4:	add	sp, sp, #0xac0
   1fbe8:	ret
   1fbec:	dsb	st
   1fbf0:	ldr	x24, [x29, #344]
   1fbf4:	mov	x22, #0x0                   	// #0
   1fbf8:	ldr	x0, [x24, #16]
   1fbfc:	cbz	x0, 1fc08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1240>
   1fc00:	bl	bbe8 <get_sys_cnt_aicpu()>
   1fc04:	mov	x22, x0
   1fc08:	cmp	w21, #0x0
   1fc0c:	b.le	1fcb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12e8>
   1fc10:	ldr	x0, [x29, #360]
   1fc14:	sub	w21, w21, #0x1
   1fc18:	add	x20, x24, #0x20
   1fc1c:	ldr	w27, [x0]
   1fc20:	mov	w0, #0x20                  	// #32
   1fc24:	umaddl	x20, w21, w0, x20
   1fc28:	mov	x21, #0x3e0                 	// #992
   1fc2c:	lsl	w0, w27, #4
   1fc30:	add	x21, x21, w0, sxtw #4
   1fc34:	b	1fc50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1288>
   1fc38:	ldr	w1, [x24, #8]
   1fc3c:	ldr	x0, [x24], #32
   1fc40:	add	x0, x0, #0xa0
   1fc44:	bl	ace0 <reg_store_release(unsigned int volatile*, unsigned int)>
   1fc48:	cmp	x20, x24
   1fc4c:	b.eq	1fcb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x12e8>  // b.none
   1fc50:	ldr	x0, [x24, #16]
   1fc54:	cbz	x0, 1fc5c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1294>
   1fc58:	str	x22, [x0]
   1fc5c:	ldr	w25, [x24, #24]
   1fc60:	cmp	w25, #0xf
   1fc64:	b.hi	1fc38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1270>  // b.pmore
   1fc68:	bl	15e30 <get_platform_phase_base>
   1fc6c:	cmp	x0, #0x0
   1fc70:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   1fc74:	b.hi	1fc38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1270>  // b.pmore
   1fc78:	adds	x26, x0, x21
   1fc7c:	b.eq	1fc38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1270>  // b.none
   1fc80:	sbfiz	x25, x25, #4, #32
   1fc84:	bl	bbe8 <get_sys_cnt_aicpu()>
   1fc88:	ldr	x1, [x26, x25]
   1fc8c:	cmp	x0, x1
   1fc90:	b.cs	1fc38 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1270>  // b.hs, b.nlast
   1fc94:	ldr	w1, [x24, #8]
   1fc98:	str	x0, [x26, x25]
   1fc9c:	ldr	x0, [x24], #32
   1fca0:	add	x0, x0, #0xa0
   1fca4:	bl	ace0 <reg_store_release(unsigned int volatile*, unsigned int)>
   1fca8:	cmp	x20, x24
   1fcac:	b.ne	1fc50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1288>  // b.any
   1fcb0:	ldr	x2, [x29, #256]
   1fcb4:	mov	w1, #0x1                   	// #1
   1fcb8:	ldrb	w0, [x29, #319]
   1fcbc:	orr	w0, w1, w0
   1fcc0:	strb	w0, [x29, #319]
   1fcc4:	ldr	w2, [x2, #24]
   1fcc8:	cmn	w2, #0x1
   1fccc:	b.ne	1f7a4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xddc>  // b.any
   1fcd0:	ldr	w0, [x29, #300]
   1fcd4:	mov	w1, #0xc0                  	// #192
   1fcd8:	umaddl	x0, w0, w1, x19
   1fcdc:	add	x0, x0, #0x240
   1fce0:	ldr	w1, [x0]
   1fce4:	cmn	w1, #0x1
   1fce8:	b.eq	1fd58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1390>  // b.none
   1fcec:	ldaxr	w5, [x0]
   1fcf0:	stxr	w1, w2, [x0]
   1fcf4:	cbnz	w1, 1fcec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1324>
   1fcf8:	cmn	w5, #0x1
   1fcfc:	b.eq	1fd58 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1390>  // b.none
   1fd00:	mov	w0, w5
   1fd04:	mov	w4, #0x18                  	// #24
   1fd08:	ldr	x6, [x29, #264]
   1fd0c:	b	1fd14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x134c>
   1fd10:	mov	w0, w3
   1fd14:	umaddl	x1, w0, w4, x6
   1fd18:	ldr	w3, [x1, #8]
   1fd1c:	str	w2, [x1, #8]
   1fd20:	mov	w2, w0
   1fd24:	cmn	w3, #0x1
   1fd28:	b.ne	1fd10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1348>  // b.any
   1fd2c:	ldr	x1, [x29, #256]
   1fd30:	ldr	w1, [x1, #24]
   1fd34:	cmn	w1, #0x1
   1fd38:	ldr	x1, [x29, #256]
   1fd3c:	b.eq	216a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cd8>  // b.none
   1fd40:	ldr	w1, [x1, #28]
   1fd44:	ldr	x2, [x29, #264]
   1fd48:	umaddl	x4, w1, w4, x2
   1fd4c:	str	w0, [x4, #8]
   1fd50:	ldr	x0, [x29, #256]
   1fd54:	str	w5, [x0, #28]
   1fd58:	ldr	x1, [x29, #256]
   1fd5c:	ldr	w0, [x1]
   1fd60:	cmn	w0, #0x1
   1fd64:	b.ne	1f7ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xde4>  // b.any
   1fd68:	ldr	w1, [x1, #24]
   1fd6c:	cmn	w1, #0x1
   1fd70:	mov	w1, #0x0                   	// #0
   1fd74:	b.ne	1f7ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xde4>  // b.any
   1fd78:	ldr	x2, [x29, #256]
   1fd7c:	ldrb	w0, [x29, #319]
   1fd80:	orr	w0, w1, w0
   1fd84:	strb	w0, [x29, #319]
   1fd88:	ldr	w2, [x2, #32]
   1fd8c:	cmn	w2, #0x1
   1fd90:	b.ne	1f9b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfec>  // b.any
   1fd94:	ldr	w0, [x29, #300]
   1fd98:	mov	w1, #0xc0                  	// #192
   1fd9c:	umaddl	x0, w0, w1, x19
   1fda0:	add	x0, x0, #0x280
   1fda4:	ldr	w1, [x0]
   1fda8:	cmn	w1, #0x1
   1fdac:	b.eq	1fe1c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1454>  // b.none
   1fdb0:	ldaxr	w5, [x0]
   1fdb4:	stxr	w1, w2, [x0]
   1fdb8:	cbnz	w1, 1fdb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x13e8>
   1fdbc:	cmn	w5, #0x1
   1fdc0:	b.eq	1fe1c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1454>  // b.none
   1fdc4:	mov	w0, w5
   1fdc8:	mov	w4, #0x18                  	// #24
   1fdcc:	ldr	x6, [x29, #264]
   1fdd0:	b	1fdd8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1410>
   1fdd4:	mov	w0, w3
   1fdd8:	umaddl	x1, w0, w4, x6
   1fddc:	ldr	w3, [x1, #8]
   1fde0:	str	w2, [x1, #8]
   1fde4:	mov	w2, w0
   1fde8:	cmn	w3, #0x1
   1fdec:	b.ne	1fdd4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x140c>  // b.any
   1fdf0:	ldr	x1, [x29, #256]
   1fdf4:	ldr	w1, [x1, #32]
   1fdf8:	cmn	w1, #0x1
   1fdfc:	ldr	x1, [x29, #256]
   1fe00:	b.eq	216ac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ce4>  // b.none
   1fe04:	ldr	w1, [x1, #36]
   1fe08:	ldr	x2, [x29, #264]
   1fe0c:	umaddl	x4, w1, w4, x2
   1fe10:	str	w0, [x4, #8]
   1fe14:	ldr	x0, [x29, #256]
   1fe18:	str	w5, [x0, #36]
   1fe1c:	ldr	x1, [x29, #256]
   1fe20:	ldr	w0, [x1, #8]
   1fe24:	cmn	w0, #0x1
   1fe28:	b.ne	1f9bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xff4>  // b.any
   1fe2c:	ldr	w1, [x1, #32]
   1fe30:	cmn	w1, #0x1
   1fe34:	b.eq	1fb94 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11cc>  // b.none
   1fe38:	b	1f9bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xff4>
   1fe3c:	nop
   1fe40:	dsb	st
   1fe44:	ldr	x24, [x29, #344]
   1fe48:	mov	x22, #0x0                   	// #0
   1fe4c:	ldr	x0, [x24, #16]
   1fe50:	cbz	x0, 1fe5c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1494>
   1fe54:	bl	bbe8 <get_sys_cnt_aicpu()>
   1fe58:	mov	x22, x0
   1fe5c:	cmp	w21, #0x0
   1fe60:	b.le	1ff08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1540>
   1fe64:	ldr	x0, [x29, #360]
   1fe68:	sub	w21, w21, #0x1
   1fe6c:	add	x20, x24, #0x20
   1fe70:	ldr	w27, [x0]
   1fe74:	mov	w0, #0x20                  	// #32
   1fe78:	umaddl	x20, w21, w0, x20
   1fe7c:	mov	x21, #0x3e0                 	// #992
   1fe80:	lsl	w0, w27, #4
   1fe84:	add	x21, x21, w0, sxtw #4
   1fe88:	b	1fea8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14e0>
   1fe8c:	nop
   1fe90:	ldr	w1, [x24, #8]
   1fe94:	ldr	x0, [x24], #32
   1fe98:	add	x0, x0, #0xa0
   1fe9c:	bl	ace0 <reg_store_release(unsigned int volatile*, unsigned int)>
   1fea0:	cmp	x20, x24
   1fea4:	b.eq	1ff08 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1540>  // b.none
   1fea8:	ldr	x0, [x24, #16]
   1feac:	cbz	x0, 1feb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14ec>
   1feb0:	str	x22, [x0]
   1feb4:	ldr	w25, [x24, #24]
   1feb8:	cmp	w25, #0xf
   1febc:	b.hi	1fe90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14c8>  // b.pmore
   1fec0:	bl	15e30 <get_platform_phase_base>
   1fec4:	cmp	x0, #0x0
   1fec8:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   1fecc:	b.hi	1fe90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14c8>  // b.pmore
   1fed0:	adds	x26, x0, x21
   1fed4:	b.eq	1fe90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14c8>  // b.none
   1fed8:	sbfiz	x25, x25, #4, #32
   1fedc:	bl	bbe8 <get_sys_cnt_aicpu()>
   1fee0:	ldr	x1, [x26, x25]
   1fee4:	cmp	x0, x1
   1fee8:	b.cs	1fe90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14c8>  // b.hs, b.nlast
   1feec:	ldr	w1, [x24, #8]
   1fef0:	str	x0, [x26, x25]
   1fef4:	ldr	x0, [x24], #32
   1fef8:	add	x0, x0, #0xa0
   1fefc:	bl	ace0 <reg_store_release(unsigned int volatile*, unsigned int)>
   1ff00:	cmp	x20, x24
   1ff04:	b.ne	1fea8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x14e0>  // b.any
   1ff08:	mov	w1, #0x1                   	// #1
   1ff0c:	b	1f998 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfd0>
   1ff10:	dsb	st
   1ff14:	ldr	x24, [x29, #344]
   1ff18:	mov	x22, #0x0                   	// #0
   1ff1c:	ldr	x0, [x24, #16]
   1ff20:	cbz	x0, 1ff2c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1564>
   1ff24:	bl	bbe8 <get_sys_cnt_aicpu()>
   1ff28:	mov	x22, x0
   1ff2c:	cmp	w21, #0x0
   1ff30:	b.le	1ffd8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1610>
   1ff34:	ldr	x0, [x29, #360]
   1ff38:	sub	w21, w21, #0x1
   1ff3c:	add	x20, x24, #0x20
   1ff40:	ldr	w27, [x0]
   1ff44:	mov	w0, #0x20                  	// #32
   1ff48:	umaddl	x20, w21, w0, x20
   1ff4c:	mov	x21, #0x3e0                 	// #992
   1ff50:	lsl	w0, w27, #4
   1ff54:	add	x21, x21, w0, sxtw #4
   1ff58:	b	1ff78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x15b0>
   1ff5c:	nop
   1ff60:	ldr	w1, [x24, #8]
   1ff64:	ldr	x0, [x24], #32
   1ff68:	add	x0, x0, #0xa0
   1ff6c:	bl	ace0 <reg_store_release(unsigned int volatile*, unsigned int)>
   1ff70:	cmp	x24, x20
   1ff74:	b.eq	1ffd8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1610>  // b.none
   1ff78:	ldr	x0, [x24, #16]
   1ff7c:	cbz	x0, 1ff84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x15bc>
   1ff80:	str	x22, [x0]
   1ff84:	ldr	w25, [x24, #24]
   1ff88:	cmp	w25, #0xf
   1ff8c:	b.hi	1ff60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1598>  // b.pmore
   1ff90:	bl	15e30 <get_platform_phase_base>
   1ff94:	cmp	x0, #0x0
   1ff98:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   1ff9c:	b.hi	1ff60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1598>  // b.pmore
   1ffa0:	adds	x26, x0, x21
   1ffa4:	b.eq	1ff60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1598>  // b.none
   1ffa8:	sbfiz	x25, x25, #4, #32
   1ffac:	bl	bbe8 <get_sys_cnt_aicpu()>
   1ffb0:	ldr	x1, [x26, x25]
   1ffb4:	cmp	x0, x1
   1ffb8:	b.cs	1ff60 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1598>  // b.hs, b.nlast
   1ffbc:	ldr	w1, [x24, #8]
   1ffc0:	str	x0, [x26, x25]
   1ffc4:	ldr	x0, [x24], #32
   1ffc8:	add	x0, x0, #0xa0
   1ffcc:	bl	ace0 <reg_store_release(unsigned int volatile*, unsigned int)>
   1ffd0:	cmp	x24, x20
   1ffd4:	b.ne	1ff78 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x15b0>  // b.any
   1ffd8:	ldr	x2, [x29, #256]
   1ffdc:	mov	w1, #0x1                   	// #1
   1ffe0:	ldrb	w0, [x29, #319]
   1ffe4:	orr	w0, w1, w0
   1ffe8:	strb	w0, [x29, #319]
   1ffec:	ldr	w2, [x2, #32]
   1fff0:	cmn	w2, #0x1
   1fff4:	b.ne	1f5b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbec>  // b.any
   1fff8:	ldr	w0, [x29, #300]
   1fffc:	mov	w1, #0xc0                  	// #192
   20000:	umaddl	x0, w0, w1, x19
   20004:	add	x0, x0, #0x280
   20008:	ldr	w1, [x0]
   2000c:	cmn	w1, #0x1
   20010:	b.eq	20080 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x16b8>  // b.none
   20014:	ldaxr	w5, [x0]
   20018:	stxr	w1, w2, [x0]
   2001c:	cbnz	w1, 20014 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x164c>
   20020:	cmn	w5, #0x1
   20024:	b.eq	20080 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x16b8>  // b.none
   20028:	mov	w0, w5
   2002c:	mov	w4, #0x18                  	// #24
   20030:	ldr	x6, [x29, #264]
   20034:	b	2003c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1674>
   20038:	mov	w0, w3
   2003c:	umaddl	x1, w0, w4, x6
   20040:	ldr	w3, [x1, #8]
   20044:	str	w2, [x1, #8]
   20048:	mov	w2, w0
   2004c:	cmn	w3, #0x1
   20050:	b.ne	20038 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1670>  // b.any
   20054:	ldr	x1, [x29, #256]
   20058:	ldr	w1, [x1, #32]
   2005c:	cmn	w1, #0x1
   20060:	ldr	x1, [x29, #256]
   20064:	b.eq	21694 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ccc>  // b.none
   20068:	ldr	w1, [x1, #36]
   2006c:	ldr	x2, [x29, #264]
   20070:	umaddl	x4, w1, w4, x2
   20074:	str	w0, [x4, #8]
   20078:	ldr	x0, [x29, #256]
   2007c:	str	w5, [x0, #36]
   20080:	ldr	x1, [x29, #256]
   20084:	ldr	w0, [x1, #8]
   20088:	cmn	w0, #0x1
   2008c:	b.ne	1f5bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbf4>  // b.any
   20090:	ldr	w1, [x1, #32]
   20094:	cmn	w1, #0x1
   20098:	mov	w1, #0x0                   	// #0
   2009c:	b.eq	1f788 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xdc0>  // b.none
   200a0:	b	1f5bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbf4>
   200a4:	nop
   200a8:	ldr	x0, [x19, #8]
   200ac:	ldr	w1, [x19, #180]
   200b0:	ldr	w0, [x0, #12]
   200b4:	cmp	w1, w0
   200b8:	b.ls	1fbb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11e8>  // b.plast
   200bc:	ldr	x1, [x29, #200]
   200c0:	ldr	x0, [x1, #16]
   200c4:	ldr	x3, [x1, #32]
   200c8:	orr	x3, x0, x3
   200cc:	mov	x0, x1
   200d0:	ldr	x1, [x1, #24]
   200d4:	ldr	x2, [x0, #40]
   200d8:	orr	x2, x1, x2
   200dc:	ldp	x0, x1, [x0, #48]
   200e0:	bic	x0, x3, x0
   200e4:	bic	x1, x2, x1
   200e8:	orr	x0, x0, x1
   200ec:	cbnz	x0, 1fbb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11e8>
   200f0:	add	x0, x19, #0x140
   200f4:	ldar	w0, [x0]
   200f8:	cbnz	w0, 1fbb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11e8>
   200fc:	ldr	w3, [x29, #300]
   20100:	add	x2, x29, #0x148
   20104:	ldr	x1, [x29, #104]
   20108:	mov	x0, x19
   2010c:	bl	1ad38 <simpler::hbg::prg::Executor::prepare(Runtime&, GraphImageView const&, unsigned int)>
   20110:	ldr	x0, [x19]
   20114:	b	1fbb4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11ec>
   20118:	udiv	w2, w0, w1
   2011c:	ldp	w5, w6, [x26, #4]
   20120:	msub	w0, w2, w1, w0
   20124:	mul	w0, w0, w6
   20128:	madd	w0, w2, w5, w0
   2012c:	add	w1, w0, w4
   20130:	b	1fab0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10e8>
   20134:	nop
   20138:	udiv	w2, w0, w1
   2013c:	ldp	w5, w6, [x26, #4]
   20140:	msub	w0, w2, w1, w0
   20144:	mul	w0, w0, w6
   20148:	madd	w0, w2, w5, w0
   2014c:	add	w1, w0, w4
   20150:	b	1f4b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xae8>
   20154:	nop
   20158:	udiv	w2, w0, w1
   2015c:	ldp	w5, w6, [x26, #4]
   20160:	msub	w0, w2, w1, w0
   20164:	mul	w0, w0, w6
   20168:	madd	w0, w2, w5, w0
   2016c:	add	w1, w0, w4
   20170:	b	1f6a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xcd8>
   20174:	nop
   20178:	udiv	w2, w0, w1
   2017c:	ldp	w5, w6, [x26, #4]
   20180:	msub	w0, w2, w1, w0
   20184:	mul	w0, w0, w6
   20188:	madd	w0, w2, w5, w0
   2018c:	add	w1, w0, w4
   20190:	b	1f8b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xee8>
   20194:	nop
   20198:	ldr	x1, [x23, #16]
   2019c:	str	wzr, [x23, #12]
   201a0:	sub	x0, x1, #0x1
   201a4:	and	x0, x0, x1
   201a8:	str	x0, [x23, #16]
   201ac:	b	1f94c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xf84>
   201b0:	ldr	x1, [x23, #16]
   201b4:	str	wzr, [x23, #12]
   201b8:	sub	x0, x1, #0x1
   201bc:	and	x0, x0, x1
   201c0:	str	x0, [x23, #16]
   201c4:	b	1f54c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xb84>
   201c8:	ldr	x1, [x23, #16]
   201cc:	str	wzr, [x23, #12]
   201d0:	sub	x0, x1, #0x1
   201d4:	and	x0, x0, x1
   201d8:	str	x0, [x23, #16]
   201dc:	b	1f73c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xd74>
   201e0:	ldr	x1, [x23, #16]
   201e4:	str	wzr, [x23, #12]
   201e8:	sub	x0, x1, #0x1
   201ec:	and	x0, x0, x1
   201f0:	str	x0, [x23, #16]
   201f4:	b	1fb4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1184>
   201f8:	udiv	w2, w1, w0
   201fc:	msub	w0, w2, w0, w1
   20200:	ldr	w1, [x19, #8]
   20204:	mul	w0, w0, w1
   20208:	ldr	w1, [x19, #4]
   2020c:	madd	w0, w2, w1, w0
   20210:	add	w0, w0, w3
   20214:	b	1ef7c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x5b4>
   20218:	cbnz	w9, 206a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cd8>
   2021c:	cbz	w8, 20310 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1948>
   20220:	ldr	x2, [x29, #120]
   20224:	mov	x20, #0x0                   	// #0
   20228:	mov	x21, #0x0                   	// #0
   2022c:	mov	x15, #0x1                   	// #1
   20230:	ldr	x17, [x2, #4736]
   20234:	ldr	x16, [x2, #4744]
   20238:	rbit	x2, x1
   2023c:	rbit	x3, x0
   20240:	clz	x2, x2
   20244:	cmp	x0, #0x0
   20248:	clz	x3, x3
   2024c:	add	w2, w2, #0x40
   20250:	csel	w2, w2, w3, eq	// eq = none
   20254:	subs	x3, x0, #0x1
   20258:	sub	w6, w2, #0x40
   2025c:	sbc	x5, x1, xzr
   20260:	cmp	w6, #0x0
   20264:	lsl	x2, x15, x2
   20268:	lsl	x4, x15, x6
   2026c:	csel	x4, x4, xzr, ge	// ge = tcont
   20270:	fmov	d0, x4
   20274:	csel	x2, xzr, x2, ge	// ge = tcont
   20278:	and	x3, x0, x3
   2027c:	and	x5, x1, x5
   20280:	cnt	v1.8b, v0.8b
   20284:	fmov	d0, x2
   20288:	and	x6, x2, x17
   2028c:	and	x7, x4, x16
   20290:	mov	x0, x3
   20294:	cnt	v0.8b, v0.8b
   20298:	mov	x1, x5
   2029c:	orr	x6, x6, x7
   202a0:	cbnz	x6, 20300 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1938>
   202a4:	ldp	x6, x7, [x27, #48]
   202a8:	addv	b2, v0.8b
   202ac:	addv	b3, v1.8b
   202b0:	and	x7, x7, x4
   202b4:	fmov	d0, x7
   202b8:	and	x6, x6, x2
   202bc:	cnt	v1.8b, v0.8b
   202c0:	fmov	d0, x6
   202c4:	umov	w7, v2.b[0]
   202c8:	cnt	v0.8b, v0.8b
   202cc:	umov	w6, v3.b[0]
   202d0:	addv	b1, v1.8b
   202d4:	addv	b0, v0.8b
   202d8:	and	x6, x6, #0xff
   202dc:	add	w7, w6, w7, uxtb
   202e0:	umov	w11, v1.b[0]
   202e4:	umov	w6, v0.b[0]
   202e8:	and	x11, x11, #0xff
   202ec:	add	w6, w11, w6, uxtb
   202f0:	cmp	w7, w6
   202f4:	b.ne	20300 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1938>  // b.any
   202f8:	orr	x20, x20, x2
   202fc:	orr	x21, x21, x4
   20300:	orr	x3, x3, x5
   20304:	cbnz	x3, 20238 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1870>
   20308:	b	1f0ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x724>
   2030c:	nop
   20310:	subs	x2, x0, #0x1
   20314:	and	x0, x0, x2
   20318:	sbc	x2, x1, xzr
   2031c:	and	x1, x1, x2
   20320:	orr	x2, x0, x1
   20324:	cbnz	x2, 20310 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1948>
   20328:	ldr	x0, [x23, #16]
   2032c:	cbz	x0, 1f308 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x940>
   20330:	b	1f378 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9b0>
   20334:	nop
   20338:	mov	x28, x23
   2033c:	ldr	x27, [x29, #224]
   20340:	b	1f308 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x940>
   20344:	nop
   20348:	ldrb	w6, [x19, #33]
   2034c:	mov	w7, w1
   20350:	mov	w1, w7
   20354:	cbnz	w6, 1ef3c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x574>
   20358:	ldr	w1, [x29, #280]
   2035c:	umaddl	x3, w1, w3, x5
   20360:	ldr	w1, [x3, #20]
   20364:	add	w3, w7, w4
   20368:	cmp	w7, w1
   2036c:	sub	w3, w3, w1
   20370:	sub	w1, w7, w1
   20374:	csel	w1, w1, w3, cs	// cs = hs, nlast
   20378:	b	1ef3c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x574>
   2037c:	nop
   20380:	ldr	x2, [x29, #240]
   20384:	mov	w1, #0x18                  	// #24
   20388:	ldr	x3, [x29, #264]
   2038c:	mov	x23, x22
   20390:	mov	x27, x25
   20394:	ldr	w0, [x2]
   20398:	umaddl	x0, w0, w1, x3
   2039c:	ldr	w0, [x0, #8]
   203a0:	str	w0, [x2]
   203a4:	cmn	w0, #0x1
   203a8:	b.ne	203b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x19e8>  // b.any
   203ac:	str	w0, [x2, #4]
   203b0:	ldr	x1, [x29, #232]
   203b4:	ldr	w0, [x1, #2120]
   203b8:	add	w0, w0, #0x1
   203bc:	str	w0, [x1, #2120]
   203c0:	ldr	x0, [x29, #256]
   203c4:	ldr	x1, [x29, #256]
   203c8:	str	x1, [x29, #240]
   203cc:	ldr	w0, [x0]
   203d0:	cmn	w0, #0x1
   203d4:	b.ne	1f814 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe4c>  // b.any
   203d8:	ldr	w0, [x1, #24]
   203dc:	cmn	w0, #0x1
   203e0:	b.eq	21470 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2aa8>  // b.none
   203e4:	ldr	x1, [x29, #184]
   203e8:	str	x1, [x29, #240]
   203ec:	ldr	w0, [x1]
   203f0:	b	1f814 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xe4c>
   203f4:	nop
   203f8:	ldr	x2, [x29, #240]
   203fc:	mov	w1, #0x18                  	// #24
   20400:	ldr	x3, [x29, #264]
   20404:	mov	x23, x22
   20408:	mov	x24, x25
   2040c:	ldr	w0, [x2]
   20410:	umaddl	x0, w0, w1, x3
   20414:	ldr	w0, [x0, #8]
   20418:	str	w0, [x2]
   2041c:	cmn	w0, #0x1
   20420:	b.ne	20428 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1a60>  // b.any
   20424:	str	w0, [x2, #4]
   20428:	ldr	x1, [x29, #232]
   2042c:	ldr	w0, [x1, #2120]
   20430:	add	w0, w0, #0x1
   20434:	str	w0, [x1, #2120]
   20438:	ldr	x0, [x29, #256]
   2043c:	ldr	x1, [x29, #216]
   20440:	str	x1, [x29, #240]
   20444:	ldr	w0, [x0, #8]
   20448:	cmn	w0, #0x1
   2044c:	b.ne	1f5fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc34>  // b.any
   20450:	ldr	x0, [x29, #256]
   20454:	ldr	w0, [x0, #32]
   20458:	cmn	w0, #0x1
   2045c:	b.eq	2147c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2ab4>  // b.none
   20460:	ldr	x0, [x29, #192]
   20464:	str	x0, [x29, #240]
   20468:	b	1f5fc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc34>
   2046c:	nop
   20470:	ldr	x2, [x29, #240]
   20474:	mov	w1, #0x18                  	// #24
   20478:	ldr	x3, [x29, #264]
   2047c:	mov	x23, x22
   20480:	mov	x24, x25
   20484:	ldr	w0, [x2]
   20488:	umaddl	x0, w0, w1, x3
   2048c:	ldr	w0, [x0, #8]
   20490:	str	w0, [x2]
   20494:	cmn	w0, #0x1
   20498:	b.ne	204a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ad8>  // b.any
   2049c:	str	w0, [x2, #4]
   204a0:	ldr	x1, [x29, #232]
   204a4:	ldr	w0, [x1, #2120]
   204a8:	add	w0, w0, #0x1
   204ac:	str	w0, [x1, #2120]
   204b0:	ldr	x0, [x29, #256]
   204b4:	ldr	x1, [x29, #216]
   204b8:	str	x1, [x29, #240]
   204bc:	ldr	w0, [x0, #8]
   204c0:	cmn	w0, #0x1
   204c4:	b.ne	1fa0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1044>  // b.any
   204c8:	ldr	x0, [x29, #256]
   204cc:	ldr	w0, [x0, #32]
   204d0:	cmn	w0, #0x1
   204d4:	b.eq	2145c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a94>  // b.none
   204d8:	ldr	x0, [x29, #192]
   204dc:	str	x0, [x29, #240]
   204e0:	b	1fa0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1044>
   204e4:	nop
   204e8:	ldr	x2, [x29, #240]
   204ec:	mov	w1, #0x18                  	// #24
   204f0:	ldr	x3, [x29, #264]
   204f4:	mov	x23, x22
   204f8:	mov	x27, x25
   204fc:	ldr	w0, [x2]
   20500:	umaddl	x0, w0, w1, x3
   20504:	ldr	w0, [x0, #8]
   20508:	str	w0, [x2]
   2050c:	cmn	w0, #0x1
   20510:	b.ne	20518 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1b50>  // b.any
   20514:	str	w0, [x2, #4]
   20518:	ldr	x1, [x29, #232]
   2051c:	ldr	w0, [x1, #2120]
   20520:	add	w0, w0, #0x1
   20524:	str	w0, [x1, #2120]
   20528:	ldr	x0, [x29, #256]
   2052c:	ldr	x1, [x29, #256]
   20530:	str	x1, [x29, #240]
   20534:	ldr	w0, [x0]
   20538:	cmn	w0, #0x1
   2053c:	b.ne	1f414 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa4c>  // b.any
   20540:	ldr	w0, [x1, #24]
   20544:	cmn	w0, #0x1
   20548:	b.eq	21464 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a9c>  // b.none
   2054c:	ldr	x1, [x29, #184]
   20550:	str	x1, [x29, #240]
   20554:	ldr	w0, [x1]
   20558:	b	1f414 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xa4c>
   2055c:	nop
   20560:	cbnz	w9, 20890 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ec8>
   20564:	cbnz	w8, 20f40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2578>
   20568:	mov	x1, x20
   2056c:	mov	x2, x21
   20570:	subs	x3, x1, #0x1
   20574:	and	x1, x1, x3
   20578:	sbc	x3, x2, xzr
   2057c:	and	x2, x2, x3
   20580:	orr	x3, x1, x2
   20584:	cbnz	x3, 20570 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ba8>
   20588:	b	1f1cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x804>
   2058c:	nop
   20590:	cbnz	w8, 20c18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2250>
   20594:	mov	x20, #0x0                   	// #0
   20598:	mov	x21, #0x0                   	// #0
   2059c:	mov	x15, #0x1                   	// #1
   205a0:	rbit	x2, x1
   205a4:	rbit	x3, x0
   205a8:	clz	x2, x2
   205ac:	cmp	x0, #0x0
   205b0:	clz	x3, x3
   205b4:	add	w2, w2, #0x40
   205b8:	csel	w2, w2, w3, eq	// eq = none
   205bc:	subs	x4, x0, #0x1
   205c0:	sub	w6, w2, #0x3e
   205c4:	sbc	x5, x1, xzr
   205c8:	add	w3, w2, #0x2
   205cc:	cmp	w6, #0x0
   205d0:	lsl	x11, x15, x6
   205d4:	csel	x11, x11, xzr, ge	// ge = tcont
   205d8:	fmov	d0, x11
   205dc:	and	x4, x0, x4
   205e0:	and	x5, x1, x5
   205e4:	lsl	x3, x15, x3
   205e8:	csel	x3, xzr, x3, ge	// ge = tcont
   205ec:	cnt	v1.8b, v0.8b
   205f0:	mov	x0, x4
   205f4:	mov	x1, x5
   205f8:	orr	x6, x3, x11
   205fc:	cbz	x6, 20690 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cc8>
   20600:	ldp	x6, x7, [x27, #64]
   20604:	fmov	d0, x3
   20608:	addv	b1, v1.8b
   2060c:	and	x6, x6, x3
   20610:	and	x7, x7, x11
   20614:	cnt	v0.8b, v0.8b
   20618:	orr	x6, x6, x7
   2061c:	cbnz	x6, 20690 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cc8>
   20620:	ldp	x6, x7, [x27, #48]
   20624:	addv	b2, v0.8b
   20628:	and	x11, x7, x11
   2062c:	fmov	d0, x11
   20630:	and	x6, x6, x3
   20634:	umov	w3, v1.b[0]
   20638:	cnt	v1.8b, v0.8b
   2063c:	fmov	d0, x6
   20640:	umov	w6, v2.b[0]
   20644:	cnt	v0.8b, v0.8b
   20648:	and	x3, x3, #0xff
   2064c:	addv	b1, v1.8b
   20650:	add	w3, w3, w6, uxtb
   20654:	addv	b0, v0.8b
   20658:	umov	w7, v1.b[0]
   2065c:	umov	w6, v0.b[0]
   20660:	and	x7, x7, #0xff
   20664:	add	w6, w7, w6, uxtb
   20668:	cmp	w3, w6
   2066c:	b.ne	20690 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1cc8>  // b.any
   20670:	sub	w6, w2, #0x40
   20674:	lsl	x2, x15, x2
   20678:	cmp	w6, #0x0
   2067c:	lsl	x3, x15, x6
   20680:	csel	x2, xzr, x2, ge	// ge = tcont
   20684:	csel	x3, x3, xzr, ge	// ge = tcont
   20688:	orr	x20, x20, x2
   2068c:	orr	x21, x21, x3
   20690:	orr	x4, x4, x5
   20694:	cbnz	x4, 205a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1bd8>
   20698:	b	1f0ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x724>
   2069c:	nop
   206a0:	cbnz	w8, 20b10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2148>
   206a4:	mov	x20, #0x0                   	// #0
   206a8:	mov	x21, #0x0                   	// #0
   206ac:	mov	x15, #0x1                   	// #1
   206b0:	rbit	x2, x1
   206b4:	rbit	x3, x0
   206b8:	clz	x2, x2
   206bc:	cmp	x0, #0x0
   206c0:	clz	x3, x3
   206c4:	add	w2, w2, #0x40
   206c8:	csel	w2, w2, w3, eq	// eq = none
   206cc:	subs	x4, x0, #0x1
   206d0:	sub	w6, w2, #0x3f
   206d4:	sbc	x5, x1, xzr
   206d8:	add	w3, w2, #0x1
   206dc:	cmp	w6, #0x0
   206e0:	lsl	x11, x15, x6
   206e4:	csel	x11, x11, xzr, ge	// ge = tcont
   206e8:	fmov	d0, x11
   206ec:	and	x4, x0, x4
   206f0:	and	x5, x1, x5
   206f4:	lsl	x3, x15, x3
   206f8:	csel	x3, xzr, x3, ge	// ge = tcont
   206fc:	cnt	v1.8b, v0.8b
   20700:	mov	x0, x4
   20704:	mov	x1, x5
   20708:	orr	x6, x3, x11
   2070c:	cbz	x6, 207a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1dd8>
   20710:	ldp	x6, x7, [x27, #64]
   20714:	fmov	d0, x3
   20718:	addv	b1, v1.8b
   2071c:	and	x6, x6, x3
   20720:	and	x7, x7, x11
   20724:	cnt	v0.8b, v0.8b
   20728:	orr	x6, x6, x7
   2072c:	cbnz	x6, 207a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1dd8>
   20730:	ldp	x6, x7, [x27, #48]
   20734:	addv	b2, v0.8b
   20738:	and	x11, x7, x11
   2073c:	fmov	d0, x11
   20740:	and	x6, x6, x3
   20744:	umov	w3, v1.b[0]
   20748:	cnt	v1.8b, v0.8b
   2074c:	fmov	d0, x6
   20750:	umov	w6, v2.b[0]
   20754:	cnt	v0.8b, v0.8b
   20758:	and	x3, x3, #0xff
   2075c:	addv	b1, v1.8b
   20760:	add	w3, w3, w6, uxtb
   20764:	addv	b0, v0.8b
   20768:	umov	w7, v1.b[0]
   2076c:	umov	w6, v0.b[0]
   20770:	and	x7, x7, #0xff
   20774:	add	w6, w7, w6, uxtb
   20778:	cmp	w3, w6
   2077c:	b.ne	207a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1dd8>  // b.any
   20780:	sub	w6, w2, #0x40
   20784:	lsl	x2, x15, x2
   20788:	cmp	w6, #0x0
   2078c:	lsl	x3, x15, x6
   20790:	csel	x2, xzr, x2, ge	// ge = tcont
   20794:	csel	x3, x3, xzr, ge	// ge = tcont
   20798:	orr	x20, x20, x2
   2079c:	orr	x21, x21, x3
   207a0:	orr	x4, x4, x5
   207a4:	cbnz	x4, 206b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ce8>
   207a8:	b	1f0ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x724>
   207ac:	nop
   207b0:	ldrb	w6, [x26, #33]
   207b4:	mov	w4, w4
   207b8:	mov	w0, w4
   207bc:	cbnz	w6, 1f468 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xaa0>
   207c0:	ldr	w0, [x29, #272]
   207c4:	umaddl	x1, w0, w1, x3
   207c8:	ldr	w0, [x1, #20]
   207cc:	add	w1, w4, w2
   207d0:	cmp	w4, w0
   207d4:	sub	w1, w1, w0
   207d8:	sub	w0, w4, w0
   207dc:	csel	w0, w0, w1, cs	// cs = hs, nlast
   207e0:	b	1f468 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xaa0>
   207e4:	nop
   207e8:	ldrb	w6, [x26, #33]
   207ec:	mov	w4, w4
   207f0:	mov	w0, w4
   207f4:	cbnz	w6, 1fa68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10a0>
   207f8:	ldr	w0, [x29, #272]
   207fc:	umaddl	x1, w0, w1, x3
   20800:	ldr	w0, [x1, #20]
   20804:	add	w1, w4, w2
   20808:	cmp	w4, w0
   2080c:	sub	w1, w1, w0
   20810:	sub	w0, w4, w0
   20814:	csel	w0, w0, w1, cs	// cs = hs, nlast
   20818:	b	1fa68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x10a0>
   2081c:	nop
   20820:	ldrb	w6, [x26, #33]
   20824:	mov	w4, w4
   20828:	mov	w0, w4
   2082c:	cbnz	w6, 1f868 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xea0>
   20830:	ldr	w0, [x29, #272]
   20834:	umaddl	x1, w0, w1, x3
   20838:	ldr	w0, [x1, #20]
   2083c:	add	w1, w4, w2
   20840:	cmp	w4, w0
   20844:	sub	w1, w1, w0
   20848:	sub	w0, w4, w0
   2084c:	csel	w0, w0, w1, cs	// cs = hs, nlast
   20850:	b	1f868 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xea0>
   20854:	nop
   20858:	ldrb	w6, [x26, #33]
   2085c:	mov	w4, w4
   20860:	mov	w0, w4
   20864:	cbnz	w6, 1f658 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc90>
   20868:	ldr	w0, [x29, #272]
   2086c:	umaddl	x1, w0, w1, x3
   20870:	ldr	w0, [x1, #20]
   20874:	add	w1, w4, w2
   20878:	cmp	w4, w0
   2087c:	sub	w1, w1, w0
   20880:	sub	w0, w4, w0
   20884:	csel	w0, w0, w1, cs	// cs = hs, nlast
   20888:	b	1f658 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xc90>
   2088c:	nop
   20890:	cbnz	w8, 20e98 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24d0>
   20894:	mov	x6, x20
   20898:	mov	x14, x21
   2089c:	mov	x7, #0x1                   	// #1
   208a0:	rbit	x2, x14
   208a4:	rbit	x1, x6
   208a8:	clz	x2, x2
   208ac:	cmp	x6, #0x0
   208b0:	clz	x1, x1
   208b4:	add	w2, w2, #0x40
   208b8:	csel	w2, w2, w1, eq	// eq = none
   208bc:	subs	x3, x6, #0x1
   208c0:	sub	w9, w2, #0x3f
   208c4:	add	w1, w2, #0x1
   208c8:	sbc	x5, x14, xzr
   208cc:	cmp	w9, #0x0
   208d0:	sub	w8, w2, #0x40
   208d4:	lsl	x4, x7, x9
   208d8:	lsl	x1, x7, x1
   208dc:	csel	x4, x4, xzr, ge	// ge = tcont
   208e0:	csel	x1, xzr, x1, ge	// ge = tcont
   208e4:	and	x3, x6, x3
   208e8:	cmp	w8, #0x0
   208ec:	and	x5, x14, x5
   208f0:	and	x1, x1, x12
   208f4:	and	x4, x4, x13
   208f8:	lsl	x10, x7, x8
   208fc:	mov	x6, x3
   20900:	lsl	x2, x7, x2
   20904:	csel	x10, x10, xzr, ge	// ge = tcont
   20908:	csel	x2, xzr, x2, ge	// ge = tcont
   2090c:	mov	x14, x5
   20910:	orr	x1, x1, x4
   20914:	cbz	x1, 20920 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f58>
   20918:	bic	x20, x20, x2
   2091c:	bic	x21, x21, x10
   20920:	orr	x3, x3, x5
   20924:	cbnz	x3, 208a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1ed8>
   20928:	orr	x1, x20, x21
   2092c:	cbnz	x1, 1f1cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x804>
   20930:	b	1f304 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x93c>
   20934:	nop
   20938:	cbnz	w8, 20d20 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2358>
   2093c:	mov	x6, x20
   20940:	mov	x14, x21
   20944:	mov	x7, #0x1                   	// #1
   20948:	rbit	x2, x14
   2094c:	rbit	x1, x6
   20950:	clz	x2, x2
   20954:	cmp	x6, #0x0
   20958:	clz	x1, x1
   2095c:	add	w2, w2, #0x40
   20960:	csel	w2, w2, w1, eq	// eq = none
   20964:	subs	x3, x6, #0x1
   20968:	sub	w9, w2, #0x3e
   2096c:	add	w1, w2, #0x2
   20970:	sbc	x5, x14, xzr
   20974:	cmp	w9, #0x0
   20978:	sub	w8, w2, #0x40
   2097c:	lsl	x4, x7, x9
   20980:	lsl	x1, x7, x1
   20984:	csel	x4, x4, xzr, ge	// ge = tcont
   20988:	csel	x1, xzr, x1, ge	// ge = tcont
   2098c:	and	x3, x6, x3
   20990:	cmp	w8, #0x0
   20994:	and	x5, x14, x5
   20998:	and	x1, x1, x12
   2099c:	and	x4, x4, x13
   209a0:	lsl	x10, x7, x8
   209a4:	mov	x6, x3
   209a8:	lsl	x2, x7, x2
   209ac:	csel	x10, x10, xzr, ge	// ge = tcont
   209b0:	csel	x2, xzr, x2, ge	// ge = tcont
   209b4:	mov	x14, x5
   209b8:	orr	x1, x1, x4
   209bc:	cbz	x1, 209c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2000>
   209c0:	bic	x20, x20, x2
   209c4:	bic	x21, x21, x10
   209c8:	orr	x3, x3, x5
   209cc:	cbnz	x3, 20948 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1f80>
   209d0:	orr	x1, x20, x21
   209d4:	cbnz	x1, 1f1cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x804>
   209d8:	b	1f304 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x93c>
   209dc:	nop
   209e0:	ldp	x30, x18, [x27, #64]
   209e4:	mov	x20, #0x0                   	// #0
   209e8:	mov	x21, #0x0                   	// #0
   209ec:	mov	x14, #0x1                   	// #1
   209f0:	rbit	x2, x1
   209f4:	rbit	x3, x0
   209f8:	clz	x2, x2
   209fc:	cmp	x0, #0x0
   20a00:	clz	x3, x3
   20a04:	add	w2, w2, #0x40
   20a08:	csel	w2, w2, w3, eq	// eq = none
   20a0c:	subs	x11, x0, #0x1
   20a10:	sub	w3, w2, #0x40
   20a14:	sbc	x5, x1, xzr
   20a18:	sub	w15, w2, #0x3e
   20a1c:	cmp	w3, #0x0
   20a20:	lsl	x6, x14, x3
   20a24:	add	w3, w2, #0x2
   20a28:	sub	w16, w2, #0x3f
   20a2c:	csel	x6, x6, xzr, ge	// ge = tcont
   20a30:	lsl	x7, x14, x2
   20a34:	csel	x7, xzr, x7, ge	// ge = tcont
   20a38:	cmp	w15, #0x0
   20a3c:	lsl	x4, x14, x15
   20a40:	lsl	x3, x14, x3
   20a44:	csel	x4, x4, xzr, ge	// ge = tcont
   20a48:	csel	x3, xzr, x3, ge	// ge = tcont
   20a4c:	cmp	w16, #0x0
   20a50:	add	w2, w2, #0x1
   20a54:	lsl	x15, x14, x16
   20a58:	csel	x15, x15, xzr, ge	// ge = tcont
   20a5c:	and	x11, x0, x11
   20a60:	orr	x4, x4, x15
   20a64:	lsl	x2, x14, x2
   20a68:	orr	x4, x4, x6
   20a6c:	csel	x2, xzr, x2, ge	// ge = tcont
   20a70:	fmov	d0, x4
   20a74:	orr	x2, x3, x2
   20a78:	orr	x2, x2, x7
   20a7c:	and	x3, x1, x5
   20a80:	cnt	v1.8b, v0.8b
   20a84:	fmov	d0, x2
   20a88:	and	x5, x30, x2
   20a8c:	and	x15, x18, x4
   20a90:	cnt	v0.8b, v0.8b
   20a94:	mov	x0, x11
   20a98:	mov	x1, x3
   20a9c:	orr	x5, x5, x15
   20aa0:	cbnz	x5, 20b00 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2138>
   20aa4:	ldp	x5, x15, [x27, #48]
   20aa8:	addv	b2, v0.8b
   20aac:	addv	b3, v1.8b
   20ab0:	and	x4, x15, x4
   20ab4:	fmov	d0, x4
   20ab8:	and	x2, x5, x2
   20abc:	cnt	v1.8b, v0.8b
   20ac0:	fmov	d0, x2
   20ac4:	umov	w2, v2.b[0]
   20ac8:	cnt	v0.8b, v0.8b
   20acc:	umov	w4, v3.b[0]
   20ad0:	addv	b1, v1.8b
   20ad4:	addv	b0, v0.8b
   20ad8:	and	x4, x4, #0xff
   20adc:	add	w2, w4, w2, uxtb
   20ae0:	umov	w5, v1.b[0]
   20ae4:	umov	w4, v0.b[0]
   20ae8:	and	x5, x5, #0xff
   20aec:	add	w4, w5, w4, uxtb
   20af0:	cmp	w4, w2
   20af4:	b.ne	20b00 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2138>  // b.any
   20af8:	orr	x20, x20, x7
   20afc:	orr	x21, x21, x6
   20b00:	orr	x11, x11, x3
   20b04:	cbnz	x11, 209f0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2028>
   20b08:	b	1f0ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x724>
   20b0c:	nop
   20b10:	ldp	x30, x18, [x27, #64]
   20b14:	mov	x20, #0x0                   	// #0
   20b18:	mov	x21, #0x0                   	// #0
   20b1c:	mov	x16, #0x1                   	// #1
   20b20:	rbit	x2, x1
   20b24:	rbit	x3, x0
   20b28:	clz	x2, x2
   20b2c:	cmp	x0, #0x0
   20b30:	clz	x3, x3
   20b34:	add	w2, w2, #0x40
   20b38:	csel	w2, w2, w3, eq	// eq = none
   20b3c:	subs	x7, x0, #0x1
   20b40:	sub	w3, w2, #0x40
   20b44:	sbc	x4, x1, xzr
   20b48:	sub	w11, w2, #0x3f
   20b4c:	cmp	w3, #0x0
   20b50:	lsl	x5, x16, x3
   20b54:	csel	x5, x5, xzr, ge	// ge = tcont
   20b58:	lsl	x6, x16, x2
   20b5c:	csel	x6, xzr, x6, ge	// ge = tcont
   20b60:	cmp	w11, #0x0
   20b64:	lsl	x3, x16, x11
   20b68:	add	w2, w2, #0x1
   20b6c:	csel	x3, x3, xzr, ge	// ge = tcont
   20b70:	orr	x3, x3, x5
   20b74:	fmov	d0, x3
   20b78:	lsl	x2, x16, x2
   20b7c:	csel	x2, xzr, x2, ge	// ge = tcont
   20b80:	orr	x2, x2, x6
   20b84:	cnt	v1.8b, v0.8b
   20b88:	fmov	d0, x2
   20b8c:	and	x11, x1, x4
   20b90:	and	x7, x0, x7
   20b94:	and	x4, x30, x2
   20b98:	and	x14, x18, x3
   20b9c:	cnt	v0.8b, v0.8b
   20ba0:	mov	x0, x7
   20ba4:	mov	x1, x11
   20ba8:	orr	x4, x4, x14
   20bac:	cbnz	x4, 20c0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2244>
   20bb0:	ldp	x4, x14, [x27, #48]
   20bb4:	addv	b2, v0.8b
   20bb8:	addv	b3, v1.8b
   20bbc:	and	x3, x14, x3
   20bc0:	fmov	d0, x3
   20bc4:	and	x2, x4, x2
   20bc8:	cnt	v1.8b, v0.8b
   20bcc:	fmov	d0, x2
   20bd0:	umov	w3, v2.b[0]
   20bd4:	cnt	v0.8b, v0.8b
   20bd8:	umov	w2, v3.b[0]
   20bdc:	addv	b1, v1.8b
   20be0:	addv	b0, v0.8b
   20be4:	and	x2, x2, #0xff
   20be8:	add	w3, w2, w3, uxtb
   20bec:	umov	w4, v1.b[0]
   20bf0:	umov	w2, v0.b[0]
   20bf4:	and	x4, x4, #0xff
   20bf8:	add	w2, w4, w2, uxtb
   20bfc:	cmp	w3, w2
   20c00:	b.ne	20c0c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2244>  // b.any
   20c04:	orr	x20, x20, x6
   20c08:	orr	x21, x21, x5
   20c0c:	orr	x2, x7, x11
   20c10:	cbnz	x2, 20b20 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2158>
   20c14:	b	1f0ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x724>
   20c18:	ldp	x30, x18, [x27, #64]
   20c1c:	mov	x20, #0x0                   	// #0
   20c20:	mov	x21, #0x0                   	// #0
   20c24:	mov	x16, #0x1                   	// #1
   20c28:	rbit	x2, x1
   20c2c:	rbit	x3, x0
   20c30:	clz	x2, x2
   20c34:	cmp	x0, #0x0
   20c38:	clz	x3, x3
   20c3c:	add	w2, w2, #0x40
   20c40:	csel	w2, w2, w3, eq	// eq = none
   20c44:	subs	x7, x0, #0x1
   20c48:	sub	w3, w2, #0x40
   20c4c:	sbc	x4, x1, xzr
   20c50:	sub	w11, w2, #0x3e
   20c54:	cmp	w3, #0x0
   20c58:	lsl	x5, x16, x3
   20c5c:	csel	x5, x5, xzr, ge	// ge = tcont
   20c60:	lsl	x6, x16, x2
   20c64:	csel	x6, xzr, x6, ge	// ge = tcont
   20c68:	cmp	w11, #0x0
   20c6c:	lsl	x3, x16, x11
   20c70:	add	w2, w2, #0x2
   20c74:	csel	x3, x3, xzr, ge	// ge = tcont
   20c78:	orr	x3, x3, x5
   20c7c:	fmov	d0, x3
   20c80:	lsl	x2, x16, x2
   20c84:	csel	x2, xzr, x2, ge	// ge = tcont
   20c88:	orr	x2, x2, x6
   20c8c:	cnt	v1.8b, v0.8b
   20c90:	fmov	d0, x2
   20c94:	and	x11, x1, x4
   20c98:	and	x7, x0, x7
   20c9c:	and	x4, x30, x2
   20ca0:	and	x14, x18, x3
   20ca4:	cnt	v0.8b, v0.8b
   20ca8:	mov	x0, x7
   20cac:	mov	x1, x11
   20cb0:	orr	x4, x4, x14
   20cb4:	cbnz	x4, 20d14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x234c>
   20cb8:	ldp	x4, x14, [x27, #48]
   20cbc:	addv	b2, v0.8b
   20cc0:	addv	b3, v1.8b
   20cc4:	and	x3, x14, x3
   20cc8:	fmov	d0, x3
   20ccc:	and	x2, x4, x2
   20cd0:	cnt	v1.8b, v0.8b
   20cd4:	fmov	d0, x2
   20cd8:	umov	w3, v2.b[0]
   20cdc:	cnt	v0.8b, v0.8b
   20ce0:	umov	w2, v3.b[0]
   20ce4:	addv	b1, v1.8b
   20ce8:	addv	b0, v0.8b
   20cec:	and	x2, x2, #0xff
   20cf0:	add	w3, w2, w3, uxtb
   20cf4:	umov	w4, v1.b[0]
   20cf8:	umov	w2, v0.b[0]
   20cfc:	and	x4, x4, #0xff
   20d00:	add	w2, w4, w2, uxtb
   20d04:	cmp	w3, w2
   20d08:	b.ne	20d14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x234c>  // b.any
   20d0c:	orr	x20, x20, x6
   20d10:	orr	x21, x21, x5
   20d14:	orr	x2, x7, x11
   20d18:	cbnz	x2, 20c28 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2260>
   20d1c:	b	1f0ec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x724>
   20d20:	mov	x4, x20
   20d24:	mov	x7, x21
   20d28:	mov	x6, #0x1                   	// #1
   20d2c:	rbit	x1, x7
   20d30:	rbit	x2, x4
   20d34:	clz	x1, x1
   20d38:	cmp	x4, #0x0
   20d3c:	clz	x2, x2
   20d40:	add	w1, w1, #0x40
   20d44:	csel	w1, w1, w2, eq	// eq = none
   20d48:	subs	x3, x4, #0x1
   20d4c:	sub	w2, w1, #0x40
   20d50:	sbc	x5, x7, xzr
   20d54:	sub	w10, w1, #0x3e
   20d58:	cmp	w2, #0x0
   20d5c:	lsl	x9, x6, x1
   20d60:	add	w1, w1, #0x2
   20d64:	lsl	x8, x6, x2
   20d68:	csel	x9, xzr, x9, ge	// ge = tcont
   20d6c:	csel	x8, x8, xzr, ge	// ge = tcont
   20d70:	cmp	w10, #0x0
   20d74:	lsl	x2, x6, x10
   20d78:	csel	x2, x2, xzr, ge	// ge = tcont
   20d7c:	lsl	x1, x6, x1
   20d80:	csel	x1, xzr, x1, ge	// ge = tcont
   20d84:	orr	x1, x1, x9
   20d88:	orr	x2, x2, x8
   20d8c:	and	x3, x4, x3
   20d90:	and	x5, x7, x5
   20d94:	and	x1, x1, x12
   20d98:	and	x2, x2, x13
   20d9c:	mov	x4, x3
   20da0:	mov	x7, x5
   20da4:	orr	x1, x1, x2
   20da8:	cbz	x1, 20db4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x23ec>
   20dac:	bic	x20, x20, x9
   20db0:	bic	x21, x21, x8
   20db4:	orr	x3, x3, x5
   20db8:	cbnz	x3, 20d2c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2364>
   20dbc:	orr	x1, x20, x21
   20dc0:	cbnz	x1, 1f1cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x804>
   20dc4:	b	1f304 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x93c>
   20dc8:	mov	x7, x20
   20dcc:	mov	x17, x21
   20dd0:	mov	x14, #0x1                   	// #1
   20dd4:	rbit	x1, x17
   20dd8:	rbit	x2, x7
   20ddc:	clz	x1, x1
   20de0:	cmp	x7, #0x0
   20de4:	clz	x2, x2
   20de8:	add	w1, w1, #0x40
   20dec:	csel	w1, w1, w2, eq	// eq = none
   20df0:	subs	x8, x7, #0x1
   20df4:	sub	w2, w1, #0x40
   20df8:	sub	w9, w1, #0x3e
   20dfc:	sbc	x6, x17, xzr
   20e00:	cmp	w2, #0x0
   20e04:	lsl	x4, x14, x2
   20e08:	add	w2, w1, #0x2
   20e0c:	sub	w10, w1, #0x3f
   20e10:	csel	x4, x4, xzr, ge	// ge = tcont
   20e14:	lsl	x5, x14, x1
   20e18:	add	w1, w1, #0x1
   20e1c:	csel	x5, xzr, x5, ge	// ge = tcont
   20e20:	cmp	w9, #0x0
   20e24:	lsl	x3, x14, x9
   20e28:	csel	x3, x3, xzr, ge	// ge = tcont
   20e2c:	lsl	x2, x14, x2
   20e30:	csel	x2, xzr, x2, ge	// ge = tcont
   20e34:	cmp	w10, #0x0
   20e38:	lsl	x9, x14, x10
   20e3c:	lsl	x1, x14, x1
   20e40:	csel	x9, x9, xzr, ge	// ge = tcont
   20e44:	csel	x1, xzr, x1, ge	// ge = tcont
   20e48:	and	x6, x17, x6
   20e4c:	orr	x1, x2, x1
   20e50:	orr	x2, x3, x9
   20e54:	orr	x1, x1, x5
   20e58:	orr	x2, x2, x4
   20e5c:	and	x3, x7, x8
   20e60:	and	x1, x1, x12
   20e64:	and	x2, x2, x13
   20e68:	mov	x7, x3
   20e6c:	mov	x17, x6
   20e70:	orr	x1, x1, x2
   20e74:	cbz	x1, 20e80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24b8>
   20e78:	bic	x20, x20, x5
   20e7c:	bic	x21, x21, x4
   20e80:	orr	x3, x3, x6
   20e84:	cbnz	x3, 20dd4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x240c>
   20e88:	orr	x1, x20, x21
   20e8c:	cbnz	x1, 1f1cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x804>
   20e90:	b	1f304 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x93c>
   20e94:	nop
   20e98:	mov	x4, x20
   20e9c:	mov	x7, x21
   20ea0:	mov	x6, #0x1                   	// #1
   20ea4:	rbit	x1, x7
   20ea8:	rbit	x2, x4
   20eac:	clz	x1, x1
   20eb0:	cmp	x4, #0x0
   20eb4:	clz	x2, x2
   20eb8:	add	w1, w1, #0x40
   20ebc:	csel	w1, w1, w2, eq	// eq = none
   20ec0:	subs	x3, x4, #0x1
   20ec4:	sub	w2, w1, #0x40
   20ec8:	sbc	x5, x7, xzr
   20ecc:	sub	w10, w1, #0x3f
   20ed0:	cmp	w2, #0x0
   20ed4:	lsl	x9, x6, x1
   20ed8:	add	w1, w1, #0x1
   20edc:	lsl	x8, x6, x2
   20ee0:	csel	x9, xzr, x9, ge	// ge = tcont
   20ee4:	csel	x8, x8, xzr, ge	// ge = tcont
   20ee8:	cmp	w10, #0x0
   20eec:	lsl	x2, x6, x10
   20ef0:	csel	x2, x2, xzr, ge	// ge = tcont
   20ef4:	lsl	x1, x6, x1
   20ef8:	csel	x1, xzr, x1, ge	// ge = tcont
   20efc:	orr	x1, x1, x9
   20f00:	orr	x2, x2, x8
   20f04:	and	x3, x4, x3
   20f08:	and	x5, x7, x5
   20f0c:	and	x1, x1, x12
   20f10:	and	x2, x2, x13
   20f14:	mov	x4, x3
   20f18:	mov	x7, x5
   20f1c:	orr	x1, x1, x2
   20f20:	cbz	x1, 20f2c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2564>
   20f24:	bic	x20, x20, x9
   20f28:	bic	x21, x21, x8
   20f2c:	orr	x3, x3, x5
   20f30:	cbnz	x3, 20ea4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x24dc>
   20f34:	orr	x1, x20, x21
   20f38:	cbnz	x1, 1f1cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x804>
   20f3c:	b	1f304 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x93c>
   20f40:	mov	x3, x20
   20f44:	mov	x5, x21
   20f48:	mov	x6, #0x1                   	// #1
   20f4c:	rbit	x1, x5
   20f50:	rbit	x2, x3
   20f54:	clz	x1, x1
   20f58:	cmp	x3, #0x0
   20f5c:	clz	x2, x2
   20f60:	add	w1, w1, #0x40
   20f64:	csel	w1, w1, w2, eq	// eq = none
   20f68:	subs	x2, x3, #0x1
   20f6c:	sub	w8, w1, #0x40
   20f70:	sbc	x4, x5, xzr
   20f74:	cmp	w8, #0x0
   20f78:	lsl	x1, x6, x1
   20f7c:	lsl	x7, x6, x8
   20f80:	csel	x1, xzr, x1, ge	// ge = tcont
   20f84:	csel	x7, x7, xzr, ge	// ge = tcont
   20f88:	and	x2, x3, x2
   20f8c:	and	x4, x5, x4
   20f90:	and	x8, x1, x12
   20f94:	and	x9, x7, x13
   20f98:	mov	x3, x2
   20f9c:	mov	x5, x4
   20fa0:	orr	x8, x8, x9
   20fa4:	cbz	x8, 20fb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x25e8>
   20fa8:	bic	x20, x20, x1
   20fac:	bic	x21, x21, x7
   20fb0:	orr	x2, x2, x4
   20fb4:	cbnz	x2, 20f4c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2584>
   20fb8:	orr	x1, x20, x21
   20fbc:	cbnz	x1, 1f1cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x804>
   20fc0:	b	1f304 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x93c>
   20fc4:	nop
   20fc8:	ldr	x1, [x29, #256]
   20fcc:	ldr	w2, [x1, #40]
   20fd0:	mov	w1, #0x0                   	// #0
   20fd4:	cmn	w2, #0x1
   20fd8:	b.ne	1eebc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4f4>  // b.any
   20fdc:	ldr	x0, [x29, #256]
   20fe0:	ldrb	w2, [x29, #319]
   20fe4:	orr	w1, w1, w2
   20fe8:	strb	w1, [x29, #319]
   20fec:	ldr	w0, [x0, #24]
   20ff0:	cmn	w0, #0x1
   20ff4:	b.ne	1f3a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9e0>  // b.any
   20ff8:	ldr	w1, [x29, #300]
   20ffc:	mov	w2, #0xc0                  	// #192
   21000:	umaddl	x1, w1, w2, x19
   21004:	add	x1, x1, #0x240
   21008:	ldr	w2, [x1]
   2100c:	cmn	w2, #0x1
   21010:	b.eq	21080 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26b8>  // b.none
   21014:	ldaxr	w5, [x1]
   21018:	stxr	w2, w0, [x1]
   2101c:	cbnz	w2, 21014 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x264c>
   21020:	cmn	w5, #0x1
   21024:	b.eq	21080 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26b8>  // b.none
   21028:	mov	w1, w5
   2102c:	mov	w4, #0x18                  	// #24
   21030:	ldr	x6, [x29, #264]
   21034:	b	2103c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2674>
   21038:	mov	w1, w3
   2103c:	umaddl	x2, w1, w4, x6
   21040:	ldr	w3, [x2, #8]
   21044:	str	w0, [x2, #8]
   21048:	mov	w0, w1
   2104c:	cmn	w3, #0x1
   21050:	b.ne	21038 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2670>  // b.any
   21054:	ldr	x0, [x29, #256]
   21058:	ldr	w0, [x0, #24]
   2105c:	cmn	w0, #0x1
   21060:	ldr	x0, [x29, #256]
   21064:	b.eq	2168c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cc4>  // b.none
   21068:	ldr	w0, [x0, #28]
   2106c:	ldr	x2, [x29, #264]
   21070:	umaddl	x4, w0, w4, x2
   21074:	ldr	x0, [x29, #256]
   21078:	str	w1, [x4, #8]
   2107c:	str	w5, [x0, #28]
   21080:	ldr	x1, [x29, #256]
   21084:	ldr	w0, [x1]
   21088:	cmn	w0, #0x1
   2108c:	b.ne	1f3b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9e8>  // b.any
   21090:	ldr	w1, [x1, #24]
   21094:	cmn	w1, #0x1
   21098:	mov	w1, #0x0                   	// #0
   2109c:	b.eq	1f598 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbd0>  // b.none
   210a0:	b	1f3b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9e8>
   210a4:	nop
   210a8:	dsb	st
   210ac:	ldr	x24, [x29, #344]
   210b0:	mov	x22, #0x0                   	// #0
   210b4:	ldr	x0, [x24, #16]
   210b8:	cbz	x0, 210c4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26fc>
   210bc:	bl	bbe8 <get_sys_cnt_aicpu()>
   210c0:	mov	x22, x0
   210c4:	cmp	w21, #0x0
   210c8:	b.le	1fbb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11e8>
   210cc:	ldr	x0, [x29, #360]
   210d0:	sub	w20, w21, #0x1
   210d4:	mov	w1, #0x20                  	// #32
   210d8:	mov	x21, #0x3e0                 	// #992
   210dc:	ldr	w27, [x0]
   210e0:	add	x0, x24, #0x20
   210e4:	umaddl	x20, w20, w1, x0
   210e8:	lsl	w0, w27, #4
   210ec:	add	x21, x21, w0, sxtw #4
   210f0:	b	21110 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2748>
   210f4:	nop
   210f8:	ldr	w1, [x24, #8]
   210fc:	ldr	x0, [x24], #32
   21100:	add	x0, x0, #0xa0
   21104:	bl	ace0 <reg_store_release(unsigned int volatile*, unsigned int)>
   21108:	cmp	x24, x20
   2110c:	b.eq	1fbb0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11e8>  // b.none
   21110:	ldr	x0, [x24, #16]
   21114:	cbz	x0, 2111c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2754>
   21118:	str	x22, [x0]
   2111c:	ldr	w25, [x24, #24]
   21120:	cmp	w25, #0xf
   21124:	b.hi	210f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2730>  // b.pmore
   21128:	bl	15e30 <get_platform_phase_base>
   2112c:	cmp	x0, #0x0
   21130:	ccmp	w27, #0x5, #0x2, ne	// ne = any
   21134:	b.hi	210f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2730>  // b.pmore
   21138:	adds	x26, x0, x21
   2113c:	b.eq	210f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2730>  // b.none
   21140:	sbfiz	x25, x25, #4, #32
   21144:	bl	bbe8 <get_sys_cnt_aicpu()>
   21148:	ldr	x1, [x26, x25]
   2114c:	cmp	x0, x1
   21150:	b.cs	210f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2730>  // b.hs, b.nlast
   21154:	str	x0, [x26, x25]
   21158:	b	210f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2730>
   2115c:	dsb	st
   21160:	ldr	x25, [x29, #344]
   21164:	mov	x21, #0x0                   	// #0
   21168:	ldr	x0, [x25, #16]
   2116c:	cbz	x0, 21178 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27b0>
   21170:	bl	bbe8 <get_sys_cnt_aicpu()>
   21174:	mov	x21, x0
   21178:	cmp	w24, #0x0
   2117c:	b.le	1f384 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9bc>
   21180:	ldr	x0, [x29, #360]
   21184:	sub	w1, w24, #0x1
   21188:	add	x20, x25, #0x20
   2118c:	ldr	w22, [x0]
   21190:	mov	w0, #0x20                  	// #32
   21194:	umaddl	x20, w1, w0, x20
   21198:	mov	x1, #0x3e0                 	// #992
   2119c:	lsl	w0, w22, #4
   211a0:	add	x28, x1, w0, sxtw #4
   211a4:	b	211c0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27f8>
   211a8:	ldr	w1, [x25, #8]
   211ac:	ldr	x0, [x25], #32
   211b0:	add	x0, x0, #0xa0
   211b4:	bl	ace0 <reg_store_release(unsigned int volatile*, unsigned int)>
   211b8:	cmp	x20, x25
   211bc:	b.eq	1f384 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x9bc>  // b.none
   211c0:	ldr	x0, [x25, #16]
   211c4:	cbz	x0, 211cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2804>
   211c8:	str	x21, [x0]
   211cc:	ldr	w26, [x25, #24]
   211d0:	cmp	w26, #0xf
   211d4:	b.hi	211a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27e0>  // b.pmore
   211d8:	bl	15e30 <get_platform_phase_base>
   211dc:	cmp	x0, #0x0
   211e0:	ccmp	w22, #0x5, #0x2, ne	// ne = any
   211e4:	b.hi	211a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27e0>  // b.pmore
   211e8:	adds	x27, x0, x28
   211ec:	b.eq	211a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27e0>  // b.none
   211f0:	sbfiz	x26, x26, #4, #32
   211f4:	bl	bbe8 <get_sys_cnt_aicpu()>
   211f8:	ldr	x1, [x27, x26]
   211fc:	cmp	x0, x1
   21200:	b.cs	211a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27e0>  // b.hs, b.nlast
   21204:	str	x0, [x27, x26]
   21208:	b	211a8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x27e0>
   2120c:	mov	x4, x0
   21210:	ldp	x0, x1, [x0, #48]
   21214:	cbz	w21, 21658 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c90>
   21218:	ldr	x3, [x4, #64]
   2121c:	and	x0, x6, x0
   21220:	and	x1, x5, x1
   21224:	mov	w22, #0x0                   	// #0
   21228:	and	x3, x3, x6
   2122c:	bic	x0, x0, x3
   21230:	ldr	x3, [x4, #72]
   21234:	and	x3, x3, x5
   21238:	bic	x1, x1, x3
   2123c:	bic	x6, x6, x0
   21240:	bic	x5, x5, x1
   21244:	stp	x6, x5, [x29, #416]
   21248:	add	x10, x29, #0x190
   2124c:	stp	xzr, xzr, [x29, #368]
   21250:	mov	x4, #0x0                   	// #0
   21254:	stp	xzr, xzr, [x29, #384]
   21258:	mov	w9, #0x0                   	// #0
   2125c:	stp	x0, x1, [x29, #400]
   21260:	mov	x7, #0x0                   	// #0
   21264:	add	x25, x10, #0x20
   21268:	mov	x3, #0x1                   	// #1
   2126c:	mov	x5, #0x0                   	// #0
   21270:	mov	x6, #0x0                   	// #0
   21274:	add	x13, x10, #0x10
   21278:	cbz	w2, 215cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c04>
   2127c:	orr	x8, x0, x1
   21280:	cbz	x8, 215b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bec>
   21284:	cmp	w22, #0x2
   21288:	b.ne	21298 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28d0>  // b.any
   2128c:	b	215e8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c20>
   21290:	orr	x8, x0, x1
   21294:	cbz	x8, 215b0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2be8>
   21298:	rbit	x8, x1
   2129c:	rbit	x9, x0
   212a0:	clz	x8, x8
   212a4:	cmp	x0, #0x0
   212a8:	clz	x9, x9
   212ac:	add	w8, w8, #0x40
   212b0:	csel	w8, w8, w9, eq	// eq = none
   212b4:	subs	x12, x0, #0x1
   212b8:	sub	w10, w8, #0x40
   212bc:	sbc	x11, x1, xzr
   212c0:	cmp	w10, #0x0
   212c4:	lsl	x8, x3, x8
   212c8:	lsl	x9, x3, x10
   212cc:	csel	x8, xzr, x8, ge	// ge = tcont
   212d0:	csel	x9, x9, xzr, ge	// ge = tcont
   212d4:	and	x0, x0, x12
   212d8:	and	x1, x1, x11
   212dc:	orr	x5, x5, x8
   212e0:	orr	x4, x4, x9
   212e4:	orr	x7, x7, x8
   212e8:	orr	x6, x6, x9
   212ec:	subs	w2, w2, #0x1
   212f0:	b.ne	21290 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28c8>  // b.any
   212f4:	mov	w9, #0x1                   	// #1
   212f8:	cmp	x13, x25
   212fc:	b.ne	215e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c18>  // b.any
   21300:	cbnz	w9, 221d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3810>
   21304:	ldr	w0, [x29, #296]
   21308:	str	w0, [x29, #128]
   2130c:	ldr	x1, [x29, #200]
   21310:	ldp	x3, x2, [x1, #32]
   21314:	ldr	x0, [x1, #16]
   21318:	orr	x3, x3, x0
   2131c:	ldr	x0, [x1, #24]
   21320:	orr	x2, x2, x0
   21324:	ldp	x0, x1, [x1, #48]
   21328:	bic	x3, x3, x0
   2132c:	bic	x2, x2, x1
   21330:	ldp	x0, x1, [x29, #368]
   21334:	and	x0, x0, x3
   21338:	and	x1, x1, x2
   2133c:	orr	x0, x0, x1
   21340:	cbz	x0, 214f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b2c>
   21344:	ldr	x0, [x29, #256]
   21348:	str	wzr, [x29, #116]
   2134c:	ldr	w0, [x0, #40]
   21350:	cmn	w0, #0x1
   21354:	b.ne	1eeac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4e4>  // b.any
   21358:	ldr	w1, [x29, #300]
   2135c:	mov	w2, #0xc0                  	// #192
   21360:	umaddl	x1, w1, w2, x19
   21364:	add	x1, x1, #0x2c0
   21368:	ldr	w2, [x1]
   2136c:	cmn	w2, #0x1
   21370:	b.eq	1eeac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4e4>  // b.none
   21374:	ldaxr	w5, [x1]
   21378:	stxr	w2, w0, [x1]
   2137c:	cbnz	w2, 21374 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29ac>
   21380:	cmn	w5, #0x1
   21384:	b.eq	1eeac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4e4>  // b.none
   21388:	mov	w1, w5
   2138c:	mov	w4, #0x18                  	// #24
   21390:	ldr	x6, [x29, #264]
   21394:	b	2139c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29d4>
   21398:	mov	w1, w3
   2139c:	umaddl	x2, w1, w4, x6
   213a0:	ldr	w3, [x2, #8]
   213a4:	str	w0, [x2, #8]
   213a8:	mov	w0, w1
   213ac:	cmn	w3, #0x1
   213b0:	b.ne	21398 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x29d0>  // b.any
   213b4:	ldr	x0, [x29, #256]
   213b8:	ldr	w0, [x0, #40]
   213bc:	cmn	w0, #0x1
   213c0:	ldr	x0, [x29, #256]
   213c4:	b.eq	21680 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2cb8>  // b.none
   213c8:	ldr	w0, [x0, #44]
   213cc:	ldr	x2, [x29, #264]
   213d0:	umaddl	x4, w0, w4, x2
   213d4:	ldr	x0, [x29, #256]
   213d8:	str	w1, [x4, #8]
   213dc:	str	w5, [x0, #44]
   213e0:	b	1eeac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4e4>
   213e4:	ldrb	w7, [x3, #33]
   213e8:	cbnz	w7, 1eba4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1dc>
   213ec:	mov	w7, #0x18                  	// #24
   213f0:	umaddl	x2, w6, w7, x2
   213f4:	add	w7, w22, w5
   213f8:	ldr	w2, [x2, #20]
   213fc:	cmp	w22, w2
   21400:	sub	w7, w7, w2
   21404:	sub	w2, w22, w2
   21408:	csel	w8, w2, w7, cs	// cs = hs, nlast
   2140c:	b	1eba4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1dc>
   21410:	ldr	w1, [x29, #300]
   21414:	mov	x0, x19
   21418:	bl	1c0b8 <simpler::hbg::prg::Executor::flush(unsigned int)>
   2141c:	b	1eb50 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x188>
   21420:	ldr	w22, [x29, #300]
   21424:	ldr	x0, [x19]
   21428:	mov	w2, w22
   2142c:	ldr	x1, [x29, #104]
   21430:	mov	w3, #0x7                   	// #7
   21434:	bl	a200 <SchedulerContext::fail_scheduler(Runtime*, int, int)>
   21438:	ldp	x29, x30, [sp, #16]
   2143c:	mov	w0, #0xffffffff            	// #-1
   21440:	ldp	x19, x20, [sp, #32]
   21444:	ldp	x21, x22, [sp, #48]
   21448:	ldp	x23, x24, [sp, #64]
   2144c:	ldp	x25, x26, [sp, #80]
   21450:	ldp	x27, x28, [sp, #96]
   21454:	add	sp, sp, #0xac0
   21458:	ret
   2145c:	str	x23, [x29, #152]
   21460:	b	1fb90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11c8>
   21464:	str	x23, [x29, #176]
   21468:	cbz	w21, 1f594 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbcc>
   2146c:	b	1ff10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1548>
   21470:	str	x23, [x29, #160]
   21474:	cbz	w21, 1f994 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfcc>
   21478:	b	1fe40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1478>
   2147c:	str	x23, [x29, #168]
   21480:	cbz	w21, 1f784 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xdbc>
   21484:	b	1fbec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1224>
   21488:	ldr	x1, [x29, #232]
   2148c:	str	w0, [x2, #4]
   21490:	ldr	w0, [x1, #2120]
   21494:	add	w0, w0, #0x1
   21498:	str	w0, [x1, #2120]
   2149c:	cbz	w21, 1f594 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xbcc>
   214a0:	b	1ff10 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1548>
   214a4:	ldr	x1, [x29, #232]
   214a8:	str	w0, [x2, #4]
   214ac:	ldr	w0, [x1, #2120]
   214b0:	add	w0, w0, #0x1
   214b4:	str	w0, [x1, #2120]
   214b8:	cbz	w21, 1f784 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xdbc>
   214bc:	b	1fbec <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1224>
   214c0:	ldr	x1, [x29, #232]
   214c4:	str	w0, [x2, #4]
   214c8:	ldr	w0, [x1, #2120]
   214cc:	add	w0, w0, #0x1
   214d0:	str	w0, [x1, #2120]
   214d4:	cbz	w21, 1f994 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0xfcc>
   214d8:	b	1fe40 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1478>
   214dc:	ldr	x1, [x29, #232]
   214e0:	str	w0, [x2, #4]
   214e4:	ldr	w0, [x1, #2120]
   214e8:	add	w0, w0, #0x1
   214ec:	str	w0, [x1, #2120]
   214f0:	b	1fb90 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x11c8>
   214f4:	ldr	w1, [x29, #296]
   214f8:	ldr	x0, [x29, #96]
   214fc:	stlr	w1, [x0]
   21500:	b	1ed80 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3b8>
   21504:	cbz	w24, 219dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3014>
   21508:	cbnz	w21, 21928 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f60>
   2150c:	rbit	x8, x1
   21510:	rbit	x9, x0
   21514:	clz	x8, x8
   21518:	cmp	x0, #0x0
   2151c:	clz	x9, x9
   21520:	add	w8, w8, #0x40
   21524:	csel	w8, w8, w9, eq	// eq = none
   21528:	subs	x16, x0, #0x1
   2152c:	sub	w9, w8, #0x40
   21530:	sub	w14, w8, #0x3f
   21534:	sbc	x15, x1, xzr
   21538:	cmp	w9, #0x0
   2153c:	lsl	x11, x3, x9
   21540:	add	w9, w8, #0x1
   21544:	sub	w17, w8, #0x3e
   21548:	csel	x11, x11, xzr, ge	// ge = tcont
   2154c:	lsl	x12, x3, x8
   21550:	add	w8, w8, #0x2
   21554:	csel	x12, xzr, x12, ge	// ge = tcont
   21558:	cmp	w14, #0x0
   2155c:	lsl	x10, x3, x14
   21560:	csel	x10, x10, xzr, ge	// ge = tcont
   21564:	lsl	x9, x3, x9
   21568:	csel	x9, xzr, x9, ge	// ge = tcont
   2156c:	cmp	w17, #0x0
   21570:	lsl	x14, x3, x17
   21574:	lsl	x8, x3, x8
   21578:	csel	x14, x14, xzr, ge	// ge = tcont
   2157c:	csel	x8, xzr, x8, ge	// ge = tcont
   21580:	and	x0, x0, x16
   21584:	orr	x8, x9, x8
   21588:	orr	x9, x10, x14
   2158c:	and	x1, x1, x15
   21590:	orr	x5, x5, x12
   21594:	orr	x4, x4, x11
   21598:	orr	x7, x7, x8
   2159c:	orr	x6, x6, x9
   215a0:	subs	w2, w2, #0x1
   215a4:	b.eq	212f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x292c>  // b.none
   215a8:	orr	x8, x0, x1
   215ac:	cbnz	x8, 2150c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b44>
   215b0:	mov	w9, #0x1                   	// #1
   215b4:	cmp	x13, x25
   215b8:	b.eq	21420 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2a58>  // b.none
   215bc:	mov	x10, x13
   215c0:	ldp	x0, x1, [x13]
   215c4:	add	x13, x10, #0x10
   215c8:	cbnz	w2, 2127c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x28b4>
   215cc:	cmp	x13, x25
   215d0:	b.eq	21300 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2938>  // b.none
   215d4:	add	x13, x10, #0x20
   215d8:	cmp	x13, x25
   215dc:	b.eq	21300 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2938>  // b.none
   215e0:	mov	w2, #0x0                   	// #0
   215e4:	b	215bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bf4>
   215e8:	cbnz	w26, 21504 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2b3c>
   215ec:	cbnz	w24, 21af8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3130>
   215f0:	cbnz	w21, 21c14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x324c>
   215f4:	rbit	x8, x1
   215f8:	rbit	x9, x0
   215fc:	clz	x8, x8
   21600:	cmp	x0, #0x0
   21604:	clz	x9, x9
   21608:	add	w8, w8, #0x40
   2160c:	csel	w8, w8, w9, eq	// eq = none
   21610:	subs	x12, x0, #0x1
   21614:	sub	w10, w8, #0x40
   21618:	sbc	x11, x1, xzr
   2161c:	cmp	w10, #0x0
   21620:	lsl	x8, x3, x8
   21624:	lsl	x9, x3, x10
   21628:	csel	x8, xzr, x8, ge	// ge = tcont
   2162c:	csel	x9, x9, xzr, ge	// ge = tcont
   21630:	and	x0, x0, x12
   21634:	and	x1, x1, x11
   21638:	orr	x5, x5, x8
   2163c:	orr	x4, x4, x9
   21640:	subs	w2, w2, #0x1
   21644:	b.eq	212f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x292c>  // b.none
   21648:	orr	x8, x0, x1
   2164c:	cbnz	x8, 215f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2c2c>
   21650:	mov	w9, #0x1                   	// #1
   21654:	b	215b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bec>
   21658:	ldr	x3, [x4, #32]
   2165c:	and	x0, x3, x0
   21660:	ldr	x3, [x4, #40]
   21664:	and	x1, x3, x1
   21668:	extr	x3, x5, x6, #63
   2166c:	extr	x5, x5, x6, #62
   21670:	orr	x5, x3, x5
   21674:	lsl	x3, x6, #2
   21678:	orr	x6, x3, x6, lsl #1
   2167c:	b	2123c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2874>
   21680:	str	w1, [x0, #40]
   21684:	str	w5, [x0, #44]
   21688:	b	1eeac <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x4e4>
   2168c:	str	w1, [x0, #24]
   21690:	b	2107c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x26b4>
   21694:	str	w0, [x1, #32]
   21698:	mov	x0, x1
   2169c:	b	2007c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x16b4>
   216a0:	str	w0, [x1, #24]
   216a4:	mov	x0, x1
   216a8:	b	1fd54 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x138c>
   216ac:	str	w0, [x1, #32]
   216b0:	mov	x0, x1
   216b4:	b	1fe18 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x1450>
   216b8:	cbnz	w24, 217dc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e14>
   216bc:	cbnz	w21, 21d68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x33a0>
   216c0:	ldr	x11, [x29, #200]
   216c4:	mov	x13, x6
   216c8:	mov	x15, x5
   216cc:	mov	x0, #0x0                   	// #0
   216d0:	mov	x1, #0x0                   	// #0
   216d4:	mov	x14, #0x1                   	// #1
   216d8:	rbit	x3, x15
   216dc:	rbit	x4, x13
   216e0:	clz	x3, x3
   216e4:	cmp	x13, #0x0
   216e8:	clz	x4, x4
   216ec:	add	w3, w3, #0x40
   216f0:	csel	w3, w3, w4, eq	// eq = none
   216f4:	subs	x7, x13, #0x1
   216f8:	sub	w9, w3, #0x3e
   216fc:	sbc	x10, x15, xzr
   21700:	add	w4, w3, #0x2
   21704:	cmp	w9, #0x0
   21708:	lsl	x8, x14, x9
   2170c:	csel	x8, x8, xzr, ge	// ge = tcont
   21710:	fmov	d0, x8
   21714:	and	x7, x13, x7
   21718:	and	x10, x15, x10
   2171c:	lsl	x4, x14, x4
   21720:	csel	x4, xzr, x4, ge	// ge = tcont
   21724:	cnt	v0.8b, v0.8b
   21728:	mov	x13, x7
   2172c:	mov	x15, x10
   21730:	orr	x9, x4, x8
   21734:	cbz	x9, 217c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e00>
   21738:	ldp	x9, x12, [x11, #64]
   2173c:	fmov	d1, x4
   21740:	addv	b0, v0.8b
   21744:	and	x9, x9, x4
   21748:	and	x12, x12, x8
   2174c:	cnt	v2.8b, v1.8b
   21750:	orr	x9, x9, x12
   21754:	cbnz	x9, 217c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e00>
   21758:	ldp	x9, x12, [x11, #48]
   2175c:	addv	b2, v2.8b
   21760:	and	x12, x12, x8
   21764:	and	x8, x9, x4
   21768:	umov	w4, v0.b[0]
   2176c:	fmov	d0, x12
   21770:	cnt	v1.8b, v0.8b
   21774:	fmov	d0, x8
   21778:	umov	w8, v2.b[0]
   2177c:	cnt	v0.8b, v0.8b
   21780:	and	x4, x4, #0xff
   21784:	addv	b1, v1.8b
   21788:	add	w8, w4, w8, uxtb
   2178c:	addv	b0, v0.8b
   21790:	umov	w9, v1.b[0]
   21794:	umov	w4, v0.b[0]
   21798:	and	x9, x9, #0xff
   2179c:	add	w4, w9, w4, uxtb
   217a0:	cmp	w8, w4
   217a4:	b.ne	217c8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e00>  // b.any
   217a8:	sub	w8, w3, #0x40
   217ac:	lsl	x3, x14, x3
   217b0:	cmp	w8, #0x0
   217b4:	lsl	x4, x14, x8
   217b8:	csel	x3, xzr, x3, ge	// ge = tcont
   217bc:	csel	x4, x4, xzr, ge	// ge = tcont
   217c0:	orr	x0, x0, x3
   217c4:	orr	x1, x1, x4
   217c8:	orr	x7, x7, x10
   217cc:	cbnz	x7, 216d8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2d10>
   217d0:	bic	x6, x6, x0
   217d4:	bic	x5, x5, x1
   217d8:	b	1ed70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3a8>
   217dc:	cbnz	w21, 220a0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x36d8>
   217e0:	ldr	x10, [x29, #200]
   217e4:	mov	x13, x6
   217e8:	mov	x15, x5
   217ec:	mov	x0, #0x0                   	// #0
   217f0:	mov	x1, #0x0                   	// #0
   217f4:	mov	x14, #0x1                   	// #1
   217f8:	rbit	x3, x15
   217fc:	rbit	x4, x13
   21800:	clz	x3, x3
   21804:	cmp	x13, #0x0
   21808:	clz	x4, x4
   2180c:	add	w3, w3, #0x40
   21810:	csel	w3, w3, w4, eq	// eq = none
   21814:	subs	x4, x13, #0x1
   21818:	sub	w7, w3, #0x3f
   2181c:	add	w8, w3, #0x1
   21820:	sbc	x11, x15, xzr
   21824:	sub	w16, w3, #0x3e
   21828:	cmp	w7, #0x0
   2182c:	lsl	x12, x14, x7
   21830:	add	w7, w3, #0x2
   21834:	csel	x12, x12, xzr, ge	// ge = tcont
   21838:	lsl	x8, x14, x8
   2183c:	csel	x8, xzr, x8, ge	// ge = tcont
   21840:	cmp	w16, #0x0
   21844:	lsl	x9, x14, x16
   21848:	lsl	x7, x14, x7
   2184c:	csel	x9, x9, xzr, ge	// ge = tcont
   21850:	csel	x7, xzr, x7, ge	// ge = tcont
   21854:	orr	x9, x12, x9
   21858:	orr	x7, x8, x7
   2185c:	fmov	d0, x9
   21860:	fmov	d1, x7
   21864:	and	x4, x13, x4
   21868:	and	x11, x15, x11
   2186c:	mov	x13, x4
   21870:	orr	v4.8b, v1.8b, v0.8b
   21874:	cnt	v2.8b, v0.8b
   21878:	mov	x15, x11
   2187c:	cnt	v3.8b, v1.8b
   21880:	fmov	x7, d4
   21884:	cbz	x7, 21914 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f4c>
   21888:	fmov	x9, d1
   2188c:	addv	b2, v2.8b
   21890:	ldp	x7, x8, [x10, #64]
   21894:	addv	b3, v3.8b
   21898:	and	x7, x7, x9
   2189c:	fmov	x9, d0
   218a0:	and	x8, x8, x9
   218a4:	orr	x7, x7, x8
   218a8:	cbnz	x7, 21914 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f4c>
   218ac:	ldr	d4, [x10, #56]
   218b0:	umov	w7, v2.b[0]
   218b4:	umov	w8, v3.b[0]
   218b8:	and	v0.8b, v4.8b, v0.8b
   218bc:	ldr	d4, [x10, #48]
   218c0:	and	x7, x7, #0xff
   218c4:	add	w8, w7, w8, uxtb
   218c8:	and	v1.8b, v4.8b, v1.8b
   218cc:	cnt	v0.8b, v0.8b
   218d0:	cnt	v1.8b, v1.8b
   218d4:	addv	b0, v0.8b
   218d8:	addv	b1, v1.8b
   218dc:	umov	w9, v0.b[0]
   218e0:	umov	w7, v1.b[0]
   218e4:	and	x9, x9, #0xff
   218e8:	add	w7, w9, w7, uxtb
   218ec:	cmp	w8, w7
   218f0:	b.ne	21914 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f4c>  // b.any
   218f4:	sub	w8, w3, #0x40
   218f8:	lsl	x3, x14, x3
   218fc:	cmp	w8, #0x0
   21900:	lsl	x7, x14, x8
   21904:	csel	x3, xzr, x3, ge	// ge = tcont
   21908:	csel	x7, x7, xzr, ge	// ge = tcont
   2190c:	orr	x0, x0, x3
   21910:	orr	x1, x1, x7
   21914:	orr	x4, x4, x11
   21918:	cbnz	x4, 217f8 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2e30>
   2191c:	bic	x6, x6, x0
   21920:	bic	x5, x5, x1
   21924:	b	1ed70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3a8>
   21928:	rbit	x8, x1
   2192c:	rbit	x9, x0
   21930:	clz	x8, x8
   21934:	cmp	x0, #0x0
   21938:	clz	x9, x9
   2193c:	add	w8, w8, #0x40
   21940:	csel	w8, w8, w9, eq	// eq = none
   21944:	subs	x16, x0, #0x1
   21948:	sub	w9, w8, #0x40
   2194c:	sub	w14, w8, #0x3f
   21950:	sbc	x15, x1, xzr
   21954:	cmp	w9, #0x0
   21958:	lsl	x11, x3, x9
   2195c:	add	w9, w8, #0x1
   21960:	csel	x11, x11, xzr, ge	// ge = tcont
   21964:	sub	w17, w8, #0x3e
   21968:	lsl	x12, x3, x8
   2196c:	add	w8, w8, #0x2
   21970:	csel	x12, xzr, x12, ge	// ge = tcont
   21974:	cmp	w14, #0x0
   21978:	lsl	x10, x3, x14
   2197c:	csel	x10, x10, xzr, ge	// ge = tcont
   21980:	lsl	x9, x3, x9
   21984:	csel	x9, xzr, x9, ge	// ge = tcont
   21988:	cmp	w17, #0x0
   2198c:	lsl	x14, x3, x17
   21990:	lsl	x8, x3, x8
   21994:	csel	x14, x14, xzr, ge	// ge = tcont
   21998:	csel	x8, xzr, x8, ge	// ge = tcont
   2199c:	orr	x7, x7, x12
   219a0:	orr	x8, x9, x8
   219a4:	orr	x6, x6, x11
   219a8:	orr	x9, x10, x14
   219ac:	and	x0, x0, x16
   219b0:	and	x1, x1, x15
   219b4:	orr	x5, x5, x12
   219b8:	orr	x4, x4, x11
   219bc:	orr	x7, x8, x7
   219c0:	orr	x6, x9, x6
   219c4:	subs	w2, w2, #0x1
   219c8:	b.eq	212f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x292c>  // b.none
   219cc:	orr	x8, x0, x1
   219d0:	cbnz	x8, 21928 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2f60>
   219d4:	mov	w9, #0x1                   	// #1
   219d8:	b	215b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bec>
   219dc:	cbnz	w21, 21a68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x30a0>
   219e0:	rbit	x8, x1
   219e4:	rbit	x9, x0
   219e8:	clz	x8, x8
   219ec:	cmp	x0, #0x0
   219f0:	clz	x9, x9
   219f4:	add	w8, w8, #0x40
   219f8:	csel	w8, w8, w9, eq	// eq = none
   219fc:	subs	x15, x0, #0x1
   21a00:	sub	w9, w8, #0x40
   21a04:	sub	w12, w8, #0x3e
   21a08:	sbc	x14, x1, xzr
   21a0c:	lsl	x11, x3, x8
   21a10:	cmp	w9, #0x0
   21a14:	add	w8, w8, #0x2
   21a18:	lsl	x10, x3, x9
   21a1c:	csel	x11, xzr, x11, ge	// ge = tcont
   21a20:	csel	x10, x10, xzr, ge	// ge = tcont
   21a24:	cmp	w12, #0x0
   21a28:	lsl	x9, x3, x12
   21a2c:	csel	x9, x9, xzr, ge	// ge = tcont
   21a30:	lsl	x8, x3, x8
   21a34:	csel	x8, xzr, x8, ge	// ge = tcont
   21a38:	and	x0, x0, x15
   21a3c:	and	x1, x1, x14
   21a40:	orr	x5, x5, x11
   21a44:	orr	x4, x4, x10
   21a48:	orr	x7, x7, x8
   21a4c:	orr	x6, x6, x9
   21a50:	subs	w2, w2, #0x1
   21a54:	b.eq	212f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x292c>  // b.none
   21a58:	orr	x8, x0, x1
   21a5c:	cbnz	x8, 219e0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3018>
   21a60:	mov	w9, #0x1                   	// #1
   21a64:	b	215b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bec>
   21a68:	rbit	x8, x1
   21a6c:	rbit	x9, x0
   21a70:	clz	x8, x8
   21a74:	cmp	x0, #0x0
   21a78:	clz	x9, x9
   21a7c:	add	w8, w8, #0x40
   21a80:	csel	w8, w8, w9, eq	// eq = none
   21a84:	subs	x15, x0, #0x1
   21a88:	sub	w9, w8, #0x40
   21a8c:	sub	w12, w8, #0x3e
   21a90:	sbc	x14, x1, xzr
   21a94:	lsl	x11, x3, x8
   21a98:	cmp	w9, #0x0
   21a9c:	add	w8, w8, #0x2
   21aa0:	csel	x11, xzr, x11, ge	// ge = tcont
   21aa4:	lsl	x10, x3, x9
   21aa8:	csel	x10, x10, xzr, ge	// ge = tcont
   21aac:	cmp	w12, #0x0
   21ab0:	lsl	x9, x3, x12
   21ab4:	csel	x9, x9, xzr, ge	// ge = tcont
   21ab8:	lsl	x8, x3, x8
   21abc:	csel	x8, xzr, x8, ge	// ge = tcont
   21ac0:	orr	x8, x8, x11
   21ac4:	orr	x9, x9, x10
   21ac8:	and	x0, x0, x15
   21acc:	and	x1, x1, x14
   21ad0:	orr	x5, x5, x11
   21ad4:	orr	x4, x4, x10
   21ad8:	orr	x7, x7, x8
   21adc:	orr	x6, x6, x9
   21ae0:	subs	w2, w2, #0x1
   21ae4:	b.eq	212f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x292c>  // b.none
   21ae8:	orr	x8, x0, x1
   21aec:	cbnz	x8, 21a68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x30a0>
   21af0:	mov	w9, #0x1                   	// #1
   21af4:	b	215b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bec>
   21af8:	cbnz	w21, 21b84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x31bc>
   21afc:	rbit	x8, x1
   21b00:	rbit	x9, x0
   21b04:	clz	x8, x8
   21b08:	cmp	x0, #0x0
   21b0c:	clz	x9, x9
   21b10:	add	w8, w8, #0x40
   21b14:	csel	w8, w8, w9, eq	// eq = none
   21b18:	subs	x15, x0, #0x1
   21b1c:	sub	w9, w8, #0x40
   21b20:	sub	w12, w8, #0x3f
   21b24:	sbc	x14, x1, xzr
   21b28:	lsl	x11, x3, x8
   21b2c:	cmp	w9, #0x0
   21b30:	add	w8, w8, #0x1
   21b34:	lsl	x10, x3, x9
   21b38:	csel	x11, xzr, x11, ge	// ge = tcont
   21b3c:	csel	x10, x10, xzr, ge	// ge = tcont
   21b40:	cmp	w12, #0x0
   21b44:	lsl	x9, x3, x12
   21b48:	csel	x9, x9, xzr, ge	// ge = tcont
   21b4c:	lsl	x8, x3, x8
   21b50:	csel	x8, xzr, x8, ge	// ge = tcont
   21b54:	and	x0, x0, x15
   21b58:	and	x1, x1, x14
   21b5c:	orr	x5, x5, x11
   21b60:	orr	x4, x4, x10
   21b64:	orr	x7, x7, x8
   21b68:	orr	x6, x6, x9
   21b6c:	subs	w2, w2, #0x1
   21b70:	b.eq	212f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x292c>  // b.none
   21b74:	orr	x8, x0, x1
   21b78:	cbnz	x8, 21afc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3134>
   21b7c:	mov	w9, #0x1                   	// #1
   21b80:	b	215b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bec>
   21b84:	rbit	x8, x1
   21b88:	rbit	x9, x0
   21b8c:	clz	x8, x8
   21b90:	cmp	x0, #0x0
   21b94:	clz	x9, x9
   21b98:	add	w8, w8, #0x40
   21b9c:	csel	w8, w8, w9, eq	// eq = none
   21ba0:	subs	x15, x0, #0x1
   21ba4:	sub	w9, w8, #0x40
   21ba8:	sub	w12, w8, #0x3f
   21bac:	sbc	x14, x1, xzr
   21bb0:	lsl	x11, x3, x8
   21bb4:	cmp	w9, #0x0
   21bb8:	add	w8, w8, #0x1
   21bbc:	csel	x11, xzr, x11, ge	// ge = tcont
   21bc0:	lsl	x10, x3, x9
   21bc4:	csel	x10, x10, xzr, ge	// ge = tcont
   21bc8:	cmp	w12, #0x0
   21bcc:	lsl	x9, x3, x12
   21bd0:	csel	x9, x9, xzr, ge	// ge = tcont
   21bd4:	lsl	x8, x3, x8
   21bd8:	csel	x8, xzr, x8, ge	// ge = tcont
   21bdc:	orr	x8, x8, x11
   21be0:	orr	x9, x9, x10
   21be4:	and	x0, x0, x15
   21be8:	and	x1, x1, x14
   21bec:	orr	x5, x5, x11
   21bf0:	orr	x4, x4, x10
   21bf4:	orr	x7, x7, x8
   21bf8:	orr	x6, x6, x9
   21bfc:	subs	w2, w2, #0x1
   21c00:	b.eq	212f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x292c>  // b.none
   21c04:	orr	x8, x0, x1
   21c08:	cbnz	x8, 21b84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x31bc>
   21c0c:	mov	w9, #0x1                   	// #1
   21c10:	b	215b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bec>
   21c14:	rbit	x8, x1
   21c18:	rbit	x9, x0
   21c1c:	clz	x8, x8
   21c20:	cmp	x0, #0x0
   21c24:	clz	x9, x9
   21c28:	add	w8, w8, #0x40
   21c2c:	csel	w8, w8, w9, eq	// eq = none
   21c30:	subs	x12, x0, #0x1
   21c34:	sub	w10, w8, #0x40
   21c38:	sbc	x11, x1, xzr
   21c3c:	cmp	w10, #0x0
   21c40:	lsl	x8, x3, x8
   21c44:	lsl	x9, x3, x10
   21c48:	csel	x8, xzr, x8, ge	// ge = tcont
   21c4c:	csel	x9, x9, xzr, ge	// ge = tcont
   21c50:	and	x0, x0, x12
   21c54:	and	x1, x1, x11
   21c58:	orr	x5, x5, x8
   21c5c:	orr	x4, x4, x9
   21c60:	orr	x7, x7, x8
   21c64:	orr	x6, x6, x9
   21c68:	subs	w2, w2, #0x1
   21c6c:	b.eq	212f4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x292c>  // b.none
   21c70:	orr	x8, x0, x1
   21c74:	cbnz	x8, 21c14 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x324c>
   21c78:	mov	w9, #0x1                   	// #1
   21c7c:	b	215b4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x2bec>
   21c80:	cbnz	w21, 21fa0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x35d8>
   21c84:	mov	x0, x6
   21c88:	mov	x1, x5
   21c8c:	subs	x3, x0, #0x1
   21c90:	and	x0, x0, x3
   21c94:	sbc	x3, x1, xzr
   21c98:	and	x1, x1, x3
   21c9c:	orr	x3, x0, x1
   21ca0:	cbnz	x3, 21c8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x32c4>
   21ca4:	mov	x0, #0x0                   	// #0
   21ca8:	mov	x1, #0x0                   	// #0
   21cac:	bic	x6, x6, x0
   21cb0:	bic	x5, x5, x1
   21cb4:	b	1ed70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3a8>
   21cb8:	dsb	st
   21cbc:	ldr	x26, [x29, #344]
   21cc0:	mov	x21, #0x0                   	// #0
   21cc4:	ldr	x0, [x26, #16]
   21cc8:	cbz	x0, 21cd4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x330c>
   21ccc:	bl	bbe8 <get_sys_cnt_aicpu()>
   21cd0:	mov	x21, x0
   21cd4:	cmp	w28, #0x0
   21cd8:	b.le	1ee64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x49c>
   21cdc:	ldr	x0, [x29, #360]
   21ce0:	sub	w24, w28, #0x1
   21ce4:	mov	w1, #0x20                  	// #32
   21ce8:	mov	x25, #0x3e0                 	// #992
   21cec:	ldr	w22, [x0]
   21cf0:	add	x0, x26, #0x20
   21cf4:	umaddl	x24, w24, w1, x0
   21cf8:	lsl	w0, w22, #4
   21cfc:	add	x25, x25, w0, sxtw #4
   21d00:	b	21d1c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3354>
   21d04:	ldr	w1, [x26, #8]
   21d08:	ldr	x0, [x26], #32
   21d0c:	add	x0, x0, #0xa0
   21d10:	bl	ace0 <reg_store_release(unsigned int volatile*, unsigned int)>
   21d14:	cmp	x24, x26
   21d18:	b.eq	1ee64 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x49c>  // b.none
   21d1c:	ldr	x0, [x26, #16]
   21d20:	cbz	x0, 21d28 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3360>
   21d24:	str	x21, [x0]
   21d28:	ldr	w27, [x26, #24]
   21d2c:	cmp	w27, #0xf
   21d30:	b.hi	21d04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x333c>  // b.pmore
   21d34:	bl	15e30 <get_platform_phase_base>
   21d38:	cmp	x0, #0x0
   21d3c:	ccmp	w22, #0x5, #0x2, ne	// ne = any
   21d40:	b.hi	21d04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x333c>  // b.pmore
   21d44:	adds	x20, x0, x25
   21d48:	b.eq	21d04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x333c>  // b.none
   21d4c:	sbfiz	x27, x27, #4, #32
   21d50:	bl	bbe8 <get_sys_cnt_aicpu()>
   21d54:	ldr	x1, [x20, x27]
   21d58:	cmp	x0, x1
   21d5c:	b.cs	21d04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x333c>  // b.hs, b.nlast
   21d60:	str	x0, [x20, x27]
   21d64:	b	21d04 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x333c>
   21d68:	ldr	x8, [x29, #200]
   21d6c:	mov	x10, x6
   21d70:	mov	x16, x5
   21d74:	mov	x0, #0x0                   	// #0
   21d78:	mov	x1, #0x0                   	// #0
   21d7c:	mov	x18, #0x1                   	// #1
   21d80:	ldp	x13, x17, [x8, #64]
   21d84:	rbit	x3, x16
   21d88:	rbit	x4, x10
   21d8c:	clz	x3, x3
   21d90:	cmp	x10, #0x0
   21d94:	clz	x4, x4
   21d98:	add	w3, w3, #0x40
   21d9c:	csel	w3, w3, w4, eq	// eq = none
   21da0:	subs	x7, x10, #0x1
   21da4:	sub	w4, w3, #0x40
   21da8:	sub	w12, w3, #0x3e
   21dac:	sbc	x14, x16, xzr
   21db0:	cmp	w4, #0x0
   21db4:	lsl	x9, x18, x4
   21db8:	csel	x9, x9, xzr, ge	// ge = tcont
   21dbc:	lsl	x11, x18, x3
   21dc0:	csel	x11, xzr, x11, ge	// ge = tcont
   21dc4:	cmp	w12, #0x0
   21dc8:	lsl	x4, x18, x12
   21dcc:	add	w3, w3, #0x2
   21dd0:	csel	x4, x4, xzr, ge	// ge = tcont
   21dd4:	orr	x4, x4, x9
   21dd8:	fmov	d0, x4
   21ddc:	lsl	x3, x18, x3
   21de0:	csel	x3, xzr, x3, ge	// ge = tcont
   21de4:	orr	x3, x3, x11
   21de8:	cnt	v3.8b, v0.8b
   21dec:	fmov	d0, x3
   21df0:	and	x7, x10, x7
   21df4:	and	x14, x16, x14
   21df8:	and	x12, x13, x3
   21dfc:	and	x15, x17, x4
   21e00:	cnt	v2.8b, v0.8b
   21e04:	mov	x10, x7
   21e08:	mov	x16, x14
   21e0c:	orr	x12, x12, x15
   21e10:	cbnz	x12, 21e70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x34a8>
   21e14:	ldp	x12, x15, [x8, #48]
   21e18:	addv	b3, v3.8b
   21e1c:	addv	b2, v2.8b
   21e20:	and	x4, x15, x4
   21e24:	fmov	d0, x4
   21e28:	and	x3, x12, x3
   21e2c:	cnt	v1.8b, v0.8b
   21e30:	fmov	d0, x3
   21e34:	umov	w3, v3.b[0]
   21e38:	cnt	v0.8b, v0.8b
   21e3c:	umov	w4, v2.b[0]
   21e40:	addv	b1, v1.8b
   21e44:	and	x3, x3, #0xff
   21e48:	addv	b0, v0.8b
   21e4c:	add	w4, w3, w4, uxtb
   21e50:	umov	w12, v1.b[0]
   21e54:	umov	w3, v0.b[0]
   21e58:	and	x12, x12, #0xff
   21e5c:	add	w3, w12, w3, uxtb
   21e60:	cmp	w4, w3
   21e64:	b.ne	21e70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x34a8>  // b.any
   21e68:	orr	x0, x0, x11
   21e6c:	orr	x1, x1, x9
   21e70:	orr	x7, x7, x14
   21e74:	cbnz	x7, 21d84 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x33bc>
   21e78:	bic	x6, x6, x0
   21e7c:	bic	x5, x5, x1
   21e80:	b	1ed70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3a8>
   21e84:	ldr	x8, [x29, #200]
   21e88:	mov	x10, x6
   21e8c:	mov	x16, x5
   21e90:	mov	x0, #0x0                   	// #0
   21e94:	mov	x1, #0x0                   	// #0
   21e98:	mov	x18, #0x1                   	// #1
   21e9c:	ldp	x13, x17, [x8, #64]
   21ea0:	rbit	x3, x16
   21ea4:	rbit	x4, x10
   21ea8:	clz	x3, x3
   21eac:	cmp	x10, #0x0
   21eb0:	clz	x4, x4
   21eb4:	add	w3, w3, #0x40
   21eb8:	csel	w3, w3, w4, eq	// eq = none
   21ebc:	subs	x7, x10, #0x1
   21ec0:	sub	w4, w3, #0x40
   21ec4:	sub	w12, w3, #0x3f
   21ec8:	sbc	x14, x16, xzr
   21ecc:	cmp	w4, #0x0
   21ed0:	lsl	x9, x18, x4
   21ed4:	csel	x9, x9, xzr, ge	// ge = tcont
   21ed8:	lsl	x11, x18, x3
   21edc:	csel	x11, xzr, x11, ge	// ge = tcont
   21ee0:	cmp	w12, #0x0
   21ee4:	lsl	x4, x18, x12
   21ee8:	add	w3, w3, #0x1
   21eec:	csel	x4, x4, xzr, ge	// ge = tcont
   21ef0:	orr	x4, x4, x9
   21ef4:	fmov	d0, x4
   21ef8:	lsl	x3, x18, x3
   21efc:	csel	x3, xzr, x3, ge	// ge = tcont
   21f00:	orr	x3, x3, x11
   21f04:	cnt	v3.8b, v0.8b
   21f08:	fmov	d0, x3
   21f0c:	and	x7, x10, x7
   21f10:	and	x14, x16, x14
   21f14:	and	x12, x13, x3
   21f18:	and	x15, x17, x4
   21f1c:	cnt	v2.8b, v0.8b
   21f20:	mov	x10, x7
   21f24:	mov	x16, x14
   21f28:	orr	x12, x12, x15
   21f2c:	cbnz	x12, 21f8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x35c4>
   21f30:	ldp	x12, x15, [x8, #48]
   21f34:	addv	b3, v3.8b
   21f38:	addv	b2, v2.8b
   21f3c:	and	x4, x15, x4
   21f40:	fmov	d0, x4
   21f44:	and	x3, x12, x3
   21f48:	cnt	v1.8b, v0.8b
   21f4c:	fmov	d0, x3
   21f50:	umov	w3, v3.b[0]
   21f54:	cnt	v0.8b, v0.8b
   21f58:	umov	w4, v2.b[0]
   21f5c:	addv	b1, v1.8b
   21f60:	and	x3, x3, #0xff
   21f64:	addv	b0, v0.8b
   21f68:	add	w4, w3, w4, uxtb
   21f6c:	umov	w12, v1.b[0]
   21f70:	umov	w3, v0.b[0]
   21f74:	and	x12, x12, #0xff
   21f78:	add	w3, w12, w3, uxtb
   21f7c:	cmp	w4, w3
   21f80:	b.ne	21f8c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x35c4>  // b.any
   21f84:	orr	x0, x0, x11
   21f88:	orr	x1, x1, x9
   21f8c:	orr	x7, x7, x14
   21f90:	cbnz	x7, 21ea0 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x34d8>
   21f94:	bic	x6, x6, x0
   21f98:	bic	x5, x5, x1
   21f9c:	b	1ed70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3a8>
   21fa0:	ldr	x0, [x29, #120]
   21fa4:	mov	x12, x6
   21fa8:	ldr	x10, [x29, #200]
   21fac:	mov	x14, x5
   21fb0:	mov	x1, #0x0                   	// #0
   21fb4:	mov	x15, #0x1                   	// #1
   21fb8:	ldr	x16, [x0, #4736]
   21fbc:	ldr	x17, [x0, #4744]
   21fc0:	mov	x0, #0x0                   	// #0
   21fc4:	rbit	x3, x14
   21fc8:	rbit	x4, x12
   21fcc:	clz	x3, x3
   21fd0:	cmp	x12, #0x0
   21fd4:	clz	x4, x4
   21fd8:	add	w3, w3, #0x40
   21fdc:	csel	w3, w3, w4, eq	// eq = none
   21fe0:	subs	x4, x12, #0x1
   21fe4:	sub	w7, w3, #0x40
   21fe8:	sbc	x13, x14, xzr
   21fec:	cmp	w7, #0x0
   21ff0:	lsl	x3, x15, x3
   21ff4:	lsl	x11, x15, x7
   21ff8:	csel	x11, x11, xzr, ge	// ge = tcont
   21ffc:	fmov	d0, x11
   22000:	csel	x3, xzr, x3, ge	// ge = tcont
   22004:	and	x4, x12, x4
   22008:	and	x13, x14, x13
   2200c:	cnt	v3.8b, v0.8b
   22010:	fmov	d0, x3
   22014:	and	x7, x3, x16
   22018:	and	x8, x11, x17
   2201c:	mov	x12, x4
   22020:	cnt	v2.8b, v0.8b
   22024:	mov	x14, x13
   22028:	orr	x7, x7, x8
   2202c:	cbnz	x7, 2208c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x36c4>
   22030:	ldp	x7, x8, [x10, #48]
   22034:	addv	b3, v3.8b
   22038:	addv	b2, v2.8b
   2203c:	and	x8, x8, x11
   22040:	fmov	d0, x8
   22044:	and	x7, x7, x3
   22048:	cnt	v1.8b, v0.8b
   2204c:	fmov	d0, x7
   22050:	umov	w7, v3.b[0]
   22054:	cnt	v0.8b, v0.8b
   22058:	umov	w8, v2.b[0]
   2205c:	addv	b1, v1.8b
   22060:	and	x7, x7, #0xff
   22064:	addv	b0, v0.8b
   22068:	add	w8, w7, w8, uxtb
   2206c:	umov	w9, v1.b[0]
   22070:	umov	w7, v0.b[0]
   22074:	and	x9, x9, #0xff
   22078:	add	w7, w9, w7, uxtb
   2207c:	cmp	w8, w7
   22080:	b.ne	2208c <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x36c4>  // b.any
   22084:	orr	x0, x0, x3
   22088:	orr	x1, x1, x11
   2208c:	orr	x4, x4, x13
   22090:	cbnz	x4, 21fc4 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x35fc>
   22094:	bic	x6, x6, x0
   22098:	bic	x5, x5, x1
   2209c:	b	1ed70 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3a8>
   220a0:	ldr	x10, [x29, #200]
   220a4:	mov	x18, x6
   220a8:	mov	x22, x5
   220ac:	mov	x0, #0x0                   	// #0
   220b0:	mov	x1, #0x0                   	// #0
   220b4:	mov	x12, #0x1                   	// #1
   220b8:	ldp	x13, x17, [x10, #64]
   220bc:	rbit	x3, x22
   220c0:	rbit	x4, x18
   220c4:	clz	x3, x3
   220c8:	cmp	x18, #0x0
   220cc:	clz	x4, x4
   220d0:	add	w3, w3, #0x40
   220d4:	csel	w3, w3, w4, eq	// eq = none
   220d8:	subs	x14, x18, #0x1
   220dc:	sub	w4, w3, #0x40
   220e0:	sub	w15, w3, #0x3e
   220e4:	sbc	x8, x22, xzr
   220e8:	add	w7, w3, #0x2
   220ec:	cmp	w4, #0x0
   220f0:	sub	w16, w3, #0x3f
   220f4:	lsl	x9, x12, x4
   220f8:	csel	x9, x9, xzr, ge	// ge = tcont
   220fc:	lsl	x11, x12, x3
   22100:	csel	x11, xzr, x11, ge	// ge = tcont
   22104:	cmp	w15, #0x0
   22108:	lsl	x4, x12, x15
   2210c:	lsl	x7, x12, x7
   22110:	csel	x4, x4, xzr, ge	// ge = tcont
   22114:	csel	x7, xzr, x7, ge	// ge = tcont
   22118:	cmp	w16, #0x0
   2211c:	add	w3, w3, #0x1
   22120:	lsl	x15, x12, x16
   22124:	csel	x15, x15, xzr, ge	// ge = tcont
   22128:	and	x14, x18, x14
   2212c:	orr	x4, x4, x15
   22130:	lsl	x3, x12, x3
   22134:	orr	x4, x4, x9
   22138:	csel	x3, xzr, x3, ge	// ge = tcont
   2213c:	fmov	d0, x4
   22140:	orr	x3, x7, x3
   22144:	orr	x3, x3, x11
   22148:	and	x8, x22, x8
   2214c:	cnt	v3.8b, v0.8b
   22150:	fmov	d0, x3
   22154:	and	x7, x13, x3
   22158:	and	x15, x17, x4
   2215c:	cnt	v2.8b, v0.8b
   22160:	mov	x18, x14
   22164:	mov	x22, x8
   22168:	orr	x7, x7, x15
   2216c:	cbnz	x7, 221cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3804>
   22170:	ldp	x7, x15, [x10, #48]
   22174:	addv	b3, v3.8b
   22178:	addv	b2, v2.8b
   2217c:	and	x4, x15, x4
   22180:	fmov	d0, x4
   22184:	and	x3, x7, x3
   22188:	cnt	v1.8b, v0.8b
   2218c:	fmov	d0, x3
   22190:	umov	w4, v3.b[0]
   22194:	cnt	v0.8b, v0.8b
   22198:	umov	w3, v2.b[0]
   2219c:	addv	b1, v1.8b
   221a0:	and	x4, x4, #0xff
   221a4:	addv	b0, v0.8b
   221a8:	add	w3, w4, w3, uxtb
   221ac:	umov	w7, v1.b[0]
   221b0:	umov	w4, v0.b[0]
   221b4:	and	x7, x7, #0xff
   221b8:	add	w4, w7, w4, uxtb
   221bc:	cmp	w4, w3
   221c0:	b.ne	221cc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3804>  // b.any
   221c4:	orr	x0, x0, x11
   221c8:	orr	x1, x1, x9
   221cc:	orr	x8, x14, x8
   221d0:	cbnz	x8, 220bc <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x36f4>
   221d4:	b	1ed68 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x3a0>
   221d8:	stp	x7, x6, [x29, #368]
   221dc:	stp	x5, x4, [x29, #384]
   221e0:	b	21304 <simpler::hbg::prg::Executor::schedule(Runtime&, unsigned int)+0x293c>
   221e4:	nop
