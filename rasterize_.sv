//-------------------------------------------------------------------------
//    Ball.sv                                                            --
//    Viral Mehta                                                        --
//    Spring 2005                                                        --
//                                                                       --
//    Modified by Stephen Kempf 03-01-2006                               --
//                              03-12-2007                               --
//    Translated by Joe Meng    07-07-2013                               --
//    Modified by Po-Han Huang  12-08-2017                               --
//    Spring 2018 Distribution                                           --
//                                                                       --
//    For use with ECE 385 Lab 8                                         --
//    UIUC ECE Department                                                --
//-------------------------------------------------------------------------


module  rasterize (	input	Clk, Reset, frame_clk, 
							input [9:0]	DrawX, DrawY,       // Current pixel coordinates
							input [7:0]	keycode,
							output logic  is_tri             // Whether current pixel belongs to ball or background
);
    
    //////// Do not modify the always_ff blocks. ////////
    // Detect rising edge of frame_clk
    logic frame_clk_delayed, frame_clk_rising_edge;
    always_ff @ (posedge Clk) begin
        frame_clk_delayed <= frame_clk;
        frame_clk_rising_edge <= (frame_clk == 1'b1) && (frame_clk_delayed == 1'b0);
    end
	 
    logic [143:0] V_tri = 144'h0c000400010008000c000100040004000100;
	 logic [47:0] V_cam = 48'h000100010001;
	 logic [15:0] Z_cam = 16'h0100;
	 rasterizeTri rasterizeTri_instance(.*, .V_tri(V_tri), .V_cam(V_cam), .Z_cam(Z_cam));
    
endmodule

module  rasterizeTri (	
	input logic [143:0] V_tri,
	input logic [47:0] V_cam,
	input logic [15:0] Z_cam,
	input logic [9:0]	DrawX, DrawY,       // Current pixel coordinates
	output logic  is_tri             // Whether current pixel belongs to ball or background
);
	logic [47:0] V_tri_1, V_tri_2, V_tri_3;
	logic [15:0] x_1, y_1, x_2, y_2, x_3, y_3;
	
	assign V_tri_1 = V_tri[143:96];
	assign V_tri_2 = V_tri[95:48];
	assign V_tri_3 = V_tri[47:0];
	
	rasterizePnt rasterizePnt1(.*, .V_pnt(V_tri_1), .x(x_1), .y(y_1));
	rasterizePnt rasterizePnt2(.*, .V_pnt(V_tri_2), .x(x_2), .y(y_2));
	rasterizePnt rasterizePnt3(.*, .V_pnt(V_tri_3), .x(x_3), .y(y_3));
	inTri inTri_in(.*);
	
endmodule

module rasterizePnt (
	input logic [47:0] V_pnt,
	input logic [47:0] V_cam,
	input logic [15:0] Z_cam,
	output logic [15:0] x, y
);
	logic [15:0] V_x, V_y, V_z;
	assign V_x = V_pnt[47:32] * V_cam[47:32];
	assign V_y = V_pnt[31:16] * V_cam[31:16];
	assign V_z = V_pnt[15:0] * V_cam[15:0];
	assign x = V_x / V_z * Z_cam;
	assign y = V_y / V_z * Z_cam;

endmodule

module inTri (
	input logic [15:0] x_1, x_2, x_3, y_1, y_2, y_3,
	input logic [9:0]	DrawX, DrawY,
	output logic is_tri
);
	logic [15:0] x_d1, y_d1, x_d, y_d;
	logic [31:0] area2, s, t;
	
	assign x_d = {DrawX, 6'b0};
	assign y_d = {DrawY, 6'b0};
	
	assign area2 = (-y_2*x_3 + y_1*(x_3-x_2)+x_1*(y_2-y_3)+x_2*y_3);
	assign s = (y_1*x_3 - x_1*y_3 + (y_3-y_1)*x_d + (x_1-x_3)*y_d);
	assign t = (x_1*y_2 - y_1*x_2 + (y_1-y_2)*x_d + (x_2-x_1)*y_d);
	
	always_comb
	begin
		if (s > 32'b0 && t > 32'b0 && (s + t) < area2)
			is_tri = 1'b1;
		else
			is_tri = 1'b0;
	end
	
endmodule

