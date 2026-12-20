
module apb_slave_interface_tb();
reg pclk;
reg preset_n;
reg[2:0]paddr_i;
reg pwrite_i;
reg psel_i;
reg penable_i;
reg [7:0]pwdata_i;
reg ss_i;
reg [7:0]miso_data_i;
reg recive_data_i;
reg tip_i;
//output 
wire [7:0]prdata_o;
wire mstr_o;
wire cpol_o;
wire cpha_o;
wire lsfbe_o;
wire spiswai_o;
wire [2:0]sppr_o;
wire [2:0]spr_o;
wire spi_intterupt_request_o;
wire pready_o;
wire pslverr_o;
wire send_data_o;
wire[7:0]mosi_data_o;
wire [1:0]spi_mode_o;

apb_slave_interface dut(
pclk,
preset_n,
paddr_i,
pwrite_i,
psel_i,
penable_i,
pwdata_i,
ss_i,
miso_data_i,
recive_data_i,
tip_i,
prdata_o,
mstr_o,
cpol_o,
cpha_o,
lsfbe_o,
spiswai_o,
sppr_o,
spr_o,
spi_intterupt_request_o,
pready_o,
pslverr_o,
send_data_o,
mosi_data_o,
spi_mode_o
);

always #5 pclk=~pclk;

task reset;
begin
@(negedge pclk)
preset_n=1'b0;
@(negedge pclk)
preset_n=1'b1;
end
endtask

task initialize();
begin
preset_n=1'b1;
paddr_i=3'b000;
pwrite_i=1'b0;
psel_i=1'b0;
penable_i=1'b0;
pwdata_i=8'b00000000;
ss_i=1'b1;
miso_data_i=8'b00000000;
recive_data_i=1'b0;
tip_i=1'b0;
end
endtask

task write;
begin
//write SPI_CR1
@(negedge pclk)
paddr_i=3'b000;
pwrite_i=1'b1;
psel_i=1'b1;
penable_i=1'b0;
pwdata_i=8'b11110100;

@(negedge pclk)
penable_i=1'b1;

repeat(2)
@(posedge pclk);

@(negedge pclk)
paddr_i=3'b001;
penable_i=1'b0;
pwdata_i=8'b11000010;

@(negedge pclk)
penable_i=1'b1;

repeat(2)
@(posedge pclk);

//write SPI_BR
@(negedge pclk)
paddr_i=3'b010;
penable_i=1'b0;
pwdata_i=8'b00100111;

@(negedge pclk)
penable_i=1'b1;

repeat(2)
@(posedge pclk);

//write SPI_DR
@(negedge pclk)
paddr_i=3'b011;
penable_i=1'b0;
pwdata_i=8'b11001111;

@(negedge pclk)
penable_i=1'b1;

repeat(2)
@(posedge pclk);

@(negedge pclk)
psel_i=1'b0;
penable_i=1'b0;
pwrite_i=1'b0;
end
endtask

task read;
begin
@(negedge pclk)
paddr_i=3'b011;
pwrite_i=1'b0;
psel_i=1'b1;
penable_i=1'b0;

@(negedge pclk)
penable_i=1'b1;

repeat(2)
@(posedge pclk);

@(negedge pclk)
psel_i=1'b0;
penable_i=1'b0;
end
endtask

initial
begin
pclk=1'b0;
initialize();
reset();

#10;
write();

#20;
ss_i=1'b0;
miso_data_i=8'b11111111;
recive_data_i=1'b0;

#20;
read();

#20;
ss_i=1'b1;

#50;
$finish;
end

endmodule
