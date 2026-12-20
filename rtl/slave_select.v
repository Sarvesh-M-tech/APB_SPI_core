
module slave_select(
input pclk,
input preset_n,
input spiswai_i,
input mstr_i,
input [1:0]spi_mode_i,
input send_data_i,
input [11:0]baud_rate_divisor,
output reg recive_data_o,
output reg ss_o,
output wire tip_o);

reg[15:0]count_s;
wire[15:0]target_s;
reg rcv_s;

assign target_s=baud_rate_divisor*5'd16;
assign tip_o=~ss_o;

always@(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
count_s<=16'hffff;
ss_o<=1'b1;
rcv_s<=1'b0;
end
else if(mstr_i &&(spi_mode_i == 2'b00 || (spi_mode_i == 2'b10) && (!spiswai_i)))
begin
if(send_data_i)
begin
count_s<=16'b0;
ss_o<=1'b0;
end
else if(count_s <= (target_s-1'b1))
begin
ss_o<=1'b0;
count_s<=count_s+1'b1;

if(count_s == (target_s-1'b1))
rcv_s<=1'b1;
else
rcv_s<=1'b0;
end
else
begin
ss_o<=1'b1;
rcv_s<=1'b0;
count_s<=16'hffff;
end
end
else
begin
ss_o<=1'b1;
rcv_s<=1'b0;
count_s<=16'hffff;
end
end

always@(posedge pclk or negedge preset_n)
begin
if(!preset_n)
recive_data_o<=1'b0;
else
recive_data_o<=rcv_s;
end

endmodule
