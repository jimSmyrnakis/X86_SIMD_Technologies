.model flat , c
.code
MMX_MultiplyWord proc
	push ebp
	mov ebp , esp

	;loading all packed numbers
	movq mm0 , [ebp +  8] ; load a
	movq mm1 , [ebp + 16] ; load b
	movq mm2 , mm0 ; mm2 = a
	;after a multiplication the result cound be two times bigger in bits , thats why 
	;we have low and high parts
	pmullw mm0 , mm1 ; mm0 *= mm1 (a*b low) for low words () 
	pmulhw mm1 , mm2 ; mm1 *= mm2 (b*a high) for high words
	; the end reult is mm1:mm0 :)
	;but we need the result in a product scheme of low (x,y) and high (z,w) so
	movq mm2, mm0 ; save the low 16 bit of every number ofter multiplication to mm2 for backup
	;as mm0 will be change to have the full dwords of x,y
	punpcklwd mm0 , mm1 ; mm0/dest is low 16 bits words , mm1/src is high 16 bit words
	;and only the low 2 words are used here , thats we punpckLwd (unpack Data low , word to double word )
	punpckhwd mm2 , mm1 ; same as puncklwd but here the result is the (z,w) high products dwords
	; so mm0  = [dword(a1 * b1) , dword(a0 * b0) ]
	; and mm1 = [dword(a3 * b3) , dword(a2 * b2) ]
	;save result to the product lo , and product hi ptrs
	mov eax , [ebp + 24] ; lo product ptr
	mov edx , [ebp + 28] ; hi product ptr
	movq qword ptr[eax] , mm0
	movq qword ptr[edx] , mm2
	emms

	mov esp , ebp
	pop ebp
	ret
MMX_MultiplyWord endp
end