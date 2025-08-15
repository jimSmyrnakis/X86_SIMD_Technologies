#pragma once
#include "../MMX.hpp"

 
bool MinMax(UInt8* x, int n, UInt8* x_min, UInt8* x_max);
// Functions defined in MmxCalcMinMaxTimed.cpp
//void MmxCalcMinMaxTimed(void);
// Functions defined in MmxCalcMinMax_.asm
extern "C" bool MMX_MinMax(UInt8* x, int n, UInt8* x_min, UInt8* x_max);
extern "C" Int32 NMIN;
extern "C" Int32 NMAX;
bool CaculateMean(UInt8* x, int n, UInt32* x_sum , double* x_mean);
extern "C" bool MMX_CaculateMean(UInt8* x, int n, UInt32* x_sum, double* x_mean);