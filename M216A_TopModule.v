module M216A_TopModule (
    in_i,
    in_f,
    clk,
    rst,
    out
);
// INPUTS

    input   [3:0]   in_i;
    input   [15:0]  in_f;
    input           clk;
    input           rst;

// OUTPUTS

    output  [3:0]   out;

    wire [15:0] s1, s2, s3;
    wire [15:0] b1, b2, b3;
    wire signed c1, c2, c3;
    wire signed c1_o1, c1_o2, c2_o, c3_o;

    wire signed [1:0] stage1;
    wire signed [2:0] stage2;

    // modulation stage 1
    adder a1 (
        .a          (in_f),
        .b          (b1),
        .c_out      (c1),
        .sum        (s1)
    );

    dff s1_r (
        .clk        (clk),
        .rst        (rst),
        .d_in       (s1),
        .d_out      (b1)
    );

    // modulation stage 2

    adder a2 (
        .a          (b1),
        .b          (b2),
        .c_out      (c2),
        .sum        (s2)
    );

    dff s2_r (
        .clk        (clk),
        .rst        (rst),
        .d_in       (s2),
        .d_out      (b2)
    );

    // modulation stage 3

    adder a3 (
        .a          (b2),
        .b          (b3),
        .c_out      (c3),
        .sum        (s3)
    );

    dff s3_r (
        .clk        (clk),
        .rst        (rst),
        .d_in       (s3),
        .d_out      (b3)
    );

    // noise shaping stage 1

    dff #(.WIDTH(1)) c3_z1 (
        .clk        (clk),
        .rst        (rst),
        .d_in       (c3),
        .d_out      (c3_o)
    );

    assign stage1 = $signed({{1'b0}, {c3}}) - $signed({{1'b0}, {c3_o}});

    // noise shaping stage 2

    dff #(.WIDTH(1)) c2_z1 (
        .clk        (clk),
        .rst        (rst),
        .d_in       (c2),
        .d_out      (c2_o)
    );

    assign stage2 = $signed({{1{stage1[1]}}, {stage1}}) + $signed({{2'b0}, {c2_o}});

    // noise shaping stage 3

    wire signed [2:0] stage2_o, stage3;

    dff #(.WIDTH(3)) stage2_z1 (
        .clk        (clk),
        .rst        (rst),
        .d_in       (stage2),
        .d_out      (stage2_o)
    );

    assign stage3 = stage2 - stage2_o;

    // noise shaping stage 4

    dff #(.WIDTH(1)) c1_z1 (
        .clk        (clk),
        .rst        (rst),
        .d_in       (c1),
        .d_out      (c1_o1)
    );

    dff #(.WIDTH(1)) c1_z2 (
        .clk        (clk),
        .rst        (rst),
        .d_in       (c1_o1),
        .d_out      (c1_o2)
    );

    wire signed [3:0] out_f;

    assign out_f = $signed({{3'b0}, {c1_o2}}) + $signed({{1{stage3[2]}}, stage3});

    // noise shaping stage 5

    wire signed [3:0] in_i1, in_i2;

    dff #(.WIDTH(4)) in_i_z1 (
        .clk        (clk),
        .rst        (rst),
        .d_in       (in_i),
        .d_out      (in_i1)
    );

    dff #(.WIDTH(4)) in_i_z2 (
        .clk        (clk),
        .rst        (rst),
        .d_in       (in_i1),
        .d_out      (in_i2)
    );

    assign out = in_i2 + out_f;

endmodule
