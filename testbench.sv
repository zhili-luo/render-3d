module testbench();

timeunit 10ns;

timeprecision 1ns;

logic CLK;
logic RESET;
logic AVL_READ;					// Avalon-MM Read
logic AVL_WRITE;				// Avalon-MM Write
logic AVL_CS;					// Avalon-MM Chip Select
logic [3:0] AVL_ADDR;		// Avalon-MM Address
logic [31:0] AVL_WRITEDATA;	// Avalon-MM Write Data
logic [31:0] AVL_READDATA;// Avalon-MM Read Data
logic [69:0] EXPORT_DATA;	// Exported Conduit Signal to LEDs

logic [31:0] reg_file;
logic ready, done, is_tri;
logic [1:0] state;
logic [9:0] x,y;
logic [9:0] ymin, ymax;
logic [22:0] s,t,w;

avalon_interface test_unit(.*);

always begin : CLOCK_GENERATION
	#1 CLK = ~CLK;
end

always_comb begin : INTERNAL_MONITORING
	ready = test_unit.READY;
	done = test_unit.DONE;
	state = test_unit.raster.curr_state;
	is_tri = test_unit.is_tri;
	s = test_unit.inTri_in.s;
	t = test_unit.inTri_in.t;
	w = test_unit.inTri_in.w;
	x = test_unit.raster.DrawX;
	y = test_unit.raster.DrawY;
	ymin = test_unit.raster.Ymin;
	ymax = test_unit.raster.Ymax;
end


initial begin: CLOCK_INITIALIZATION
   CLK = 0;
end 

initial begin: TEST
	RESET = 1;
	#2 RESET = 0;
		AVL_CS = 1;
		
	#2 AVL_WRITE = 1;
		AVL_ADDR = 4'd1;
		AVL_WRITEDATA = 32'd236;
	#2 AVL_WRITE = 0;
	
	#2 AVL_WRITE = 1;
		AVL_ADDR = 4'd2;
		AVL_WRITEDATA = 32'd156;
	#2 AVL_WRITE = 0;
	
	#2 AVL_WRITE = 1;
		AVL_ADDR = 4'd3;
		AVL_WRITEDATA = 32'd236;
	#2 AVL_WRITE = 0;
	
	#2 AVL_WRITE = 1;
		AVL_ADDR = 4'd4;
		AVL_WRITEDATA = 32'd240;
	#2 AVL_WRITE = 0;
	
	#2 AVL_WRITE = 1;
		AVL_ADDR = 4'd5;
		AVL_WRITEDATA = 32'd152;
	#2 AVL_WRITE = 0;
	
	#2 AVL_WRITE = 1;
		AVL_ADDR = 4'd6;
		AVL_WRITEDATA = 32'd198;
	#2 AVL_WRITE = 0;
	
	#2 AVL_WRITE = 1;
		AVL_ADDR = 4'd7;
		AVL_WRITEDATA = 32'd17975;
	#2 AVL_WRITE = 0;
	
	#2 AVL_WRITE = 1;
		AVL_ADDR = 4'd8;
		AVL_WRITEDATA = 32'hFFFFF;
	#2 AVL_WRITE = 0;
	
	#2 AVL_WRITE = 1;
		AVL_ADDR = 4'd9;
		AVL_WRITEDATA = 32'b0;
	#2 AVL_WRITE = 0;
	
	#2 AVL_WRITE = 1;
		AVL_ADDR = 4'd0;
		AVL_WRITEDATA = 32'b01;
	#2 AVL_WRITE = 0;
//	
//	#200 AES_START = 0;
//	#4	AES_START = 1;
end

endmodule
