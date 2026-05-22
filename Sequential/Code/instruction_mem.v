module instruction_mem(
    input  [63:0] addr,
    output [31:0] instr
);

parameter IMEM_SIZE = 4096;

reg [7:0] mem [0:IMEM_SIZE-1];

integer i, fd, r;

initial begin
    
    for (i = 0; i < IMEM_SIZE; i = i + 1)
        mem[i] = 8'h00;

 
    fd = $fopen("instructions.txt", "r");
    if (fd == 0) begin
        $display("ERROR: Cannot open instructions.txt");
        $finish;
    end

    
    i = 0;
    while (!$feof(fd) && i < IMEM_SIZE) begin
        r = $fscanf(fd, "%h\n", mem[i]);
        if (r == 1)
            i = i + 1;
    end

    $fclose(fd);
end

// Big-endian instruction fetch
assign instr = {mem[addr],
                mem[addr+1],
                mem[addr+2],
                mem[addr+3]};

endmodule