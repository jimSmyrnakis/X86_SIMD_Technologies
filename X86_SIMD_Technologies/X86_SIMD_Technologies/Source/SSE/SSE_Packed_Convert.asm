.model flat , c

.code



SSE_Packed_Convert proc
	push ebp
	mov ebp ,esp
	push ebx

	mov edx , [ebp + 8] ; dest pointer
	mov ecx , [ebp + 12] ; src pointer
	mov eax , [ebp + 16] ; convert operation
	cmp eax , ConvertTableCount
	ja badQuit ; if convert operation is out of range, quit with error
	jmp [ConvertTable+eax*(sizeof dword)]              ;jump to specified conversion
	

	INT32_TO_F32:
		movdqa xmm0 , [ecx]  ; load int32 packed value from src
		cvtdq2ps xmm1 , xmm0 ; convert int32 to f32 packed
		movaps  [edx] , xmm1 ; store result in dest
		jmp quit
	F32_TO_INT32:
		movaps xmm0 , [ecx] ; load f32 packed value from src
		cvtps2dq xmm1 , xmm0 ; convert f32 to int32 packed
		movdqa [edx] , xmm1 ; store result in dest
		jmp quit
	INT32_TO_F64:
		movdqa xmm0 , [ecx] ; load int32 packed value from src
		cvtdq2pd xmm1 , xmm0 ; convert int32 to f64 packed
		movapd  [edx] , xmm1 ; store result in dest
		jmp quit
	F64_TO_INT32:
		movapd xmm0 ,[ecx] ; load f64 packed value from src
		cvtpd2dq xmm1 , xmm0 ; convert f64 to int32 packed
		movdqa [edx] , xmm1 ; store result in dest
		jmp quit
	F32_TO_F64  :
		movaps xmm0 ,[ecx] ; load f32 packed value from src
		cvtps2pd xmm1 , xmm0 ; convert f32 to f64 packed
		movapd [edx] , xmm1 ; store result in dest
		jmp quit
	F64_TO_F32  :
		movapd xmm0 , [ecx] ; load f64 packed value from src
		cvtpd2ps xmm1 , xmm0 ; convert f64 to f32 packed
		movaps [edx] , xmm1 ; store result in dest
		jmp quit


	xor eax , eax 
	add eax , 1
	jmp quit
badQuit:
	xor eax , eax
quit:
	pop ebx
	mov esp , ebp
	pop ebp
	ret
	
	align 4
	ConvertTable	dword INT32_TO_F32 
					dword F32_TO_INT32
					dword INT32_TO_F64
					dword F64_TO_INT32
					dword F32_TO_F64  
					dword F64_TO_F32 
	ConvertTableCount equ (($ - ConvertTable) / sizeof dword)
SSE_Packed_Convert endp



end