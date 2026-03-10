//Unified Memory : Data + Instruction
module memory
#(parameter DATA_WIDTH = 32 , ADDR_WIDTH = 32)
(
    input  logic clk ,                
    input  logic[ADDR_WIDTH-1:0] A , //Address
    input  logic WE , //Write Enable  
    input  logic[DATA_WIDTH-1:0] WD , //Write Data
    output logic[DATA_WIDTH-1:0] RD   //Read Data
);

//Memory : Byte-Addressable Memory (DATA_WIDTH/4) 
logic [(DATA_WIDTH/4)-1:0] mem [255:0]; 

//Write Port 
always_ff @(posedge clk) begin
    if(WE)
        {>>{mem[A +: 4]}} <= WD ;
    else 
        mem <= mem ;
end

//Read Port : Read Data is combinationaly - Big Endian
assign RD = {>>{mem[A +: 4]}};

endmodule