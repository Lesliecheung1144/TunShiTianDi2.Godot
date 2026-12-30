// fix2：手机路径云影与水面明暗均改数学噪声，不再采样 cloud_noise 纹理。
#ifndef MOBILE_TERRAIN
uniform sampler2D cloud_noise : filter_linear, repeat_enable;
#endif
uniform float cloud_strength : hint_range(0.0, 1.0) = 0.0;
// 窗口自检可以单独推进云影，正常绘制使用场景时钟。
uniform float cloud_seconds = -1.0;

float hash21(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float value_noise(vec2 p) {
	vec2 f = fract(p);
	f *= f * (3.0 - 2.0 * f);
	vec2 i = floor(p);
	return mix(mix(hash21(i), hash21(i + vec2(1,0)), f.x),
		mix(hash21(i + vec2(0,1)), hash21(i + 1.0), f.x), f.y);
}

#ifdef MOBILE_TERRAIN
// 手机路径不用运行时生成的 cloud_noise 纹理：旧版 iOS 的 GLES 驱动采样
// 该纹理会出错（城内水面条纹、正俯视地面整层消失）。云影改周期数学
// 值噪声：格点哈希按周期格基底取模，图案在原纹理的一个 uv 周期内
// 无缝重复；漂移量按整小时回绕时恰好移动整数个周期，首尾相接。
// 尺度按原纹理换算：256px × FastNoiseLite 频率 0.019 ≈ 4.864，取 5。
float periodic_hash(vec2 i, mat2 basis, mat2 inverse_basis) {
	// 加小偏移避开 u 恰为整数时的浮点边界，否则周期平移两侧哈希会跳变。
	return hash21(basis * fract(inverse_basis * i + 0.001));
}

float periodic_noise(vec2 p, mat2 basis, mat2 inverse_basis) {
	vec2 f = fract(p);
	f *= f * (3.0 - 2.0 * f);
	vec2 i = floor(p);
	return mix(
		mix(periodic_hash(i, basis, inverse_basis),
			periodic_hash(i + vec2(1,0), basis, inverse_basis), f.x),
		mix(periodic_hash(i + vec2(0,1), basis, inverse_basis),
			periodic_hash(i + 1.0, basis, inverse_basis), f.x), f.y);
}

// 把漂移量折回一个周期格内，避免坐标随时间增大丢精度；
// 回绕点两侧相差整数个周期，图案连续。
vec2 fold_drift(vec2 drift, mat2 basis, mat2 inverse_basis) {
	return basis * fract(inverse_basis * drift);
}

// fix6：水面 crest 专用周期噪声。water_offset 每 4 秒 0→1 回绕，
// fix5 用非周期 noise2 偏移，回绕瞬间图案跳变闪一下。这里 q 的
// x 漂移总量恰为一个周期格（basis 列 (2,0)），phase=1 与 0 图案
// 完全重合；倍频层取整数 2 同理。尺度与 fix5 等效：
// p*vec2(2.2,4.5) 经 noise2 内 vec2(.433,.394) 缩放即 p*vec2(.953,1.773)。
float water_crest_noise(vec2 p, float wphase) {
	mat2 basis = mat2(vec2(2.0, 0.0), vec2(0.0, 16.0));
	mat2 inverse_basis = mat2(vec2(0.5, 0.0), vec2(0.0, 0.0625));
	vec2 q = p * vec2(0.953, 1.773) - vec2(wphase * 2.0, 0.0);
	float v = (periodic_noise(q, basis, inverse_basis)
		+ 0.48 * periodic_noise(q * 2.0 + 13.7, basis * 2.0, inverse_basis / 2.0)) / 1.48;
	return clamp(0.5 + (v - 0.5) * 1.15, 0.0, 1.0);
}
#endif

// 按原图像素投影。两层云沿同一风向漂移，细边略快，整小时回绕时首尾相接。
float cloud_cover(vec2 ground, float clock_seconds) {
	float t = (cloud_seconds < 0.0 ? clock_seconds : cloud_seconds) / 3600.0;
	vec2 uv = ground / vec2(640.0, 420.0);
#ifdef MOBILE_TERRAIN
	float hour = fract(t);
	// 大云团：q = uv*5，周期格基底 diag(5,5)，原漂移 (36,9)/小时
	// 换算为 q 空间 (180,45)/小时，恰为整数个周期。
	mat2 bank_basis = mat2(vec2(5.0, 0.0), vec2(0.0, 5.0));
	mat2 bank_inverse = mat2(vec2(0.2, 0.0), vec2(0.0, 0.2));
	vec2 bank_q = uv * 5.0 - fold_drift(vec2(180.0, 45.0) * hour, bank_basis, bank_inverse);
	float bank = periodic_noise(bank_q, bank_basis, bank_inverse);
	// 倍频取整数 2，保证周期格平移后插值相位不变。
	bank = (bank + 0.48 * periodic_noise(bank_q * 2.0 + 14.0,
		bank_basis * 2.0, bank_inverse / 2.0)) / 1.48;
	// 细边：原变换 mat2(vec2(1.6,-1.2),vec2(1.2,1.6))*uv 乘 5 得
	// 基底列 (8,-6)、(6,8)；漂移取 (386,-152)/小时
	// = 40*(8,-6) + 11*(6,8)，与原 (390,-150) 接近且为整数个周期。
	mat2 fine_basis = mat2(vec2(8.0, -6.0), vec2(6.0, 8.0));
	mat2 fine_inverse = mat2(vec2(8.0, 6.0), vec2(-6.0, 8.0)) * 0.01;
	vec2 fine_q = fine_basis * uv
		- fold_drift(vec2(386.0, -152.0) * hour, fine_basis, fine_inverse);
	float fringe = periodic_noise(fine_q, fine_basis, fine_inverse);
	fringe = (fringe + 0.48 * periodic_noise(fine_q * 2.0 + 8.0,
		fine_basis * 2.0, fine_inverse / 2.0)) / 1.48;
	// 两层叠加近似原 4 层分形，微调对比度对齐 smoothstep 阈值。
	float cover = mix(bank, fringe, 0.23);
	cover = clamp(0.5 + (cover - 0.5) * 0.95, 0.0, 1.0);
	return smoothstep(0.44, 0.68, cover);
#else
	float bank = texture(cloud_noise, uv - vec2(36.0, 9.0) * t).r;
	vec2 fine = mat2(vec2(1.6, -1.2), vec2(1.2, 1.6)) * uv;
	float fringe = texture(cloud_noise, fine - vec2(78.0, -30.0) * t).r;
	return smoothstep(0.44, 0.68, mix(bank, fringe, 0.23));
#endif
}

vec3 cloud_light(float shade, float weight) {
	vec3 sunlight = mix(vec3(1.10, 1.09, 1.06), vec3(0.62, 0.73, 0.90), shade);
	return mix(vec3(1.0), sunlight, weight);
}

float noise2(vec2 p) {
#ifdef MOBILE_TERRAIN
	// 手机路径不用运行时生成的 cloud_noise 纹理取明暗：旧版 iOS 的 GLES
	// 驱动采样该纹理会出错，城内水面波光会被放大成条纹块。改用与桌面
	// 相同的数学值噪声；尺度按原纹理换算（uv 系数 × 256 × FastNoiseLite
	// 频率 0.019），两层叠加近似原 4 层分形，波光疏密与原来接近。
	vec2 q = p * vec2(0.433, 0.394);
	float v = (value_noise(q) + 0.48 * value_noise(q * 2.07 + 13.7)) / 1.48;
	return clamp(0.5 + (v - 0.5) * 1.15, 0.0, 1.0);
#else
	return value_noise(p);
#endif
}
