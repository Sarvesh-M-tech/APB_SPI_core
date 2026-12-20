
module spi_serial_clk_generator(
input pclk,
input preset_n,
input [1:0]spi_mode_i,
input spiswai,
input [2:0]sppr_i,
input [2:0]spr_i,
input cpol_i,
input cpha_i,
input ss_i,
output reg sclk_o,
output reg mosi_recive_sclk_o,
output reg mosi_recive_sclk0_o,
output reg mosi_send_sclk_o,
output reg mosi_send_sclk0_o,
output [11:0] baud_rate_divisor_o
);

wire pre_sclk;
reg [11:0] count_s;
reg [11:0] count1_s;
wire [11:0] baud_rate_divisor;

assign baud_rate_divisor = ({9'b0,sppr_i} + 12'd1) * (12'd1 << (spr_i + 3'd1));
assign baud_rate_divisor_o = baud_rate_divisor / 12'd2;

assign pre_sclk = cpol_i ? 1'b1 : 1'b0;

always @(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
count_s <= 12'b0;
sclk_o <= pre_sclk;
end
else if(((!ss_i)&&(spi_mode_i==2'b00))||((spi_mode_i==2'b01)&&(~spiswai)))
begin
if(count_s == (baud_rate_divisor/12'd2-12'd1))
begin
count_s <= 12'b0;
sclk_o <= ~sclk_o;
end
else
count_s <= count_s+12'd1;
end
else
begin
sclk_o <= pre_sclk;
count_s <= 12'b0;
end
end

always @(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
mosi_recive_sclk_o <= 1'b0;
mosi_recive_sclk0_o <= 1'b1;
end
else
begin
mosi_recive_sclk_o <= 1'b0;
mosi_recive_sclk0_o <= 1'b0;

if((!cpha_i&&cpol_i)||(cpha_i&&!cpol_i))
begin
if(sclk_o)
begin
if(count_s == (baud_rate_divisor/12'd2-12'd1))
mosi_recive_sclk0_o <= 1'b1;
end
end
else
begin
if(!sclk_o)
begin
if(count_s == (baud_rate_divisor/12'd2-12'd1))
mosi_recive_sclk_o <= 1'b1;
end
end
end
end

always @(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
mosi_send_sclk_o <= 1'b0;
mosi_send_sclk0_o <= 1'b0;
end
else
begin
mosi_send_sclk_o <= 1'b0;
mosi_send_sclk0_o <= 1'b0;

if((!cpha_i&&cpol_i)||(cpha_i&&!cpol_i))
begin
if(sclk_o)
begin
if((baud_rate_divisor/12'd2 >= 12'd2) && (count_s == (baud_rate_divisor/12'd2-12'd2)))
mosi_send_sclk0_o <= 1'b1;
end
end
else
begin
if(!sclk_o)
begin
if((baud_rate_divisor/12'd2 >= 12'd2) && (count_s == (baud_rate_divisor/12'd2-12'd2)))
mosi_send_sclk_o <= 1'b1;
end
end
end
end

endmodule
