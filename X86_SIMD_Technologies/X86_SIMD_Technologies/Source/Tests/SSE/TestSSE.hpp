#pragma once
#pragma once
#include "../../SSE/SSE.hpp"
#include "../../SSE/Algo/Algo.hpp"
#include <stdlib.h>
#include <stdio.h>
#define _USE_MATH_DEFINES
#include <math.h>


void SSE_TestScalarSimpleMaths_SPFP(void);
void SSE_TestScalarSimpleMaths_DPFP(void);
void Test_SSECompares_SPFP(void);
void Test_SSECompares_DPFP(void);
void TEST_SSE_ScalarConvertion(void);

//algorithms test

void Test_SSE_SPFP_ShereVolumeArea(void);
void Test_SSE_SPFP_Parallelograms(void);