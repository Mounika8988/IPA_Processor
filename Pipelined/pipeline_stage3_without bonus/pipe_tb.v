`timescale 1ns/1ps
`include "pipelined_processor.v"

module pipe_tb;

reg clk;
reg reset;

pipelined_processor DUT(
.clk(clk),
.reset(reset)
);

integer cycles;
integer fd;
integer i;

initial begin
clk=0;
forever #5 clk=~clk;
end

initial begin

$dumpfile("pipe_tb.vcd");
$dumpvars(0,pipe_tb);

reset=1;
cycles=0;
#20;
reset=0;

while(DUT.IF_instr!==32'h00000000&&cycles<2000)begin
@(posedge clk);
cycles=cycles+1;
end

DUT.RF.dump_registers();
DUT.DMEM.dump_memory();

fd=$fopen("register_file.txt","w");
if(fd==0)begin
$display("ERROR: Cannot open register_file.txt");
$finish;
end

for(i=0;i<32;i=i+1)
$fdisplay(fd,"%016h",DUT.RF.regs[i]);

$fdisplay(fd,"%0d",cycles);
$fclose(fd);

$display("Simulation complete: %0d cycles",cycles);
$display("Registers dumped to register_file.txt");

$finish;

end

endmodule