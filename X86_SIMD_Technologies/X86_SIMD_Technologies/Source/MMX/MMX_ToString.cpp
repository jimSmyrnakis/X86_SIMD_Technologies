#include "MMX.hpp"
#include <stdio.h>
#include <inttypes.h>

char* MMXValue::ToString_i8(char* s, size_t len) {
	if (s == nullptr || len < 1) return nullptr;

	sprintf_s(s, len, 
		"MMXValue: i8[0]=%d, i8[1]=%d, i8[2]=%d, i8[3]=%d, i8[4]=%d, i8[5]=%d, i8[6]=%d, i8[7]=%d",
		i8[0], i8[1], i8[2], i8[3], i8[4], i8[5], i8[6], i8[7]);

	return s;
}

char* MMXValue::ToString_i16(char* s, size_t len) {
	if (s == nullptr || len < 1) return nullptr;

	sprintf_s(s, len,
		"MMXValue: i16[0]=%d, i16[1]=%d, i16[2]=%d, i16[3]=%d",
		i16[0], i16[1], i16[2], i16[3]);

	return s;
}

char* MMXValue::ToString_i32(char* s, size_t len) {
	if (s == nullptr || len < 1) return nullptr;

	sprintf_s(s, len,
		"MMXValue: i32[0]=%d, i32[1]=%d",
		i32[0], i32[1]);

	return s;
}

char* MMXValue::ToString_i64(char* s, size_t len) {
	if (s == nullptr || len < 1) return nullptr;
	sprintf_s(s, len,
		"MMXValue: i64=%lld",
		i64);
	return s;
}









char* MMXValue::ToString_u8(char* s, size_t len) {
	if (s == nullptr || len < 1) return nullptr;

	sprintf_s(s, len,
		"MMXValue: u8[0]=%u, u8[1]=%u, u8[2]=%u, u8[3]=%u, u8[4]=%u, u8[5]=%u, u8[6]=%u, u8[7]=%u",
		u8[0], u8[1], u8[2], u8[3], u8[4], u8[5], u8[6], u8[7]);

	return s;
}

char* MMXValue::ToString_u16(char* s, size_t len) {
	if (s == nullptr || len < 1) return nullptr;

	sprintf_s(s, len,
		"MMXValue: u16[0]=%u, u16[1]=%u, i16[2]=%u, i16[3]=%u",
		u16[0], u16[1], u16[2], u16[3]);

	return s;
}

char* MMXValue::ToString_u32(char* s, size_t len) {
	if (s == nullptr || len < 1) return nullptr;

	sprintf_s(s, len,
		"MMXValue: u32[0]=%u, u32[1]=%u",
		u32[0], u32[1]);

	return s;
}

char* MMXValue::ToString_u64(char* s, size_t len) {
	if (s == nullptr || len < 1) return nullptr;
	sprintf_s(s, len,
		"MMXValue: u64=%" PRIu64,
		(u64));
	return s;
}


char* MMXValue::ToString_x8(char* s, size_t len) {
	if (s == nullptr || len < 1) return nullptr;
	sprintf_s(s, len,
		"MMXValue: x8[0]=%x, x8[1]=%x, x8[2]=%x, x8[3]=%x, x8[4]=%x, x8[5]=%x, x8[6]=%x, x8[7]=%x",
		u8[0], u8[1], u8[2], u8[3], u8[4], u8[5], u8[6], u8[7]);
	return s;
}

char* MMXValue::ToString_x16(char* s, size_t len) {
	if (s == nullptr || len < 1) return nullptr;
	sprintf_s(s, len,
		"MMXValue: x16[0]=%x, x16[1]=%x, x16[2]=%x, x16[3]=%x",
		u16[0], u16[1], u16[2], u16[3]);
	return s;
}

char* MMXValue::ToString_x32(char* s, size_t len) {
	if (s == nullptr || len < 1) return nullptr;
	sprintf_s(s, len,
		"MMXValue: x32[0]=%x, x32[1]=%x",
		u32[0], u32[1]);
	return s;
}

char* MMXValue::ToString_x64(char* s, size_t len) {
	if (s == nullptr || len < 1) return nullptr;
	sprintf_s(s, len,
		"MMXValue: x64=%" PRIx64,
		(u64));
	return s;
}