.model flat , c

.code 
;bool SSE_ScalarConvertion(SSE_ScalarType* dest, SSE_ScalarType* src, SSE_ScalarConvertOperation cvt_op);
SSE_ScalarConvertion proc
	push ebp
	mov ebp ,esp

	mov edx , [ebp + 8] ; dest pointer
	mov ecx , [ebp + 12] ; src pointer
	mov eax , [ebp + 16] ; convert operation
	cmp eax , ConvertTableCount
	ja badQuit ; if convert operation is out of range, quit with error
	jmp [ConvertTable+eax*(sizeof dword)]              ;jump to specified conversion

	INT32_TO_F32:
		mov eax , [ecx] ; load int32 value from src
		cvtsi2ss xmm0 , eax ; convert int32 to float32
		movss real4 ptr [edx] , xmm0 ; store result in dest
		jmp quit
	F32_TO_INT32:
		movss xmm0 , real4 ptr [ecx] ; load float32 value from src
		cvtss2si eax , xmm0 ; convert float32 to int32
		mov dword ptr [edx] , eax ; store result in dest
		jmp quit
	INT32_TO_F64:
		mov eax , [ecx] ; load int32 value from src
		cvtsi2sd xmm0 , eax ; convert int32 to float64
		movsd real8 ptr [edx] , xmm0 ; store result in dest
		jmp quit
	F64_TO_INT32:
		movsd xmm0 , real8 ptr [ecx] ; load float64 value from src
		cvtsd2si eax , xmm0 ; convert float64 to int32
		mov dword ptr [edx] , eax ; store result in dest
		jmp quit
	F32_TO_F64  :
		movss xmm0 , real4 ptr [ecx] ; load float32 value from src
		cvtss2sd xmm1 , xmm0 ; convert float32 to float64
		movsd real8 ptr [edx] , xmm1 ; store result in dest
		jmp quit
	F64_TO_F32  :
		movsd xmm0 , real8 ptr [ecx] ; load float64 value from src
		cvtsd2ss xmm1 , xmm0 ; convert float64 to float32
		movss real4 ptr [edx] , xmm1 ; store result in dest
		jmp quit
	xor eax , eax 
	add eax , 1
	jmp quit
badQuit:
	xor eax , eax
quit:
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
SSE_ScalarConvertion endp
end