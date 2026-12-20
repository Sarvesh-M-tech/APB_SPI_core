
module spi_serial_clk_generator(
input pclk,
input preset_n,
input [1:0]spi_mode_i,
input [1:0]spiswai,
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
reg[11:0] count_s;
reg [11:0]count1_s;
wire [11:0] baud_rate_divisor;

assign baud_rate_divisor=((sppr_i+1)*(2**(spr_i+1)));
assign baud_rate_divisor_o=baud_rate_divisor/2;

assign pre_sclk=cpol_i?1'b1:1'b0;

always @(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
count_s<=12'b0;
sclk_o<=pre_sclk;
end
else if(((!ss_i)&&(spi_mode_i==2'b00))||(spi_mode_i==2'b01)&&(!spiswai))
begin
if(count_s ==(baud_rate_divisor/2-1'b1))
begin
count_s<=12'b0;
sclk_o<=~sclk_o;
end
else
count_s<=count_s+1;
end
else
begin
sclk_o<=pre_sclk;
count_s<=12'b0;
end
end

always@(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
mosi_recive_sclk_o<=1'b0;
mosi_recive_sclk0_o<=1'b1;
end
else
begin
if((!cpha_i&&cpol_i)||(cpha_i&&!cpol_i))
begin
if(sclk_o)
if(count_s ==(baud_rate_divisor/2-1'b1))
mosi_recive_sclk0_o<=1'b1;
else
mosi_recive_sclk0_o<=1'b0;
else
mosi_recive_sclk0_o<=1'b0;
end
else
begin
if(~sclk_o)
if(count_s ==(baud_rate_divisor/2-1'b1))
mosi_recive_sclk_o<=1'b1;
else
mosi_recive_sclk_o<=1'b0;
else
mosi_recive_sclk_o<=1'b0;
end
end
end

always@(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
mosi_send_sclk_o<=1'b0;
mosi_send_sclk0_o<=1'b0;
end
else
begin
if((!cpha_i&&cpol_i)||(cpha_i&&!cpol_i))
begin
if(sclk_o)
if(count_s ==(baud_rate_divisor/2-2'b10))
mosi_send_sclk0_o<=1'b1;
else
mosi_send_sclk0_o<=1'b0;
else
mosi_send_sclk0_o<=1'b0;
end
else
begin
if(~sclk_o)
if(count_s ==(baud_rate_divisor/2-2'b10))
mosi_send_sclk_o<=1'b1;
else
mosi_send_sclk_o<=1'b0;
else
mosi_send_sclk_o<=1'b0;
end
end
end

endmodule
