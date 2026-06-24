#include "hal_data.h"

#include <r_flash_hp.h>
#include <r_qspi.h>

#include <RTT/SEGGER_RTT.h>

#include <cstdint>
#include <optional>
#include <span>

FSP_CPP_HEADER
void R_BSP_WarmStart(bsp_warm_start_event_t event);
FSP_CPP_FOOTER

/*******************************************************************************************************************//**
 * This function is called at various points during the startup process.  This implementation uses the event that is
 * called right before main() to set up the pins.
 *
 * @param[in]  event    Where at in the start up process the code is currently at
 **********************************************************************************************************************/
void R_BSP_WarmStart (bsp_warm_start_event_t event)
{
    if (BSP_WARM_START_RESET == event)
    {
    }

    if (BSP_WARM_START_POST_C == event)
    {
        /* C runtime environment and system clocks are setup. */

        /* Configure pins. */
        R_IOPORT_Open(&IOPORT_CFG_CTRL, &IOPORT_CFG_NAME);

        R_FLASH_HP_Open(&g_flash0_ctrl, &g_flash0_cfg);
        R_FLASH_HP_StartUpAreaSelect(&g_flash0_ctrl, FLASH_STARTUP_AREA_BLOCK1, false);
        R_BSP_FlashCacheDisable();
        R_BSP_FlashCacheEnable();
    }
}

constexpr unsigned long long operator ""_KiB(unsigned long long num)
{
    return num * 1024u;
}

constexpr size_t sectorSize(size_t offset)
{
    // See figure 50.2 of RA6M5 User's Manual
    // Note: end as in std::end i.e. `<` not `<=`
    constexpr size_t last8KSectorEnd = 8u * 8_KiB;
    return offset < last8KSectorEnd ? 8_KiB : 32_KiB;
}

constexpr size_t nextSector(size_t offset)
{
    return (offset & ~(sectorSize(offset) - 1u)) + sectorSize(offset);
}

constexpr std::optional<size_t> destAddress(size_t offset)
{
    // Note: Because of first 8KiB swap we have
    // | Input sector | Output sector |
    // |   0  (0 KiB) |    1  (8 KiB) |
    // |   1  (8 KiB) |           N/A |
    // |   2 (16 KiB) |    2 (16 KiB) |
    // |   3 (24 KiB) |    3 (24 KiB) |
    return
        offset > 16_KiB ? std::optional<size_t>{offset} :
        offset < 8_KiB ? std::optional<size_t>{offset + 8_KiB} :
        std::nullopt;
}

void hal_entry(void)
{
    // Erase old bootloader
    std::span<const uint8_t> src{reinterpret_cast<const uint8_t *>(QSPI_DEVICE_START_ADDRESS + 0x22000), 1024};
    for (
        size_t offset = 0;
        offset < src.size();
        offset = nextSector(offset))
    {
        if (const auto dest = destAddress(offset))
        {
            R_FLASH_HP_Erase(&g_flash0_ctrl, *dest, /*num_blocks=*/1);
        }
    }
    // Copy new bootloader in
    for (
        size_t offset = 0;
        offset < src.size();
        offset = nextSector(offset))
    {
        R_FLASH_HP_Write(&g_flash0_ctrl, (uint32_t)&src[offset], offset, sectorSize(offset));
    }
}
