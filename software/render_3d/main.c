/************************************************************************
World Space to Raster Space

Jesse Wang, Spring 2019

For use with ECE 385 Final Project
************************************************************************/

#include <stdlib.h>
#include <stdio.h>
#include "geometry.h"
#include "fastmath.h"

// Pointer to base address of GEOMETRY module, make sure it matches Qsys
volatile unsigned int * GEOMETRY_PTR = (unsigned int *) 0x00000040;
/*
Register looks like this:
READY BIT <- GEOMETRY_PTR
Raster X1
Raster Y1
Raster X2
Raster Y2
Raster X3
Raster Y3
Depth1
RGB
*/

/** main
 *  Executes everything.
 *
 */
int main()
{
	char list[3][20] = {
		"Cube", "Pyramid", "Tetrahedron"
	};
	mat4x4 translate, scale, rotate, world, camera, projection, transform;
	vec4x1 origVertex, transformVertex;
	rasterPolygon polygonTransform;
	float w = 1.0;
	int rotateAngles[3] = { 0, 0, 180 }, finalDepth = 0;

	printf("Initializing matrices...\n");
	initMatrix(translate, scale, rotate, camera, projection);
	matrixTransform(translate, rotate, scale, world, projection, camera, transform);
	//printMatrix(projection, "Projection");
	//printMatrix(transform, "Transform");
	printf("Matrices successfully initialized!\n");

	printf("Select a shape from the list below:\n");
	unsigned int i, j, choice;
	for (i = 0; i < 3; i++) {
		printf("%d: %s\n", i + 1, list[i]);
	}
	scanf("%d", &choice);
	printf("\n%s was your choice, processing...\n", list[choice - 1]);
	mat4x4 hold;
	unsigned int numPolygons = 1;
	char rotateDirection = 'a';
	while (rotateDirection != 'x') {
		//GEOMETRY_PTR[0] = 1;
		GEOMETRY_PTR[10] = 0;	// Disable VGA
		GEOMETRY_PTR[9] = 0;	// Set DONE to 0
		GEOMETRY_PTR[0] = 2;	// Set CLEAR to 1
		while (!GEOMETRY_PTR[9]);	// Wait for DONE
		GEOMETRY_PTR[0] = 0;	// Set CLEAR to 0
		GEOMETRY_PTR[9] = 0;	// Set DONE to 0

		for (i = 0; i < numPolygons; i++) {
//			printf("Polygon %d\n", i);
//			//while (GEOMETRY_PTR[0] != 1); Wait for binning to process the previous polygon
//			printf("World Space: (%f, %f, %f), (%f, %f, %f), (%f, %f, %f)\n",
//				cube[i].coords[0][0], cube[i].coords[0][1], cube[i].coords[0][2],
//				cube[i].coords[1][0], cube[i].coords[1][1], cube[i].coords[1][2],
//				cube[i].coords[2][0], cube[i].coords[2][1], cube[i].coords[2][2]);

			polygonTransform.depth = 0; //clear depth
			for (j = 0; j < 3; j++) {

				origVertex[0][0] = cube[i].coords[j][0];
				origVertex[1][0] = cube[i].coords[j][1];
				origVertex[2][0] = cube[i].coords[j][2];
				origVertex[3][0] = w;

				vectorProduct(transform, origVertex, transformVertex);
				//printVector(transformVertex, "Transform Vector 1");
				vectorScale(transformVertex, 1.0F / transformVertex[3][0]);
				//printVector(transformVertex, "Transform Vector 2");
				rasterSpace(transformVertex);
				//printVector(transformVertex, "Transform Vector 3");
				polygonTransform.XY[j][0] = (unsigned int)(transformVertex[0][0] + 0.5);
				polygonTransform.XY[j][1] = (unsigned int)(transformVertex[1][0] + 0.5);
				polygonTransform.depth += transformVertex[2][0] + 0.5;

			}
			polygonTransform.color = cube[i].color;
			finalDepth = (int)(polygonTransform.depth / 3.0F);
			printf("Raster Space: (%d, %d), (%d, %d), (%d, %d)\n",
				polygonTransform.XY[0][0], polygonTransform.XY[0][1],
				polygonTransform.XY[1][0], polygonTransform.XY[1][1],
				polygonTransform.XY[2][0], polygonTransform.XY[2][1]);
			printf("Depth: %d\n", finalDepth);
			printf("Color: %X\n", polygonTransform.color);

			GEOMETRY_PTR[1] = polygonTransform.XY[0][0];
			GEOMETRY_PTR[2] = polygonTransform.XY[0][1];
			GEOMETRY_PTR[3] = polygonTransform.XY[1][0];
			GEOMETRY_PTR[4] = polygonTransform.XY[1][1];
			GEOMETRY_PTR[5] = polygonTransform.XY[2][0];
			GEOMETRY_PTR[6] = polygonTransform.XY[2][1];
			GEOMETRY_PTR[7] = finalDepth;
			GEOMETRY_PTR[8] = polygonTransform.color;
			GEOMETRY_PTR[9] = 0;	// Set DONE to 0
			GEOMETRY_PTR[0] = 1;	// Set READY to 1
			while (!GEOMETRY_PTR[9]);	// Wait for DONE
			GEOMETRY_PTR[0] = 0;	// Set READY to 0
			GEOMETRY_PTR[9] = 0;	// Set DONE to 0
		}
		GEOMETRY_PTR[10] = 1; // Enable VGA

		printf("Choose direction to rotate in (WASD):\n");
		scanf(" %c", &rotateDirection);
		rotateView(rotateDirection, rotateAngles);
		matrixRotate(rotate, rotateAngles[0], rotateAngles[1], rotateAngles[2]);
		matrixTransform(translate, rotate, scale, world, projection, camera, transform);
		//printMatrix(transform, "Transform");
	}

	return 0;
}
