// Copyright (c) 2026 GOWIN SEMICONDUCTOR CORPORATION.
// SPDX-License-Identifier: MIT
module usb_uac_in_buf #(
    parameter P_INTERFACE   = 1,
    parameter P_ENDPOINT    = 1,
    parameter P_AFULL       = 400,
    parameter P_DSIZE       = 8,
    parameter P_ASIZE       = 9,
    parameter P_CH_NUM      = 2 
)
(
     input                  i_clk         //clock
    ,input                  i_reset       //reset

    //USB IP 相关
    ,input                  i_usb_sof
    ,input          [3:0]   i_usb_endpt   //
    ,input                  i_usb_txact   //
    ,input                  i_usb_txpop   //
    ,input                  i_usb_txpktfin//
	,input	        [7:0]   i_interface_sel
	,input	        [7:0]   i_interface_alter
    ,input                  i_interface_update
	,output		    	    o_usb_txfull     
	,output		    	    o_usb_txalfull   
	,output		    	    o_usb_txalempty  

    ,output logic   [7:0]   o_usb_txdat   //
    ,output logic           o_usb_txcork  //
    ,output logic   [11:0]  o_usb_txlen   //
    ,output logic   [3:0]   o_usb_tx_pid

    ,input uac_audio_cfg_t i_audio_cfg

    ,input                  i_ep_clk      //
    ,input                  i_ep_tx_dval  //
    ,input          [7:0]   i_ep_tx_data  //
);
//==============================================================
//======cross fifo
    wire                pkt_fifo_wr;
    reg                 pkt_fifo_wr_act;
    reg                 pkt_fifo_wr_pktval;
    wire [P_DSIZE-1:0]  pkt_fifo_wr_data;
    wire                pkt_fifo_rd_pktfin;
    wire                pkt_fifo_rd_act;
    wire                pkt_fifo_rd;
    reg                 pkt_fifo_rd_dval;
    wire [P_DSIZE-1:0]  pkt_fifo_rd_data;
    wire [P_DSIZE-1:0]  pkt_fifo_rd_data_c;	
    wire [P_ASIZE+1 :0] pkt_fifo_wr_num;
    wire [P_ASIZE  :0]  pkt_fifo_wr_num_c;	
    reg  [P_ASIZE+1  :0] pkt_fifo_wr_num_d0;
    wire                c_fifo_wr;
    wire [P_DSIZE-1:0]  c_fifo_wr_data;
    reg                 c_fifo_rd;
    reg                 c_fifo_rd_dval;
    wire [P_DSIZE-1:0]  c_fifo_rd_data;
    wire                c_fifo_empty;

    wire                pkt_fifo_empty;

    assign c_fifo_wr      = i_ep_tx_dval;
    assign c_fifo_wr_data = i_ep_tx_data;
    clk_cross_fifo #(
       .DSIZE (8  )
      ,.ASIZE (6  )
      ,.AEMPT (1  )
      ,.AFULL (32 )
    )clk_cross_fifo
    (
         .WrClock    (i_ep_clk      )
        ,.Reset      (i_reset       )
        ,.WrEn       (c_fifo_wr     )
        ,.Data       (c_fifo_wr_data)
        ,.AlmostFull (              )
        ,.Full       ()
        ,.RdClock    (i_clk         )
        ,.RPReset    (i_reset       )
        ,.RdEn       (c_fifo_rd     )
        ,.Q          (c_fifo_rd_data)
        ,.AlmostEmpty()
        ,.Empty      (c_fifo_empty  )
    );


    always@(posedge i_clk, posedge i_reset) begin
        if (i_reset) begin
            c_fifo_rd <= 1'b0;
        end
        else begin
            c_fifo_rd <= ~c_fifo_empty;
        end
    end
    always@(posedge i_clk, posedge i_reset) begin
        if (i_reset) begin
            c_fifo_rd_dval <= 1'b0;
        end
        else begin
            c_fifo_rd_dval <= c_fifo_rd & (!c_fifo_empty);
        end
    end


reg rst ;
always @ ( posedge i_clk or posedge i_reset )begin
	if(i_reset)
		rst <= 1'b1 ;
// 4080 是 4(16bit), 6(24bit), 8(32bit) 的公倍数 , 不会出现满包清空之后出现的错位现象
	else if ( pkt_fifo_wr_num >= 4080 )
		rst <= 1'b1 ;
	else if ( i_interface_sel == P_INTERFACE && i_interface_update )
		rst <= 1'b1 ;
	else if ( rst == 1 &&  pkt_fifo_wr == 0 && i_usb_endpt == P_ENDPOINT )
		rst <= 1'b0 ;
	else
		rst <= rst ;
end

//==============================================================
//======usb packet crc check fifo
assign pkt_fifo_wr          =   c_fifo_rd_dval;
assign pkt_fifo_wr_data     =   c_fifo_rd_data;
assign pkt_fifo_rd_pktfin   =   i_usb_txpktfin&(i_usb_endpt==P_ENDPOINT);
assign pkt_fifo_rd_act      =   i_usb_txact&(i_usb_endpt==P_ENDPOINT);
assign pkt_fifo_rd          =   i_usb_txpop&(i_usb_endpt==P_ENDPOINT);
assign o_usb_txdat          =   pkt_fifo_rd_data;
assign o_usb_txfull         =   rst ;




    sync_tx_pkt_fifo #(
         .DSIZE (8)
        ,.ASIZE (P_ASIZE)
    )sync_tx_pkt_fifo
    (
         .CLK   (i_clk              )
        ,.RSTn  ( ~(i_reset |  rst ))
        ,.write (pkt_fifo_wr        )
        ,.iData (pkt_fifo_wr_data   )
        ,.pktfin(pkt_fifo_rd_pktfin )
        ,.txact (pkt_fifo_rd_act    )
        ,.read  (pkt_fifo_rd        )
        ,.oData (pkt_fifo_rd_data   )
        ,.wrnum (pkt_fifo_wr_num    )
        ,.full  (                   )
        ,.empty (pkt_fifo_empty     )
    );



//260812
// ==============================================================
// 包大小计算
// ==============================================================
    always@(posedge i_clk, posedge i_reset) begin
        if (i_reset) begin
            pkt_fifo_wr_num_d0 <= 1'b0;
        end
        else begin
            pkt_fifo_wr_num_d0 <= pkt_fifo_wr_num;
        end
    end




logic [11:0] s_sample_freq_val;
always_ff @(posedge i_clk or posedge i_reset) begin
    if (i_reset) begin
        s_sample_freq_val <= 12'd48;
    end 
    else begin
        unique case (i_audio_cfg.freq)
            FREQ_44_1K:     s_sample_freq_val <= 12'd40;
            FREQ_88_2K:     s_sample_freq_val <= 12'd88;
            FREQ_176_4K:    s_sample_freq_val <= 12'd176;
            FREQ_352_8K:    s_sample_freq_val <= 12'd352;
            FREQ_705_6K:    s_sample_freq_val <= 12'd704;

            FREQ_48K:       s_sample_freq_val <= 12'd48;
            FREQ_96K:       s_sample_freq_val <= 12'd96;
            FREQ_192K:      s_sample_freq_val <= 12'd192;
            FREQ_384K:      s_sample_freq_val <= 12'd384;
            FREQ_768K:      s_sample_freq_val <= 12'd768;

            FREQ_32K:       s_sample_freq_val <= 12'd32;
            FREQ_64K:       s_sample_freq_val <= 12'd64;
            FREQ_128K:      s_sample_freq_val <= 12'd128;

            default:        s_sample_freq_val <= 12'd48;
        endcase
    end
end

logic [11:0] bytes_per_ch;
always_comb begin
    unique case (i_audio_cfg.depth)
        DEPTH_16B:  bytes_per_ch = 12'd2;
        DEPTH_24B:  bytes_per_ch = 12'd3;
        DEPTH_32B:  bytes_per_ch = 12'd4;
        default:    bytes_per_ch = 12'd2;
    endcase
end

//基准包
logic   [11:0] next_nor;
always_comb begin
    // UAC20 High Speed (125us microframes)
    // 计算公式： (频率/8) * 通道数 * 每通道字节数
    next_nor = (s_sample_freq_val >> 3) * P_CH_NUM * bytes_per_ch;
end
//偏移包
wire    [11:0] audio_packet_offset = P_CH_NUM * bytes_per_ch;


logic [11:0] pkt_max, pkt_nor, pkt_min;
always_ff @(posedge i_clk or posedge i_reset) begin
    if (i_reset) begin
        pkt_max <= 12'd0;
        pkt_nor <= 12'd0;
        pkt_min <= 12'd0;
    end 
    else begin
        pkt_max <= next_nor + audio_packet_offset;
        pkt_nor <= next_nor;
        pkt_min <= next_nor - audio_packet_offset;
    end
end

//260813
// ==============================================================
// 切包处理
// ==============================================================
localparam MAC_MAX_PKT_SIZE = 12'd1000;
logic [11:0] max_payload_per_tx;

always_comb begin
    // 不确定是否必要，协议中声明 音频帧要强制对齐，但实操中可以分割
    // 当前CN 设定为静态参数，改为动态后此处必须修改（资源）
    // unique case (i_audio_cfg.depth)
    //     DEPTH_16B: max_payload_per_tx = (MAC_MAX_PKT_SIZE / (P_CH_NUM * 2)) * (P_CH_NUM * 2);
    //     DEPTH_24B: max_payload_per_tx = (MAC_MAX_PKT_SIZE / (P_CH_NUM * 3)) * (P_CH_NUM * 3);
    //     DEPTH_32B: max_payload_per_tx = (MAC_MAX_PKT_SIZE / (P_CH_NUM * 4)) * (P_CH_NUM * 4);
    //     default:   max_payload_per_tx = MAC_MAX_PKT_SIZE;
    // endcase
    max_payload_per_tx = MAC_MAX_PKT_SIZE;
end

logic [11:0] uframe_rem_len; // 当前微帧还剩多少需要发送
logic [1:0]  uframe_tx_cnt;  // 当前微帧已发送数据包的计数器

always_ff @(posedge i_clk or posedge i_reset) begin
    if (i_reset) begin
        uframe_rem_len <= 12'd0;
        uframe_tx_cnt  <= 2'd0;
    end 
    else if (i_usb_sof) begin // 每个微帧sof时初始化
        uframe_tx_cnt <= 2'd0;

        // 根据 FIFO 水位，确定本微帧要发送的总量 (N+1 / N / N-1)
        if (pkt_fifo_wr_num_d0 >= pkt_max ) begin
            uframe_rem_len <= pkt_max; 
        end else if (pkt_fifo_wr_num_d0 >= pkt_nor) begin
            uframe_rem_len <= pkt_nor; 
        end else if (pkt_fifo_wr_num_d0 >= pkt_min) begin
            uframe_rem_len <= pkt_min; 
        end else begin
            uframe_rem_len <= 12'd0;   
        end
    end 
    else if (pkt_fifo_rd_pktfin) begin
        // 发出一个包，计算剩余量
        uframe_rem_len <= uframe_rem_len - o_usb_txlen;
        uframe_tx_cnt  <= uframe_tx_cnt + 1'b1;
    end
end



assign o_usb_txlen      = (uframe_rem_len > max_payload_per_tx) ? max_payload_per_tx : uframe_rem_len;
assign o_usb_txcork     = (uframe_rem_len == 12'd0);

always_comb begin
    if (uframe_rem_len > (max_payload_per_tx << 1)) begin
        o_usb_tx_pid = 4'b0111; // DATA2
    end 
    else if (uframe_rem_len > max_payload_per_tx) begin
        o_usb_tx_pid = 4'b1011; // DATA1
    end 
    else begin
        o_usb_tx_pid = 4'b0011; // DATA0
    end
end


//针对自适应模式，计划用水位代替之前的将空将满

endmodule