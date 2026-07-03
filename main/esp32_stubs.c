/**
 * @file esp32_stubs.c
 * @brief Stub implementations for C6-only and WASM-only functions.
 *
 * When building for ESP32 (no PSRAM, no Wi-Fi 6), the C6 sync and WASM
 * runtime modules are excluded from compilation.  This file provides
 * no-op stubs so the rest of the codebase links without modification.
 */

#include "c6_sync_espnow.h"
#include "wasm_runtime.h"
#include "wasm_upload.h"
#include "esp_err.h"
#include "esp_timer.h"
#include <stdint.h>
#include <stdbool.h>

/* ---- c6_sync_espnow stubs ---- */

esp_err_t c6_sync_espnow_init(void)
{
    return ESP_OK;  /* no-op on ESP32 */
}

uint64_t c6_sync_espnow_get_epoch_us(void)
{
    return (uint64_t)esp_timer_get_time();
}

bool c6_sync_espnow_is_leader(void)
{
    return false;
}

bool c6_sync_espnow_is_valid(void)
{
    return false;
}

int64_t c6_sync_espnow_get_offset_us(void)
{
    return 0;
}

int64_t c6_sync_espnow_get_offset_us_smoothed(void)
{
    return 0;
}

uint32_t c6_sync_espnow_tx_count(void)  { return 0; }
uint32_t c6_sync_espnow_tx_fail(void)   { return 0; }
uint32_t c6_sync_espnow_rx_count(void)  { return 0; }
uint32_t c6_sync_espnow_rx_magic_match(void) { return 0; }

/* ---- wasm_runtime stubs ---- */

esp_err_t wasm_runtime_init(void)
{
    return ESP_OK;  /* no-op when WASM is disabled */
}

esp_err_t wasm_runtime_load(const uint8_t *wasm_data, uint32_t wasm_len,
                            uint8_t *module_id)
{
    (void)wasm_data; (void)wasm_len; (void)module_id;
    return ESP_ERR_NOT_SUPPORTED;
}

esp_err_t wasm_runtime_start(uint8_t module_id)
{
    (void)module_id;
    return ESP_ERR_NOT_SUPPORTED;
}

esp_err_t wasm_runtime_stop(uint8_t module_id)
{
    (void)module_id;
    return ESP_ERR_NOT_SUPPORTED;
}

esp_err_t wasm_runtime_unload(uint8_t module_id)
{
    (void)module_id;
    return ESP_ERR_NOT_SUPPORTED;
}

void wasm_runtime_on_frame(const float *phases, const float *amplitudes,
                           const float *variances, uint16_t n_sc,
                           const edge_vitals_pkt_t *vitals)
{
    (void)phases; (void)amplitudes; (void)variances;
    (void)n_sc; (void)vitals;
}

void wasm_runtime_on_timer(void)
{
    /* no-op when WASM is disabled */
}

void wasm_runtime_get_info(wasm_module_info_t *info, uint8_t *count)
{
    (void)info;
    if (count) *count = 0;
}

esp_err_t wasm_runtime_set_manifest(uint8_t module_id, const char *module_name,
                                     uint32_t capabilities, uint32_t max_frame_us)
{
    (void)module_id; (void)module_name;
    (void)capabilities; (void)max_frame_us;
    return ESP_ERR_NOT_SUPPORTED;
}

/* ---- wasm_upload stubs ---- */

esp_err_t wasm_upload_register(httpd_handle_t server)
{
    (void)server;
    return ESP_OK;  /* no-op when WASM is disabled */
}
