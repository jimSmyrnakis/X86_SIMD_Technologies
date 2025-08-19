#include "Algo.hpp"
#include <stdlib.h>

extern "C" Int32 NMIN = 16;
extern "C" Int32 NMAX = 16777216;
bool MinMax(UInt8* x, int n, UInt8* x_min, UInt8* x_max) {
    if ((n < NMIN) || ((n & 0x0f) != 0)) // must be multiple of 16 byte blocks and have more than 16 elements
        return false;
    UInt8 x_min_temp = 0xff;
    UInt8 x_max_temp = 0;
    for (int i = 0; i < n; i++)
    {
        UInt8 val = *x++;
        if (val < x_min_temp)
            x_min_temp = val;
        else if (val > x_max_temp)
            x_max_temp = val;
    }
    *x_min = x_min_temp;
    *x_max = x_max_temp;
    return true;
}
// Functions defined in MmxCalcMinMaxTimed.cpp
bool CaculateMean(UInt8* x, int n, UInt32* x_sum, double* x_mean) {
    if ((n < NMIN) || (n > NMAX) || ((n & 0x0f) != 0))
        return false;
    UInt32 sum_x_temp = 0;
    for (int i = 0; i < n; i++)
        sum_x_temp += x[i];
    *x_sum = sum_x_temp;
    *x_mean = (double)sum_x_temp / n;
    return true;
}