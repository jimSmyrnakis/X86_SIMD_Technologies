.model flat , c

.code
SSE_GetMXCSR proc
	push ebp 
	mov ebp , esp
	sub esp , 4 ; allocate space for the result

	stmxcsr dword ptr [ebp - 4] ; get MXCSR value
	mov eax , dword ptr [ebp - 4] ; move result to eax

	mov esp , ebp
	pop ebp
	ret
SSE_GetMXCSR endp



	
SSE_SetMXCSR proc
	push ebp 
	mov ebp , esp
	sub esp , 4 ; allocate space for the parameter

	mov eax , dword ptr [ebp + 8] ; get MXCSR value from parameter
	and eax,0ffffh                  ;bits mxcsr[31:16] must be 0
	mov dword ptr [ebp - 4] , eax ; store it in local variable
	ldmxcsr dword ptr [ebp - 4] ; set MXCSR value from memory

	mov esp , ebp
	pop ebp
	ret
SSE_SetMXCSR endp


MxcsrRcMask equ 9fffh                     ;bit pattern for MXCSR.RC
MxcsrRcShift equ 13                       ;shift count for MXCSR.RC


SSE_GetMXCSRRoundingMode proc
	push ebp 
	mov ebp , esp
	sub esp , 4 ; allocate space for the result

	stmxcsr [ebp-4]                 ;save mxcsr register
    mov eax,[ebp-4]
	shr eax,MxcsrRcShift            ;eax[1:0] = MXCSR.RC bits
    and eax,11b                     ;masked out unwanted bits

	mov esp , ebp
	pop ebp
	ret
SSE_GetMXCSRRoundingMode endp





SSE_SetMXCSRRoundingMode proc
	push ebp 
	mov ebp , esp
	sub esp , 4 ; allocate space for the parameter

	;first load rounding mode from parameter
	mov ecx,[ebp+8]                     ;ecx = rm
    and ecx,3                           ;masked out unwanted bits
    shl ecx,MxcsrRcShift                ;ecx[14:13] = rm
	;now ecx contains the value for MXCSR.RC bits

	;second step take previus value 
	stmxcsr [ebp-4]                     ;save current MXCSR
    mov eax,[ebp-4]

	;now unified eax and ecx to set new MXCSR.RC bits but the rest bits must remain
    and eax,MxcsrRcMask                 ;masked out old MXCSR.RC bits
    or eax,ecx                          ;insert new MXCSR.RC bits
    mov [ebp-4],eax
    ldmxcsr [ebp-4]                     ;load updated MXCSR
	;unfornunately, ldmxcsr does not support register value

	mov esp , ebp
	pop ebp
	ret
SSE_SetMXCSRRoundingMode endp

end

