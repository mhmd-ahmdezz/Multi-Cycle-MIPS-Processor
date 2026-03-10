`timescale 1ns/1ps
module top
#(
    parameter DATA_WIDTH  = 32 ,
    parameter ADDR_WIDTH  = 32 ,
    parameter OP_FIELD    = 6  ,
    parameter FUNCT_FIELD = 6   
)
(
    input logic clk , arst // Clock signal and Active High Asynchronous Reset
);

//Internal Signals : 
logic PCEn,IorD,MemWrite,IRWrite;
logic RegWrite;
logic ALUSrcA,Zero;
logic [2:0]ALUControl;
logic [1:0]ALUSrcB,PCSrc,RegDst,MemtoReg;
logic [OP_FIELD-1:0]Opcode;
logic [OP_FIELD-1:0]Funct;

logic [DATA_WIDTH-1:0] RD ,WD ;
logic [ADDR_WIDTH-1:0] Adr ;

//Data Path : contains ALUs, Muxs, Register File, non-architectural registers
data_path #(.DATA_WIDTH(DATA_WIDTH),.ADDR_WIDTH(ADDR_WIDTH),
            .OP_FIELD(OP_FIELD),.FUNCT_FIELD(FUNCT_FIELD)) data_path(
                .clk(clk),
                .arst(arst),
                .PCEn(PCEn),
                .IorD(IorD),
                .IRWrite(IRWrite),
                .RegDst(RegDst),
                .MemtoReg(MemtoReg),
                .RegWrite(RegWrite),
                .ALUSrcA(ALUSrcA),
                .ALUSrcB(ALUSrcB),
                .PCSrc(PCSrc),
                .ALUControl(ALUControl),
                .RD(RD),
                .Adr(Adr),
                .WD(WD),
                .Opcode(Opcode),
                .Funct(Funct),
                .Zero(Zero)
    );

//Control Unit: Contains the selector and enable signals
// Recieves the instruction from data path and tells the data path 
// How to execute that instruction
control_unit #(.OP_FIELD(OP_FIELD),.FUNCT_FIELD(FUNCT_FIELD)) control_unit(
    .clk(clk),
    .arst(arst),
    .Opcode(Opcode),
    .Funct(Funct),
    .Zero(Zero),
    .MemtoReg(MemtoReg),
    .RegDst(RegDst),
    .IorD(IorD),
    .ALUSrcA(ALUSrcA),
    .ALUSrcB(ALUSrcB),
    .PCEn(PCEn),
    .PCSrc(PCSrc),
    .IRWrite(IRWrite),
    .MemWrite(MemWrite),
    .RegWrite(RegWrite),
    .ALUControl(ALUControl)
);

//Memory : Combined memory contains Data and Instructions
memory #(.DATA_WIDTH(DATA_WIDTH),.ADDR_WIDTH(ADDR_WIDTH)) mem(
    .clk(clk),
    .A(Adr),
    .WE(MemWrite),
    .RD(RD),
    .WD(WD)
);

endmodule