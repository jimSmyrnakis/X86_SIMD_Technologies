#include "TestAlgo.hpp"
#include <stdio.h>
#include <stdlib.h>
static const int NUM_ELEMENTS = 0x800000;
static const int SRAND_SEED = 14;

void MMX_TestMinMax(void)
{
    const int n = NUM_ELEMENTS;
    UInt8* x = new UInt8[n];
    // Initialize test array with known min and max values
    srand(SRAND_SEED);
    for (int i = 0; i < n; i++)
        x[i] = (UInt8)((rand() % 240) + 10);
    x[n / 4] = 4;
    x[n / 2] = 252;
    bool rc1, rc2;
    UInt8 x_min1 = 0, x_max1 = 0;
    UInt8 x_min2 = 0, x_max2 = 0;
    rc1 = MinMax(x, n, &x_min1, &x_max1);
    rc2 = MMX_MinMax(x, n, &x_min2, &x_max2);
    printf("\nResults for MmxCalcMinMax()\n");
    printf("rc1: %d  x_min1: %3u  x_max1: %3u\n", rc1, x_min1, x_max1);
    printf("rc2: %d  x_min2: %3u  x_max2: %3u\n", rc2, x_min2, x_max2);
    delete[] x;
}

void MMX_TestMinMax_Timed(void) {
    // for implementing in the future 
}