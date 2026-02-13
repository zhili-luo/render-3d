module testbench();

timeunit 10ns;

timeprecision 1ns;

logic	Clk;      // 50 MHz clock
logic Reset;    // Active-high reset signal
logic VGA_En, VGA_Clr;
logic [15:0] Data_from_SRAM;
 logic	VGA_HS,      // Horizontal sync pulse.  Active low
			VGA_VS,  // Vertical sync pulse.  Active low
			VGA_CLK;    // 25 MHz VGA clock input
 logic	VGA_BLANK_N, // Blanking interval indicator.  Active low.
			VGA_SYNC_N; // Composite Sync signal.  Active low.  We don't use it in this lab,
                          // but the video DAC on the DE2 board requires an input for it.
 logic [7:0] VGA_R, VGA_G, VGA_B;
 logic [19:0] FB_OFST;
 logic Clear_FB, VGA_Done;
 logic [9:0] h_counter, v_counter;

 logic [2:0] state;

vga_controller test_unit(.*);

always begin : CLOCK_GENERATION
	#1 Clk = ~Clk;
end

always begin: VGA_CLOCK
	#2 VGA_CLK = ~VGA_CLK;
end

always_comb begin : INTERNAL_MONITORING
	state = test_unit.curr_state;
end


initial begin: CLOCK_INITIALIZATION
   Clk = 0;
	VGA_CLK = 0;
end 

initial begin: TEST
	#2 Reset = 1;
	#4 Reset = 0;
	#2 VGA_En = 1;
end

endmodule
