
module shift_register(
input pclk,preset_n,
input ss_i,
input send_data_i,
input lsbfe_i,
input cpol_i,
input cpha_i,
input miso_recive_sclk_i,
input miso_recive_sclk0_i,
input miso_send_sclk_i,
input miso_send_sclk0_i,
input [7:0]data_mosi_i,
input miso_i,
input recive_data_i,
output reg mosi_o,
output reg [7:0]data_miso_o
);
reg[7:0]shift_reg;
reg[7:0]temp_reg;
reg[2:0]count_s;
reg[2:0]count1_s;
reg[2:0]count2_s;
reg[2:0]count3_s;
reg[3:0]send_count;
reg[3:0]recive_count;

always@(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
shift_reg<=8'b0;
end
else if(send_data_i)
begin
shift_reg<=data_mosi_i;
end
end

always@(*)
begin
if(recive_data_i)
data_miso_o=temp_reg;
else
data_miso_o=8'b0;
end

//sending mosi_data
always@(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
mosi_o<=1'b0;
count_s<=3'd0;
count1_s<=3'd7;
send_count<=4'd0;
end
else if(ss_i)
begin
count_s<=3'd0;
count1_s<=3'd7;
send_count<=4'd0;
end
else
begin
if((!cpha_i && cpol_i)||(cpha_i && !cpol_i))
begin
if(lsbfe_i)
begin
if(miso_send_sclk0_i && send_count<4'd8)
begin
mosi_o<=shift_reg[count_s];
count_s<=count_s+1'b1;
send_count<=send_count+1'b1;
end
end
else
begin
if(miso_send_sclk0_i && send_count<4'd8)
begin
mosi_o<=shift_reg[count1_s];
count1_s<=count1_s-1'b1;
send_count<=send_count+1'b1;
end
end
end
else
begin
if(lsbfe_i)
begin
if(miso_send_sclk_i && send_count<4'd8)
begin
mosi_o<=shift_reg[count_s];
count_s<=count_s+1'b1;
send_count<=send_count+1'b1;
end
end
else
begin
if(miso_send_sclk_i && send_count<4'd8)
begin
mosi_o<=shift_reg[count1_s];
count1_s<=count1_s-1'b1;
send_count<=send_count+1'b1;
end
end
end
end
end

//recive-data
always@(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
temp_reg<=8'b0;
count2_s<=3'd0;
count3_s<=3'd7;
recive_count<=4'd0;
end
else if(ss_i)
begin
count2_s<=3'd0;
count3_s<=3'd7;
recive_count<=4'd0;
end
else
begin
if((!cpha_i && cpol_i)||(cpha_i && !cpol_i))
begin
if(lsbfe_i)
begin
if(miso_recive_sclk0_i && recive_count<4'd8)
begin
temp_reg[count2_s]<=miso_i;
count2_s<=count2_s+1'b1;
recive_count<=recive_count+1'b1;
end
end
else
begin
if(miso_recive_sclk0_i && recive_count<4'd8)
begin
temp_reg[count3_s]<=miso_i;
count3_s<=count3_s-1'b1;
recive_count<=recive_count+1'b1;
end
end
end
else
begin
if(lsbfe_i)
begin
if(miso_recive_sclk_i && recive_count<4'd8)
begin
temp_reg[count2_s]<=miso_i;
count2_s<=count2_s+1'b1;
recive_count<=recive_count+1'b1;
end
end
else
begin
if(miso_recive_sclk_i && recive_count<4'd8)
begin
temp_reg[count3_s]<=miso_i;
count3_s<=count3_s-1'b1;
recive_count<=recive_count+1'b1;
end
end
end
end
end
endmodule
