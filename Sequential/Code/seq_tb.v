`timescale 1ns/1ps

`include "pc.v"
`include "instruction_mem.v"
`include "register_file.v"
`include "control_unit.v"
`include "imm_gen.v"
`include "alu_control.v"
`include "data_mem.v"
`include "alu.v"
`include "processor.v"

module seq_tb;

  reg clk;
  reg reset;

  processor DUT(.clk(clk), .reset(reset));

  integer cycles;
  integer fd;
  integer i;

  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  initial begin
    reset = 1;
    cycles = 0;
    #20;
    reset = 0;

    while (DUT.instr !== 32'h00000000 && cycles < 1000) begin
      @(posedge clk);
      cycles = cycles + 1;
    end

    DUT.RF.dump_registers();
    DUT.DMEM.dump_memory();

    fd = $fopen("register_file.txt", "w");
    for (i = 0; i < 32; i = i + 1)
      $fdisplay(fd, "%016h", DUT.RF.regs[i]);
    $fdisplay(fd, "%0d", cycles);
    $fclose(fd);

    $finish;
  end

endmodule
