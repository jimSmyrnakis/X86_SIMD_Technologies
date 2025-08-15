#include "TestMMX.hpp"
#include <stdio.h>



void MMX_TestAddBytes(void)
{
    MMXValue a, b, c;
    char buff[256];
    // Packed byte addition - signed integers
    a.i8[0] = 50;   b.i8[0] = 30;
    a.i8[1] = 80;   b.i8[1] = 64;
    a.i8[2] = -27;  b.i8[2] = -32;
    a.i8[3] = -70;  b.i8[3] = -80;
    a.i8[4] = -42;  b.i8[4] = 90;
    a.i8[5] = 60;   b.i8[5] = -85;
    a.i8[6] = 64;   b.i8[6] = 90;
    a.i8[7] = 100;  b.i8[7] = -30;
    printf("\n\nPacked byte addition - signed integers\n");
    printf("a:  %s\n", a.ToString_i8(buff, sizeof(buff)));
    printf("b:  %s\n", b.ToString_i8(buff, sizeof(buff)));
    c = MMX_Add(a, b, MMXAddOperation::MMX_ADD_BYTE_WRAP);
    printf("\npaddb results\n");
    printf("c:  %s\n", c.ToString_i8(buff, sizeof(buff)));
    c = MMX_Add(a, b, MMXAddOperation::MMX_ADD_SBYTE_SATURATE);
    printf("\npaddsb results\n");
    printf("c:  %s\n", c.ToString_i8(buff, sizeof(buff)));
    // Packed byte addition - unsigned integers
    a.u8[0] = 50;  b.u8[0] = 30;
    a.u8[1] = 80;  b.u8[1] = 64;
    a.u8[2] = 132; b.u8[2] = 130;
    a.u8[3] = 200; b.u8[3] = 180;
    a.u8[4] = 42;  b.u8[4] = 90;
    a.u8[5] = 60;  b.u8[5] = 85;
    a.u8[6] = 140; b.u8[6] = 160;
    a.u8[7] = 10;  b.u8[7] = 14;
    printf("\n\nPacked byte addition - unsigned integers\n");
    printf("a:  %s\n", a.ToString_u8(buff, sizeof(buff)));
    printf("b:  %s\n", b.ToString_u8(buff, sizeof(buff)));
    c = MMX_Add(a, b, MMXAddOperation::MMX_ADD_BYTE_WRAP);
    printf("\npaddb results\n");
    printf("c:  %s\n", c.ToString_u8(buff, sizeof(buff)));
    c = MMX_Add(a, b, MMXAddOperation::MMX_ADD_UBYTE_SATURATE);
    printf("\npaddusb results\n");
    printf("c:  %s\n", c.ToString_u8(buff, sizeof(buff)));
}



void MMX_TestAddWords(void)
{
    MMXValue a, b, c;
    char buff[256];
    // Packed word addition - signed integers
    a.i16[0] = 550;     b.i16[0] = 830;
    a.i16[1] = 30000;   b.i16[1] = 5000;
    a.i16[2] = -270;    b.i16[2] = -320;
    a.i16[3] = -7000;   b.i16[3] = -32000;
    printf("\n\nPacked word addition - signed integers\n");
    printf("a:  %s\n", a.ToString_i16(buff, sizeof(buff)));
    printf("b:  %s\n", b.ToString_i16(buff, sizeof(buff)));
    c = MMX_Add(a, b, MMXAddOperation::MMX_ADD_WORD_WRAP);
    printf("\npaddw results\n");
    printf("c:  %s\n", c.ToString_i16(buff, sizeof(buff)));
    c = MMX_Add(a, b, MMXAddOperation::MMX_ADD_SWORD_SATURATE);
    printf("\npaddsw results\n");
    printf("c:  %s\n", c.ToString_i16(buff, sizeof(buff)));
    // Packed word addition - unsigned integers
    a.u16[0] = 50;     b.u16[0] = 30;
    a.u16[1] = 48000;  b.u16[1] = 20000;
    a.u16[2] = 132;    b.u16[2] = 130;
    a.u16[3] = 10000;  b.u16[3] = 60000;
    printf("\n\nPacked word addition - unsigned integers\n");
    printf("a:  %s\n", a.ToString_u16(buff, sizeof(buff)));
    printf("b:  %s\n", b.ToString_u16(buff, sizeof(buff)));
    c = MMX_Add(a, b, MMXAddOperation::MMX_ADD_WORD_WRAP);
    printf("\npaddw results\n");
    printf("c:  %s\n", c.ToString_u16(buff, sizeof(buff)));
    c = MMX_Add(a, b, MMXAddOperation::MMX_ADD_UWORD_SATURATE);
    printf("\npaddusw results\n");
    printf("c:  %s\n", c.ToString_u16(buff, sizeof(buff)));
}


void MMX_TestShiftWord(void)
{
    MMXValue a, b;
    int count;
    char buff[256];
    a.u16[0] = 0x1234;
    a.u16[1] = 0xFF00;
    a.u16[2] = 0x00CC;
    a.u16[3] = 0x8080;
    count = 2;
    MMX_Shift(a, MMXShiftOperation::MMX_SHLL_WORD, count, &b);
    printf("\nResults for psllw - count = %d\n", count);
    printf("a: %s\n", a.ToString_x16(buff, sizeof(buff)));
    printf("b: %s\n", b.ToString_x16(buff, sizeof(buff)));
    MMX_Shift(a, MMXShiftOperation::MMX_SHRL_WORD, count, &b);
    printf("\nResults for psrlw - count = %d\n", count);
    printf("a: %s\n", a.ToString_x16(buff, sizeof(buff)));
    printf("b: %s\n", b.ToString_x16(buff, sizeof(buff)));
    MMX_Shift(a, MMXShiftOperation::MMX_SHRA_WORD, count, &b);
    printf("\nResults for psraw - count = %d\n", count);
    printf("a: %s\n", a.ToString_x16(buff, sizeof(buff)));
    printf("b: %s\n", b.ToString_x16(buff, sizeof(buff)));
}



void MMX_TestShiftDWord(void)
{
    MMXValue a, b;
    int count;
    char buff[256];
    a.u32[0] = 0x00010001;
    a.u32[1] = 0x80008000;
    count = 3;
    MMX_Shift(a, MMXShiftOperation::MMX_SHLL_DWORD, count, &b);
    printf("\nResults for pslld - count = %d\n", count);
    printf("a: %s\n", a.ToString_x32(buff, sizeof(buff)));
    printf("b: %s\n", b.ToString_x32(buff, sizeof(buff)));
    MMX_Shift(a, MMXShiftOperation::MMX_SHRL_DWORD, count, &b);
    printf("\nResults for psrld - count = %d\n", count);
    printf("a: %s\n", a.ToString_x32(buff, sizeof(buff)));
    printf("b: %s\n", b.ToString_x32(buff, sizeof(buff)));
    MMX_Shift(a, MMXShiftOperation::MMX_SHRA_DWORD, count, &b);
    printf("\nResults for psrad - count = %d\n", count);
    printf("a: %s\n", a.ToString_x32(buff, sizeof(buff)));
    printf("b: %s\n", b.ToString_x32(buff, sizeof(buff)));
}


void MMX_TestMultiplyWord(void) {
    MMXValue a, b, prod_lo, prod_hi;
    char buff[256];
    a.i16[0] = 10;      b.i16[0] = 2000;
    a.i16[1] = 30;      b.i16[1] = -4000;
    a.i16[2] = -50;     b.i16[2] = 6000;
    a.i16[3] = -70;     b.i16[3] = -8000;
    MMX_MultiplyWord(a, b, &prod_lo, &prod_hi);
    printf("\nResults for MmxMulSignedWord_\n");
    printf("a: %s\n", a.ToString_i16(buff, sizeof(buff)));
    printf("b: %s\n\n", b.ToString_i16(buff, sizeof(buff)));
    printf("prod_lo: %s\n", prod_lo.ToString_i32(buff, sizeof(buff)));
    printf("prod_hi: %s\n", prod_hi.ToString_i32(buff, sizeof(buff)));
}

void MMX_TestDotProductWord(void) {
    MMXValue a, b, dotprod;
    char buff[256];
    a.i16[0] =  1;      b.i16[0] = -2;
    a.i16[1] = -2;      b.i16[1] =  4;
    a.i16[2] = -3;      b.i16[2] = -8;
    a.i16[3] =  4;      b.i16[3] = 16;
    MMX_DotProductWord(a, b, &dotprod);
    printf("\nResults for MmxMulSignedWord_\n");
    printf("a: %s\n", a.ToString_i16(buff, sizeof(buff)));
    printf("b: %s\n\n", b.ToString_i16(buff, sizeof(buff)));
    printf("dotprod: %s\n", dotprod.ToString_i32(buff, sizeof(buff)));
}