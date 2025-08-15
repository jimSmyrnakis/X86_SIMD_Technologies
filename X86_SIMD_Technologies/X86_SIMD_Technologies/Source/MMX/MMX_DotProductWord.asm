.model flat , c
.code
MMX_DotProductWord proc 
	push ebp
	mov ebp , esp

	movq mm0 , qword ptr [ebp + 8] ; load a
	movq mm1 , qword ptr [ebp + 16] ; load b
	mov  eax , [ebp + 24] ; load result ptr

	pmaddwd mm0 , mm1 ; mm0 = a1*b1 + a0*b0
	pshufw  mm1 , mm0 , 01001110b; copy the result to mm1
	paddd   mm0 , mm1 ; mm0 = a1*b1 + a0*b0 , a1*b1 + a0*b0
	movq qword ptr [eax] , mm0 ; save the result to the result ptr

	emms
	mov esp , ebp
	pop ebp
	ret
MMX_DotProductWord endp
end