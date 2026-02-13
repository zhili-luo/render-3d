/************************************************************************

Register Map:

CLEAR, READY BIT <- GEOMETRY_PTR
Raster X1
Raster Y1
Raster X2
Raster Y2
Raster X3
Raster Y3
Depth1
RGB
DONE BIT
VGA_En

************************************************************************/
module avalon_interface (
	// Avalon Clock Input
	input logic CLK,
	
	// Avalon Reset Input
	input logic RESET,
	
	// Avalon-MM Slave Signals
	input  logic AVL_READ,					// Avalon-MM Read
	input  logic AVL_WRITE,					// Avalon-MM Write
	input  logic AVL_CS,						// Avalon-MM Chip Select
	input  logic [3:0] AVL_ADDR,			// Avalon-MM Address
	input  logic [31:0] AVL_WRITEDATA,	// Avalon-MM Write Data
	output logic [31:0] AVL_READDATA,	// Avalon-MM Read Data
	
	// Exported Conduit
	output logic [69:0] EXPORT_DATA		// Exported Conduit Signal
);

	parameter [15:0] BG_COLOR = 16'hFF00;
	
	logic [31:0] reg_file[11];
	logic READY, DONE, CLEAR, is_tri, VGA_En;
	logic [9:0] X1, X2, X3, Y1, Y2, Y3;
	logic [9:0] DrawX, DrawY, Xmin, Xmax, Ymin, Ymax;
	logic [7:0] Depth;
	logic [15:0] Color, DrawColor;
	
	always_ff @ (posedge CLK)
	begin
		if (RESET)
			for (int i=0; i<11; i++)
				reg_file[i] <= 32'b0;
		
		reg_file[9] <= {31'b0, DONE};
		if (AVL_CS & AVL_WRITE)
			reg_file[AVL_ADDR] <= AVL_WRITEDATA;
	end
	
	always_comb
	begin
		if (AVL_CS & AVL_READ)
			AVL_READDATA = reg_file[AVL_ADDR];
		else
			AVL_READDATA = 32'b0;
		
		READY = reg_file[0][0];
		CLEAR = reg_file[0][1];
		VGA_En = reg_file[10][0];
		X1 = reg_file[1][9:0];
		Y1 = reg_file[2][9:0];
		X2 = reg_file[3][9:0];
		Y2 = reg_file[4][9:0];
		X3 = reg_file[5][9:0];
		Y3 = reg_file[6][9:0];
		Depth = reg_file[7][7:0];
		Color = reg_file[8][15:0];
		DrawColor = CLEAR ? BG_COLOR : Color;
		EXPORT_DATA = {DrawX, DrawY, DrawColor, Depth, VGA_En, is_tri, CLEAR};
	end
	
	minMax #(.N(10)) minMax_in(.*);
	rasterize_controller raster(.*);
	inTri inTri_in(.*);

endmodule
