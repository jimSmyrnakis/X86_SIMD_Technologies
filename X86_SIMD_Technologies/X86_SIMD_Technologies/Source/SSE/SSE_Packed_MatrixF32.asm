.model flat , c

.code 


; Description : 
; Take an 4x4 float matrix from 
; xmm0 = a14 a13 a12 a11
; xmm1 = a24 a23 a22 a21
; xmm2 = a34 a33 a32 a31
; xmm3 = a44 a43 a42 a41
; and Transpose it to
; xmm4 = a41 a31 a21 a11
; xmm5 = a42 a32 a22 a12
; xmm6 = a43 a33 a23 a13
; xmm7 = a44 a34 a24 a14
; this ordering happens because x86 little endian byte ordering
Transpose_Mat4F32 macro
	movaps		xmm4 , xmm0 ;xmm4 = a14 a13 a12 a11
	unpcklps	xmm4 , xmm1 ;xmm4 = a22 a12 a21 a11
	unpckhps    xmm0 , xmm1 ;xmm0 = a24 a14 a23 a13
	movaps      xmm5 , xmm2 ;xmm5 = a34 a33 a32 a31
	unpcklps	xmm5 , xmm3 ;xmm5 = a42 a32 a41 a31
	unpckhps	xmm2 , xmm3 ;xmm2 = a44 a34 a43 a33

	movaps		xmm1 , xmm4 ;xmm1 = a22 a12 a21 a11
	movlhps		xmm4 , xmm5 ;xmm4 = a41 a31 a21 a11
	movhlps		xmm5 , xmm1 ;xmm5 = a42 a32 a22 a12
	movaps		xmm6 , xmm0 ;xmm6 = a24 a14 a23 a13
	movlhps		xmm6 , xmm2 ;xmm6 = a43 a33 a23 a13 
	movaps		xmm7 , xmm2 ;xmm7 = a44 a34 a43 a33
	movhlps		xmm7 , xmm0 ;xmm7 = a44 a34 a24 a14
	;this ends up with 
	; xmm4 = a41 a31 a21 a11
	; xmm5 = a42 a32 a22 a12
	; xmm6 = a43 a33 a23 a13
	; xmm7 = a44 a34 a24 a14
endm

	align 16
SSE_Packed_Mat4F32_Mul proc
	push ebp
	mov ebp , esp
	push ebx
	push esi
	push edi

	
	mov edx , dword ptr[ebp + 16]; src2
	

	; find transpose of B matrix
	movaps xmm0 , [edx +  0] ; line 0
	movaps xmm1 , [edx + 16] ; line 1
	movaps xmm2 , [edx + 32] ; line 2
	movaps xmm3 , [edx + 48] ; line 3
	Transpose_Mat4F32 ; now B Matrix is transpose 
	; meaning that we can mul and add for each A
	; row with all B rows
	mov eax , dword ptr[ebp + 12]; src1
	mov ebx , dword ptr[ebp +  8]; dest
	mov ecx , 4
		align 16 ; just for more perfomance
	@@: ; for each destination line
		dec ecx
		cmp ecx , 0
		jl @F

		; now load A line based on ecx offset
		mov esi , ecx
		shl esi , 4 ; multyply by esi = ecx * 16
		
		movaps xmm0 , [eax + esi] ; take the line
		xorps xmm1 , xmm1 ; zero it
		;do dot product with the A line and for each T(B) line
		; and save it to the right one packed element on xmm3
		movaps xmm2 , xmm0 ; backup 
		
		; A[i] line with B[0] line (xmm4)
		dpps xmm0 , xmm4 , 11110001b ;Requires SSE4.1
		addps xmm1 , xmm0
		movaps xmm0 , xmm2

		; A[i] line with B[1] line (xmm5)
		dpps xmm0 , xmm5 , 11110010b ; Requires SSE4.1
		addps xmm1 , xmm0
		movaps xmm0 , xmm2

		; A[i] line with B[2] line (xmm6)
		dpps xmm0 , xmm6 , 11110100b ; Requires SSE4.1
		addps xmm1 , xmm0
		movaps xmm0 , xmm2

		; A[i] line with B[3] line (xmm7)
		dpps xmm0 , xmm7 , 11111000b ; Requires SSE4.1
		addps xmm1 , xmm0
		movaps xmm0 , xmm2

		;save result back to the dest[i] line
		;result on the xmm1 register , also
		movaps [ebx + esi] , xmm1


		jmp @B
	@@:

		
	


Quit:
	pop edi
	pop esi
	pop ebx
	mov esp , ebp 
	pop ebp
	ret
SSE_Packed_Mat4F32_Mul endp

end