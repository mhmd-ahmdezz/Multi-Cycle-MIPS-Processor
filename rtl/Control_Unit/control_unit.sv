module control_unit
#(
    parameter OP_FIELD    = 6 ,
    parameter FUNCT_FIELD = 6 
)
(
    input  logic clk , arst ,
    input  logic[OP_FIELD-1:0]Opcode,
    input  logic[FUNCT_FIELD-1:0]Funct,
    input  logic Zero ,
    //Selectors
    output logic IorD,ALUSrcA,PCEn,
    output logic [1:0]PCSrc , RegDst ,MemtoReg,
    output logic [1:0]ALUSrcB,
    //Enables 
    output logic IRWrite,MemWrite,RegWrite,
    output logic [2:0]ALUControl
);

//Internal Signals : 
logic [1:0]ALUOp;
logic Branch,PCWrite;

//Main Controller
main_controller #(.OP_FIELD(OP_FIELD),.FUNCT_FIELD(FUNCT_FIELD))main_controller(
    .clk(clk),
    .arst(arst),
    .Opcode(Opcode),
    .Funct(Funct),
    .MemtoReg(MemtoReg),
    .RegDst(RegDst),
    .IorD(IorD),
    .PCSrc(PCSrc),
    .ALUSrcA(ALUSrcA),
    .ALUSrcB(ALUSrcB),
    .IRWrite(IRWrite),
    .MemWrite(MemWrite),
    .PCWrite(PCWrite),
    .Branch(Branch),
    .RegWrite(RegWrite),
    .ALUOp(ALUOp)
);

//ALU Decoder
ALU_Decoder #(.FUNCT_FIELD(FUNCT_FIELD)) ALU_Decoder(
    .ALUOp(ALUOp),
    .Funct(Funct),
    .ALUControl(ALUControl)
);

assign PCEn = PCWrite | (Branch & Zero) ;
endmodule