#include "Algo.hpp"
double DegToRad = M_PI / 180.0;

void SetParallelogramsData(PARALLELOGRAMD* pdata, double a, double b, double alpha) {
    pdata->A = a;
    pdata->B = b;
    pdata->Alpha = alpha;
}