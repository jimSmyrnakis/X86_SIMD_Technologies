.model flat,c

.code
MMX_Shift proc
	push ebp
	mov ebp , esp
	push ebx
	push esi
	push edi

	xor eax , eax
	mov edx , [ebp + 16]; mov operation index
	cmp edx , MMXShiftOperationCount
	jae BadState
	add eax , 1 ; eax is true , means succesfull 

	movq mm0 , qword ptr [ebp +  8] ; load a
	movd mm1 , dword ptr [ebp + 20] ; load count
	jmp [MMXShiftOperation + edx * 4]

MMX_SHLL_WORD:
	psllw mm0 , mm1
	jmp MMX_SHIFT_END

MMX_SHRL_WORD:
	psrlw mm0 , mm1
	jmp MMX_SHIFT_END

MMX_SHLA_WORD:
	pxor mm0,mm0
	;pslaw mm0 , mm1 ; for feature implementations
	jmp MMX_SHIFT_END

MMX_SHRA_WORD:
	psraw mm0 , mm1
	jmp MMX_SHIFT_END



MMX_SHLL_DWORD:
	pslld mm0 , mm1
	jmp MMX_SHIFT_END

MMX_SHRL_DWORD:
	psrld mm0 , mm1
	jmp MMX_SHIFT_END

MMX_SHLA_DWORD:
	pxor mm0,mm0
	;pslad mm0 , mm1 ; for feature implementation
	jmp MMX_SHIFT_END

MMX_SHRA_DWORD:
	psrad mm0 , mm1
	jmp MMX_SHIFT_END



MMX_SHIFT_END:
	mov edx , [ebp + 24]; ptr of result
	movq qword ptr [edx] , mm0
	emms

	jmp quit
BadState: 
	xor eax , eax
	pxor mm0,mm0

quit:
	pop edi
	pop esi
	pop ebx
	mov esp , ebp
	pop ebp
	ret

	align 4
MMXShiftOperation : 
	dword MMX_SHLL_WORD	
	dword MMX_SHRL_WORD	
	dword MMX_SHLA_WORD	
	dword MMX_SHRA_WORD	

	dword MMX_SHLL_DWORD	
	dword MMX_SHRL_DWORD	
	dword MMX_SHLA_DWORD	
	dword MMX_SHRA_DWORD	

MMXShiftOperationCount equ ($-MMXShiftOperation) / sizeof dword
MMX_Shift endp
end