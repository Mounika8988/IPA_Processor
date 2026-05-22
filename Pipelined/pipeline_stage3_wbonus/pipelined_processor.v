`include "alu.v"
`include "alu_control.v"
`include "control_unit.v"
`include "data_mem.v"
`include "imm_gen.v"
`include "instruction_mem.v"
`include "pc.v"
`include "register_file.v"
`include "forwarding_unit.v"
`include "hazard_detection.v"

module pipelined_processor(
input clk,
input reset
);

wire[63:0]pc_out;
wire[63:0]pc_plus4;
wire[63:0]pc_next;
wire PCWrite;

pc PC0(
.clk(clk),.reset(reset),
.pc_in(pc_next),.pc_out(pc_out)
);

op_add ADD_PC4(
.a(pc_out),.b(64'd4),
.y(pc_plus4),.carry(),.overflow()
);

wire[31:0]IF_instr;

instruction_mem IMEM(
.addr(pc_out),
.instr(IF_instr)
);

reg[63:0]IF_ID_PC;
reg[63:0]IF_ID_PC4;
reg[31:0]IF_ID_Instr;

wire IF_ID_Write;
wire IF_ID_Flush;

always@(posedge clk or posedge reset)begin
if(reset||IF_ID_Flush)begin
IF_ID_PC<=64'b0;
IF_ID_PC4<=64'b0;
IF_ID_Instr<=32'b0;
end
else if(IF_ID_Write&&!branch_dep_stall)begin
IF_ID_PC<=pc_out;
IF_ID_PC4<=pc_plus4;
IF_ID_Instr<=IF_instr;
end
end

wire[6:0]ID_opcode=IF_ID_Instr[6:0];
wire[4:0]ID_rd=IF_ID_Instr[11:7];
wire[2:0]ID_funct3=IF_ID_Instr[14:12];
wire[4:0]ID_rs1=IF_ID_Instr[19:15];
wire[4:0]ID_rs2=IF_ID_Instr[24:20];
wire ID_funct7_5=IF_ID_Instr[30];

wire ID_Branch,ID_MemRead,ID_MemtoReg,ID_MemWrite,ID_ALUSrc,ID_RegWrite;
wire[1:0]ID_ALUOp;

control_unit CU(
.opcode(ID_opcode),
.Branch(ID_Branch),
.MemRead(ID_MemRead),
.MemtoReg(ID_MemtoReg),
.ALUOp(ID_ALUOp),
.MemWrite(ID_MemWrite),
.ALUSrc(ID_ALUSrc),
.RegWrite(ID_RegWrite)
);

wire[63:0]ID_imm;

imm_gen IG(
.instr(IF_ID_Instr),
.imm_out(ID_imm)
);

wire[4:0]WB_rd;
wire[63:0]WB_data;
wire WB_RegWrite;

wire[63:0]ID_RD1,ID_RD2;

register_file RF(
.clk(clk),
.reset(reset),
.read_reg1(ID_rs1),
.read_reg2(ID_rs2),
.write_reg(WB_rd),
.write_data(WB_data),
.reg_write(WB_RegWrite),
.read_data1(ID_RD1),
.read_data2(ID_RD2)
);

wire stall;

wire[63:0]branch_op1=
(EX_MEM_RegWrite&&(EX_MEM_RD!=5'd0)&&(EX_MEM_RD==ID_rs1))?EX_MEM_ALU_result:
(MEM_WB_RegWrite&&(MEM_WB_RD!=5'd0)&&(MEM_WB_RD==ID_rs1))?WB_data:
ID_RD1;

wire[63:0]branch_op2=
(EX_MEM_RegWrite&&(EX_MEM_RD!=5'd0)&&(EX_MEM_RD==ID_rs2))?EX_MEM_ALU_result:
(MEM_WB_RegWrite&&(MEM_WB_RD!=5'd0)&&(MEM_WB_RD==ID_rs2))?WB_data:
ID_RD2;

wire branch_equal=(branch_op1==branch_op2);
wire branch_notequal=(branch_op1!=branch_op2);

wire branch_taken=ID_Branch&&(
(ID_funct3==3'b000&&branch_equal)||
(ID_funct3==3'b001&&branch_notequal)
);

wire[63:0]ID_branch_target;

op_add ADD_BR_ID(
.a(IF_ID_PC),.b(ID_imm),
.y(ID_branch_target),.carry(),.overflow()
);

wire branch_dep_stall=ID_Branch&&ID_EX_RegWrite&&(ID_EX_RD!=5'd0)&&((ID_EX_RD==ID_rs1)||(ID_EX_RD==ID_rs2));

hazard_detection_unit HDU(
.ID_EX_MemRead(ID_EX_MemRead),
.ID_EX_RD(ID_EX_RD),
.IF_ID_RS1(ID_rs1),
.IF_ID_RS2(ID_rs2),
.PCWrite(PCWrite),
.IF_ID_Write(IF_ID_Write),
.stall(stall)
);

wire total_stall=stall||branch_dep_stall;

reg ID_EX_Branch,ID_EX_MemRead,ID_EX_MemtoReg;
reg ID_EX_MemWrite,ID_EX_ALUSrc,ID_EX_RegWrite;
reg[1:0]ID_EX_ALUOp;
reg[63:0]ID_EX_PC;
reg[63:0]ID_EX_RD1,ID_EX_RD2;
reg[63:0]ID_EX_Imm;
reg[4:0]ID_EX_RS1,ID_EX_RS2,ID_EX_RD;
reg ID_EX_funct7_5;
reg[2:0]ID_EX_funct3;

wire ID_EX_Flush;

always@(posedge clk or posedge reset)begin
if(reset||ID_EX_Flush||total_stall)begin
ID_EX_Branch<=1'b0;
ID_EX_MemRead<=1'b0;
ID_EX_MemtoReg<=1'b0;
ID_EX_MemWrite<=1'b0;
ID_EX_ALUSrc<=1'b0;
ID_EX_RegWrite<=1'b0;
ID_EX_ALUOp<=2'b00;
ID_EX_PC<=64'b0;
ID_EX_RD1<=64'b0;
ID_EX_RD2<=64'b0;
ID_EX_Imm<=64'b0;
ID_EX_RS1<=5'b0;
ID_EX_RS2<=5'b0;
ID_EX_RD<=5'b0;
ID_EX_funct7_5<=1'b0;
ID_EX_funct3<=3'b0;
end
else begin
ID_EX_Branch<=ID_Branch;
ID_EX_MemRead<=ID_MemRead;
ID_EX_MemtoReg<=ID_MemtoReg;
ID_EX_MemWrite<=ID_MemWrite;
ID_EX_ALUSrc<=ID_ALUSrc;
ID_EX_RegWrite<=ID_RegWrite;
ID_EX_ALUOp<=ID_ALUOp;
ID_EX_PC<=IF_ID_PC;
ID_EX_RD1<=ID_RD1;
ID_EX_RD2<=ID_RD2;
ID_EX_Imm<=ID_imm;
ID_EX_RS1<=ID_rs1;
ID_EX_RS2<=ID_rs2;
ID_EX_RD<=ID_rd;
ID_EX_funct7_5<=ID_funct7_5;
ID_EX_funct3<=ID_funct3;
end
end

wire[1:0]ForwardA,ForwardB;

forwarding_unit FU(
.ID_EX_RS1(ID_EX_RS1),
.ID_EX_RS2(ID_EX_RS2),
.EX_MEM_RD(EX_MEM_RD),
.EX_MEM_RegWrite(EX_MEM_RegWrite),
.MEM_WB_RD(MEM_WB_RD),
.MEM_WB_RegWrite(MEM_WB_RegWrite),
.ForwardA(ForwardA),
.ForwardB(ForwardB)
);

wire[63:0]ForwardA_out=
(ForwardA==2'b10)?EX_MEM_ALU_result:
(ForwardA==2'b01)?WB_data:
ID_EX_RD1;

wire[63:0]ForwardB_out=
(ForwardB==2'b10)?EX_MEM_ALU_result:
(ForwardB==2'b01)?WB_data:
ID_EX_RD2;

wire[63:0]EX_ALU_in_b=ID_EX_ALUSrc?ID_EX_Imm:ForwardB_out;

wire[3:0]EX_ALUControl;

alu_control ALUCTRL(
.ALUOp(ID_EX_ALUOp),
.funct7_5(ID_EX_funct7_5),
.funct3(ID_EX_funct3),
.ALUControl(EX_ALUControl)
);

wire[63:0]EX_ALU_result;
wire EX_zero;

alu_64_bit ALU(
.a(ForwardA_out),
.b(EX_ALU_in_b),
.opcode(EX_ALUControl),
.result(EX_ALU_result),
.cout(),
.carry_flag(),
.overflow_flag(),
.zero_flag(EX_zero)
);

wire[63:0]EX_branch_target;

op_add ADD_BR(
.a(ID_EX_PC),.b(ID_EX_Imm),
.y(EX_branch_target),.carry(),.overflow()
);

assign pc_next=branch_taken?ID_branch_target:(!PCWrite||branch_dep_stall)?pc_out:pc_plus4;

assign IF_ID_Flush=branch_taken;
assign ID_EX_Flush=1'b0;

reg EX_MEM_Branch,EX_MEM_MemRead,EX_MEM_MemtoReg;
reg EX_MEM_MemWrite,EX_MEM_RegWrite;
reg EX_MEM_Zero;
reg[63:0]EX_MEM_ALU_result;
reg[63:0]EX_MEM_WriteData;
reg[4:0]EX_MEM_RD;
reg[63:0]EX_MEM_BranchTarget;

always@(posedge clk or posedge reset)begin
if(reset)begin
EX_MEM_Branch<=1'b0;
EX_MEM_MemRead<=1'b0;
EX_MEM_MemtoReg<=1'b0;
EX_MEM_MemWrite<=1'b0;
EX_MEM_RegWrite<=1'b0;
EX_MEM_Zero<=1'b0;
EX_MEM_ALU_result<=64'b0;
EX_MEM_WriteData<=64'b0;
EX_MEM_RD<=5'b0;
EX_MEM_BranchTarget<=64'b0;
end
else begin
EX_MEM_Branch<=ID_EX_Branch;
EX_MEM_MemRead<=ID_EX_MemRead;
EX_MEM_MemtoReg<=ID_EX_MemtoReg;
EX_MEM_MemWrite<=ID_EX_MemWrite;
EX_MEM_RegWrite<=ID_EX_RegWrite;
EX_MEM_Zero<=EX_zero;
EX_MEM_ALU_result<=EX_ALU_result;
EX_MEM_WriteData<=ForwardB_out;
EX_MEM_RD<=ID_EX_RD;
EX_MEM_BranchTarget<=EX_branch_target;
end
end

wire[63:0]MEM_read_data;

data_mem DMEM(
.clk(clk),
.reset(reset),
.address(EX_MEM_ALU_result[9:0]),
.write_data(EX_MEM_WriteData),
.MemRead(EX_MEM_MemRead),
.MemWrite(EX_MEM_MemWrite),
.read_data(MEM_read_data)
);

reg MEM_WB_MemtoReg,MEM_WB_RegWrite;
reg[63:0]MEM_WB_ReadData,MEM_WB_ALU_result;
reg[4:0]MEM_WB_RD;

always@(posedge clk or posedge reset)begin
if(reset)begin
MEM_WB_MemtoReg<=1'b0;
MEM_WB_RegWrite<=1'b0;
MEM_WB_ReadData<=64'b0;
MEM_WB_ALU_result<=64'b0;
MEM_WB_RD<=5'b0;
end
else begin
MEM_WB_MemtoReg<=EX_MEM_MemtoReg;
MEM_WB_RegWrite<=EX_MEM_RegWrite;
MEM_WB_ReadData<=MEM_read_data;
MEM_WB_ALU_result<=EX_MEM_ALU_result;
MEM_WB_RD<=EX_MEM_RD;
end
end

assign WB_data=MEM_WB_MemtoReg?MEM_WB_ReadData:MEM_WB_ALU_result;
assign WB_rd=MEM_WB_RD;
assign WB_RegWrite=MEM_WB_RegWrite;

endmodule