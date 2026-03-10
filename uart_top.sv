module uart_top #(
    parameter int CLK_FREQ   = 250_000_000, // sistem clock frekansı
    parameter int BAUD_RATE  = 115200,      // UART baud rate
    parameter int DATA_WIDTH = 8,           // UART veri genişliği
    parameter int CYCLE_WAIT = 2            // RX sample bekleme süresi
) (
    input  logic                  clk,        // sistem clock'u
    input  logic                  reset_n,    // asynchronous aktif-low reset

    input  logic                  rx,         // harici UART RX seri giriş hattı
    output logic                  tx,         // harici UART TX seri çıkış hattı

    input  logic                  tx_start,   // TX gönderimini başlatan pulse
    input  logic [DATA_WIDTH-1:0] tx_data,    // TX tarafından gönderilecek paralel veri

    output logic                  tx_busy,    // TX modülü meşgul bilgisi
    output logic                  tx_done,    // TX gönderim tamamlandı pulse'u

    output logic [DATA_WIDTH-1:0] rx_data,    // RX tarafından alınan paralel veri
    output logic                  rx_done     // RX veri alımı tamamlandı pulse'u
);

    logic baud_tick; // baud generator tarafından üretilen ortak baud tick

    //------------------------------------------------
    // Baud rate generator
    //------------------------------------------------
    uart_baud_gen #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) u_uart_baud_gen (
        .clk(clk),
        .reset_n(reset_n),
        .baud_tick(baud_tick)
    );

    //------------------------------------------------
    // UART transmitter
    //------------------------------------------------
    uart_tx #(
        .DATA_WIDTH(DATA_WIDTH)
    ) u_uart_tx (
        .clk(clk),
        .reset_n(reset_n),
        .baud_tick(baud_tick),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    //------------------------------------------------
    // UART receiver
    //------------------------------------------------
    uart_rx #(
        .DATA_WIDTH(DATA_WIDTH),
        .CYCLE_WAIT(CYCLE_WAIT)
    ) u_uart_rx (
        .clk(clk),
        .reset_n(reset_n),
        .baud_tick(baud_tick),
        .rx(rx),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );

endmodule