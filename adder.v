module adder
    #(
        parameter WIDTH = 16)
    (
        input [WIDTH-1:0] a,
        input [WIDTH-1:0] b,
        output c_out,
        output [WIDTH-1:0] sum);

   assign {c_out, sum} = a + b;
endmodule
