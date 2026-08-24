module gw_gao(
    PHY_RXVALID,
    \PHY_DATAIN[7] ,
    \PHY_DATAIN[6] ,
    \PHY_DATAIN[5] ,
    \PHY_DATAIN[4] ,
    \PHY_DATAIN[3] ,
    \PHY_DATAIN[2] ,
    \PHY_DATAIN[1] ,
    \PHY_DATAIN[0] ,
    PHY_TXVALID,
    \PHY_DATAOUT[7] ,
    \PHY_DATAOUT[6] ,
    \PHY_DATAOUT[5] ,
    \PHY_DATAOUT[4] ,
    \PHY_DATAOUT[3] ,
    \PHY_DATAOUT[2] ,
    \PHY_DATAOUT[1] ,
    \PHY_DATAOUT[0] ,
    audio_rx_full,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[13] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[12] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[11] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[10] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[9] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[8] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[7] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[6] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[5] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[4] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[3] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[2] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[1] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[0] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_rd_pktfin ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[11] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[10] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[9] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[8] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[7] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[6] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[5] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[4] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[3] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[2] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[1] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[0] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[3] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[2] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[1] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[0] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[11] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[10] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[9] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[8] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[7] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[6] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[5] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[4] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[3] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[2] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[1] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[0] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[5] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[4] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[3] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[2] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[1] ,
    \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[0] ,
    usb_txact,
    \usb_endpt_sel[3] ,
    \usb_endpt_sel[2] ,
    \usb_endpt_sel[1] ,
    \usb_endpt_sel[0] ,
    audio_tx_dval,
    PHY_CLKOUT,
    tms_pad_i,
    tck_pad_i,
    tdi_pad_i,
    tdo_pad_o
);

input PHY_RXVALID;
input \PHY_DATAIN[7] ;
input \PHY_DATAIN[6] ;
input \PHY_DATAIN[5] ;
input \PHY_DATAIN[4] ;
input \PHY_DATAIN[3] ;
input \PHY_DATAIN[2] ;
input \PHY_DATAIN[1] ;
input \PHY_DATAIN[0] ;
input PHY_TXVALID;
input \PHY_DATAOUT[7] ;
input \PHY_DATAOUT[6] ;
input \PHY_DATAOUT[5] ;
input \PHY_DATAOUT[4] ;
input \PHY_DATAOUT[3] ;
input \PHY_DATAOUT[2] ;
input \PHY_DATAOUT[1] ;
input \PHY_DATAOUT[0] ;
input audio_rx_full;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[13] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[12] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[11] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[10] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[9] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[8] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[7] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[6] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[5] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[4] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[3] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[2] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[1] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[0] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_rd_pktfin ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[11] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[10] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[9] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[8] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[7] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[6] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[5] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[4] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[3] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[2] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[1] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[0] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[3] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[2] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[1] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[0] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[11] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[10] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[9] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[8] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[7] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[6] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[5] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[4] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[3] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[2] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[1] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[0] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[5] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[4] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[3] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[2] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[1] ;
input \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[0] ;
input usb_txact;
input \usb_endpt_sel[3] ;
input \usb_endpt_sel[2] ;
input \usb_endpt_sel[1] ;
input \usb_endpt_sel[0] ;
input audio_tx_dval;
input PHY_CLKOUT;
input tms_pad_i;
input tck_pad_i;
input tdi_pad_i;
output tdo_pad_o;

wire PHY_RXVALID;
wire \PHY_DATAIN[7] ;
wire \PHY_DATAIN[6] ;
wire \PHY_DATAIN[5] ;
wire \PHY_DATAIN[4] ;
wire \PHY_DATAIN[3] ;
wire \PHY_DATAIN[2] ;
wire \PHY_DATAIN[1] ;
wire \PHY_DATAIN[0] ;
wire PHY_TXVALID;
wire \PHY_DATAOUT[7] ;
wire \PHY_DATAOUT[6] ;
wire \PHY_DATAOUT[5] ;
wire \PHY_DATAOUT[4] ;
wire \PHY_DATAOUT[3] ;
wire \PHY_DATAOUT[2] ;
wire \PHY_DATAOUT[1] ;
wire \PHY_DATAOUT[0] ;
wire audio_rx_full;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[13] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[12] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[11] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[10] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[9] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[8] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[7] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[6] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[5] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[4] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[3] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[2] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[1] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[0] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_rd_pktfin ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[11] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[10] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[9] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[8] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[7] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[6] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[5] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[4] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[3] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[2] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[1] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[0] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[3] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[2] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[1] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[0] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[11] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[10] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[9] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[8] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[7] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[6] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[5] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[4] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[3] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[2] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[1] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[0] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[5] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[4] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[3] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[2] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[1] ;
wire \u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[0] ;
wire usb_txact;
wire \usb_endpt_sel[3] ;
wire \usb_endpt_sel[2] ;
wire \usb_endpt_sel[1] ;
wire \usb_endpt_sel[0] ;
wire audio_tx_dval;
wire PHY_CLKOUT;
wire tms_pad_i;
wire tck_pad_i;
wire tdi_pad_i;
wire tdo_pad_o;
wire tms_i_c;
wire tck_i_c;
wire tdi_i_c;
wire tdo_o_c;
wire [9:0] control0;
wire gao_jtag_tck;
wire gao_jtag_reset;
wire run_test_idle_er1;
wire run_test_idle_er2;
wire shift_dr_capture_dr;
wire update_dr;
wire pause_dr;
wire enable_er1;
wire enable_er2;
wire gao_jtag_tdi;
wire tdo_er1;

IBUF tms_ibuf (
    .I(tms_pad_i),
    .O(tms_i_c)
);

IBUF tck_ibuf (
    .I(tck_pad_i),
    .O(tck_i_c)
);

IBUF tdi_ibuf (
    .I(tdi_pad_i),
    .O(tdi_i_c)
);

OBUF tdo_obuf (
    .I(tdo_o_c),
    .O(tdo_pad_o)
);

GW_JTAG  u_gw_jtag(
    .tms_pad_i(tms_i_c),
    .tck_pad_i(tck_i_c),
    .tdi_pad_i(tdi_i_c),
    .tdo_pad_o(tdo_o_c),
    .tck_o(gao_jtag_tck),
    .test_logic_reset_o(gao_jtag_reset),
    .run_test_idle_er1_o(run_test_idle_er1),
    .run_test_idle_er2_o(run_test_idle_er2),
    .shift_dr_capture_dr_o(shift_dr_capture_dr),
    .update_dr_o(update_dr),
    .pause_dr_o(pause_dr),
    .enable_er1_o(enable_er1),
    .enable_er2_o(enable_er2),
    .tdi_o(gao_jtag_tdi),
    .tdo_er1_i(tdo_er1),
    .tdo_er2_i(1'b0)
);

gw_con_top  u_icon_top(
    .tck_i(gao_jtag_tck),
    .tdi_i(gao_jtag_tdi),
    .tdo_o(tdo_er1),
    .rst_i(gao_jtag_reset),
    .control0(control0[9:0]),
    .enable_i(enable_er1),
    .shift_dr_capture_dr_i(shift_dr_capture_dr),
    .update_dr_i(update_dr)
);

ao_top_0  u_la0_top(
    .control(control0[9:0]),
    .trig0_i({usb_txact,\usb_endpt_sel[3] ,\usb_endpt_sel[2] ,\usb_endpt_sel[1] ,\usb_endpt_sel[0] }),
    .trig1_i({audio_tx_dval,audio_rx_full,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_rd_pktfin }),
    .trig2_i(\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full ),
    .data_i({PHY_RXVALID,\PHY_DATAIN[7] ,\PHY_DATAIN[6] ,\PHY_DATAIN[5] ,\PHY_DATAIN[4] ,\PHY_DATAIN[3] ,\PHY_DATAIN[2] ,\PHY_DATAIN[1] ,\PHY_DATAIN[0] ,PHY_TXVALID,\PHY_DATAOUT[7] ,\PHY_DATAOUT[6] ,\PHY_DATAOUT[5] ,\PHY_DATAOUT[4] ,\PHY_DATAOUT[3] ,\PHY_DATAOUT[2] ,\PHY_DATAOUT[1] ,\PHY_DATAOUT[0] ,audio_rx_full,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[13] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[12] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[11] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[10] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[9] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[8] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[7] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[6] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[5] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[4] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[3] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[2] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[1] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_wr_num[0] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/pkt_fifo_rd_pktfin ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[11] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[10] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[9] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[8] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[7] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[6] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[5] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[4] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[3] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[2] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[1] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/uframe_rem_len[0] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[3] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[2] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[1] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_tx_pid[0] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[11] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[10] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[9] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[8] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[7] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[6] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[5] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[4] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[3] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[2] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[1] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/o_usb_txlen[0] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[5] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[4] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[3] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[2] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[1] ,\u_usb_ep_top/gen_ep_logic[2].gen_uac_in.u_uac_in_buf/test_full_cnt[0] }),
    .clk_i(PHY_CLKOUT)
);

endmodule
