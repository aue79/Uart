module uart_baud_gen #(
    parameter int CLK_FREQ  = 250_000_000, // sistem clock frekansı
    parameter int BAUD_RATE = 115200,      // hedef UART baud rate
    parameter int CLKS_PER_BIT = CLK_FREQ / BAUD_RATE,
    parameter int BAUD_COUNTER_BIT = $clog2(CLKS_PER_BIT)
) (
    input  logic clk,        // sistem clock'u
    input  logic reset_n,    // asynchronous aktif-low reset
    output logic baud_tick   // her baud periyodunda 1 clock pulse üretir
);

logic [BAUD_COUNTER_BIT-1:0] baud_counter;

always_ff @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
    
        baud_counter <= '0;
        baud_tick    <= 1'b0;
        
    end
    else begin
    
        baud_tick <= 1'b0; // default

        if (baud_counter == CLKS_PER_BIT-1) begin
        
            baud_counter <= '0;
            baud_tick    <= 1'b1;
            
        end
        else begin
        
            baud_counter <= baud_counter + 1'b1;
            
        end
    end
end

endmodule