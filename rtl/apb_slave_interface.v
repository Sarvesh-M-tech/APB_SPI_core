
module apb_slave_interface(
input pclk,
input preset_n,
input [2:0]paddr_i,
input pwrite_i,
input psel_i,
input penable_i,
input [7:0]pwdata_i,
input ss_i,
input [7:0]miso_data_i,
input recive_data_i,
input tip_i,
//output 
output reg [7:0]prdata_o,
output mstr_o,
output cpol_o,
output cpha_o,
output lsfbe_o,
output spiswai_o,
output [2:0]sppr_o,
output [2:0]spr_o,
output spi_intterupt_request_o,
output pready_o,
output pslverr_o,
output reg send_data_o,
output reg [7:0]mosi_data_o,
output reg [1:0]spi_mode_o);

localparam idle=2'b00;
localparam setup=2'b01;
localparam enable=2'b10;
localparam spi_run=2'b00;
localparam spi_stop=2'b10;
localparam spi_wait=2'b01;
localparam cr2_mask=8'b0001_1011;
localparam br_mask=8'b0111_0111;

reg[1:0] state;
reg[1:0] next_state;
reg[1:0] next_mode;
wire spie;
wire sptie;
wire spe;
wire modf;
wire ssoe;
wire modfen;
reg sptef;
wire spif;
wire wr_enb;
wire rd_enb;

//registers
reg[7:0] spi_cr1;
reg[7:0] spi_cr2;
reg[7:0] spi_br;
reg[7:0] spi_dr;
reg[7:0] spi_sr;

always@(posedge pclk or negedge preset_n)
begin
if(!preset_n)
state<=idle;
else
state<=next_state;
end

always@(*)
begin
case(state)
idle:
begin
if(psel_i && !penable_i)
next_state<=setup;
else
next_state<=idle;
end

setup:
begin
if(psel_i && penable_i)
next_state<=enable;
else if(!psel_i)
next_state<=idle;
else
next_state<=setup;
end

enable:
begin
if(psel_i && !penable_i)
next_state<=setup;
else if(!psel_i)
next_state<=idle;
else
next_state<=enable;
end
default:next_state<=idle;
endcase
end

//pready and pslverr
assign pready_o=(state == enable)?1'b1:1'b0;
assign pslverr_o=(state == enable)?~tip_i:1'b0;
assign wr_enb=pwrite_i && psel_i && penable_i && (state==enable);
assign rd_enb=~pwrite_i && psel_i && penable_i && (state==enable);

always @(posedge pclk or negedge preset_n)
if(!preset_n)
begin
spi_cr1<=8'd4;
spi_cr2<=8'd0;
spi_dr<=8'd0;
spi_br<=8'd0;
send_data_o<=1'b0;
mosi_data_o<=8'd0;
end
else
begin
send_data_o<=1'b0;

if(wr_enb)
begin
case(paddr_i)
3'b000:spi_cr1<=pwdata_i;
3'b001:spi_cr2<=(pwdata_i & cr2_mask);
3'b010:spi_br<=(pwdata_i & br_mask);
3'b011:
begin
spi_dr<=pwdata_i;
mosi_data_o<=pwdata_i;
send_data_o<=1'b1;
end
default:begin
end
endcase
end
else if(recive_data_i && ((spi_mode_o == spi_run)||(spi_mode_o == spi_wait)))
begin
spi_dr<=miso_data_i;
end
end

always @(*)
begin
if(rd_enb)
begin
case(paddr_i)
3'b000:prdata_o<=spi_cr1;
3'b001:prdata_o<=spi_cr2;
3'b010:prdata_o<=spi_br;
3'b011:prdata_o<=spi_dr;
3'b100:prdata_o<=spi_sr;
default:prdata_o<=8'b0;
endcase
end
else
prdata_o<=8'b0;
end

assign mstr_o=spi_cr1[4];
assign cpol_o=spi_cr1[3];
assign cpha_o=spi_cr1[2];
assign ssoe=spi_cr1[1];
assign lsfbe_o=spi_cr1[0];
assign spie=spi_cr1[7];
assign spe=spi_cr1[6];
assign sptie=spi_cr1[5];

assign modfen=spi_cr2[4];
assign spiswai_o=spi_cr2[1];

assign spr_o=spi_br[6:4];
assign sppr_o=spi_br[2:0];

assign modf=((~ss_i)&&mstr_o &&modfen &&(~ssoe));

assign spi_intterupt_request_o=(!spie && !sptie)?1'b0:
                                (spie && !sptie)?(spif||modf):
                                (!spie && sptie)?sptef:
                                (spif||sptef||modf);

always @(posedge pclk or negedge preset_n)
if(!preset_n)
spi_mode_o<=spi_run;
else
spi_mode_o<=next_mode;

always @(*)
begin
next_mode=spi_run;
case(spi_mode_o)
spi_run:
begin
if(!spe)
next_mode=spi_wait;
else
next_mode=spi_run;
end

spi_wait:
begin
if(spe)
next_mode=spi_run;
else if(spiswai_o)
next_mode=spi_stop;
else
next_mode=spi_wait;
end

spi_stop:
begin
if(!spiswai_o)
next_mode=spi_wait;
else if(spe)
next_mode=spi_run;
else
next_mode=spi_stop;
end
default:next_mode=spi_run;
endcase
end

//status register
always@(*)
begin
if(!preset_n)
begin
spi_sr=8'b0010_0000;
sptef=1'b1;
end
else
begin
if(spi_dr ==8'b0000_0000)
sptef=1'b1;
else
sptef=1'b0;

spi_sr={spif,1'b0,sptef,modf,4'b0};
end
end

assign spif=(spi_dr !=8'b0000_0000)?1'b1:1'b0;

endmodule
