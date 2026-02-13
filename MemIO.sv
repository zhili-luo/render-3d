module mem_io (
	input logic VGA_En, Draw_En,
	input logic [9:0] DrawX, DrawY,
	input logic [15:0] DrawColor,
	input logic [19:0] FB_OFST,
	output logic [15:0] Data_to_SRAM,
	output logic [19:0] ADDR,
	output logic OE, WE
);

	parameter [19:0] FB_ADDR = 20'h0000;
	parameter [9:0] H_FB = 10'd640;
	
	
	always_comb
	begin
		Data_to_SRAM = 16'bz;
		ADDR = 20'b0;
		OE = 1'b1;
		WE = 1'b1;
		
		if (VGA_En)
		begin
			ADDR = FB_ADDR + FB_OFST;
			OE = 1'b0;
			WE = 1'b1;
		end
		else if (Draw_En)
		begin
			Data_to_SRAM = DrawColor;
			ADDR = FB_ADDR + DrawY * H_FB + DrawX;
			OE = 1'b1;
			WE = 1'b0;
		end
	end
	
endmodule

//------------------------------------------------------------------------------
// Company: 		 UIUC ECE Dept.
// Engineer:		 Stephen Kempf
//
// Create Date:    
// Design Name:    ECE 385 Lab 6 Given Code - Tristate buffer for SRAM
// Module Name:    tristate
//
// Comments:
//    Revised 02-13-2017
//    Spring 2017 Distribution
//
//------------------------------------------------------------------------------

module tristate #(N = 16) (
	input logic Clk, 
	input logic tristate_output_enable,
	input logic [N-1:0] Data_write, // Data from Mem2IO
	output logic [N-1:0] Data_read, // Data to Mem2IO
	inout wire [N-1:0] SRAM_DQ // inout bus to SRAM
);

// Registers are needed between synchronized circuit and asynchronized SRAM 
logic [N-1:0] Data_write_buffer, Data_read_buffer;

always_ff @(posedge Clk)
begin
	// Always read data from the bus
	Data_read_buffer <= SRAM_DQ;
	// Always updated with the data from Mem2IO which will be written to the bus
	Data_write_buffer <= Data_write;
end

// Drive (write to) Data bus only when tristate_output_enable is active.
assign SRAM_DQ = tristate_output_enable ? Data_write_buffer : {N{1'bZ}};

assign Data_read = Data_read_buffer;

endmodule
