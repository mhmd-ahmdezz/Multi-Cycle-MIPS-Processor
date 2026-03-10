`timescale 1ns/1ps 
module register_file
#(
    parameter DATA_WIDTH = 32 ,
    parameter ADDR_WIDTH = 5  ,
    parameter SP         = 29 , //Stack Pointer
    parameter GP         = 28  //Global Pointer
)
(
    input logic clk , arst ,
    //Read Port 
    input  logic [ADDR_WIDTH-1:0] A1  , A2  ,
    output logic [DATA_WIDTH-1:0] RD1 , RD2 ,
    //Write Port
    input  logic WE3 ,  
    input  logic [ADDR_WIDTH-1:0] A3  ,
    input  logic [DATA_WIDTH-1:0] WD3 
);

logic [DATA_WIDTH-1:0] [2**(ADDR_WIDTH)-1:0]reg_file  ;
// logic [DATA_WIDTH-1:0] reg_file [0:2**(ADDR_WIDTH)-1] ;

always_ff @(posedge clk , posedge arst) begin
    if(arst) begin
        reg_file <= 'd0 ;
        reg_file[SP] <= 'h7fffeffc ;
        reg_file[GP] <= 'h10008000 ;
    end
    else if(WE3 & !(A3 == 'd0))
        reg_file[A3] <= WD3 ;
    else 
        reg_file[A3] <= reg_file[A3] ; 
end

//Read Port
assign RD1 = reg_file[A1] ;
assign RD2 = reg_file[A2] ;

endmodule