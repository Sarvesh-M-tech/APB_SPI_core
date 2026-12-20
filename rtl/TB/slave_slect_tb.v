
module slave_select_tb();

reg pclk=1'b0;
reg preset_n;
reg spiswai_i;
reg mstr_i;
reg [1:0]spi_mode_i;
reg send_data_i;
reg [11:0]baud_rate_divisor;

wire recive_data_o;
wire ss_o;
wire tip_o;

slave_select dut(
.pclk(pclk),
.preset_n(preset_n),
.spiswai_i(spiswai_i),
.mstr_i(mstr_i),
.spi_mode_i(spi_mode_i),
.send_data_i(send_data_i),
.baud_rate_divisor(baud_rate_divisor),
.recive_data_o(recive_data_o),
.ss_o(ss_o),
.tip_o(tip_o)
);

always #5 pclk=~pclk;

task reset;
begin
#10;
preset_n=1'b0;
#10;
preset_n=1'b1;
end
endtask

task ss_generation;
begin
spi_mode_i=2'b00;
mstr_i=1'b1;
send_data_i=1'b1;
spiswai_i=1'b1;
baud_rate_divisor=12'h4;
#10;
@(negedge pclk);
send_data_i=1'b0;
end
endtask

task ss_generation_stop;
begin
spi_mode_i=2'b10;
send_data_i=1'b0;
end
endtask

initial
begin
preset_n=1'b1;
spiswai_i=1'b0;
mstr_i=1'b0;
spi_mode_i=2'b00;
send_data_i=1'b0;
baud_rate_divisor=12'h0;

reset;
#10;
ss_generation;
#700;
ss_generation_stop;
#200;
$finish;
end

endmodule
