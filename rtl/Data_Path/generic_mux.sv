module generic_mux
#(
    parameter N = 4 , // Number of Inputs
    parameter DATA_WIDTH = 32
)
(
    input  logic[N-1:0][DATA_WIDTH-1:0]in,
    input  logic[$clog2(N)-1:0]sel ,                
    output logic[DATA_WIDTH-1:0] out       
);

assign out = in[sel];

endmodule