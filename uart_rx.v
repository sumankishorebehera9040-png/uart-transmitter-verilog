module uart_rx #(parameter CLKS_PER_BIT = 16) (
    input  wire       clk, rst_n, rx,
    output reg        rx_done,
    output reg  [7:0] rx_data
);
    localparam IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3;

    reg [1:0]  state;
    reg [1:0]  rx_sync;      // 2-flop synchronizer
    reg [4:0]  os_cnt;       // oversample counter
    reg [2:0]  bit_idx;
    reg [7:0]  shift;

    wire rx_clean = rx_sync[1];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_sync <= 2'b11; state <= IDLE; rx_done <= 0;
            os_cnt <= 0; bit_idx <= 0; shift <= 0; rx_data <= 0;
        end else begin
            rx_sync <= {rx_sync[0], rx};     // synchronize
            rx_done <= 1'b0;
            case (state)
                IDLE: if (!rx_clean) begin state <= START; os_cnt <= 0; end
                START: begin
                    os_cnt <= os_cnt + 1'b1;
                    if (os_cnt == (CLKS_PER_BIT/2 - 1)) begin
                        if (!rx_clean) begin state <= DATA; os_cnt <= 0; bit_idx <= 0; end
                        else            state <= IDLE;   // false start
                    end
                end
                DATA: begin
                    os_cnt <= os_cnt + 1'b1;
                    if (os_cnt == CLKS_PER_BIT - 1) begin
                        os_cnt  <= 0;
                        shift   <= {rx_clean, shift[7:1]};
                        bit_idx <= bit_idx + 1'b1;
                        if (bit_idx == 3'd7) state <= STOP;
                    end
                end
                STOP: begin
                    os_cnt <= os_cnt + 1'b1;
                    if (os_cnt == CLKS_PER_BIT - 1) begin
                        rx_data <= shift; rx_done <= 1'b1;
                        state <= IDLE; os_cnt <= 0;
                    end
                end
            endcase
        end
    end
endmodule
