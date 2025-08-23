.model flat,c
.const 
	align 16
	MaskLo real4 1.0 , 0.0 , 1.0 , 0.0 
	align 16
	MaskHi real4 0.0 , 1.0 , 0.0 , 1.0 
.code
;extern "C" void SSE_Packed_F32add(XmmValue* a, XmmValue* b, XmmValue* c);
SSE_Packed_F32add proc
	push ebp
	mov ebp , esp
	
	mov eax , dword ptr [ebp + 8 ] ; &a
	mov ecx , dword ptr [ebp + 12] ; &b
	mov edx , dword ptr [ebp + 16] ; &c
	; if there is no alligment of 16 bytes then gpe is generated , this make sure
	; we have the best perfomance of the sse stream vector technology 
	; we can still use movups for unalinged xmm values from memory , in todays cpus
	; the are is no perfomance difference , but i insist just to be sure 
	movaps xmm0 , real4 ptr [eax] ; *a packed 4 floats
	movaps xmm1 , real4 ptr [ecx] ; *b packed 4 floats
	movaps xmm2 , xmm0
	addps xmm2 , xmm1
	movaps real4 ptr [edx] , xmm2

	mov esp , ebp
	pop ebp 
	ret
SSE_Packed_F32add endp

;extern "C" void SSE_Packed_F32mul(XmmValue* a, XmmValue* b, XmmValue* c);
SSE_Packed_F32mul proc
	push ebp
	mov ebp , esp

	mov eax , dword ptr [ebp + 8 ] ; &a
	mov ecx , dword ptr [ebp + 12] ; &b
	mov edx , dword ptr [ebp + 16] ; &c
	
	movaps xmm0 , real4 ptr [eax] ; *a packed 4 floats
	movaps xmm1 , real4 ptr [ecx] ; *b packed 4 floats
	movaps xmm2 , xmm0

	mulps xmm2 , xmm1
	movaps real4 ptr [edx] , xmm2

	mov esp , ebp
	pop ebp 
	ret
SSE_Packed_F32mul endp

;extern "C" void SSE_Packed_F32sub(XmmValue* a, XmmValue* b, XmmValue* c);
SSE_Packed_F32sub proc
	push ebp
	mov ebp , esp

	mov eax , dword ptr [ebp + 8 ] ; &a
	mov ecx , dword ptr [ebp + 12] ; &b
	mov edx , dword ptr [ebp + 16] ; &c
	
	movaps xmm0 , real4 ptr [eax] ; *a packed 4 floats
	movaps xmm1 , real4 ptr [ecx] ; *b packed 4 floats
	movaps xmm2 , xmm0

	subps xmm2 , xmm1
	movaps real4 ptr [edx] , xmm2

	mov esp , ebp
	pop ebp 
	ret
SSE_Packed_F32sub endp
;extern "C" void SSE_Packed_F32div(XmmValue* a, XmmValue* b, XmmValue* c);
SSE_Packed_F32div proc
	push ebp
	mov ebp , esp

	mov eax , dword ptr [ebp + 8 ] ; &a
	mov ecx , dword ptr [ebp + 12] ; &b
	mov edx , dword ptr [ebp + 16] ; &c
	
	movaps xmm0 , real4 ptr [eax] ; *a packed 4 floats
	movaps xmm1 , real4 ptr [ecx] ; *b packed 4 floats
	movaps xmm2 , xmm0

	divps xmm2 , xmm1
	movaps real4 ptr [edx] , xmm2

	mov esp , ebp
	pop ebp 
	ret
SSE_Packed_F32div endp

;extern "C" void SSE_Packed_F32max(XmmValue* a, XmmValue* b, XmmValue* c);
SSE_Packed_F32max proc
	push ebp
	mov ebp , esp

	mov eax , dword ptr [ebp + 8 ] ; &a
	mov ecx , dword ptr [ebp + 12] ; &b
	mov edx , dword ptr [ebp + 16] ; &c
	
	movaps xmm0 , real4 ptr [eax] ; *a packed 4 floats
	movaps xmm1 , real4 ptr [ecx] ; *b packed 4 floats

	movaps xmm2 , xmm0 ;
	shufps xmm2 , xmm2 , 10110001b ; reverse duos
	maxps  xmm2 , xmm0 ; now xmm2 have the biggest two on 11,10 the first one and on 01,00 the second
	;one of the a variable
	movaps xmm3 , xmm1
	shufps xmm3 , xmm3 , 10110001b ; revere duos
	maxps  xmm3 , xmm1 ; now xmm3 have the biggest two on 11,10 the first one and on 01,00 the second
	;one of the b variable 
	;we must make xmm4 to have the first two of xmm2 and the first two of xmm3
	movaps xmm4 , [MaskLo]
	movaps xmm5 , [MaskHi]
	mulps  xmm4 , xmm2
	mulps  xmm5 , xmm3
	addps  xmm4 , xmm5

	movaps real4 ptr [edx] , xmm4

	mov esp , ebp
	pop ebp 
	ret
SSE_Packed_F32max endp
;extern "C" void SSE_Packed_F32min(XmmValue* a, XmmValue* b, XmmValue* c);
SSE_Packed_F32min proc
	push ebp
	mov ebp , esp

	mov eax , dword ptr [ebp + 8 ] ; &a
	mov ecx , dword ptr [ebp + 12] ; &b
	mov edx , dword ptr [ebp + 16] ; &c
	
	movaps xmm0 , real4 ptr [eax] ; *a packed 4 floats
	movaps xmm1 , real4 ptr [ecx] ; *b packed 4 floats

	movaps xmm2 , xmm0 ;
	shufps xmm2 , xmm2 , 10110001b ; reverse duos
	minps  xmm2 , xmm0 ; now xmm2 have the smallest two on 11,10 the first one and on 01,00 the second
	;one of the a variable
	movaps xmm3 , xmm1
	shufps xmm3 , xmm3 , 10110001b ; revere duos
	minps  xmm3 , xmm1 ; now xmm3 have the smallest two on 11,10 the first one and on 01,00 the second
	;one of the b variable 
	;we must make xmm4 to have the first two of xmm2 and the first two of xmm3
	movaps xmm4 , [MaskLo]
	movaps xmm5 , [MaskHi]
	mulps  xmm4 , xmm2
	mulps  xmm5 , xmm3
	addps  xmm4 , xmm5

	movaps real4 ptr [edx] , xmm4

	mov esp , ebp
	pop ebp 
	ret
SSE_Packed_F32min endp

;extern "C" void SSE_Packed_F32sqrt(XmmValue* a, XmmValue* c);
SSE_Packed_F32sqrt proc
	push ebp
	mov ebp , esp

	mov eax , dword ptr [ebp + 8 ] ; &a
	mov edx , dword ptr [ebp + 12] ; &c
	
	movaps xmm0 , real4 ptr [eax] ; *a packed 4 floats
	sqrtps xmm0 , xmm0
	movaps real4 ptr [edx] , xmm0
	mov esp , ebp
	pop ebp 
	ret
SSE_Packed_F32sqrt endp

;extern "C" void SSE_Packed_F32dot(XmmValue* a, XmmValue* b, float* c);
SSE_Packed_F32dot proc
	push ebp
	mov ebp , esp

	mov eax , dword ptr [ebp + 8 ] ; &a
	mov ecx , dword ptr [ebp + 12] ; &b
	mov edx , dword ptr [ebp + 16] ; &c
	
	movaps xmm0 , real4 ptr [eax] ; *a packed 4 floats
	movaps xmm1 , real4 ptr [ecx] ; *b packed 4 floats

	mulps xmm0 , xmm1; multiply all elements
	movaps xmm1 , xmm0
	movaps xmm2 , xmm0
	movaps xmm3 , xmm0 
	shufps xmm1 , xmm1 , 10010011b
	shufps xmm2 , xmm2 , 01001110b
	shufps xmm3 , xmm3 , 00111001b
	addps xmm0 , xmm1
	addps xmm0 , xmm2
	addps xmm0 , xmm3
	movss real4 ptr [edx] , xmm0


	mov esp , ebp
	pop ebp 
	ret
SSE_Packed_F32dot endp



SSE_Packed_Mat4Mul proc
	push ebp
	mov ebp , esp
	push ebx

	mov eax , dword ptr[ebp + 12]; src1
	mov edx , dword ptr[ebp + 16]; src2

	; xmm0 - xmm3 will be used for destination matrix
	movaps xmm0 , [eax +  0] ; line 0
	movaps xmm1 , [eax + 16] ; line 1
	movaps xmm2 , [eax + 32] ; line 2
	movaps xmm3 , [eax + 48] ; line 3

	@@:
		
	@@:

	pop ebx
	mov esp , ebp 
	pop ebp
	ret
SSE_Packed_Mat4Mul endp

end