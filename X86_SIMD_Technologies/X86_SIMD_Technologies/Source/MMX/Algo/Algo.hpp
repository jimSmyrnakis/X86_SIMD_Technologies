#pragma once
#include "../MMX.hpp"

 
bool MinMax(UInt8* x, int n, UInt8* x_min, UInt8* x_max);
// Functions defined in MmxCalcMinMaxTimed.cpp
void MmxCalcMinMaxTimed(void);
// Functions defined in MmxCalcMinMax_.asm
extern "C" bool MMX_MinMax(UInt8* x, int n, UInt8* x_min, UInt8* x_max);
extern "C" Int32 NMIN;