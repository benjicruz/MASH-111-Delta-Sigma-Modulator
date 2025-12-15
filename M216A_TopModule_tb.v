`timescale 1ns/1ps

module M216A_TopModule_tb ();

    // Inputs
    reg         clk;
    reg         rst;
    reg [15:0]  in_f;
    reg [3:0]   in_i;

    // Outputs
    wire [3:0]  out;

    M216A_TopModule dsm (
        .in_i       (in_i),
        .in_f       (in_f),
        .clk        (clk),
        .rst        (rst),
        .out        (out)
    );

    always #1 clk = ~clk;

    initial begin
        clk = 1'b1;
        rst = 1'b1;
        in_i = 4'd8;
        in_f = 16'd32000;
        // reset to initialize everything 
        #2 rst = 1'b0;
        #10 rst = 1'b1;
    end

    integer sum;
    integer count;
    real average;

    initial begin
        sum = 0;
        count = 0;
    end

    always @(posedge clk) begin
        if(!rst) begin
            sum <= 0;
            count <= 0;
        end else begin
            sum <= sum + out;
            count <= count + 1;
        end
    end

    parameter CYCLES = 10000000;
    parameter DSM_CYCLES = CYCLES/2;
    initial begin
        #CYCLES;
        if (count > 0) begin
            average = (sum / 1.0) / count;
            $display("Average output over %0d cycles = %0f", DSM_CYCLES, average);
        end else begin
            $display("No changes whatsoever");
        end
        $stop;
    end

    //----------------------------------------------------------------
    //     VCD Dump
    //----------------------------------------------------------------
    initial begin
        $sdf_annotate("M216A_TopModule.sdf", dsm);
        $dumpfile("M216A_TopModule.vcd");
        $dumpvars;
    end

endmodule
