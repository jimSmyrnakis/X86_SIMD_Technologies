#pragma once
#include "../Defs.hpp"
// WARNING !!! , there is no cpuid check for sse . I consider that most pc now days support all 
// of them 
extern "C" void SSE_ScalarSimpleMaths_SPFP(float a, float b, float c[8]);
extern "C" void SSE_ScalarSimpleMaths_DPFP(double a, double b, double c[8]);
extern "C" void SSE_ScalarCompares_SPFP(float a, float b, UInt8 result[7]);
extern "C" void SSE_ScalarCompares_DPFP(double a, double b, UInt8 result[7]);

// the order of result compares for ScalarCompares is:
// UO : 0 (unordered, NaN)
// LT : 1
// LE : 2
// EQ : 3
// NE : 4
// GT : 5
// GE : 6
//
// no alligment needed for scalar operations 

union SSE_ScalarType {
	float f32;
	double f64;
	Int32 i32;
	Int64 i64;
};

enum SSE_ConvertOperation : UInt32
{
    INT32_TO_F32,       // Int32 to float
    F32_TO_INT32,       // float to Int32
    INT32_TO_F64,       // Int32 to double
    F64_TO_INT32,       // double to Int32
    F32_TO_F64  ,       // float to double
    F64_TO_F32  ,       // double to float
};

enum SSE_RoundingMode : UInt32
{
    NEAREST, DOWN, UP, TRUNCATE
};


extern "C" UInt32               SSE_GetMXCSR(void);
extern "C" UInt32               SSE_SetMXCSR(UInt32 mxcsr);
extern "C" SSE_RoundingMode     SSE_GetMXCSRRoundingMode(void);
extern "C" void                 SSE_SetMXCSRRoundingMode(SSE_RoundingMode rm);
extern "C" bool                 SSE_ScalarConvertion(SSE_ScalarType* dest, SSE_ScalarType* src, SSE_ConvertOperation cvt_op);

// packed sse usage 
union XmmValue {
    // fp's 
    double r64[2];
    float  r32[4];
    // sign int's
    Int64  i64[2];
    Int32  i32[4];
    Int16  i16[8];
    Int8   i8[16];

    // uninged int's
    UInt64 u64[2];
    UInt32 u32[4];
    UInt16 u16[8];
    UInt8  u8[16];

    char* ToString_r32(char* s, size_t len);
    char* ToString_r64(char* s, size_t len);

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

// pointer must pointed to alling XmmValues by 16 byte 
extern "C" void SSE_Packed_F32add(XmmValue* a, XmmValue* b, XmmValue* c);
extern "C" void SSE_Packed_F32mul(XmmValue* a, XmmValue* b, XmmValue* c);
extern "C" void SSE_Packed_F32sub(XmmValue* a, XmmValue* b, XmmValue* c);
extern "C" void SSE_Packed_F32div(XmmValue* a, XmmValue* b, XmmValue* c);
extern "C" void SSE_Packed_F32max(XmmValue* a, XmmValue* b, XmmValue* c);
extern "C" void SSE_Packed_F32min(XmmValue* a, XmmValue* b, XmmValue* c);
extern "C" void SSE_Packed_F32dot(XmmValue* a, XmmValue* b, float* c);
extern "C" void SSE_Packed_F32sqrt(XmmValue* a, XmmValue* c);

extern "C" void SSE_Packed_F32Compare(XmmValue* a, XmmValue* b, XmmValue c[8]);
extern "C" void SSE_Packed_Convert(XmmValue* dest, XmmValue* src, SSE_ConvertOperation cvt_op);






typedef float Mat4f[16];

void Mat4f_SetLine(Mat4f* dest, int line, float a, float b, float c, float d);
void Mat4f_Print(Mat4f src, const char* title);
extern "C" void SSE_Packed_Mat4F32_Mul(Mat4f* dest, const Mat4f src1, const Mat4f src2);

