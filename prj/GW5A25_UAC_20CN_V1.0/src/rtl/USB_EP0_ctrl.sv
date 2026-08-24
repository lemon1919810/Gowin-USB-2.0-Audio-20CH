// Copyright (c) 2026 GOWIN SEMICONDUCTOR CORPORATION.
// SPDX-License-Identifier: MIT


//===========================================
module USB_EP0_ctrl #(
     parameter CLOCK_SOURCE_ID       = 8'h05//Clock Source
    ,parameter FEATURE_UNIT_ID       = 8'h03//Audio Control Feature Unit
)
(
     input                  PHY_CLKOUT         //clock
    ,input                  RESET              //reset
    //USB Interface     
    ,input                  I_USB_SETUP        
    ,input  [3:0]           I_USB_ENDPT_SEL    
    ,input                  I_USB_RXPKTVAL              
    ,input                  I_USB_RXACT        
    ,input                  I_USB_RXVAL        
    ,input  [7:0]           I_USB_RXDAT        
    ,input                  I_USB_TXACT        
    ,input                  I_USB_TXPOP        

    ,input  [7:0]           I_INTERFACE_ALTER  
    ,output [7:0]           O_INTERFACE_ALTER  
    ,input  [7:0]           I_INTERFACE_SEL    
    ,input                  I_INTERFACE_UPDATE 
    //EP0 DATA
    ,output                 endpt0_send_0      
    ,output        [7:0]    endpt0_dat_0     
    ,output reg    [11:0]   usb_txdat_len_o

//UAC Audio Control     
    ,output                 O_MUTE             
    ,output [15:0]          O_CH0_VOLUME       
    ,output [15:0]          O_CH1_VOLUME       
    ,output [15:0]          O_CH2_VOLUME       

    ,output uac_audio_cfg_t O_TX_AUDIO_CFG //4bit sample + 2bit bitdepth
    ,output uac_audio_cfg_t O_RX_AUDIO_CFG //4bit sample + 2bit bitdepth

//     ,output                 O_DOP_EN
//     ,output                 O_DSD_EN
// CDC Control
// DFU Control  
// UMS Control
);


typedef struct packed {
    logic [15:0] wLength;
    logic [15:0] wIndex;
    logic [15:0] wValue;
    logic [ 7:0] bRequest;
    logic [ 7:0] bmRequestType;
} usb_setup_pkt_t;

typedef enum logic [4:0] {
    CMD_IDLE,
//UAC
    CMD_SET_SAM_FREQ,
    CMD_GET_SAM_FREQ,
    CMD_GET_SAM_FREQ_RANGE, 
    CMD_SET_MUTE,
    CMD_GET_MUTE,
    CMD_SET_VOL,
    CMD_GET_VOL_CUR,
    CMD_GET_VOL_MAX,
    CMD_GET_VOL_MIN,
    CMD_GET_VOL_RES,
    CMD_GET_VOL_RANGE, 
    CMD_GET_CLK_VALID,
    CMD_GET_VAL_ALT_SET,
// UMS
    CMD_UMS_GET_MAX_LUN, //14
// CDC
    CMD_CDC_GET_LINE_CODING,
    CMD_CDC_SET_LINE_CODING,
// DFU
    CMD_GET_MS_OS20_DES,
    CMD_DFU_DETACH,
    CMD_DFU_DNLOAD,
    CMD_DFU_GETSTATUS, //19
    CMD_DFU_CLRSTATUS
} uac_cmd_e;



// ============================================================================
// UMS, CDC, DFU Local Params
// ============================================================================
localparam ENDPT_UART_CONFIG     = 4'h0;
localparam ENDPT_UMS_CONFIG      = 4'h0;
localparam DFU_INTERFACE_NUM     = 8'h03;

localparam GET_REQ               = 8'hA1;
localparam SET_REQ               = 8'h21;

// UMS
localparam GET_MAX_LUN           = 8'hfe;
// CDC
localparam SET_LINE_CODING       = 8'h20;
localparam GET_LINE_CODING       = 8'h21;

//DFU
localparam os20_app_des_array_t APP_OS20_DES = build_app_os20_des();
localparam os20_dfu_des_array_t DFU_OS20_DES = build_dfu_os20_des();

//==============================================================
//======USB Signals
wire        setup_active     = I_USB_SETUP;
wire [ 3:0] endpt_sel        = I_USB_ENDPT_SEL;
wire        usb_rxact        = I_USB_RXACT;
wire        usb_rxval        = I_USB_RXVAL;
wire [ 7:0] usb_rxdat        = I_USB_RXDAT;
wire        usb_txact        = I_USB_TXACT;
wire        usb_txpop        = I_USB_TXPOP;


reg  [7:0]  interface0_alter , interface1_alter , interface2_alter ;
reg         audio_rx_reset   , audio_tx_reset   ;


//==============================================================
//======USB Setup
reg     [ 7:0]  stage;
reg     [ 7:0]  sub_stage;
reg     [ 8:0]  sub2_stage; // For DFU 512B payload

logic           endpt0_send;
logic   [ 7:0]  endpt0_dat;

usb_setup_pkt_t setup_pkt;
uac_cmd_e       active_cmd;

logic [47:0] route_word;
// 拼接顺序：[RequestType 8] + [Request 8]  + [wValue 16] + [wIndex 16]
assign route_word = {setup_pkt.bmRequestType, setup_pkt.bRequest, setup_pkt.wValue , setup_pkt.wIndex};
//==============================================================
//====== UAC Parameters     
reg  [31:0] sample_rate_cur ,   pre_sample_rate_cur ;
reg  [15:0] ch0_volume_cur  ,   ch1_volume_cur   , ch2_volume_cur;
reg         mute_cur;

//====== UMS Parameters
//====== CDC Parameters
//====== DFU Parameters

//==============================================================

//-------------------------------------------------------------
//Comment:USB Control Endpoint0
//-------------------------------------------------------------
always_ff @(posedge PHY_CLKOUT or posedge RESET) begin
    if (RESET) begin
        stage           <= 8'd0;
        sub_stage       <= 8'd0;
        sub2_stage      <= 8'd0;
        active_cmd      <= CMD_IDLE;
        setup_pkt       <= '0;
        endpt0_send     <= 1'b0;
        usb_txdat_len_o <= 12'd0;
//UAC
        sample_rate_cur <= SAMPLE_RATE_48;
        ch0_volume_cur  <= 'h0;     ch1_volume_cur  <= 'h0; ch2_volume_cur  <= 'h0;
        mute_cur        <= 'h0;
//UMS
//CDC
//DFU
    end 
    else begin
        // ============================================
        // 阶段 1: Setup 包解析 
        // ============================================
        if (setup_active) begin
            if (usb_rxval) begin
                case (stage)
                    8'd0: begin setup_pkt.bmRequestType <= usb_rxdat; stage <= stage + 8'd1; active_cmd <= CMD_IDLE; end
                    8'd1: begin setup_pkt.bRequest      <= usb_rxdat; stage <= stage + 8'd1; end
                    8'd2: begin setup_pkt.wValue[7:0]   <= usb_rxdat; stage <= stage + 8'd1; end
                    8'd3: begin setup_pkt.wValue[15:8]  <= usb_rxdat; stage <= stage + 8'd1; end
                    8'd4: begin setup_pkt.wIndex[7:0]   <= usb_rxdat; stage <= stage + 8'd1; end
                    8'd5: begin setup_pkt.wIndex[15:8]  <= usb_rxdat; stage <= stage + 8'd1; end
                    8'd6: begin setup_pkt.wLength[7:0]  <= usb_rxdat; stage <= stage + 8'd1; end
                    8'd7: begin 
                        setup_pkt.wLength[15:8] <= usb_rxdat; 
                        stage                   <= stage + 1; 
                        sub_stage               <= 8'd0; 
                        sub2_stage              <= 8'd0; 
                        endpt0_send             <= 1'b0;

                        casez (route_word)
                    // ----------------------------------------------------------------
                    // UAC 请求
                    // ----------------------------------------------------------------          
                            {SET_CLASS_INTF, CUR,   {FU_MUTE_CONTROL, 8'b?},   {FEATURE_UNIT_ID, 8'b?}} : active_cmd <= CMD_SET_MUTE;       //该部分 UAC20/UAC10 共有
                            {SET_CLASS_INTF, CUR,   {FU_VOLUME_CONTROL, 8'b?}, {FEATURE_UNIT_ID, 8'b?}} : active_cmd <= CMD_SET_VOL;        //该部分 UAC20/UAC10 共有

                    // UAC 2                                                                
                            // 备用接口（UAC20专用）                                        
                            {GET_CLASS_INTF, CUR,   {AS_VAL_ALT_SETTINGS_CONTROL, 8'b?}, 16'h0001},
                            {GET_CLASS_INTF, CUR,   {AS_VAL_ALT_SETTINGS_CONTROL, 8'b?}, 16'h0002}          : active_cmd <= CMD_GET_VAL_ALT_SET;
                            // Clock Source ID 路由 (匹配 wIndex 高字节为 CLOCK_SOURCE_ID)
                            {SET_CLASS_INTF, CUR,   {CS_SAM_FREQ_CONTROL, 8'b?},    {CLOCK_SOURCE_ID, 8'b?}} : active_cmd <= CMD_SET_SAM_FREQ;
                            {GET_CLASS_INTF, CUR,   {CS_SAM_FREQ_CONTROL, 8'b?},    {CLOCK_SOURCE_ID, 8'b?}} : active_cmd <= CMD_GET_SAM_FREQ;
                            {GET_CLASS_INTF, RANGE, {CS_SAM_FREQ_CONTROL, 8'b?},    {CLOCK_SOURCE_ID, 8'b?}} : active_cmd <= CMD_GET_SAM_FREQ_RANGE;
                            {GET_CLASS_INTF, CUR,   {CS_CLOCK_VALID_CONTROL, 8'b?}, {CLOCK_SOURCE_ID, 8'b?}} : active_cmd <= CMD_GET_CLK_VALID;
                            // Feature Unit ID 路由 (匹配 wIndex 高字节为 FEATURE_UNIT_ID)
                            {GET_CLASS_INTF, CUR,   {FU_VOLUME_CONTROL, 8'b?}, {FEATURE_UNIT_ID, 8'b?}} : active_cmd <= CMD_GET_VOL_CUR;
                            {GET_CLASS_INTF, CUR,   {FU_MUTE_CONTROL, 8'b?},   {FEATURE_UNIT_ID, 8'b?}} : active_cmd <= CMD_GET_MUTE;
                            {GET_CLASS_INTF, RANGE, {FU_VOLUME_CONTROL, 8'b?}, {FEATURE_UNIT_ID, 8'b?}} : active_cmd <= CMD_GET_VOL_RANGE;

                    // UAC 1.0
                            {SET_CLASS_EP,   SET_CUR, {CS_SAM_FREQ_CONTROL, 8'b?}, 16'b?}                 : active_cmd <= CMD_SET_SAM_FREQ;
                            {GET_CLASS_EP,   GET_CUR, {CS_SAM_FREQ_CONTROL, 8'b?}, 16'b?}                 : active_cmd <= CMD_GET_SAM_FREQ;

                            {GET_CLASS_INTF, GET_CUR, {FU_MUTE_CONTROL, 8'b?},   {FEATURE_UNIT_ID, 8'b?}} : active_cmd <= CMD_GET_MUTE;
                            {GET_CLASS_INTF, GET_CUR, {FU_VOLUME_CONTROL, 8'b?}, {FEATURE_UNIT_ID, 8'b?}} : active_cmd <= CMD_GET_VOL_CUR;
                            {GET_CLASS_INTF, GET_MAX, {FU_VOLUME_CONTROL, 8'b?}, {FEATURE_UNIT_ID, 8'b?}} : active_cmd <= CMD_GET_VOL_MAX;
                            {GET_CLASS_INTF, GET_MIN, {FU_VOLUME_CONTROL, 8'b?}, {FEATURE_UNIT_ID, 8'b?}} : active_cmd <= CMD_GET_VOL_MIN;
                            {GET_CLASS_INTF, GET_RES, {FU_VOLUME_CONTROL, 8'b?}, {FEATURE_UNIT_ID, 8'b?}} : active_cmd <= CMD_GET_VOL_RES;

                    // ----------------------------------------------------------------
                    // UMS 请求
                    // ----------------------------------------------------------------
                    // ----------------------------------------------------------------
                    // CDC 请求
                    // ----------------------------------------------------------------
                    // ----------------------------------------------------------------
                    // DFU 请求 (接口号使用 8'b? 通配，或指定 {8'h00, DFU_INTERFACE_NUM})
                    // ----------------------------------------------------------------
                            default: active_cmd <= CMD_IDLE;
                        endcase
                    end
                endcase
            end 
        end
        // ============================================
        // 阶段 2: 数据传输阶段 (Data Phase)
        // ============================================
        else if (active_cmd != CMD_IDLE) begin
//================================================== 2.1 主机读取数据 (IN 请求, GET_xxx) ============================================================//
            if (setup_pkt.bmRequestType[7] == 1'b1) begin
                if (usb_txact && (endpt_sel == 4'd0)) begin
                    if (usb_txpop) begin
                        // 1. 默认行为：计数器递增
                        sub_stage <= sub_stage + 1'b1;
                        
                        // 2. 64 字节切包
                        if (((sub_stage + 1'b1) & 8'h3F) == 8'd0) begin
                            endpt0_send <= 1'b0;
                        end

                        // 3. 部分特殊指令
                        case (active_cmd)
                            CMD_GET_SAM_FREQ_RANGE: begin
                                // 特殊命令：get_sample_range，主机请求wLength会大于实际长度
                                if ((sub_stage + 1'b1 >= LEN_FREQS) || (sub_stage + 1'b1 >= setup_pkt.wLength)) begin
                                    sub_stage   <= 8'd0;
                                    active_cmd  <= CMD_IDLE; 
                                    endpt0_send <= 1'b0;
                                end
                            end

                            default: begin
                                // 正常命令
                                if (sub_stage + 1'b1 >= setup_pkt.wLength) begin
                                    sub_stage   <= 8'd0;
                                    active_cmd  <= CMD_IDLE;
                                    endpt0_send <= 1'b0;
                                end
                            end
                        endcase
                    end
                    else begin
                        if (active_cmd != CMD_IDLE) begin
                            endpt0_send <= 1'b1;
                        end
                    end
                end
                else begin
                    endpt0_send <= 1'b0;
                end
            end

//================================================== 2.2 主机写入数据 (OUT 请求, SET_xxx) ============================================================//
            else begin
                if (usb_rxact && usb_rxval && (endpt_sel == 4'd0)) begin
                    case (active_cmd)
            //=========UAC===========
                        CMD_SET_SAM_FREQ: begin
                            if      (sub_stage == 0) sample_rate_cur[7:0]   <= usb_rxdat;
                            else if (sub_stage == 1) sample_rate_cur[15:8]  <= usb_rxdat;
                            else if (sub_stage == 2) sample_rate_cur[23:16] <= usb_rxdat; // UAC 1.1 第 3 字节
                            else if (sub_stage == 3) sample_rate_cur[31:24] <= usb_rxdat; // UAC 2.0 第 4 字节

                            if (sub_stage + 1'b1 >= setup_pkt.wLength) begin
                                active_cmd <= CMD_IDLE; 
                                sub_stage  <= 8'd0;
                            end 
                            else begin
                                sub_stage <= sub_stage + 1'b1;
                            end
                        end
                        
                        CMD_SET_MUTE: begin
                            if (sub_stage == 0) mute_cur <= usb_rxdat[0];
                            active_cmd <= CMD_IDLE; 
                            sub_stage <= 8'd0;
                        end
                        
                        CMD_SET_VOL: begin
                            if (sub_stage == 0) begin
                                case (setup_pkt.wValue[7:0])
                                    CN0: begin ch0_volume_cur[7:0] <= usb_rxdat; ch1_volume_cur[7:0] <= usb_rxdat; ch2_volume_cur[7:0] <= usb_rxdat; end
                                    CN1: begin ch1_volume_cur[7:0] <= usb_rxdat; end
                                    CN2: begin ch2_volume_cur[7:0] <= usb_rxdat; end
                                endcase
                                sub_stage <= sub_stage + 1'b1;
                            end
                            else if (sub_stage == 1) begin
                                case (setup_pkt.wValue[7:0])
                                    CN0: begin ch0_volume_cur[15:8] <= usb_rxdat; ch1_volume_cur[15:8] <= usb_rxdat; ch2_volume_cur[15:8] <= usb_rxdat; end
                                    CN1: begin ch1_volume_cur[15:8] <= usb_rxdat; end
                                    CN2: begin ch2_volume_cur[15:8] <= usb_rxdat; end
                                endcase
                                active_cmd <= CMD_IDLE;
                                sub_stage  <= 8'd0;
                            end
                        end
            //=========CDC==========
            //=========DFU==========
                        default: begin 
                            active_cmd <= CMD_IDLE;
                            sub_stage  <= 8'd0;
                        end
                    endcase
                end
            end
        end
        // DFU RAM 填充逻辑
        // ============================================
        // 阶段 3:空闲状态保护 && DFU 预处理部分
        // ============================================
        else begin
            stage     <= 8'd0;
            sub_stage <= 8'd0;
        end

// DFU 模式更换
// Flash 写入命令
    end
end


reg [7:0]   dfu_ram     [511:0]/*synthesis syn_ramstyle="block_ram"*/;


//仅用于 CMD_GET_SAM_FREQ_RANGE 除数计
logic [7:0] freq_idx;
logic [3:0] byte_off;
assign freq_idx = (sub_stage >= 2) ? (sub_stage - 2) / 12 : 8'd0; //目前是第 N 个 采样率
assign byte_off = (sub_stage >= 2) ? (sub_stage - 2) % 12 : 4'd0; //采样率第 M 位

// ========================================  端点0的数据输出（GET_xxx） =======================================
always_comb begin
    endpt0_dat = 8'h00;
    if ((active_cmd != CMD_IDLE) && (setup_pkt.bmRequestType[7] == 1'b1)) begin
        case (active_cmd)
//====  UAC Output
            CMD_GET_VOL_MIN     : endpt0_dat = (sub_stage == 0) ? VOLUME_FS_MIN[7:0]    : VOLUME_FS_MIN[15:8];
            CMD_GET_VOL_MAX     : endpt0_dat = (sub_stage == 0) ? VOLUME_FS_MAX[7:0]    : VOLUME_FS_MAX[15:8];
            CMD_GET_VOL_RES     : endpt0_dat = (sub_stage == 0) ? VOLUME_FS_RES[7:0]    : VOLUME_FS_RES[15:8];
            CMD_GET_VOL_CUR     : endpt0_dat = (sub_stage == 0) ? ch0_volume_cur[7:0]   : ch0_volume_cur[15:8];
            CMD_GET_MUTE        : endpt0_dat = {7'd0, mute_cur}; // 1 byte 数据
            CMD_GET_CLK_VALID   : endpt0_dat = 8'h01; 
            CMD_GET_VAL_ALT_SET : endpt0_dat = 8'h00;   //  UAC2.0: 5 byte 全0==》默认态    
            CMD_GET_SAM_FREQ: begin // UAC1.1: 3 byte / UAC2.0: 4 byte
                if (sub_stage == 0)      endpt0_dat = sample_rate_cur[7:0];
                else if (sub_stage == 1) endpt0_dat = sample_rate_cur[15:8];
                else if (sub_stage == 2) endpt0_dat = sample_rate_cur[23:16];
                else                     endpt0_dat = sample_rate_cur[31:24];
            end
            CMD_GET_SAM_FREQ_RANGE: begin
                if      (sub_stage == 0) endpt0_dat = NUM_FREQS[7:0];  // wNumSubRanges LSB
                else if (sub_stage == 1) endpt0_dat = NUM_FREQS[15:8]; // wNumSubRanges MSB
                else begin
                    if (freq_idx < NUM_FREQS) begin
                        case (byte_off)
                            4'd0, 4'd4: endpt0_dat = SUPPORTED_FREQS[freq_idx][7:0];    // MIN 和 MAX  Byte 0
                            4'd1, 4'd5: endpt0_dat = SUPPORTED_FREQS[freq_idx][15:8];   // MIN 和 MAX  Byte 1
                            4'd2, 4'd6: endpt0_dat = SUPPORTED_FREQS[freq_idx][23:16];  // MIN 和 MAX  Byte 2
                            4'd3, 4'd7: endpt0_dat = SUPPORTED_FREQS[freq_idx][31:24];  // MIN 和 MAX  Byte 3
                            default:    endpt0_dat = 8'h00;                             // RES 分辨率
                        endcase
                    end else            endpt0_dat = 8'h00; 
                end
            end
            CMD_GET_VOL_RANGE: begin
                case (sub_stage)
                    8'd0: endpt0_dat = VOLUME_NUM[7:0];    // wNumSubRanges LSB
                    8'd1: endpt0_dat = VOLUME_NUM[15:8];   // wNumSubRanges MSB
                    8'd2: endpt0_dat = VOLUME_HS_MIN[7:0]; // MIN LSB
                    8'd3: endpt0_dat = VOLUME_HS_MIN[15:8];// MIN MSB
                    8'd4: endpt0_dat = VOLUME_HS_MAX[7:0]; // MAX LSB
                    8'd5: endpt0_dat = VOLUME_HS_MAX[15:8];// MAX MSB
                    8'd6: endpt0_dat = VOLUME_HS_RES[7:0]; // RES LSB
                    8'd7: endpt0_dat = VOLUME_HS_RES[15:8];// RES MSB
                    default: endpt0_dat = 8'h00;
                endcase
            end
//====  UMS Output
//====  CDC Output
//====  DFU Output
            default: endpt0_dat = 8'h00;
        endcase
    end
end





//=============================================================
//======Tx Cork
//==============================================================
//======Interface Select

reg  [ 7:0] tx_data_bits    ,   rx_data_bits    ;
reg         dsd_en          ,   dop_en          ;   
always@(posedge PHY_CLKOUT, posedge RESET) begin
    if (RESET) begin
        tx_data_bits <= 8'd32;
        rx_data_bits <= 8'd32;
    end
    else begin
        unique case (interface1_alter)
        8'h01:      tx_data_bits <= 8'd16;  //2 slots 16bit PCM
        8'h02:      tx_data_bits <= 8'd24;  //3 slots 24bit PCM
        8'h03:      tx_data_bits <= 8'd32;  //4 slots 32bit PCM
        8'h04:      tx_data_bits <= 8'd32;  // DSD
        default:    tx_data_bits <= 8'd32;  // default
        endcase

        unique case (interface2_alter)
        8'h01:      rx_data_bits <= 8'd16;  //2 slots 16bit PCM
        8'h02:      rx_data_bits <= 8'd24;  //3 slots 24bit PCM
        8'h03:      rx_data_bits <= 8'd32;  //4 slots 32bit PCM
        8'h04:      rx_data_bits <= 8'd32;  // DSD
        default:    rx_data_bits <= 8'd32;  // default
        endcase
//NO DSD
    end
end



//-----------------------------------------------------
//DOP Detection
//-----------------------------------------------------
//==============================================================
//======Mute Control
reg        sw_mute;
reg [31:0] sw_mute_dly;
always@(posedge PHY_CLKOUT, posedge RESET) begin
    if (RESET) begin
        sw_mute <= 1'b1;
        sw_mute_dly <= 32'd0;
    end
    else begin
        if (audio_tx_reset) begin
            sw_mute <= 1'b1;
            sw_mute_dly <= 32'd0;
        end
        else if (pre_sample_rate_cur != sample_rate_cur) begin
            sw_mute <= 1'b1;
            sw_mute_dly <= 32'd0;
        end
        else if (sw_mute_dly>=18000000) begin
            sw_mute <= 1'b0;
        end
        else begin
            sw_mute_dly <= sw_mute_dly + 32'd1;
        end
    end
end
always@(posedge PHY_CLKOUT, posedge RESET) begin
    if (RESET) begin
        pre_sample_rate_cur <= SAMPLE_RATE_44_1;
    end
    else begin
        pre_sample_rate_cur <= sample_rate_cur;
    end
end

//==============================================================
//======Interface Setting ( UAC )
assign O_INTERFACE_ALTER = (I_INTERFACE_SEL == 0) ? interface0_alter :
                           (I_INTERFACE_SEL == 1) ? interface1_alter :
                           (I_INTERFACE_SEL == 2) ? interface2_alter : 8'd0;
always@(posedge PHY_CLKOUT, posedge RESET) begin
    if (RESET) begin
        interface0_alter <= 'd0;
        interface1_alter <= 'd0;
    end
    else begin
        if (I_INTERFACE_UPDATE) begin
            if (I_INTERFACE_SEL == 0) begin
                interface0_alter <= I_INTERFACE_ALTER;
            end
            else if (I_INTERFACE_SEL == 1) begin
                interface1_alter <= I_INTERFACE_ALTER;
            end
            else if (I_INTERFACE_SEL == 2) begin
                interface2_alter <= I_INTERFACE_ALTER;
            end
        end
    end
end

always@(posedge PHY_CLKOUT, posedge RESET) begin
    if (RESET) begin
        audio_rx_reset <= 1'b0;
        audio_tx_reset <= 1'b0;
    end
    else begin
        if (I_INTERFACE_UPDATE) begin
            if (I_INTERFACE_SEL == 1) begin
                if (O_INTERFACE_ALTER == 8'd0) begin
                    audio_tx_reset <= 1'b1;
                end
                else begin
                    audio_tx_reset <= 1'b0;
                end
            end
            else if (I_INTERFACE_SEL == 2) begin
                if (O_INTERFACE_ALTER == 8'd0) begin
                    audio_rx_reset <= 1'b1;
                end
                else begin
                    audio_rx_reset <= 1'b0;
                end
            end
        end
        else begin
            audio_rx_reset <= 1'b0;
            audio_tx_reset <= 1'b0;
        end
    end
end

//==========================================================
//DFU
//==========================================================
//-------------------------------------------------------------
//Comment:In/Out Interface
//-------------------------------------------------------------
assign endpt0_send_0         = endpt0_send;
assign endpt0_dat_0          = endpt0_dat ; 

assign O_MUTE               = mute_cur|sw_mute;
assign O_CH0_VOLUME         = ch0_volume_cur;
assign O_CH1_VOLUME         = ch1_volume_cur;
assign O_CH2_VOLUME         = ch2_volume_cur;
assign O_SAMPLE_RATE        = sample_rate_cur;    
assign O_TX_DATA_BITS       = tx_data_bits;
assign O_RX_DATA_BITS       = rx_data_bits;


always_comb begin
//位深
    case (tx_data_bits)
        8'd16: O_TX_AUDIO_CFG.depth = DEPTH_16B;
        8'd24: O_TX_AUDIO_CFG.depth = DEPTH_24B;
        8'd32: O_TX_AUDIO_CFG.depth = DEPTH_32B;
        default: O_TX_AUDIO_CFG.depth = DEPTH_16B;
    endcase

    case (rx_data_bits)
        8'd16: O_RX_AUDIO_CFG.depth = DEPTH_16B;
        8'd24: O_RX_AUDIO_CFG.depth = DEPTH_24B;
        8'd32: O_RX_AUDIO_CFG.depth = DEPTH_32B;
        default: O_RX_AUDIO_CFG.depth = DEPTH_16B;
    endcase

//采样率
    case (sample_rate_cur)
        SAMPLE_RATE_44_1:  O_TX_AUDIO_CFG.freq = FREQ_44_1K;
        SAMPLE_RATE_48:    O_TX_AUDIO_CFG.freq = FREQ_48K;
        SAMPLE_RATE_64:    O_TX_AUDIO_CFG.freq = FREQ_64K;
        SAMPLE_RATE_88_2:  O_TX_AUDIO_CFG.freq = FREQ_88_2K;
        SAMPLE_RATE_96:    O_TX_AUDIO_CFG.freq = FREQ_96K;
        SAMPLE_RATE_128:   O_TX_AUDIO_CFG.freq = FREQ_128K;
        SAMPLE_RATE_176_4: O_TX_AUDIO_CFG.freq = FREQ_176_4K;
        SAMPLE_RATE_192:   O_TX_AUDIO_CFG.freq = FREQ_192K;
        SAMPLE_RATE_352_8: O_TX_AUDIO_CFG.freq = FREQ_352_8K;
        SAMPLE_RATE_384:   O_TX_AUDIO_CFG.freq = FREQ_384K;
        SAMPLE_RATE_705_6: O_TX_AUDIO_CFG.freq = FREQ_705_6K;
        SAMPLE_RATE_768:   O_TX_AUDIO_CFG.freq = FREQ_768K;
        default:           O_TX_AUDIO_CFG.freq = FREQ_48K;
    endcase
    
    // 赋值给 RX （目前单CS，所以统一）
    O_RX_AUDIO_CFG.freq = O_TX_AUDIO_CFG.freq;
end




endmodule
//===========================================

