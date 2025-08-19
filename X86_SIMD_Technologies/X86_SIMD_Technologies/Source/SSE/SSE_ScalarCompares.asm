.model flat , c

.code

;special label values
OUO equ 0 ; unordered
OLT equ 1 ; less than
OLE equ 2 ; less than or equal
OEQ equ 3 ; equal
ONE equ 4 ; not equal
OGT equ 5 ; greater than
OGE equ 6 ; greater than or equal
; SSE scalar compares bytes offsets

SSE_ScalarCompares_SPFP proc
	push ebp
	mov ebp , esp

	;take parameters
	movss xmm0 , real4 ptr [ebp +  8] ; load first float
	movss xmm1 , real4 ptr [ebp + 12] ; load second float
	mov edx , [ebp + 16] ; ptr of result

	; perform unordered comparisons too without generating exceptions
	ucomiss xmm0 , xmm1 ; compare floats and set flags 
	setp byte ptr [edx + OUO] ; set unordered flag
	jp @F ; if unordered, quit
	; if not unordered, continue with other comparisons
	setb byte ptr [edx + OLT] ; set less than flag
	setbe byte ptr [edx + OLE] ; set less than or equal flag
	sete byte ptr [edx + OEQ] ; set equal flag
	setne byte ptr [edx + ONE] ; set not equal flag
	seta byte ptr [edx + OGT] ; set greater than flag
	setae byte ptr [edx + OGE] ; set greater than or equal flag



@@:
	mov esp , ebp
	pop ebp
	ret
SSE_ScalarCompares_SPFP endp

SSE_ScalarCompares_DPFP proc
	push ebp
	mov ebp , esp

	;take parameters
	movsd xmm0 , real8 ptr [ebp +  8] ; load first float
	movsd xmm1 , real8 ptr [ebp + 16] ; load second float
	mov edx , [ebp + 24] ; ptr of result

	; perform unordered comparisons too without generating exceptions
	ucomisd xmm0 , xmm1 ; compare floats and set flags 
	setp byte ptr [edx + OUO] ; set unordered flag
	jp @F ; if unordered, quit
	; if not unordered, continue with other comparisons
	setb byte ptr [edx + OLT] ; set less than flag
	setbe byte ptr [edx + OLE] ; set less than or equal flag
	sete byte ptr [edx + OEQ] ; set equal flag
	setne byte ptr [edx + ONE] ; set not equal flag
	seta byte ptr [edx + OGT] ; set greater than flag
	setae byte ptr [edx + OGE] ; set greater than or equal flag



@@:

	mov esp , ebp
	pop ebp
	ret
SSE_ScalarCompares_DPFP endp
end