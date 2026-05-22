module tb_sll64;

    reg  [63:0] a;
    reg  [5:0]  shamt;
    wire [63:0] out;

    sll64 uut(
        .a(a),
        .shamt(shamt),
        .out(out)
    );

    initial begin
        a=64'd1; shamt=6'd1; #10;
        a=64'd1; shamt=6'd4; #10;
        a=64'h00000000FFFFFFFF; shamt=6'd8; #10;
        a=64'h1; shamt=6'd32; #10;
        $finish;
    end

endmodule
