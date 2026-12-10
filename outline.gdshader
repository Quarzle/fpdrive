shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled;

group_uniforms outline;
uniform vec4 outline_color : source_color = vec4(0.0, 0.0, 0.0, 0.78);
uniform float depth_threshold = 0.025;
// Minimum ratio of curvature to local depth change for an edge. Flat surfaces
// at grazing angles stay well below this; real silhouettes stay above it.
uniform float silhouette_ratio : hint_range(0.0, 1.0) = 0.5;

group_uniforms thickness;
uniform float max_thickness : hint_range(0.0, 5.0) = 1.3;
uniform float min_thickness = 0.5;
uniform float max_distance = 75.0;
uniform float min_distance = 2.0;

uniform sampler2D depth_texture : hint_depth_texture, filter_linear, repeat_disable;

struct DepthSamples {
	float center;
	float left;
	float right;
	float up;
	float down;
	float top_left;
	float top_right;
	float bottom_left;
	float bottom_right;
};

vec2 offset_uv(vec2 uv, float width, float aspect, vec2 direction) {
	return uv + direction * vec2(width * aspect, width) * 0.001;
}

float linear_depth(vec2 uv, mat4 inv_projection) {
	float depth = texture(depth_texture, uv).r;

	// Compatibility uses a -1..1 clip-space Z range; other renderers use 0..1.
	float ndc_z = mix(CLIP_SPACE_FAR, 1.0, depth);

	vec4 view_pos = inv_projection * vec4(uv * 2.0 - 1.0, ndc_z, 1.0);
	view_pos.xyz /= view_pos.w;
	return -view_pos.z;
}

DepthSamples sample_depths(vec2 uv, float width, float aspect, mat4 inv_projection) {
	DepthSamples s;
	s.center       = linear_depth(uv, inv_projection);
	s.left         = linear_depth(offset_uv(uv, width, aspect, vec2(-1.0,  0.0)), inv_projection);
	s.right        = linear_depth(offset_uv(uv, width, aspect, vec2( 1.0,  0.0)), inv_projection);
	s.up           = linear_depth(offset_uv(uv, width, aspect, vec2( 0.0, -1.0)), inv_projection);
	s.down         = linear_depth(offset_uv(uv, width, aspect, vec2( 0.0,  1.0)), inv_projection);
	s.top_left     = linear_depth(offset_uv(uv, width, aspect, vec2(-1.0, -1.0)), inv_projection);
	s.top_right    = linear_depth(offset_uv(uv, width, aspect, vec2( 1.0, -1.0)), inv_projection);
	s.bottom_left  = linear_depth(offset_uv(uv, width, aspect, vec2(-1.0,  1.0)), inv_projection);
	s.bottom_right = linear_depth(offset_uv(uv, width, aspect, vec2( 1.0,  1.0)), inv_projection);
	return s;
}

float minimum_depth(DepthSamples s) {
	return min(s.center, min(s.left, min(s.right, min(s.up, min(s.down,
		min(s.top_left, min(s.top_right, min(s.bottom_left, s.bottom_right))))))));
}

float detect_depth_edges(DepthSamples s) {
	float neighbors =
		s.left + s.right + s.up + s.down +
		s.top_left + s.top_right + s.bottom_left + s.bottom_right;

	// Curvature of depth around the centre pixel. Zero for a linear (flat) surface.
	float curvature = abs(neighbors - s.center * 8.0);

	// Largest depth change between the centre and any neighbour.
	float max_jump = 0.0;
	max_jump = max(max_jump, abs(s.left         - s.center));
	max_jump = max(max_jump, abs(s.right        - s.center));
	max_jump = max(max_jump, abs(s.up           - s.center));
	max_jump = max(max_jump, abs(s.down         - s.center));
	max_jump = max(max_jump, abs(s.top_left     - s.center));
	max_jump = max(max_jump, abs(s.top_right    - s.center));
	max_jump = max(max_jump, abs(s.bottom_left  - s.center));
	max_jump = max(max_jump, abs(s.bottom_right - s.center));

	// Curvature must be large in absolute terms and large relative to the local
	// depth change. Grazing flat surfaces fail the ratio test.
	float ratio = curvature / max(max_jump, 1e-4);
	float is_edge = step(depth_threshold, curvature) * step(silhouette_ratio, ratio);
	return is_edge;
}

float remap(float value, float from_min, float from_max, float to_min, float to_max) {
	return (value - from_min) / (from_max - from_min) * (to_max - to_min) + to_min;
}

void vertex() {
    POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	float aspect = VIEWPORT_SIZE.y / VIEWPORT_SIZE.x;

	DepthSamples initial_samples =
		sample_depths(SCREEN_UV, max_thickness, aspect, INV_PROJECTION_MATRIX);

	float nearest_depth = minimum_depth(initial_samples);
	float thickness = clamp(
		remap(nearest_depth, min_distance, max_distance, max_thickness, min_thickness),
		min_thickness,
		max_thickness
	);
	float fade = clamp(
		remap(nearest_depth, min_distance, max_distance, 1.0, 0.0),
		0.0,
		1.0
	);

	DepthSamples samples =
		sample_depths(SCREEN_UV, thickness, aspect, INV_PROJECTION_MATRIX);

	ALBEDO = outline_color.rgb;
	ALPHA = detect_depth_edges(samples) * outline_color.a * fade;
}
