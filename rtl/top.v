module top (
    input clk,
    input rst,
    input start,
    input [7:0] data_in,
    output [7:0] data_out,
    output valid,
    output recovered_clk
);

    wire manchester_line;
    wire clk_div_open;

    master u_master (
        .clk(clk),
        .rst(rst),
        .start(start),
        .data_in(data_in),
        .clk_div(clk_div_open),
        .manchester_tx(manchester_line)
    );

    slave u_slave (
        .clk(clk),
        .rst(rst),
        .manchester_rx(manchester_line),
        .data_out(data_out),
        .valid(valid),
        .recovered_clk(recovered_clk)
    );

endmodule