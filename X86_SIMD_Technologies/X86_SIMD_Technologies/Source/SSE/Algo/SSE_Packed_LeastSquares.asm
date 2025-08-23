.model flat , c
extern SSE_LsEpsilon:real8	
.const 
align 16
XmmAbsMask qword 7fffffffffffffffh , 7fffffffffffffffh
.code
	 
;extern "C" bool				 8				12			  16		20		  24
;SSE_Packed_LeastSquares(const double* x, const double* y, Int32 n, double* m, double* b);
SSE_Packed_LeastSquares proc 
	push ebp
	mov ebp ,esp
	push ebx
	push esi
	push edi


	;if (n < 2)
    ;    return false;
    ;// Make sure x and y are properly aligned
    ;if ((((uintptr_t)x & 0xf) != 0) || (((uintptr_t)y & 0xf) != 0))
    ;    return false;
	mov eax , [ebp + 16];
	cmp eax , 2
	jl BadQuit
	mov ebx , [ebp +  8];
	mov edx , 0fh
	and ebx , edx
	cmp ebx , 0
	jnz BadQuit
	mov ebx , [ebp +  12];
	and ebx , edx
	cmp ebx , 0
	jnz BadQuit
	; if all fine copy eax to ecx to be used as counter
	mov ecx , eax

	;double sum_x = 0, sum_y = 0.0, sum_xx = 0, sum_xy = 0.0;
	xorpd xmm0 , xmm0 ; sum_x  = 0
	xorpd xmm1 , xmm1 ; sum_y  = 0
	xorpd xmm2 , xmm2 ; sum_xx = 0
	xorpd xmm3 , xmm3 ; sum_xy = 0
	
    ;for (int i = 0; i < n; i++)
    ;{
    ;    sum_x += x[i];
    ;    sum_xx += x[i] * x[i];
    ;    sum_xy += x[i] * y[i];
    ;    sum_y += y[i];
    ;}
	;we will change the up into 
	;for (int i = 0 ; i < (n/2) ; i++){
	;	sum_x += x[2*i] + x[2*i + 1];
	;	sum_y += y[2*i] + y[2*i + 1];
	;	sum_xx += (x[2*i] * x[2*i]) + (x[2*i+1] * x[2*i+1]);
	;	sum_xy += (x[2*i] * y[2*i]) + (x[2*i+1] * y[2*i+1]);
	;}
	;if ((n%2) == 1){
	;	sum_x += x[n-1];
	;	sum_y += y[n-1];
	;	sum_xx += (x[n-1] * x[n-1]);
	;	sum_xy += (x[n-1] * x[n-1]);
	;}
	
	shr ecx , 1 ; divide by 2
	;use esi as x ptr
	mov esi , [ebp + 8]
	;use edi as y ptr
	mov edi , [ebp + 12]
	@@:
		dec ecx 
		cmp ecx , 0
		jl @F
		;use eax as 2*i*8 = 16 * i
		mov eax , ecx
		shl eax , 4
		;use ebx as x + 16 *i
		mov ebx , esi
		add ebx , eax
		;use edx as y + 16 *i
		mov edx , edi
		add edx , eax
		;make xmm4 as x[16 *i] and x[16 *i + 8]
		movapd xmm4 , [ebx]
		;make xmm5 as y[16 *i] and y[16 *i + 8]
		movapd xmm5 , [edx]
		;	sum_x += x[16 *i] , x[16 *i + 8];
		addpd xmm0 , xmm4
		;	sum_y += y[16 *i] , y[16 *i + 8];
		addpd xmm1 , xmm5
		;	sum_xx += (x[16 *i] * x[16 *i]) + (x[16 *i + 8] * x[16 *i + 8]);
		;use xmm6
		movapd xmm6 , xmm4 ; x[16 *i + 8] , x[16 *i] 
		mulpd xmm6 , xmm4 ; x[16 *i + 8] ^2 , x[16 *i] ^ 2
		addpd xmm2 , xmm6 ; += x[2*i + 1] ^2 , += x[2*i] ^ 2
		;	sum_xy += (x[16 *i] * y[16 *i]) + (x[16 *i + 8] * y[16 *i + 8]);
		movapd xmm6 , xmm4 
		mulpd  xmm6 , xmm5
		addpd  xmm3 , xmm6

		jmp @B
	@@:;after the end only xmm0(sum_x) , xmm1(sum_y) , xmm2(sum_xx) ,xmm3(sum_xy),esi(x) and edi(y) are usefull
	;if ((n%2) == 1){
	;	sum_x += x[n-1];
	;	sum_y += y[n-1];
	;	sum_xx += (x[n-1] * x[n-1]);
	;	sum_xy += (x[n-1] * x[n-1]);
	;}
	xor edx , edx
	mov eax , [ebp + 16] ; take n
	mov ecx , 2
	div ecx
	cmp edx , 1 ; (n%2)
	jne @F 
		
		;use ebx for (n-1)*8
		mov ebx , [ebp + 16] ; ebx = n
		sub ebx , 1 ; ebx = n-1
		imul ebx , 8
		;xmm4 used for x[n-1]
		movsd xmm4 , real8 ptr[esi + ebx]
		;xmm5 used for y[n-1]
		movsd xmm5 , real8 ptr[edi + ebx]
		;	sum_x += x[n-1] ;
		addpd xmm0 , xmm4
		;	sum_y += y[n-1];
		addpd xmm1 , xmm5
		;	sum_xx += (x[n-1] * x[n-1])
		;use xmm6
		movapd xmm6 , xmm4 ; 0 , x[n-1] 
		mulpd xmm6 , xmm4 ; 0 , x[n-1] ^ 2
		addpd xmm2 , xmm6 ; +=0 , += x[n-1] ^ 2
		;	sum_xy += (x[n-1] * y[n-1]) ;
		movapd xmm6 , xmm4 
		mulpd  xmm6 , xmm5
		addpd  xmm3 , xmm6

		;
	@@:
	;from here and now xmm0 - xmm3 are the sum_x,sum_y,sum_xx,sum_xy and eax = n
	;now make them have it right for scalar usage
	;using xmm4,5,6,7 to avoid pipeline stalls (just a small try)
	movapd xmm4 , xmm0 ; 
	movapd xmm5 , xmm1 ;
	movapd xmm6 , xmm2 ;
	movapd xmm7 , xmm3 ;
	shufps xmm4 , xmm4 , 01001110b; reverse doubles
	shufps xmm5 , xmm5 , 01001110b; reverse doubles
	shufps xmm6 , xmm6 , 01001110b; reverse doubles
	shufps xmm7 , xmm7 , 01001110b; reverse doubles
	;now add them to xmm0-xmm3
	addpd xmm0 , xmm4
	addpd xmm1 , xmm5
	addpd xmm2 , xmm6
	addpd xmm3 , xmm7
	;double denom = n * sum_xx - sum_x * sum_x; xmm4 will be used as denom
	;xmm5,6 will just help
	mov eax , [ebp + 16]
	cvtsi2sd  xmm7 , eax
	movsd xmm5 , xmm2
	mulsd xmm5 , xmm7

	movsd xmm6 , xmm0
	mulsd xmm6 , xmm0
	
	movsd xmm4 , xmm5
	subsd xmm4 , xmm6
	;;from here and now xmm0 - xmm3 are the sum_x,sum_y,sum_xx,sum_xy , eax = n , xmm7 = n and xmm4 = denom
	;if (fabs(denom) >= LsEpsilon)
    ;{
    ;    *m = (n * sum_xy - sum_x * sum_y) / denom;
    ;    *b = (sum_xx * sum_y - sum_x * sum_xy) / denom;
    ;    return true;
    ;}
	;we will check if not (fabs(denom) >= LsEpsilon)
	movapd xmm5 , [XmmAbsMask]
	movapd xmm6 , xmm4
	andpd  xmm6 , xmm5
	comisd xmm6 , real8 ptr[SSE_LsEpsilon]
	jb BadQuit
	
	;;from here and now xmm0 - xmm3 are the sum_x,sum_y,sum_xx,sum_xy , eax = n , xmm7 = n and xmm4 = denom
	;    *m = (n * sum_xy - sum_x * sum_y) / denom;
	mov ebx , [ebp + 20]; ptr of m
	movsd xmm5 , xmm7
	mulsd xmm5 , xmm3
	movsd xmm6 , xmm0
	mulsd xmm6 , xmm1
	subsd xmm5 , xmm6
	divsd xmm5 , xmm4
	movsd real8 ptr[ebx] , xmm5
	;    *b = (sum_xx * sum_y - sum_x * sum_xy) / denom;
	mov ebx , [ebp + 24] ; ptr of b
	movsd xmm5 , xmm2
	mulsd xmm5 , xmm1
	movsd xmm6 , xmm0
	mulsd xmm6 , xmm3
	subsd xmm5 , xmm6
	divsd xmm5 , xmm4
	movsd real8 ptr [ebx] , xmm5
	
	
	xor eax , eax
	add eax , 1
	jmp Quit
BadQuit:
	xor eax , eax
	;using x87 fpu for loading zeros in bad case
	fldz
	fldz
	mov ecx , [ebp + 20]
	fstp real8 ptr[ecx]
	mov edx , [ebp + 24]
	fstp real8 ptr[edx]
Quit:
	pop edi
	pop esi
	pop ebx
	mov esp , ebp
	pop ebp
	ret
SSE_Packed_LeastSquares endp

end