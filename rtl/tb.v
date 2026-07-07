`timescale 1ns / 1ps

module tb_top;

    reg clk;
    reg rst;
    reg start;
    reg [7:0] data_in;
    
    wire [7:0] data_out;
    wire valid;
    wire recovered_clk;

    top u_top (
        .clk(clk),
        .rst(rst),
        .start(start),
        .data_in(data_in),
        .data_out(data_out),
        .valid(valid),
        .recovered_clk(recovered_clk)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        start = 0;
        data_in = 0;
        
        #100;
        rst = 0;
        #500;
        
        data_in = 8'b01011100; 
        start = 1;
        
        #1500; 
        start = 0;
        
        @(posedge valid);
        
        #5000;
        $finish;
    end

endmodule