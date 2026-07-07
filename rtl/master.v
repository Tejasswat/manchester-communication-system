module master (
    input clk,
    input rst,
    input start,
    input [7:0] data_in,
    output reg clk_div,
    output reg manchester_tx
);

    parameter DIVISOR = 100;
    reg [$clog2(DIVISOR)-1:0] count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count   <= 0;
            clk_div <= 0;
        end
        else begin
            if (count == (DIVISOR/2 - 1)) begin
                count   <= 0;
                clk_div <= ~clk_div;
            end
            else begin
                count <= count + 1;
            end
        end
    end
    
    localparam IDLE   = 2'b00;
    localparam PHASE1 = 2'b01;
    localparam PHASE2 = 2'b10;

    reg [1:0] state;
    reg [7:0] shift_reg;
    reg [2:0] bit_cnt;
    
    always @(posedge clk_div or posedge rst) begin
        if (rst) begin
            state         <= IDLE;
            manchester_tx <= 1'b0;
            shift_reg     <= 8'd0;
            bit_cnt       <= 3'd0;
        end 
        else begin
            case (state)
                IDLE: begin
                    manchester_tx <= 1'b0;
                    
                    if (start) begin
                        shift_reg <= data_in;
                        bit_cnt   <= 3'd0;
                        state     <= PHASE1;
                    end
                end

                PHASE1: begin
                    manchester_tx <= ~shift_reg[7]; 
                    state         <= PHASE2;
                end

                PHASE2: begin
                    manchester_tx <= shift_reg[7];                    
                    shift_reg <= {shift_reg[6:0], 1'b0};
                    
                    if (bit_cnt == 3'd7) begin
                        state <= IDLE;
                    end else begin
                        bit_cnt <= bit_cnt + 3'd1;
                        state   <= PHASE1;
                    end
                end
                
                default: state <= IDLE;
            endcase
        end
    end

endmodule