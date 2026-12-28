#if defined(__BORLANDC__)
#include <stdint.h>
#ifndef PRIX16
#define PRIX16 "X"
#endif
#ifndef PRIX32
#define PRIX32 "X"
#endif
#ifndef PRIX64
#define PRIX64 "I64X"
#endif
#else
#include <inttypes.h>
#endif
#include <stdio.h>

#include "crc/catalog.h"
#include "crc/lib.h"

#define crc_print_table(__algo) \
    do { \
        int i; \
        CRC_CONCAT(Crc, CRC_DO_EXPAND_RWIDTH __algo) * crc; \
        crc = CRC_TRICAT(crc, CRC_DO_EXPAND_RWIDTH __algo, _init_)(CRC_EXPAND_CTOR(__algo)); \
        printf("static const uint" CRC_STR(CRC_DO_EXPAND_RWIDTH __algo) "_t CRC_TABLE[256] = {\n"); \
        for(i = 0; i != 256; ++i) { \
            printf("%s0x%0*" CRC_CONCAT(PRIX, CRC_DO_EXPAND_RWIDTH __algo) ",%s", \
                   i % 8 ? "" : "    ", \
                   CRC_DO_EXPAND_RWIDTH __algo / 4, \
                   crc->table[i], \
                   (i + 1) % 8 ? " " : "\n"); \
        } \
        printf("};\n"); \
    } while(0)

#if CRC_HAS_128BIT_ALGO
#define crc128_print_table(__algo) \
    do { \
        int i; \
        Crc128 *crc; \
        crc = crc128_init_(CRC_EXPAND_CTOR(__algo)); \
        printf("static const __uint128_t CRC_TABLE[256] = {\n"); \
        for(i = 0; i != 256; ++i) { \
            printf("    (__uint128_t)0x%016" PRIX64 " << 64 | 0x%016" PRIX64 ",\n", \
                   (crc_u64)(crc->table[i] >> 64), \
                   (crc_u64)crc->table[i]); \
        } \
        printf("};\n"); \
    } while(0)
#endif /* CRC_HAS_128BIT_ALGO */

int main(void) {
#if CRC_EXPAND_RWIDTH(CRC_NAME) < 128
    crc_print_table(CRC_NAME);
#elif CRC_HAS_128BIT_ALGO
    crc128_print_table(CRC_NAME);
#else
#error "The 128-bit wide Crc algorithm is not supported"
#endif
    return 0;
}
