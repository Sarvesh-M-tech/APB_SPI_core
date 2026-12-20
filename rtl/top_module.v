
`define apb_addr 3
`define apb_data 8
`define apb_reg 8

module top_module(
input pclk,
input preset_n,
input [`apb_addr-1:0]paddr_i,
input pwrite_i,
input psel_i,
input penable_i,
input [`apb_data-1:0]pwdata_i,
input miso_i,
output ss_o,
output sclk_o,
output spi_interupt_o,
output mosi_o,
output [`apb_data-1:0]prdata_o,
output pready_o,
output pslverr_o);

wire [`apb_reg-1:0]data_mosi_s;
wire [`apb_reg-1:0]data_miso_s;
wire send_data_s;
wire recive_data_s;
wire tip_s;
wire[1:0]spi_mode_s;
wire mstr_s;
wire cpol_s;
wire cpha_s;
wire lsbfe_s;
wire spiswai_s;
wire[11:0] baud_rate_divisor;
wire [2:0] spr_s;
wire[2:0] sppr_s;

wire miso_recive_sclk_s;
wire miso_recive_sclk0_s;
wire mosi_send_sclk_s;
wire mosi_send_sclk0_s;

//---------------- clk_generator ----------------
spi_serial_clk_generator spi1(
.pclk(pclk),
.preset_n(preset_n),
.spi_mode_i(spi_mode_s),
.spiswai(spiswai_s),
.sppr_i(sppr_s),
.spr_i(spr_s),
.cpol_i(cpol_s),
.cpha_i(cpha_s),
.ss_i(ss_o),
.sclk_o(sclk_o),
.mosi_recive_sclk_o(miso_recive_sclk_s),
.mosi_recive_sclk0_o(miso_recive_sclk0_s),
.mosi_send_sclk_o(mosi_send_sclk_s),
.mosi_send_sclk0_o(mosi_send_sclk0_s),
.baud_rate_divisor_o(baud_rate_divisor)
);

//---------------- apb_slave ----------------
apb_slave_interface apb2(
.pclk(pclk),
.preset_n(preset_n),
.paddr_i(paddr_i),
.pwrite_i(pwrite_i),
.psel_i(psel_i),
.penable_i(penable_i),
.pwdata_i(pwdata_i),
.ss_i(ss_o),
.miso_data_i(data_miso_s),
.recive_data_i(recive_data_s),
.tip_i(tip_s),
.prdata_o(prdata_o),
.mstr_o(mstr_s),
.cpol_o(cpol_s),
.cpha_o(cpha_s),
.lsfbe_o(lsbfe_s),
.spiswai_o(spiswai_s),
.sppr_o(sppr_s),
.spr_o(spr_s),
.spi_intterupt_request_o(spi_interupt_o),
.pready_o(pready_o),
.pslverr_o(pslverr_o),
.send_data_o(send_data_s),
.mosi_data_o(data_mosi_s),
.spi_mode_o(spi_mode_s)
);

// ---------------- Shift register ----------------
shift_register spi3 (
.pclk(pclk),
.preset_n(preset_n),
.ss_i(ss_o),
.send_data_i(send_data_s),
.lsbfe_i(lsbfe_s),
.cpol_i(cpol_s),
.cpha_i(cpha_s),
.miso_recive_sclk_i(miso_recive_sclk_s),
.miso_recive_sclk0_i(miso_recive_sclk0_s),
.miso_send_sclk_i(mosi_send_sclk_s),
.miso_send_sclk0_i(mosi_send_sclk0_s),
.data_mosi_i(data_mosi_s),
.miso_i(miso_i),
.recive_data_i(recive_data_s),
.mosi_o(mosi_o),
.data_miso_o(data_miso_s)
);

//---------------- slave_select----------------
slave_select spi4(
.pclk(pclk),
.preset_n(preset_n),
.spiswai_i(spiswai_s),
.mstr_i(mstr_s),
.spi_mode_i(spi_mode_s),
.send_data_i(send_data_s),
.baud_rate_divisor(baud_rate_divisor),
.recive_data_o(recive_data_s),
.ss_o(ss_o),
.tip_o(tip_s)
);

endmodule
