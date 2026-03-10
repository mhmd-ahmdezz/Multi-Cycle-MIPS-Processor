`timescale 1ns/1ps 
module top_tb();
//declare the constants and logic
parameter DATA_WIDTH  = 32 ;
parameter ADDR_WIDTH  = 32 ;
parameter OP_FIELD    = 6  ;
parameter FUNCT_FIELD = 6  ;
logic clk = 1'b0 , arst ;
//Initialize the memory with the instruction:
// Instructions
initial begin
    $readmemh("tb/Golden_Model/instr_bytes.mem",DUT.mem.mem);
end
//Instantiate the module under test
top DUT(.*);
//Generate the clock :
localparam T = 10 ;
always #(T/2) clk = ~ clk ;
//Create the stimulus using initial block
initial begin
    arst = 1'b1 ;
    repeat(3) @(negedge clk);
    arst = 1'b0 ;
    repeat(200) @(negedge clk);
    #2 $stop;
end
endmodule