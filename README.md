# Gowin USB 2.0 UAC 超带宽 (20 通道) 设备参考设计

> **语言**: [中文](#中文) | [English](#english)

---

<a id="中文"></a>
## 中文

### 1. 项目简介

本项目基于 **高云 GW5A-25A (Arora V)** FPGA,实现了一款 USB 2.0 High-Speed **UAC 2.0 超带宽音频设备**参考设计。设备同时集成 UAC 2.0 音频播放与采集两大核心功能模块,并在 FPGA 内部完成音频回环:

| 功能 | 说明 |
|---|---|
| **UAC 2.0 超带宽播放 (Speaker)** | USB 下行数据流经 EP1 OUT 接收,重组为 32-bit 并行 PCM 音频数据 |
| **UAC 2.0 超带宽采集 (Microphone)** | 32-bit 并行 PCM 音频数据打包为 USB 上行数据流,经 EP2 IN 发送 |
| **内部音频回环 (Loopback)** | Speaker 下行与 Microphone 上行在 FPGA 内部直接回环,便于整链路功能验证 |

音频链路默认采用**异步反馈 (Asynchronous Feedback)** 同步模式。需要特别指出的是,部分主机驱动(如 XMOS 商业版)即使设备描述符声明为异步反馈,也会强制以隐式反馈 (Implicit Feedback) 的形式下发数据,本工程的底层设计已完整兼容并支持此类强制隐式反馈场景。

**适用开发板**: DK_START_GW5A-LV25UG324_v2.0

### 2. 功能特性

- **USB 2.0 High-Speed (480Mbps)**,FPGA 软核实现 USB SoftPHY + Device Controller
- **UAC 2.0 超带宽**,支持 **20 通道**并发传输
- 全面兼容 **44.1 kHz ~ 192 kHz** 采样率、**16 / 24 / 32-bit** 动态位深
- 底层物理接口直接解析 / 输出 **32-bit 并行 PCM** 音频数据
- **异步反馈 (EP81)**:通过测量本地音频时钟相对 USB SOF 的周期数,动态计算 16.16 格式反馈系数,保证主机发包速率与本地消耗速率精准匹配
- **兼容强制隐式反馈**:适配 XMOS 等商业驱动下发隐式反馈的场景
- **动态时钟切换 (DCS)**:49.152 MHz (48k 采样率家族) 与 45.1584 MHz (44.1k 采样率家族) 按主机下发的采样率自动无缝切换
- **高度参数化设计**:通道数、端点映射均可通过宏定义 / parameter 配置
- **免外部 DAC**:音频在 FPGA 内部回环,硬件验证仅需开发板 + USB 线

### 3. 系统框图

```
┌────────────────────────────────────────────────────────────────────┐
│                         FPGA (GW5A-25A)                            │
│                                                                    │
│    ┌───────────────┐       ┌──────────────────────┐                │
│    │  USB 2.0      │◄─────►│  USB Device          │                │
│    │  SoftPHY      │       │  Controller          │                │
│    │  (UTMI)       │       │  + EP0 Ctrl          │                │
│    └───────────────┘       └──────────┬───────────┘                │
│                                       │                            │
│                  ┌────────────────────┼───────────────┐            │
│                  │ EP1 OUT            │ EP81          │ EP2 IN     │
│                  │ (Speaker)          │ (Async FB)    │ (Mic)      │
│                  ▼                    │               ▲            │
│   ┌───────────────────────────────────┼───────────────────────┐    │
│   │          UAC 2.0 Audio Subsystem (20 channels)            │    │
│   │                                                           │    │
│   │    USB 8-bit → usb2pcm → 32-bit parallel PCM              │    │
│   │                                 │                         │    │
│   │                             loopback                      │    │
│   │                                 │                         │    │
│   │    USB 8-bit ← pcm2usb ← 32-bit parallel PCM              │    │
│   └───────────────────────────────────────────────────────────┘    │
│                                                                    │
│   ┌────────────────────────────────────────────────────────────┐   │
│   │  Clock: PLL gen24 (24M) · usb (60M / 960M)                 │   │
│   │         PLL iis + DCS (49.152M / 45.1584M dynamic)         │   │
│   │         PLL fclk (98.304M)                                 │   │
│   └────────────────────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────────────────────┘
```

![功能框图](./docs/picture/functional_diagram.png)

### 4. 参数配置

#### 4.1 全局通道数 (`audio_define.vh`)

| 宏定义 | 功能描述 |
|---|---|
| `CHANNEL_NUM` | 定义音频设备支持的通道数,当前版本固定为 20 |

#### 4.2 端点与接口映射 (`usb_ep_top`)

端点模式定义:

| 模式 | 含义 |
|---|---|
| `0` | DISABLE(端点禁用) |
| `1` | UMS(采用 Ping-Pong RAM,适用于高吞吐量的整包数据交互) |
| `2` | CDC(采用纯 FIFO,适用于低延迟的流式透传) |
| `3` | UAC(采用专用 Audio 缓存机制,适用于等时音频流) |

| 参数名称 | 当前配置值 | 功能描述 |
|---|---|---|
| `EP_OUT_MODE` | `'{ 1:3, 2:0, default:0 }` | OUT 端点映射表。**EP1**:模式 3 (UAC 下行,Serving Speaker);**EP2**:模式 0 (禁用) |
| `EP_IN_MODE` | `'{ 1:0, 2:3, default:0 }` | IN 端点映射表。**EP2**:模式 3 (UAC 上行,Serving Microphone);**EP1**:模式 0 (禁用) |
| `EP_UAC_INTF` | `'{ 2:MIC_INTERFACE, default:0 }` | UAC 接口绑定表。**EP2** 绑定至 Interface 2 (MIC_INTERFACE),用于正确解析主机特定类请求 |

本工程实际启用的端点:

| 端点 | 方向 | 功能 |
|---|---|---|
| EP0 | 双向 | 控制端点:解析 UAC 特定类请求(采样率 / 静音 / 音量) |
| EP1 (OUT) | OUT | UAC 音频下行 (Speaker) |
| EP81 (IN) | IN | Speaker 异步反馈 |
| EP2 (IN) | IN | UAC 音频上行 (Microphone) |

#### 4.3 设备描述符与识别参数 (`usb_desc`)

| 参数 | 默认取值 | 功能描述 |
|---|---|---|
| `VENDORID` | `16'h33AA` | 厂商识别码 (VID) |
| `PRODUCTID` | `16'h1911` | 产品识别码 (PID) |
| `VERSIONBCD` | `16'h0100` | 产品固件版本号 (BCD 格式,此处代表 V1.00) |

### 5. 硬件需求

| 项目 | 规格 / 型号 |
|---|---|
| FPGA 开发板 | DK_START_GW5A-LV25UG324_v2.0 |
| FPGA 器件 | GW5A-25A (LV25UG324) |
| USB 连接线 | USB 2.0 High-Speed 数据线 |
| 音频 DAC | **不需要**(音频在 FPGA 内部回环) |

### 6. 软件 / 工具需求

| 工具 | 版本 / 说明 | 用途 |
|---|---|---|
| Gowin EDA (IDE) | V1.9.12.03 及以上 | 综合、布局布线、生成位流 |
| Gowin Programmer | 随 IDE 附带 | 下载位流到 FPGA / Flash |
| [REW (Room EQ Wizard)](https://www.roomeqwizard.com/) | 最新版 | UAC 回环音频测试分析软件 |
| macOS 原生驱动 | 系统自带 | Mac 系统免驱支持 |
| Thesycon 商业版 USB 音频驱动 | 第三方 | Windows 下完整实现 20 通道传输(需修改 usb_desc 的 VID/PID) |

### 7. 快速开始

#### 7.1 硬件准备

1. 将开发板 USB 接口连接到 PC
2. 确认跳线帽配置正确(供电、JTAG 等)

> 本工程为音频回环设计,无需连接外部音频 DAC。

#### 7.2 打开工程

1. 启动 Gowin EDA IDE
2. 打开工程文件:`prj/GW5A25_UAC_20CN_V1.0/usb_refdesign.gprj`
3. 确认器件型号为 GW5A-25A,封装 LV25UG324

#### 7.3 配置通道数

编辑 `src/include/audio_define.vh`,按需修改通道数(默认 20):

```verilog
`define CHANNEL_NUM 20
```

#### 7.4 综合 & 下载

1. 在 IDE 中执行 **Synthesize** → **Place & Route** → **Generate Bitstream**
2. 使用 Gowin Programmer 将位流下载到 FPGA SRAM(快速验证)或烧录到 SPI Flash(持久化)

#### 7.5 功能验证 (UAC 回环)

详细验证步骤请参考 [技术文档](./docs/UAC_20CN_Doc_V1.0_CN.html) 第 5 章:

1. **驱动安装**:macOS 免驱支持,直接使用系统原生驱动;Windows 受系统原生驱动限制,若需完整 20 通道传输,需安装 Thesycon 等第三方商业版 USB 音频驱动,并修改 usb_desc 的 VID/PID
2. **采样率配置**:打开 macOS「音频 MIDI 设置」,确认设备已被识别;本设备采样率 / 位深的配置更改需在此面板中统一完成。⚠️ 直接在 REW 界面下拉修改采样率**无效**,必须保持系统设置与 REW 中 Sample Rate 一致
3. **REW 设备选择**:Preferences → Soundcard 选项卡,Drivers 选 **Java**,Output/Input device 选本复合设备;展开通道列表,确认 20 个通道被正确识别
4. **信号发生**:点击 Generator,信号类型选 **Sine**,频率设为 **1000 Hz**,输出目标选择 L 通道,点击 **Play**
5. **回环观测**:点击 RTA 按钮,使用 `Ctrl+Shift+A` 自动调整坐标,点击 **Record** 开始接收;正常回环状态下,频谱应在 1 kHz 处出现清晰、稳定的单一信号主峰,无断音、杂音或掉线,整体背景底噪低于 0 dB

| 章节 | 内容 |
|---|---|
| 5.1 | 驱动安装与环境配置 |
| 5.2 | 驱动与设备选择 |
| 5.3 | 信号发生器配置 (Output) |
| 5.4 | 波形回环观测 (Input / RTA) |

### 8. 工程目录结构

```
Gowin-USB-2.0-Audio-20CH/
├── README.md                             # 本文件:项目概览与快速上手
├── LICENSE.md                            # 开源许可 (MIT)
├── THIRD_PARTY_NOTICES.md                # 第三方 / Gowin IP 版权声明
├── docs/                                 # 详细文档
│   ├── picture/                          # 文档插图(框图、测试截图等)
│   │   ├── functional_diagram.png        # 系统功能框图
│   │   ├── board.jpg                     # 开发板照片
│   │   ├── MAC_generate.png              # REW 信号发生器配置截图
│   │   ├── MAC_MIPI.png                  # macOS 音频 MIDI 设置截图
│   │   ├── MAC_preference.png            # REW Soundcard 偏好设置截图
│   │   ├── MAC_RTA.png                   # REW RTA 频谱观测截图
│   │   └── 功能框图.drawio                # 框图源文件
│   ├── UAC_20CN_Doc_V1.0_CN.html         # 中文技术文档(系统架构说明)
│   ├── UAC_20CN_Doc_V1.0_EN.html         # 英文技术文档 (EN)
│   ├── UAC_20CN_用户指导手册.pdf          # 中文用户指导手册 (PDF)
│   └── UAC_20CN_User Guide.pdf           # 英文用户指导手册 (PDF)
└── prj/                                  # FPGA 工程
    └── GW5A25_UAC_20CN_V1.0/
        ├── usb_refdesign.gprj            # Gowin EDA 工程文件
        ├── src/
        │   ├── rtl/                      # RTL 源码 (SystemVerilog)
        │   │   ├── TOP.sv                # 顶层模块
        │   │   ├── USB_EP0_ctrl.sv       # EP0 UAC 特定类请求解析 (采样率/静音/音量)
        │   │   ├── uac/                  # UAC 音频子系统 (usb2pcm / pcm2usb / feedback / IIS_CLK_GEN)
        │   │   ├── usb_endpoint/         # USB 端点管理 & 缓存 (UMS / CDC / UAC)
        │   │   ├── usb_des/              # USB 描述符 ROM
        │   │   └── spi_flash_controller/ # SPI Flash 控制器 (本工程未启用)
        │   ├── ip/                       # Gowin IP 核 (PLL / DCS / SoftPHY / Device Controller)
        │   ├── include/                  # 全局宏定义 & 接口定义
        │   └── constrs/                  # 物理约束 & 时序约束
        └── impl/                         # 综合 / PnR 生成产物 (已 gitignore)
```

### 9. ⚠️ 硬件设计重要提示

#### 9.1 音频时钟精度

DK_START_GW5A-LV25UG324_v2.0 开发板**未配备 44.1 kHz 采样率基准的音频专用晶振**(如 45.1584 MHz)。当前工程中 `IIS_CLK_49152` / `IIS_CLK_45158` 由 `Gowin_PLL_iis` 生成,仅供测试,存在一定的精度误差。

**建议**: 在正式工作 / 量产设计中,务必以外部高精度晶振替代这两个内部生成的时钟,以保证音频质量。

#### 9.2 USB 信号完整性

当前开发板采用**单差分 USB IO**(`usb_dxp_io` / `usb_dxn_io`)设计。实测表明,采用**双差分 USB IO**(USB SoftPHY IP 选择 "Dual LVDS_Mode",将输入输出分离为 `USB_DXP_I` 和 `USB_DXP_O`),在兼容多种设备时能提供更优的信号完整性。

详细设计参考: [Gowin USB 2.0 SoftPHY 器件外围电路设计指南](https://www.gowinsemi.com.cn/ip/151)

### 10. 参考文档

| 文档 | 说明 |
|---|---|
| [USB 超带宽 (20 通道) 设备系统架构说明 (HTML)](./docs/UAC_20CN_Doc_V1.0_CN.html) | 完整技术参考:架构、参数配置、功能测试 (中文) |
| [USB Ultra-Bandwidth Device System Architecture (HTML)](./docs/UAC_20CN_Doc_V1.0_EN.html) | Full Technical Reference (EN) |
| [用户指导手册 (PDF)](./docs/UAC_20CN_用户指导手册.pdf) | 工程框架说明与测试指导 (中文) |
| [User Guide (PDF)](./docs/UAC_20CN_User Guide.pdf) | Framework description & test guide (EN) |
| [Gowin USB 2.0 SoftPHY IP 用户指南](https://www.gowinsemi.com.cn/ip/151) | USB PHY IP 配置与外围电路设计 |
| [Gowin USB 2.0 Device Controller IP 用户指南](https://www.gowinsemi.com) | USB Device Controller IP 接口与协议说明 |

### 11. License

本参考设计及其源码采用混合许可模式 (mixed licensing model)。

* 本项目自有的 RTL 代码遵循 **MIT License** 开源。
* **Gowin IP 核、EDA 生成文件及既有专有文件仍受其各自的许可条款约束,不属于开源范畴。**

详细条款请参见:
* [LICENSE.md](LICENSE.md) —— 本项目自有 RTL 的许可条款。
* [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) —— Gowin IP 与第三方代码的相关声明。

---

<a id="english"></a>
## English

### 1. Introduction

This project implements a **USB 2.0 High-Speed UAC 2.0 ultra-bandwidth audio device** reference design based on the **Gowin GW5A-25A (Arora V)** FPGA. The device integrates two core audio modules with an internal audio loopback:

| Function | Description |
|---|---|
| **UAC 2.0 Ultra-Bandwidth Playback (Speaker)** | USB downstream stream is received on EP1 OUT and reassembled into 32-bit parallel PCM audio |
| **UAC 2.0 Ultra-Bandwidth Capture (Microphone)** | 32-bit parallel PCM audio is packed into a USB upstream stream and sent on EP2 IN |
| **Internal Audio Loopback** | Speaker downstream and Microphone upstream are directly looped back inside the FPGA for full-path functional verification |

The audio link defaults to **Asynchronous Feedback** synchronization. Notably, some host drivers (e.g., commercial XMOS drivers) force data delivery in **Implicit Feedback** form even when the device descriptor declares asynchronous feedback; the underlying design of this project fully supports such forced implicit-feedback scenarios.

**Target Board**: DK_START_GW5A-LV25UG324_v2.0

### 2. Features

- **USB 2.0 High-Speed (480Mbps)** with FPGA soft-core USB SoftPHY + Device Controller
- **UAC 2.0 ultra-bandwidth** with **20 concurrent channels**
- Full support for **44.1 kHz – 192 kHz** sample rates and **16 / 24 / 32-bit** depths
- Direct parse/output of **32-bit parallel PCM** audio at the physical interface
- **Asynchronous Feedback (EP81)**: measures local audio clock cycles against USB SOF to compute a 16.16 feedback coefficient, precisely matching host transmit rate to local consumption rate
- **Forced Implicit Feedback compatible**: adapts to drivers (e.g., XMOS) that deliver implicit feedback
- **Dynamic Clock Switching (DCS)**: seamless auto-switch between 49.152 MHz (48k family) and 45.1584 MHz (44.1k family) based on the host-requested sample rate
- **Highly parameterized**: channel count and endpoint mapping configurable via macros / parameters
- **No external DAC needed**: audio loops back inside the FPGA; hardware verification requires only the board and a USB cable

### 3. Block Diagram

```
┌────────────────────────────────────────────────────────────────────┐
│                         FPGA (GW5A-25A)                            │
│                                                                    │
│    ┌───────────────┐       ┌──────────────────────┐                │
│    │  USB 2.0      │◄─────►│  USB Device          │                │
│    │  SoftPHY      │       │  Controller          │                │
│    │  (UTMI)       │       │  + EP0 Ctrl          │                │
│    └───────────────┘       └──────────┬───────────┘                │
│                                       │                            │
│                  ┌────────────────────┼───────────────┐            │
│                  │ EP1 OUT            │ EP81          │ EP2 IN     │
│                  │ (Speaker)          │ (Async FB)    │ (Mic)      │
│                  ▼                    │               ▲            │
│   ┌───────────────────────────────────┼───────────────────────┐    │
│   │          UAC 2.0 Audio Subsystem (20 channels)            │    │
│   │                                                           │    │
│   │    USB 8-bit → usb2pcm → 32-bit parallel PCM              │    │
│   │                                 │                         │    │
│   │                             loopback                      │    │
│   │                                 │                         │    │
│   │    USB 8-bit ← pcm2usb ← 32-bit parallel PCM              │    │
│   └───────────────────────────────────────────────────────────┘    │
│                                                                    │
│   ┌────────────────────────────────────────────────────────────┐   │
│   │  Clock: PLL gen24 (24M) · usb (60M / 960M)                 │   │
│   │         PLL iis + DCS (49.152M / 45.1584M dynamic)         │   │
│   │         PLL fclk (98.304M)                                 │   │
│   └────────────────────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────────────────────┘
```

![Functional Diagram](./docs/picture/functional_diagram.png)

### 4. Parameter Configuration

#### 4.1 Global Channel Count (`audio_define.vh`)

| Macro | Description |
|---|---|
| `CHANNEL_NUM` | Number of audio channels supported by the device; currently fixed at 20 |

#### 4.2 Endpoint & Interface Mapping (`usb_ep_top`)

Endpoint mode definitions:

| Mode | Meaning |
|---|---|
| `0` | DISABLE |
| `1` | UMS (Ping-Pong RAM, for high-throughput full-packet data) |
| `2` | CDC (pure FIFO, for low-latency streaming) |
| `3` | UAC (dedicated audio cache, for isochronous audio streams) |

| Parameter | Current Value | Description |
|---|---|---|
| `EP_OUT_MODE` | `'{ 1:3, 2:0, default:0 }` | OUT endpoint mapping. **EP1**: mode 3 (UAC downlink, Speaker); **EP2**: mode 0 (disabled) |
| `EP_IN_MODE` | `'{ 1:0, 2:3, default:0 }` | IN endpoint mapping. **EP2**: mode 3 (UAC uplink, Microphone); **EP1**: mode 0 (disabled) |
| `EP_UAC_INTF` | `'{ 2:MIC_INTERFACE, default:0 }` | UAC interface binding. **EP2** bound to Interface 2 (MIC_INTERFACE) for class-specific request parsing |

Active endpoints in this design:

| Endpoint | Direction | Function |
|---|---|---|
| EP0 | Bidirectional | Control endpoint: parses UAC class-specific requests (sample rate / mute / volume) |
| EP1 (OUT) | OUT | UAC audio downlink (Speaker) |
| EP81 (IN) | IN | Speaker asynchronous feedback |
| EP2 (IN) | IN | UAC audio uplink (Microphone) |

#### 4.3 Device Descriptor & Identification (`usb_desc`)

| Parameter | Default | Description |
|---|---|---|
| `VENDORID` | `16'h33AA` | Vendor ID (VID) |
| `PRODUCTID` | `16'h1911` | Product ID (PID) |
| `VERSIONBCD` | `16'h0100` | Firmware version (BCD, i.e., V1.00) |

### 5. Hardware Requirements

| Item | Specification / Model |
|---|---|
| FPGA Board | DK_START_GW5A-LV25UG324_v2.0 |
| FPGA Device | GW5A-25A (LV25UG324) |
| USB Cable | USB 2.0 High-Speed cable |
| Audio DAC | **Not required** (audio loops back inside the FPGA) |

### 6. Software / Tool Requirements

| Tool | Version / Notes | Purpose |
|---|---|---|
| Gowin EDA (IDE) | V1.9.12.03 or later | Synthesis, PnR, bitstream generation |
| Gowin Programmer | Bundled with IDE | Program bitstream to FPGA / Flash |
| [REW (Room EQ Wizard)](https://www.roomeqwizard.com/) | Latest | UAC loopback audio test & analysis |
| macOS native driver | Built-in | Driverless on Mac |
| Thesycon commercial USB audio driver | Third-party | Full 20-channel playback on Windows (requires modifying usb_desc VID/PID) |

### 7. Quick Start

#### 7.1 Hardware Setup

1. Connect the development board USB port to your PC
2. Verify jumper settings (power, JTAG, etc.)

> This design is an audio loopback reference; no external audio DAC is required.

#### 7.2 Open Project

1. Launch Gowin EDA IDE
2. Open project file: `prj/GW5A25_UAC_20CN_V1.0/usb_refdesign.gprj`
3. Verify the device is GW5A-25A, package LV25UG324

#### 7.3 Configure Channel Count

Edit `src/include/audio_define.vh` and adjust the channel count as needed (default 20):

```verilog
`define CHANNEL_NUM 20
```

#### 7.4 Synthesize & Download

1. In the IDE, run **Synthesize** → **Place & Route** → **Generate Bitstream**
2. Use Gowin Programmer to download the bitstream to FPGA SRAM (quick test) or program to SPI Flash (persistent)

#### 7.5 Functional Verification (UAC Loopback)

For detailed verification steps, refer to Chapter 5 of the [Technical Reference](./docs/UAC_20CN_Doc_V1.0_EN.html):

1. **Driver installation**: macOS is driverless (native driver); on Windows, install a third-party commercial USB audio driver (e.g., Thesycon) for full 20-channel playback, and modify usb_desc VID/PID accordingly
2. **Sample rate configuration**: Open macOS "Audio MIDI Setup" and confirm the device is recognized; change sample rate / bit depth there. ⚠️ Changing the sample rate from the REW drop-down alone is **ineffective** — keep the system setting and REW's Sample Rate consistent
3. **REW device selection**: Preferences → Soundcard tab, select **Java** in Drivers, choose this device as Output/Input; expand the channel list and confirm all 20 channels are mapped
4. **Signal generation**: Click Generator, choose **Sine**, set Frequency to **1000 Hz**, select the L channel as output, and click **Play**
5. **Loopback observation**: Click RTA, use `Ctrl+Shift+A` to auto-scale the axes, then click **Record**. In a healthy loopback, the spectrum shows a clear, stable single peak at 1 kHz — no dropouts, distortion, or device disconnects, with background noise well below 0 dB

| Chapter | Content |
|---|---|
| 5.1 | Driver installation & environment setup |
| 5.2 | Driver & device selection |
| 5.3 | Signal generator configuration (Output) |
| 5.4 | Waveform loopback observation (Input / RTA) |

### 8. Project Directory Structure

```
Gowin-USB-2.0-Audio-20CH/
├── README.md                             # This file: overview & quick start
├── LICENSE.md                            # Open-source license (MIT)
├── THIRD_PARTY_NOTICES.md                # Third-party / Gowin IP notices
├── docs/                                 # Detailed documentation
│   ├── picture/                          # Documentation images (diagrams, test screenshots)
│   │   ├── functional_diagram.png        # System block diagram
│   │   ├── board.jpg                     # Board photo
│   │   ├── MAC_generate.png              # REW generator configuration screenshot
│   │   ├── MAC_MIPI.png                  # macOS Audio MIDI Setup screenshot
│   │   ├── MAC_preference.png            # REW Soundcard preferences screenshot
│   │   ├── MAC_RTA.png                   # REW RTA spectrum screenshot
│   │   └── 功能框图.drawio               # Diagram source file
│   ├── UAC_20CN_Doc_V1.0_CN.html         # Technical reference (Chinese)
│   ├── UAC_20CN_Doc_V1.0_EN.html         # Technical reference (English)
│   ├── UAC_20CN_用户指导手册.pdf          # User guide (Chinese PDF)
│   └── UAC_20CN_User Guide.pdf           # User guide (English PDF)
└── prj/                                  # FPGA project
    └── GW5A25_UAC_20CN_V1.0/
        ├── usb_refdesign.gprj            # Gowin EDA project file
        ├── src/
        │   ├── rtl/                      # RTL source (SystemVerilog)
        │   │   ├── TOP.sv                # Top-level module
        │   │   ├── USB_EP0_ctrl.sv       # EP0 UAC class-specific request parser (sample rate/mute/volume)
        │   │   ├── uac/                  # UAC audio subsystem (usb2pcm / pcm2usb / feedback / IIS_CLK_GEN)
        │   │   ├── usb_endpoint/         # USB endpoint manager & buffers (UMS / CDC / UAC)
        │   │   ├── usb_des/              # USB descriptor ROM
        │   │   └── spi_flash_controller/ # SPI Flash controller (not enabled in this project)
        │   ├── ip/                       # Gowin IP cores (PLL / DCS / SoftPHY / Device Controller)
        │   ├── include/                  # Global macros & interface definitions
        │   └── constrs/                  # Physical & timing constraints
        └── impl/                         # Synthesis / PnR artifacts (gitignored)
```

### 9. ⚠️ Important Hardware Design Notes

#### 9.1 Audio Clock Accuracy

The DK_START_GW5A-LV25UG324_v2.0 board **does not include a dedicated audio crystal for the 44.1 kHz sample-rate family** (e.g., 45.1584 MHz). The `IIS_CLK_49152` / `IIS_CLK_45158` clocks are generated by `Gowin_PLL_iis` for testing only and carry inherent accuracy error.

**Recommendation**: In production / mass-production designs, always replace these two internally generated clocks with external high-precision crystal oscillators to guarantee audio quality.

#### 9.2 USB Signal Integrity

The current board uses a **single differential USB IO** (`usb_dxp_io` / `usb_dxn_io`) design. Testing has shown that a **dual differential USB IO** design (USB SoftPHY IP set to "Dual LVDS_Mode", separating input/output into `USB_DXP_I` and `USB_DXP_O`) provides superior signal integrity when connecting to various devices.

For detailed guidance, see: [Gowin USB 2.0 SoftPHY Device Peripheral Circuit Design Guide](https://www.gowinsemi.com/en/support/ip_detail/98/)

### 10. References

| Document | Description |
|---|---|
| [USB Ultra-Bandwidth (20-Channel) Device System Architecture (HTML)](./docs/UAC_20CN_Doc_V1.0_EN.html) | Full technical reference: architecture, parameters, functional testing (EN) |
| [USB 超带宽 (20 通道) 设备系统架构说明 (HTML)](./docs/UAC_20CN_Doc_V1.0_CN.html) | 完整技术参考(中文) |
| [User Guide (PDF)](./docs/UAC_20CN_User Guide.pdf) | Framework description & test guide (EN) |
| [用户指导手册 (PDF)](./docs/UAC_20CN_用户指导手册.pdf) | 工程框架说明与测试指导 (中文) |
| [Gowin USB 2.0 SoftPHY IP User Guide](https://www.gowinsemi.com/en/support/ip_detail/98/) | USB PHY IP configuration & peripheral circuit design |
| [Gowin USB 2.0 Device Controller IP User Guide](https://www.gowinsemi.com) | Device Controller IP interface & protocol reference |

### 11. License

This reference design and its source code are provided under a mixed licensing model.

* The project-specific custom RTL code is licensed under the MIT License.
* **Gowin IP cores, EDA generated files, and existing proprietary files remain subject to their respective license terms and are NOT open-source.**

Please see the following files for detailed terms:
* [LICENSE.md](LICENSE.md) — For the license governing the project-specific RTL.
* [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) — For notices and terms regarding Gowin IP and third-party code.

---

> *Version: V2.0 | Date: 2026-08-24 | Device: GW5A-25A | Board: DK_START_GW5A-LV25UG324_v2.0*
