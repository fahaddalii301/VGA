`timescale 1ns/1ps
module tb_vga_top_fb;

    import vga_timing_pkg::*;

    logic clk_pix;
    logic rst_n;

    logic VGA_HS, VGA_VS, VGA_CLK, VGA_BLANK_N, VGA_SYNC_N;
    logic [7:0] VGA_R, VGA_G, VGA_B;

    int errors = 0;

    defparam dut.u_fb.u_ram.IMAGE_FILE = "Test.mem";

    vga_top_fb dut (
        .clk_pix     (clk_pix),
        .rst_n       (rst_n),
        .VGA_HS      (VGA_HS),
        .VGA_VS      (VGA_VS),
        .VGA_CLK     (VGA_CLK),
        .VGA_BLANK_N (VGA_BLANK_N),
        .VGA_SYNC_N  (VGA_SYNC_N),
        .VGA_R       (VGA_R),
        .VGA_G       (VGA_G),
        .VGA_B       (VGA_B)
    );

    // -----------------------------------------------------------
    // Clock: 74.25 MHz -> period ~13.468 ns
    // -----------------------------------------------------------
    initial clk_pix = 0;
    always #6.734 clk_pix = ~clk_pix;

    // -----------------------------------------------------------
    // Reset
    // -----------------------------------------------------------
    initial begin
        rst_n = 0;
        repeat (5) @(posedge clk_pix);
        rst_n = 1;
    end

    // -----------------------------------------------------------
    // Internal probes (hierarchical references into DUT)
    // -----------------------------------------------------------
    wire [11:0] h_count = dut.h_count;
    wire [10:0] v_count = dut.v_count;
    wire        video_on = dut.video_on;

    // -----------------------------------------------------------
    // Checker 1: counters never exceed their max values
    // -----------------------------------------------------------
    always @(posedge clk_pix) begin
        if (rst_n) begin
            if (h_count > H_TOTAL - 1) begin
                $error("h_count exceeded H_TOTAL-1: got %0d", h_count);
                errors++;
            end
            if (v_count > V_TOTAL - 1) begin
                $error("v_count exceeded V_TOTAL-1: got %0d", v_count);
                errors++;
            end
        end
    end

    // -----------------------------------------------------------
    // Checker 2: hsync pulse boundaries match spec
    // -----------------------------------------------------------
    localparam int H_SYNC_START = H_VISIBLE + H_FRONT_PORCH;
    localparam int H_SYNC_END   = H_SYNC_START + H_SYNC_PULSE;

    logic hsync_expected;
    always_comb hsync_expected = (h_count >= H_SYNC_START) && (h_count < H_SYNC_END);

    // vga_sync_gen registers its output 1 cycle after computing it,
    // so compare against a delayed version of the expected value
    logic hsync_expected_d;
    always_ff @(posedge clk_pix) hsync_expected_d <= hsync_expected;

    always @(posedge clk_pix) begin
        if (rst_n && dut.VGA_HS !== hsync_expected_d) begin
            $error("hsync mismatch at h_count=%0d v_count=%0d: got %b expected %b",
                   h_count, v_count, dut.VGA_HS, hsync_expected_d);
            errors++;
        end
    end

    // -----------------------------------------------------------
    // Frame capture -> PPM image file (visual verification)
    // Captures exactly one full frame after the framebuffer has
    // had time to settle, writes RGB pixel values as they appear
    // at the DAC outputs (VGA_R/G/B), respecting VGA_BLANK_N.
    // -----------------------------------------------------------
    int frame_count = 0;
    int fd;
    logic capturing = 0;
    logic prev_vs;

    initial begin
        fd = 0;
    end

    always @(posedge clk_pix) begin
        if (rst_n) begin
            prev_vs <= VGA_VS;
            // Start capture on the falling edge of vsync (start of new frame),
            // but skip the first couple of frames to let the pipeline settle.
            if (VGA_VS == 1'b0 && prev_vs == 1'b1 && frame_count == 2 && !capturing) begin
                capturing <= 1;
                fd = $fopen("frame_capture.ppm", "w");
                $fwrite(fd, "P3\n%0d %0d\n255\n", H_VISIBLE, V_VISIBLE);
            end
            if (VGA_VS == 1'b0 && prev_vs == 1'b1) begin
                frame_count <= frame_count + 1;
                if (capturing) begin
                    $fclose(fd);
                    capturing <= 0;
                    $display("Frame capture complete: frame_capture.ppm");
                end
            end
            if (capturing && VGA_BLANK_N) begin
                $fwrite(fd, "%0d %0d %0d\n", VGA_R, VGA_G, VGA_B);
            end
        end
    end

    // -----------------------------------------------------------
    // Run for a few frames then finish
    // -----------------------------------------------------------
    initial begin
        $dumpfile("waves.vcd");
        $dumpvars(0, dut);   // dump DUT only (not full TB) to keep VCD size manageable

        wait (frame_count == 4);   // capture starts when frame_count hits 2,
                                     // closes on the following vsync (count->4)
        #1000;

        if (errors == 0)
            $display("=== TESTBENCH PASSED: no timing errors detected ===");
        else
            $display("=== TESTBENCH FAILED: %0d error(s) ===", errors);

        $finish;
    end

    // Safety timeout in case something hangs
    initial begin
        #80_000_000; // 80 ms sim time ceiling (3 frames @ 60Hz = ~50ms)
        $display("TIMEOUT: simulation did not complete in time");
        $finish;
    end

endmodule
