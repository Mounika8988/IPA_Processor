module hazard_detection_unit(
input ID_EX_MemRead,
input[4:0] ID_EX_RD,
input[4:0] IF_ID_RS1,
input[4:0] IF_ID_RS2,
output reg PCWrite,
output reg IF_ID_Write,
output reg stall
);

always@(*)begin

if(ID_EX_MemRead&&(ID_EX_RD!=5'd0)&&((ID_EX_RD==IF_ID_RS1)||(ID_EX_RD==IF_ID_RS2)))begin
PCWrite=1'b0;
IF_ID_Write=1'b0;
stall=1'b1;
end

else begin
PCWrite=1'b1;
IF_ID_Write=1'b1;
stall=1'b0;
end

end

endmodule