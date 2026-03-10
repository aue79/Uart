module uart_tx #(
    parameter int DATA_WIDTH = 8   // UART frame içindeki data bit sayısı (genelde 8)
) (
    input  logic                  clk,       // sistem clock'u
    input  logic                  reset_n,   // asynchronous aktif-low reset

    input  logic                  baud_tick, // baud generator'dan gelen bit zamanı pulse'u
                                             // her tick bir UART bit süresini temsil eder

    input  logic                  tx_start,  // 1 clock pulse: veri gönderimini başlatır
    input  logic [DATA_WIDTH-1:0] tx_data,   // gönderilecek paralel veri (örn: 8-bit byte)

    output logic                  tx,        // UART seri çıkış hattı
    output logic                  tx_busy,   // modül şu anda gönderim yapıyor mu
    output logic                  tx_done    // gönderim tamamlandığında 1 clock pulse üretir
);

    typedef enum logic{
        IDLE,
        DATA
        
    } tx_state_t;

    tx_state_t state;

    logic [(DATA_WIDTH-1)+2:0] shift_reg;
    logic [$clog2(DATA_WIDTH):0] bit_count; 
    

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            shift_reg <=0 ;
            bit_count <= 0;
            tx <= 1;
            tx_busy <= 0;
            tx_done <= 0;
            state <=IDLE;
            
        end
        else begin
           case(state)
                IDLE:begin
                
                    tx <= 1;
                    tx_done <= 0;
                     bit_count <=0;
                     
                    if(tx_start)begin           
                        shift_reg <=0 ;
                        shift_reg <= {1'b1,tx_data,1'b0};
                        tx_busy <= 1;
                        state <= DATA;
                    end
                
                end
              
                DATA:begin
                    tx <= shift_reg[0];
                    if(baud_tick)begin
                        if(bit_count==(DATA_WIDTH-1))begin
                            state   <= IDLE;
                            tx_busy <= 0;
                            tx_done <= 1;
                        end
                        else begin
                           shift_reg <= shift_reg >> 1;
                           bit_count <= bit_count + 1;
                        end
                    end
                end
               
            endcase
        end
    end

endmodule