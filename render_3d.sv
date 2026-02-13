module render_3d
(
	input logic CLOCK_50,
	output logic CE, UB, LB, OE, WE,
	output logic	[19:0] ADDR,
	input			[3:0]		KEY,
	inout wire 	[15:0]	SRAM_DQ,
	// VGA Interface 
	output logic	VGA_CLK,      //VGA Clock
						VGA_SYNC_N,   //VGA Sync signal
						VGA_BLANK_N,  //VGA Blank signal
						VGA_VS,       //VGA vertical sync signal
						VGA_HS,       //VGA horizontal sync signal
	// CY7C67200 Interface
	inout  wire  [15:0]	OTG_DATA,     //CY7C67200 Data bus 16 Bits
	output logic [1:0]	OTG_ADDR,     //CY7C67200 Address 2 Bits
	output logic			OTG_CS_N,     //CY7C67200 Chip Select
								OTG_RD_N,     //CY7C67200 Write
								OTG_WR_N,     //CY7C67200 Read
								OTG_RST_N,    //CY7C67200 Reset
	input						OTG_INT,      //CY7C67200 Interrupt
	// SDRAM Interface for Nios II Software
	output logic [12:0]	DRAM_ADDR,    //SDRAM Address 13 Bits
	inout  wire  [31:0]	DRAM_DQ,      //SDRAM Data 32 Bits
	output logic [1:0] 	DRAM_BA,      //SDRAM Bank Address 2 Bits
	output logic [3:0] 	DRAM_DQM,     //SDRAM Data Mast 4 Bits
	output logic       	DRAM_RAS_N,   //SDRAM Row Address Strobe
								DRAM_CAS_N,   //SDRAM Column Address Strobe
								DRAM_CKE,     //SDRAM Clock Enable
								DRAM_WE_N,    //SDRAM Write Enable
								DRAM_CS_N,    //SDRAM Chip Select
								DRAM_CLK,     //SDRAM Clock
	output logic [7:0] VGA_R, VGA_G, VGA_B,
	output logic [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
	
);
	logic [15:0] VGA_Data, Bin_Data;
	logic [19:0] FB_OFST, BIN_OFST;
	logic [69:0] AVL_EXPORT;
	assign CE = 1'b0;
	assign UB = 1'b0;
	assign LB = 1'b0;
	
	logic Clk, Reset;
	assign Clk = CLOCK_50;
   always_ff @ (posedge Clk) begin
		Reset <= ~(KEY[0]);        // The push buttons are active low
	end
//	always_ff @ (posedge VGA_CLK)
//	begin
//	end
	
	logic [9:0] DrawX, DrawY;
	logic [15:0] DrawColor;
	logic [7:0] Depth;
	logic VGA_En, VGA_Done, Draw_En, in_tri, CLEAR;
	logic [15:0] Data_from_SRAM, Data_to_SRAM;
	logic [9:0] v_counter, h_counter;
	assign {DrawX, DrawY, DrawColor, Depth, VGA_En, in_tri, CLEAR} = AVL_EXPORT;
	assign Draw_En = in_tri || CLEAR;
	
	// Use PLL to generate the 25MHZ VGA_CLK.
   // You will have to generate it on your own in simulation.
   vga_clk vga_clk_instance(.inclk0(Clk), .c0(VGA_CLK));
	
	tristate #(.N(16)) tr0(.*, .tristate_output_enable(~WE), .Data_write(Data_to_SRAM), .Data_read(Data_from_SRAM), .SRAM_DQ(SRAM_DQ));
	mem_io memory_io(.*);
	
	vga_controller vga_controller_instance(.*);
	//rasterize_controller rasterize_controller_instance(.*);
	
	
	
	HexDriver hex_inst_0 (DrawX[5:2], HEX0);
   HexDriver hex_inst_1 (DrawX[9:6], HEX1);
	HexDriver hex_inst_2 (DrawY[5:2], HEX2);
	HexDriver hex_inst_3 (DrawY[9:6], HEX3);
	
	HexDriver hex_inst_4 (h_counter[9:6], HEX4);
	HexDriver hex_inst_5 (v_counter[9:6], HEX5);
   HexDriver hex_inst_6 ({3'b0, VGA_Done}, HEX6);
	HexDriver hex_inst_7 ({3'b0, VGA_En}, HEX7);
	
	render_3d_soc nios_system
	  (
		.clk_clk(Clk),         
		.reset_reset_n(KEY[0]),    // Never reset NIOS
		.avl_export_new_signal(AVL_EXPORT),
		.sdram_wire_addr(DRAM_ADDR), 
		.sdram_wire_ba(DRAM_BA),   
		.sdram_wire_cas_n(DRAM_CAS_N),
		.sdram_wire_cke(DRAM_CKE),  
		.sdram_wire_cs_n(DRAM_CS_N), 
		.sdram_wire_dq(DRAM_DQ),   
		.sdram_wire_dqm(DRAM_DQM),  
		.sdram_wire_ras_n(DRAM_RAS_N),
		.sdram_wire_we_n(DRAM_WE_N), 
		.sdram_clk_clk(DRAM_CLK),
		.keycode_export(keycode),  
		.otg_hpi_address_export(hpi_addr),
		.otg_hpi_data_in_port(hpi_data_in),
		.otg_hpi_data_out_port(hpi_data_out),
		.otg_hpi_cs_export(hpi_cs),
		.otg_hpi_r_export(hpi_r),
		.otg_hpi_w_export(hpi_w),
		.otg_hpi_reset_export(hpi_reset)
    );

endmodule
