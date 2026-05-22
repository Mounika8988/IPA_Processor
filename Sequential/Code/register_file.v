module register_file(
    input clk,
    input reset,
    input [4:0] read_reg1,
    input [4:0] read_reg2,
    input [4:0] write_reg,
    input [63:0] write_data,
    input reg_write,
    output [63:0] read_data1,
    output [63:0] read_data2
);

reg [63:0] regs [0:31];
integer i;

always @(negedge clk or posedge reset) begin
    if (reset) begin
        for (i = 0; i < 32; i = i + 1)
            regs[i] <= 64'b0;
    end
    else if (reg_write && write_reg != 0) begin
        regs[write_reg] <= write_data;
    end
end
task dump_registers;
    integer fd_r, j;
    begin
        fd_r = $fopen("registers.txt", "w");
        for (j = 0; j < 32; j = j + 1)
            $fdisplay(fd_r, "%016h", regs[j]);
        $fclose(fd_r);
    end
endtask
assign read_data1 = (read_reg1 == 0) ? 64'b0 : regs[read_reg1];
assign read_data2 = (read_reg2 == 0) ? 64'b0 : regs[read_reg2];

endmodule
