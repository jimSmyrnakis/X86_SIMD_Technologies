.model flat , c

.const
r8_pi       real8 3.14159265358979323846
r8_four     real8 4.0
r8_three    real8 3.0
r8_neg_one  real8 -1.0

.code

;extern "C" bool SSE_SPFP_CalcSphereAreaVolume(double r, double* sa, double* v);
SSE_SPFP_CalcSphereAreaVolume proc
	push ebp
	mov ebp ,esp

	mov eax , dword ptr [ebp + 16] ; ptr of sa
	mov edx , dword ptr [ebp + 20] ; ptr of v
	mov ecx , eax ; save sa pointer in ecx for later use
	movsd xmm0 , real8 ptr [ebp + 8] ; load radius r
	xorpd xmm1 , xmm1 ; clear xmm1 to 0.0 
	comisd xmm0 , xmm1 ; cmp with 0 
	jp BadQuit ; if r is unordered, quit with error
	jb BadQuit ; if r < 0, quit with error

	;surface is 4 pi r^2
	movsd xmm1 , xmm0 ; xmm1 = r
	mulsd xmm1 , xmm1 ; xmm1 = r * r
	movsd xmm2 , r8_pi ; xmm2 = pi
	movsd xmm3 , r8_four ; xmm3 = 4.0
	mulsd xmm2 , xmm1 ; xmm2 = pi * r^2
	mulsd xmm2 , xmm3 ; xmm2 = 4 * pi * r^2
	movsd real8 ptr [eax] , xmm2 ; store surface area in sa
	;xmm0 = r , xmm1 = r^2 , xmm2 = 4 * pi * r^2 , xmm3 = 4.0

	;volume is 4/3 pi r^3
	movsd xmm4 , r8_three ; xmm4 = 3.0
	mulsd xmm2 , xmm0 ; xmm2 = 4 * pi * r^2 * r
	divsd xmm2 , xmm4 ; xmm2 = (4 * pi * r^2 * r) / 3
	movsd real8 ptr [edx] , xmm2 ; store volume in v

	

	xor eax,eax ;
	add eax , 1
	jmp Quit;	
BadQuit:
	xor eax , eax
	movsd xmm0 , r8_neg_one ; set sa to -1.0
	movsd real8 ptr [ecx] , xmm0 ; store -1.0 in sa
	movsd real8 ptr [edx] , xmm0 ; store -1.0 in v
Quit:
	mov esp , ebp
	pop ebp
	ret
SSE_SPFP_CalcSphereAreaVolume endp
end