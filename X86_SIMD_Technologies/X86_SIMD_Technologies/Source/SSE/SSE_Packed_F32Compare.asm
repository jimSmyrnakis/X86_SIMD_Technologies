.model flat , c

.code
;extern "C" void SSE_Packed_F32compare(XmmValue* a, XmmValue* b, XmmValue c[8]);
;order of compire is
; 0 EQ
; 1 LT
; 2 LE
; 3 UNORD
; 4 NEQ
; 5 NLT
; 6 NLE
; 7 ORD

SSE_EQ     equ 0
SSE_LT     equ 1
SSE_LE     equ 2
SSE_UNORD  equ 3
SSE_NEQ    equ 4
SSE_NLT    equ 5
SSE_NLE    equ 6
SSE_ORD    equ 7
 
SSE_Packed_F32Compare proc
	push ebp
	mov ebp , esp
	push ebx

	mov eax , dword ptr [ebp + 8 ] ; &a
	mov ecx , dword ptr [ebp + 12] ; &b
	mov edx , dword ptr [ebp + 16] ; &c
	
	movaps xmm0 , real4 ptr [eax] ; *a packed 4 floats
	movaps xmm1 , real4 ptr [ecx] ; *b packed 4 floats

	;equal
	xor ebx , ebx
	add ebx , SSE_EQ * 16
	add ebx , edx
	movaps xmm2 , xmm0
	cmpps xmm2 , xmm1 , SSE_EQ ; compare packed single-precision floating-point values for equality
	movaps real4 ptr[ebx] , xmm2

	;less than
	xor ebx , ebx
	add ebx , SSE_LT * 16
	add ebx , edx
	movaps xmm3 , xmm0
	cmpps xmm3 , xmm1 , SSE_LT ; compare packed single-precision floating-point values for less-than
	movaps real4 ptr[ebx] , xmm3

	;less than or equal
	xor ebx , ebx
	add ebx , SSE_LE * 16
	add ebx , edx
	movaps xmm4 , xmm0
	cmpps xmm4 , xmm1 , SSE_LE ; compare packed single-precision floating-point values for less-than-or-equal
	movaps real4 ptr[ebx] , xmm4

	;unordered
	xor ebx , ebx
	add ebx , SSE_UNORD * 16
	add ebx , edx
	movaps xmm5 , xmm0
	cmpps xmm5 , xmm1 , SSE_UNORD ; compare packed single-precision floating-point values for unordered
	movaps real4 ptr[ebx] , xmm5

	;not equal
	xor ebx , ebx
	add ebx , SSE_NEQ * 16
	add ebx , edx
	movaps xmm6 , xmm0
	cmpps xmm6 , xmm1 , SSE_NEQ ; compare packed single-precision floating-point values for not equal
	movaps real4 ptr[ebx] , xmm6

	;not less than
	xor ebx , ebx
	add ebx , SSE_NLT * 16
	add ebx , edx
	movaps xmm7 , xmm0
	cmpps xmm7 , xmm1 , SSE_NLT ; compare packed single-precision floating-point values for not less-than
	movaps real4 ptr[ebx] , xmm7

	;not less than or equal
	xor ebx , ebx
	add ebx , SSE_NLE * 16
	add ebx , edx
	movaps xmm3 , xmm0
	cmpps xmm3 , xmm1 , SSE_NLE ; compare packed single-precision floating-point values for not less-than-or-equal
	movaps real4 ptr[ebx] , xmm3

	;ordered
	xor ebx , ebx
	add ebx , SSE_ORD * 16
	add ebx , edx
	movaps xmm2 , xmm0
	cmpps xmm2 , xmm1 , SSE_ORD ; compare packed single-precision floating-point values for ordered
	movaps real4 ptr[ebx] , xmm2


	pop ebx
	mov esp , ebp
	pop ebp 
	ret
SSE_Packed_F32Compare endp

end