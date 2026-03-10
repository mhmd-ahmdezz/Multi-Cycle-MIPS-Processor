module data_path
#(
    parameter DATA_WIDTH    = 32 ,
    parameter ADDR_WIDTH    = 32 ,
    parameter OP_FIELD      = 6  ,
    parameter FUNCT_FIELD   = 6  
)
(
    input  logic clk , arst ,
    input  logic PCEn, IorD, IRWrite,
    input  logic RegWrite,ALUSrcA,
    input  logic [1:0]PCSrc , RegDst, MemtoReg,
    input  logic [1:0]ALUSrcB,
    input  logic [2:0]ALUControl,
    input  logic [DATA_WIDTH-1:0] RD,
    output logic [DATA_WIDTH-1:0]Adr,WD,
    output logic [OP_FIELD-1:0] Opcode , 
    output logic [FUNCT_FIELD-1:0] Funct , 
    output logic Zero
);

//Internal Signals: 
logic[DATA_WIDTH-1:0] mux0_out , mux1_out  ;
logic[DATA_WIDTH-1:0] mux3_out , ALUResult ;
logic[4:0] mux2_out ;
logic[DATA_WIDTH-1:0] mux4_out , mux5_out ;
logic[1:0][DATA_WIDTH-1:0]Reg_File_out ;
logic[1:0][DATA_WIDTH-1:0]reg3_out ;
logic[DATA_WIDTH-1:0] left_shifter_0_out;
logic[27:0] left_shifter_1_out  ;
logic[DATA_WIDTH-1:0] sign_extender_out , reg4_out  ;
logic[DATA_WIDTH-1:0] reg0_out;
logic[DATA_WIDTH-1:0] reg1_out , instruction ; //reg2_out = instruction

//Multiplexers
generic_mux #(.N(2),.DATA_WIDTH(DATA_WIDTH)) mux_0(
    .in({reg4_out,reg0_out}),
    .sel(IorD),
    .out(mux0_out)
);
generic_mux #(.N(4),.DATA_WIDTH(DATA_WIDTH)) mux_1(
    .in({32'd0,reg0_out,reg1_out,reg4_out}),
    .sel(MemtoReg),
    .out(mux1_out)
);
generic_mux #(.N(4),.DATA_WIDTH(5)) mux_2(
    .in({5'd0,5'd31,instruction[15:11],instruction[20:16]}),
    .sel(RegDst),
    .out(mux2_out)
);
generic_mux #(.N(2),.DATA_WIDTH(DATA_WIDTH)) mux_3(
    .in({reg3_out[0],reg0_out}),
    .sel(ALUSrcA),
    .out(mux3_out)
);
generic_mux #(.N(4),.DATA_WIDTH(DATA_WIDTH)) mux_4(
    .in(
        {left_shifter_0_out,
         sign_extender_out ,
         32'd4,reg3_out[1]}),
    .sel(ALUSrcB),
    .out(mux4_out)
);
generic_mux #(.N(4),.DATA_WIDTH(DATA_WIDTH)) mux_5(
    .in({reg3_out[0],{reg0_out[31:28],left_shifter_1_out},reg4_out,ALUResult}),
    .sel(PCSrc),
    .out(mux5_out)
);

//Sign Extension and Left Shifter
sign_extender #(.DATA_WIDTH(DATA_WIDTH)) sign_extend(
    .in(instruction[15:0]),
    .out(sign_extender_out)
);

left_shifter_by_2 #(.IN_WIDTH(DATA_WIDTH),.OUT_WIDTH(DATA_WIDTH)) left_shifter_0(
    .in(sign_extender_out),
    .out(left_shifter_0_out)
);
left_shifter_by_2 #(.IN_WIDTH(26),.OUT_WIDTH(28)) left_shifter_1(
    .in(instruction[25:0]),
    .out(left_shifter_1_out)
);

alu #(.DATA_WIDTH(DATA_WIDTH)) alu(
    .A(mux3_out),
    .B(mux4_out),
    .op(ALUControl),
    .result(ALUResult),
    .zero(Zero)
);

//Non-Architectural state Registers
NA_register #(.N(1),.DATA_WIDTH(DATA_WIDTH)) reg_0(
    .clk(clk),
    .arst(arst),
    .en(PCEn),
    .in(mux5_out),
    .out(reg0_out)
);
NA_register #(.N(1),.DATA_WIDTH(DATA_WIDTH)) reg_1(
    .clk(clk),
    .arst(arst),
    .en(1'b1),
    .in(RD),
    .out(reg1_out)
);
NA_register #(.N(1),.DATA_WIDTH(DATA_WIDTH)) reg_2(
    .clk(clk),
    .arst(arst),
    .en(IRWrite),
    .in(RD),
    .out(instruction)
);
NA_register #(.N(2),.DATA_WIDTH(DATA_WIDTH)) reg_3(
    .clk(clk),
    .arst(arst),
    .en(1'b1),
    .in(Reg_File_out),
    .out(reg3_out)
);
NA_register #(.N(1),.DATA_WIDTH(DATA_WIDTH)) reg_4(
    .clk(clk),
    .arst(arst),
    .en(1'b1),
    .in(ALUResult),
    .out(reg4_out)
);

//Register File
register_file #(.DATA_WIDTH(DATA_WIDTH),.ADDR_WIDTH(5)) RegFile(
    .clk(clk),
    .arst(arst),
    .A1(instruction[25:21]),
    .A2(instruction[20:16]),
    .A3(mux2_out),
    .WE3(RegWrite),
    .WD3(mux1_out),
    .RD1(Reg_File_out[0]),
    .RD2(Reg_File_out[1])
);
//Output
assign WD       = reg3_out[1];
assign Adr      = mux0_out ;
assign Opcode   = instruction[31:26];
assign Funct    = instruction[5:0];
endmodule