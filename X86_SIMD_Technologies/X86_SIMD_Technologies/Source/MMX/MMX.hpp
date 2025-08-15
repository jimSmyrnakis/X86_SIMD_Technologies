#pragma once

#include "../Defs.hpp"

union MMXValue {
	Int8 i8[8];
	Int16 i16[4];
	Int32 i32[2];
	Int64 i64;

	UInt8 u8[8];
	UInt16 u16[4];
	UInt32 u32[2];
	UInt16 u64[1];

	char* ToString_i8(char* s, size_t len);
	char* ToString_i16(char* s, size_t len);
	char* ToString_i32(char* s, size_t len);
	char* ToString_i64(char* s, size_t len);

	char* ToString_u8(char* s, size_t len);
	char* ToString_u16(char* s, size_t len);
	char* ToString_u32(char* s, size_t len);
	char* ToString_u64(char* s, size_t len);

	char* ToString_x8(char* s, size_t len);
	char* ToString_x16(char* s, size_t len);
	char* ToString_x32(char* s, size_t len);
	char* ToString_x64(char* s, size_t len);

};

enum MMXAddOperation : UInt32  // MMX Add Operations
{
	MMX_ADD_BYTE_WRAP		,
	MMX_ADD_SBYTE_SATURATE	,
	MMX_ADD_UBYTE_SATURATE	,

	MMX_ADD_WORD_WRAP		,
	MMX_ADD_SWORD_SATURATE	,
	MMX_ADD_UWORD_SATURATE	,

	MMX_ADD_DWORD_WRAP		,
	MMX_ADD_SDWORD_SATURATE	,
	MMX_ADD_UDWORD_SATURATE

};

enum MMXShiftOperation : UInt32
{
	MMX_SHLL_WORD	,
	MMX_SHRL_WORD	,
	MMX_SHLA_WORD	,
	MMX_SHRA_WORD	,

	MMX_SHLL_DWORD	,
	MMX_SHRL_DWORD	,
	MMX_SHLA_DWORD	,
	MMX_SHRA_DWORD	,

	
};

extern "C" MMXValue MMX_Add(MMXValue a, MMXValue b, MMXAddOperation operation);
extern "C" bool MMX_Shift(MMXValue a, MMXShiftOperation operation, Int32 count, MMXValue* result);
extern "C" void MMX_MultiplyWord(MMXValue a, MMXValue b, MMXValue* res_lo, MMXValue* res_hi);
extern "C" void MMX_DotProductWord(MMXValue a, MMXValue b, MMXValue* res);