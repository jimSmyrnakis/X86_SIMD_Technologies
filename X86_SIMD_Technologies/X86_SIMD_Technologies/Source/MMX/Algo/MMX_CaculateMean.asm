.model flat , c

.code
 extern NMIN:dword               ;Minimum size of array
 extern NMAX:dword               ;Maximum size of array

MMX_CaculateMean proc
	push ebp
	mov ebp , esp
	push ebx
	push esi
	push edi

	;if ((n < NMIN) || ((n & 0x0f) != 0))
    ;    return false;
	mov eax , [ebp + 12]; load n
	cmp eax , dword ptr[NMIN]
	jl BadState
	test eax , 0fh 
	jnz BadState ; is it multiple of 16 byte blocks the number of total elements
	mov ecx , eax
	mov edx , eax

	;initiallization
	mov eax , [ebp + 8] ; load the array base address
	shr ecx , 4 ; divide ecx by 16 to take the number of total 16 byte blocks
	pxor mm4 , mm4 ; clear mm4 for temporary
	pxor mm5 , mm5 ; clear mm5 for temporary
	;mm5:mm4 will be used to store the 16 byte block summary to 4 dwords (2:2 dwords)
	pxor mm7 , mm7 ; clear mm7 for using it on byte/word to word/dword conversion


@@:
	dec ecx
	cmp ecx , 0
	jl @F
	

	;use ebx because may effective address doesnt work on packed mmx instructions :(
	mov ebx , ecx
	shl ebx , 4
	add ebx , eax
	;load 16 byte block :)
	movq mm0 , qword ptr[ebx + 0] ; first 8 bytes
	movq mm1 , qword ptr[ebx + 8] ; second 8 bytes
	movq mm2 , mm0 ; copy mm0 to mm2
	movq mm3 , mm1 ; copy mm1 to mm3
	;mm3:mm2 are the 16 byte block too as mm1:mm0

	;convert bytes to words
	punpcklbw mm0,mm7 
    punpcklbw mm1,mm7
    punpckhbw mm2,mm7
    punpckhbw mm3,mm7
	paddw mm0,mm2 ; 
	paddw mm1,mm3 ; 
	paddw mm0,mm1 ; mm0 = 16 byte block summary to 4 words 

	;save temporary result to mm1
	movq mm1 , mm0 ; copy the result to mm1 for further processing

	;convert 4 words to 4 dwords
	punpcklwd mm0 , mm7 ; 2 lo dwords
	punpckhwd mm1 , mm7 ; 2 hi dwords
	paddd mm4 , mm0 ; mm4 = 2 lo dwords total summary
	paddd mm5 , mm1 ; mm5 = 2 hi dwords total summary

	jmp @B
@@:

	; after the above iterations we will have the total 4 dwords summary
	; we need to add them to get the final summary in a dword
	paddd mm4 , mm5 ; mm4 = 2 dwords total summary
	;reverse the order of the dwords on mm0 so we can have the final summary just 2 times
	pshufw mm0 , mm4 , 01001110b ; mm0 = [dword0 , dword1] mm4 = [dword1 , dword0]
	;now just add them
	paddd mm0 , mm4;
	;mm0 has the total summary 
	movd eax , mm0 ; move the result to eax
	;save sum result
	mov ebx , dword ptr[ebp + 16] ; ptr to sum
	mov dword ptr[ebx] , eax
	; now reset the mmx state so x87 fpu can be used
	emms ; reset mmx state

	;read n 
	;save first the summary to x87 fpu
	fild dword ptr[ebx] ; load the summary to x87 fpu
	;now save the n to x87 fpu
	fild dword ptr[ebp + 12] ; load n to x87 fpu
	fdivp ; ; divide the summary by n
	mov ebx , dword ptr[ebp + 20] ; ptr to mean
	
	fstp real8 ptr[ebx]
	;st0 , st1 ,st2,st3,st4,st5,st6,st7
	xor eax , eax
	add eax , 1
	jmp quit
BadState: 
	xor eax , eax

quit:
	pop edi
	pop esi
	pop ebx
	mov esp , ebp
	pop ebp
	ret
MMX_CaculateMean endp
end