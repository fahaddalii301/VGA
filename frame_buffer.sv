module frame_buffer #(
    parameter int    DISP_H_RES  = 1280,
    parameter int    DISP_V_RES  = 720,
    parameter int    SRC_H_RES   = 640,
    parameter int    SRC_V_RES   = 360,
    parameter int    SCALE       = 2,                    
    parameter int    DATA_WIDTH  = 8,                     
    parameter int    ADDR_WIDTH  = $clog2(SRC_H_RES*SRC_V_RES)
    //parameter logic [8*8-1:0] IMAGE_FILE = "Test.mem"
    //parameter string IMAGE_FILE = "Test.mem"
) (
    input  logic                   wr_clk,
    input  logic                   wr_en,
    input  logic [ADDR_WIDTH-1:0]  wr_addr,
    input  logic [DATA_WIDTH-1:0]  wr_data,
    input  logic                   clk_pix,
    input  logic                   rst_n,
    input  logic                   video_on_in,
    input  logic [11:0]            pixel_x_in,   // 0..DISP_H_RES-1
    input  logic [10:0]            pixel_y_in,   // 0..DISP_V_RES-1

    output logic                   video_on_out,
    output logic [DATA_WIDTH-1:0]  pixel_data
);
    logic [ADDR_WIDTH-1:0] rd_addr;
    logic                  video_on_d;
    logic [11:0]            src_x;
    logic [10:0]            src_y;

    always_comb begin
        src_x   = pixel_x_in / SCALE;
        src_y   = pixel_y_in / SCALE;
        rd_addr = src_y * SRC_H_RES + src_x;
    end

    ram #(
        .DATA_WIDTH (DATA_WIDTH),
        .DEPTH      (SRC_H_RES*SRC_V_RES),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) u_ram (
        .wr_clk  (wr_clk),
        .wr_en   (wr_en),
        .wr_addr (wr_addr),
        .wr_data (wr_data),

        .rd_clk  (clk_pix),
        .rd_en   (1'b1),
        .rd_addr (rd_addr),
        .rd_data (pixel_data)
    );

    // Delay video_on by 1 cycle to match RAM's registered read latency
    always_ff @(posedge clk_pix or negedge rst_n) begin
        if (!rst_n)
            video_on_d <= 1'b0;
        else
            video_on_d <= video_on_in;
    end

    assign video_on_out = video_on_d;
endmodule
