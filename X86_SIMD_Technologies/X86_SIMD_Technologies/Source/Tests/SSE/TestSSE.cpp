#include "TestSSE.hpp"
#include <limits>
using namespace std;
void SSE_TestScalarSimpleMaths_SPFP(void)
{
    float a = 2.5f;
    float b = -7.625f;
    float c[8];
    SSE_ScalarSimpleMaths_SPFP(a, b, c);
    printf("\nResults for SseSfpArithmeticFloat_()\n");
    printf("  a:             %.6f\n", a);
    printf("  b:             %.6f\n", b);
    printf("  add:           %.6f\n", c[0]);
    printf("  sub:           %.6f\n", c[1]);
    printf("  mul:           %.6f\n", c[2]);
    printf("  div:           %.6f\n", c[3]);
    printf("  min:           %.6f\n", c[4]);
    printf("  max:           %.6f\n", c[5]);
    printf("  fabs(b):       %.6f\n", c[6]);
    printf("  sqrt(fabs(b)): %.6f\n", c[7]);
}

void SSE_TestScalarSimpleMaths_DPFP(void)
{
    double a = M_PI;
    double b = M_E;
    double c[8];
    SSE_ScalarSimpleMaths_DPFP(a, b, c);
    printf("\nResults for SseSfpArithmeticDouble_()\n");
    printf("  a:             %.14f\n", a);
    printf("  b:             %.14f\n", b);
    printf("  add:           %.14f\n", c[0]);
    printf("  sub:           %.14f\n", c[1]);
    printf("  mul:           %.14f\n", c[2]);
    printf("  div:           %.14f\n", c[3]);
    printf("  min:           %.14f\n", c[4]);
    printf("  max:           %.14f\n", c[5]);
    printf("  fabs(b):       %.14f\n", c[6]);
    printf("  sqrt(fabs(b)): %.14f\n", c[7]);
}


const int m = 7;
const char* OpStrings[m] = { "UO", "LT", "LE", "EQ", "NE", "GT", "GE" };
void Test_SSECompares_SPFP(void)
{
    const int n = 4;
    float a[n] = { 120.0, 250.0, 300.0, 42.0 };
    float b[n] = { 130.0, 240.0, 300.0, 0.0 };
    // Set NAN test value
    b[n - 1] = numeric_limits<float>::quiet_NaN();
    printf("Results for SseSfpCompareFloat()\n");
    for (int i = 0; i < n; i++)
    {
        bool results[m];
        SSE_ScalarCompares_SPFP(a[i], b[i], (UInt8*) results);
        printf("a: %8f b: %8f\n", a[i], b[i]);
        for (int j = 0; j < m; j++)
            printf("  %s=%d", OpStrings[j], results[j]);
        printf("\n");
    }
}


void Test_SSECompares_DPFP(void)
{
    const int n = 4;
    double a[n] = { 120.0, 250.0, 300.0, 42.0 };
    double b[n] = { 130.0, 240.0, 300.0, 0.0 };
    // Set NAN test value
    b[n - 1] = numeric_limits<double>::quiet_NaN();
    printf("\nResults for SseSfpCompareDouble()\n");
    for (int i = 0; i < n; i++)
    {
        bool results[m];
        SSE_ScalarCompares_DPFP(a[i], b[i], (UInt8*)results);
        printf("a: %8lf b: %8lf\n", a[i], b[i]);
        for (int j = 0; j < m; j++)
            printf("  %s=%d", OpStrings[j], results[j]);
        printf("\n");
    }
}



const SSE_RoundingMode SseRmVals[] = { 
    SSE_RoundingMode::NEAREST   , 
    SSE_RoundingMode::DOWN      , 
    SSE_RoundingMode::UP        , 
    SSE_RoundingMode::TRUNCATE  };


const char* SseRmStrings[] = { "Nearest", "Down", "Up", "Truncate" };

void TEST_SSE_ScalarConvertion(void)
{
    SSE_ScalarType src1, src2;
    SSE_ScalarType des1, des2;
    const int num_rm = sizeof(SseRmVals) / sizeof(SSE_RoundingMode);
    UInt32 mxcsr_save = SSE_GetMXCSR();
    src1.f32 = (float)M_PI;
    src2.f64 = -M_E;
    for (int i = 0; i < num_rm; i++)
    {
        SSE_RoundingMode rm1 = SseRmVals[i];
        SSE_RoundingMode rm2;
        SSE_SetMXCSRRoundingMode(rm1);
        rm2 = SSE_GetMXCSRRoundingMode();
        if (rm2 != rm1)
        {
            printf("  SSE rounding mode change failed)\n");
            printf("  rm1: %d  rm2: %d\n", rm1, rm2);
        }
        else
        {
            printf("X86-SSE rounding mode = %s\n", SseRmStrings[rm2]);
            SSE_ScalarConvertion(&des1, &src1, SSE_ScalarConvertOperation::F32_TO_INT32);
            printf("  cvtss2si: %12lf --> %6d\n", src1.f32, des1.i32);
            SSE_ScalarConvertion(&des2, &src2, SSE_ScalarConvertOperation::F64_TO_INT32);
            printf("  cvtsd2si: %12lf --> %6d\n", src2.f64, des2.i32);
        }
    }
    SSE_SetMXCSR(mxcsr_save);
}


void Test_SSE_SPFP_ShereVolumeArea(void)
{
    const double r[] = { -1.0, 0.0, 1.0, 2.0, 3.0, 5.0, 10.0, 20.0 };
    int num_r = sizeof(r) / sizeof(double);
    for (int i = 0; i < num_r; i++)
    {
        double sa, v;
        bool rc = SSE_SPFP_CalcSphereAreaVolume(r[i], &sa, &v);
        printf("rc: %d  r: %8.2lf  sa: %10.4lf  vol: %10.4lf\n", rc, r[i], sa, v);
    }
}

#define PDATA PARALLELOGRAMD
#define SetPdata SetParallelogramsData

void Test_SSE_SPFP_Parallelograms(void)
{
    size_t spd1 = sizeof(PDATA);
    size_t spd2 = SizeofPdataX86_;
    if (spd1 != spd2)
        printf("PDATA size discrepancy [%d, %d]", spd1, spd2);
    else
    {

        printf("sizeof(PDATA):      %d\n", spd1);
        printf("Offset of A:        %d\n", offsetof(PDATA, A));
        printf("Offset of B:        %d\n", offsetof(PDATA, B));
        printf("Offset of Alpha:    %d\n", offsetof(PDATA, Alpha));
        printf("Offset of Beta:     %d\n", offsetof(PDATA, Beta));
        printf("Offset of H         %d\n", offsetof(PDATA, H));
        printf("Offset of Area:     %d\n", offsetof(PDATA, Area));
        printf("Offset of P:        %d\n", offsetof(PDATA, P));
        printf("Offset of Q:        %d\n", offsetof(PDATA, Q));
        printf("Offset of BadValue  %d\n", offsetof(PDATA, BadValue));
        printf("Offset of Pad       %d\n", offsetof(PDATA, Pad));
    }
    const int n = 10;
    PDATA pdata[n];
    // Create some test parallelograms
    SetPdata(&pdata[0], -1.0, 1.0, 60.0);
    SetPdata(&pdata[1], 1.0, -1.0, 60.0);
    SetPdata(&pdata[2], 1.0, 1.0, 181.0);
    SetPdata(&pdata[3], 1.0, 1.0, 90.0);
    SetPdata(&pdata[4], 3.0, 4.0, 90.0);
    SetPdata(&pdata[5], 2.0, 3.0, 30.0);
    SetPdata(&pdata[6], 3.0, 2.0, 60.0);
    SetPdata(&pdata[7], 4.0, 2.5, 120.0);
    SetPdata(&pdata[8], 5.0, 7.125, 135.0);
    SetPdata(&pdata[9], 8.0, 8.0, 165.0);
    SSE_SPFP_Parallelograms(pdata, n);
    for (int i = 0; i < n; i++)
    {
        PDATA* p = &pdata[i];
        printf("\npdata[%d] - BadValue = %d\n", i, p->BadValue);
        printf("A: %12.6lf B: %12.6lf\n", p->A, p->B);
        printf("Alpha: %12.6lf Beta: %12.6lf\n", p->Alpha, p->Beta);
        printf("H: %12.6lf Area: %12.6lf\n", p->H, p->Area);
        printf("P: %12.6lf Q: %12.6lf\n", p->P, p->Q);
    }

}
