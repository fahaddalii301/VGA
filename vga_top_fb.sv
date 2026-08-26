module vga_top_fb (
    //comment using PLL
    //input  logic        clk_pix,
    //input  logic        rst_n,
    // uncomment using PLL 
    input  logic        CLOCK_50,     // board's 50 MHz oscillator pin
    input  logic [3:0]  KEY_N,          // push buttons, active-low (KEY[0] = reset)

    output logic        VGA_HS,
    output logic        VGA_VS,
    output logic        VGA_CLK,
    output logic        VGA_BLANK_N,
    output logic        VGA_SYNC_N,
    output logic [7:0]  VGA_R,
    output logic [7:0]  VGA_G,
    output logic [7:0]  VGA_B,
    output logic [9:0]  LEDR 
);
    localparam int DATA_WIDTH = 8;  

    logic [11:0] h_count, pixel_x;
    logic [10:0] v_count, pixel_y;
    logic        h_max, v_max, video_on, video_on_fb;
    logic [DATA_WIDTH-1:0] pixel_data;
    logic wr_en;
    logic [$clog2(640*360)-1:0] wr_addr;
    logic [DATA_WIDTH-1:0] wr_data;

//Uncomment using PLL
    logic clk_pix;
    logic pll_locked;
    logic rst_n;
 
    //PLL Instantiation
    pll_74 u_pll (
        .refclk   (CLOCK_50),
        .rst      (~KEY_N[0]),      // KEY[0] active-low; PLL rst is active-high
        .outclk_0 (clk_pix),
        .locked   (pll_locked)
    );
 
    assign rst_n = KEY_N[0] & pll_locked;
    assign LEDR[0]   = pll_locked;
    assign LEDR[9:1] = 9'b0; 

    assign wr_en   = 1'b0;
    assign wr_addr = '0;
    assign wr_data = '0;

    h_counter u_h_counter (
        .clk_pix (clk_pix), .rst_n (rst_n),
        .h_count (h_count), .h_max (h_max)
    );

    v_counter u_v_counter (
        .clk_pix (clk_pix), .rst_n (rst_n),
        .h_max (h_max), .v_count (v_count), .v_max (v_max)
    );

    vga_sync_gen u_sync_gen (
        .clk_pix (clk_pix), .rst_n (rst_n),
        .h_count (h_count), .v_count (v_count),
        .hsync (VGA_HS), .vsync (VGA_VS),
        .video_on (video_on),
        .pixel_x (pixel_x), .pixel_y (pixel_y)
    );

    frame_buffer #(
        .DISP_H_RES (1280), .DISP_V_RES (720),
        .SRC_H_RES  (640),  .SRC_V_RES  (360),
        .SCALE      (2),
        .DATA_WIDTH (DATA_WIDTH)
    ) u_fb (
        .wr_clk       (clk_pix),
        .wr_en        (wr_en),
        .wr_addr      (wr_addr),
        .wr_data      (wr_data),

        .clk_pix      (clk_pix),
        .rst_n        (rst_n),
        .video_on_in  (video_on),
        .pixel_x_in   (pixel_x),
        .pixel_y_in   (pixel_y),

        .video_on_out (video_on_fb),
        .pixel_data   (pixel_data)
    );

    always_comb begin
        if (video_on_fb) begin
            VGA_R = { pixel_data[7:5], pixel_data[7:5], pixel_data[7:6] };
            VGA_G = { pixel_data[4:2], pixel_data[4:2], pixel_data[4:3] };
            VGA_B = { pixel_data[1:0], pixel_data[1:0], pixel_data[1:0], pixel_data[1:0] };
        end else begin
            VGA_R = 8'h00; VGA_G = 8'h00; VGA_B = 8'h00;
        end
    end

    // DAC support signals
    assign VGA_CLK     = clk_pix;
    assign VGA_BLANK_N = video_on_fb;  
    assign VGA_SYNC_N  = 1'b1;          

endmodule
