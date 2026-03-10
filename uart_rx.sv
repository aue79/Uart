module uart_rx #(
    parameter int DATA_WIDTH = 8,
    parameter int CYCLE_WAIT = 2
) (
    input  logic                  clk,        // sistem clock'u
    input  logic                  reset_n,    // asynchronous aktif-low reset
    input  logic                  baud_tick,  // baud generator'dan gelen bit zamanı pulse'u
    input  logic                  rx,         // UART seri veri giriş hattı
    output logic [DATA_WIDTH-1:0] rx_data,    // alınan  veri
    output logic                  rx_done     // veri alımı tamamlandığında 1 clock pulse
);

    typedef enum logic [1:0] {
        IDLE,
        DATA,
        STOP,
        DONE
    } rx_state_t;

    rx_state_t state;

    logic [$clog2(DATA_WIDTH):0] bit_count;

    // baud_tick geldikten sonra sample bekleme sürecini başlatan flag
    logic data_sampling_flag;

    // sistem clock ile CYCLE_WAIT kadar sayan sayaç
    logic [$clog2(CYCLE_WAIT + 1):0] data_sampling_counter;

    // sample alınacağı cycle'da 1 olan pulse
    logic sample_now;

    //------------------------------------------------
    // Sampling controller
    //------------------------------------------------
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            data_sampling_flag    <= 1'b0;
            data_sampling_counter <= '0;
            sample_now            <= 1'b0;
        end
        else begin
            sample_now <= 1'b0;   // default: pulse sadece 1 cycle

            // baud_tick gelince sample bekleme süreci başlar
            if (baud_tick) begin
                data_sampling_flag    <= 1'b1;
                data_sampling_counter <= '0;
            end
            else if (data_sampling_flag) begin
                if (data_sampling_counter < CYCLE_WAIT) begin
                    data_sampling_counter <= data_sampling_counter + 1'b1;
                end
                else begin
                    data_sampling_flag    <= 1'b0;
                    data_sampling_counter <= '0;
                    sample_now            <= 1'b1; // artık sample al
                end
            end
        end
    end

    //------------------------------------------------
    // RX FSM
    //------------------------------------------------
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state    <= IDLE;
            rx_data  <= '0;
            rx_done  <= 1'b0;
            bit_count <= '0;
        end
        else begin
            rx_done <= 1'b0;  // pulse mantığı
           

            case (state)
        
                IDLE: begin
                    bit_count <= 0 ;
                    if (!rx) begin
                        rx_done <= 1'b0;
                        state <= DATA;
                    end
                end

                DATA: begin
                    if (sample_now) begin
                        rx_data[bit_count] <= rx;
                        
                        if (bit_count == DATA_WIDTH-1) begin
                            state <= STOP;
                        end
                        else begin
                            bit_count <= bit_count + 1'b1;
                        end
                    end
                end

                STOP: begin
                    if (sample_now) begin
                        if (rx == 1'b1) begin
                            state <= DONE;
                        end  
                    end
                end
                
                 DONE: begin
                    if (sample_now)begin      
                        rx_done <= 1;              
                        state <= IDLE;          
                    end
                 end  

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule