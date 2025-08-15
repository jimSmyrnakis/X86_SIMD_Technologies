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


void MMX_TestCaculateMean(void)
{
    const int n = NUM_ELEMENTS;
    UInt8* x = new UInt8[n];
    srand(SRAND_SEED);
    for (int i = 0; i < n; i++)
        x[i] = rand() % 256;
    bool rc1, rc2;
    UInt32 sum_x1 = 0, sum_x2 = 0;
    double mean_x1 = 0, mean_x2 = 0;
    rc1 = CaculateMean(x, n, &sum_x1, &mean_x1);
    rc2 = MMX_CaculateMean(x, n, &sum_x2, &mean_x2);
    printf("\nResults for MmxCalcMean()\n");
    printf("rc1: %d sum_x1: %u mean_x1: %12.6lf\n", rc1, sum_x1, mean_x1);
    printf("rc2: %d sum_x2: %u mean_x2: %12.6lf\n", rc2, sum_x2, mean_x2);
    delete[] x;
}