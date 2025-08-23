#pragma once
#define _USE_MATH_DEFINES
#include <math.h>
#include "../SSE.hpp"

#include <stddef.h>

extern "C" bool SSE_SPFP_CalcSphereAreaVolume(double r, double* sa, double* v);



// This structure must agree with the structure that's defined
// in file SseScalarFloatingPointParallelograms_.asm.
extern "C" typedef struct
{
    double A;               // Length of left and right
    double B;               // Length of top and bottom
    double Alpha;           // Angle alpha in degrees
    double Beta;            // Angle beta in degrees
    double H;               // Height of parallelogram
    double Area;            // Parallelogram area
    double P;               // Length of diagonal P
    double Q;               // Length of diagonal Q
    bool BadValue;          // Set to true if A, B, or Alpha is invalid
    char Pad[7];            // Reserved for future use
} PARALLELOGRAMD;

extern "C" bool SSE_SPFP_Parallelograms(PARALLELOGRAMD* pdata, int n);
extern "C" double DegToRad;
extern "C" int SizeofPdataX86_;
extern "C" double SSE_LsEpsilon ;
extern "C" void SetParallelogramsData(PARALLELOGRAMD* pdata, double a, double b, double alpha);
//ABI (Application Binary Interface )
extern "C" bool SSE_Packed_LeastSquares(const double* x, const double* y, Int32 n, double* m, double* b);