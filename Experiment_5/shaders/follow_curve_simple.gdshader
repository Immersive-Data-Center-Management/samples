shader_type particles;

uniform bool closed = false;
uniform sampler2D tex_position;
uniform sampler2D tex_up;
uniform float path_length = 0.3;

uniform int amount = 20;
uniform float speed = 0.5;


void start() {		
	int path_samples = textureSize(tex_position, 0).x;
	
	// u coordinate is index / amount to obatin 0-1 range
	float u = 0.0 / float(max(amount - 1 , 1)); //float(INDEX)
	
	// turn 0-1 into pixel range (0-path_samples)
	int i = int(u * float(path_samples - 1));

	// store data
	CUSTOM.x = float(path_samples); // total samples
	CUSTOM.y = float(i); // u coord in pixel range
	CUSTOM.z = u; // initial offset
	CUSTOM.w = 0.0; // traveled distance

	// sample data
	vec3 pos0 = texelFetch(tex_position, ivec2(i, 0), 0).rgb;
	
	// apply position
	TRANSFORM[3].xyz = pos0;
}


void process() {
	float path_samples = CUSTOM.x; // total samples
	int i = int(CUSTOM.y); // u coord in pixel range
	
	// calculate traveled distance in texel space
	CUSTOM.w += speed * DELTA;
	float rel_dist = (CUSTOM.z * path_length + CUSTOM.w) / path_length;
	float texel_dist = rel_dist * (path_samples);
	
	// take start position into account and clamp
	float v = mod(float(i) + texel_dist, path_samples);
		
	//get blend factor between two indexes, 0-1 range; 'index' holds the pixel index here e.g: 2.0, 3.0, etc.
	float index;
	float blend = modf(v , index);
	
	int index0 = int(index);
	int index1 = (index0 + 1) % int(path_samples);
	
	// hide particles that wrap around curve
	if (!closed) {
		if(index0 < 0 || index0 == int(path_samples)-1) {
			COLOR.a = 0.0;
		} else COLOR.a = 1.0;
	}
	
	// sample data
	vec3 pos0 = texelFetch(tex_position, ivec2(index0, 0), 0).rgb;
	vec3 pos1 = texelFetch(tex_position, ivec2(index1, 0), 0).rgb;
	
	
	// calculate target position
	vec3 cur_target = mix(pos0, pos1, blend);
	
	// apply transform
	TRANSFORM[3].xyz = cur_target;
}