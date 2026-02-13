typedef struct Polygon {
	float coords[3][3];
	unsigned int color; //0xFFFFFF (RGB)
} Polygon;

const Polygon cube[12] =
{
	{
		{{1.0F, 1.0F, 1.0F}, {1.0F, 1.0F, -1.0F}, {1.0F, -1.0F, 1.0F}}, 0xFFFEBA
	},
	{
		{{1.0F, 1.0F, 1.0F}, {1.0F, 1.0F, -1.0F}, {-1.0F, 1.0F, 1.0F}}, 0xFFF024
	},
	{
		{{1.0F, 1.0F, 1.0F}, {1.0F, -1.0F, 1.0F}, {-1.0F, 1.0F, 1.0F}}, 0xFFFFFF //2, all pos
	},
	{
		{{-1.0F, -1.0F, 1.0F}, {-1.0F, -1.0F, -1.0F}, {1.0F, -1.0F, 1.0F}}, 0xFFFFFF
	},
	{
		{{-1.0F, -1.0F, 1.0F}, {-1.0F, -1.0F, -1.0F}, {-1.0F, 1.0F, 1.0F}}, 0xFFFFFF
	},
	{
		{{-1.0F, -1.0F, 1.0F}, {1.0F, -1.0F, 1.0F}, {-1.0F, 1.0F, 1.0F}}, 0xFFFFFF //5, all pos
	},
	{
		{{1.0F, -1.0F, -1.0F}, {1.0F, -1.0F, 1.0F}, {-1.0F, -1.0F, -1.0F}}, 0xFFFFFF
	},
	{
		{{1.0F, -1.0F, -1.0F}, {1.0F, -1.0F, 1.0F}, {1.0F, 1.0F, -1.0F}}, 0xFFFFFF
	},
	{
		{{1.0F, -1.0F, -1.0F}, {-1.0F, -1.0F, -1.0F}, {1.0F, 1.0F, -1.0F}}, 0xFFFFFF //8, all neg
	},
	{
		{{-1.0F, 1.0F, -1.0F}, {-1.0F, 1.0F, 1.0F}, {-1.0F, -1.0F, -1.0F}}, 0xFFFFFF
	},
	{
		{{-1.0F, 1.0F, -1.0F}, {-1.0F, 1.0F, 1.0F}, {1.0F, 1.0F, -1.0F}}, 0xFFFFFF
	},
	{
		{{-1.0F, 1.0F, -1.0F}, {-1.0F, -1.0F, -1.0F}, {1.0F, 1.0F, -1.0F}}, 0xFFFFFF //11, all neg
	}
};
const Polygon cube1[1] =
{	{
		{{1.0F, 1.0F, 1.0F}, {1.0F, 0.0F, 1.0F}, {2.0F, 0.5F, 1.0F}}, 0xFFFEBA
	}

};
