# MALTA2 Firmware for Alinx AXKU040

## Overview
This repository contains the **MALTA2 firmware** developed for the **Alinx AXKU040 (Kintex UltraScale)** platform.  
The design is based on the **KC705 firmware**, adapted for the new board and updated for improved readability and maintainability.

Ethernet communication has been migrated from **SGMII** to **RGMII**, using the Xilinx **TEMAC** wrapper for UltraScale devices.

---

## Firmware Information

- **Target Board:** Alinx AXKU040  
- **Vivado Version:** 2021.1  
- **Ethernet Interface:** RGMII (TEMAC wrapper)  
- **IP Address:** `192.168.200.11`  
  - To change the IP address, open and modify the following file:  
    ```
    Malta2Readout_ALINX_V1.srcs/sources_1/ipbus/ipbus_top.vhd
    ```

---

## Development Notes

- The firmware currently operates **functionally stable** with MALTA2 sensor tests.  
- **Asynchronous oversampling modules** will be refactored for improved readability in upcoming revisions.  
- **Slow Control** performance optimization is planned to improve command-response latency.  
- The **base architecture** of the original KC705 design is preserved, except for modifications required by the RGMII interface and asynchronous oversampling logic.  
- A dedicated **technical document** describing the updated architecture and design rationale is being prepared.

---

## Status

✅ Functional tests with MALTA2 sensors – *Ongoing*  
🧩 Oversampling module readability updates – *Planned*  
⚡ Slow Control optimization – *Planned*  

---

## Credits
Developed and maintained by **Fuat Kerem IŞIK**, **Carlos Solans** 2025.  
Based on the original MALTA2 KC705 firmware by **Carlos Solans**, **Valerio Dao**, **Leyre Flores**, and **Ignacio Asensi**.
