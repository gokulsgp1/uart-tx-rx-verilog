// UART TX Module
module uart_tx (
    input clk, rst,
    input [7:0] tx_data,
    input tx_start,
    output reg tx_pin,
    output reg tx_done
);
    parameter CLK_DIV = 8; // For simplicity (real: 868 for 115200 baud @ 100MHz)
    
    reg [3:0] state;
    reg [7:0] shift_reg;
    reg [3:0] bit_cnt;
    reg [3:0] clk_cnt;
    
    localparam IDLE = 4'd0, START = 4'd1, DATA = 4'd2, STOP = 4'd3;
    
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            tx_pin <= 1'b1;
            tx_done <= 1'b0;
            bit_cnt <= 0;
            clk_cnt <= 0;
        end else begin
            case (state)
                IDLE: begin
                    tx_done <= 1'b0;
                    if (tx_start) begin
                        shift_reg <= tx_data;
                        state <= START;
                        clk_cnt <= 0;
                    end
                end
                START: begin
                    tx_pin <= 1'b0; // Start bit
                    if (clk_cnt == CLK_DIV - 1) begin
                        clk_cnt <= 0;
                        state <= DATA;
                        bit_cnt <= 0;
                    end else begin
                        clk_cnt <= clk_cnt + 1;
                    end
                end
                DATA: begin
                    tx_pin <= shift_reg[0];
                    if (clk_cnt == CLK_DIV - 1) begin
                        clk_cnt <= 0;
                        shift_reg <= shift_reg >> 1;
                        if (bit_cnt == 7) begin
                            state <= STOP;
                        end else begin
                            bit_cnt <= bit_cnt + 1;
                        end
                    end else begin
                        clk_cnt <= clk_cnt + 1;
                    end
                end
                STOP: begin
                    tx_pin <= 1'b1; // Stop bit
                    if (clk_cnt == CLK_DIV - 1) begin
                        clk_cnt <= 0;
                        state <= IDLE;
                        tx_done <= 1'b1;
                    end else begin
                        clk_cnt <= clk_cnt + 1;
                    end
                end
            endcase
        end
    end
endmodule

// Testbench
module tb_uart;
    reg clk = 0, rst = 1;
    reg [7:0] tx_data;
    reg tx_start;
    wire tx_pin, tx_done;
    
    uart_tx uut (.clk(clk), .rst(rst), .tx_data(tx_data), 
                 .tx_start(tx_start), .tx_pin(tx_pin), .tx_done(tx_done));
    
    always #5 clk = ~clk; // 100 MHz
    
    initial begin
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, tb_uart);
        
        // Reset
        #12 rst = 0;
        
        // Send 'A' = 8'h41 = 0100_0001
        tx_data = 8'h41;
        tx_start = 1;
        #10 tx_start = 0;
        
        // Wait for transmission
        wait (tx_done);
        #20;
        
        // Send 'B' = 8'h42
        tx_data = 8'h42;
        tx_start = 1;
        #10 tx_start = 0;
        
        wait (tx_done);
        #50;
        $finish;
    end
endmodule