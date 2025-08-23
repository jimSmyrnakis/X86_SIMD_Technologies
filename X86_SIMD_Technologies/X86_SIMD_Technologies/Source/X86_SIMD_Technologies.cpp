
#include <iostream>
#include "Tests/MMX/TestMMX.hpp"
#include "Tests/MMX/Algo/TestAlgo.hpp"
#include "Tests/SSE/TestSSE.hpp"
#include "Tests/SSE/Algo/Algo.hpp"
int main()
{
    //MMX_TestAddBytes();
	//MMX_TestAddWords();
	//MMX_TestShiftWord();
	//MMX_TestShiftDWord();
	//MMX_TestMultiplyWord();
	//MMX_TestMinMax();
	//MMX_TestCaculateMean();
	//MMX_TestDotProductWord();


	//SSE Scalar Functions Testing
	//SSE_TestScalarSimpleMaths_SPFP();
	//SSE_TestScalarSimpleMaths_DPFP();
	//Test_SSECompares_SPFP();
	//Test_SSECompares_DPFP();
	//TEST_SSE_ScalarConvertion();
	//Test_SSE_SPFP_ShereVolumeArea();
	//Test_SSE_SPFP_Parallelograms();

	//Test_SSE_Packed_F32();
	//Test_SSE_Packed_F32Compare();
	//Test_SSE_Packed_ConvertF32();
	//Test_SSE_Packed_ConvertF64();
	//Test_SSE_Packed_LeastSquares();
	Test_SSE_Packed_Mat4Mul();
	return 0;
}
