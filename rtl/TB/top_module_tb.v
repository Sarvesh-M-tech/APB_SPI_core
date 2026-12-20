
`define apb_addr 3
`define apb_data 8
`define apb_reg 8

module top_module_tb();

reg pclk=1'b0;
reg preset_n;
reg [`apb_addr-1:0] paddr_i;
reg pwrite_i;
reg psel_i;
reg penable_i;
reg [`apb_data-1:0] pwdata_i;
reg miso_i;

wire ss_o;
wire sclk_o;
wire spi_interupt_o;
wire mosi_o;
wire [`apb_data-1:0] prdata_o;
wire pready_o;
wire pslverr_o;

integer i;

top_module dut(
.pclk(pclk),
.preset_n(preset_n),
.paddr_i(paddr_i),
.pwrite_i(pwrite_i),
.psel_i(psel_i),
.penable_i(penable_i),
.pwdata_i(pwdata_i),
.miso_i(miso_i),
.ss_o(ss_o),
.sclk_o(sclk_o),
.spi_interupt_o(spi_interupt_o),
.mosi_o(mosi_o),
.prdata_o(prdata_o),
.pready_o(pready_o),
.pslverr_o(pslverr_o)
);

always #5 pclk=~pclk;

//---------------- RESET ----------------
task reset;
begin
@(negedge pclk);
preset_n=1'b0;
@(negedge pclk);
preset_n=1'b1;
end
endtask

//---------------- INITIALIZE ----------------
task initialize;
begin
paddr_i=3'b000;
pwrite_i=1'b0;
psel_i=1'b0;
penable_i=1'b0;
pwdata_i=8'b00000000;
miso_i=1'b0;
preset_n=1'b1;
end
endtask

//---------------- APB WRITE ----------------
task apb_write(input [2:0] addr,input [7:0] data);
begin
@(negedge pclk);
paddr_i=addr;
pwrite_i=1'b1;
psel_i=1'b1;
penable_i=1'b0;
pwdata_i=data;

@(negedge pclk);
penable_i=1'b1;

@(posedge pclk);
@(posedge pclk);

@(negedge pclk);
penable_i=1'b0;
end
endtask

//---------------- WRITE REGISTERS ----------------
task write_registers(input [7:0] cr1_data,input [7:0] cr2_data,input [7:0] baud_data);
begin
apb_write(3'b000,cr1_data);
apb_write(3'b001,cr2_data);
apb_write(3'b010,baud_data);
end
endtask

//---------------- WRITE DATA REGISTER ----------------
task write_data_register(input [7:0] dr_reg);
begin
apb_write(3'b011,dr_reg);
end
endtask

//---------------- APB READ ----------------
task apb_read(input [2:0] addr);
begin
@(negedge pclk);
paddr_i=addr;
pwrite_i=1'b0;
psel_i=1'b1;
penable_i=1'b0;

@(negedge pclk);
penable_i=1'b1;

@(posedge pclk);
@(posedge pclk);
#1;
$display("Read address=%b Read data=%b",addr,prdata_o);

@(negedge pclk);
penable_i=1'b0;
end
endtask

//---------------- READ REGISTERS ----------------
task read;
begin
apb_read(3'b000);
apb_read(3'b001);
apb_read(3'b010);
apb_read(3'b011);

@(negedge pclk);
psel_i=1'b0;
penable_i=1'b0;
end
endtask

//---------------- MISO DATA CPOL=0 CPHA=1 LSB FIRST ----------------
task write_miso_data_low_lsbfe(input [7:0] miso_data);
begin
wait(~ss_o);
miso_i=miso_data[0];

for(i=0;i<8;i=i+1)
begin
@(negedge sclk_o);
if(i<7)
begin
@(posedge sclk_o);
miso_i=miso_data[i+1];
end
end
end
endtask

//---------------- MISO DATA CPOL=0 CPHA=1 MSB FIRST ----------------
task write_miso_data_low_lsbfe0(input [7:0] miso_data);
begin
wait(~ss_o);
miso_i=miso_data[7];

for(i=7;i>=0;i=i-1)
begin
@(negedge sclk_o);
if(i>0)
begin
@(posedge sclk_o);
miso_i=miso_data[i-1];
end
end
end
endtask

//---------------- MISO DATA CPOL=1 CPHA=1 LSB FIRST ----------------
task write_miso_data_high_lsbfe(input [7:0] miso_data);
begin
wait(~ss_o);
miso_i=miso_data[0];

for(i=0;i<8;i=i+1)
begin
@(posedge sclk_o);
if(i<7)
begin
@(negedge sclk_o);
miso_i=miso_data[i+1];
end
end
end
endtask

//---------------- MISO DATA CPOL=1 CPHA=1 MSB FIRST ----------------
task write_miso_data_high_lsbfe0(input [7:0] miso_data);
begin
wait(~ss_o);
miso_i=miso_data[7];

for(i=7;i>=0;i=i-1)
begin
@(posedge sclk_o);
if(i>0)
begin
@(negedge sclk_o);
miso_i=miso_data[i-1];
end
end
end
endtask

//---------------- INITIAL BLOCK ----------------
initial
begin
initialize();
reset();

write_registers(8'b1111_0101,8'b0000_0000,8'b0000_0001);

write_data_register(8'b1010_1010);
write_miso_data_high_lsbfe(8'b0101_0101);

//write_miso_data_low_lsbfe(8'b01010111);

wait(ss_o);
#100;

read();

#100;
$finish;
end

endmodule
