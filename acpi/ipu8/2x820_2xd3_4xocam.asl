/*
 * SPDX-License-Identifier: GPL-2.0
 * Copyright (c) 2026 Intel Corporation.
 *
 * SSDT overlay: Mixed AR0820 + D3 ISX031 GMSL camera configuration on IPU8 platform
 *   One MAX96724 deserializer (DES0) using a single 3-lane PHY2 to IPU MIPI port 0 on the IPU8 platform,
 *   all cameras are fronted by MAX9295A serializers:
 *     - LINK0 = AR0820 camera  -> DES PHY2 -> IPU MIPI port 0
 *     - LINK1 = AR0820 camera  -> DES PHY2 -> IPU MIPI port 0
 *     - LINK2 = D3 ISX031 camera -> DES PHY2 -> IPU MIPI port 0
 *     - LINK3 = D3 ISX031 camera -> DES PHY2 -> IPU MIPI port 0
 *   A second MAX96724 (DES1, I2C bus 0) carries 4x ISX031 (serializers at 0x62) on PHY0 -> IPU MIPI port 2.
 *   The link to PHY routing itself is done at runtime by the max96724 driver; ACPI only
 *   declares the DES PHY (CSI2Bus) and its IPU port.
 *
 * DES-level defines (set per DESx, undef'd at the end of each Device):
 *   DES_PHY_TYPE       - DES PHY type (0 for CPHY, 1 for DPHY)
 *   DES_I2C_ADDR       - DES I2C slave address (e.g. 0x0027 for MAX96724)
 *   DES_LANES          - Number of MIPI data lanes per PHY (e.g. 2, 3, 4)
 *   DES_INTERNAL_PHY   - DES internal PHY (PHY0 = 4, PHY1 = 5, PHY2 = 6, PHY3 = 7)
 *   DES_TO_MIPI_PORT   - DES connected to IPU0 MIPI port (e.g. 0/1/2/3)
 *   DES_I2C_BUS        - DES I2C bus path (e.g. "\\_SB.PC00.I2C1")
 *   DES_PATH           - DES ACPI path string (e.g. "\\_SB.PC00.DES0")
 *   DES_REF            - DES ACPI namespace reference (e.g. \_SB.PC00.DES0)
 *   LINK_FREQ          - Link frequency of PHY2
 *
 * Channel-level defines (set per CHxx, undef'd by _des_ch_common_*.asl):
 *   DESCH_LINK_NUM     - Channel/link number (0..3) - used for _ADR, reg, SER remote port
 *   DESCH_CH           - Channel device name (e.g. CH00)
 *   DESCH_SER          - Serializer device name (e.g. SER0)
 *   DESCH_CAM          - Camera device name (e.g. CAM0)
 *   DESCH_SER_I2C      - SER I2C slave address (e.g. 0x40 for MAX9295A)
 *   DESCH_CH_PATH      - CHxx ACPI path string (e.g. "\\_SB.PC00.DES0.CH00")
 *   DESCH_SER_PATH     - SERx ACPI path string (e.g. "\\_SB.PC00.DES0.CH00.SER0")
 *   DESCH_SER_REF      - SERx ACPI namespace reference (e.g. \_SB.PC00.DES0.CH00.SER0)
 *   DESCH_SER_GPIOREF  - SERx GPIO controller reference (e.g. ^^SER0)
 *   CAM_ALIAS          - Camera alias I2C address used in i2c-alias-pool of the SER
 *   CAM_LANES          - Number of MIPI data lanes for the camera (e.g. 2, 3, 4)
 */

DefinitionBlock ("", "SSDT", 2, "", "IMG_IPU", 0x20260905)
{
    External (_SB.PC00, DeviceObj) // Root device

    Include ("_ipu.asl")

    Scope (\_SB.PC00)
    {
        Device (DES0)
        {
            /*
             * For detailed explanation of each define,
             * please refer to the comment block at the top of this file.
             */

            // DES-level defines for DES0: single 3-lane PHY2 -> MIPI port 0 for all four links.
            #define DES_PHY_TYPE 0
            #define DES_I2C_ADDR 0x0027
            #define DES_LANES 3
            #define DES_INTERNAL_PHY 6
            #define DES_TO_MIPI_PORT 0
            #define DES_I2C_BUS "\\_SB.PC00.I2C1"
            #define DES_PATH "\\_SB.PC00.DES0"
            #define DES_REF \_SB.PC00.DES0
            #define LINK_FREQ 1150000000
            #include "_des_common_max96724.asl"

            // Channel 0 (AR0820)
            #define DESCH_CH CH00
            #define DESCH_SER SER0
            #define DESCH_CAM CAM0
            #define DESCH_CH_PATH "\\_SB.PC00.DES0.CH00"
            #define DESCH_SER_PATH "\\_SB.PC00.DES0.CH00.SER0"
            #define DESCH_SER_REF \_SB.PC00.DES0.CH00.SER0
            #define DESCH_LINK_NUM 0
            #define DESCH_SER_I2C 0x40
            #define DESCH_SER_GPIOREF ^^SER0
            #define DESCH_SER_EXTRA_GPIO_PIN 7
            #define CAM_ALIAS 0x36
            #define CAM_LANES 4
            #include "_des_ch_common_ar0820.asl"
            #undef DESCH_CH
            #undef DESCH_SER
            #undef DESCH_CAM
            #undef DESCH_CH_PATH
            #undef DESCH_SER_PATH
            #undef DESCH_SER_REF
            #undef DESCH_LINK_NUM
            #undef DESCH_SER_I2C
            #undef DESCH_SER_GPIOREF
            #undef DESCH_SER_EXTRA_GPIO_PIN
            #undef CAM_ALIAS
            #undef CAM_LANES

            // Channel 1 (AR0820)
            #define DESCH_CH CH01
            #define DESCH_SER SER1
            #define DESCH_CAM CAM1
            #define DESCH_CH_PATH "\\_SB.PC00.DES0.CH01"
            #define DESCH_SER_PATH "\\_SB.PC00.DES0.CH01.SER1"
            #define DESCH_SER_REF \_SB.PC00.DES0.CH01.SER1
            #define DESCH_LINK_NUM 1
            #define DESCH_SER_I2C 0x40
            #define DESCH_SER_GPIOREF ^^SER1
            #define DESCH_SER_EXTRA_GPIO_PIN 7
            #define CAM_ALIAS 0x37
            #define CAM_LANES 4
            #include "_des_ch_common_ar0820.asl"
            #undef DESCH_CH
            #undef DESCH_SER
            #undef DESCH_CAM
            #undef DESCH_CH_PATH
            #undef DESCH_SER_PATH
            #undef DESCH_SER_REF
            #undef DESCH_LINK_NUM
            #undef DESCH_SER_I2C
            #undef DESCH_SER_GPIOREF
            #undef DESCH_SER_EXTRA_GPIO_PIN
            #undef CAM_ALIAS
            #undef CAM_LANES

            // Channel 2 (D3 ISX031)
            #define DESCH_CH CH02
            #define DESCH_SER SER2
            #define DESCH_CAM CAM2
            #define DESCH_CH_PATH "\\_SB.PC00.DES0.CH02"
            #define DESCH_SER_PATH "\\_SB.PC00.DES0.CH02.SER2"
            #define DESCH_SER_REF \_SB.PC00.DES0.CH02.SER2
            #define DESCH_LINK_NUM 2
            #define DESCH_SER_I2C 0x40
            #define DESCH_SER_GPIOREF ^^SER2
            #define CAM_ALIAS 0x38
            #define CAM_LANES 2
            #include "_des_ch_common_isx031.asl"
            #undef DESCH_CH
            #undef DESCH_SER
            #undef DESCH_CAM
            #undef DESCH_CH_PATH
            #undef DESCH_SER_PATH
            #undef DESCH_SER_REF
            #undef DESCH_LINK_NUM
            #undef DESCH_SER_I2C
            #undef DESCH_SER_GPIOREF
            #undef CAM_ALIAS
            #undef CAM_LANES

            // Channel 3 (D3 ISX031)
            #define DESCH_CH CH03
            #define DESCH_SER SER3
            #define DESCH_CAM CAM3
            #define DESCH_CH_PATH "\\_SB.PC00.DES0.CH03"
            #define DESCH_SER_PATH "\\_SB.PC00.DES0.CH03.SER3"
            #define DESCH_SER_REF \_SB.PC00.DES0.CH03.SER3
            #define DESCH_LINK_NUM 3
            #define DESCH_SER_I2C 0x40
            #define DESCH_SER_GPIOREF ^^SER3
            #define CAM_ALIAS 0x39
            #define CAM_LANES 2
            #include "_des_ch_common_isx031.asl"
            #undef DESCH_CH
            #undef DESCH_SER
            #undef DESCH_CAM
            #undef DESCH_CH_PATH
            #undef DESCH_SER_PATH
            #undef DESCH_SER_REF
            #undef DESCH_LINK_NUM
            #undef DESCH_SER_I2C
            #undef DESCH_SER_GPIOREF
            #undef CAM_ALIAS
            #undef CAM_LANES

            // Clean up DES0-level defines
            #undef DES_PHY_TYPE
            #undef DES_I2C_ADDR
            #undef DES_LANES
            #undef DES_INTERNAL_PHY
            #undef DES_TO_MIPI_PORT
            #undef DES_I2C_BUS
            #undef DES_PATH
            #undef DES_REF
            #undef LINK_FREQ
        }

        Device (DES1)
        {
            /*
             * For detailed explanation of each define,
             * please refer to the comment block at the top of this file.
             */

            // DES-level defines for DES1 (4x ISX031, serializers at I2C 0x62): PHY0 -> MIPI port 2.
            #define DES_PHY_TYPE 0
            #define DES_I2C_ADDR 0x0027
            #define DES_LANES 2
            #define DES_INTERNAL_PHY 4
            #define DES_TO_MIPI_PORT 2
            #define DES_I2C_BUS "\\_SB.PC00.I2C0"
            #define DES_PATH "\\_SB.PC00.DES1"
            #define DES_REF \_SB.PC00.DES1
            #define LINK_FREQ 1150000000
            #include "_des_common_max96724.asl"

            // Channel 0 (ISX031)
            #define DESCH_CH CH00
            #define DESCH_SER SER0
            #define DESCH_CAM CAM0
            #define DESCH_CH_PATH "\\_SB.PC00.DES1.CH00"
            #define DESCH_SER_PATH "\\_SB.PC00.DES1.CH00.SER0"
            #define DESCH_SER_REF \_SB.PC00.DES1.CH00.SER0
            #define DESCH_LINK_NUM 0
            #define DESCH_SER_I2C 0x62
            #define DESCH_SER_GPIOREF ^^SER0
            #define CAM_ALIAS 0x54
            #define CAM_LANES 4
            #include "_des_ch_common_isx031.asl"
            #undef DESCH_CH
            #undef DESCH_SER
            #undef DESCH_CAM
            #undef DESCH_CH_PATH
            #undef DESCH_SER_PATH
            #undef DESCH_SER_REF
            #undef DESCH_LINK_NUM
            #undef DESCH_SER_I2C
            #undef DESCH_SER_GPIOREF
            #undef CAM_ALIAS
            #undef CAM_LANES

            // Channel 1 (ISX031)
            #define DESCH_CH CH01
            #define DESCH_SER SER1
            #define DESCH_CAM CAM1
            #define DESCH_CH_PATH "\\_SB.PC00.DES1.CH01"
            #define DESCH_SER_PATH "\\_SB.PC00.DES1.CH01.SER1"
            #define DESCH_SER_REF \_SB.PC00.DES1.CH01.SER1
            #define DESCH_LINK_NUM 1
            #define DESCH_SER_I2C 0x62
            #define DESCH_SER_GPIOREF ^^SER1
            #define CAM_ALIAS 0x55
            #define CAM_LANES 4
            #include "_des_ch_common_isx031.asl"
            #undef DESCH_CH
            #undef DESCH_SER
            #undef DESCH_CAM
            #undef DESCH_CH_PATH
            #undef DESCH_SER_PATH
            #undef DESCH_SER_REF
            #undef DESCH_LINK_NUM
            #undef DESCH_SER_I2C
            #undef DESCH_SER_GPIOREF
            #undef CAM_ALIAS
            #undef CAM_LANES

            // Channel 2 (ISX031)
            #define DESCH_CH CH02
            #define DESCH_SER SER2
            #define DESCH_CAM CAM2
            #define DESCH_CH_PATH "\\_SB.PC00.DES1.CH02"
            #define DESCH_SER_PATH "\\_SB.PC00.DES1.CH02.SER2"
            #define DESCH_SER_REF \_SB.PC00.DES1.CH02.SER2
            #define DESCH_LINK_NUM 2
            #define DESCH_SER_I2C 0x62
            #define DESCH_SER_GPIOREF ^^SER2
            #define CAM_ALIAS 0x56
            #define CAM_LANES 4
            #include "_des_ch_common_isx031.asl"
            #undef DESCH_CH
            #undef DESCH_SER
            #undef DESCH_CAM
            #undef DESCH_CH_PATH
            #undef DESCH_SER_PATH
            #undef DESCH_SER_REF
            #undef DESCH_LINK_NUM
            #undef DESCH_SER_I2C
            #undef DESCH_SER_GPIOREF
            #undef CAM_ALIAS
            #undef CAM_LANES

            // Channel 3 (ISX031)
            #define DESCH_CH CH03
            #define DESCH_SER SER3
            #define DESCH_CAM CAM3
            #define DESCH_CH_PATH "\\_SB.PC00.DES1.CH03"
            #define DESCH_SER_PATH "\\_SB.PC00.DES1.CH03.SER3"
            #define DESCH_SER_REF \_SB.PC00.DES1.CH03.SER3
            #define DESCH_LINK_NUM 3
            #define DESCH_SER_I2C 0x62
            #define DESCH_SER_GPIOREF ^^SER3
            #define CAM_ALIAS 0x57
            #define CAM_LANES 4
            #include "_des_ch_common_isx031.asl"
            #undef DESCH_CH
            #undef DESCH_SER
            #undef DESCH_CAM
            #undef DESCH_CH_PATH
            #undef DESCH_SER_PATH
            #undef DESCH_SER_REF
            #undef DESCH_LINK_NUM
            #undef DESCH_SER_I2C
            #undef DESCH_SER_GPIOREF
            #undef CAM_ALIAS
            #undef CAM_LANES

            // Clean up DES1-level defines
            #undef DES_PHY_TYPE
            #undef DES_I2C_ADDR
            #undef DES_LANES
            #undef DES_INTERNAL_PHY
            #undef DES_TO_MIPI_PORT
            #undef DES_I2C_BUS
            #undef DES_PATH
            #undef DES_REF
            #undef LINK_FREQ
        }
    }
}
