module dff
    #(
        parameter WIDTH = 16
    )
    (
    input                 clk,
    input                 rst,
    input [WIDTH-1:0]     d_in,
    output [WIDTH-1:0]    d_out);

    reg [WIDTH-1:0] delay_1;

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            delay_1 <= {WIDTH{1'b0}};
        end else begin
            delay_1 <= d_in;
        end
    end

    assign d_out = delay_1;

endmodule
