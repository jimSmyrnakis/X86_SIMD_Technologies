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
            SSE_ScalarConvertion(&des1, &src1, SSE_ConvertOperation::F32_TO_INT32);
            printf("  cvtss2si: %12lf --> %6d\n", src1.f32, des1.i32);
            SSE_ScalarConvertion(&des2, &src2, SSE_ConvertOperation::F64_TO_INT32);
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


void Test_SSE_Packed_F32(void) {
    VECTOR_ALLIGN XmmValue a;
    VECTOR_ALLIGN XmmValue b;
    VECTOR_ALLIGN XmmValue c;

    a.r32[0] =   10.0f; 
    a.r32[1] =  -10.0f;
    a.r32[2] = 2.3456f;
    a.r32[3] =    0.0f; 

    b.r32[0] = 12;
    b.r32[1] = 1;
    b.r32[2] = 2.3456f;
    b.r32[3] = NAN;

    char buffA[128], buffB[128], buffC[128];
    a.ToString_r32(buffA, 128);
    b.ToString_r32(buffB, 128);


    SSE_Packed_F32add(&a, &b, &c);
    c.ToString_r32(buffC, 128);
    printf("SSE Packed Add : a(%s), b(%s) , c(%s)\n", buffA, buffB, buffC);

    SSE_Packed_F32sub(&a, &b, &c);
    c.ToString_r32(buffC, 128);
    printf("SSE Packed Sub : a(%s), b(%s) , c(%s)\n", buffA, buffB, buffC);

    SSE_Packed_F32mul(&a, &b, &c);
    c.ToString_r32(buffC, 128);
    printf("SSE Packed Mul : a(%s), b(%s) , c(%s)\n", buffA, buffB, buffC);

    SSE_Packed_F32div(&a, &b, &c);
    c.ToString_r32(buffC, 128);
    printf("SSE Packed div : a(%s), b(%s) , c(%s)\n", buffA, buffB, buffC);

    SSE_Packed_F32max(&a, &b, &c);
    c.ToString_r32(buffC, 128);
    printf("SSE Packed Max : a(%s), b(%s) , c(%s)\n", buffA, buffB, buffC);

    SSE_Packed_F32min(&a, &b, &c);
    c.ToString_r32(buffC, 128);
    printf("SSE Packed Min : a(%s), b(%s) , c(%s)\n", buffA, buffB, buffC);

    SSE_Packed_F32sqrt(&a, &c);
    c.ToString_r32(buffC, 128);
    printf("SSE Packed Min : a(%s) , c(%s)\n", buffA, buffC);


    a.r32[0] = 1;
    a.r32[1] = 2;
    a.r32[2] = 4;
    a.r32[3] = 8;

    b.r32[0] = 1;
    b.r32[1] = 2;
    b.r32[2] = 4;
    b.r32[3] = 8;

    a.ToString_r32(buffA, 128);
    b.ToString_r32(buffB, 128);
    SSE_Packed_F32dot(&a, &b, &c.r32[0]);
    
    c.ToString_r32(buffC, 128);
    printf("SSE Packed Dot : a(%s), b(%s) , c(%f)\n", buffA,buffB , c.r32[0]);
}


const char* CmpStr[8] =
{
   "EQ", "LT", "LE", "UNORDERED", "NE", "NLT", "NLE", "ORDERED"
};
void Test_SSE_Packed_F32Compare(void)
{
    __declspec(align(16)) XmmValue a;
    __declspec(align(16)) XmmValue b;
    __declspec(align(16)) XmmValue c[8];
    char buff[256];
    a.r32[0] = 2.0;         b.r32[0] = 1.0;
    a.r32[1] = 7.0;         b.r32[1] = 12.0;
    a.r32[2] = -6.0;        b.r32[2] = -6.0;
    a.r32[3] = 3.0;         b.r32[3] = 8.0;
    for (int i = 0; i < 2; i++)
    {
        if (i == 1)
            a.r32[0] = numeric_limits<float>::quiet_NaN();
        SSE_Packed_F32Compare(&a, &b, c);
        printf("\nResults for SsePfpCompareFloat_ (Iteration %d)\n", i);
        printf("a: %s\n", a.ToString_r32(buff, sizeof(buff)));
        printf("b: %s\n", b.ToString_r32(buff, sizeof(buff)));
        printf("\n");
        for (int j = 0; j < 8; j++)
        {
            char* s = c[j].ToString_x32(buff, sizeof(buff));
            printf("%10s: %s\n", CmpStr[j], s);
        }
    }
}

void Test_SSE_Packed_ConvertF32(void)
{
    _declspec(align(16)) XmmValue a;
    _declspec(align(16)) XmmValue b;
    char buff[256];
    a.i32[0] = 10;
    a.i32[1] = -500;
    a.i32[2] = 600;
    a.i32[3] = -1024;
    SSE_Packed_Convert(&b,&a , SSE_ConvertOperation::INT32_TO_F32);
    printf("\nResults for CvtOp::Cvtdq2ps\n");
    printf("  a: %s\n", a.ToString_i32(buff, sizeof(buff)));
    printf("  b: %s\n", b.ToString_r32(buff, sizeof(buff)));
    a.r32[0] = 1.0f / 3.0f;
    a.r32[1] = 2.0f / 3.0f;
    a.r32[2] = -a.r32[0] * 2.0f;
    a.r32[3] = -a.r32[1] * 2.0f;
    SSE_Packed_Convert(&b,&a , SSE_ConvertOperation::F32_TO_INT32);
    printf("\nResults for CvtOp::Cvtps2dq\n");
    printf("  a: %s\n", a.ToString_r32(buff, sizeof(buff)));
    printf("  b: %s\n", b.ToString_i32(buff, sizeof(buff)));
    // cvtps2pd converts the two low-order SPFP values of 'a'
    a.r32[0] = 1.0f / 7.0f;
    a.r32[1] = 2.0f / 9.0f;
    a.r32[2] = 0;
    a.r32[3] = 0;
    SSE_Packed_Convert(&b, &a, SSE_ConvertOperation::F32_TO_F64);
    printf("\nResults for CvtOp::Cvtps2pd\n");
    printf("  a: %s\n", a.ToString_r32(buff, sizeof(buff)));
    printf("  b: %s\n", b.ToString_r64(buff, sizeof(buff)));
}


void Test_SSE_Packed_ConvertF64(void)
{
    _declspec(align(16)) XmmValue a;
    _declspec(align(16)) XmmValue b;
    char buff[256];
    // cvtdq2pd converts the two low-order doubleword integers of 'a'
    a.i32[0] = 10;
    a.i32[1] = -20;
    a.i32[2] = 0;
    a.i32[3] = 0;
    SSE_Packed_Convert(&b,&a , SSE_ConvertOperation::INT32_TO_F64);
    printf("\nResults for CvtOp::Cvtdq2pd\n");
    printf("  a: %s\n", a.ToString_i32(buff, sizeof(buff)));
    printf("  b: %s\n", b.ToString_r64(buff, sizeof(buff)));
    // cvtpd2dq sets the two high-order doublewords of 'b' to zero
    a.r64[0] = M_PI;
    a.r64[1] = M_E;
    SSE_Packed_Convert(&b,&a , SSE_ConvertOperation::F64_TO_INT32);
    printf("\nResults for CvtOp::Cvtpd2dq\n");
    printf("  a: %s\n", a.ToString_r64(buff, sizeof(buff)));
    printf("  b: %s\n", b.ToString_i32(buff, sizeof(buff)));
    // cvtpd2ps sets the two high-order SPFP values of 'b' to zero
    a.r64[0] = M_SQRT2;
    a.r64[1] = M_SQRT1_2;
    SSE_Packed_Convert(&b,&a , SSE_ConvertOperation::F64_TO_F32);
    printf("\nResults for CvtOp::Cvtpd2ps\n");
    printf("  a: %s\n", a.ToString_r64(buff, sizeof(buff)));
    printf("  b: %s\n", b.ToString_r32(buff, sizeof(buff)));
}

void Test_SSE_Packed_Mat4Mul(void)
{
    __declspec(align(16)) Mat4f m_src1;
    __declspec(align(16)) Mat4f m_src2;
    __declspec(align(16)) Mat4f m_des1;
    __declspec(align(16)) Mat4f m_des2;
    Mat4f_SetLine(&m_src1, 0, 10.5, 11, 12, -13.625);
    Mat4f_SetLine(&m_src1, 1, 14, 15, 16, 17.375);
    Mat4f_SetLine(&m_src1, 2, 18.25, 19, 20.125, 21);
    Mat4f_SetLine(&m_src1, 3, 22, 23.875, 24, 25);
    Mat4f_SetLine(&m_src2, 0, 7, 1, 4, 8);
    Mat4f_SetLine(&m_src2, 1, 14, -5, 2, 9);
    Mat4f_SetLine(&m_src2, 2, 10, 9, 3, 6);
    Mat4f_SetLine(&m_src2, 3, 2, 11, -14, 13);
    SSE_Packed_Mat4F32_Mul(&m_des1, m_src1, m_src2);
    SSE_Packed_Mat4F32_Mul(&m_des2, m_src1, m_src2);
    printf("\nResults for SsePfpMatrix4x4Multiply()\n");
    Mat4f_Print(m_src1, "\nMatrix m_src1\n");
    Mat4f_Print(m_src2, "\nMatrix m_src2\n");
    Mat4f_Print(m_des1, "\nMatrix m_des1\n");
    Mat4f_Print(m_des2, "\nMatrix m_des2\n");
}