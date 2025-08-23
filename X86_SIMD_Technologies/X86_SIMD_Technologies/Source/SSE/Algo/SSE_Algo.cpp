#include "Algo.hpp"
double DegToRad = M_PI / 180.0;
double SSE_LsEpsilon = 1.0e-12;

void SetParallelogramsData(PARALLELOGRAMD* pdata, double a, double b, double alpha) {
    pdata->A = a;
    pdata->B = b;
    pdata->Alpha = alpha;
}