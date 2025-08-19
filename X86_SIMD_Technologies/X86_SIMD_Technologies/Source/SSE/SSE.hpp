#pragma once
#include "../Defs.hpp"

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
// now alligment needed for scalar operations 

union SSE_ScalarType {
	float f32;
	double f64;
	Int32 i32;
	Int64 i64;
};

enum SSE_ScalarConvertOperation : UInt32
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

extern "C" bool                 SSE_ScalarConvertion(SSE_ScalarType* dest, SSE_ScalarType* src, SSE_ScalarConvertOperation cvt_op);


