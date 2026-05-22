module forwarding_unit(
input[4:0] ID_EX_RS1,
input[4:0] ID_EX_RS2,
input[4:0] EX_MEM_RD,
input EX_MEM_RegWrite,
input[4:0] MEM_WB_RD,
input MEM_WB_RegWrite,
output reg[1:0] ForwardA,
output reg[1:0] ForwardB
);

always@(*)begin

if(EX_MEM_RegWrite&&(EX_MEM_RD!=5'd0)&&(EX_MEM_RD==ID_EX_RS1))
ForwardA=2'b10;

else if(MEM_WB_RegWrite&&(MEM_WB_RD!=5'd0)&&(MEM_WB_RD==ID_EX_RS1))
ForwardA=2'b01;

else
ForwardA=2'b00;

if(EX_MEM_RegWrite&&(EX_MEM_RD!=5'd0)&&(EX_MEM_RD==ID_EX_RS2))
ForwardB=2'b10;

else if(MEM_WB_RegWrite&&(MEM_WB_RD!=5'd0)&&(MEM_WB_RD==ID_EX_RS2))
ForwardB=2'b01;

else
ForwardB=2'b00;

end

endmodule