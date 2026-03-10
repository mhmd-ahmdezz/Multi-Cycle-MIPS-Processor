//Non Architectural Registers which store the intermediate values
module NA_register
#(
    parameter N = 2 , // Number of Inputs
    parameter DATA_WIDTH = 32 
)
(
    input  logic clk , arst , en ,             
    input  logic[N-1:0][DATA_WIDTH-1:0] in , 
    output logic[N-1:0][DATA_WIDTH-1:0] out  
);

always_ff @(posedge clk , posedge arst) begin
    if(arst) 
        out <= 'd0 ;
    else if(en)
        out <= in  ;
    else
        out <= out ;  
end

endmodule