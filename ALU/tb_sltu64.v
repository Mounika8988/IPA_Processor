module tb_sltu64;

    reg  carry;
    wire [63:0] out;

    sltu64 uut(
        .carry(carry),
        .out(out)
    );

    initial begin
        carry=1'b0; #10;
        carry=1'b1; #10;
        $finish;
    end

endmodule
