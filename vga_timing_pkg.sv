package vga_timing_pkg;
    // Horizontal timing (in pixel clocks)
    parameter int H_VISIBLE     = 1280;
    parameter int H_FRONT_PORCH = 110;
    parameter int H_SYNC_PULSE  = 40;
    parameter int H_BACK_PORCH  = 220;
    parameter int H_TOTAL       = H_VISIBLE + H_FRONT_PORCH + H_SYNC_PULSE + H_BACK_PORCH; // 1650

    // Vertical timing (in lines)
    parameter int V_VISIBLE     = 720;
    parameter int V_FRONT_PORCH = 5;
    parameter int V_SYNC_PULSE  = 5;
    parameter int V_BACK_PORCH  = 20;
    parameter int V_TOTAL       = V_VISIBLE + V_FRONT_PORCH + V_SYNC_PULSE + V_BACK_PORCH; // 750

    // 720p uses POSITIVE sync polarity
    parameter bit H_SYNC_POLARITY = 1'b1;
    parameter bit V_SYNC_POLARITY = 1'b1;
endpackage