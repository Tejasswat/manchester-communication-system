module slave (
    input clk,
    input rst,
    input manchester_rx,
    output reg [7:0] data_out,
    output reg valid,
    output wire recovered_clk 
);

    parameter DIVISOR = 100;
    localparam BIT_PERIOD = 2 * DIVISOR;
    
    reg rx_sync1, rx_sync2;
    
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_sync1 <= 1'b0;
            rx_sync2 <= 1'b0;
        end else begin
            rx_sync1 <= manchester_rx;
            rx_sync2 <= rx_sync1;
        end
    end
    
    wire rx_edge = rx_sync1 ^ rx_sync2;

    localparam IDLE = 1'b0;
    localparam RECV = 1'b1;
    
    reg state;
    reg [$clog2(BIT_PERIOD)-1:0] count;
    reg [3:0] bit_cnt;
    
    reg p1_val;
    reg p2_val;
    reg [7:0] shift_reg;

    assign recovered_clk = (state == RECV) && (count < (BIT_PERIOD / 2));

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= IDLE;
            count     <= 0;
            bit_cnt   <= 0;
            data_out  <= 0;
            valid     <= 0;
            shift_reg <= 0;
            p1_val    <= 0;
            p2_val    <= 0;
        end else begin
            valid <= 1'b0;
            
            case (state)
                IDLE: begin
                    count   <= 0;
                    bit_cnt <= 0;
                    if (rx_edge) begin
                        state <= RECV;
                    end
                end
                
                RECV: begin
                    count <= count + 1;
                    
                    if (count == (BIT_PERIOD / 4) - 1) begin
                        p1_val <= rx_sync2;
                    end
                    
                    if (rx_edge && (count > (BIT_PERIOD / 4)) && (count < (3 * BIT_PERIOD / 4))) begin
                        count <= BIT_PERIOD / 2;
                    end

                    if (count == (3 * BIT_PERIOD / 4) - 1) begin
                        p2_val <= rx_sync2;
                    end
                    
                    if (count == BIT_PERIOD - 1) begin
                        count <= 0;
                        
                        if (bit_cnt == 4'd8) begin
                            if (p1_val == 1'b0 && p2_val == 1'b1)
                                data_out <= {shift_reg[6:0], 1'b1};
                            else
                                data_out <= {shift_reg[6:0], 1'b0};
                                
                            valid <= 1'b1;
                            state <= IDLE;
                        end else begin
                            if (p1_val == 1'b0 && p2_val == 1'b1)
                                shift_reg <= {shift_reg[6:0], 1'b1};
                            else
                                shift_reg <= {shift_reg[6:0], 1'b0};
                                
                            bit_cnt <= bit_cnt + 1;
                        end
                    end
                end
            endcase
        end
    end

endmodule