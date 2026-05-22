module tb_srl64;

    reg  [63:0] a;
    reg  [5:0]  shamt;
    wire [63:0] out;

    srl64 uut(
        .a(a),
        .shamt(shamt),
        .out(out)
    );

    initial begin
        a=64'h8000000000000000; shamt=6'd1; #10;
        a=64'h8000000000000000; shamt=6'd4; #10;
        a=64'hFFFFFFFF00000000; shamt=6'd8; #10;
        a=64'hFFFFFFFFFFFFFFFF; shamt=6'd32; #10;
        $finish;
    end

endmodule
