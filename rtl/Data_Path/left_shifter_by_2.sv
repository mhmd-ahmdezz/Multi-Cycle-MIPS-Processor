`timescale 1ns/1ps 
module left_shifter_by_2
#(
    parameter IN_WIDTH  = 32,
    parameter OUT_WIDTH = 32
)
(
    input  logic [IN_WIDTH-1:0] in , 
    output logic [OUT_WIDTH-1:0] out  
);

assign out = (in<<2) ;

endmodule