.model flat , c
.const
	align 16 ; must for vector packed sse data , otherwise exception will generated from the processor :(
	ABS_SPFP_MASK dword 7FFFFFFFh ; 32 bit (sign 31 bit, fraction , eponent in compliments of 2)
	align 16 ; for example remove this line and you will see an exception generated 
	ABS_DPFP_MASK qword 7FFFFFFFFFFFFFFFh ; 64 bit 
	;even scalar sse spfp and dpfp dont need any 16 byte alligment the commands andps and andpd are actualy
	;packed vector sse logicals operations , so operands on memory must be allign . 
;sum array defs of floats
Ssum			equ 0
Ssub			equ 4
Smul			equ 8
Sdiv			equ 12
Smin			equ 16
Smax			equ 20
Sabs			equ 24
Ssqrt_abs		equ 28 

;sum array defs of doubles
Dsum			equ 0
Dsub			equ 8
Dmul			equ 16
Ddiv			equ 24
Dmin			equ 32
Dmax			equ 40
Dabs			equ 48
Dsqrt_abs		equ 56 

.code
SSE_ScalarSimpleMaths_SPFP proc
	push ebp 
	mov ebp , esp
	push ebx
	push edi 
	push esi

	movss xmm0 , real4 ptr [ebp +  8]
	movss xmm1 , real4 ptr [ebp + 12]
	mov eax , [ebp + 16] ; ptr to c[8]

	;c[0] is the sum
	movss xmm2 , xmm0
	addss xmm2 , xmm1
	movss real4 ptr [eax + Ssum] , xmm2
	;c[1] is the sub
	movss xmm3 , xmm0
	subss xmm3 , xmm1
	movss real4 ptr [eax + Ssub] , xmm3
	;c[2] is the mul
	movss xmm4 , xmm0
	mulss xmm4 , xmm1
	movss real4 ptr [eax + Smul] , xmm4
	;c[3] is the div
	movss xmm5 , xmm0
	divss xmm5 , xmm1
	movss real4 ptr [eax + Sdiv] , xmm5
	;c[4] is the min
	movss xmm6 , xmm0
	minss xmm6 , xmm1
	movss real4 ptr [eax + Smin] , xmm6
	;c[5] is the max
	movss xmm7 , xmm0
	maxss xmm7 , xmm1
	movss real4 ptr [eax + Smax] , xmm7
	;c[6] is the abs(b)
	andps xmm1 , real4 ptr [ABS_SPFP_MASK]
	movss real4 ptr [eax + Sabs] , xmm1
	;c[7] is the sqrt(abs(b))
	sqrtss xmm2 , xmm1 
	movss real4 ptr [eax + Ssqrt_abs] , xmm2

	pop esi
	pop edi 
	pop ebx
	mov esp , ebp
	pop ebp
	ret 
SSE_ScalarSimpleMaths_SPFP endp

SSE_ScalarSimpleMaths_DPFP proc
	push ebp 
	mov ebp , esp
	push ebx
	push edi 
	push esi

	movsd xmm0 , real8 ptr [ebp +  8]
	movsd xmm1 , real8 ptr [ebp + 16]
	mov eax , [ebp + 24] ; ptr to c[8]

	;c[0] is the sum
	movsd xmm2 , xmm0
	addsd xmm2 , xmm1
	movsd real8 ptr [eax + Dsum] , xmm2
	;c[1] is the sub
	movsd xmm3 , xmm0
	subsd xmm3 , xmm1
	movsd real8 ptr [eax + Dsub] , xmm3
	;c[2] is the mul
	movsd xmm4 , xmm0
	mulsd xmm4 , xmm1
	movsd real8 ptr [eax + Dmul] , xmm4
	;c[3] is the div
	movsd xmm5 , xmm0
	divsd xmm5 , xmm1
	movsd real8 ptr [eax + Ddiv] , xmm5
	;c[4] is the min
	movsd xmm6 , xmm0
	minsd xmm6 , xmm1
	movsd real8 ptr [eax + Dmin] , xmm6
	;c[5] is the ma
	movsd xmm7 , xmm0
	maxsd xmm7 , xmm1
	movsd real8 ptr [eax + Dmax] , xmm7
	;c[6] is the abs(b)
	andpd xmm1 , real8 ptr [ABS_DPFP_MASK]
	movsd real8 ptr [eax + Dabs] , xmm1
	;c[7] is the sqrt(abs(b))
	sqrtsd xmm2 , xmm1 
	movsd real8 ptr [eax + Dsqrt_abs] , xmm2

	pop esi
	pop edi 
	pop ebx
	mov esp , ebp
	pop ebp
	ret 
SSE_ScalarSimpleMaths_DPFP endp
end