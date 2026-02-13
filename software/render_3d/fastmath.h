const float COS[91] =
{
	1.0F,			 0.999847695156F, 0.999390827019F, 0.998629534755F, 0.99756405026F,
	0.996194698092F, 0.994521895368F, 0.992546151641F, 0.990268068742F, 0.987688340595F,
	0.984807753012F, 0.981627183448F, 0.978147600734F, 0.974370064785F, 0.970295726276F,
	0.965925826289F, 0.961261695938F, 0.956304755963F, 0.951056516295F, 0.945518575599F,
	0.939692620786F, 0.933580426497F, 0.927183854567F, 0.920504853452F, 0.913545457643F,
	0.906307787037F, 0.898794046299F, 0.891006524188F, 0.882947592859F, 0.874619707139F,
	0.866025403784F, 0.857167300702F, 0.848048096156F, 0.838670567945F, 0.829037572555F,
	0.819152044289F, 0.809016994375F, 0.798635510047F, 0.788010753607F, 0.777145961457F,
	0.766044443119F, 0.754709580223F, 0.743144825477F, 0.731353701619F, 0.719339800339F,
	0.707106781187F, 0.694658370459F, 0.681998360062F, 0.669130606359F, 0.656059028991F,
	0.642787609687F, 0.62932039105F,  0.615661475326F, 0.601815023152F, 0.587785252292F,
	0.573576436351F, 0.559192903471F, 0.544639035015F, 0.529919264233F, 0.51503807491F,
	0.5F,			 0.484809620246F, 0.469471562786F, 0.45399049974F,  0.438371146789F,
	0.422618261741F, 0.406736643076F, 0.390731128489F, 0.374606593416F, 0.358367949545F,
	0.342020143326F, 0.325568154457F, 0.309016994375F, 0.292371704723F, 0.275637355817F,
	0.258819045103F, 0.2419218956F,   0.224951054344F, 0.207911690818F, 0.190808995377F,
	0.173648177667F, 0.15643446504F,  0.13917310096F,  0.121869343405F, 0.104528463268F,
	0.087155742748F, 0.069756473744F, 0.052335956243F, 0.034899496703F, 0.017452406437F,
	0.0F
}; //cosine lookup table

const float magicThreeHalves = 1.5F;
const float magic180overPi = 57.29578F;
const float magicPiOver180 = 0.017453F;
const unsigned int MAX_X = 640;
const unsigned int MAX_Y = 480;
const unsigned int DEPTH = 10;

typedef float mat4x4[4][4];
typedef float vec4x1[4][1];

typedef struct rasterPolygon {
	unsigned int XY[3][2];
	float depth;
	unsigned int color;
} rasterPolygon;

float fastCos(int angle) {
	int index = angle < 0 ? -angle : angle;
	index = index % 360;
	if (index <= 90) {
		return COS[index];
	}
	else if (index <= 180) {
		index = 180 - index;
		return -COS[index];
	}
	else if (index <= 270) {
		index = index - 180;
		return -COS[index];
	}
	else if (index <= 360) {
		index = 360 - index;
		return COS[index];
	}
	return -1.0F;
}

float fastSin(int angle) {
	return fastCos(90 - angle);
}

float fastISqrt(float num) { //what the fuck
	long i;
	float x2, y;
	x2 = num * 0.5F;
	y = num;
	i = *(long *)&y;
	i = 0x5f3759df - (i >> 1);
	y = *(float *)&i;
	y = y * (magicThreeHalves - (x2 * y * y));

	return y;
}

float fastFSqrt(float num) {
	return fastISqrt(1.0F / num);
}

void matrixIdentity(mat4x4 matrix) {
	matrix[0][0] = matrix[1][1] = matrix[2][2] = matrix[3][3] = 1.0F;
	matrix[0][1] = matrix[0][2] = matrix[0][3] = 0.0F;
	matrix[1][0] = matrix[1][2] = matrix[1][3] = 0.0F;
	matrix[2][0] = matrix[2][1] = matrix[2][3] = 0.0F;
	matrix[3][0] = matrix[3][1] = matrix[3][2] = 0.0F;
}

void matrixProduct(mat4x4 multiplicand, mat4x4 multiplier, mat4x4 result) {
	unsigned int row, col, i;
	float sum = 0;

	for (row = 0; row < 4; row++) {
		for (col = 0; col < 4; col++) {
			sum = 0;
			for (i = 0; i < 4; i++) {
				sum += multiplicand[row][i] * multiplier[i][col];
			}
			result[row][col] = sum;
		}
	}
}

void vectorProduct(mat4x4 multiplicand, vec4x1 multiplier, vec4x1 result) {
	unsigned int row, col, i;
	float sum = 0;

	col = 0;

	for (row = 0; row < 4; row++) {
		sum = 0;
		for (i = 0; i < 4; i++) {
			sum += multiplicand[row][i] * multiplier[i][col];
		}
		result[row][col] = sum;
	}
}

void matrixTranslate(mat4x4 matrix, float x, float y, float z) {
	matrixIdentity(matrix);

	matrix[0][3] = x;
	matrix[1][3] = y;
	matrix[2][3] = z;
}

void matrixScale(mat4x4 matrix, float scale) {
	matrixIdentity(matrix);

	unsigned int i;
	for (i = 0; i < 3; i++) {
		matrix[i][i] = scale;
	}
}

void vectorScale(vec4x1 vector, float scale) {
	unsigned int i;
	for (i = 0; i < 4; i++) {
		vector[i][0] *= scale;
	}
}

void matrixRotate(mat4x4 matrix, int angleX, int angleY, int angleZ) {
	float cosX = fastCos(angleX);
	float cosY = fastCos(angleY);
	float cosZ = fastCos(angleZ);

	float sinX = fastSin(angleX);
	float sinY = fastSin(angleY);
	float sinZ = fastSin(angleZ);

	mat4x4 rotateX, rotateY, rotateZ, step;
	matrixIdentity(rotateX);
	matrixIdentity(rotateY);
	matrixIdentity(rotateZ);
	matrixIdentity(matrix);

	rotateX[1][1] = cosX;
	rotateX[1][2] = sinX;
	rotateX[2][1] = -sinX;
	rotateX[2][2] = cosX;

	rotateY[0][0] = cosY;
	rotateY[0][2] = -sinY;
	rotateY[2][0] = sinY;
	rotateY[2][2] = cosY;

	rotateZ[0][0] = cosZ;
	rotateZ[0][1] = -sinZ;
	rotateZ[1][0] = sinZ;
	rotateZ[1][1] = cosZ;

	matrixProduct(rotateX, rotateY, step);
	matrixProduct(rotateZ, step, matrix);
}

void matrixProjection(mat4x4 matrix) {
	float near = 1.0F, far = 100.0F;
	int viewAngle = 46;
	float aspectRatio = (1.0F * MAX_X) / MAX_Y;

	float size = near * fastSin(viewAngle / 2) / fastCos(viewAngle / 2);
	float left = -size, right = size, bottom = -size / aspectRatio, top = size / aspectRatio;
	//printf("Size: %f, Bottom = %f, Top = %f\n", size, bottom, top);


	matrixIdentity(matrix);
	matrix[0][0] = 2 * near / (right - left);
	matrix[1][1] = 2 * near / (top - bottom);

	matrix[0][2] = (right + left) / (right - left);
	matrix[1][2] = (top + bottom) / (top - bottom);
	matrix[2][2] = -(far + near) / (far - near);
	matrix[3][2] = -1;

	matrix[2][3] = -(2 * far * near) / (far - near);
	matrix[3][3] = 0;
}

void initMatrix(mat4x4 translate, mat4x4 scale, mat4x4 rotate, mat4x4 camera, mat4x4 projection) {
	matrixTranslate(translate, 0, 0, 0);
	matrixScale(scale, 1);
	matrixRotate(rotate, 0, 0, 180);
	matrixIdentity(camera);
	camera[2][3] = -1.0F * DEPTH;

	matrixProjection(projection);
}

void matrixTransform(mat4x4 translate, mat4x4 rotate, mat4x4 scale,
	mat4x4 world, mat4x4 projection, mat4x4 camera, mat4x4 transform) {
	mat4x4 hold;
	matrixProduct(translate, rotate, hold);
	matrixProduct(hold, scale, world);
	matrixProduct(projection, camera, hold);
	matrixProduct(hold, world, transform);
}

void printMatrix(mat4x4 matrix, char name[20]) {
	unsigned int row, col;
	printf("%s:\n", name);
	for (row = 0; row < 4; row++) {
		for (col = 0; col < 4; col++) {
			printf("%f ", matrix[row][col]);
		}
		printf("\n");
	}
}

void printVector(vec4x1 vertex, char name[20]) {
	unsigned int row, col;
	col = 0;
	printf("%s:\n", name);
	for (row = 0; row < 4; row++) {
		printf("%f ", vertex[row][col]);
	}
	printf("\n");
}

void rotateView(char rotateDirection, int rotateAngles[3]) {
	if (rotateDirection == 'w') {
		rotateAngles[0] += 15;
	}
	else if (rotateDirection == 's') {
		rotateAngles[0] -= 15;
	}
	else if (rotateDirection == 'd') {
		rotateAngles[1] += 15;
	}
	else if (rotateDirection == 'a') {
		rotateAngles[1] -= 15;
	}
	printf("Currently rotated %d degrees vertically, and %d degrees horizontally.\n",
		rotateAngles[0], rotateAngles[1]);
}

void rasterSpace(vec4x1 vector) {
	vector[0][0] = (vector[0][0] + 1.0F) * (MAX_X / 2.0F);
	vector[1][0] = (vector[1][0] + 1.0F) * (MAX_Y / 2.0F);
	vector[2][0] = (vector[2][0] + 1.0F) * (DEPTH * 1000.0F);
}
