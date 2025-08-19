.model flat , c

 ; This structure must agree with the structure thats defined
 ; in file SseScalarFloatingPointParallelograms.cpp.
 PARALLELOGRAMD   struct
 A       real8 ?
 B       real8 ?
 Alpha   real8 ?
 Beta    real8 ?
 H       real8 ?
 Area    real8 ?
 P       real8 ?
 Q       real8 ?
 BadVal  byte ?
 Pad     byte 7 dup(?)
 PARALLELOGRAMD   ends

  ; Constant values used by function
.const
 public SizeofPdataX86_
 r8_2p0      real8 2.0
 r8_180p0    real8 180.0
 r8_MinusOne real8 -1.0
 SizeofPdataX86_ dword size PARALLELOGRAMD


.code
 extern sin:proc, cos:proc
 extern DegToRad:real8

SSE_SPFP_Parallelograms proc
	push ebp
	mov ebp , esp
	push ebx
	push esi
	push edi

	; Load arguments and validate n
	
	mov esi,[ebp+8]                     ;ebx = pdata
	mov edi,[ebp+12]                    ;ecx = n
	cmp edi,0
	jle Quit                            ;jump if n <= 

	;create a loop
@@:
	dec edi
	cmp edi , 0
	jl @F ; jump if count is less than zero
	mov ebx , esi ; eax = pdata array base
	mov edx , edi ; edx = index (count)
	imul edx , sizeof PARALLELOGRAMD ; multiply index by size of PARALLELOGRAMD
	add ebx , edx ; eax = address of current parallelogram
	; effective address of the current parallelogram is now in eax because sse does not support
	; in all cases 
	
	;now we caculate for each parallelogram but first we need to load the struct elements A,B and alpha
	;and test them for validity
	movsd xmm0 , real8 ptr [ebx + PARALLELOGRAMD.A    ] ; load A
	movsd xmm1 , real8 ptr [ebx + PARALLELOGRAMD.B    ] ; load B
	movsd xmm2 , real8 ptr [ebx + PARALLELOGRAMD.Alpha] ; load Alpha
	;validate A, B and alpha
	xorpd xmm3, xmm3 ; xmm3 = 0.0
	ucomisd xmm0 , xmm3 ; compare A with 0.0 even if they are NaN dont generate exception
	;unordered compare for scalar double floating point
	jp InvalidParallilogram ; if is unordered jump to InvalidParallilogram
	jbe InvalidParallilogram ; if A <= 0.0 jump to InvalidParallilogram
	ucomisd xmm1 , xmm3 ; compare B with 0.0
	jp InvalidParallilogram ; if is unordered jump to InvalidParallilogram
	jbe InvalidParallilogram ; if B <= 0.0 jump to InvalidParallilogram
	;before validating alpha we need to load 180.0 to xmm4
	movsd xmm4 , r8_180p0 ; load 180.0 to xmm4
	ucomisd xmm2 , xmm3 ; compare Alpha with 0.0
	jp InvalidParallilogram ; if is unordered jump to InvalidParallilogram
	jbe InvalidParallilogram ; if Alpha <= 0.0 jump to InvalidParallilogram
	ucomisd xmm2 , xmm4 ; compare Alpha with 180.0
	jp InvalidParallilogram ; if is unordered jump to InvalidParallilogram
	jae InvalidParallilogram ; if Alpha >= 180.0 jump to InvalidParallilogram
	;if we reach here then A, B and Alpha are valid

	;==============================================================================
	;==============================================================================
	;===============================================================================
	;Here computations for each element of the parallelogram are done
	; Compute First Beta
    subsd xmm4,xmm2                         ;Beta = 180.0 - Alpha
    movsd real8 ptr [ebx + PARALLELOGRAMD.Beta],xmm4   ;Save Beta
	; Convert Alpha to radians
	movsd xmm4 , real8 ptr [ DegToRad ]; load conversion factor from degrees to radians
	mulsd xmm2 , xmm4 ; xmm2 = Alpha in radians
	; Now only xmm0, xmm1 and xmm2 are on interest for us 
	; but we will use xmm3 and xmm4 for result from sin and cos
	; we need only sin of Alpha and cos of A 
	; using the sin and cos functions provided from the C library
	
	;we cant use push directly because the xmm0 , xmm2 are sse instructions
	;that means we need to do that manually
	;WARNING WARNING WARNING , in my version of windows the sin and cos functions
	;using sse instructions and so i decide to use the FPU instructions instead for sin
	; cos (Thanks Winodows !!!) 
	sub esp , 16
	movsd real8 ptr [esp] , xmm2 ; store Alpha in radians on the stack
	fld real8 ptr [esp] ; load Alpha in radians to the FPU stack
	fsincos ; calculate cos(Alpha) , sin(Alpha) using FPU
	fstp real8 ptr [esp] ; store result in the stack
	fstp real8 ptr [esp + 8] ; store result in the stack
    movsd xmm4 , real8 ptr [esp] ; load cos(Alpha) to xmm4
	movsd xmm3 , real8 ptr [esp + 8] ; load sin(Alpha) to xmm3
	add esp , 16 ; clean up the stack

	;After all these calculations we have the following values in xmm0, xmm1, xmm2, xmm3 and xmm4:
	; xmm0 = A
	; xmm1 = B
	; xmm2 = Alpha in radians
	; xmm3 = sin(Alpha)
	; xmm4 = cos(Alpha)

	;The rest computations are done using these values 

	;H = A * sin(Alpha)
	movsd xmm5 , xmm0 ; xmm5 = A
	mulsd xmm5 , xmm3 ; xmm5 = A * sin(Alpha)
	movsd real8 ptr [ebx + PARALLELOGRAMD.H] , xmm5 ; store H

	;Area = A * B * sin(Alpha) = B * H
	movsd xmm6 , xmm1 ; xmm6 = B
	mulsd xmm6 , xmm5 ; xmm6 = B * H
	movsd real8 ptr [ebx + PARALLELOGRAMD.Area] , xmm6 ; store Area

	;now we just need A^2 and B^2 and 2ABCos(a) For P and Q
	movsd xmm5 , xmm0 ; xmm5 = A
	mulsd xmm5 , xmm5 ; xmm5 = A^2
	movsd xmm6 , xmm1 ; xmm6 = B
	mulsd xmm6 , xmm6 ; xmm6 = B^2
	addsd xmm5 , xmm6 ; xmm5 = A^2 + B^2
	
	
	movsd xmm6 , xmm0 ; xmm6 = A
	mulsd xmm6 , xmm1 ; xmm6 = A * B
	mulsd xmm6 , xmm4 ; xmm6 = A * B * cos(Alpha)
	mulsd xmm6 , r8_2p0 ; xmm6 = 2 * A * B * cos(Alpha)

	; so now xmm5 = A^2 + B^2 , xmm6 = A * B * cos(Alpha)

	;P = sqrt(A^2 + B^2 - 2 * A * B * cos(Alpha))
	movsd xmm7 , xmm5 ; xmm7 = A^2 + B^2
	subsd xmm7 , xmm6 ; xmm7 = A^2 + B^2 + A * B * cos(Alpha)
	sqrtsd xmm7 , xmm7 ; xmm7 = sqrt(A^2 + B^2 - 2 * A * B * cos(Alpha))
	movsd real8 ptr [ebx + PARALLELOGRAMD.P] , xmm7 ; store P

	;Q = sqrt (A^2 + B^2 + 2 * A * B * cos(Alpha))
	movsd xmm7 , xmm5 ; xmm7 = A^2 + B^2
	addsd xmm7 , xmm6 ; xmm7 = A^2 + B^2 - A * B * cos(Alpha)
	sqrtsd xmm7 , xmm7 ; xmm7 = sqrt(A^2 + B^2 + 2 * A * B * cos(Alpha))
	movsd real8 ptr [ebx + PARALLELOGRAMD.Q] , xmm7 ; store Q

	;==============================================================================
	;==============================================================================
	;===============================================================================
	mov byte ptr [ebx + PARALLELOGRAMD.BadVal] , 0 ; set BadVal to true
	jmp loopEnd ; jump to the end of the loop
	InvalidParallilogram:
		;if we reach here then A, B or Alpha are invalid
		
		movsd xmm0 , r8_MinusOne ; set A to -1.0
		movsd real8 ptr [ebx + PARALLELOGRAMD.Beta] , xmm0 ; set Area to -1.0
		movsd real8 ptr [ebx + PARALLELOGRAMD.H   ] , xmm0 ; set Area to -1.0
		movsd real8 ptr [ebx + PARALLELOGRAMD.Area] , xmm0 ; set Area to -1.0
		movsd real8 ptr [ebx + PARALLELOGRAMD.P   ] , xmm0 ; set Area to -1.0
		movsd real8 ptr [ebx + PARALLELOGRAMD.Q   ] , xmm0 ; set Area to -1.0
		mov byte ptr [ebx + PARALLELOGRAMD.BadVal] , 1 ; set BadVal to true

	loopEnd:
	jmp @B ; jump to the beginning of the loop
@@:

	xor eax, eax
	add eax , 1
	jmp Quit ; jump to the end of the function
Invalid:
	xor eax , eax ; set return value to false
Quit:
	pop edi
	pop esi
	pop ebx
	mov esp , ebp
	pop ebp
	ret
SSE_SPFP_Parallelograms endp
end