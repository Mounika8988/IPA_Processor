module data_mem(
  input clk,
  input reset,
  input [9:0]  address,      // 10-bit for 1024 bytes
  input [63:0] write_data,
  input MemRead,
  input MemWrite,
  output [63:0] read_data
);

  reg [7:0] mem [0:1023];
  integer i;

  always @(posedge clk or posedge reset) begin
    if (reset) begin
      for (i = 0; i < 1024; i = i + 1)
        mem[i] <= 8'b0;
    end else begin
      // Write (big-endian): mem[addr] is MSB
      if (MemWrite) begin
        mem[address]     <= write_data[63:56];
        mem[address+1]   <= write_data[55:48];
        mem[address+2]   <= write_data[47:40];
        mem[address+3]   <= write_data[39:32];
        mem[address+4]   <= write_data[31:24];
        mem[address+5]   <= write_data[23:16];
        mem[address+6]   <= write_data[15:8];
        mem[address+7]   <= write_data[7:0];
      end
    end
  end
task dump_memory;
    integer fd_m, j;
    begin
        fd_m = $fopen("data_mem.txt", "w");
        for (j = 0; j < 1024; j = j + 8) begin
            $fdisplay(fd_m, "%016h", {mem[j], mem[j+1], mem[j+2], mem[j+3],
                                      mem[j+4], mem[j+5], mem[j+6], mem[j+7]});
        end
        $fclose(fd_m);
    end
endtask
 
  assign read_data = (MemRead) ? {mem[address],
                                mem[address+1],
                                mem[address+2],
                                mem[address+3],
                                mem[address+4],
                                mem[address+5],
                                mem[address+6],
                                mem[address+7]}
                             : 64'b0;

endmodule
