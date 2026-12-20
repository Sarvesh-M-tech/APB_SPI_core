
module shift_register_tb();
reg pclk=1'b0;
reg preset_n;
reg ss_i;
reg send_data_i;
reg lsbfe_i;
reg cpol_i;
reg cpha_i;
reg miso_recive_sclk_i;
reg miso_recive_sclk0_i;
reg miso_send_sclk_i;
reg miso_send_sclk0_i;
reg [7:0]data_mosi_i;
reg miso_i;
reg recive_data_i;
wire mosi_o;
wire [7:0]data_miso_o;

reg sclk;
reg[11:0]count;
wire pre_sclk;
integer i;
reg[2:0]sppr=1;
reg[2:0]spr=1;
reg[1:0]spi_mode;
reg spiswai;
reg[11:0]baudratedivisor;

shift_register dut(pclk,preset_n,ss_i,send_data_i,lsbfe_i,cpol_i,cpha_i,miso_recive_sclk_i,miso_recive_sclk0_i,miso_send_sclk_i,miso_send_sclk0_i,data_mosi_i,miso_i,recive_data_i,mosi_o,data_miso_o);

always #10 pclk=~pclk;

assign pre_sclk=cpol_i?1'b1:1'b0;

always @(*)
begin
baudratedivisor=((sppr+1)*(2**(spr+1)));
end

always @(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
count<=12'b0;
sclk<=pre_sclk;
end
else if(((!ss_i)&&(spi_mode==2'b00))||((spi_mode==2'b01)&&(!spiswai)))
begin
if(count==(baudratedivisor/2-1'b1))
begin
count<=12'b0;
sclk<=~sclk;
end
else
count<=count+1'b1;
end
else
begin
sclk<=pre_sclk;
count<=12'b0;
end
end

//recive
always@(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
miso_recive_sclk_i<=1'b0;
miso_recive_sclk0_i<=1'b0;
end
else
begin
miso_recive_sclk_i<=1'b0;
miso_recive_sclk0_i<=1'b0;
if((!cpha_i&&cpol_i)||(cpha_i&&!cpol_i))
begin
if(count==(baudratedivisor/2-1'b1))
miso_recive_sclk0_i<=1'b1;
end
else
begin
if(count==(baudratedivisor/2-1'b1))
miso_recive_sclk_i<=1'b1;
end
end
end

//send
always@(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
miso_send_sclk_i<=1'b0;
miso_send_sclk0_i<=1'b0;
end
else
begin
miso_send_sclk_i<=1'b0;
miso_send_sclk0_i<=1'b0;
if((!cpha_i&&cpol_i)||(cpha_i&&!cpol_i))
begin
if(count==(baudratedivisor/2-2))
miso_send_sclk0_i<=1'b1;
end
else
begin
if(count==(baudratedivisor/2-2))
miso_send_sclk_i<=1'b1;
end
end
end

task reset();
begin
#1;
preset_n=1'b0;
#40;
preset_n=1'b1;
end
endtask

task initialize();
begin
preset_n=1'b1;
ss_i=1'b1;
lsbfe_i=1'b1;
cpol_i=1'b0;
cpha_i=1'b0;
miso_i=1'b0;
send_data_i=1'b0;
recive_data_i=1'b0;
data_mosi_i=8'b0;
spi_mode=2'b00;
spiswai=1'b0;
miso_recive_sclk_i=1'b0;
miso_recive_sclk0_i=1'b0;
miso_send_sclk_i=1'b0;
miso_send_sclk0_i=1'b0;
end
endtask

task sample_posedge();
begin
preset_n=1'b1;
ss_i=1'b0;
lsbfe_i=1'b1;
cpol_i=1'b0;
cpha_i=1'b0;

@(negedge pclk);
send_data_i=1'b1;
data_mosi_i=8'b11000011;

@(negedge pclk);
send_data_i=1'b0;

miso_send_not_cphase();

@(negedge pclk);
recive_data_i=1'b1;

repeat(2)
@(posedge pclk);

@(negedge pclk);
ss_i=1'b1;
recive_data_i=1'b0;
end
endtask

task sample_negedge();
begin
preset_n=1'b1;
ss_i=1'b0;
lsbfe_i=1'b0;
cpol_i=1'b0;
cpha_i=1'b1;

@(negedge pclk);
send_data_i=1'b1;
data_mosi_i=8'b10101100;

@(negedge pclk);
send_data_i=1'b0;

miso_send_not_cphase();

@(negedge pclk);
recive_data_i=1'b1;

repeat(2)
@(posedge pclk);

@(negedge pclk);
ss_i=1'b1;
recive_data_i=1'b0;
end
endtask

task miso_send_not_cphase;
begin
for(i=0;i<40;i=i+1)
begin
@(negedge pclk);
miso_i=i%2;
end
end
endtask

task baud_gen(input [2:0]i,j,input m,n);
begin
spi_mode=2'b00;
sppr=i;
spr=j;
cpol_i=m;
cpha_i=n;
ss_i=1'b0;
spiswai=1'b0;
end
endtask

initial
begin
initialize();
#10;
reset();

baud_gen(3'd0,3'd2,1'b0,1'b0);
sample_posedge();

baud_gen(3'd0,3'd2,1'b0,1'b1);
sample_negedge();

#200 $finish;
end
endmodule
