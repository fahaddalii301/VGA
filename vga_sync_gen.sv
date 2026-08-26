module vga_sync_gen
    import vga_timing_pkg::*;
(
    input  logic        clk_pix,
    input  logic        rst_n,
    input  logic [11:0] h_count,
    input  logic [10:0] v_count,
    output logic        hsync,
    output logic        vsync,
    output logic        video_on,
    output logic [11:0] pixel_x,
    output logic [10:0] pixel_y
);
    localparam int H_SYNC_START = H_VISIBLE + H_FRONT_PORCH;
    localparam int H_SYNC_END   = H_SYNC_START + H_SYNC_PULSE;
    localparam int V_SYNC_START = V_VISIBLE + V_FRONT_PORCH;
    localparam int V_SYNC_END   = V_SYNC_START + V_SYNC_PULSE;

    logic hsync_raw, vsync_raw;

    always_comb begin
        hsync_raw = (h_count >= H_SYNC_START) && (h_count < H_SYNC_END);
        vsync_raw = (v_count >= V_SYNC_START) && (v_count < V_SYNC_END);
    end

    always_ff @(posedge clk_pix or negedge rst_n) begin
        if (!rst_n) begin
            hsync    <= ~H_SYNC_POLARITY;
            vsync    <= ~V_SYNC_POLARITY;
            video_on <= 1'b0;
            pixel_x  <= '0;
            pixel_y  <= '0;
        end else begin
            hsync    <= H_SYNC_POLARITY ? hsync_raw : ~hsync_raw;
            vsync    <= V_SYNC_POLARITY ? vsync_raw : ~vsync_raw;
            video_on <= (h_count < H_VISIBLE) && (v_count < V_VISIBLE);
            pixel_x  <= h_count;
            pixel_y  <= v_count;
        end
    end
endmodule