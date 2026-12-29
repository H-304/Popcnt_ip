
#include "xparameters.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "xil_types.h"

#define BASE_ADDR 0x44A00000U

#define DATA_IN     0x00
#define POPCNT_OUT  0x04
#define CLZ_OUT     0x08
#define CTZ_OUT     0x0C

int main(void)
{
    u32 test_data[] = {
        0x00000000,
        0xFFFFFFFF,
        0x00000001,
        0x80000000,
        0x00000058,
        0xAAAAAAAA,
        0x55555555,
        0x80000001,
        0x12345678,
        0x0000FFFF
    };

    u32 expected[][3] = {
        {0, 32, 32},
        {32, 0, 0},
        {1, 31, 0},
        {1, 0, 31},
        {3, 25, 3},
        {16, 0, 1},
        {16, 1, 0},
        {2, 0, 0},
        {13, 3, 3},
        {16, 16, 0}
    };

    u32 popcnt;
    u32 clz;
    u32 ctz;
    u32 pass = 0;
    u32 fail = 0;
    int i;

    xil_printf("\r\n");
    xil_printf("============== POPCNT_IP TEST ==============\r\n");
    xil_printf("BASE ADDRESS: 0x%08x\r\n\r\n", BASE_ADDR);

    xil_printf("TEST  DATA_IN     POPCNT  CLZ  CTZ  RESULT\r\n");
    xil_printf("--------------------------------------------\r\n");

    for (i = 0; i < 10; i++)
    {
        Xil_Out32(BASE_ADDR + DATA_IN, test_data[i]);

        popcnt = Xil_In32(BASE_ADDR + POPCNT_OUT);
        clz = Xil_In32(BASE_ADDR + CLZ_OUT);
        ctz = Xil_In32(BASE_ADDR + CTZ_OUT);

        xil_printf("%02d    0x%08x  %02d      %02d   %02d   ",
                   i + 1, test_data[i], popcnt, clz, ctz);

        if (popcnt == expected[i][0] &&
            clz == expected[i][1] &&
            ctz == expected[i][2])
        {
            xil_printf("PASS\r\n");
            pass++;
        }
        else
        {
            xil_printf("FAIL\r\n");
            fail++;
        }
    }

    xil_printf("--------------------------------------------\r\n");
    xil_printf("\r\n===== SUMMARY =====\r\n");
    xil_printf("TOTAL: 10\r\n");
    xil_printf("PASS : %d\r\n", pass);
    xil_printf("FAIL : %d\r\n", fail);
    xil_printf("===================\r\n");

    while (1)
    {
    }

    return 0;
}
