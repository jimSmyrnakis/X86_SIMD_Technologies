.model flat , c
.code

MMX_Add proc
	push ebp
	mov ebp , esp 
	push ebx
	push esi
	push edi
	
	mov eax , [ebp + 24]; addition operation
	cmp eax , OperationTableCount
	jae BadAddOperation ; if operation is out of range, jump to error handling

	movq mm0 , [ebp + 8] ; load first operand 'a'
	movq mm1 , [ebp + 16] ; load second operand 'b'
	jmp [OperationTable + eax * 4] ; jump to the specific operation]

MMX_ADD_BYTE_WRAP:
	; MMX addition with byte wrap
	paddb mm0, mm1 ; perform addition with wrap
	jmp endOfOperation
	
MMX_ADD_SBYTE_SATURATE:
	; MMX addition with signed byte saturation
	paddsb mm0, mm1 ; perform addition with signed saturation
	jmp endOfOperation

MMX_ADD_UBYTE_SATURATE:
	; MMX addition with unsigned byte saturation
	paddusb mm0, mm1 ; perform addition with unsigned saturation
	jmp endOfOperation

MMX_ADD_WORD_WRAP:
	; MMX addition with word wrap
	paddw mm0, mm1 ; perform addition with wrap
	jmp endOfOperation

MMX_ADD_SWORD_SATURATE:
	; MMX addition with signed word saturation
	paddsw mm0, mm1 ; perform addition with signed saturation
	jmp endOfOperation

MMX_ADD_UWORD_SATURATE:
	; MMX addition with unsigned word saturation
	paddusw mm0, mm1 ; perform addition with unsigned saturation
	jmp endOfOperation

MMX_ADD_DWORD_WRAP:
	; MMX addition with dword wrap
	paddd mm0, mm1 ; perform addition with wrap
	jmp endOfOperation

MMX_ADD_SDWORD_SATURATE: ; READ ME ==> For the future implementations
	; MMX addition with signed dword saturation
	;paddsd mm0, mm1 ; perform addition with signed saturation
	jmp endOfOperation

MMX_ADD_UDWORD_SATURATE: ; READ ME ==> For the future implementations
	; MMX addition with unsigned dword saturation
	;paddusd mm0, mm1 ; perform addition with unsigned saturation
	jmp endOfOperation

BadAddOperation:
	; handle bad operation case
	pxor mm0, mm0 ; clear mm0 to indicate error
	jmp endOfOperation

endOfOperation:
	; this is where we end the operation
	movd eax , mm0 ; move result to eax
	pshufw mm2 , mm0 , 01001110b ; 10 ==> word2 of mm0 , 11 ==> word3 of mm0 , 01 ==> word0 of mm0 , 00 ==> word1 of mm0 
	movd edx , mm2 ; move result to edx (for 64-bit compatibility)
	;for 64 bit returns , the c calling conversion (ABI) requires us to return the result in edx:eax
	emms ; empty MMX state to avoid issues with future MMX operations , basicly sse/sse2/x87 all uses 
	;xmm registers and MMX uses mm registers, so we need to clear the MMX state to be possible x87,sse,sse2 operations 
	;after this point
	jmp quit

	; anything goes rong comes here before leaving
quit:
	
	pop edi
	pop esi
	pop ebx
	mov esp , ebp
	pop ebp
	ret 


		align 4
OperationTable: 
		dword MMX_ADD_BYTE_WRAP		, MMX_ADD_SBYTE_SATURATE	, MMX_ADD_UBYTE_SATURATE	
		dword MMX_ADD_WORD_WRAP		, MMX_ADD_SWORD_SATURATE	, MMX_ADD_UWORD_SATURATE	
		dword MMX_ADD_DWORD_WRAP	, MMX_ADD_SDWORD_SATURATE	, MMX_ADD_UDWORD_SATURATE

OperationTableCount equ ($ - OperationTable) / sizeof dword



MMX_Add endp
end