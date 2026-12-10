/*
 * Copyright (c) 2024 Tiny Tapeout LTD
 * SPDX-License-Identifier: Apache-2.0
 * Author: Uri Shaked
 */
`default_nettype none

parameter LOGO_WIDTH = 154;
parameter LOGO_HEIGHT = 307;
parameter DISPLAY_WIDTH = 640;
parameter DISPLAY_HEIGHT = 450;

`define COLOR_WHITE 3'd7

module tt_um_GRACE_GOTTARG (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

  // VGA signals
  wire hsync;
  wire vsync;
  reg [1:0] R;
  reg [1:0] G;
  reg [1:0] B;
  wire video_active;
  wire [9:0] pix_x;
  wire [9:0] pix_y;

  // Configuration
  wire cfg_tile = ui_in[0];
  wire cfg_color = ui_in[1];

  // TinyVGA PMOD
  assign uo_out = {hsync, B[0], G[0], R[0],
                   vsync, B[1], G[1], R[1]};

  assign uio_out = 0;
  assign uio_oe = 0;

  wire _unused_ok = &{ena, ui_in[7:1], uio_in};

  reg [9:0] prev_y;

  // VGA synchronization
  hvsync_generator vga_sync_gen (
      .clk(clk),
      .reset(~rst_n),
      .hsync(hsync),
      .vsync(vsync),
      .display_on(video_active),
      .hpos(pix_x),
      .vpos(pix_y)
  );

  // Logo position and direction
  reg [9:0] logo_left;
  reg [9:0] logo_top;
  reg dir_x;
  reg dir_y;

  wire pixel_value;
  reg [2:0] color_index;
  wire [5:0] color;

  // Relative pixel coordinates
  wire [9:0] x = pix_x - logo_left;
  wire [9:0] y = pix_y - logo_top;

  // Logo display boundary
  wire logo_pixels =
      cfg_tile || (x < LOGO_WIDTH && y < LOGO_HEIGHT);
  wire [6:0] rom_x = (x * 128) / LOGO_WIDTH;
  wire [6:0] rom_y = (y * 128) / LOGO_HEIGHT;
  
  // Bitmap ROM
  // Original bitmap: 128 x 128
  // Displayed bitmap: 128 x 256
  bitmap_rom rom1 (
      .x(rom_x),
      .y(rom_y),
      .pixel(pixel_value)
  );

  // Colour palette
  palette palette_inst (
      .color_index(3'd6),
      .rrggbb(color)
  );

  // RGB output logic
  always @(posedge clk) begin
    if (~rst_n) begin
      R <= 0;
      G <= 0;
      B <= 0;
    end else begin
      R <= 0;
      G <= 0;
      B <= 0;

      if (video_active && logo_pixels) begin
        R <= pixel_value ? color[5:4] : 0;
        G <= pixel_value ? color[3:2] : 0;
        B <= pixel_value ? color[1:0] : 0;
      end
    end
  end

  // Bouncing logic
  // Bouncing logic
always @(posedge clk) begin
    if (~rst_n) begin
        logo_left <= 200;
        logo_top <= 100;
        dir_x <= 1;
        dir_y <= 0;
        color_index <= 0;
        prev_y <= 0;
    end else begin

        prev_y <= pix_y;

        // Update position once per frame
        if (pix_y == 0 && prev_y != pix_y) begin

            // Horizontal movement
            if (dir_x) begin
                if (logo_left >= DISPLAY_WIDTH - LOGO_WIDTH - 1) begin
                    dir_x <= 0;
                    logo_left <= logo_left - 1;
                    color_index <= color_index + 1;
                end else begin
                    logo_left <= logo_left + 1;
                end
            end else begin
                if (logo_left == 0) begin
                    dir_x <= 1;
                    logo_left <= logo_left + 1;
                    color_index <= color_index + 1;
                end else begin
                    logo_left <= logo_left - 1;
                end
            end

            // Vertical movement
            if (dir_y) begin
                if (logo_top >= DISPLAY_HEIGHT - LOGO_HEIGHT - 1) begin
                    dir_y <= 0;
                    logo_top <= logo_top - 1;
                    color_index <= color_index + 1;
                end else begin
                    logo_top <= logo_top + 1;
                end
            end else begin
                if (logo_top == 0) begin
                    dir_y <= 1;
                    logo_top <= logo_top + 1;
                    color_index <= color_index + 1;
                end else begin
                    logo_top <= logo_top - 1;
                end
            end

        end
    end
end

endmodule

