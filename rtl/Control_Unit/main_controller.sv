module main_controller
#(
    parameter OP_FIELD = 6,
    parameter FUNCT_FIELD = 6,
    //Opcodes : 
    parameter [OP_FIELD-1:0] R_TYPE = 6'b000000 ,
    parameter [OP_FIELD-1:0] LW     = 6'b100011 ,
    parameter [OP_FIELD-1:0] SW     = 6'b101011 ,
    parameter [OP_FIELD-1:0] BEQ    = 6'b000100 ,
    parameter [OP_FIELD-1:0] ADDI   = 6'b001000 ,
    parameter [OP_FIELD-1:0] J      = 6'b000010 ,
    parameter [OP_FIELD-1:0] JAL    = 6'b000011 ,
    parameter [FUNCT_FIELD-1:0] JR  = 6'b001000 
)
(
    input logic clk , arst ,            
    input logic [OP_FIELD-1:0] Opcode ,
    input logic [OP_FIELD-1:0] Funct ,
    //Selectors
    output logic IorD,
    output logic [1:0] PCSrc, RegDst, MemtoReg ,          
    output logic [1:0]ALUSrcB,              
    output logic ALUSrcA,                 
    //Enables 
    output logic IRWrite,MemWrite,PCWrite,
    output logic Branch,RegWrite,         
    output logic [1:0]ALUOp                
);

//States
typedef enum logic[3:0] {
    FETCH, DECODE, MemAdr, MemRead, MemWriteback,
    MEMWRITE, EXECUTE, ALUWriteback, BRANCH, AddiWriteback,
    Jump, JUMPREGISTER ,JumpAndLink
} state_t ;

state_t current_state, next_state;

//Sequential Logic
always_ff @(posedge clk , posedge arst) begin
    if(arst)
        current_state <= FETCH ;
    else 
        current_state <= next_state ;
end

//Combinational Logic
always_comb begin
    //Default Values :
    next_state = FETCH ;
    //Selectors : 
    MemtoReg = 2'b00;
    RegDst = 2'b00 ;
    IorD = 1'b0 ;
    PCSrc = 2'b00 ;
    ALUSrcA = 1'b0 ;
    ALUSrcB = 2'b00 ;
    //Enables : 
    IRWrite = 1'b0 ;
    MemWrite = 1'b0 ;
    PCWrite = 1'b0 ;
    Branch = 1'b0 ;
    RegWrite = 1'b0 ;           
    case(current_state) 
        FETCH : begin
            next_state = DECODE ;
            //Selectors
            IorD  = 1'b0 ;
            PCSrc = 2'b00 ;
            ALUSrcB = 2'b01;
            ALUSrcA = 1'b0 ;
            ALUOp = 2'b00 ;
            //Enables 
            IRWrite = 1'b1 ;
            PCWrite = 1'b1 ;
        end
        DECODE : begin
            ALUSrcA = 1'b0  ;
            ALUSrcB = 2'b11 ;
            ALUOp = 2'b00 ;
            if(Opcode == LW || Opcode == SW || Opcode == ADDI )
                next_state = MemAdr ;
            else if(Opcode == JAL) 
                next_state = JumpAndLink;
            else if(Opcode == R_TYPE && Funct == JR)
                next_state = JUMPREGISTER ;
            else if(Opcode == R_TYPE) 
                next_state = EXECUTE ;
            else if(Opcode == BEQ)
                next_state = BRANCH ;
            else if(Opcode == J)
                next_state = Jump ;
            else 
                next_state = DECODE ;
        end
        MemAdr : begin
            ALUSrcA = 1'b1 ;
            ALUSrcB = 2'b10 ;
            ALUOp = 2'b00 ;
            if(Opcode == ADDI)
                next_state = AddiWriteback ;
            else if(Opcode == SW)
                next_state = MEMWRITE ; 
            else if(Opcode == LW)
                next_state = MemRead ;
            else 
                next_state = MemAdr ;
        end
        MemRead : begin
            IorD = 1'b1 ;
            next_state = MemWriteback ;
        end
        MemWriteback : begin
            MemtoReg = 2'b01 ;
            RegDst = 2'b00 ;
            RegWrite = 1'b1 ;
            next_state = FETCH ;
        end
        MEMWRITE : begin
            IorD = 1'b1 ;
            MemWrite = 1'b1 ;
            next_state = FETCH ;
        end
        EXECUTE : begin
            ALUSrcA = 1'b1 ;
            ALUSrcB = 2'b00 ;
            ALUOp = 2'b10 ;
            next_state = ALUWriteback ;
        end
        ALUWriteback : begin
            MemtoReg = 2'b00 ;
            RegWrite = 1'b1 ;
            RegDst = 2'b01 ;
            next_state = FETCH ;
        end
        BRANCH : begin
            ALUSrcA = 1'b1 ;
            ALUSrcB = 2'b00 ;
            ALUOp = 2'b01 ;
            PCSrc = 2'b01 ;
            Branch = 1'b1 ;
            next_state = FETCH ;
        end
        AddiWriteback : begin
            MemtoReg = 2'b00 ;
            RegDst = 2'b00 ;
            RegWrite = 1'b1 ; 
            next_state = FETCH ;
        end
        Jump : begin
            PCSrc = 2'b10 ;
            PCWrite = 1'b1 ;
            next_state = FETCH ;
        end
        JumpAndLink : begin 
            RegDst = 2'b10 ;
            MemtoReg = 2'b10 ;
            RegWrite = 1'b1 ;
            next_state = Jump ;
        end
        JUMPREGISTER : begin
            PCSrc = 2'b11 ;
            PCWrite = 1'b1 ;
            next_state = FETCH ;
        end
        default : next_state = FETCH ;
    endcase
end

endmodule