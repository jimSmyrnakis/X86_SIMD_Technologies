.model flat , c

.const
MinValPackedQ byte 0ffh , 0ffh , 0ffh, 0ffh , 0ffh , 0ffh , 0ffh , 0ffh
MaxValPackedQ byte 0    , 0    , 0   , 0    , 0    , 0    , 0    , 0

.code
 extern NMIN:dword               ;Minimum size of array


MMX_MinMax proc
	push ebp 
	mov ebp , esp
	push ebx
	;if ((n < NMIN) || ((n & 0x0f) != 0))
    ;    return false;
	mov eax , [ebp + 12]; load n
	cmp eax , dword ptr[NMIN]
	jl BadState
	test eax , 0fh 
	jnz BadState ; is it multiple of 16 byte blocks the number of total elements
	mov ecx , eax
	; this means that we will need to save 16 min and 16 max values so here we go
	movq mm4 , qword ptr[MinValPackedQ]
	movq mm6 , mm4
	; mm4:mm6 the 16 byte min values
	movq mm5 , qword ptr[MaxValPackedQ]
	movq mm7 , mm5
	; mm7:mm5 the 16 byte max values
	; load now the array base address to edx
	mov edx , dword ptr[ebp + 8] ;
	shr ecx , 4 ; divide ecx by 16 to take the number of total 16 byte blocks 
@@: 
	;for every iteration we will do caculations on a 16 byte block instead of byte to byte
	dec ecx 
	cmp ecx , 0
	jle @F
	;use ebx because may effective address doesnt work on packed mmx instructions :(
	mov ebx , ecx
	shl ebx , 4
	add ebx , edx

	movq mm0 , qword ptr[ebx + 0] ; first 8 bytes
	movq mm1 , qword ptr[ebx + 8] ; second 8 bytes
	;of the total block are now loaded on the mm1 and mm0
	pminub mm4 , mm0
	pminub mm6 , mm1
	; mm4 and mm6 have the total 16 min values on this iteration
	pmaxub mm5 , mm0
	pmaxub mm7 , mm1
	; mm5 and mm7 have the total 16 max values on this iteration


	jmp @B
@@:
	; after the above iterations we will have the total 16 min and total 16 max values
	; on mm4:mm6 (16 min) , mm5:mm7 (16 max) , now we have to find the max and min value
	; on these
	pminub mm6 , mm4 ; find the min 8 values
	; now we want to find the 4 min values
	pshufw mm0 , mm6 , 00001110b ; mm0 have 4 high bytes of the mm6
	;mm0 = XX,XX,mm6_3 , mm6_2 
	pminub mm6 , mm0 ; find the min 4 values
	; now we want to find the 2 min values
	pshufw mm0 , mm6 , 00000001b ; 
	; mm0 = XX,XX,XX,mm6_1
	pminub mm6 , mm0 ; find the min 2 values
	pextrw eax , mm6 , 0 ; starting from word 0
	;now find the min value
	cmp al , ah
	jle @F
	xchg al , ah ; if al is bigger than ah , swap content
@@:
	; now al is the min value
	;time to do the ame for the maximum value
	pmaxub mm7, mm5
	pshufw mm0 , mm7 , 00001110b
	pmaxub mm7 , mm0
	pshufw mm0 , mm7 , 00000001b
	pmaxub mm7 , mm0
	pextrw edx , mm7 , 0
	;now find the max value
	cmp dh , dl
	jle @F
	xchg dh , dl ; swap contents so dl have the maximum one 

	
@@:

	;now al have min and dl have max values
	; so lets save them 
	mov ecx , [ebp + 16]; for min ptr
	mov byte ptr[ecx] , al
	mov ecx , [ebp + 20]; for max ptr
	mov byte ptr[ecx] , dl


	xor eax , eax
	add eax , 1
	jmp quit
BadState:
	xor eax , eax

quit:
	emms
	pop ebx
	mov esp , ebp
	pop ebp
	ret 
MMX_MinMax endp
end
