module processor(input clk,input reset);

wire [63:0] pc_out,pc_plus4,branch_target,pc_in;
pc PC0(.clk(clk),.reset(reset),.pc_in(pc_in),.pc_out(pc_out));

wire [31:0] instr;
instruction_mem IMEM(.addr(pc_out),.instr(instr));

wire [6:0] opcode=instr[6:0];
wire [4:0] rd=instr[11:7];
wire [2:0] funct3=instr[14:12];
wire [4:0] rs1=instr[19:15];
wire [4:0] rs2=instr[24:20];
wire funct7_5=instr[30];

wire Branch,MemRead,MemtoReg,MemWrite,ALUSrc,RegWrite;
wire [1:0] ALUOp;

control_unit CU(.opcode(opcode),.Branch(Branch),
.MemRead(MemRead),.MemtoReg(MemtoReg),
.ALUOp(ALUOp),.MemWrite(MemWrite),
.ALUSrc(ALUSrc),.RegWrite(RegWrite));

wire [63:0] imm;
imm_gen IG(.instr(instr),.imm_out(imm));

wire [63:0] reg_data1,reg_data2;
wire [63:0] writeback_data;

register_file RF(.clk(clk),.reset(reset),
.read_reg1(rs1),.read_reg2(rs2),
.write_reg(rd),.write_data(writeback_data),
.reg_write(RegWrite),
.read_data1(reg_data1),
.read_data2(reg_data2));

wire [3:0] alu_ctrl;

alu_control ALUCTRL(
  .ALUOp(ALUOp),
  .funct7_5(funct7_5),
  .funct3(funct3),
  .ALUControl(alu_ctrl)
);
wire [63:0] alu_in2 = (ALUSrc)?imm:reg_data2;

wire [63:0] alu_result;
wire zero;

alu_64_bit ALU(.a(reg_data1),.b(alu_in2),
.opcode(alu_ctrl),.result(alu_result),
.cout(),.carry_flag(),.overflow_flag(),
.zero_flag(zero));

wire [63:0] mem_read_data;
data_mem DMEM(.clk(clk),.reset(reset),
.address(alu_result[9:0]),
.write_data(reg_data2),
.MemRead(MemRead),
.MemWrite(MemWrite),
.read_data(mem_read_data));

assign writeback_data = (MemtoReg)?mem_read_data:alu_result;

op_add ADD_PC4(.a(pc_out),.b(64'd4),
.y(pc_plus4),.carry(),.overflow());

op_add ADD_BR(.a(pc_out),.b(imm),
.y(branch_target),.carry(),.overflow());

assign pc_in = (Branch && zero)?branch_target:pc_plus4;

endmodule